/-!
MMK / T1564 08.01: a synthetic action record, not an interpretation theorem.
The transition guard is a stipulated model boundary, not a translation of sadbhūta.
-/
namespace Madhyamaka.Ch08V01

inductive Actor where
  | first | second

structure Record where
  actor : Actor
  action : Nat
  means : Nat
  effect : Bool

def firstRecord : Record := ⟨.first, 1, 1, true⟩
def secondRecord : Record := ⟨.second, 1, 1, true⟩

theorem sameEffect : firstRecord.effect = secondRecord.effect := rfl

theorem distinctActor : firstRecord.actor ≠ secondRecord.actor := by
  intro h
  cases h

theorem effectCannotRecoverActor :
    ¬ ∃ decode : Bool → Actor, ∀ r : Record, decode r.effect = r.actor := by
  rintro ⟨decode, h⟩
  apply distinctActor
  calc
    firstRecord.actor = decode firstRecord.effect := (h firstRecord).symm
    _ = decode secondRecord.effect := congrArg decode sameEffect
    _ = secondRecord.actor := h secondRecord

structure PreState where
  present : Bool
  ready : Bool
  done : Bool

def FreshStep (s : PreState) : Prop :=
  s.present = true ∧ s.ready = true ∧ s.done = false

theorem completedBlocksFresh (s : PreState) (h : s.done = true) : ¬ FreshStep s := by
  intro step
  have bad : true = false := h.symm.trans step.2.2
  cases bad

theorem absentBlocksFresh (s : PreState) (h : s.present = false) : ¬ FreshStep s := by
  intro step
  have bad : false = true := h.symm.trans step.1
  cases bad

theorem presentAndReadyNotEnough : ¬ FreshStep ⟨true, true, true⟩ :=
  completedBlocksFresh _ rfl

theorem conventionalWitness : FreshStep ⟨true, true, false⟩ := ⟨rfl, rfl, rfl⟩

#print axioms sameEffect
#print axioms distinctActor
#print axioms effectCannotRecoverActor
#print axioms completedBlocksFresh
#print axioms absentBlocksFresh
#print axioms presentAndReadyNotEnough
#print axioms conventionalWitness
end Madhyamaka.Ch08V01
