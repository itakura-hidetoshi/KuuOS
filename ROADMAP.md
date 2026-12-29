# KuuOS / 空OS research roadmap

[Reviewed main `5ed396cfea` · 29 December 2026 JST](https://github.com/itakura-hidetoshi/KuuOS/commit/5ed396cfeaf531419dc4f2e513f449170d7264ff) · [Overview](README.md) · [Research rules](AGENTS.md) · [Evidence and build](#7-integration-and-reproducibility)

**何が変わっても再利用できる知識は何か。何が変われば、観測方法から見直す必要があるか。**

この研究計画では、空・縁起・二諦・中道を出発点に、局所的な観測を合わせる条件、変更の経路に残る差異、観測方法を選び直す費用を調べます。以下の優先課題は研究提案です。数理的な証明、有限探索、実装の計測、本番の実行資格を区別します。

| Priority | What we can test now | Evidence needed next |
| --- | --- | --- |
| [DO η](#2-dependent-origination) | A pentagon defect can be tested through joint observations on the same group. | Derive the one-state bound for actual minimal failures, or construct a compatible change exhibiting a nonidentity defect. |
| [Inclusion](#mandala-inclusion) | Characterize finite reachability with an invariant trap or a decreasing rank. | Specify the transition and target, then construct an independent rank or an outside trap. |
| [Qi and C60](#3-qi-and-c60) | Distinguish information lost by observation from a failure of the underlying geometry. | Construct compatible local repairs in the Kan model and check the remaining six-line search branches separately. |
| [K14 and WORLD](#4-central-core-native-and-world) | Measure the extra distinctions obtained by one more observation. | Compare frozen and adaptive observers on unfamiliar streams with matched budgets. |
| [Strict Kuu](#1-strict-kuu-and-the-living-engi-cycle) · [CodeAI](#5-codeai) · [VerifyOS](#6-verifyos) | Recover the source and hypotheses behind a decision. | Test conflicting sources, missing evidence and invalid reuse across contexts. |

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

### Mandala inclusion

**包摂には、異なる記述を共存させる設計上の問いと、すべての経路が目標へ届くかという数学的な問いがあります。** The [inclusion gate](docs/MANDALA_INCLUSION_GATE_v0_1.md) retains scope, provenance, boundaries and obstructions. The [orbit supplement](docs/MANDALA_INCLUSION_GATE_ORBIT_v0_2.md) specifies the second question.

For a total deterministic map $T:X\to X$ and target $C$, [`inclusionIff`](formal/KUOS/Architecture/MandalaInclusionV1.lean) proves the equivalence of three statements.

1. Every start reaches $C$ in finitely many steps, including zero.
2. No nonempty subset of $X\setminus C$ is closed under $T$.
3. A natural-valued rank strictly decreases at every step starting outside $C$.

[`boundedHit` and `localCoverage` · #4272](https://github.com/itakura-hidetoshi/KuuOS/pull/4272) give a bound from a rank and a separate coordinate result. After choosing a local phase frame and six-line ordering, each pair of residues modulo 5 and 64 occurs once per 320 consecutive integers. The example `halfObstruction` in the [README](README.md#a-small-example-of-inclusion) explains why equal readings do not determine the next reading.

**次の課題**　探索が止まった地点に欠陥が残る場合があります。実際の還元規則について、欠陥が残り続ける集合を排除できるかを調べます。For a proposed defect reduction, show that a step preserves the evidence needed to recover the original conclusion. A first hitting time defined using the desired result would be circular. Staying in the target also requires forward invariance.

## 2. Dependent origination

**生成子で比較を識別できることと、すべての比較経路が一致することは別の命題です。** In the notation $\eta:C\to DO(C,W,J,H)$, $W$ specifies which arrows to invert, $J$ specifies covers on $C[W^{-1}]$, and $H$ stands for higher comparison data. The declarations give the precise data for each construction. Arrows outside the chosen localization may remain directed.

### From the groupoid case to arbitrary small sites

| Source | What it supplies |
| --- | --- |
| [v4](formal/KUOS/Architecture/DependentOriginationEtaV4.lean) and [v64](formal/KUOS/Architecture/DependentOriginationEtaV64.lean) | A one-way example exposes a variance obstruction. The groupoid construction supports comparison across compatible atlases. |
| [v118](formal/KUOS/Architecture/DependentOriginationEtaV118.lean), [v122](formal/KUOS/Architecture/DependentOriginationEtaV122.lean), [v125](formal/KUOS/Architecture/DependentOriginationEtaV125.lean) and [v126](formal/KUOS/Architecture/DependentOriginationEtaV126.lean) | The arbitrary-site construction proceeds through local Hom data and two extension steps. In v122, `glueParts` assembles compatible local arrows and `readGlobal` recovers their restrictions. |
| [v141](formal/KUOS/Architecture/DependentOriginationEtaV141.lean) · [v142](formal/KUOS/Architecture/DependentOriginationEtaV142.lean) · [v143](formal/KUOS/Architecture/DependentOriginationEtaV143.lean) | On a fixed site, `coherentUniversal` supplies restriction, its inverse and comparison data given the required weights. `completeUniversal` uses small cocompleteness. For Cat-valued inputs before localization, `rawUniversal` characterizes existence of an extension up to equivalence. |
| [v178](formal/KUOS/Architecture/DependentOriginationEtaV178.lean) and [v179](formal/KUOS/Architecture/DependentOriginationEtaV179.lean) | The tower and detection arguments leading to v180. Check the assumptions on transitions and the observation family before reusing the conclusions. |
| [v180 R3](formal/KUOS/Architecture/DependentOriginationEtaV180.lean) · [#4206](https://github.com/itakura-hidetoshi/KuuOS/pull/4206) · [verification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52104230567) | `evaluation180` uses Yoneda evaluation at the identity. `faithful180` detects equality of parallel modifications of the specified cocontinuous extensions on generator components. |
| [v190](formal/KUOS/Architecture/DependentOriginationEtaV190.lean) | `pent190` and `group190` relate the pentagon, vanishing of actual defects and triviality of the corresponding rotation groups. |
| [v207](formal/KUOS/Architecture/DependentOriginationEtaV207.lean) · [v208](formal/KUOS/Architecture/DependentOriginationEtaV208.lean) | For Cat-valued changes on small cofiltered categories with the nonempty-sieve topology, common refinements supply the required comparisons. In more general targets a nontrivial central family can obstruct rigid detection. Failure of this test alone does not exhibit a pentagon defect. |
| [v212 R2](formal/KUOS/Architecture/DependentOriginationEtaV212.lean) · [#4274](https://github.com/itakura-hidetoshi/KuuOS/pull/4274) · [checks](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52443208231) | Each bit tests membership in a kernel on one joint group. Two probes give independent bits exactly when their kernels are incomparable. Repeated readings of one anchor show why a shortest failure alone cannot force many independent bits. |

### What the universality statements quantify over

**固定サイトでは、許容される文脈系を余連続な拡張から復元できます。** This bicategorical result allows noninvertible site arrows. The next question concerns compatible changes of site. With four composable changes, two ways of moving between the same bracketings must give the same comparison. Rebracketing preserves the order of the changes.

**五角形欠陥は実際の比較経路のずれです。** A commuting family can contain nonidentity elements. Conversely, an undetected automorphism need not be an actual defect. In v208, `pent208` separates four-step cases from propagation using square and cube witnesses on shorter intervals. In v212, `pent212` identifies coherence with `descent212`, a one-state bound for a specified anchored family under the shorter-observation hypothesis. **The general bound and unrestricted tricategorical equivalence remain open.**

**研究の焦点**　[DO η と包摂の接続案 #4276](https://github.com/itakura-hidetoshi/KuuOS/pull/4276) では、より短い区間へ移る探索が停止することと、停止点で欠陥が消えることを分けて検査します。This proposal postdates the reviewed snapshot. Its proof status is tracked on the linked PR.

**Towers.** `limit180` restricts the required bijectivity of transition maps to pairs appearing on coherent cones. This gives a criterion for representation. General existence of bicategorical pseudolimits requires further work.

**Local evaluation tables.** [AxisDescent](research/minimal_core/kansho_release/AxisDescent.lean) applies v122 to a family of axes. [GrammarDescent](research/minimal_core/kansho_release/GrammarDescent.lean) adds partial readings. Under coverage and agreement, `readings` recovers unique values. With a prestack, two covers and a supplied encoding, `liftReadings` characterizes when those values admit a unique family of global arrows. The executable finite tables still need a verified encoding into this categorical setting.

### Next tests

1. Derive restrictions on the admissible observations from the same diagram used to produce a shortest defect. Compare lower and upper bounds on that same domain. A conditional 30-bit bound does not guarantee 30 independent tests.
2. Build a concrete encoding for observation keys, restrictions and rule clauses. Test it against agreement, missing coverage and conflicting readings. Identify which equality is needed after transport.
3. For policy comparisons, vary access to past costs. The v180 bound $1+B(1-1/k)/2$ concerns a fixed indistinguishable class of $k$ candidates, a free initial draw, unit switching cost and no cost feedback. A feedback-driven observation policy has different information.

## 3. Qi and C60

**Kan系列と五行・周易系列は、それぞれ別の問題を扱っています。** A version on one line does not supersede results on the other. Five is the project’s family of higher witnesses. Keep endpoints, direction, noninvertibility and missing fillings visible under every change of representation.

### Directed witnesses and Kan comparison

- [Qi v7.103](formal/KUOS/Architecture/QiC60ManyOmegaV7_103.lean) and [v7.110](formal/KUOS/Architecture/QiC60RootPullbackV7_110.lean) connect higher diagrams to recovery of Five morphisms on fixed path slices. Recovery on components alone leaves higher mapping-space comparisons open.
- [Kan v7.150 R4](formal/KUOS/Architecture/QiC60KanV7_150.lean) · [#4203](https://github.com/itakura-hidetoshi/KuuOS/pull/4203) · [verification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52097238230). Finite rectangular meshes divide into triangle pairs. With compatible coordinates and the required face data, approximation fixes all four sides. Where the common tetrahedra exist, a patch can pass from the minimum function to the product while retaining the boundary. The termination argument counts unprocessed patches.
- [Kan v7.179 R2](formal/KUOS/Architecture/QiC60KanV7_179.lean) · [#4273](https://github.com/itakura-hidetoshi/KuuOS/pull/4273). In a finite Boolean family, removing an indispensable bit can prevent recovery. A local repair preserves disjoint readings. Compatible local choices assemble. The constant-loop example has a failing test plan that a single pivot change repairs.
- **次の判定点**　任意の試験計画が成功するという主張には反例があります。各対象に適した計画が少なくとも一つあるかを調べます。Construct such a plan for every normalized pair of opposite tracks. The winding kernel, the unconditional identification of $\pi_2$ with $\mathbb Z$, the general Milnor comparison and complete Segal conditions remain open.

### Six-line observations and symmetry

[Local four-image data](formal/KUOS/Architecture/QiC60ZhouyiV7_140.lean) can share one binary reading to form a trigram. Two trigrams give six lines. A separate construction uses the 12 pentagons and 20 hexagons with two orientations per face. Choosing a correspondence with 64 hexagrams does not fix a canonical numbering or a global five-phase origin.

[C60 v7.148 R6](formal/KUOS/Architecture/QiC60DihedralV7_148.lean) · [#4179](https://github.com/itakura-hidetoshi/KuuOS/pull/4179). The classification with order-20 symmetry gives 768 admissible parameter values and six attaining the sharp edge score of 40. These count parameters. Computing orbits requires an additional equivalence analysis. In the transport model with a symmetric graph reachable from the root, return around every loop characterizes the existence of compatible local frames.

[Known 56-edge layouts](formal/KUOS/Architecture/QiC60ConcordanceV7_145.lean) occupy nine orbits totaling 23,500,800 placements. [The symmetry bound](formal/KUOS/Architecture/QiC60CatalogueV7_147.lean) concerns the largest compatible subgroup. The unrestricted 56-edge search and the order-20 optimum answer different questions.

**Next tests.** Finish the independent 56-edge search proof, including coverage of all branches and the reverse inclusion for the proposed representatives. Compare recovery with two failed faces and keep distinct readings separate. The order-20 optimum cannot settle the unrestricted count.

### Local observables and decision dependencies

[C60 Phase v22](formal/KUOS/Architecture/C60PhaseObservationV22.lean) tests the role of locality. The local two-sided defect is controlled by its value at the unit pair under the specified laws. `nonlocalExample` shows why the locality hypothesis matters. Test transport between charts without selecting a global phase origin.

[Two Truths DO v12](formal/KUOS/Architecture/TwoTruthsReobservationV12.lean) computes the least determining coordinates for a finite Boolean decision record and studies local convergence. Test whether a cheaper dependency analysis returns the same set or a provable upper bound. Preserve the witnesses showing why individual coordinates matter.

## 4. Central Core Native and WORLD

**本番実行資格はHOLDです。** [R64–R65](docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json) records no execution permission or production activation. [R36](https://github.com/itakura-hidetoshi/KuuOS/pull/3742), [R37–R60](https://github.com/itakura-hidetoshi/KuuOS/pull/3753), [R61–R63](https://github.com/itakura-hidetoshi/KuuOS/pull/3755) and [R64–R65](https://github.com/itakura-hidetoshi/KuuOS/pull/3759) document the earlier bounded native work. The K14 observation studies below do not grant external action.

**観照K14以降の主経路は中枢核の研究ブランチです。** [#4275](https://github.com/itakura-hidetoshi/KuuOS/pull/4275) designates `research/minimal-core-v9-r17-native-cycle-20261208` for continued K14 research. Start from its current HEAD. Record candidates, experiments and counterexamples there. Compare dependencies and verification scope when reusing [published work on main](research/minimal_core/kansho_release/). Formal publication remains on `main`.

[K14 research route](research/minimal_core/AGENTS.md) · [K14 results](https://github.com/itakura-hidetoshi/KuuOS/blob/169ded6d588290c0a1cdcd957dcbef874b5b08cb/research/minimal_core/integration/KanshoK14_Results.md) · [R85DH research record](https://github.com/itakura-hidetoshi/KuuOS/blob/169ded6d588290c0a1cdcd957dcbef874b5b08cb/research/minimal_core/design/R85DH_INDEX.md)

The linked R85DH record reports a numerically checked pair of histories whose shortest distinguishing input has length 48. This is one pair. The maximum over all pairs and the question of infinitely many distinct responses remain open. This research record grants no production authority.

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

次の優先課題は、観測候補の生成と選択の効果を分けて測ることです。未経験の入力で、候補を固定した対照群と、観測に応じて候補を更新する群を比較します。誤りだけでなく、保留、再観測、復旧にかかる費用も記録します。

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

[Previous README](https://github.com/itakura-hidetoshi/KuuOS/blob/5ed396cfeaf531419dc4f2e513f449170d7264ff/README.md) · [Previous roadmap](https://github.com/itakura-hidetoshi/KuuOS/blob/5ed396cfeaf531419dc4f2e513f449170d7264ff/ROADMAP.md) · [Publication and attribution](README.md#publication-and-attribution)

**Research, authorship and design — Hidetoshi Itakura (板倉英俊).** See [LICENSE](LICENSE).
