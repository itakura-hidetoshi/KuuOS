import KUOS.Architecture.DependentOriginationEtaPrimeResidueGrid
import Mathlib.Tactic.Ring

/-! Diagonal roots, offset classification and propagation without intermediate separation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeOffsetLine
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





theorem peelOL (ab : ∀ a b : G, a*b=b*a) (x y : G) (n : ℤ)
    (nz : (n : ZMod 11) ≠ 0) (eq : x^n = y^(11 : ℕ)) :
    ∃ z : G, x = z^(11 : ℕ) := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  have solve : ∀ a : ZMod 11, a ≠ 0 → ∃ b : ZMod 11, a*b = 1 := by decide +kernel
  obtain ⟨b,h⟩ := solve n nz
  let k : ℤ := b.val
  obtain ⟨l,e⟩ := deltaRG 1 (n*k) (by
    unfold k
    rw [Int.cast_one,Int.cast_mul,Int.cast_natCast,ZMod.natCast_zmod_val,h])
  have m : y^(11 : ℕ) = y^(11 : ℤ) := (zpow_natCast y 11).symm
  refine ⟨y^k*x^l,?_⟩
  calc
    x = x^(1 : ℤ) := (zpow_one x).symm
    _ = (y^k*x^l)^(11 : ℤ) := by
      rw [e,zpow_add,zpow_mul,eq,m,← zpow_mul,mul_comm (11 : ℤ) k,zpow_mul y k,
        zpow_mul x l,mul_zpow]
    _ = _ := zpow_natCast _ 11
#print axioms peelOL

theorem diffOL (ab : ∀ a b : G, a*b=b*a) (P D : G) (d e : ZMod 11) (ne : d ≠ e)
    (hd : ∃ w : G, P*D^d.val = w^(11 : ℕ))
    (he : ∃ w : G, P*D^e.val = w^(11 : ℕ)) : ∃ z : G, D = z^(11 : ℕ) := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  obtain ⟨x,hx⟩ := hd
  obtain ⟨y,hy⟩ := he
  apply peelOL ab D (x/y) ((d.val : ℤ)-e.val)
  · rw [Int.cast_sub,Int.cast_natCast,Int.cast_natCast,ZMod.natCast_zmod_val,
      ZMod.natCast_zmod_val]
    exact sub_ne_zero.mpr ne
  rw [zpow_sub,zpow_natCast,zpow_natCast,← div_eq_mul_inv,div_pow,← hx,← hy,
    mul_div_mul_left_eq_div]
#print axioms diffOL

theorem moveOL (ab : ∀ a b : G, a*b=b*a) (P D : G) (d e : ZMod 11)
    (hd : ∃ w : G, P*D^d.val = w^(11 : ℕ))
    (root : ∃ z : G, D = z^(11 : ℕ)) : ∃ w : G, P*D^e.val = w^(11 : ℕ) := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  obtain ⟨x,hx⟩ := hd
  obtain ⟨z,rfl⟩ := root
  refine ⟨x/z^d.val*z^e.val,?_⟩
  rw [mul_pow,div_pow,← hx,← pow_mul z 11 d.val,mul_comm 11 d.val,pow_mul,
    mul_div_cancel_right,← pow_mul z 11 e.val,mul_comm 11 e.val,pow_mul]
#print axioms moveOL

theorem lineOL (ab : ∀ a b : G, a*b=b*a) (d : ZMod 11) :
    let p : ℤ := (χ.val v.2.1-χ.val v.2.2).val
    let q : ℤ := (χ.val v.2.1-χ.val v.1).val
    shiftSL χ v d ↔ ∃ w : (viewBG v).range,
      wordLW v p (q-p) (-q) * (wordLW v 1 1 1)^d.val = w^(11 : ℕ) := by
  intro p q
  refine (shiftRG χ v ab d).trans ?_
  have h : wordLW v d.val d.val d.val = (wordLW v 1 1 1)^d.val := by
    letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
    apply Subtype.ext
    change v.1^(d.val : ℤ)*v.2.1^(d.val : ℤ)*v.2.2^(d.val : ℤ) =
      (v.1^(1 : ℤ)*v.2.1^(1 : ℤ)*v.2.2^(1 : ℤ))^d.val
    rw [zpow_natCast,zpow_natCast,zpow_natCast,zpow_one,zpow_one,zpow_one,
      mul_pow,mul_pow]
  rw [h]
#print axioms lineOL

theorem diagonalOL (ab : ∀ a b : G, a*b=b*a) (d : ZMod 11) (hd : shiftSL χ v d) :
    (∃ e, d ≠ e ∧ shiftSL χ v e) ↔
      ∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ) := by
  have comm (x y : (viewBG v).range) : x*y = y*x := Subtype.ext (ab x.val y.val)
  constructor
  · rintro ⟨e,n,h⟩
    exact diffOL comm _ _ d e n ((lineOL χ v ab d).mp hd) ((lineOL χ v ab e).mp h)
  intro root
  refine ⟨d+1,?_,(lineOL χ v ab _).mpr (moveOL comm _ _ d _ ((lineOL χ v ab d).mp hd) root)⟩
  exact (by decide +kernel : ∀ a : ZMod 11, a ≠ a+1) d
