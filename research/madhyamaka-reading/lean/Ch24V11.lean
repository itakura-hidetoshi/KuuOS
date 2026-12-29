import Lean
namespace Madhyamaka.Ch24V11
inductive Grasp where
  | conditional | nihilist | reify | unknown
  deriving DecidableEq, Repr
inductive Command where
  | allow | deny | hold
  deriving DecidableEq, Repr

def observe (p seen : Bool) : Option Bool :=
  if seen then some p else none
def judge (g : Grasp) (o : Option Bool) : Command :=
  match g with
  | .conditional => match o with
    | some true => .allow
    | some false => .deny
    | none => .hold
  | .nihilist => .deny
  | .reify => .allow
  | .unknown => .hold

-- Operational error, not a definition of Buddhist wrong view.
def mismatch (p : Bool) (d : Command) : Bool :=
  match d with
  | .allow => !p
  | .deny => p
  | .hold => false

-- Independent susceptibility and execution; background outcome is separate.
def localLoss (p : Bool) (d : Command) (executed exposed : Bool) : Bool :=
  match d with
  | .allow => executed && exposed && !p
  | .deny => executed && exposed && p
  | .hold => false
def totalLoss (p : Bool) (d : Command) (executed exposed other : Bool) : Bool :=
  localLoss p d executed exposed || other

theorem observed_true : observe true true = some true := rfl
theorem observed_false : observe false true = some false := rfl
theorem missing (p : Bool) : observe p false = none := by cases p <;> rfl
theorem missing_same_two_worlds : observe true false = observe false false := rfl
theorem missing_not_negative : observe false false ≠ observe false true := by decide
theorem observed_decode (p : Bool) : observe p true = some p := by cases p <;> rfl
theorem conditional_exact (p : Bool) : judge .conditional (observe p true) = (if p then .allow else .deny) := by cases p <;> rfl
theorem conditional_hold_missing (p : Bool) : judge .conditional (observe p false) = .hold := by cases p <;> rfl
theorem nihilist_constant (o : Option Bool) : judge .nihilist o = .deny := rfl
theorem reify_constant (o : Option Bool) : judge .reify o = .allow := rfl
theorem unknown_constant (o : Option Bool) : judge .unknown o = .hold := rfl

theorem conditional_no_mismatch (p seen : Bool) :
  mismatch p (judge .conditional (observe p seen)) = false := by
  cases p <;> cases seen <;> rfl
theorem nihilist_error (p seen : Bool) :
  mismatch p (judge .nihilist (observe p seen)) = p := rfl
theorem reify_error (p seen : Bool) :
  mismatch p (judge .reify (observe p seen)) = !p := rfl
theorem unknown_no_mismatch (p seen : Bool) :
  mismatch p (judge .unknown (observe p seen)) = false := rfl
theorem unknown_not_complete : judge .unknown (some true) ≠ judge .conditional (some true) := by decide
theorem nihilist_accidental : judge .nihilist (some false) = judge .conditional (some false) := rfl
theorem reify_accidental : judge .reify (some true) = judge .conditional (some true) := rfl
theorem nihilist_fails_other : judge .nihilist (some true) ≠ judge .conditional (some true) := by decide
theorem reify_fails_other : judge .reify (some false) ≠ judge .conditional (some false) := by decide

theorem no_grasp_decoder :
    ¬ ∃ f : Option Bool → Command → Grasp, ∀ g o, f o (judge g o) = g := by
  rintro ⟨f,h⟩
  have a := h Grasp.conditional (some true)
  have b := h Grasp.reify (some true)
  change f (some true) Command.allow = Grasp.conditional at a
  change f (some true) Command.allow = Grasp.reify at b
  cases a.symm.trans b

theorem local_loss_factor (p : Bool) (d : Command) (e x : Bool) :
  localLoss p d e x = (e && x && mismatch p d) := by
  cases p <;> cases d <;> cases e <;> cases x <;> rfl
theorem no_execution_no_local_loss (p : Bool) (d : Command) (x : Bool) :
  localLoss p d false x = false := by cases d <;> rfl
theorem no_exposure_no_local_loss (p : Bool) (d : Command) (e : Bool) :
  localLoss p d e false = false := by cases d <;> cases e <;> rfl
theorem hold_no_local_loss (p e x : Bool) : localLoss p .hold e x = false := rfl
theorem fully_exposed_loss_matches (p : Bool) (d : Command) :
  localLoss p d true true = mismatch p d := by cases d <;> rfl
theorem conditional_local_safe (p seen e x : Bool) :
  localLoss p (judge .conditional (observe p seen)) e x = false := by
  rw [local_loss_factor, conditional_no_mismatch]
  cases e <;> cases x <;> rfl
theorem nihilist_local_loss (p seen e x : Bool) :
  localLoss p (judge .nihilist (observe p seen)) e x = (e && x && p) := rfl
theorem reify_local_loss (p seen e x : Bool) :
  localLoss p (judge .reify (observe p seen)) e x = (e && x && !p) := rfl
theorem bad_grasp_without_loss :
  localLoss true (judge .nihilist (some true)) false true = false := rfl
theorem correct_grasp_other_loss :
  totalLoss true (judge .conditional (some true)) true true true = true := rfl
theorem loss_without_local_error :
  totalLoss true .allow true true true = true ∧ mismatch true .allow = false := by decide
theorem no_cause_decoder :
  ¬ ∃ f : Bool → Bool, ∀ p d e x b, f (totalLoss p d e x b) = localLoss p d e x := by
  rintro ⟨f,h⟩
  have a := h true Command.deny true true false
  have b := h true Command.allow true true true
  change f true = true at a
  change f true = false at b
  cases a.symm.trans b

-- Correction changes the representation, not the support or its observation.
structure Situation where
  support : Bool
  seen : Bool
  grasp : Grasp
  deriving DecidableEq, Repr
def revise (s : Situation) : Situation := { s with grasp := .conditional }
def readCommand (s : Situation) := judge s.grasp (observe s.support s.seen)
theorem revise_support (s : Situation) : (revise s).support = s.support := rfl
theorem revise_observation (s : Situation) :
  observe (revise s).support (revise s).seen = observe s.support s.seen := rfl
theorem revise_mismatch (s : Situation) :
  mismatch (revise s).support (readCommand (revise s)) = false :=
  conditional_no_mismatch s.support s.seen
theorem revise_idempotent (s : Situation) : revise (revise s) = revise s := by cases s <;> rfl
theorem correction_can_change_command :
  readCommand (revise ⟨true,true,.nihilist⟩) ≠ readCommand ⟨true,true,.nihilist⟩ := by decide
theorem correction_can_keep_command :
  readCommand (revise ⟨true,true,.reify⟩) = readCommand ⟨true,true,.reify⟩ := rfl
theorem correction_not_authority (s : Situation) (e : Bool) :
  (revise s).support = s.support ∧ (e = true ∨ e = false) := by
  constructor
  · rfl
  · cases e <;> simp

-- Extension: the observed reading need not be the true support.
def sampled (q seen : Bool) : Option Bool := if seen then some q else none
theorem false_positive_mismatch :
  mismatch false (judge .conditional (sampled true true)) = true := rfl
theorem false_negative_mismatch :
  mismatch true (judge .conditional (sampled false true)) = true := rfl
theorem accurate_sample_safe (p q seen : Bool) (h : p = q) :
  mismatch p (judge .conditional (sampled q seen)) = false := by
  subst q
  exact conditional_no_mismatch p seen

-- A second toy environment: a needed service has a deadline.
-- Success is a state transition, independently of mismatch's definition.
inductive Result where
  | served | unserved | exposed
  deriving DecidableEq, Repr
def transition (needed : Bool) (d : Command) (executed deadline : Bool) : Result :=
  if executed && (d == .allow) then
    if needed then .served else .exposed
  else if deadline && needed then .unserved else .served
def endpointLoss (r : Result) : Bool :=
  match r with
  | .served => false
  | .unserved | .exposed => true
theorem urgent_hold_loss :
  endpointLoss (transition true .hold false true) = true := rfl
theorem nonurgent_hold_no_loss :
  endpointLoss (transition true .hold false false) = false := rfl
theorem correction_not_enough_missing :
  endpointLoss (transition true (readCommand (revise ⟨true,false,.nihilist⟩)) false true) = true := rfl
theorem correction_can_avoid_loss :
  endpointLoss (transition true (readCommand ⟨true,true,.nihilist⟩) true true) = true ∧
  endpointLoss (transition true (readCommand (revise ⟨true,true,.nihilist⟩)) true true) = false := by decide
theorem erroneous_sample_can_expose :
  transition false (judge .conditional (sampled true true)) true false = .exposed := rfl
theorem same_outcome_different_process :
  transition true .hold false true = transition true .deny true true := rfl

structure RequestState where
  situation : Situation
  authorized : Bool
def reviseRequest (r : RequestState) : RequestState :=
  { r with situation := revise r.situation }
theorem revise_keeps_authority (r : RequestState) :
  (reviseRequest r).authorized = r.authorized := rfl
theorem correct_without_authority :
  readCommand (reviseRequest ⟨⟨true,true,.nihilist⟩,false⟩).situation = .allow ∧
  (reviseRequest ⟨⟨true,true,.nihilist⟩,false⟩).authorized = false := by decide

end Madhyamaka.Ch24V11
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V11.observed_true
#print axioms Madhyamaka.Ch24V11.observed_false
#print axioms Madhyamaka.Ch24V11.missing
#print axioms Madhyamaka.Ch24V11.missing_same_two_worlds
#print axioms Madhyamaka.Ch24V11.missing_not_negative
#print axioms Madhyamaka.Ch24V11.observed_decode
#print axioms Madhyamaka.Ch24V11.conditional_exact
#print axioms Madhyamaka.Ch24V11.conditional_hold_missing
#print axioms Madhyamaka.Ch24V11.nihilist_constant
#print axioms Madhyamaka.Ch24V11.reify_constant
#print axioms Madhyamaka.Ch24V11.unknown_constant
#print axioms Madhyamaka.Ch24V11.conditional_no_mismatch
#print axioms Madhyamaka.Ch24V11.nihilist_error
#print axioms Madhyamaka.Ch24V11.reify_error
#print axioms Madhyamaka.Ch24V11.unknown_no_mismatch
#print axioms Madhyamaka.Ch24V11.unknown_not_complete
#print axioms Madhyamaka.Ch24V11.nihilist_accidental
#print axioms Madhyamaka.Ch24V11.reify_accidental
#print axioms Madhyamaka.Ch24V11.nihilist_fails_other
#print axioms Madhyamaka.Ch24V11.reify_fails_other
#print axioms Madhyamaka.Ch24V11.no_grasp_decoder
#print axioms Madhyamaka.Ch24V11.local_loss_factor
#print axioms Madhyamaka.Ch24V11.no_execution_no_local_loss
#print axioms Madhyamaka.Ch24V11.no_exposure_no_local_loss
#print axioms Madhyamaka.Ch24V11.hold_no_local_loss
#print axioms Madhyamaka.Ch24V11.fully_exposed_loss_matches
#print axioms Madhyamaka.Ch24V11.conditional_local_safe
#print axioms Madhyamaka.Ch24V11.nihilist_local_loss
#print axioms Madhyamaka.Ch24V11.reify_local_loss
#print axioms Madhyamaka.Ch24V11.bad_grasp_without_loss
#print axioms Madhyamaka.Ch24V11.correct_grasp_other_loss
#print axioms Madhyamaka.Ch24V11.loss_without_local_error
#print axioms Madhyamaka.Ch24V11.no_cause_decoder
#print axioms Madhyamaka.Ch24V11.revise_support
#print axioms Madhyamaka.Ch24V11.revise_observation
#print axioms Madhyamaka.Ch24V11.revise_mismatch
#print axioms Madhyamaka.Ch24V11.revise_idempotent
#print axioms Madhyamaka.Ch24V11.correction_can_change_command
#print axioms Madhyamaka.Ch24V11.correction_can_keep_command
#print axioms Madhyamaka.Ch24V11.correction_not_authority
#print axioms Madhyamaka.Ch24V11.false_positive_mismatch
#print axioms Madhyamaka.Ch24V11.false_negative_mismatch
#print axioms Madhyamaka.Ch24V11.accurate_sample_safe
#print axioms Madhyamaka.Ch24V11.urgent_hold_loss
#print axioms Madhyamaka.Ch24V11.nonurgent_hold_no_loss
#print axioms Madhyamaka.Ch24V11.correction_not_enough_missing
#print axioms Madhyamaka.Ch24V11.correction_can_avoid_loss
#print axioms Madhyamaka.Ch24V11.erroneous_sample_can_expose
#print axioms Madhyamaka.Ch24V11.same_outcome_different_process
#print axioms Madhyamaka.Ch24V11.revise_keeps_authority
#print axioms Madhyamaka.Ch24V11.correct_without_authority
