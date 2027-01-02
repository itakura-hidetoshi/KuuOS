# 龍樹『中論』を空OSに沿って読む

鳩摩羅什訳・青目釈の T1564 を基準に、一偈または一論点ずつ、原典の読解・反論・数学的形式化を記録する。哲学上の結論をLeanの型検査で認証する試みではない。

| 記録 | 内容 |
| --- | --- |
| [原典台帳](sources.md) | 版、巻・品・偈、版面・行、注釈との境界 |
| [読解 01.01](readings/01-01.md) | 第一品第一偈の読解案、反論、未解決事項 |
| [Lean候補 01.01](lean/Ch01V01ProjectionBarrier.lean) | 観測に依存する判定の構成障害。同じ観測から異なる判定を要求する場合 |
| [検証台帳](verification/README.md) | 実行証拠を記録する手順と到達状態 |
| [台帳 JSON Lines](verification/index.jsonl) | 機械可読の追記記録 |

新規の回は `readings/章-偈.md` を追加し、必要な場合だけ対応するLeanファイルを `lean/` に置く。原典の増補、反論、訂正や検証後の状態は来歴を残して追記する。読解の訂正を、証明の変更や検証のやり直しと混同しない。議論は公開内容だけを要約し、私的なチャット全文や内部リンクは記録しない。

## 更新された読解

- 01.01：[改訂](readings/01-01-r1.md)・[Lean単体検査](verification/01-01-lean-web-01.md)
- 01.02：[自性と他性](readings/01-02.md)・[Leanソース](lean/Ch01V02RelativeOther.lean)・[検査と修正履歴](verification/01-02-lean-web-01.md)
- 01.03：[四縁の提示](readings/01-03.md)・[Leanソース](lean/Ch01V03FourConditionCoverage.lean)・[検査と修正履歴](verification/01-03-lean-web-01.md)
- 01.04：[果と縁](readings/01-04.md)・[Leanソース](lean/Ch01V04PairedAttribution.lean)・[検査記録](verification/01-04-lean-web-01.md)
- 01.05：[縁という規定](readings/01-05.md)・[Leanソース](lean/Ch01V05NamingAndEffect.lean)・[検査と改訂履歴](verification/01-05-lean-web-01.md)
- 01.06：[果の先在](readings/01-06.md)・[Leanソース](lean/Ch01V06PriorExistence.lean)・[検査と改訂履歴](verification/01-06-lean-web-01.md)
- 01.07：[有無と因縁](readings/01-07.md)・[Leanソース](lean/Ch01V07IndexedMixture.lean)・[検査と改訂履歴](verification/01-07-lean-web-01.md)

- [読解 01.08 次第縁](readings/01-08.md)・[Lean](lean/Ch01V08SuccessorCondition.lean)・[検査記録](verification/01-08-lean-web-01.md)

- [読解 01.09 縁縁](readings/01-09.md)・[Lean](lean/Ch01V09ObjectAndPresentation.lean)・[検査記録](verification/01-09-lean-web-01.md)

- [読解 01.10 増上縁](readings/01-10.md)・[Lean](lean/Ch01V10ScopedCondition.lean)・[検査記録](verification/01-10-lean-web-01.md)

- [読解 01.11 略広の因縁と果](readings/01-11.md)・[Lean](lean/Ch01V11ContainmentAndAssembly.lean)・[検査記録](verification/01-11-lean-web-01.md)

- [読解 01.12 縁と非縁](readings/01-12.md)・[Lean](lean/Ch01V12ContrastiveSupport.lean)・[検査記録](verification/01-12-lean-web-01.md)

- [読解 01.13 無自性の縁から生じる果](readings/01-13.md)・[Lean](lean/Ch01V13ContextualEfficacy.lean)・[検査記録](verification/01-13-lean-web-01.md)

- [読解 01.14 果と縁・非縁の相互依存](readings/01-14.md)・[Lean](lean/Ch01V14ScopedNegation.lean)・[検査記録](verification/01-14-lean-web-01.md)

- [読解 02.01 観去来品第二 第一偈・去とその観測](readings/02-01.md)・[Lean](lean/Ch02V01ScopedTraversal.lean)・[検査記録](verification/02-01-lean-web-01.md)

- [読解 02.02 観去来品第二 第二偈・動処と去時](readings/02-02.md)・[Lean](lean/Ch02V02ObservationAndActivity.lean)・[検査記録](verification/02-02-lean-web-01.md)

- [読解 02.03 観去来品第二 第三偈・去法を離れた去時](readings/02-03.md)・[Lean](lean/Ch02V03DependentWindow.lean)・[検査記録](verification/02-03-lean-web-01.md)

- [読解 02.04 観去来品第二 第四偈・述定と独立性](readings/02-04.md)・[Lean](lean/Ch02V04ScopedRetention.lean)・[検査記録](verification/02-04-lean-web-01.md)

- [読解 02.05 観去来品第二 第五偈・二つの役割と二つの去](readings/02-05.md)・[Lean](lean/Ch02V05DistinctWitnesses.lean)・[検査記録](verification/02-05-lean-web-01.md)

- [読解 02.06 観去来品第二 第六偈・作用と担い手](readings/02-06.md)・[Lean](lean/Ch02V06ActorAndRole.lean)・[検査記録](verification/02-06-lean-web-01.md)

- [読解 02.07 観去来品第二 第七偈・相互依存と成立の根拠](readings/02-07.md)・[Lean](lean/Ch02V07ScopedMutualDependence.lean)・[検査記録](verification/02-07-lean-web-01.md)

- [読解 02.08 観去来品第二 第八偈・二分と各枝の否定](readings/02-08.md)・[Lean](lean/Ch02V08CaseCoverage.lean)・[検査記録](verification/02-08-lean-web-01.md)

- [読解 02.09 観去来品第二 第九偈・述定と説明](readings/02-09.md)・[Lean](lean/Ch02V09RoleDependence.lean)・[検査記録](verification/02-09-lean-web-01.md)

- [読解 02.10 観去来品第二 第十偈・二役と二つの去](readings/02-10.md)・[Lean](lean/Ch02V10TwoRoles.lean)・[検査記録](verification/02-10-lean-web-01.md)

- [読解 02.11 観去来品第二 第十一偈・先後と役割の成立範囲](readings/02-11.md)・[Lean](lean/Ch02V11ScopedPriority.lean)・[検査記録](verification/02-11-lean-web-01.md)

- [読解案 02.12 観去来品第二 第十二偈・発と境界](readings/02-12.md)・[Lean](lean/Ch02V12OnsetBoundary.lean)・[検査記録](verification/02-12-lean-web-01.md)（対話講評待ち）

- [02.12 共同読解後の補訂](readings/02-12-review-01.md)：開始点・境界・独立した出来事を区別。

- [読解 02.13 観去来品第二 第十三偈・発以前と同時成立](readings/02-13.md)・[Lean](lean/Ch02V13OnsetGrounding.lean)・[検査記録](verification/02-13-lean-web-01.md)。

- [読解 02.14 観去来品第二 第十四偈・発の不可得と三相](readings/02-14.md)・[Lean](lean/Ch02V14ClassificationScope.lean)・[検査記録](verification/02-14-lean-web-01.md)。

- [読解 02.15 観去来品第二 第十五偈・静止と停止](readings/02-15.md)・[Lean](lean/Ch02V15CessationHistory.lean)・[検査記録](verification/02-15-lean-web-01.md)。

- [読解 02.16 観去来品第二 第十六偈・同じ人と同じ役割](readings/02-16.md)・[Lean](lean/Ch02V16ScopedRoles.lean)・[検査記録](verification/02-16-lean-web-01.md)。

- [読解 02.17 観去来品第二 第十七偈・相続と断絶](readings/02-17.md)・[Lean](lean/Ch02V17Succession.lean)・[検査記録](verification/02-17-lean-web-01.md)。

- [読解 02.18 観去来品第二 第十八偈・去法と去者の一異](readings/02-18.md)・[Lean](lean/Ch02V18IdentityAndDependence.lean)・[検査記録](verification/02-18-lean-web-01.md)。

- [読解 02.19 観去来品第二 第十九偈・作者と作業を一とする過失](readings/02-19.md)・[Lean](lean/Ch02V19RoleCollapse.lean)・[検査記録](verification/02-19-lean-web-01.md)。

- [読解 02.20 観去来品第二 第二十偈・差異と独立性](readings/02-20.md)・[Lean](lean/Ch02V20ScopedDependence.lean)・[検査記録](verification/02-20-lean-web-01.md)。

- [読解 02.21 観去来品第二 第二十一偈・成立方式の網羅性](readings/02-21.md)・[Lean](lean/Ch02V21ExplanatoryCoverage.lean)・[検査記録](verification/02-21-lean-web-01.md)。

- [読解 02.22 観去来品第二 第二十二偈・同じ去と先在](readings/02-22.md)・[Lean](lean/Ch02V22AttributionProvenance.lean)・[検査記録](verification/02-22-lean-web-01.md)。

- [読解 02.23 観去来品第二 第二十三偈・別の去と数える単位](readings/02-23.md)・[Lean](lean/Ch02V23EventIndexedRole.lean)・[検査記録](verification/02-23-lean-web-01.md)。

- [読解 02.24 観去来品第二 第二十四偈・決定と不決定](readings/02-24.md)・[Lean](lean/Ch02V24PriorRole.lean)・[検査記録](verification/02-24-lean-web-01.md)。

- [読解 02.25 観去来品第二 第二十五偈・去者／去／所去処](readings/02-25.md)・[Lean](lean/Ch02V25SupportedDesignation.lean)・[検査記録](verification/02-25-lean-web-01.md)。

- [読解 03.01 観六情品第三 第一偈・対象領域と認識の成立](readings/03-01.md)・[Lean](lean/Ch03V01ChannelScope.lean)・[検査記録](verification/03-01-lean-web-01.md)。

- [読解 03.02 観六情品第三 第二偈・自見と他見](readings/03-02.md)・[Lean](lean/Ch03V02SelfScope.lean)・[検査記録](verification/03-02-lean-web-01.md)。

- [読解 03.03 観六情品第三 第三偈・火喩と論証の移送](readings/03-03.md)・[Lean](lean/Ch03V03PhaseTransport.lean)・[検査記録](verification/03-03-lean-web-01.md)。

