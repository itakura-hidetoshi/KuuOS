namespace Ch17V29
inductive Route where
  | byConditions | withoutConditions

def admitted (c u : Prop) : Route → Prop
  | .byConditions => c
  | .withoutConditions => u

theorem exclude_both_routes {c u : Prop} (hc : ¬ c) (hu : ¬ u) :
    ¬ ∃ r, admitted c u r := by
  rintro ⟨r, h⟩
  cases r with
  | byConditions => exact hc h
  | withoutConditions => exact hu h

theorem exclusion_needs_coverage {Action c u : Prop}
    (coverage : Action → ∃ r, admitted c u r) (hc : ¬ c) (hu : ¬ u) :
    ¬ Action := fun h => exclude_both_routes hc hu (coverage h)

theorem exclude_role_for_event {Actor Event : Type}
    {present : Event → Prop} {authorOf : Actor → Event → Prop} (e : Event)
    (depends : ∀ a k, authorOf a k → present k) (blocked : ¬ present e) :
    ¬ ∃ a, authorOf a e := by
  rintro ⟨a, h⟩
  exact blocked (depends a e h)

inductive Event where
  | this | other

def bearerExists (a : Nat) : Prop := a = 7

def conditionAvailable (e : Event) : Prop := e = .this

def occurrenceRecorded (e : Event) : Prop := e = .this

def performed (e : Event) : Prop := conditionAvailable e ∧ occurrenceRecorded e

def intrinsicRoute (e : Event) (_ : Route) : Prop := e = .other

def intrinsic (e : Event) : Prop := ∃ r, intrinsicRoute e r

def intrinsicAuthor (a : Nat) (e : Event) : Prop := bearerExists a ∧ intrinsic e

theorem scoped_routes_rejected : ¬ intrinsic .this := by
  rintro ⟨r, h⟩
  exact Event.noConfusion (show Event.this = Event.other from h)

theorem same_event_performed_without_intrinsic_route :
    performed .this ∧ ¬ intrinsic .this := ⟨⟨rfl, rfl⟩, scoped_routes_rejected⟩

theorem same_bearer_without_scoped_role :
    bearerExists 7 ∧ ¬ intrinsicAuthor 7 .this :=
  ⟨rfl, fun h => scoped_routes_rejected h.2⟩

theorem other_event_not_excluded : intrinsicAuthor 7 .other :=
  ⟨rfl, .byConditions, rfl⟩

#print axioms exclude_both_routes
#print axioms exclusion_needs_coverage
#print axioms exclude_role_for_event
#print axioms scoped_routes_rejected
#print axioms same_event_performed_without_intrinsic_route
#print axioms same_bearer_without_scoped_role
#print axioms other_event_not_excluded
end Ch17V29
