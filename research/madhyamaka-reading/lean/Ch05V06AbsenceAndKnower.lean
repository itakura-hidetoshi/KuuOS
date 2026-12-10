namespace Madhyamaka.Ch05V06

structure Trace where
  earlier : Prop
  current : Prop

def Ceased (t : Trace) : Prop := t.earlier ∧ ¬ t.current
def AbsentAtBoth (t : Trace) : Prop := ¬ t.earlier ∧ ¬ t.current

theorem ceasedRequiresPrior (t : Trace) (h : Ceased t) : t.earlier := h.1

theorem noPriorExcludesCessation (t : Trace) (h : ¬ t.earlier) : ¬ Ceased t :=
  fun c => h c.1

def lost : Trace := ⟨True, False⟩
def neverInWindow : Trace := ⟨False, False⟩
def present : Trace := ⟨True, True⟩

theorem sameNowDifferentPast :
    ¬ lost.current ∧ ¬ neverInWindow.current ∧ Ceased lost ∧ AbsentAtBoth neverInWindow :=
  ⟨fun h => h, fun h => h, ⟨True.intro, fun h => h⟩, ⟨fun h => h, fun h => h⟩⟩

def MissingCompatible (_ : Prop) : Prop := True

theorem missingCompatibleWithPresenceAndAbsence :
    MissingCompatible present.current ∧ MissingCompatible lost.current ∧
      present.current ∧ ¬ lost.current :=
  ⟨True.intro, True.intro, True.intro, fun h => h⟩

structure CauseReport where
  trace : Trace
  selfBreak : Prop
  otherBreak : Prop

def selfCase : CauseReport := ⟨lost, True, False⟩
def otherCase : CauseReport := ⟨lost, False, True⟩

theorem sameEndpointsDoNotChooseCause :
    selfCase.trace = otherCase.trace ∧ Ceased selfCase.trace ∧
      selfCase.selfBreak ∧ ¬ otherCase.selfBreak ∧ otherCase.otherBreak :=
  ⟨rfl, ⟨True.intro, fun h => h⟩, True.intro, fun h => h, True.intro⟩

structure Judgment where
  objectPresent : Prop
  warrantedAbsence : Prop
  conventionalObserver : Prop
  independentKnower : Prop
  absenceAsEntity : Prop

def boundedJudgment : Judgment := ⟨False, True, True, False, False⟩

theorem justifiedNegativeDoesNotRequirePositiveObject :
    boundedJudgment.warrantedAbsence ∧ ¬ boundedJudgment.objectPresent :=
  ⟨True.intro, fun h => h⟩

theorem justifiedNegativeDoesNotRequireAnAbsenceEntity :
    boundedJudgment.warrantedAbsence ∧ ¬ boundedJudgment.absenceAsEntity :=
  ⟨True.intro, fun h => h⟩

theorem conventionalObserverWithoutIndependentKnower :
    boundedJudgment.conventionalObserver ∧ ¬ boundedJudgment.independentKnower :=
  ⟨True.intro, fun h => h⟩

theorem excludeRoleOnlyWithScopedBridge {P N K : Prop}
    (cover : K → P ∨ N) (noP : ¬ P) (noN : ¬ N) : ¬ K := by
  intro k
  cases cover k with
  | inl p => exact noP p
  | inr n => exact noN n

theorem excludingClassificationsAloneDoesNotExcludeRole :
    let positive := False
    let negative := False
    let knower := True
    ¬ positive ∧ ¬ negative ∧ knower :=
  ⟨fun h => h, fun h => h, True.intro⟩

structure AbsenceEvidence {I : Type} (presentAt : I → Prop) (i : I) where
  refutation : ¬ presentAt i

theorem indexedEvidenceRefutesItsOwnTarget {I : Type} {presentAt : I → Prop} {i : I}
    (e : AbsenceEvidence presentAt i) : ¬ presentAt i := e.refutation

def presentIn (i : Bool) : Prop := i = true

theorem negativeAtOneScopeIsNotNegativeAtAnother :
    Nonempty (AbsenceEvidence presentIn false) ∧ presentIn true :=
  ⟨⟨⟨fun h => Bool.noConfusion h⟩⟩, rfl⟩

theorem excludedDomainDoesNotExcludeAllObservers {I : Type}
    (d p n k : I → Prop) (i : I) (hi : d i)
    (bridge : ∀ j, d j → k j → p j ∨ n j)
    (noP : ∀ j, d j → ¬ p j) (noN : ∀ j, d j → ¬ n j) : ¬ k i :=
  excludeRoleOnlyWithScopedBridge (bridge i hi) (noP i hi) (noN i hi)

-- P and N are classifications. If N is literally Not P, the premises cannot both hold.
theorem literalNegationIsNotIndependentClassification (P : Prop)
    (noP : ¬ P) (noNotP : ¬ ¬ P) : False := noNotP noP

theorem twoClassificationsCanFailWithoutDenyingLogicalNegation :
    ¬ boundedJudgment.objectPresent ∧ ¬ boundedJudgment.absenceAsEntity ∧
      ¬ (¬ boundedJudgment.objectPresent → boundedJudgment.absenceAsEntity) :=
  ⟨fun h => h, fun h => h, fun h => h (fun f => f)⟩

def Factive (knows : Prop → Prop) : Prop := ∀ p, knows p → p

theorem knownAbsenceRequiresTruth (P : Prop) (knows : Prop → Prop)
    (f : Factive knows) (h : knows (¬ P)) : ¬ P := f _ h

theorem claimOfAbsenceMayBeFalse :
    let claims : Prop → Prop := fun _ => True
    claims (¬ True) ∧ ¬ Factive claims :=
  ⟨True.intro, fun f => f False True.intro⟩

theorem trueAbsenceAloneDoesNotGiveKnowledge :
    let knows : Prop → Prop := fun _ => False
    Factive knows ∧ ¬ False ∧ ¬ knows (¬ False) :=
  ⟨fun _ h => h.elim, fun h => h, fun h => h⟩

#print axioms ceasedRequiresPrior
#print axioms noPriorExcludesCessation
#print axioms sameNowDifferentPast
#print axioms missingCompatibleWithPresenceAndAbsence
#print axioms sameEndpointsDoNotChooseCause
#print axioms justifiedNegativeDoesNotRequirePositiveObject
#print axioms justifiedNegativeDoesNotRequireAnAbsenceEntity
#print axioms conventionalObserverWithoutIndependentKnower
#print axioms excludeRoleOnlyWithScopedBridge
#print axioms excludingClassificationsAloneDoesNotExcludeRole

#print axioms indexedEvidenceRefutesItsOwnTarget
#print axioms negativeAtOneScopeIsNotNegativeAtAnother
#print axioms excludedDomainDoesNotExcludeAllObservers

#print axioms literalNegationIsNotIndependentClassification
#print axioms twoClassificationsCanFailWithoutDenyingLogicalNegation

#print axioms knownAbsenceRequiresTruth
#print axioms claimOfAbsenceMayBeFalse
#print axioms trueAbsenceAloneDoesNotGiveKnowledge

end Madhyamaka.Ch05V06
