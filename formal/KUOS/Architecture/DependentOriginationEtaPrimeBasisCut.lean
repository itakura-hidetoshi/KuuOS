import KUOS.Architecture.DependentOriginationEtaPrimePathCycle

/-! Two independent readings and exact detection by balanced cuts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeBasisCut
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




section Algebra
variable {G : Type u} [Group G] (v : G × G × G)

variable (χ ψ : charsR G 11)

def mixBC (p q : ZMod 11) : charsR G 11 :=
  ⟨fun x => p * χ.val x + q * ψ.val x,by
    intro x y
    change p * χ.val (x*y) + q * ψ.val (x*y) = _
    rw [χ.property,ψ.property]
    ring⟩
#print axioms mixBC

def detBC : ZMod 11 :=
  χ.val v.1 * ψ.val v.2.1 - χ.val v.2.1 * ψ.val v.1
#print axioms detBC

theorem basisBC (nz : detBC v χ ψ ≠ 0) :
    ∃ α β : charsR G 11,
      α.val v.1 = 1 ∧ α.val v.2.1 = 0 ∧ β.val v.1 = 0 ∧ β.val v.2.1 = 1 := by
  let d := detBC v χ ψ
  have h : d⁻¹ * d = 1 := (by decide +kernel : ∀ t : ZMod 11, t ≠ 0 → t⁻¹ * t = 1) d nz
  refine ⟨mixBC χ ψ (d⁻¹ * ψ.val v.2.1) (-(d⁻¹ * ψ.val v.1)),
    mixBC χ ψ (-(d⁻¹ * χ.val v.2.1)) (d⁻¹ * χ.val v.1),?_,?_,?_,?_⟩
  · simp only [mixBC]
    calc
      _ = d⁻¹ * d := by unfold d detBC; ring
      _ = 1 := h
  · simp only [mixBC]; ring
  · simp only [mixBC]; ring
  · simp only [mixBC]
    calc
      _ = d⁻¹ * d := by unfold d detBC; ring
      _ = 1 := h
#print axioms basisBC

theorem residueBC (x : G) (h : x^(11 : ℕ) = 1) (i k : ℤ)
    (e : (i : ZMod 11) - k = 0) : x^i = x^k := by
  rw [← Int.cast_sub] at e
  obtain ⟨n,hn⟩ := (ZMod.intCast_zmod_eq_zero_iff_dvd (i-k) 11).mp e
  apply div_eq_one.mp
  rw [div_eq_mul_inv,← zpow_sub,hn,zpow_mul,zpow_natCast,h,one_zpow]
#print axioms residueBC

theorem lastBC (bal : v.1*v.2.1*v.2.2 = 1)
    (h : χ.val v.1 + χ.val v.2.1 = 1) : χ.val v.2.2 = -1 := by
  have e := congrArg χ.val bal
  rw [χ.property,χ.property,h,zeroSV] at e
  exact add_left_cancel (e.trans (add_neg_cancel (1 : ZMod 11)).symm)
#print axioms lastBC

theorem detectBC (ab : ∀ a b : G, a*b=b*a)
    (x : v.1^(11 : ℕ) = 1) (y : v.2.1^(11 : ℕ) = 1) (z : v.1*v.2.1*v.2.2 = 1)
    (a : χ.val v.1 = 1) (b : χ.val v.2.1 = 0)
    (d : ψ.val v.1 = 0) (e : ψ.val v.2.1 = 1) :
    ∀ w : (viewBG v).range, χ.val w.val = 0 → ψ.val w.val = 0 → w.val = 1 := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  have c := lastBC v χ z (by rw [a,b,add_zero])
  have f := lastBC v ψ z (by rw [d,e,zero_add])
  intro w hx hy
  obtain ⟨i,j,k,rfl⟩ := spanLW v ab w
  rw [realLW,χ.property,χ.property,intPD,intPD,intPD,a,b,c,mul_one,mul_zero,
    add_zero,mul_neg_one,← sub_eq_add_neg] at hx
  rw [realLW,ψ.property,ψ.property,intPD,intPD,intPD,d,e,f,mul_zero,mul_one,
    zero_add,mul_neg_one,← sub_eq_add_neg] at hy
  rw [realLW,residueBC _ x i k hx,residueBC _ y j k hy,← mul_zpow,← mul_zpow,z,one_zpow]
#print axioms detectBC

theorem descendBC (ab : ∀ a b : G, a*b=b*a) (nz : detBC v χ ψ ≠ 0)
    (x : v.1^(11 : ℕ) = 1) (y : v.2.1^(11 : ℕ) = 1) (z : v.1*v.2.1*v.2.2 = 1) :
    (∀ w : (viewBG v).range, w^(11 : ℕ) = 1) ∧
    (∃! R : (viewBG v).range →* (viewBG v).range,
      ∀ t, R (projectedBG v t) = projectedBG v (shiftRC v t)) := by
  obtain ⟨α,β,a,b,d,e⟩ := basisBC v χ ψ nz
  have sep := detectBC v α β ab x y z a b d e
  obtain ⟨exp,_,inj⟩ := planePCY v α β sep a b (lastBC v α z (by rw [a,b,add_zero]))
    d e (lastBC v β z (by rw [d,e,zero_add]))
  exact ⟨exp,(exactBG v).mpr inj⟩
#print axioms descendBC

theorem balanceBC (ab : ∀ a b : G, a*b=b*a) (p q d e h i : G)
    (x : p^(11 : ℕ) = q^11) (y : d^(11 : ℕ) = e^11) (z : p*d*h = q*e*i) :
    (p/q)^(11 : ℕ) = 1 ∧ (d/e)^(11 : ℕ) = 1 ∧ (p/q)*(d/e)*(h/i) = 1 := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  refine ⟨?_,?_,?_⟩
  · rw [div_pow,div_eq_one]; exact x
  · rw [div_pow,div_eq_one]; exact y
  rw [div_mul_div_comm,div_mul_div_comm,div_eq_one]
  exact z
#print axioms balanceBC
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def downBC (z y : L) : Prop :=
  ¬ reachablePC T z ∧ ¬ reachablePC T y ∧ Nonempty (z ⟶ y) ∧ ¬ Nonempty (y ⟶ z)
#print axioms downBC

theorem refineBC (wf : WellFounded (downBC T))
    (cuts : ∀ y, ¬ reachablePC T y → ∃ S : Sieve y, S ∈ T y ∧
      ∀ w (g : w ⟶ y), S g → Nonempty (y ⟶ w) →
        ∃ z, ∃ a : w ⟶ z, ∃ b : z ⟶ y, a ≫ b = g ∧ reachablePC T z) :
    refinePCY T := by
  classical
  refine ⟨downBC T,wf,?_⟩
  intro y hy
  obtain ⟨S,cov,h⟩ := cuts y hy
  refine ⟨S,cov,?_⟩
  intro w g hg
  by_cases rev : Nonempty (y ⟶ w)
  · obtain ⟨z,a,b,e,r⟩ := h w g hg rev
    exact ⟨z,a,b,e,Or.inl r⟩
  refine ⟨w,𝟙 w,g,Category.id_comp g,?_⟩
  by_cases r : reachablePC T w
  · exact Or.inl r
  exact Or.inr ⟨r,hy,⟨g⟩,rev⟩
#print axioms refineBC
end Sites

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




theorem cutsBC (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let P := markSX hc f x a b (.fork c d) Z
    let Q := markSX hc f x a (.fork b c) d Z
    let D := markSX hc f x A d (.fork u v) w
    let E := markSX hc f x A (.fork d u) v w
    let H := markSX hc f x (.fork a b) B v w
    let I := markSX hc f x a b B (.fork v w)
    P^(11 : ℕ) = Q^11 → D^(11 : ℕ) = E^11 → P*D*H = Q*E*I →
    V.1^(11 : ℕ) = 1 ∧ V.2.1^(11 : ℕ) = 1 ∧ V.1*V.2.1*V.2.2 = 1 := by
  intro V A Z B P Q D E H I hx hy hz
  obtain ⟨p₁,p₂,p₃⟩ := cutsTD hc f x low a b c d u v w
  have eq : V = (P/Q,D/E,H/I) := Prod.ext p₁ (Prod.ext p₂ p₃)
  rw [eq]
  exact balanceBC (commH hc f x) P Q D E H I hx hy hz
#print axioms cutsBC

theorem boundaryBC (x : Obs) (paths :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∀ a, ∃ b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b))
      KUOS.Architecture.C60PoleExchange.D5 ∧ ∃ g : b ⟶ a, Epi (F.toFunctor.map g)) :
    value209 hc f x = 1 := by
  apply boundaryPCY hc f x
  intro F a p q h
  obtain ⟨b,s,g,hg⟩ := paths a
  exact (cancel_epi (F.toFunctor.map g)).mp (h b s g)
#print axioms boundaryBC

theorem ruleBC (sites : ∀ s, i ≤ s → s+4 ≤ j →
    let T := J (s+4)
    WellFounded (downBC T) ∧ ∀ y, ¬ reachablePC T y → ∃ S : Sieve y, S ∈ T y ∧
      ∀ w (g : w ⟶ y), S g → Nonempty (y ⟶ w) →
        ∃ z, ∃ a : w ⟶ z, ∃ b : z ⟶ y, a ≫ b = g ∧ reachablePC T z) :
    rulePB hc f i j := by
  apply rulePCY hc f
  intro s lo hi
  exact refineBC _ (sites s lo hi).1 (sites s lo hi).2
#print axioms ruleBC
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeBasisCut
