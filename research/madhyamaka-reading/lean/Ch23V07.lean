import Lean

namespace Madhyamaka.Ch23V07

inductive SenseObject where
  | form | sound | smell | taste | touch | mental
  deriving DecidableEq, Repr
inductive Faculty where
  | eye | ear | nose | tongue | body | mind
  deriving DecidableEq, Repr

def facultyFor : SenseObject → Faculty
  | .form => .eye
  | .sound => .ear
  | .smell => .nose
  | .taste => .tongue
  | .touch => .body
  | .mental => .mind

def objectFor : Faculty → SenseObject
  | .eye => .form
  | .ear => .sound
  | .nose => .smell
  | .tongue => .taste
  | .body => .touch
  | .mind => .mental

theorem objectRoundTrip (s : SenseObject) : objectFor (facultyFor s) = s := by
  cases s <;> rfl
theorem facultyRoundTrip (f : Faculty) : facultyFor (objectFor f) = f := by
  cases f <;> rfl
theorem matchingInjective {x y : SenseObject}
    (h : facultyFor x = facultyFor y) : x = y := by
  rw [← objectRoundTrip x, ← objectRoundTrip y, h]

-- A conditional implication, not a claim that these implications always hold.
theorem composedNeed {O A R : Prop} (ha : A → O) (hr : R → A) : R → O :=
  fun r => ha (hr r)

-- Existence of an object and necessity of an object do not establish occurrence.
theorem necessaryNotSufficient :
    ∃ O A R : Prop, O ∧ (A → O) ∧ (R → A) ∧ ¬ R :=
  ⟨True, False, False, trivial, False.elim, fun r => r, fun r => r⟩

structure Situation where
  object : SenseObject
  faculty : Faculty
  available : Bool
  openWindow : Bool
  present : Bool
  recorded : Bool
  projection : Bool
  enabled : Bool
  alternate : Bool

def contact (s : Situation) : Bool :=
  decide (facultyFor s.object = s.faculty) && s.available && s.openWindow && s.present
def receipt (s : Situation) : Bool := contact s && s.recorded
def distortion (s : Situation) : Bool := contact s && s.projection
def reaction (s : Situation) : Bool := (distortion s && s.enabled) || s.alternate

theorem contactNeedsMatch (s : Situation) (h : contact s = true) :
    facultyFor s.object = s.faculty := by
  simp [contact, Bool.and_eq_true] at h
  exact h.1.1.1
theorem contactNeedsAvailable (s : Situation) (h : contact s = true) :
    s.available = true := by
  simp [contact, Bool.and_eq_true] at h
  exact h.1.1.2
theorem receiptNeedsContact (s : Situation) (h : receipt s = true) :
    contact s = true := by
  simp [receipt, Bool.and_eq_true] at h
  exact h.1
theorem distortionNeedsContact (s : Situation) (h : distortion s = true) :
    contact s = true := by
  simp [distortion, Bool.and_eq_true] at h
  exact h.1
theorem reactionNeedsDistortionWithoutAlternate (s : Situation)
    (ha : s.alternate = false) (hr : reaction s = true) :
    distortion s = true := by
  simp [reaction, ha, Bool.and_eq_true] at hr
  exact hr.1
theorem reactionNeedsObjectWithoutAlternate (s : Situation)
    (ha : s.alternate = false) (hr : reaction s = true) : s.available = true :=
  contactNeedsAvailable s (distortionNeedsContact s
    (reactionNeedsDistortionWithoutAlternate s ha hr))

def sample : Situation := ⟨.sound, .ear, true, true, true, true, true, true, false⟩

theorem availableNotSufficientForContact :
    let s := {sample with openWindow := false}
    s.available = true ∧ contact s = false := by decide
theorem matchingNotSufficientForContact :
    let s := {sample with present := false}
    facultyFor s.object = s.faculty ∧ s.available = true ∧ contact s = false := by decide
theorem contactNotSufficientForReceipt :
    let s := {sample with recorded := false}
    contact s = true ∧ receipt s = false := by decide
theorem noReceiptYetDistortion :
    let s := {sample with recorded := false}
    receipt s = false ∧ distortion s = true ∧ reaction s = true := by decide
theorem sameContactReceiptDifferentProjection :
    let t := {sample with projection := false}
    sample.object = t.object ∧ sample.faculty = t.faculty ∧
    contact sample = contact t ∧ receipt sample = receipt t ∧
    distortion sample ≠ distortion t ∧ reaction sample ≠ reaction t := by decide
theorem sameDistortionDifferentReaction :
    let t := {sample with enabled := false}
    sample.object = t.object ∧ distortion sample = distortion t ∧
    receipt sample = receipt t ∧ reaction sample ≠ reaction t := by decide
theorem alternateWithoutObject :
    let t := {sample with available := false, alternate := true}
    t.available = false ∧ contact t = false ∧ distortion t = false ∧ reaction t = true := by decide
theorem mentalObjectContact :
    contact {sample with object := .mental, faculty := .mind} = true ∧
    contact {sample with object := .mental, faculty := .ear} = false := by decide
theorem exactLocalResponse (s : Situation) (ha : s.alternate = false) :
    reaction s = true ↔ contact s = true ∧ s.projection = true ∧ s.enabled = true := by
  simp [reaction, distortion, ha, Bool.and_eq_true, and_assoc]

theorem receiptDoesNotDetermineReaction :
    ∃ x y : Situation, x.object = y.object ∧ x.faculty = y.faculty ∧
      receipt x = receipt y ∧ reaction x ≠ reaction y :=
  ⟨sample, {sample with projection := false}, by decide⟩


-- Separate classification from the identity of an individual object.
structure Individual where
  kind : SenseObject
  id : Nat
  deriving DecidableEq
theorem sameKindDifferentIndividuals :
    let x : Individual := ⟨.sound, 0⟩
    let y : Individual := ⟨.sound, 1⟩
    x.kind = y.kind ∧ x ≠ y := by decide

-- A projected value is not necessarily incorrect: comparison requires a reference.
def erroneous (value reference : Bool) : Bool := value != reference
theorem sameValueDifferentReference :
    erroneous true true = false ∧ erroneous true false = true := by decide

-- Only this specified object-only factorization is ruled out, not every notion of reality.
theorem contextWitnessBlocksFactor {O C V : Type} (evaluate : O → C → V)
    (o : O) (c d : C) (h : evaluate o c ≠ evaluate o d) :
    ¬ ∃ f : O → V, ∀ x z, evaluate x z = f x := by
  intro ⟨f, hf⟩
  exact h ((hf o c).trans (hf o d).symm)

inductive Evidence where
  | unknown | verifiedAbsent | verifiedPresent
  deriving DecidableEq
theorem unknownDistinct :
    Evidence.unknown ≠ Evidence.verifiedAbsent ∧
    Evidence.unknown ≠ Evidence.verifiedPresent := by decide

theorem sameIndividualContextFactorFails :
    let evaluate := fun (_ : Individual) (context : Bool) => context
    ¬ ∃ f : Individual → Bool, ∀ x z, evaluate x z = f x := by
  dsimp
  exact contextWitnessBlocksFactor (fun (_ : Individual) (c : Bool) => c)
    ⟨.sound, 0⟩ true false (by decide)

#eval Lean.versionString
#print axioms objectRoundTrip
#print axioms facultyRoundTrip
#print axioms matchingInjective
#print axioms composedNeed
#print axioms necessaryNotSufficient
#print axioms contactNeedsMatch
#print axioms contactNeedsAvailable
#print axioms receiptNeedsContact
#print axioms distortionNeedsContact
#print axioms reactionNeedsDistortionWithoutAlternate
#print axioms reactionNeedsObjectWithoutAlternate
#print axioms availableNotSufficientForContact
#print axioms matchingNotSufficientForContact
#print axioms contactNotSufficientForReceipt
#print axioms noReceiptYetDistortion
#print axioms sameContactReceiptDifferentProjection
#print axioms sameDistortionDifferentReaction
#print axioms alternateWithoutObject
#print axioms mentalObjectContact
#print axioms exactLocalResponse
#print axioms receiptDoesNotDetermineReaction

#print axioms sameKindDifferentIndividuals
#print axioms sameValueDifferentReference
#print axioms contextWitnessBlocksFactor
#print axioms unknownDistinct
#print axioms sameIndividualContextFactorFails

end Madhyamaka.Ch23V07
