import KUOS.Architecture.DependentOriginationEtaPrimePivotWord
import Mathlib.Tactic.Ring

/-! Integral rotation exponents and the diagonal correction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeDiagonal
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
theorem zeroPD : ∀ a b : ZMod 11, a*b = 0 → a = 0 ∨ b = 0 := by
  decide +kernel
#print axioms zeroPD

theorem kernelPD (a b c i j k : ZMod 11) (ne : ¬ (a-b = 0 ∧ b-c = 0))
    (e : i*a+j*b+k*c = 0) (f : i*b+j*c+k*a = 0) (g : i*c+j*a+k*b = 0) :
    i = k ∧ j = k ∧ k*(a+b+c) = 0 := by
  let x := a-b
  let y := b-c
  let N := y*y - x * (-(x+y))
  have nz : N ≠ 0 := (normPW5 x y ne).1
  have h : (i-k)*N = 0 := calc
    _ = (x+y)*((i*a+j*b+k*c)-(i*b+j*c+k*a)) +
        y*((i*b+j*c+k*a)-(i*c+j*a+k*b)) := by unfold N x y; ring
    _ = 0 := by rw [e,f,g]; ring
  have l : (j-k)*N = 0 := calc
    _ = y*((i*a+j*b+k*c)-(i*b+j*c+k*a)) -
        x*((i*b+j*c+k*a)-(i*c+j*a+k*b)) := by unfold N x y; ring
    _ = 0 := by rw [e,f,g]; ring
  have r := sub_eq_zero.mp ((zeroPD _ _ h).resolve_right nz)
  have s := sub_eq_zero.mp ((zeroPD _ _ l).resolve_right nz)
  rw [r,s] at e
  exact ⟨r,s,by rw [mul_add,mul_add,e]⟩
#print axioms kernelPD

theorem intPD {H : Type u} [Group H] (α : charsR H 11) (t : H) (n : ℤ) :
    α.val (t^n) = (n : ZMod 11) * α.val t := by
  cases n with
  | ofNat n =>
    change α.val (t^(n : ℤ)) = ((n : ℤ) : ZMod 11) * α.val t
    rw [zpow_natCast,Int.cast_natCast,powerSV]
  | negSucc n =>
    change α.val (t^(-((n+1 : ℕ) : ℤ))) = ((-((n+1 : ℕ) : ℤ) : ℤ) : ZMod 11) * α.val t
    rw [zpow_neg,zpow_natCast,← one_div,diffSV,zeroSV,powerSV,Int.cast_neg,
      Int.cast_natCast,neg_mul,zero_sub]
#print axioms intPD

variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

theorem normalPD (ab : ∀ a b : G, a*b=b*a) (s : hullRC v) :
    let A := startRC v
    let B := shiftRC v A
    let C := shiftRC v B
    ∃ i j k : ℤ, s = A^i * B^j * C^k := by
  intro A B C
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  have h (x : G × G × G) (hx : x ∈ hullRC v) :
      ∃ i j k : ℤ, (⟨x,hx⟩ : hullRC v) = A^i * B^j * C^k := by
    unfold hullRC at hx
    induction hx using Subgroup.closure_induction with
    | mem x hx =>
      simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hx
      rcases hx with rfl|rfl|rfl
      · exact ⟨1,0,0,by change A = _; rw [zpow_one,zpow_zero,zpow_zero,mul_one,mul_one]⟩
      · exact ⟨0,1,0,by change B = _; rw [zpow_one,zpow_zero,zpow_zero,one_mul,mul_one]⟩
      · exact ⟨0,0,1,by change C = _; rw [zpow_one,zpow_zero,zpow_zero,one_mul,one_mul]⟩
    | one => exact ⟨0,0,0,by change (1 : hullRC v) = _; rw [zpow_zero,zpow_zero,zpow_zero,one_mul,one_mul]⟩
    | mul x y hx hy ih jh =>
      obtain ⟨i,j,k,e⟩ := ih
      obtain ⟨l,m,n,f⟩ := jh
      refine ⟨i+l,j+m,k+n,?_⟩
      change (⟨x,hx⟩ : hullRC v) * ⟨y,hy⟩ = _
      rw [e,f,zpow_add,zpow_add,zpow_add,mul_mul_mul_comm (A^i * B^j) (C^k),
        mul_mul_mul_comm (A^i) (B^j)]
    | inv x hx ih =>
      obtain ⟨i,j,k,e⟩ := ih
      refine ⟨-i,-j,-k,?_⟩
      change (⟨x,hx⟩ : hullRC v)⁻¹ = _
      rw [e,zpow_neg,zpow_neg,zpow_neg,mul_inv,mul_inv]
  exact h s.val s.property
