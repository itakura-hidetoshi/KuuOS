/- Synthetic comparison for MMK 10.8; not a proof of the verse. -/
namespace Ch10V08MutualConstraint

def Mutual (a b : Bool) : Prop :=
  (a = true → b = true) ∧ (b = true → a = true)

def StrictBoth (rankA rankB : Nat) : Prop :=
  rankA < rankB ∧ rankB < rankA

theorem mutual_iff_equal (a b : Bool) : Mutual a b ↔ a = b := by
  constructor
  · intro h
    cases a <;> cases b
    · rfl
    · have hbad : false = true := h.2 rfl
      cases hbad
    · have hbad : false = true := h.1 rfl
      cases hbad
    · rfl
  · intro h
    subst b
    exact ⟨fun ha => ha, fun ha => ha⟩

theorem both_active : Mutual true true :=
  (mutual_iff_equal true true).2 rfl

theorem both_inactive : Mutual false false :=
  (mutual_iff_equal false false).2 rfl

theorem no_strict_mutual_rank (rankA rankB : Nat) :
    ¬ StrictBoth rankA rankB := by
  intro h
  exact (Nat.lt_irrefl rankA) (Nat.lt_trans h.1 h.2)

theorem mutual_does_not_force_activation :
    ¬ (∀ a b : Bool, Mutual a b → a = true ∧ b = true) := by
  intro h
  have hbad : false = true := (h false false both_inactive).1
  cases hbad

theorem one_way_rank_does_not_reverse :
    ∃ a b : Nat, a < b ∧ ¬ b < a :=
  ⟨0, 1, Nat.zero_lt_succ 0, Nat.not_lt_zero 1⟩

theorem consistent_without_mutual_prior_rank :
    Mutual true true ∧ ¬ (∃ a b : Nat, StrictBoth a b) := by
  refine ⟨both_active, ?_⟩
  rintro ⟨a, b, h⟩
  exact no_strict_mutual_rank a b h

-- A distinct, externally enabled step, not inferred from Mutual.
inductive CommitStep : Bool → (Bool × Bool) → (Bool × Bool) → Prop where
  | commit : CommitStep true (false, false) (true, true)

theorem joint_commit : CommitStep true (false, false) (true, true) :=
  .commit

theorem no_commit_without_external_enable {x y : Bool × Bool} :
    ¬ CommitStep false x y := by
  intro h
  cases h

theorem commit_cannot_end_in_a_half_state {enabled : Bool} {x y : Bool × Bool}
    (h : CommitStep enabled x y) : y = (true, true) := by
  cases h
  rfl

#print axioms joint_commit
#print axioms no_commit_without_external_enable
#print axioms commit_cannot_end_in_a_half_state
#print axioms mutual_iff_equal
#print axioms both_active
#print axioms both_inactive
#print axioms no_strict_mutual_rank
#print axioms mutual_does_not_force_activation
#print axioms one_way_rank_does_not_reverse
#print axioms consistent_without_mutual_prior_rank

end Ch10V08MutualConstraint
