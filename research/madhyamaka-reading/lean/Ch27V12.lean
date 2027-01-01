import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V12

universe u v
variable {S : Type u} {C : Type v}

def FirstAt (present : Nat → S → Prop) (n : Nat) (x : S) : Prop :=
  present n x ∧ ∀ k, k < n → ¬ present k x

def FirstInWindow (present : Nat → S → Prop) (start n : Nat) (x : S) : Prop :=
  start ≤ n ∧ present n x ∧ ∀ k, start ≤ k → k < n → ¬ present k x

def NewStep (present : Nat → S → Prop) (n : Nat) (x : S) : Prop :=
  ¬ present n x ∧ present (n+1) x

def HasCause (cause : C → S → Prop) (x : S) : Prop := ∃ c, cause c x

def VisibleCause (cause : C → S → Prop) (see : C → Prop) (x : S) : Prop :=
  ∃ c, see c ∧ cause c x

def Necessary (cause : C → S → Prop) (cond : C → Prop) (x : S) : Prop :=
  ∀ c, cause c x → cond c

def Sufficient (cause : C → S → Prop) (cond : C → Prop) (x : S) : Prop :=
  ∀ c, cond c → cause c x

theorem first_present (p : Nat → S → Prop) (n : Nat) (x : S)
    (h : FirstAt p n x) : p n x := h.1

theorem first_unique (p : Nat → S → Prop) (n m : Nat) (x : S)
    (hn : FirstAt p n x) (hm : FirstAt p m x) : n = m := by
  have h₁ : ¬ n < m := fun h => hm.2 n h hn.1
  have h₂ : ¬ m < n := fun h => hn.2 m h hm.1
  omega

theorem first_window (p : Nat → S → Prop) (start n : Nat) (x : S)
    (hs : start ≤ n) (h : FirstAt p n x) : FirstInWindow p start n x :=
  ⟨hs, h.1, fun k _ hk => h.2 k hk⟩

theorem window_zero_iff (p : Nat → S → Prop) (n : Nat) (x : S) :
    FirstInWindow p 0 n x ↔ FirstAt p n x :=
  ⟨fun h => ⟨h.2.1, fun k hk => h.2.2 k (Nat.zero_le k) hk⟩,
    first_window p 0 n x (Nat.zero_le n)⟩

theorem window_extend_left (p : Nat → S → Prop) (start n : Nat) (x : S)
    (h : FirstInWindow p start n x) (prior : ∀ k, k < start → ¬ p k x) :
    FirstAt p n x := by
  refine ⟨h.2.1, ?_⟩
  intro k hk
  by_cases hks : k < start
  · exact prior k hks
  · exact h.2.2 k (by omega) hk

theorem window_start_first (p : Nat → S → Prop) (start : Nat) (x : S)
    (h : p start x) : FirstInWindow p start start x :=
  ⟨Nat.le_refl _,h,fun _ hk hn => (Nat.not_lt_of_ge hk hn).elim⟩

theorem first_succ_new (p : Nat → S → Prop) (n : Nat) (x : S)
    (h : FirstAt p (n+1) x) : NewStep p n x :=
  ⟨h.2 n (Nat.lt_succ_self n),h.1⟩

theorem new_and_earlier_not_first (p : Nat → S → Prop) (n k : Nat) (x : S)
    (h : p k x) (hk : k < n+1) : ¬ FirstAt p (n+1) x :=
  fun f => f.2 k hk h

theorem window_monotone (p : Nat → S → Prop) (s s' n : Nat) (x : S)
    (h : FirstInWindow p s n x) (hs : s ≤ s') (hn : s' ≤ n) :
    FirstInWindow p s' n x :=
  ⟨hn,h.2.1,fun k hk hn' => h.2.2 k (Nat.le_trans hs hk) hn'⟩

theorem visible_cause_actual (cause : C → S → Prop) (see : C → Prop) (x : S)
    (h : VisibleCause cause see x) : HasCause cause x := by
  rcases h with ⟨c,_,hc⟩
  exact ⟨c,hc⟩

theorem uncaused_not_visible (cause : C → S → Prop) (see : C → Prop) (x : S)
    (h : ¬ HasCause cause x) : ¬ VisibleCause cause see x :=
  fun v => h (visible_cause_actual cause see x v)

theorem actual_visible_of_coverage (cause : C → S → Prop) (see : C → Prop) (x : S)
    (covered : ∀ c, cause c x → see c) (h : HasCause cause x) :
    VisibleCause cause see x := by
  rcases h with ⟨c,hc⟩
  exact ⟨c,covered c hc,hc⟩

theorem visible_iff_under_coverage (cause : C → S → Prop) (see : C → Prop) (x : S)
    (covered : ∀ c, cause c x → see c) :
    VisibleCause cause see x ↔ HasCause cause x :=
  ⟨visible_cause_actual cause see x, actual_visible_of_coverage cause see x covered⟩

theorem missing_cause_not_actual_under_coverage (cause : C → S → Prop) (see : C → Prop)
    (x : S) (covered : ∀ c, cause c x → see c)
    (h : ¬ VisibleCause cause see x) : ¬ HasCause cause x :=
  fun a => h (actual_visible_of_coverage cause see x covered a)

theorem visible_monotone (cause : C → S → Prop) (see more : C → Prop) (x : S)
    (hh : ∀ c, see c → more c) (h : VisibleCause cause see x) :
    VisibleCause cause more x := by
  rcases h with ⟨c,hc,hi⟩
  exact ⟨c,hh c hc,hi⟩

theorem sufficient_realized (cause : C → S → Prop) (cond : C → Prop) (x : S)
    (hs : Sufficient cause cond x) (hc : ∃ c, cond c) : HasCause cause x := by
  rcases hc with ⟨c,h⟩
  exact ⟨c,hs c h⟩

theorem necessary_realized (cause : C → S → Prop) (cond : C → Prop) (x : S)
    (hn : Necessary cause cond x) (hc : HasCause cause x) : ∃ c, cond c := by
  rcases hc with ⟨c,h⟩
  exact ⟨c,hn c h⟩

theorem necessary_absent (cause : C → S → Prop) (cond : C → Prop) (x : S)
    (hn : Necessary cause cond x) (h : ¬ ∃ c, cond c) : ¬ HasCause cause x :=
  fun a => h (necessary_realized cause cond x hn a)

theorem both_cond_iff (cause : C → S → Prop) (cond : C → Prop) (x : S)
    (hn : Necessary cause cond x) (hs : Sufficient cause cond x) :
    HasCause cause x ↔ ∃ c, cond c :=
  ⟨necessary_realized cause cond x hn, sufficient_realized cause cond x hs⟩

def Earlier (p : Nat → S → Prop) (n : Nat) (x : S) := ∃ k, k < n ∧ p k x

theorem first_no_earlier (p : Nat → S → Prop) (n : Nat) (x : S)
    (h : FirstAt p n x) : ¬ Earlier p n x := by
  rintro ⟨k,hk,hp⟩
  exact h.2 k hk hp

theorem present_no_earlier_first (p : Nat → S → Prop) (n : Nat) (x : S)
    (h : p n x) (hn : ¬ Earlier p n x) : FirstAt p n x :=
  ⟨h,fun k hk hp => hn ⟨k,hk,hp⟩⟩

def Trace (p : Nat → S → Prop) (step : S → S → Prop) (n : Nat) (x : S) : Prop :=
  ∃ y, p n y ∧ step y x

theorem trace_has_generator (p : Nat → S → Prop) (step : S → S → Prop)
    (n : Nat) (x : S) (h : Trace p step n x) : HasCause step x := by
  rcases h with ⟨y,_,hy⟩
  exact ⟨y,hy⟩

theorem trace_visible_generator (p : Nat → S → Prop) (step : S → S → Prop)
    (n : Nat) (x : S) : Trace p step n x ↔ VisibleCause step (p n) x := Iff.rfl

inductive Grounded (seed : S → Prop) (step : S → S → Prop) : S → Prop where
  | base {x} : seed x → Grounded seed step x
  | next {x y} : Grounded seed step x → step x y → Grounded seed step y

theorem grounded_contains_seed (seed : S → Prop) (step : S → S → Prop) (x : S)
    (h : seed x) : Grounded seed step x := Grounded.base h

theorem grounded_closed (seed : S → Prop) (step : S → S → Prop) (x y : S)
    (h : Grounded seed step x) (e : step x y) : Grounded seed step y :=
  Grounded.next h e

theorem grounded_least (seed : S → Prop) (step : S → S → Prop) (p : S → Prop)
    (bases : ∀ x, seed x → p x) (closed : ∀ x y, p x → step x y → p y)
    (x : S) (h : Grounded seed step x) : p x := by
  induction h with
  | base h => exact bases _ h
  | next _ e ih => exact closed _ _ ih e

theorem grounded_seed_exists (seed : S → Prop) (step : S → S → Prop) (x : S)
    (h : Grounded seed step x) : ∃ y, seed y := by
  induction h with
  | base h => exact ⟨_,h⟩
  | next _ _ ih => exact ih

theorem no_ground_without_seed (step : S → S → Prop) (x : S) :
    ¬ Grounded (fun _ => False) step x := by
  intro h
  exact (grounded_seed_exists _ _ _ h).elim (fun _ h => h)

theorem grounded_monotone (seed seed' : S → Prop) (step step' : S → S → Prop)
    (hs : ∀ x, seed x → seed' x) (ht : ∀ x y, step x y → step' x y)
    (x : S) (h : Grounded seed step x) : Grounded seed' step' x := by
  induction h with
  | base h => exact Grounded.base (hs _ h)
  | next _ e ih => exact Grounded.next ih (ht _ _ e)

def clock (n x : Nat) : Prop := n = x
def successor (x y : Nat) : Prop := x+1 = y

theorem clock_first (n : Nat) : FirstAt clock n n := by
  refine ⟨rfl, ?_⟩
  intro k hk he
  exact Nat.ne_of_lt hk he

theorem clock_new (n : Nat) : NewStep clock n (n+1) :=
  first_succ_new clock n (n+1) (clock_first (n+1))

theorem clock_new_generated (n : Nat) :
    NewStep clock n (n+1) ∧ Trace clock successor n (n+1) :=
  ⟨clock_new n,⟨n,rfl,rfl⟩⟩

theorem clock_generated_ground (n : Nat) :
    Grounded (fun x : Nat => x = 0) successor n := by
  induction n with
  | zero => exact Grounded.base rfl
  | succ n ih => exact Grounded.next ih rfl

theorem clock_unseen_cause (n : Nat) :
    HasCause successor (n+1) ∧ ¬ VisibleCause successor (fun _ => False) (n+1) := by
  refine ⟨⟨n,rfl⟩,?_⟩
  rintro ⟨_,h,_⟩
  exact h

def always (_ : Nat) (_ : Unit) : Prop := True
def pulse (n : Nat) (_ : Unit) : Prop := n = 0 ∨ n = 2

theorem initial_window_not_global :
    FirstInWindow always 2 2 () ∧ ¬ FirstAt always 2 () := by
  exact ⟨window_start_first always 2 () True.intro,
    fun h => h.2 0 (by decide) True.intro⟩

theorem recurrence_not_first :
    NewStep pulse 1 () ∧ ¬ FirstAt pulse 2 () := by
  refine ⟨⟨?_,Or.inr rfl⟩,?_⟩
  · intro h
    rcases h with h|h <;> cases h
  · intro h
    exact h.2 0 (by decide) (Or.inl rfl)

def observation (visible : Bool) (x : Bool) : Option Bool :=
  if visible then some x else none

theorem initial_observation_not_initial_presence :
    observation false true = none ∧ observation true true = some true := ⟨rfl,rfl⟩

theorem missing_cannot_distinguish : observation false true = observation false false := rfl

theorem explicit_absence_not_missing : observation true false ≠ observation false false := by decide

theorem sufficient_without_realization :
    Sufficient (fun (_ : Unit) (_ : Unit) => False) (fun _ => False) () ∧
    ¬ HasCause (fun (_ : Unit) (_ : Unit) => False) () := by
  refine ⟨fun _ h => h, ?_⟩
  rintro ⟨_,h⟩
  exact h

theorem necessary_without_sufficiency :
    Necessary (fun (_ : Bool) (_ : Unit) => False) (fun _ => True) () ∧
    ¬ Sufficient (fun (_ : Bool) (_ : Unit) => False) (fun _ => True) () :=
  ⟨fun _ _ => True.intro, fun h => h false True.intro⟩

def toggle (a b : Bool) : Prop := b = !a

theorem each_has_predecessor : ∀ b, HasCause toggle b := by
  intro b
  exact ⟨!b, by cases b <;> rfl⟩

theorem cyclic_no_ground : ∀ b : Bool, ¬ Grounded (fun _ => False) toggle b :=
  fun b => no_ground_without_seed toggle b

theorem cyclic_seed_ground : ∀ b : Bool, Grounded (fun x => x = false) toggle b := by
  intro b
  cases b
  · exact Grounded.base rfl
  · exact Grounded.next (Grounded.base (x := false) rfl) rfl

def integerStep (a b : Int) : Prop := a+1=b

theorem integer_every_predecessor (b : Int) : ∃ a, integerStep a b := by
  exact ⟨b-1, by unfold integerStep; omega⟩

theorem integer_no_minimum : ¬ ∃ b : Int, ∀ a : Int, b ≤ a := by
  rintro ⟨b,h⟩
  have h' := h (b-1)
  omega

theorem integer_new_at_each_step (b : Int) : b-1 ≠ b ∧ integerStep (b-1) b := by
  unfold integerStep
  omega

def RealizedStep (allowed actual : S → S → Prop) (p : Nat → S → Prop)
    (n : Nat) (x : S) : Prop := ∃ y, p n y ∧ allowed y x ∧ actual y x

theorem realized_step_allowed (a g : S → S → Prop) (p : Nat → S → Prop)
    (n : Nat) (x : S) (h : RealizedStep a g p n x) : Trace p a n x := by
  rcases h with ⟨y,hp,ha,_⟩
  exact ⟨y,hp,ha⟩

theorem realized_step_actual (a g : S → S → Prop) (p : Nat → S → Prop)
    (n : Nat) (x : S) (h : RealizedStep a g p n x) : Trace p g n x := by
  rcases h with ⟨y,hp,_,hg⟩
  exact ⟨y,hp,hg⟩

theorem allowed_not_realized :
    Trace always (fun (_ _ : Unit) => True) 0 () ∧
    ¬ RealizedStep (fun _ _ => True) (fun _ _ => False) always 0 () := by
  refine ⟨⟨(),True.intro,True.intro⟩,?_⟩
  rintro ⟨_,_,_,h⟩
  exact h

def ongoing (n : Nat) (_ : Unit) : Prop := 1 ≤ n

theorem born_then_persistent :
    FirstAt ongoing 1 () ∧ (∀ n, 1 ≤ n → ongoing n ()) := by
  refine ⟨⟨Nat.le_refl 1,?_⟩,fun _ h => h⟩
  intro k hk hp
  unfold ongoing at hp
  omega

theorem old_absent_generated :
    ¬ clock 1 0 ∧ clock 1 1 ∧ Trace clock successor 0 1 := by
  exact ⟨by unfold clock; decide,rfl,⟨0,rfl,rfl⟩⟩

theorem generated_record_may_be_hidden :
    RealizedStep successor successor clock 0 1 ∧
    ¬ VisibleCause successor (fun _ => False) 1 := by
  refine ⟨⟨0,rfl,rfl,rfl⟩,?_⟩
  rintro ⟨_,h,_⟩
  exact h

def intPresence (t x : Int) : Prop := t=x

theorem int_first_per_label (x : Int) :
    intPresence x x ∧ (∀ t, t < x → ¬ intPresence t x) := by
  refine ⟨rfl,?_⟩
  intro t ht e
  unfold intPresence at e
  omega

theorem int_label_preceded (x : Int) :
    ¬ intPresence (x-1) x ∧ intPresence x x ∧
    ∃ y, intPresence (x-1) y ∧ integerStep y x := by
  refine ⟨?_,rfl,⟨x-1,rfl,?_⟩⟩
  · unfold intPresence
    omega
  · unfold integerStep
    omega

end Madhyamaka.Ch27V12

#print axioms Madhyamaka.Ch27V12.first_present
#print axioms Madhyamaka.Ch27V12.first_unique
#print axioms Madhyamaka.Ch27V12.first_window
#print axioms Madhyamaka.Ch27V12.window_zero_iff
#print axioms Madhyamaka.Ch27V12.window_extend_left
#print axioms Madhyamaka.Ch27V12.window_start_first
#print axioms Madhyamaka.Ch27V12.first_succ_new
#print axioms Madhyamaka.Ch27V12.new_and_earlier_not_first
#print axioms Madhyamaka.Ch27V12.window_monotone
#print axioms Madhyamaka.Ch27V12.visible_cause_actual
#print axioms Madhyamaka.Ch27V12.uncaused_not_visible
#print axioms Madhyamaka.Ch27V12.actual_visible_of_coverage
#print axioms Madhyamaka.Ch27V12.visible_iff_under_coverage
#print axioms Madhyamaka.Ch27V12.missing_cause_not_actual_under_coverage
#print axioms Madhyamaka.Ch27V12.visible_monotone
#print axioms Madhyamaka.Ch27V12.sufficient_realized
#print axioms Madhyamaka.Ch27V12.necessary_realized
#print axioms Madhyamaka.Ch27V12.necessary_absent
#print axioms Madhyamaka.Ch27V12.both_cond_iff
#print axioms Madhyamaka.Ch27V12.first_no_earlier
#print axioms Madhyamaka.Ch27V12.present_no_earlier_first
#print axioms Madhyamaka.Ch27V12.trace_has_generator
#print axioms Madhyamaka.Ch27V12.trace_visible_generator
#print axioms Madhyamaka.Ch27V12.grounded_contains_seed
#print axioms Madhyamaka.Ch27V12.grounded_closed
#print axioms Madhyamaka.Ch27V12.grounded_least
#print axioms Madhyamaka.Ch27V12.grounded_seed_exists
#print axioms Madhyamaka.Ch27V12.no_ground_without_seed
#print axioms Madhyamaka.Ch27V12.grounded_monotone
#print axioms Madhyamaka.Ch27V12.clock_first
#print axioms Madhyamaka.Ch27V12.clock_new
#print axioms Madhyamaka.Ch27V12.clock_new_generated
#print axioms Madhyamaka.Ch27V12.clock_generated_ground
#print axioms Madhyamaka.Ch27V12.clock_unseen_cause
#print axioms Madhyamaka.Ch27V12.initial_window_not_global
#print axioms Madhyamaka.Ch27V12.recurrence_not_first
#print axioms Madhyamaka.Ch27V12.initial_observation_not_initial_presence
#print axioms Madhyamaka.Ch27V12.missing_cannot_distinguish
#print axioms Madhyamaka.Ch27V12.explicit_absence_not_missing
#print axioms Madhyamaka.Ch27V12.sufficient_without_realization
#print axioms Madhyamaka.Ch27V12.necessary_without_sufficiency
#print axioms Madhyamaka.Ch27V12.each_has_predecessor
#print axioms Madhyamaka.Ch27V12.cyclic_no_ground
#print axioms Madhyamaka.Ch27V12.cyclic_seed_ground
#print axioms Madhyamaka.Ch27V12.integer_every_predecessor
#print axioms Madhyamaka.Ch27V12.integer_no_minimum
#print axioms Madhyamaka.Ch27V12.integer_new_at_each_step
#print axioms Madhyamaka.Ch27V12.realized_step_allowed
#print axioms Madhyamaka.Ch27V12.realized_step_actual
#print axioms Madhyamaka.Ch27V12.allowed_not_realized
#print axioms Madhyamaka.Ch27V12.born_then_persistent
#print axioms Madhyamaka.Ch27V12.old_absent_generated
#print axioms Madhyamaka.Ch27V12.generated_record_may_be_hidden
#print axioms Madhyamaka.Ch27V12.int_first_per_label
#print axioms Madhyamaka.Ch27V12.int_label_preceded
