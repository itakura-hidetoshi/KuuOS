namespace Ch12V2

structure Stage where
  label : Nat
  time : Nat

def Dep (earlier later : Stage) : Prop := earlier.time < later.time

def Independent (later : Stage) : Prop := ∀ earlier, ¬ Dep earlier later

theorem selfUnderIndependenceRefuted (self : Stage → Prop)
    (requires : ∀ t, self t → Independent t)
    (earlier later : Stage) (edge : Dep earlier later) : ¬ self later :=
  fun h => requires later h earlier edge

def priorStage : Stage := ⟨9, 0⟩
def nextStage : Stage := ⟨9, 1⟩

theorem labelShared : priorStage.label = nextStage.label := rfl

theorem stagesDistinct : priorStage ≠ nextStage := by
  intro h
  have t := congrArg Stage.time h
  change (0 : Nat) = 1 at t
  cases t

theorem sameLabelWithDependence :
    priorStage.label = nextStage.label ∧ priorStage ≠ nextStage ∧
    Dep priorStage nextStage ∧ ¬ Independent nextStage := by
  have h : Dep priorStage nextStage := by
    change (0 : Nat) < 1
    decide
  exact ⟨labelShared, stagesDistinct, h, fun indep => indep priorStage h⟩

#print axioms selfUnderIndependenceRefuted
#print axioms labelShared
#print axioms stagesDistinct
#print axioms sameLabelWithDependence

end Ch12V2