- [読解 03.04 観六情品第三 第四偈・先行する能力と見の命名](readings/03-04.md)・[Lean](lean/Ch03V04Designation.lean)・[検査記録](verification/03-04-lean-web-01.md)。

- [読解 03.05 観六情品第三 第五偈・作用と見者の帰属](readings/03-05.md)・[Lean](lean/Ch03V05Attribution.lean)・[検査記録](verification/03-05-lean-web-01.md)。

- [読解 03.06 観六情品第三 第六偈・見者から見と可見への折り返し](readings/03-06.md)・[Lean](lean/Ch03V06MutualSupport.lean)・[検査記録](verification/03-06-lean-web-01.md)。

- [読解 03.07 観六情品第三 第七偈・識等の成立経路と否定の射程](readings/03-07.md)・[Lean](lean/Ch03V07RouteDependence.lean)・[検査記録](verification/03-07-lean-web-01.md)。

- [読解 03.08 観六情品第三 第八偈・論証の移送と第三品小括](readings/03-08.md)・[Lean](lean/Ch03V08StructuralTransport.lean)・[検査記録](verification/03-08-lean-web-01.md)。観六情品の一巡目を完了。

- [読解 04.01 観五陰品第四 第一偈・素材と部材役、現在と生成史](readings/04-01.md)・[Lean](lean/Ch04V01MaterialRole.lean)・[検査記録](verification/04-01-lean-web-01.md)。

- [読解 04.02 観五陰品第四 第二偈・作因と言説因](readings/04-02.md)・[Lean](lean/Ch04V02CausalAndDiscursive.lean)・[検査記録](verification/04-02-lean-web-01.md)。

- [読解 04.03 観五陰品第四 第三偈・無果因と因の規定](readings/04-03.md)・[Lean](lean/Ch04V03FruitIndexedCause.lean)・[検査記録](verification/04-03-lean-web-01.md)。

- [読解 04.04 観五陰品第四 第四偈・色の先在と選択性](readings/04-04.md)・[Lean](lean/Ch04V04PriorColorScope.lean)・[検査記録](verification/04-04-lean-web-01.md)。

- [読解 04.05 観五陰品第四 第五偈・無因色と分別戲論](readings/04-05.md)・[Lean](lean/Ch04V05ExclusionNotCauseless.lean)・[検査記録](verification/04-05-lean-web-01.md)。

- [読解 04.06 観五陰品第四 第六偈・因果の相似と生成条件](readings/04-06.md)・[Lean](lean/Ch04V06SimilarityCriteria.lean)・[検査記録](verification/04-06-lean-web-01.md)。

- [読解 04.07 観五陰品第四 第七偈・同じ筋道と領域固有の前提](readings/04-07.md)・[Lean](lean/Ch04V07ScopedCausalTransfer.lean)・[検査記録](verification/04-07-lean-web-01.md)。

- [読解 04.08 観五陰品第四 第八偈・答えと立証の負担](readings/04-08.md)・[Lean](lean/Ch04V08SameDoubt.lean)・[検査記録](verification/04-08-lean-web-01.md)。

- [読解 04.09 観五陰品第四 第九偈・論難と不取空相、第四品小括](readings/04-09.md)・[Lean](lean/Ch04V09NoCounterFixation.lean)・[検査記録](verification/04-09-lean-web-01.md)。観五陰品の一巡目を完了。

- [読解 05.01 観六種品第五 第一偈・虚空と相、無色と消滅](readings/05-01.md)・[Lean](lean/Ch05V01MarkAndContrast.lean)・[検査記録](verification/05-01-lean-web-01.md)。

- [読解 05.02 観六種品第五 第二偈・無相の対象と相のはたらく先](readings/05-02.md)・[Lean](lean/Ch05V02UnmarkedBearer.lean)・[検査記録](verification/05-02-lean-web-01.md)。

- [読解 05.03 観六種品第五 第三偈・同じ相と別の相](readings/05-03.md)・[Lean](lean/Ch05V03IndexedApplication.lean)・[検査記録](verification/05-03-lean-web-01.md)。

- [読解 05.04 観六種品第五 第四偈・相互依存と否定の伝播](readings/05-04.md)・[Lean](lean/Ch05V04MutualRoles.lean)・[検査記録](verification/05-04-lean-web-01.md)。

- [読解 05.05 観六種品第五 第五偈・網羅性と役割交換](readings/05-05.md)・[Lean](lean/Ch05V05ScopeCoverage.lean)・[検査記録](verification/05-05-lean-web-01.md)。

- [読解 05.06 観六種品第五 第六偈・有無と知者](readings/05-06.md)・[Lean](lean/Ch05V06AbsenceAndKnower.lean)・[検査記録](verification/05-06-lean-web-01.md)。

- [読解 05.07 観六種品第五 第七偈・共通規則と必要条件](readings/05-07.md)・[Lean](lean/Ch05V07TransferAndNecessity.lean)・[検査記録](verification/05-07-lean-web-01.md)。

- [読解 05.08 観六種品第五 第八偈・見ることと見を取ること](readings/05-08.md)・[Lean](lean/Ch05V08ObservationWithoutFixation.lean)・[検査記録](verification/05-08-lean-web-01.md)。観六種品の一巡目を完了。

- [読解 06.01 観染染者品第六 第一偈・人物の先在と染者の成立](readings/06-01.md)・[Lean](lean/Ch06V01BearerAndEpisode.lean)・[検査記録](verification/06-01-lean-web-01.md)。

- [読解 06.02 観染染者品第六 第二偈・支持の欠如と無因](readings/06-02.md)・[Lean](lean/Ch06V02SupportAndTrigger.lean)・[検査記録](verification/06-02-lean-web-01.md)。

- [読解 06.03 観染染者品第六 第三偈・同時生と相待](readings/06-03.md)・[Lean](lean/Ch06V03SimultaneousSupport.lean)・[検査記録](verification/06-03-lean-web-01.md)。

- [読解 06.04 観染染者品第六 第四偈・一異と合の必要性](readings/06-04.md)・[Lean](lean/Ch06V04IdentityDifferenceAndLink.lean)・[検査記録](verification/06-04-lean-web-01.md)。

- [読解 06.05 観染染者品第六 第五偈・離伴と合の条件](readings/06-05.md)・[Lean](lean/Ch06V05DifferenceAndConditions.lean)・[検査記録](verification/06-05-lean-web-01.md)。

- [読解 06.06 観染染者品第六 第六偈・観測と独立成立](readings/06-06.md)・[Lean](lean/Ch06V06ObservationAndPriorDistinction.lean)・[検査記録](verification/06-06-lean-web-01.md)。

- [読解 06.07 観染染者品第六 第七偈・成立済みのものをなぜ結ぶか](readings/06-07.md)・[Lean](lean/Ch06V07ReadinessAndNewFunction.lean)・[検査記録](verification/06-07-lean-web-01.md)。

- [読解 06.08 観染染者品第六 第八偈・相互依存と循環論証](readings/06-08.md)・[Lean](lean/Ch06V08CircularSupport.lean)・[検査記録](verification/06-08-lean-web-01.md)。

- [読解 06.09 観染染者品第六 第九偈・合の成立に要る異相](readings/06-09.md)・[Lean](lean/Ch06V09NecessaryCondition.lean)・[検査記録](verification/06-09-lean-web-01.md)。

- [読解 06.10 観染染者品第六 第十偈・合と不合による成立の否定](readings/06-10.md)・[Lean](lean/Ch06V10ModesAndConditions.lean)・[検査記録](verification/06-10-lean-web-01.md)。観染染者品の一巡目を完了。

- [読解 07.01 観三相品第七 第一偈・生起の記述と生成](readings/07-01.md)・[Lean](lean/Ch07V01MarksAndTrace.lean)・[検査記録](verification/07-01-lean-web-01.md)。

- [読解 07.02 観三相品第七 第二偈・相の集合と整合した履歴](readings/07-02.md)・[Lean](lean/Ch07V02LinkedMarks.lean)・[検査記録](verification/07-02-lean-web-01.md)。

- [読解 07.03 観三相品第七 第三偈・別の相と説明の無窮](readings/07-03.md)・[Lean](lean/Ch07V03RegressAndGround.lean)・[検査記録](verification/07-03-lean-web-01.md)。

- [読解 07.04 観三相品第七 第四偈・有限の相互生成と成立の根拠](readings/07-04.md)・[Lean](lean/Ch07V04FiniteCycleAndJointGround.lean)・[検査記録](verification/07-04-lean-web-01.md)。

- [読解 07.05 観三相品第七 第五偈・生成の由来と作用資格](readings/07-05.md)・[Lean](lean/Ch07V05GroundedAgency.lean)・[検査記録](verification/07-05-lean-web-01.md)。

- [読解 07.06 観三相品第七 第六偈・反転する論難と役割の非交換性](readings/07-06.md)・[Lean](lean/Ch07V06ScopedRoles.lean)・[検査記録](verification/07-06-lean-web-01.md)。

- [読解 07.07 観三相品第七 第七偈・生じつつあるものは何をなしうるか](readings/07-07.md)・[Lean](lean/Ch07V07FormingEvidence.lean)・[検査記録](verification/07-07-lean-web-01.md)。

- [読解 07.08 観三相品第七 第八偈・問いの反転と方向別の根拠](readings/07-08.md)・[Lean](lean/Ch07V08DirectionalEligibility.lean)・[検査記録](verification/07-08-lean-web-01.md)。

- [読解 07.09 観三相品第七 第九偈（梵文7.8）・灯明の比喩と初回成立](readings/07-09.md)・[Lean](lean/Ch07V09LampAnalogy.lean)・[検査記録](verification/07-09-lean-web-01.md)。

- [読解 07.10 観三相品第七 第十偈（梵文7.9）・照と破闇](readings/07-10.md)・[Lean](lean/Ch07V10LampTransition.lean)・[検査記録](verification/07-10-lean-web-01.md)。

- [読解 07.11 観三相品第七 第十一偈（梵文7.10）・生時と作用の到達](readings/07-11.md)・[Lean](lean/Ch07V11ScopedContact.lean)・[検査記録](verification/07-11-lean-web-01.md)。

- [読解 07.12 観三相品第七 第十二偈（梵文7.11）・不到と作用範囲](readings/07-12.md)・[Lean](lean/Ch07V12ScopedNonarrival.lean)・[検査記録](verification/07-12-lean-web-01.md)。

