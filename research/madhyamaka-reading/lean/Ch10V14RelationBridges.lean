namespace MMK.Ch10V14

structure Claims where
  identity : Prop
  separate : Prop
  possession : Prop
  fuelInFire : Prop
  fireInFuel : Prop

structure Bridges (c : Claims) : Prop where
  has : c.possession → c.identity ∨ c.separate
  insideFire : c.fuelInFire → c.separate
  insideFuel : c.fireInFuel → c.separate

theorem downstream_needs_bridges (c : Claims) (b : Bridges c)
    (ni : ¬ c.identity) (ns : ¬ c.separate) :
    (¬ c.possession) ∧ (¬ c.fuelInFire) ∧ (¬ c.fireInFuel) := by
  refine ⟨?_, fun x => ns (b.insideFire x), fun x => ns (b.insideFuel x)⟩
  intro p
  cases b.has p with
  | inl i => exact ni i
  | inr s => exact ns s

def asymmetric : Claims := ⟨False, False, True, True, False⟩

theorem a_direction_does_not_give_the_reverse :
    asymmetric.fuelInFire ∧ ¬ asymmetric.fireInFuel :=
  ⟨True.intro, id⟩

theorem possession_without_bridge_is_not_excluded :
    (¬ asymmetric.identity) ∧ (¬ asymmetric.separate) ∧
      asymmetric.possession :=
  ⟨id, id, True.intro⟩

theorem the_two_premises_do_not_construct_the_bridge :
    ¬ Bridges asymmetric := by
  intro b
  exact b.insideFire True.intro

theorem a_local_relation_is_not_an_authority :
    ∃ rel auth : Prop, rel ∧ ¬ auth :=
  ⟨True, False, True.intro, id⟩

#print axioms downstream_needs_bridges
#print axioms a_direction_does_not_give_the_reverse
#print axioms possession_without_bridge_is_not_excluded
#print axioms the_two_premises_do_not_construct_the_bridge
#print axioms a_local_relation_is_not_an_authority

end MMK.Ch10V14
