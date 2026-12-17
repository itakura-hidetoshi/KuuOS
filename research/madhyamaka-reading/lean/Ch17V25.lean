namespace MMK17V25

structure Phase where
  retained : Bool
  priorFruit : Bool
  eligible : Bool
  trigger : Bool

def freshFruit (s : Phase) : Bool := s.eligible && s.trigger

theorem retained_after_fruit_without_repeat : ∃ s : Phase,
    s.retained = true ∧ s.priorFruit = true ∧ freshFruit s = false :=
  ⟨⟨true, true, false, true⟩, rfl, rfl, rfl⟩

theorem eligibility_alone_not_enough : ∃ s : Phase,
    s.priorFruit = true ∧ s.eligible = true ∧ freshFruit s = false :=
  ⟨⟨true, true, true, false⟩, rfl, rfl, rfl⟩

theorem preserved_eligibility_with_trigger {before after : Phase}
    (h : before.eligible = true) (keep : after.eligible = before.eligible)
    (context : after.trigger = true) : freshFruit after = true := by
  unfold freshFruit
  rw [keep, h, context]
  rfl

def visible (s : Phase) : Bool × Bool := (s.retained, s.priorFruit)

theorem same_visible_different_effect : ∃ a b : Phase,
    visible a = visible b ∧ freshFruit a = true ∧ freshFruit b = false :=
  ⟨⟨true, true, true, true⟩, ⟨true, true, false, true⟩, rfl, rfl, rfl⟩

#print axioms retained_after_fruit_without_repeat
#print axioms eligibility_alone_not_enough
#print axioms preserved_eligibility_with_trigger
#print axioms same_visible_different_effect

inductive Finding where
  | pending | blocked | verified

def reuse (used : Option Bool) : Finding :=
  match used with
  | none => .pending
  | some true => .blocked
  | some false => .verified

theorem unknown_use_not_reusable : reuse none = .pending := rfl
theorem known_use_blocks : reuse (some true) = .blocked := rfl

def repeatWitness (first second : Nat) : Prop := first ≠ second

theorem duplicate_record_not_a_second_witness (id : Nat) : ¬ repeatWitness id id := by
  intro h
  exact h rfl

#print axioms unknown_use_not_reusable
#print axioms known_use_blocks
#print axioms duplicate_record_not_a_second_witness
end MMK17V25