- [読解 07.13 観三相品第七 第十三偈（梵文7.12）・相違から作用を立てる理由の反転](readings/07-13.md)・[Lean](lean/Ch07V13OppositionBridge.lean)・[検査記録](verification/07-13-lean-web-01.md)。

- [読解 07.14 観三相品第七 第十四偈（梵文7.13）・生の自生と同じ初回成立](readings/07-14.md)・[Lean](lean/Ch07V14FirstAndPersistence.lean)・[検査記録](verification/07-14-lean-web-01.md)。

- [読解 07.15 観三相品第七 第十五偈（梵文7.14）・生時と進行の根拠](readings/07-15.md)・[Lean](lean/Ch07V15ProgressAndScope.lean)・[検査記録](verification/07-15-lean-web-01.md)。

- [読解 07.16 観三相品第七 第十六偈（梵文7.15）・諸縁の具足と生起](readings/07-16.md)・[Lean](lean/Ch07V16ConditionsAndOutcome.lean)・[検査記録](verification/07-16-lean-web-01.md)。

- [読解 07.17 観三相品第七 第十七偈（梵文7.16）・条件依存と寂滅](readings/07-17.md)・[Lean](lean/Ch07V17ConstitutionAndObservation.lean)・[検査記録](verification/07-17-lean-web-01.md)。

- [読解 07.18 観三相品第七 第十八偈（梵文7.17）・未来法の指示と現在相](readings/07-18.md)・[Lean](lean/Ch07V18ReferenceAndActualization.lean)・[検査記録](verification/07-18-lean-web-01.md)。

- [読解 07.19 観三相品第七 第十九偈（梵文7.18）・説明項自身の成立](readings/07-19.md)・[Lean](lean/Ch07V19ScopedGeneration.lean)・[検査記録](verification/07-19-lean-web-01.md)。

- [読解 07.20 観三相品第七 第二十偈（梵文7.19）・無窮と例外の根拠](readings/07-20.md)・[Lean](lean/Ch07V20ScopedRegress.lean)・[検査記録](verification/07-20-lean-web-01.md)。

- [読解 07.21 観三相品第七 第二十一偈（梵文7.20）・三候補の排除と網羅性](readings/07-21.md)・[Lean](lean/Ch07V21ScopedStatus.lean)・[検査記録](verification/07-21-lean-web-01.md)。

