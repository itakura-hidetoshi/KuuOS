# KuuOS / 空OS

**AIは、自分の判断が何に依存しているかを確かめ、条件が変わったときに判断の仕方まで見直せるか。**

空OSは、空・縁起・二諦・中道をAIの設計に生かす研究プロジェクトです。観測から判断に至る経路を残し、複数の見方がどこで両立し、どこで食い違うかを調べます。AI自身が選んだ観測方法や評価基準も検討の対象です。

KuuOS studies how an AI can trace a judgment to its sources, combine local accounts and revise its own way of observing. Lean 4 checks mathematical claims under explicit hypotheses. Controlled experiments measure the behavior of particular implementations. **Production execution of the native core remains on HOLD.**

[研究計画 / Roadmap](ROADMAP.md) · [Results](#what-is-on-main) · [Experiments](#an-experiment-in-choosing-observations) · [Lean build](#reproduce-the-public-build) · [Governance](GOVERNANCE.md)

[Reviewed main `5ed396cfea` · 29 December 2026 JST](https://github.com/itakura-hidetoshi/KuuOS/commit/5ed396cfeaf531419dc4f2e513f449170d7264ff)

## 空・縁起・二諦・中道

| 原理 | 空OSでの問い | Design principle |
| --- | --- | --- |
| **空 · Emptiness** | 自分のモデルを世界そのものと取り違えていないか。 | Keep every representation open to revision, including the system’s model of itself. |
| **縁起 · Dependent origination** | この判断は、誰のどの観測と、どの関係に支えられているか。 | Trace a judgment back to its sources, context and transformations. |
| **二諦 · Two truths** | 固定的な実体を置かずに、どの範囲でこの判断を使えるか。 | Use a model within its established scope while keeping its assumptions visible. |
| **中道 · Middle way** | 何を保留し、何を確かめ、どこまで進めるか。 | Preserve unresolved differences and continue where the evidence and authority suffice. |

The [core charter](docs/KUOS_CORE_CHARTER_v0_1.md) describes the project’s commitments. The [fourfold core](docs/KUOS_FOURFOLD_CORE_v0_1.md) gives a philosophical interpretation of the project. Lean checks the mathematical statements with their declared assumptions. Experiments test how particular implementations behave.

## From observation to judgment

二つの報告が一致していても、同じ記録の転載なら独立した裏付けは一つです。出所が分からない間は、独立性の判断を保留します。あとから一方の出所が訂正されたとき、どの結論を再検討すればよいでしょうか。

| 問い | How KuuOS approaches it |
| --- | --- |
| **縁起**　何を根拠に判断したか | Keep the source, context and path of each report. [Agreement of observations](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) recovers agreement of sources under a faithfulness condition. |
| **観照**　何を見落とす観測方法だったか | Inspect the test itself. A source identifier might separate two cases that the text alone cannot distinguish. [K14](ROADMAP.md#4-central-core-native-and-world) measures the value of adding a test. |
| **包摂**　違いを残して何を一緒に扱えるか | Retain distinct histories and conflicts. Check whether [local accounts agree on overlaps](ROADMAP.md#2-dependent-origination) and record any obstruction to combining them. |
| **二諦と行為**　何を再利用し、何を保留するか | Reuse supported conclusions within scope. Reobserve missing evidence, retain counterexamples and check action permissions separately. |

### A small example of inclusion

五行と六十四卦を局所的に番号付けすると、整数を5と64で割った余りの組で、320通りの座標を一巡できます。ところが **2と322** は同じ座標でも、半分にした **1と161** は異なる座標になります。次の変化を判断するには、元の数や履歴が必要な場合があります。

This example separates three questions. Can we represent every state? Can the representation predict the next step? Does every starting point reach the target? [Mandala inclusion](ROADMAP.md#mandala-inclusion) gives three equivalent tests for the last question.

## What is on main?

| Track | Established scope | Open question |
| --- | --- | --- |
| [DO η](ROADMAP.md#2-dependent-origination) · [v212 R2](formal/KUOS/Architecture/DependentOriginationEtaV212.lean) | On a fixed site, restriction and extension give a bicategorical equivalence under the stated hypotheses. For changing sites, v212 characterizes pentagon coherence by a bound on joint observations. | Can we derive that bound for general changes or exhibit a surviving defect? |
| [Qi Kan v7.179 R2](formal/KUOS/Architecture/QiC60KanV7_179.lean) | A finite Boolean model identifies indispensable observations. Compatible local choices assemble. A failing plan can sometimes be repaired at one point. | Does every normalized pair of opposite tracks admit a suitable plan? |
| [C60 · 五行・周易](ROADMAP.md#six-line-observations-and-symmetry) | A six-line representation links oriented faces to changes of state. With symmetry of order 20 the sharp single-line edge score is 40. | Can Lean verify every branch of the separate 56-edge search? |
| [包摂 / Inclusion](formal/KUOS/Architecture/MandalaInclusionV1.lean) | For a total deterministic map, universal finite reachability is equivalent to absence of an outside trap and to existence of a decreasing natural rank. | Which concrete systems supply a rank independently of the desired conclusion? |
| [観照 / K14](research/minimal_core/kansho_release/) | Experiments compare observation choices under a fixed budget. | Can a new rule improve performance on unfamiliar inputs after accounting for its cost? |

固定サイトでの双圏同値と、サイト変更を重ねた場合の三圏的普遍性は異なる主張です。後者の一般形は未解決です。Kan系列と五行・周易系列は独立に進みます。

## An experiment in choosing observations

**観照の比較実験では、すでに選んだ評価軸では識別できない事例を、次の軸が何件新たに識別できるかを測りました。** 8語を選ぶ条件で、追加識別利得を使うと次区間の識別率が上がりました。同点の選択に生成文法を加えた効果は確認できませんでした。

Here a “word” is a feature of a C60 observation. A test word distinguishes a pair when it occurs on exactly one side. In each 64-case window the system selects eight words for the **next** window. The greedy method picks the word that covers the most cases still uncovered, then updates the uncovered set before the next pick.

| Selection rule | Shared input, 14,774 eligible cases | Feedback, 7,412 held-out cases |
| --- | ---: | ---: |
| Most frequent words | 4,052 (27.43%) | 1,768 (23.85%) |
| Co-occurrence score from [#4202](https://github.com/itakura-hidetoshi/KuuOS/pull/4202) | 2,793 (18.90%) | Unmeasured |
| Greedy marginal coverage | **6,988 (47.30%)** | **2,948 (39.77%)** |
| Marginal coverage with generated tie-break rules | 6,986 (47.29%) | 2,922 (39.42%) |

In the feedback experiment each method chooses which examples to read next. All methods face the same held-out tests. The two columns have different denominators. Compare methods **within** a column. The runs use two seeds and two learning intervals with repeated inputs. The rates describe this benchmark only. They give no estimate of general AI accuracy or production readiness.

[Experiment and limitations](ROADMAP.md#the-eight-word-experiment) · [Implementation](research/minimal_core/kansho_release/marginal_grammar.py) · [Lean model](research/minimal_core/kansho_release/MarginalGrammar.lean) · [#4205](https://github.com/itakura-hidetoshi/KuuOS/pull/4205) · [Independent checks](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52102419388)

## From observation to action

**Preference ⇏ Descent ⇏ Authority.** Selecting a plan, establishing compatibility and granting permission are three separate decisions. A grant can expire while the supporting evidence remains valid.

| Component | Responsibility |
| --- | --- |
| ObserveOS | Context-bound observations and actual effects, including uncertainty. |
| MemoryOS / Plural / Wa | Evidence, distinct presentations, provenance and history. |
| BeliefOS / DecisionOS | Conditional belief revision and preference among candidates. |
| VerifyOS / PlanOS | Evidence checks, typed plans, prerequisites and blockers. |
| ActOS | Separately authorized, scoped action. |
| ReflectionOS / ExplanationOS | Re-observation, reasons, disagreement and correction. |
| LearnOS / Self-EvolutionOS | History-sensitive future-only learning and separately admitted revisions. |
| WORLD / RuntimeGovernance | World interfaces, bounded self-organization, checkpoints and lifecycle governance. |
| CodeAI | Prior-proof recall, typed application, obstruction-aware repair and independent Lean verification. |

Implementation maturity varies across these components. See the formal [PlanOS grant](formal/KUOS/PlanOS/ExternalCommitAuthorizationGrantV0_45.lean), [ObserveOS receipt](formal/KUOS/ObserveOS/WorldHostEffectObservationReceiptV0_4.lean) and [WORLD supervisor](formal/KUOS/WORLD/KuuOSBoundedSelfOrganizationSupervisorV0_78.lean).

### KuuOS Central Core Native / 空OS中枢核

**本番実行資格は保留中です。** 観測・再計画・復旧を隔離環境で検査しています。実行権限の付与や本番への切り替えは行っていません。

観照K14以降の研究は[中枢核の研究ブランチ](https://github.com/itakura-hidetoshi/KuuOS/tree/research/minimal-core-v9-r17-native-cycle-20261208/research/minimal_core/integration)で進めます。正式公開先は `main` です。The two branches carry different evidence. See the [research routing instructions](research/minimal_core/AGENTS.md) before reusing an implementation.

The [R64–R65 manifest](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json) records `HOLD` and `production_activation: false`. The [observation and recovery experiments](ROADMAP.md#4-central-core-native-and-world) measure specific workloads. They leave the original whole-service qualification in force. In particular, a longer diagnostic run cannot certify a shorter CPU budget.

### One application of the core principles

A reset sends both 0 and 1 to 0. The resulting bit answers a question about the present. Recovering the earlier bit requires another record. The [read-and-erase model](formal/KUOS/Architecture/DependentOriginationEtaV109.lean) asks which histories an intervention makes indistinguishable.

## Research tools and applications

- [CodeAI](ROADMAP.md#5-codeai) uses prior-proof recall, type comparison and independent checking to support proof reuse.
- [VerifyOS](ROADMAP.md#6-verifyos) checks claims against scoped records. Synthetic trials do not establish production interception or the truth of external statements.
- [4d-mass-gap](ROADMAP.md#8-cross-domain-research) is a separate mathematical application of evidence tracking and proof reuse.

## Reproduce the public build

- Lean uses `leanprover/lean4:v4.30.0-rc2` ([toolchain](lean-toolchain)).
- mathlib is pinned to `5450b53e5ddc75d46418fabb605edbf36bd0beb6` ([manifest](lake-manifest.json)).
- [KuuOSFormal](formal/KuuOSFormal.lean) is the canonical public aggregate. [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate.
- No new axioms, `sorry`, `admit` or `native_decide` in new proofs. Preserve original statements, assumptions, source lineage and prior counterevidence.

```bash
lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build KuuOSFormal
```

For the K14 results above, consult the [dedicated workflow](.github/workflows/kansho-marginal-grammar.yml) and its [recorded run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52102419388). The public aggregate and the research checks under `research/` have different scopes. The recorded run pins its base and uses isolated Linux workers.

[Contributing](CONTRIBUTING.md) · [Research rules](AGENTS.md) · [Governance](GOVERNANCE.md) · [Open research questions](ROADMAP.md)

## Publication and attribution

**Itakura, Hidetoshi.** *KuuOS: Beyond Hallucination Mitigation — Lean-checked foundations for evidence-governed AI, with an ongoing Yang–Mills mass gap case study.* Zenodo preprint v1.2, 25 November 2026. [Record](https://zenodo.org/records/24521959) · [Reported DOI: 10.5281/zenodo.24521959](https://doi.org/10.5281/zenodo.24521959).

Bibliographic details follow the recorded project citation. Live Zenodo metadata was not rechecked for this revision. Later results are not attributed retrospectively to the preprint.

**Research, authorship and design — Hidetoshi Itakura (板倉英俊).** Copyright and licensing follow the relevant notices and [LICENSE](LICENSE) (Apache License 2.0).

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/5ed396cfeaf531419dc4f2e513f449170d7264ff/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/5ed396cfeaf531419dc4f2e513f449170d7264ff/ROADMAP.md)
