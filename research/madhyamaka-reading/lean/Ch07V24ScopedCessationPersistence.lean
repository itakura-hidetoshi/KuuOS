/- Synthetic scoped end and persistence; not an exegesis in Lean. -/
namespace Ch07V24

structure Scope where
  object : Nat
  time : Nat
  place : Nat
  aspect : Nat

def Exclusive (Stay End : Scope → Prop) : Prop :=
  ∀ s, End s → ¬ Stay s

theorem same_scope_exclusion {Stay End : Scope → Prop}
    (h : Exclusive Stay End) {p q : Scope}
    (same : p = q) (hp : End p) : ¬ Stay q := by
  subst q
  exact h p hp

def Stays (s : Scope) : Prop := s.aspect = 0 ∧ s.time < 4

def Ends (s : Scope) : Prop := s.aspect = 1 ∨ 4 ≤ s.time

theorem concrete_exclusion : Exclusive Stays Ends := by
  intro s he hs
  rcases he with ha | ht
  · have h : (0 : Nat) = 1 := hs.1.symm.trans ha
    cases h
  · exact (Nat.not_lt_of_ge ht) hs.2

theorem aspects_differ_same_object_time_place :
    Stays ⟨7, 2, 3, 0⟩ ∧ Ends ⟨7, 2, 3, 1⟩ :=
  ⟨⟨rfl, by decide⟩, Or.inl rfl⟩

theorem not_ending_now_but_later :
    ¬ Ends ⟨7, 2, 3, 0⟩ ∧ Ends ⟨7, 4, 3, 0⟩ := by
  refine ⟨?_, Or.inr (Nat.le_refl 4)⟩
  intro h
  rcases h with ha | ht
  · change (0 : Nat) = 1 at ha
    cases ha
  · exact (Nat.not_lt_of_ge ht) (by decide : (2 : Nat) < 4)

inductive Observation where
  | missing | seen

def Report (_ : Scope) : Observation := .missing

theorem no_report_can_coexist_with_ending :
    Report ⟨7, 4, 3, 0⟩ = .missing ∧ Ends ⟨7, 4, 3, 0⟩ :=
  ⟨rfl, Or.inr (Nat.le_refl 4)⟩

theorem not_ending_insufficient_for_stay :
    ∃ Stay End : Scope → Prop, Exclusive Stay End ∧
      ¬ End ⟨7, 2, 3, 0⟩ ∧ ¬ Stay ⟨7, 2, 3, 0⟩ := by
  refine ⟨(fun _ => False), Ends, ?_, not_ending_now_but_later.1, id⟩
  intro _ _ h
  exact h

def InEndProcess (s : Scope) : Prop := 2 ≤ s.time ∧ s.time < 4

theorem process_and_stay_overlap_same_scope :
    Stays ⟨7, 2, 3, 0⟩ ∧ InEndProcess ⟨7, 2, 3, 0⟩ :=
  ⟨⟨rfl, by decide⟩, ⟨by decide, by decide⟩⟩

theorem process_is_not_exclusive : ¬ Exclusive Stays InEndProcess := by
  intro h
  exact h ⟨7, 2, 3, 0⟩ process_and_stay_overlap_same_scope.2
    process_and_stay_overlap_same_scope.1

#print axioms same_scope_exclusion
#print axioms concrete_exclusion
#print axioms aspects_differ_same_object_time_place
#print axioms not_ending_now_but_later
#print axioms no_report_can_coexist_with_ending
#print axioms not_ending_insufficient_for_stay

#print axioms process_and_stay_overlap_same_scope
#print axioms process_is_not_exclusive

end Ch07V24