- [読解 07.22 観三相品第七 第二十二偈（梵文7.21）・生滅の相と不滅の条件](readings/07-22.md)・[Lean](lean/Ch07V22ScopedCessation.lean)・[検査記録](verification/07-22-lean-web-01.md)。
- 07.23：[住相の三候補と条件付き持続](readings/07-23.md)・[Lean単体検査](verification/07-23-lean-web-01.md)
- 07.24：[滅の進行と住の排他条件](readings/07-24.md)・[Lean単体検査](verification/07-24-lean-web-01.md)
- 07.25：[老死に服することと有限の持続](readings/07-25.md)・[Lean単体検査](verification/07-25-lean-web-01.md)
- 07.26：[住を支えるものと説明の終端](readings/07-26.md)・[Lean単体検査](verification/07-26-lean-web-01.md)
- 07.27：[終了の前後と独立した滅相](readings/07-27.md)・[Lean単体検査](verification/07-27-lean-web-01.md)
- 07.28：[持続しないことと、滅する主体がないこと](readings/07-28.md)・[Lean単体検査](verification/07-28-lean-web-01.md)
- 07.29：[同じ時と同じ状態は別](readings/07-29.md)・[Lean単体検査](verification/07-29-lean-web-01.md)
- 07.30：[生の不成立から滅へ何を移せるか](readings/07-30.md)・[Lean単体検査](verification/07-30-lean-web-01.md)
- 07.31：[有と無を重ねる範囲](readings/07-31.md)・[Lean単体検査](verification/07-31-lean-web-01.md)
- 07.32：[対象の不在と終了記録](readings/07-32.md)・[Lean単体検査](verification/07-32-lean-web-01.md)
- 07.33：[説明の二枝とその網羅性](readings/07-33.md)・[Lean単体検査](verification/07-33-lean-web-01.md)
- 07.34：[三相から有為・無為への二つの橋](readings/07-34.md)・[Lean単体検査](verification/07-34-lean-web-01.md)
- 07.35：[同じ言葉、異なる依拠](readings/07-35.md)・[Lean単体検査](verification/07-35-lean-web-01.md)。観三相品の最終偈。
- 08.01：[主体の先在と作者役](readings/08-01.md)・[Lean単体検査](verification/08-01-lean-web-01.md)
- 08.02：[一覧の成立と対応の成立](readings/08-02.md)・[Lean単体検査](verification/08-02-lean-web-01.md)
- 08.03：[異なる前件と同じ無因](readings/08-03.md)・[Lean単体検査](verification/08-03-lean-web-01.md)
- 08.04：[因果と三役の認証範囲](readings/08-04.md)・[Lean単体検査](verification/08-04-lean-web-01.md)
- 08.05：[善悪の成立と結果の帰属](readings/08-05.md)・[Lean単体検査](verification/08-05-lean-web-01.md)
- 08.06：[果の不成立と道の有効性](readings/08-06.md)・[Lean単体検査](verification/08-06-lean-web-01.md)。
- 08.07：[有無の対立が成立する条件](readings/08-07.md)・[Lean単体検査](verification/08-07-lean-web-01.md)。
- 08.08：[同じ仕事の成立と別の仕事の成立](readings/08-08.md)・[Lean単体検査](verification/08-08-lean-web-01.md)。
- 08.09：[論難の集約と範囲の被覆](readings/08-09.md)・[Lean単体検査](verification/08-09-lean-web-01.md)。
- 08.10：[作者側の総括と不可得の射程](readings/08-10.md)・[Lean単体検査](verification/08-10-lean-web-01.md)。
- 08.11：[無因を避け、作者と業の相依を読む](readings/08-11.md)・[Lean単体検査](verification/08-11-lean-web-01.md)。漢訳第十一偈に対する梵偈は MMK 8.12。
- 08.12：[作と作者への論難を別の関係へ移す](readings/08-12.md)・[Lean単体検査](verification/08-12-lean-web-01.md)。観作作者品の最終偈（梵 MMK 8.13）。
- 09.01：[経験の帰属と担い手の先在](readings/09-01.md)・[Lean単体検査](verification/09-01-lean-web-01.md)。
- 09.02：[同時の存在、先在、原因を分ける](readings/09-02.md)・[Lean単体検査](verification/09-02-lean-web-01.md)。
- 09.03：[何により知り、何により仮設するか](readings/09-03.md)・[Lean単体検査](verification/09-03-lean-web-01.md)。
- 09.04：[一方向の分離と取得の譬え](readings/09-04.md)・[Lean単体検査](verification/09-04-lean-web-01.md)。
- 09.05：[相互に顕れることと相互に生むこと](readings/09-05.md)・[Lean単体検査](verification/09-05-lean-web-01.md)。
- 09.06：[働きの違いと先在の範囲](readings/09-06.md)・[Lean単体検査](verification/09-06-lean-web-01.md)。
- 09.07：[部分と全体、知る者と先行者](readings/09-07.md)・[Lean単体検査](verification/09-07-lean-web-01.md)。
- 09.08：[同じ人、異なる作用、別の前提](readings/09-08.md)・[Lean単体検査](verification/09-08-lean-web-01.md)。
- 09.09：[共在と同時活動は別](readings/09-09.md)・[Lean単体検査](verification/09-09-lean-web-01.md)。
- 09.10：[先行条件と、それを取る者](readings/09-10.md)・[Lean単体検査](verification/09-10-lean-web-01.md)。
- 09.11：[本住の否定はどこまで及ぶか](readings/09-11.md)・[Lean単体検査](verification/09-11-lean-web-01.md)。
- 09.12：[三時の被覆と、各時の否定](readings/09-12.md)・[Lean単体検査](verification/09-12-lean-web-01.md)。観本住品の最終偈。
- 10.01：[役割、別異性、独立性、言説](readings/10-01.md)・[Lean単体検査](verification/10-01-lean-web-01.md)。
- 10.02：[一条件への非依存、常燃、人功、作用対象](readings/10-02.md)・[Lean単体検査](verification/10-02-lean-web-01.md)。
- 10.03：[消火条件の被覆と常燃の条件](readings/10-03.md)・[Lean単体検査](verification/10-03-lean-web-01.md)。
- 10.04：[可燃と呼ぶこと、焼く働きを説明すること](readings/10-04.md)・[Lean単体検査](verification/10-04-lean-web-01.md)。
- 10.05：[不要・不達・不滅を分ける](readings/10-05.md)・[Lean単体検査](verification/10-05-lean-web-01.md)。
- 10.06：[反例と類推を分ける](readings/10-06.md)・[Lean単体検査](verification/10-06-lean-web-01.md)。
- 10.07：[譬えが届かないことと、関係がないこと](readings/10-07.md)・[Lean単体検査](verification/10-07-lean-web-01.md)。
- 10.08：[相待と先に成立していること](readings/10-08.md)・[Lean単体検査](verification/10-08-lean-web-01.md)。
- 10.09：[既成のものを成立させるとは何か](readings/10-09.md)・[Lean単体検査](verification/10-09-lean-web-01.md)。
- 10.10：[同時に成り立つことと互いを成立させること](readings/10-10.md)・[Lean単体検査](verification/10-10-lean-web-01.md)。
- 10.11：[初成立と条件付きの維持](readings/10-11.md)・[Lean単体検査](verification/10-11-lean-web-01.md)。
- 10.12：[依存と非依存を退ける理由](readings/10-12.md)・[Lean単体検査](verification/10-12-lean-web-01.md)。
- 10.13：[見えた火の来歴と、燃えるという作用](readings/10-13.md)・[Lean単体検査](verification/10-13-lean-web-01.md)。
- 10.14：[同一・離存・具備・二方向の所在](readings/10-14.md)・[Lean単体検査](verification/10-14-lean-web-01.md)。
- 10.15：[論難を別の対象にどう移すか](readings/10-15.md)・[Lean単体検査](verification/10-15-lean-web-01.md)。
- 10.16：[区別は独立自存を意味しない](readings/10-16.md)・[Lean単体検査](verification/10-16-lean-web-01.md)。観燃可燃品の最終偈。
- 11.01：[初端が知られないことと無始](readings/11-01.md)・[Lean単体検査](verification/11-01-lean-web-01.md)。観本際品の冒頭。
- 11.02：[全体の両端に依る中と局所の中](readings/11-02.md)・[Lean単体検査](verification/11-02-lean-web-01.md)。
- 11.03：[時刻の先後と成立の条件を区別する](readings/11-03.md)・[Lean単体検査](verification/11-03-lean-web-01.md)。
- 11.04：[指定された先行条件を欠くことと無因](readings/11-04.md)・[Lean単体検査](verification/11-04-lean-web-01.md)。
- 11.05：[一時の成立と相互原因](readings/11-05.md)・[Lean単体検査](verification/11-05-lean-web-01.md)。
- 11.06：[三つの時序と決定相](readings/11-06.md)・[Lean単体検査](verification/11-06-lean-web-01.md)。
- 11.07–08：[輪廻から諸法へ](readings/11-07-08.md)・[Lean単体検査](verification/11-07-08-lean-web-01.md)。観本際品の終わり。
- 12.01：[苦の経験と作り手の帰属](readings/12-01.md)・[Lean単体検査](verification/12-01-lean-web-01.md)。観苦品の冒頭。
- 12.02：[依存することと自作](readings/12-02.md)・[Lean単体検査](verification/12-02-lean-web-01.md)。
- 12.03：[別であることと離れて成り立つこと](readings/12-03.md)・[Lean単体検査](verification/12-03-lean-web-01.md)。
- 12.04：[苦を作る人を苦から離れて示せるか](readings/12-04.md)・[Lean単体検査](verification/12-04-lean-web-01.md)。
- 12.05：[苦を渡すとき、受け手は何に依って立つか](readings/12-05.md)・[Lean単体検査](verification/12-05-lean-web-01.md)。
- 12.06：[苦を送る側は何に依って立つか](readings/12-06.md)・[Lean単体検査](verification/12-06-lean-web-01.md)。
- 12.07：[他作から作り手にとっての自作へ](readings/12-07.md)・[Lean単体検査](verification/12-07-lean-web-01.md)。
- 12.08：[自己作用と作り手自身の成立を分ける](readings/12-08.md)・[Lean単体検査](verification/12-08-lean-web-01.md)。
- 12.09：[共作と単独十分性を分ける](readings/12-09.md)・[Lean単体検査](verification/12-09-lean-web-01.md)。
- 12.10：[苦から外物へ、世俗の成立を残す](readings/12-10.md)・[Lean単体検査](verification/12-10-lean-web-01.md)。観苦品の終わり。
- 13.01：[虚誑と、現れを消さないこと](readings/13-01.md)・[Lean単体検査](verification/13-01-lean-web-01.md)。観行品の冒頭。
- 13.02：[虚誑を説くことと、現れを否定すること](readings/13-02.md)・[Lean単体検査](verification/13-02-lean-web-01.md)。
- 13.03：[変化・相続・自性を分ける](readings/13-03.md)・[Lean単体検査](verification/13-03-lean-web-01.md)。
- 13.04–05：[誰の変化か、何が固定されるか](readings/13-04-05.md)・[Lean単体検査](verification/13-04-05-lean-web-01.md)。
- 13.06：[同じ相・同じ人・変化の経路](readings/13-06.md)・[Lean単体検査](verification/13-06-lean-web-01.md)。
- 13.07：[乳と酪：相の差、条件、来歴](readings/13-07.md)・[Lean単体検査](verification/13-07-lean-web-01.md)。
- 13.08：[対を離れた空を残さない](readings/13-08.md)・[Lean単体検査](verification/13-08-lean-web-01.md)。
- 13.09：[対治を新たな執着にしない](readings/13-09.md)・[Lean単体検査](verification/13-09-lean-web-01.md)。観行品章末。
- 14.01：[二者共存と三者共存](readings/14-01.md)・[Lean単体検査](verification/14-01-lean-web-01.md)。
- 14.02：[無合の類推と反映条件](readings/14-02.md)・[Lean単体検査](verification/14-02-lean-web-01.md)。
- 14.03：[異相と合の必要条件](readings/14-03.md)・[Lean単体検査](verification/14-03-lean-web-01.md)。
- 14.04：[無異相の射程と二項関係](readings/14-04.md)・[Lean単体検査](verification/14-04-lean-web-01.md)。
- 14.05：[他としての規定と、成立を支える条件](readings/14-05.md)・[Lean単体検査](verification/14-05-lean-web-01.md)。
- 14.06：[定異の反駁と、世間での区別](readings/14-06.md)・[Lean単体検査](verification/14-06-lean-web-01.md)。
- 14.07：[既判定と最初の根拠、同と異の射程](readings/14-07.md)・[Lean単体検査](verification/14-07-lean-web-01.md)。
- 14.08：[合の成立と、合に依る役割](readings/14-08.md)・[Lean単体検査](verification/14-08-lean-web-01.md)。観合品章末。
- 15.01：[条件が性を作ることと、作用が現れること](readings/15-01.md)・[Lean単体検査](verification/15-01-lean-web-01.md)。観有無品の冒頭。
- 15.02：[無作と不待他](readings/15-02.md)・[Lean単体検査](verification/15-02-lean-web-01.md)。
- 15.03：[他性は根拠を作らない](readings/15-03.md)・[Lean単体検査](verification/15-03-lean-web-01.md)。
- 15.04：[二つの候補を退けるだけで全体を否定できるか](readings/15-04.md)・[Lean単体検査](verification/15-04-lean-web-01.md)。
- 15.05：[現在の不在と喪失を分ける](readings/15-05.md)・[Lean単体検査](verification/15-05-lean-web-01.md)。
- 15.06：[見解の切替と、それを支える根拠](readings/15-06.md)・[Lean単体検査](verification/15-06-lean-web-01.md)。
- 15.07：[有無の両端と、範囲を持つ観測](readings/15-07.md)・[Lean単体検査](verification/15-07-lean-web-01.md)。
- 15.08：[観測差がどの不変主張を反証するか](readings/15-08.md)・[Lean単体検査](verification/15-08-lean-web-01.md)。
- 15.09：[状態差と変化の担い手](readings/15-09.md)・[Lean単体検査](verification/15-09-lean-web-01.md)。
- 15.10：[常断と相続の条件](readings/15-10.md)・[Lean単体検査](verification/15-10-lean-web-01.md)。
- 15.11：[誤認の訂正と対象の消滅](readings/15-11.md)・[Lean単体検査](verification/15-11-lean-web-01.md)。観有無品章末。
- 16.01：[相続と往来の担い手](readings/16-01.md)・[Lean単体検査](verification/16-01-lean-web-01.md)。観縛解品の冒頭。
- 16.02：[五種の探索と論証移送](readings/16-02.md)・[Lean単体検査](verification/16-02-lean-web-01.md)。
- 16.03：[前を離れることと次を取ること](readings/16-03.md)・[Lean単体検査](verification/16-03-lean-web-01.md)。
- 16.04：[苦の停止と担い手の消滅](readings/16-04.md)・[Lean単体検査](verification/16-04-lean-web-01.md)。
- 16.05：[縛解の帰属と条件付き変化](readings/16-05.md)・[Lean単体検査](verification/16-05-lean-web-01.md)。
- 16.06：[既縛と新たな作用](readings/16-06.md)・[Lean単体検査](verification/16-06-lean-web-01.md)。
- 16.07：[先在と関係における役割](readings/16-07.md)・[Lean単体検査](verification/16-07-lean-web-01.md)。
- 16.08：[縛の状態と解く過程](readings/16-08.md)・[Lean単体検査](verification/16-08-lean-web-01.md)。
- 16.09：[取を離れるという考えへの取](readings/16-09.md)・[Lean単体検査](verification/16-09-lean-web-01.md)。
- 16.10：[別立の否定と役割差](readings/16-10.md)・[Lean単体検査](verification/16-10-lean-web-01.md)。観縛解品章末。
- 17.01：[果に特有の種と共通条件](readings/17-01.md)・[Lean単体検査](verification/17-01-lean-web-01.md)。観業品の冒頭。
- 17.02：[思と従思生](readings/17-02.md)・[Lean単体検査](verification/17-02-lean-web-01.md)。
- 17.03：[思と身口の業、分類と来歴](readings/17-03.md)・[Lean単体検査](verification/17-03-lean-web-01.md)。
- 17.04：[作と無作、表出と記録](readings/17-04.md)・[Lean単体検査](verification/17-04-lean-web-01.md)。
- 17.05：[受用に随う業と果報](readings/17-05.md)・[Lean単体検査](verification/17-05-lean-web-01.md)。
- 17.06：[業の存続・消滅と果報の難点](readings/17-06.md)・[Lean単体検査](verification/17-06-lean-web-01.md)。
- 17.07：[種子から相続を経て果へ](readings/17-07.md)・[Lean単体検査](verification/17-07-lean-web-01.md)。
- 17.08：[種子の消滅と因果の断絶](readings/17-08.md)・[Lean単体検査](verification/17-08-lean-web-01.md)。
- 17.09：[種子の譬喩と心相続](readings/17-09.md)・[Lean単体検査](verification/17-09-lean-web-01.md)。
- 17.10：[心相続と業への帰属](readings/17-10.md)・[Lean単体検査](verification/17-10-lean-web-01.md)。
- 17.11：[善業道・法・果を分ける](readings/17-11.md)・[Lean単体検査](verification/17-11-lean-web-01.md)。
- 17.12：[相続と同類制約の区別](readings/17-12.md)・[Lean単体検査](verification/17-12-lean-web-01.md)。
- 17.13：[後案の予告・局所適合・称揚](readings/17-13.md)・[Lean単体検査](verification/17-13-lean-web-01.md)。
- 17.14：[不失法の媒介と与果済み](readings/17-14.md)・[Lean単体検査](verification/17-14-lean-web-01.md)。
- 17.15：[滅・断と不失法の作用条件](readings/17-15.md)・[Lean単体検査](verification/17-15-lean-web-01.md)。
- 17.16：[経路の失効と未作業の果](readings/17-16.md)・[Lean単体検査](verification/17-16-lean-web-01.md)。
- 17.17：[単一媒介と複数来歴](readings/17-17.md)・[Lean単体検査](verification/17-17-lean-web-01.md)。
- 17.18：[不失法の存続と再作用](readings/17-18.md)・[Lean単体検査](verification/17-18-lean-web-01.md)。
- 17.19：[滅の理由と後続の同一性](readings/17-19.md)・[Lean単体検査](verification/17-19-lean-web-01.md)。
- 17.20：[断常を離れることと業果の経路](readings/17-20.md)・[Lean単体検査](verification/17-20-lean-web-01.md)。
- 17.21：[不生による不滅と常住の区別](readings/17-21.md)・[Lean単体検査](verification/17-21-lean-web-01.md)。
- 17.22：[自性の仮定と業の不作](readings/17-22.md)・[Lean単体検査](verification/17-22-lean-web-01.md)。
- 17.23：[未作業の果と帰属](readings/17-23.md)・[Lean単体検査](verification/17-23-lean-web-01.md)。
- 17.24：[世俗の営みと行為に基づく区別](readings/17-24.md)・[Lean単体検査](verification/17-24-lean-web-01.md)。
- 17.25：[存続と再異熟を分ける](readings/17-25.md)・[Lean単体検査](verification/17-25-lean-web-01.md)。
- 17.26：[原因の働きと自性的成立の区別](readings/17-26.md)・[Lean単体検査](verification/17-26-lean-web-01.md)。
- 17.27：[身の観測と原因の実在論証](readings/17-27.md)・[Lean単体検査](verification/17-27-lean-web-01.md)。
- 17.28：[作者と受果者の関係](readings/17-28.md)・[Lean単体検査](verification/17-28-lean-web-01.md)。
- 17.29：[二つの生起経路と作者の成立](readings/17-29.md)・[Lean単体検査](verification/17-29-lean-web-01.md)。
- 17.30：[業に由来する果と条件的作用](readings/17-30.md)・[Lean単体検査](verification/17-30-lean-web-01.md)。
- 17.31：[二段の化現と生成・作用の区別](readings/17-31.md)・[Lean単体検査](verification/17-31-lean-web-01.md)。
- 17.32：[化人の譬喩と作者・業の帰属](readings/17-32.md)・[Lean単体検査](verification/17-32-lean-web-01.md)。
- 17.33：[観業品章末：譬喩、作用、無自性](readings/17-33.md)・[Lean単体検査](verification/17-33-lean-web-01.md)。
- 18.1：[五陰と我、同一・別異の二枝](readings/18-01.md)・[Lean単体検査](verification/18-01-lean-web-01.md)。
- 18.2：[我・我所と固着の区別](readings/18-02.md)・[Lean単体検査](verification/18-02-lean-web-01.md)。
- 18.3：[見る者を立て直さない](readings/18-03.md)・[Lean単体検査](verification/18-03-lean-web-01.md)。
- 18.4：[取の止滅と条件鎖](readings/18-04.md)・[Lean単体検査](verification/18-04-lean-web-01.md)。
- 18.5：[戯論・分別と生起の停止](readings/18-05.md)・[Lean単体検査](verification/18-05-lean-web-01.md)。
- 18.6：[我・無我の説示と目的・効果](readings/18-06.md)・[Lean単体検査](verification/18-06-lean-web-01.md)。
- 18.7：[言表対象の止滅と認識の来歴](readings/18-07.md)・[Lean単体検査](verification/18-07-lean-web-01.md)。
- 18.8：[評価基準の異なる四句と説示の働き](readings/18-08.md)・[Lean単体検査](verification/18-08-lean-web-01.md)。
- 18.9：[教示と自知、障りを取り除くこと](readings/18-09.md)・[Lean単体検査](verification/18-09-lean-web-01.md)。
- 18.10：[因果の不即不異と断常](readings/18-10.md)・[Lean単体検査](verification/18-10-lean-web-01.md)。
- 18.11：[教化の甘露と理解・適用・結果・来歴の区別](readings/18-11.md)・[Lean単体検査](verification/18-11-lean-web-01.md)。
- 18.12：[遠離と、現在の教示がなくても働く条件](readings/18-12.md)・[Lean単体検査](verification/18-12-lean-web-01.md)。
- 19.1：[相待・共在・時制を分ける](readings/19-01.md)・[Lean単体検査](verification/19-01-lean-web-01.md)。
- 19.2：[指定時点の不在と依存](readings/19-02.md)・[Lean単体検査](verification/19-02-lean-web-01.md)。
- 19.3：[相待しない枝と結論の射程](readings/19-03.md)・[Lean単体検査](verification/19-03-lean-web-01.md)。
- 19.4：[同じ論法を別の基準に移す条件](readings/19-04.md)・[Lean単体検査](verification/19-04-lean-web-01.md)。
- 19.5：[時間を測れることと、時そのものを立てること](readings/19-05.md)・[Lean単体検査](verification/19-05-lean-web-01.md)。
- 19.6：[時の依存先・施設・成立](readings/19-06.md)・[Lean単体検査](verification/19-06-lean-web-01.md)。
- 20.1：[和合の中の先在と和合による産出](readings/20-01.md)・[Lean単体検査](verification/20-01-lean-web-01.md)。
- 20.2：[和合の中の無果と指定経路による生成](readings/20-02.md)・[Lean単体検査](verification/20-02-lean-web-01.md)。
- 20.3：[非把捉と不存在をつなぐ条件](readings/20-03.md)・[Lean単体検査](verification/20-03-lean-web-01.md)。
- 20.4：[無果の一致と生成能力の差](readings/20-04.md)・[Lean単体検査](verification/20-04-lean-web-01.md)。
- 20.5：[因として与えることと、同じ因が残ること](readings/20-05.md)・[Lean単体検査](verification/20-05-lean-web-01.md)。
- 20.6：[因を与えないことと無因の差](readings/20-06.md)・[Lean単体検査](verification/20-06-lean-web-01.md)。
- 20.7：[同時生起と生成の方向](readings/20-07.md)・[Lean単体検査](verification/20-07-lean-web-01.md)。
- 20.8：[果の先在と和合への依存](readings/20-08.md)・[Lean単体検査](verification/20-08-lean-web-01.md)。
- 20.9：[因の移行、素材、形成物の識別](readings/20-09.md)・[Lean単体検査](verification/20-09-lean-web-01.md)。
- 20.10：[因の停止、媒介、既生と観測](readings/20-10.md)・[Lean単体検査](verification/20-10-lean-web-01.md)。
- 20.11：[果の特定、未見、実行と帰属](readings/20-11.md)・[Lean単体検査](verification/20-11-lean-web-01.md)。
- 20.12：[過去因と過去果の固定軸、共在と来歴](readings/20-12.md)・[Lean単体検査](verification/20-12-lean-web-01.md)。
- 20.13：[既生・共在・新しい接続の区別](readings/20-13.md)・[Lean単体検査](verification/20-13-lean-web-01.md)。
- 20.14：[三時九組の総括と媒介による時間差](readings/20-14.md)・[Lean単体検査](verification/20-14-lean-web-01.md)。
- 20.15：[因果の和合と果の新規成立](readings/20-15.md)・[Lean単体検査](verification/20-15-lean-web-01.md)。
- 20.16：[因に果がないことと、果を生じないこと](readings/20-16.md)・[Lean単体検査](verification/20-16-lean-web-01.md)。
- 20.17：[果の先在と、不生不滅の根拠](readings/20-17.md)・[Lean単体検査](verification/20-17-lean-web-01.md)。
- 20.18：[空を生滅の独立した根拠にしない](readings/20-18.md)・[Lean単体検査](verification/20-18-lean-web-01.md)。
- 20.19：[因果の一・異、等号と依存の区別](readings/20-19.md)・[Lean単体検査](verification/20-19-lean-web-01.md)。
- 20.20：[能生と所生、因と非因を分ける条件](readings/20-20.md)・[Lean単体検査](verification/20-20-lean-web-01.md)。
- 20.21：[鏡像・条件での不在・因への帰属](readings/20-21.md)・[Lean単体検査](verification/20-21-lean-web-01.md)。
- 20.22：[因性・個別帰属・全候補被覆](readings/20-22.md)・[Lean単体検査](verification/20-22-lean-web-01.md)。
- 20.23：[和合の自己生成と成立後の作用](readings/20-23.md)・[Lean単体検査](verification/20-23-lean-web-01.md)。
- 20.24：[果の二枝・条件総体・章末三経](readings/20-24.md)・[Lean単体検査](verification/20-24-lean-web-01.md)。

