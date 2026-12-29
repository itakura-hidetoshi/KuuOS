import Lean
namespace Madhyamaka.Ch24V21
#eval Lean.versionString

def Stable (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∀ a b, R a b → p a = p b
def Diff (R : S → S → Prop) (p : S → Bool) : Prop :=
  ∃ a b, R a b ∧ p a ≠ p b
def Supports (P : S → Prop) (p : S → Bool) : Prop :=
  ∀ s, p s = true → P s
theorem diff_not_stable (d : Diff R p) : ¬ Stable R p := by
  rintro h
  obtain ⟨a,b,e,n⟩ := d
  exact n (h a b e)
theorem not_diff_stable (h : ¬ Diff R p) : Stable R p := by
  intro a b e
  cases ha : p a <;> cases hb : p b
  · rfl
  · exact False.elim (h ⟨a,b,e,by simp [ha,hb]⟩)
  · exact False.elim (h ⟨a,b,e,by simp [ha,hb]⟩)
  · rfl
theorem stable_iff_no_diff : Stable R p ↔ ¬ Diff R p :=
  ⟨fun h d => diff_not_stable d h,not_diff_stable⟩
theorem restrict_stability (sub : ∀ a b, T a b → R a b)
    (h : Stable R p) : Stable T p := fun a b e => h a b (sub a b e)
theorem extend_diff (sub : ∀ a b, T a b → R a b) (h : Diff T p) : Diff R p := by
  obtain ⟨a,b,e,d⟩ := h
  exact ⟨a,b,sub a b e,d⟩
theorem bridge_chain (Q : Prop) (bridge : Q → Diff T p)
    (sub : ∀ a b, T a b → R a b) (h : Stable R p) : ¬ Q :=
  fun q => diff_not_stable (extend_diff sub (bridge q)) h

def ConditionChange (a b : Bool × Bool) : Prop := a.2 = b.2 ∧ a.1 ≠ b.1
def TimeChange (a b : Bool × Bool) : Prop := a.1 = b.1 ∧ a.2 ≠ b.2
theorem condition_varies_first : Diff ConditionChange Prod.fst :=
  ⟨(false,false),(true,false),⟨rfl,by decide⟩,by decide⟩
theorem time_preserves_first : Stable TimeChange Prod.fst := fun _ _ h => h.1
theorem time_varies_second : Diff TimeChange Prod.snd :=
  ⟨(false,false),(false,true),⟨rfl,by decide⟩,by decide⟩
theorem condition_preserves_second : Stable ConditionChange Prod.snd := fun _ _ h => h.1
theorem intervention_not_time_change :
    Diff ConditionChange Prod.fst ∧ ¬ Diff TimeChange Prod.fst :=
  ⟨condition_varies_first,(stable_iff_no_diff.mp time_preserves_first)⟩
theorem time_change_not_intervention :
    Diff TimeChange Prod.snd ∧ ¬ Diff ConditionChange Prod.snd :=
  ⟨time_varies_second,stable_iff_no_diff.mp condition_preserves_second⟩
theorem constant_stable (R : S → S → Prop) (v : Bool) : Stable R (fun _ => v) :=
  fun _ _ _ => rfl

def Both (R T : S → S → Prop) (a b : S) : Prop := R a b ∨ T a b
theorem both_stable_iff : Stable (Both R T) p ↔ Stable R p ∧ Stable T p := by
  constructor
  · intro h
    exact ⟨fun a b e => h a b (.inl e),fun a b e => h a b (.inr e)⟩
  · rintro ⟨h,k⟩ a b e
    exact e.elim (h a b) (k a b)
theorem both_diff_iff : Diff (Both R T) p ↔ Diff R p ∨ Diff T p := by
  constructor
  · rintro ⟨a,b,e,n⟩
    exact e.elim (fun r => .inl ⟨a,b,r,n⟩) (fun t => .inr ⟨a,b,t,n⟩)
  · intro h
    exact h.elim (extend_diff (fun _ _ e => .inl e)) (extend_diff (fun _ _ e => .inr e))

def Load (present concern : Bool) : Bool := present && concern
theorem load_supported : Supports (fun b : Bool × Bool => b.1 = true)
    (fun b => Load b.1 b.2) := by
  intro b h
  exact (Bool.and_eq_true_iff.mp h).1
theorem no_present_no_load (concern : Bool) : Load false concern = false := rfl
theorem no_concern_no_load (present : Bool) : Load present false = false := by cases present <;> rfl
theorem load_present_concern : Load true true = true := rfl
theorem load_biconditional (present concern : Bool) :
    Load present concern = true ↔ present = true ∧ concern = true := by
  cases present <;> cases concern <;> decide
theorem present_not_sufficient : Load true false = false := rfl
theorem harmless_change : Diff TimeChange Prod.snd ∧
    Stable TimeChange (fun _ => Load true false) :=
  ⟨time_varies_second,constant_stable _ _⟩
theorem persistent_load : Stable TimeChange (fun _ => Load true true) ∧
    ∃ a : Bool × Bool, (fun _ : Bool × Bool => Load true true) a = true :=
  ⟨constant_stable _ _,⟨(false,false),rfl⟩⟩
theorem stable_nonzero_not_zero :
    Stable TimeChange (fun _ => true) ∧ ¬ (∀ a : Bool × Bool, (fun _ => true) a = false) :=
  ⟨constant_stable _ _,fun h => by have k := h (false,false); contradiction⟩
theorem physical_fixed_eval_changes :
    Stable TimeChange Prod.fst ∧ Diff TimeChange (fun b => Load b.1 b.2) := by
  refine ⟨time_preserves_first,?_⟩
  exact ⟨(true,false),(true,true),⟨rfl,by decide⟩,by decide⟩
theorem evaluation_not_physical_change :
    Diff TimeChange (fun b => Load b.1 b.2) ∧ ¬ Diff TimeChange Prod.fst :=
  ⟨physical_fixed_eval_changes.2,stable_iff_no_diff.mp time_preserves_first⟩

def Readout (visible present : Bool) : Option Bool :=
  if visible then some present else none
def VerifiedChange (x y : Option Bool) : Prop :=
  ∃ a b, x = some a ∧ y = some b ∧ a ≠ b
theorem verified_reflects (h : VerifiedChange (Readout v a) (Readout w b)) : a ≠ b := by
  obtain ⟨x,y,hx,hy,ne⟩ := h
  cases v <;> cases w <;> simp [Readout] at hx hy
  case true.true => exact fun eq => ne (hx.symm.trans (eq.trans hy))
theorem verified_complete (h : a ≠ b) : VerifiedChange (Readout true a) (Readout true b) :=
  ⟨a,b,rfl,rfl,h⟩
theorem missing_no_verified (r : Option Bool) : ¬ VerifiedChange none r := by
  rintro ⟨a,b,h,_,_⟩
  contradiction
theorem right_missing_no_verified (r : Option Bool) : ¬ VerifiedChange r none := by
  rintro ⟨a,b,_,h,_⟩
  contradiction
theorem missing_not_absence : Readout false true ≠ some false := by decide
theorem known_absence : Readout true false = some false := rfl
theorem same_missing_distinct_presence :
    Readout false true = Readout false false ∧ true ≠ false := ⟨rfl,by decide⟩
theorem absence_label_not_witness :
    ¬ VerifiedChange (Readout true false) (Readout true false) := by
  rintro ⟨a,b,ha,hb,ne⟩
  simp [Readout] at ha hb
  exact ne (ha.trans hb.symm)
theorem real_change_hidden :
    true ≠ false ∧ ¬ VerifiedChange (Readout false true) (Readout true false) :=
  ⟨by decide,missing_no_verified _⟩

def Selected (R : S → S → Prop) (tag : S → S → Bool) (a b : S) : Prop :=
  R a b ∧ tag a b = true
theorem selected_diff_possible (h : Diff (Selected R tag) p) : Diff R p :=
  extend_diff (fun _ _ e => e.1) h
theorem no_selected_change (R : S → S → Prop) (p : S → Bool) :
    Stable (Selected R (fun _ _ => false)) p := by
  rintro _ _ ⟨_,h⟩
  contradiction
theorem permitted_not_selected :
    Diff TimeChange Prod.snd ∧ ¬ Diff (Selected TimeChange (fun _ _ => false)) Prod.snd :=
  ⟨time_varies_second,stable_iff_no_diff.mp (no_selected_change _ _)⟩

def Guard (prior enabled input : Bool) : Bool := prior || (enabled && input)
theorem guard_absent_without_condition : Guard false false true = false := rfl
theorem guard_birth : Guard false true true = true := rfl
theorem guard_persist (enabled input : Bool) : Guard true enabled input = true := rfl
theorem guard_withdrawal_not_cessation :
    Guard true false false = true ∧ Guard false false false = false := ⟨rfl,rfl⟩
theorem history_changes_support :
    Guard true false false ≠ Guard false false false := by decide
theorem same_present_different_origin :
    Guard true false false = Guard false true true := rfl
theorem no_decoder_prior :
    ¬ ∃ f : Bool → Bool, ∀ prior enabled input, f (Guard prior enabled input) = prior := by
  rintro ⟨f,h⟩
  have a := h true false false
  have b := h false true true
  change f true = true at a
  change f true = false at b
  have h' := a.symm.trans b
  contradiction

inductive SeenValue where
  | missing
  | absent
  | value (b : Bool)
  deriving DecidableEq

def ObserveValue (visible present metric : Bool) : SeenValue :=
  if visible then (if present then .value metric else .absent) else .missing
def MetricChange (a b : SeenValue) : Prop :=
  ∃ x y, a = .value x ∧ b = .value y ∧ x ≠ y
theorem absent_not_missing : SeenValue.absent ≠ SeenValue.missing := by decide
theorem absent_not_zero : SeenValue.absent ≠ SeenValue.value false := by decide
theorem missing_metric_unknown (present metric : Bool) :
    ObserveValue false present metric = .missing := rfl
theorem absent_metric_irrelevant (metric : Bool) :
    ObserveValue true false metric = .absent := rfl
theorem absent_no_metric_change (r : SeenValue) :
    ¬ MetricChange .absent r := by
  rintro ⟨_,_,h,_,_⟩
  contradiction
theorem emerging_not_metric_change (x : Bool) :
    ¬ MetricChange .absent (.value x) := absent_no_metric_change _
theorem same_existence_metric_change :
    MetricChange (ObserveValue true true false) (ObserveValue true true true) :=
  ⟨false,true,rfl,rfl,by decide⟩
theorem metric_change_reflects_presence
    (h : MetricChange (ObserveValue u p x) (ObserveValue v q y)) :
    p = true ∧ q = true ∧ u = true ∧ v = true ∧ x ≠ y := by
  obtain ⟨a,b,ha,hb,ne⟩ := h
  cases u <;> cases v <;> cases p <;> cases q <;> simp [ObserveValue] at ha hb
  case true.true.true.true =>
    exact ⟨rfl,rfl,rfl,rfl,fun h => ne (ha.symm.trans (h.trans hb))⟩
theorem actual_absent_hidden_not_same_report :
    ObserveValue true false true ≠ ObserveValue false false true := by decide
theorem metric_diff_not_birth :
    MetricChange (ObserveValue true true false) (ObserveValue true true true) ∧
    ¬ ((true : Bool) = false) := ⟨same_existence_metric_change,by decide⟩

def Diagonal (s : Bool × Bool) : Prop := s.1 = s.2
def OnScope (D : S → Prop) (R : S → S → Prop) (a b : S) : Prop :=
  D a ∧ D b ∧ R a b
theorem diagonal_condition_stable :
    Stable (OnScope Diagonal ConditionChange) Prod.fst := by
  rintro a b ⟨ha,hb,e⟩
  exact ha.trans (e.1.trans hb.symm)
theorem diagonal_time_stable :
    Stable (OnScope Diagonal TimeChange) Prod.snd := by
  rintro a b ⟨ha,hb,e⟩
  exact ha.symm.trans (e.1.trans hb)
theorem scope_can_remove_counterfactuals :
    Diff ConditionChange Prod.fst ∧
    ¬ Diff (OnScope Diagonal ConditionChange) Prod.fst :=
  ⟨condition_varies_first,stable_iff_no_diff.mp diagonal_condition_stable⟩
theorem joint_observer_invariant
    (f : I → S → Bool) (h : ∀ i, Stable R (f i))
    (separate : ∀ a b, (∀ i, f i a = f i b) → a = b) :
    ∀ a b, R a b → a = b :=
  fun a b e => separate a b (fun i => h i a b e)
theorem fixed_obs_hidden_state_change :
    Stable TimeChange Prod.fst ∧ ∃ a b, TimeChange a b ∧ a ≠ b :=
  ⟨time_preserves_first,(false,false),(false,true),⟨rfl,by decide⟩,by decide⟩
def Latch : List Bool → Bool
  | [] => false
  | h::t => h || Latch t
theorem latch_iff_prior_input (xs : List Bool) : Latch xs = true ↔ true ∈ xs := by
  induction xs with
  | nil => simp [Latch]
  | cons h t ih => cases h <;> simp [Latch, ih]
theorem latch_append_false (xs : List Bool) : Latch (xs ++ [false]) = Latch xs := by
  induction xs with
  | nil => rfl
  | cons h t ih => simp only [List.cons_append,Latch,ih]
def Managed (prior generation hold erase : Bool) : Bool :=
  ((prior && hold) || generation) && !erase
theorem managed_drop_hold_no_generation (prior : Bool) :
    Managed prior false false false = false := by cases prior <;> rfl
theorem managed_erasure (prior generation hold : Bool) :
    Managed prior generation hold true = false := by
  cases prior <;> cases generation <;> cases hold <;> rfl
theorem managed_persistence_requires_hold :
    Managed true false true false = true ∧ Managed true false false false = false := ⟨rfl,rfl⟩
theorem managed_equiv_guard (prior enabled input : Bool) :
    Managed prior (enabled && input) true false = Guard prior enabled input := by
  cases prior <;> cases enabled <;> cases input <;> rfl
theorem managed_generation_without_hold :
    Managed false true false false = true := rfl
end Madhyamaka.Ch24V21
#print axioms Madhyamaka.Ch24V21.diff_not_stable
#print axioms Madhyamaka.Ch24V21.not_diff_stable
#print axioms Madhyamaka.Ch24V21.stable_iff_no_diff
#print axioms Madhyamaka.Ch24V21.restrict_stability
#print axioms Madhyamaka.Ch24V21.extend_diff
#print axioms Madhyamaka.Ch24V21.bridge_chain
#print axioms Madhyamaka.Ch24V21.condition_varies_first
#print axioms Madhyamaka.Ch24V21.time_preserves_first
#print axioms Madhyamaka.Ch24V21.time_varies_second
#print axioms Madhyamaka.Ch24V21.condition_preserves_second
#print axioms Madhyamaka.Ch24V21.intervention_not_time_change
#print axioms Madhyamaka.Ch24V21.time_change_not_intervention
#print axioms Madhyamaka.Ch24V21.constant_stable
#print axioms Madhyamaka.Ch24V21.both_stable_iff
#print axioms Madhyamaka.Ch24V21.both_diff_iff
#print axioms Madhyamaka.Ch24V21.load_supported
#print axioms Madhyamaka.Ch24V21.no_present_no_load
#print axioms Madhyamaka.Ch24V21.no_concern_no_load
#print axioms Madhyamaka.Ch24V21.load_present_concern
#print axioms Madhyamaka.Ch24V21.load_biconditional
#print axioms Madhyamaka.Ch24V21.present_not_sufficient
#print axioms Madhyamaka.Ch24V21.harmless_change
#print axioms Madhyamaka.Ch24V21.persistent_load
#print axioms Madhyamaka.Ch24V21.stable_nonzero_not_zero
#print axioms Madhyamaka.Ch24V21.physical_fixed_eval_changes
#print axioms Madhyamaka.Ch24V21.evaluation_not_physical_change
#print axioms Madhyamaka.Ch24V21.verified_reflects
#print axioms Madhyamaka.Ch24V21.verified_complete
#print axioms Madhyamaka.Ch24V21.missing_no_verified
#print axioms Madhyamaka.Ch24V21.right_missing_no_verified
#print axioms Madhyamaka.Ch24V21.missing_not_absence
#print axioms Madhyamaka.Ch24V21.known_absence
#print axioms Madhyamaka.Ch24V21.same_missing_distinct_presence
#print axioms Madhyamaka.Ch24V21.absence_label_not_witness
#print axioms Madhyamaka.Ch24V21.real_change_hidden
#print axioms Madhyamaka.Ch24V21.selected_diff_possible
#print axioms Madhyamaka.Ch24V21.no_selected_change
#print axioms Madhyamaka.Ch24V21.permitted_not_selected
#print axioms Madhyamaka.Ch24V21.guard_absent_without_condition
#print axioms Madhyamaka.Ch24V21.guard_birth
#print axioms Madhyamaka.Ch24V21.guard_persist
#print axioms Madhyamaka.Ch24V21.guard_withdrawal_not_cessation
#print axioms Madhyamaka.Ch24V21.history_changes_support
#print axioms Madhyamaka.Ch24V21.same_present_different_origin
#print axioms Madhyamaka.Ch24V21.no_decoder_prior
#print axioms Madhyamaka.Ch24V21.absent_not_missing
#print axioms Madhyamaka.Ch24V21.absent_not_zero
#print axioms Madhyamaka.Ch24V21.missing_metric_unknown
#print axioms Madhyamaka.Ch24V21.absent_metric_irrelevant
#print axioms Madhyamaka.Ch24V21.absent_no_metric_change
#print axioms Madhyamaka.Ch24V21.emerging_not_metric_change
#print axioms Madhyamaka.Ch24V21.same_existence_metric_change
#print axioms Madhyamaka.Ch24V21.metric_change_reflects_presence
#print axioms Madhyamaka.Ch24V21.actual_absent_hidden_not_same_report
#print axioms Madhyamaka.Ch24V21.metric_diff_not_birth
#print axioms Madhyamaka.Ch24V21.diagonal_condition_stable
#print axioms Madhyamaka.Ch24V21.diagonal_time_stable
#print axioms Madhyamaka.Ch24V21.scope_can_remove_counterfactuals
#print axioms Madhyamaka.Ch24V21.joint_observer_invariant
#print axioms Madhyamaka.Ch24V21.fixed_obs_hidden_state_change
#print axioms Madhyamaka.Ch24V21.latch_iff_prior_input
#print axioms Madhyamaka.Ch24V21.latch_append_false
#print axioms Madhyamaka.Ch24V21.managed_drop_hold_no_generation
#print axioms Madhyamaka.Ch24V21.managed_erasure
#print axioms Madhyamaka.Ch24V21.managed_persistence_requires_hold
#print axioms Madhyamaka.Ch24V21.managed_equiv_guard
#print axioms Madhyamaka.Ch24V21.managed_generation_without_hold
