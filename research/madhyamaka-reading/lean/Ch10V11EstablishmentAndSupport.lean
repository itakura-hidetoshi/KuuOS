namespace MMK.Ch10V11

structure State where
  carrier : Bool
  established : Bool
  running : Bool

def first (s t : State) : Prop :=
  s.established = false ∧ t.established = true

def viaRoleBearer (s : State) : Prop :=
  s.carrier = true ∧ s.established = true

def tick (support : Bool) (s : State) : State :=
  ⟨s.carrier, s.established || (s.carrier && support),
    s.carrier && support⟩

theorem initial_role_not_its_own_bearer {s t : State}
    (h : first s t) : ¬ viaRoleBearer s := by
  intro hs
  have bad : false = true := h.1.symm.trans hs.2
  cases bad

theorem admission_needs_bearer_and_support {s : State} {b : Bool}
    (h : first s (tick b s)) : s.carrier = true ∧ b = true := by
  cases s with
  | mk c e r =>
    cases c <;> cases e <;> cases b <;>
      simp_all [first, tick]

theorem present_carrier_can_acquire_role :
    let s : State := ⟨true, false, false⟩
    s.carrier = true ∧ first s (tick true s) :=
  ⟨rfl, rfl, rfl⟩

theorem established_record_persists {s : State} {b : Bool}
    (h : s.established = true) : (tick b s).established = true := by
  simp [tick, h]

theorem not_running_without_support (s : State) :
    (tick false s).running = false := by
  simp [tick]

theorem support_changes_running_not_first :
    let s : State := ⟨true, true, true⟩
    (tick true s).running = true ∧ (tick false s).running = false ∧
      ¬ first s (tick true s) ∧ (tick false s).established = true := by
  simp [tick, first]

#print axioms initial_role_not_its_own_bearer
#print axioms admission_needs_bearer_and_support
#print axioms present_carrier_can_acquire_role
#print axioms established_record_persists
#print axioms not_running_without_support
#print axioms support_changes_running_not_first

end MMK.Ch10V11
