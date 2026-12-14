import Lean

namespace Madhyamaka.Ch11V3

-- Only an evidence-record model; events of birth or death are not modeled.
structure Report where
  tick : Nat
  subject : Nat
  key : Nat
  cites : Option Nat

def Earlier (a b : Report) : Prop := a.tick < b.tick

def Linked (a b : Report) : Prop :=
  a.subject = b.subject ∧ b.cites = some a.key

def a : Report := ⟨0, 7, 41, none⟩
def linkedLater : Report := ⟨1, 7, 42, some 41⟩
def otherLater : Report := ⟨1, 8, 42, some 41⟩
def wrongReference : Report := ⟨1, 7, 42, some 40⟩
def sameTime : Report := ⟨0, 7, 42, some 41⟩

theorem earlierWithLink : Earlier a linkedLater ∧ Linked a linkedLater := by
  exact ⟨by change 0 < 1; decide, ⟨rfl, rfl⟩⟩

theorem earlierWithOtherSubject : Earlier a otherLater ∧ ¬ Linked a otherLater := by
  refine ⟨by change 0 < 1; decide, ?_⟩
  intro h
  have bad : (7 : Nat) ≠ 8 := by decide
  exact bad h.1

theorem earlierSameSubjectWrongReference :
    Earlier a wrongReference ∧ a.subject = wrongReference.subject ∧
      ¬ Linked a wrongReference := by
  refine ⟨by change 0 < 1; decide, rfl, ?_⟩
  intro h
  have bad : (some (40 : Nat)) ≠ some 41 := by decide
  exact bad h.2

theorem linkWithoutEarlier : Linked a sameTime ∧ ¬ Earlier a sameTime := by
  exact ⟨⟨rfl, rfl⟩, by change ¬ (0 < 0); decide⟩

#print axioms earlierWithLink
#print axioms earlierWithOtherSubject
#print axioms earlierSameSubjectWrongReference
#print axioms linkWithoutEarlier

end Madhyamaka.Ch11V3
