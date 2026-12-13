# R66 R17 R39 — unified root exact digest (2026-12-14 JST)
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R38 GREEN, 469 evidence members, 106 semantic files, all 546880 original
hash calls per mode. 249272 shadow hits but only about 0.397 s of the 5.39 s
hash-constructor CPU is attributable to hits. unified_root alone consumes
about 3.94 s (73%), 13560 calls, 7.331 GB input, only 120 generic LRU hits.
Keep R38 observation and prior R35/R36 NO_CHANGE.

Fixed R4 unified_root calls cycle_policy first, then sha(base.history),
sha(base.archive), sha(base.inventory); never cache unified_root, cycle_policy,
a permission, current qualification or read result. Only the R4 module's
copied sha alias is wrapped, and only exact original unified_root code/globals
can use the memo. Other sha calls remain original; ba.sha and global hashlib
unchanged. Immutable full bytes equality, length-only lookup index; no hash
of full bytes as key and no digest-only identity. Bounded length slots
4 MiB/32 entries, original on miss or unsupported/small/oversize/foreign
inputs. Original first/128th hit recheck and fail closed on mismatch.
No changes to source reads, original predicates, HMAC/locks/SQLite or
original R4 body. Clear at end, check identities. Separate finite mechanism
tests for same-length changed bytes, mutable and foreign input, oversize,
eviction and deliberate corrupt digest refusal. Original R36 oracle is
preserved and all 106 semantic file digests must match prior independent R30.

Eight cgroup-metered parent-subpath trials (two alternating-order pairs
per mode). Baseline original R30 Shared 36 MiB/384 entries; candidate
32 MiB/352 plus 4 MiB/32 exact slots. R30 group 8 MiB/64 and other retained
20 MiB/64 entries; named reservations 64 MiB/512. Existing R6 private memo
full resident accounting still NO_DATA; report separately, no global claim.
Require all four >=5% CPU gains, otherwise NO_CHANGE. Original monitor
R37 R2 20 ms, 175+5 CPU seconds and 240 elapsed. Startup/teardown included,
no extrapolation to full Native 135s target. Independent verification and
governance remain later conditions; no adoption, production or authority.
