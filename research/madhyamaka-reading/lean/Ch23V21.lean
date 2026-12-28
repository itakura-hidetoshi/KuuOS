import Lean
namespace Madhyamaka.Ch23V21
-- Artificial inScope judgment, not a theory of the four Buddhist inversions.
structure World where
  present : Bool
  applicable : Bool
  value : Bool
  deriving DecidableEq

inductive Verdict where
  | noTarget | outside | noJudgment | correct | incorrect
  deriving DecidableEq, Repr

def truthAt (w : World) : Option Bool :=
  if w.present && w.applicable then some w.value else none
def assess (w : World) (claim : Option Bool) : Verdict :=
  if !w.present then .noTarget
  else if !w.applicable then .outside
  else match claim with
    | none => .noJudgment
    | some b => if b = w.value then .correct else .incorrect

def inScope (b : Bool) : World := ⟨true,true,b⟩

theorem presentApplicableTruth (b : Bool) : truthAt (inScope b) = some b := rfl
theorem trueAffirmationCorrect : assess (inScope true) (some true) = .correct := rfl
theorem falseAffirmationIncorrect : assess (inScope false) (some true) = .incorrect := rfl
theorem trueDenialIncorrect : assess (inScope true) (some false) = .incorrect := rfl
theorem falseDenialCorrect : assess (inScope false) (some false) = .correct := rfl
theorem noClaimNotIncorrect (b : Bool) : assess (inScope b) none ≠ .incorrect := by
  cases b <;> decide
theorem noClaimNotCorrect (b : Bool) : assess (inScope b) none ≠ .correct := by
  cases b <;> decide
theorem correctIffScopedTruth (w : World) (b : Bool) :
    assess w (some b) = .correct ↔ truthAt w = some b := by
  rcases w with ⟨p,a,v⟩
  cases p <;> cases a <;> cases v <;> cases b <;> decide
theorem incorrectIffOppositeTruth (w : World) (b : Bool) :
    assess w (some b) = .incorrect ↔ truthAt w = some (!b) := by
  rcases w with ⟨p,a,v⟩
  cases p <;> cases a <;> cases v <;> cases b <;> decide
theorem falseNotAbsent : truthAt (inScope false) ≠ none := by decide
theorem missingTruthBothLatentValues :
    truthAt ⟨false,true,false⟩ = truthAt ⟨false,true,true⟩ := rfl
theorem inapplicableNotFalse :
    truthAt ⟨true,false,true⟩ ≠ some false := by decide
theorem nonIncorrectNotCorrect :
    assess ⟨false,true,true⟩ (some true) ≠ .incorrect ∧
    assess ⟨false,true,true⟩ (some true) ≠ .correct := by decide
theorem notIncorrectAffirmationNotTruthy :
    assess ⟨true,false,false⟩ (some true) ≠ .incorrect ∧
    truthAt ⟨true,false,false⟩ ≠ some true := by decide
theorem eligibleNonIncorrectCorrect (w : World) (b : Bool)
    (hp : w.present = true) (ha : w.applicable = true)
    (h : assess w (some b) ≠ .incorrect) : assess w (some b) = .correct := by
  simp [assess,hp,ha] at h ⊢
  exact h

-- Epistemic state distinct from actual truth and presence.
inductive Evidence where
  | unknown | verified (b : Bool)
  deriving DecidableEq, Repr
def observe (w : World) (visible : Bool) : Evidence :=
  if visible then
    match truthAt w with
    | none => .unknown
    | some b => .verified b
  else .unknown
def SoundEvidence (w : World) (e : Evidence) : Prop :=
  match e with
  | .unknown => True
  | .verified b => truthAt w = some b

theorem noObservation (w : World) : observe w false = .unknown := rfl
theorem observedEvidenceSound (w : World) (m : Bool) : SoundEvidence w (observe w m) := by
  cases m
  · exact trivial
  · unfold observe
    simp only [if_true]
    cases h : truthAt w with
    | none => exact trivial
    | some b => exact h
theorem verifiedCorrect {w : World} {b : Bool}
    (h : SoundEvidence w (.verified b)) : assess w (some b) = .correct :=
  (correctIffScopedTruth w b).2 h
theorem verifiedIncorrectOpposite {w : World} {b : Bool}
    (h : SoundEvidence w (.verified (!b))) : assess w (some b) = .incorrect :=
  (incorrectIffOppositeTruth w b).2 h
theorem unknownBoth : SoundEvidence (inScope true) .unknown ∧ SoundEvidence (inScope false) .unknown :=
  ⟨trivial,trivial⟩
theorem unsupportedCanBeCorrect :
    observe (inScope true) false = .unknown ∧ assess (inScope true) (some true) = .correct :=
  ⟨rfl,rfl⟩
theorem unsupportedCanBeIncorrect :
    observe (inScope false) false = .unknown ∧ assess (inScope false) (some true) = .incorrect :=
  ⟨rfl,rfl⟩
theorem noEvidenceDecoder :
    ¬ ∃ f : Evidence → Verdict, ∀ b, f (observe (inScope b) false) = assess (inScope b) (some true) := by
  intro ⟨f,h⟩
  have e : Verdict.incorrect = Verdict.correct := (h false).symm.trans (h true)
  exact Verdict.noConfusion e

-- A record can agree by luck or through a valid witness; correctness alone is not provenance.
structure Judgment where
  claim : Bool
  source : Bool
  trace : Nat
  deriving DecidableEq
def Supported (w : World) (j : Judgment) : Prop := j.source = true ∧ truthAt w = some j.claim
def judged (w : World) (j : Judgment) := assess w (some j.claim)
def supportedRecord : Judgment := ⟨true,true,0⟩
def luckyRecord : Judgment := ⟨true,false,1⟩
theorem supportImpliesCorrect {w : World} {j : Judgment} (h : Supported w j) :
    judged w j = .correct := (correctIffScopedTruth w j.claim).2 h.2
theorem sameConclusionDifferentSupport :
    judged (inScope true) supportedRecord = judged (inScope true) luckyRecord ∧
    Supported (inScope true) supportedRecord ∧ ¬ Supported (inScope true) luckyRecord := by
  simp [judged,supportedRecord,luckyRecord,Supported,truthAt,inScope]
theorem sameConclusionDifferentHistory :
    judged (inScope true) supportedRecord = judged (inScope true) luckyRecord ∧
    supportedRecord ≠ luckyRecord := by
  constructor
  · rfl
  · intro h
    have e : (0 : Nat) = 1 := congrArg Judgment.trace h
    exact Nat.noConfusion e
theorem noSupportFromVerdict :
    ¬ ∃ f : Verdict → Bool, ∀ j, (f (judged (inScope true) j) = true ↔ Supported (inScope true) j) := by
  intro ⟨f,h⟩
  have e := (h supportedRecord).2 sameConclusionDifferentSupport.2.1
  rw [sameConclusionDifferentSupport.1] at e
  exact sameConclusionDifferentSupport.2.2 ((h luckyRecord).1 e)

-- A criterion is a context-indexed partial predicate, not an unconditional trait.
def ContextTruth := Bool → Option Bool
def AllTrue (t : ContextTruth) : Prop := ∀ c, t c = some true
def localTable : ContextTruth := fun c => if c then some false else some true
def noCriterionTable : ContextTruth := fun c => if c then none else some true
theorem localNotGlobal : localTable false = some true ∧ ¬ AllTrue localTable := by
  refine ⟨rfl,?_⟩
  intro h
  have e : some false = some true := h true
  exact Bool.noConfusion (Option.some.inj e)
theorem localNotGlobalNegative :
    noCriterionTable false = some true ∧ noCriterionTable true ≠ some false := by
  constructor
  · rfl
  · decide
theorem contextComparison {t u : ContextTruth} {c : Bool}
    (h : t c = u c) (p : t c = some true) : u c = some true := h.symm.trans p
theorem scopeChangeNeedsPremise :
    localTable false = noCriterionTable false ∧ localTable true ≠ noCriterionTable true := by
  constructor
  · rfl
  · decide

-- Four independent slots: one valid affirmative judgment does not certify an entire bundle.
def FourTrue (t : Fin 4 → Option Bool) : Prop := ∀ i, t i = some true
def FourCorrect (ws : Fin 4 → World) : Prop := ∀ i, assess (ws i) (some true) = .correct
theorem fourCorrectIff (ws : Fin 4 → World) : FourCorrect ws ↔ FourTrue (fun i => truthAt (ws i)) := by
  constructor
  · intro h i
    exact (correctIffScopedTruth (ws i) true).1 (h i)
  · intro h i
    exact (correctIffScopedTruth (ws i) true).2 (h i)
def mixedBundle (i : Fin 4) : World := if i = 0 then inScope true else inScope false
theorem oneCorrectNotFour :
    assess (mixedBundle 0) (some true) = .correct ∧ ¬ FourCorrect mixedBundle := by
  refine ⟨rfl,?_⟩
  intro h
  have e : Verdict.incorrect = Verdict.correct := h 1
  exact Verdict.noConfusion e

-- Purely logical conditional versus denial of antecedent.
theorem incompatible (S V : Prop) (h : S → ¬ V) (hv : V) : ¬ S :=
  fun hs => h hs hv
theorem conditionalAloneNotDenial : (True → ¬ False) ∧ True := by
  exact ⟨fun _ h => h,trivial⟩

-- An unrelated tag cannot be recovered from inScope truth. It is not svabhāva.
structure TaggedWorld where
  world : World
  tag : Bool
  deriving DecidableEq
def tw0 : TaggedWorld := ⟨inScope true,false⟩
def tw1 : TaggedWorld := ⟨inScope true,true⟩
theorem sameAssessmentDifferentTag :
    assess tw0.world (some true) = assess tw1.world (some true) ∧ tw0.tag ≠ tw1.tag := by
  constructor
  · rfl
  · decide
theorem noTagDecoder :
    ¬ ∃ f : Verdict → Bool, ∀ w : TaggedWorld, f (assess w.world (some true)) = w.tag := by
  intro ⟨f,h⟩
  have e : false = true := (h tw0).symm.trans (h tw1)
  exact Bool.noConfusion e

-- Receipt validity includes the criterion and context of the observation.
structure Receipt where
  context : Bool
  criterion : Bool
  claim : Bool
  deriving DecidableEq
def fitsReceipt (r : Receipt) (c k : Bool) : Prop := r.context = c ∧ r.criterion = k
theorem receiptScopeMismatch :
    ¬ fitsReceipt ⟨false,true,true⟩ true true := by simp [fitsReceipt]
theorem receiptCriterionMismatch :
    ¬ fitsReceipt ⟨false,true,true⟩ false false := by simp [fitsReceipt]
theorem receiptTransfer {r : Receipt} {c k c' k' : Bool}
    (h : fitsReceipt r c k) (hc : c = c') (hk : k = k') : fitsReceipt r c' k' :=
  ⟨h.1.trans hc,h.2.trans hk⟩

end Madhyamaka.Ch23V21
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V21.presentApplicableTruth
#print axioms Madhyamaka.Ch23V21.trueAffirmationCorrect
#print axioms Madhyamaka.Ch23V21.falseAffirmationIncorrect
#print axioms Madhyamaka.Ch23V21.trueDenialIncorrect
#print axioms Madhyamaka.Ch23V21.falseDenialCorrect
#print axioms Madhyamaka.Ch23V21.noClaimNotIncorrect
#print axioms Madhyamaka.Ch23V21.noClaimNotCorrect
#print axioms Madhyamaka.Ch23V21.correctIffScopedTruth
#print axioms Madhyamaka.Ch23V21.incorrectIffOppositeTruth
#print axioms Madhyamaka.Ch23V21.falseNotAbsent
#print axioms Madhyamaka.Ch23V21.missingTruthBothLatentValues
#print axioms Madhyamaka.Ch23V21.inapplicableNotFalse
#print axioms Madhyamaka.Ch23V21.nonIncorrectNotCorrect
#print axioms Madhyamaka.Ch23V21.notIncorrectAffirmationNotTruthy
#print axioms Madhyamaka.Ch23V21.eligibleNonIncorrectCorrect
#print axioms Madhyamaka.Ch23V21.noObservation
#print axioms Madhyamaka.Ch23V21.observedEvidenceSound
#print axioms Madhyamaka.Ch23V21.verifiedCorrect
#print axioms Madhyamaka.Ch23V21.verifiedIncorrectOpposite
#print axioms Madhyamaka.Ch23V21.unknownBoth
#print axioms Madhyamaka.Ch23V21.unsupportedCanBeCorrect
#print axioms Madhyamaka.Ch23V21.unsupportedCanBeIncorrect
#print axioms Madhyamaka.Ch23V21.noEvidenceDecoder
#print axioms Madhyamaka.Ch23V21.supportImpliesCorrect
#print axioms Madhyamaka.Ch23V21.sameConclusionDifferentSupport
#print axioms Madhyamaka.Ch23V21.sameConclusionDifferentHistory
#print axioms Madhyamaka.Ch23V21.noSupportFromVerdict
#print axioms Madhyamaka.Ch23V21.localNotGlobal
#print axioms Madhyamaka.Ch23V21.localNotGlobalNegative
#print axioms Madhyamaka.Ch23V21.contextComparison
#print axioms Madhyamaka.Ch23V21.scopeChangeNeedsPremise
#print axioms Madhyamaka.Ch23V21.fourCorrectIff
#print axioms Madhyamaka.Ch23V21.oneCorrectNotFour
#print axioms Madhyamaka.Ch23V21.incompatible
#print axioms Madhyamaka.Ch23V21.conditionalAloneNotDenial
#print axioms Madhyamaka.Ch23V21.sameAssessmentDifferentTag
#print axioms Madhyamaka.Ch23V21.noTagDecoder
#print axioms Madhyamaka.Ch23V21.receiptScopeMismatch
#print axioms Madhyamaka.Ch23V21.receiptCriterionMismatch
#print axioms Madhyamaka.Ch23V21.receiptTransfer
