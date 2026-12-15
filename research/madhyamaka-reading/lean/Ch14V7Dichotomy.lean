namespace Ch14V7Dichotomy

-- Exhaustiveness and the two restrictions are explicit model inputs.
theorem no_initial_ground {S : Type} (Other Same Initially : S → Prop)
    (cover : ∀ s, Other s ∨ Same s)
    (requiresNoPrior : ∀ s, Initially s → ¬ Other s)
    (excludesSame : ∀ s, Same s → ¬ Initially s) :
    ¬ ∃ s, Initially s := by
  rintro ⟨s, initial⟩
  cases cover s with
  | inl other => exact (requiresNoPrior s initial) other
  | inr same => exact (excludesSame s same) initial

-- Each conclusion requires its own bridge to the rejected ground.
theorem neither_when_both_need_ground (Ground Other Same : Prop)
    (noGround : ¬ Ground) (otherNeeds : Other → Ground)
    (sameNeeds : Same → Ground) : ¬ Other ∧ ¬ Same :=
  ⟨(fun h => noGround (otherNeeds h)), fun h => noGround (sameNeeds h)⟩

-- Without a bridge, ordinary inequality coexists with absent ground.
theorem ordinary_distinction_without_ground :
    ¬ False ∧ false ≠ true :=
  ⟨(fun h => h), fun h => nomatch h⟩

#print axioms no_initial_ground
#print axioms neither_when_both_need_ground
#print axioms ordinary_distinction_without_ground
end Ch14V7Dichotomy
