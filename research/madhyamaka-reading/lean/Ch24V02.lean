import Lean
namespace Madhyamaka.Ch24V02
inductive Role where
  | know | abandon | realize | cultivate
  deriving DecidableEq, Repr
def Necessary (condition done : Role → Prop) : Prop :=
  ∀ r, done r → condition r
def Absent (f : Role → Prop) : Prop := ∀ r, ¬ f r
theorem no_condition_no_done {c d : Role → Prop} (h : Necessary c d)
    (a : Absent c) : Absent d := fun r k => a r (h r k)
theorem done_implies_condition {c d : Role → Prop} (h : Necessary c d)
    (r : Role) (k : d r) : c r := h r k
theorem no_done_not_no_condition :
    ¬ ∀ c d : Role → Prop, Necessary c d → Absent d → Absent c := by
  intro h
  exact h (fun _ => True) (fun _ => False) (fun _ f => False.elim f)
    (fun _ f => f) .know True.intro
theorem bridge_needed :
    ¬ ∀ c d : Role → Prop, Absent c → Absent d := by
  intro h
  exact h (fun _ => False) (fun _ => True) (fun _ f => f) .know True.intro
theorem support_not_sufficient :
    ¬ ∀ c d : Role → Prop, Necessary c d → (∀ r, c r) → ∀ r, d r := by
  intro h
  exact h (fun _ => True) (fun _ => False) (fun _ f => False.elim f)
    (fun _ => True.intro) .know
def justKnown : Role → Prop := fun r => r = .know
theorem know_not_abandon : justKnown .know ∧ ¬ justKnown .abandon := by
  constructor
  · rfl
  · intro h; cases h
theorem know_not_realize : ¬ justKnown .realize := by intro h; cases h
theorem know_not_cultivate : ¬ justKnown .cultivate := by intro h; cases h
-- A finite mechanism, not the meaning of the four noble truths.
structure State where
  primary : Bool
  other : Bool
  masked : Bool
  deriving DecidableEq, Repr
def burden (s : State) : Bool := (s.primary || s.other) && !s.masked
def cut (s : State) : State := {s with primary := false}
def cover (s : State) : State := {s with masked := true}
def uncover (s : State) : State := {s with masked := false}
def restore (s : State) : State := {s with primary := true}
theorem cut_primary (s : State) : (cut s).primary = false := rfl
theorem cut_preserves_other (s : State) : (cut s).other = s.other := rfl
theorem cut_preserves_mask (s : State) : (cut s).masked = s.masked := rfl
theorem cut_burden (s : State) : burden (cut s) = (s.other && !s.masked) := rfl
theorem cut_sufficient_if_no_other (s : State) (h : s.other = false) :
    burden (cut s) = false := by simp [cut_burden, h]
theorem cut_not_sufficient : burden (cut ⟨true,true,false⟩) = true := rfl
theorem cover_burden (s : State) : burden (cover s) = false := by
  simp [burden,cover]
theorem cover_preserves_primary (s : State) : (cover s).primary = s.primary := rfl
theorem clear_not_cut : burden (cover ⟨true,false,false⟩) = false ∧
    (cover ⟨true,false,false⟩).primary = true := ⟨rfl,rfl⟩
theorem recurrence_after_uncover : burden (cover ⟨true,false,false⟩) = false ∧
    burden (uncover (cover ⟨true,false,false⟩)) = true := ⟨rfl,rfl⟩
theorem recurrence_after_restore : burden (cut ⟨true,false,false⟩) = false ∧
    burden (restore (cut ⟨true,false,false⟩)) = true := ⟨rfl,rfl⟩
theorem same_burden_diff_cause :
    burden ⟨true,false,false⟩ = burden ⟨false,true,false⟩ ∧
    (State.mk true false false).primary ≠ (State.mk false true false).primary := ⟨rfl,by decide⟩
theorem no_cause_decoder : ¬ ∃ d : Bool → Bool, ∀ s, d (burden s) = s.primary := by
  rintro ⟨d,h⟩
  have k := (h ⟨true,false,false⟩).symm.trans (h ⟨false,true,false⟩)
  exact Bool.noConfusion k
theorem same_burden_diff_response :
    burden ⟨true,false,false⟩ = burden ⟨false,true,false⟩ ∧
    burden (cut ⟨true,false,false⟩) ≠ burden (cut ⟨false,true,false⟩) := ⟨rfl,by decide⟩
theorem no_response_decoder :
    ¬ ∃ d : Bool → Bool, ∀ s, d (burden s) = burden (cut s) := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h ⟨true,false,false⟩).symm.trans (h ⟨false,true,false⟩))
def view (seen : Bool) (s : State) : Option Bool :=
  if seen then some (burden s) else none
theorem missing_not_clear (s : State) : view false s ≠ some false := by simp [view]
theorem seen_clear (s : State) : view true s = some false ↔ burden s = false := by simp [view]
theorem missing_ambiguous : view false ⟨true,false,false⟩ =
    view false ⟨false,false,false⟩ := rfl
def execute (authorized requested performed : Bool) (s : State) : State :=
  if authorized && requested && performed then cut s else s
theorem blocked (r p : Bool) (s : State) : execute false r p s = s := rfl
theorem unrequested (a p : Bool) (s : State) : execute a false p s = s := by
  simp [execute]
theorem not_performed (a r : Bool) (s : State) : execute a r false s = s := by
  simp [execute]
theorem executed (s : State) : execute true true true s = cut s := rfl
def verifiedChange (before after : State) (seenBefore seenAfter : Bool) : Prop :=
  view seenBefore before = some true ∧ view seenAfter after = some false
