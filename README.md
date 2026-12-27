# KuuOS / 空OS

**何を観測すれば、いま区別できないものを区別できるか。**

空OSは、AIが観測から判断を組み立て、その判断を支える条件が変わったときに、何を問い直すべきかを研究するプロジェクトです。観察者自身が選ぶ評価軸や、軸を選ぶ規則も研究対象です。数理モデルをLean 4で検証し、隔離した実験環境で観測方法を比較しています。

**What can the next observation distinguish that the current ones cannot?**

KuuOS studies how an AI system can trace a judgment to its sources, combine local accounts and revise the way it observes. The project pairs categorical models and Lean 4 proofs with controlled experiments. The native core remains on **HOLD** for production execution.

[Research roadmap](ROADMAP.md) · [Experiments](#an-experiment-in-choosing-observations) · [Lean build](#reproduce-the-public-build) · [Core charter](docs/KUOS_CORE_CHARTER_v0_1.md) · [Governance](GOVERNANCE.md)

[Reviewed main `c085440078` · 27 December 2026 JST](https://github.com/itakura-hidetoshi/KuuOS/commit/c085440078a7cdad0d87000b69fd67fe565db51a)

## 空・縁起・二諦・中道

| 原理 | 空OSでの問い | Design principle |
| --- | --- | --- |
| **空 · Emptiness** | 自分のモデルを世界そのものと取り違えていないか。 | Keep every representation open to revision, including the system’s model of itself. |
| **縁起 · Dependent origination** | この判断は、誰のどの観測と、どの関係に支えられているか。 | Trace a judgment back to its sources, context and transformations. |
| **二諦 · Two truths** | 固定的な実体を置かずに、どの範囲でこの判断を使えるか。 | Use a model within its established scope while keeping its assumptions visible. |
| **中道 · Middle way** | 何を保留し、何を確かめ、どこまで進めるか。 | Preserve unresolved differences and continue where the evidence and authority suffice. |

The [fourfold core](docs/KUOS_FOURFOLD_CORE_v0_1.md) gives a philosophical interpretation of the project. Lean checks the mathematical statements with their declared assumptions. Experiments test how particular implementations behave.

## From observation to judgment

Suppose two reports agree. They may describe independent observations, or one may repeat the other. If both cite the same source, counting the reports twice exaggerates the evidence. If the citations are missing, independence remains an open question.

KuuOS keeps three questions separate.

1. **What does the observation preserve?** [Strict Kuu](formal/Kuu/Strict.lean) works with [paths and declared relations](formal/Kuu/Presentation.lean). A [source-aware criterion](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) identifies the additional faithfulness needed to recover agreement of sources from agreement of observations.
2. **Can the local reports be combined?** [DO η](ROADMAP.md#2-dependent-origination) studies extension from contexts to compatible local data. A missing report calls for more evidence. Conflicting values on the same overlap supply an obstruction worth preserving.
3. **What would another observation add?** Once a test already distinguishes a pair, a second test on that same pair adds no new coverage. It may still matter for another pair or for another purpose, such as recovery after failure.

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

## What is on main?

DO ηでは生成子から変換の一致を判定する条件を、Qiでは高次の証拠や経路を保つ条件を研究しています。観照（K14）では、観測の仕方を変えたときに判断がどう変わるかを実験しています。

| Research track | What the result establishes | What remains open |
| --- | --- | --- |
| [DO η v180 R3](formal/KUOS/Architecture/DependentOriginationEtaV180.lean) · [#4206](https://github.com/itakura-hidetoshi/KuuOS/pull/4206) | Generator components detect parallel modifications of the specified cocontinuous extensions. The elementary rotation defects commute. | Commuting defects may still be nontrivial. The general tricategorical claim remains open. |
| [Qi Kan v7.150 R4](formal/KUOS/Architecture/QiC60KanV7_150.lean) · [#4203](https://github.com/itakura-hidetoshi/KuuOS/pull/4203) | Finite meshes support boundary-preserving approximation and patch reduction under compatibility and common-tetrahedron hypotheses. | General coordinate selection, elimination of internal edges and unconditional identification of $\pi_2$. |
| [C60 · 五行・周易 v7.148 R6](formal/KUOS/Architecture/QiC60DihedralV7_148.lean) · [#4179](https://github.com/itakura-hidetoshi/KuuOS/pull/4179) | The order-20 symmetry class has a sharp edge score of 40. The six-line transport model detects obstructions around loops. | The separate 56-edge search still needs a complete proof of exhaustiveness. |
| [K14 · 観照](research/minimal_core/kansho_release/) · [#4205](https://github.com/itakura-hidetoshi/KuuOS/pull/4205) | A partial observation table can lift to a unique family of global arrows under coverage, agreement and compatibility of the supplied encoding. | Connecting the entire running system to that encoding and testing transfer to unfamiliar environments. |

The Kan and six-line investigations have separate version sequences. The [roadmap](ROADMAP.md) traces their dependencies and describes how to challenge these claims.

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

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/c085440078a7cdad0d87000b69fd67fe565db51a/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/c085440078a7cdad0d87000b69fd67fe565db51a/ROADMAP.md)
