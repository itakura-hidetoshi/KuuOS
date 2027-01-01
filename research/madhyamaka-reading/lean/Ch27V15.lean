import Lean
namespace Madhyamaka.Ch27V15
#eval Lean.versionString

def Always (p : Nat → Prop) := ∀ t, p t
def BornAt (p : Nat → Prop) (t : Nat) := ¬ p t ∧ p (t+1)
def Never (p : Nat → Prop) := ∀ t, ¬ p t
def Present (p : Nat → Prop) := ∃ t, p t
def Changed {A : Type} (s : Nat → A) := ∃ t, s t ≠ s (t+1)
def Fixed {A : Type} (s : Nat → A) := ∀ t, s t = s 0

theorem always_no_birth (p : Nat → Prop) (h : Always p) (t : Nat) :
    ¬ BornAt p t := fun b => b.1 (h t)

theorem birth_not_always (p : Nat → Prop) (t : Nat) (h : BornAt p t) :
    ¬ Always p := fun a => h.1 (a t)

theorem born_present (p : Nat → Prop) (t : Nat) (h : BornAt p t) :
    Present p := ⟨t+1,h.2⟩

theorem born_not_never (p : Nat → Prop) (t : Nat) (h : BornAt p t) :
    ¬ Never p := fun n => n (t+1) h.2

theorem never_no_birth (p : Nat → Prop) (h : Never p) (t : Nat) :
    ¬ BornAt p t := fun b => h (t+1) b.2

theorem no_birth_not_always :
    (∀ t, ¬ BornAt (fun _ => False) t) ∧ ¬ Always (fun _ => False) :=
  ⟨fun _ b => b.2, fun h => h 0⟩

theorem no_birth_present_not_always :
    Present (fun t => t = 0) ∧ (∀ t, ¬ BornAt (fun n => n = 0) t) ∧
      ¬ Always (fun t => t = 0) := by
  refine ⟨⟨0,rfl⟩,?_,?_⟩
  · intro t h
    have e : t+1 = 0 := h.2
    omega
  · intro h
    have e := h 1
    omega

theorem fixed_no_change {A : Type} (s : Nat → A) (h : Fixed s) :
    ¬ Changed s := by
  intro ⟨t,hn⟩
  exact hn ((h t).trans (h (t+1)).symm)

theorem adjacent_fixed {A : Type} (s : Nat → A)
    (h : ∀ t, s t = s (t+1)) : Fixed s := by
  intro t
  induction t with
  | zero => rfl
  | succ n ih => exact (h n).symm.trans ih

theorem fixed_iff_adjacent {A : Type} (s : Nat → A) :
    Fixed s ↔ ∀ t, s t = s (t+1) :=
  ⟨fun h t => (h t).trans (h (t+1)).symm, adjacent_fixed s⟩

theorem fixed_observation {A B : Type} (s : Nat → A) (obs : A → B)
    (h : Fixed s) : Fixed (fun t => obs (s t)) :=
  fun t => congrArg obs (h t)

theorem observed_fixed_of_injective {A B : Type} (s : Nat → A) (obs : A → B)
    (inj : ∀ x y, obs x = obs y → x = y)
    (h : Fixed (fun t => obs (s t))) : Fixed s :=
  fun t => inj (s t) (s 0) (h t)

theorem observed_fixed_on_image {A B : Type} (s : Nat → A) (obs : A → B)
    (inj : ∀ t u, obs (s t) = obs (s u) → s t = s u)
    (h : Fixed (fun t => obs (s t))) : Fixed s :=
  fun t => inj t 0 (h t)

theorem fixed_key_change :
    Fixed (fun t : Nat => (fun (_ : Nat) => ()) t) ∧ Changed (fun t : Nat => t) := by
  refine ⟨fun _ => rfl,⟨0,?_⟩⟩
  decide

theorem persistent_presence_change :
    Always (fun (_ : Nat) => True) ∧ Changed (fun t : Nat => t) :=
  ⟨fun _ => True.intro,⟨0,by decide⟩⟩

def WindowFixed {A : Type} (s : Nat → A) (w : Nat → Prop) :=
  ∀ t, w t → s t = s 0

theorem window_fixed_of_global {A : Type} (s : Nat → A) (w : Nat → Prop)
    (h : Fixed s) : WindowFixed s w := fun t _ => h t

theorem global_of_covered_window {A : Type} (s : Nat → A) (w : Nat → Prop)
    (h : WindowFixed s w) (cover : ∀ t, w t) : Fixed s :=
  fun t => h t (cover t)

theorem window_not_global (n : Nat) :
    ∃ s : Nat → Bool, WindowFixed s (fun t => t ≤ n) ∧ ¬ Fixed s := by
  refine ⟨fun t => decide (n < t),?_,?_⟩
  · intro t ht
    have hn : ¬ n < t := by omega
    have h0 : ¬ n < 0 := by omega
    simp [hn,h0]
  · intro h
    have e := h (n+1)
    have hn : n < n+1 := by omega
    have h0 : ¬ n < 0 := by omega
    simp [hn,h0] at e

theorem seen_always_not_always (n : Nat) :
    ∃ p : Nat → Prop, (∀ t, t ≤ n → p t) ∧ ¬ Always p := by
  refine ⟨fun t => t ≤ n,fun _ h => h,?_⟩
  intro h
  have e := h (n+1)
  omega

def StableUnder {A : Type} (step : A → A → Prop) (p : A → Prop) :=
  ∀ x y, step x y → p x → p y
def Trace {A : Type} (step : A → A → Prop) (s : Nat → A) :=
  ∀ t, step (s t) (s (t+1))

theorem invariant_trace {A : Type} (step : A → A → Prop) (s : Nat → A) (p : A → Prop)
    (tr : Trace step s) (st : StableUnder step p) (h0 : p (s 0)) :
    Always (fun t => p (s t)) := by
  intro t
  induction t with
  | zero => exact h0
  | succ n ih => exact st (s n) (s (n+1)) (tr n) ih

theorem stable_alone_not_present :
    StableUnder (fun (_ _ : Unit) => True) (fun _ => False) ∧
      ¬ Present (fun (_ : Nat) => False) :=
  ⟨fun _ _ _ h => h,fun ⟨_,h⟩ => h⟩

theorem invariant_not_fixed :
    ∃ (step : Nat → Nat → Prop) (s : Nat → Nat) (p : Nat → Prop),
      Trace step s ∧ StableUnder step p ∧ Always (fun t => p (s t)) ∧ Changed s := by
  exact ⟨fun x y => y = x+1,id,fun _ => True,fun _ => rfl,
    fun _ _ _ h => h,fun _ => True.intro,⟨0,by decide⟩⟩

theorem trace_not_identity :
    Trace (fun (x y : Nat) => y = x+1) id ∧
    ¬ Fixed (fun (x : Nat) => x) := by
  refine ⟨fun _ => rfl,?_⟩
  intro h
  have e := h 1
  cases e

def Depends {C : Type} (p : C → Prop) := ∃ x y, p x ∧ ¬ p y

theorem always_in_context_not_independent :
    ∃ (p : Bool → Nat → Prop),
      Always (p true) ∧ (∀ t, ¬ p false t) ∧ Depends (fun c => p c 0) := by
  refine ⟨fun b _ => b = true,fun _ => rfl,?_,⟨true,false,rfl,?_⟩⟩
  · intro _ e; cases e
  · decide

theorem equal_context_output_not_same_conditions :
    ∃ (p q : Bool → Prop), p true ∧ q true ∧ Depends p ∧ ¬ Depends q := by
  refine ⟨fun b => b = true,fun _ => True,rfl,True.intro,
    ⟨true,false,rfl,by decide⟩,?_⟩
  intro ⟨_,_,_,h⟩
  exact h True.intro

theorem constant_key_not_birth_invariant :
    ∃ (s : Nat → Bool) (k : Bool → Unit),
      Fixed (fun t => k (s t)) ∧ BornAt (fun t => s t = true) 0 := by
  exact ⟨fun t => decide (0 < t),fun _ => (),fun _ => rfl,by unfold BornAt; decide⟩

theorem same_entity_label_different_role :
    ∃ (label : Bool → Unit) (role : Bool → Prop),
      label false = label true ∧ role true ∧ ¬ role false :=
  ⟨fun _ => (),fun b => b = true,rfl,rfl,by decide⟩

theorem role_birth_not_entity_birth :
    ∃ (entity role : Nat → Prop),
      Always entity ∧ BornAt role 0 ∧ ¬ BornAt entity 0 := by
  refine ⟨fun _ => True,fun t => 0 < t,fun _ => True.intro,by unfold BornAt; decide,?_⟩
  exact always_no_birth _ (fun _ => True.intro) 0

theorem same_endpoints_not_fixed :
    ∃ s : Nat → Bool, s 0 = s 2 ∧ ¬ Fixed s := by
  refine ⟨fun t => decide (t = 1),rfl,?_⟩
  intro h
  have e := h 1
  cases e

theorem all_births_excluded_not_fixed :
    (∀ t, ¬ BornAt (fun (_ : Nat) => True) t) ∧ ¬ Fixed (fun t : Nat => t) := by
  refine ⟨fun _ h => h.1 True.intro,?_⟩
  intro h
  have e := h 1
  cases e


def LocalConst {A : Type} (s : Nat → A) (w : Nat → Prop) :=
  ∀ t u, w t → w u → s t = s u

theorem overlap_bridge {A : Type} (s : Nat → A) (w v : Nat → Prop)
    (hw : LocalConst s w) (hv : LocalConst s v)
    (o : Nat) (ho : w o) (hvo : v o)
    (t u : Nat) (ht : w t) (hu : v u) : s t = s u :=
  (hw t o ht ho).trans (hv o u hvo hu)

theorem two_cover_global {A : Type} (s : Nat → A) (w v : Nat → Prop)
    (hw : LocalConst s w) (hv : LocalConst s v)
    (cov : ∀ t, w t ∨ v t) (o : Nat) (ho : w o) (hvo : v o) : Fixed s := by
  intro t
  have at_overlap : ∀ n, s n = s o := by
    intro n
    cases cov n with
    | inl h => exact hw n o h ho
    | inr h => exact hv n o h hvo
  exact (at_overlap t).trans (at_overlap 0).symm

theorem disjoint_cover_not_global :
    ∃ (s : Nat → Bool) (w v : Nat → Prop),
      LocalConst s w ∧ LocalConst s v ∧ (∀ t, w t ∨ v t) ∧
      (∀ t, ¬ (w t ∧ v t)) ∧ ¬ Fixed s := by
  refine ⟨fun t => decide (t = 0),fun t => t = 0,fun t => t ≠ 0,?_,?_,?_,?_,?_⟩
  · intro t u ht hu; simp [ht,hu]
  · intro t u ht hu; simp [ht,hu]
  · intro t
    by_cases h : t = 0
    · exact Or.inl h
    · exact Or.inr h
  · intro _ h; exact h.2 h.1
  · intro h
    have e := h 1
    cases e

theorem generated_then_persistent (n : Nat) :
    BornAt (fun t => n < t) n ∧
    (∀ t, n < t → n < t+1) ∧
    ¬ Always (fun t => n < t) := by
  refine ⟨⟨by omega,by omega⟩,?_,?_⟩
  · intro t h; omega
  · intro h
    have e := h n
    omega

theorem freeze_since_not_unborn :
    ∃ (s : Nat → Bool), (∀ t, 1 ≤ t → s t = true) ∧
      BornAt (fun t => s t = true) 0 ∧ ¬ Fixed s := by
  refine ⟨fun t => decide (0 < t),?_,by unfold BornAt; decide,?_⟩
  · intro t ht
    have h : 0 < t := by omega
    simp [h]
  · intro h
    have e := h 1
    cases e

end Madhyamaka.Ch27V15
#print axioms Madhyamaka.Ch27V15.always_no_birth
#print axioms Madhyamaka.Ch27V15.birth_not_always
#print axioms Madhyamaka.Ch27V15.born_present
#print axioms Madhyamaka.Ch27V15.born_not_never
#print axioms Madhyamaka.Ch27V15.never_no_birth
#print axioms Madhyamaka.Ch27V15.no_birth_not_always
#print axioms Madhyamaka.Ch27V15.no_birth_present_not_always
#print axioms Madhyamaka.Ch27V15.fixed_no_change
#print axioms Madhyamaka.Ch27V15.adjacent_fixed
#print axioms Madhyamaka.Ch27V15.fixed_iff_adjacent
#print axioms Madhyamaka.Ch27V15.fixed_observation
#print axioms Madhyamaka.Ch27V15.observed_fixed_of_injective
#print axioms Madhyamaka.Ch27V15.observed_fixed_on_image
#print axioms Madhyamaka.Ch27V15.fixed_key_change
#print axioms Madhyamaka.Ch27V15.persistent_presence_change
#print axioms Madhyamaka.Ch27V15.window_fixed_of_global
#print axioms Madhyamaka.Ch27V15.global_of_covered_window
#print axioms Madhyamaka.Ch27V15.window_not_global
#print axioms Madhyamaka.Ch27V15.seen_always_not_always
#print axioms Madhyamaka.Ch27V15.invariant_trace
#print axioms Madhyamaka.Ch27V15.stable_alone_not_present
#print axioms Madhyamaka.Ch27V15.invariant_not_fixed
#print axioms Madhyamaka.Ch27V15.trace_not_identity
#print axioms Madhyamaka.Ch27V15.always_in_context_not_independent
#print axioms Madhyamaka.Ch27V15.equal_context_output_not_same_conditions
#print axioms Madhyamaka.Ch27V15.constant_key_not_birth_invariant
#print axioms Madhyamaka.Ch27V15.same_entity_label_different_role
#print axioms Madhyamaka.Ch27V15.role_birth_not_entity_birth
#print axioms Madhyamaka.Ch27V15.same_endpoints_not_fixed
#print axioms Madhyamaka.Ch27V15.all_births_excluded_not_fixed
#print axioms Madhyamaka.Ch27V15.overlap_bridge
#print axioms Madhyamaka.Ch27V15.two_cover_global
#print axioms Madhyamaka.Ch27V15.disjoint_cover_not_global
#print axioms Madhyamaka.Ch27V15.generated_then_persistent
#print axioms Madhyamaka.Ch27V15.freeze_since_not_unborn