### 観成壊品 第二十一

- 21.1：[成壊の共・離、時刻と来歴](readings/21-01.md)・[Lean単体検査](verification/21-01-lean-web-01.md)。
- 21.2：[対象の成立を欠く壊、必要条件と来歴](readings/21-02.md)・[Lean単体検査](verification/21-02-lean-web-01.md)。
- 21.3：[同時性・対象相・排他性](readings/21-03.md)・[Lean単体検査](verification/21-03-lean-web-01.md)。
- 21.4：[無常の随伴・壊の現起・共通期限](readings/21-04.md)・[Lean単体検査](verification/21-04-lean-web-01.md)。
- 梵21.5（漢の独立根本偈なし）：[共にあることの対称性と根拠の向き](readings/21-05.md)・[Lean単体検査](verification/21-05-lean-web-01.md)。
- 梵21.6（漢第五偈）：[共・離の被覆と成立の範囲](readings/21-06.md)・[Lean単体検査](verification/21-06-lean-web-01.md)。
- 梵21.7（漢第六偈）：[尽・不尽と相続の所依](readings/21-07.md)・[Lean単体検査](verification/21-07-lean-web-01.md)。
- 梵21.8（漢第七偈）：[法と成壊の相互条件、所依と存在証拠](readings/21-08.md)・[Lean単体検査](verification/21-08-lean-web-01.md)。
- 梵21.9（漢第八偈）：[空・不空と成壊を支える所依](readings/21-09.md)・[Lean単体検査](verification/21-09-lean-web-01.md)。
- 梵21.10（漢第九偈）：[一・異と相互不離](readings/21-10.md)・[Lean単体検査](verification/21-10-lean-web-01.md)。
- 梵21.11（漢第十偈）：[観測・指示対象・検証の区別](readings/21-11.md)・[Lean単体検査](verification/21-11-lean-web-01.md)。
- 梵21.12（漢第十一偈）：[有無の四枝、作用、未観測](readings/21-12.md)・[Lean単体検査](verification/21-12-lean-web-01.md)。
- 梵21.13（漢第十二偈）：[自・他・共と先行論証の適用条件](readings/21-13.md)・[Lean単体検査](verification/21-13-lean-web-01.md)。
- 梵21.14（漢第十三偈）：[無常・終了・継承の区別](readings/21-14.md)・[Lean単体検査](verification/21-14-lean-web-01.md)。
- 梵21.15（漢第十四偈）：[相続と不変の担い手を分ける対論](readings/21-15.md)・[Lean単体検査](verification/21-15-lean-web-01.md)。
- 梵21.16（漢第十五偈）：[因の非再生と相続の断絶を分ける](readings/21-16.md)・[Lean単体検査](verification/21-16-lean-web-01.md)。
- 梵21.17（漢第十六偈）：[止息・断滅見・過去の成立を分ける](readings/21-17.md)・[Lean単体検査](verification/21-17-lean-web-01.md)。
- 梵21.18（漢第十七偈）：[時刻・来歴・継承証拠を分ける](readings/21-18.md)・[Lean単体検査](verification/21-18-lean-web-01.md)。
- 梵21.19（漢第十八偈）：[同じ境界と二有の共存を分ける](readings/21-19.md)・[Lean単体検査](verification/21-19-lean-web-01.md)。
- 梵21.20（漢第十九偈）：[同時・同一者・同じ蘊を分ける](readings/21-20.md)・[Lean単体検査](verification/21-20-lean-web-01.md)。
- 梵21.21（漢第二十偈・章末）：[三方式の被覆と反証の範囲](readings/21-21.md)・[Lean単体検査](verification/21-21-lean-web-01.md)。

