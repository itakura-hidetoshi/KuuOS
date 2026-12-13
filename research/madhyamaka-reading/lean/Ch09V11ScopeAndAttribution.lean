/- Synthetic scope model for MMK 9.11. Not a formalization of the verse,
   Buddhist metaphysics, or the physiology of perception. -/
namespace Ch09V11

structure Context where
  stimulus : Bool
  receptive : Bool
  related : Bool
  intrinsic : Bool
  takingLink : Bool
  reported : Bool
  person : Nat
  eventId : Nat

inductive Step : Bool → Bool → Prop where
  | sense : Step true true

def Event (c : Context) : Prop := Step c.stimulus c.receptive

inductive AttributionWitness (c : Context) : Nat → Nat → Prop where
  | bound (related : c.related = true) : AttributionWitness c c.person c.eventId

def Conventional (c : Context) : Prop :=
  Event c ∧ AttributionWitness c c.person c.eventId

def Intrinsic (c : Context) : Prop := c.intrinsic = true

def TakenUnderHypothesis (c : Context) : Prop :=
  Event c ∧ Intrinsic c ∧ c.takingLink = true

def Report (c : Context) : Bool := c.reported

theorem step_of_local_conditions (c : Context)
    (hs : c.stimulus = true) (hr : c.receptive = true) : Event c := by
  unfold Event
  rw [hs, hr]
  exact Step.sense

theorem no_intrinsic_no_taking_under_hypothesis (c : Context)
    (h : ¬ Intrinsic c) : ¬ TakenUnderHypothesis c := by
  intro taken
  exact h taken.2.1

private def conventionalCase : Context := ⟨true, true, true, false, false, true, 7, 11⟩
private def unassignedCase : Context := ⟨true, true, false, false, false, false, 7, 11⟩
private def attributionOnly : Context := ⟨false, true, true, false, false, true, 7, 11⟩
private def missingLink : Context := ⟨true, true, true, true, false, false, 7, 11⟩

theorem conventional_event_without_intrinsic :
    ∃ c, Event c ∧ Conventional c ∧ ¬ Intrinsic c ∧ ¬ TakenUnderHypothesis c := by
  have he : Event conventionalCase := Step.sense
  have hi : ¬ Intrinsic conventionalCase := by
    intro h
    exact Bool.noConfusion h
  exact ⟨conventionalCase, he, ⟨he, AttributionWitness.bound rfl⟩, hi,
    no_intrinsic_no_taking_under_hypothesis conventionalCase hi⟩

theorem occurrence_without_conventional_attribution :
    ∃ c, Event c ∧ ¬ Conventional c := by
  refine ⟨unassignedCase, Step.sense, ?_⟩
  intro h
  cases h.2 with
  | bound related => exact Bool.noConfusion related

theorem attribution_indicator_without_occurrence :
    ∃ c : Context, c.related = true ∧ ¬ Event c := by
  refine ⟨attributionOnly, rfl, ?_⟩
  intro h
  cases h

theorem event_and_intrinsic_do_not_supply_link :
    ∃ c, Event c ∧ Intrinsic c ∧ ¬ TakenUnderHypothesis c := by
  refine ⟨missingLink, Step.sense, rfl, ?_⟩
  intro h
  exact Bool.noConfusion h.2.2

theorem same_report_different_occurrence :
    ∃ a b, Report a = Report b ∧ Event a ∧ ¬ Event b := by
  refine ⟨conventionalCase, attributionOnly, rfl, Step.sense, ?_⟩
  intro h
  cases h

theorem unreported_occurrence : ∃ c, Report c = false ∧ Event c :=
  ⟨unassignedCase, rfl, Step.sense⟩

theorem biconditional_alone_leaves_both_cases :
    (∃ P Q : Prop, (P ↔ Q) ∧ P ∧ Q) ∧
    (∃ P Q : Prop, (P ↔ Q) ∧ ¬ P ∧ ¬ Q) :=
  ⟨⟨True, True, Iff.rfl, True.intro, True.intro⟩,
   ⟨False, False, Iff.rfl, (fun h => h), (fun h => h)⟩⟩

-- Independently supplied negative premise; the implication is not its own source.
theorem dependent_negation_from_separate_premise
    (S U : Prop) (hS : ¬ S) (requiresSelf : U → S) : ¬ U :=
  fun hu => hS (requiresSelf hu)

-- These are two assignments in the toy language, not actual-world possibilities.
theorem same_report_and_attribution_different_hypothesis :
    ∃ a b, Report a = Report b ∧ Conventional a ∧ Conventional b ∧
      ¬ Intrinsic a ∧ Intrinsic b := by
  let b : Context := { conventionalCase with intrinsic := true }
  refine ⟨conventionalCase, b, rfl, ⟨Step.sense, AttributionWitness.bound rfl⟩,
    ⟨Step.sense, AttributionWitness.bound rfl⟩, ?_, rfl⟩
  intro h
  exact Bool.noConfusion h

end Ch09V11

#print axioms Ch09V11.step_of_local_conditions
#print axioms Ch09V11.no_intrinsic_no_taking_under_hypothesis
#print axioms Ch09V11.conventional_event_without_intrinsic
#print axioms Ch09V11.occurrence_without_conventional_attribution
#print axioms Ch09V11.attribution_indicator_without_occurrence
#print axioms Ch09V11.event_and_intrinsic_do_not_supply_link
#print axioms Ch09V11.same_report_different_occurrence
#print axioms Ch09V11.unreported_occurrence
#print axioms Ch09V11.biconditional_alone_leaves_both_cases
#print axioms Ch09V11.dependent_negation_from_separate_premise
#print axioms Ch09V11.same_report_and_attribution_different_hypothesis
