import Lean
namespace Madhyamaka.Ch24V12

inductive Plan where
  | direct | stage | hold
  deriving DecidableEq, Repr

-- A provisional policy, not a general optimal teaching rule.
def recommend (truth : Bool) (estimate : Option Bool) (support urgent : Bool) : Plan :=
  if !truth then .hold else
  match estimate with
  | some true => .direct
  | _ => if support then .stage else if urgent then .direct else .hold

structure Context where
  truth : Bool
  ready : Bool
  access : Bool
  authorized : Bool
  delivered : Bool
  support : Bool
  prepared : Bool
  engages : Bool
  prior : Bool
  deriving DecidableEq, Repr

def prepOccurs (c : Context) (p : Plan) : Bool :=
  match p with
  | .stage => c.access && c.authorized && c.support && c.prepared && c.engages
  | _ => false
def readyAfter (c : Context) (p : Plan) : Bool :=
  c.ready || prepOccurs c p
def received (c : Context) (p : Plan) : Bool :=
  match p with
  | .hold => false
  | _ => c.access && c.authorized && c.delivered
def acquired (c : Context) (p : Plan) : Bool :=
  c.truth && received c p && readyAfter c p
def understands (c : Context) (p : Plan) : Bool :=
  c.prior || acquired c p
def report (c : Context) (p : Plan) (checked : Bool) : Option Bool :=
  if checked then some (understands c p) else none

theorem unsupported_content_hold (q : Option Bool) (s u : Bool) :
  recommend false q s u = .hold := rfl
theorem estimate_ready_direct (s u : Bool) : recommend true (some true) s u = .direct := rfl
theorem support_when_uncertain (u : Bool) : recommend true none true u = .stage := rfl
theorem support_when_unready (u : Bool) : recommend true (some false) true u = .stage := rfl
theorem uncertain_no_support_hold : recommend true none false false = .hold := rfl
theorem urgent_direct : recommend true none false true = .direct := rfl
theorem hold_no_receipt (c : Context) : received c .hold = false := rfl
theorem direct_no_prep (c : Context) : prepOccurs c .direct = false := rfl
theorem hold_no_prep (c : Context) : prepOccurs c .hold = false := rfl
theorem direct_ready_unchanged (c : Context) : readyAfter c .direct = c.ready := by
  simp [readyAfter, prepOccurs]
theorem hold_ready_unchanged (c : Context) : readyAfter c .hold = c.ready := by
  simp [readyAfter, prepOccurs]

theorem received_requires_access (c : Context) (p : Plan) (h : received c p = true) :
    c.access = true := by
  cases p <;> simp [received, Bool.and_eq_true] at h
  all_goals exact h.1.1
theorem received_requires_authorization (c : Context) (p : Plan) (h : received c p = true) :
    c.authorized = true := by
  cases p <;> simp [received, Bool.and_eq_true] at h
  all_goals exact h.1.2
theorem received_requires_delivery (c : Context) (p : Plan) (h : received c p = true) :
    c.delivered = true := by
  cases p <;> simp [received, Bool.and_eq_true] at h
  all_goals exact h.2
theorem acquired_iff (c : Context) (p : Plan) :
  acquired c p = true ↔ c.truth = true ∧ received c p = true ∧ readyAfter c p = true := by
  simp [acquired, Bool.and_eq_true, and_assoc]
theorem acquired_requires_truth (c : Context) (p : Plan) (h : acquired c p = true) :
    c.truth = true := (acquired_iff c p).mp h |>.1
theorem acquired_requires_receipt (c : Context) (p : Plan) (h : acquired c p = true) :
    received c p = true := (acquired_iff c p).mp h |>.2.1
theorem acquired_requires_readiness (c : Context) (p : Plan) (h : acquired c p = true) :
    readyAfter c p = true := (acquired_iff c p).mp h |>.2.2
theorem hold_no_acquisition (c : Context) : acquired c .hold = false := by
  simp [acquired, received]
theorem understanding_without_new_acquisition (c : Context) (h : c.prior = true) (p : Plan) :
    understands c p = true := by simp [understands,h]
theorem without_prior_understanding_new (c : Context) (p : Plan) (h : c.prior = false) :
    understands c p = acquired c p := by simp [understands,h]
theorem ready_can_be_preserved (c : Context) (p : Plan) (h : c.ready = true) :
    readyAfter c p = true := by simp [readyAfter,h]

def base : Context := ⟨true,false,true,true,true,true,true,true,false⟩
def readyWorld : Context := { base with ready := true }
def noEngage : Context := { base with engages := false }
def noPermission : Context := { base with authorized := false }
def noDelivery : Context := { base with delivered := false }
def noPriorTruth : Context := { base with truth := false }
theorem stage_changes_readiness : readyAfter base .stage = true ∧ readyAfter base .direct = false := by decide
theorem stage_enables_acquisition : acquired base .stage = true ∧ acquired base .direct = false := by decide
theorem stage_may_fail : acquired noEngage .stage = false := rfl
theorem prepared_but_no_delivery : readyAfter noDelivery .stage = true ∧ acquired noDelivery .stage = false := by decide
theorem correct_content_not_enough : base.truth = true ∧ acquired base .direct = false := by decide
theorem authorized_not_enough : base.authorized = true ∧ acquired base .direct = false := by decide
theorem ready_not_authority : readyWorld.ready = true ∧ received { readyWorld with authorized := false } .direct = false := by decide
theorem no_permission_no_acquisition : acquired noPermission .stage = false := rfl
theorem received_not_understood : received base .direct = true ∧ understands base .direct = false := by decide
theorem false_content_received : received noPriorTruth .stage = true ∧ acquired noPriorTruth .stage = false := by decide
theorem already_understands_without_teaching : understands { base with prior := true } .hold = true := rfl
theorem missing_report (c : Context) (p : Plan) : report c p false = none := rfl
theorem checked_report (c : Context) (p : Plan) : report c p true = some (understands c p) := rfl
theorem same_missing_different_understanding :
  report base .direct false = report readyWorld .direct false ∧
  understands base .direct ≠ understands readyWorld .direct := by decide
theorem no_understanding_decoder :
  ¬ ∃ f : Option Bool → Bool, ∀ c p checked, f (report c p checked) = understands c p := by
  rintro ⟨f,h⟩
  have a := h base Plan.direct false
  have b := h readyWorld Plan.direct false
  change f none = false at a
  change f none = true at b
  cases a.symm.trans b

-- The same estimate need not track readiness.
def estimated : Option Bool := some true
theorem fixed_estimate_divergent :
    acquired base (recommend true estimated true false) = false ∧
    acquired readyWorld (recommend true estimated true false) = true := by decide
theorem no_uniform_success (p : Plan) : acquired noEngage p = false := by cases p <;> rfl
theorem no_guarantee_from_estimate :
  ¬ ∃ f : Option Bool → Plan, ∀ c : Context, c.truth = true → c.access = true →
    c.authorized = true → c.delivered = true → acquired c (f estimated) = true := by
  rintro ⟨f,h⟩
  have a := h noEngage rfl rfl rfl rfl
  rw [no_uniform_success] at a
  cases a

theorem stage_readiness_update_not_truth (c : Context) :
  ({c with ready := readyAfter c .stage} : Context).truth = c.truth := rfl
theorem stage_readiness_update_not_authority (c : Context) :
  ({c with ready := readyAfter c .stage} : Context).authorized = c.authorized := rfl

-- Deadline comparison: cost is modeled separately from acquisition.
def cost (p : Plan) : Nat :=
  match p with
  | .direct => 1
  | .stage => 2
  | .hold => 0
def success (c : Context) (budget : Nat) (p : Plan) : Bool :=
  acquired c p && decide (cost p ≤ budget)
theorem hidden_readiness_common_success :
    success base 2 .stage = true ∧ success readyWorld 2 .stage = true := by decide
theorem fast_world_unique (p : Plan) :
    success readyWorld 1 p = true ↔ p = .direct := by cases p <;> decide
theorem guided_world_unique (p : Plan) :
    success base 2 p = true ↔ p = .stage := by cases p <;> decide
theorem disjoint_success_sets (p : Plan) :
    ¬ (success readyWorld 1 p = true ∧ success base 2 p = true) := by
  cases p <;> decide
theorem no_common_policy_same_observation :
    ¬ ∃ f : Option Bool → Plan,
      success readyWorld 1 (f estimated) = true ∧ success base 2 (f estimated) = true := by
  rintro ⟨f,h⟩
  exact disjoint_success_sets (f estimated) h
theorem both_worlds_individually_feasible :
    (∃ p, success readyWorld 1 p = true) ∧ (∃ p, success base 2 p = true) :=
  ⟨⟨.direct,rfl⟩,⟨.stage,rfl⟩⟩
theorem separation_general {World Observation Action : Type}
    (obs : World → Observation) (ok : World → Action → Prop)
    (a b : World) (hobs : obs a = obs b)
    (hdisj : ∀ act, ¬ (ok a act ∧ ok b act)) :
    ¬ ∃ f : Observation → Action, ∀ w, ok w (f (obs w)) := by
  rintro ⟨f,h⟩
  have hb := h b
  rw [← hobs] at hb
  exact hdisj (f (obs a)) ⟨h a,hb⟩

-- An independent endpoint condition: a task needs understanding by deadline.
def missed (c : Context) (budget : Nat) (deadline workNeeded : Bool) (p : Plan) : Bool :=
  deadline && workNeeded && !(c.prior || success c budget p)
theorem hold_misses_when_needed : missed readyWorld 1 true true .hold = true := rfl
theorem hold_without_deadline : missed readyWorld 1 false true .hold = false := rfl
theorem hold_prior_not_miss :
    missed {readyWorld with prior := true} 1 true true .hold = false := rfl
theorem stage_too_late : acquired readyWorld .stage = true ∧ missed readyWorld 1 true true .stage = true := by decide

-- Reporting channel can be incorrect; this flag is not the underlying state.
def imperfectReport (c : Context) (p : Plan) (checked flip : Bool) : Option Bool :=
  if checked then some (understands c p != flip) else none
theorem positive_can_be_false :
    imperfectReport base .direct true true = some true ∧ understands base .direct = false := by decide
theorem negative_can_be_false :
    imperfectReport readyWorld .direct true true = some false ∧ understands readyWorld .direct = true := by decide
theorem same_positive_different_understanding :
    imperfectReport base .direct true true = imperfectReport readyWorld .direct true false ∧
      understands base .direct ≠ understands readyWorld .direct := by decide
theorem no_imperfect_report_decoder :
    ¬ ∃ f : Option Bool → Bool, ∀ c p checked flip,
      f (imperfectReport c p checked flip) = understands c p := by
  rintro ⟨f,h⟩
  have a := h base Plan.direct true true
  have b := h readyWorld Plan.direct true false
  change f (some true) = false at a
  change f (some true) = true at b
  cases a.symm.trans b

end Madhyamaka.Ch24V12
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V12.unsupported_content_hold
#print axioms Madhyamaka.Ch24V12.estimate_ready_direct
#print axioms Madhyamaka.Ch24V12.support_when_uncertain
#print axioms Madhyamaka.Ch24V12.support_when_unready
#print axioms Madhyamaka.Ch24V12.uncertain_no_support_hold
#print axioms Madhyamaka.Ch24V12.urgent_direct
#print axioms Madhyamaka.Ch24V12.hold_no_receipt
#print axioms Madhyamaka.Ch24V12.direct_no_prep
#print axioms Madhyamaka.Ch24V12.hold_no_prep
#print axioms Madhyamaka.Ch24V12.direct_ready_unchanged
#print axioms Madhyamaka.Ch24V12.hold_ready_unchanged
#print axioms Madhyamaka.Ch24V12.received_requires_access
#print axioms Madhyamaka.Ch24V12.received_requires_authorization
#print axioms Madhyamaka.Ch24V12.received_requires_delivery
#print axioms Madhyamaka.Ch24V12.acquired_iff
#print axioms Madhyamaka.Ch24V12.acquired_requires_truth
#print axioms Madhyamaka.Ch24V12.acquired_requires_receipt
#print axioms Madhyamaka.Ch24V12.acquired_requires_readiness
#print axioms Madhyamaka.Ch24V12.hold_no_acquisition
#print axioms Madhyamaka.Ch24V12.understanding_without_new_acquisition
#print axioms Madhyamaka.Ch24V12.without_prior_understanding_new
#print axioms Madhyamaka.Ch24V12.ready_can_be_preserved
#print axioms Madhyamaka.Ch24V12.stage_changes_readiness
#print axioms Madhyamaka.Ch24V12.stage_enables_acquisition
#print axioms Madhyamaka.Ch24V12.stage_may_fail
#print axioms Madhyamaka.Ch24V12.prepared_but_no_delivery
#print axioms Madhyamaka.Ch24V12.correct_content_not_enough
#print axioms Madhyamaka.Ch24V12.authorized_not_enough
#print axioms Madhyamaka.Ch24V12.ready_not_authority
#print axioms Madhyamaka.Ch24V12.no_permission_no_acquisition
#print axioms Madhyamaka.Ch24V12.received_not_understood
#print axioms Madhyamaka.Ch24V12.false_content_received
#print axioms Madhyamaka.Ch24V12.already_understands_without_teaching
#print axioms Madhyamaka.Ch24V12.missing_report
#print axioms Madhyamaka.Ch24V12.checked_report
#print axioms Madhyamaka.Ch24V12.same_missing_different_understanding
#print axioms Madhyamaka.Ch24V12.no_understanding_decoder
#print axioms Madhyamaka.Ch24V12.fixed_estimate_divergent
#print axioms Madhyamaka.Ch24V12.no_uniform_success
#print axioms Madhyamaka.Ch24V12.no_guarantee_from_estimate
#print axioms Madhyamaka.Ch24V12.stage_readiness_update_not_truth
#print axioms Madhyamaka.Ch24V12.stage_readiness_update_not_authority
#print axioms Madhyamaka.Ch24V12.hidden_readiness_common_success
#print axioms Madhyamaka.Ch24V12.fast_world_unique
#print axioms Madhyamaka.Ch24V12.guided_world_unique
#print axioms Madhyamaka.Ch24V12.disjoint_success_sets
#print axioms Madhyamaka.Ch24V12.no_common_policy_same_observation
#print axioms Madhyamaka.Ch24V12.both_worlds_individually_feasible
#print axioms Madhyamaka.Ch24V12.separation_general
#print axioms Madhyamaka.Ch24V12.hold_misses_when_needed
#print axioms Madhyamaka.Ch24V12.hold_without_deadline
#print axioms Madhyamaka.Ch24V12.hold_prior_not_miss
#print axioms Madhyamaka.Ch24V12.stage_too_late
#print axioms Madhyamaka.Ch24V12.positive_can_be_false
#print axioms Madhyamaka.Ch24V12.negative_can_be_false
#print axioms Madhyamaka.Ch24V12.same_positive_different_understanding
#print axioms Madhyamaka.Ch24V12.no_imperfect_report_decoder
