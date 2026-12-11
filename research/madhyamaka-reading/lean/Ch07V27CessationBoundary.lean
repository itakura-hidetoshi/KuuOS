import Mathlib

/-! Synthetic, episode-scoped transition model. Not a proof of MMK 7.26. -/
namespace Madhyamaka.Ch07V27

def EndsAt (active : Nat → Bool) (t : Nat) : Prop :=
  active t = true ∧ active (t + 1) = false

def AbsentThrough (active : Nat → Bool) (t : Nat) : Prop :=
  ∀ s ≤ t, active s = false

theorem ends_requires_source {active : Nat → Bool} {t : Nat}
    (h : EndsAt active t) : active t = true := h.1

theorem absent_through_blocks_end {active : Nat → Bool} {t : Nat}
    (h : AbsentThrough active t) : ¬ EndsAt active t := by
  intro e
  exact Bool.noConfusion (e.1.symm.trans (h t (Nat.le_refl t)))

theorem ended_and_no_restart_blocks_another_end {active : Nat → Bool}
    {u t : Nat} (h : EndsAt active u) (hut : u < t)
    (stable : ∀ s, u + 1 ≤ s → active s = active (u + 1)) : ¬ EndsAt active t := by
  intro later
  have off : active t = false := (stable t hut).trans h.2
  exact Bool.noConfusion (later.1.symm.trans off)

def pulse (n : Nat) (t : Nat) : Bool := decide (t < n)

theorem same_snapshot_distinct_histories :
    pulse 1 1 = (fun _ : Nat => false) 1 ∧
      EndsAt (pulse 1) 0 ∧ ¬ EndsAt (fun _ => false) 0 := by
  refine ⟨rfl, ⟨rfl, rfl⟩, ?_⟩
  exact absent_through_blocks_end (fun _ _ => rfl)

def InProgress (start finish t : Nat) : Prop := start ≤ t ∧ t < finish

theorem progress_before_end_can_overlap_unfinished :
    InProgress 0 2 0 ∧ (¬ EndsAt (pulse 2) 0) ∧ EndsAt (pulse 2) 1 := by
  refine ⟨⟨Nat.le_refl 0, by decide⟩, ?_, ⟨rfl, rfl⟩⟩
  intro h
  exact Bool.noConfusion h.2

def EpisodeActive (episode : Bool) (t : Nat) : Bool :=
  if episode then decide (t = 2) else decide (t = 0)

theorem same_target_distinct_episodes_can_end :
    EndsAt (EpisodeActive false) 0 ∧ EndsAt (EpisodeActive true) 2 :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

def StaysAt (active : Nat → Bool) (t : Nat) : Prop :=
  active t = true ∧ active (t + 1) = true

theorem absence_of_stay_does_not_supply_end :
    ¬ StaysAt (fun _ => false) 0 ∧ ¬ EndsAt (fun _ => false) 0 := by
  constructor
  · intro h
    exact Bool.noConfusion h.1
  · exact absent_through_blocks_end (fun _ _ => rfl)

#print axioms ends_requires_source
#print axioms absent_through_blocks_end
#print axioms ended_and_no_restart_blocks_another_end
#print axioms same_snapshot_distinct_histories
#print axioms progress_before_end_can_overlap_unfinished
#print axioms same_target_distinct_episodes_can_end
#print axioms absence_of_stay_does_not_supply_end

end Madhyamaka.Ch07V27
