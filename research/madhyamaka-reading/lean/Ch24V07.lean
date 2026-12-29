import Lean
namespace Madhyamaka.Ch24V07

-- A finite two-context response model, not a definition of śūnyatā.
structure Response where
  off : Bool
  on : Bool
  deriving DecidableEq, Repr

def absent (w : Response) : Bool := !w.off && !w.on
def varies (w : Response) : Bool := w.off != w.on
def present (w : Response) : Bool := w.off || w.on
def observe (w : Response) (c : Bool) : Bool := if c then w.on else w.off
def zero : Response := ⟨false, false⟩
def stable : Response := ⟨true, true⟩
def arising : Response := ⟨false, true⟩
def ceasing : Response := ⟨true, false⟩

theorem absent_no_variation (w : Response) (h : absent w = true) : varies w = false := by
  cases w with | mk a b => cases a <;> cases b <;> simp_all [absent, varies]

theorem varies_not_absent (w : Response) (h : varies w = true) : absent w = false := by
  cases w with | mk a b => cases a <;> cases b <;> simp_all [absent, varies]

theorem varies_present (w : Response) (h : varies w = true) : present w = true := by
  cases w with | mk a b => cases a <;> cases b <;> simp_all [present, varies]

theorem absence_present_complement (w : Response) : absent w = !present w := by
  cases w with | mk a b => cases a <;> cases b <;> rfl

theorem absent_all_obs (w : Response) : absent w = true ↔ ∀ c, observe w c = false := by
  cases w with
  | mk a b =>
    cases a <;> cases b <;> simp [absent, observe]

theorem variation_two_obs (w : Response) : varies w = true ↔ observe w false ≠ observe w true := by
  cases w with | mk a b => cases a <;> cases b <;> simp [varies, observe]

theorem variation_has_witness (w : Response) (h : varies w = true) :
    ∃ c d, observe w c = true ∧ observe w d = false := by
  cases w with
  | mk a b =>
    cases a <;> cases b <;> simp_all [varies, observe]

theorem counter_converse : varies stable = false ∧ absent stable = false := by decide
theorem counter_absence : varies arising = true ∧ observe arising true = true := by decide
theorem opposite_direction : varies arising = varies ceasing ∧ arising ≠ ceasing := by decide
theorem equal_variation_not_equal_observation : varies arising = varies ceasing ∧ observe arising false ≠ observe ceasing false := by decide

inductive Meaning where
  | allAbsent | localVariation
  deriving DecidableEq, Repr
inductive Aim where
  | eraseClaim | reexamineClaim
  deriving DecidableEq, Repr

structure Reading where
  w : Response
  meaning : Meaning
  aim : Aim
  context : Bool
  deriving DecidableEq, Repr

def claim (r : Reading) : Bool :=
  match r.meaning with
  | .allAbsent => absent r.w
  | .localVariation => varies r.w

def observed (r : Reading) : Bool := observe r.w r.context
-- An identical word-token does not encode the interpretation.
def token (_ : Reading) : Unit := ()
def changeMeaning (r : Reading) (m : Meaning) : Reading := {r with meaning := m}
def changeAim (r : Reading) (a : Aim) : Reading := {r with aim := a}
def base : Reading := ⟨arising, .allAbsent, .eraseClaim, true⟩
def corrected : Reading := changeMeaning base .localVariation
def aimChanged : Reading := changeAim corrected .reexamineClaim

theorem meaning_absent_rule (r : Reading) (h : r.meaning = .allAbsent) :
    claim r = absent r.w := by simp [claim, h]
theorem meaning_variation_rule (r : Reading) (h : r.meaning = .localVariation) :
    claim r = varies r.w := by simp [claim, h]
theorem meaning_update_world (r : Reading) (m : Meaning) : (changeMeaning r m).w = r.w := rfl
theorem meaning_update_context (r : Reading) (m : Meaning) : (changeMeaning r m).context = r.context := rfl
theorem meaning_update_aim (r : Reading) (m : Meaning) : (changeMeaning r m).aim = r.aim := rfl
theorem meaning_update_obs (r : Reading) (m : Meaning) : observed (changeMeaning r m) = observed r := rfl
theorem aim_update_meaning (r : Reading) (a : Aim) : (changeAim r a).meaning = r.meaning := rfl
theorem aim_update_obs (r : Reading) (a : Aim) : observed (changeAim r a) = observed r := rfl
theorem aim_update_claim (r : Reading) (a : Aim) : claim (changeAim r a) = claim r := rfl
theorem meaning_correction_changes_claim : claim base = false ∧ claim corrected = true := by decide
theorem meaning_correction_preserves_obs : observed base = observed corrected ∧ observed base = true := by decide
theorem aim_distinct_same_claim : aimChanged.aim ≠ corrected.aim ∧ claim aimChanged = claim corrected := by decide
theorem same_token_different_meaning : token base = token corrected ∧ base.meaning ≠ corrected.meaning := by decide
theorem same_obs_different_meaning : observed base = observed corrected ∧ base.meaning ≠ corrected.meaning := by decide
theorem same_obs_different_aim : observed corrected = observed aimChanged ∧ corrected.aim ≠ aimChanged.aim := by decide
theorem no_meaning_decoder_token : ¬ ∃ f : Unit → Meaning, ∀ r, f (token r) = r.meaning := by
  intro ⟨f, h⟩
  have e : base.meaning = corrected.meaning := (h base).symm.trans (h corrected)
  exact same_token_different_meaning.2 e
theorem no_meaning_decoder_obs : ¬ ∃ f : Bool → Meaning, ∀ r, f (observed r) = r.meaning := by
  intro ⟨f, h⟩
  have e : base.meaning = corrected.meaning := (h base).symm.trans (h corrected)
  exact same_obs_different_meaning.2 e
theorem no_aim_decoder_obs : ¬ ∃ f : Bool → Aim, ∀ r, f (observed r) = r.aim := by
  intro ⟨f, h⟩
  have e : corrected.aim = aimChanged.aim := (h corrected).symm.trans (h aimChanged)
  exact same_obs_different_aim.2 e
theorem no_claim_decoder_obs : ¬ ∃ f : Bool → Bool, ∀ r, f (observed r) = claim r := by
  intro ⟨f, h⟩
  have e : claim base = claim corrected := (h base).symm.trans (h corrected)
  exact Bool.noConfusion e

def desiredFalse : Reading := changeAim base .reexamineClaim
theorem same_aim_not_truth : desiredFalse.aim = aimChanged.aim ∧ claim desiredFalse = false ∧ claim aimChanged = true := by decide
theorem no_claim_decoder_aim : ¬ ∃ f : Aim → Bool, ∀ r, f r.aim = claim r := by
  intro ⟨f, h⟩
  have e : claim desiredFalse = claim aimChanged := (h desiredFalse).symm.trans (h aimChanged)
  exact Bool.noConfusion e
theorem same_meaning_not_same_aim : corrected.meaning = aimChanged.meaning ∧ corrected.aim ≠ aimChanged.aim := by decide
theorem same_aim_not_same_meaning : base.aim = corrected.aim ∧ base.meaning ≠ corrected.meaning := by decide
theorem absence_objection_scoped (r : Reading) (m : r.meaning = .allAbsent) (h : claim r = true) : varies r.w = false := by
  apply absent_no_variation
  simpa [claim, m] using h
theorem variation_reading_not_absence (r : Reading) (m : r.meaning = .localVariation) (h : claim r = true) : absent r.w = false := by
  apply varies_not_absent
  simpa [claim, m] using h
theorem no_universal_objection : claim corrected = true ∧ varies corrected.w = true := by decide

-- One observed context is insufficient to establish dependence.
def stableReading : Reading := { corrected with w := stable }
theorem one_obs_same_diff_variation : observed stableReading = observed corrected ∧ varies stableReading.w ≠ varies corrected.w := by decide
theorem no_variation_decoder_single_obs : ¬ ∃ f : Bool → Bool, ∀ r, f (observed r) = varies r.w := by
  intro ⟨f,h⟩
  have e : varies stableReading.w = varies corrected.w := (h stableReading).symm.trans (h corrected)
  exact one_obs_same_diff_variation.2 e
theorem two_obs_reconstruct (w z : Response) (h : ∀ c, observe w c = observe z c) : w = z := by
  cases w with
  | mk a b =>
    cases z with
    | mk x y =>
      have h0 : a = x := h false
      have h1 : b = y := h true
      cases h0
      cases h1
      rfl
theorem full_obs_not_decode_meaning :
    (∀ c, observe base.w c = observe corrected.w c) ∧ base.meaning ≠ corrected.meaning := by
  constructor
  · intro c; rfl
  · decide
theorem full_obs_not_decode_aim :
    (∀ c, observe corrected.w c = observe aimChanged.w c) ∧ corrected.aim ≠ aimChanged.aim := by
  constructor
  · intro c; rfl
  · decide
theorem missing_obs_ambiguous : observe zero false = observe arising false ∧ observe zero true ≠ observe arising true := by decide
theorem correction_not_permission (r : Reading) (m : Meaning) (authority : Bool) :
    (authority, observed (changeMeaning r m)) = (authority, observed r) := rfl

-- A model-extension marker is not an ontological definition.
structure Hidden where
  response : Response
  marker : Bool
  deriving DecidableEq
def h0 : Hidden := ⟨arising, false⟩
def h1 : Hidden := ⟨arising, true⟩
theorem latent_marker_ambiguity :
    h0.response = h1.response ∧ h0.marker ≠ h1.marker := by decide
theorem varying_with_constant_marker :
    varies h1.response = true ∧ h1.marker = true := by decide
theorem no_hidden_decoder_response :
    ¬ ∃ f : Response → Bool, ∀ h : Hidden, f h.response = h.marker := by
  intro ⟨f, pf⟩
  have e : h0.marker = h1.marker := (pf h0).symm.trans (pf h1)
  exact latent_marker_ambiguity.2 e

-- Chronology is an additional input, not encoded in the unordered variation test.
def observedRise (w : Response) (first : Bool) : Bool :=
  !observe w first && observe w (!first)
theorem order_changes_rise :
    observedRise arising false = true ∧ observedRise arising true = false := by decide
theorem variation_not_rise : varies ceasing = true ∧ observedRise ceasing false = false := by decide
theorem no_rise_decoder_without_order :
    ¬ ∃ f : Response → Bool, ∀ w c, f w = observedRise w c := by
  intro ⟨f,h⟩
  have e : observedRise arising false = observedRise arising true := (h arising false).symm.trans (h arising true)
  exact Bool.noConfusion e

#eval Lean.versionString
#print axioms absent_no_variation
#print axioms varies_not_absent
#print axioms varies_present
#print axioms absence_present_complement
#print axioms absent_all_obs
#print axioms variation_two_obs
#print axioms variation_has_witness
#print axioms counter_converse
#print axioms counter_absence
#print axioms opposite_direction
#print axioms equal_variation_not_equal_observation
#print axioms meaning_absent_rule
#print axioms meaning_variation_rule
#print axioms meaning_update_world
#print axioms meaning_update_context
#print axioms meaning_update_aim
#print axioms meaning_update_obs
#print axioms aim_update_meaning
#print axioms aim_update_obs
#print axioms aim_update_claim
#print axioms meaning_correction_changes_claim
#print axioms meaning_correction_preserves_obs
#print axioms aim_distinct_same_claim
#print axioms same_token_different_meaning
#print axioms same_obs_different_meaning
#print axioms same_obs_different_aim
#print axioms no_meaning_decoder_token
#print axioms no_meaning_decoder_obs
#print axioms no_aim_decoder_obs
#print axioms no_claim_decoder_obs
#print axioms same_aim_not_truth
#print axioms no_claim_decoder_aim
#print axioms same_meaning_not_same_aim
#print axioms same_aim_not_same_meaning
#print axioms absence_objection_scoped
#print axioms variation_reading_not_absence
#print axioms no_universal_objection
#print axioms one_obs_same_diff_variation
#print axioms no_variation_decoder_single_obs
#print axioms two_obs_reconstruct
#print axioms full_obs_not_decode_meaning
#print axioms full_obs_not_decode_aim
#print axioms missing_obs_ambiguous
#print axioms correction_not_permission
#print axioms latent_marker_ambiguity
#print axioms varying_with_constant_marker
#print axioms no_hidden_decoder_response
#print axioms order_changes_rise
#print axioms variation_not_rise
#print axioms no_rise_decoder_without_order
end Madhyamaka.Ch24V07
