namespace Madhyamaka.Ch17V14

inductive Sphere where
  | desire | form | formless | fourth

inductive Evaluation where
  | wholesome | unwholesome | neutral

structure Trace where
  origin : Nat
  sphere : Sphere
  evaluation : Evaluation
  actPresent : Bool
  carrierPresent : Bool
  settled : Bool
  enabled : Bool

def Eligible (x : Trace) (target : Nat) : Prop :=
  x.origin = target ∧ x.carrierPresent = true ∧ x.settled = false ∧ x.enabled = true

def pending : Trace := ⟨7, .desire, .neutral, false, true, false, true⟩

theorem eligibility_without_original :
    pending.actPresent = false ∧ Eligible pending 7 :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem settlement_blocks (x : Trace) (target : Nat) (e : x.settled = true) :
    ¬ Eligible x target := by
  intro live
  cases e.symm.trans live.2.2.1

theorem carrier_can_remain_after_settlement :
    ∃ x : Trace, x.carrierPresent = true ∧ x.settled = true ∧ ¬ Eligible x 7 := by
  let x : Trace := { pending with settled := true }
  exact ⟨x, rfl, rfl, settlement_blocks x 7 rfl⟩

theorem wrong_origin_blocks (x : Trace) (target : Nat) (e : x.origin ≠ target) :
    ¬ Eligible x target := fun live => e live.1

theorem condition_missing_blocks (x : Trace) (target : Nat) (e : x.enabled = false) :
    ¬ Eligible x target := by
  intro live
  cases e.symm.trans live.2.2.2

theorem neutral_in_each_sphere (s : Sphere) :
    ∃ x : Trace, x.sphere = s ∧ x.evaluation = .neutral :=
  ⟨{ pending with sphere := s }, rfl, rfl⟩

def IsMediator (x : Trace) : Prop := x.evaluation = .neutral

theorem mediator_is_neutral (x : Trace) (isMediator : IsMediator x) :
    x.evaluation = .neutral := isMediator

inductive Exercise (target : Nat) : Trace → Trace → Prop where
  | occur {x : Trace} : Eligible x target → Exercise target x { x with settled := true }

def ObservedExercise (next : Option Trace) (target : Nat) (x : Trace) : Prop :=
  ∃ y : Trace, next = some y ∧ Exercise target x y

theorem possible_without_actual :
    Eligible pending 7 ∧ ¬ ObservedExercise none 7 pending := by
  refine ⟨eligibility_without_original.2, ?_⟩
  rintro ⟨y, recorded, _⟩
  cases recorded

theorem exercise_blocks_repeat {target : Nat} {x y : Trace}
    (e : Exercise target x y) : ¬ Eligible y target := by
  cases e
  exact settlement_blocks _ _ rfl

#print axioms mediator_is_neutral
#print axioms possible_without_actual
#print axioms exercise_blocks_repeat
#print axioms eligibility_without_original
#print axioms settlement_blocks
#print axioms carrier_can_remain_after_settlement
#print axioms wrong_origin_blocks
#print axioms condition_missing_blocks
#print axioms neutral_in_each_sphere

end Madhyamaka.Ch17V14