### 観如来品 第二十二

- 22.1：[五方式と依存的な指定](readings/22-01.md)・[Lean単体検査](verification/22-01-lean-web-01.md)。
- 22.2：[依存する施設と他性の根拠](readings/22-02.md)・[Lean単体検査](verification/22-02-lean-web-01.md)。
- 22.3：[構成上の依存、名称の適用、役割を分ける](readings/22-03.md)・[Lean単体検査](verification/22-03-lean-web-01.md)。
- 22.4：[他性の基準と二枝の被覆を分ける](readings/22-04.md)・[Lean単体検査](verification/22-04-lean-web-01.md)。
- 22.5：[先にいる主体と条件によって成立する役割](readings/22-05.md)・[Lean単体検査](verification/22-05-lean-web-01.md)。
- 22.6：[先行資格が必要な作用と、関係から成立する役割](readings/22-06.md)・[Lean単体検査](verification/22-06-lean-web-01.md)。
- 22.7：[所受の役割、取る関係、素材の存在を分ける](readings/22-07.md)・[Lean単体検査](verification/22-07-lean-web-01.md)。
- 22.8：[五枝の探索と、依拠に基づく施設を分ける](readings/22-08.md)・[Lean単体検査](verification/22-08-lean-web-01.md)。
- 22.9：[条件による成立と、他性を独立の根拠とする主張を分ける](readings/22-09.md)・[Lean単体検査](verification/22-09-lean-web-01.md)。
- 22.10：[空なる所受に依拠して施設することの難](readings/22-10.md)・[Lean単体検査](verification/22-10-lean-web-01.md)。
- 22.11：[空を語ることと空を固定すること](readings/22-11.md)・[Lean単体検査](verification/22-11-lean-web-01.md)。
- 22.12：[答えを選ぶ前に問いの適用条件を確かめる](readings/22-12.md)・[Lean単体検査](verification/22-12-lean-web-01.md)。
- 22.13：[有への把捉と後の無の分別](readings/22-13.md)・[Lean単体検査](verification/22-13-lean-web-01.md)。
- 22.14：[終了と指示不能を分ける](readings/22-14.md)・[Lean単体検査](verification/22-14-lean-web-01.md)。
- 22.15：[対象を語ることと捉えたと固定すること](readings/22-15.md)・[Lean単体検査](verification/22-15-lean-web-01.md)。
- 22.16：[共通の否定と対象・作用の差異](readings/22-16.md)・[Lean単体検査](verification/22-16-lean-web-01.md)。

### 観顛倒品 第二十三

- 23.1：[分別・顛倒・三毒、条件と生起・報告の区別](readings/23-01.md)・[Lean候補](lean/Ch23V01.lean)・[実Lean未検査](verification/23-01-lean-local-01.md)。

- 23.1 追記：[固定Lean v4.30.0-rc2 CLI実検査完了・公理監査](verification/23-01-lean-cli-02.md)（6定理、標準公理のみ、CI未実施）。

- 23.2：[条件依存、自性否定と世俗的生起](readings/23-02.md)・[Lean実検査](verification/23-02-lean-cli-01.md)（10定理、依存公理なし）。

- 23.3：[主体と煩悩の有無、成立証拠の移送条件](readings/23-03.md)・[Lean実検査](verification/23-03-lean-cli-01.md)（11定理、標準公理のみ）。

- 23.4：[煩悩の帰属、依所と固定主体の区別](readings/23-04.md)・[Lean実検査](verification/23-04-lean-cli-01.md)（14定理、標準公理のみ）。

- 23.5：[両方向の五求、相互依存と成立・収束の区別](readings/23-05.md)・[Lean実検査](verification/23-05-lean-cli-01.md)（19定理、標準公理のみ）。

- 23.6：[顛倒の無自性、条件付き因果と評価規則](readings/23-06.md)・[Lean実検査](verification/23-06-lean-cli-01.md)（20定理、標準公理のみ）。

- 23.7：[六境・六根、接触・受領・評価・反応の区別](readings/23-07.md)・[Lean実検査](verification/23-07-lean-cli-01.md)（26定理、標準公理のみ）。

- 23.8：[陽炎・夢と参照対象、現れの因果条件と観測限界](readings/23-08.md)・[Lean実検査](verification/23-08-lean-cli-01.md)（24定理、標準公理のみ）。

- 23.9：[幻化人・鏡像と浄不浄、評価の因子分解と根拠の区別](readings/23-09.md)・[Lean実検査](verification/23-09-lean-cli-01.md)（23定理、標準公理のみ）。

- 23.10：[浄不浄の方向差、比較相手の忘却と単項因子分解](readings/23-10.md)・[Lean実検査](verification/23-10-lean-cli-01.md)（28定理、標準公理のみ）。

- 23.11：[浄不浄の逆方向、評価基準変更と原因識別](readings/23-11.md)・[Lean実検査](verification/23-11-lean-cli-01.md)（29定理、標準公理のみ）。

- 23.12：[貪瞋の成立条件、新規生成と既存状態残存の分離](readings/23-12.md)・[Lean実検査](verification/23-12-lean-cli-01.md)（34定理、標準公理のみ）。

- 23.13：[常顛倒と無常の空性、有限窓・同一対象と恒久不変の区別](readings/23-13.md)・[Lean実検査](verification/23-13-lean-cli-01.md)（33定理、標準公理のみ）。

- 23.14：[無常への執取、真理条件・確証・無条件主張の分離](readings/23-14.md)・[Lean実検査](verification/23-14-lean-cli-01.md)（31定理、標準公理のみ）。

- 23.15：[把握の四役、同じ三役観測と異なる全体関係・成立証拠](readings/23-15.md)・[Lean実検査](verification/23-15-lean-cli-01.md)（34定理、標準公理のみ）。

- 23.16：[指定作用の正誤帰属・欠測・人物全体の評価の分離](readings/23-16.md)・[Lean実検査](verification/23-16-lean-cli-01.md)（40定理、標準公理のみ）。

- 23.17：[顛倒の新規成立・持続・修正・固定入力と状態変化](readings/23-17.md)・[Lean実検査](verification/23-17-lean-cli-01.md)（37定理、標準公理のみ）。

- 23.18：[混在状態と時間過程、貼り合わせ条件、自らの観測の再吟味](readings/23-18.md)・[Lean実検査](verification/23-18-lean-cli-01.md)（40定理、標準公理のみ）。

- 23.19：[不生の非実体化、否定の被覆・欠測・関係的帰属](readings/23-19.md)・[Lean実検査](verification/23-19-lean-cli-01.md)（41定理、標準公理のみ）。

- 23.20（梵独立偈）：[自他生批判、共同作用・座標境界・条件付き介入](readings/23-20.md)・[Lean実検査](verification/23-20-lean-cli-01.md)（43定理、標準公理のみ）。

- 23.21：[実有の仮定、判断正誤・認証・適用条件の分離](readings/23-21.md)・[Lean実検査](verification/23-21-lean-cli-01.md)（40定理、標準公理のみ）。

- 23.22：[相因待、部分述語の相対否定・意味論的境界](readings/23-22.md)・[Lean実検査](verification/23-22-lean-cli-01.md)（47定理、標準公理のみ）。

- 23.23：[顛倒・無明・諸行の条件付き停止、残留と有効更新](readings/23-23.md)・[Lean実検査](verification/23-23-lean-cli-01.md)（47定理、標準公理のみ）。

- 23.24：[相対的不変性、断の証人・機構変更と潜在発現の区別](readings/23-24.md)・[Lean実検査](verification/23-24-lean-cli-01.md)（49定理、標準公理のみ）。

- 23.25：[無自性と不在・停止・除去、観測と時点証拠の区別](readings/23-25.md)・[Lean実検査](verification/23-25-lean-cli-01.md)（56定理、標準公理のみ）。観顛倒品読解完了。

- 24.1：[空と全不在、生滅・支持の文脈と四諦への橋仮定](readings/24-01.md)・[Lean実検査](verification/24-01-lean-cli-01.md)（38定理、公理依存なし）。

- 24.2：[四諦と四実践、必要条件・観測・介入・実施・証拠の分離](readings/24-02.md)・[Lean実検査](verification/24-02-lean-cli-01.md)（44定理、標準公理のみ）。

- 24.3：[果の成立可能性・向得の役割・実績と前史](readings/24-03.md)・[Lean実検査](verification/24-03-lean-cli-01.md)（41定理、標準公理のみ）。

- 24.4：[僧宝・法宝への二枝、成立条件と観測・記録の区別](readings/24-04.md)・[Lean実検査](verification/24-04-lean-cli-01.md)（44定理、標準公理のみ）。

- 24.5：[三宝への反論、相互依存と循環的自己支持・最小認証の区別](readings/24-05.md)・[Lean実検査](verification/24-05-lean-cli-01.md)（49定理、標準公理のみ）。

- 24.6：[因果・罪福・世俗法への反論、規約実行・物理結果・評価・因果帰属の分離](readings/24-06.md)・[Lean実検査](verification/24-06-lean-cli-01.md)（49定理、標準公理のみ）。

