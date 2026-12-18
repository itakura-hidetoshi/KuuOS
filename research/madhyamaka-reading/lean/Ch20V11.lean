namespace Ch20V11

-- Two possible targets; this is not a model of all causes.
def Eligible (condition target : Bool) : Prop := condition = target

def Produced (condition target fired : Bool) : Prop :=
  Eligible condition target ∧ fired = true

def SeenAfter (condition target fired recorded : Bool) : Prop :=
  Produced condition target fired ∧ recorded = true

theorem no_discrimination_under_symmetry (fit : Bool → Prop)
    (same : fit false ↔ fit true) :
    ¬ (fit false ∧ ¬ fit true) ∧ ¬ (fit true ∧ ¬ fit false) :=
  ⟨fun h => h.2 (same.mp h.1), fun h => h.2 (same.mpr h.1)⟩

structure Scenario where
  condition : Bool
  priorSeen : Bool
  priorEstablished : Bool
  fired : Bool

def s₀ : Scenario := ⟨false, false, false, true⟩
def s₁ : Scenario := ⟨true, false, false, true⟩

theorem selection_without_identifying_a_prior_result :
    s₁.priorSeen = false ∧ s₁.priorEstablished = false ∧
      Produced s₁.condition true s₁.fired ∧ ¬ Eligible s₁.condition false :=
  ⟨rfl, rfl, ⟨rfl, rfl⟩, Bool.noConfusion⟩

theorem changed_condition_changes_target :
    s₀.priorSeen = s₁.priorSeen ∧
      Produced s₀.condition false s₀.fired ∧ ¬ Eligible s₀.condition true ∧
      Produced s₁.condition true s₁.fired ∧ ¬ Eligible s₁.condition false :=
  ⟨rfl, ⟨rfl, rfl⟩, Bool.noConfusion, ⟨rfl, rfl⟩, Bool.noConfusion⟩

theorem same_fit_with_or_without_production :
    Eligible true true ∧ Produced true true true ∧ ¬ Produced true true false :=
  ⟨rfl, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

theorem result_can_lack_record :
    Produced true true true ∧ ¬ SeenAfter true true true false :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

-- A draw can distinguish realizations without biasing eligibility.
def SymmetricFit (_ : Bool) : Prop := True

def DrawResult (draw target : Bool) : Prop := SymmetricFit target ∧ draw = target

theorem symmetric_fit_allows_distinct_realizations :
    (SymmetricFit false ↔ SymmetricFit true) ∧
      (DrawResult false false ∧ ¬ DrawResult false true) ∧
      (DrawResult true true ∧ ¬ DrawResult true false) :=
  ⟨Iff.rfl, ⟨⟨True.intro, rfl⟩, fun h => Bool.noConfusion h.2⟩,
    ⟨True.intro, rfl⟩, fun h => Bool.noConfusion h.2⟩

def Observed (recorded : Bool) : Prop := recorded = true

def Bound (recorded : Bool) (reportedRun claimedRun : Nat) : Prop :=
  Observed recorded ∧ reportedRun = claimedRun

theorem observation_without_matching_attribution :
    Observed true ∧ ¬ Bound true 0 1 :=
  ⟨rfl, fun h => Nat.noConfusion h.2⟩

#print axioms symmetric_fit_allows_distinct_realizations
#print axioms observation_without_matching_attribution
#print axioms changed_condition_changes_target
#print axioms no_discrimination_under_symmetry
#print axioms selection_without_identifying_a_prior_result
#print axioms same_fit_with_or_without_production
#print axioms result_can_lack_record
end Ch20V11
