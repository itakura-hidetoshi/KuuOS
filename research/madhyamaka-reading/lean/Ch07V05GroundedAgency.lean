set_option autoImplicit false
set_option warningAsError true

/- Synthetic tests of pre-state dependence, not a proof of MMK 7.5. -/
namespace Madhyamaka.Ch07V05

structure Snapshot where
  basic : Bool
  derivative : Bool
  fromBasic : Bool

def initial : Snapshot := ⟨false, false, false⟩
def started : Snapshot := ⟨true, true, true⟩

def Licensed (s : Snapshot) : Prop := s.derivative = true ∧ s.fromBasic = true

theorem existing_derivative_not_enough (b : Bool) :
    ¬ Licensed ⟨b, true, false⟩ := by
  intro h
  cases h.2

inductive Step : Snapshot → Snapshot → Prop where
  | generateDerivative (s : Snapshot) : s.basic = true →
      Step s { s with derivative := true, fromBasic := true }
  | generateBasic (s : Snapshot) : Licensed s →
      Step s { s with basic := true }

theorem no_first_step (s : Snapshot) : ¬ Step initial s := by
  intro h
  cases h with
  | generateDerivative hb => cases hb
  | generateBasic hg => cases hg.1

inductive Reach : Snapshot → Prop where
  | begin : Reach initial
  | next {s t : Snapshot} : Reach s → Step s t → Reach t

theorem stays_initial {s : Snapshot} (h : Reach s) : s = initial := by
  induction h with
  | begin => rfl
  | next _ hstep ih =>
      cases ih
      exact False.elim (no_first_step _ hstep)

theorem no_started_trace : ¬ Reach started := by
  intro h
  have hbad := congrArg Snapshot.basic (stays_initial h)
  cases hbad

-- Different rule: jointly produce the two roles from a separate premise.
inductive JointStep (condition : Prop) : Snapshot → Snapshot → Prop where
  | together : condition → JointStep condition initial started

theorem joint_is_available_when_grounded (p : Prop) (h : p) :
    JointStep p initial started := .together h

theorem joint_needs_its_own_condition {p : Prop}
    (h : JointStep p initial started) : p := by
  cases h with
  | together hp => exact hp

-- Observation of provenance is separate from a fact about provenance.
def FitsObservation (report : Option Bool) (actual : Bool) : Prop :=
  ∀ b, report = some b → actual = b

theorem unknown_fits_both :
    FitsObservation none true ∧ FitsObservation none false := by
  constructor <;> intro _ h <;> cases h

theorem confirmed_negative_blocks_role (s : Snapshot)
    (h : FitsObservation (some false) s.fromBasic) : ¬ Licensed s := by
  intro hh
  have hf := h false rfl
  have bad : false = true := hf.symm.trans hh.2
  cases bad

theorem joint_can_coexist_with_no_sequential_start (p : Prop) (h : p) :
    JointStep p initial started ∧ ¬ Reach started :=
  ⟨joint_is_available_when_grounded p h, no_started_trace⟩

-- Later evidence cannot change whether the earlier snapshot met the guard.
theorem later_license_does_not_supply_earlier_guard (s t : Snapshot)
    (h : s.fromBasic = false) (ht : Licensed t) : Licensed t ∧ ¬ Licensed s := by
  refine ⟨ht, ?_⟩
  intro hs
  have bad : false = true := h.symm.trans hs.2
  cases bad

-- A license is a necessary input of this constructor, not a claim that
-- any specific effect observation has been made.
theorem can_encode_step_from_licensed (s : Snapshot) (h : Licensed s) :
    Step s { s with basic := true } := .generateBasic s h

end Madhyamaka.Ch07V05

#print axioms Madhyamaka.Ch07V05.existing_derivative_not_enough
#print axioms Madhyamaka.Ch07V05.no_first_step
#print axioms Madhyamaka.Ch07V05.stays_initial
#print axioms Madhyamaka.Ch07V05.no_started_trace
#print axioms Madhyamaka.Ch07V05.joint_is_available_when_grounded
#print axioms Madhyamaka.Ch07V05.joint_needs_its_own_condition
#print axioms Madhyamaka.Ch07V05.unknown_fits_both
#print axioms Madhyamaka.Ch07V05.confirmed_negative_blocks_role
#print axioms Madhyamaka.Ch07V05.joint_can_coexist_with_no_sequential_start
#print axioms Madhyamaka.Ch07V05.later_license_does_not_supply_earlier_guard
#print axioms Madhyamaka.Ch07V05.can_encode_step_from_licensed