#print axioms normalPD

def diagPD : hullRC v :=
  startRC v * shiftRC v (startRC v) * shiftRC v (shiftRC v (startRC v))
#print axioms diagPD

theorem extractPD {H : Type u} [CommGroup H] (A B C : H) (i j k d : ℤ)
    (u : (i : ZMod 11) = d) (w : (j : ZMod 11) = d) (z : (k : ZMod 11) = d) :
    ∃ t : H, A^i * B^j * C^k = t^11 * (A*B*C)^d := by
  have step (X : H) (m : ℤ) (h : (m : ZMod 11) = d) :
      ∃ p : H, X^m = p^11 * X^d := by
    have eq : ((m-d : ℤ) : ZMod 11) = 0 := by rw [Int.cast_sub,h,sub_self]
    obtain ⟨l,hl⟩ := (ZMod.intCast_zmod_eq_zero_iff_dvd (m-d) 11).mp eq
    refine ⟨X^l,?_⟩
    have r : m = l * ((11 : ℕ) : ℤ) + d := by
      rw [mul_comm,← hl,sub_add_cancel]
    rw [r,zpow_add,zpow_mul,zpow_natCast]
  obtain ⟨a,ha⟩ := step A i u
  obtain ⟨b,hb⟩ := step B j w
  obtain ⟨c,hc⟩ := step C k z
  refine ⟨a*b*c,?_⟩
  rw [ha,hb,hc,mul_pow,mul_pow,mul_zpow,mul_zpow,
    mul_mul_mul_comm (a^11) (A^d),mul_mul_mul_comm (a^11*b^11) (A^d*B^d)]
#print axioms extractPD

theorem classifyPD (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    silentPW5 χ v ↔ ∃ (t : hullRC v) (d : ℤ),
      (d = 0 ∨ χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) ∧
      viewBG v (pivotPW5 χ v) = viewBG v t ^ 11 * viewBG v (diagPD v) ^ d := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  let R := shiftRC v
  let A := startRC v
  let B := R A
  let C := R B
  let α := firstRC χ v
  let a := χ.val v.1
  let b := χ.val v.2.1
  let c := χ.val v.2.2
  constructor
  · rintro ⟨s,es,hs,ts⟩
    obtain ⟨N,_,hN⟩ := readingsPW5 χ v plane
    have h₀ : α.val s = 0 := by
      change χ.val (viewBG v s) = 0
      rw [es]
      exact congrArg Prod.fst hN
    have h₁ : α.val (R s) = 0 := hs
    have h₂ : α.val (R (R s)) = 0 := by
      change α.val (R s) + α.val (R (R s)) = 0 at ts
      rwa [h₁,zero_add] at ts
    have ne : ¬ (a-b = 0 ∧ b-c = 0) := by
      rintro ⟨u,w⟩
      have p := sub_eq_zero.mp u
      have q := sub_eq_zero.mp w
      obtain ⟨t,e⟩ := plane 0 1
      have r := rotatePR χ χ v p q (p.trans q).symm t
      have m : χ.val (viewBG v t) = 0 := congrArg Prod.fst e
      have n : χ.val t.val.2.1 = 1 := congrArg (fun a => a.2.1) e
      rw [m,n] at r
      exact (by decide : (0 : ZMod 11) ≠ 1) r
    obtain ⟨i,j,k,h⟩ := normalPD v ab s
    change s = A^i * B^j * C^k at h
    have read (β : charsR (hullRC v) 11) (e : β.val s = 0) :
        (i : ZMod 11)*β.val A + j*β.val B + k*β.val C = 0 := by
      rw [h,β.property,β.property,intPD,intPD,intPD] at e
      exact e
    obtain ⟨u,w,z⟩ := kernelPD a b c i j k ne (read α h₀)
      (read (secondPS χ v) h₁)
      (read (⟨fun t => χ.val t.val.2.2, fun _ _ => χ.property _ _⟩) h₂)
    obtain ⟨d,hd,dk⟩ : ∃ d : ℤ, (d = 0 ∨ a+b+c = 0) ∧ (k : ZMod 11) = d := by
      rcases zeroPD _ _ z with l|l
      · exact ⟨0,Or.inl rfl,by rw [Int.cast_zero,l]⟩
      exact ⟨k,Or.inr l,rfl⟩
    obtain ⟨t,ht⟩ := extractPD A B C i j k d (u.trans dk) (w.trans dk) dk
    refine ⟨t,d,hd,?_⟩
    change viewBG v (pivotPW5 χ v) = viewBG v t ^ 11 * viewBG v (A*B*C) ^ d
    rw [← es,h,ht,map_mul,map_pow,map_zpow]
  rintro ⟨t,d,hd,e⟩
  refine ⟨t^11 * diagPD v ^ d,by rw [map_mul,map_pow,map_zpow,e],?_,?_⟩
  · rw [(secondPS χ v).property,powerSV,intPD,show ((11 : ℕ) : ZMod 11) = 0 by decide,
      zero_mul,zero_add]
    rcases hd with rfl|h
    · rw [Int.cast_zero,zero_mul]
    rw [diagPD,(secondPS χ v).property,(secondPS χ v).property]
    change (d : ZMod 11)*(b+c+a) = 0
    change a+b+c = 0 at h
    rw [add_comm _ a,← add_assoc,h,mul_zero]
  rw [(tailPS χ v).property,powerSV,intPD,show ((11 : ℕ) : ZMod 11) = 0 by decide,
    zero_mul,zero_add]
  rcases hd with rfl|h
  · rw [Int.cast_zero,zero_mul]
  rw [diagPD,(tailPS χ v).property,(tailPS χ v).property]
  change (d : ZMod 11)*((b+c)+(c+a)+(a+b)) = 0
  change a+b+c = 0 at h
  rw [show (b+c)+(c+a)+(a+b) = (a+b+c)+(a+b+c) by ring,h,add_zero,mul_zero]
#print axioms classifyPD

theorem separatePD (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    ¬ silentPW5 χ v ↔ ∃ ψ : charsR (viewBG v).range 11,
      ψ.val (projectedBG v (pivotPW5 χ v)) ≠ 0 ∧
      (χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0 →
        ψ.val (projectedBG v (diagPD v)) = 0) := by
  constructor
  · intro no
    obtain ⟨k,ψ,h⟩ := (transportPW5 χ v plane).mp no
    obtain ⟨b,ne,r⟩ := readingsPW5 χ v plane
    refine ⟨ψ,?_,?_⟩
    · have m : χ.val (pivotPW5 χ v).val.2.1 = b := congrArg (fun p => p.2.1) r
      have n : χ.val (pivotPW5 χ v).val.2.2 = -b := congrArg (fun p => p.2.2) r
      rw [h,m,n,add_neg_cancel,mul_zero,sub_zero]
      exact ne
    intro flat
    have m : χ.val (diagPD v).val.2.1 = 0 := by
      change χ.val (v.2.1 * v.2.2 * v.1) = 0
      rw [χ.property,χ.property,add_comm _ (χ.val v.1),← add_assoc,flat]
    have n : χ.val (diagPD v).val.2.2 = 0 := by
      change χ.val (v.2.2 * v.1 * v.2.1) = 0
      rw [χ.property,χ.property,add_assoc,add_comm (χ.val v.2.2),flat]
    rw [h,m,n,add_zero,mul_zero,sub_zero]
  rintro ⟨ψ,ne,kill⟩ s
  obtain ⟨t,d,hd,e⟩ := (classifyPD χ v ab plane).mp s
  have eq : projectedBG v (pivotPW5 χ v) =
      projectedBG v t ^ 11 * projectedBG v (diagPD v) ^ d := Subtype.ext e
  apply ne
  rw [eq,ψ.property,powerSV,intPD,show ((11 : ℕ) : ZMod 11) = 0 by decide,
    zero_mul,zero_add]
  rcases hd with rfl|h
  · rw [Int.cast_zero,zero_mul]
  rw [kill h,mul_zero]
#print axioms separatePD

theorem nonflatPD (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (ne : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 ≠ 0) :
    targetPR χ v ↔ ∃ t, viewBG v (pivotPW5 χ v) = viewBG v t ^ 11 := by
  constructor
  · intro h
    obtain ⟨t,d,hd,e⟩ := (classifyPD χ v ab plane).mp ((exactPW5 χ v plane).mp h)
    rw [hd.resolve_right ne,zpow_zero,mul_one] at e
    exact ⟨t,e⟩
  rintro ⟨t,e⟩
  exact rootPW5 χ v plane t e
#print axioms nonflatPD
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem trapPD (x : L) : ¬ exitPW5 T x ↔ ∃ U : Set L, x ∈ U ∧
    (∀ z ∈ U, ¬ reachablePC T z) ∧ persistsFT T U := by
  constructor
  · intro h
    refine ⟨{z | ¬ coverLG T z},fun e => h ((boundaryPW5 T x).mp e),
      fun z hz r => hz (leafPC T z r),residualPC T⟩
  rintro ⟨U,hx,bad,stay⟩ e
  obtain ⟨y,hy,S,cov,step⟩ := e U hx bad
  obtain ⟨w,g,hg,k⟩ := (stay y hy).2 S cov
  obtain ⟨z,a,b,r,out⟩ := step w g hg
  exact out (k z a b r)
#print axioms trapPD

theorem escapePD (x : L) (h : ∀ U : Set L, x ∈ U → persistsFT T U →
    ∃ z ∈ U, reachablePC T z) : exitPW5 T x := by
  classical
  by_contra bad
  obtain ⟨U,hx,no,stay⟩ := (trapPD T x).mp bad
  obtain ⟨z,hz,r⟩ := h U hx stay
  exact no z hz r
#print axioms escapePD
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






theorem rulePD (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    ∀ U : Set (K (s+4)),
      ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop ∈ U →
      persistsFT (J (s+4)) U → ∃ z ∈ U, reachablePC (J (s+4)) z) :
    rulePB hc f i j := by
  apply rulePW5 hc f
  intro s lo hi x
  exact escapePD _ _ (sites s lo hi x)
#print axioms rulePD

theorem actualPD (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    (∀ r s : ZMod 11, ∃ t, readingsRC χ V t = (r,s,-(r+s))) →
    (targetPR χ V ↔ ∃ (t : hullRC V) (e : ℤ),
      (e = 0 ∨ χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 = 0) ∧
      viewBG V (pivotPW5 χ V) = viewBG V t ^ 11 * viewBG V (diagPD V) ^ e) := by
  intro V plane
  exact (exactPW5 χ V plane).trans (classifyPD χ V (commH hc f x) plane)
#print axioms actualPD

open KUOS.Architecture.C60PolarDoubleCover
theorem signsPD (x : Obs) :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∀ a b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b)) KUOS.Architecture.C60PoleExchange.D5 →
      ∀ g : b ⟶ a, ∀ q : CategoryTheory.Aut (F.toFunctor.obj a) →* Cover,
      (∀ z : CategoryTheory.Aut (F.toFunctor.obj a), centralCT z →
        F.toFunctor.map g ≫ z.hom = F.toFunctor.map g → (q z).neg = false) →
      (q (evalCU F a (value209 hc f x))).neg = false := by
  intro F a b sep g q test
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  have hb : w.app b = 𝟙 _ :=
    congrArg Iso.hom (singleRC sep _ (pointTD hc f x z b))
  apply test _ (pointTD hc f x z a)
  exact (w.naturality g).trans ((congrArg (fun t => t ≫ F.toFunctor.map g) hb).trans
    (Category.id_comp _))
#print axioms signsPD
theorem distributedPD (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
    let V := differencesRC hc f x a b c d u v w
    let t012 : ℕ := 1
    let t123 := (t023 + t012 + 11 - t013) % 11
    let t124 := (t024 + t012 + 11 - t014) % 11
    let t134 := (t034 + t013 + 11 - t014) % 11
    let t234 := (t034 + t023 + 11 - t024) % 11
    let t125 := (t025 + t012 + 11 - t015) % 11
    let t135 := (t035 + t013 + 11 - t015) % 11
    let t235 := (t035 + t023 + 11 - t025) % 11
    let t145 := (t045 + t014 + 11 - t015) % 11
    let t245 := (t045 + t024 + 11 - t025) % 11
    let t345 := (t045 + t034 + 11 - t035) % 11
    let m012 := (1 : ℕ) <<< t012
    let m013 := (1 : ℕ) <<< t013
    let m023 := (1 : ℕ) <<< t023
    let m123 := (1 : ℕ) <<< t123
    let m014 := (1 : ℕ) <<< t014
    let m024 := (1 : ℕ) <<< t024
    let m124 := (1 : ℕ) <<< t124
    let m034 := (1 : ℕ) <<< t034
    let m134 := (1 : ℕ) <<< t134
    let m234 := (1 : ℕ) <<< t234
    let m015 := (1 : ℕ) <<< t015
    let m025 := (1 : ℕ) <<< t025
    let m125 := (1 : ℕ) <<< t125
    let m035 := (1 : ℕ) <<< t035
    let m135 := (1 : ℕ) <<< t135
    let m235 := (1 : ℕ) <<< t235
    let m045 := (1 : ℕ) <<< t045
    let m145 := (1 : ℕ) <<< t145
    let m245 := (1 : ℕ) <<< t245
    let m345 := (1 : ℕ) <<< t345
    digitCU t013 ∧
    digitCU t023 ∧
    digitCU t014 ∧
    digitCU t024 ∧
    digitCU t034 ∧
    digitCU t015 ∧
    digitCU t025 ∧
    digitCU t035 ∧
    digitCU t045 ∧
    ¬ (((570 >>> t123) &&& 1) = 0) ∧
    ¬ (((570 >>> t124) &&& 1) = 0) ∧
    ¬ (((570 >>> t134) &&& 1) = 0) ∧
    ¬ (((570 >>> t234) &&& 1) = 0) ∧
    ¬ (((570 >>> t125) &&& 1) = 0) ∧
    ¬ (((570 >>> t135) &&& 1) = 0) ∧
    ¬ (((570 >>> t235) &&& 1) = 0) ∧
    ¬ (((570 >>> t145) &&& 1) = 0) ∧
    ¬ (((570 >>> t245) &&& 1) = 0) ∧
    ¬ (((570 >>> t345) &&& 1) = 0) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235 ||| m045 ||| m145 ||| m245 ||| m345) ≠ 570) ∧
    ¬ ((m123 ||| m124 ||| m134 ||| m234 ||| m125 ||| m135 ||| m235 ||| m145 ||| m245 ||| m345) = 570) ∧
    ¬ ((m023 ||| m024 ||| m034 ||| m234 ||| m025 ||| m035 ||| m235 ||| m045 ||| m245 ||| m345) = 570) ∧
    ¬ ((m013 ||| m014 ||| m034 ||| m134 ||| m015 ||| m035 ||| m135 ||| m045 ||| m145 ||| m345) = 570) ∧
    ¬ ((m012 ||| m014 ||| m024 ||| m124 ||| m015 ||| m025 ||| m125 ||| m045 ||| m145 ||| m245) = 570) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235) = 570) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234) = 570) →
    χ.val V.1 = (t012 : ZMod 11) - t123 →
    χ.val V.2.1 = (t234 : ZMod 11) - t345 →
    χ.val V.2.2 = (t045 : ZMod 11) - t015 →
    (targetPR χ V ↔ ∃ (t : hullRC V) (e : ℤ),
      (e = 0 ∨ χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 = 0) ∧
      viewBG V (pivotPW5 χ V) = viewBG V t ^ 11 * viewBG V (diagPD V) ^ e) ∧
    (¬ silentPW5 χ V ↔ ∃ ψ : charsR (viewBG V).range 11,
      ψ.val (projectedBG V (pivotPW5 χ V)) ≠ 0 ∧
      (χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 = 0 →
        ψ.val (projectedBG V (diagPD V)) = 0)) := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd
  obtain ⟨plane,_⟩ := distributedPC hc f x a b c d u v w χ
    t013 t023 t014 t024 t034 t015 t025 t035 t045 guards ha hb hd
  exact ⟨actualPD hc f x a b c d u v w χ plane,separatePD χ V (commH hc f x) plane⟩
#print axioms distributedPD

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeDiagonal
