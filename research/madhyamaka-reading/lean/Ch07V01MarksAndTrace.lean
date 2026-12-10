/-! Ch. 7.1: synthetic scoped models; not a proof of the root verse. -/
namespace Madhyamaka.Ch07V01

inductive Phase where
  | arising | staying | ceasing
  deriving DecidableEq

inductive Time where
  | first | middle | last

def trace : Time → Phase
  | .first => .arising
  | .middle => .staying
  | .last => .ceasing

def Mark (p : Phase) (t : Time) : Prop := trace t = p

theorem marks_exclude_at_same_time {p q : Phase} {t : Time}
    (different : p ≠ q) (hp : Mark p t) (hq : Mark q t) : False :=
  different (hp.symm.trans hq)

theorem each_mark_occurs : ∀ p : Phase, ∃ t : Time, Mark p t := by
  intro p
  cases p
  · exact ⟨.first, rfl⟩
  · exact ⟨.middle, rfl⟩
  · exact ⟨.last, rfl⟩

theorem no_time_has_all_marks : ¬ ∃ t : Time, ∀ p : Phase, Mark p t := by
  rintro ⟨t, h⟩
  exact marks_exclude_at_same_time (by decide) (h .arising) (h .staying)

theorem exclusion_does_not_prevent_trace_coverage :
    (¬ ∃ t : Time, ∀ p : Phase, Mark p t) ∧
    (∀ p : Phase, ∃ t : Time, Mark p t) :=
  ⟨no_time_has_all_marks, each_mark_occurs⟩

-- A uniform rule applied to changing inputs, not a causal token.
def classifies (label observed : Phase) : Prop := observed = label

theorem same_rule_classifies_trace (t : Time) :
    ∀ p : Phase, classifies p (trace t) ↔ Mark p t := by
  intro p
  rfl

structure World where
  observed : Time → Phase
  extraBearerHypothesis : Bool

def world (hypothesis : Bool) : World := ⟨trace, hypothesis⟩

theorem worlds_share_trace :
    (world true).observed = (world false).observed := rfl

theorem worlds_disagree_on_hypothesis :
    (world true).extraBearerHypothesis ≠
      (world false).extraBearerHypothesis := by decide

theorem no_trace_only_decision :
    ¬ ∃ decideHypothesis : (Time → Phase) → Bool,
      ∀ w : World, decideHypothesis w.observed = w.extraBearerHypothesis := by
  rintro ⟨f, h⟩
  exact worlds_disagree_on_hypothesis
    ((h (world true)).symm.trans ((congrArg f worlds_share_trace).trans (h (world false))))

-- A transition is recorded separately from the phenomenon it concerns.
inductive Object where
  | sample

structure Transition where
  object : Object
  atTime : Time
  beforePresent : Bool
  afterPresent : Bool

def observedArrival : Transition := ⟨.sample, .first, false, true⟩

def Arrives (e : Transition) : Prop :=
  e.beforePresent = false ∧ e.afterPresent = true

-- Deliberately distinct observational schemas at the two levels.
def PhenomenonMark (_ : Object) (p : Phase) (t : Time) : Prop := Mark p t

def TransitionMark (e : Transition) (p : Phase) (t : Time) : Prop :=
  t = e.atTime ∧ p = .arising ∧ Arrives e

theorem arrival_matches_arising :
    Arrives observedArrival ∧
    PhenomenonMark observedArrival.object .arising observedArrival.atTime ∧
    TransitionMark observedArrival .arising observedArrival.atTime :=
  ⟨⟨rfl, rfl⟩, rfl, rfl, rfl, rfl, rfl⟩

theorem coverage_not_transferred_to_transition :
    (∀ p : Phase, ∃ t : Time, PhenomenonMark .sample p t) ∧
    ¬ (∀ p : Phase, ∃ t : Time, TransitionMark observedArrival p t) := by
  refine ⟨each_mark_occurs, ?_⟩
  intro h
  obtain ⟨_, _, impossible, _⟩ := h .staying
  cases impossible

-- An alternative schema in which the transition has its own lifecycle.
-- Its stage rule is distinct from the phenomenon mark rule.
def stageOf : Phase → Time
  | .arising => .first
  | .staying => .middle
  | .ceasing => .last

def EpisodeMark (e : Transition) (p : Phase) (t : Time) : Prop :=
  Arrives e ∧ stageOf p = t

theorem event_can_have_its_own_trace :
    (∀ p : Phase, ∃ t : Time, EpisodeMark observedArrival p t) ∧
    (¬ ∃ t : Time, ∀ p : Phase, EpisodeMark observedArrival p t) := by
  constructor
  · intro p
    exact ⟨stageOf p, ⟨rfl, rfl⟩, rfl⟩
  · rintro ⟨t, h⟩
    have he := (h .arising).2.trans (h .staying).2.symm
    cases he

-- An additional input that actually participates in one update rule.
def direct (common : Bool) : Bool := common

def gated (common extra : Bool) : Bool := common && extra

theorem agree_when_extra_present (common : Bool) :
    direct common = gated common true := by
  cases common <;> rfl

theorem disagree_when_extra_removed : direct true ≠ gated true false := by
  decide

theorem observed_agreement_under_different_updates :
    (∀ common, direct common = gated common true) ∧
    (∃ common extra, direct common ≠ gated common extra) :=
  ⟨agree_when_extra_present, ⟨true, false, disagree_when_extra_removed⟩⟩

#print axioms agree_when_extra_present
#print axioms disagree_when_extra_removed
#print axioms observed_agreement_under_different_updates
#print axioms event_can_have_its_own_trace
#print axioms arrival_matches_arising
#print axioms coverage_not_transferred_to_transition
#print axioms marks_exclude_at_same_time
#print axioms each_mark_occurs
#print axioms no_time_has_all_marks
#print axioms exclusion_does_not_prevent_trace_coverage
#print axioms same_rule_classifies_trace
#print axioms worlds_share_trace
#print axioms worlds_disagree_on_hypothesis
#print axioms no_trace_only_decision

end Madhyamaka.Ch07V01
