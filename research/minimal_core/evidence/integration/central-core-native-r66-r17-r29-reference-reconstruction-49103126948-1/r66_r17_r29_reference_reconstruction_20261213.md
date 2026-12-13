# R66 R17 R29 R1 — Evidence-bound Demand-Driven Reference Reconstruction
2026-12-13 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Research branch only; no current qualification, no adoption, no production change.
Parent 97d0a946ff5234e47693e96c6386b6f7fac57125, fixed root
78697db8eae1471c7291e5d3c8d204175c529a73, codec blob
558ea0c5707d87ec90b36b8e6944f6f909f1cfce. Preserve R21–R23/R25–R27 NO_CHANGE.

R28 observed 65,171 of 69,418 Shared misses in unpack.decode. Its approximately
4.11 s Shared interval is not the whole reconstruction cost or a guaranteed saving;
even eliminating that interval alone would not meet 5% of the 88.161 s parent path.

R29 R1 tests a demand-driven byte-fragment alternative. In a single unpack invocation,
it reads every demanded current dependency, verifies the original object hash,
retains only bounded immutable canonical bytes, composes exact sorted JSON, and
verifies the final original root hash. Unchanged subtrees are serialized directly;
no expanded object graph is retained in the candidate cache. JSONL is separately
handled. Unsupported input, missing references, cycle, changed values or budget
excess fall back to the original codec (not a cached refusal). Differential tests
check errors and exact output. First and every 256th direct success re-executes
the original for an additional equality check. No hash-only cross-call key;
no persistent verified-result reuse. Existing R10 exact whole-image memo remains.

Before comparative trials, separately observe exact immediate typed template plus
expanded output bytes in a bounded 32-entry LRU, with reference-event reuse gap
across unpack calls. Full image equality and full transitive input equality are
NO_DATA; a trace hit alone cannot authorize reuse. Trace is excluded from speed
comparisons. This first trial therefore does not yet implement inter-image
cross-invocation dependency reuse. The bounded observation may miss longer reuse.

Compare R28 control against candidate in two alternating-order pairs for each of
normal and -O modes under the same fixed R36 parent-subpath oracle, resource
monitor and historical root; require exact semantic output bytes (excluding
the existing resource-measurements.json observation surfaces only).
The 4 MiB/32-entry candidate/trace workspace is reserved by reducing Shared to
40 MiB/416 entries, preserving 64 MiB/512 existing total reservations.
The control retains R28's 44 MiB/448 Shared reservation. Per invocation cache
capacity is bounded; total temporary allocator memory is not equated to the
accounted cache budget. The comparison includes all changes, all process
descendants and supervisor CPU. CPU <=180 s, wall <=240 s; 135 s whole-cycle
target remains unresolved. Each of the four pairs must gain at least 5%;
otherwise NO_CHANGE. Even a positive result is only a future trial selection.
No new observation, qualification, IPC, signature or SQLite lock bypass.

Audit R28 ZIP (212 files), saved Git tree (230 files), exact 18 omitted empty
locks and both reconstructed subtree IDs. Upload R29 with hidden files included
and verify post-upload actual ZIP digest, CRC, member domain and exact bytes.
Active Inference uses these future-only observations as evidence for resource
allocation; no performance probability or new authority is certified by this
finite experiment. Full Native cycle, independent runner, governance and
canonical merge are separate later stages.
