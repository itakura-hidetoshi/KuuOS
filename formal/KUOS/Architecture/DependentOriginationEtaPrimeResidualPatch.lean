import KUOS.Architecture.DependentOriginationEtaPrimeHiddenFace

/-! Recovering a common witness from finite residual tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeResidualPatch
open KUOS.Architecture.DependentOriginationEtaPrimeHiddenFace
open KUOS.Architecture.DependentOriginationEtaPrimeAxisWitness
open KUOS.Architecture.DependentOriginationEtaPrimeBasisCut
open KUOS.Architecture.DependentOriginationEtaPrimePathCycle
open KUOS.Architecture.DependentOriginationEtaPrimePeriodBox
open KUOS.Architecture.DependentOriginationEtaPrimeRootCover
open KUOS.Architecture.DependentOriginationEtaPrimeTranslate
open KUOS.Architecture.DependentOriginationEtaPrimeShortScan
open KUOS.Architecture.DependentOriginationEtaPrimeRelationEval
open KUOS.Architecture.DependentOriginationEtaPrimeDiagonalRead
open KUOS.Architecture.DependentOriginationEtaPrimeOffsetLine
open KUOS.Architecture.DependentOriginationEtaPrimeResidueGrid
open KUOS.Architecture.DependentOriginationEtaPrimePlane
open KUOS.Architecture.DependentOriginationEtaPrimeCrossPower
open KUOS.Architecture.DependentOriginationEtaPrimeDualTest
open KUOS.Architecture.DependentOriginationEtaPrimeShiftLaw
open KUOS.Architecture.DependentOriginationEtaPrimeAxis
open KUOS.Architecture.DependentOriginationEtaPrimeLaw
open KUOS.Architecture.DependentOriginationEtaPrimeOffset
open KUOS.Architecture.DependentOriginationEtaPrimeReadout
open KUOS.Architecture.DependentOriginationEtaPrimeRelationPair
open KUOS.Architecture.DependentOriginationEtaPrimeDiagonal
open KUOS.Architecture.DependentOriginationEtaPrimePivotWord
open KUOS.Architecture.DependentOriginationEtaPrimeSlope
open KUOS.Architecture.DependentOriginationEtaPrimeReturn
open KUOS.Architecture.DependentOriginationEtaPrimeFibre
open KUOS.Architecture.DependentOriginationEtaPrimeCube
open KUOS.Architecture.DependentOriginationEtaPrimeLiftGrid
open KUOS.Architecture.DependentOriginationEtaPrimeFront
open KUOS.Architecture.DependentOriginationEtaPrimePatch
open KUOS.Architecture.DependentOriginationEtaPrimeBridge
open KUOS.Architecture.DependentOriginationEtaPrimeCycle
open KUOS.Architecture.DependentOriginationEtaPrimeObjects
open KUOS.Architecture.DependentOriginationEtaPrimeSieve
open KUOS.Architecture.DependentOriginationEtaPrimeDescentSites
open KUOS.Architecture.DependentOriginationEtaPrimeTriad
open KUOS.Architecture.DependentOriginationEtaPrimeCut
open KUOS.Architecture.DependentOriginationEtaPrimeOrbit
open KUOS.Architecture.DependentOriginationEtaPrimeFamily
open KUOS.Architecture.DependentOriginationEtaPrimeCenter
open KUOS.Architecture.DependentOriginationEtaPrimeSpan
open KUOS.Architecture.DependentOriginationEtaPrimeChord
open KUOS.Architecture.DependentOriginationEtaPrimeFiber
open KUOS.Architecture.DependentOriginationEtaPrimeDuplex
open KUOS.Architecture.DependentOriginationEtaPrimeStage
open KUOS.Architecture.DependentOriginationEtaPrimeRank
open KUOS.Architecture.DependentOriginationEtaPrimeSuffix
open KUOS.Architecture.DependentOriginationEtaV141 (AdmissibleOnly)
open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV190 (identity190 defect190)
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25 (forwardModification reverseModification)
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)

open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)

open KUOS.Architecture.DependentOriginationEtaV55 (changeLegs interchange)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry compositeCriterion)
open KUOS.Architecture.DependentOriginationEtaV117 (admRestriction admCriterion admLift admExtension stackNerveOf)
open KUOS.Architecture.DependentOriginationEtaV52 (evaluate evaluationSquareAt evaluationSquare evaluationEquivalence repEvaluation)
open KUOS.Architecture.DependentOriginationEtaV53 (extensionUnit)

