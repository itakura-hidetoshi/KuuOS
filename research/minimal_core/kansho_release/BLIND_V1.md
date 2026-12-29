# 観照と包摂による観測軸の生成

2026-12-30 JST · 研究用の中枢核 · 本番実行は HOLD

C60 の経路を、通過する各地点で選べる次の枝の数の列として読む。手元の観測軸で区別できない二例について、読み直した経路の集合に差があれば盲点の証人になる。すべての読みが一致した場合は保留する。ここでいう盲点はこの観測範囲に限る。

たとえば格子の seed 104 では、長さ4の列の後ろ2項を残す規則を使い、末尾が (2,3), (3,1), (3,2), (2,2) かを問う4軸を採用した。新規規則は3件。別の試験216組では固定時76組から174組へ増えたが、以前に識別できた12組を失った。

## Mechanism and limits

[Observer](blind.py) receives word sets from the existing K10 nonbacktracking simulator on K6 physical incidence. For each word unique to one side, compare it to every same-width rival. Synthesize inclusion-minimal nonempty proper position sets meeting all difference sets. A rule maps any new word of that width to a projected membership test. A concrete axis adds the observed value. Reject collisions and fall back to exact words. Vote once per blind pair per rule, retain up to four rules, then greedily cover residual pairs with at most eight axes. No fixed global phase frame, quotient, modified geometry, LLM, network or fitted external scorer. The projection language, search operator and budget remain human-specified. Lengths 2–4 keep subset search small.

[Session](blind_session.py) calls the existing native v0.22 shadow observation route and v0.21 belief state. A readable unknown may request one independent recursive re-reading per indexed episode. Only a confirmed distinction missed by the bank feeds blind synthesis. Keep successful examples for retention. Matching full readings and missing data stay unresolved. The batch controller holds on ties with the incumbent, otherwise refits the best rule strategy by leave-one-support-world-out coverage. It can lose old distinctions after replacement. Session keys are spent within one process, with no persistent service or deployment. No request grants authority.

## Experiments

Each seed uses 16 C60 worlds of 16 paired probes for warmup and source learning. For each of grid, tree and irregular graph, allow zero or four separate support worlds, freeze the bank, and test on 16 new worlds. Streams have distinct seed ranges. Compare the iterative generator against the recursive reference. The score counts pairs separated by a retained membership witness among readable pairs with distinct depth-limited languages. It measures transfer of distinctions, with access to those languages, not forecasting accuracy. Full readings for candidate discovery cost extra. Axis slots match across arms, CPU and memory do not.

Arm | Frozen / 7264 | Adapted / 7264 | Follow-up / 7368
---|---:|---:|---:
frequency | 577 (7.94%) | 3233 (44.51%) | 3376 (45.82%)
select | 1031 (14.19%) | 1006 (13.85%) | 942 (12.79%)
exact | 1091 (15.02%) | 4256 (58.59%) | 4349 (59.03%)
fixed | 4864 (66.96%) | 6219 (85.61%) | 6331 (85.93%)
reuse | 3893 (53.59%) | 6296 (86.67%) | 6398 (86.83%)
learn | 3893 (53.59%) | 6223 (85.67%) | 6308 (85.61%)
guard | — | — | 6401 (86.88%)

Frequency orders exact tests by separating count. Select restricts greedy choice to 48 warmup candidates. Exact can mint any observed whole word. Fixed adds last-position projections. Reuse instantiates C60 rules on support. Learn derives new rules on support. Reuse and learn share the frozen model. Guard adds support-based revision after seeing the primary results. Primary seeds 0–11, follow-up seeds 100–111. Each study has 9216 test pairs shared across methods. Missing and indistinguishable counts are 279 and 1673, then 284 and 1564. The native route checks one preselected test per world per arm, and a separate matcher checks the verdict for every test. Results are paired descriptive counts with repeated graph structures.

### Native request replay

On the same follow-up split, run all 2304 support observations through the kernel. Of 1348 extra requests, 967 confirm a blind distinction and 381 remain unresolved. The 36 choices are 15 fixed, 10 reuse, 4 learn, 7 hold. Learn introduces 13 rule instances relative to the respective source banks. Native replay reproduces guard coverage. This replay uses the same tests and adds no independent samples.

Environment | Frozen learned bank | Guard | Newly separated | Lost
---|---:|---:|---:|---:
Grid | 969/2599 | 2338/2599 | 1442 | 73
Tree | 88/1789 | 1624/1789 | 1541 | 5
Irregular | 2433/2980 | 2439/2980 | 106 | 100

Guard gains 394 and loses 391 against rule reuse. The three-pair net difference gives no convincing advantage. Fixed beats learned rules in the primary frozen trial. Adaptive performance includes support information. Do not infer general superiority, unrestricted self-programming or benefit after charging observation costs.

## Proof boundary

[Lean](../../../formal/KUOS/Architecture/KanshoBlindV1.lean) proves nine results. Equal readings defeat every deterministic postprocessor. The existing halfObstruction supplies a concrete dynamics counterexample. A separating test is new relative to a colliding bank. Projected separation requires avoiding all rival collisions. Mandala inclusion gives a cardinal bound and excludes traps when the finite residual shrinks monotonically with strict gain. TwoTruthsReobservationV5.etaRetry transports the spent-retry prohibition through presentation and recovery under its groupoid and chart hypotheses. No unconditional progress for arbitrary data, no proof of Python equivalence, no general tricategorical claim.

Source review on main d3d70a15bae85d160a76bd3551bb62000e75c46f included MandalaInclusionV1, TwoTruthsReobservationV5, DO η v212, Kan v7.179, MarginalGrammar and K6/K10. The last two formal families on observation kernels and selector obstructions have specialized domains. We use direct deterministic indistinguishability here. Existing observational marginal coverage motivates the Python greedy step. No claim of exhaustive recall or formal import of isolated K14 modules.

[Sandbox, independent Lean and MCP](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52631820447) checked blob 0f98851b9ec2bc90cd23ae74ef85edcf0df2c05c on validation 2475e1189923e080c38a0ee9b1d07accef4c9931. Closure 4978. [Paired replay](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52632598670) and [native replay](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52632869374) reproduced the local SHA-256 values in [the record](blind_v1.json). The record retains per-seed summaries and native models. Hashes refer to the full JSON output including its terminal newline.

Run at repository root with Python 3.12 and assertions enabled.

```sh
python3 -m unittest research.minimal_core.kansho_release.test_blind research.minimal_core.kansho_release.test_blind_session
python3 -m research.minimal_core.kansho_release.blind_trial > primary.json
python3 -m research.minimal_core.kansho_release.blind_trial --followup > followup.json
python3 -m research.minimal_core.kansho_release.blind_native > native.json
sha256sum primary.json followup.json native.json
```
