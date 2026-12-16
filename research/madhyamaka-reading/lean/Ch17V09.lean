namespace Ch17V09
def joins {A B C : Type} (R : A → B → Prop) (T : B → C → Prop)
    (x : A) (z : C) : Prop := ∃ y, R x y ∧ T y z

theorem transportPath {A B C X Y Z : Type}
    {R : A → B → Prop} {T : B → C → Prop}
    {U : X → Y → Prop} {V : Y → Z → Prop}
    (a : A → X) (b : B → Y) (c : C → Z)
    (left : ∀ x y, R x y → U (a x) (b y))
    (right : ∀ y z, T y z → V (b y) (c z))
    {x : A} {z : C} (p : joins R T x z) : joins U V (a x) (c z) := by
  obtain ⟨y, h, k⟩ := p
  exact ⟨b y, left x y h, right y z k⟩

theorem isolatedShapeNotEnough :
    ∃ R T U V : Unit → Unit → Prop,
      joins R T () () ∧ (∀ x y, R x y → U x y) ∧ ¬ joins U V () () := by
  refine ⟨fun _ _ => True, fun _ _ => True, fun _ _ => True, fun _ _ => False,
    ⟨(), trivial, trivial⟩, fun _ _ _ => trivial, ?_⟩
  rintro ⟨_, _, h⟩
  exact h

theorem forwardDoesNotReflect :
    ∃ R T U V : Unit → Unit → Prop,
      (∀ x y, R x y → U x y) ∧ (∀ y z, T y z → V y z) ∧
      joins U V () () ∧ ¬ joins R T () () := by
  refine ⟨fun _ _ => False, fun _ _ => True, fun _ _ => True, fun _ _ => True,
    fun _ _ _ => trivial, fun _ _ _ => trivial, ⟨(), trivial, trivial⟩, ?_⟩
  rintro ⟨_, h, _⟩
  exact h

theorem inImageReflectionNotEnough :
    ∃ (b : Unit → Bool) (R T : Unit → Unit → Prop)
      (U : Unit → Bool → Prop) (V : Bool → Unit → Prop),
      (∀ y, R () y ↔ U () (b y)) ∧ (∀ y, T y () ↔ V (b y) ()) ∧
      joins U V () () ∧ ¬ joins R T () () := by
  refine ⟨fun _ => false, fun _ _ => False, fun _ _ => False,
    fun _ y => y = true, fun y _ => y = true, ?_, ?_, ⟨true, rfl, rfl⟩, ?_⟩
  · intro y
    exact ⟨False.elim, Bool.noConfusion⟩
  · intro y
    exact ⟨False.elim, Bool.noConfusion⟩
  · rintro ⟨_, h, _⟩
    exact h

theorem reflectWithMappedWitness {A B C X Y Z : Type}
    {R : A → B → Prop} {T : B → C → Prop}
    {U : X → Y → Prop} {V : Y → Z → Prop}
    (a : A → X) (b : B → Y) (c : C → Z) (x : A) (z : C)
    (left : ∀ y, U (a x) (b y) → R x y)
    (right : ∀ y, V (b y) (c z) → T y z)
    (covers : ∀ y, U (a x) y → V y (c z) → ∃ w, b w = y)
    (p : joins U V (a x) (c z)) : joins R T x z := by
  obtain ⟨y, h, k⟩ := p
  obtain ⟨w, rfl⟩ := covers y h k
  exact ⟨w, left w h, right w k⟩
end Ch17V09

#print axioms Ch17V09.transportPath
#print axioms Ch17V09.isolatedShapeNotEnough
#print axioms Ch17V09.forwardDoesNotReflect
#print axioms Ch17V09.inImageReflectionNotEnough
#print axioms Ch17V09.reflectWithMappedWitness
