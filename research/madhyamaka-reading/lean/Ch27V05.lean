import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V05
universe u v w z
variable {S : Type u} {C : Type v} {K : Type w} {H : Type z}

def Refines (c : S → C) (k : S → K) : Prop :=
  ∀ x y, c x = c y → k x = k y
def SameFibers (c : S → C) (k : S → K) : Prop :=
  ∀ x y, c x = c y ↔ k x = k y
def Image (c : S → C) := {a : C // ∃ s, c s = a}
def imageAt (c : S → C) (s : S) : Image c := ⟨c s,⟨s,rfl⟩⟩
def Factors (c : S → C) (k : S → K) : Prop :=
  ∃ f : Image c → K, ∀ s, f (imageAt c s) = k s
def TotalFactors (c : S → C) (k : S → K) : Prop :=
  ∃ f : C → K, ∀ s, f (c s) = k s

theorem refines_refl (c : S → C) : Refines c c := fun _ _ h => h
theorem refines_trans {c : S → C} {k : S → K} {h : S → H}
    (a : Refines c k) (b : Refines k h) : Refines c h :=
  fun x y e => b x y (a x y e)

theorem samefibers_iff_refines (c : S → C) (k : S → K) :
    SameFibers c k ↔ Refines c k ∧ Refines k c :=
  ⟨fun h => ⟨fun x y e => (h x y).mp e,fun x y e => (h x y).mpr e⟩,
   fun ⟨h,g⟩ x y => ⟨h x y,g x y⟩⟩

theorem factor_sound {c : S → C} {k : S → K} (h : Factors c k) : Refines c k := by
  obtain ⟨f,hf⟩ := h
  intro x y e
  rw [← hf x,← hf y,show imageAt c x = imageAt c y from Subtype.ext e]

theorem factor_complete {c : S → C} {k : S → K} (h : Refines c k) : Factors c k := by
  classical
  let f : Image c → K := fun a => k (Classical.choose a.property)
  exact ⟨f,fun x => h _ x (Classical.choose_spec (imageAt c x).property)⟩

theorem factor_iff (c : S → C) (k : S → K) :
    Factors c k ↔ Refines c k := ⟨factor_sound,factor_complete⟩

theorem image_surjective (c : S → C) (x : Image c) :
    ∃ s, imageAt c s = x := by
  obtain ⟨s,hs⟩ := x.property
  exact ⟨s,Subtype.ext hs⟩

theorem factor_unique {c : S → C} {k : S → K} {f g : Image c → K}
    (hf : ∀ s, f (imageAt c s) = k s)
    (hg : ∀ s, g (imageAt c s) = k s) : f = g := by
  funext a
  obtain ⟨s,rfl⟩ := image_surjective c a
  rw [hf,hg]

theorem total_factor_implies_factor {c : S → C} {k : S → K} (h : TotalFactors c k) :
    Factors c k := by
  obtain ⟨f,hf⟩ := h
  exact ⟨fun a => f a.val,hf⟩

theorem total_factor_of_inhabited {c : S → C} {k : S → K}
    (v : K) (h : Refines c k) : TotalFactors c k := by
  classical
  obtain ⟨f,hf⟩ := factor_complete h
  refine ⟨fun a => if e : ∃ s, c s = a then f ⟨a,e⟩ else v,?_⟩
  intro s
  simp only [dif_pos (show ∃ x, c x = c s from ⟨s,rfl⟩)]
  exact hf s

theorem total_factor_of_surjective {c : S → C} {k : S → K}
    (hs : ∀ a, ∃ s, c s = a) (h : Refines c k) : TotalFactors c k := by
  obtain ⟨f,hf⟩ := factor_complete h
  exact ⟨fun a => f ⟨a,hs a⟩,hf⟩

theorem mutual_factor_iff (c : S → C) (k : S → K) :
    (Factors c k ∧ Factors k c) ↔ SameFibers c k := by
  rw [factor_iff,factor_iff,samefibers_iff_refines]

noncomputable def imageMap {c : S → C} {k : S → K}
    (_h : Refines c k) (a : Image c) : Image k :=
  imageAt k (Classical.choose a.property)

theorem imageMap_at {c : S → C} {k : S → K} (h : Refines c k) (s : S) :
    imageMap h (imageAt c s) = imageAt k s := by
  apply Subtype.ext
  exact h _ s (Classical.choose_spec (imageAt c s).property)

theorem imageMap_unique {c : S → C} {k : S → K} (h : Refines c k)
    (g : Image c → Image k) (hg : ∀ s, g (imageAt c s) = imageAt k s) :
    g = imageMap h := by
  funext a
  obtain ⟨s,rfl⟩ := image_surjective c a
  rw [hg,imageMap_at]

theorem imageMap_roundtrip {c : S → C} {k : S → K}
    (h : Refines c k) (g : Refines k c) (a : Image c) :
    imageMap g (imageMap h a) = a := by
  obtain ⟨s,rfl⟩ := image_surjective c a
  rw [imageMap_at, imageMap_at]

structure ImageEquiv (c : S → C) (k : S → K) where
  forward : Image c → Image k
  inverse : Image k → Image c
  forward_at : ∀ s, forward (imageAt c s) = imageAt k s
  inverse_at : ∀ s, inverse (imageAt k s) = imageAt c s
  left_inv : ∀ a, inverse (forward a) = a
  right_inv : ∀ b, forward (inverse b) = b

noncomputable def equivalentImages {c : S → C} {k : S → K}
    (h : SameFibers c k) : ImageEquiv c k := by
  let a := ((samefibers_iff_refines c k).mp h).1
  let b := ((samefibers_iff_refines c k).mp h).2
  exact ⟨imageMap a,imageMap b,imageMap_at a,imageMap_at b,
    imageMap_roundtrip a b,imageMap_roundtrip b a⟩

theorem equivalent_images_iff (c : S → C) (k : S → K) :
    Nonempty (ImageEquiv c k) ↔ SameFibers c k := by
  constructor
  · rintro ⟨e⟩ x y
    constructor
    · intro h
      have q := congrArg e.forward (show imageAt c x = imageAt c y from Subtype.ext h)
      rw [e.forward_at,e.forward_at] at q
      exact congrArg Subtype.val q
    · intro h
      have q := congrArg e.inverse (show imageAt k x = imageAt k y from Subtype.ext h)
      rw [e.inverse_at,e.inverse_at] at q
      exact congrArg Subtype.val q
  · intro h
    exact ⟨equivalentImages h⟩

def joint (c : S → C) (k : S → K) (s : S) := (c s,k s)

theorem joint_redundant {c : S → C} {k : S → K} (h : Refines c k) :
    SameFibers c (joint c k) := by
  intro x y
  constructor
  · intro e
    have q := h x y e
    simp [joint,e,q]
  · intro e
    exact congrArg Prod.fst e

theorem join_injective_iff (c : S → C) (k : S → K) :
    (∀ x y, joint c k x = joint c k y → x = y) ↔
      ∀ x y, c x = c y → k x = k y → x = y := by
  constructor
  · intro h x y a b
    exact h x y (by simp [joint,a,b])
  · intro h x y e
    exact h x y (congrArg Prod.fst e) (congrArg Prod.snd e)

theorem duplicate_does_not_restore {c : S → C} {k : S → K}
    (h : Refines c k) {x y : S} (e : c x = c y) (ne : x ≠ y) :
    joint c k x = joint c k y ∧ ¬ ∃ f : C × K → S, ∀ s, f (joint c k s) = s := by
  have q := (joint_redundant h x y).mp e
  refine ⟨q,?_⟩
  rintro ⟨f,hf⟩
  exact ne (by rw [← hf x,← hf y,q])

theorem reconstruct_requires_injective {c : S → C}
    (f : C → S) (h : ∀ s, f (c s) = s) (x y : S)
    (e : c x = c y) : x = y := by rw [← h x,← h y,e]

theorem subset_eq_iff_reverse {P Q : S → Prop}
    (h : ∀ x, P x → Q x) : (P = Q) ↔ ∀ x, Q x → P x := by
  constructor
  · intro e x q
    rw [e]; exact q
  · intro g
    funext x
    exact propext ⟨h x,g x⟩

def Role (U : S → Prop) (P : S → K → Prop) :=
  {p : S × K // U p.1 ∧ P p.1 p.2}

theorem role_iff_witness (U : S → Prop) (P : S → K → Prop) :
    Nonempty (Role U P) ↔ ∃ s k, U s ∧ P s k :=
  ⟨fun ⟨r⟩ => ⟨r.val.1,r.val.2,r.property⟩,
   fun ⟨s,k,hs,hk⟩ => ⟨⟨(s,k),hs,hk⟩⟩⟩

theorem role_requires_support {U : S → Prop} {P : S → K → Prop}
    (h : Nonempty (Role U P)) : ∃ s, U s := by
  obtain ⟨r⟩ := h
  exact ⟨r.val.1,r.property.1⟩

theorem no_role_without_support {U : S → Prop} {P : S → K → Prop}
    (h : ¬ ∃ s, U s) : ¬ Nonempty (Role U P) :=
  fun e => h (role_requires_support e)

theorem no_role_without_satisfaction {U : S → Prop} {P : S → K → Prop}
    (h : ∀ s k, U s → ¬ P s k) : ¬ Nonempty (Role U P) := by
  rintro ⟨r⟩
  exact h _ _ r.property.1 r.property.2

theorem support_not_sufficient :
    (∃ _x : Unit, True) ∧ ¬ Nonempty (Role (fun _ : Unit => True) (fun _ (_ : Bool) => False)) :=
  ⟨⟨(),trivial⟩,no_role_without_satisfaction (fun _ _ _ e => e)⟩

theorem multiple_roles_same_support :
    ∃ r s : Role (fun _ : Unit => True) (fun _ (_ : Bool) => True),
      r.val.1 = s.val.1 ∧ r ≠ s := by
  refine ⟨⟨((),false),trivial,trivial⟩,⟨((),true),trivial,trivial⟩,rfl,?_⟩
  intro h
  have e := congrArg (fun a : Role (fun _ : Unit => True) (fun _ (_ : Bool) => True) => a.val.2) h
  cases e

theorem exhaustive_needed {I E N : Prop} (h : I ∨ E ∨ N) (i : ¬ I) : E ∨ N :=
  h.elim (fun a => False.elim (i a)) id

theorem not_independent_not_dichotomy :
    ∃ I E N : Prop, ¬ I ∧ ¬ E ∧ ¬ N :=
  ⟨False,False,False,id,id,id⟩

theorem not_independent_not_role :
    ∃ I D : Prop, ¬ I ∧ ¬ D := ⟨False,False,id,id⟩

theorem not_independent_with_role :
    ∃ I : Prop, ¬ I ∧ Nonempty (Role (fun _ : Unit => True) (fun _ (_ : Bool) => True)) :=
  ⟨False,id,⟨⟨((),false),trivial,trivial⟩⟩⟩

def emptyToUnit (x : Empty) : Unit := nomatch x
def emptyToEmpty (x : Empty) : Empty := x

theorem empty_factor_no_total :
    Factors emptyToUnit emptyToEmpty ∧ ¬ TotalFactors emptyToUnit emptyToEmpty := by
  constructor
  · apply factor_complete
    intro x
    cases x
  · rintro ⟨f,_⟩
    exact Empty.elim (f ())

def constantKey (_ : Bool) : Unit := ()
def exactCondition (x : Bool) : Bool := x

theorem one_way_factor : Factors exactCondition constantKey := by
  apply factor_complete
  intro _ _ _
  rfl

theorem reverse_factor_fails : ¬ Factors constantKey exactCondition := by
  intro h
  have e := factor_sound h false true rfl
  cases e

def coarse (x : Bool × Bool) : Bool := x.1
def relabeled (x : Bool × Bool) : Nat := if coarse x then 2 else 1
def hidden (x : Bool × Bool) : Bool := x.2

theorem examples_same_fibers : SameFibers coarse relabeled := by
  intro x y
  cases x with | mk a b =>
    cases y with | mk c d =>
      cases a <;> cases c <;> simp [coarse,relabeled]

theorem example_equivalent_images : Nonempty (ImageEquiv coarse relabeled) :=
  (equivalent_images_iff coarse relabeled).mpr examples_same_fibers

theorem shared_blind_spot :
    ∃ x y : Bool × Bool, x ≠ y ∧ coarse x = coarse y ∧ relabeled x = relabeled y := by
  refine ⟨(false,false),(false,true),?_,rfl,rfl⟩
  intro e
  have p := congrArg Prod.snd e
  cases p

theorem joint_new_window_recovers :
    ∀ x y : Bool × Bool, joint coarse hidden x = joint coarse hidden y → x = y :=
  fun _ _ e => e

theorem hidden_cannot_be_recovered : ¬ Factors coarse hidden := by
  intro h
  have e := factor_sound h (false,false) (false,true) rfl
  cases e

theorem equivalent_reencoding_not_restore :
    ¬ ∃ f : Bool × Nat → Bool × Bool, ∀ x, f (joint coarse relabeled x) = x := by
  obtain ⟨x,y,ne,e,_⟩ := shared_blind_spot
  exact (duplicate_does_not_restore ((samefibers_iff_refines _ _).mp examples_same_fibers).1 e ne).2

theorem proper_subset :
    (∀ x : Bool, (x = true) → True) ∧
    ¬ ((fun x : Bool => x = true) = fun _ : Bool => True) := by
  refine ⟨fun _ _ => trivial,?_⟩
  intro e
  have h : (false : Bool) = true := by
    change (fun x : Bool => x = true) false
    rw [e]
    trivial
  cases h


def unitCode (_ : Bool) : Unit := ()
def boolCode (_ : Bool) : Bool := false

theorem same_image_not_full_type_equivalence :
    Nonempty (ImageEquiv unitCode boolCode) ∧
    ¬ ∃ f : Unit → Bool, ∃ g : Bool → Unit, ∀ x, f (g x) = x := by
  constructor
  · apply (equivalent_images_iff unitCode boolCode).mpr
    exact fun _ _ => ⟨fun _ => rfl,fun _ => rfl⟩
  · rintro ⟨f,g,h⟩
    have eq : g false = g true := by cases g false; cases g true; rfl
    have e : (false : Bool) = true := (h false).symm.trans ((congrArg f eq).trans (h true))
    cases e

theorem factors_nonunique_on_unrealized :
    ∃ f g : Bool → Bool, f ≠ g ∧
      (∀ _s : Unit, f false = false ∧ g false = false) := by
  refine ⟨fun _ => false,id,?_,fun _ => ⟨rfl,rfl⟩⟩
  intro e
  have q := congrFun e true
  cases q

theorem role_survives_support_shrink
    {U V : S → Prop} {P : S → K → Prop}
    (inc : ∀ s, V s → U s) (h : ∃ s k, V s ∧ P s k) :
    Nonempty (Role V P) ∧ Nonempty (Role U P) := by
  obtain ⟨s,k,hv,hp⟩ := h
  exact ⟨⟨⟨(s,k),hv,hp⟩⟩,⟨⟨(s,k),inc s hv,hp⟩⟩⟩

theorem role_extension_preserves_witness
    {U V : S → Prop} {P : S → K → Prop}
    (inc : ∀ s, U s → V s) (h : Nonempty (Role U P)) :
    Nonempty (Role V P) := by
  obtain ⟨r⟩ := h
  exact ⟨⟨r.val,inc _ r.property.1,r.property.2⟩⟩

end Madhyamaka.Ch27V05

#print axioms Madhyamaka.Ch27V05.refines_refl
#print axioms Madhyamaka.Ch27V05.refines_trans
#print axioms Madhyamaka.Ch27V05.samefibers_iff_refines
#print axioms Madhyamaka.Ch27V05.factor_sound
#print axioms Madhyamaka.Ch27V05.factor_complete
#print axioms Madhyamaka.Ch27V05.factor_iff
#print axioms Madhyamaka.Ch27V05.image_surjective
#print axioms Madhyamaka.Ch27V05.factor_unique
#print axioms Madhyamaka.Ch27V05.total_factor_implies_factor
#print axioms Madhyamaka.Ch27V05.total_factor_of_inhabited
#print axioms Madhyamaka.Ch27V05.total_factor_of_surjective
#print axioms Madhyamaka.Ch27V05.mutual_factor_iff
#print axioms Madhyamaka.Ch27V05.imageMap_at
#print axioms Madhyamaka.Ch27V05.imageMap_unique
#print axioms Madhyamaka.Ch27V05.imageMap_roundtrip
#print axioms Madhyamaka.Ch27V05.equivalent_images_iff
#print axioms Madhyamaka.Ch27V05.joint_redundant
#print axioms Madhyamaka.Ch27V05.join_injective_iff
#print axioms Madhyamaka.Ch27V05.duplicate_does_not_restore
#print axioms Madhyamaka.Ch27V05.reconstruct_requires_injective
#print axioms Madhyamaka.Ch27V05.subset_eq_iff_reverse
#print axioms Madhyamaka.Ch27V05.role_iff_witness
#print axioms Madhyamaka.Ch27V05.role_requires_support
#print axioms Madhyamaka.Ch27V05.no_role_without_support
#print axioms Madhyamaka.Ch27V05.no_role_without_satisfaction
#print axioms Madhyamaka.Ch27V05.support_not_sufficient
#print axioms Madhyamaka.Ch27V05.multiple_roles_same_support
#print axioms Madhyamaka.Ch27V05.exhaustive_needed
#print axioms Madhyamaka.Ch27V05.not_independent_not_dichotomy
#print axioms Madhyamaka.Ch27V05.not_independent_not_role
#print axioms Madhyamaka.Ch27V05.not_independent_with_role
#print axioms Madhyamaka.Ch27V05.empty_factor_no_total
#print axioms Madhyamaka.Ch27V05.one_way_factor
#print axioms Madhyamaka.Ch27V05.reverse_factor_fails
#print axioms Madhyamaka.Ch27V05.examples_same_fibers
#print axioms Madhyamaka.Ch27V05.example_equivalent_images
#print axioms Madhyamaka.Ch27V05.shared_blind_spot
#print axioms Madhyamaka.Ch27V05.joint_new_window_recovers
#print axioms Madhyamaka.Ch27V05.hidden_cannot_be_recovered
#print axioms Madhyamaka.Ch27V05.equivalent_reencoding_not_restore
#print axioms Madhyamaka.Ch27V05.proper_subset

#print axioms Madhyamaka.Ch27V05.same_image_not_full_type_equivalence
#print axioms Madhyamaka.Ch27V05.factors_nonunique_on_unrealized
#print axioms Madhyamaka.Ch27V05.role_survives_support_shrink
#print axioms Madhyamaka.Ch27V05.role_extension_preserves_witness
