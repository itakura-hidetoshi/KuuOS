import Lean
namespace Madhyamaka.Ch26V04
-- An operational analogy, not a definition of Buddhist vedanā or tṛṣṇā.
inductive Tone where
  | pleasant | unpleasant | neutral
  deriving DecidableEq, Repr
inductive Aim where
  | repeat | separate | maintain
  deriving DecidableEq, Repr
def feel {X C : Type} (evaluate : X → C → Tone) (contact : Bool) (x : X) (c : C) :
    Option Tone := if contact then some (evaluate x c) else none
def report (readable : Bool) (f : Option Tone) := if readable then f else none
theorem no_episode_contact_no_feeling {X C : Type} (e : X → C → Tone) (x : X) (c : C) :
    feel e false x c = none := rfl
theorem realized_episode_feeling {X C : Type} (e : X → C → Tone) (x : X) (c : C) :
    feel e true x c = some (e x c) := rfl
theorem feeling_requires_contact {X C : Type} (e : X → C → Tone)
    (b : Bool) (x : X) (c : C) (t : Tone) (h : feel e b x c = some t) : b = true := by
  cases b <;> simp_all [feel]
theorem readable_preserves (f : Option Tone) : report true f = f := rfl
theorem unreadable_missing (f : Option Tone) : report false f = none := rfl
theorem missed_feeling_possible : report false (some Tone.pleasant) = report false none := rfl
theorem neutral_not_missing : some Tone.neutral ≠ (none : Option Tone) := by decide
theorem neutral_not_pleasant : Tone.neutral ≠ Tone.pleasant := by decide
theorem neutral_not_unpleasant : Tone.neutral ≠ Tone.unpleasant := by decide
theorem positive_report_requires_readable (r : Bool) (f : Option Tone) (t : Tone)
    (h : report r f = some t) : r = true ∧ f = some t := by
  cases r <;> simp_all [report]
def contextTone (x context : Bool) : Tone :=
  if x == context then Tone.pleasant else Tone.unpleasant
theorem same_contact_different_context :
    feel contextTone true true true ≠ feel contextTone true true false := by decide
theorem different_objects_same_tone :
    feel contextTone true true true = feel contextTone true false false := rfl
def Factors {X Y Z : Type} (f : X → Y) (g : X → Z) :=
  ∃ h : Y → Z, ∀ x, g x = h (f x)
theorem factor_constant {X Y Z : Type} (f : X → Y) (g : X → Z) (h : Factors f g)
    (x y : X) (eq : f x = f y) : g x = g y := by
  obtain ⟨k,hk⟩ := h; rw [hk x,hk y,eq]
theorem contact_alone_not_factor :
    ¬ Factors (fun _ : Bool => true) (fun c => feel contextTone true true c) := by
  intro h
  exact same_contact_different_context (factor_constant _ _ h true false rfl)
def aimOf : Tone → Aim
  | .pleasant => .repeat
  | .unpleasant => .separate
  | .neutral => .maintain
def crave (attached : Bool) (f : Option Tone) : Option Aim :=
  if attached then f.map aimOf else none
theorem pleasant_repeat : crave true (some .pleasant) = some .repeat := rfl
theorem unpleasant_separate : crave true (some .unpleasant) = some .separate := rfl
theorem neutral_maintain : crave true (some .neutral) = some .maintain := rfl
theorem no_attachment (f : Option Tone) : crave false f = none := rfl
theorem missing_no_crave_in_model (a : Bool) : crave a none = none := by cases a <;> rfl
theorem same_tone_different_craving :
    crave true (some .pleasant) ≠ crave false (some .pleasant) := by decide
theorem tone_alone_not_factor :
    ¬ Factors (fun _ : Bool => some Tone.pleasant) (fun b => crave b (some .pleasant)) := by
  intro h
  exact same_tone_different_craving (factor_constant _ _ h true false rfl)
theorem craving_needs_tone (a : Bool) (f : Option Tone) (d : Aim)
    (h : crave a f = some d) : ∃ t, f = some t := by
  cases f with
  | none => rw [missing_no_crave_in_model] at h; contradiction
  | some t => exact ⟨t,rfl⟩
theorem craving_needs_attachment (a : Bool) (f : Option Tone) (d : Aim)
    (h : crave a f = some d) : a = true := by
  cases a <;> simp_all [crave]
-- A reported tone is neither a reward nor an authority. These are separate functions/inputs.
def score (goalMatches : Bool) (_t : Tone) : Int := if goalMatches then 1 else -1
theorem equal_tone_different_score : score true .neutral ≠ score false .neutral := by decide
theorem distinct_tones_equal_score : score true .pleasant = score true .unpleasant := rfl
def selected (ordinaryGoal cravingPresent : Bool) := ordinaryGoal || cravingPresent
def permitted (selectedAction descent authority : Bool) :=
  selectedAction && descent && authority
def executed (permission feasible attempt : Bool) := permission && feasible && attempt
theorem ordinary_action_without_craving : selected true false = true := rfl
theorem craving_without_permission : selected false true = true ∧ permitted true false true = false := by decide
theorem preference_not_authority : selected false true = true ∧ permitted true true false = false := by decide
theorem permission_not_execution : permitted true true true = true ∧ executed true false true = false := by decide
theorem permission_no_attempt : executed true true false = false := rfl
theorem execution_requires_permission (p f a : Bool) (h : executed p f a = true) : p = true := by
  cases p <;> cases f <;> cases a <;> simp_all [executed]
theorem execution_requires_attempt (p f a : Bool) (h : executed p f a = true) : a = true := by
  cases p <;> cases f <;> cases a <;> simp_all [executed]
theorem execution_requires_feasible (p f a : Bool) (h : executed p f a = true) : f = true := by
  cases p <;> cases f <;> cases a <;> simp_all [executed]
theorem authorized_ordinary_action : executed (permitted (selected true false) true true) true true = true := rfl
-- Counterfactual response: directly changing attachment differs from removing contact.
theorem remove_attachment_preserves_feeling :
    feel contextTone true true true = some .pleasant ∧ crave false (feel contextTone true true true) = none := by decide
theorem remove_contact_in_model :
    feel contextTone false true true = none ∧ crave true (feel contextTone false true true) = none := by decide
theorem desire_may_remain_unobserved :
    report false (some .pleasant) = none ∧ crave true (some .pleasant) = some .repeat := by decide
-- The present craving and prior retained tendency are separate; withdrawing input need not reset history.
def tendency (old newCrave release : Bool) := (old || newCrave) && !release
theorem old_tendency_survives_no_new : tendency true false false = true := rfl
theorem release_removes_old : tendency true false true = false := rfl
theorem no_tendency_not_no_action : tendency false false true = false ∧ selected true false = true := by decide
-- Two models agree at observed contexts but differ under intervention.
def naturalDirect (u : Bool) := (u,u)
def naturalCommon (u : Bool) := (u,u)
def forceDirect (_u t : Bool) := (t,t)
def forceCommon (u t : Bool) := (t,u)
theorem natural_observation_same (u : Bool) : naturalDirect u = naturalCommon u := rfl
theorem intervention_discriminates : forceDirect false true ≠ forceCommon false true := by decide
def mutualSupport (valuation desire : Bool) := valuation = desire ∧ desire = valuation
theorem circular_two_solutions : mutualSupport false false ∧ mutualSupport true true := by
  exact ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
-- Evidence for confirmed absence is not inferred from a failed read.
inductive Evidence (f : Option Tone) where
  | missing : Evidence f
  | observed (t : Tone) (h : f = some t) : Evidence f
  | confirmedAbsent (h : f = none) : Evidence f
theorem absence_ne_observed {f : Option Tone} (h : f = none) (t : Tone) : f ≠ some t := by
  rw [h]; intro e; cases e
theorem missing_does_not_exclude_feeling : Nonempty (Evidence (some Tone.neutral)) :=
  ⟨Evidence.missing⟩
theorem missing_does_not_exclude_absence : Nonempty (Evidence none) := ⟨Evidence.missing⟩
theorem no_factor_of_collision {X Y Z : Type} (f : X → Y) (g : X → Z)
    (x y : X) (h : f x = f y) (ne : g x ≠ g y) : ¬ Factors f g :=
  fun fac => ne (factor_constant f g fac x y h)
theorem factor_iff_section {X Y Z : Type} (f : X → Y) (g : X → Z)
    (pick : Y → X) (sec : ∀ y, f (pick y) = y) :
    Factors f g ↔ ∀ x y, f x = f y → g x = g y := by
  constructor
  · intro h x y eq; exact factor_constant f g h x y eq
  · intro h; refine ⟨fun y => g (pick y),?_⟩
    intro x; exact h x (pick (f x)) (sec (f x)).symm
theorem reported_tone_not_factor :
    ¬ Factors (fun f : Option Tone => report false f) (fun f => f) :=
  no_factor_of_collision _ _ (some Tone.neutral) none rfl (by decide)
theorem craving_not_authority_factor :
    ¬ Factors (fun _ : Bool => crave true (some .pleasant)) (fun a => permitted true true a) :=
  no_factor_of_collision _ _ true false rfl (by decide)
theorem reward_not_permission_factor :
    ¬ Factors (fun _ : Bool => score true .pleasant) (fun a => permitted true true a) :=
  no_factor_of_collision _ _ true false rfl (by decide)
theorem same_selection_distinct_motive :
    selected true false = selected false true ∧ true ≠ false := by decide
theorem motive_not_factor :
    ¬ Factors (fun p : Bool × Bool => selected p.1 p.2) (fun p => p.1) :=
  no_factor_of_collision _ _ (true,false) (false,true) rfl (by decide)
theorem ordinary_goal_with_craving : selected true true = true ∧ crave true (some .pleasant) = some .repeat := by decide
theorem absent_craving_no_authority : crave false (some .pleasant) = none ∧ permitted true true false = false := by decide
theorem contextual_craving_factors (a : Bool) :
    Factors (fun f : Option Tone => f) (fun f => crave a f) := ⟨crave a,fun _ => rfl⟩
#eval Lean.versionString
#print axioms no_episode_contact_no_feeling
#print axioms realized_episode_feeling
#print axioms feeling_requires_contact
#print axioms readable_preserves
#print axioms unreadable_missing
#print axioms missed_feeling_possible
#print axioms neutral_not_missing
#print axioms neutral_not_pleasant
#print axioms neutral_not_unpleasant
#print axioms positive_report_requires_readable
#print axioms same_contact_different_context
#print axioms different_objects_same_tone
#print axioms factor_constant
#print axioms contact_alone_not_factor
#print axioms pleasant_repeat
#print axioms unpleasant_separate
#print axioms neutral_maintain
#print axioms no_attachment
#print axioms missing_no_crave_in_model
#print axioms same_tone_different_craving
#print axioms tone_alone_not_factor
#print axioms craving_needs_tone
#print axioms craving_needs_attachment
#print axioms equal_tone_different_score
#print axioms distinct_tones_equal_score
#print axioms ordinary_action_without_craving
#print axioms craving_without_permission
#print axioms preference_not_authority
#print axioms permission_not_execution
#print axioms permission_no_attempt
#print axioms execution_requires_permission
#print axioms execution_requires_attempt
#print axioms execution_requires_feasible
#print axioms authorized_ordinary_action
#print axioms remove_attachment_preserves_feeling
#print axioms remove_contact_in_model
#print axioms desire_may_remain_unobserved
#print axioms old_tendency_survives_no_new
#print axioms release_removes_old
#print axioms no_tendency_not_no_action
#print axioms natural_observation_same
#print axioms intervention_discriminates
#print axioms circular_two_solutions
#print axioms absence_ne_observed
#print axioms missing_does_not_exclude_feeling
#print axioms missing_does_not_exclude_absence
#print axioms no_factor_of_collision
#print axioms factor_iff_section
#print axioms reported_tone_not_factor
#print axioms craving_not_authority_factor
#print axioms reward_not_permission_factor
#print axioms same_selection_distinct_motive
#print axioms motive_not_factor
#print axioms ordinary_goal_with_craving
#print axioms absent_craving_no_authority
#print axioms contextual_craving_factors
end Madhyamaka.Ch26V04
