import Mathlib
namespace Madhyamaka.Ch22V14

inductive Scope where
  | beforeOrdinary | afterOrdinary | afterIndependent | laterArchive
inductive RefState where
  | secured | excluded | unexamined
inductive Reading where
  | outOfScope | unknownReference | unobserved | active | inactive | conflict
structure Snapshot where
  reference : Scope → RefState
  actualActive : Scope → Bool
  evidenceUp : Scope → Bool
  evidenceDown : Scope → Bool
  previousRecord : Bool

def assess (s : Snapshot) (q : Scope) : Reading :=
  match s.reference q with
  | .excluded => .outOfScope
  | .unexamined => .unknownReference
  | .secured =>
    match s.evidenceUp q, s.evidenceDown q with
    | true, true => .conflict
    | true, false => .active
    | false, true => .inactive
    | false, false => .unobserved

theorem excludedRoute (s : Snapshot) (q : Scope)
    (h : s.reference q = .excluded) : assess s q = .outOfScope := by
  unfold assess
  rw [h]

theorem noEvidenceIsUnobserved (s : Snapshot) (q : Scope)
    (h : s.reference q = .secured) (u : s.evidenceUp q = false)
    (d : s.evidenceDown q = false) : assess s q = .unobserved := by
  unfold assess
  rw [h, u, d]

theorem opposedReportsRetained (s : Snapshot) (q : Scope)
    (h : s.reference q = .secured) (u : s.evidenceUp q = true)
    (d : s.evidenceDown q = true) : assess s q = .conflict := by
  unfold assess
  rw [h, u, d]

theorem actualStatesExclusive (s : Snapshot) (q : Scope)
    (a : s.actualActive q = true) (b : s.actualActive q = false) : False :=
  Bool.noConfusion (a.symm.trans b)

def archived : Snapshot where
  reference := fun
    | .afterIndependent => .excluded
    | .beforeOrdinary => .secured
    | .afterOrdinary => .secured
    | .laterArchive => .secured
  actualActive := fun
    | .afterOrdinary => false
    | .afterIndependent => false
    | .beforeOrdinary => true
    | .laterArchive => true
  evidenceUp := fun
    | .afterOrdinary => false
    | .afterIndependent => false
    | .beforeOrdinary => true
    | .laterArchive => true
  evidenceDown := fun
    | .afterOrdinary => true
    | .afterIndependent => true
    | .beforeOrdinary => false
    | .laterArchive => false
  previousRecord := true

def unresolved : Snapshot := { archived with reference := fun _ => .unexamined }

theorem unexaminedIsNotExcluded :
    assess unresolved .afterIndependent = .unknownReference ∧
    assess archived .afterIndependent = .outOfScope := ⟨rfl, rfl⟩

theorem closureKeepsReference :
    archived.reference .afterOrdinary = .secured ∧
    assess archived .afterOrdinary = .inactive ∧
    assess archived .afterIndependent = .outOfScope ∧
    archived.previousRecord = true ∧ assess archived .laterArchive = .active :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

structure Run where
  label : Nat
  generation : Nat

theorem sameLabelDifferentRun :
    ∃ a b : Run, a.label = b.label ∧ a.generation ≠ b.generation :=
  ⟨⟨0, 0⟩, ⟨0, 1⟩, rfl, fun h => Nat.noConfusion h⟩

end Madhyamaka.Ch22V14

#eval Lean.versionString
#print axioms Madhyamaka.Ch22V14.excludedRoute
#print axioms Madhyamaka.Ch22V14.noEvidenceIsUnobserved
#print axioms Madhyamaka.Ch22V14.opposedReportsRetained
#print axioms Madhyamaka.Ch22V14.actualStatesExclusive
#print axioms Madhyamaka.Ch22V14.unexaminedIsNotExcluded
#print axioms Madhyamaka.Ch22V14.closureKeepsReference
#print axioms Madhyamaka.Ch22V14.sameLabelDifferentRun
