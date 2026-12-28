import Lean
namespace Madhyamaka.Ch23V16

inductive Verdict where
  | unknown | outside | otherActor | noAct | noCriterion | correct | incorrect
  deriving DecidableEq, Repr

structure Episode where
  actor : Bool
  act : Option Bool
  criterion : Option Bool
  deriving DecidableEq, Repr

-- Outer none means unobserved; inner none means observed absence.
structure Evidence where
  actor : Option Bool
  act : Option (Option Bool)
  criterion : Option (Option Bool)
  deriving DecidableEq, Repr

structure Mask where
  actor : Bool
  act : Bool
  criterion : Bool
  deriving DecidableEq, Repr

def classify (e : Evidence) (who : Bool) : Verdict :=
  match e.actor with
  | none => .unknown
  | some a =>
    if a ≠ who then .otherActor else
      match e.act with
      | none => .unknown
      | some none => .noAct
      | some (some v) =>
        match e.criterion with
        | none => .unknown
        | some none => .noCriterion
        | some (some k) => if v = k then .correct else .incorrect

def observe (m : Mask) (x : Episode) : Evidence :=
  ⟨if m.actor then some x.actor else none,
   if m.act then some x.act else none,
   if m.criterion then some x.criterion else none⟩

def actual (x : Episode) (who : Bool) : Verdict :=
  if x.actor ≠ who then .otherActor else
    match x.act,x.criterion with
    | none,_ => .noAct
    | some _,none => .noCriterion
    | some v,some k => if v = k then .correct else .incorrect

theorem fullEvidence (x : Episode) (who : Bool) :
    classify (observe ⟨true,true,true⟩ x) who = actual x who := by
  rcases x with ⟨a,v,k⟩
  cases a <;> cases who <;> cases v <;> cases k <;> rfl

theorem actualNotUnknown (x : Episode) (who : Bool) :
    actual x who ≠ .unknown := by
  rcases x with ⟨a,v,k⟩
  cases a <;> cases who <;> cases v <;> cases k <;>
    simp [actual] <;> split <;> simp_all

theorem maskedSound (x : Episode) (m : Mask) (who : Bool) :
    classify (observe m x) who = .unknown ∨
    classify (observe m x) who = actual x who := by
  rcases x with ⟨a,v,k⟩
  rcases m with ⟨ma,mv,mk⟩
  cases a <;> cases who <;> cases v <;> cases k <;>
    cases ma <;> cases mv <;> cases mk <;> simp [classify,observe,actual]

theorem actorMissing (e : Evidence) (who : Bool) (h : e.actor = none) :
    classify e who = .unknown := by simp [classify,h]

theorem knownOtherActor (e : Evidence) (who a : Bool)
    (h : e.actor = some a) (hne : a ≠ who) :
    classify e who = .otherActor := by simp [classify,h,hne]

theorem knownNoAction (e : Evidence) (who : Bool) (ha : e.actor = some who)
    (hv : e.act = some none) : classify e who = .noAct := by simp [classify,ha,hv]

theorem knownNoCriterion (e : Evidence) (who v : Bool)
    (ha : e.actor = some who) (hv : e.act = some (some v))
    (hk : e.criterion = some none) : classify e who = .noCriterion := by
  simp [classify,ha,hv,hk]

theorem correctIff (x : Episode) (who : Bool) :
    actual x who = .correct ↔ x.actor = who ∧
      ∃ v, x.act = some v ∧ x.criterion = some v := by
  rcases x with ⟨a,v,k⟩
  cases a <;> cases who <;> cases v <;> cases k <;>
    simp [actual,eq_comm]

theorem incorrectIff (x : Episode) (who : Bool) :
    actual x who = .incorrect ↔ x.actor = who ∧
      ∃ v, x.act = some v ∧ x.criterion = some (!v) := by
  rcases x with ⟨a,v,k⟩
  cases a <;> cases who <;> cases v <;> cases k <;>
    simp [actual] <;> rename_i t u <;> cases t <;> cases u <;> simp

theorem actualNoActIff (x : Episode) (who : Bool) :
    actual x who = .noAct ↔ x.actor = who ∧ x.act = none := by
  rcases x with ⟨a,v,k⟩
  cases a <;> cases who <;> cases v <;> cases k <;>
    simp [actual] <;> split <;> simp_all

theorem actualNoCriterionIff (x : Episode) (who : Bool) :
    actual x who = .noCriterion ↔ x.actor = who ∧
      x.act ≠ none ∧ x.criterion = none := by
  rcases x with ⟨a,v,k⟩
  cases a <;> cases who <;> cases v <;> cases k <;>
    simp [actual] <;> split <;> simp_all

theorem noActCriterionExists :
    actual ⟨false,none,some true⟩ false = .noAct ∧
    (⟨false,none,some true⟩ : Episode).criterion = some true := by decide

theorem noActNotWrong (x : Episode) (who : Bool) (h : x.act = none) :
    actual x who ≠ .incorrect := by
  intro e
  obtain ⟨_,v,hv,_⟩ := (incorrectIff x who).mp e
  rw [h] at hv
  contradiction

theorem noActNotCorrect (x : Episode) (who : Bool) (h : x.act = none) :
    actual x who ≠ .correct := by
  intro e
  obtain ⟨_,v,hv,_⟩ := (correctIff x who).mp e
  rw [h] at hv
  contradiction

theorem sameActorOppositeVerdicts :
    actual ⟨false,some true,some true⟩ false = .correct ∧
    actual ⟨false,some false,some true⟩ false = .incorrect := by decide

theorem sameActDifferentCriterion :
    actual ⟨false,some true,some true⟩ false = .correct ∧
    actual ⟨false,some true,some false⟩ false = .incorrect := by decide

theorem sameCriterionDifferentAct :
    actual ⟨false,some false,some false⟩ false = .correct ∧
    actual ⟨false,some true,some false⟩ false = .incorrect := by decide

theorem observedAbsentVersusMissing :
    classify (observe ⟨true,true,false⟩ ⟨false,none,some true⟩) false = .noAct ∧
    classify (observe ⟨true,false,false⟩ ⟨false,none,some true⟩) false = .unknown := by decide

theorem hiddenActionDifferentActual :
    observe ⟨true,false,true⟩ ⟨false,none,some true⟩ =
    observe ⟨true,false,true⟩ ⟨false,some true,some true⟩ ∧
    actual ⟨false,none,some true⟩ false ≠
    actual ⟨false,some true,some true⟩ false := by decide

theorem hiddenCriterionDifferentActual :
    observe ⟨true,true,false⟩ ⟨false,some true,some false⟩ =
    observe ⟨true,true,false⟩ ⟨false,some true,some true⟩ ∧
    actual ⟨false,some true,some false⟩ false ≠
    actual ⟨false,some true,some true⟩ false := by decide

theorem hiddenActorDifferentActual :
    observe ⟨false,true,true⟩ ⟨false,some true,some true⟩ =
    observe ⟨false,true,true⟩ ⟨true,some true,some true⟩ ∧
    actual ⟨false,some true,some true⟩ false ≠
    actual ⟨true,some true,some true⟩ false := by decide

theorem noDecoderFromHiddenAction :
    ¬ ∃ f : Evidence → Verdict, ∀ x, f (observe ⟨true,false,true⟩ x) = actual x false := by
  rintro ⟨f,h⟩
  obtain ⟨e,n⟩ := hiddenActionDifferentActual
  exact n ((h _).symm.trans ((congrArg f e).trans (h _)))

theorem noDecoderFromHiddenCriterion :
    ¬ ∃ f : Evidence → Verdict, ∀ x, f (observe ⟨true,true,false⟩ x) = actual x false := by
  rintro ⟨f,h⟩
  obtain ⟨e,n⟩ := hiddenCriterionDifferentActual
  exact n ((h _).symm.trans ((congrArg f e).trans (h _)))

theorem noDecoderFromHiddenActor :
    ¬ ∃ f : Evidence → Verdict, ∀ x, f (observe ⟨false,true,true⟩ x) = actual x false := by
  rintro ⟨f,h⟩
  obtain ⟨e,n⟩ := hiddenActorDifferentActual
  exact n ((h _).symm.trans ((congrArg f e).trans (h _)))

theorem knownCorrectHasRelevantEvidence (x : Episode) (m : Mask) (who : Bool)
    (h : classify (observe m x) who = .correct) :
    m.actor = true ∧ m.act = true ∧ m.criterion = true := by
  rcases x with ⟨a,v,k⟩
  rcases m with ⟨ma,mv,mk⟩
  cases ma <;> cases mv <;> cases mk <;> cases a <;> cases who <;>
    cases v <;> cases k <;> simp_all [classify,observe]

theorem knownWrongHasRelevantEvidence (x : Episode) (m : Mask) (who : Bool)
    (h : classify (observe m x) who = .incorrect) :
    m.actor = true ∧ m.act = true ∧ m.criterion = true := by
  rcases x with ⟨a,v,k⟩
  rcases m with ⟨ma,mv,mk⟩
  cases ma <;> cases mv <;> cases mk <;> cases a <;> cases who <;>
    cases v <;> cases k <;> simp_all [classify,observe]

-- Refinement in the same episode, not across changed criteria.
def Refines (m n : Mask) : Prop :=
  (m.actor = true → n.actor = true) ∧
  (m.act = true → n.act = true) ∧
  (m.criterion = true → n.criterion = true)

theorem refinementPreservesDefinite (x : Episode) (m n : Mask) (who : Bool)
    (hr : Refines m n) (h : classify (observe m x) who ≠ .unknown) :
    classify (observe n x) who = classify (observe m x) who := by
  rcases x with ⟨a,v,k⟩
  rcases m with ⟨ma,mv,mk⟩
  rcases n with ⟨na,nv,nk⟩
  cases ma <;> cases mv <;> cases mk <;> cases na <;> cases nv <;> cases nk <;>
    simp_all [Refines,observe,classify] <;> split at h <;> simp_all <;>
    cases v <;> simp_all

theorem knownOtherNoOtherFieldsNeeded (v k : Option Bool) :
    classify (observe ⟨true,false,false⟩ ⟨true,v,k⟩) false = .otherActor := rfl

theorem criterionChangeNoTransfer :
    actual ⟨false,some false,some false⟩ false ≠
    actual ⟨false,some false,some true⟩ false := by decide

theorem scopeTransfer (x y : Episode) (who : Bool)
    (ha : x.actor = y.actor) (hv : x.act = y.act) (hk : x.criterion = y.criterion) :
    actual x who = actual y who := by simp [actual,ha,hv,hk]

theorem actorTagNoVerdict :
    ¬ ∃ f : Bool → Verdict, ∀ x, f x.actor = actual x x.actor := by
  rintro ⟨f,h⟩
  have h0 := h ⟨false,some true,some true⟩
  have h1 := h ⟨false,some false,some true⟩
  change f false = .correct at h0
  change f false = .incorrect at h1
  rw [h0] at h1
  contradiction

theorem noUniformPersonLabel (a : Bool) :
    ¬ ∃ v : Verdict, ∀ x, x.actor = a → actual x a = v := by
  rintro ⟨v,h⟩
  have h0 := h ⟨a,some true,some true⟩ rfl
  have h1 := h ⟨a,some false,some true⟩ rfl
  have h2 : Verdict.correct = v := by simpa [actual] using h0
  have h3 : Verdict.incorrect = v := by simpa [actual] using h1
  exact Verdict.noConfusion (h2.trans h3.symm)

theorem correctNotPermanent (a : Bool) :
    ∃ x y : Episode, x.actor = a ∧ y.actor = a ∧
      actual x a = .correct ∧ actual y a = .incorrect := by
  exact ⟨⟨a,some true,some true⟩,⟨a,some false,some true⟩,rfl,rfl,
    by simp [actual],by simp [actual]⟩

theorem negativeReceiptNotCorrect :
    classify (observe ⟨true,false,true⟩ ⟨false,some false,some true⟩) false ≠ .incorrect ∧
    classify (observe ⟨true,false,true⟩ ⟨false,some false,some true⟩) false ≠ .correct ∧
    actual ⟨false,some false,some true⟩ false = .incorrect := by decide

structure ScopedEpisode where
  episode : Episode
  actId : Nat
  contextId : Nat
  standingBelief : Option Bool

def scopedActual (x : ScopedEpisode) (who : Bool) (i c : Nat) : Verdict :=
  if x.actId = i ∧ x.contextId = c then actual x.episode who else .outside

theorem wrongScope (x : ScopedEpisode) (who : Bool) (i c : Nat)
    (h : ¬ (x.actId = i ∧ x.contextId = c)) :
    scopedActual x who i c = .outside := by simp [scopedActual,h]

theorem correctScope (x : ScopedEpisode) (who : Bool) :
    scopedActual x who x.actId x.contextId = actual x.episode who := by simp [scopedActual]

theorem distinctEpisodeCounterexample :
    scopedActual ⟨⟨false,some true,some true⟩,1,2,none⟩ false 1 2 = .correct ∧
    scopedActual ⟨⟨false,some true,some true⟩,1,2,none⟩ false 2 2 = .outside := by decide

def beliefWrong (x : ScopedEpisode) : Bool :=
  match x.standingBelief,x.episode.criterion with
  | some b,some k => b != k
  | _,_ => false

theorem noEventButWrongBelief :
    scopedActual ⟨⟨false,none,some true⟩,1,2,some false⟩ false 1 2 = .noAct ∧
    beliefWrong ⟨⟨false,none,some true⟩,1,2,some false⟩ = true := by decide

theorem sameVerdictDifferentEvidence :
    classify ⟨some false,some none,none⟩ false =
    classify ⟨some false,some none,some (some true)⟩ false ∧
    (⟨some false,some none,none⟩ : Evidence) ≠ ⟨some false,some none,some (some true)⟩ := by decide

theorem noMaskDecoder :
    ¬ ∃ f : Verdict → Mask, ∀ m, f (actual ⟨false,some true,some true⟩ false) = m := by
  rintro ⟨f,h⟩
  have t := (h ⟨true,true,true⟩).symm.trans (h ⟨false,false,false⟩)
  exact Bool.noConfusion (congrArg Mask.actor t)

#eval Lean.versionString
#print axioms fullEvidence
#print axioms actualNotUnknown
#print axioms maskedSound
#print axioms actorMissing
#print axioms knownOtherActor
#print axioms knownNoAction
#print axioms knownNoCriterion
#print axioms correctIff
#print axioms incorrectIff
#print axioms actualNoActIff
#print axioms actualNoCriterionIff
#print axioms noActCriterionExists
#print axioms noActNotWrong
#print axioms noActNotCorrect
#print axioms sameActorOppositeVerdicts
#print axioms sameActDifferentCriterion
#print axioms sameCriterionDifferentAct
#print axioms observedAbsentVersusMissing
#print axioms hiddenActionDifferentActual
#print axioms hiddenCriterionDifferentActual
#print axioms hiddenActorDifferentActual
#print axioms noDecoderFromHiddenAction
#print axioms noDecoderFromHiddenCriterion
#print axioms noDecoderFromHiddenActor
#print axioms knownCorrectHasRelevantEvidence
#print axioms knownWrongHasRelevantEvidence
#print axioms refinementPreservesDefinite
#print axioms knownOtherNoOtherFieldsNeeded
#print axioms criterionChangeNoTransfer
#print axioms scopeTransfer
#print axioms actorTagNoVerdict
#print axioms noUniformPersonLabel
#print axioms correctNotPermanent
#print axioms negativeReceiptNotCorrect
#print axioms wrongScope
#print axioms correctScope
#print axioms distinctEpisodeCounterexample
#print axioms noEventButWrongBelief
#print axioms sameVerdictDifferentEvidence
#print axioms noMaskDecoder
end Madhyamaka.Ch23V16
