namespace MMK0812

/-- Synthetic transfer of a refutation; neither relation is an ontology. -/
theorem reflectThenRefute {A B X Y : Type}
    {R : A → B → Prop} {S : X → Y → Prop}
    (f : X → A) (g : Y → B) {x : X} {y : Y}
    (reflects : S x y → R (f x) (g y)) (h : ¬ R (f x) (g y)) : ¬ S x y :=
  fun hs => h (reflects hs)

theorem impossibleCommonCondition {S Need : Prop}
    (needs : S → Need) (h : ¬ Need) : ¬ S :=
  fun hs => h (needs hs)

theorem forwardPreservationNotEnough :
    ∃ R S : Unit → Unit → Prop,
      (∀ x y, R x y → S x y) ∧ ¬ R () () ∧ S () () :=
  ⟨fun _ _ => False, fun _ _ => True,
    fun _ _ _ => True.intro, fun h => h, True.intro⟩

theorem scopedRefutationDoesNotPropagate :
    ∃ R : Bool → Unit → Prop, ¬ R false () ∧ R true () :=
  ⟨fun x _ => x = true, fun h => Bool.noConfusion h, rfl⟩

theorem namedEndpointsNeedNotBeLinked :
    ∃ (Named : Unit → Prop) (Linked : Unit → Unit → Prop),
      Named () ∧ Named () ∧ ¬ Linked () () :=
  ⟨fun _ => True, fun _ _ => False, True.intro, True.intro, fun h => h⟩

#print axioms reflectThenRefute
#print axioms impossibleCommonCondition
#print axioms forwardPreservationNotEnough
#print axioms scopedRefutationDoesNotPropagate
#print axioms namedEndpointsNeedNotBeLinked

end MMK0812
