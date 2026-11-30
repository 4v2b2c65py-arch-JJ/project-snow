# Runbook: device won't boot past DFU

## The two refusals you will see (verbatim)

- `stage_kernelcache: refused -- rejected magic b'XXXX' != b'IM4P'; recover: re-dump`
- `assert_build: refused -- apply_sites: anchor mismatch at site amfi_enabled offset 0x1a500: kernelcache=None != anchor='pacibsp'; recover: correct build/soc/uuid or re-run the anchor pass`

## Interpret

- `stage_kernelcache: refused` -> the dump is not a valid IM4P/`krnl` kernelcache (wrong magic / fourcc / size). Recovery: re-dump from a pwned DFU via iBoot img4 routines.
- `assert_build: refused ... anchor mismatch` -> the live kernelcache bytes at the site do not match the authored anchor (wrong build/UUID, or a stale/partial dump). Recovery: correct build/soc/uuid, or re-run the anchor pass (step 3).
- `readback_anchors: refused` -> a site's bytes drifted between staging and apply. Recovery: re-dump or re-run the anchor pass.
- `verify_patch: refused ... -- refusing to declare patched` -> the patch set is wrong; do NOT boot. Recovery: re-run the anchor pass, then re-apply.

## Then

1. `truth()` -> the kernelcache name the audit last committed.
2. Re-read the audit (`version 1.0`, `run_id`, `seq`); the truth is the kernelcache under that name.
3. Re-run from the refused stage. Never hand off a `refused:` line as success.