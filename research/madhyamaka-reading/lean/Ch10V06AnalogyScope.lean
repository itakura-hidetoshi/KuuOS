import Init

namespace Ch10V06AnalogyScope

-- Synthetic relations; neither textual roles nor physical contacts are identified.
def ExampleReach (a b : Bool) : Prop := a ≠ b

theorem distinctWithBothDirections :
    ∃ a b, a ≠ b ∧ ExampleReach a b ∧ ExampleReach b a := by
  have h : false ≠ true := by
    intro e
    cases e
  exact ⟨false, true, h, h, fun e => h e.symm⟩

def CarriesAt {A B : Type} (f : A → B) (R : A → A → Prop)
    (S : B → B → Prop) (a b : A) : Prop := R a b → S (f a) (f b)

theorem forwardTransfer {A B : Type} (f : A → B) (R : A → A → Prop)
    (S : B → B → Prop) (a b : A) (bridge : CarriesAt f R S a b)
    (seen : R a b) : S (f a) (f b) := bridge seen

def EmptyReach (_ _ : Bool) : Prop := False
def DirectedReach (a b : Bool) : Prop := a = false ∧ b = true
def MapPair (a : Bool) : Bool := a

theorem sameMapDifferentTargets :
    MapPair false ≠ MapPair true ∧ DirectedReach (MapPair false) (MapPair true) ∧
    ¬ EmptyReach (MapPair false) (MapPair true) := by
  refine ⟨?_, ⟨rfl, rfl⟩, fun h => h⟩
  intro e
  cases e

theorem forwardBridgeNotReverse :
    CarriesAt MapPair ExampleReach DirectedReach false true ∧
    ¬ CarriesAt MapPair ExampleReach DirectedReach true false := by
  refine ⟨fun _ => ⟨rfl, rfl⟩, ?_⟩
  intro h
  have rev : true ≠ false := by
    intro e
    cases e
  have bad : true = false := (h rev).1
  cases bad

-- The first two arguments encode presence in an allowed state.
def Present (a b endpoint : Bool) : Prop :=
  (if endpoint then b else a) = true

theorem independentPresenceDoesNotForceReach :
    Present true false false ∧ ¬ Present true false true ∧
    Present false true true ∧ ¬ Present false true false ∧
    Present true true false ∧ Present true true true ∧
    ¬ EmptyReach false true :=
  ⟨rfl, Bool.noConfusion, rfl, Bool.noConfusion, rfl, rfl, fun h => h⟩

theorem preservationDoesNotTransferAbsence :
    CarriesAt MapPair EmptyReach DirectedReach false true ∧
    ¬ EmptyReach false true ∧ DirectedReach (MapPair false) (MapPair true) :=
  ⟨fun h => False.elim h, fun h => h, rfl, rfl⟩

#print axioms preservationDoesNotTransferAbsence

#print axioms distinctWithBothDirections
#print axioms forwardTransfer
#print axioms sameMapDifferentTargets
#print axioms forwardBridgeNotReverse
#print axioms independentPresenceDoesNotForceReach

end Ch10V06AnalogyScope
