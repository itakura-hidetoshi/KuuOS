import Lean

namespace Madhyamaka.Ch02V25

structure Frame where
  moverRole : Prop
  movement : Prop
  destinationRole : Prop
  placeExists : Prop

-- This is a weak condition on admissible descriptions, not a causal law.
def Supported (f : Frame) : Prop :=
  (f.moverRole ↔ f.movement) ∧
    (f.destinationRole → f.moverRole ∧ f.movement)

theorem destination_needs_roles {f : Frame} (h : Supported f)
    (hd : f.destinationRole) : f.moverRole ∧ f.movement := h.2 hd

theorem roles_with_destination :
    ∃ f : Frame, Supported f ∧ f.moverRole ∧ f.movement ∧ f.destinationRole := by
  exact ⟨⟨True, True, True, True⟩, ⟨Iff.rfl, fun _ => ⟨True.intro, True.intro⟩⟩,
    True.intro, True.intro, True.intro⟩

theorem roles_without_destination :
    ∃ f : Frame, Supported f ∧ f.moverRole ∧ f.movement ∧ (¬ f.destinationRole) := by
  exact ⟨⟨True, True, False, True⟩, ⟨Iff.rfl, False.elim⟩,
    True.intro, True.intro, id⟩

theorem place_without_roles :
    ∃ f : Frame, Supported f ∧ f.placeExists ∧
      (¬ f.moverRole) ∧ (¬ f.movement) ∧ (¬ f.destinationRole) := by
  exact ⟨⟨False, False, False, True⟩, ⟨Iff.rfl, False.elim⟩, True.intro, id, id, id⟩

theorem contextual_evidence_yields_destination
    {f : Frame} {ContextEvidence : Prop} (ev : ContextEvidence)
    (hr : f.moverRole) (hm : f.movement)
    (licensed : ContextEvidence → f.moverRole → f.movement → f.destinationRole) :
    f.destinationRole := licensed ev hr hm

-- A separate model of modal and historical destination descriptions.
structure TravelFrame where
  physicalPlace : Prop
  intendedTarget : Prop
  personRouteFits : Prop
  currentlyMoving : Prop
  arrived : Prop

def beforeTravel : TravelFrame := ⟨True, True, True, False, False⟩

def blockedRoute : TravelFrame := ⟨True, True, False, False, False⟩

theorem reachable_before_moving :
    beforeTravel.personRouteFits ∧ (¬ beforeTravel.currentlyMoving) ∧
      (¬ beforeTravel.arrived) := ⟨True.intro, id, id⟩

theorem same_aim_different_reachability :
    (beforeTravel.physicalPlace ↔ blockedRoute.physicalPlace) ∧
      (beforeTravel.intendedTarget ↔ blockedRoute.intendedTarget) ∧
      beforeTravel.personRouteFits ∧ (¬ blockedRoute.personRouteFits) :=
  ⟨Iff.rfl, Iff.rfl, True.intro, id⟩

end Madhyamaka.Ch02V25

#print axioms Madhyamaka.Ch02V25.destination_needs_roles
#print axioms Madhyamaka.Ch02V25.roles_with_destination
#print axioms Madhyamaka.Ch02V25.roles_without_destination
#print axioms Madhyamaka.Ch02V25.place_without_roles
#print axioms Madhyamaka.Ch02V25.contextual_evidence_yields_destination
#print axioms Madhyamaka.Ch02V25.reachable_before_moving
#print axioms Madhyamaka.Ch02V25.same_aim_different_reachability
