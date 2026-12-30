import Lean
namespace Madhyamaka.Ch24V23

def next (p h g e : Bool) : Bool := ((p && h) || g) && !e
def Death (p q : Bool) : Prop := p = true ∧ q = false
def Birth (p q : Bool) : Prop := p = false ∧ q = true
instance (p q : Bool) : Decidable (Death p q) := inferInstanceAs (Decidable (p = true ∧ q = false))
instance (p q : Bool) : Decidable (Birth p q) := inferInstanceAs (Decidable (p = false ∧ q = true))
def Invariant (f : Nat → Bool) : Prop := ∀ n, f (n+1) = f n
def NoBirth (f : Nat → Bool) : Prop := ∀ n, ¬ Birth (f n) (f (n+1))
def NoDeath (f : Nat → Bool) : Prop := ∀ n, ¬ Death (f n) (f (n+1))
def Absent (f : Nat → Bool) : Prop := ∀ n, f n = false
def StableAbsent (f : Nat → Bool) (n : Nat) : Prop := ∀ k, f (n+k) = false
def NoBirthFrom (f : Nat → Bool) (n : Nat) : Prop :=
  ∀ k, ¬ Birth (f (n+k)) (f (n+k+1))

theorem death_iff (p h g e : Bool) :
    Death p (next p h g e) ↔ p = true ∧ (e = true ∨ (h = false ∧ g = false)) := by
  cases p <;> cases h <;> cases g <;> cases e <;> decide

theorem birth_iff (p h g e : Bool) :
    Birth p (next p h g e) ↔ p = false ∧ g = true ∧ e = false := by
  cases p <;> cases h <;> cases g <;> cases e <;> decide

theorem erase_clears (p h g : Bool) : next p h g true = false := by
  cases p <;> cases h <;> cases g <;> decide

theorem withdraw_hold_and_generation (p : Bool) : next p false false false = false := by
  cases p <;> decide

theorem withdraw_generation_held : next true true false false = true := by decide
theorem withdraw_hold_generated : next true false true false = true := by decide
theorem absence_no_generation (h e : Bool) : next false h false e = false := by
  cases h <;> cases e <;> decide
theorem erase_not_permanent : next (next true true true true) false true false = true := by decide
theorem no_generation_does_not_erase : ¬ Death true (next true true false false) := by decide
theorem absence_not_death : ¬ Death false false := by decide
theorem death_not_birth (p q : Bool) : Death p q → ¬ Birth p q := by
  cases p <;> cases q <;> decide

theorem no_birth_from_false (p q : Bool) (hp : p = false) (hn : ¬ Birth p q) : q = false := by
  cases q
  · rfl
  · exact False.elim (hn ⟨hp, rfl⟩)

theorem no_death_from_true (p q : Bool) (hp : p = true) (hn : ¬ Death p q) : q = true := by
  cases q
  · exact False.elim (hn ⟨hp, rfl⟩)
  · rfl

theorem invariant_no_death (f : Nat → Bool) (h : Invariant f) : NoDeath f := by
  intro n hd
  have he := h n
  rw [hd.1, hd.2] at he
  contradiction

theorem invariant_no_birth (f : Nat → Bool) (h : Invariant f) : NoBirth f := by
  intro n hb
  have he := h n
  rw [hb.1, hb.2] at he
  contradiction

theorem invariant_iff_no_events (f : Nat → Bool) : Invariant f ↔ NoBirth f ∧ NoDeath f := by
  constructor
  · intro h
    exact ⟨invariant_no_birth f h, invariant_no_death f h⟩
  · intro ⟨hb, hd⟩ n
    cases hp : f n
    · exact no_birth_from_false (f n) (f (n+1)) hp (hb n)
    · exact no_death_from_true (f n) (f (n+1)) hp (hd n)

theorem no_death_not_invariant :
    NoDeath (fun n => decide (0 < n)) ∧ ¬ Invariant (fun n => decide (0 < n)) := by
  constructor
  · intro n hd
    cases n with
    | zero => exact (by decide : ¬ Death false true) hd
    | succ k => simp [Death] at hd
  · intro h
    exact (by decide : (true : Bool) ≠ false) (h 0)

theorem invariant_const (f : Nat → Bool) (h : Invariant f) (n : Nat) : f n = f 0 := by
  induction n with
  | zero => rfl
  | succ k ih => exact (h k).trans ih

theorem stable_absent_iff (f : Nat → Bool) (n : Nat) :
    StableAbsent f n ↔ f n = false ∧ NoBirthFrom f n := by
  constructor
  · intro h
    refine ⟨h 0, ?_⟩
    intro k hb
    have hz := h (k+1)
    rw [Nat.add_succ] at hz
    exact Bool.noConfusion (hb.2.symm.trans hz)
  · intro ⟨h0, hb⟩ k
    induction k with
    | zero => exact h0
    | succ k ih => exact no_birth_from_false _ _ ih (hb k)

theorem absent_iff (f : Nat → Bool) : Absent f ↔ f 0 = false ∧ NoBirth f := by
  simpa [Absent, StableAbsent, NoBirthFrom, NoBirth] using stable_absent_iff f 0

def delayed (N n : Nat) : Bool := decide (N < n)

theorem delayed_prefix (N n : Nat) (h : n ≤ N) : delayed N n = false := by
  simp [delayed, Nat.not_lt.mpr h]
theorem delayed_reappears (N : Nat) : delayed N (N+1) = true := by
  simp [delayed]
theorem delayed_not_absent (N : Nat) : ¬ Absent (delayed N) := by
  intro h
  exact Bool.noConfusion ((delayed_reappears N).symm.trans (h (N+1)))

def PrefixEqual (N : Nat) (f g : Nat → Bool) : Prop := ∀ n, n ≤ N → f n = g n

theorem finite_prefix_counterexample (N : Nat) :
    ∃ f g : Nat → Bool, PrefixEqual N f g ∧ Absent f ∧ ¬ Absent g := by
  refine ⟨fun _ => false, delayed N, ?_, ?_, delayed_not_absent N⟩
  · intro n h
    exact (delayed_prefix N n h).symm
  · intro n
    rfl

theorem no_prefix_only_decider (N : Nat) (d : (Nat → Bool) → Prop)
    (h : ∀ f g, PrefixEqual N f g → (d f ↔ d g))
    (correct : ∀ f, d f ↔ Absent f) : False := by
  obtain ⟨f,g,he,hf,hg⟩ := finite_prefix_counterexample N
  exact hg ((correct g).mp ((h f g he).mp ((correct f).mpr hf)))

def cycle (n : Nat) : Bool := decide (n % 2 = 0)
theorem cycle_death : Death (cycle 0) (cycle 1) := by decide
theorem cycle_rebirth : Birth (cycle 1) (cycle 2) := by decide
theorem death_not_stable : ¬ StableAbsent cycle 1 := by
  intro h
  exact (by decide : cycle 2 ≠ false) (h 1)

def report (visible p : Bool) : Option Bool := if visible then some p else none
theorem missing_not_negative : report false true ≠ some false := by decide
theorem missing_not_positive : report false false ≠ some true := by decide
theorem missing_same : report false true = report false false := by decide
theorem report_death_reflects (v w p q : Bool)
    (hp : report v p = some true) (hq : report w q = some false) : Death p q := by
  cases v <;> cases w <;> cases p <;> cases q <;> simp_all [report, Death]
theorem report_death_visible (p q : Bool) (h : Death p q) :
    report true p = some true ∧ report true q = some false := by
  exact ⟨congrArg some h.1, congrArg some h.2⟩

def apparent (visible p : Bool) : Bool := visible && p
theorem stopped_report_not_death : Death (apparent true true) (apparent false true) ∧ ¬ Death true true := by decide

def load (p concern : Bool) : Bool := p && concern
theorem concern_cessation_not_object_death : Death (load true true) (load true false) ∧ ¬ Death true true := by decide
theorem object_death_not_load_death : Death true false ∧ ¬ Death (load true false) (load false false) := by decide

def controlled (p h g available selected : Bool) : Bool := next p h g (available && selected)
theorem available_not_executed : controlled true true false true false = true := by decide
theorem selected_not_available : controlled true true false false true = true := by decide
theorem actual_erase_death : Death true (controlled true true false true true) := by decide

def support (a b : Bool) : Bool := a || b
theorem redundant_withdraw_not_loss : support false true = true := by decide
theorem joint_withdraw_loss : Death (support true true) (support false false) := by decide
theorem unsupported_not_observed_false : report false (support false false) ≠ some false := by decide

def total (a b : Bool) : Bool := a || b
theorem same_total_hides_death :
    total true false = total false true ∧ Death true false := by decide

theorem bridge_excludes_death {S : Type} (essential : S → Prop) (trace : S → Nat → Bool)
    (bridge : ∀ s, essential s → Invariant (trace s)) (s : S) (h : essential s) : NoDeath (trace s) :=
  invariant_no_death _ (bridge s h)

theorem suffix_no_generation (f h g e : Nat → Bool) (n : Nat)
    (dyn : ∀ t, f (t+1) = next (f t) (h t) (g t) (e t))
    (a : f n = false) (ng : ∀ k, g (n+k) = false) : StableAbsent f n := by
  intro k
  induction k with
  | zero => exact a
  | succ k ih =>
    rw [Nat.add_succ, dyn, ih, ng k]
    exact absence_no_generation _ _


theorem permanent_death_iff (f : Nat → Bool) (n : Nat) :
    (Death (f n) (f (n+1)) ∧ NoBirthFrom f (n+1)) ↔
      (f n = true ∧ StableAbsent f (n+1)) := by
  constructor
  · intro ⟨hd, hn⟩
    exact ⟨hd.1, (stable_absent_iff f (n+1)).mpr ⟨hd.2, hn⟩⟩
  · intro ⟨hp, hs⟩
    obtain ⟨hz, hn⟩ := (stable_absent_iff f (n+1)).mp hs
    exact ⟨⟨hp, hz⟩, hn⟩

