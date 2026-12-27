import KUOS.Architecture.DependentOriginationEtaV186

/-! Face generation, joint detection and resource allocation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV187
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
section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket
variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)

theorem detect187 (p : CategoryTheory.Aut (path159 hc f r h))
    (test : ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      observeGroup186 hc f h a u r p = 1) : p = 1 := by
  apply (detect163 hc f h (x := r) (y := r) p (Iso.refl _)).mp
  intro A b
  by_cases e : b ∈ core176 (((observe (path159 hc f r h)).app A).hom)
  · exact congrArg Iso.hom (test A b e)
  let z := p
  let a := ((observe (path159 hc f r h)).app A).hom
  let w : a ≅ a :=
    { hom := ((restrictIso z).hom.as.app A).hom
      inv := ((restrictIso z).inv.as.app A).hom
      hom_inv_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).hom_inv_id
      inv_hom_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).inv_hom_id }
  exact outside177 a w b e
#print axioms detect187

theorem joint187 (p q : CategoryTheory.Aut (path159 hc f r h))
    (test : ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      observeGroup186 hc f h a u r p = observeGroup186 hc f h a u r q) : p = q := by
  apply mul_inv_eq_one.mp
  apply detect187 hc f h r
  intro a u hu
  rw [map_mul,map_inv,test a u hu,mul_inv_cancel]
#print axioms joint187

theorem trivial187 : holonomy186 hc f h r = ⊥ ↔ balance181 hc f h r := by
  rw [kernel186]
  constructor
  · intro e a u _
    rw [e]
    exact bot_le
  intro test
  apply le_bot_iff.mp
  apply (span186 hc f h r _).mpr
  intro x y s
  exact detect187 hc f h r _ (fun a u hu => test a u hu (generator186 hc f h r s))
#print axioms trivial187

def edge187 {x y : Br i j} (s : Spin161 x y) : CategoryTheory.Aut (path159 hc f r h) :=
  defect165 hc f h r s
#print axioms edge187

