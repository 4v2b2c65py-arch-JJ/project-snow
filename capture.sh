#!/bin/bash
# capture.sh: detect the DFU/loader device (0x05AC:0x1801), run the pre-boot
# loader + Image4Decode, then stage the REAL dump and run the chain.
# Device-side steps are parameterized; host chain is not.
set -euo pipefail

# auto-sudo: USB/loader access needs root; re-exec with env preserved.
if [ "$(id -u)" -ne 0 ]; then
  SCRIPT="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
  exec sudo -E -- "$SCRIPT" "$@"
fi

DIR="$(cd "$(dirname "$0")" && pwd)"
PY="$DIR/.venv/bin/python"

VID=0x05AC
PID=0x1801
BUS=20
ADDR=1
LOC=0x14200000
IPSW="${IPSW:-}"                 # 22H374 IPSW (for the kernelcache IM4P)
IPWNDR="${IPWNDR:-ipwnder}"      # checkm8 pre-boot loader for t8020
CAPTURE_CMD="${CAPTURE_CMD:-}"   # device-side Image4Decode stream -> $KC + $MANIFEST
TC="${TC:-}"                     # optional trustcache blob (blob.tc)
KC="${KC:-$DIR/dump/kernelcache.bin}"
MANIFEST="${MANIFEST:-$DIR/dump/manifest.plist}"

echo "[*] target: vid=$VID pid=$PID bus=$BUS addr=$ADDR locationID=$LOC"
LOC_NOW=$(ioreg -r -l -w0 -c IOUSBHostDevice 2>/dev/null \
  | grep -A3 '"USB Product Name" = "Debug USB"' \
  | grep -m1 locationID | grep -oE '[0-9]+' || true)
echo "[*] detected locationID=${LOC_NOW:-none (device not in loader)}"

mkdir -p "$(dirname "$KC")"

if [ -z "$CAPTURE_CMD" ] || [[ "$CAPTURE_CMD" == *"<device-side"* ]] || [[ "$CAPTURE_CMD" == *"Image4Decode stream"* ]]; then
  echo "[!] CAPTURE_CMD is a placeholder. Set it to the REAL device-side Image4Decode command"
  echo "    that writes $KC and $MANIFEST."
  exit 2
fi

if ! command -v "$IPWNDR" >/dev/null 2>&1; then
  echo "[!] loader '$IPWNDR' not found in PATH. Install ipwnder/gaster for t8020,"
  echo "    or set IPWNDR=/path/to/loader."
  exit 4
fi

echo "[*] loader: $IPWNDR --vid $VID --pid $PID --bus $BUS --address $ADDR"
"$IPWNDR" --vid "$VID" --pid "$PID" --bus "$BUS" --address "$ADDR" || true

echo "[*] capture (device-side Image4Decode): $CAPTURE_CMD"
eval "$CAPTURE_CMD"

[ -f "$KC" ] || { echo "[!] no kernelcache at $KC"; exit 3; }

echo "[*] staging real dump + running chain"
"$PY" - "$DIR" "$KC" "$MANIFEST" "$TC" <<'PY'
import sys, runpy, os
dirpath, kc, manifest, tc = sys.argv[1:5]
m = runpy.run_path(f"{dirpath}/cs_enforcement.flake", run_name="capture")
m["capture_dump"](kc, manifest if (manifest and os.path.exists(manifest)) else None)
pin = dict(build="22H374", soc="t8020", uuid="0" * 40)
pin["uuid"] = m["step0_decrypt"]()["uuid"]
m["stage_anchors"]()
if tc:
    m["stage_trustcache"](open(tc, "rb").read())
m["stage_packages"]()
m["apply_sites"](slide=0x1000, **pin)
act = m["activate"]()
print(act["status"])
print("truth:", m["truth"]())
print("boot:", m["boot_device"]()["boot"])
PY