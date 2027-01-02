import KUOS.Architecture.DependentOriginationEtaPrimeShortScan
import Mathlib.Tactic.Ring

/-! Exact translated tests for a short candidate and obstruction cycles.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeTranslate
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
set_option maxHeartbeats 64000000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195

open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)

open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)




section Algebra
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

theorem translateTR (a b c : ZMod 11) (flat : a+b+c = 0)
    (i j k : ℤ) (ok : admissibleSS a b c (i,j,k) = true) (m : ℤ) :
    admissibleSS a b c (i+m,j+m,k+m) = true := by
  unfold admissibleSS at ok ⊢
  dsimp only at ok ⊢
  obtain ⟨e,nz,_⟩ := of_decide_eq_true ok
  apply decide_eq_true
  rw [Int.cast_add,Int.cast_add,Int.cast_add]
  refine ⟨?_,?_,Or.inl flat⟩
  · calc
      _ = ((i : ZMod 11)*a+j*b+k*c)+m*(a+b+c) := by ring
      _ = 0 := by rw [e,flat,mul_zero,zero_add]
  intro bad
  apply nz
  calc
    _ = ((i : ZMod 11)+m)*b+(j+m : ZMod 11)*c+(k+m : ZMod 11)*a -
        m*(a+b+c) := by ring
    _ = 0 := by rw [bad,flat,mul_zero,sub_zero]
#print axioms translateTR

theorem nonzeroTR (a b c i j k t d : ZMod 11)
    (ne : ¬ (a-b = 0 ∧ b-c = 0)) (flat : a+b+c = 0)
    (r : i*t = b-c+d) (s : j*t = c-a+d) (u : k*t = a-b+d) : t ≠ 0 := by
  intro ht
  apply normAX a b c ne
  calc
    _ = (b-c+d)*b+(c-a+d)*c+(a-b+d)*a-d*(a+b+c) := by ring
    _ = 0 := by rw [← r,← s,← u,ht,flat]; ring
#print axioms nonzeroTR

theorem flatTR (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0)
    (i j k : ℤ)
    (ok : admissibleSS (χ.val v.1) (χ.val v.2.1) (χ.val v.2.2) (i,j,k) = true) :
    targetPR χ v ↔ ∃ m : ℕ, m < 11 ∧ ∃ w : (viewBG v).range,
      wordLW v (i+m) (j+m) (k+m) = w^(11 : ℕ) := by
  constructor
  · intro yes
    unfold admissibleSS at ok
    dsimp only at ok
    obtain ⟨e,nz,balance⟩ := of_decide_eq_true ok
    obtain ⟨t,d,_,r,s,u⟩ := centerSL _ _ _ i j k e nz balance
    obtain ⟨b,hb⟩ := solvePS t (nonzeroTR _ _ _ _ _ _ _ _ ne flat r s u)
    obtain ⟨f,l,m,n,g,x,y,z⟩ := (anyDT χ v ab ne).mp yes
    let a : ℤ := b.val
    let q := (f-d)*b
    have cast : (a : ZMod 11) = b := by unfold a; rw [Int.cast_natCast,ZMod.natCast_zmod_val]
    have step (X Y : ℤ) (B : ZMod 11) (p : (X : ZMod 11)*t = B+d)
        (h : (Y : ZMod 11) = B+f) :
        ((Y*a : ℤ) : ZMod 11) = ((X+q.val : ℤ) : ZMod 11) := by
      rw [Int.cast_mul,h,cast,Int.cast_add,Int.cast_natCast,ZMod.natCast_zmod_val]
      calc
        _ = ((X : ZMod 11)*t)*b + q := by rw [p]; unfold q; ring
        _ = _ := by rw [mul_assoc,mul_comm t b,hb,mul_one]
    letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
    refine ⟨q.val,q.val_lt,(liftRG v ab _ _ _).mp ?_⟩
    refine ⟨l*a,m*a,n*a,?_,step i l _ r x,step j m _ s y,step k n _ u z⟩
    rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,g,one_zpow]
  rintro ⟨m,_,w,h⟩
  exact rootSS χ v ab _ _ _ (translateTR _ _ _ flat i j k ok m) ⟨w,h⟩
#print axioms flatTR

