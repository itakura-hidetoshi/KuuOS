/- MMK 16.8: synthetic time-indexed state model, not a proof of the verse. -/
namespace Ch16V08

def EndpointStateChange (b : Nat → Bool) (s t : Nat) : Prop :=
  s < t ∧ b s = true ∧ b t = false

theorem cannot_be_both (b : Nat → Bool) (t : Nat) :
    ¬ (b t = true ∧ b t = false) := by
  intro h
  exact Bool.noConfusion (h.1.symm.trans h.2)

theorem no_same_time_endpoint_change (b : Nat → Bool) (t : Nat) : ¬ EndpointStateChange b t t := by
  intro h
  exact Nat.lt_irrefl t h.1

theorem endpoint_change_at_distinct_times : ∃ b : Nat → Bool, EndpointStateChange b 0 1 := by
  exact ⟨fun n => n == 0, by decide, rfl, rfl⟩

theorem earlier_bound_and_later_change : ∃ b : Nat → Bool, b 0 = true ∧ EndpointStateChange b 0 1 := by
  exact ⟨fun n => n == 0, rfl, by decide, rfl, rfl⟩

theorem free_at_end_does_not_establish_change : ∃ b : Nat → Bool,
    b 1 = false ∧ ¬ EndpointStateChange b 0 1 := by
  exact ⟨fun _ => false, rfl, fun h => Bool.noConfusion h.2.1⟩

def InProgress (p : Nat → Bool) (t : Nat) : Prop := p t = true

theorem process_can_overlap_bound_state : ∃ b p : Nat → Bool,
    b 1 = true ∧ InProgress p 1 ∧ EndpointStateChange b 1 2 := by
  exact ⟨fun t => t < 2, fun t => t == 1, rfl, rfl, by decide, rfl, rfl⟩

theorem process_does_not_imply_change : ∃ b p : Nat → Bool,
    b 1 = true ∧ InProgress p 1 ∧ ¬ EndpointStateChange b 1 2 := by
  exact ⟨fun _ => true, fun t => t == 1, rfl, rfl, fun h => Bool.noConfusion h.2.2⟩

#print axioms process_can_overlap_bound_state
#print axioms process_does_not_imply_change
#print axioms cannot_be_both
#print axioms no_same_time_endpoint_change
#print axioms endpoint_change_at_distinct_times
#print axioms earlier_bound_and_later_change
#print axioms free_at_end_does_not_establish_change
end Ch16V08
