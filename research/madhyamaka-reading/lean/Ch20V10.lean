namespace Ch20V10

-- Synthetic timing model, not a theory of causation.
def Active (ends atTime : Nat) : Prop := atTime < ends

def DirectAt (ends atTime : Nat) (signal : Bool) : Prop :=
  Active ends atTime ∧ signal = true

def Relay (send handoff finish ends : Nat) : Prop :=
  DirectAt ends send true ∧ send < handoff ∧ handoff < finish

def FirstProduction (firstAt : Nat → Nat) (target atTime : Nat) : Prop :=
  atTime = firstAt target

def births (target : Nat) : Nat := if target = 0 then 1 else 3

theorem ended_excludes_direct (ends atTime : Nat) (signal : Bool) (h : ends ≤ atTime) :
    ¬ DirectAt ends atTime signal := fun d => Nat.not_lt_of_ge h d.1

theorem active_does_not_force_action : Active 2 0 ∧ ¬ DirectAt 2 0 false :=
  ⟨(show 0 < 2 by decide), fun d => Bool.noConfusion d.2⟩

theorem relay_without_current_direct : Relay 0 1 3 2 ∧ ¬ DirectAt 2 3 true := by
  exact ⟨⟨⟨(show 0 < 2 by decide), rfl⟩, by decide, by decide⟩,
    ended_excludes_direct 2 3 true (by decide)⟩

theorem no_second_first_production (firstAt : Nat → Nat) (target atTime : Nat)
    (h : firstAt target < atTime) : ¬ FirstProduction firstAt target atTime := by
  intro first
  exact Nat.ne_of_lt h first.symm

theorem new_later_target_not_excluded :
    ¬ FirstProduction births 0 3 ∧ FirstProduction births 1 3 :=
  ⟨no_second_first_production births 0 3 (show 1 < 3 by decide), rfl⟩

structure Establishment where
  time : Nat

structure Observation where
  time : Nat

def CouldSee (born : Establishment) (observed : Observation) : Prop :=
  born.time ≤ observed.time

theorem observed_time_does_not_recover_birth :
    CouldSee ⟨1⟩ ⟨3⟩ ∧ CouldSee ⟨3⟩ ⟨3⟩ ∧ (1 : Nat) ≠ 3 := by
  unfold CouldSee
  decide

#print axioms active_does_not_force_action
#print axioms ended_excludes_direct
#print axioms relay_without_current_direct
#print axioms no_second_first_production
#print axioms new_later_target_not_excluded
#print axioms observed_time_does_not_recover_birth
end Ch20V10