theorem erase_masks_generation : next false false true true = false := by decide

theorem no_generation_not_necessary_for_absent : next false false true true = false ∧ true ≠ false := by decide

def ConstWhilePresent (f : Nat → Bool) (measure : Nat → Nat) : Prop :=
  ∀ i j, f i = true → f j = true → measure i = measure j

theorem property_constant_not_persistence :
    ConstWhilePresent cycle (fun _ => 7) ∧ Death (cycle 0) (cycle 1) := by
  exact ⟨fun _ _ _ _ => rfl, cycle_death⟩

theorem rejecting_essential_not_guaranteeing_death :
    (¬ (False : Prop)) ∧ NoDeath (fun _ => true) := by
  exact ⟨id, fun _ hd => Bool.noConfusion hd.2⟩

theorem absent_suffix_under_absorption (f : Nat → Bool) (n : Nat)
    (h : ∀ t, f t = false → f (t+1) = false) (hn : f n = false) : StableAbsent f n := by
  intro k
  induction k with
  | zero => exact hn
  | succ k ih =>
    rw [Nat.add_succ]
    exact h _ ih

theorem no_death_from_present (f : Nat → Bool) (n : Nat)
    (h : ∀ k, ¬ Death (f (n+k)) (f (n+k+1))) (hp : f n = true) :
    ∀ k, f (n+k) = true := by
  intro k
  induction k with
  | zero => exact hp
  | succ k ih =>
    exact no_death_from_true _ _ ih (h k)

theorem bridge_converse_countermodel :
    ∃ (essential : Bool → Prop) (trace : Bool → Nat → Bool),
      (∀ s, essential s → Invariant (trace s)) ∧
      (∃ s, ¬ essential s ∧ NoDeath (trace s)) := by
  refine ⟨fun b => b = true, fun _ _ => true, ?_, ?_⟩
  · intro s _ n
    rfl
  · exact ⟨false, by decide, fun _ hd => Bool.noConfusion hd.2⟩

theorem no_report_decoder :
    ¬ ∃ d : Option Bool → Bool, ∀ v p, d (report v p) = p := by
  intro ⟨d, h⟩
  exact Bool.noConfusion ((h false true).symm.trans (h false false))

theorem erasing_once_does_not_imply_no_birth :
    ∃ h g e : Nat → Bool, ∃ f : Nat → Bool,
      (∀ n, f (n+1) = next (f n) (h n) (g n) (e n)) ∧
      Death (f 0) (f 1) ∧ Birth (f 1) (f 2) := by
  refine ⟨fun _ => false, fun n => decide (0 < n), fun n => decide (n = 0),
    fun n => decide (n ≠ 1), ?_, by decide, by decide⟩
  intro n
  cases n with
  | zero => rfl
  | succ k => simp [next]

#eval Lean.versionString
#print axioms death_iff
#print axioms birth_iff
#print axioms erase_clears
#print axioms withdraw_hold_and_generation
#print axioms withdraw_generation_held
#print axioms withdraw_hold_generated
#print axioms absence_no_generation
#print axioms erase_not_permanent
#print axioms no_generation_does_not_erase
#print axioms absence_not_death
#print axioms death_not_birth
#print axioms no_birth_from_false
#print axioms no_death_from_true
#print axioms invariant_no_death
#print axioms invariant_no_birth
#print axioms invariant_iff_no_events
#print axioms no_death_not_invariant
#print axioms invariant_const
#print axioms stable_absent_iff
#print axioms absent_iff
#print axioms delayed_prefix
#print axioms delayed_reappears
#print axioms delayed_not_absent
#print axioms finite_prefix_counterexample
#print axioms no_prefix_only_decider
#print axioms cycle_death
#print axioms cycle_rebirth
#print axioms death_not_stable
#print axioms missing_not_negative
#print axioms missing_not_positive
#print axioms missing_same
#print axioms report_death_reflects
#print axioms report_death_visible
#print axioms stopped_report_not_death
#print axioms concern_cessation_not_object_death
#print axioms object_death_not_load_death
#print axioms available_not_executed
#print axioms selected_not_available
#print axioms actual_erase_death
#print axioms redundant_withdraw_not_loss
#print axioms joint_withdraw_loss
#print axioms unsupported_not_observed_false
#print axioms same_total_hides_death
#print axioms bridge_excludes_death
#print axioms suffix_no_generation
#print axioms permanent_death_iff
#print axioms erase_masks_generation
#print axioms no_generation_not_necessary_for_absent
#print axioms property_constant_not_persistence
#print axioms rejecting_essential_not_guaranteeing_death
#print axioms absent_suffix_under_absorption
#print axioms no_death_from_present
#print axioms bridge_converse_countermodel
#print axioms no_report_decoder
#print axioms erasing_once_does_not_imply_no_birth
end Madhyamaka.Ch24V23
