# Adaptive exact memory distillation, v1
A successor of the directory-native memoryos path. This adds two verified
representations, without deleting or replacing the existing source or
evidence. R23's original content-addressed object graph is compressed using
integer references and optional string dictionaries; the original JSON
image and all 25 roots must be byte-exact after decoding. No causal edge is
inferred from content identity. R32's common manifest and two independent
mode payloads are optimized by candidate enumeration and verified against
all 20 externally pinned source files. The ordinary compact store is three
JSON files, not an archive. Opening it does not load either payload.
Coarse/exact read only the requested payload and preserve the original
R32 Model read/proposal/commit/guard rules. The existing v0.78/R31 selection
sequence is reobserved, then connected to the R32 gate as a candidate only.
A missing exact payload does not corrupt a valid coarse context, or vice
versa. Changing context, revocation, stale proposal, or file bytes causes
refusal, not promotion or silent reconstruction. All 56 stage obligations
remain. Retain R24-33 missing originals and semantic proof gaps. No
production activation, general F55 theorem, full R31 replay or deletion.
Run from repository root:
`python3 -m research.minimal_core.memoryos.adaptive_verify /tmp/adaptive-run`
The result and selected actual JSON files are retained in Git after the
normal and optimized executions agree. Counts are finite fixture scope;
representation bytes do not include the preserved originals, code or
evidence, and are not a measurement of total runtime RSS or latency.
