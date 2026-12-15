namespace Ch14V8Contact

theorem no_contact_of_two_scoped_cases
    (Contact SameCase SeparateCase : Prop)
    (cover : Contact → SameCase ∨ SeparateCase)
    (noSame : SameCase → ¬ Contact)
    (noSeparate : SeparateCase → ¬ Contact) : ¬ Contact := by
  intro contact
  cases cover contact with
  | inl h => exact (noSame h) contact
  | inr h => exact (noSeparate h) contact

-- EventHistory means a scoped occurrence, not only an ongoing action.
theorem roles_require_their_event
    (EventHistory InProgress Completed AsAgent : Prop)
    (progressNeeds : InProgress → EventHistory)
    (completionNeeds : Completed → EventHistory)
    (agentNeeds : AsAgent → EventHistory) (absent : ¬ EventHistory) :
    ¬ InProgress ∧ ¬ Completed ∧ ¬ AsAgent :=
  ⟨(fun h => absent (progressNeeds h)),
    (fun h => absent (completionNeeds h)), fun h => absent (agentNeeds h)⟩

-- Ordinary relation of two distinct modeled endpoints.
theorem distinct_can_be_related :
    false ≠ true ∧ (fun a b : Bool => a = false ∧ b = true) false true :=
  ⟨(fun h => nomatch h), rfl, rfl⟩

-- Completion needs occurrence, but not ongoing action or observation now.
theorem completion_without_ongoing_or_observed :
    ∃ (Occurred Ongoing Observed Completed : Prop),
      (Completed → Occurred) ∧ Completed ∧ ¬ Ongoing ∧ ¬ Observed :=
  ⟨True, False, False, True, (fun h => h), True.intro,
    (fun h => h), fun h => h⟩

#print axioms completion_without_ongoing_or_observed
#print axioms no_contact_of_two_scoped_cases
#print axioms roles_require_their_event
#print axioms distinct_can_be_related
end Ch14V8Contact
