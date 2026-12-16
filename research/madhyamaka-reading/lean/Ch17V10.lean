namespace Ch17V10

structure Route where
  originActs : Prop
  sourcePersists : Prop
  ceased : Prop
  routeFruit : Prop
  observedFruit : Prop
  prior : Prop
  attributed : Prop

theorem noRoleNoRouteFruit (r : Route)
    (bridge : r.routeFruit → r.originActs) (h : ¬r.originActs) :
    ¬r.routeFruit := fun f => h (bridge f)

theorem noRoleDoesNotExcludeObservedFruit :
    ∃ r : Route, (r.routeFruit → r.originActs) ∧
      ¬r.originActs ∧ ¬r.routeFruit ∧ r.observedFruit := by
  exact ⟨⟨False, False, True, False, True, True, False⟩,
    fun f => f, fun f => f, fun f => f, True.intro⟩

theorem cessationAfterRoleCompatibleWithFruit :
    ∃ r : Route, (r.routeFruit → r.originActs) ∧
      r.originActs ∧ ¬r.sourcePersists ∧ r.ceased ∧ r.routeFruit := by
  exact ⟨⟨True, False, True, True, True, True, True⟩,
    fun _ => True.intro, True.intro, fun f => f, True.intro, True.intro⟩

theorem roleAloneDoesNotForceFruit :
    ∃ r : Route, (r.routeFruit → r.originActs) ∧
      r.originActs ∧ ¬r.sourcePersists ∧ ¬r.routeFruit := by
  exact ⟨⟨True, False, False, False, False, True, False⟩,
    fun _ => True.intro, True.intro, fun f => f, fun f => f⟩

theorem matchingRouteAndOrderDoNotDetermineAttribution :
    ∃ a b : Route,
      a.originActs = b.originActs ∧ a.sourcePersists = b.sourcePersists ∧
      a.routeFruit = b.routeFruit ∧ a.observedFruit = b.observedFruit ∧
      a.prior = b.prior ∧ a.prior ∧ a.attributed ∧ ¬b.attributed := by
  exact ⟨⟨True, False, True, True, True, True, True⟩,
    ⟨True, False, True, True, True, True, False⟩,
    rfl, rfl, rfl, rfl, rfl, True.intro, True.intro, fun f => f⟩

theorem notPersistentDoesNotForceCessation :
    ∃ r : Route, ¬r.sourcePersists ∧ ¬r.ceased := by
  exact ⟨⟨True, False, False, True, True, True, True⟩, fun f => f, fun f => f⟩

end Ch17V10

#print axioms Ch17V10.noRoleNoRouteFruit
#print axioms Ch17V10.noRoleDoesNotExcludeObservedFruit
#print axioms Ch17V10.cessationAfterRoleCompatibleWithFruit
#print axioms Ch17V10.roleAloneDoesNotForceFruit
#print axioms Ch17V10.matchingRouteAndOrderDoNotDetermineAttribution
#print axioms Ch17V10.notPersistentDoesNotForceCessation
