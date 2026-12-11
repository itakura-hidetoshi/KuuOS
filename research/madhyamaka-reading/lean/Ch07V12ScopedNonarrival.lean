/- Synthetic scope model for T1564 Ch. 7 v. 12, not a proof of MMK. -/
namespace Madhyamaka.Ch07V12

inductive ReachState where
  | reached | unreached | unknown
  deriving DecidableEq

def UniformOutside {X : Type} (r : X → ReachState) (e : X → Prop) : Prop :=
  ∀ x y, r x = .unreached → r y = .unreached → e x → e y

theorem transfer_within_outside {X : Type} (r : X → ReachState) (e : X → Prop)
    (h : UniformOutside r e) (x : X) (hx : r x = .unreached) (he : e x) :
    ∀ y, r y = .unreached → e y := fun y hy => h x y hx hy he

theorem global_needs_coverage {X : Type} (r : X → ReachState) (e : X → Prop)
    (h : UniformOutside r e) (x : X) (hx : r x = .unreached) (he : e x)
    (cover : ∀ y, r y = .unreached) : ∀ y, e y :=
  fun y => transfer_within_outside r e h x hx he y (cover y)

theorem contrary_effect_refutes_uniformity {X : Type}
    (r : X → ReachState) (e : X → Prop) (x y : X)
    (hx : r x = .unreached) (hy : r y = .unreached) (ex : e x) (ny : ¬ e y) :
    ¬ UniformOutside r e := fun h => ny (h x y hx hy ex)

inductive Place where
  | near | far | hidden
  deriving DecidableEq

def noBodyMotion (_ : Place) : ReachState := .unreached
def mediates (x : Place) : Prop := x = .near

theorem same_nonarrival_different_effect :
    noBodyMotion .near = noBodyMotion .far ∧ mediates .near ∧ ¬ mediates .far := by
  unfold noBodyMotion mediates
  decide

theorem mediated_fixture_blocks_transfer : ¬ UniformOutside noBodyMotion mediates :=
  contrary_effect_refutes_uniformity noBodyMotion mediates .near .far rfl rfl rfl
    (by unfold mediates; decide)

def partialReach : Place → ReachState
  | .near => .unreached
  | .far => .reached
  | .hidden => .unknown

def supported (x : Place) : Prop := partialReach x = .unreached

theorem partial_is_uniform : UniformOutside partialReach supported := by
  intro _ _ _ hy _
  exact hy

theorem coverage_is_not_automatic :
    UniformOutside partialReach supported ∧ supported .near ∧ ¬ supported .far :=
  ⟨partial_is_uniform, rfl, by unfold supported partialReach; decide⟩

theorem unknown_not_unreached : partialReach .hidden ≠ .unreached := by
  unfold partialReach
  decide

-- A mediator can refine the unreached class without denying the local effect.
def ScopedOutside {X : Type} (r : X → ReachState) (k e : X → Prop) : Prop :=
  ∀ x y, r x = .unreached → r y = .unreached → k x → k y → e x → e y

theorem scoped_law_can_hold_while_uniformity_fails :
    ScopedOutside noBodyMotion mediates mediates ∧ ¬ UniformOutside noBodyMotion mediates := by
  refine ⟨?_, mediated_fixture_blocks_transfer⟩
  intro _ _ _ _ _ hy _
  exact hy

-- Separate feasible runs need not admit one joint run.
def serves (run target : Bool) : Prop := run = target

theorem individually_possible_not_jointly :
    (∀ target, ∃ run, serves run target) ∧ ¬ (∃ run, ∀ target, serves run target) := by
  refine ⟨fun t => ⟨t, rfl⟩, ?_⟩
  rintro ⟨run, h⟩
  have bad : false = true := (h false).symm.trans (h true)
  cases bad

#print axioms transfer_within_outside
#print axioms global_needs_coverage
#print axioms contrary_effect_refutes_uniformity
#print axioms same_nonarrival_different_effect
#print axioms mediated_fixture_blocks_transfer
#print axioms partial_is_uniform
#print axioms coverage_is_not_automatic
#print axioms unknown_not_unreached

#print axioms scoped_law_can_hold_while_uniformity_fails

#print axioms individually_possible_not_jointly

end Madhyamaka.Ch07V12
