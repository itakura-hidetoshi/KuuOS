import KUOS.Architecture.DependentOriginationEtaV216
/-! Prime characters, signed physical differences and local detection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The edge and coverage conditions below are separate hypotheses.
No character is identified with the underlying higher cell. -/
namespace KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaV211
open KUOS.Architecture.DependentOriginationEtaV210Parity
open KUOS.Architecture.C60PoleExchange
open Kuu.F112.Physical
set_option autoImplicit false
set_option maxHeartbeats 16000000
set_option maxRecDepth 16384






open KUOS.Architecture.DependentOriginationEtaV210


open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV207
open KUOS.Architecture.DependentOriginationEtaV206
open KUOS.Architecture.DependentOriginationEtaV205
open KUOS.Architecture.DependentOriginationEtaV204
open KUOS.Architecture.DependentOriginationEtaV203
open KUOS.Architecture.DependentOriginationEtaV202
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV200
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV198
open KUOS.Architecture.DependentOriginationEtaV197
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 2300000
noncomputable section
universe u w v t l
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
set_option maxHeartbeats 2300000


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
set_option maxHeartbeats 3600000
open KUOS.Architecture.DependentOriginationEtaV194
open KUOS.Architecture.DependentOriginationEtaV116 (Basis stackTest walk)
open KUOS.Architecture.DependentOriginationEtaV115 (point)
open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV195
open KUOS.Architecture.DependentOriginationEtaV196
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
set_option maxHeartbeats 16000000


section Compare





variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 16000000





local notation "Obs" => Sample209 hc f i j






section Arithmetic
variable {A : Type*} [Group A]

def quietP (G : Type*) [Group G] : Prop :=
  ∀ (p : ℕ), Nat.Prime p → ∀ c : G → ZMod p,
    (∀ x y, c (x*y) = c x + c y) → ∀ x, c x = 0
#print axioms quietP

theorem minimalP (x : A) (hx : x ≠ 1)
    (minimal : ∀ n : ℕ, x^n ≠ 1 → ∃ k : ℕ, (x^n)^k = x) :
    Nat.Prime (orderOf x) := by
  obtain ⟨n,_,ne,h⟩ := extract209 x hx
  rcases h with infinite | ⟨p,hp,kill⟩
  · have nz := infinite 2 (by decide)
    rw [← pow_mul] at nz
    obtain ⟨k,hk⟩ := minimal (n*2) nz
    rw [← pow_mul] at hk
    have nk : 0 < n*2*k := by
      by_contra! bad
      rw [Nat.eq_zero_of_le_zero bad,pow_zero] at hk
      exact hx hk.symm
    have large : 1 < n*2*k := by
      rw [show n*2*k = n*k*2 by ring] at nk ⊢
      omega
    have e : x^(n*2*k-1) = 1 := by
      apply mul_right_cancel (show x^(n*2*k-1) * x = 1 * x from ?_)
      rw [← pow_succ,Nat.sub_add_cancel (by omega),hk,one_mul]
    apply False.elim
    apply infinite (n*2*k-1) (by omega)
    rw [← pow_mul,Nat.mul_comm,pow_mul,e,one_pow]
  obtain ⟨k,hk⟩ := minimal n ne
  have xp : x^p = 1 := by
    calc
      x^p = ((x^n)^k)^p := congrArg (fun y : A => y^p) hk.symm
      _ = 1 := by rw [← pow_mul,Nat.mul_comm,pow_mul,kill,one_pow]
  rcases (Nat.dvd_prime hp).mp (orderOf_dvd_of_pow_eq_one xp) with h|h
  · have e := pow_orderOf_eq_one x
    rw [h,pow_one] at e
    exact (hx e).elim
  rw [h]
  exact hp
#print axioms minimalP