- 24.7：[空・目的・意味、反論の前提再観測、反応差と時間順序](readings/24-07.md)・[Lean実検査](verification/24-07-lean-cli-01.md)（50定理、標準公理のみ）。

- 24.8：[二諦への依拠、表現の移送・関係証拠・理解と権限の分離](readings/24-08.md)・[Lean実検査](verification/24-08-lean-cli-01.md)（48定理、標準公理のみ）。

- 24.9：[二諦の分別、必要・十分条件、有限試験と未知文脈への外挿](readings/24-09.md)・[Lean実検査](verification/24-09-lean-cli-01.md)（41定理、標準公理のみ）。

- 24.10：[世俗への依拠、教示・到達の橋条件と先行経路の分離](readings/24-10.md)・[Lean実検査](verification/24-10-lean-cli-01.md)（48定理、標準公理のみ）。

- 24.11：[誤把握、誤観測・保留・実行・損失帰属の分離](readings/24-11.md)・[Lean実検査](verification/24-11-lean-cli-01.md)（51定理、標準公理のみ）。

- 24.12：[教示・準備・推定と成功集合、期限・誤報告の分離](readings/24-12.md)・[Lean実検査](verification/24-12-lean-cli-01.md)（57定理、標準公理のみ）。

- 24.13：[空亦復空、誤帰属・反証・支持条件の自己適用](readings/24-13.md)・[Lean実検査](verification/24-13-lean-cli-01.md)（53定理、標準公理のみ）。

- 24.14：[空義・成立可能性、観測不変・許容経路と資源制約](readings/24-14.md)・[Lean実検査](verification/24-14-lean-cli-01.md)（54定理、標準公理のみ）。

- 24.15：[過失の帰属、極小矛盾核、時刻と権限の分離](readings/24-15.md)・[Lean実検査](verification/24-15-lean-cli-01.md)（46定理、標準公理のみ）。

- 24.16：[定性と因縁非依存、座標独立・許容経路・支持と来歴](readings/24-16.md)・[Lean実検査](verification/24-16-lean-cli-01.md)（51定理、標準公理のみ）。

- 24.17：[因果・作者・手段・生滅、実行と結果記録・履歴の分離](readings/24-17.md)・[Lean実検査](verification/24-17-lean-cli-01.md)（54定理、標準公理のみ）。

- 24.18：[縁起・空・仮名・中道、条件依存と規則自身の支持・自己適用](readings/24-18.md)・[Lean実検査](verification/24-18-lean-cli-01.md)（60定理、標準公理のみ）。

- 24.19：[普遍範囲、変化証人移送と有限prefixの限界、非循環的自己適用・最小不動点](readings/24-19.md)・[Lean実検査](verification/24-19-lean-cli-01.md)（57定理、標準公理のみ）。

- 24.20：[不空から生滅否定への帰謬、有限経路・実行・観測範囲](readings/24-20.md)・[Lean実検査](verification/24-20-lean-cli-01.md)（63定理、標準公理のみ）。

- 24.21：[苦諦・無常、介入と時間、生成・維持・消去・評価・観測](readings/24-21.md)・[Lean実検査](verification/24-21-lean-cli-01.md)（67定理、標準公理のみ）。

- 24.22：[集諦、先在と新規生起・保持、代替経路と介入の条件](readings/24-22.md)・[Lean実検査](verification/24-22-lean-cli-01.md)（69定理、標準公理のみ）。

- 24.23：[滅諦、実際の消滅と再生起の排除・有限観測の限界](readings/24-23.md)・[Lean実検査](verification/24-23-lean-cli-01.md)（55定理、標準公理のみ）。

- 24.24：[修道、条件生成・有限到達・前方不変障害と実行の区別](readings/24-24.md)・[Lean実検査](verification/24-24-lean-cli-01.md)（62定理、標準公理のみ）。

- 24.25：[道の到達先、目標不存在・到達不能・新規達成・移送条件](readings/24-25.md)・[Lean実検査](verification/24-25-lean-cli-01.md)（59定理、標準公理のみ）。

- 24.26：[不了知の固定性、候補世界の認識・包摂・適応観測No-Go](readings/24-26.md)・[Lean実検査](verification/24-26-lean-cli-01.md)（55定理、標準公理のみ）。

- 24.27：[見断証修・四果、依存橋・履歴・方便の強到達](readings/24-27.md)・[Lean実検査](verification/24-27-lean-cli-01.md)（44定理、標準公理のみ）。

- 24.28：[未得からの獲得、主体別保持・履歴・追跡と移送障害](readings/24-28.md)・[Lean実検査](verification/24-28-lean-cli-01.md)（56定理、標準公理のみ）。

- 24.29：[四向四果・八聖・僧宝の依存橋、役割被覆と割当の障害](readings/24-29.md)・[Lean実検査](verification/24-29-lean-cli-01.md)（47定理、標準公理のみ）。

- 24.30：[三宝の条件、否定・選言・連言の橋、根付き支持と循環](readings/24-30.md)・[Lean実検査](verification/24-30-lean-cli-01.md)（59定理、標準公理のみ）。

- 24.31：[仏と菩提、相互依存の帰謬、循環と介入識別No-Go](readings/24-31.md)・[Lean実検査](verification/24-31-lean-cli-01.md)（75定理、標準公理のみ）。

- 24.32：[非仏の自性と修行、固定性・障害境界・新規手段と成功方策](readings/24-32.md)・[Lean実検査](verification/24-32-lean-cli-01.md)（35定理、標準公理のみ）。

- 24.33：[罪福を作ること、生成・維持・対照差と行為来歴](readings/24-33.md)・[Lean実検査](verification/24-33-lean-cli-01.md)（63定理、標準公理のみ）。

- 24.34：[果報と代替条件、必要・十分・依存、四入力識別No-Go](readings/24-34.md)・[Lean実検査](verification/24-34-lean-cli-01.md)（76定理、標準公理のみ）。

- 24.35：[条件依存・媒介差・総合差・介入識別No-Go](readings/24-35.md)・[Lean実検査](verification/24-35-lean-cli-01.md)（49定理、標準公理のみ）。

- 24.36：[世俗の行為・条件付き移送・観測限定No-Go](readings/24-36.md)・[Lean実検査](verification/24-36-lean-cli-01.md)（57定理、標準公理のみ）。

- 24.37：[行為・作者役割・観測の非対称性](readings/24-37.md)・[未検査候補](lean/Ch24V37Candidate01.lean)・[障害記録](verification/24-37-blocked-01.md)（44 theorem候補、Lean未実行・繰越）。

- 24.37 復旧追記：[Lean実検査](verification/24-37-lean-cli-01.md) 44定理すべて公理依存なし。候補・正本とも実行成功。

- 24.38：[決定性・実変異・観測分離性・生滅](readings/24-38.md)・[Lean実検査](verification/24-38-lean-cli-01.md)（40定理、標準公理のみ）。

- 24.39：[未得・断滅・安定的消去・同時達成と保存条件](readings/24-39.md)・[Lean実検査](verification/24-39-lean-cli-01.md)（45定理、公理依存なし）。

- 24.40：[四諦品終結・共同支持・独立橋・観測と実行](readings/24-40.md)・[Lean実検査](verification/24-40-lean-cli-01.md)（53定理、公理依存なし）。第24品読解・限定模型のLean検査終了。

- 25.1：[観涅槃品・問者の異論、比較差・許容辺・実遷移・再発と来歴](readings/25-01.md)・[Lean実検査](verification/25-01-lean-cli-01.md)（53定理、標準公理のみ）。

- 25.2：[自性批判の反転・不変量と因子化・観測差の診断限界](readings/25-02.md)・[Lean実検査](verification/25-02-lean-cli-01.md)（54定理、標準公理のみ）。

- 25.3：[六否定、縄蛇の譬え、実対象の消失と誤認訂正・観測被覆](readings/25-03.md)・[Lean実検査](verification/25-03-lean-cli-01.md)（62定理、標準公理のみ）。

- 25.4：[有と老死相、停止原因と独立介入・第三条件の識別限界](readings/25-04.md)・[Lean実検査](verification/25-04-lean-cli-01.md)（52定理、標準公理のみ）。

- 25.5：[有為と無為、生成・維持・不変性・来歴依存](readings/25-05.md)・[Lean実検査](verification/25-05-lean-cli-01.md)（57定理、標準公理のみ）。

- 25.6：[無受と依拠、代替支持・遮断・被覆](readings/25-06.md)・[Lean実検査](verification/25-06-lean-cli-01.md)（57定理、標準公理のみ）。

- 25.7：[有と無、現在否定・消失・適用条件](readings/25-07.md)・[Lean実検査](verification/25-07-lean-cli-01.md)（58定理、標準公理のみ）。

- 25.8：[無の依拠、参照と否定・根付き導出](readings/25-08.md)・[Lean実検査](verification/25-08-lean-cli-01.md)（69定理、標準公理のみ）。

- 25.9：[依拠する相続と不継続](readings/25-09.md)・[未検査候補](lean/Ch25V09Candidate01.lean)・[障害記録](verification/25-09-blocked-01.md)（49 theorem候補、Lean未実行・繰越）。

- 25.9 復旧追記：[直接Lean検査](verification/25-09-lean-cli-01.md) 49定理全件成功、標準公理のみ。

- 25.10：[有非有への渇愛を捨てることと判断・行為](readings/25-10.md)・[Lean実検査](verification/25-10-lean-cli-01.md)（52定理、標準公理のみ）。

- 25.11：[有無の合・共同成立・報告衝突と目標](readings/25-11.md)・[Lean実検査](verification/25-11-lean-cli-01.md)（50定理、標準公理のみ）。

- 25.12：[相因して有ることと独立根拠・撤回時の再計算](readings/25-12.md)・[Lean実検査](verification/25-12-lean-cli-01.md)（66定理、標準公理のみ）。

- 25.13：[有為の合成と観測不変性・来歴](readings/25-13.md)・[Lean実検査](verification/25-13-lean-cli-01.md)（55定理、標準公理のみ）。

- 25.14：[同処の排反・範囲・重複窓・観測のNo-Go](readings/25-14.md)・[Lean実検査](verification/25-14-lean-cli-01.md)（56定理、標準公理のみ）。

- 漢訳25.15（梵25.16）：[非有非無の識別根拠・因子化・最大限のHOLD](readings/25-15.md)・[Lean実検査](verification/25-15-lean-cli-01.md)（57定理、標準公理のみ）。漢梵の第15・16偈の順序差を保持。

- 漢訳25.16（梵25.15）：[否定の適用条件・候補集合の正確な像・共同支持](readings/25-16.md)・[Lean実検査](verification/25-16-lean-cli-01.md)（68定理、標準公理のみ）。

- 25.17：[滅後の非主張・再観測と参照同一性・候補矛盾の排除](readings/25-17.md)・[Lean実検査](verification/25-17-lean-cli-01.md)（62定理、標準公理のみ）。

- 25.18：[現在観測、商への更新降下と新規合成観測・全作用語の応答](readings/25-18.md)・[Lean実検査](verification/25-18-lean-cli-01.md)（67定理、標準公理のみ）。

- 25.19：[世間と涅槃・観測像一致と繊維・操作・権限の差](readings/25-19.md)・[Lean実検査](verification/25-19-lean-cli-01.md)（42定理、標準公理のみ）。

- 25.20：[際・共同証人と型付き履歴の非同一性](readings/25-20.md)・[Lean実検査](verification/25-20-lean-cli-01.md)（44定理、標準公理のみ）。

- 25.21：[三群十二見・時間的判断と有限観測、不可逆遷移による終端](readings/25-21.md)・[Lean実検査](verification/25-21-lean-cli-01.md)（63定理、標準公理のみ）。

- 25.22：[有辺無辺・周囲の順序構造と共終埋め込み](readings/25-22.md)・[Lean実検査](verification/25-22-lean-cli-01.md)（64定理、標準公理のみ）。

- 25.23：[同異・常無常、文脈依存の再同定と貼り合わせ](readings/25-23.md)・[Lean実検査](verification/25-23-lean-cli-01.md)（51定理、標準公理のみ）。

- 25.24：[戲論止息・教説の適応性・観測繊維の共通成功条件・撤回](readings/25-24.md)・[Lean実検査](verification/25-24-lean-cli-01.md)（52定理、標準公理のみ）。観涅槃品完了。次は観十二因緣品（漢訳九偈・梵文十二偈）。

- 26.1：[無明・形成作用・観測と政策及び習慣の区別](readings/26-01.md)・[Lean実検査](verification/26-01-lean-cli-01.md)（51定理、標準公理のみ）。

- 26.2：[行・識・名色、WORLDを介した認識と来歴](readings/26-02.md)・[未実行記録](verification/26-02-blocked-01.md)（30候補、環境接続手段利用不能、実Leanはblocked）。

- #406 26.2 復旧追記：Lean CLI 30定理成功、公理依存なし。[検証](verification/26-02-lean-cli-01.md)。

- #407 [26.3](readings/26-03.md)：観測窓と接触可能性・実現・結果観測の分離、三者の共通証人の障害。Lean 38定理成功。次26.4。

- #408 [26.4](readings/26-04.md)：受・渇望・選好・権限・実行の分離、因子化障害。Lean 56定理成功。次26.5。

- #409 [26.5](readings/26-05.md)：取・固着と支持、帰納的最小閉包、履歴の保存。Lean 61定理成功。次26.6。

- #410 [26.6](readings/26-06.md)：思考の形成・時間的相続・自然観測と介入の差、生成規則の更新と保護条件。Lean 42定理成功。次26.7。

- #411 [26.7](readings/26-07.md)：共同支持・集積・根拠の共有・観測選択と大域整合性の障害。Lean 47定理成功。次26.8。

- #412 [26.8](readings/26-08.md)：無明と形成、知識・政策の区別、確認フィルタの停滞、反証窓保持。Lean 51定理成功。次26.9。

- #413 [26.9](readings/26-09.md)：必要条件と遅延、支持カット、非再生起・到達・不変性・保護。Lean 44定理成功。観十二因縁品完了。次27.1。

- #414 [27.1](readings/27-01.md)：過去の諸見、履歴と現在表象、記録繊維の降下・保留・追加窓の識別条件。Lean 34定理成功。次27.2。

- #415 [27.2](readings/27-02.md)：未来の諸見、到達可能性・非空の保証、有限経路と無限軌道の区別。Lean 50定理成功。次27.3。

- #416 [27.3](readings/27-03.md)：状態・鍵・時点・役割・履歴の区別、実現鍵上の降下と履歴再構成No-Go。Lean 44定理成功。次27.4。

- #417 [27.4](readings/27-04.md)：独立担い手・鍵の根拠、識別窓の完全性と健全性、介入と交絡の区別。Lean 47定理成功。次27.5。

- #418 [27.5](readings/27-05.md)：条件への因子化と実現像の同値、同一性、役割の充足証拠。吉蔵の異読も確認。Lean 45定理成功。次27.6。

- #419 [27.6](readings/27-06.md)：状態変化と固定性、作用の役割、射影と時間付き自己観測、行為の可能性と保証。Lean 53定理成功。次27.7。

- #420 [27.7](readings/27-07.md)：独立性と検出可能性、観測述語の保存、隠れ述語と文脈被覆、陰性推論の条件。Lean 40定理成功。次27.8。

- #421 [27.8](readings/27-08.md)：仮設の支持、多対多関係、共同支持と整合選択、往復固定点の必要十分条件。Lean 43定理成功。次27.9。

- #422 [27.9](readings/27-09.md)：相続と同一性、非可逆遷移と復号条件、副情報と分岐・合流の保存。Lean 45定理成功。次27.10。

- #423 [27.10](readings/27-10.md)：直接・媒介・全依存、許容像への因子化と過去の残存・復号の区別。Lean 42定理成功。次27.11。

- #424 [27.11](readings/27-11.md)：行為来歴・影響・帰属証拠・権限、共通媒介と三文脈の貼合障害、時点付き撤回。Lean 50定理成功。次27.12。

- #425 [27.12](readings/27-12.md)：新規性・生成実現・無因と観測窓、接地閉包と無始の区別。Lean 55定理成功。次27.13。

- #426 [27.13](readings/27-13.md)：四見の成立条件と真理・証拠状態、欠測・成立障害・文脈別衝突の区別。Lean 54定理成功。次27.14。

- #427 [27.14](readings/27-14.md)：反駁の方向付き移送と支持領域被覆、未来可能集合と過去復号、実逆遷移と逆関係の区別。Lean 31定理成功。次27.15。

- #428 [27.15](readings/27-15.md)：常住と生起、同一鍵と状態変化、条件付き不変性・観測窓の被覆・相続。Lean 35定理成功。次27.16。

- #429 [27.16](readings/27-16.md)：別異と相続、共通中継、閉集合カット、証拠付き経路と実・可能遷移。Lean 35定理＋1宣言成功。次27.17。

- #430 [27.17](readings/27-17.md)：部分帰属と全体、量化、移送規則、重複整合・被覆・大域制約。Lean 35定理成功。次27.18。

- #431 [27.18](readings/27-18.md)：否定と見解拒否、適用枠、欠測・反証・適用外・適用未確認。Lean 50定理成功。次27.19。

- #432 [27.19](readings/27-19.md)：来去、先行・後続、循環と無始、鍵保存と観測窓境界を区別。Lean 46定理成功。次27.20。

- #433 [27.20](readings/27-20.md)：変化・生起・消失・欠測、観測器の較正と比較関係の成立条件。Lean 45定理成功。次27.21。

- #434 [27.21](readings/27-21.md)：有辺・無辺、局所終端と大域終端、有限状態と無限軌道、後段への有向接続。Lean 53定理成功。次27.22。

- #435 [27.22](readings/27-22.md)：灯火の相続、条件による停止・再点火、観測と遷移来歴、更新規則の区別。Lean 48定理成功。次27.23。

- #436 [27.23](readings/27-23.md)：先段の消滅・痕跡・後段の依存生起、代替支持と局所終端。Lean 49定理成功。次27.24。

- #437 [27.24](readings/27-24.md)：不壊と永続、保存規則と実行・生成、全域評価と来歴、出力履歴からの復号No-Go。Lean 56定理成功。次27.25。

- #438 [27.25](readings/27-25.md)：部分と全体の有界性、移送方向、有限被覆と一様上界、有限観測からの全域停止保証No-Go。Lean 61定理成功。次27.26。

- #439 [27.26](readings/27-26.md)：取者の分割条件、時点間対応、支持・来歴・機能保存、移行途中の能力喪失。Lean 52定理成功。次27.27。

- #440 [27.27](readings/27-27.md)：取・所取、局所撤回、投影と復号No-Go、引戻しと直接像の非対称性。Lean 67定理成功。次27.28。

- #441 [27.28](readings/27-28.md)：相待・相対否定、候補合意と真モデル保持、非空制限、両確定不成立の分類。Lean 73定理成功。次27.29。

- #442 [27.29](readings/27-29.md)：見の成立条件・妥当性・証拠の分離、因子化と共同証人の条件。Lean 43定理成功。次27.30。

- #443 [27.30](readings/27-30.md)：一切見の捨断、更新拘束解除と記録・権限保存、継続的修正の条件と限界。Lean 51定理成功。第一巡全27品末偈まで到達。第二巡は帰敬偈と青目釈から現行空OS自身の設計・仮定を問い直す（第一巡記録・未検査履歴を保持し、別名追記）。

## 第二巡：中論で空OS自身を問い直す

- #444 [帰敬偈01](readings/pass2-dedication-01.md)：青目の空への貪著を保留理由そのものの観照へ。実正本phase_axes・v0.21 kernel隔離、六ケース同一要求、raw再計算・型付き選択を比較。36定理実Lean、次は八事の選択範囲（1c12以降）。

- #445 [帰敬偈02](readings/pass2-dedication-02.md)：青目の八事の論証から有限観測の範囲を検討。旧4軸＋正確な長さで剰余復元、N≤10、一次モーメント追加 N≤21を16定理Leanで検査。第二モーメント N≤32は通常数学＋435,897ヒストグラムの隔離比較。前回の理由付き観照候補も追記検証。

- #446 [帰敬偈03](readings/pass2-dedication-03.md)：穀物の依存相続と数的同一性、同じ保留理由と変化する対象。32定理Lean、実PhaseBankの225合成遷移で対象ヒント再提案・旧根拠保留。次2a20–26。

- [#447 第二巡 帰敬偈04 不一不異と面観測](readings/pass2-dedication-04.md)・[Lean](lean/Pass2Dedication04.lean)・[隔離候補](verification/pass2-dedication-04-face-monitor.py)・[検査記録](verification/pass2-dedication-04-lean-cli-01.md)。
