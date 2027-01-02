import KUOS.Architecture.DependentOriginationEtaPrimePeriodBox

/-! Rotated cuts, finite powers and local detection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimePathCycle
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

theorem positivePCY (x : G) (fin : (Set.range (fun y : G => y^(11 : ℕ))).Finite) :
    ∃ n : ℕ, 0 < n ∧ (x^(11 : ℕ))^n = 1 := by
  let p := fun n : ℕ => (x^(11 : ℕ))^n
  have fp : (Set.range p).Finite := by
    apply fin.subset
    rintro _ ⟨n,rfl⟩
    exact ⟨x^n,by change (x^n)^(11 : ℕ) = (x^(11 : ℕ))^n; rw [← pow_mul,← pow_mul,Nat.mul_comm]⟩
  have collision : ¬ Function.Injective p := fun h => Set.infinite_range_of_injective h fp
  unfold Function.Injective at collision
  push Not at collision
  obtain ⟨i,j,e,ne⟩ := collision
  have step : ∀ a b : ℕ, a < b → p a = p b → ∃ n : ℕ, 0 < n ∧ (x^(11 : ℕ))^n = 1 := by
    intro a b lt eq
    refine ⟨b-a,by omega,?_⟩
    suffices k : (x^(11 : ℕ))^a * (x^(11 : ℕ))^(b-a) = (x^(11 : ℕ))^a * 1 from mul_left_cancel k
    rw [← pow_add,Nat.add_sub_of_le lt.le,mul_one]
    exact eq.symm
  rcases lt_or_gt_of_ne ne with h|h
  · exact step i j h e
  exact step j i h e.symm
#print axioms positivePCY

theorem periodsPCY (fin : (Set.range (fun x : (viewBG v).range => x^(11 : ℕ))).Finite) :
    ∃ a b c, periodsBox v a b c := by
  let A := startRC v
  let B := shiftRC v A
  obtain ⟨a,ha,ea⟩ := positivePCY (projectedBG v A) fin
  obtain ⟨b,hb,eb⟩ := positivePCY (projectedBG v B) fin
  obtain ⟨c,hc,ec⟩ := positivePCY (projectedBG v (shiftRC v B)) fin
  exact ⟨a,b,c,ha,hb,hc,ea,eb,ec⟩
#print axioms periodsPCY

theorem iffPCY (ab : ∀ a b : G, a*b=b*a) :
    (Set.range (fun x : (viewBG v).range => x^(11 : ℕ))).Finite ↔
    ∃ a b c, periodsBox v a b c := by
  refine ⟨periodsPCY v,?_⟩
  rintro ⟨a,b,c,h⟩
  exact (finiteBox v).mpr ⟨_,coverBox v ab a b c h⟩
#print axioms iffPCY

-- All four-cut identities hold, yet the three differences are arbitrary.
theorem freePCY (x y z : ℤ) :
    ∃ m : ℕ → ℕ → ℕ → ℤ,
      (∀ a b c d, m b c d + m a b d = m a c d + m a b c) ∧
      m 1 2 3 - m 2 3 4 = x ∧ m 3 4 5 - m 4 5 6 = y ∧ m 1 5 6 - m 1 2 6 = z := by
  let e : ℕ → ℕ → ℤ := fun a b =>
    if a = 1 ∧ b = 3 then -x else if a = 4 ∧ b = 6 then y else if a = 1 ∧ b = 5 then z else 0
  refine ⟨fun a b c => e a b + e b c - e a c,?_,?_,?_,?_⟩
  · intros; ring
  all_goals norm_num [e]
#print axioms freePCY

theorem independentPCY (r s t : ℤ)
    (b : -s + r*t = 0) (c : -t = 0) : s = 0 ∧ t = 0 := by
  have h : t = 0 := by omega
  rw [h,mul_zero] at b
  exact ⟨by omega,h⟩
#print axioms independentPCY

theorem loopPCY (x y z : G) (r : ℕ) (hr : 1 < r)
    (a : x^r = y) (b : y^r = z) (c : z^r = x) :
    0 < r*r*r-1 ∧ x^(r*r*r-1) = 1 := by
  have le : r ≤ r*r := Nat.le_mul_of_pos_left r (by omega)
  have lt : 1 < r*r*r := lt_of_lt_of_le (lt_of_lt_of_le hr le)
    (Nat.le_mul_of_pos_right _ (by omega))
  refine ⟨by omega,?_⟩
  have h : x^(r*r*r) = x := by rw [pow_mul,pow_mul,a,b,c]
  suffices k : x^(r*r*r-1) * x = 1 * x from mul_right_cancel k
  rw [← pow_succ,Nat.sub_add_cancel (by omega : 1 ≤ r*r*r),h,one_mul]
#print axioms loopPCY

theorem kernelPCY (ab : ∀ a b : G, a*b=b*a) (r : ℕ)
    (a : v.1^r = v.2.1) (b : v.2.1^r = v.2.2) (c : v.2.2^r = v.1) :
    Function.Injective (viewBG v) := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  let R : G →* G := {
    toFun := fun x => x^r
    map_one' := one_pow r
    map_mul' := fun x y => mul_pow x y r }
  exact generatorBG v R a b c
#print axioms kernelPCY

theorem dividePCY (ab : ∀ a b : G, a*b=b*a) (p q s t : G) (r : ℕ)
    (h : p^r*t = s*q^r) : (p/q)^r = s/t := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  rw [div_pow,div_eq_div_iff_mul_eq_mul]
  exact h
#print axioms dividePCY
theorem finishPCY (V : G × G × G) (ab : ∀ a b : G, a*b=b*a)
    (r : ℕ) (hr : 1 < r) (h₁ : V.1^r = V.2.1) (h₂ : V.2.1^r = V.2.2) (h₃ : V.2.2^r = V.1) :
    0 < r*r*r-1 ∧ periodsBox V (r*r*r-1) (r*r*r-1) (r*r*r-1) ∧
    (∀ t : hullRC V, viewBG V t = 1 → viewBG V (shiftRC V t) = 1) ∧
    (∃! R : (viewBG V).range →* (viewBG V).range,
      ∀ t, R (projectedBG V t) = projectedBG V (shiftRC V t)) := by
  have inj := kernelPCY V ab r h₁ h₂ h₃
  obtain ⟨pos,pa⟩ := loopPCY _ _ _ r hr h₁ h₂ h₃
  have pb := (loopPCY _ _ _ r hr h₂ h₃ h₁).2
  have pc := (loopPCY _ _ _ r hr h₃ h₁ h₂).2
  refine ⟨pos,?_,(testBG V).mpr inj,(exactBG V).mpr inj⟩
  have liftP : ∀ g : (viewBG V).range, g.val^(r*r*r-1) = 1 →
      (g^(11 : ℕ))^(r*r*r-1) = 1 := by
    intro g h
    have t : g^(r*r*r-1) = 1 := Subtype.ext h
    have swap : ∀ (y : (viewBG V).range) (m n : ℕ), (y^m)^n = (y^n)^m := by
      intro y m n
      rw [← pow_mul,← pow_mul,Nat.mul_comm]
    exact (swap g 11 (r*r*r-1)).trans
      ((congrArg (fun y : (viewBG V).range => y^(11 : ℕ)) t).trans (one_pow _))
  let a := startRC V
  let b := shiftRC V a
  exact ⟨pos,pos,pos,liftP (projectedBG V a) pa,liftP (projectedBG V b) pb,
    liftP (projectedBG V (shiftRC V b)) pc⟩
#print axioms finishPCY

theorem scalarPCY (χ : charsR G 11) (r : ℕ) (a : v.1^r = v.2.1)
    (b : v.2.1^r = v.2.2) (c : v.2.2^r = v.1) :
    χ.val v.1 = χ.val v.2.1 ∧ χ.val v.2.1 = χ.val v.2.2 := by
  apply cycleTD _ _ _ (r : ZMod 11)
  · rw [← powerSV,a]
  · rw [← powerSV,b]
  · rw [← powerSV,c]
#print axioms scalarPCY

-- Two independent coordinates on the sum-zero plane. No rotation map is assumed.
theorem planePCY (χ ψ : charsR G 11)
    (sep : ∀ w : (viewBG v).range, χ.val w.val = 0 → ψ.val w.val = 0 → w.val = 1)
    (a : χ.val v.1 = 1) (b : χ.val v.2.1 = 0) (c : χ.val v.2.2 = -1)
    (d : ψ.val v.1 = 0) (e : ψ.val v.2.1 = 1) (f : ψ.val v.2.2 = -1) :
    (∀ w : (viewBG v).range, w^(11 : ℕ) = 1) ∧
    v.1*v.2.1*v.2.2 = 1 ∧ Function.Injective (viewBG v) := by
  have exp : ∀ w : (viewBG v).range, w^(11 : ℕ) = 1 := by
    intro w
    apply Subtype.ext
    apply sep (w^(11 : ℕ))
    · change χ.val (w.val^(11 : ℕ)) = 0
      rw [powerSV,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul]
    · change ψ.val (w.val^(11 : ℕ)) = 0
      rw [powerSV,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul]
  refine ⟨exp,?_,?_⟩
  · apply sep (projectedBG v (startRC v * shiftRC v (startRC v) *
        shiftRC v (shiftRC v (startRC v))))
    · change χ.val (v.1*v.2.1*v.2.2) = 0
      rw [χ.property,χ.property,a,b,c,add_zero,add_neg_cancel]
    · change ψ.val (v.1*v.2.1*v.2.2) = 0
      rw [ψ.property,ψ.property,d,e,f,zero_add,add_neg_cancel]
  let ξ : charsR G 11 := ⟨fun x => -ψ.val x,by
    intro x y
    rw [ψ.property]
    ring⟩
  let ζ : charsR G 11 := ⟨fun x => χ.val x - ψ.val x,by
    intro x y
    rw [χ.property,ψ.property]
    ring⟩
  have m₁ : ξ.val v.1 = χ.val v.2.1 := by
    change -ψ.val v.1 = _
    rw [d,b,neg_zero]
  have m₂ : ξ.val v.2.1 = χ.val v.2.2 := by
    change -ψ.val v.2.1 = _
    rw [e,c]
  have m₃ : ξ.val v.2.2 = χ.val v.1 := by
    change -ψ.val v.2.2 = _
    rw [f,a,neg_neg]
  have n₁ : ζ.val v.1 = ψ.val v.2.1 := by
    change χ.val v.1 - ψ.val v.1 = _
    rw [a,d,e,sub_zero]
  have n₂ : ζ.val v.2.1 = ψ.val v.2.2 := by
    change χ.val v.2.1 - ψ.val v.2.1 = _
    rw [b,e,f,zero_sub]
  have n₃ : ζ.val v.2.2 = ψ.val v.1 := by
    change χ.val v.2.2 - ψ.val v.2.2 = _
    rw [c,f,d,sub_self]
  apply (testBG v).mp
  intro t ht
  apply sep (projectedBG v (shiftRC v t))
  · have h := rotatePR χ ξ v m₁ m₂ m₃ t
    rw [ht,unitPR] at h
    exact h.symm
  · have h := rotatePR ψ ζ v n₁ n₂ n₃ t
    rw [ht,unitPR] at h
    exact h.symm
#print axioms planePCY

end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def refinePCY : Prop :=
  ∃ R : L → L → Prop, WellFounded R ∧ ∀ y, ¬ reachablePC T y →
    ∃ S : Sieve y, S ∈ T y ∧ ∀ w (g : w ⟶ y), S g →
      ∃ z, ∃ a : w ⟶ z, ∃ b : z ⟶ y, a ≫ b = g ∧ (reachablePC T z ∨ R z y)
#print axioms refinePCY

theorem sitePCY (run : refinePCY T) (x : L) : localRP T x := by
  obtain ⟨R,wf,step⟩ := run
  apply wf.induction x
  intro y ih
  apply (middleRO T y).mp
  have doneAt : ∀ z, reachablePC T z → localRP T z :=
    fun z h => (exitRP T z).mp ((boundaryPW5 T z).mp (leafPC T z h))
  by_cases h : reachablePC T y
  · exact ⟨⊤,T.top_mem y,fun _ g _ => ⟨y,g,𝟙 y,Category.comp_id g,doneAt y h⟩⟩
  obtain ⟨S,cov,factor⟩ := step y h
  refine ⟨S,cov,?_⟩
  intro w g hg
  obtain ⟨z,a,b,e,hz⟩ := factor w g hg
  exact ⟨z,a,b,e,hz.elim (doneAt z) (ih z)⟩
#print axioms sitePCY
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




theorem pathsPCY (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (r : ℕ) (hr : 1 < r) :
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
    P^r * E = D * Q^r → D^r * I = H * E^r → H^r * Q = P * I^r →
    V.1^r = V.2.1 ∧ V.2.1^r = V.2.2 ∧ V.2.2^r = V.1 ∧
    0 < r*r*r-1 ∧ periodsBox V (r*r*r-1) (r*r*r-1) (r*r*r-1) ∧
    (∀ t : hullRC V, viewBG V t = 1 → viewBG V (shiftRC V t) = 1) ∧
    (∃! R : (viewBG V).range →* (viewBG V).range,
      ∀ t, R (projectedBG V t) = projectedBG V (shiftRC V t)) := by
  intro V A Z B P Q D E H I e₁ e₂ e₃
  obtain ⟨p₁,p₂,p₃⟩ := cutsTD hc f x low a b c d u v w
  have l : V.1 = P/Q := p₁
  have m : V.2.1 = D/E := p₂
  have n : V.2.2 = H/I := p₃
  have ab := commH hc f x
  have h₁ : V.1^r = V.2.1 := by rw [l,m]; exact dividePCY ab P Q D E r e₁
  have h₂ : V.2.1^r = V.2.2 := by rw [m,n]; exact dividePCY ab D E H I r e₂
  have h₃ : V.2.2^r = V.1 := by rw [n,l]; exact dividePCY ab H I P Q r e₃
  exact ⟨h₁,h₂,h₃,finishPCY V ab r hr h₁ h₂ h₃⟩
#print axioms pathsPCY

theorem boundaryPCY (x : Obs) (detect :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∀ a, ∀ p q : F.toFunctor.obj a ⟶ F.toFunctor.obj a,
      (∀ b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b))
        KUOS.Architecture.C60PoleExchange.D5 →
        ∀ g : b ⟶ a, F.toFunctor.map g ≫ p = F.toFunctor.map g ≫ q) → p = q) :
    value209 hc f x = 1 := by
  classical
  apply jointRE hc f x
  intro F U hu
  by_cases seed : ∃ b ∈ U, separateRC (CategoryTheory.Aut (F.toFunctor.obj b))
      KUOS.Architecture.C60PoleExchange.D5
  · obtain ⟨b,hb,s⟩ := seed
    exact ⟨b,hb,fun z c _ _ => singleRC s z c⟩
  obtain ⟨a,ha⟩ := hu
  refine ⟨a,ha,?_⟩
  intro z _ incoming _
  apply Iso.ext
  apply detect a
  intro b s g
  exact (incoming b (fun hb => seed ⟨b,hb,s⟩) g).trans (Category.comp_id _).symm
#print axioms boundaryPCY

theorem rulePCY (sites : ∀ s, i ≤ s → s+4 ≤ j → refinePCY (J (s+4))) :
    rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  exact sitePCY _ (sites s lo hi) _
#print axioms rulePCY
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimePathCycle
