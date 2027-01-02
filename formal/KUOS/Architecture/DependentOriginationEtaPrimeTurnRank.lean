import KUOS.Architecture.DependentOriginationEtaPrimeLocalTurn

/-! Rank obstruction for local power turns and a separating integral model.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeTurnRank
open KUOS.Architecture.DependentOriginationEtaPrimeLocalTurn
open KUOS.Architecture.DependentOriginationEtaPrimeResidualGap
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




section Algebra
variable {G : Type u} [Group G] (v : G × G × G)

theorem spinTRK (run : ∀ t : hullRC v, viewBG v t = 1 → viewBG v (shiftRC v t) = 1)
    (i j k : ℤ) (e : v.1^i * v.2.1^j * v.2.2^k = 1) :
    v.2.1^i * v.2.2^j * v.1^k = 1 ∧ v.2.2^i * v.1^j * v.2.1^k = 1 := by
  let a := startRC v
  let b := shiftRC v a
  let c := shiftRC v b
  let t := a^i * b^j * c^k
  have h : viewBG v t = 1 := by
    unfold t
    rw [map_mul,map_mul,map_zpow,map_zpow,map_zpow]
    exact e
  have s := run t h
  have u := run _ s
  unfold t at s u
  simp only [map_mul,map_zpow] at s u
  exact ⟨s,u⟩
#print axioms spinTRK

def normTRK (i j k : ℤ) : ℤ := i*i+j*j+k*k-(i*j+j*k+k*i)
#print axioms normTRK

theorem posTRK (i j k : ℤ) (ne : ¬ (i = j ∧ j = k)) : 0 < normTRK i j k := by
  unfold normTRK
  by_cases h : i = j
  · have hz : j-k ≠ 0 := sub_ne_zero.mpr (fun e => ne ⟨h,e⟩)
    nlinarith [sq_pos_of_ne_zero hz,sq_nonneg (i-j),sq_nonneg (k-i)]
  have hz := sub_ne_zero.mpr h
  nlinarith [sq_pos_of_ne_zero hz,sq_nonneg (j-k),sq_nonneg (k-i)]
#print axioms posTRK

theorem collectTRK (ab : ∀ a b : G, a*b=b*a) (x y z : G) (i j k : ℤ)
    (a : x^i*y^j*z^k = 1) (b : y^i*z^j*x^k = 1) (c : z^i*x^j*y^k = 1) :
    x^(i*i+j*j+k*k) * y^(i*j+j*k+k*i) * z^(i*j+j*k+k*i) = 1 := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  calc
    _ = (x^i*y^j*z^k)^i * (y^i*z^j*x^k)^k * (z^i*x^j*y^k)^j := by
      simp only [mul_zpow,← zpow_mul,zpow_add]
      rw [mul_comm j i,mul_comm i k,mul_comm k j]
      ac_rfl
    _ = 1 := by rw [a,b,c,one_zpow,one_zpow,one_zpow,one_mul,one_mul]
#print axioms collectTRK

theorem ratioTRK (ab : ∀ a b : G, a*b=b*a) (x y z : G) (i j k : ℤ)
    (a : x^i*y^j*z^k = 1) (b : y^i*z^j*x^k = 1) (c : z^i*x^j*y^k = 1) :
    (x/y)^(normTRK i j k) = 1 := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  let s := i*i+j*j+k*k
  let p := i*j+j*k+k*i
  have e : x^s * y^p * z^p = y^s * z^p * x^p :=
    (collectTRK ab x y z i j k a b c).trans (collectTRK ab y z x i j k b c a).symm
  rw [mul_right_comm (y^s)] at e
  have f : x^s / x^p = y^s / y^p := (div_eq_div_iff_mul_eq_mul).mpr (mul_right_cancel e)
  change (x/y)^(s-p) = 1
  rw [div_zpow,div_eq_one,zpow_sub,zpow_sub]
  exact f
#print axioms ratioTRK

variable {I : Type*} {B : I → Type w} [∀ i, Group (B i)] (q : ∀ i, G →* B i)

