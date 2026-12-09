/- A finite model of exclusion and evidential scope, not of MMK 4.5 itself. -/
namespace ExclusionNotCauseless

inductive Mechanism where
  | namedA | namedB | relational
  deriving DecidableEq

structure World where
  a : Bool
  b : Bool
  rel : Bool
  effect : Bool

def active (w : World) : Mechanism → Bool
  | .namedA => w.a
  | .namedB => w.b
  | .relational => w.rel

def noListedCause (w : World) : Prop := ∀ c, active w c = false

def precludes (w : World) : Prop :=
  w.a = false ∧ w.b = false

def listing (w : World) : Bool × Bool × Bool := (w.a, w.b, w.effect)

def relationalWorld : World := ⟨false, false, true, true⟩
def unboundWorld : World := ⟨false, false, false, true⟩

theorem two_exclusions_leave_relational_cause :
    precludes relationalWorld ∧ ¬ noListedCause relationalWorld := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  cases h .relational

theorem same_listing_opposite_finite_cause_judgment :
    listing relationalWorld = listing unboundWorld ∧
      ¬ noListedCause relationalWorld ∧ noListedCause unboundWorld := by
  refine ⟨rfl, two_exclusions_leave_relational_cause.2, ?_⟩
  intro c
  cases c <;> rfl

-- This is a stipulated law in a different toy class, not a proof of it.
def followsLaw (w : World) : Prop := w.effect = (w.a || w.b || w.rel)

theorem law_and_effect_exclude_finite_causelessness (w : World)
    (law : followsLaw w) (eff : w.effect = true) : ¬ noListedCause w := by
  intro h
  have a : w.a = false := h .namedA
  have b : w.b = false := h .namedB
  have r : w.rel = false := h .relational
  unfold followsLaw at law
  rw [eff, a, b, r] at law
  cases law

theorem relational_example_satisfies_law : followsLaw relationalWorld := rfl

inductive Finding where
  | unknown | excluded | supported
  deriving DecidableEq

inductive Verdict where
  | hold | excludedInScope | someSupported
  deriving DecidableEq

def assess (a b r : Finding) : Verdict :=
  if a = .supported ∨ b = .supported ∨ r = .supported then .someSupported
  else if a = .excluded ∧ b = .excluded ∧ r = .excluded then .excludedInScope
  else .hold

theorem unknown_not_finite_exclusion :
    assess .excluded .excluded .unknown = .hold ∧
    assess .excluded .excluded .excluded = .excludedInScope := by decide

theorem support_and_two_exclusions_coexist :
    assess .excluded .excluded .supported = .someSupported := by decide

-- A case bit and a failed explanatory proposal are different inputs.
structure Proposal where
  prior : Bool
  autonomyStory : Bool
  conditionalWorks : Bool

def criticized (p : Proposal) : Bool := !p.autonomyStory

def priorCase (p : Proposal) : Bool := p.prior

theorem each_prior_case_can_leave_conditional_explanation (p : Bool) :
    ∃ q : Proposal, priorCase q = p ∧ criticized q = true ∧
      q.conditionalWorks = true :=
  ⟨⟨p, false, true⟩, rfl, rfl, rfl⟩

-- These are formal alternatives, not an interpretation of the text's premises.
theorem a_fortiori_requires_implication (easy hard : Prop)
    (bridge : hard → easy) (notEasy : ¬ easy) : ¬ hard :=
  fun hh => notEasy (bridge hh)

theorem failed_easier_without_bridge_allows_harder :
    ∃ easy hard : Prop, ¬ easy ∧ hard :=
  ⟨False, True, fun hf => hf, True.intro⟩

-- Finite coverage is a separate witness from the status of listed items.
inductive Coverage where
  | partialCatalog | declaredExhaustive
  deriving DecidableEq

def exclusionConclusion (v : Verdict) (coverage : Coverage) : Bool :=
  decide (v = .excludedInScope ∧ coverage = .declaredExhaustive)

theorem same_exclusions_different_coverage :
    let v := assess .excluded .excluded .excluded
    exclusionConclusion v .partialCatalog = false ∧
    exclusionConclusion v .declaredExhaustive = true := by decide

theorem matching_observation_not_matching_law :
    listing relationalWorld = listing unboundWorld ∧
      followsLaw relationalWorld ∧ ¬ followsLaw unboundWorld := by
  exact ⟨rfl, rfl, fun h => Bool.noConfusion h⟩

-- Actual contribution is an extra field, not read from activation.
structure ContributionCase where
  enabled : Bool
  routed : Bool
  alternative : Bool

def contributed (c : ContributionCase) : Bool := c.enabled && c.routed

def observedEffect (c : ContributionCase) : Bool := contributed c || c.alternative

def participating : ContributionCase := ⟨true, true, true⟩
def idle : ContributionCase := ⟨true, false, true⟩

theorem activation_and_effect_do_not_fix_contribution :
    participating.enabled = idle.enabled ∧
    observedEffect participating = observedEffect idle ∧
    contributed participating = true ∧ contributed idle = false := by decide

theorem no_effect_under_contributor_coverage {M : Type} (effect : Prop)
    (contributes : M → Prop) (covered : effect → ∃ m, contributes m)
    (none : ∀ m, ¬ contributes m) : ¬ effect := by
  intro e
  cases covered e with
  | intro m hm => exact none m hm

end ExclusionNotCauseless

#print axioms ExclusionNotCauseless.two_exclusions_leave_relational_cause
#print axioms ExclusionNotCauseless.same_listing_opposite_finite_cause_judgment
#print axioms ExclusionNotCauseless.law_and_effect_exclude_finite_causelessness
#print axioms ExclusionNotCauseless.relational_example_satisfies_law
#print axioms ExclusionNotCauseless.unknown_not_finite_exclusion
#print axioms ExclusionNotCauseless.support_and_two_exclusions_coexist
#print axioms ExclusionNotCauseless.each_prior_case_can_leave_conditional_explanation
#print axioms ExclusionNotCauseless.a_fortiori_requires_implication
#print axioms ExclusionNotCauseless.failed_easier_without_bridge_allows_harder
#print axioms ExclusionNotCauseless.same_exclusions_different_coverage
#print axioms ExclusionNotCauseless.matching_observation_not_matching_law
#print axioms ExclusionNotCauseless.activation_and_effect_do_not_fix_contribution
#print axioms ExclusionNotCauseless.no_effect_under_contributor_coverage
