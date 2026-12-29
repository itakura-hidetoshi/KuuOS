# 観照と包摂による観測言語の拡張

2026-12-30 JST · 中枢核の隔離実験 · 本番は HOLD

旧軸を残したまま、観測言語に「どの列を見て、何種類の枝が条件を満たせばよいか」を表す生成規則を追加した。数える対象の条件にも生成規則を使える。例えば seed 200 の C60 から、長さ4の経路について「2番目の値で分けたグループのうち、4番目の値が4種類以上あるグループが2つ以上あるか」という軸が生まれた。値の名前を変えてもこの条件の判定は変わらない。

通常の試験では従来の語の軸を増やす方式が最も多く識別した。記号を未知のものに置き換えた試験では、生成規則の追加と入れ子が役立った。どちらの結果も条件つきであり、一般的な優位性は主張しない。

## What can change

[LanguageSession](language.py) reuses the V1 shadow observation and belief path, the scoped unknown request, a one-spend key, an independent reference reading, and marginal coverage of residual pairs. Different episode evidence is rejected. Missing observations stay unresolved. A witness is a difference between the two sides of a pair. No live actions or model calls.

The count grammar starts with an empty registry. Its base test accepts a nonempty group. A new production takes a child test, partitions words by one column and asks whether at least a learned number of distinct groups pass the child. Learn outer thresholds at one above the smaller observed count. Inner thresholds also come from differences across subgroups, even when aggregate counts tie. Commit only productions used by selected terms. Registered productions are reusable with different children. Each descent consumes a column. Width is checked, and this experiment limits depth to three. Old projection axes remain available. Candidate selection maximizes additional distinctions on support, favoring structural over literal tests on ties.

The interpreter, grouping operation, threshold induction and search budget are fixed by the authors. The system learns its object grammar and programs within these limits. It cannot invent an arbitrary primitive. A fresh production need not add a new distinction on every domain. Full access to word sets can already distinguish unequal sets. Count tests can express properties unavailable to one existential word test.

Old axes, program meanings and production licences are preserved. Induction on a chain of inclusions protects every previous distinction on unchanged inputs. An update may add nothing when the budget fills. This is a storage tradeoff. A language change cannot recover information absent from all its inputs. Relabeling inputs, deleting history or changing the interpreter lies outside this guarantee.

## Transfer

[Primary trial](language_trial.py) uses seeds 200–211. Each starts with the V1 learned bank of eight axes from 16 C60 worlds, then four more C60 worlds to grow to at most 12. Each independent target receives four support worlds to reach at most 16 axes. A world contains 16 paired probes. The 16 test worlds for each target use separate seeds. No test updates. Grid, tree and irregular use the same existing K6/K10 construction, with no C60 edits. The 9216 trials include 310 missing and 1656 indistinguishable pairs. The denominator is 7250 readable pairs with different finite languages. This measures recognition, not prediction. Slot limits match among adapted arms. CPU, bytes and actual occupied slots differ.

Arm | Grid / 2601 | Tree / 1696 | Irregular / 2953 | Total | Lost vs original
---|---:|---:|---:|---:|---:
V1 original | 770 | 132 | 2370 | 3272 (45.13%) | 0
C60 growth only | 949 | 151 | 2442 | 3542 (48.86%) | 0
Projection additions only | 2360 | 1566 | 2653 | 6579 (90.74%) | 0
One level | 2318 | 1513 | 2660 | 6491 (89.53%) | 0
C60 grammar locked | 2360 | 1535 | 2575 | 6470 (89.24%) | 0
Growing grammar | 2334 | 1538 | 2614 | 6486 (89.46%) | 0

The locked arm can still add projection tests and compose existing productions. Growing the grammar adds 190 hits and misses 174 compared with that arm, and gains 272 but misses 365 compared with projection additions. These are differences between alternative extensions, not losses of inherited distinctions. The growing arm generated 56 production instances across 12 source fits and 73 additional instances in 27 of 36 target fits. All 36 final models used nested terms, 25 used depth three. Among 1299 target rechecks, 912 blind pairs were confirmed, 904 resolved on support. Per-arm candidate totals on target were 5590 for projections and 10400 for growth. No deployment conclusion follows.

[Stress test](language_shift.py) was designed after the primary results. Seeds 300–311 give 7323 eligible pairs. Apply a fresh injective renaming with disjoint range to both sides of every test. This deliberately breaks literal matching while preserving the branching structure. No translation key is given to the models. The structural witness set is checked exactly against the unrenamed inputs.

Arm | Ordinary | Renamed
---|---:|---:
Original | 3517 | 0
C60 growth only | 3766 | 1014
Projection additions | 6754 | 0
One level | 6624 | 2433
Locked | 6704 | 1931
Growing | 6538 | 3743

A separate replay of V1 seeds 100–111 keeps the union of the two V1 banks within 16 slots. It recovers all 178 former losses and retains all 6401 revised hits, yielding 6579/7368. This replay uses more storage than V1. It is independent of the coincidentally equal 6579 on the primary projection arm.

All support observations for growth and one test per world per arm go through the native shadow route. Every test verdict is checked against an independent evaluator using sets of tuples and bottom-up counting. The two experiments issue 14976 and 18432 native observation calls.

## Formal and empirical evidence

[Ten Lean results](../../../formal/KUOS/Architecture/KanshoLanguageV2.lean) extend KanshoBlindV1. They cover grammar admission, strict syntax growth, evaluation under stable semantics, retention across updates, capacity, threshold separation, deterministic No-Go, the single-existential boundary and conditional finite progress via Mandala inclusion. The type-level statement about a fold requires agreement on every existing operator. Strict gain is required for termination. The statements do not certify arbitrary Python execution or unconditional progress. The V1 retry bridge retains its localized groupoid and chart hypotheses. The native request gate is a separate implementation.

Source review on main 209472e391bf496f1a8257c1931d2e7f2e2a12e9 reused V1 and its Mandala, two-truths and DO dependencies. K7 join licensing governs occurrence of spelled words and WORLD v0.73 governs source selection. Neither gives conservative extension of a grammar of counting operators. No exhaustive novelty claim. No new axioms, altered foundations, quotient of witnesses, fixed phase gauge or authorization.

[Sandbox, independent Lean and MCP](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52636257901) checked Lean blob 9ad3ebd997ace90c5ec0d7057e6a1f8bef6a0b59 at dd875e59d922f2f52f57064ff8f48fdb8579b8fa. Closure size 2874. [Native trial replay](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52636865022). [Per-seed record](language_v2.json) includes the growing models, paired counts and digests of the full outputs. Replay rows list seed, environment, original, revised, recovered, union and slots.

```bash
python3 -m unittest research.minimal_core.kansho_release.{test_blind,test_blind_session,test_language}
python3 -m research.minimal_core.kansho_release.language_trial > language_trial.json
python3 -m research.minimal_core.kansho_release.language_shift > language_shift.json
sha256sum language_trial.json language_shift.json
```
