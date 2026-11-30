# Runbook: device boots

1. STATUS line reads `ok:` with `step0=derived`, `anchors=aligned`, `sites=patched+verified`, and an `audit_seq`.
2. Post-patch verification passed (that is what `sites=patched+verified` means).
3. On-disk truth: `truth()` -> `kernelcache-<uuid>`.
4. Runtime check: `postcondition("bootargs", cs_enforcement_disable_global=1)` or `postcondition("sites", hook_return=0)`.
5. Hand off the STATUS line. The audit row (`version 1.0`, `run_id`, `seq`) is the record.