theorem cancelTRK (sep : separatesLT q) (g : G)
    (localOrder : ∀ i, ∃ m : ℕ, ¬ 11 ∣ m ∧ (q i g)^m = 1)
    (k : ℕ) (e : g^(11*k) = 1) : g^k = 1 := by
  apply sep
  intro i
  obtain ⟨m,free,h⟩ := localOrder i
  have a : q i (g^k) ^ (11 : ℕ) = 1 := by
    rw [← map_pow,← pow_mul,Nat.mul_comm,e,map_one]
  have b : q i (g^k) ^ m = 1 := by
    rw [map_pow,← pow_mul,Nat.mul_comm,pow_mul,h,one_pow]
  have d := orderOf_dvd_of_pow_eq_one a
  have prime : Nat.Prime 11 := by decide
  rcases (Nat.dvd_prime prime).mp d with one|full
  · simpa only [one,pow_one] using pow_orderOf_eq_one (q i (g^k))
  have dv := orderOf_dvd_of_pow_eq_one b
  rw [full] at dv
  exact (free dv).elim
#print axioms cancelTRK

theorem eraseTRK (sep : separatesLT q) (g : G)
    (localOrder : ∀ i, ∃ m : ℕ, ¬ 11 ∣ m ∧ (q i g)^m = 1)
    (χ : charsR G 11) (n : ℕ) (hn : 0 < n) (e : g^n = 1) : χ.val g = 0 := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases d : 11 ∣ n
    · obtain ⟨k,rfl⟩ := d
      exact ih k (by omega) (by omega) (cancelTRK q sep g localOrder k e)
    have nz : (n : ZMod 11) ≠ 0 := fun u => d ((ZMod.natCast_eq_zero_iff n 11).mp u)
    have z := (congrArg χ.val e).trans (zeroSV χ)
    rw [powerSV] at z
    exact (by decide +kernel : ∀ a b : ZMod 11, a ≠ 0 → a*b = 0 → b = 0) _ _ nz z
#print axioms eraseTRK

def diagonalTRK : Prop :=
  ∀ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 → i = j ∧ j = k
#print axioms diagonalTRK

theorem rigidityTRK (ab : ∀ a b : G, a*b=b*a) (sep : separatesLT q)
    (run : transfersLT v q)
    (f : ∀ l, ∃ m : ℕ, ¬ 11 ∣ m ∧ (q l (v.1/v.2.1))^m = 1 ∧ (q l (v.2.1/v.2.2))^m = 1)
    (χ : charsR G 11) (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0)) :
    diagonalTRK v := by
  intro i j k e
  by_contra bad
  obtain ⟨b,c⟩ := spinTRK v (kernelLT v q sep run) i j k e
  have pos := posTRK i j k bad
  have lift : ∀ g : G, g^(normTRK i j k) = 1 →
      (∀ l, ∃ m : ℕ, ¬ 11 ∣ m ∧ (q l g)^m = 1) → χ.val g = 0 := by
    intro g hg localOrder
    apply eraseTRK q sep g localOrder χ (normTRK i j k).toNat (by omega)
    rw [← zpow_natCast,Int.toNat_of_nonneg pos.le,hg]
  apply ne
  rw [← diffSV,← diffSV]
  constructor
  · apply lift _ (ratioTRK ab _ _ _ _ _ _ e b c)
    intro l
    obtain ⟨m,h,first,_⟩ := f l
    exact ⟨m,h,first⟩
  apply lift _ (ratioTRK ab _ _ _ _ _ _ b c e)
  intro l
  obtain ⟨m,h,_,last⟩ := f l
  exact ⟨m,h,last⟩
#print axioms rigidityTRK

theorem scalarTRK (ab : ∀ a b : G, a*b=b*a) (sep : separatesLT q)
    (r : I → ℕ) (h : powersLT v q r) (χ : charsR G 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b))) :
    diagonalTRK v := by
  refine rigidityTRK v q ab sep (scalarLT v q ab r h) ?_ χ (distinctRO χ v plane)
  intro l
  obtain ⟨a,b,c⟩ := h l
  rw [map_div,map_div]
  exact ⟨_,freeLT (r l),normLT _ _ _ _ a b c,normLT _ _ _ _ b c a⟩
#print axioms scalarTRK

theorem pairTRK (rigid : diagonalTRK v) (i j k a b c : ℤ)
    (h : v.1^i * v.2.1^j * v.2.2^k = 1) (e : v.1^a * v.2.1^b * v.2.2^c = 1) :
    i*b-j*a = 0 ∧ j*c-k*b = 0 ∧ k*a-i*c = 0 := by
  obtain ⟨rfl,rfl⟩ := rigid i j k h
  obtain ⟨rfl,rfl⟩ := rigid a b c e
  exact ⟨sub_self _,sub_self _,sub_self _⟩
