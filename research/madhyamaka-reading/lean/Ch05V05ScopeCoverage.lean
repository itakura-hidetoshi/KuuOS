namespace Madhyamaka.Ch05V05

variable {X I : Type}

def Out (r : X → X → Prop) (x : X) : Prop := ∃ y, r x y
def In (r : X → X → Prop) (x : X) : Prop := ∃ y, r y x

def Covers (d : X → Prop) (r : X → X → Prop) : Prop :=
  ∀ x, d x → Out r x ∨ In r x

theorem onlyCoveredDomainIsExcluded (d : X → Prop) (r : X → X → Prop)
    (cover : Covers d r)
    (noOut : ∀ x, d x → ¬ Out r x) (noIn : ∀ x, d x → ¬ In r x) :
    ¬ ∃ x, d x := by
  intro h
  obtain ⟨x, dx⟩ := h
  cases cover x dx with
  | inl o => exact noOut x dx o
  | inr i => exact noIn x dx i

theorem absentEveryPairExcludesBothRoles (r : X → X → Prop)
    (none : ∀ x y, ¬ r x y) (x : X) : ¬ Out r x ∧ ¬ In r x := by
  constructor
  · intro ⟨y, h⟩
    exact none x y h
  · intro ⟨y, h⟩
    exact none y x h

def noneEdge (_ _ : Bool) : Prop := False
def oneWay (x y : Bool) : Prop := x = false ∧ y = true

theorem noRoleWithoutCoverStillAllowsDomain :
    (¬ Out noneEdge true) ∧ (¬ In noneEdge true) ∧ (∃ _ : Bool, True) :=
  ⟨fun ⟨_, h⟩ => h, fun ⟨_, h⟩ => h, ⟨true, True.intro⟩⟩

theorem missingOneRoleDoesNotRemoveAnEndpoint :
    ¬ Out oneWay true ∧ In oneWay true :=
  ⟨fun ⟨_, h⟩ => Bool.noConfusion h.1, ⟨false, rfl, rfl⟩⟩

theorem oneFailedPairIsNotAnExcludedRole :
    ¬ oneWay false false ∧ Out oneWay false :=
  ⟨fun h => Bool.noConfusion h.2, ⟨true, rfl, rfl⟩⟩

def atScope (i : Bool) : Bool → Bool → Prop :=
  match i with
  | false => noneEdge
  | true => oneWay

theorem falseScopeDoesNotExcludeCoveredTrueScope :
    (∀ x y, ¬ atScope false x y) ∧
      Covers (fun x => x = true) (atScope true) ∧ (∃ x : Bool, x = true) := by
  refine ⟨fun _ _ h => h, ?_, ⟨true, rfl⟩⟩
  intro x hx
  cases hx
  exact Or.inr ⟨false, rfl, rfl⟩

def converse (r : X → X → Prop) (x y : X) : Prop := r y x

theorem swappingRoleLabelsUsesConverse (r : X → X → Prop) (x : X) :
    (Out (converse r) x ↔ In r x) ∧ (In (converse r) x ↔ Out r x) :=
  ⟨Iff.rfl, Iff.rfl⟩

theorem exchangeDoesNotGiveReverseEdge :
    converse oneWay true false ∧ ¬ oneWay true false :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

def sign (_ _ : Bool) : Prop := True
def causes (x y : Bool) : Prop := oneWay x y

theorem twoSignsDoNotReverseCause :
    sign false true ∧ sign true false ∧ causes false true ∧ ¬ causes true false :=
  ⟨True.intro, True.intro, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

theorem causalEdgeAloneDoesNotSpecifyARecordedSign :
    causes false true ∧ ¬ noneEdge true false := ⟨⟨rfl, rfl⟩, fun h => h⟩

def Detached (r : X → X → Prop) (x : X) : Prop := ¬ Out r x ∧ ¬ In r x

theorem coveredDoesNotMeanEveryRole (d : X → Prop) (r : X → X → Prop)
    (cover : Covers d r) (x : X) (dx : d x) : ¬ Detached r x := by
  intro h
  cases cover x dx with
  | inl o => exact h.1 o
  | inr i => exact h.2 i

theorem noDetachedGivesDoubleNegatedRole (r : X → X → Prop) (x : X)
    (h : ¬ Detached r x) : ¬ ¬ (Out r x ∨ In r x) :=
  fun n => h ⟨fun o => n (Or.inl o), fun i => n (Or.inr i)⟩

def MissingReportCompatible (_ : Prop) : Prop := True

theorem sameMissingReportDifferentRole :
    MissingReportCompatible (In noneEdge true) ∧ MissingReportCompatible (In oneWay true) ∧
      Detached noneEdge true ∧ In oneWay true :=
  ⟨True.intro, True.intro, ⟨fun ⟨_, h⟩ => h, fun ⟨_, h⟩ => h⟩, ⟨false, rfl, rfl⟩⟩

def selected (x : Bool) : Prop := x = true

theorem descriptiveCoverageDoesNotGiveConstitutiveCoverage :
    Covers selected oneWay ∧ ¬ Covers selected noneEdge ∧ ∃ x, selected x := by
  refine ⟨falseScopeDoesNotExcludeCoveredTrueScope.2.1, ?_, ⟨true, rfl⟩⟩
  intro c
  cases c true rfl with
  | inl h => exact h.elim (fun _ e => e)
  | inr h => exact h.elim (fun _ e => e)

#print axioms onlyCoveredDomainIsExcluded
#print axioms absentEveryPairExcludesBothRoles
#print axioms noRoleWithoutCoverStillAllowsDomain
#print axioms missingOneRoleDoesNotRemoveAnEndpoint
#print axioms oneFailedPairIsNotAnExcludedRole
#print axioms falseScopeDoesNotExcludeCoveredTrueScope
#print axioms swappingRoleLabelsUsesConverse
#print axioms exchangeDoesNotGiveReverseEdge
#print axioms twoSignsDoNotReverseCause
#print axioms causalEdgeAloneDoesNotSpecifyARecordedSign

#print axioms coveredDoesNotMeanEveryRole
#print axioms noDetachedGivesDoubleNegatedRole
#print axioms sameMissingReportDifferentRole

#print axioms descriptiveCoverageDoesNotGiveConstitutiveCoverage

end Madhyamaka.Ch05V05
