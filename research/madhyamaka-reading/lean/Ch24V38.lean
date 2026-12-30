import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V38

def Fixed {E S : Type} (actual : E → Prop) (pre post : E → S) :=
  ∀ e, actual e → pre e = post e
def Changed {E S : Type} (actual : E → Prop) (pre post : E → S) :=
  ∃ e, actual e ∧ pre e ≠ post e
def ObservedFixed {E S Y : Type} (actual : E → Prop) (pre post : E → S) (o : S → Y) :=
  ∀ e, actual e → o (pre e) = o (post e)
def Separates {E S Y : Type} (actual : E → Prop) (pre post : E → S) (o : S → Y) :=
  ∀ e, actual e → o (pre e) = o (post e) → pre e = post e

theorem changed_not_fixed {E S : Type} {a : E → Prop} {p q : E → S}
    (h : Changed a p q) : ¬ Fixed a p q := by
  rintro hf
  obtain ⟨e,he,hn⟩ := h
  exact hn (hf e he)
theorem fixed_not_changed {E S : Type} {a : E → Prop} {p q : E → S}
    (h : Fixed a p q) : ¬ Changed a p q := fun hc => changed_not_fixed hc h
theorem no_change_fixed {E S : Type} {a : E → Prop} {p q : E → S}
    (h : ¬ Changed a p q) : Fixed a p q := by
  intro e he
  exact Classical.byContradiction (fun hn => h ⟨e,he,hn⟩)
theorem not_fixed_changed {E S : Type} {a : E → Prop} {p q : E → S}
    (h : ¬ Fixed a p q) : Changed a p q :=
  Classical.byContradiction (fun hn => h (no_change_fixed hn))
theorem fixed_of_no_actual {E S : Type} {a : E → Prop} {p q : E → S}
    (h : ∀ e, ¬ a e) : Fixed a p q := by
  intro e he
  exact False.elim (h e he)
theorem change_refutes_hypothesis {E S : Type} {a : E → Prop} {p q : E → S}
    {H : Prop} (bridge : H → Fixed a p q) (h : Changed a p q) : ¬ H :=
  fun hh => changed_not_fixed h (bridge hh)
theorem fixed_restrict {E S : Type} {a b : E → Prop} {p q : E → S}
    (h : Fixed a p q) (sub : ∀ e, b e → a e) : Fixed b p q :=
  fun e he => h e (sub e he)
theorem changed_expand {E S : Type} {a b : E → Prop} {p q : E → S}
    (h : Changed a p q) (sub : ∀ e, a e → b e) : Changed b p q := by
  obtain ⟨e,he,hn⟩ := h
  exact ⟨e,sub e he,hn⟩

theorem fixed_observation {E S Y : Type} {a : E → Prop} {p q : E → S}
    (o : S → Y) (h : Fixed a p q) : ObservedFixed a p q o :=
  fun e he => congrArg o (h e he)
theorem observed_change {S Y : Type} (o : S → Y) {x y : S}
    (h : o x ≠ o y) : x ≠ y := fun hxy => h (congrArg o hxy)
theorem observed_witness {E S Y : Type} {a : E → Prop} {p q : E → S}
    (o : S → Y) {e : E} (he : a e) (h : o (p e) ≠ o (q e)) :
    Changed a p q := ⟨e,he,observed_change o h⟩
theorem separation_fixed {E S Y : Type} {a : E → Prop} {p q : E → S}
    {o : S → Y} (sep : Separates a p q o) (h : ObservedFixed a p q o) :
    Fixed a p q := fun e he => sep e he (h e he)
theorem injective_separates {E S Y : Type} {a : E → Prop} {p q : E → S}
    {o : S → Y} (h : ∀ x y, o x = o y → x = y) : Separates a p q o :=
  fun e _ => h (p e) (q e)
theorem observed_fixed_iff {E S Y : Type} {a : E → Prop} {p q : E → S}
    {o : S → Y} (sep : Separates a p q o) :
    ObservedFixed a p q o ↔ Fixed a p q :=
  ⟨separation_fixed sep,fixed_observation o⟩
theorem joint_separation {E S Y Z : Type} {a : E → Prop} {p q : E → S}
    {o : S → Y} {r : S → Z}
    (sep : ∀ e, a e → o (p e) = o (q e) → r (p e) = r (q e) → p e = q e)
    (ho : ObservedFixed a p q o) (hr : ObservedFixed a p q r) : Fixed a p q :=
  fun e he => sep e he (ho e he) (hr e he)

def P0 : Unit → Bool × Bool := fun _ => (false,false)
def P1 : Unit → Bool × Bool := fun _ => (false,true)
def P2 : Unit → Bool × Bool := fun _ => (true,true)
def all : Unit → Prop := fun _ => True
theorem partial_fixed : ObservedFixed all P0 P1 Prod.fst := by intro e he; rfl
theorem partial_changed : Changed all P0 P1 := ⟨(),trivial,by decide⟩
theorem coarse_not_separating : ¬ Separates all P0 P1 Prod.fst := by
  intro h
  have he := h () trivial rfl
  exact (by decide : P0 () ≠ P1 ()) he
theorem local_not_global_fixed :
    Fixed (fun _ : Unit => False) P0 P1 ∧ ¬ Fixed all P0 P1 :=
  ⟨fixed_of_no_actual (fun _ h => h),changed_not_fixed partial_changed⟩
theorem local_separation_not_global_injective :
    Separates all P0 P2 Prod.fst ∧
    ¬ (∀ x y : Bool × Bool, x.1 = y.1 → x = y) := by
  constructor
  · intro e he h
    cases h
  · intro h
    exact (by decide : (false,false) ≠ (false,true)) (h _ _ rfl)

def Birth {S : Type} (existsAt : S → Bool) (x y : S) :=
  existsAt x = false ∧ existsAt y = true
def Death {S : Type} (existsAt : S → Bool) (x y : S) :=
  existsAt x = true ∧ existsAt y = false

theorem birth_change {S : Type} {f : S → Bool} {x y : S}
    (h : Birth f x y) : x ≠ y := by
  intro hxy
  subst y
  have hc := h.1.symm.trans h.2
  cases hc
theorem death_change {S : Type} {f : S → Bool} {x y : S}
    (h : Death f x y) : x ≠ y := by
  intro hxy
  subst y
  have hc := h.1.symm.trans h.2
  cases hc
theorem birth_not_death {S : Type} {f : S → Bool} {x y : S}
    (h : Birth f x y) : ¬ Death f x y := by
  intro hd
  have hc := h.1.symm.trans hd.1
  cases hc
theorem flag_change_iff {S : Type} (f : S → Bool) (x y : S) :
    f x ≠ f y ↔ Birth f x y ∨ Death f x y := by
  unfold Birth Death
  cases hx : f x <;> cases hy : f y <;> simp_all
theorem birth_witness {E S : Type} {a : E → Prop} {p q : E → S}
    {f : S → Bool} {e : E} (he : a e) (h : Birth f (p e) (q e)) :
    Changed a p q := ⟨e,he,birth_change h⟩
theorem death_witness {E S : Type} {a : E → Prop} {p q : E → S}
    {f : S → Bool} {e : E} (he : a e) (h : Death f (p e) (q e)) :
    Changed a p q := ⟨e,he,death_change h⟩
theorem changing_but_no_birth_death :
    Changed all P0 P1 ∧ ¬ Birth Prod.fst (P0 ()) (P1 ()) ∧
      ¬ Death Prod.fst (P0 ()) (P1 ()) := by
  exact ⟨partial_changed,by unfold Birth; decide,by unfold Death; decide⟩
theorem fixed_blocks_birth {E S : Type} {a : E → Prop} {p q : E → S}
    {f : S → Bool} {e : E} (he : a e) (hf : Fixed a p q) :
    ¬ Birth f (p e) (q e) := fun hb => birth_change hb (hf e he)
theorem fixed_blocks_death {E S : Type} {a : E → Prop} {p q : E → S}
    {f : S → Bool} {e : E} (he : a e) (hf : Fixed a p q) :
    ¬ Death f (p e) (q e) := fun hb => death_change hb (hf e he)

def flip (_ : Bool) (s : Bool) := !s
theorem flip_input_independent : ∀ c d s, flip c s = flip d s := by intros; rfl
theorem flip_changes : ∀ c s, flip c s ≠ s := by intro c s; cases c <;> cases s <;> decide
theorem independence_not_fixed :
    (∀ c d s, flip c s = flip d s) ∧ ∃ c s, flip c s ≠ s :=
  ⟨flip_input_independent,false,false,flip_changes false false⟩
theorem possible_not_actual :
    Changed all P0 P1 ∧ Fixed (fun _ : Unit => False) P0 P1 :=
  ⟨partial_changed,fixed_of_no_actual (fun _ h => h)⟩

theorem changing_observer_same_state :
    ∃ o r : Bool → Bool, ∃ s : Bool, o s ≠ r s := ⟨id,not,false,by decide⟩
theorem variable_observer_change_or_state_change {S Y : Type}
    (o r : S → Y) (x y : S) (h : o x ≠ r y) :
    x ≠ y ∨ o y ≠ r y := by
  classical
  by_cases hh : x = y
  · exact Or.inr (fun hr => h ((congrArg o hh).trans hr))
  · exact Or.inl hh

def SameEnds (p q r s : Unit → Bool × Bool) (obs : Bool × Bool → Bool) :=
  obs (p ()) = obs (r ()) ∧ obs (q ()) = obs (s ())
theorem coarse_same_trace : SameEnds P0 P0 P0 P1 Prod.fst := ⟨rfl,rfl⟩
theorem stagnant_fixed : Fixed all P0 P0 := fun _ _ => rfl
theorem coarse_no_complete_classifier :
    ¬ ∃ D : (Unit → Bool × Bool) → (Unit → Bool × Bool) → Bool,
      (∀ p q r s, SameEnds p q r s Prod.fst → D p q = D r s) ∧
      (∀ p q, D p q = true ↔ Changed all p q) := by
  rintro ⟨D,hs,hc⟩
  have h := (hc P0 P1).2 partial_changed
  exact fixed_not_changed stagnant_fixed ((hc P0 P0).1 ((hs _ _ _ _ coarse_same_trace).trans h))

theorem separated_joint_components :
    ∀ x y : Bool × Bool, x.1 = y.1 → x.2 = y.2 → x = y := by
  intro x y h k
  exact Prod.ext h k
theorem birth_target_differs :
    Birth (fun x : Bool × Bool => x.2) (P0 ()) (P1 ()) ∧
    ¬ Birth (fun x : Bool × Bool => x.1) (P0 ()) (P1 ()) := by
  exact ⟨⟨rfl,rfl⟩,by unfold Birth; decide⟩
end Madhyamaka.Ch24V38
#print axioms Madhyamaka.Ch24V38.changed_not_fixed
#print axioms Madhyamaka.Ch24V38.fixed_not_changed
#print axioms Madhyamaka.Ch24V38.no_change_fixed
#print axioms Madhyamaka.Ch24V38.not_fixed_changed
#print axioms Madhyamaka.Ch24V38.fixed_of_no_actual
#print axioms Madhyamaka.Ch24V38.change_refutes_hypothesis
#print axioms Madhyamaka.Ch24V38.fixed_restrict
#print axioms Madhyamaka.Ch24V38.changed_expand
#print axioms Madhyamaka.Ch24V38.fixed_observation
#print axioms Madhyamaka.Ch24V38.observed_change
#print axioms Madhyamaka.Ch24V38.observed_witness
#print axioms Madhyamaka.Ch24V38.separation_fixed
#print axioms Madhyamaka.Ch24V38.injective_separates
#print axioms Madhyamaka.Ch24V38.observed_fixed_iff
#print axioms Madhyamaka.Ch24V38.joint_separation
#print axioms Madhyamaka.Ch24V38.partial_fixed
#print axioms Madhyamaka.Ch24V38.partial_changed
#print axioms Madhyamaka.Ch24V38.coarse_not_separating
#print axioms Madhyamaka.Ch24V38.local_not_global_fixed
#print axioms Madhyamaka.Ch24V38.local_separation_not_global_injective
#print axioms Madhyamaka.Ch24V38.birth_change
#print axioms Madhyamaka.Ch24V38.death_change
#print axioms Madhyamaka.Ch24V38.birth_not_death
#print axioms Madhyamaka.Ch24V38.flag_change_iff
#print axioms Madhyamaka.Ch24V38.birth_witness
#print axioms Madhyamaka.Ch24V38.death_witness
#print axioms Madhyamaka.Ch24V38.changing_but_no_birth_death
#print axioms Madhyamaka.Ch24V38.fixed_blocks_birth
#print axioms Madhyamaka.Ch24V38.fixed_blocks_death
#print axioms Madhyamaka.Ch24V38.flip_input_independent
#print axioms Madhyamaka.Ch24V38.flip_changes
#print axioms Madhyamaka.Ch24V38.independence_not_fixed
#print axioms Madhyamaka.Ch24V38.possible_not_actual
#print axioms Madhyamaka.Ch24V38.changing_observer_same_state
#print axioms Madhyamaka.Ch24V38.variable_observer_change_or_state_change
#print axioms Madhyamaka.Ch24V38.coarse_same_trace
#print axioms Madhyamaka.Ch24V38.stagnant_fixed
#print axioms Madhyamaka.Ch24V38.coarse_no_complete_classifier
#print axioms Madhyamaka.Ch24V38.separated_joint_components
#print axioms Madhyamaka.Ch24V38.birth_target_differs
