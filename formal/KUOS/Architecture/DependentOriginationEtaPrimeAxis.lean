import KUOS.Architecture.DependentOriginationEtaPrimeLaw
import Mathlib.Tactic.Ring

/-! Normalized integral lifts, sieve ranks and actual incidence support.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeAxis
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
set_option maxHeartbeats 64000000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195


open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)


open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)

section Algebra

theorem directionAX (a b c i j k : ZMod 11)
    (nz : ¬ (i = 0 ∧ j = 0)) (s : i+j+k = 0) (e : i*a+j*b+k*c = 0) :
    ∃ t : ZMod 11, i*t = b-c ∧ j*t = c-a ∧ k*t = a-b := by
  have eq : i*(c-a) = j*(b-c) := by
    apply sub_eq_zero.mp
    calc
      _ = (i+j+k)*c-(i*a+j*b+k*c) := by ring
      _ = 0 := by rw [s,e,zero_mul,sub_zero]
  obtain ⟨t,u,w⟩ := scalarRP (c-a) (b-c) i j nz eq
  refine ⟨t,u,w,?_⟩
  calc
    k*t = (i+j+k)*t-i*t-j*t := by ring
    _ = a-b := by rw [s,u,w]; ring
#print axioms directionAX

theorem normAX (a b c : ZMod 11) (ne : ¬ (a-b = 0 ∧ b-c = 0)) :
    (b-c)*b+(c-a)*c+(a-b)*a ≠ 0 := by
  have h := (normPW5 (a-b) (b-c) ne).1
  rw [show (b-c)*b+(c-a)*c+(a-b)*a =
    (b-c)*(b-c)-(a-b)*(-((a-b)+(b-c))) by ring]
  exact h
#print axioms normAX

variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def liftAX : Prop :=
  ∃ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 ∧
    (i : ZMod 11) = χ.val v.2.1-χ.val v.2.2 ∧
    (j : ZMod 11) = χ.val v.2.2-χ.val v.1 ∧
    (k : ZMod 11) = χ.val v.1-χ.val v.2.1
#print axioms liftAX

def balancedAX : Prop :=
  ∃ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 ∧ weightLW i j k = 0 ∧
    ¬ ((i : ZMod 11) = 0 ∧ (j : ZMod 11) = 0)
#print axioms balancedAX

theorem evaluateAX (i j k : ℤ) (e : v.1^i * v.2.1^j * v.2.2^k = 1) :
    (i : ZMod 11)*χ.val v.1 + j*χ.val v.2.1 + k*χ.val v.2.2 = 0 := by
  have h := congrArg χ.val e
  rwa [χ.property,χ.property,intPD,intPD,intPD,zeroSV] at h
#print axioms evaluateAX

theorem normalizeAX (ab : ∀ a b : G, a*b=b*a) (h : balancedAX v) : liftAX χ v := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  obtain ⟨i,j,k,e,s,nz⟩ := h
  obtain ⟨t,m,n,p⟩ := directionAX _ _ _ i j k nz s (evaluateAX χ v i j k e)
  let l := (t.val : ℤ)
  have cast : (l : ZMod 11) = t := by unfold l; rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  refine ⟨i*l,j*l,k*l,?_,by rw [Int.cast_mul,cast,m],
    by rw [Int.cast_mul,cast,n],by rw [Int.cast_mul,cast,p]⟩
  rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,e,one_zpow]
#print axioms normalizeAX

