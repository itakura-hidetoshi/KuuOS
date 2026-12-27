# KuuOS / 空OS research roadmap

[Reviewed main `c085440078` · 27 December 2026 JST](https://github.com/itakura-hidetoshi/KuuOS/commit/c085440078a7cdad0d87000b69fd67fe565db51a) · [Overview](README.md) · [Research rules](AGENTS.md) · [Evidence and build](#7-integration-and-reproducibility)

**自分の観測方法を見直すとき、何を残し、どの判断を更新するか。**

空OSでは、観測の出所、局所的な判断の整合性、行為の権限を別々に記録します。今回の実験では、評価軸を一つ加えたときに新しく識別できる事例数が、軸を選ぶ手がかりになりました。規則を自動生成すること自体の利点は、まだ確認できていません。

This roadmap distinguishes mathematical results, measurements and proposed tests. A proof applies under its hypotheses. A measurement belongs to the recorded workload. The proposed tests below are research priorities, with no implied release date or deployment grant.

| Track | Result to build on | Next question |
| --- | --- | --- |
| [Strict Kuu](#1-strict-kuu-and-the-living-engi-cycle) | Source-aware agreement | Which evidence must survive revision? |
| [DO η](#2-dependent-origination) | Generator detection and commuting rotation defects | Can a single defect survive every available test? |
| [Qi and C60](#3-qi-and-c60) | Finite meshes, directed witnesses and six-line transport | Which local choices extend across overlaps? |
| [K14 and WORLD](#4-central-core-native-and-world) | Marginal coverage and local recovery | Does a new rule repay its cost on an unfamiliar stream? |
| [CodeAI](#5-codeai) and [VerifyOS](#6-verifyos) | Reuse and claim-bound checks | Which failures would lead to false acceptance? |

## 1. Strict Kuu and the Living Engi Cycle

**観測が一致しても、出所が一致するとは限りません。** Keep source records and the maps that produced observations. When the maps erase information, identify precisely which conclusions still follow. The [fourfold core](docs/KUOS_FOURFOLD_CORE_v0_1.md) guides the interpretation.

| Source | Established mathematical scope | Research direction |
| --- | --- | --- |
| [Kuu.Presentation](formal/Kuu/Presentation.lean) | Quiver, parallel-path relations, exact quotient criterion and unique observer descent. | Preserve original source and distinguish replacement from observational agreement. |
| [Kuu.Strict](formal/Kuu/Strict.lean) | Genuine functors and natural transformations, strict two-dimensional interchange and descent. | Extend typed comparisons without assuming global strict 3- or n-category coherence. |
| [ScopedGluing](formal/Kuu/LivingEngi/ScopedGluing.lean) | Exact ordinary-function gluing and overlap obstruction. | Additional explicit covers, relative data and obstruction criteria. |
| [SourceAwareOverlapDescentCriterion](formal/Kuu/LivingEngi/SourceAwareOverlapDescentCriterion.lean) | Source gluing iff observed gluing plus overlap-fiber faithfulness. | Quantify exactly which original data and history an observer loses. |
| [FrameTransport](formal/Kuu/LivingEngi/FrameTransport.lean) | Supplied frames give transport in the stated trivializable model. | Genuine non-flat and higher compatibility obligations. |
| [ConditionedBhava](formal/Kuu/LivingEngi/ConditionedBhava.lean) | Source-retaining snapshots and future-only revision. | Context changes and revision lineage. |
| [BirthAuthorization](formal/Kuu/LivingEngi/BirthAuthorization.lean) | Typed separation of generation, admission, authorization and effect evidence. | Composition without manufacturing authorization witnesses. |
| [HistoryFeedbackRepair](formal/Kuu/LivingEngi/HistoryFeedbackRepair.lean) | Finite history-sensitive kernel and scoped future repair. | Qualified learning and feedback in larger explicit models. |

Strict Kuu uses declared replacement independently of Gray evaluation, phase and charge. Check transitive dependencies when extending it. Earlier KUOS results retain their original hypotheses. The [public aggregate](formal/KuuOSFormal.lean) is canonical. [KuuOSStrict](formal/KuuOSStrict.lean) is an internal import aggregate. Public-root inclusion, source existence and dedicated module certification are distinct.

**Next test.** Compare two reports copied from a single source, two independent reports and two reports with missing provenance. Ask the same question in each case. Change one source and track which judgments require revision. Preserve the old evidence, any failed comparison and the reason for re-observation.

## 2. Dependent origination

**生成子で比較を識別できることと、すべての比較経路が一致することは別の命題です。** In the notation $\eta:C\to DO(C,W,J,H)$, $W$ specifies which arrows to invert, $J$ specifies covers on $C[W^{-1}]$, and $H$ stands for higher comparison data. The declarations give the precise data for each construction. Arrows outside the chosen localization may remain directed.

### From the groupoid case to arbitrary small sites

| Source | What it supplies |
| --- | --- |
| [v4](formal/KUOS/Architecture/DependentOriginationEtaV4.lean) and [v64](formal/KUOS/Architecture/DependentOriginationEtaV64.lean) | A one-way example exposes a variance obstruction. The groupoid construction supports comparison across compatible atlases. |
| [v118](formal/KUOS/Architecture/DependentOriginationEtaV118.lean), [v122](formal/KUOS/Architecture/DependentOriginationEtaV122.lean), [v125](formal/KUOS/Architecture/DependentOriginationEtaV125.lean) and [v126](formal/KUOS/Architecture/DependentOriginationEtaV126.lean) | The arbitrary-site construction proceeds through local Hom data and two extension steps. In v122, `glueParts` assembles compatible local arrows and `readGlobal` recovers their restrictions. |
| [v178](formal/KUOS/Architecture/DependentOriginationEtaV178.lean) and [v179](formal/KUOS/Architecture/DependentOriginationEtaV179.lean) | The tower and detection arguments leading to v180. Check the assumptions on transitions and the observation family before reusing the conclusions. |
| [v180 R3](formal/KUOS/Architecture/DependentOriginationEtaV180.lean) · [#4206](https://github.com/itakura-hidetoshi/KuuOS/pull/4206) · [verification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52104230567) | `evaluation180` uses Yoneda evaluation at the identity. `faithful180` detects equality of parallel modifications of the specified cocontinuous extensions on generator components. |

### What the universality statements quantify over

**Rotation defects.** An elementary change of bracketing can leave a loop of comparisons. `path180` establishes equivalence for the specified paths. `rotations180` and `commutator180` give commutation and identity of the commutator. A commuting family can contain nonidentity elements. `detect180` and `universal180` still assume that the identity arrows on the relevant source generator values have subsingleton automorphism types. Unconditional tricategorical universality remains open.

**Towers.** `limit180` restricts the required bijectivity of transition maps to pairs appearing on coherent cones. This gives a criterion for representation. General existence of bicategorical pseudolimits requires further work.

**Local evaluation tables.** [AxisDescent](research/minimal_core/kansho_release/AxisDescent.lean) applies v122 to a family of axes. [GrammarDescent](research/minimal_core/kansho_release/GrammarDescent.lean) adds partial readings. Under coverage and agreement, `readings` recovers unique values. With a prestack, two covers and a supplied encoding, `liftReadings` characterizes when those values admit a unique family of global arrows. The executable finite tables still need a verified encoding into this categorical setting.

### Next tests

1. At generator values with nontrivial identity automorphisms, either construct a surviving rotation defect or show that the particular construction forces it to vanish. Keep the commutator test as a separate assertion.
2. Build a concrete encoding for observation keys, restrictions and rule clauses. Test it against agreement, missing coverage and conflicting readings. Identify which equality is needed after transport.
3. For policy comparisons, vary access to past costs. The v180 bound $1+B(1-1/k)/2$ concerns a fixed indistinguishable class of $k$ candidates, a free initial draw, unit switching cost and no cost feedback. A feedback-driven observation policy has different information.

## 3. Qi and C60

**Kan系列と五行・周易系列は、それぞれ別の問題を扱っています。** A version on one line does not supersede results on the other. Five is the project’s family of higher witnesses. Keep endpoints, direction, noninvertibility and missing fillings visible under every change of representation.

### Directed witnesses and Kan comparison

- [Qi v7.103](formal/KUOS/Architecture/QiC60ManyOmegaV7_103.lean) and [v7.110](formal/KUOS/Architecture/QiC60RootPullbackV7_110.lean) connect higher diagrams to recovery of Five morphisms on fixed path slices. Recovery on components alone leaves higher mapping-space comparisons open.
- [Kan v7.150 R4](formal/KUOS/Architecture/QiC60KanV7_150.lean) · [#4203](https://github.com/itakura-hidetoshi/KuuOS/pull/4203) · [verification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52097238230). Finite rectangular meshes divide into triangle pairs. With compatible coordinates and the required face data, approximation fixes all four sides. Where the common tetrahedra exist, a patch can pass from the minimum function to the product while retaining the boundary. The termination argument counts unprocessed patches.
- **Next tests.** Derive compatible coordinates from arbitrary supports. Prove elimination of internal edges and vertices and classify terminal sphere words. Triviality of the winding kernel and the unconditional identification $\pi_2(X,o)\cong\mathbb Z$ remain open in this development. General Milnor comparison and complete Segal conditions also require separate proofs.

### Six-line observations and symmetry

[C60 v7.148 R6](formal/KUOS/Architecture/QiC60DihedralV7_148.lean) · [#4179](https://github.com/itakura-hidetoshi/KuuOS/pull/4179). The classification with order-20 symmetry gives 768 admissible parameter values and six attaining the sharp edge score of 40. These count parameters. Computing orbits requires an additional equivalence analysis. In the transport model with a symmetric graph reachable from the root, return around every loop characterizes the existence of compatible local frames.

**Next tests.** Finish the independent 56-edge search proof, including coverage of all branches and the reverse inclusion for the proposed representatives. Compare recovery with two failed faces and keep distinct readings separate. The order-20 optimum cannot settle the unrestricted count.

### Local observables and decision dependencies

[C60 Phase v22](formal/KUOS/Architecture/C60PhaseObservationV22.lean) tests the role of locality. The local two-sided defect is controlled by its value at the unit pair under the specified laws. `nonlocalExample` shows why the locality hypothesis matters. Test transport between charts without selecting a global phase origin.

[Two Truths DO v12](formal/KUOS/Architecture/TwoTruthsReobservationV12.lean) computes the least determining coordinates for a finite Boolean decision record and studies local convergence. Test whether a cheaper dependency analysis returns the same set or a provable upper bound. Preserve the witnesses showing why individual coordinates matter.

## 4. Central Core Native and WORLD

**本番実行資格はHOLDです。** [R64–R65](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json) records no execution permission or production activation. [R36](https://github.com/itakura-hidetoshi/KuuOS/pull/3742), [R37–R60](https://github.com/itakura-hidetoshi/KuuOS/pull/3753), [R61–R63](https://github.com/itakura-hidetoshi/KuuOS/pull/3755) and [R64–R65](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) document the earlier bounded native work. The K14 observation studies below do not grant external action.

### The eight-word experiment

同じ8語を保持しても、似た事例ばかりを識別する語を重ねると、見落とす事例が残ります。各語を選ぶたびに未識別の集合を更新し、次の語の利得を測り直します。

**Question.** With space for eight tests, how much does each word add? Let $C(S)$ be the cases distinguished by at least one selected word in $S$. The added coverage of word $x$ is

$$
\Delta(x\mid S)=|C(\{x\})\setminus C(S)|.
$$

[MarginalGrammar](research/minimal_core/kansho_release/MarginalGrammar.lean) proves the increment formula, the split into new and redundant hits, the zero-gain criterion and diminishing returns. These hold for a fixed collection of cases. Forecasting a future window requires an experiment.

[Implementation](research/minimal_core/kansho_release/marginal_grammar.py) · [#4205](https://github.com/itakura-hidetoshi/KuuOS/pull/4205) · [candidate and independent runs](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52102419388) · [recorded workflow](.github/workflows/kansho-marginal-grammar.yml)

| Design choice | Shared input | Feedback |
| --- | --- | --- |
| Training observations | Every method sees the same 64 cases per window. | In each group of four, read one of the first two cases. A hit selects the first case in the next group, a miss the second. |
| Evaluation | Test the previous window’s eight words on eligible cases. | Reserve the last two cases in each group for evaluation only. Each method acquires 4,096 training observations across the four runs. |
| Baseline → greedy | 4,052 → 6,988 of 14,774, **+19.87 percentage points** | 1,768 → 2,948 of 7,412, **+15.92 percentage points** |
| Generated tie-break | 6,986 hits, two fewer than greedy | 2,922 hits, 26 fewer than greedy |

The benchmark uses seeds 3211 and 3212, learning intervals 1 and 16, and 4,096 cycles per combination. It excludes the first window from scoring and counts readable pairs with a nonempty difference. Some conditions reuse the same observations across learning intervals. The independent runner checks reproducibility and contributes no extra samples.

**What changed.** The earlier [co-occurrence score](https://github.com/itakura-hidetoshi/KuuOS/pull/4202) rewarded words from rows with many differences and reached 2,793 hits on the shared input. Greedy selection reduced duplicate training hits from 14,558 to 4,092. In the generated grammar, a rule from one word to another requires both a shared witness and additional cases distinguished by the second word. Each window can create, revise or retire rules. The update algorithm remains fixed.

**What did not improve.** The generated rules changed 438 of 4,096 feedback acquisition choices relative to greedy. On held-out cases the difference was +11 for seed 3211 and −24 for seed 3212 at each learning interval. Keep greedy as the comparison baseline. The extra rule machinery has yet to show a consistent advantage.

### Local observers and joint choice

[ObserverFront](research/minimal_core/kansho_release/ObserverFront.lean) proves that a positive weighted minimum is Pareto efficient among the candidates. [AxisRules](research/minimal_core/kansho_release/AxisRules.lean) exhibits an efficient point that no positive weighted sum selects. It also gives a coordinate-bound test that recovers such points.

[GrammarDescent](research/minimal_core/kansho_release/GrammarDescent.lean) keeps each observer’s costs as separate coordinates. A jointly feasible candidate efficient for every observer is jointly efficient. The reverse proof uses a lifting condition on local improvements. In #4205, 61 candidate-window entries were jointly efficient outside the intersection of local fronts. Ties count separately. Discarding a candidate as soon as one observer rejects it can therefore lose a joint option.

The experiment schedules a delayed delivery, duplicates, a conflict and a stale generation inside one process. Logical splits and joins are distinct from a distributed deployment. [DO η v180](formal/KUOS/Architecture/DependentOriginationEtaV180.lean) studies recovery in a different model with fixed delay and aligned stable blocks. Actual network availability remains an input.

### Live execution and recovery

| Record | Finding | Boundary |
| --- | --- | --- |
| [Continuity #4190](https://github.com/itakura-hidetoshi/KuuOS/pull/4190) and [R65 diagnostic](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52081377293) | Observation and planning resumed after injected crashes. The separate 300-second CPU diagnostic completed on both runners. | The original 180-second whole-service qualification remains unresolved. |
| [#4192](https://github.com/itakura-hidetoshi/KuuOS/pull/4192), [#4194](https://github.com/itakura-hidetoshi/KuuOS/pull/4194), [#4196](https://github.com/itakura-hidetoshi/KuuOS/pull/4196) | A proposal can fit both CPU and wall estimates. A reserve survives a finite history of charges that fit the remaining allowance. Local probes can resume work after a hold. | Actual future costs can exceed forecasts. A proposal supplies no authority. |
| [#4198](https://github.com/itakura-hidetoshi/KuuOS/pull/4198) | With matched denial counts, adaptive policies recorded zero forecast overruns but waited longer to propose again. | The experiment fixed the number of refusals. |
| [#4201](https://github.com/itakura-hidetoshi/KuuOS/pull/4201) | With timed outages, the generated-weight arm averaged 2.768 ms from scheduled recovery to a new proposal, versus 3.248 ms for the prior arm. CPU totals were 61.392 s and 61.336 s respectively. | One seed, different timing design. Re-proposal and completion are distinct events. |

A finite total charge allowance cannot support unbounded charged work. [`renewNecessary`](research/minimal_core/kansho_release/MarginalGrammar.lean) states a necessary cumulative replenishment condition. The eight-slot refill simulation supplies its own replenishment. Energy attributable to the workload remains **NO_DATA**.

### Active inference, self-organization and memory

The [R85BZ research record](https://github.com/itakura-hidetoshi/KuuOS/commit/03d4890f36d5bf9ba8e2271cec1b259cf87e8b57) and [R85I-E3 preregistration](https://github.com/itakura-hidetoshi/KuuOS/commit/0e0ce6de622bfe1b93807addfbf593c8cd521388) document separate work on memory and inference. A proposed deletion needs a test in which the discarded evidence becomes relevant later. The [read-and-erase model](formal/KUOS/Architecture/DependentOriginationEtaV109.lean) supplies a small reference example.

### Next experiments

次の優先課題は、未知環境での再現性、規則を維持する費用、観察者を分けることで初めて得られる証拠の検証です。

These are proposed tests. They do not change the production gate.

1. **Coverage.** Compare greedy with exact optima on small finite windows. State the cardinality and cost assumptions for any approximation bound. Separate within-window coverage from next-window generalization.
2. **Grammar.** Compare fixed tie-breaking, generated rules and removal of low-use rules. Measure extra held-out hits, generation time and peak memory at the same retention budget.
3. **Observers.** Replay the same partitions with and without a split. Measure unique evidence contributed, joint options lost and reconstruction after retirement. Include disconnection and out-of-order recovery.
4. **Transfer.** Freeze the policies before introducing new seeds and unfamiliar worlds. Pair results by environment. Include failure cases and uncertainty across independent environments.
5. **Resources and permission.** Measure processor time, elapsed time, memory, communication and attributable energy separately. Test revocation during recovery. Keep correctness, autonomy, effectiveness, continuity, recovery, efficiency and authority visible as separate assessments.

## 5. CodeAI

Use the [prior-proof index](docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md) and [research rules](AGENTS.md) to find an existing theorem, compare its type and assumptions with the target, and isolate the remaining obligation. A failed search leaves novelty unresolved.

The [R117 R3 research record](https://github.com/itakura-hidetoshi/KuuOS/pull/3671) reports 967 audited declarations and 868 complete proof terms at `c32bb43ed7f5f7021f7a647e5f95b01b89c31115` ([run 46573750676](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46573750676)). This evidence covers that revision and scope.

**Next test.** Benchmark valid reuse, blocked routes with valid alternatives and insufficient evidence on held-out examples. Separate model inference, authored strategies and replay. Measure Lean-checked success, false exclusions, HOLD and computational cost.

## 6. VerifyOS

[The v0.17 checker](runtime/kuuos_verifyos_lean_egress_v0_17.py) binds selected claims to a question, signed evidence, Lean projection and publication replay. [v0.24 R2](research/verifyos_v024_integration/manifest.json) integrates synthetic diagnostics ([#3668](https://github.com/itakura-hidetoshi/KuuOS/pull/3668)). The [v0.25 local IPC candidate](https://github.com/itakura-hidetoshi/KuuOS/pull/3670) has a [separate test run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/46138832983). These results establish neither production interception nor general truth certification.

**Next test.** Change one element at a time in a replay fixture, including question, evidence, execution identity and freshness. Record false acceptance and false rejection. Keep private inputs and keys outside public fixtures.

## 7. Integration and reproducibility

- The [public build](README.md#reproduce-the-public-build) uses [KuuOSFormal](formal/KuuOSFormal.lean). Dedicated checks for files under `research/` have their own imports, data and workflows.
- For #4205, compare [validation `b4f750d20e`](https://github.com/itakura-hidetoshi/KuuOS/commit/b4f750d20ef2ca439a719ef88cb8d405d1bb8eae), [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52102426820), [publication `a80de6da8d`](https://github.com/itakura-hidetoshi/KuuOS/commit/a80de6da8da94fdff52663cd59f35f9cd7c9cd46) and the [publication audit](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52104347884). The four descent and Pareto theorems have a recorded dependency closure of 2,373 declarations. That count applies to those roots.
- For new work, retain the source revision, hypotheses, dependencies, counterexamples and failed attempts. Follow [AGENTS](AGENTS.md) and [GOVERNANCE](GOVERNANCE.md) for verification appropriate to the change. A documentation update has its own Governance record.

## 8. Cross-domain research

The separate [4d-mass-gap theorem branch](https://github.com/itakura-hidetoshi/4d-mass-gap/tree/formal/real-hilbert-uniform-coercive-strong-limit) provides a case study in proof reuse. Keep heat-bath time distinct from Euclidean time and a fixed-lattice statement distinct from a continuum result. The continuum Yang–Mills mass gap remains open.

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/c085440078a7cdad0d87000b69fd67fe565db51a/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/c085440078a7cdad0d87000b69fd67fe565db51a/ROADMAP.md) · [Publication and attribution](README.md#publication-and-attribution)

**Research, authorship and design — Hidetoshi Itakura (板倉英俊).** See [LICENSE](LICENSE).
