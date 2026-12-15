namespace Ch15V6

inductive View where
  | own | other | being | absence
  deriving DecidableEq

def next : View → Option View
  | .own => some .other
  | .other => some .being
  | .being => some .absence
  | .absence => none

theorem final_no_successor : next .absence = none := rfl

theorem succession_does_not_supply_warrant :
    ∃ (warrant : View → Prop) (a b : View),
      next a = some b ∧ ¬ warrant a ∧ ¬ warrant b :=
  ⟨fun _ => False, .own, .other, rfl, id, id⟩

theorem local_observation_without_global_warrant :
    ∃ (localObs globalWarrant : View → Prop) (v : View),
      localObs v ∧ ¬ globalWarrant v :=
  ⟨fun v => v = .being, fun _ => False, .being, rfl, id⟩

-- Kept-view and positive understanding are independent model predicates.
theorem restriction_does_not_give_converse :
    ∃ (kept sees : Bool → Prop),
      (∀ a, kept a → ¬ sees a) ∧
      (∃ a, kept a) ∧ (∃ a, ¬ kept a ∧ ¬ sees a) := by
  refine ⟨fun a => a = true, fun _ => False, ?_, ⟨true, rfl⟩, ?_⟩
  · intro _ _ h
    exact h
  · exact ⟨false, Bool.noConfusion, id⟩

end Ch15V6
#print axioms Ch15V6.final_no_successor
#print axioms Ch15V6.succession_does_not_supply_warrant
#print axioms Ch15V6.local_observation_without_global_warrant
#print axioms Ch15V6.restriction_does_not_give_converse
