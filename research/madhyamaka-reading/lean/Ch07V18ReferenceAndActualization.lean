/- Synthetic reference and first realization, not a theory of time. -/
namespace Ch07V18

inductive Phase where
  | before | after

structure Plan where
  named : Bool
  completion : Bool

def actual (p : Plan) (t : Phase) : Bool :=
  match t with
  | .before => false
  | .after => p.completion

def First (before after : Bool) : Prop := before = false ∧ after = true

theorem reference_before_realization :
    ∃ p : Plan, p.named = true ∧ actual p .before = false :=
  ⟨⟨true, true⟩, rfl, rfl⟩

theorem reference_leaves_realization_open :
    ∃ p q : Plan, p.named = true ∧ p.named = q.named ∧
      actual p .before = actual q .before ∧
      actual p .after = true ∧ actual q .after = false :=
  ⟨⟨true, true⟩, ⟨true, false⟩, rfl, rfl, rfl, rfl, rfl⟩

theorem future_truth_not_present_truth :
    ∃ p : Plan, actual p .after = true ∧ actual p .before = false :=
  ⟨⟨true, true⟩, rfl, rfl⟩

theorem first_realization_possible : ∃ p : Plan,
    First (actual p .before) (actual p .after) :=
  ⟨⟨true, true⟩, rfl, rfl⟩

theorem indexed_completion_is_needed (p : Plan)
    (h : First (actual p .before) (actual p .after)) : p.completion = true :=
  h.2

theorem already_actual_excludes_same_first (b : Bool) : ¬ First true b := by
  intro h
  cases h.1

theorem next_phase_alone_does_not_decide_first :
    First false true ∧ ¬ First true true :=
  ⟨⟨rfl, rfl⟩, already_actual_excludes_same_first true⟩

end Ch07V18

#print axioms Ch07V18.reference_before_realization
#print axioms Ch07V18.reference_leaves_realization_open
#print axioms Ch07V18.future_truth_not_present_truth
#print axioms Ch07V18.first_realization_possible
#print axioms Ch07V18.indexed_completion_is_needed
#print axioms Ch07V18.already_actual_excludes_same_first
#print axioms Ch07V18.next_phase_alone_does_not_decide_first
