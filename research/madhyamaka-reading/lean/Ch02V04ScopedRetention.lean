import Init

namespace Madhyamaka.Ch02V04

inductive Scenario where
  | moving | stopped

def Goes : Scenario → Prop
  | .moving => True
  | .stopped => False

/-- Two proposals for what a fixed use of the phrase might presuppose. -/
def dependent (w : Scenario) : Prop := Goes w
def autonomous (_ : Scenario) : Prop := True

def atBoth (Label : Scenario → Prop) : Prop :=
  Label .moving ∧ Label .stopped

theorem sameLocalAffirmation :
    (dependent .moving ∧ Goes .moving) ∧ (autonomous .moving ∧ Goes .moving) :=
  ⟨⟨True.intro, True.intro⟩, ⟨True.intro, True.intro⟩⟩

theorem oppositeRetention :
    ¬ atBoth dependent ∧ atBoth autonomous :=
  ⟨fun h => h.2, ⟨True.intro, True.intro⟩⟩

theorem transportRequiresPremise (Label : Scenario → Prop)
    (localLabel : Label .moving) (retain : Label .moving → Label .stopped) :
    Label .stopped ∧ ¬ Goes .stopped :=
  ⟨retain localLabel, fun no => no⟩

theorem dependentRetentionFails :
    ¬ (dependent .moving → dependent .stopped) :=
  fun h => h True.intro

theorem checkedDependencyRulesOutRetention (Label : Scenario → Prop)
    (localLabel : Label .moving) (bound : ∀ w, Label w → Goes w) :
    ¬ (Label .moving → Label .stopped) :=
  fun keep => bound .stopped (keep localLabel)

inductive Scope where
  | original | other

/-- Same printed token does not imply the same scoped assertion. -/
def token (_ : Scope) : Nat := 17

def retainedInScope (scope : Scope) (w : Scenario) : Prop :=
  scope = .original ∧ dependent w

theorem sameTokenCannotRestoreScopedStatus :
    token .original = token .other ∧
      retainedInScope .original .moving ∧
      ¬ retainedInScope .original .stopped ∧
      ¬ retainedInScope .other .moving := by
  exact ⟨rfl, ⟨rfl, True.intro⟩, fun h => h.2,
    fun h => Scope.noConfusion h.1⟩

/-- Even an autonomous label carries no guarantee of future action. -/
theorem autonomousLabelDoesNotAct :
    autonomous .stopped ∧ ¬ Goes .stopped :=
  ⟨True.intro, fun h => h⟩

#print axioms sameTokenCannotRestoreScopedStatus
#print axioms autonomousLabelDoesNotAct
#print axioms sameLocalAffirmation
#print axioms oppositeRetention
#print axioms transportRequiresPremise
#print axioms dependentRetentionFails
#print axioms checkedDependencyRulesOutRetention

end Madhyamaka.Ch02V04
