set_option autoImplicit false
namespace Ch18V04

inductive Evidence where
  | active | stopped | unknown
  deriving DecidableEq

-- The dependence rule is explicit; none of the paths is inferred t0 its label.
def NeedsRoute (event : Nat → Prop) (live : Nat → Bool → Prop) : Prop :=
  ∀ t, event t → ∃ p, live t p

theorem cut_all (event : Nat → Prop) (live : Nat → Bool → Prop)
    (dep : NeedsRoute event live) (t0 : Nat)
    (cut : ∀ t p, t0 ≤ t → ¬ live t p) :
    ∀ t, t0 ≤ t → ¬ event t := by
  intro t ht he
  obtain ⟨p,hp⟩ := dep t he
  exact cut t p ht hp

theorem one_cut_can_leave_effect :
    ∃ event live, NeedsRoute event live ∧ ¬ live 0 false ∧ event 0 := by
  refine ⟨fun _ => True, fun _ p => p = true, ?_, ?_, trivial⟩
  · intro t _; exact ⟨true, rfl⟩
  · intro h; cases h

theorem present_absence_is_not_future_absence :
    ∃ event live, NeedsRoute event live ∧ ¬ event 0 ∧ event 1 := by
  refine ⟨fun t => t = 1, fun t p => t = 1 ∧ p = true, ?_, ?_, rfl⟩
  · intro t ht; exact ⟨true, ht, rfl⟩
  · intro h; cases h

theorem missing_record_allows_two_statuses (b : Bool) :
    ∃ record : Evidence, ∃ actual : Bool,
      record = .unknown ∧ actual = b :=
  ⟨.unknown, b, rfl, rfl⟩

theorem cut_does_not_erase_past :
    ∃ event live, NeedsRoute event live ∧ event 0 ∧
      (∀ t p, 1 ≤ t → ¬ live t p) := by
  refine ⟨fun t => t = 0, fun t p => t = 0 ∧ p = true, ?_, rfl, ?_⟩
  · intro t ht; exact ⟨true, ht, rfl⟩
  · intro t p ht hp
    rw [hp.1] at ht
    exact (Nat.not_succ_le_zero 0) ht

#print axioms cut_all
#print axioms one_cut_can_leave_effect
#print axioms present_absence_is_not_future_absence
#print axioms missing_record_allows_two_statuses
#print axioms cut_does_not_erase_past
def AtCut (live : Nat → Bool → Prop) (t : Nat) : Prop := ∀ p, ¬ live t p

theorem persistent_cut_excludes_future (event : Nat → Prop) (live : Nat → Bool → Prop)
    (dep : NeedsRoute event live) (t0 : Nat) (now : AtCut live t0)
    (persist : ∀ t, t0 ≤ t → AtCut live t0 → AtCut live t) :
    ∀ t, t0 ≤ t → ¬ event t :=
  cut_all event live dep t0 (fun t p ht => persist t ht now p)

theorem cut_now_does_not_supply_persistence :
    ∃ event live, NeedsRoute event live ∧ AtCut live 0 ∧ event 1 := by
  refine ⟨fun t => t = 1, fun t p => t = 1 ∧ p = true, ?_, ?_, rfl⟩
  · intro t ht; exact ⟨true, ht, rfl⟩
  · intro p h; cases h.1

#print axioms persistent_cut_excludes_future
#print axioms cut_now_does_not_supply_persistence
def Inspected (p : Bool) : Prop := p = false

theorem observed_cut_not_exhaustive :
    ∃ event live, NeedsRoute event live ∧
      (∀ p, Inspected p → ¬ live 0 p) ∧ event 0 := by
  refine ⟨fun _ => True, fun _ p => p = true, ?_, ?_, trivial⟩
  · intro t _; exact ⟨true, rfl⟩
  · intro p hp hl
    exact Bool.noConfusion (hp.symm.trans hl)

#print axioms observed_cut_not_exhaustive
end Ch18V04
