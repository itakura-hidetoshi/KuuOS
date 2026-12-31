import Lean
namespace Madhyamaka.Ch26V01
-- Operational models only: neither ignorance nor karma is defined by these bits.
def Injective {A B : Type} (f : A → B) := ∀ x y, f x = f y → x = y
def Accurate {W O : Type} (obs : W → O) (est : O → W) := ∀ w, est (obs w) = w
theorem collision_no_joint {W O : Type} (obs : W → O) (est : O → W)
    (a b : W) (ne : a ≠ b) (same : obs a = obs b) :
    ¬ (est (obs a) = a ∧ est (obs b) = b) := by
  intro h; exact ne (h.1.symm.trans ((congrArg est same).trans h.2))
theorem accurate_requires_injective {W O : Type} (obs : W → O) (est : O → W) (h : Accurate obs est) :
    Injective obs := fun a b e => (h a).symm.trans ((congrArg est e).trans (h b))
theorem full_obs_bad_est : Injective (fun w : Bool => w) ∧
    ¬ Accurate (fun w : Bool => w) (fun o => !o) := by
  exact ⟨fun _ _ e => e, fun h => Bool.noConfusion (h false)⟩
theorem accurate_identity : Accurate (fun w : Bool => w) id := fun _ => rfl
theorem nonempty_obs_can_collide :
    (fun _ : Bool => some false) true = (fun _ : Bool => some false) false ∧ true ≠ false := by decide
def Missing {W : Type} (b : Option W) := b = none
def Error {W : Type} (b : Option W) (w : W) := ∃ x, b = some x ∧ x ≠ w
def Correct {W : Type} (b : Option W) (w : W) := b = some w
theorem missing_not_error {W : Type} (b : Option W) (w : W) :
    Missing b → ¬ Error b w := by
  intro hm he; obtain ⟨x,hx,_⟩ := he; rw [hm] at hx; cases hx
theorem missing_not_correct {W : Type} (b : Option W) (w : W) :
    Missing b → ¬ Correct b w := by
  intro hm hc; unfold Correct at hc; rw [hm] at hc; cases hc
theorem error_not_missing {W : Type} (b : Option W) (w : W) :
    Error b w → ¬ Missing b := fun e m => missing_not_error b w m e
theorem correct_not_error {W : Type} (b : Option W) (w : W) :
    Correct b w → ¬ Error b w := by
  intro hc he; obtain ⟨x,hx,ne⟩ := he
  unfold Correct at hc
  rw [hc] at hx
  exact ne (Option.some.inj hx).symm
theorem error_not_correct {W : Type} (b : Option W) (w : W) :
    Error b w → ¬ Correct b w := fun e c => correct_not_error b w c e
theorem missing_error_correct_exhaustive {W : Type} (b : Option W) (w : W) :
    Missing b ∨ Error b w ∨ Correct b w := by
  classical
  cases b with
  | none => exact Or.inl rfl
  | some a =>
    by_cases h : a = w
    · exact Or.inr (Or.inr (congrArg some h))
    · exact Or.inr (Or.inl ⟨a,rfl,h⟩)
-- A scoped decoder with independent history. The whole input, not merely obs, matters.
def estimateWith (o : Bool) (history : Bool) := o || history
theorem same_observation_history_difference : estimateWith false false ≠ estimateWith false true := by decide
theorem extra_observation_retains {W O X : Type} (obs : W → O) (extra : W → X) (est : O → W)
    (h : Accurate obs est) : Accurate (fun w => (obs w,extra w)) (fun p => est p.1) :=
  h
theorem separating_extra_repairs :
    Accurate (fun w : Bool => (false,w)) (fun p => p.2) := fun _ => rfl
-- Action contains two fields: an ordinary activity and a specified risky formation.
structure Action where
  ordinary : Bool
  formation : Bool
  deriving DecidableEq
-- error bit is computed from belief and world, not a definition of avidya.
def wrong (b w : Bool) := b != w
def form (belief world goal habit feasible : Bool) : Action :=
  ⟨goal && feasible, ((wrong belief world && goal) || habit) && feasible⟩
def necessaryForm (belief world goal feasible : Bool) : Action :=
  ⟨goal && feasible, wrong belief world && (goal && feasible)⟩
theorem wrong_iff (b w : Bool) : wrong b w = true ↔ b ≠ w := by
  cases b <;> cases w <;> unfold wrong <;> decide
theorem correct_no_wrong (w : Bool) : wrong w w = false := by cases w <;> rfl
theorem no_feasible_stops_form (b w g h : Bool) :
    form b w g h false = ⟨false,false⟩ := by
  cases b <;> cases w <;> cases g <;> cases h <;> rfl
theorem independent_goal_activity (b w h : Bool) :
    (form b w true h true).ordinary = true := rfl
theorem correct_still_ordinary (w h : Bool) : (form w w true h true).ordinary = true := rfl
theorem correct_habit_persists (w g : Bool) :
    (form w w g true true).formation = true := by cases w <;> cases g <;> rfl
theorem scoped_correct_stops (w g f : Bool) :
    (necessaryForm w w g f).formation = false := by cases w <;> rfl
theorem scoped_ordinary_continues (w : Bool) :
    necessaryForm w w true true = ⟨true,false⟩ := by cases w <;> rfl
theorem wrong_not_enough_goal (b w : Bool) :
    (necessaryForm b w false true).formation = false := by cases b <;> cases w <;> rfl
theorem wrong_not_enough_feasibility (b w g : Bool) :
    (necessaryForm b w g false).formation = false := by cases b <;> cases w <;> cases g <;> rfl
theorem necessary_form_exact (b w g f : Bool) :
    (necessaryForm b w g f).formation = true ↔ b ≠ w ∧ g = true ∧ f = true := by
  cases b <;> cases w <;> cases g <;> cases f <;> unfold necessaryForm wrong <;> decide
theorem form_when_wrong_goal (b w : Bool) (ne : b ≠ w) :
    (form b w true false true).formation = true := by
  have h := (wrong_iff b w).mpr ne
  unfold form; rw [h]; rfl
theorem wrong_removal_effect (b w : Bool) (ne : b ≠ w) :
    (form b w true false true).formation ≠ (form w w true false true).formation := by
  rw [form_when_wrong_goal b w ne]
  cases w <;> decide
theorem belief_change_held_by_habit (b w g : Bool) :
    (form b w g true true).formation = (form w w g true true).formation := by
  cases b <;> cases w <;> cases g <;> rfl
theorem same_belief_diff_goal :
    (form false false true false true).ordinary ≠ (form false false false false true).ordinary := by decide
theorem same_belief_diff_feasibility :
    (form false false true false true).ordinary ≠ (form false false true false false).ordinary := by decide
theorem same_belief_diff_habit :
    (form false false false true true).formation ≠ (form false false false false true).formation := by decide
-- Structural regime: other context fixed, change only belief.
def run {W B A E : Type} (pi : B → A) (T : W → A → E → W)
    (w : W) (b : B) (e : E) := T w (pi b) e
theorem same_action_same_outcome {W B A E : Type} (pi : B → A) (T : W → A → E → W)
    (w : W) (b c : B) (e : E) (h : pi b = pi c) :
    run pi T w b e = run pi T w c e := by unfold run; rw [h]
theorem different_outcome_requires_action_change {W B A E : Type} (pi : B → A) (T : W → A → E → W)
    (w : W) (b c : B) (e : E) (h : run pi T w b e ≠ run pi T w c e) :
    pi b ≠ pi c := fun eq => h (same_action_same_outcome pi T w b c e eq)
theorem action_change_sufficient_if_separating {W B A E : Type} (pi : B → A) (T : W → A → E → W)
    (w : W) (b c : B) (e : E) (sep : Injective (fun a => T w a e))
    (h : pi b ≠ pi c) : run pi T w b e ≠ run pi T w c e :=
  fun eq => h (sep _ _ eq)
theorem action_change_not_outcome : run id (fun (_:Bool) (_:Bool) (_:Unit) => false) true false () =
    run id (fun (_:Bool) (_:Bool) (_:Unit) => false) true true () ∧ false ≠ true := by decide
theorem same_action_different_external :
    run id (fun (_:Bool) (_:Bool) (e:Bool) => e) false true false ≠
    run id (fun (_:Bool) (_:Bool) (e:Bool) => e) false true true := by decide
theorem same_action_different_world :
    run id (fun (w:Bool) (_:Bool) (_:Unit) => w) false true () ≠
    run id (fun (w:Bool) (_:Bool) (_:Unit) => w) true true () := by decide
theorem observation_change_not_policy :
    (fun (_ : Bool) => true) (false : Bool) = (fun (_ : Bool) => true) true ∧ false ≠ true := by decide
-- A stored habit may be formed from an earlier mistaken action and persist.
def latch (old : Bool) (a : Action) := old || a.formation
def first : Action := form false true true false true
def priorHabit : Bool := latch false first
theorem first_formation : first.formation = true := rfl
theorem first_latches : priorHabit = true := rfl
theorem corrected_state_still_formed :
    (form true true true priorHabit true).formation = true := rfl
theorem direct_reset_stops_with_correct_belief :
    (form true true true false true).formation = false := rfl
theorem latch_persists_after_no_action : latch true ⟨false,false⟩ = true := rfl
theorem correction_is_not_habit_reset : priorHabit ≠ false := by decide
-- Alternative causes vs necessary gate, not a universal Buddhist causal law.
def Gate (i c : Bool) := i && c
def Alt (i c : Bool) := i || c
theorem gate_cessation (c : Bool) : Gate false c = false := rfl
theorem gate_not_sufficient : Gate true false = false := rfl
theorem alt_contributes : Alt true false ≠ Alt false false := by decide
theorem alt_removal_not_sufficient : Alt false true = true := rfl
theorem alt_joint_removal : Alt false false = false := rfl
theorem cessation_exact_for_gate (i c : Bool) :
    Gate i c = false ↔ i = false ∨ c = false := by cases i <;> cases c <;> unfold Gate <;> decide
theorem cessation_exact_for_alt (i c : Bool) :
    Alt i c = false ↔ i = false ∧ c = false := by cases i <;> cases c <;> decide
#eval Lean.versionString
#print axioms collision_no_joint
#print axioms accurate_requires_injective
#print axioms full_obs_bad_est
#print axioms accurate_identity
#print axioms nonempty_obs_can_collide
#print axioms missing_not_error
#print axioms missing_not_correct
#print axioms error_not_missing
#print axioms correct_not_error
#print axioms error_not_correct
#print axioms missing_error_correct_exhaustive
#print axioms same_observation_history_difference
#print axioms extra_observation_retains
#print axioms separating_extra_repairs
#print axioms wrong_iff
#print axioms correct_no_wrong
#print axioms no_feasible_stops_form
#print axioms independent_goal_activity
#print axioms correct_still_ordinary
#print axioms correct_habit_persists
#print axioms scoped_correct_stops
#print axioms scoped_ordinary_continues
#print axioms wrong_not_enough_goal
#print axioms wrong_not_enough_feasibility
#print axioms necessary_form_exact
#print axioms form_when_wrong_goal
#print axioms wrong_removal_effect
#print axioms belief_change_held_by_habit
#print axioms same_belief_diff_goal
#print axioms same_belief_diff_feasibility
#print axioms same_belief_diff_habit
#print axioms same_action_same_outcome
#print axioms different_outcome_requires_action_change
#print axioms action_change_sufficient_if_separating
#print axioms action_change_not_outcome
#print axioms same_action_different_external
#print axioms same_action_different_world
#print axioms observation_change_not_policy
#print axioms first_formation
#print axioms first_latches
#print axioms corrected_state_still_formed
#print axioms direct_reset_stops_with_correct_belief
#print axioms latch_persists_after_no_action
#print axioms correction_is_not_habit_reset
#print axioms gate_cessation
#print axioms gate_not_sufficient
#print axioms alt_contributes
#print axioms alt_removal_not_sufficient
#print axioms alt_joint_removal
#print axioms cessation_exact_for_gate
#print axioms cessation_exact_for_alt
end Madhyamaka.Ch26V01
