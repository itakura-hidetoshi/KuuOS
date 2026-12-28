import Lean
namespace Madhyamaka.Ch23V02

def Invariant {C : Type} (f : C → Bool) : Prop :=
  ∀ c d, f c = f d

def Sensitive {C : Type} (f : C → Bool) : Prop :=
  ∃ c d, f c = true ∧ f d = false

theorem sensitivityRefutesInvariance {C : Type} {f : C → Bool}
    (h : Sensitive f) : ¬ Invariant f := by
  intro hi
  obtain ⟨c, d, hc, hd⟩ := h
  have hcd := hi c d
  rw [hc, hd] at hcd
  cases hcd

structure Context where
  appraisal : Bool
  support : Bool
  report : Bool

def arising (c : Context) : Bool := c.appraisal && c.support

def present : Context := ⟨true, true, false⟩
def changed : Context := ⟨false, true, false⟩
def inhibited : Context := ⟨true, false, false⟩
def reported : Context := ⟨true, true, true⟩

theorem selectiveIntervention :
    present.support = changed.support ∧ present.report = changed.report ∧
    arising present = true ∧ arising changed = false := by
  decide

theorem presentWithoutInvariant :
    arising present = true ∧ ¬ Invariant arising := by
  exact ⟨rfl, sensitivityRefutesInvariance ⟨present, changed, rfl, rfl⟩⟩

theorem appraisalNotSufficient :
    inhibited.appraisal = true ∧ arising inhibited = false := by
  decide

theorem equalReportDifferentArising :
    present.report = changed.report ∧ arising present ≠ arising changed := by
  decide

theorem differentReportSameArising :
    present.report ≠ reported.report ∧ arising present = arising reported := by
  decide

def restricted (a : Bool) : Context := ⟨a, false, false⟩

theorem restrictedInvariantNotGlobal :
    Invariant (fun a => arising (restricted a)) ∧ ¬ Invariant arising := by
  constructor
  · intro a b
    cases a <;> cases b <;> rfl
  · exact sensitivityRefutesInvariance ⟨present, changed, rfl, rfl⟩

def unconditionedClaim (_ : Bool) : Bool := true

theorem noSensitivityDoesNotIdentifyMechanism :
    Invariant unconditionedClaim ∧
    Invariant (fun a => arising ⟨true, true, a⟩) ∧
    (∀ a, unconditionedClaim a = arising ⟨true, true, a⟩) ∧
    ¬ Invariant arising := by
  exact ⟨fun _ _ => rfl, fun _ _ => rfl, fun _ => rfl,
    sensitivityRefutesInvariance ⟨present, changed, rfl, rfl⟩⟩

/-- Controlled contrasts are supplied as evidence for an arbitrary model,
not manufactured by the definition of the model. -/
theorem controlledContrastRefutesInvariant {C : Type}
    (f : C → Bool) (controlled : C → C → Prop)
    {c d : C} (_control : controlled c d)
    (h₁ : f c = true) (h₀ : f d = false) :
    ¬ Invariant f :=
  sensitivityRefutesInvariance ⟨c, d, h₁, h₀⟩

/-- A latent constant and sensitive manifestation can coexist in a toy
model. It is not a metaphysical proof of an independent essence. -/
def latent (_ : Context) : Bool := true

theorem invariantLatentNotExcluded :
    Invariant latent ∧ Sensitive arising :=
  ⟨fun _ _ => rfl, ⟨present, changed, rfl, rfl⟩⟩

end Madhyamaka.Ch23V02

#eval Lean.versionString
#print axioms Madhyamaka.Ch23V02.sensitivityRefutesInvariance
#print axioms Madhyamaka.Ch23V02.selectiveIntervention
#print axioms Madhyamaka.Ch23V02.presentWithoutInvariant
#print axioms Madhyamaka.Ch23V02.appraisalNotSufficient
#print axioms Madhyamaka.Ch23V02.equalReportDifferentArising
#print axioms Madhyamaka.Ch23V02.differentReportSameArising
#print axioms Madhyamaka.Ch23V02.restrictedInvariantNotGlobal
#print axioms Madhyamaka.Ch23V02.noSensitivityDoesNotIdentifyMechanism
#print axioms Madhyamaka.Ch23V02.controlledContrastRefutesInvariant
#print axioms Madhyamaka.Ch23V02.invariantLatentNotExcluded