theorem separateP [Group.FG A] (comm : ∀ a b : A, a*b = b*a)
    (q : quietP A) (x : A) : x = 1 := by
  classical
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := comm }
  obtain ⟨I,J,_,_,p,hp,e,⟨d⟩⟩ :=
    CommGroup.equiv_free_prod_prod_multiplicative_zmod A
  apply d.injective
  rw [map_one]
  apply Prod.ext
  · funext j
    exfalso
    let c : A → ZMod 2 := fun a => ((d a).1 j).toAdd
    have h := q 2 Nat.prime_two c (by
      intro a b
      unfold c
      rw [map_mul]
      rw [← Int.cast_add]
      rfl
      ) (d.symm ((fun _ => Multiplicative.ofAdd (1 : ℤ)),1))
    simp [c] at h
  · funext i
    by_cases he : e i = 0
    · have sub : Subsingleton (ZMod (p i ^ e i)) := by
        rw [he,pow_zero]
        infer_instance
      exact congrArg Multiplicative.ofAdd (sub.elim ((d x).2 i).toAdd
        (1 : Multiplicative (ZMod (p i ^ e i))).toAdd)
    exfalso
    letI : Fact (p i).Prime := ⟨hp i⟩
    let k : ZMod (p i ^ e i) →+* ZMod (p i) :=
      ZMod.castHom (dvd_pow_self _ he) _
    let c : A → ZMod (p i) := fun a => k ((d a).2 i).toAdd
    have h := q (p i) (hp i) c (by
      intro a b
      unfold c
      rw [map_mul,← map_add]
      rfl) (d.symm (1, fun j => Multiplicative.ofAdd (1 : ZMod (p j ^ e j))))
    simp [c] at h
#print axioms separateP

theorem minorP {p : ℕ} (a b c d x y : ZMod p)
    (r : a*x+b*y = 0) (s : c*x+d*y = 0) :
    (a*d-b*c)*x = 0 ∧ (a*d-b*c)*y = 0 := by
  constructor
  · calc
      _ = d*(a*x+b*y)-b*(c*x+d*y) := by ring
      _ = 0 := by rw [r,s,mul_zero,mul_zero,sub_zero]
  · calc
      _ = a*(c*x+d*y)-c*(a*x+b*y) := by ring
      _ = 0 := by rw [r,s,mul_zero,mul_zero,sub_zero]
#print axioms minorP

theorem rowsP {I J : Type*} [Fintype I] [Fintype J] [DecidableEq I] {p : ℕ}
    (R : J → I → ℤ) (v : I → ZMod p)
    (rows : ∀ j, ∑ i, (R j i : ZMod p)*v i = 0)
    (span : ∀ i, ∃ b : J → ZMod p, ∀ k,
      ∑ j, b j * (R j k : ZMod p) = if k = i then 1 else 0)
    (i : I) : v i = 0 := by
  obtain ⟨b,h⟩ := span i
  calc
    v i = ∑ k, (∑ j, b j * (R j k : ZMod p))*v k := by simp [h]
    _ = ∑ j, b j * ∑ k, (R j k : ZMod p)*v k := by
      simp only [Finset.sum_mul,Finset.mul_sum,mul_assoc]
      rw [Finset.sum_comm]
    _ = 0 := by simp [rows]
theorem finitePrimesP {p : ℕ} (hp : p.Prime) (v : ZMod p)
    (D : ℕ → Prop) (cop : generated214 D 1)
    (kill : ∀ n, D n → (n : ZMod p) * v = 0) : v = 0 := by
  letI : Fact p.Prime := ⟨hp⟩
  obtain ⟨n,hn,avoid⟩ := (common214 D).mp cop p hp
  exact (mul_eq_zero.mp (kill n hn)).resolve_left
    (fun h => avoid ((ZMod.natCast_eq_zero_iff n p).mp h))
#print axioms rowsP
#print axioms finitePrimesP

theorem seedTestP {G : Type*} [Group G] (S : Set G) {p : ℕ}
    (c : Subgroup.closure S → ZMod p) (add : ∀ a b, c (a*b) = c a + c b)
    (test : ∀ a (h : a ∈ S), c ⟨a,Subgroup.subset_closure h⟩ = 0)
    (z : Subgroup.closure S) : c z = 0 := by
  have unit : c 1 = 0 := by
    have h := add 1 1
    rw [one_mul] at h
    exact add_left_cancel (show c 1 + c 1 = c 1 + 0 by rw [add_zero]; exact h.symm)
  let H : Subgroup (Subgroup.closure S) :=
    { carrier := {a | c a = 0}
      one_mem' := unit
      mul_mem' := by
        intro a b ha hb
        change c a = 0 at ha
        change c b = 0 at hb
        change c (a*b) = 0
        rw [add,ha,hb,add_zero]
      inv_mem' := by
        intro a ha
        change c a = 0 at ha
        have e := add a a⁻¹
        rw [mul_inv_cancel,unit,ha,zero_add] at e
        exact e.symm }
  have sub : Subgroup.closure S ≤ H.map (Subgroup.closure S).subtype := by
    rw [Subgroup.closure_le]
    intro a ha
    exact ⟨⟨a,Subgroup.subset_closure ha⟩,test a ha,rfl⟩
  obtain ⟨w,hw,e⟩ := sub z.property
  have eq : w = z := Subtype.ext e
  subst w
  exact hw
#print axioms seedTestP

theorem relationsP {G I J : Type*} [AddCommGroup G] [Fintype I]
    (R : J → I → ℤ) (g : I → G)
    (rel : ∀ j, ∑ i, R j i • g i = 0)
    {p : ℕ} (c : G →+ ZMod p) (j : J) :
    ∑ i, (R j i : ZMod p) * c (g i) = 0 := by
  have h := congrArg c (rel j)
  simpa only [map_sum,map_zsmul,zsmul_eq_mul,map_zero] using h
#print axioms relationsP

theorem matrixP {G I J : Type*} [AddCommGroup G] [Fintype I] [Fintype J]
    [DecidableEq I] (R : J → I → ℤ) (g : I → G)
    (rel : ∀ j, ∑ i, R j i • g i = 0)
    {p : ℕ} (c : G →+ ZMod p)
    (span : ∀ i, ∃ b : J → ZMod p, ∀ k,
      ∑ j, b j * (R j k : ZMod p) = if k = i then 1 else 0)
    (i : I) : c (g i) = 0 :=
  rowsP R (fun k => c (g k)) (relationsP R g rel c) span i
#print axioms matrixP

end Arithmetic

section Incidence
variable {B : Type*} [AddCommGroup B]

def contrastP (u : Dart → B) (d : Dart) : B := u d - u (pole214 d)
#print axioms contrastP

theorem reverseP (u : Dart → B) (d : Dart) :
    contrastP u (pole214 d) = -contrastP u d := by
  unfold contrastP
  rw [show pole214 (pole214 d) = d from dartTwice d,neg_sub]
#print axioms reverseP

def slopeP (u : Dart → B) (v : Vertex) (s : Slot) : B :=
  contrastP u (incidentDart v (turn214 s)) - contrastP u (incidentDart v s)
#print axioms slopeP

theorem cycleP (u : Dart → B) (v : Vertex) (s : Slot) :
    slopeP u v s + slopeP u v (turn214 s) +
    slopeP u v (turn214 (turn214 s)) +
    slopeP u v (turn214 (turn214 (turn214 s))) +
    slopeP u v (turn214 (turn214 (turn214 (turn214 s)))) = 0 := by
  have e : ∀ a : Slot, turn214 (turn214 (turn214 (turn214 (turn214 a)))) = a := by decide
  unfold slopeP
  rw [e]
  abel
#print axioms cycleP

theorem twoCornersP (u : Dart → B) (v : Vertex) (s : Slot) :
    slopeP u v s =
      -((slopeP u v (turn214 s) + slopeP u v (turn214 (turn214 s))) +
        (slopeP u v (turn214 (turn214 (turn214 s))) +
          slopeP u v (turn214 (turn214 (turn214 (turn214 s)))))) := by
  have k := cycleP u v s
  simp only [add_assoc] at k
  simp only [add_assoc]
  have aux : ∀ a b : B, a+b = 0 → a = -b := by
    intro a b e
    calc
      a = (a+b)-b := by abel
      _ = -b := by rw [e,zero_sub]
  exact aux _ _ k
