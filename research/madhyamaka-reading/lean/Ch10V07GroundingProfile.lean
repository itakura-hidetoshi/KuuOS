/- Synthetic comparison for MMK 10.7; not a proof of the verse. -/
namespace Ch10V07GroundingProfile

inductive PairMode where
  | standalone
  | shared

def available (m : PairMode) (sharedOn : Bool) : Bool :=
  match m with
  | .standalone => true
  | .shared => sharedOn

-- Activation alone is not a witnessed link.
def Reached (m : PairMode) (sharedOn delivery : Bool) : Prop :=
  available m sharedOn = true ∧ delivery = true

-- Preserve the availability profile under the same identified switch states.
structure ProfileBridge (origin target : PairMode) where
  preserve : ∀ s : Bool, available origin s = available target s

theorem reached_transport {origin target : PairMode} (b : ProfileBridge origin target)
    {s d : Bool} (h : Reached origin s d) : Reached target s d :=
  ⟨(b.preserve s).symm.trans h.1, h.2⟩

theorem live_results_agree (d : Bool) :
    Reached .standalone true d ↔ Reached .shared true d := by
  rfl

theorem no_standalone_shared_bridge :
    ¬ Nonempty (ProfileBridge .standalone .shared) := by
  rintro ⟨b⟩
  have h : true = false := b.preserve false
  cases h

theorem target_reached_directly : Reached .shared true true :=
  ⟨rfl, rfl⟩

theorem shared_activation_not_delivery : ¬ Reached .shared true false := by
  intro h
  cases h.2

theorem matching_live_link_without_bridge :
    Reached .standalone true true ∧ Reached .shared true true ∧
      ¬ Nonempty (ProfileBridge .standalone .shared) :=
  ⟨⟨rfl, rfl⟩, target_reached_directly, no_standalone_shared_bridge⟩

#print axioms reached_transport
#print axioms live_results_agree
#print axioms no_standalone_shared_bridge
#print axioms target_reached_directly
#print axioms shared_activation_not_delivery
#print axioms matching_live_link_without_bridge

end Ch10V07GroundingProfile
