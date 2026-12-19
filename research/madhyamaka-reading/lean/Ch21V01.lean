import Mathlib

namespace KuuOS.Madhyamaka.Ch21V01

-- Synthetic scope checks, not a formalization of the historical doctrine.
theorem exclude_under_coverage {E W I : Prop}
    (coverage : E → W ∨ I) (noW : ¬ W) (noI : ¬ I) : ¬ E :=
  fun h => (coverage h).elim noW noI

structure Event where
  subject : Nat
  tick : Nat

def sameSubject (a b : Event) : Prop := a.subject = b.subject

def simultaneous (a b : Event) : Prop := a.tick = b.tick

def before (a b : Event) : Prop := a.tick < b.tick

def onset : Event := ⟨0, 0⟩
def cessation : Event := ⟨0, 1⟩
def other : Event := ⟨1, 0⟩
def unrelatedLater : Event := ⟨2, 1⟩

theorem order_without_simultaneity :
    sameSubject onset cessation ∧ before onset cessation ∧ ¬ simultaneous onset cessation :=
  ⟨rfl, Nat.zero_lt_succ 0, Nat.noConfusion⟩

theorem simultaneity_without_same_subject :
    simultaneous onset other ∧ ¬ sameSubject onset other := ⟨rfl, Nat.noConfusion⟩

theorem same_subject_does_not_imply_forward_order :
    sameSubject cessation onset ∧ ¬ before cessation onset :=
  ⟨rfl, Nat.not_lt_zero 1⟩

-- A separately specified provenance flag is not computed from the subject key.
theorem same_key_and_order_without_certified_lineage :
    ∃ linked : Bool, sameSubject onset cessation ∧ before onset cessation ∧ linked = false :=
  ⟨false, rfl, Nat.zero_lt_succ 0, rfl⟩

theorem non_simultaneity_without_same_subject :
    ¬ simultaneous onset unrelatedLater ∧ ¬ sameSubject onset unrelatedLater :=
  ⟨Nat.noConfusion, Nat.noConfusion⟩

theorem present_conditions_need_not_match :
    ∃ a b : Option Bool, a.isSome = true ∧ b.isSome = true ∧ a ≠ b :=
  ⟨some false, some true, rfl, rfl, fun h => Bool.noConfusion (Option.some.inj h)⟩

theorem time_observation_does_not_supply_independent_ground :
    ∃ Order Ground : Prop, Order ∧ ¬ Ground := ⟨True, False, True.intro, fun h => h⟩

#print axioms exclude_under_coverage
#print axioms order_without_simultaneity
#print axioms simultaneity_without_same_subject
#print axioms same_subject_does_not_imply_forward_order
#print axioms same_key_and_order_without_certified_lineage
#print axioms non_simultaneity_without_same_subject
#print axioms present_conditions_need_not_match
#print axioms time_observation_does_not_supply_independent_ground

end KuuOS.Madhyamaka.Ch21V01
