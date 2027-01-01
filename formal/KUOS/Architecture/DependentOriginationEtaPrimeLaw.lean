import KUOS.Architecture.DependentOriginationEtaPrimeOffset
import Mathlib.Tactic.Ring

/-! Integral laws, construction of offset characters and residual obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeLaw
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

def wordLW (i j k : ℤ) : (viewBG v).range :=
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  projectedBG v A ^ i * projectedBG v B ^ j * projectedBG v C ^ k
#print axioms wordLW

theorem realLW (i j k : ℤ) :
    (wordLW v i j k).val = v.1^i * v.2.1^j * v.2.2^k := rfl
#print axioms realLW

theorem spanLW (ab : ∀ a b : G, a*b=b*a) (x : (viewBG v).range) :
    ∃ i j k : ℤ, wordLW v i j k = x := by
  obtain ⟨t,rfl⟩ := ontoBG v x
  obtain ⟨i,j,k,h⟩ := normalPD v ab t
  refine ⟨i,j,k,?_⟩
  rw [h,map_mul,map_mul,map_zpow,map_zpow,map_zpow]
  rfl
#print axioms spanLW

theorem addLW (ab : ∀ a b : G, a*b=b*a) (i j k l m n : ℤ) :
    wordLW v (i+l) (j+m) (k+n) = wordLW v i j k * wordLW v l m n := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  apply Subtype.ext
  change v.1^(i+l)*v.2.1^(j+m)*v.2.2^(k+n) =
    v.1^i*v.2.1^j*v.2.2^k * (v.1^l*v.2.1^m*v.2.2^n)
  rw [zpow_add,zpow_add,zpow_add,mul_mul_mul_comm (v.1^i) (v.1^l),
    mul_mul_mul_comm (v.1^i*v.2.1^j) (v.1^l*v.2.1^m)]
#print axioms addLW

def weightLW (i j k : ℤ) : ZMod 11 := (i : ZMod 11)+j+k
#print axioms weightLW

def costLW (i j k : ℤ) : ZMod 11 :=
  (i : ZMod 11)*χ.val v.2.1 + j*χ.val v.2.2 + k*χ.val v.1
#print axioms costLW

def lawLW (d : ZMod 11) : Prop :=
  ∀ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 →
    costLW χ v i j k + weightLW i j k*d = 0
#print axioms lawLW

theorem necessaryLW (d : ZMod 11) (ok : offsetOF χ v d) : lawLW χ v d := by
  obtain ⟨ψ,h⟩ := ok
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  have a : ψ.val (projectedBG v A) = χ.val v.2.1+d := congrArg Prod.fst h
  have b : ψ.val (projectedBG v B) = χ.val v.2.2+d := congrArg (fun p => p.2.1) h
  have c : ψ.val (projectedBG v C) = χ.val v.1+d := congrArg (fun p => p.2.2) h
  intro i j k e
  have r : wordLW v i j k = 1 := Subtype.ext e
  have z : ψ.val (projectedBG v A ^ i * projectedBG v B ^ j * projectedBG v C ^ k) = 0 :=
    (congrArg ψ.val r).trans (zeroSV ψ)
  rw [ψ.property,ψ.property,intPD,intPD,intPD,a,b,c] at z
  unfold costLW weightLW
  calc
    _ = (i : ZMod 11)*(χ.val v.2.1+d) + j*(χ.val v.2.2+d) + k*(χ.val v.1+d) := by ring
    _ = 0 := z
#print axioms necessaryLW

theorem constructLW (ab : ∀ a b : G, a*b=b*a) (d : ZMod 11)
    (ok : lawLW χ v d) : offsetOF χ v d := by
  let f := fun i j k : ℤ => costLW χ v i j k + weightLW i j k*d
  have same (i j k l m n : ℤ) (e : wordLW v i j k = wordLW v l m n) :
      f i j k = f l m n := by
    have w : wordLW v (i-l) (j-m) (k-n) = 1 := by
      refine mul_right_cancel (show wordLW v (i-l) (j-m) (k-n) * wordLW v l m n = 1 * wordLW v l m n from ?_)
      rw [← addLW v ab,sub_add_cancel,sub_add_cancel,sub_add_cancel,one_mul,e]
    have h := ok (i-l) (j-m) (k-n) (congrArg Subtype.val w)
    apply sub_eq_zero.mp
    calc
      _ = f (i-l) (j-m) (k-n) := by
        unfold f costLW weightLW
        rw [Int.cast_sub,Int.cast_sub,Int.cast_sub]
        ring
      _ = 0 := h
  let i := fun x => Classical.choose (spanLW v ab x)
  have ij (x) : ∃ j k, wordLW v (i x) j k = x := Classical.choose_spec (spanLW v ab x)
  let j := fun x => Classical.choose (ij x)
  have jk (x) : ∃ k, wordLW v (i x) (j x) k = x := Classical.choose_spec (ij x)
  let k := fun x => Classical.choose (jk x)
  have eq (x) : wordLW v (i x) (j x) (k x) = x := Classical.choose_spec (jk x)
  let F := fun x => f (i x) (j x) (k x)
  have read (l m n : ℤ) : F (wordLW v l m n) = f l m n :=
    same _ _ _ _ _ _ (eq _)
  have add (x y : (viewBG v).range) : F (x*y) = F x + F y := by
    have e : wordLW v (i (x*y)) (j (x*y)) (k (x*y)) =
        wordLW v (i x+i y) (j x+j y) (k x+k y) := by rw [addLW v ab,eq,eq,eq]
    unfold F
    rw [same _ _ _ _ _ _ e]
    unfold f costLW weightLW
    rw [Int.cast_add,Int.cast_add,Int.cast_add]
    ring
  refine ⟨⟨F,add⟩,Prod.ext ?_ (Prod.ext ?_ ?_)⟩
  · have h := read 1 0 0
    simp [wordLW,f,costLW,weightLW] at h
    exact h
  · have h := read 0 1 0
    simp [wordLW,f,costLW,weightLW] at h
    exact h
  have h := read 0 0 1
  simp [wordLW,f,costLW,weightLW] at h
  exact h
#print axioms constructLW

theorem exactLW (ab : ∀ a b : G, a*b=b*a) (d : ZMod 11) :
    offsetOF χ v d ↔ lawLW χ v d :=
  ⟨necessaryLW χ v d,constructLW χ v ab d⟩
#print axioms exactLW

theorem allLW (ab : ∀ a b : G, a*b=b*a) :
    (∀ d, offsetOF χ v d) ↔ ∀ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 →
      costLW χ v i j k = 0 ∧ weightLW i j k = 0 := by
  constructor
  · intro h i j k e
    have p := necessaryLW χ v 0 (h 0) i j k e
    have q := necessaryLW χ v 1 (h 1) i j k e
    rw [mul_zero,add_zero] at p
    rw [p,zero_add,mul_one] at q
    exact ⟨p,q⟩
  intro h d
  apply constructLW χ v ab d
  intro i j k e
  obtain ⟨p,q⟩ := h i j k e
  rw [p,q,zero_mul,add_zero]
#print axioms allLW

theorem oneLW (ab : ∀ a b : G, a*b=b*a) (d : ZMod 11) :
    (offsetOF χ v d ∧ ∀ e, offsetOF χ v e → e = d) ↔
      lawLW χ v d ∧ ∃ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 ∧ weightLW i j k ≠ 0 := by
  constructor
  · rintro ⟨ok,unique⟩
    have law := necessaryLW χ v d ok
    refine ⟨law,?_⟩
    by_contra no
    have every : ∀ e, offsetOF χ v e := by
      apply (allLW χ v ab).mpr
      intro i j k h
      have z : weightLW i j k = 0 := by
        by_contra nz
        exact no ⟨i,j,k,h,nz⟩
      have c := law i j k h
      rw [z,zero_mul,add_zero] at c
      exact ⟨c,z⟩
    exact (by decide : (0 : ZMod 11) ≠ 1)
      ((unique 0 (every 0)).trans (unique 1 (every 1)).symm)
  rintro ⟨law,i,j,k,h,nz⟩
  refine ⟨constructLW χ v ab d law,?_⟩
  intro e ok
  have eq := add_left_cancel ((necessaryLW χ v e ok i j k h).trans (law i j k h).symm)
  exact sub_eq_zero.mp ((zeroPD _ _ (show weightLW i j k * (e-d) = 0 by rw [mul_sub,eq,sub_self])).resolve_left nz)
#print axioms oneLW

theorem obstructionLW (ab : ∀ a b : G, a*b=b*a) :
    targetPR χ v ↔ ∃ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 ∧
      costLW χ v i j k ≠ 0 ∧
      (χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0 ∨ weightLW i j k = 0) := by
  constructor
  · rintro ⟨t,e,r⟩
    obtain ⟨i,j,k,h⟩ := normalPD v ab t
    let A := startRC v
    let B := shiftRC v A
    let C := shiftRC v B
    change t = A^i*B^j*C^k at h
    have law : v.1^i * v.2.1^j * v.2.2^k = 1 := by
      rw [h,map_mul,map_mul,map_zpow,map_zpow,map_zpow] at e
      exact e
    have read (β : charsR (hullRC v) 11) :
        β.val t = (i : ZMod 11)*β.val A + j*β.val B + k*β.val C := by
      rw [h,β.property,β.property,intPD,intPD,intPD]
    have m : costLW χ v i j k = 1 :=
      (read (secondPS χ v)).symm.trans (congrArg (fun p => p.2.1) r)
    refine ⟨i,j,k,law,by rw [m]; decide,?_⟩
    let a := χ.val v.1
    let b := χ.val v.2.1
    let c := χ.val v.2.2
    have x : (i : ZMod 11)*a + j*b + k*c = 0 :=
      (read (firstRC χ v)).symm.trans (congrArg Prod.fst r)
    have y : (i : ZMod 11)*(b+c) + j*(c+a) + k*(a+b) = 0 :=
      (read (tailPS χ v)).symm.trans
        ((congrArg (fun p : ZMod 11 × ZMod 11 × ZMod 11 => p.2.1+p.2.2) r).trans (add_neg_cancel 1))
    apply zeroPD
    change (a+b+c) * weightLW i j k = 0
    calc
      _ = ((i : ZMod 11)*a+j*b+k*c) + (i*(b+c)+j*(c+a)+k*(a+b)) := by unfold weightLW; ring
      _ = 0 := by rw [x,y,add_zero]
  rintro ⟨i,j,k,e,nz,branch⟩
  by_contra no
  obtain ⟨q,w⟩ := (witnessOF χ v).mp no
  have z := necessaryLW χ v _ w i j k e
  apply nz
  rcases branch with h|h
  · rwa [h,mul_zero,neg_zero,mul_zero,add_zero] at z
  rwa [h,zero_mul,add_zero] at z
#print axioms obstructionLW

theorem noneLW (ab : ∀ a b : G, a*b=b*a)
    (ne : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0) :
    (¬ ∃ d, offsetOF χ v d) ↔ ∃ i j k : ℤ,
      v.1^i * v.2.1^j * v.2.2^k = 1 ∧ costLW χ v i j k ≠ 0 ∧ weightLW i j k = 0 := by
  classical
  rw [← freeOF χ v ne,not_not,obstructionLW χ v ab]
  simp only [ne,false_or]
#print axioms noneLW
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def dropLW (x : L) : Prop :=
  ∃ r : L → ℕ, ∀ y : L, Nonempty (y ⟶ x) → ¬ reachablePC T y →
    ∃ S : Sieve y, S ∈ T y ∧ ∀ (w : L) (g : w ⟶ y), S g →
      ∃ (z : L) (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g ∧
        (reachablePC T z ∨ r z < r y)
#print axioms dropLW

theorem rankLW (x : L) (run : dropLW T x) : localRP T x := by
  obtain ⟨r,h⟩ := run
  have aux (n : ℕ) : ∀ y : L, Nonempty (y ⟶ x) → r y = n → localRP T y := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      rintro y ⟨p⟩ e
      by_contra bad
      have no : ¬ reachablePC T y := fun a =>
        bad ((exitRP T y).mp ((boundaryPW5 T y).mp (leafPC T y a)))
      obtain ⟨S,cov,step⟩ := h y ⟨p⟩ no
      obtain ⟨w,g,hg,stay⟩ := persistentRO T y bad S cov
      obtain ⟨z,a,b,m,k⟩ := step w g hg
      apply stay z a b m
      rcases k with t|t
      · exact (exitRP T z).mp ((boundaryPW5 T z).mp (leafPC T z t))
      rw [e] at t
      exact ih (r z) t z ⟨b ≫ p⟩ rfl
  exact aux (r x) x ⟨𝟙 x⟩ rfl
#print axioms rankLW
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






theorem ruleLW (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    dropLW (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  exact rankLW _ _ (sites s lo hi x)
#print axioms ruleLW

theorem actualLW (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    targetPR χ V ↔ ∃ i j k : ℤ, V.1^i * V.2.1^j * V.2.2^k = 1 ∧
      costLW χ V i j k ≠ 0 ∧
      (χ.val V.1+χ.val V.2.1+χ.val V.2.2 = 0 ∨ weightLW i j k = 0) := by
  intro V
  exact obstructionLW χ V (commH hc f x)
#print axioms actualLW

theorem boundaryLW (x : Obs) : incidencesRO hc f x ↔ boundaryOF hc f x := by
  classical
  refine ⟨?_,incidenceOF hc f x⟩
  intro run U hu
  obtain ⟨a,ha⟩ := hu
  by_contra no
  refine run {b | b ∉ U} ?_ ?_ a ha
  · intro b sep hb
    exact no ⟨b,hb,Or.inl sep⟩
  intro b G sep test hb
  refine no ⟨b,hb,Or.inr ⟨sep,?_⟩⟩
  intro z c sq ne
  by_contra none
  apply ne
  apply test z c sq
  · intro d hd g
    by_contra miss
    exact none (Or.inl ⟨d,hd,g,miss⟩)
  intro d hd g
  by_contra miss
  exact none (Or.inr ⟨d,hd,g,miss⟩)
#print axioms boundaryLW
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeLaw
