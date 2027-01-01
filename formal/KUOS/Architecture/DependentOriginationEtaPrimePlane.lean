import KUOS.Architecture.DependentOriginationEtaPrimeCrossPower
import Mathlib.Tactic.Ring

/-! Separation modulo eleventh powers and persistent site obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimePlane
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



theorem solvePL (a b c x y z i j : ZMod 11)
    (d : (b-c)*x+(c-a)*y+(a-b)*z ≠ 0)
    (p : i*(a-b)+j*(b-c) = 0) (q : i*(x-y)+j*(y-z) = 0) :
    i = 0 ∧ j = 0 := by
  have cancel : ∀ t r : ZMod 11, r ≠ 0 → t*r = 0 → t = 0 := by decide +kernel
  constructor
  · apply cancel _ _ d
    calc
      _ = (b-c)*(i*(x-y)+j*(y-z))-(y-z)*(i*(a-b)+j*(b-c)) := by ring
      _ = 0 := by rw [p,q]; ring
  · apply cancel _ _ d
    calc
      _ = (x-y)*(i*(a-b)+j*(b-c))-(a-b)*(i*(x-y)+j*(y-z)) := by ring
      _ = 0 := by rw [p,q]; ring
#print axioms solvePL

theorem readPL (α : charsR G 11) (A B C w : G) (i j : ℤ)
    (e : (A/B)^i*(B/C)^j = w^(11 : ℕ)) :
    (i : ZMod 11)*(α.val A-α.val B)+j*(α.val B-α.val C) = 0 := by
  have h := congrArg α.val e
  rwa [α.property,intPD,intPD,diffSV,diffSV,powerSV,
    show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul] at h
#print axioms readPL

theorem planePL (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (bad : ¬ targetPR χ v) (i j : ℤ) (w : (viewBG v).range)
    (eq : (v.1/v.2.1)^i*(v.2.1/v.2.2)^j = w.val^(11 : ℕ)) :
    (i : ZMod 11) = 0 ∧ (j : ZMod 11) = 0 := by
  obtain ⟨ψ,h⟩ := (dualDT χ v ab ne).mp bad
  let A := projectedBG v (startRC v)
  let B := projectedBG v (shiftRC v (startRC v))
  let C := projectedBG v (shiftRC v (shiftRC v (startRC v)))
  have e : (A/B)^i*(B/C)^j = w^(11 : ℕ) := Subtype.ext eq
  exact solvePL (χ.val v.1) (χ.val v.2.1) (χ.val v.2.2) (ψ.val A) (ψ.val B)
    (ψ.val C) i j h.2 (readPL χ v.1 v.2.1 v.2.2 w.val i j eq) (readPL ψ A B C w i j e)
#print axioms planePL

theorem gridPL (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (bad : ¬ targetPR χ v) (p q : ZMod 11 × ZMod 11) (w : (viewBG v).range)
    (eq : ((v.1/v.2.1)^p.1.val*(v.2.1/v.2.2)^p.2.val) /
          ((v.1/v.2.1)^q.1.val*(v.2.1/v.2.2)^q.2.val) = w.val^(11 : ℕ)) : p = q := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  have h := planePL χ v ab ne bad ((p.1.val : ℤ)-q.1.val) ((p.2.val : ℤ)-q.2.val) w (by
    rw [zpow_sub,zpow_sub,zpow_natCast,zpow_natCast,zpow_natCast,zpow_natCast,
      ← div_eq_mul_inv,← div_eq_mul_inv,div_mul_div_comm]
    exact eq)
  simp only [Int.cast_sub,Int.cast_natCast,ZMod.natCast_zmod_val,sub_eq_zero] at h
  exact Prod.ext h.1 h.2
#print axioms gridPL

theorem returnPL {H : Type*} [Group H] (q : G →* H) (A B : G)
    (kernel : ∀ t, q t = 1 → ∃ r : ℤ, A^r = t) (hit : collidePR q B) :
    ∃ r s : ℤ, (s : ZMod 11) ≠ 0 ∧ A^r = B^s := by
  obtain ⟨i,j,ne,e⟩ := hit
  obtain ⟨r,h⟩ := kernel (B^i/B^j) (by rw [map_div,div_eq_one]; exact e)
  refine ⟨r,(i : ℤ)-j,?_,?_⟩
  · rw [Int.cast_sub,Int.cast_natCast,Int.cast_natCast]
    exact sub_ne_zero.mpr ne
  rwa [zpow_sub,zpow_natCast,zpow_natCast,← div_eq_mul_inv]
#print axioms returnPL

theorem smallPL {H : Type*} [Group H] [Fintype H] (q : G →* H)
    (lt : Fintype.card H < 11) (B : G) : collidePR q B := by
  by_contra miss
  have inj : Function.Injective (fun i : ZMod 11 => q (B^i.val)) := by
    intro a b e
    by_contra h
    exact miss ⟨a.val,b.val,by rwa [ZMod.natCast_zmod_val,ZMod.natCast_zmod_val],e⟩
  have h := Fintype.card_le_of_injective _ inj
  rw [ZMod.card] at h
  exact (Nat.not_le.mpr lt) h
#print axioms smallPL

theorem lowerPL {H : Type*} [Fintype H] (q : G → H)
    (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (bad : ¬ targetPR χ v)
    (fib : ∀ a b, q a = q b → ∃ w : (viewBG v).range, a/b = w.val^(11 : ℕ)) :
    121 ≤ Fintype.card H := by
  let f := fun p : ZMod 11 × ZMod 11 =>
    q ((v.1/v.2.1)^p.1.val*(v.2.1/v.2.2)^p.2.val)
  have inj : Function.Injective f := by
    intro a b e
    unfold f at e
    obtain ⟨w,h⟩ := fib _ _ e
    exact gridPL χ v ab ne bad a b w h
  have h := Fintype.card_le_of_injective f inj
  rw [Fintype.card_prod,ZMod.card] at h
  exact h
#print axioms lowerPL
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem trapPL (x : L) : (¬ localRP T x) ↔
    ∃ U : Set L, x ∈ U ∧ (∀ z ∈ U, ¬ reachablePC T z) ∧
      ∀ y ∈ U, ∀ S : Sieve y, S ∈ T y →
        ∃ w : L, ∃ g : w ⟶ y, S g ∧ ∀ (z : L) (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g → z ∈ U := by
  constructor
  · intro bad
    refine ⟨{y | ¬ localRP T y},bad,?_,fun y h S c => persistentRO T y h S c⟩
    intro z hz r
    exact hz ((exitRP T z).mp ((boundaryPW5 T z).mp (leafPC T z r)))
  rintro ⟨U,hx,avoid,stay⟩ ok
  obtain ⟨S,cov,step⟩ := (sieveAX T x).mp ok
  obtain ⟨w,g,hg,all⟩ := stay x hx S cov
  obtain ⟨z,a,b,e,r⟩ := step w g hg
  exact avoid z (all z a b e) r
#print axioms trapPL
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



theorem escapePL (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    let y := ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop
    ∀ U : Set (K (s+4)), y ∈ U → (∀ z ∈ U, ¬ reachablePC (J (s+4)) z) →
      ∃ a ∈ U, ∃ S : Sieve a, S ∈ J (s+4) a ∧ ∀ w (g : w ⟶ a), S g →
        ∃ z : K (s+4), ∃ p : w ⟶ z, ∃ q : z ⟶ a, p ≫ q = g ∧ z ∉ U) : rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  by_contra bad
  obtain ⟨U,hx,avoid,stay⟩ := (trapPL _ _).mp bad
  obtain ⟨a,ha,S,cov,step⟩ := sites s lo hi x U hx avoid
  obtain ⟨w,g,hg,all⟩ := stay a ha S cov
  obtain ⟨z,p,q,e,out⟩ := step w g hg
  exact out (all z p q e)
#print axioms escapePL

theorem recutPL (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) {H : Type u} [Group H]
    (q : Joint hc f x.le x.root →* H) :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let L := markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z
    let M := markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w
    let N := markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w)
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    (∀ t, q t = 1 → ∃ r : ℤ, L^r = t) → collidePR q M → collidePR q N →
    targetPR χ V := by
  intro V A Z B L M N ne ker hm hn
  obtain ⟨r,s,hs,e⟩ := returnPL q L M ker hm
  obtain ⟨t,h,hh,g⟩ := returnPL q L N ker hn
  exact recutCP hc f x low a b c d u v w χ r s t h hs hh ne e g
#print axioms recutPL

theorem limitPL (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) {H : Type u} [Group H] [Fintype H] (lt : Fintype.card H < 11)
    (q : Joint hc f x.le x.root →* H) :
    let V := differencesRC hc f x a b c d u v w
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let L := markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    (∀ t, q t = 1 → ∃ r : ℤ, L^r = t) →
    targetPR χ V := by
  intro V Z L ne ker
  exact recutPL hc f x low a b c d u v w χ q ne ker (smallPL q lt _) (smallPL q lt _)
#print axioms limitPL

open KUOS.Architecture.C60PolarDoubleCover

theorem seedPL (x : Obs) (run :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∃ rank : _ → ℕ, ∀ a, let G := CategoryTheory.Aut (F.toFunctor.obj a)
      separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
      (separateRC G Cover ∧
        ((∃ b, rank b < rank a ∧ ∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨
         (∃ b, rank b < rank a ∧ ∃ g : a ⟶ b, Mono (F.toFunctor.map g))))) :
    value209 hc f x = 1 := by
  classical
  obtain ⟨rank,step⟩ := run
  apply boundaryCP hc f x
  intro F U hu
  have ex : ∃ n : ℕ, ∃ a ∈ U, rank a = n := by
    obtain ⟨a,ha⟩ := hu
    exact ⟨_,a,ha,rfl⟩
  obtain ⟨a,ha,eq⟩ := Nat.find_spec ex
  have out : ∀ b, rank b < rank a → b ∉ U := by
    intro b lt hb
    rw [eq] at lt
    exact Nat.find_min ex lt ⟨b,hb,rfl⟩
  refine ⟨a,ha,?_⟩
  rcases step a with h|⟨c,h⟩
  · exact Or.inl h
  refine Or.inr ⟨c,?_⟩
  rcases h with ⟨b,l,g,e⟩|⟨b,l,g,e⟩
  · exact Or.inl ⟨b,out b l,g,e⟩
  · exact Or.inr ⟨b,out b l,g,e⟩
#print axioms seedPL
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimePlane
