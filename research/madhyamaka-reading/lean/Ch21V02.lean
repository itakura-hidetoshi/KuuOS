import Mathlib

namespace KuuOS.Madhyamaka.Ch21V02

-- Synthetic premises, not a formalization of the historical doctrine.
theorem no_destruction_without_matched_formation {X : Type} {F D : X → Prop}
    (bridge : ∀ x, D x → F x) (x : X) (noFormation : ¬ F x) : ¬ D x :=
  fun h => noFormation (bridge x h)

-- The strict order is additional to the matching relation.
theorem no_destruction_without_prior_formation {X : Type} {F D : X → Nat → Prop}
    (bridge : ∀ x t, D x t → ∃ u, u < t ∧ F x u)
    (x : X) (t : Nat) (noPrior : ¬ ∃ u, u < t ∧ F x u) : ¬ D x t :=
  fun h => noPrior (bridge x t h)

def formed (x : Bool) (t : Nat) : Prop := x = true ∧ t = 0

def destroyed (x : Bool) (t : Nat) : Prop := x = true ∧ t = 1

def observedFormation (_ : Bool) (_ : Nat) : Prop := False

theorem past_formation_without_present_formation :
    formed true 0 ∧ destroyed true 1 ∧ ¬ formed true 1 :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, fun h => Nat.noConfusion h.2⟩

theorem formation_not_sufficient_at_arbitrary_later_time :
    formed true 0 ∧ 0 < (2 : Nat) ∧ ¬ destroyed true 2 :=
  ⟨⟨rfl, rfl⟩, Nat.zero_lt_succ 1, fun h =>
    Nat.noConfusion h.2 (fun h' => Nat.noConfusion h')⟩

theorem other_subject_not_a_witness :
    formed true 0 ∧ ¬ (∃ u, u < 1 ∧ formed false u) :=
  ⟨⟨rfl, rfl⟩, fun ⟨_, _, h, _⟩ => Bool.noConfusion h⟩

theorem missed_observation_does_not_cancel_formation :
    formed true 0 ∧ destroyed true 1 ∧ ¬ observedFormation true 0 :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, fun h => h⟩

theorem matching_key_and_order_need_not_certify_link :
    ∃ linked : Bool, formed true 0 ∧ destroyed true 1 ∧ 0 < (1 : Nat) ∧ linked = false :=
  ⟨false, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, Nat.zero_lt_succ 0, rfl⟩

#print axioms matching_key_and_order_need_not_certify_link
#print axioms no_destruction_without_matched_formation
#print axioms no_destruction_without_prior_formation
#print axioms past_formation_without_present_formation
#print axioms formation_not_sufficient_at_arbitrary_later_time
#print axioms other_subject_not_a_witness
#print axioms missed_observation_does_not_cancel_formation

end KuuOS.Madhyamaka.Ch21V02
