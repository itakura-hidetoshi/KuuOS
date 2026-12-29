import Lean
namespace Madhyamaka.Ch24V14

-- General relation is given independently of an observed property.
inductive Reach {S : Type} (R : S → S → Prop) : S → S → Prop where
  | refl (s : S) : Reach R s s
  | step {s t u : S} : Reach R s t → R t u → Reach R s u

def Invariant {S A : Type} (R : S → S → Prop) (f : S → A) : Prop :=
  ∀ s t, R s t → f s = f t

theorem invariant_reach {S A : Type} {R : S → S → Prop} {f : S → A}
    (h : Invariant R f) {s t : S} (r : Reach R s t) : f s = f t := by
  induction r with
  | refl => rfl
  | step _ hstep ih => exact ih.trans (h _ _ hstep)
theorem reach_change_refutes_invariant {S A : Type} {R : S → S → Prop} {f : S → A}
    {s t : S} (r : Reach R s t) (hne : f s ≠ f t) : ¬ Invariant R f :=
  fun h => hne (invariant_reach h r)
theorem invariant_iff_reach_invariant {S A : Type} (R : S → S → Prop) (f : S → A) :
    Invariant R f ↔ ∀ s t, Reach R s t → f s = f t := by
  constructor
  · intro h s t r
    exact invariant_reach h r
  · intro h s t r
    exact h s t (Reach.step (Reach.refl s) r)
theorem no_reach_different {S A : Type} {R : S → S → Prop} {f : S → A}
    (h : Invariant R f) {s t : S} (hne : f s ≠ f t) : ¬ Reach R s t :=
  fun r => hne (invariant_reach h r)
theorem reach_mono {S : Type} {R Q : S → S → Prop} (h : ∀ s t, R s t → Q s t)
    {s t : S} (r : Reach R s t) : Reach Q s t := by
  induction r with
  | refl => exact Reach.refl _
  | step _ hstep ih => exact Reach.step ih (h _ _ hstep)

structure State where
  present : Bool
  tag : Bool
  deriving DecidableEq, Repr
inductive Action where
  | grow | drop | retag | idle
  deriving DecidableEq, Repr
structure Conditions where
  resource : Bool
  requested : Bool
  stop : Bool
  tagEnabled : Bool
  deriving DecidableEq, Repr

def eligible (c : Conditions) (a : Action) : Bool :=
  match a with
  | .grow => c.resource && c.requested
  | .drop => c.stop
  | .retag => c.tagEnabled
  | .idle => true

def proposal (a : Action) (s : State) : State :=
  match a with
  | .grow => {s with present := true}
  | .drop => {s with present := false}
  | .retag => {s with tag := !s.tag}
  | .idle => s

-- Physical/observed execution is represented separately from eligibility.
def perform (c : Conditions) (a : Action) (authorized executed : Bool) (s : State) : State :=
  if authorized && executed && eligible c a then proposal a s else s

def Possible (c : Conditions) (s t : State) : Prop :=
  ∃ a, eligible c a = true ∧ proposal a s = t

def Realized (c : Conditions) (a : Action) (authorized executed : Bool) (s t : State) : Prop :=
  perform c a authorized executed s = t

theorem eligible_grow_iff (c : Conditions) :
    eligible c .grow = true ↔ c.resource = true ∧ c.requested = true := by
  simp [eligible, Bool.and_eq_true]
theorem idle_possible (c : Conditions) (s : State) : Possible c s s :=
  ⟨.idle,rfl,rfl⟩
theorem denied_unchanged (c : Conditions) (a : Action) (e : Bool) (s : State) :
    perform c a false e s = s := by simp [perform]
theorem unexecuted_unchanged (c : Conditions) (a : Action) (h : Bool) (s : State) :
    perform c a h false s = s := by simp [perform]
theorem ineligible_unchanged (c : Conditions) (a : Action) (h e : Bool) (s : State)
    (hn : eligible c a = false) : perform c a h e s = s := by simp [perform,hn]
theorem executed_eligible (c : Conditions) (a : Action) (s : State)
    (h : eligible c a = true) : perform c a true true s = proposal a s := by
  simp [perform,h]
theorem actual_is_possible (c : Conditions) (a : Action) (h e : Bool) (s : State) :
    Possible c s (perform c a h e s) := by
  unfold perform
  split
  next ht =>
    simp only [Bool.and_eq_true] at ht
    have he : eligible c a = true := ht.2
    exact ⟨a,he,rfl⟩
  next _ => exact idle_possible c s
theorem every_possible_has_execution (c : Conditions) {s t : State}
    (h : Possible c s t) : ∃ a, Realized c a true true s t := by
  obtain ⟨a,ha,heq⟩ := h
  exact ⟨a,(executed_eligible c a s ha).trans heq⟩
theorem change_requires_authorization (c : Conditions) (a : Action) (h e : Bool) (s : State)
    (change : perform c a h e s ≠ s) : h = true := by
  cases h
  · exact False.elim (change (denied_unchanged c a e s))
  · rfl
theorem change_requires_execution (c : Conditions) (a : Action) (h e : Bool) (s : State)
    (change : perform c a h e s ≠ s) : e = true := by
  cases e
  · exact False.elim (change (unexecuted_unchanged c a h s))
  · rfl
theorem change_requires_eligibility (c : Conditions) (a : Action) (h e : Bool) (s : State)
    (change : perform c a h e s ≠ s) : eligible c a = true := by
  cases he : eligible c a
  · exact False.elim (change (ineligible_unchanged c a h e s he))
  · rfl

def noneC : Conditions := ⟨false,false,false,false⟩
def riseC : Conditions := ⟨true,true,false,false⟩
def fallC : Conditions := ⟨false,false,true,false⟩
def tagC : Conditions := ⟨false,false,false,true⟩
def absent : State := ⟨false,false⟩
def present : State := ⟨true,false⟩
def tagged : State := ⟨false,true⟩

theorem rise_possible : Possible riseC absent present := ⟨.grow,rfl,rfl⟩
theorem fall_possible : Possible fallC present absent := ⟨.drop,rfl,rfl⟩
theorem retag_possible : Possible tagC absent tagged := ⟨.retag,rfl,rfl⟩
theorem no_support_no_rise : ¬ Possible noneC absent present := by
  rintro ⟨a,h,e⟩
  cases a <;> simp [eligible,noneC,proposal,absent,present] at h e
theorem resource_without_request_not_growth :
    eligible ⟨true,false,false,false⟩ .grow = false := rfl
theorem request_without_resource_not_growth :
    eligible ⟨false,true,false,false⟩ .grow = false := rfl
theorem eligible_not_actual : Possible riseC absent present ∧
    perform riseC .grow true false absent = absent := ⟨rise_possible,rfl⟩
theorem same_conditions_two_actuals :
    perform riseC .grow true true absent = present ∧
    perform riseC .grow true false absent = absent := by decide
theorem no_authority_despite_conditions :
    perform riseC .grow false true absent = absent := rfl
theorem actual_rise : perform riseC .grow true true absent = present := rfl
theorem actual_fall : perform fallC .drop true true present = absent := rfl
theorem stable_despite_eligibility : perform riseC .grow true true present = present := rfl
theorem tag_change_not_observable_presence :
    perform tagC .retag true true absent = tagged ∧ absent.present = tagged.present ∧
    absent ≠ tagged := by decide

theorem tag_context_invariant : Invariant (Possible tagC) State.present := by
  intro s t h
  obtain ⟨a,ha,he⟩ := h
  cases a
  · simp [eligible,tagC] at ha
  · simp [eligible,tagC] at ha
  · rw [← he]; rfl
  · rw [← he]; rfl
theorem tag_reach_not_state_fixed : Reach (Possible tagC) absent tagged ∧ absent ≠ tagged :=
  ⟨Reach.step (Reach.refl _) retag_possible,by decide⟩
theorem tag_invariant_prevents_rise : ¬ Reach (Possible tagC) absent present :=
  no_reach_different tag_context_invariant (by decide)
theorem rise_refutes_presence_invariance : ¬ Invariant (Possible riseC) State.present :=
  reach_change_refutes_invariant (Reach.step (Reach.refl _) rise_possible) (by decide)
theorem observed_invariant_not_global_fixed :
    Invariant (Possible tagC) State.present ∧ ∃ s t, Possible tagC s t ∧ s ≠ t :=
  ⟨tag_context_invariant,⟨absent,tagged,retag_possible,by decide⟩⟩

-- Different possible contexts versus a specified reachable schedule.
def anyContext (s t : State) : Prop := ∃ c, Possible c s t
theorem any_context_rise : Reach anyContext absent present :=
  Reach.step (Reach.refl _) ⟨riseC,rise_possible⟩
theorem any_context_fall : Reach anyContext present absent :=
  Reach.step (Reach.refl _) ⟨fallC,fall_possible⟩
theorem possible_cycle_without_actual_schedule :
    Reach anyContext absent present ∧ Reach anyContext present absent ∧
    perform noneC .grow true true absent = absent :=
  ⟨any_context_rise,any_context_fall,rfl⟩

-- A finite shared-resource model, independent of the previous toy.
-- The same stock token is required for either local construction.
structure Shared where
  left : Bool
  right : Bool
  token : Bool
  deriving DecidableEq, Repr

inductive SharedStep : Shared → Shared → Prop where
  | idle (s : Shared) : SharedStep s s
  | allocateLeft (r : Bool) : SharedStep ⟨false,r,true⟩ ⟨true,r,false⟩
  | allocateRight (l : Bool) : SharedStep ⟨l,false,true⟩ ⟨l,true,false⟩

def units (b : Bool) : Nat := if b then 1 else 0
def mass (s : Shared) : Nat := units s.left + units s.right + units s.token

theorem mass_step : Invariant SharedStep mass := by
  intro s t h
  cases h with
  | idle => rfl
  | allocateLeft r => cases r <;> rfl
  | allocateRight l => cases l <;> rfl

def initial : Shared := ⟨false,false,true⟩
def leftOnly : Shared := ⟨true,false,false⟩
def rightOnly : Shared := ⟨false,true,false⟩
def both : Shared := ⟨true,true,false⟩

theorem left_attainable : Reach SharedStep initial leftOnly :=
  Reach.step (Reach.refl _) (SharedStep.allocateLeft false)
theorem right_attainable : Reach SharedStep initial rightOnly :=
  Reach.step (Reach.refl _) (SharedStep.allocateRight false)
theorem both_unattainable : ¬ Reach SharedStep initial both :=
  no_reach_different mass_step (by decide)
theorem local_possibility_not_joint :
    (∃ s, Reach SharedStep initial s ∧ s.left = true) ∧
    (∃ s, Reach SharedStep initial s ∧ s.right = true) ∧
    ¬ ∃ s, Reach SharedStep initial s ∧ s.left = true ∧ s.right = true := by
  refine ⟨⟨leftOnly,left_attainable,rfl⟩,⟨rightOnly,right_attainable,rfl⟩,?_⟩
  rintro ⟨s,h,hl,hr⟩
  have hm := invariant_reach mass_step h
  change mass initial = mass s at hm
  simp [mass,initial,units,hl,hr] at hm
  omega

-- Compatibility with a transition policy does not imply its goodness.
def desired (s : State) : Bool := s.present
theorem reachable_adverse_change :
    Possible fallC present absent ∧ desired present = true ∧ desired absent = false :=
  ⟨fall_possible,rfl,rfl⟩
theorem stable_observable_not_fixed_world :
    Reach (Possible tagC) absent tagged ∧ desired absent = desired tagged ∧
    absent ≠ tagged :=
  ⟨Reach.step (Reach.refl _) retag_possible,rfl,by decide⟩

-- Independent histories of conditions are inputs, not inferred from endpoints.
def run (s : State) : List (Conditions × Action × Bool × Bool) → State
  | [] => s
  | (c,a,h,e)::rest => run (perform c a h e s) rest
theorem run_append (s : State) (l r : List (Conditions × Action × Bool × Bool)) :
    run s (l ++ r) = run (run s l) r := by
  induction l generalizing s with
  | nil => rfl
  | cons head tail ih =>
    rcases head with ⟨c,a,h,e⟩
    simp [run,ih]
theorem schedule_differs_same_start :
    run absent [(riseC,.grow,true,true)] ≠ run absent [(riseC,.grow,true,false)] := by decide
theorem cycle_endpoint_does_not_recover_history :
    run absent [(riseC,.grow,true,true),(fallC,.drop,true,true)] = run absent [] := rfl
theorem cycling_not_fixed_along_path :
    run absent [(riseC,.grow,true,true),(fallC,.drop,true,true)] = absent ∧
    run absent [(riseC,.grow,true,true)] ≠ absent := by decide

-- One-way context: a genuine change exists, but no reverse change is licensed.
theorem rise_preserves_present {s t : State} (h : Possible riseC s t)
    (hp : s.present = true) : t.present = true := by
  obtain ⟨a,ha,he⟩ := h
  cases a
  · rw [← he]; rfl
  · simp [eligible,riseC] at ha
  · simp [eligible,riseC] at ha
  · rw [← he]; exact hp

theorem rise_reach_preserves_present {s t : State} (r : Reach (Possible riseC) s t)
    (hp : s.present = true) : t.present = true := by
  induction r with
  | refl => exact hp
  | step _ hstep ih => exact rise_preserves_present hstep ih

theorem rise_context_no_reverse : ¬ Reach (Possible riseC) present absent := by
  intro r
  have h := rise_reach_preserves_present r rfl
  cases h
theorem noninvariance_not_all_reachable :
    ¬ Invariant (Possible riseC) State.present ∧
    Reach (Possible riseC) absent present ∧ ¬ Reach (Possible riseC) present absent :=
  ⟨rise_refutes_presence_invariance,Reach.step (Reach.refl _) rise_possible,rise_context_no_reverse⟩

theorem no_changing_step_from_invariant {S A C : Type}
    (R : C → S → S → Prop) (f : S → A)
    (h : ∀ c s t, R c s t → f s = f t) (c : C) (s t : S)
    (different : f s ≠ f t) : ¬ R c s t :=
  fun a => different (h c s t a)

theorem changing_step_classical {S A : Type} (R : S → S → Prop) (f : S → A)
    (h : ¬ Invariant R f) : ∃ s t, R s t ∧ f s ≠ f t := by
  classical
  apply Classical.byContradiction
  intro hn
  apply h
  intro s t hr
  apply Classical.byContradiction
  intro he
  exact hn ⟨s,t,hr,he⟩

end Madhyamaka.Ch24V14
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V14.invariant_reach
#print axioms Madhyamaka.Ch24V14.reach_change_refutes_invariant
#print axioms Madhyamaka.Ch24V14.invariant_iff_reach_invariant
#print axioms Madhyamaka.Ch24V14.no_reach_different
#print axioms Madhyamaka.Ch24V14.reach_mono
#print axioms Madhyamaka.Ch24V14.eligible_grow_iff
#print axioms Madhyamaka.Ch24V14.idle_possible
#print axioms Madhyamaka.Ch24V14.denied_unchanged
#print axioms Madhyamaka.Ch24V14.unexecuted_unchanged
#print axioms Madhyamaka.Ch24V14.ineligible_unchanged
#print axioms Madhyamaka.Ch24V14.executed_eligible
#print axioms Madhyamaka.Ch24V14.actual_is_possible
#print axioms Madhyamaka.Ch24V14.every_possible_has_execution
#print axioms Madhyamaka.Ch24V14.change_requires_authorization
#print axioms Madhyamaka.Ch24V14.change_requires_execution
#print axioms Madhyamaka.Ch24V14.change_requires_eligibility
#print axioms Madhyamaka.Ch24V14.rise_possible
#print axioms Madhyamaka.Ch24V14.fall_possible
#print axioms Madhyamaka.Ch24V14.retag_possible
#print axioms Madhyamaka.Ch24V14.no_support_no_rise
#print axioms Madhyamaka.Ch24V14.resource_without_request_not_growth
#print axioms Madhyamaka.Ch24V14.request_without_resource_not_growth
#print axioms Madhyamaka.Ch24V14.eligible_not_actual
#print axioms Madhyamaka.Ch24V14.same_conditions_two_actuals
#print axioms Madhyamaka.Ch24V14.no_authority_despite_conditions
#print axioms Madhyamaka.Ch24V14.actual_rise
#print axioms Madhyamaka.Ch24V14.actual_fall
#print axioms Madhyamaka.Ch24V14.stable_despite_eligibility
#print axioms Madhyamaka.Ch24V14.tag_change_not_observable_presence
#print axioms Madhyamaka.Ch24V14.tag_context_invariant
#print axioms Madhyamaka.Ch24V14.tag_reach_not_state_fixed
#print axioms Madhyamaka.Ch24V14.tag_invariant_prevents_rise
#print axioms Madhyamaka.Ch24V14.rise_refutes_presence_invariance
#print axioms Madhyamaka.Ch24V14.observed_invariant_not_global_fixed
#print axioms Madhyamaka.Ch24V14.any_context_rise
#print axioms Madhyamaka.Ch24V14.any_context_fall
#print axioms Madhyamaka.Ch24V14.possible_cycle_without_actual_schedule
#print axioms Madhyamaka.Ch24V14.mass_step
#print axioms Madhyamaka.Ch24V14.left_attainable
#print axioms Madhyamaka.Ch24V14.right_attainable
#print axioms Madhyamaka.Ch24V14.both_unattainable
#print axioms Madhyamaka.Ch24V14.local_possibility_not_joint
#print axioms Madhyamaka.Ch24V14.reachable_adverse_change
#print axioms Madhyamaka.Ch24V14.stable_observable_not_fixed_world
#print axioms Madhyamaka.Ch24V14.run_append
#print axioms Madhyamaka.Ch24V14.schedule_differs_same_start
#print axioms Madhyamaka.Ch24V14.cycle_endpoint_does_not_recover_history
#print axioms Madhyamaka.Ch24V14.cycling_not_fixed_along_path
#print axioms Madhyamaka.Ch24V14.rise_preserves_present
#print axioms Madhyamaka.Ch24V14.rise_reach_preserves_present
#print axioms Madhyamaka.Ch24V14.rise_context_no_reverse
#print axioms Madhyamaka.Ch24V14.noninvariance_not_all_reachable
#print axioms Madhyamaka.Ch24V14.no_changing_step_from_invariant
#print axioms Madhyamaka.Ch24V14.changing_step_classical
