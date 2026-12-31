import Lean
namespace Madhyamaka.Ch25V10
#eval Lean.versionString

structure State where
  actual : Bool
  wantYes : Bool
  wantNo : Bool
  deriving DecidableEq

def release (s : State) : State := ⟨s.actual,false,false⟩
def detached (s : State) : Prop := s.wantYes = false ∧ s.wantNo = false
def bothWants (s : State) : Prop := s.wantYes = true ∧ s.wantNo = true
theorem release_actual (s : State) : (release s).actual = s.actual := rfl
theorem release_detached (s : State) : detached (release s) := ⟨rfl,rfl⟩
theorem release_idem (s : State) : release (release s) = release s := rfl
theorem detached_release_eq {s : State} (h : detached s) : release s = s := by
  cases s with
  | mk a y n =>
    change y = false ∧ n = false at h
    rcases h with ⟨rfl,rfl⟩
    rfl
theorem release_eq_iff (s : State) : release s = s ↔ detached s := by
  constructor
  · intro h
    rw [← h]
    exact release_detached s
  · exact detached_release_eq
theorem detached_true : detached ⟨true,false,false⟩ := ⟨rfl,rfl⟩
theorem detached_false : detached ⟨false,false,false⟩ := ⟨rfl,rfl⟩
theorem both_true : bothWants ⟨true,true,true⟩ := ⟨rfl,rfl⟩
theorem both_false : bothWants ⟨false,true,true⟩ := ⟨rfl,rfl⟩
theorem detached_not_both {s : State} (h : detached s) : ¬bothWants s := by
  intro q
  have e := h.1.symm.trans q.1
  contradiction
theorem no_detachment_truth : ¬∀ s : State, detached s → s.actual = false := by
  intro h
  have e : true = false := h _ detached_true
  contradiction
theorem no_detachment_positive : ¬∀ s : State, detached s → s.actual = true := by
  intro h
  have e : false = true := h _ detached_false
  contradiction
theorem desire_pair_not_classifier :
    ¬∃ f : Bool → Bool → Bool, ∀ s : State, f s.wantYes s.wantNo = s.actual := by
  rintro ⟨f,h⟩
  have e : true = false := (h ⟨true,false,false⟩).symm.trans (h ⟨false,false,false⟩)
  contradiction

inductive Verdict where
  | yes | no | hold
  deriving DecidableEq, Repr

def judge : Option Bool → Verdict
  | none => .hold
  | some true => .yes
  | some false => .no

def Sound (o : Option Bool) (s : State) : Prop := ∀ b, o = some b → b = s.actual
def Correct (v : Verdict) (s : State) : Prop :=
  (v = .yes → s.actual = true) ∧ (v = .no → s.actual = false)
def evidence (o : Option Bool) (_ : State) : Verdict := judge o
theorem none_sound (s : State) : Sound none s := by
  intro b h
  contradiction
theorem exact_sound (s : State) : Sound (some s.actual) s := by
  intro b h
  exact (Option.some.inj h).symm
theorem evidence_release (o : Option Bool) (s : State) :
    evidence o (release s) = evidence o s := rfl
theorem sound_release (o : Option Bool) (s : State) :
    Sound o (release s) ↔ Sound o s := Iff.rfl
theorem evidence_same_observation (o : Option Bool) (s t : State) :
    evidence o s = evidence o t := rfl
theorem hold_none : judge none = .hold := rfl
theorem yes_some : judge (some true) = .yes := rfl
theorem no_some : judge (some false) = .no := rfl
theorem judge_yes_iff {o : Option Bool} : judge o = .yes ↔ o = some true := by
  cases o with
  | none => decide
  | some x => cases x <;> decide
theorem judge_no_iff {o : Option Bool} : judge o = .no ↔ o = some false := by
  cases o with
  | none => decide
  | some x => cases x <;> decide
theorem judge_hold_iff {o : Option Bool} : judge o = .hold ↔ o = none := by
  cases o with
  | none => decide
  | some x => cases x <;> decide
theorem judge_sound {o : Option Bool} {s : State} (h : Sound o s) :
    Correct (judge o) s := by
  constructor
  · intro e
    exact (h true (judge_yes_iff.mp e)).symm
  · intro e
    exact (h false (judge_no_iff.mp e)).symm
theorem correct_not_complete (s : State) : Correct .hold s := by
  constructor <;> intro h <;> contradiction
theorem exact_judge_not_hold (s : State) : judge (some s.actual) ≠ .hold := by
  intro h
  have e := judge_hold_iff.mp h
  contradiction
theorem detached_still_judges_true : evidence (some true) ⟨true,false,false⟩ = .yes := rfl
theorem detached_still_judges_false : evidence (some false) ⟨false,false,false⟩ = .no := rfl
theorem false_report_not_correct : ¬Correct (judge (some true)) ⟨false,false,false⟩ := by
  intro h
  have e : false = true := h.1 rfl
  contradiction
theorem same_truth_distinct_desire :
    ∃ s t : State, s.actual = t.actual ∧ s ≠ t := by
  refine ⟨⟨true,true,false⟩,⟨true,false,false⟩,rfl,?_⟩
  intro h
  have e : true = false := congrArg State.wantYes h
  contradiction

def desireJudge (s : State) : Verdict :=
  if s.wantYes then .yes else if s.wantNo then .no else .hold
theorem desire_false_positive : ¬Correct (desireJudge ⟨false,true,false⟩) ⟨false,true,false⟩ := by
  intro h
  have e : false = true := h.1 rfl
  contradiction
theorem desire_false_negative : ¬Correct (desireJudge ⟨true,false,true⟩) ⟨true,false,true⟩ := by
  intro h
  have e : true = false := h.2 rfl
  contradiction
theorem desire_after_release (s : State) : desireJudge (release s) = .hold := rfl
theorem desire_not_evidence : desireJudge ⟨false,true,false⟩ ≠ judge (some false) := by decide
theorem valid_observation_overrides_want :
    evidence (some false) ⟨false,true,false⟩ = .no ∧
      Correct (evidence (some false) ⟨false,true,false⟩) ⟨false,true,false⟩ :=
  ⟨rfl,judge_sound (exact_sound ⟨false,true,false⟩)⟩

inductive Outcome where
  | uncertain | abstained | blocked | executed
  deriving DecidableEq, Repr
def act (v : Verdict) (choose authorized feasible : Bool) : Outcome :=
  if v = .hold then .uncertain
  else if choose = false then .abstained
  else if authorized && feasible then .executed else .blocked

theorem act_hold (c a f : Bool) : act .hold c a f = .uncertain := by simp [act]
theorem act_yes_abstain (a f : Bool) : act .yes false a f = .abstained := rfl
theorem act_no_abstain (a f : Bool) : act .no false a f = .abstained := rfl
theorem act_unauthorized : act .yes true false true = .blocked := rfl
theorem act_unfeasible : act .yes true true false = .blocked := rfl
theorem act_yes_execute : act .yes true true true = .executed := rfl
theorem act_no_execute : act .no true true true = .executed := rfl
theorem act_exec_iff {v : Verdict} {c a f : Bool} :
    act v c a f = .executed ↔ v ≠ .hold ∧ c = true ∧ a = true ∧ f = true := by
  cases v <;> cases c <;> cases a <;> cases f <;> decide
theorem execution_needs_authority {v : Verdict} {c a f : Bool}
    (h : act v c a f = .executed) : a = true := (act_exec_iff.mp h).2.2.1
theorem execution_needs_feasible {v : Verdict} {c a f : Bool}
    (h : act v c a f = .executed) : f = true := (act_exec_iff.mp h).2.2.2
theorem cannot_execute_hold (c a f : Bool) : act .hold c a f ≠ .executed := by
  intro h
  exact (act_exec_iff.mp h).1 rfl
theorem abstain_not_blocked : act .yes false true true ≠ act .yes true false true := by decide
theorem blocked_not_uncertain : act .yes true true false ≠ act .hold true true false := by decide
theorem detached_evidence_action :
    detached ⟨true,false,false⟩ ∧ act (evidence (some true) ⟨true,false,false⟩) true true true = .executed :=
  ⟨detached_true,rfl⟩
theorem authorized_no_decision : act .hold true true true = .uncertain := rfl
theorem correct_judgment_not_authorized : Correct .yes ⟨true,false,false⟩ ∧ act .yes true false true = .blocked := by
  refine ⟨⟨fun _ => rfl,?_⟩,rfl⟩
  intro h
  contradiction
end Madhyamaka.Ch25V10

#print axioms Madhyamaka.Ch25V10.release_actual
#print axioms Madhyamaka.Ch25V10.release_detached
#print axioms Madhyamaka.Ch25V10.release_idem
#print axioms Madhyamaka.Ch25V10.detached_release_eq
#print axioms Madhyamaka.Ch25V10.release_eq_iff
#print axioms Madhyamaka.Ch25V10.detached_true
#print axioms Madhyamaka.Ch25V10.detached_false
#print axioms Madhyamaka.Ch25V10.both_true
#print axioms Madhyamaka.Ch25V10.both_false
#print axioms Madhyamaka.Ch25V10.detached_not_both
#print axioms Madhyamaka.Ch25V10.no_detachment_truth
#print axioms Madhyamaka.Ch25V10.no_detachment_positive
#print axioms Madhyamaka.Ch25V10.desire_pair_not_classifier
#print axioms Madhyamaka.Ch25V10.none_sound
#print axioms Madhyamaka.Ch25V10.exact_sound
#print axioms Madhyamaka.Ch25V10.evidence_release
#print axioms Madhyamaka.Ch25V10.sound_release
#print axioms Madhyamaka.Ch25V10.evidence_same_observation
#print axioms Madhyamaka.Ch25V10.hold_none
#print axioms Madhyamaka.Ch25V10.yes_some
#print axioms Madhyamaka.Ch25V10.no_some
#print axioms Madhyamaka.Ch25V10.judge_yes_iff
#print axioms Madhyamaka.Ch25V10.judge_no_iff
#print axioms Madhyamaka.Ch25V10.judge_hold_iff
#print axioms Madhyamaka.Ch25V10.judge_sound
#print axioms Madhyamaka.Ch25V10.correct_not_complete
#print axioms Madhyamaka.Ch25V10.exact_judge_not_hold
#print axioms Madhyamaka.Ch25V10.detached_still_judges_true
#print axioms Madhyamaka.Ch25V10.detached_still_judges_false
#print axioms Madhyamaka.Ch25V10.false_report_not_correct
#print axioms Madhyamaka.Ch25V10.same_truth_distinct_desire
#print axioms Madhyamaka.Ch25V10.desire_false_positive
#print axioms Madhyamaka.Ch25V10.desire_false_negative
#print axioms Madhyamaka.Ch25V10.desire_after_release
#print axioms Madhyamaka.Ch25V10.desire_not_evidence
#print axioms Madhyamaka.Ch25V10.valid_observation_overrides_want
#print axioms Madhyamaka.Ch25V10.act_hold
#print axioms Madhyamaka.Ch25V10.act_yes_abstain
#print axioms Madhyamaka.Ch25V10.act_no_abstain
#print axioms Madhyamaka.Ch25V10.act_unauthorized
#print axioms Madhyamaka.Ch25V10.act_unfeasible
#print axioms Madhyamaka.Ch25V10.act_yes_execute
#print axioms Madhyamaka.Ch25V10.act_no_execute
#print axioms Madhyamaka.Ch25V10.act_exec_iff
#print axioms Madhyamaka.Ch25V10.execution_needs_authority
#print axioms Madhyamaka.Ch25V10.execution_needs_feasible
#print axioms Madhyamaka.Ch25V10.cannot_execute_hold
#print axioms Madhyamaka.Ch25V10.abstain_not_blocked
#print axioms Madhyamaka.Ch25V10.blocked_not_uncertain
#print axioms Madhyamaka.Ch25V10.detached_evidence_action
#print axioms Madhyamaka.Ch25V10.authorized_no_decision
#print axioms Madhyamaka.Ch25V10.correct_judgment_not_authorized
