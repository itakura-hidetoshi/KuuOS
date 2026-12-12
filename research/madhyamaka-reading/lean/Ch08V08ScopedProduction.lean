namespace MMK0808

/-- Synthetic role/input gate, not a statement about sat or asat. -/
theorem missingActor {Role Linked Occurs : Prop}
    (needs : Occurs → Role ∧ Linked) (noRole : ¬ Role) : ¬ Occurs :=
  fun h => noRole (needs h).1

theorem missingWorkLink {Role Linked Occurs : Prop}
    (needs : Occurs → Role ∧ Linked) (noLink : ¬ Linked) : ¬ Occurs :=
  fun h => noLink (needs h).2

theorem noNewSameCompletion {K : Type} {DoneBefore NewCompletion : K → Prop}
    (fresh : ∀ k, NewCompletion k → ¬ DoneBefore k)
    {old current : K} (same : old = current) (past : DoneBefore old) :
    ¬ NewCompletion current := by
  cases same
  exact fun h => fresh old h past

theorem anotherVersionCanBeCompleted :
    ∃ (DoneBefore NewCompletion : Nat → Prop),
      (∀ k, NewCompletion k → ¬ DoneBefore k) ∧
      DoneBefore 0 ∧ NewCompletion 1 := by
  refine ⟨fun k => k = 0, fun k => k = 1, ?_, rfl, rfl⟩
  intro k hn hp
  exact Nat.noConfusion (hn.symm.trans hp)

theorem missingRecordNeedNotBeMissingCause :
    ∃ (Recorded Cause Occurs : Prop),
      (Occurs → Cause) ∧ ¬ Recorded ∧ Cause ∧ Occurs :=
  ⟨False, True, True, fun h => h, fun h => h, True.intro, True.intro⟩

theorem newUnderConditions :
    ∃ (Prior Ready NewCompletion : Prop),
      ¬ Prior ∧ Ready ∧ NewCompletion ∧ (NewCompletion → Ready) :=
  ⟨False, True, True, fun h => h, True.intro, True.intro, fun h => h⟩

/-- Work identity includes the requested criterion and execution scope. -/
structure Key where
  work : Nat
  version : Nat
  run : Nat
  criterion : Nat

theorem mixedGateAtKey {Actor Work Act : Key → Prop}
    (requiresActor : ∀ k, Act k → Actor k)
    (requiresWork : ∀ k, Act k → Work k) (k : Key) :
    (¬ Actor k → ¬ Act k) ∧ (¬ Work k → ¬ Act k) :=
  ⟨fun ha h => ha (requiresActor k h), fun hw h => hw (requiresWork k h)⟩

theorem maintenanceIsNotNewCompletion :
    ∃ (DoneBefore NewCompletion Maintains : Key → Prop) (k : Key),
      (∀ q, NewCompletion q → ¬ DoneBefore q) ∧
      DoneBefore k ∧ Maintains k ∧ ¬ NewCompletion k :=
  ⟨fun _ => True, fun _ => False, fun _ => True, ⟨0, 0, 0, 0⟩,
    fun _ h => h.elim, True.intro, True.intro, fun h => h⟩

#print axioms mixedGateAtKey
#print axioms maintenanceIsNotNewCompletion
#print axioms missingActor
#print axioms missingWorkLink
#print axioms noNewSameCompletion
#print axioms anotherVersionCanBeCompleted
#print axioms missingRecordNeedNotBeMissingCause
#print axioms newUnderConditions

end MMK0808
