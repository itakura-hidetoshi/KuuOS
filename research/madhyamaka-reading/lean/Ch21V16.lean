namespace Ch21V16

structure Trace where
  causeTime : Nat
  effectTime : Nat
  causeId : Nat
  effectId : Nat
  reappears : Bool
  edgeWitness : Bool
  activeNow : Bool
  edgeObserved : Bool
  returnObserved : Bool

def Linked (t : Trace) : Prop := t.causeTime < t.effectTime ∧ t.edgeWitness = true
def Returns (t : Trace) : Prop := t.reappears = true

def seeded : Trace := ⟨0, 1, 0, 1, false, true, false, false, false⟩
def adjacent : Trace := ⟨0, 1, 0, 1, false, false, false, false, false⟩

def returnedUnlinked : Trace := ⟨0, 1, 0, 1, true, false, true, false, false⟩
def activeUnlinked : Trace := ⟨0, 1, 0, 1, false, false, true, false, false⟩

theorem witnessCanSurviveNonreturn : Linked seeded ∧ ¬ Returns seeded := by
  unfold Linked Returns
  decide

theorem orderAndNonreturnDoNotSupplyLink :
    adjacent.causeTime < adjacent.effectTime ∧ ¬ Returns adjacent ∧ ¬ Linked adjacent := by
  unfold Linked Returns
  decide

theorem sameVisibleShapeOppositeLink :
    seeded.causeTime = adjacent.causeTime ∧ seeded.effectTime = adjacent.effectTime ∧
    seeded.causeId = adjacent.causeId ∧ seeded.effectId = adjacent.effectId ∧
    seeded.reappears = adjacent.reappears ∧ Linked seeded ∧ ¬ Linked adjacent := by
  unfold Linked
  decide

theorem nonreturnExcludesLinkWithBridge (t : Trace)
    (bridge : Linked t → Returns t) (h : ¬ Returns t) : ¬ Linked t :=
  fun hl => h (bridge hl)

theorem modeledDistinctionCompatibleWithLink :
    seeded.causeId ≠ seeded.effectId ∧ Linked seeded := by
  unfold Linked
  decide

theorem returnDoesNotSupplyLink : Returns returnedUnlinked ∧ ¬ Linked returnedUnlinked := by
  unfold Returns Linked
  decide

theorem pastLinkAndCurrentAbilitySeparate :
    Linked seeded ∧ seeded.activeNow = false ∧
      ¬ Linked activeUnlinked ∧ activeUnlinked.activeNow = true := by
  unfold Linked
  decide

theorem noReturnObservationSameForBothStates :
    returnedUnlinked.returnObserved = false ∧ seeded.returnObserved = false ∧
      Returns returnedUnlinked ∧ ¬ Returns seeded := by
  unfold Returns
  decide

theorem noEdgeObservationSameForBothStates :
    seeded.edgeObserved = false ∧ adjacent.edgeObserved = false ∧
      Linked seeded ∧ ¬ Linked adjacent := by
  unfold Linked
  decide

#print axioms returnDoesNotSupplyLink
#print axioms pastLinkAndCurrentAbilitySeparate
#print axioms noReturnObservationSameForBothStates
#print axioms noEdgeObservationSameForBothStates
#print axioms witnessCanSurviveNonreturn
#print axioms orderAndNonreturnDoNotSupplyLink
#print axioms sameVisibleShapeOppositeLink
#print axioms nonreturnExcludesLinkWithBridge
#print axioms modeledDistinctionCompatibleWithLink

end Ch21V16
