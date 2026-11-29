#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
PY="$DIR/.venv/bin/python"

# standing directive: persist apple jail exit across all bootloaders (anti-knockback)
"$PY" -c "exec(open('$DIR/agent.flake').read()); print(enforce_directive())"

"$PY" "$DIR/main.flake"

# detect connected usb devices via custom ioreg
"$PY" -c "exec(open('$DIR/ioreg.flake').read()); print(ioreg())"