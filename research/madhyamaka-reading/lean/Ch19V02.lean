import Mathlib

namespace KuuOS.Madhyamaka.Ch19V02

inductive Time where
  | earlier | later

structure World where
  present : Time → Bool
  historical : Bool

def delayed : World := ⟨fun t => match t with | .earlier => false | .later => true, true⟩
def empty : World := ⟨fun _ => false, false⟩
def presentAt (w : World) (t : Time) : Prop := w.present t = true
def nowhere (w : World) : Prop := ∀ t, ¬ presentAt w t

def observe (w : World) (t : Time) (covered : Bool) : Option Bool :=
  if covered then some (w.present t) else none

theorem absenceInPastNotAbsenceEverywhere :
    ¬ presentAt delayed .earlier ∧ ¬ nowhere delayed := by
  refine ⟨?_, ?_⟩
  · intro h; cases h
  · intro h; exact h .later rfl

theorem delayedDependenceWithoutEarlierPresence :
    delayed.historical = true ∧ ¬ presentAt delayed .earlier ∧ presentAt delayed .later := by
  refine ⟨rfl, ?_, rfl⟩
  intro h; cases h

theorem bridgeIsAdditional (w : World)
    (bridge : w.historical = true → presentAt w .earlier)
    (absent : ¬ presentAt w .earlier) : w.historical ≠ true :=
  fun h => absent (bridge h)

theorem unknownCompatibleWithPresenceAndAbsence :
    observe delayed .later false = observe empty .later false ∧
      presentAt delayed .later ∧ ¬ presentAt empty .later := by
  refine ⟨rfl, rfl, ?_⟩
  intro h; cases h

theorem scopedAbsenceIsNotUnknown :
    observe delayed .earlier true = some false ∧ observe delayed .earlier false = none :=
  ⟨rfl, rfl⟩

/-- The same presence trace need not settle historical dependence. -/
def independentLater : World := ⟨delayed.present, false⟩

theorem samePresenceDifferentDependence :
    (∀ t, observe delayed t true = observe independentLater t true) ∧
      delayed.historical ≠ independentLater.historical := by
  refine ⟨fun _ => rfl, ?_⟩
  intro h; cases h

theorem earlierAbsenceDoesNotDecideLaterPresence :
    observe delayed .earlier true = observe empty .earlier true ∧
      presentAt delayed .later ∧ ¬ presentAt empty .later := by
  refine ⟨rfl, rfl, ?_⟩
  intro h; cases h

/-- The source exists only in the earlier slot in the delayed example. -/
def sourceAt (t : Time) : Prop := t = .earlier
def coPresent (w : World) (t : Time) : Prop := sourceAt t ∧ presentAt w t

theorem delayedNeverCoPresent : delayed.historical = true ∧ ∀ t, ¬ coPresent delayed t := by
  refine ⟨rfl, ?_⟩
  intro t h
  rcases h with ⟨ht, hp⟩
  cases ht
  cases hp

theorem coPresenceWithoutDependence :
    (∃ t, coPresent ⟨fun _ => true, false⟩ t) ∧
      (World.mk (fun _ => true) false).historical ≠ true := by
  refine ⟨⟨.earlier, rfl, rfl⟩, ?_⟩
  intro h; cases h

end KuuOS.Madhyamaka.Ch19V02

#print axioms KuuOS.Madhyamaka.Ch19V02.absenceInPastNotAbsenceEverywhere
#print axioms KuuOS.Madhyamaka.Ch19V02.delayedDependenceWithoutEarlierPresence
#print axioms KuuOS.Madhyamaka.Ch19V02.bridgeIsAdditional
#print axioms KuuOS.Madhyamaka.Ch19V02.unknownCompatibleWithPresenceAndAbsence
#print axioms KuuOS.Madhyamaka.Ch19V02.scopedAbsenceIsNotUnknown
#print axioms KuuOS.Madhyamaka.Ch19V02.samePresenceDifferentDependence
#print axioms KuuOS.Madhyamaka.Ch19V02.earlierAbsenceDoesNotDecideLaterPresence
#print axioms KuuOS.Madhyamaka.Ch19V02.delayedNeverCoPresent
#print axioms KuuOS.Madhyamaka.Ch19V02.coPresenceWithoutDependence
