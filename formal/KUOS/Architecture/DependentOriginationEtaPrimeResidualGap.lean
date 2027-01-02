import KUOS.Architecture.DependentOriginationEtaPrimeResidualPatch

/-! Residual detection without finiteness of the power image.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeResidualGap
open KUOS.Architecture.DependentOriginationEtaV217
open KUOS.Architecture.DependentOriginationEtaPrimeResidualPatch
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




section Dual
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

abbrev dualRGP := {ψ : charsR (viewBG v).range 11 // readRO v ψ (diagPD v) = 0}
#print axioms dualRGP

def codeRGP (ψ : dualRGP v) : ZMod 11 × ZMod 11 :=
  ((valuesRO v ψ.val).1,(valuesRO v ψ.val).2.1)
#print axioms codeRGP

theorem injectRGP (ab : ∀ a b : G, a*b=b*a) :
    Function.Injective (codeRGP v) := by
  intro α β eq
  let A := projectedBG v (startRC v)
  let B := projectedBG v (shiftRC v (startRC v))
  let C := projectedBG v (shiftRC v (shiftRC v (startRC v)))
  have a : α.val.val A = β.val.val A := congrArg Prod.fst eq
  have b : α.val.val B = β.val.val B := congrArg Prod.snd eq
  have h : ∀ ψ : dualRGP v, ψ.val.val A + ψ.val.val B + ψ.val.val C = 0 := by
    intro ψ
    have e : projectedBG v (diagPD v) = A*B*C := by
      unfold diagPD
      rw [map_mul,map_mul]
    have t := congrArg ψ.val.val e
    rw [ψ.val.property,ψ.val.property] at t
    exact t.symm.trans ψ.property
  have c : α.val.val C = β.val.val C := by
    have t := h α
    rw [a,b] at t
    exact add_left_cancel (t.trans (h β).symm)
  apply Subtype.ext
  apply Subtype.ext
  funext w
  obtain ⟨i,j,k,rfl⟩ := spanLW v ab w
  change α.val.val (A^i*B^j*C^k) = β.val.val (A^i*B^j*C^k)
  rw [α.val.property,α.val.property,β.val.property,β.val.property,
    intPD,intPD,intPD,intPD,intPD,intPD,a,b,c]
#print axioms injectRGP

theorem boundRGP (ab : ∀ a b : G, a*b=b*a) :
    Finite (dualRGP v) ∧ Nat.card (dualRGP v) ≤ 121 := by
  have inj := injectRGP v ab
  letI := Fintype.ofInjective (codeRGP v) inj
  refine ⟨inferInstance,?_⟩
  rw [Nat.card_eq_fintype_card]
  have h := Fintype.card_le_of_injective (codeRGP v) inj
  simpa only [Fintype.card_prod,ZMod.card] using h
#print axioms boundRGP

theorem vanishRGP (ψ : dualRGP v) (t : hullRC v) (k : ℤ) :
    ψ.val.val (projectedBG v t ^ 11 * projectedBG v (diagPD v) ^ k) = 0 := by
  have d : ψ.val.val (projectedBG v (diagPD v)) = 0 := ψ.property
  rw [ψ.val.property,powerSV,intPD,d,show ((11 : ℕ) : ZMod 11) = 0 by decide,
    zero_mul,mul_zero,add_zero]
#print axioms vanishRGP

theorem escapeRGP {I : Type*} (L : I → Subgroup (viewBG v).range)
    (ψ : dualRGP v) (bad : readRO v ψ.val (pivotPW5 χ v) ≠ 0)
    (run : ∀ S : Finset I, ∃ (t : hullRC v) (k : ℤ), ∀ i ∈ S,
      projectedBG v (pivotPW5 χ v) ^ 2 /
        (projectedBG v t ^ 11 * projectedBG v (diagPD v) ^ k) ∈ L i) :
    localD L ψ.val 1 := by
  refine fullD L ψ.val (by decide) ?_ 1
  rintro ⟨S,h⟩
  obtain ⟨t,k,e⟩ := run S
  have z := h _ e
  rw [diffSV,powerSV,vanishRGP v ψ t k,sub_zero] at z
  have nz : ∀ a : ZMod 11, ((2 : ℕ) : ZMod 11) * a = 0 → a = 0 := by decide +kernel
  exact bad (nz _ z)
#print axioms escapeRGP
variable {I : Type*} (ab : ∀ a b : G, a*b=b*a)
  (L : I → Subgroup (viewBG v).range) (P : I → G → Prop)
  (bridge : ∀ (t : hullRC v) (k : Multiplicative ℤ) (i : I),
    P i (joinHF v ab (t,k)) →
    projectedBG v (pivotPW5 χ v) ^ 2 /
      (projectedBG v t ^ 11 * projectedBG v (diagPD v) ^ k.toAdd) ∈ L i)
include bridge in
theorem localRGP (run : ∀ S : Finset I, ∃ y ∈ Set.range (joinHF v ab), ∀ i ∈ S, P i y)
    (ψ : dualRGP v) (bad : readRO v ψ.val (pivotPW5 χ v) ≠ 0) :
    localD L ψ.val 1 := by
  apply escapeRGP χ v L ψ bad
  intro S
  obtain ⟨y,⟨⟨t,k⟩,rfl⟩,h⟩ := run S
  exact ⟨t,k.toAdd,fun i hi => bridge t k i (h i hi)⟩
#print axioms localRGP

include bridge in
theorem obstructionRGP
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b)))
    (faith : ∀ ψ : dualRGP v, jointD L ψ.val)
    (run : ∀ S : Finset I, ∃ y ∈ Set.range (joinHF v ab), ∀ i ∈ S, P i y)
    (no : ¬ targetPR χ v) :
    ∃ ψ : dualRGP v, readRO v ψ.val (pivotPW5 χ v) ≠ 0 ∧
      localD L ψ.val 1 ∧ ¬ globalD L ψ.val 1 := by
  obtain ⟨β,h⟩ := (dualDT χ v ab (distinctRO χ v plane)).mp no
  obtain ⟨d,nz⟩ := (pivotHF χ v β).mp h
  let ψ : dualRGP v := ⟨β,d⟩
  refine ⟨ψ,nz,localRGP χ v ab L P bridge run ψ nz,?_⟩
  rintro ⟨z,hz,e⟩
  exact (by decide : (1 : ZMod 11) ≠ 0) (e.symm.trans (faith ψ z hz))
#print axioms obstructionRGP

include bridge in
theorem finishRGP
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b)))
    (faith : ∀ ψ : dualRGP v, jointD L ψ.val)
    (common : targetPR χ v ↔ ∃ y ∈ Set.range (joinHF v ab), ∀ i, P i y)
    (k : ℕ) (cap : budget212 L k) :
    targetPR χ v ↔ ∀ S : Finset I, ∃ y ∈ Set.range (joinHF v ab), ∀ i ∈ S, P i y := by
  constructor
  · intro yes S
    obtain ⟨y,hy,h⟩ := common.mp yes
    exact ⟨y,hy,fun i _ => h i⟩
  intro run
  by_contra no
  obtain ⟨ψ,_,loc,ng⟩ := obstructionRGP χ v ab L P bridge plane faith run no
  exact ng (((oneFiberC L ψ.val (by decide)).mp (budgetD L ψ.val k cap)) loc)
#print axioms finishRGP
end Dual

section Counter
def moduliRGP (i : ℕ) : Subgroup (Multiplicative ℤ) where
  carrier := {z | (↑(11*i+1 : ℕ) : ℤ) ∣ z.toAdd}
  one_mem' := dvd_zero _
  mul_mem' := fun ha hb => dvd_add ha hb
  inv_mem' := fun ha => dvd_neg.mpr ha
#print axioms moduliRGP

def elevenRGP : charsR (Multiplicative ℤ) 11 :=
  ⟨fun a => (a.toAdd : ZMod 11), by
    intro a b
    change ((a.toAdd + b.toAdd : ℤ) : ZMod 11) = _
    rw [Int.cast_add]⟩
