namespace Madhyamaka.Ch19V06

/-- Hypothetical support bridge, not a claim about time outside the model. -/
theorem noCandidateWithoutSupport {C S : Type} (eligible : C → Prop)
    (supports : C → S → Prop)
    (bridge : ∀ c, eligible c → ∃ s, supports c s)
    {c : C} (excluded : ∀ s, ¬ supports c s) : ¬ eligible c := by
  intro h
  obtain ⟨s, hs⟩ := bridge c h
  exact excluded s hs

theorem noEligibleCandidate {C S : Type} (eligible : C → Prop)
    (supports : C → S → Prop)
    (bridge : ∀ c, eligible c → ∃ s, supports c s)
    (excluded : ∀ c s, ¬ supports c s) : ¬ ∃ c, eligible c := by
  intro h
  obtain ⟨c, hc⟩ := h
  exact noCandidateWithoutSupport eligible supports bridge (excluded c) hc

inductive Clock where
  | a | b

/-- These clocks can be alternate witnesses, not identical clocks. -/
def remaining : Clock → Prop
  | .a => False
  | .b => True

theorem oneClockLost : ¬ remaining .a ∧ (∃ s, remaining s) :=
  ⟨fun h => h, ⟨.b, True.intro⟩⟩

def before (x y : Nat) : Prop := x < y

def intrinsicSupport (_ : Unit) (_ : Clock) : Prop := False

theorem ordinaryWithoutIntrinsic (eligible : Unit → Prop)
    (bridge : ∀ c, eligible c → ∃ s, intrinsicSupport c s) :
    before 2 5 ∧ ¬ ∃ c, eligible c :=
  ⟨by change 2 < 5; decide, noEligibleCandidate eligible intrinsicSupport bridge (fun _ _ h => h)⟩

theorem objectiveInFixedModel : before 2 5 ∧ ¬ before 5 2 := by
  change (2 < 5) ∧ ¬ (5 < 2)
  decide

def observed (_ : Clock) : Prop := False

theorem noReportOppositeModels :
    (∀ s, ¬ observed s) ∧ (∃ s, remaining s) ∧
    (∀ s, ¬ intrinsicSupport () s) :=
  ⟨fun _ h => h, ⟨.b, True.intro⟩, fun _ h => h⟩

theorem bridgeNotAutomatic :
    (∃ _ : Unit, True) ∧ (∀ s, ¬ intrinsicSupport () s) :=
  ⟨⟨(), True.intro⟩, fun _ h => h⟩

/-- A basis for designation, material support in a model, and evidence differ. -/
structure Layers where
  designation : Prop
  grounding : Prop
  evidence : Prop

def separated : Layers := ⟨True, False, False⟩

theorem designationWithoutGroundingOrEvidence :
    separated.designation ∧ ¬ separated.grounding ∧ ¬ separated.evidence :=
  ⟨True.intro, fun h => h, fun h => h⟩

theorem missingEvidenceBlocksCertification (p : Layers) (certified : Prop)
    (requiresEvidence : certified → p.evidence) (missing : ¬ p.evidence) :
    ¬ certified := fun h => missing (requiresEvidence h)

def supportedButUnreported : Layers := ⟨True, True, False⟩

theorem missingEvidenceWithGrounding :
    ¬ supportedButUnreported.evidence ∧ supportedButUnreported.grounding :=
  ⟨fun h => h, True.intro⟩

#print axioms noCandidateWithoutSupport
#print axioms noEligibleCandidate
#print axioms oneClockLost
#print axioms ordinaryWithoutIntrinsic
#print axioms objectiveInFixedModel
#print axioms noReportOppositeModels
#print axioms bridgeNotAutomatic

#print axioms designationWithoutGroundingOrEvidence
#print axioms missingEvidenceBlocksCertification
#print axioms missingEvidenceWithGrounding

end Madhyamaka.Ch19V06