open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV127 (allStackWeights)
open KUOS.Architecture.DependentOriginationEtaV66 (catWeights)

open KUOS.Architecture.DependentOriginationEtaV5 (pseudoAssocEq)
open KUOS.Architecture.DependentOriginationEtaV59 (comparisonSquare)
open KUOS.Architecture.DependentOriginationEtaV65 (includeFull includeLocal includeCriterionIff)
open KUOS.Architecture.DependentOriginationEtaV114 (intermediateDescent)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions AdmissibleOnly restriction
  recoverContext extendContext presentation inverseRestriction universalCriterion
  restrictionLocal rawAdmissible)

open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV59 (precomposeEquivalence rightIdentity)
open KUOS.Architecture.DependentOriginationEtaV62 (leftIdentityEq)
open KUOS.Architecture.DependentOriginationEtaV63 (restrictedPull restrictedComp restrictedId)

open KUOS.Architecture.DependentOriginationEtaV143

open KUOS.Architecture.DependentOriginationEtaV144 (liftedIso liftedMap)
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146

open KUOS.Architecture.DependentOriginationEtaV147
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV25 (actualUnit actualCounit forwardUnit forwardCounit reverseCounit)

open KUOS.Architecture.DependentOriginationEtaV150

open KUOS.Architecture.DependentOriginationEtaV151Frames

open KUOS.Architecture.DependentOriginationEtaV152

open KUOS.Architecture.DependentOriginationEtaV153

open KUOS.Architecture.DependentOriginationEtaV154

open KUOS.Architecture.DependentOriginationEtaV155

open KUOS.Architecture.DependentOriginationEtaV156
open KUOS.Architecture.DependentOriginationEtaV157

open KUOS.Architecture.DependentOriginationEtaV158

open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675

open KUOS.Architecture.DependentOriginationEtaV161

open KUOS.Architecture.DependentOriginationEtaV162

open KUOS.Architecture.DependentOriginationEtaV163

open KUOS.Architecture.DependentOriginationEtaV164

open KUOS.Architecture.DependentOriginationEtaV165

open KUOS.Architecture.DependentOriginationEtaV166

open KUOS.Architecture.DependentOriginationEtaV167

open KUOS.Architecture.DependentOriginationEtaV168

open KUOS.Architecture.DependentOriginationEtaV168Supplement

open KUOS.Architecture.DependentOriginationEtaV169

open KUOS.Architecture.DependentOriginationEtaV170

open KUOS.Architecture.DependentOriginationEtaV171

open KUOS.Architecture.DependentOriginationEtaV172

open KUOS.Architecture.DependentOriginationEtaV173
open KUOS.Architecture.DependentOriginationEtaV174
open KUOS.Architecture.DependentOriginationEtaV175
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV178
open KUOS.Architecture.DependentOriginationEtaV179
open KUOS.Architecture.DependentOriginationEtaV180

open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV182
open KUOS.Architecture.DependentOriginationEtaV183

open KUOS.Architecture.DependentOriginationEtaV184
open KUOS.Architecture.DependentOriginationEtaV185
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaV187
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV189

open KUOS.Architecture.DependentOriginationEtaV190
open KUOS.Architecture.DependentOriginationEtaV191

open KUOS.Architecture.DependentOriginationEtaV192

open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV65 (emptyHomIff)

open KUOS.Architecture.DependentOriginationEtaPrimeMiddle
open KUOS.Architecture.DependentOriginationEtaV194 (detect194 kill194 site194 empty194)
open KUOS.Architecture.DependentOriginationEtaV190 (exact190)
open KUOS.Architecture.DependentOriginationEtaPrimeAnchor
open KUOS.Architecture.DependentOriginationEtaPrimeEnds
open KUOS.Architecture.DependentOriginationEtaPrimeSix
open KUOS.Architecture.DependentOriginationEtaPrimeTower
open KUOS.Architecture.DependentOriginationEtaPrimeLift
open KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeTorsion
open KUOS.Architecture.DependentOriginationEtaPrimeBoundary
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaPrimeWeight
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV183 (frame183 chain183)
open KUOS.Architecture.DependentOriginationEtaV189 (squares189)
open KUOS.Architecture.DependentOriginationEtaPrimeOverlap
open KUOS.Architecture.DependentOriginationEtaPrimeIncidence
open KUOS.Architecture.DependentOriginationEtaPrimeRelay
open KUOS.Architecture.DependentOriginationEtaPrimeDescent
open KUOS.Architecture.DependentOriginationEtaPrimeNorm
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible)
open KUOS.Architecture.DependentOriginationEtaV118 (generators)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions restriction inverseRestriction)
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV143
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146 (observe)
open KUOS.Architecture.DependentOriginationEtaV158
open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV165
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV183 (face183)
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeFocus

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

open KUOS.Architecture.DependentOriginationEtaV115 (compareCover glue)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV14
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195

open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)

open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)




section Patch
variable {I Y : Type*}

-- Only the candidates surviving the initial tests need be finite.
theorem compactRPT (C : Set Y) (P : I → Y → Prop)
    (A : Set I) (ha : A.Finite) (fin : {y ∈ C | ∀ i ∈ A, P i y}.Finite)
    (run : ∀ S : Set I, S.Finite → ∃ y ∈ C, ∀ i ∈ S, P i y) :
    ∃ y ∈ C, ∀ i, P i y := by
  classical
  let D := {y ∈ C | ∀ i ∈ A, P i y}
  letI : Fintype D := fin.fintype
  by_contra no
  have miss : ∀ y : D, ∃ i, ¬ P i y.val := by
    intro y
    by_contra h
    exact no ⟨y.val,y.property.1,fun i => Classical.byContradiction fun n => h ⟨i,n⟩⟩
  choose g hg using miss
  obtain ⟨y,hy,h⟩ := run (A ∪ Set.range g) (ha.union (Set.finite_range g))
  let z : D := ⟨y,hy,fun i hi => h i (Or.inl hi)⟩
  exact hg z (h (g z) (Or.inr ⟨z,rfl⟩))
#print axioms compactRPT

theorem finiteRPT (C : Set Y) (P : I → Y → Prop) (fin : C.Finite) :
    (∃ y ∈ C, ∀ i, P i y) ↔
      ∀ S : Set I, S.Finite → ∃ y ∈ C, ∀ i ∈ S, P i y := by
  constructor
  · rintro ⟨y,hy,h⟩ S _
    exact ⟨y,hy,fun i _ => h i⟩
  exact compactRPT C P ∅ Set.finite_empty (fin.subset fun _ h => h.1)
#print axioms finiteRPT

theorem conflictRPT :
    (∀ i : Bool, ∃ y : ZMod 11, y = if i then 1 else 0) ∧
    ¬ ∃ y : ZMod 11, ∀ i : Bool, y = if i then 1 else 0 := by
  constructor
  · exact fun i => ⟨_,rfl⟩
  rintro ⟨y,h⟩
  exact (by decide : (0 : ZMod 11) ≠ 1) ((h false).symm.trans (h true))
#print axioms conflictRPT
end Patch

section Algebra
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

theorem undoRPT (ab : ∀ a b : G, a*b=b*a) (t : hullRC v)
    (b : hullRC v × Multiplicative ℤ)
    (h : joinHF v ab b = viewBG v t ^ 2) :
    joinHF v ab (b^6 / (t,1)) = viewBG v t := by
  have k : joinHF v ab (t,1) = viewBG v t ^ 11 := by
    change viewBG v t ^ 11 * viewBG v (diagPD v) ^ (0 : ℤ) = _
    rw [zpow_zero,mul_one]
  rw [map_div,map_pow,h,k,← pow_mul,div_eq_iff_eq_mul]
  exact pow_succ' (viewBG v t) 11
#print axioms undoRPT

theorem squareRPT (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b))) :
    targetPR χ v ↔ (viewBG v (pivotPW5 χ v))^2 ∈ Set.range (joinHF v ab) := by
  rw [(jointHF χ v ab plane).1]
  constructor
  · rintro ⟨t,k,e⟩
    have h : joinHF v ab (t,Multiplicative.ofAdd k) = viewBG v (pivotPW5 χ v) := e.symm
    exact ⟨(t,Multiplicative.ofAdd k)^2,by rw [map_pow,h]⟩
  rintro ⟨b,h⟩
  let z := b^6 / (pivotPW5 χ v,1)
  exact ⟨z.1,z.2.toAdd,(undoRPT v ab _ b h).symm⟩
#print axioms squareRPT

theorem candidatesRPT (ab : ∀ a b : G, a*b=b*a)
    (fin : (Set.range (fun x : (viewBG v).range => x^(11 : ℕ))).Finite) :
    (Set.range (joinHF v ab)).Finite := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  let d := viewBG v (diagPD v)
  let m := fun p : (viewBG v).range × Fin 11 => p.1.val * d^(p.2.val : ℤ)
  apply ((fin.prod (Set.finite_univ : (Set.univ : Set (Fin 11)).Finite)).image m).subset
  rintro _ ⟨⟨t,k⟩,rfl⟩
  let n := k.toAdd
  let j : Fin 11 := ⟨(n % 11).toNat,by omega⟩
  let y := projectedBG v (t * (diagPD v)^(n / 11))
  refine ⟨(y^11,j),⟨⟨y,rfl⟩,Set.mem_univ _⟩,?_⟩
  change (viewBG v (t * (diagPD v)^(n / 11)))^11 * d^(j.val : ℤ) =
    viewBG v t ^ 11 * d^n
  rw [map_mul,map_zpow,mul_pow,mul_assoc]
  have eq : (j.val : ℤ) = n % 11 := Int.toNat_of_nonneg (by omega)
  rw [eq]
  change viewBG v t ^ 11 * ((d^(n / 11))^(11 : ℕ) * d^(n % 11)) = _
  rw [← zpow_natCast (d^(n / 11)) 11,← zpow_mul,← zpow_add]
  have h : n / 11 * ((11 : ℕ) : ℤ) + n % 11 = n := by omega
  rw [h]
#print axioms candidatesRPT
end Algebra

section Actual






variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Br" => DependentOriginationEtaV158.Bracket
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




abbrev indexRPT (x : Obs) :=
  Σ a : Extensions (J x.t) Cat.{u,u},
    ↥(core176 (((observe (path159 hc f x.root x.le)).app a).hom))
#print axioms indexRPT

def agreesRPT (x : Obs) (z : Joint hc f x.le x.root)
    (s : indexRPT hc f x) (y : Joint hc f x.le x.root) : Prop :=
  observeGroup186 hc f x.le s.1 s.2.val x.root y.val =
    observeGroup186 hc f x.le s.1 s.2.val x.root z.val
#print axioms agreesRPT

set_option maxHeartbeats 16000000 in
theorem commonRPT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b))) :
    targetPR χ V ↔ ∃ y ∈ Set.range (joinHF V (commH hc f x)),
      ∀ i, agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2) i y := by
  refine (squareRPT χ V (commH hc f x) plane).trans ?_
  constructor
  · intro h
    exact ⟨(viewBG V (pivotPW5 χ V))^2,h,fun _ => rfl⟩
  rintro ⟨y,hy,e⟩
  have eq : y = (viewBG V (pivotPW5 χ V))^2 := by
    apply inj208 hc f x.le x.root
    funext a b
    exact e ⟨a,b⟩
  obtain ⟨b,hb⟩ := hy
  exact ⟨b,hb.trans eq⟩
#print axioms commonRPT

theorem patchRPT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (A : Set (indexRPT hc f x)) (ha : A.Finite)
    (fin : {y ∈ Set.range (joinHF V (commH hc f x)) |
      ∀ i ∈ A, agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2) i y}.Finite)
    (run : ∀ S : Set (indexRPT hc f x), S.Finite →
      ∃ y ∈ Set.range (joinHF V (commH hc f x)), ∀ i ∈ S, agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2) i y) :
    targetPR χ V :=
  (commonRPT hc f x V χ plane).mpr (compactRPT _ _ A ha fin run)
#print axioms patchRPT

theorem exactRPT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (fin : (Set.range (fun y : (viewBG V).range => y^(11 : ℕ))).Finite) :
    targetPR χ V ↔ ∀ S : Set (indexRPT hc f x), S.Finite →
      ∃ y ∈ Set.range (joinHF V (commH hc f x)), ∀ i ∈ S, agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2) i y :=
  (commonRPT hc f x V χ plane).trans
    (finiteRPT _ _ (candidatesRPT V (commH hc f x) fin))
#print axioms exactRPT

theorem obstructionRPT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (fin : (Set.range (fun y : (viewBG V).range => y^(11 : ℕ))).Finite)
    (no : ¬ targetPR χ V) :
    ∃ S : Set (indexRPT hc f x), S.Finite ∧
      ∀ y ∈ Set.range (joinHF V (commH hc f x)), ∃ i ∈ S, ¬ agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2) i y := by
  rw [exactRPT hc f x V χ plane fin] at no
  push Not at no
  exact no
#print axioms obstructionRPT
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeResidualPatch
