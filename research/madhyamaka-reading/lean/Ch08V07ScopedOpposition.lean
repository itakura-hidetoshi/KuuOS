namespace MMK0807

/-- Synthetic evidence indices; these do not define sat or asat. -/
structure Key where
  subject : Nat
  action : Nat
  time : Nat
  criterion : Nat

theorem opposedCertificates {H Pos Neg : Key → Prop}
    (positiveSound : ∀ k, Pos k → H k)
    (negativeSound : ∀ k, Neg k → ¬ H k)
    {a b : Key} (same : a = b) (hp : Pos a) (hn : Neg b) : False := by
  cases same
  exact negativeSound a hn (positiveSound a hp)

theorem reportsCanDisagree :
    ∃ (H PosReport NegReport : Key → Prop) (k : Key),
      PosReport k ∧ NegReport k ∧ H k :=
  ⟨fun _ => True, fun _ => True, fun _ => True, ⟨0, 0, 0, 0⟩,
    True.intro, True.intro, True.intro⟩

theorem absentReportsUnderdetermine :
    ∃ (P N H₁ H₂ : Key → Prop) (k : Key),
      (¬ P k) ∧ (¬ N k) ∧ H₁ k ∧ ¬ H₂ k :=
  ⟨fun _ => False, fun _ => False, fun _ => True, fun _ => False,
    ⟨0, 0, 0, 0⟩, fun h => h, fun h => h, True.intro, fun h => h⟩

theorem differentTimesCanDiffer :
    ∃ (H : Key → Prop) (a b : Key),
      a.subject = b.subject ∧ a.action = b.action ∧
      a.criterion = b.criterion ∧ H a ∧ ¬ H b := by
  refine ⟨fun k => k.time = 1, ⟨0, 0, 1, 0⟩, ⟨0, 0, 2, 0⟩,
    rfl, rfl, rfl, rfl, ?_⟩
  intro h
  change 2 = 1 at h
  cases h

theorem differentCriteriaCanDiffer :
    ∃ (H : Key → Prop) (a b : Key),
      a.subject = b.subject ∧ a.action = b.action ∧
      a.time = b.time ∧ H a ∧ ¬ H b := by
  refine ⟨fun k => k.criterion = 1, ⟨0, 0, 0, 1⟩, ⟨0, 0, 0, 2⟩,
    rfl, rfl, rfl, rfl, ?_⟩
  intro h
  change 2 = 1 at h
  cases h

/-- Independent predicates; incompatibility comes from a separate rule. -/
theorem opposedByRule {Aff Den Pos Neg : Key → Prop}
    (exclusive : ∀ k, Aff k → Den k → False)
    (positiveSound : ∀ k, Pos k → Aff k)
    (negativeSound : ∀ k, Neg k → Den k)
    {a b : Key} (same : a = b) (hp : Pos a) (hn : Neg b) : False := by
  cases same
  exact exclusive a (positiveSound a hp) (negativeSound a hn)

theorem independentPredicatesCanCoexist :
    ∃ (Aff Den : Key → Prop) (k : Key), Aff k ∧ Den k :=
  ⟨fun _ => True, fun _ => True, ⟨0, 0, 0, 0⟩, True.intro, True.intro⟩

theorem exclusiveNeedNotBeExhaustive :
    ∃ (Aff Den : Key → Prop) (k : Key),
      (∀ q, Aff q → Den q → False) ∧ ¬ Aff k ∧ ¬ Den k :=
  ⟨fun _ => False, fun _ => False, ⟨0, 0, 0, 0⟩,
    fun _ h _ => h, fun h => h, fun h => h⟩

#print axioms opposedByRule
#print axioms independentPredicatesCanCoexist
#print axioms exclusiveNeedNotBeExhaustive
#print axioms opposedCertificates
#print axioms reportsCanDisagree
#print axioms absentReportsUnderdetermine
#print axioms differentTimesCanDiffer
#print axioms differentCriteriaCanDiffer

end MMK0807
