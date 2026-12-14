namespace Ch13V7ConditionalTransformation

inductive Form where
  | milk | curd | water

inductive Eligible : Form → Form → Bool → Prop where
  | ripen : Eligible .milk .curd true

-- This relation is an input about the history of particular tokens.
structure Input where
  token : Nat
  form : Form

def WithHistory (trace : Nat → Nat → Prop) (a b : Input) (ready : Bool) : Prop :=
  Eligible a.form b.form ready ∧ trace a.token b.token

theorem distinct_forms_with_eligibility :
    Form.milk ≠ Form.curd ∧ Eligible .milk .curd true :=
  ⟨(fun h => nomatch h), .ripen⟩

theorem mere_difference_insufficient :
    Form.water ≠ Form.curd ∧ ¬ Eligible .water .curd true :=
  ⟨(fun h => nomatch h), (fun h => nomatch h)⟩

theorem condition_needed : ¬ Eligible .milk .curd false :=
  fun h => nomatch h

theorem eligible_without_history (i j : Nat) :
    Eligible .milk .curd true ∧
      ¬ WithHistory (fun _ _ => False) ⟨i, .milk⟩ ⟨j, .curd⟩ true :=
  ⟨.ripen, (fun h => h.2)⟩

theorem distinct_tokens_with_history :
    ∃ a b : Input, a.token ≠ b.token ∧ WithHistory
      (fun i j => i = 0 ∧ j = 1) a b true :=
  ⟨⟨0, .milk⟩, ⟨1, .curd⟩, (fun h => nomatch h), .ripen, rfl, rfl⟩

-- Worlds share inputs and conditions; occurrence and audit need not agree.
structure RecordWorld where
  occurred : Prop
  verified : Prop

theorem same_eligible_case_distinct_occurrence :
    ∃ w v : RecordWorld, Eligible .milk .curd true ∧
      w.occurred ∧ ¬ v.occurred ∧ ¬ w.verified ∧ v.verified :=
  ⟨⟨True, False⟩, ⟨False, True⟩, .ripen, True.intro,
    (fun h => h), (fun h => h), True.intro⟩

theorem verified_implies_occurred_of_sound (w : RecordWorld)
    (sound : w.verified → w.occurred) (h : w.verified) : w.occurred :=
  sound h

#print axioms same_eligible_case_distinct_occurrence
#print axioms verified_implies_occurred_of_sound
#print axioms distinct_forms_with_eligibility
#print axioms mere_difference_insufficient
#print axioms condition_needed
#print axioms eligible_without_history
#print axioms distinct_tokens_with_history

end Ch13V7ConditionalTransformation
