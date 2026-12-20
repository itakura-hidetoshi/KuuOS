namespace Ch21V18

structure Handoff where
  finish : Nat
  start : Nat
  former : Nat
  latter : Nat
  witnessed : Bool
  formerVersion : Nat
  latterVersion : Nat
  conditionRemains : Bool

def Linked (x : Handoff) : Prop := x.former = x.latter ∧ x.witnessed = true

def delayed : Handoff := ⟨1, 3, 0, 0, true, 4, 5, true⟩
def delayedBare : Handoff := ⟨1, 3, 0, 0, false, 4, 5, false⟩
def adjacent : Handoff := ⟨2, 2, 0, 0, true, 4, 5, true⟩
def foreign : Handoff := ⟨2, 2, 0, 1, true, 4, 5, true⟩
def concurrent : Handoff := ⟨3, 2, 0, 1, false, 4, 5, false⟩

theorem endedButLinked : delayed.finish < delayed.start ∧ Linked delayed := by
  unfold Linked
  decide

theorem sameDelayDifferentLink :
    delayed.finish = delayedBare.finish ∧ delayed.start = delayedBare.start ∧
      Linked delayed ∧ ¬ Linked delayedBare := by
  unfold Linked
  decide

theorem sameBoundaryDifferentSubjects :
    adjacent.finish = adjacent.start ∧ foreign.finish = foreign.start ∧
      Linked adjacent ∧ ¬ Linked foreign := by
  unfold Linked
  decide

theorem overlapCanHaveDifferentSubjects :
    concurrent.start < concurrent.finish ∧ concurrent.former ≠ concurrent.latter := by decide

theorem endedExcludesLinkUnderAvailability (x : Handoff)
    (ended : x.finish < x.start) (requires : Linked x → x.start ≤ x.finish) : ¬ Linked x :=
  fun hx => Nat.not_le_of_gt ended (requires hx)

theorem overlapConflictsWithScopedExclusion (x : Handoff)
    (overlap : x.start < x.finish) (same : x.former = x.latter)
    (excludes : x.former = x.latter → x.finish ≤ x.start) : False :=
  Nat.not_le_of_gt overlap (excludes same)

def sameSystemOverlap : Handoff := ⟨3, 2, 0, 0, true, 4, 5, true⟩

theorem sameLineageNotSameVersion :
    Linked delayed ∧ delayed.formerVersion ≠ delayed.latterVersion := by
  unfold Linked
  decide

theorem sameSystemCanOverlapWithoutExclusion :
    sameSystemOverlap.former = sameSystemOverlap.latter ∧
      sameSystemOverlap.start < sameSystemOverlap.finish ∧ Linked sameSystemOverlap := by
  unfold Linked
  decide

theorem sameEndDifferentResidualCondition :
    delayed.finish = delayedBare.finish ∧ delayed.conditionRemains = true ∧
      delayedBare.conditionRemains = false := by decide

inductive Verdict where
  | accepted | hold | rejected
  deriving DecidableEq

def classify (x : Handoff) : Verdict :=
  if x.former ≠ x.latter then .rejected
  else if x.witnessed then .accepted else .hold

theorem missingWitnessIsHold :
    delayedBare.former = delayedBare.latter ∧ classify delayedBare = .hold := by decide

theorem mismatchRejectsOnlyScopedLink :
    classify foreign = .rejected ∧ ¬ Linked foreign := by
  unfold Linked
  decide

#print axioms endedButLinked
#print axioms sameDelayDifferentLink
#print axioms sameBoundaryDifferentSubjects
#print axioms overlapCanHaveDifferentSubjects
#print axioms endedExcludesLinkUnderAvailability
#print axioms overlapConflictsWithScopedExclusion
#print axioms sameLineageNotSameVersion
#print axioms sameSystemCanOverlapWithoutExclusion
#print axioms sameEndDifferentResidualCondition
#print axioms missingWitnessIsHold
#print axioms mismatchRejectsOnlyScopedLink

end Ch21V18
