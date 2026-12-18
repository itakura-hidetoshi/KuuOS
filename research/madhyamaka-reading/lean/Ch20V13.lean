/- Ch.20 v.13: synthetic time/target model, not a proof of the verse. -/
namespace Madhyamaka.Ch20V13

structure Life where
  birth : Nat
  endExclusive : Nat

def FirstAt (x : Life) (t : Nat) : Prop := x.birth = t

def Present (x : Life) (t : Nat) : Prop := x.birth ≤ t ∧ t < x.endExclusive

def Together (x y : Life) (t : Nat) : Prop := Present x t ∧ Present y t

theorem present_requires_birth (x : Life) (t : Nat) (h : Present x t) : x.birth ≤ t := h.1

theorem old_target_not_new (x : Life) (j : Nat) (h : x.birth < j) : ¬ FirstAt x j := by
  intro first
  exact (Nat.ne_of_lt h) first

theorem future_cause_forces_future_effect (ref cause effect : Nat)
    (future : ref < cause) (prior : cause < effect) : ref < effect := Nat.lt_trans future prior

theorem future_effect_does_not_force_future_cause :
    ∃ ref cause effect : Nat, cause < effect ∧ ref < effect ∧ ¬ (ref < cause) :=
  ⟨1, 0, 2, by decide⟩

theorem born_does_not_imply_present :
    ∃ x : Life, x.birth ≤ 4 ∧ ¬ Present x 4 := by
  refine ⟨⟨0, 3⟩, ?_⟩
  unfold Present
  decide

theorem different_births_with_later_overlap :
    ∃ x y : Life, x.birth ≠ y.birth ∧ Together x y 3 := by
  refine ⟨⟨0, 5⟩, ⟨1, 5⟩, ?_⟩
  unfold Together Present
  decide

inductive Target where
  | left | right | assembly
  deriving DecidableEq

def history : Target → Life
  | .left => ⟨0, 5⟩
  | .right => ⟨1, 5⟩
  | .assembly => ⟨3, 6⟩

theorem assembly_is_new_not_inputs :
    Target.assembly ≠ Target.left ∧ Target.assembly ≠ Target.right ∧
      Together (history .left) (history .right) 3 ∧
      FirstAt (history .assembly) 3 ∧
      ¬ FirstAt (history .left) 3 ∧ ¬ FirstAt (history .right) 3 := by
  unfold Together Present FirstAt history
  decide

structure Connection where
  left : Target
  right : Target
  starts : Nat

def connectedAt (link : Connection) (t : Nat) : Prop :=
  link.starts ≤ t ∧ Together (history link.left) (history link.right) t

def link : Connection := ⟨.left, .right, 3⟩

theorem link_new_without_endpoint_rebirth :
    Together (history .left) (history .right) 2 ∧ ¬ connectedAt link 2 ∧
      connectedAt link 3 ∧ ¬ FirstAt (history .left) 3 ∧
      ¬ FirstAt (history .right) 3 := by
  unfold connectedAt link Together Present FirstAt history
  decide

def ObservedAt (target : Target) (t : Nat) : Prop :=
  target = .assembly ∧ t = 4

theorem later_observation_not_first_at_observation :
    FirstAt (history .assembly) 3 ∧ ¬ ObservedAt .assembly 3 ∧
      ObservedAt .assembly 4 ∧ Present (history .assembly) 4 ∧
      ¬ FirstAt (history .assembly) 4 := by
  unfold ObservedAt Present FirstAt history
  decide

def recordedBirth : Option Nat := none

def NoRecordedBirthAt (record : Option Nat) (t : Nat) : Prop := record ≠ some t

theorem empty_record_does_not_exclude_birth :
    NoRecordedBirthAt recordedBirth 3 ∧ FirstAt (history .assembly) 3 := by
  unfold NoRecordedBirthAt recordedBirth FirstAt history
  decide

#print axioms empty_record_does_not_exclude_birth
#print axioms present_requires_birth
#print axioms old_target_not_new
#print axioms future_cause_forces_future_effect
#print axioms future_effect_does_not_force_future_cause
#print axioms born_does_not_imply_present
#print axioms different_births_with_later_overlap
#print axioms assembly_is_new_not_inputs
#print axioms link_new_without_endpoint_rebirth
#print axioms later_observation_not_first_at_observation

end Madhyamaka.Ch20V13