theorem siblingLaw187 (h : i ≤ k) (r : Br i k) {x x' : Br i j} {y y' : Br j k}
    (a : Spin161 x x') (b : Spin161 y y') :
    (edge187 hc f h r (.right x' b) : CategoryTheory.Aut (path159 hc f r h)) * edge187 hc f h r (.left a y) =
    (edge187 hc f h r (.left a y') : CategoryTheory.Aut (path159 hc f r h)) * edge187 hc f h r (.right x b) := by
  exact square186 hc f h r a b
#print axioms siblingLaw187

end Sites

section Faces
local notation "Br" => DependentOriginationEtaV158.Bracket
variable {i j : ℕ} {G : Type*} [Group G] (H : Subgroup G)
  (d : ∀ {x y : Br i j}, Spin161 x y → G)

def rel187 (a b : G) := ∀ g : G, a * g ∈ H ↔ b * g ∈ H
#print axioms rel187

theorem potential187
    (comm : ∀ a b : G, a * b = b * a)
    (sq : ∀ {x y z v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (u : Spin161 y v) (w : Spin161 z v), i+5 ≤ j →
      rel187 H (d u * d a) (d w * d b))
    (pt : ∀ {x y z u v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v),
      rel187 H (d s * d a) (d w * d t * d b)) :
    ∃ c : Br i j → G, ∀ {x y : Br i j} (a : Spin161 x y), rel187 H (c y * d a) (c x) := by
  classical
  have aux (n : ℕ) : ∃ c : Br i j → G, ∀ {x y : Br i j} (a : Spin161 x y),
      weight162 x < n → rel187 H (c y * d a) (c x) := by
    induction n with
    | zero => exact ⟨fun _ => 1,fun _ e => (Nat.not_lt_zero _ e).elim⟩
    | succ n ih =>
      obtain ⟨c,hc⟩ := ih
      have pair {x y z : Br i j} (a : Spin161 x y) (b : Spin161 x z)
          (lo : weight162 x < n+1) : rel187 H (c y * d a) (c z * d b) := by
        have peak := classify166 a b
        induction peak with
        | same s => exact fun _ => Iff.rfl
        | @square y z v a b len u w =>
          intro g
          have l := hc u (by have := decreases162 a; omega) (d a * g)
          have r := hc w (by have := decreases162 b; omega) (d b * g)
          have e := sq a b u w len (c v * g)
          rw [← mul_assoc,comm _ (c v),← mul_assoc (d w * d b),comm (d w * d b) (c v)] at e
          simp only [mul_assoc] at l r e ⊢
          exact l.symm.trans (e.trans r)
        | @long y z u v a b s t w =>
          intro g
          have l := hc s (by have := decreases162 a; omega) (d a * g)
          have r := hc t (by have := decreases162 b; omega) (d b * g)
          have m := hc w (by have := decreases162 b; have := decreases162 t; omega) (d t * (d b * g))
          have e := pt a b s t w (c v * g)
          rw [← mul_assoc,comm _ (c v),← mul_assoc (d w * d t * d b),comm (d w * d t * d b) (c v)] at e
          simp only [mul_assoc] at l r e m ⊢
          exact l.symm.trans (e.trans (m.trans r))
        | flip _ ih => exact fun g => (ih g).symm
      have one (x : Br i j) : ∃ b : G, (weight162 x < n → b = c x) ∧
          ∀ {y : Br i j} (a : Spin161 x y), weight162 x < n+1 → rel187 H (c y * d a) b := by
        by_cases h : weight162 x < n
        · exact ⟨c x,fun _ => rfl,fun a _ => hc a h⟩
        by_cases u : ∃ y : Br i j, Nonempty (Spin161 x y)
        · obtain ⟨y,⟨a⟩⟩ := u
          exact ⟨c y * d a,fun e => (h e).elim,fun b lo => pair b a lo⟩
        · exact ⟨c x,fun _ => rfl,fun a _ => (u ⟨_,⟨a⟩⟩).elim⟩
      choose b hb using one
      refine ⟨b,?_⟩
      intro x y a lo
      rw [(hb y).1 (by have := decreases162 a; omega)]
      exact (hb x).2 a lo
  obtain ⟨c,hc⟩ := aux ((j-i)*j+1)
  exact ⟨c,fun {x _} a => hc a (by have := bounded162 x; omega)⟩
#print axioms potential187
end Faces

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket
variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)
local notation "D" => CategoryTheory.Aut (path159 hc f r h)
local notation "δ" => edge187 hc f h r

theorem boundary187 (H : Subgroup D)
    (sq : ∀ {x y z v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (u : Spin161 y v) (w : Spin161 z v), i+5 ≤ j →
      (δ u * δ a : D) * (δ w * δ b : D)⁻¹ ∈ H)
    (pt : ∀ {x y z u v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v),
      (δ s * δ a : D) * (δ w * δ t * δ b : D)⁻¹ ∈ H) :
    holonomy186 hc f h r ≤ H := by
  have comm : ∀ p q : D, p * q = q * p := fun p q => commute180 (path180 hc f h r) q p
  have rel (p q : D) (m : p * q⁻¹ ∈ H) : rel187 H p q := by
    intro g
    constructor
    · intro e
      have t := H.mul_mem (H.inv_mem m) e
      simpa only [mul_inv_rev,inv_inv,mul_assoc,inv_mul_cancel_left] using t
    · intro e
      simpa only [mul_assoc,inv_mul_cancel_left] using H.mul_mem m e
  obtain ⟨c,hc'⟩ := potential187 (i := i) (j := j) H (fun s => δ s) comm
    (fun a b u w l => rel _ _ (sq a b u w l)) (fun a b s t w => rel _ _ (pt a b s t w))
  let d := fun x => route165 hc f h x r
  let aut : D → D := id
  intro p hp
  have all {x y : Br i j} {q : path159 hc f x h ≅ path159 hc f y h}
      (hq : Route160 (move161 hc f h) x y q) :
      ∀ g : D, c y * ((aut (rooted181 (d x) (d y) q)) * g) ∈ H ↔ c x * g ∈ H := by
    refine close183 (move161 hc f h) (fun x y q => ∀ g : D,
      c y * ((aut (rooted181 (d x) (d y) q)) * g) ∈ H ↔ c x * g ∈ H)
      ?_ ?_ ?_ ?_ hq
    · rintro x y q ⟨s,rfl⟩ g
      rw [← mul_assoc]
      exact hc' s g
    · intro x g
      have e : rooted181 (d x) (d x) (Iso.refl _) = Iso.refl _ := by
        apply Iso.ext
        simp [rooted181]
      rw [e]
      change c x * ((1 : D) * g) ∈ H ↔ _
      rw [one_mul]
    · intro x y q ih g
      let t : D := rooted181 (d x) (d y) q
      have e : rooted181 (d y) (d x) q.symm = (rooted181 (d x) (d y) q).symm := by
        apply Iso.ext
        simp [rooted181]
      rw [e]
      have m : c y * (t * (t⁻¹ * g)) ∈ H ↔ c x * (t⁻¹ * g) ∈ H := ih _
      rw [mul_inv_cancel_left] at m
      exact m.symm
    · intro x y z q t ih jh g
      rw [← telescope181 (d x) (d y) (d z) q t]
      change c z * (((aut (rooted181 (d y) (d z) t)) * (aut (rooted181 (d x) (d y) q))) * g) ∈ H ↔ _
      rw [mul_assoc (aut (rooted181 (d y) (d z) t))]
      exact (jh _).trans (ih g)
  have e : rooted181 (d r) (d r) p = p := by
    unfold rooted181
    rw [commute180 (path180 hc f h r) p (d r)]
    apply Iso.ext
    simp
  have mem := all (x := r) (y := r) (q := p) hp (c r)⁻¹
  rw [e,show aut p = p from rfl,← mul_assoc,comm (c r) p,mul_assoc,mul_inv_cancel,mul_one] at mem
  exact mem.mpr H.one_mem
#print axioms boundary187

theorem generation187 (H : Subgroup D) :
    holonomy186 hc f h r ≤ H ↔
    (∀ {x y z v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (u : Spin161 y v) (w : Spin161 z v), i+5 ≤ j →
      (δ u * δ a : D) * (δ w * δ b : D)⁻¹ ∈ H) ∧
    (∀ {x y z u v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v),
      (δ s * δ a : D) * (δ w * δ t * δ b : D)⁻¹ ∈ H) := by
  constructor
  · intro sub
    have gen := (span186 hc f h r H).mp sub
    constructor
    · intro x y z v a b u w _
      exact H.mul_mem (H.mul_mem (gen _ _ u) (gen _ _ a))
        (H.inv_mem (H.mul_mem (gen _ _ w) (gen _ _ b)))
    · intro x y z u v a b s t w
      exact H.mul_mem (H.mul_mem (gen _ _ s) (gen _ _ a))
        (H.inv_mem (H.mul_mem (H.mul_mem (gen _ _ w) (gen _ _ t)) (gen _ _ b)))
  · rintro ⟨sq,pt⟩
    exact boundary187 hc f h r H sq pt
#print axioms generation187

theorem visible187 (bad : holonomy186 hc f h r ≠ ⊥) :
    ∃ (A : Extensions (J j) E) (idx : Index (K i)),
      idx ∈ core176 (((observe (path159 hc f r h)).app A).hom) ∧
      ¬ (
    (∀ {x y z v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (u : Spin161 y v) (w : Spin161 z v), i+5 ≤ j →
      (δ u * δ a : D) * (δ w * δ b : D)⁻¹ ∈ (observeGroup186 hc f h A idx r).ker) ∧
    (∀ {x y z u v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
      (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v),
      (δ s * δ a : D) * (δ w * δ t * δ b : D)⁻¹ ∈ (observeGroup186 hc f h A idx r).ker)) := by
  by_contra no
  apply bad
  rw [trivial187,kernel186]
  intro a u hu
  apply (generation187 hc f h r _).mpr
  by_contra fail
  exact no ⟨a,u,hu,fail⟩
#print axioms visible187

theorem universal187 (ok : holonomy186 hc f h r = ⊥)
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
  have bal := (trivial187 hc f h r).mp ok
  exact universal183 hc f h r ((intrinsic183 hc f h r).mp bal) F
#print axioms universal187


theorem four187 (small : j ≤ i+4) : holonomy186 hc f h r = ⊥ ↔ pentagon166 hc f h := by
  rw [trivial187,individual181,← elementary165 hc f h r,oneRoot164 hc f h r]
  exact four166 hc f h r small
#print axioms four187

theorem obstacle187 :
    holonomy186 hc f h r = ⊥ ∨
    (∃ (v w z : Br i j) (p : Spin161 v w) (q : Spin161 v z),
      ¬ Separate186 p q ∧ ¬ lower186 hc f h p q) ∧
    i + 4 ≤ j ∧ ∃ (x y : Br i j) (s : Spin161 x y) (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) ∧
      ∀ (t : Br i j) (m : face183 hc f h a u t ⟶ face183 hc f h a u r),
        m ∈ orbit184 hc f h a u r t →
        m ≫ (cell183 hc f h a u (x := r) (y := r) (defect165 hc f h r s)).hom ≠ m := by
  rcases dichotomy186 hc f h r with good | bad
  · left
    rw [trivial187,intrinsic183]
    intro a u hu v w test
    obtain ⟨stable,eq⟩ := good a u hu
    have e := test _ stable
    rwa [eq,Category.comp_id,Category.comp_id] at e
  · exact Or.inr bad
#print axioms obstacle187
end Sites

section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (X : I → B) (r : I) (d : ∀ {i j : I}, (i ⟶ j) → (X i ⟶ X j))
  (p : ∀ i, X r ⟶ X i) (c : ∀ {i j : I} (a : i ⟶ j), p i ≫ d a ≅ p j)
  {T : B}

def cone187 {i j : I} (a : i ⟶ j) (x : T ⟶ X r) :=
  α_ x (p i) (d a) ≪≫ Bicategory.whiskerLeftIso x (c a)
#print axioms cone187

theorem lift187 {x y : T ⟶ X r} (m : x ⟶ y) {i j : I} (a : i ⟶ j) :
    ((m ▷ p i) ▷ d a) ≫ (cone187 X r d p c a y).hom =
      (cone187 X r d p c a x).hom ≫ m ▷ p j := by
  change ((m ▷ p i) ▷ d a) ≫ (α_ y (p i) (d a)).hom ≫ y ◁ (c a).hom =
    ((α_ x (p i) (d a)).hom ≫ x ◁ (c a).hom) ≫ m ▷ p j
  rw [← Category.assoc,Bicategory.associator_naturality_left,Category.assoc,
    ← Bicategory.whisker_exchange,Category.assoc]
#print axioms lift187

theorem unique187 {x y : T ⟶ X r} (m : x ⟶ y)
    (n : ∀ i, x ≫ p i ⟶ y ≫ p i) (root : n r = m ▷ p r)
    (reach : ∀ i, Nonempty (r ⟶ i))
    (law : ∀ {i j : I} (a : i ⟶ j), (n i ▷ d a) ≫ (cone187 X r d p c a y).hom =
      (cone187 X r d p c a x).hom ≫ n j) :
    n = fun i => m ▷ p i := by
  funext i
  obtain ⟨a⟩ := reach i
  apply (cancel_epi (cone187 X r d p c a x).hom).mp
  rw [← law a,root,lift187]
#print axioms unique187
end Cones

section Control
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
variable {L : Type}
theorem minimum187 {P : Type} [TopologicalSpace P] (S : Set (Joint177 i))
    (π : P → List L → Joint177 i → ℕ → ℝ)
    (A : Joint177 i → Set P) (compact : ∀ x ∈ S, IsCompact (A x))
    (feasible : ∀ x ∈ S, (A x).Nonempty)
    (law : ∀ x ∈ S, ∀ p ∈ A x, ∀ h a, (∀ j, 0 ≤ π p h a j) ∧ HasSum (π p h a) 1)
    (stage : Joint177 i → P → ℕ → ℝ)
    (conv : ∀ x ∈ S, ∀ p ∈ A x, Summable (stage x p))
    (cont : ∀ x ∈ S, ContinuousOn (fun p => ∑' n, stage x p n) (A x)) :
    ∃ (V : S → ℝ) (pick : S → P), ∀ x : S, pick x ∈ A x ∧
      (∀ h a, (∀ j, 0 ≤ π (pick x) h a j) ∧ HasSum (π (pick x) h a) 1) ∧
      HasSum (stage x (pick x)) (V x) ∧
      ∀ p ∈ A x, V x ≤ ∑' n, stage x p n := by
  have opt (x : S) := (compact x x.property).exists_isMinOn (feasible x x.property) (cont x x.property)
  choose pick mem best using opt
  exact ⟨fun x => ∑' n, stage x (pick x) n,pick,fun x =>
    ⟨mem x,law x x.property _ (mem x),(conv x x.property _ (mem x)).hasSum,
      fun _ hp => best x hp⟩⟩
#print axioms minimum187
end Control

section Allocation
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))
theorem reroute187 (reward : ℕ → Fin k → ℕ) (init : ℕ)
    (live : ℕ → Fin k → ℕ → Prop) (delay : ℕ → Fin k → ℕ → ℕ)
    (supply : ∀ N, ∃ s > N, 0 < harvest186 k need reward s) :
    ∃ (alloc : ℕ → Finset (Fin k)) (route : ℕ → Fin k → ℕ),
      (∀ n, reserve185 k need (harvest186 k need reward) init n +
        ∑ t ∈ Finset.range n, (alloc t).card =
        init + ∑ t ∈ Finset.range n, harvest186 k need reward t) ∧
      ∀ i N, (∀ t > N, i ∈ need t) → (∀ t > N, ∃ j, live t i j) →
        ∃ s > N, i ∈ alloc s ∧ live s i (route s i) ∧ s + delay s i (route s i) > N := by
  classical
  let route := fun t i => if e : ∃ j, live t i j then Classical.choose e else 0
  obtain ⟨alloc,bal,recv⟩ := receipt186 k need reward init (fun _ _ => false) (fun _ _ => 0) supply
  refine ⟨alloc,route,bal,?_⟩
  intro i N req safe
  obtain ⟨_,gt,s,mem,_,rfl⟩ := recv i N req (fun _ _ => rfl)
  change N < s at gt
  refine ⟨s,gt,mem,?_,lt_of_lt_of_le gt (Nat.le_add_right _ _)⟩
  dsimp only [route]
  rw [dif_pos (safe s gt)]
  exact Classical.choose_spec (safe s gt)
#print axioms reroute187
end Allocation
end
end KUOS.Architecture.DependentOriginationEtaV187
