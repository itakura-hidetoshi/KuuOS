# R66 R17 R34 R2 — restore exact R31 historical staging (2026-12-13 JST)
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

R34 R1 run 49119507911 failed before testing the parent hook:
ModuleNotFoundError: No module named 'probe_certified_native_segment_store_v9_r21_r35'.
The exact R30 and R33 archive audits passed and the eight-member R1 failure ZIP
was preserved and independently checked. R2 reaudits that failure archive and
actual CI failure, then uses the original R31 stage/source commands on the
fixed execution root. The historical source commit 17e9f3d0cadb0de91bf51b6eae3eac7694b34ae9
and tree bf336f0714dd747d2c0cfbbb184d1320e67882a3 are fixed. Require byte identity
with the R31 8166-member staging manifest, blob 033634fb497937027221641e935b8ae940bfd042.
No tracked execution file may be altered. Original R34 candidate blob
16e0de04aced4bec8ff6329f10251e08399f026d and all R1 evidence stay unchanged.
R2 only repairs missing staging; all original parent/child tests and resource
bounds remain. No performance or live-cycle certification follows from staging.
