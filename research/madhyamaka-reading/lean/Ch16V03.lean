namespace MMK163

abbrev State := Bool × Bool

def ExactlyOne (s : State) : Prop := s.1 ≠ s.2

def old : State := (true, false)
def next : State := (false, true)
def gap : State := (false, false)
def overlap : State := (true, true)

theorem endpoints_can_be_exclusive : ExactlyOne old ∧ ExactlyOne next :=
  ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

theorem gap_and_overlap_fail : ¬ ExactlyOne gap ∧ ¬ ExactlyOne overlap :=
  ⟨fun h => h rfl, fun h => h rfl⟩

def endpointView (_m : State) : State × State := (old, next)

theorem same_endpoints_distinct_middle :
    endpointView old = endpointView gap ∧
    ExactlyOne old ∧ ¬ ExactlyOne gap :=
  ⟨rfl, endpoints_can_be_exclusive.1, gap_and_overlap_fail.1⟩

theorem view_cannot_certify_middle
    (sound : ∀ m, endpointView m = endpointView old → ExactlyOne m) : False :=
  gap_and_overlap_fail.1 (sound gap rfl)

theorem complete_trace_requires_middle (m : State) :
    (ExactlyOne old ∧ ExactlyOne m ∧ ExactlyOne next) ↔ ExactlyOne m := by
  exact ⟨fun h => h.2.1, fun h =>
    ⟨endpoints_can_be_exclusive.1, h, endpoints_can_be_exclusive.2⟩⟩

end MMK163

#print axioms MMK163.endpoints_can_be_exclusive
#print axioms MMK163.gap_and_overlap_fail
#print axioms MMK163.same_endpoints_distinct_middle
#print axioms MMK163.view_cannot_certify_middle
#print axioms MMK163.complete_trace_requires_middle
