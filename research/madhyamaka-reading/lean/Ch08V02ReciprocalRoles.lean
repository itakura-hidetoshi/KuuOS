/-!
MMK / T1564 08.02: projections of a scoped evidence relation.
An unrecorded edge is not a claim of real-world nonoccurrence.
-/
namespace Madhyamaka.Ch08V02

abbrev Trace := Bool → Bool → Bool

def actorSeen (t : Trace) (a : Bool) : Bool := t a false || t a true
def workSeen (t : Trace) (w : Bool) : Bool := t false w || t true w

def exposure (t : Trace) : Bool × Bool × Bool × Bool :=
  (actorSeen t false, actorSeen t true, workSeen t false, workSeen t true)

def parallel : Trace := fun a w => a == w
def crossed : Trace := fun a w => !(a == w)

theorem linkedHasBothProjections (t : Trace) (a w : Bool)
    (h : t a w = true) : actorSeen t a = true ∧ workSeen t w = true := by
  cases a <;> cases w <;> simp [actorSeen, workSeen, h]

theorem sameExposure : exposure parallel = exposure crossed := rfl

theorem differentPair : parallel false false ≠ crossed false false := by
  intro h
  cases h

theorem bothSeenWithoutLink :
    actorSeen crossed false = true ∧ workSeen crossed false = true ∧
      crossed false false = false := ⟨rfl, rfl, rfl⟩

theorem noRecoveryOfPair :
    ¬ ∃ recover : (Bool × Bool × Bool × Bool) → Bool,
      ∀ t : Trace, recover (exposure t) = t false false := by
  rintro ⟨recover, ok⟩
  apply differentPair
  calc
    parallel false false = recover (exposure parallel) := (ok parallel).symm
    _ = recover (exposure crossed) := congrArg recover sameExposure
    _ = crossed false false := ok crossed

#print axioms linkedHasBothProjections
#print axioms sameExposure
#print axioms differentPair
#print axioms bothSeenWithoutLink
#print axioms noRecoveryOfPair
end Madhyamaka.Ch08V02
