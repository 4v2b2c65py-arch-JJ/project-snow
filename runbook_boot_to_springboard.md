# Runbook: boot past iBoot, till you get SpringBoard

The success criterion is a booted device at SpringBoard. Each rung has one check
and one refusal that means stop (see `runbook_wont_boot.md`).

## A. iBoot (owned)
- See: iBoot hands off to the decrypted 22H374 kernelcache; boot-args merged.
- Check: `step0=derived` in the STATUS line; boot-args carry `cs_enforcement_disable=1 amfi=0x80 amfi_get_out_of_my_way=1`.
- Stop if: `step0_decrypt: refused` (no dump / UUID derivation failed) or `stage_kernelcache: refused` (bad IM4P).

## B. Kernel load
- See: patched kernelcache accepted by the loader.
- Check: STATUS `anchors=aligned sites=patched+verified`; `readback_anchors` matched live bytes; `verify_patch` passed.
- Stop if: `readback_anchors: refused` (bytes drifted) or `verify_patch: refused ... -- refusing to declare patched` (wrong patch set — do NOT boot).

## C. Kernel init / AMFI
- See: kernel reaches userspace; AMFI reads the disabled global.
- Check: `postcondition("bootargs", cs_enforcement_disable_global=1)` (or `postcondition("sites", hook_return=0)`).
- Stop if: `postcondition: refused` (enforcement still on) — the token didn't take; re-apply.

## D. launchd / userspace
- See: launchd starts services; no panic loop.
- Check: device stays up past the boot logo; `truth()` -> `kernelcache-<uuid>` is the running image.
- Stop if: panic/reboot loop -> treat as B/C failure, re-read the audit.

## E. SpringBoard (final)
- See: home screen stable for ~30 seconds; tap any stock app (Settings, Photos) and watch it launch without panic or SpringBoard relaunching itself.
- Done: hand off the STATUS line + `truth()`. The audit row (`version 1.0`, `run_id`, `seq`) is the record.
- Note: this rung is a post-condition OBSERVATION, not a chain gate. The receipt certifies the kernelcache; this certifies the device is ready to hand to a person. The chain's authority ends at the kernel boundary — SpringBoard is user-space, observed not certified.