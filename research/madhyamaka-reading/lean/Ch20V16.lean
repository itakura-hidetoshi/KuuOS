-- MMK 20.16: synthetic target-specific capacity, not the proof of the verse.
namespace MMK.Ch20V16

inductive Fruit where | a | b

structure Trace where
  contained : Fruit → Bool
  prior : Fruit → Bool
  capacity : Fruit → Bool
  trigger : Bool

def newFruit (s : Trace) (x : Fruit) : Bool :=
  !s.prior x && s.capacity x && s.trigger

def empty (_ : Fruit) : Bool := false
def onlyA : Fruit → Bool | .a => true | .b => false
def onlyB : Fruit → Bool | .a => false | .b => true

def capable : Trace := ⟨empty, empty, onlyA, true⟩
def incapable : Trace := ⟨empty, empty, empty, true⟩
def dormant : Trace := ⟨empty, empty, onlyA, false⟩
def otherPrior : Trace := ⟨empty, onlyB, onlyA, true⟩

theorem equalAbsenceDifferentOutcome :
    capable.prior .a = false ∧ incapable.prior .a = false ∧
    newFruit capable .a = true ∧ newFruit incapable .a = false := ⟨rfl, rfl, rfl, rfl⟩

theorem capacityIsNotActivation : dormant.capacity .a = true ∧
    dormant.prior .a = false ∧ newFruit dormant .a = false := ⟨rfl, rfl, rfl⟩

theorem existingOtherDoesNotBlock : otherPrior.prior .b = true ∧
    otherPrior.prior .a = false ∧ newFruit otherPrior .a = true := ⟨rfl, rfl, rfl⟩

theorem samePriorBlocksNovelty (s : Trace) (x : Fruit) (h : s.prior x = true) :
    newFruit s x = false := by
  exact (congrArg (fun b => !b && s.capacity x && s.trigger) h).trans rfl

theorem blockedUnderBridge (s : Trace) (x : Fruit)
    (bridge : s.capacity x = true → s.prior x = true) : newFruit s x = false := by
  cases h : s.capacity x with
  | false =>
    exact (congrArg (fun b => !s.prior x && b && s.trigger) h).trans
      (by cases s.prior x <;> rfl)
  | true => exact samePriorBlocksNovelty s x (bridge h)

theorem absenceDoesNotSupplyBridge :
    ¬ (capable.capacity .a = true → capable.prior .a = true) := by
  intro h
  have bad : false = true := h rfl
  cases bad

theorem absentInsideCanExistElsewhere :
    otherPrior.contained .b = false ∧ otherPrior.prior .b = true := ⟨rfl, rfl⟩

theorem equalContainmentDoesNotFixPrior :
    capable.contained .b = otherPrior.contained .b ∧
    capable.prior .b = false ∧ otherPrior.prior .b = true := ⟨rfl, rfl, rfl⟩

theorem matchingPriorStillNeedsTarget :
    otherPrior.prior .b = true ∧ newFruit otherPrior .b = false := ⟨rfl, rfl⟩

#print axioms equalAbsenceDifferentOutcome
#print axioms capacityIsNotActivation
#print axioms existingOtherDoesNotBlock
#print axioms samePriorBlocksNovelty
#print axioms blockedUnderBridge
#print axioms absenceDoesNotSupplyBridge
#print axioms absentInsideCanExistElsewhere
#print axioms equalContainmentDoesNotFixPrior
#print axioms matchingPriorStillNeedsTarget
end MMK.Ch20V16
