import Lean
namespace Madhyamaka.Ch27V17
#eval Lean.versionString

def Mixed {A : Type} (p : A → Prop) := (∃ x, p x) ∧ (∃ y, ¬ p y)
def AllPos {A : Type} (p : A → Prop) := ∀ x, p x
def AllNeg {A : Type} (p : A → Prop) := ∀ x, ¬ p x

theorem mixed_consistent : Mixed (fun b : Bool => b = true) :=
  ⟨⟨true,rfl⟩,⟨false,by decide⟩⟩

theorem mixed_distinct {A : Type} (p : A → Prop) (h : Mixed p) :
    ∃ x y, p x ∧ ¬ p y ∧ x ≠ y := by
  obtain ⟨⟨x,hx⟩,⟨y,hy⟩⟩ := h
  exact ⟨x,y,hx,hy,fun e => hy (e ▸ hx)⟩

theorem mixed_not_all_pos {A : Type} (p : A → Prop) (h : Mixed p) : ¬ AllPos p := by
  intro a
  obtain ⟨y,hy⟩ := h.2
  exact hy (a y)

theorem mixed_not_all_neg {A : Type} (p : A → Prop) (h : Mixed p) : ¬ AllNeg p := by
  intro a
  obtain ⟨x,hx⟩ := h.1
  exact a x hx

theorem all_conflict_nonempty {A : Type} (p : A → Prop) (x : A)
    (h : AllPos p) (k : AllNeg p) : False := k x (h x)

theorem empty_all_both : AllPos (fun (_ : Empty) => True) ∧ AllNeg (fun (_ : Empty) => True) :=
  ⟨fun _ => True.intro,fun x => nomatch x⟩

theorem empty_not_mixed : ¬ Mixed (fun (_ : Empty) => True) := by
  intro ⟨⟨x,_⟩,_⟩
  exact nomatch x

def LocalPos {A : Type} (u p : A → Prop) := ∀ x, u x → p x
def LocalNeg {A : Type} (u p : A → Prop) := ∀ x, u x → ¬ p x

theorem overlap_conflict {A : Type} (u v p : A → Prop) (x : A)
    (h : LocalPos u p) (k : LocalNeg v p) (hu : u x) (hv : v x) : False :=
  k x hv (h x hu)

theorem local_disjoint {A : Type} (u v p : A → Prop)
    (h : LocalPos u p) (k : LocalNeg v p) : ∀ x, ¬ (u x ∧ v x) :=
  fun x e => overlap_conflict u v p x h k e.1 e.2

theorem disjoint_local_example :
    LocalPos (fun b : Bool => b = true) (fun b => b = true) ∧
    LocalNeg (fun b : Bool => b = false) (fun b => b = true) := by
  refine ⟨fun _ h => h,?_⟩
  intro b h k
  have e := h.symm.trans k
  cases e

theorem cover_pos {A : Type} (u v p : A → Prop)
    (h : LocalPos u p) (k : LocalPos v p) (cover : ∀ x, u x ∨ v x) : AllPos p := by
  intro x
  cases cover x with
  | inl hu => exact h x hu
  | inr hv => exact k x hv

theorem local_noncover_not_all :
    LocalPos (fun b : Bool => b = true) (fun b => b = true) ∧ ¬ AllPos (fun b : Bool => b = true) := by
  refine ⟨fun _ h => h,?_⟩
  intro h
  have e := h false
  cases e

def LiftPos {A : Type} (p : A → Prop) (whole : Prop) := ∀ x, p x → whole
def LiftNeg {A : Type} (p : A → Prop) (whole : Prop) := ∀ x, ¬ p x → ¬ whole

theorem mixed_aggregation_conflict {A : Type} (p : A → Prop) (whole : Prop)
    (h : Mixed p) (l : LiftPos p whole) (r : LiftNeg p whole) : False := by
  obtain ⟨⟨x,hx⟩,⟨y,hy⟩⟩ := h
  exact r y hy (l x hx)

theorem mixed_pos_lift_alone :
    Mixed (fun b : Bool => b = true) ∧ LiftPos (fun b : Bool => b = true) True :=
  ⟨mixed_consistent,fun _ _ => True.intro⟩

theorem mixed_neg_lift_alone :
    Mixed (fun b : Bool => b = true) ∧ LiftNeg (fun b : Bool => b = true) False :=
  ⟨mixed_consistent,fun _ _ h => h⟩

theorem existential_not_forall {A : Type} (p : A → Prop) (h : Mixed p) :
    (∃ x,p x) ∧ ¬ AllPos p := ⟨h.1,mixed_not_all_pos p h⟩

theorem neg_all_not_all_neg :
    ¬ AllPos (fun b : Bool => b = true) ∧ ¬ AllNeg (fun b : Bool => b = true) :=
  ⟨mixed_not_all_pos _ mixed_consistent,mixed_not_all_neg _ mixed_consistent⟩

