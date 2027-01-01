import KUOS.Architecture.DependentOriginationEtaPrimePlane
import Mathlib.Tactic.Ring

/-! Exact grid tests, directed boundary paths and persistent refinements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeResidueGrid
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




theorem deltaRG (a b : ℤ) (h : (a : ZMod 11) = b) : ∃ n : ℤ, a = b + n*11 := by
  have z : ((a-b : ℤ) : ZMod 11) = 0 := by rw [Int.cast_sub,h,sub_self]
  obtain ⟨n,e⟩ := (ZMod.intCast_zmod_eq_zero_iff_dvd (a-b) 11).mp z
  refine ⟨n,?_⟩
  change a-b = 11*n at e
  omega
#print axioms deltaRG

theorem powerRG (ab : ∀ a b : G, a*b=b*a) (i j k : ℤ) :
    wordLW v (i*11) (j*11) (k*11) = (wordLW v i j k)^(11 : ℕ) := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  apply Subtype.ext
  change v.1^(i*11)*v.2.1^(j*11)*v.2.2^(k*11) =
    (v.1^i*v.2.1^j*v.2.2^k)^(11 : ℕ)
  rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow]
  change (v.1^i*v.2.1^j*v.2.2^k)^((11 : ℕ) : ℤ) = (v.1^i*v.2.1^j*v.2.2^k)^(11 : ℕ)
  rw [zpow_natCast]
#print axioms powerRG

theorem liftRG (ab : ∀ a b : G, a*b=b*a) (i j k : ℤ) :
    (∃ l m n : ℤ, v.1^l*v.2.1^m*v.2.2^n = 1 ∧
      (l : ZMod 11) = i ∧ (m : ZMod 11) = j ∧ (n : ZMod 11) = k) ↔
    ∃ w : (viewBG v).range, wordLW v i j k = w^(11 : ℕ) := by
  constructor
  · rintro ⟨l,m,n,e,p,q,r⟩
    obtain ⟨a,ha⟩ := deltaRG i l p.symm
    obtain ⟨b,hb⟩ := deltaRG j m q.symm
    obtain ⟨c,hc⟩ := deltaRG k n r.symm
    have h : wordLW v l m n = 1 := Subtype.ext e
    refine ⟨wordLW v a b c,?_⟩
    rw [ha,hb,hc,addLW v ab,h,one_mul,powerRG v ab]
  rintro ⟨w,e⟩
  obtain ⟨a,b,c,rfl⟩ := spanLW v ab w
  rw [← powerRG v ab] at e
  have h : wordLW v (i-a*11) (j-b*11) (k-c*11) = 1 := by
    refine mul_right_cancel (show wordLW v (i-a*11) (j-b*11) (k-c*11) * wordLW v (a*11) (b*11) (c*11) = 1 * wordLW v (a*11) (b*11) (c*11) from ?_)
    rw [← addLW v ab,sub_add_cancel,sub_add_cancel,sub_add_cancel,one_mul,e]
  refine ⟨i-a*11,j-b*11,k-c*11,congrArg Subtype.val h,?_⟩
  simp only [Int.cast_sub,Int.cast_mul,Int.cast_ofNat,show (11 : ZMod 11) = 0 by decide,
    mul_zero,sub_zero,and_self]
#print axioms liftRG

theorem shiftRG (ab : ∀ a b : G, a*b=b*a) (d : ZMod 11) :
    let p : ℤ := (χ.val v.2.1-χ.val v.2.2).val
    let q : ℤ := (χ.val v.2.1-χ.val v.1).val
    shiftSL χ v d ↔ ∃ w : (viewBG v).range,
      wordLW v p (q-p) (-q) * wordLW v d.val d.val d.val = w^(11 : ℕ) := by
  intro p q
  simp only [← addLW v ab]
  rw [← liftRG v ab]
  have hp : (p : ZMod 11) = χ.val v.2.1-χ.val v.2.2 := by
    unfold p
    rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  have hq : (q : ZMod 11) = χ.val v.2.1-χ.val v.1 := by
    unfold q
    rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  simp only [Int.cast_add,Int.cast_sub,Int.cast_neg,Int.cast_natCast,ZMod.natCast_zmod_val,
    hp,hq,show χ.val v.2.1-χ.val v.1-(χ.val v.2.1-χ.val v.2.2) =
      χ.val v.2.2-χ.val v.1 by ring,neg_sub]
  rfl