theorem verified_requires_before (s t : State) (a : Bool) :
    ¬ verifiedChange s t false a := by simp [verifiedChange,view]
theorem verified_requires_after (s t : State) (a : Bool) :
    ¬ verifiedChange s t a false := by simp [verifiedChange,view]
theorem verified_not_causal :
    verifiedChange ⟨true,false,false⟩ (cover ⟨true,false,false⟩) true true ∧
    (cover ⟨true,false,false⟩).primary = true := ⟨⟨rfl,rfl⟩,rfl⟩
theorem executed_not_clear : burden (execute true true true ⟨true,true,false⟩) = true := rfl
theorem same_post_different_execution :
    execute true true true ⟨true,false,false⟩ =
      execute false true true ⟨false,false,false⟩ := rfl
def practice (enabled : Bool) (count : Nat) : Nat := if enabled then count + 1 else count
theorem practice_disabled (n : Nat) : practice false n = n := rfl
theorem practice_enabled (n : Nat) : practice true n = n + 1 := rfl
theorem practice_count_not_effect :
    practice true 0 = 1 ∧ burden (execute true true true ⟨true,true,false⟩) = true := ⟨rfl,rfl⟩
def ContextNecessary {W : Type} (c d : W → Role → Prop) : Prop :=
  ∀ w r, d w r → c w r
theorem contextual_no_condition {W : Type} {c d : W → Role → Prop}
    (h : ContextNecessary c d) (w : W) (a : Absent (c w)) : Absent (d w) :=
  no_condition_no_done (h w) a
def contextual (w : Bool) (_ : Role) : Prop := w = true
theorem contextual_necessary : ContextNecessary contextual contextual := fun _ _ h => h
theorem local_absence_not_global :
    Absent (contextual false) ∧ contextual true .know := by
  exact ⟨fun _ h => Bool.noConfusion h,rfl⟩
def attempted (r : Bool) : Prop := r = true
def performed (a r p : Bool) : Prop := a && r && p = true
theorem performed_implies_attempt (a r p : Bool) :
    performed a r p → attempted r := by
  cases a <;> cases r <;> cases p <;> simp [performed,attempted]
theorem attempt_not_performed : attempted true ∧ ¬ performed false true true := by simp [attempted,performed]
theorem permission_not_attempt : ¬ attempted false ∧ ¬ performed true false true := by simp [attempted,performed]
end Madhyamaka.Ch24V02
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V02.no_condition_no_done
#print axioms Madhyamaka.Ch24V02.done_implies_condition
#print axioms Madhyamaka.Ch24V02.no_done_not_no_condition
#print axioms Madhyamaka.Ch24V02.bridge_needed
#print axioms Madhyamaka.Ch24V02.support_not_sufficient
#print axioms Madhyamaka.Ch24V02.know_not_abandon
#print axioms Madhyamaka.Ch24V02.know_not_realize
#print axioms Madhyamaka.Ch24V02.know_not_cultivate
#print axioms Madhyamaka.Ch24V02.cut_primary
#print axioms Madhyamaka.Ch24V02.cut_preserves_other
#print axioms Madhyamaka.Ch24V02.cut_preserves_mask
#print axioms Madhyamaka.Ch24V02.cut_burden
#print axioms Madhyamaka.Ch24V02.cut_sufficient_if_no_other
#print axioms Madhyamaka.Ch24V02.cut_not_sufficient
#print axioms Madhyamaka.Ch24V02.cover_burden
#print axioms Madhyamaka.Ch24V02.cover_preserves_primary
#print axioms Madhyamaka.Ch24V02.clear_not_cut
#print axioms Madhyamaka.Ch24V02.recurrence_after_uncover
#print axioms Madhyamaka.Ch24V02.recurrence_after_restore
#print axioms Madhyamaka.Ch24V02.same_burden_diff_cause
#print axioms Madhyamaka.Ch24V02.no_cause_decoder
#print axioms Madhyamaka.Ch24V02.same_burden_diff_response
#print axioms Madhyamaka.Ch24V02.no_response_decoder
#print axioms Madhyamaka.Ch24V02.missing_not_clear
#print axioms Madhyamaka.Ch24V02.seen_clear
#print axioms Madhyamaka.Ch24V02.missing_ambiguous
#print axioms Madhyamaka.Ch24V02.blocked
#print axioms Madhyamaka.Ch24V02.unrequested
#print axioms Madhyamaka.Ch24V02.not_performed
#print axioms Madhyamaka.Ch24V02.executed
#print axioms Madhyamaka.Ch24V02.verified_requires_before
#print axioms Madhyamaka.Ch24V02.verified_requires_after
#print axioms Madhyamaka.Ch24V02.verified_not_causal
#print axioms Madhyamaka.Ch24V02.executed_not_clear
#print axioms Madhyamaka.Ch24V02.same_post_different_execution
#print axioms Madhyamaka.Ch24V02.practice_disabled
#print axioms Madhyamaka.Ch24V02.practice_enabled
#print axioms Madhyamaka.Ch24V02.practice_count_not_effect
#print axioms Madhyamaka.Ch24V02.contextual_no_condition
#print axioms Madhyamaka.Ch24V02.contextual_necessary
#print axioms Madhyamaka.Ch24V02.local_absence_not_global
#print axioms Madhyamaka.Ch24V02.performed_implies_attempt
#print axioms Madhyamaka.Ch24V02.attempt_not_performed
#print axioms Madhyamaka.Ch24V02.permission_not_attempt
