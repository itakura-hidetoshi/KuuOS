namespace KuuMadhyamaka.Ch22V05

structure Trace where
  acquirerKey : Nat
  assetKey : Nat
  beforeTime : Nat
  takeTime : Nat
  designationTime : Nat
  priorKeys : List Nat
  taken : Bool
  designated : Bool
  priorAgent : Bool := true
  priorRole : Bool := false
  priorEligible : Bool := true
  sameProvenance : Bool := true
  independent : Bool := false
  registrationObserved : Option Bool := none

abbrev Prior (t : Trace) : Prop := t.acquirerKey ∈ t.priorKeys

abbrev ScopedTaking (t : Trace) : Prop :=
  Prior t ∧ t.taken = true ∧ t.beforeTime < t.takeTime

def Display (t : Trace) :=
  (t.acquirerKey, t.assetKey, t.beforeTime, t.takeTime, t.designationTime,
    t.taken, t.designated)

def withPrior : Trace :=
  ⟨7, 9, 0, 1, 1, [7], true, true, true, false, true, true, false, none⟩
def withoutPrior : Trace := { withPrior with priorKeys := [] }
def wrongKey : Trace := { withPrior with priorKeys := [8] }
def noTaking : Trace := { withPrior with taken := false }

theorem same_display : Display withPrior = Display withoutPrior := rfl

theorem with_prior : Prior withPrior := by decide

theorem without_prior : ¬ Prior withoutPrior := by decide

theorem no_prior_test_from_display :
    ¬ ∃ p : Nat × Nat × Nat × Nat × Nat × Bool × Bool → Prop,
      ∀ t : Trace, p (Display t) ↔ Prior t := by
  intro h
  obtain ⟨p, hp⟩ := h
  have a : p (Display withPrior) := (hp withPrior).2 with_prior
  rw [same_display] at a
  exact without_prior ((hp withoutPrior).1 a)

theorem prior_not_sufficient : Prior noTaking ∧ ¬ ScopedTaking noTaking := by
  decide

theorem wrong_key_not_prior : ¬ Prior wrongKey := by decide

def RequiresPrior (claim : Trace → Prop) : Prop :=
  ∀ t, claim t → t.priorEligible = true

theorem scoped_taking_requires_prior (claim : Trace → Prop)
    (bridge : RequiresPrior claim) (t : Trace) (h : claim t) :
    t.priorEligible = true := bridge t h

theorem observed_taking_has_no_such_bridge :
    ¬ RequiresPrior (fun t => t.taken = true) := by
  intro h
  let t : Trace := { withoutPrior with priorEligible := false }
  have bad : false = true := h t rfl
  cases bad

theorem chronology_and_display_without_prior :
    withoutPrior.beforeTime < withoutPrior.takeTime ∧
    withoutPrior.takeTime ≤ withoutPrior.designationTime ∧
    withoutPrior.taken = true ∧ withoutPrior.designated = true ∧
    ¬ Prior withoutPrior := by decide

def otherLineage : Trace := { withPrior with sameProvenance := false }

theorem same_key_not_same_provenance :
    otherLineage.acquirerKey = withPrior.acquirerKey ∧
      otherLineage.sameProvenance = false := by decide

theorem prior_agent_with_new_role :
    withPrior.priorAgent = true ∧ withPrior.priorRole = false ∧
      withPrior.designated = true := by decide

theorem prior_agent_not_independent :
    withPrior.priorAgent = true ∧ withPrior.beforeTime < withPrior.takeTime ∧
      withPrior.independent = false := by decide

theorem missing_registration_observation_with_eligibility :
    withoutPrior.registrationObserved = none ∧ withoutPrior.priorEligible = true := by decide

#print axioms same_key_not_same_provenance
#print axioms prior_agent_with_new_role
#print axioms prior_agent_not_independent
#print axioms missing_registration_observation_with_eligibility
#print axioms same_display
#print axioms with_prior
#print axioms without_prior
#print axioms no_prior_test_from_display
#print axioms prior_not_sufficient
#print axioms wrong_key_not_prior
#print axioms scoped_taking_requires_prior
#print axioms observed_taking_has_no_such_bridge
#print axioms chronology_and_display_without_prior

end KuuMadhyamaka.Ch22V05
