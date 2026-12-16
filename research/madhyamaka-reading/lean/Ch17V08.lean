namespace Ch17V08
structure Case where
  priorSeed : Bool
  sourceToSeries : Bool
  seriesToFruit : Bool
  seedPersists : Bool
  fruitObserved : Bool

def transmitted (s : Case) : Prop :=
  s.sourceToSeries = true ∧ s.seriesToFruit = true

def middle (s : Case) : Prop :=
  transmitted s ∧ s.seedPersists = false

theorem priorAloneNotEnough :
    ∃ s : Case, s.priorSeed = true ∧ ¬ transmitted s :=
  ⟨⟨true, false, true, false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩

theorem ceasedWithOrWithoutTransmission :
    ∃ s t : Case, s.seedPersists = false ∧ t.seedPersists = false ∧
      transmitted s ∧ ¬ transmitted t :=
  ⟨⟨true, true, true, false, false⟩, ⟨true, false, true, false, false⟩,
    rfl, rfl, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

theorem downstreamAloneNotEnough :
    ∃ s : Case, s.seriesToFruit = true ∧ ¬ transmitted s :=
  ⟨⟨true, false, true, false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩

theorem transmissionAloneNotMiddle :
    ∃ s : Case, transmitted s ∧ ¬ middle s :=
  ⟨⟨true, true, true, true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

theorem middlePossible : ∃ s : Case, middle s :=
  ⟨⟨true, true, true, false, false⟩, ⟨rfl, rfl⟩, rfl⟩
def fullPath {S M F : Type} (R : S → M → Prop) (T : M → F → Prop)
    (s : S) (f : F) : Prop := ∃ m, R s m ∧ T m f

theorem mismatchedMiddle :
    ∃ R T : Bool → Bool → Prop,
      (∃ m, R false m) ∧ (∃ m, T m false) ∧ ¬ fullPath R T false false := by
  refine ⟨fun _ m => m = false, fun m _ => m = true,
    ⟨false, rfl⟩, ⟨true, rfl⟩, ?_⟩
  rintro ⟨m, h₁, h₂⟩
  exact Bool.noConfusion (h₁.symm.trans h₂)

theorem fourthState :
    ∃ s : Case, s.seedPersists = true ∧ ¬ transmitted s :=
  ⟨⟨true, false, true, true, false⟩, rfl, fun h => Bool.noConfusion h.1⟩

theorem pathWithoutOutcomeObservation :
    ∃ s : Case, transmitted s ∧ s.fruitObserved = false :=
  ⟨⟨true, true, true, false, false⟩, ⟨rfl, rfl⟩, rfl⟩
end Ch17V08

#print axioms Ch17V08.priorAloneNotEnough
#print axioms Ch17V08.ceasedWithOrWithoutTransmission
#print axioms Ch17V08.downstreamAloneNotEnough
#print axioms Ch17V08.transmissionAloneNotMiddle
#print axioms Ch17V08.middlePossible
#print axioms Ch17V08.mismatchedMiddle
#print axioms Ch17V08.fourthState
#print axioms Ch17V08.pathWithoutOutcomeObservation
