import Init

namespace Madhyamaka.Ch02V01

structure Route where
  start : Nat
  middle : Nat
  finish : Nat

def endpoints (r : Route) : Nat × Nat := (r.start, r.finish)
def positionChanged (r : Route) : Prop := r.start ≠ r.finish

def upper : Route := ⟨0, 1, 3⟩
def lower : Route := ⟨0, 2, 3⟩

theorem endpointsDoNotDetermineRoute :
    endpoints upper = endpoints lower ∧ upper ≠ lower := by
  refine ⟨rfl, ?_⟩
  intro h
  have hm : 1 = 2 := congrArg Route.middle h
  exact (show 1 ≠ 2 by decide) hm

theorem equalObservationCanExhibitChange :
    endpoints upper = endpoints lower ∧ positionChanged upper ∧ positionChanged lower := by
  exact ⟨rfl, (show 0 ≠ 3 by decide), (show 0 ≠ 3 by decide)⟩

theorem endpointsAndMiddleDetermineRoute (r s : Route)
    (he : endpoints r = endpoints s) (hm : r.middle = s.middle) : r = s := by
  cases r with
  | mk a b c =>
    cases s with
    | mk d e f =>
      have ha : a = d := congrArg Prod.fst he
      have hc : c = f := congrArg Prod.snd he
      change b = e at hm
      subst d
      subst e
      subst f
      rfl

def edges (r : Route) : List (Nat × Nat) := [(r.start, r.middle), (r.middle, r.finish)]

inductive Cut where
  | before | within | after

def split (r : Route) : Cut → List (Nat × Nat) × List (Nat × Nat)
  | .before => ([], edges r)
  | .within => ([(r.start, r.middle)], [(r.middle, r.finish)])
  | .after => (edges r, [])

theorem joinSplit (r : Route) (c : Cut) :
    (split r c).1 ++ (split r c).2 = edges r := by
  cases c <;> rfl

theorem withinIffBothNonempty (r : Route) (c : Cut) :
    c = .within ↔ (split r c).1 ≠ [] ∧ (split r c).2 ≠ [] := by
  cases c with
  | before =>
    exact ⟨fun h => Cut.noConfusion h, fun h => False.elim (h.1 rfl)⟩
  | within =>
    constructor
    · intro _
      constructor
      · intro h
        exact (show 1 ≠ 0 by decide) (congrArg List.length h)
      · intro h
        exact (show 1 ≠ 0 by decide) (congrArg List.length h)
    · intro _
      rfl
  | after =>
    exact ⟨fun h => Cut.noConfusion h, fun h => False.elim (h.2 rfl)⟩

theorem sameRouteDoesNotDetermineCut :
    (split upper .before).1 ≠ (split upper .within).1 := by
  decide

def returning : Route := ⟨0, 1, 0⟩
def idle : Route := ⟨0, 0, 0⟩

theorem equalEndpointsDoNotExcludeIntermediateChange :
    endpoints returning = endpoints idle ∧
    returning.start = returning.finish ∧
    returning.start ≠ returning.middle ∧ idle.start = idle.middle := by
  exact ⟨rfl, rfl, (show 0 ≠ 1 by decide), rfl⟩

structure TimedTrace where
  planned : Route
  atStart : Nat
  atCut : Nat
  atNext : Nat
  atEnd : Nat

def traceView (t : TimedTrace) : Route × (Nat × Nat × Nat) :=
  (t.planned, t.atStart, t.atCut, t.atEnd)

def nextMove (t : TimedTrace) : Prop := t.atCut ≠ t.atNext

def moving : TimedTrace := ⟨⟨0, 1, 2⟩, 0, 1, 2, 2⟩
def waiting : TimedTrace := ⟨⟨0, 1, 2⟩, 0, 1, 1, 2⟩

theorem sameViewCanDifferOnNextMove :
    traceView moving = traceView waiting ∧ nextMove moving ∧ ¬ nextMove waiting := by
  exact ⟨rfl, (show 1 ≠ 2 by decide), fun h => h rfl⟩

theorem noViewOnlyNextMoveClassifier :
    ¬ ∃ classify : Route × (Nat × Nat × Nat) → Prop,
      ∀ t : TimedTrace, classify (traceView t) ↔ nextMove t := by
  intro h
  obtain ⟨classify, h⟩ := h
  obtain ⟨hv, hy, hn⟩ := sameViewCanDifferOnNextMove
  have hc := (h moving).mpr hy
  rw [hv] at hc
  exact hn ((h waiting).mp hc)

#print axioms sameViewCanDifferOnNextMove
#print axioms noViewOnlyNextMoveClassifier

#print axioms equalEndpointsDoNotExcludeIntermediateChange
#print axioms endpointsDoNotDetermineRoute
#print axioms equalObservationCanExhibitChange
#print axioms endpointsAndMiddleDetermineRoute
#print axioms joinSplit
#print axioms withinIffBothNonempty
#print axioms sameRouteDoesNotDetermineCut

end Madhyamaka.Ch02V01