#print axioms twoCornersP

theorem cornerFailureP (u : Dart → B) (v : Vertex) (s : Slot)
    (ne : slopeP u v s ≠ 0) :
    ∃ a : Slot, (a = turn214 s ∨ a = turn214 (turn214 (turn214 s))) ∧
      Edge.around ⟨v,a⟩ ∈ polygonBoundaryEdges (.pentagon v) ∧
      Edge.around ⟨v,a⟩ ∈ polygonBoundaryEdges (.hexagon (cornerTriangle v a)) ∧
      slopeP u v a + slopeP u v (turn214 a) ≠ 0 := by
  by_cases h : slopeP u v (turn214 s) + slopeP u v (turn214 (turn214 s)) = 0
  · let a := turn214 (turn214 (turn214 s))
    refine ⟨a,.inr rfl,(shared212 v a).1,(shared212 v a).2.1,?_⟩
    intro k
    apply ne
    unfold a at k
    rw [twoCornersP u v s,h,k,add_zero,neg_zero]
  exact ⟨turn214 s,.inl rfl,(shared212 v _).1,(shared212 v _).2.1,h⟩
#print axioms cornerFailureP

def hexP (u : Dart → B) (v : Vertex) : Prop :=
  ∀ s : Slot, ∀ pair ∈ polygonCyclicDarts (.hexagon (cornerTriangle v s)),
    (pair = (incidentDart v s,incidentDart v (turn214 s)) ∨
     pair = (incidentDart v (turn214 s),incidentDart v s)) →
    slopeP u v s + slopeP u v (turn214 s) = 0
#print axioms hexP

theorem eliminateP (u : Dart → B) (v : Vertex) (h : hexP u v) (s : Slot) :
    slopeP u v s = 0 := by
  have r : ∀ a : Slot, slopeP u v a + slopeP u v (turn214 a) = 0 := by
    intro a
    rcases (shared212 v a).2.2 with fwd|rev
    · exact h a _ fwd (.inl rfl)
    exact h a _ rev (.inr rfl)
  have t := cycleP u v s
  rw [add_assoc (slopeP u v s),r (turn214 s),add_zero,
    add_assoc,r (turn214 (turn214 (turn214 s))),add_zero] at t
  exact t
#print axioms eliminateP

theorem constantP (b : B) (v : Vertex) (s : Slot) :
    slopeP (fun _ => b) v s = 0 := by
  simp [slopeP,contrastP]
#print axioms constantP

omit [AddCommGroup B] in
theorem excessP {A : Type*} (U V : Set A) (f : A → B) :
    f '' (U ∩ V) ⊆ f '' U ∩ f '' V := by
  rintro _ ⟨x,h,rfl⟩
  exact ⟨⟨x,h.1,rfl⟩,⟨x,h.2,rfl⟩⟩
#print axioms excessP

omit [AddCommGroup B] in
theorem noExcessP {A : Type*} (U V : Set A) (f : A → B)
    (inj : Function.Injective f) : f '' (U ∩ V) = f '' U ∩ f '' V := by
  apply Set.Subset.antisymm (excessP U V f)
  rintro _ ⟨⟨x,h,rfl⟩,⟨y,k,e⟩⟩
  exact ⟨x,⟨h,inj e ▸ k⟩,rfl⟩
#print axioms noExcessP
end Incidence


def clearP : Prop :=
  ∀ x : Obs, scan hc f x = x → quietP (joint199 hc f x.le x.root)
#print axioms clearP