#print axioms diagonalOL

theorem classifyOL (ab : ∀ a b : G, a*b=b*a) :
    (∀ d, ¬ shiftSL χ v d) ∨ (∃! d, shiftSL χ v d) ∨ (∀ d, shiftSL χ v d) := by
  classical
  by_cases hit : ∃ d, shiftSL χ v d
  · obtain ⟨d,h⟩ := hit
    right
    by_cases more : ∃ e, d ≠ e ∧ shiftSL χ v e
    · right
      intro t
      have comm (x y : (viewBG v).range) : x*y = y*x := Subtype.ext (ab x.val y.val)
      exact (lineOL χ v ab t).mpr (moveOL comm _ _ d t ((lineOL χ v ab d).mp h)
        ((diagonalOL χ v ab d h).mp more))
    left
    refine ⟨d,h,?_⟩
    intro e he
    by_contra n
    exact more ⟨e,Ne.symm n,he⟩
  exact Or.inl (fun d h => hit ⟨d,h⟩)
#print axioms classifyOL
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)


theorem persistOL (x : L) : (¬ localRP T x) ↔
    ∀ S : ∀ y, Sieve y, (∀ y, S y ∈ T y) →
    ∃ f : ℕ → L, f 0 = x ∧ ∀ n, ¬ reachablePC T (f n) ∧
      ∃ g : f (n+1) ⟶ f n, S (f n) g ∧ ∀ z (a : f (n+1) ⟶ z) (b : z ⟶ f n),
        a ≫ b = g → ¬ reachablePC T z := by
  classical
  refine ⟨fun h => chainRG T x h,?_⟩
  intro run ok
  obtain ⟨S,cov,step⟩ := (sieveAX T x).mp ok
  let D : ∀ y, Sieve y := fun y => if h : x = y then h ▸ S else ⊤
  have eq : D x = S := by simp [D]
  have covers (y : L) : D y ∈ T y := by
    by_cases h : x = y
    · subst y
      rwa [eq]
    simp only [D,dif_neg h]
    exact T.top_mem y
  obtain ⟨g,e,h⟩ := run D covers
  have first := (h 0).2
  rw [e,eq] at first
  obtain ⟨p,hp,stay⟩ := first
  obtain ⟨z,a,b,r,t⟩ := step _ p hp
  exact stay z a b r t
#print axioms persistOL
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




theorem cutOL (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    let r : ℤ := (χ.val V.2.1-χ.val V.2.2).val
    let s : ℤ := (χ.val V.2.1-χ.val V.1).val
    let P := wordLW V r (s-r) (-s)
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    ∀ n : ℤ, (n : ZMod 11) ≠ 0 → ∀ y : (viewBG V).range,
      P^n = y^(11 : ℕ) → targetPR χ V := by
  intro V r s P ne n nz y e
  have comm (l m : (viewBG V).range) : l*m = m*l :=
    Subtype.ext (commH hc f x l.val m.val)
  obtain ⟨z,h⟩ := peelOL comm P y n nz e
  apply (anyDT χ V (commH hc f x) ne).mpr
  refine ⟨0,(lineOL χ V (commH hc f x) 0).mpr ⟨z,?_⟩⟩
  change P * (wordLW V 1 1 1)^(0 : ZMod 11).val = _
  simpa using h
#print axioms cutOL

theorem directOL (x : Obs) (run :
    let F := Face x.le x.extensionObj x.pointObj x.root
    let R := fun b a =>
      ((∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨ (∃ g : a ⟶ b, Mono (F.toFunctor.map g)))
    ∀ a, ∃ b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b))
      KUOS.Architecture.C60PoleExchange.D5 ∧ Relation.ReflTransGen R b a) :
    value209 hc f x = 1 := by
  let F := Face x.le x.extensionObj x.pointObj x.root
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  change w.app a = 𝟙 _
  obtain ⟨b,seed,path⟩ := run a
  induction path with
  | refl => exact congrArg Iso.hom (singleRC seed _ (pointTD hc f x z b))
  | @tail c d _ edge ih =>
    rcases edge with ⟨g,ep⟩|⟨g,mo⟩
    · apply (cancel_epi (F.toFunctor.map g)).mp
      rw [w.naturality g,ih,Category.id_comp,Category.comp_id]
    · apply (cancel_mono (F.toFunctor.map g)).mp
      rw [← w.naturality g,ih,Category.id_comp,Category.comp_id]
#print axioms directOL

theorem ruleOL (run : ∀ x : Obs,
    let F := Face x.le x.extensionObj x.pointObj x.root
    let R := fun b a =>
      ((∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨ (∃ g : a ⟶ b, Mono (F.toFunctor.map g)))
    ∀ a, ∃ b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b))
      KUOS.Architecture.C60PoleExchange.D5 ∧ Relation.ReflTransGen R b a) :
    rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  exact fun x => directOL hc f x (run x)
#print axioms ruleOL
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeOffsetLine
