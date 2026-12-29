import Lean
namespace Madhyamaka.Ch23V25
-- A conventional state model, not an encoding of svabhāva.
inductive Status where
  | absent | inactive | active
  deriving DecidableEq, Repr
def present : Status → Bool
  | .absent => false
  | _ => true
def acting : Status → Bool
  | .active => true
  | _ => false
def stop : Status → Status
  | .active => .inactive
  | s => s
def remove (_ : Status) : Status := .absent
def create (support : Bool) (s : Status) : Status :=
  if support then match s with
    | .absent => .active
    | _ => s
  else s
theorem absent_not_inactive : Status.absent ≠ Status.inactive := by decide
theorem absent_and_inactive_not_acting : acting .absent = false ∧ acting .inactive = false := ⟨rfl,rfl⟩
theorem present_inactive : present .inactive = true := rfl
theorem active_implies_present (s : Status) (h : acting s = true) : present s = true := by
  cases s <;> simp_all [acting,present]
theorem joint_predicates_identify (s t : Status)
    (hp : present s = present t) (ha : acting s = acting t) : s = t := by
  cases s <;> cases t <;> simp_all [present,acting]
theorem acting_not_identify : acting .absent = acting .inactive := rfl
theorem no_acting_decoder : ¬ ∃ d : Bool → Status, ∀ s, d (acting s) = s := by
  rintro ⟨d,h⟩
  exact absent_not_inactive ((h .absent).symm.trans (h .inactive))
theorem stop_absent : stop .absent = .absent := rfl
theorem stop_inactive : stop .inactive = .inactive := rfl
theorem stop_active : stop .active = .inactive := rfl
theorem stop_preserves_presence (s : Status) : present (stop s) = present s := by cases s <;> rfl
theorem stop_no_active (s : Status) : acting (stop s) = false := by cases s <;> rfl
theorem stop_idempotent (s : Status) : stop (stop s) = stop s := by cases s <;> rfl
theorem exact_stop_change (s : Status) : stop s ≠ s ↔ s = .active := by cases s <;> simp [stop]
theorem remove_all_absent (s : Status) : remove s = .absent := rfl
theorem remove_not_stop (s : Status) : remove s = stop s ↔ s = .absent := by
  cases s <;> simp [remove,stop]
theorem create_supported : create true .absent = .active := rfl
theorem create_unsupported (s : Status) : create false s = s := rfl
theorem existence_depends_on_support : present (create true .absent) ≠ present (create false .absent) := by decide
theorem no_support_absorption : stop (create true .absent) = .inactive := rfl
theorem stop_not_original_absence : stop (create true .absent) ≠ .absent := by decide
-- Status changes are scoped to one object and context.
structure Snapshot where
  target : Nat
  context : Nat
  status : Status
  deriving DecidableEq, Repr
def sameFrame (s t : Snapshot) : Prop := s.target = t.target ∧ s.context = t.context
def stopAt (s : Snapshot) : Snapshot := {s with status := stop s.status}
def removeAt (s : Snapshot) : Snapshot := {s with status := remove s.status}
theorem stop_sameFrame (s : Snapshot) : sameFrame s (stopAt s) := ⟨rfl,rfl⟩
theorem remove_sameFrame (s : Snapshot) : sameFrame s (removeAt s) := ⟨rfl,rfl⟩
def GenuineStop (s t : Snapshot) : Prop :=
  sameFrame s t ∧ s.status = .active ∧ t.status = .inactive
theorem genuine_stop_iff_active (s : Snapshot) : GenuineStop s (stopAt s) ↔ s.status = .active := by
  constructor
  · exact fun h => h.2.1
  · intro h
    exact ⟨stop_sameFrame s,h,by simp [stopAt,h,stop]⟩
theorem remove_not_genuineStop (s : Snapshot) : ¬ GenuineStop s (removeAt s) := by
  intro h
  exact absent_not_inactive h.2.2
theorem genuine_stop_preserves_presence (s t : Snapshot) (h : GenuineStop s t) :
    present s.status = true ∧ present t.status = true := by
  rw [h.2.1,h.2.2]; exact ⟨rfl,rfl⟩
theorem different_target_no_stop : ¬ GenuineStop ⟨0,0,.active⟩ ⟨1,0,.inactive⟩ := by
  simp [GenuineStop,sameFrame]
theorem different_context_no_stop : ¬ GenuineStop ⟨0,0,.active⟩ ⟨0,1,.inactive⟩ := by
  simp [GenuineStop,sameFrame]
def execute (allowed requested performed : Bool) (s : Snapshot) : Snapshot :=
  if allowed && requested && performed then stopAt s else s
theorem execute_blocked (r p : Bool) (s : Snapshot) : execute false r p s = s := rfl
theorem execute_not_requested (a p : Bool) (s : Snapshot) : execute a false p s = s := by simp [execute]
theorem execute_not_performed (a r : Bool) (s : Snapshot) : execute a r false s = s := by simp [execute]
theorem execute_all (s : Snapshot) : execute true true true s = stopAt s := rfl
theorem no_stop_self (s : Snapshot) : ¬ GenuineStop s s := by
  intro h
  have e : Status.active = Status.inactive := h.2.1.symm.trans h.2.2
  cases e
theorem genuine_execute_iff (a r p : Bool) (s : Snapshot) :
    GenuineStop s (execute a r p s) ↔ a = true ∧ r = true ∧ p = true ∧ s.status = .active := by
  cases a <;> cases r <;> cases p <;> simp [execute,no_stop_self,genuine_stop_iff_active]
theorem stopped_and_noop_same_post :
    stopAt ⟨0,0,.active⟩ = stopAt ⟨0,0,.inactive⟩ := rfl
theorem no_prior_reconstruction : ¬ ∃ d : Snapshot → Status, ∀ s, d (stopAt s) = s.status := by
  rintro ⟨d,h⟩
  have e := (h ⟨0,0,.active⟩).symm.trans (h ⟨0,0,.inactive⟩)
  cases e
-- Distinguish disclosed absence from an absent observation.
def view (seen : Bool) (s : Snapshot) : Option Status :=
  if seen then some s.status else none
theorem hidden_absent_not_absent : view false ⟨0,0,.absent⟩ ≠ some .absent := by decide
theorem verified_absent : view true ⟨0,0,.absent⟩ = some .absent := rfl
theorem inactive_not_absent_view : view true ⟨0,0,.inactive⟩ ≠ some .absent := by decide
theorem hidden_all_equal (s t : Snapshot) : view false s = view false t := rfl
theorem no_missing_status_decoder : ¬ ∃ d : Option Status → Status, ∀ s, d (view false s) = s.status := by
  rintro ⟨d,h⟩
  exact absent_not_inactive ((h ⟨0,0,.absent⟩).symm.trans (h ⟨0,0,.inactive⟩))
theorem observed_status_not_frame :
    view true ⟨0,0,.active⟩ = view true ⟨1,1,.active⟩ := rfl
theorem no_view_target_decoder : ¬ ∃ d : Option Status → Nat, ∀ s, d (view true s) = s.target := by
  rintro ⟨d,h⟩
  have e := (h ⟨0,0,.active⟩).symm.trans (h ⟨1,1,.active⟩)
  cases e
def Receipt (s t : Snapshot) (allowed executed observedBefore observedAfter : Bool) : Prop :=
  GenuineStop s t ∧ allowed = true ∧ executed = true ∧
    view observedBefore s = some .active ∧ view observedAfter t = some .inactive
theorem receipt_genuine {s t : Snapshot} {a e b c : Bool} (h : Receipt s t a e b c) : GenuineStop s t := h.1
theorem receipt_needs_both_observations {s t : Snapshot} {a e b c : Bool}
    (h : Receipt s t a e b c) : b = true ∧ c = true := by
  cases b <;> cases c <;> simp_all [Receipt,view]
theorem receipt_for_stop (s : Snapshot) (h : s.status = .active) :
    Receipt s (stopAt s) true true true true := by
  refine ⟨(genuine_stop_iff_active s).mpr h,rfl,rfl,?_,?_⟩
  · simp [view,h]
  · simp [view,stopAt,h,stop]
theorem no_receipt_without_execution  (s t : Snapshot) (a b c : Bool) :
    ¬ Receipt s t a false b c := by simp [Receipt]
theorem preabsence_no_receipt (s t : Snapshot) (a e b c : Bool)
    (h : s.status = .absent) : ¬ Receipt s t a e b c := by
  intro r
  have x : Status.absent = Status.active := h.symm.trans r.1.2.1
  cases x
-- A local absence is not universal absence; time and transition receipts are separate.
def AlwaysAbsent (history : Nat → Status) : Prop := ∀ n, history n = .absent
def arrival (n : Nat) : Status := if n = 0 then .absent else .active
theorem arrival_initial_absent : arrival 0 = .absent := rfl
theorem arrival_later_active : arrival 1 = .active := rfl
theorem single_absence_not_universal : ¬ AlwaysAbsent arrival := by
  intro h
  have e := (h 1).symm.trans arrival_later_active
  cases e
theorem universal_absence_no_active (history : Nat → Status) (h : AlwaysAbsent history) (n : Nat) :
    history n ≠ .active := by rw [h n]; decide
def relapse (n : Nat) : Status := if n = 1 then .inactive else .active
theorem relapse_stop_then_active : relapse 0 = .active ∧ relapse 1 = .inactive ∧ relapse 2 = .active := by decide
def TimedReceipt (trace : Nat → Snapshot) (i j : Nat) (a e b c : Bool) : Prop :=
  i < j ∧ Receipt (trace i) (trace j) a e b c
theorem timed_receipt_order {trace : Nat → Snapshot} {i j : Nat} {a e b c : Bool}
    (h : TimedReceipt trace i j a e b c) : i < j := h.1
theorem no_same_time_receipt (trace : Nat → Snapshot) (i : Nat) (a e b c : Bool) :
    ¬ TimedReceipt trace i i a e b c := by simp [TimedReceipt]
def relapseTrace (n : Nat) : Snapshot := ⟨0,0,relapse n⟩
theorem timed_receipt_relapse :
    TimedReceipt relapseTrace 0 1 true true true true ∧ (relapseTrace 2).status = .active := by
  constructor
  · refine ⟨by decide, ?_⟩
    exact ⟨⟨⟨rfl,rfl⟩,rfl,rfl⟩,rfl,rfl,rfl,rfl⟩
  · rfl
end Madhyamaka.Ch23V25
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V25.absent_not_inactive
#print axioms Madhyamaka.Ch23V25.absent_and_inactive_not_acting
#print axioms Madhyamaka.Ch23V25.present_inactive
#print axioms Madhyamaka.Ch23V25.active_implies_present
#print axioms Madhyamaka.Ch23V25.joint_predicates_identify
#print axioms Madhyamaka.Ch23V25.acting_not_identify
#print axioms Madhyamaka.Ch23V25.no_acting_decoder
#print axioms Madhyamaka.Ch23V25.stop_absent
#print axioms Madhyamaka.Ch23V25.stop_inactive
#print axioms Madhyamaka.Ch23V25.stop_active
#print axioms Madhyamaka.Ch23V25.stop_preserves_presence
#print axioms Madhyamaka.Ch23V25.stop_no_active
#print axioms Madhyamaka.Ch23V25.stop_idempotent
#print axioms Madhyamaka.Ch23V25.exact_stop_change
#print axioms Madhyamaka.Ch23V25.remove_all_absent
#print axioms Madhyamaka.Ch23V25.remove_not_stop
#print axioms Madhyamaka.Ch23V25.create_supported
#print axioms Madhyamaka.Ch23V25.create_unsupported
#print axioms Madhyamaka.Ch23V25.existence_depends_on_support
#print axioms Madhyamaka.Ch23V25.no_support_absorption
#print axioms Madhyamaka.Ch23V25.stop_not_original_absence
#print axioms Madhyamaka.Ch23V25.stop_sameFrame
#print axioms Madhyamaka.Ch23V25.remove_sameFrame
#print axioms Madhyamaka.Ch23V25.genuine_stop_iff_active
#print axioms Madhyamaka.Ch23V25.remove_not_genuineStop
#print axioms Madhyamaka.Ch23V25.genuine_stop_preserves_presence
#print axioms Madhyamaka.Ch23V25.different_target_no_stop
#print axioms Madhyamaka.Ch23V25.different_context_no_stop
#print axioms Madhyamaka.Ch23V25.execute_blocked
#print axioms Madhyamaka.Ch23V25.execute_not_requested
#print axioms Madhyamaka.Ch23V25.execute_not_performed
#print axioms Madhyamaka.Ch23V25.execute_all
#print axioms Madhyamaka.Ch23V25.no_stop_self
#print axioms Madhyamaka.Ch23V25.genuine_execute_iff
#print axioms Madhyamaka.Ch23V25.stopped_and_noop_same_post
#print axioms Madhyamaka.Ch23V25.no_prior_reconstruction
#print axioms Madhyamaka.Ch23V25.hidden_absent_not_absent
#print axioms Madhyamaka.Ch23V25.verified_absent
#print axioms Madhyamaka.Ch23V25.inactive_not_absent_view
#print axioms Madhyamaka.Ch23V25.hidden_all_equal
#print axioms Madhyamaka.Ch23V25.no_missing_status_decoder
#print axioms Madhyamaka.Ch23V25.observed_status_not_frame
#print axioms Madhyamaka.Ch23V25.no_view_target_decoder
#print axioms Madhyamaka.Ch23V25.receipt_genuine
#print axioms Madhyamaka.Ch23V25.receipt_needs_both_observations
#print axioms Madhyamaka.Ch23V25.receipt_for_stop
#print axioms Madhyamaka.Ch23V25.no_receipt_without_execution
#print axioms Madhyamaka.Ch23V25.preabsence_no_receipt
#print axioms Madhyamaka.Ch23V25.arrival_initial_absent
#print axioms Madhyamaka.Ch23V25.arrival_later_active
#print axioms Madhyamaka.Ch23V25.single_absence_not_universal
#print axioms Madhyamaka.Ch23V25.universal_absence_no_active
#print axioms Madhyamaka.Ch23V25.relapse_stop_then_active
#print axioms Madhyamaka.Ch23V25.timed_receipt_order
#print axioms Madhyamaka.Ch23V25.no_same_time_receipt
#print axioms Madhyamaka.Ch23V25.timed_receipt_relapse