#print axioms elevenRGP

theorem counterRGP : jointD moduliRGP elevenRGP ∧ ¬ seenR moduliRGP 11 elevenRGP := by
  constructor
  · intro z hz
    let i := z.toAdd.natAbs
    have dv : (↑(11*i+1 : ℕ) : ℤ) ∣ z.toAdd := hz i
    obtain ⟨k,hk⟩ := dv
    have eq := congrArg Int.natAbs hk
    rw [Int.natAbs_mul,Int.natAbs_natCast] at eq
    have le : 11*i+1 ∣ i := ⟨k.natAbs,eq⟩
    have zero : i = 0 := by
      by_contra ne
      have := Nat.le_of_dvd (Nat.pos_of_ne_zero ne) le
      omega
    have e : z.toAdd = 0 := Int.natAbs_eq_zero.mp zero
    change (z.toAdd : ZMod 11) = 0
    rw [e,Int.cast_zero]
  rintro ⟨S,h⟩
  obtain ⟨n,d,no⟩ := multiple217 11 (by decide) (fun i : ℕ => 11*i+1)
    (by intro i; change ¬ 11 ∣ 11*i+1; rintro ⟨k,e⟩; omega) S
  have e := h (Multiplicative.ofAdd (n : ℤ)) (by
    intro a ha
    change (↑(11*a+1 : ℕ) : ℤ) ∣ (n : ℤ)
    exact_mod_cast d a ha)
  change ((n : ℤ) : ZMod 11) = 0 at e
  rw [Int.cast_natCast] at e
  exact no ((ZMod.natCast_eq_zero_iff n 11).mp e)
#print axioms counterRGP

theorem gapRGP : localD moduliRGP elevenRGP 1 ∧ ¬ globalD moduliRGP elevenRGP 1 := by
  refine ⟨fullD moduliRGP elevenRGP (by decide) counterRGP.2 1,?_⟩
  rintro ⟨z,h,e⟩
  exact (by decide : (1 : ZMod 11) ≠ 0) (e.symm.trans (counterRGP.1 z h))
#print axioms gapRGP
end Counter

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




def probesRGP (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (s : indexRPT hc f x) : Subgroup (viewBG V).range :=
  ((observeGroup186 hc f x.le s.1 s.2.val x.root).comp
    ((joint199 hc f x.le x.root).subtype.comp (viewBG V).range.subtype)).ker
#print axioms probesRGP

def readyRGP (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11) : Prop :=
  ∀ S : Finset (indexRPT hc f x), ∃ y ∈ Set.range (joinHF V (commH hc f x)),
    ∀ i ∈ S, agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2) i y
#print axioms readyRGP

theorem faithfulRGP (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (ψ : dualRGP V) : jointD (probesRGP hc f x V) ψ.val := by
  intro z hz
  have e : z.val = 1 := by
    apply inj208 hc f x.le x.root
    rw [map_one]
    funext a b
    exact hz ⟨a,b⟩
  have u : z = 1 := Subtype.ext e
  rw [u,zeroSV]
#print axioms faithfulRGP

theorem budgetRGP (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (k : ℕ) (cap : budget212 (probesRGP hc f x V) k) :
    targetPR χ V ↔ readyRGP hc f x V χ := by
  refine finishRGP χ V (commH hc f x) (probesRGP hc f x V)
    (agreesRPT hc f x ((viewBG V (pivotPW5 χ V))^2)) ?_ plane
    (faithfulRGP hc f x V) (commonRPT hc f x V χ plane) k cap
  intro t a s h
  let q := observeGroup186 hc f x.le s.1 s.2.val x.root
  change q (((viewBG V (pivotPW5 χ V))^2).val /
    (joinHF V (commH hc f x) (t,a)).val) = 1
  rw [map_div,div_eq_one]
  exact h.symm
#print axioms budgetRGP
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeResidualGap
