namespace Madhyamaka.Ch21V14

structure Window where
  activeBefore : Bool
  activeAfter : Bool
  successorObserved : Bool
  stateBefore : Nat
  stateAfter : Nat

deriving DecidableEq

structure History where
  view : Window
  laterLink : Bool
  laterExists : Bool

def ended (h : History) : Prop :=
  h.view.activeBefore = true ∧ h.view.activeAfter = false

def tailAbsent (h : History) : Prop := h.laterLink = false

def continued : History := ⟨⟨true, false, false, 0, 1⟩, true, true⟩
def isolated : History := ⟨⟨true, false, false, 0, 1⟩, false, true⟩

theorem same_window_different_tail :
    continued.view = isolated.view ∧ ended continued ∧ ended isolated ∧
    (¬ tailAbsent continued) ∧ tailAbsent isolated := by
  refine ⟨rfl, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, ?_, rfl⟩
  intro h
  change true = false at h
  cases h

theorem ending_not_enough : ¬ ∀ h : History, ended h → tailAbsent h := by
  intro all
  exact same_window_different_tail.2.2.2.1
    (all continued same_window_different_tail.2.1)

theorem missing_observation_not_enough :
    ¬ ∀ h : History, h.view.successorObserved = false → tailAbsent h := by
  intro all
  exact same_window_different_tail.2.2.2.1 (all continued rfl)

theorem infer_absence_with_coverage (h : History)
    (cover : h.laterLink = true → h.view.successorObserved = true)
    (obs : h.view.successorObserved = false) : tailAbsent h := by
  cases e : h.laterLink with
  | false => exact e
  | true =>
      have h' := obs.symm.trans (cover e)
      cases h'


def changedWithoutEnding : Window := ⟨true, true, false, 0, 1⟩

theorem change_not_end :
    changedWithoutEnding.stateBefore ≠ changedWithoutEnding.stateAfter ∧ changedWithoutEnding.activeBefore = true ∧
      changedWithoutEnding.activeAfter = true := by
  exact ⟨by decide, rfl, rfl⟩

theorem ended_no_self_but_link :
    ended continued ∧ continued.view.activeAfter = false ∧ continued.laterLink = true :=
  ⟨⟨rfl, rfl⟩, rfl, rfl⟩

def successorExists (h : History) : Prop := h.laterExists = true

theorem later_object_not_enough : ∃ h : History, successorExists h ∧ tailAbsent h :=
  ⟨isolated, rfl, rfl⟩

inductive Route where
  | direct | via

def carries (d a b : Bool) : Route → Prop
  | .direct => d = true
  | .via => a = true ∧ b = true

theorem missing_direct_allows_via :
    ¬ carries false true true .direct ∧ carries false true true .via := by
  refine ⟨?_, rfl, rfl⟩
  intro h
  change false = true at h
  cases h

theorem cut_blocks_scoped (d a b : Bool) (hd : d = false) (ha : a = false) :
    ¬ ∃ r, carries d a b r := by
  rintro ⟨r, h⟩
  cases r with
  | direct =>
      change d = true at h
      cases hd.symm.trans h
  | via =>
      change a = true ∧ b = true at h
      cases ha.symm.trans h.1

#print axioms changedWithoutEnding
#print axioms change_not_end
#print axioms ended_no_self_but_link
#print axioms successorExists
#print axioms later_object_not_enough
#print axioms Route
#print axioms carries
#print axioms missing_direct_allows_via
#print axioms cut_blocks_scoped
#print axioms Window
#print axioms History
#print axioms ended
#print axioms tailAbsent
#print axioms continued
#print axioms isolated
#print axioms same_window_different_tail
#print axioms ending_not_enough
#print axioms missing_observation_not_enough
#print axioms infer_absence_with_coverage

end Madhyamaka.Ch21V14
