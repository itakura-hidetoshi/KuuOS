import Mathlib

/-! Synthetic interval model, not a proof of MMK 7.27. -/
namespace Madhyamaka.Ch07V28

def PresentAt (a : Nat → Bool) (t : Nat) : Prop := a t = true

def Stays (a : Nat → Bool) (t : Nat) : Prop :=
  PresentAt a t ∧ a (t + 1) = true

def Ends (a : Nat → Bool) (t : Nat) : Prop :=
  PresentAt a t ∧ a (t + 1) = false

theorem same_interval_exclusion {a : Nat → Bool} {t : Nat}
    (s : Stays a t) (e : Ends a t) : False :=
  Bool.noConfusion (s.2.symm.trans e.2)

theorem verified_source_absence_blocks_end {a : Nat → Bool} {t : Nat}
    (n : ¬ PresentAt a t) : ¬ Ends a t := fun e => n e.1

theorem no_end_from_two_branches_requires_bridge {a : Nat → Bool} {t : Nat}
    (casesInScope : Stays a t ∨ ¬ Stays a t)
    (bridge : ¬ Stays a t → ¬ PresentAt a t) : ¬ Ends a t := by
  intro e
  cases casesInScope with
  | inl h => exact same_interval_exclusion h e
  | inr h => exact verified_source_absence_blocks_end (bridge h) e

def pulse (n t : Nat) : Bool := decide (t < n)

theorem nonstay_can_have_source_and_end :
    ¬ Stays (pulse 1) 0 ∧ PresentAt (pulse 1) 0 ∧ Ends (pulse 1) 0 := by
  have e : Ends (pulse 1) 0 := ⟨rfl, rfl⟩
  exact ⟨fun s => same_interval_exclusion s e, e.1, e⟩

theorem earlier_stay_and_later_end : Stays (pulse 2) 0 ∧ Ends (pulse 2) 1 :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

theorem nonstay_alone_does_not_supply_end :
    ¬ Stays (fun _ => false) 0 ∧ ¬ Ends (fun _ => false) 0 := by
  have n : ¬ PresentAt (fun _ => false) 0 := fun h => Bool.noConfusion h
  exact ⟨fun s => n s.1, verified_source_absence_blocks_end n⟩

#print axioms same_interval_exclusion
#print axioms verified_source_absence_blocks_end
#print axioms no_end_from_two_branches_requires_bridge
#print axioms nonstay_can_have_source_and_end
#print axioms earlier_stay_and_later_end
#print axioms nonstay_alone_does_not_supply_end

end Madhyamaka.Ch07V28