theorem pentP : pent188 hc f i j ↔ clearP (i := i) (j := j) hc f := by
  constructor
  · intro h x _ p _ c add z
    have e : z = 1 := by
      apply Subtype.ext
      have sub : joint199 hc f x.le x.root ≤ ⊥ :=
        le_of_eq ((allRoots199 hc f).mp h x.lo x.hi x.le x.root)
      exact Subgroup.mem_bot.mp (sub z.property)
    rw [e]
    have k := add 1 1
    rw [one_mul] at k
    exact (add_left_cancel (show c 1 + c 1 = c 1 + 0 by rw [add_zero]; exact k.symm))
  intro q
  by_contra bad
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  have ab : ∀ a b : joint199 hc f x.le x.root, a*b = b*a := by
    intro a b
    exact Subtype.ext (commute180 (path180 hc f x.le x.root) b.val a.val)
  have e : seed216 hc f x = 1 :=
    @separateP (↥(joint199 hc f x.le x.root)) _ (fg216 hc f x) ab (q x fix) (seed216 hc f x)
  apply ne
  change reader215 hc f x (base212 hc f x) (seed216 hc f x) = 1
  exact (congrArg (reader215 hc f x (base212 hc f x)) e).trans (map_one (reader215 hc f x (base212 hc f x)))
#print axioms pentP

theorem witnessP (bad : ¬ pent188 hc f i j) :
    ∃ x : Obs, scan hc f x = x ∧
      ∃ p : ℕ, p.Prime ∧ ∃ c : joint199 hc f x.le x.root → ZMod p,
        (∀ a b, c (a*b) = c a + c b) ∧
        ∃ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
          (m : g ∈ seeds199 hc f x.le x.root), c ⟨g,Subgroup.subset_closure m⟩ ≠ 0 := by
  by_contra no
  apply bad
  apply (pentP hc f).mpr
  intro x fix p hp c add z
  refine seedTestP (seeds199 hc f x.le x.root) c add ?_ z
  intro g m
  by_contra nz
  exact no ⟨x,fix,p,hp,c,add,g,m,nz⟩
#print axioms witnessP

theorem jointIntersectionP (x : Obs) (U V : Set (joint199 hc f x.le x.root)) :
    read208 hc f x.le x.root '' (U ∩ V) =
      (read208 hc f x.le x.root '' U) ∩ (read208 hc f x.le x.root '' V) :=
  noExcessP U V _ (inj208 hc f x.le x.root)
#print axioms jointIntersectionP

theorem obstructionP (x : Obs) (n : ℕ) (ne : value209 hc f x ^ n ≠ 1) :
    ¬ detects214 hc f x (local216 hc f x n) ∧
      ∃ z : joint199 hc f x.le x.root,
        (∀ a ∈ local216 hc f x n, z ∈ kernel212 hc f x a) ∧
        z ∉ kernel212 hc f x (base212 hc f x) ∧
        ¬ Recheck (reader215 hc f x (base212 hc f x) z) :=
  ⟨fun h => ne (localSound216 hc f x n h),blind216 hc f x n ne⟩
#print axioms obstructionP

/- The existential chart is a reduction only. A constant chart is available
once the conclusion holds, so it cannot itself supply independent coverage. -/
def chartsP : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, Nat.Prime p →
    ∀ c : joint199 hc f x.le x.root → ZMod p, (∀ a b, c (a*b) = c a + c b) →
    ∀ z, ∃ (u : Dart → ZMod p) (v : Vertex) (s : Slot),
      hexP u v ∧ c z = slopeP u v s
#print axioms chartsP

theorem chartsClearP (h : chartsP (i := i) (j := j) hc f) :
    clearP (i := i) (j := j) hc f := by
  intro x fix p hp c add z
  obtain ⟨u,v,s,hv,e⟩ := h x fix p hp c add z
  exact e.trans (eliminateP u v hv s)
#print axioms chartsClearP

theorem reflexiveP (x : Obs) (n : ℕ) :
    tests216 hc f x n ↔ value209 hc f x ^ n = 1 := by
  refine ⟨sound216 hc f x,fun h => Or.inr ?_⟩
  refine ⟨{base212 hc f x},Set.singleton_nonempty _,fun z hz => hz _ rfl,?_⟩
  intro a ha
  have eq := Set.mem_singleton_iff.mp ha
  subst a
  exact orderOf_dvd_of_pow_eq_one h
#print axioms reflexiveP

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allP (d : clearP (i := i) (j := j) hc f)
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact all213 hc f h r ((pent213 hc f).mp ((pentP hc f).mpr d)) F
#print axioms allP

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV216Prime