#print axioms pairTRK
end Algebra

section Model
local notation "Grid" => Multiplicative (ℤ × ℤ)

def modulusTRK (n : ℕ) := n*n+n+1
#print axioms modulusTRK

def probeTRK (n : ℕ) : Grid →* Multiplicative (ZMod (modulusTRK n)) where
  toFun g := Multiplicative.ofAdd ((g.toAdd.1 : ZMod (modulusTRK n)) + n*g.toAdd.2)
  map_one' := by
    change Multiplicative.ofAdd (((0 : ℤ) : ZMod (modulusTRK n)) + n*((0 : ℤ) : ZMod (modulusTRK n))) = 1
    rw [Int.cast_zero,mul_zero,add_zero]
    rfl
  map_mul' := by
    intro x y
    apply Multiplicative.toAdd.injective
    simp only [Multiplicative.toAdd_ofAdd,Multiplicative.toAdd_mul,Prod.fst_add,Prod.snd_add,Int.cast_add]
    ring
#print axioms probeTRK

theorem rootTRK (n : ℕ) : (n : ZMod (modulusTRK n))*n+n+1 = 0 := by
  have e := (ZMod.natCast_eq_zero_iff (modulusTRK n) (modulusTRK n)).mpr (dvd_refl _)
  unfold modulusTRK at e
  rw [Nat.cast_add,Nat.cast_add,Nat.cast_mul,Nat.cast_one] at e
  exact e
#print axioms rootTRK

def frameTRK : Grid × Grid × Grid :=
  (Multiplicative.ofAdd (1,0),Multiplicative.ofAdd (0,1),Multiplicative.ofAdd (-1,-1))
#print axioms frameTRK

theorem powersTRK : powersLT frameTRK probeTRK (fun n => n) := by
  intro n
  have e := rootTRK n
  have u : (probeTRK n frameTRK.1).toAdd = 1 := by
    change ((1 : ℤ) : ZMod (modulusTRK n)) + n*((0 : ℤ) : ZMod (modulusTRK n)) = 1
    rw [Int.cast_one,Int.cast_zero,mul_zero,add_zero]
  have v : (probeTRK n frameTRK.2.1).toAdd = n := by
    change ((0 : ℤ) : ZMod (modulusTRK n)) + n*((1 : ℤ) : ZMod (modulusTRK n)) = n
    rw [Int.cast_one,Int.cast_zero,mul_one,zero_add]
  have w : (probeTRK n frameTRK.2.2).toAdd = -1-(n : ZMod (modulusTRK n)) := by
    change ((-1 : ℤ) : ZMod (modulusTRK n)) + n*((-1 : ℤ) : ZMod (modulusTRK n)) = _
    rw [Int.cast_neg,Int.cast_one]
    ring
  refine ⟨?_,?_,?_⟩
  · apply Multiplicative.toAdd.injective
    rw [Multiplicative.toAdd_pow,nsmul_eq_mul,u,v,mul_one]
  · apply Multiplicative.toAdd.injective
    rw [Multiplicative.toAdd_pow,nsmul_eq_mul,v,w]
    linear_combination e
  apply Multiplicative.toAdd.injective
  rw [Multiplicative.toAdd_pow,nsmul_eq_mul,w,u]
  linear_combination -e
#print axioms powersTRK

theorem separatesTRK : separatesLT probeTRK := by
  intro g hg
  let a := g.toAdd.1
  let b := g.toAdd.2
  let D : ℤ := a*a-a*b+b*b
  have dv (n : ℕ) : (↑(modulusTRK n) : ℤ) ∣ D := by
    apply (ZMod.intCast_zmod_eq_zero_iff_dvd D (modulusTRK n)).mp
    have z : (a : ZMod (modulusTRK n)) + n*b = 0 := congrArg Multiplicative.toAdd (hg n)
    unfold D
    rw [Int.cast_add,Int.cast_sub,Int.cast_mul,Int.cast_mul,Int.cast_mul]
    rw [eq_neg_of_add_eq_zero_left z]
    linear_combination (b : ZMod (modulusTRK n))^2 * rootTRK n
  have zero : D.natAbs = 0 := by
    by_contra ne
    obtain ⟨k,e⟩ := dv D.natAbs
    have t := congrArg Int.natAbs e
    rw [Int.natAbs_mul,Int.natAbs_natCast] at t
    have h : modulusTRK D.natAbs ∣ D.natAbs := ⟨k.natAbs,t⟩
    have le := Nat.le_of_dvd (Nat.pos_of_ne_zero ne) h
    unfold modulusTRK at le
    omega
  have e : a*a-a*b+b*b = 0 := Int.natAbs_eq_zero.mp zero
  apply Multiplicative.toAdd.injective
  change g.toAdd = ((0 : ℤ), (0 : ℤ))
  apply Prod.ext
  · change a = 0
    by_contra ha
    nlinarith [sq_nonneg (a-b),sq_nonneg b,sq_pos_of_ne_zero ha]
  change b = 0
  by_contra hb
  nlinarith [sq_nonneg (a-b),sq_nonneg a,sq_pos_of_ne_zero hb]
#print axioms separatesTRK

def readTRK : charsR Grid 11 :=
  ⟨fun g => (g.toAdd.1 : ZMod 11),by
    intro x y
    change ((x.toAdd.1+y.toAdd.1 : ℤ) : ZMod 11) = _
    rw [Int.cast_add]⟩
#print axioms readTRK

theorem planeTRK (a b : ZMod 11) :
    ∃ t, readingsRC readTRK frameTRK t = (a,b,-(a+b)) := by
  let A := startRC frameTRK
  let R := shiftRC frameTRK
  let α := firstRC readTRK frameTRK
  have x : α.val A = 1 := by change ((1 : ℤ) : ZMod 11) = 1; exact Int.cast_one
  have y : α.val (R A) = 0 := by change ((0 : ℤ) : ZMod 11) = 0; exact Int.cast_zero
  have z : α.val (R (R A)) = -1 := by change ((-1 : ℤ) : ZMod 11) = -1; rw [Int.cast_neg,Int.cast_one]
  let t := A^a.val / (R A)^b.val
  refine ⟨t,Prod.ext ?_ (Prod.ext ?_ ?_)⟩
  · change α.val t = a
    unfold t
    rw [diffSV,powerSV,powerSV,x,y,ZMod.natCast_zmod_val,mul_one,mul_zero,sub_zero]
  · change α.val (R t) = b
    unfold t
    rw [map_div,map_pow,map_pow,diffSV,powerSV,powerSV,y,z,ZMod.natCast_zmod_val,
      ZMod.natCast_zmod_val]
    ring
  change α.val (R (R t)) = -(a+b)
  have cube : R (R (R A)) = A := cubeBG frameTRK A
  unfold t
  rw [map_div,map_pow,map_pow,map_div,map_pow,map_pow,diffSV,powerSV,powerSV,cube,x,z,
    ZMod.natCast_zmod_val,ZMod.natCast_zmod_val]
  ring
#print axioms planeTRK

theorem gapTRK : localD (fun n => (probeTRK n).ker) readTRK 1 ∧
    ¬ globalD (fun n => (probeTRK n).ker) readTRK 1 := by
  refine ⟨invisibleLT frameTRK probeTRK _ powersTRK readTRK planeTRK,?_⟩
  rintro ⟨g,h,e⟩
  have u := separatesTRK g h
  rw [u,zeroSV] at e
  exact (by decide : (0 : ZMod 11) ≠ 1) e
#print axioms gapTRK
end Model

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





theorem actualTRK (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (r : indexRPT hc f x → ℕ) (h : scalarsLT hc f x V r) :
    diagonalTRK V :=
  scalarTRK V (observeLT hc f x) (commH hc f x) (faithfulLT hc f x) r h χ plane
#print axioms actualTRK

theorem recutTRK (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (r : indexRPT hc f x → ℕ) :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    (∀ s t : ZMod 11, ∃ y, readingsRC χ V y = (s,t,-(s+t))) →
    scalarsLT hc f x V r →
    diagonalTRK
      (markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w,
       markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w),
       markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z) := by
  intro V A Z B plane h
  have rigid := actualTRK hc f x V χ plane r h
  have eq := recutRC hc f x low a b c d u v w
  rw [← eq]
  intro s t l e
  have rel : V.1^l * V.2.1^s * V.2.2^t = 1 := by
    rw [mul_assoc,commH hc f x (V.1^l)]
    exact e
  obtain ⟨ls,st⟩ := rigid l s t rel
  exact ⟨st,(ls.trans st).symm⟩
#print axioms recutTRK
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeTurnRank
