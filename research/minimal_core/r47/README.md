# R47 — exact historical prefix image

A read-only archival compression experiment over the actual independently
certified R45 and R46 replay outputs. All six original source documents
remain intact. The R23 codec (blob 558ea0c5707d87ec90b36b8e6944f6f909f1cfce)
is used unchanged. The design reuses R32's separation of shared content
and individual view lineage (recovered r32_shared_anchor_r2.py, blob
68086a8925e8e612b9e84b8e7b711002bf102995; independent receipt blob
f57e015664132e06c6fe22706f2a43e94a3e3759). This is not a new C60/K5
semantic transport proof or a replay of R32's geometric experiments.

The actual R46 transcript is the shared anchor. R45 is its exact prefix.
The manifest binds each original artifact, member name, source receipt,
content hash, ordered observation index, distinct view identity, and
prefix length. Policy and term arrays are reconstructed with R35's
successor, R45's full prefix validator, and R37's state-image semantics.
The term derivation is restricted to the fixed original R36 genesis
roster with no member rotations in these transcripts. Every reconstructed
array and full observation must match its archived bytes. Admission of
genuine historical observations comes from the retained independently
certified inputs, not from derivation of a term hash.

Only the required transcript prefix is materialized per view. The
canonical image contains the manifest, anchor rows, and two original
auxiliary documents. The manifest digest is an externally retained pin;
the R23 per-root checks permit a localized missing-anchor obstruction
without admitting a global incomplete image. All six original documents
are reconstructed exactly; all eight observed incarnations remain
distinct, and boot reservation 8 is not an observed worker. The archived
death observations retain their actual observation bindings. A source
or manifest mismatch is refused. No missing root is summarized or
silently replaced.

The test replays the exact R46 result and its four archived files, then
checks the image, selective views, provenance and fault cases. A new
actual worker, incarnation 10, is also started with the existing R46
recovery engine from the reconstructed exact transcript. Its full
live replay, policy, terms, and all 25 read decisions are checked
against the pure derivation. The archive itself grants no read or action
authority. The live restart does not skip any prior replay step.

Measurements are canonical uncompressed source-document bytes versus
the complete canonical image (including manifest), and the number of
anchor rows restored per historical view. No wall-clock improvement,
disk ZIP compression ratio, complete memory-system compression,
live restart acceleration, or all-input refinement is claimed.
The original archives, older sources, R46 confirmed-death requirements,
pending-intent and external-tip trust assumptions, and total-trust-reset
obstruction remain. No source retirement, host crash recovery, production
authority, genuine mission receipts, formal Lean proof or Python
refinement is asserted.
