/- MMK 3.4: designation and prior explanatory evidence in a toy model. -/
set_option autoImplicit false
set_option warningAsError true

namespace Madhyamaka.Ch03V04

structure Frame where
  organ : Bool
  capacity : Bool
  facing : Bool
  clear : Bool

def sees (f : Frame) : Prop :=
  f.organ = true ∧ f.capacity = true ∧ f.facing = true ∧ f.clear = true

def namedSeen (f : Frame) : Prop := sees f

def clearFrame : Frame := ⟨true, true, true, true⟩
def awayFrame : Frame := ⟨true, true, false, true⟩
def blockedFrame : Frame := ⟨true, true, true, false⟩

theorem same_capacity_two_outcomes :
    clearFrame.organ = awayFrame.organ ∧
    clearFrame.capacity = awayFrame.capacity ∧
    sees clearFrame ∧ ¬ sees awayFrame := by
  exact ⟨rfl, rfl, ⟨rfl, rfl, rfl, rfl⟩, fun h => by cases h.2.2.1⟩

theorem facing_not_sufficient :
    blockedFrame.facing = true ∧ ¬ sees blockedFrame := by
  exact ⟨rfl, fun h => by cases h.2.2.2⟩

theorem capacity_with_no_current_name :
    awayFrame.capacity = true ∧ ¬ namedSeen awayFrame := by
  exact ⟨rfl, fun h => by cases h.2.2.1⟩

theorem designation_tracks_occurrence (f : Frame) : namedSeen f ↔ sees f :=
  Iff.rfl

-- A flag represents an independent candidate prior witness, not causation.
structure History where
  current : Frame
  priorSupport : Bool

def historicalName (h : History) : Prop := namedSeen h.current

theorem same_name_different_prior :
    ∃ a b : History, a.current = b.current ∧ historicalName a ∧
      historicalName b ∧ a.priorSupport = true ∧ b.priorSupport = false :=
  ⟨⟨clearFrame, true⟩, ⟨clearFrame, false⟩,
    rfl, ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩, rfl, rfl⟩

-- In this strict temporal model, a report acquired at or after an event
-- cannot be strictly prior to that same event.
theorem post_event_report_not_prior {event report : Nat}
    (h : event ≤ report) : ¬ report < event := Nat.not_lt_of_ge h

theorem earlier_observation_not_excluded :
    ∃ earlier later : Nat, earlier < later :=
  ⟨0, 1, Nat.zero_lt_succ _⟩

#print axioms same_capacity_two_outcomes
#print axioms facing_not_sufficient
#print axioms capacity_with_no_current_name
#print axioms designation_tracks_occurrence
#print axioms same_name_different_prior
#print axioms post_event_report_not_prior
#print axioms earlier_observation_not_excluded
#eval "EOF Ch03V04"

end Madhyamaka.Ch03V04