theorem realizeAX (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (h : liftAX χ v) : targetPR χ v := by
  obtain ⟨i,j,k,e,m,n,p⟩ := h
  apply (obstructionLW χ v ab).mpr
  refine ⟨i,j,k,e,?_,Or.inr ?_⟩
  · unfold costLW
    rw [m,n,p]
    exact normAX _ _ _ ne
  unfold weightLW
  rw [m,n,p]
  ring
#print axioms realizeAX

theorem extractAX (ab : ∀ a b : G, a*b=b*a)
    (nonflat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0)
    (h : targetPR χ v) : balancedAX v := by
  obtain ⟨i,j,k,e,c,w⟩ := (obstructionLW χ v ab).mp h
  have s := w.resolve_left nonflat
  refine ⟨i,j,k,e,s,?_⟩
  rintro ⟨m,n⟩
  unfold weightLW at s
  rw [m,n,zero_add,zero_add] at s
  apply c
  unfold costLW
  rw [m,n,s,zero_mul,zero_mul,zero_mul,add_zero,add_zero]
#print axioms extractAX

theorem exactAX (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (nonflat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0) :
    targetPR χ v ↔ liftAX χ v :=
  ⟨fun h => normalizeAX χ v ab (extractAX χ v ab nonflat h),realizeAX χ v ab ne⟩
#print axioms exactAX

theorem secondAX (ab : ∀ a b : G, a*b=b*a) (ψ : charsR G 11)
    (sep : (χ.val v.2.1-χ.val v.2.2)*ψ.val v.1 +
      (χ.val v.2.2-χ.val v.1)*ψ.val v.2.1 +
      (χ.val v.1-χ.val v.2.1)*ψ.val v.2.2 ≠ 0) : ¬ balancedAX v := by
  intro h
  obtain ⟨i,j,k,e,m,n,p⟩ := normalizeAX χ v ab h
  have z := evaluateAX ψ v i j k e
  rw [m,n,p] at z
  exact sep z
#print axioms secondAX

theorem flatAX (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0) :
    targetPR χ v ↔ skewRP v := by
  let a := χ.val v.1
  let b := χ.val v.2.1
  let c := χ.val v.2.2
  change a+b+c = 0 at flat
  constructor
  · intro h
    obtain ⟨i,j,k,e,cost,_⟩ := (obstructionLW χ v ab).mp h
    refine ⟨i,j,k,?_,?_⟩
    · rw [map_mul,map_mul,map_zpow,map_zpow,map_zpow]
      exact e
    rintro ⟨m,n⟩
    apply cost
    change (i : ZMod 11)*b+j*c+k*a = 0
    rw [m,n,← mul_add,← mul_add,add_comm _ a,← add_assoc,flat,mul_zero]
  rintro ⟨i,j,k,e,nz⟩
  rw [map_mul,map_mul,map_zpow,map_zpow,map_zpow] at e
  have law : v.1^i*v.2.1^j*v.2.2^k = 1 := e
  apply (obstructionLW χ v ab).mpr
  refine ⟨i,j,k,law,?_,Or.inl flat⟩
  intro z
  have u : (i : ZMod 11)*a+j*b+k*c = 0 := evaluateAX χ v i j k law
  change (i : ZMod 11)*b+j*c+k*a = 0 at z
  have w : (i : ZMod 11)*c+j*a+k*b = 0 := calc
    _ = ((i : ZMod 11)+j+k)*(a+b+c)-(i*a+j*b+k*c)-(i*b+j*c+k*a) := by ring
    _ = 0 := by rw [flat,u,z,mul_zero,sub_zero,sub_zero]
  obtain ⟨m,n,_⟩ := kernelPD a b c i j k ne u z w
  exact nz ⟨m,n⟩
#print axioms flatAX
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem sieveAX (x : L) : localRP T x ↔ ∃ S : Sieve x, S ∈ T x ∧
    ∀ (w : L) (g : w ⟶ x), S g →
      ∃ (z : L) (a : w ⟶ z) (b : z ⟶ x), a ≫ b = g ∧ reachablePC T z := by
  constructor
  · intro h
    have cov := (boundaryPW5 T x).mpr ((exitRP T x).mpr h)
    let S : Sieve x := {
      arrows := fun {w} g => ∃ (z : L) (a : w ⟶ z) (b : z ⟶ x), a ≫ b = g ∧ reachablePC T z
      downward_closed := by
        rintro w v g ⟨z,a,b,e,k⟩ c
        exact ⟨z,c ≫ a,b,by rw [Category.assoc,e],k⟩ }
    refine ⟨S,?_,fun _ _ h => h⟩
    apply T.superset_covering _ ((sievePC T x).mp cov)
    rw [Sieve.generate_le_iff]
    intro z b r
    exact ⟨z,𝟙 z,b,Category.id_comp b,r⟩
  rintro ⟨S,cov,step⟩
  by_contra bad
  obtain ⟨w,g,hg,stay⟩ := persistentRO T x bad S cov
  obtain ⟨z,a,b,e,r⟩ := step w g hg
  exact stay z a b e ((exitRP T z).mp ((boundaryPW5 T z).mp (leafPC T z r)))
#print axioms sieveAX

theorem restrictAX (x y : L) (p : y ⟶ x) (h : dropLW T x) : dropLW T y := by
  obtain ⟨r,run⟩ := h
  refine ⟨r,?_⟩
  rintro z ⟨g⟩
  exact run z ⟨g ≫ p⟩
#print axioms restrictAX

theorem zeroAX (x : L) : dropLW T x ↔ ∀ y : L, Nonempty (y ⟶ x) → localRP T y := by
  constructor
  · rintro h y ⟨p⟩
    exact rankLW T y (restrictAX T x y p h)
  intro run
  refine ⟨fun _ => 0,?_⟩
  intro y p _
  obtain ⟨S,cov,step⟩ := (sieveAX T y).mp (run y p)
  refine ⟨S,cov,?_⟩
  intro w g hg
  obtain ⟨z,a,b,e,h⟩ := step w g hg
  exact ⟨z,a,b,e,Or.inl h⟩
#print axioms zeroAX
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






theorem ruleAX (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    let y := ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop
    ∃ S : Sieve y, S ∈ J (s+4) y ∧ ∀ (w : K (s+4)) (g : w ⟶ y), S g →
      ∃ (z : K (s+4)) (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g ∧ reachablePC (J (s+4)) z) :
    rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  exact (sieveAX _ _).mpr (sites s lo hi x)
#print axioms ruleAX

theorem recutAX (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let L := markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z
    let M := markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w
    let N := markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w)
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    χ.val V.1+χ.val V.2.1+χ.val V.2.2 ≠ 0 →
    (targetPR χ V ↔ liftAX χ (L,M,N)) := by
  intro V A Z B L M N ne nonflat
  obtain ⟨r,s,t⟩ := cutsTD hc f x low a b c d u v w
  have e : V = (L,M,N) := Prod.ext r (Prod.ext s t)
  rw [← e]
  exact exactAX χ V (commH hc f x) ne nonflat
#print axioms recutAX

open KUOS.Architecture.C60PolarDoubleCover

def supportAX (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  let U := {a | evalCU F a (value209 hc f x) ≠ 1}
  U.Nonempty →
    ∃ a ∈ U, let G := CategoryTheory.Aut (F.toFunctor.obj a)
      separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
      (separateRC G Cover ∧ ∀ z : G, centralCT z → z^2 = 1 → z ≠ 1 →
        (∃ b ∉ U, ∃ g : b ⟶ a, F.toFunctor.map g ≫ z.hom ≠ F.toFunctor.map g) ∨
        (∃ b ∉ U, ∃ g : a ⟶ b, z.hom ≫ F.toFunctor.map g ≠ F.toFunctor.map g))
#print axioms supportAX

theorem supportTestAX (x : Obs) (h : boundaryOF hc f x) : supportAX hc f x := by
  intro hu
  exact h _ hu
#print axioms supportTestAX

theorem naturalAX (x : Obs) (run : supportAX hc f x) : value209 hc f x = 1 := by
  classical
  let F := Face x.le x.extensionObj x.pointObj x.root
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  let U := {a | evalCU F a z ≠ 1}
  have empty : ¬ U.Nonempty := by
    intro hu
    obtain ⟨a,ha,h⟩ := run hu
    have c := pointTD hc f x z a
    rcases h with d|⟨cover,test⟩
    · exact ha (singleRC d _ c)
    rcases test _ c (doubleRC cover _ c) ha with ⟨b,hb,g,no⟩|⟨b,hb,g,no⟩
    · have e : w.app b = 𝟙 _ :=
        congrArg Iso.hom (show evalCU F b z = 1 from Classical.byContradiction hb)
      exact no ((w.naturality g).trans ((congrArg (fun t => t ≫ F.toFunctor.map g) e).trans
        (Category.id_comp _)))
    have e : w.app b = 𝟙 _ :=
      congrArg Iso.hom (show evalCU F b z = 1 from Classical.byContradiction hb)
    exact no ((w.naturality g).symm.trans ((congrArg (fun t => F.toFunctor.map g ≫ t) e).trans
      (Category.comp_id _)))
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  have e : evalCU F a z = 1 := by
    by_contra bad
    exact empty ⟨a,bad⟩
  exact congrArg Iso.hom e
#print axioms naturalAX

theorem exactSupportAX (x : Obs) : supportAX hc f x ↔ value209 hc f x = 1 := by
  refine ⟨naturalAX hc f x,?_⟩
  intro e hu
  let F := Face x.le x.extensionObj x.pointObj x.root
  obtain ⟨a,ha⟩ := hu
  exfalso
  apply ha
  change evalCU F a (value209 hc f x) = 1
  rw [e,map_one]
#print axioms exactSupportAX

theorem actionAX (run : ∀ x : Obs, supportAX hc f x) : rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  exact fun x => naturalAX hc f x (run x)
#print axioms actionAX
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeAxis
