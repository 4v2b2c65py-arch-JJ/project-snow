# Pipeline invariants (map, not tutorial)

Refusal is the substrate; pass is the goal.

Read in order: graph -> build account (build_match.json) -> these invariants -> runbooks -> code.

1. Step 0 is the gate: no decrypted 22H374 kernelcache, no pipeline. `step0_decrypt()`
2. Provenance before trust: staged blob must be IM4P/`krnl`/in-size. `stage_kernelcache()`
3. UUID is derived in the gate, never trusted from the caller. `step0_decrypt()` / `derive_uuid()`
4. Anchors are a function of the kernelcache only, invariant under slide. `anchor_digest()`
5. Anchor drift refuses before any write, and live bytes still match the anchor. `assert_anchors_aligned()` / `readback_anchors()`
6. Site application is a deliberate second stage, not a side effect. `apply_sites()` / `patch_sites()`
7. Output is verified before "patched" is declared; trust is the audit log. `verify_patch()` / `truth()`

If you break one, the function named beside it is what breaks.