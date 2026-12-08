import Init

namespace Madhyamaka.Ch02V03

inductive Slot where
  | watched | other

structure World where
  beforePos : Nat
  afterPos : Nat

def Goes (w : World) : Prop := w.beforePos ≠ w.afterPos

/-- A scheduled observation window does not require displacement. -/
def scheduled (s : Slot) : Prop := s = .watched

/-- This label is constituted by the event in the scheduled window. -/
def goingWindow (w : World) (s : Slot) : Prop := scheduled s ∧ Goes w

def still : World := ⟨0, 0⟩
def moving : World := ⟨0, 1⟩

theorem emptyScheduledWindow :
    scheduled .watched ∧ ¬ Goes still := by
  exact ⟨rfl, fun h => h rfl⟩

theorem motionLabelCannotBeEmpty (w : World) (s : Slot) :
    ¬ Goes w → ¬ goingWindow w s := by
  exact fun no label => no label.2

theorem dependentLabelCanStillApply :
    goingWindow moving .watched ∧ Goes moving := by
  have go : Goes moving := show 0 ≠ 1 by decide
  exact ⟨⟨rfl, go⟩, go⟩

theorem movementAloneDoesNotSelectAnySlot :
    Goes moving ∧ ¬ goingWindow moving .other := by
  exact ⟨(show 0 ≠ 1 by decide), fun h => Slot.noConfusion h.1⟩

theorem noWorldIndependentExactLabel :
    ¬ ∃ pred : Slot → Prop, ∀ w s, pred s ↔ goingWindow w s := by
  intro hp
  obtain ⟨pred, h⟩ := hp
  have p := (h moving .watched).mpr dependentLabelCanStillApply.1
  exact emptyScheduledWindow.2 ((h still .watched).mp p).2

theorem restrictedEquivalence (w : World) (s : Slot) (hs : scheduled s) :
    goingWindow w s ↔ Goes w := by
  exact ⟨And.right, fun hg => ⟨hs, hg⟩⟩

inductive Observation where
  | missing
  | sampled (before after : Nat)

def hasPositions : Observation → Bool
  | .missing => false
  | .sampled _ _ => true

/-- A missing report can coexist with displacement in the underlying world. -/
theorem missingObservationIsNotNoMovement :
    hasPositions .missing = false ∧ Goes moving := by
  refine ⟨rfl, ?_⟩
  change 0 ≠ 1
  intro h
  exact Nat.noConfusion h

/-- Two roles refer to occurrence identifiers; roles are not occurrences. -/
structure RoleUse where
  labelEvent : Nat
  predicatedEvent : Nat

def roleCount (_ : RoleUse) : Nat := 2

def oneEvent : RoleUse := ⟨7, 7⟩
def twoEvents : RoleUse := ⟨7, 8⟩

theorem oneEventCanFillBothRoles :
    ∃ e : Nat, oneEvent.labelEvent = e ∧ oneEvent.predicatedEvent = e := by
  exact ⟨7, rfl, rfl⟩

theorem sameRoleCountDoesNotDetermineEventIdentity :
    roleCount oneEvent = roleCount twoEvents ∧
      oneEvent.labelEvent = oneEvent.predicatedEvent ∧
      twoEvents.labelEvent ≠ twoEvents.predicatedEvent := by
  refine ⟨rfl, rfl, ?_⟩
  change (7 : Nat) ≠ 8
  decide

#print axioms oneEventCanFillBothRoles
#print axioms sameRoleCountDoesNotDetermineEventIdentity
#print axioms emptyScheduledWindow
#print axioms motionLabelCannotBeEmpty
#print axioms dependentLabelCanStillApply
#print axioms movementAloneDoesNotSelectAnySlot
#print axioms noWorldIndependentExactLabel
#print axioms restrictedEquivalence
#print axioms missingObservationIsNotNoMovement

end Madhyamaka.Ch02V03
