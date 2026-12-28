import Lean

namespace Madhyamaka.Ch23V09

inductive Value where
  | favorable | unfavorable | undetermined
  deriving DecidableEq, Repr

structure Scene where
  appearance : Bool
  criterion : Bool
  applicable : Bool
  truth : Bool
  primaryGround : Bool
  independentGround : Bool
  deriving DecidableEq, Repr

def appraisal (s : Scene) : Value :=
  if !s.applicable then .undetermined
  else if s.appearance == s.criterion then .favorable else .unfavorable

def observation (s : Scene) : Bool := s.appearance
def enrichedObservation (s : Scene) : Bool × Bool × Bool :=
  (s.appearance, s.criterion, s.applicable)
def evaluate (o : Bool × Bool × Bool) : Value :=
  if !o.2.2 then .undetermined
  else if o.1 == o.2.1 then .favorable else .unfavorable

theorem evaluationFactors (s : Scene) :
    evaluate (enrichedObservation s) = appraisal s := rfl

theorem fiberCriterion {S O V : Type} (observe : S → O) (value : S → V)
    (fallback : V) :
    (∃ f : O → V, ∀ s, f (observe s) = value s) ↔
    (∀ x y, observe x = observe y → value x = value y) := by
  constructor
  · intro ⟨f, hf⟩ x y h
    exact (hf x).symm.trans ((congrArg f h).trans (hf y))
  · intro h
    classical
    let f := fun o : O =>
      if e : ∃ s, observe s = o then value (Classical.choose e) else fallback
    refine ⟨f, ?_⟩
    intro s
    have e : ∃ t, observe t = observe s := ⟨s, rfl⟩
    dsimp only [f]
    rw [dif_pos e]
    exact h (Classical.choose e) s (Classical.choose_spec e)

theorem fixedContextSameAppraisal (x y : Scene)
    (h : enrichedObservation x = enrichedObservation y) :
    appraisal x = appraisal y :=
  (evaluationFactors x).symm.trans ((congrArg evaluate h).trans (evaluationFactors y))

def sample : Scene := ⟨true, true, true, true, false, true⟩

theorem sameAppearanceDifferentValue :
    let t := {sample with criterion := false}
    observation sample = observation t ∧
    appraisal sample = .favorable ∧ appraisal t = .unfavorable := by decide

theorem sameAppearanceDifferentApplicability :
    let t := {sample with applicable := false}
    observation sample = observation t ∧ sample.criterion = t.criterion ∧
    appraisal sample = .favorable ∧ appraisal t = .undetermined := by decide

theorem unknownNotNegative : Value.undetermined ≠ Value.unfavorable := by decide

theorem appearanceOnlyNoFactor :
    ¬ ∃ f : Bool → Value, ∀ s : Scene, f (observation s) = appraisal s := by
  intro ⟨f, hf⟩
  let t := {sample with criterion := false}
  have h : observation sample = observation t := rfl
  have e := (hf sample).symm.trans ((congrArg f h).trans (hf t))
  exact (by decide : appraisal sample ≠ appraisal t) e

theorem criterionWithoutApplicabilityNoFactor :
    ¬ ∃ f : Bool × Bool → Value,
      ∀ s : Scene, f (s.appearance, s.criterion) = appraisal s := by
  intro ⟨f, hf⟩
  let t := {sample with applicable := false}
  have h : (sample.appearance, sample.criterion) = (t.appearance, t.criterion) := rfl
  have e := (hf sample).symm.trans ((congrArg f h).trans (hf t))
  exact (by decide : appraisal sample ≠ appraisal t) e

-- A separate finite epistemic model: accepted need not mean true.
def accepted (s : Scene) : Bool := s.primaryGround || s.independentGround
def verifiedJudgment (s : Scene) : Bool := accepted s && s.truth

theorem invalidPrimaryStillTrue :
    sample.primaryGround = false ∧ sample.independentGround = true ∧
    sample.truth = true ∧ verifiedJudgment sample = true := by decide

theorem trueWithoutAnyGround :
    let t := {sample with independentGround := false}
    t.truth = true ∧ accepted t = false ∧ verifiedJudgment t = false := by decide

theorem acceptedMayBeFalse :
    let t := {sample with truth := false}
    accepted t = true ∧ t.truth = false ∧ verifiedJudgment t = false := by decide

theorem favorableNotTruth :
    let t := {sample with truth := false}
    appraisal t = .favorable ∧ t.truth = false := by decide

theorem unfavorableNotFalsehood :
    let t := {sample with criterion := false}
    appraisal t = .unfavorable ∧ t.truth = true := by decide

theorem necessaryBridge {P G : Prop} (bridge : P → G) (noGround : ¬ G) : ¬ P :=
  fun p => noGround (bridge p)

theorem invalidGroundNotGenerallyFalse :
    ∃ P G : Prop, P ∧ ¬ G :=
  ⟨True, False, trivial, fun h => h⟩

theorem verifiedRequiresTruth (s : Scene) (h : verifiedJudgment s = true) :
    s.truth = true := by
  simp [verifiedJudgment, Bool.and_eq_true] at h
  exact h.2

theorem noGroundNoVerification (s : Scene)
    (hp : s.primaryGround = false) (hi : s.independentGround = false) :
    verifiedJudgment s = false := by
  simp [verifiedJudgment, accepted, hp, hi]

theorem truthDoesNotDetermineAppraisal :
    ∃ x y : Scene, x.truth = y.truth ∧ appraisal x ≠ appraisal y :=
  ⟨sample, {sample with criterion := false}, by decide⟩


theorem denyingAntecedentCounterexample :
    ∃ A B : Prop, ¬ A ∧ (A → B) ∧ B :=
  ⟨False, True, fun h => h, False.elim, trivial⟩

theorem factorUniqueOnImage {S O V : Type} (obs : S → O) (ev : S → V)
    (f g : O → V) (hf : ∀ s, f (obs s) = ev s)
    (hg : ∀ s, g (obs s) = ev s) (s : S) :
    f (obs s) = g (obs s) := (hf s).trans (hg s).symm

theorem outsideImageNotDetermined :
    let obs := fun (_ : Unit) => false
    let f := fun (_ : Bool) => Value.favorable
    let g := fun b : Bool => if b then Value.unfavorable else Value.favorable
    (∀ x, f (obs x) = g (obs x)) ∧ f true ≠ g true := by
  exact ⟨fun _ => rfl, by decide⟩

theorem enrichedAppraisalDoesNotDetermineTruth :
    ∃ x y : Scene, enrichedObservation x = enrichedObservation y ∧
      appraisal x = appraisal y ∧ x.truth ≠ y.truth :=
  ⟨sample, {sample with truth := false}, by decide⟩

inductive ApplicabilityEvidence where
  | unknown | confirmedInapplicable | confirmedApplicable
  deriving DecidableEq

def assessment (a : Bool) (criterion : Bool) (e : ApplicabilityEvidence) :
    Option Value :=
  match e with
  | .unknown => none
  | .confirmedInapplicable => some .undetermined
  | .confirmedApplicable => some (if a == criterion then .favorable else .unfavorable)

theorem unknownNotConfirmedInapplicable :
    assessment true true .unknown ≠ assessment true true .confirmedInapplicable := by decide

#eval Lean.versionString
#print axioms evaluationFactors
#print axioms fiberCriterion
#print axioms fixedContextSameAppraisal
#print axioms sameAppearanceDifferentValue
#print axioms sameAppearanceDifferentApplicability
#print axioms unknownNotNegative
#print axioms appearanceOnlyNoFactor
#print axioms criterionWithoutApplicabilityNoFactor
#print axioms invalidPrimaryStillTrue
#print axioms trueWithoutAnyGround
#print axioms acceptedMayBeFalse
#print axioms favorableNotTruth
#print axioms unfavorableNotFalsehood
#print axioms necessaryBridge
#print axioms invalidGroundNotGenerallyFalse
#print axioms verifiedRequiresTruth
#print axioms noGroundNoVerification
#print axioms truthDoesNotDetermineAppraisal

#print axioms denyingAntecedentCounterexample
#print axioms factorUniqueOnImage
#print axioms outsideImageNotDetermined
#print axioms enrichedAppraisalDoesNotDetermineTruth
#print axioms unknownNotConfirmedInapplicable

end Madhyamaka.Ch23V09
