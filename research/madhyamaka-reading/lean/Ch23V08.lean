import Lean

namespace Madhyamaka.Ch23V08

inductive Evidence where
  | unknown | verifiedPresent | verifiedAbsent
  deriving DecidableEq, Repr

structure Scene where
  referent : Bool
  directGate : Bool
  alternative : Bool
  window : Bool
  recording : Bool
  probe : Bool
  deriving DecidableEq, Repr

def direct (s : Scene) : Bool := s.referent && s.directGate
def support (s : Scene) : Bool := direct s || s.alternative
def appearance (s : Scene) : Bool := support s && s.window
def receipt (s : Scene) : Bool := appearance s && s.recording

-- This is an ideal accurate referent probe, not a general observation.
def verify (s : Scene) : Evidence :=
  if s.probe then
    if s.referent then .verifiedPresent else .verifiedAbsent
  else .unknown

def closeAlternate (s : Scene) : Scene := {s with alternative := false}
def closeDirect (s : Scene) : Scene := {s with directGate := false}

theorem appearanceNeedsSupport (s : Scene) (h : appearance s = true) :
    support s = true := by
  simp [appearance, Bool.and_eq_true] at h
  exact h.1

theorem receiptNeedsAppearance (s : Scene) (h : receipt s = true) :
    appearance s = true := by
  simp [receipt, Bool.and_eq_true] at h
  exact h.1

theorem noSupportNoAppearance (s : Scene) (h : support s = false) :
    appearance s = false := by simp [appearance, h]

theorem noAlternatePositiveImpliesReferent (s : Scene)
    (h : s.alternative = false) (r : receipt s = true) :
    s.referent = true := by
  have a := appearanceNeedsSupport s (receiptNeedsAppearance s r)
  simp [support, direct, h, Bool.and_eq_true] at a
  exact a.1

theorem idealProbePresent (s : Scene) :
    verify s = .verifiedPresent ↔ s.probe = true ∧ s.referent = true := by
  cases s with
  | mk r d a w c p => cases r <;> cases p <;> simp [verify]

theorem idealProbeAbsent (s : Scene) :
    verify s = .verifiedAbsent ↔ s.probe = true ∧ s.referent = false := by
  cases s with
  | mk r d a w c p => cases r <;> cases p <;> simp [verify]

theorem idealProbeUnknown (s : Scene) :
    verify s = .unknown ↔ s.probe = false := by
  cases s with
  | mk r d a w c p => cases r <;> cases p <;> simp [verify]

def directScene : Scene := ⟨true, true, false, true, true, false⟩
def alternateScene : Scene := ⟨false, true, true, true, true, false⟩

theorem samePositiveDifferentReferents :
    receipt directScene = true ∧ receipt alternateScene = true ∧
    directScene.referent ≠ alternateScene.referent := by decide

theorem appearanceWithoutReferentWithSupport :
    alternateScene.referent = false ∧ support alternateScene = true ∧
    appearance alternateScene = true := by decide

theorem existingReferentNotSufficient :
    let s := {directScene with window := false}
    s.referent = true ∧ appearance s = false ∧ receipt s = false := by decide

theorem appearanceNotReceipt :
    let s := {directScene with recording := false}
    appearance s = true ∧ receipt s = false := by decide

theorem unknownCompatibleWithBoth :
    verify directScene = .unknown ∧ verify alternateScene = .unknown ∧
    directScene.referent ≠ alternateScene.referent := by decide

theorem idealProbeSeparates :
    verify {directScene with probe := true} = .verifiedPresent ∧
    verify {alternateScene with probe := true} = .verifiedAbsent := by decide

theorem receiptCannotRecoverReferent :
    ¬ ∃ f : Bool → Bool, ∀ s : Scene, f (receipt s) = s.referent := by
  intro ⟨f, hf⟩
  have eq : receipt directScene = receipt alternateScene := by decide
  have e := (hf directScene).symm.trans ((congrArg f eq).trans (hf alternateScene))
  exact (by decide : directScene.referent ≠ alternateScene.referent) e

theorem observationWithoutProbeCannotRecoverReferent :
    ¬ ∃ f : Bool → Evidence → Bool, ∀ s : Scene, f (receipt s) (verify s) = s.referent := by
  intro ⟨f, hf⟩
  have e : f (receipt directScene) (verify directScene) =
      f (receipt alternateScene) (verify alternateScene) := rfl
  exact (by decide : directScene.referent ≠ alternateScene.referent)
    ((hf directScene).symm.trans (e.trans (hf alternateScene)))

theorem selectiveClosureSeparates :
    receipt (closeAlternate directScene) = true ∧
    receipt (closeAlternate alternateScene) = false ∧
    receipt (closeDirect directScene) = false ∧
    receipt (closeDirect alternateScene) = true := by decide

theorem exactClosure (s : Scene) :
    receipt (closeAlternate s) = true ↔
      s.referent = true ∧ s.directGate = true ∧ s.window = true ∧ s.recording = true := by
  simp [receipt, appearance, support, direct, closeAlternate, Bool.and_eq_true, and_assoc]

theorem closureNonidentifyingWhenWindowClosed :
    let x := {directScene with window := false}
    let y := {alternateScene with window := false}
    x.referent ≠ y.referent ∧ receipt x = receipt y ∧
    receipt (closeAlternate x) = receipt (closeAlternate y) ∧
    receipt (closeDirect x) = receipt (closeDirect y) := by decide

-- No general metaphysical nonexistence follows from conditional appearance.
theorem conditionalAppearanceCompatibleWithReferent :
    ∃ x y : Scene, x.referent = true ∧ y.referent = true ∧
      appearance x ≠ appearance y :=
  ⟨directScene, {directScene with window := false}, by decide⟩


def observe (s : Scene) : Bool × Bool × Evidence :=
  (appearance s, receipt s, verify s)

theorem jointObservationNoDecoder :
    ¬ ∃ f : Bool × Bool × Evidence → Bool, ∀ s : Scene, f (observe s) = s.referent := by
  intro ⟨f, hf⟩
  have e : observe directScene = observe alternateScene := rfl
  exact (by decide : directScene.referent ≠ alternateScene.referent)
    ((hf directScene).symm.trans ((congrArg f e).trans (hf alternateScene)))

theorem recoveryAfterClosure (s : Scene)
    (hd : s.directGate = true) (hw : s.window = true)
    (hr : s.recording = true) : receipt (closeAlternate s) = s.referent := by
  simp [receipt, appearance, support, direct, closeAlternate, hd, hw, hr]

theorem idealProbePreservesPhysicalRoute (s : Scene) :
    appearance {s with probe := true} = appearance s ∧
    receipt {s with probe := true} = receipt s := ⟨rfl, rfl⟩

-- In this finite model an intervention changes only the named gate.
theorem closurePreservesOtherConditions (s : Scene) :
    (closeAlternate s).referent = s.referent ∧
    (closeAlternate s).directGate = s.directGate ∧
    (closeAlternate s).window = s.window ∧
    (closeAlternate s).recording = s.recording := ⟨rfl, rfl, rfl, rfl⟩

-- Noninjectivity alone does not exclude recovery of a particular property.
theorem noninjectiveButFactorable :
    let observation := fun p : Bool × Bool => p.1
    let property := fun p : Bool × Bool => p.1
    (∃ x y, x ≠ y ∧ observation x = observation y) ∧
    (∃ f : Bool → Bool, ∀ p, f (observation p) = property p) := by
  exact ⟨⟨(true, true), (true, false), by decide⟩, ⟨id, fun _ => rfl⟩⟩

#eval Lean.versionString
#print axioms appearanceNeedsSupport
#print axioms receiptNeedsAppearance
#print axioms noSupportNoAppearance
#print axioms noAlternatePositiveImpliesReferent
#print axioms idealProbePresent
#print axioms idealProbeAbsent
#print axioms idealProbeUnknown
#print axioms samePositiveDifferentReferents
#print axioms appearanceWithoutReferentWithSupport
#print axioms existingReferentNotSufficient
#print axioms appearanceNotReceipt
#print axioms unknownCompatibleWithBoth
#print axioms idealProbeSeparates
#print axioms receiptCannotRecoverReferent
#print axioms observationWithoutProbeCannotRecoverReferent
#print axioms selectiveClosureSeparates
#print axioms exactClosure
#print axioms closureNonidentifyingWhenWindowClosed
#print axioms conditionalAppearanceCompatibleWithReferent

#print axioms jointObservationNoDecoder
#print axioms recoveryAfterClosure
#print axioms idealProbePreservesPhysicalRoute
#print axioms closurePreservesOtherConditions
#print axioms noninjectiveButFactorable

end Madhyamaka.Ch23V08