#print axioms shiftRG

theorem testRG (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0)) :
    let p : ℤ := (χ.val v.2.1-χ.val v.2.2).val
    let q : ℤ := (χ.val v.2.1-χ.val v.1).val
    targetPR χ v ↔ ∃ d : ZMod 11, ∃ w : (viewBG v).range,
      wordLW v p (q-p) (-q) * wordLW v d.val d.val d.val = w^(11 : ℕ) := by
  intro p q
  rw [anyDT χ v ab ne]
  exact exists_congr (fun d => shiftRG χ v ab d)
#print axioms testRG

theorem ratioRG (ab : ∀ a b : G, a*b=b*a) (p q : ℤ) :
    (wordLW v p (q-p) (-q)).val = (v.1/v.2.1)^p*(v.2.1/v.2.2)^q := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  rw [realLW,zpow_sub,zpow_neg,div_zpow,div_zpow,div_eq_mul_inv,div_eq_mul_inv,
    mul_comm (v.2.1^q) ((v.2.1^p)⁻¹),← mul_assoc,← mul_assoc]
#print axioms ratioRG

theorem pointRG (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (nf : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0) :
    targetPR χ v ↔ ∃ w : (viewBG v).range,
      (v.1/v.2.1)^(χ.val v.2.1-χ.val v.2.2).val *
      (v.2.1/v.2.2)^(χ.val v.2.1-χ.val v.1).val = w.val^(11 : ℕ) := by
  have h : targetPR χ v ↔ shiftSL χ v 0 := by
    rw [anyDT χ v ab ne]
    constructor
    · rintro ⟨d,e⟩
      rwa [forceDT χ v ab ne nf d e] at e
    exact fun e => ⟨0,e⟩
  refine h.trans ((shiftRG χ v ab 0).trans ?_)
  have z : wordLW v (0 : ZMod 11).val (0 : ZMod 11).val (0 : ZMod 11).val = 1 := by
    apply Subtype.ext
    rw [realLW]
    simp
  simp only [z,mul_one]
  apply exists_congr
  intro w
  have eq := ratioRG v ab ((χ.val v.2.1-χ.val v.2.2).val : ℤ)
    ((χ.val v.2.1-χ.val v.1).val : ℤ)
  rw [zpow_natCast,zpow_natCast] at eq
  rw [← eq]
  exact ⟨fun e => congrArg Subtype.val e,fun e => Subtype.ext e⟩
#print axioms pointRG

theorem exactGridRG (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (nf : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0) :
    targetPR χ v ↔ ∃ p q : ZMod 11 × ZMod 11, p ≠ q ∧ ∃ w : (viewBG v).range,
      ((v.1/v.2.1)^p.1.val*(v.2.1/v.2.2)^p.2.val) /
      ((v.1/v.2.1)^q.1.val*(v.2.1/v.2.2)^q.2.val) = w.val^(11 : ℕ) := by
  constructor
  · intro h
    obtain ⟨w,e⟩ := (pointRG χ v ab ne nf).mp h
    refine ⟨(χ.val v.2.1-χ.val v.2.2,χ.val v.2.1-χ.val v.1),(0,0),?_,w,?_⟩
    · intro eq
      exact ne ⟨sub_eq_zero.mpr (sub_eq_zero.mp (congrArg Prod.snd eq)).symm,
        congrArg Prod.fst eq⟩
    simpa using e
  rintro ⟨p,q,n,w,e⟩
  by_contra bad
  exact n (gridPL χ v ab ne bad p q w e)
#print axioms exactGridRG
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem chainRG (x : L) (bad : ¬ localRP T x)
    (S : ∀ y, Sieve y) (cov : ∀ y, S y ∈ T y) :
    ∃ f : ℕ → L, f 0 = x ∧ ∀ n, ¬ reachablePC T (f n) ∧
      ∃ g : f (n+1) ⟶ f n, S (f n) g ∧ ∀ z (a : f (n+1) ⟶ z) (b : z ⟶ f n),
        a ≫ b = g → ¬ reachablePC T z := by
  classical
  obtain ⟨U,hx,avoid,stay⟩ := (trapPL T x).mp bad
  have step (y : U) : ∃ w : U, ∃ g : w.val ⟶ y.val, S y.val g ∧
      ∀ z (a : w.val ⟶ z) (b : z ⟶ y.val), a ≫ b = g → ¬ reachablePC T z := by
    obtain ⟨w,g,hg,h⟩ := stay y.val y.property (S y.val) (cov y.val)
    refine ⟨⟨w,h w (𝟙 w) g (Category.id_comp g)⟩,g,hg,?_⟩
    exact fun z a b e => avoid z (h z a b e)
  let f : ℕ → U := Nat.rec ⟨x,hx⟩ (fun _ y => Classical.choose (step y))
  exact ⟨fun n => (f n).val,rfl,fun n =>
    ⟨avoid _ (f n).property,Classical.choose_spec (step (f n))⟩⟩
#print axioms chainRG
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




theorem ruleRG (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    let y := ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop
    ∃ S : ∀ a, Sieve a, (∀ a, S a ∈ J (s+4) a) ∧
      ∀ g : ℕ → K (s+4), g 0 = y →
        (∀ n, ∃ p : g (n+1) ⟶ g n, S (g n) p) → ∃ n, reachablePC (J (s+4)) (g n)) :
    rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  obtain ⟨S,cov,run⟩ := sites s lo hi x
  by_contra bad
  obtain ⟨g,e,h⟩ := chainRG _ _ bad S cov
  have hit := run g e (fun n => by
    obtain ⟨p,hp,_⟩ := (h n).2
    exact ⟨p,hp⟩)
  obtain ⟨n,r⟩ := hit
  exact (h n).1 r
#print axioms ruleRG

theorem cutRG (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) {H : Type*} [Fintype H] (lt : Fintype.card H < 121)
    (q : ZMod 11 × ZMod 11 → H) :
    let V := differencesRC hc f x a b c d u v w
    let L := fun p : ZMod 11 × ZMod 11 => (V.1/V.2.1)^p.1.val*(V.2.1/V.2.2)^p.2.val
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    (∀ a b, q a = q b → ∃ t : (viewBG V).range, L a/L b = t.val^(11 : ℕ)) →
    targetPR χ V := by
  intro V L ne fib
  by_contra bad
  have inj : Function.Injective q := by
    intro a b e
    obtain ⟨t,h⟩ := fib a b e
    exact gridPL χ V (commH hc f x) ne bad a b t h
  have h := Fintype.card_le_of_injective q inj
  rw [Fintype.card_prod,ZMod.card] at h
  exact (Nat.not_le.mpr lt) h
#print axioms cutRG

open KUOS.Architecture.C60PolarDoubleCover

theorem pathRG (x : Obs) (run :
    let F := Face x.le x.extensionObj x.pointObj x.root
    let R := fun b a => separateRC (CategoryTheory.Aut (F.toFunctor.obj a)) Cover ∧
      ((∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨ (∃ g : a ⟶ b, Mono (F.toFunctor.map g)))
    ∀ a, ∃ b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b))
      KUOS.Architecture.C60PoleExchange.D5 ∧ Relation.ReflTransGen R b a) :
    value209 hc f x = 1 := by
  classical
  apply boundaryCP hc f x
  intro F U hu
  obtain ⟨a,ha⟩ := hu
  obtain ⟨b,seed,path⟩ := run a
  induction path with
  | refl => exact ⟨b,ha,Or.inl seed⟩
  | @tail c d _ edge ih =>
    by_cases mem : c ∈ U
    · exact ih mem
    refine ⟨d,ha,Or.inr ⟨edge.1,?_⟩⟩
    rcases edge.2 with e|e
    · exact Or.inl ⟨c,mem,e⟩
    · exact Or.inr ⟨c,mem,e⟩
#print axioms pathRG
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeResidueGrid
