import Lean
namespace Madhyamaka.Ch24V06
-- A stipulated outcome mechanism, not a moral or metaphysical theory.
structure Event where
  requested : Bool
  authorized : Bool
  performed : Bool
  enabling : Bool
  otherCause : Bool
  deriving DecidableEq, Repr
def executed (e : Event) : Bool := e.requested && e.authorized && e.performed
def outcome (e : Event) : Bool := (executed e && e.enabling) || e.otherCause
def withoutAct (e : Event) : Event := {e with performed := false}
def withAct (e : Event) : Event := {e with requested := true, authorized := true, performed := true}
theorem no_request_no_exec (e : Event) (h : e.requested = false) : executed e = false := by
  simp [executed,h]
theorem no_authority_no_exec (e : Event) (h : e.authorized = false) : executed e = false := by
  simp [executed,h]
theorem no_performance_no_exec (e : Event) (h : e.performed = false) : executed e = false := by
  simp [executed,h]
theorem execution_requires_all (e : Event) : executed e = true →
    e.requested = true ∧ e.authorized = true ∧ e.performed = true := by
  simp [executed,Bool.and_eq_true, and_assoc]
theorem all_exec (e : Event) (a : e.requested = true) (b : e.authorized = true)
    (c : e.performed = true) : executed e = true := by simp [executed,a,b,c]
theorem without_act_no_exec (e : Event) : executed (withoutAct e) = false := by simp [executed,withoutAct]
theorem without_act_outcome (e : Event) : outcome (withoutAct e) = e.otherCause := by
  rw [outcome,without_act_no_exec]
  rfl
theorem with_act_exec (e : Event) : executed (withAct e) = true := rfl
theorem with_act_outcome (e : Event) : outcome (withAct e) = (e.enabling || e.otherCause) := rfl
theorem no_enabling_no_other (e : Event) (a : e.enabling = false) (b : e.otherCause = false) :
    outcome e = false := by simp [outcome,a,b]
theorem independent_cause (e : Event) (h : e.otherCause = true) : outcome e = true := by
  simp [outcome,h]
theorem permission_not_exec : (Event.mk true true false true false).authorized = true ∧
    executed ⟨true,true,false,true,false⟩ = false := ⟨rfl,rfl⟩
theorem executed_not_outcome : executed ⟨true,true,true,false,false⟩ = true ∧
    outcome ⟨true,true,true,false,false⟩ = false := ⟨rfl,rfl⟩
theorem outcome_without_execution : outcome ⟨false,false,false,false,true⟩ = true ∧
    executed ⟨false,false,false,false,true⟩ = false := ⟨rfl,rfl⟩
def productive : Event := ⟨true,true,true,true,false⟩
def noActCause : Event := ⟨false,false,false,true,true⟩
def failedAct : Event := ⟨true,true,true,false,false⟩
theorem same_outcome_diff_exec : outcome productive = outcome noActCause ∧
    executed productive ≠ executed noActCause := ⟨rfl,by decide⟩
theorem no_exec_decoder : ¬ ∃ d : Bool → Bool, ∀ e, d (outcome e) = executed e := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h productive).symm.trans (h noActCause))
theorem same_exec_diff_outcome : executed productive = executed failedAct ∧
    outcome productive ≠ outcome failedAct := ⟨rfl,by decide⟩
theorem no_outcome_decoder : ¬ ∃ d : Bool → Bool, ∀ e, d (executed e) = outcome e := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h productive).symm.trans (h failedAct))
-- Conditional causal contrast, not automatically empirical attribution.
def contrast (e : Event) : Bool := outcome (withAct e) && !(outcome (withoutAct e))
def credited (e : Event) : Bool := executed e && outcome e && !(outcome (withoutAct e))
theorem contrast_rule (e : Event) : contrast e = (e.enabling && !e.otherCause) := by
  cases e with
  | mk a b c d f => cases a <;> cases b <;> cases c <;> cases d <;> cases f <;> rfl
theorem credit_rule (e : Event) : credited e = (executed e && e.enabling && !e.otherCause) := by
  cases e with
  | mk a b c d f =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases f <;> rfl
theorem credit_implies_exec (e : Event) : credited e = true → executed e = true := by
  rw [credit_rule]
  simp only [Bool.and_eq_true]
  intro h
  exact h.1.1
theorem credit_implies_contrast (e : Event) : credited e = true → contrast e = true := by
  rw [credit_rule,contrast_rule]
  simp [Bool.and_eq_true,and_assoc]
theorem contrast_not_actual_credit : contrast ⟨false,false,false,true,false⟩ = true ∧
    credited ⟨false,false,false,true,false⟩ = false := ⟨rfl,rfl⟩
theorem actual_but_other_not_credit : executed ⟨true,true,true,true,true⟩ = true ∧
    outcome ⟨true,true,true,true,true⟩ = true ∧
    credited ⟨true,true,true,true,true⟩ = false := ⟨rfl,rfl,rfl⟩
-- Same observed action and outcome can hide causal alternatives.
def observedPair (e : Event) : Bool × Bool := (executed e,outcome e)
def redundant : Event := ⟨true,true,true,true,true⟩
theorem same_pair_diff_credit : observedPair productive = observedPair redundant ∧
    credited productive ≠ credited redundant := ⟨rfl,by decide⟩
theorem no_credit_decoder : ¬ ∃ d : Bool × Bool → Bool, ∀ e, d (observedPair e) = credited e := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h productive).symm.trans (h redundant))
-- A supplied assessment criterion, not a proof that every criterion is valid.
def assess (criterion : Option (Event → Bool)) (e : Event) : Option Bool :=
  criterion.map (fun f => f e)
def ruleEffect (e : Event) : Bool := outcome e
def ruleAuthorized (e : Event) : Bool := e.authorized
theorem absent_criterion (e : Event) : assess none e = none := rfl
theorem criterion_difference : assess (some ruleEffect) noActCause = some true ∧
    assess (some ruleAuthorized) noActCause = some false := ⟨rfl,rfl⟩
theorem same_effect_different_assessment :
    outcome productive = outcome noActCause ∧
      assess (some ruleAuthorized) productive ≠ assess (some ruleAuthorized) noActCause := ⟨rfl,by decide⟩
theorem same_assessment_different_effect :
    assess (some ruleAuthorized) productive = assess (some ruleAuthorized) failedAct ∧
      outcome productive ≠ outcome failedAct := ⟨rfl,by decide⟩
theorem no_effect_norm_decoder :
    ¬ ∃ d : Bool → Option Bool, ∀ e, d (outcome e) = assess (some ruleAuthorized) e := by
  rintro ⟨d,h⟩
  have z : (some true : Option Bool) = some false := (h productive).symm.trans (h noActCause)
  exact Bool.noConfusion (Option.some.inj z)
theorem no_criterion_not_negative (e : Event) : assess none e ≠ some false := by simp [assess]
def view (seen v : Bool) : Option Bool := if seen then some v else none
theorem missing_not_false (v : Bool) : view false v ≠ some false := by simp [view]
theorem missing_ambiguity : view false true = view false false := rfl
theorem no_missing_decoder : ¬ ∃ d : Option Bool → Bool, ∀ v, d (view false v) = v := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h true).symm.trans (h false))
-- A context-dependent conventional rule can be both well-defined and nonconstant.
def contextOutcome (context : Bool) (requested : Bool) : Bool := context && requested
theorem no_context_no_effect (a : Bool) : contextOutcome false a = false := rfl
theorem context_rule_active : contextOutcome true true = true := rfl
theorem not_intrinsic_constant : contextOutcome false true ≠ contextOutcome true true := by decide
theorem conditional_law (c : Bool) : contextOutcome c true = c := by simp [contextOutcome]
theorem context_nonconstant_not_all_absent :
    (∃ c, contextOutcome c true = true) ∧
    (∃ c, contextOutcome c true = false) := ⟨⟨true,rfl⟩,⟨false,rfl⟩⟩
-- Intervene on performance alone without changing request or authority.
def performOnly (e : Event) : Event := {e with performed := true}
theorem perform_only_preserves_authority (e : Event) :
    (performOnly e).authorized = e.authorized := rfl
theorem perform_only_preserves_request (e : Event) :
    (performOnly e).requested = e.requested := rfl
theorem performed_only_no_authority (e : Event) (h : e.authorized = false) :
    outcome (performOnly e) = e.otherCause := by
  simp [outcome,executed,performOnly,h]
theorem actual_policy_contrast (e : Event) :
    (outcome (performOnly e) && !(outcome (withoutAct e))) =
      (e.requested && e.authorized && e.enabling && !e.otherCause) := by
  cases e with
  | mk a b c d f => cases a <;> cases b <;> cases c <;> cases d <;> cases f <;> rfl
theorem ideal_contrast_not_policy_permission :
    contrast ⟨true,false,false,true,false⟩ = true ∧
      outcome (performOnly ⟨true,false,false,true,false⟩) = false := ⟨rfl,rfl⟩
-- The protocol model is not a physical inability to act without authority.
def physicalOutcome (e : Event) : Bool := (e.performed && e.enabling) || e.otherCause
theorem unauthorized_physical_effect :
    (Event.mk true false true true false).performed = true ∧
      executed ⟨true,false,true,true,false⟩ = false ∧
      physicalOutcome ⟨true,false,true,true,false⟩ = true := ⟨rfl,rfl,rfl⟩
def actualRoute (e : Event) : Bool := executed e && e.enabling
theorem overdetermined_route_without_butfor :
    actualRoute redundant = true ∧ outcome redundant = true ∧
      contrast redundant = false ∧ credited redundant = false := ⟨rfl,rfl,rfl,rfl⟩
theorem physical_law_not_authority (e : Event) (h : e.performed = true) (k : e.enabling = true) :
    physicalOutcome e = true := by simp [physicalOutcome,h,k]
theorem same_context_not_all_criteria_valid (e : Event)
    (valid : (Event → Bool) → Prop) (c : Event → Bool) (h : ¬ valid c) :
    assess (some c) e = some (c e) ∧ ¬ valid c := ⟨rfl,h⟩
end Madhyamaka.Ch24V06
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V06.no_request_no_exec
#print axioms Madhyamaka.Ch24V06.no_authority_no_exec
#print axioms Madhyamaka.Ch24V06.no_performance_no_exec
#print axioms Madhyamaka.Ch24V06.execution_requires_all
#print axioms Madhyamaka.Ch24V06.all_exec
#print axioms Madhyamaka.Ch24V06.without_act_no_exec
#print axioms Madhyamaka.Ch24V06.without_act_outcome
#print axioms Madhyamaka.Ch24V06.with_act_exec
#print axioms Madhyamaka.Ch24V06.with_act_outcome
#print axioms Madhyamaka.Ch24V06.no_enabling_no_other
#print axioms Madhyamaka.Ch24V06.independent_cause
#print axioms Madhyamaka.Ch24V06.permission_not_exec
#print axioms Madhyamaka.Ch24V06.executed_not_outcome
#print axioms Madhyamaka.Ch24V06.outcome_without_execution
#print axioms Madhyamaka.Ch24V06.same_outcome_diff_exec
#print axioms Madhyamaka.Ch24V06.no_exec_decoder
#print axioms Madhyamaka.Ch24V06.same_exec_diff_outcome
#print axioms Madhyamaka.Ch24V06.no_outcome_decoder
#print axioms Madhyamaka.Ch24V06.contrast_rule
#print axioms Madhyamaka.Ch24V06.credit_rule
#print axioms Madhyamaka.Ch24V06.credit_implies_exec
#print axioms Madhyamaka.Ch24V06.credit_implies_contrast
#print axioms Madhyamaka.Ch24V06.contrast_not_actual_credit
#print axioms Madhyamaka.Ch24V06.actual_but_other_not_credit
#print axioms Madhyamaka.Ch24V06.same_pair_diff_credit
#print axioms Madhyamaka.Ch24V06.no_credit_decoder
#print axioms Madhyamaka.Ch24V06.absent_criterion
#print axioms Madhyamaka.Ch24V06.criterion_difference
#print axioms Madhyamaka.Ch24V06.same_effect_different_assessment
#print axioms Madhyamaka.Ch24V06.same_assessment_different_effect
#print axioms Madhyamaka.Ch24V06.no_effect_norm_decoder
#print axioms Madhyamaka.Ch24V06.no_criterion_not_negative
#print axioms Madhyamaka.Ch24V06.missing_not_false
#print axioms Madhyamaka.Ch24V06.missing_ambiguity
#print axioms Madhyamaka.Ch24V06.no_missing_decoder
#print axioms Madhyamaka.Ch24V06.no_context_no_effect
#print axioms Madhyamaka.Ch24V06.context_rule_active
#print axioms Madhyamaka.Ch24V06.not_intrinsic_constant
#print axioms Madhyamaka.Ch24V06.conditional_law
#print axioms Madhyamaka.Ch24V06.context_nonconstant_not_all_absent
#print axioms Madhyamaka.Ch24V06.perform_only_preserves_authority
#print axioms Madhyamaka.Ch24V06.perform_only_preserves_request
#print axioms Madhyamaka.Ch24V06.performed_only_no_authority
#print axioms Madhyamaka.Ch24V06.actual_policy_contrast
#print axioms Madhyamaka.Ch24V06.ideal_contrast_not_policy_permission
#print axioms Madhyamaka.Ch24V06.unauthorized_physical_effect
#print axioms Madhyamaka.Ch24V06.overdetermined_route_without_butfor
#print axioms Madhyamaka.Ch24V06.physical_law_not_authority
#print axioms Madhyamaka.Ch24V06.same_context_not_all_criteria_valid
