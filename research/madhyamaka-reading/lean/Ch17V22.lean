namespace MMK17V22

def Stable (before after : Bool) : Prop := before = after
def Generated (before after : Bool) : Prop := before = false ∧ after = true

theorem stable_not_generated {a b : Bool} (h : Stable a b) : ¬ Generated a b := by
  intro g
  have e : a = b := h
  rw [g.1, g.2] at e
  cases e

theorem generated_not_stable {a b : Bool} (h : Generated a b) : ¬ Stable a b := by
  intro s
  exact stable_not_generated s h

theorem generation_then_stability : ∃ a b c : Bool, Generated a b ∧ Stable b c := by
  exact ⟨false, true, true, ⟨rfl, rfl⟩, rfl⟩

theorem same_after_different_generation :
    ∃ a b c : Bool, c = true ∧ Generated a c ∧ ¬ Generated b c := by
  exact ⟨false, true, true, rfl, ⟨rfl, rfl⟩, stable_not_generated rfl⟩

theorem after_absent_not_generated (a : Bool) : ¬ Generated a false := by
  intro h
  cases h.2

#print axioms stable_not_generated
#print axioms generated_not_stable
#print axioms generation_then_stability
#print axioms same_after_different_generation
#print axioms after_absent_not_generated

def NoGeneration (trace : Nat → Bool) : Prop :=
  ∀ n, ¬ Generated (trace n) (trace (n + 1))

theorem constant_trace_no_generation (trace : Nat → Bool)
    (h : ∀ n, trace n = trace 0) : NoGeneration trace := by
  intro n
  exact stable_not_generated ((h n).trans (h (n + 1)).symm)

theorem constant_not_presence :
    ∃ f : Nat → Bool, (∀ n, f n = f 0) ∧ f 0 = false := by
  exact ⟨fun _ => false, fun _ => rfl, rfl⟩

theorem persistent_with_new_effect :
    ∃ object effect : Nat → Bool, (∀ n, object n = true) ∧ Generated (effect 0) (effect 1) := by
  exact ⟨fun _ => true, fun n => n != 0, fun _ => rfl, ⟨rfl, rfl⟩⟩

theorem finite_orders_allow_later_change (k : Nat) :
    ∃ f : Nat → Bool, (∀ n, n ≤ k → f n = true) ∧ f (k + 1) = false := by
  refine ⟨fun n => decide (n ≤ k), ?_, ?_⟩
  · intro n hn
    simp [hn]
  · simp

def ObservedGeneration (a b : Option Bool) : Prop := a = some false ∧ b = some true

theorem missing_before_not_witness : ¬ ObservedGeneration none (some true) := by
  intro h
  cases h.1

#print axioms constant_trace_no_generation
#print axioms constant_not_presence
#print axioms persistent_with_new_effect
#print axioms finite_orders_allow_later_change
#print axioms missing_before_not_witness
end MMK17V22