theorem same_scope_conflict {A C : Type} (p : A → C → Prop) (x : A) (c : C)
    (h : p x c) (k : ¬ p x c) : False := k h

theorem different_context_no_conflict :
    ∃ p : Unit → Bool → Prop, p () true ∧ ¬ p () false :=
  ⟨fun _ b => b = true,rfl,by decide⟩

def Compatible {A B : Type} (u v : A → Prop) (f g : A → B) :=
  ∀ x, u x → v x → f x = g x
def Extends {A B : Type} (u : A → Prop) (f h : A → B) :=
  ∀ x, u x → h x = f x
def Cover {A : Type} (u v : A → Prop) := ∀ x, u x ∨ v x

theorem extension_compatible {A B : Type} (u v : A → Prop) (f g h : A → B)
    (hu : Extends u f h) (hv : Extends v g h) : Compatible u v f g :=
  fun x a b => (hu x a).symm.trans (hv x b)

theorem glue_exists {A B : Type} (u v : A → Prop) [∀ x, Decidable (u x)] (f g : A → B)
    (compat : Compatible u v f g) : ∃ h : A → B, Extends u f h ∧ Extends v g h := by
  refine ⟨fun x => if u x then f x else g x,?_,?_⟩
  · intro x hx
    simp [hx]
  · intro x hx
    by_cases hu : u x
    · simpa [hu] using compat x hu hx
    · simp [hu]

theorem glue_unique {A B : Type} (u v : A → Prop) (f g h k : A → B)
    (cover : Cover u v) (hf : Extends u f h) (hg : Extends v g h)
    (kf : Extends u f k) (kg : Extends v g k) : h = k := by
  funext x
  cases cover x with
  | inl hx => exact (hf x hx).trans (kf x hx).symm
  | inr hx => exact (hg x hx).trans (kg x hx).symm

theorem glue_iff_compatible {A B : Type} (u v : A → Prop) [∀ x, Decidable (u x)] (f g : A → B) :
    (∃ h : A → B, Extends u f h ∧ Extends v g h) ↔ Compatible u v f g :=
  ⟨fun ⟨h,hu,hv⟩ => extension_compatible u v f g h hu hv,glue_exists u v f g⟩

theorem glued_unique_under_cover {A B : Type} (u v : A → Prop) [∀ x, Decidable (u x)]
    (f g : A → B) (c : Compatible u v f g) (cover : Cover u v) :
    ∃ h : A → B, (Extends u f h ∧ Extends v g h) ∧
      ∀ k : A → B, Extends u f k → Extends v g k → h = k := by
  obtain ⟨h,hf,hg⟩ := glue_exists u v f g c
  exact ⟨h,⟨hf,hg⟩,fun k kf kg => glue_unique u v f g h k cover hf hg kf kg⟩

theorem overlap_conflict_no_glue :
    ¬ ∃ h : Unit → Bool,
      Extends (fun _ => True) (fun _ => true) h ∧
      Extends (fun _ => True) (fun _ => false) h := by
  intro ⟨h,a,b⟩
  have e := extension_compatible _ _ _ _ h a b () True.intro True.intro
  cases e

theorem missing_cover_nonunique :
    ∃ h k : Bool → Bool, h ≠ k ∧
      Extends (fun b => b = false) (fun _ => false) h ∧
      Extends (fun b => b = false) (fun _ => false) k := by
  refine ⟨fun _ => false,id,?_,fun _ _ => rfl,fun _ h => h⟩
  intro e
  have h := congrFun e true
  cases h

theorem disjoint_glue_global_extra_constraint :
    (∃ h : Bool → Bool,
      Extends (fun b => b = false) (fun _ => false) h ∧
      Extends (fun b => b = true) (fun _ => true) h) ∧
    ¬ (∃ h : Bool → Bool,
      Extends (fun b => b = false) (fun _ => false) h ∧
      Extends (fun b => b = true) (fun _ => true) h ∧ h false = h true) := by
  refine ⟨⟨id,fun _ e => e,fun _ e => e⟩,?_⟩
  intro ⟨h,hf,hg,e⟩
  have bad : false = true := (hf false rfl).symm.trans (e.trans (hg true rfl))
  cases bad

theorem pointwise_mixed_has_no_single_value :
    ¬ ∃ b : Bool, ∀ x : Bool, x = b := by
  intro ⟨b,h⟩
  have e := (h false).trans (h true).symm
  cases e

theorem two_projections_preserve_difference :
    ∃ (x y : Bool × Bool), x.1 = y.1 ∧ x.2 ≠ y.2 ∧ x ≠ y := by
  refine ⟨(false,false),(false,true),rfl,by decide,?_⟩
  intro e
  have h := congrArg Prod.snd e
  cases h


theorem conserved_and_changed_components :
    ∃ s : Nat → Unit × Nat,
      (∀ t, (s t).1 = (s 0).1) ∧ (∀ t, (s t).2 ≠ (s (t+1)).2) := by
  refine ⟨fun t => ((),t),fun _ => rfl,?_⟩
  intro t h
  change t = t+1 at h
  omega

theorem distinct_time_not_same_prop :
    ∃ p : Nat → Prop, p 0 ∧ ¬ p 1 :=
  ⟨fun t => t = 0,rfl,by decide⟩

theorem two_component_budget :
    (∃ f : Bool → Nat, f false ≤ 1 ∧ f true ≤ 1 ∧ f false = 1 ∧ f true = 1) ∧
    ¬ ∃ f : Bool → Nat, f false = 1 ∧ f true = 1 ∧ f false + f true ≤ 1 := by
  refine ⟨⟨fun _ => 1,by decide,by decide,rfl,rfl⟩,?_⟩
  intro ⟨f,a,b,h⟩
  rw [a,b] at h
  omega

theorem odd_cycle_no_global :
    ¬ ∃ x y z : Bool, x ≠ y ∧ y ≠ z ∧ z ≠ x := by
  intro ⟨x,y,z,h,k,l⟩
  cases x <;> cases y <;> cases z <;> simp_all

theorem pairwise_distinct_constraints_possible :
    (∃ x y : Bool, x ≠ y) ∧ (∃ y z : Bool, y ≠ z) ∧ (∃ z x : Bool, z ≠ x) :=
  ⟨⟨false,true,by decide⟩,⟨false,true,by decide⟩,⟨false,true,by decide⟩⟩

theorem cycle_local_not_joint :
    ((∃ x y : Bool, x ≠ y) ∧ (∃ y z : Bool, y ≠ z) ∧ (∃ z x : Bool, z ≠ x)) ∧
    ¬ ∃ x y z : Bool, x ≠ y ∧ y ≠ z ∧ z ≠ x :=
  ⟨pairwise_distinct_constraints_possible,odd_cycle_no_global⟩

end Madhyamaka.Ch27V17
#print axioms Madhyamaka.Ch27V17.mixed_consistent
#print axioms Madhyamaka.Ch27V17.mixed_distinct
#print axioms Madhyamaka.Ch27V17.mixed_not_all_pos
#print axioms Madhyamaka.Ch27V17.mixed_not_all_neg
#print axioms Madhyamaka.Ch27V17.all_conflict_nonempty
#print axioms Madhyamaka.Ch27V17.empty_all_both
#print axioms Madhyamaka.Ch27V17.empty_not_mixed
#print axioms Madhyamaka.Ch27V17.overlap_conflict
#print axioms Madhyamaka.Ch27V17.local_disjoint
#print axioms Madhyamaka.Ch27V17.disjoint_local_example
#print axioms Madhyamaka.Ch27V17.cover_pos
#print axioms Madhyamaka.Ch27V17.local_noncover_not_all
#print axioms Madhyamaka.Ch27V17.mixed_aggregation_conflict
#print axioms Madhyamaka.Ch27V17.mixed_pos_lift_alone
#print axioms Madhyamaka.Ch27V17.mixed_neg_lift_alone
#print axioms Madhyamaka.Ch27V17.existential_not_forall
#print axioms Madhyamaka.Ch27V17.neg_all_not_all_neg
#print axioms Madhyamaka.Ch27V17.same_scope_conflict
#print axioms Madhyamaka.Ch27V17.different_context_no_conflict
#print axioms Madhyamaka.Ch27V17.extension_compatible
#print axioms Madhyamaka.Ch27V17.glue_exists
#print axioms Madhyamaka.Ch27V17.glue_unique
#print axioms Madhyamaka.Ch27V17.glue_iff_compatible
#print axioms Madhyamaka.Ch27V17.glued_unique_under_cover
#print axioms Madhyamaka.Ch27V17.overlap_conflict_no_glue
#print axioms Madhyamaka.Ch27V17.missing_cover_nonunique
#print axioms Madhyamaka.Ch27V17.disjoint_glue_global_extra_constraint
#print axioms Madhyamaka.Ch27V17.pointwise_mixed_has_no_single_value
#print axioms Madhyamaka.Ch27V17.two_projections_preserve_difference
#print axioms Madhyamaka.Ch27V17.conserved_and_changed_components
#print axioms Madhyamaka.Ch27V17.distinct_time_not_same_prop
#print axioms Madhyamaka.Ch27V17.two_component_budget
#print axioms Madhyamaka.Ch27V17.odd_cycle_no_global
#print axioms Madhyamaka.Ch27V17.pairwise_distinct_constraints_possible
#print axioms Madhyamaka.Ch27V17.cycle_local_not_joint