theorem exactTR (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (i j k : ℤ)
    (ok : admissibleSS (χ.val v.1) (χ.val v.2.1) (χ.val v.2.2) (i,j,k) = true) :
    targetPR χ v ↔ ∃ m : ℕ, m < (if χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0 then 11 else 1) ∧
      ∃ w : (viewBG v).range, wordLW v (i+m) (j+m) (k+m) = w^(11 : ℕ) := by
  by_cases h : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0
  · rw [if_pos h]
    exact flatTR χ v ab ne h i j k ok
  rw [if_neg h,exactSS χ v ab ne h i j k ok]
  constructor
  · rintro ⟨w,e⟩
    exact ⟨0,by decide,w,by simpa using e⟩
  rintro ⟨m,lt,w,e⟩
  have z : m = 0 := by omega
  exact ⟨w,by simpa [z] using e⟩
#print axioms exactTR

def searchTR [DecidableEq G] (i j k : ℤ) (roots : List (viewBG v).range) : Bool :=
  (List.range (if χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0 then 11 else 1)).any
    fun m => roots.any fun w => decide
      (v.1^(i+m)*v.2.1^(j+m)*v.2.2^(k+m) = w.val^(11 : ℕ))
#print axioms searchTR

theorem searchSpecTR [DecidableEq G] (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (i j k : ℤ)
    (ok : admissibleSS (χ.val v.1) (χ.val v.2.1) (χ.val v.2.2) (i,j,k) = true)
    (roots : List (viewBG v).range)
    (full : ∀ w : (viewBG v).range, ∃ z ∈ roots, w^(11 : ℕ) = z^(11 : ℕ)) :
    searchTR χ v i j k roots = true ↔ targetPR χ v := by
  rw [exactTR χ v ab ne i j k ok]
  unfold searchTR
  simp only [List.any_eq_true,List.mem_range,decide_eq_true_eq]
  constructor
  · rintro ⟨m,hm,w,_,e⟩
    exact ⟨m,hm,w,Subtype.ext e⟩
  rintro ⟨m,hm,w,e⟩
  obtain ⟨z,hz,r⟩ := full w
  exact ⟨m,hm,z,hz,congrArg Subtype.val (e.trans r)⟩
#print axioms searchSpecTR
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem cycleTR [Fintype L] (x : L) (bad : ¬ localRP T x)
    (S : ∀ y, Sieve y) (cov : ∀ y, S y ∈ T y) :
    ∃ U : Set L, x ∈ U ∧ (∀ z ∈ U, ¬ reachablePC T z) ∧
      let R := fun w y : U => ∃ g : w.val ⟶ y.val, S y.val g ∧
        ∀ z (a : w.val ⟶ z) (b : z ⟶ y.val), a ≫ b = g → z ∈ U
      ∃ a b : U, R a b ∧ Relation.ReflTransGen R b a := by
  classical
  obtain ⟨U,hx,avoid,stay⟩ := (trapPL T x).mp bad
  refine ⟨U,hx,avoid,?_⟩
  intro R
  by_contra no
  obtain ⟨rank,drop⟩ := finiteRankRE R
    (fun a b e p => no ⟨a,b,e,p⟩)
  have ex : ∃ n : ℕ, ∃ a : U, rank a = n := ⟨_,⟨x,hx⟩,rfl⟩
  obtain ⟨a,eq⟩ := Nat.find_spec ex
  obtain ⟨w,g,hg,all⟩ := stay a.val a.property (S a.val) (cov a.val)
  let b : U := ⟨w,all w (𝟙 w) g (Category.id_comp g)⟩
  have lt := drop b a ⟨g,hg,all⟩
  rw [eq] at lt
  exact Nat.find_min ex lt ⟨b,rfl⟩
#print axioms cycleTR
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




theorem recutTR (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) (r s t : ℤ) :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let L := markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z
    let M := markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w
    let N := markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w)
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    admissibleSS (χ.val V.1) (χ.val V.2.1) (χ.val V.2.2) (r,s,t) = true →
    (targetPR χ V ↔ ∃ m : ℕ,
      m < (if χ.val V.1+χ.val V.2.1+χ.val V.2.2 = 0 then 11 else 1) ∧
      ∃ z : (viewBG V).range, L^(r+m)*M^(s+m)*N^(t+m) = z.val^(11 : ℕ)) := by
  intro V A Z B L M N ne ok
  obtain ⟨p₁,p₂,p₃⟩ := cutsTD hc f x low a b c d u v w
  have eq : V = (L,M,N) := Prod.ext p₁ (Prod.ext p₂ p₃)
  rw [exactTR χ V (commH hc f x) ne r s t ok]
  have h₁ : V.1 = L := congrArg Prod.fst eq
  have h₂ : V.2.1 = M := congrArg (fun p => p.2.1) eq
  have h₃ : V.2.2 = N := congrArg (fun p => p.2.2) eq
  constructor
  · rintro ⟨m,hm,z,e⟩
    have h := congrArg Subtype.val e
    rw [realLW,h₁,h₂,h₃] at h
    exact ⟨m,hm,z,h⟩
  rintro ⟨m,hm,z,e⟩
  rw [← h₁,← h₂,← h₃] at e
  exact ⟨m,hm,z,Subtype.ext e⟩
#print axioms recutTR

theorem stuckTR (x : Obs) (bad : value209 hc f x ≠ 1) :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∃ U : Set _, U.Nonempty ∧ ∀ a ∈ U, ∃ z : CategoryTheory.Aut (F.toFunctor.obj a),
      centralCT z ∧ z ≠ 1 ∧
      (∀ b ∉ U, ∀ g : b ⟶ a, F.toFunctor.map g ≫ z.hom = F.toFunctor.map g) ∧
      (∀ b ∉ U, ∀ g : a ⟶ b, z.hom ≫ F.toFunctor.map g = F.toFunctor.map g) := by
  classical
  intro F
  by_contra none
  apply bad
  apply jointRE hc f x
  intro F' U hu
  by_contra miss
  apply none
  refine ⟨U,hu,?_⟩
  intro a ha
  by_contra no
  apply miss
  refine ⟨a,ha,?_⟩
  intro z center incoming outgoing
  by_contra n
  exact no ⟨z,center,n,incoming,outgoing⟩
#print axioms stuckTR
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeTranslate
