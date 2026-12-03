import KUOS.Architecture.QiC60SharedEdgeTypedHigherPastingV6_13

/-!
Qi v6.14 R2: composition descends through genuine witness setoids.
The old common syntax has a shape obstruction to unit and associativity.
The joint quotient records exactly the two existing local witnesses, not
an arbitrary numerical equality or an assertion of higher descent.
No category law is assumed, and no existing witness grammar is changed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV614
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

universe u v w

def selectedV614LiftComposition {A : Type u} {B : Type v} {C : Type w}
    (sa : Setoid A) (sb : Setoid B) (sc : Setoid C) (m : A → B → C)
    (hc : ∀ {a a' b b'}, sa.r a a' → sb.r b b' →
      sc.r (m a b) (m a' b')) :
    Quotient sa → Quotient sb → Quotient sc :=
  Quotient.lift
    (fun a => Quotient.lift (fun b => Quotient.mk sc (m a b))
      (fun b b' hb => Quotient.sound (hc (sa.iseqv.refl a) hb)))
    (by
      intro a a' ha
      funext q
      refine Quotient.inductionOn q ?_
      intro b
      exact Quotient.sound (hc ha (sb.iseqv.refl b)))

abbrev selectedV614Common (a b : Fin 9) :=
  Quotient (selectedV613Setoid a b)

abbrev selectedV614Local (e : Edge) (i j : Bool) (a b : Fin 9) :=
  Quotient (selectedV613LocalSetoid e i j a b)

def selectedV614CommonCompose {a b c : Fin 9} :
    selectedV614Common a b → selectedV614Common b c →
      selectedV614Common a c :=
  selectedV614LiftComposition (selectedV613Setoid a b)
    (selectedV613Setoid b c) (selectedV613Setoid a c)
    (fun f g => .trans f g)
    (by
      intro f f' g g' hf hg
      rcases hf with ⟨alpha⟩
      rcases hg with ⟨beta⟩
      exact ⟨selectedV613HorizontalTarget alpha beta⟩)

def selectedV614LocalCompose (e : Edge) (i j : Bool) {a b c : Fin 9} :
    selectedV614Local e i j a b → selectedV614Local e i j b c →
      selectedV614Local e i j a c :=
  selectedV614LiftComposition (selectedV613LocalSetoid e i j a b)
    (selectedV613LocalSetoid e i j b c) (selectedV613LocalSetoid e i j a c)
    (fun f g => .trans f g)
    (by
      intro f f' g g' hf hg
      rcases hf with ⟨alpha⟩
      rcases hg with ⟨beta⟩
      exact ⟨alpha.horizontalViaTarget beta⟩)

theorem selectedV614CommonCompose_mk {a b c : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c) :
    selectedV614CommonCompose
      (Quotient.mk (selectedV613Setoid a b) f)
      (Quotient.mk (selectedV613Setoid b c) g) =
      Quotient.mk (selectedV613Setoid a c) (.trans f g) := rfl

theorem selectedV614ClassMap_comp (e : Edge) (i j : Bool) {a b c : Fin 9}
    (x : selectedV614Common a b) (y : selectedV614Common b c) :
    selectedV613ClassMap e i j a c (selectedV614CommonCompose x y) =
      selectedV614LocalCompose e i j
        (selectedV613ClassMap e i j a b x)
        (selectedV613ClassMap e i j b c y) := by
  refine Quotient.inductionOn x ?_
  intro f
  refine Quotient.inductionOn y ?_
  intro g
  rfl

/-- Shape observation: left-spine parity, not equality of full trees. -/
def selectedV614Parity {a b : Fin 9} (f : SelectedV613Three a b) : Bool := by
  induction f with
  | ident _ => exact false
  | face _ => exact false
  | reverse _ ih => exact ih
  | trans _ _ ih _ => exact !ih

theorem selectedV614Parity_sound {a b : Fin 9}
    {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    selectedV614Parity f = selectedV614Parity g := by
  induction w with
  | pentagonator => rfl
  | ident _ => rfl
  | reverse _ ih => exact ih.symm
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂
  | precompose _ _ _ => rfl
  | postcompose _ _ ih => exact congrArg Bool.not ih

def selectedV614ParityClass (a b : Fin 9) : selectedV614Common a b → Bool :=
  Quotient.lift selectedV614Parity
    (by
      intro f g h
      rcases h with ⟨w⟩
      exact selectedV614Parity_sound w)

theorem selectedV614NoRightUnit {a b : Fin 9} (f : SelectedV613Three a b) :
    ¬ Nonempty (SelectedV613Four (.trans f (.ident b)) f) := by
  rintro ⟨w⟩
  have h := selectedV614Parity_sound w
  change (!selectedV614Parity f) = selectedV614Parity f at h
  have impossible (z : Bool) : (!z) ≠ z := by
    cases z <;> decide
  exact impossible _ h

theorem selectedV614NoAssociator {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    ¬ Nonempty (SelectedV613Four (.trans (.trans f g) h)
      (.trans f (.trans g h))) := by
  rintro ⟨w⟩
  have hh := selectedV614Parity_sound w
  change (!(!selectedV614Parity f)) = (!selectedV614Parity f) at hh
  have impossible (z : Bool) : (!z) ≠ z := by
    cases z <;> decide
  exact impossible _ hh

theorem selectedV614NoLeftUnitAtIdentity (a : Fin 9) :
    ¬ Nonempty (SelectedV613Four
      (.trans (.ident a) (.ident a)) (.ident a)) :=
  selectedV614NoRightUnit (.ident a)

theorem selectedV614RightUnitClass_ne {a b : Fin 9}
    (f : SelectedV613Three a b) :
    selectedV614CommonCompose
      (Quotient.mk (selectedV613Setoid a b) f)
      (Quotient.mk (selectedV613Setoid b b) (.ident b)) ≠
      Quotient.mk (selectedV613Setoid a b) f := by
  intro h
  exact selectedV614NoRightUnit f (Quotient.exact h)

theorem selectedV614AssocClass_ne {a b c d : Fin 9}
    (f : SelectedV613Three a b) (g : SelectedV613Three b c)
    (h : SelectedV613Three c d) :
    selectedV614CommonCompose
      (selectedV614CommonCompose
        (Quotient.mk (selectedV613Setoid a b) f)
        (Quotient.mk (selectedV613Setoid b c) g))
      (Quotient.mk (selectedV613Setoid c d) h) ≠
    selectedV614CommonCompose
      (Quotient.mk (selectedV613Setoid a b) f)
      (selectedV614CommonCompose
        (Quotient.mk (selectedV613Setoid b c) g)
        (Quotient.mk (selectedV613Setoid c d) h)) := by
  intro he
  exact selectedV614NoAssociator f g h (Quotient.exact he)

/-- Both actual local witness types, not equality of Peiffer images. -/
def selectedV614JointSetoid (e : Edge) (i : Bool) (a b : Fin 9) :
    Setoid (SelectedV613Three a b) where
  r := fun f g => ∀ j : Bool,
    Nonempty (NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j f) (selectedV613Realize e i j g))
  iseqv := ⟨
    (fun f j => ⟨.refl (selectedV613Realize e i j f)⟩),
    (fun h j => (h j).elim (fun w => ⟨.symm w⟩)),
    (fun h k j => (h j).elim (fun w => (k j).elim
      (fun v => ⟨.trans w v⟩)))⟩

abbrev selectedV614Joint (e : Edge) (i : Bool) (a b : Fin 9) :=
  Quotient (selectedV614JointSetoid e i a b)

def selectedV614JointCompose (e : Edge) (i : Bool) {a b c : Fin 9} :
    selectedV614Joint e i a b → selectedV614Joint e i b c →
      selectedV614Joint e i a c :=
  selectedV614LiftComposition (selectedV614JointSetoid e i a b)
    (selectedV614JointSetoid e i b c) (selectedV614JointSetoid e i a c)
    (fun f g => .trans f g)
    (by
      intro f f' g g' hf hg j
      rcases hf j with ⟨alpha⟩
      rcases hg j with ⟨beta⟩
      exact ⟨alpha.horizontalViaTarget beta⟩)

def selectedV614ToJoint (e : Edge) (i : Bool) (a b : Fin 9) :
    selectedV614Common a b → selectedV614Joint e i a b :=
  Quotient.lift (fun f => Quotient.mk (selectedV614JointSetoid e i a b) f)
    (by
      intro f g h
      rcases h with ⟨w⟩
      exact Quotient.sound (fun j => ⟨selectedV613RealizeFour e i j w⟩))

def selectedV614JointToBoth (e : Edge) (i : Bool) (a b : Fin 9) :
    selectedV614Joint e i a b → ((j : Bool) → selectedV614Local e i j a b) :=
  Quotient.lift
    (fun f j => Quotient.mk (selectedV613LocalSetoid e i j a b)
      (selectedV613Realize e i j f))
    (by
      intro f g h
      funext j
      exact Quotient.sound (h j))

theorem selectedV614JointToBoth_injective (e : Edge) (i : Bool) (a b : Fin 9) :
    Function.Injective (selectedV614JointToBoth e i a b) := by
  intro x y
  refine Quotient.inductionOn x ?_
  intro f
  refine Quotient.inductionOn y ?_
  intro g h
  apply Quotient.sound
  intro j
  exact Quotient.exact (congrFun h j)

theorem selectedV614ToJoint_surjective (e : Edge) (i : Bool) (a b : Fin 9) :
    Function.Surjective (selectedV614ToJoint e i a b) := by
  intro x
  refine Quotient.inductionOn x ?_
  intro f
  exact ⟨Quotient.mk (selectedV613Setoid a b) f, rfl⟩

theorem selectedV614Factor (e : Edge) (i : Bool) (a b : Fin 9)
    (x : selectedV614Common a b) :
    selectedV614JointToBoth e i a b (selectedV614ToJoint e i a b x) =
      selectedV613BothClasses e i a b x := by
  refine Quotient.inductionOn x ?_
  intro f
  rfl

theorem selectedV614ToJoint_comp (e : Edge) (i : Bool) {a b c : Fin 9}
    (x : selectedV614Common a b) (y : selectedV614Common b c) :
    selectedV614ToJoint e i a c (selectedV614CommonCompose x y) =
      selectedV614JointCompose e i
        (selectedV614ToJoint e i a b x) (selectedV614ToJoint e i b c y) := by
  refine Quotient.inductionOn x ?_
  intro f
  refine Quotient.inductionOn y ?_
  intro g
  rfl

theorem selectedV614JointToBoth_comp (e : Edge) (i j : Bool) {a b c : Fin 9}
    (x : selectedV614Joint e i a b) (y : selectedV614Joint e i b c) :
    selectedV614JointToBoth e i a c (selectedV614JointCompose e i x y) j =
      selectedV614LocalCompose e i j
        (selectedV614JointToBoth e i a b x j)
        (selectedV614JointToBoth e i b c y j) := by
  refine Quotient.inductionOn x ?_
  intro f
  refine Quotient.inductionOn y ?_
  intro g
  rfl

theorem selectedV614JointModThree (e : Edge) (i : Bool) {a b : Fin 9}
    {f g : SelectedV613Three a b} (h : (selectedV614JointSetoid e i a b).r f g) :
    nativeK5NaturalityCountModThree (selectedV613Word f) =
      nativeK5NaturalityCountModThree (selectedV613Word g) := by
  rcases h false with ⟨w⟩
  simpa only [selectedV613Realize_word] using w.modThree_sound

/-- Exact reflection criterion; no unproved joint faithfulness asserted. -/
theorem selectedV614Faithfulness_iff (e : Edge) (i : Bool) (a b : Fin 9) :
    Function.Injective (selectedV613BothClasses e i a b) ↔
      ∀ f g : SelectedV613Three a b,
        (selectedV614JointSetoid e i a b).r f g →
          (selectedV613Setoid a b).r f g := by
  constructor
  · intro hi f g h
    have he : selectedV613BothClasses e i a b
        (Quotient.mk (selectedV613Setoid a b) f) =
      selectedV613BothClasses e i a b
        (Quotient.mk (selectedV613Setoid a b) g) := by
      funext j
      exact Quotient.sound (h j)
    exact Quotient.exact (hi he)
  · intro hr x y
    refine Quotient.inductionOn x ?_
    intro f
    refine Quotient.inductionOn y ?_
    intro g he
    apply Quotient.sound
    apply hr f g
    intro j
    exact Quotient.exact (congrFun he j)

#print axioms selectedV614LiftComposition
#print axioms selectedV614Common
#print axioms selectedV614Local
#print axioms selectedV614CommonCompose
#print axioms selectedV614LocalCompose
#print axioms selectedV614CommonCompose_mk
#print axioms selectedV614ClassMap_comp
#print axioms selectedV614Parity
#print axioms selectedV614Parity_sound
#print axioms selectedV614ParityClass
#print axioms selectedV614NoRightUnit
#print axioms selectedV614NoAssociator
#print axioms selectedV614NoLeftUnitAtIdentity
#print axioms selectedV614RightUnitClass_ne
#print axioms selectedV614AssocClass_ne
#print axioms selectedV614JointSetoid
#print axioms selectedV614Joint
#print axioms selectedV614JointCompose
#print axioms selectedV614ToJoint
#print axioms selectedV614JointToBoth
#print axioms selectedV614JointToBoth_injective
#print axioms selectedV614ToJoint_surjective
#print axioms selectedV614Factor
#print axioms selectedV614ToJoint_comp
#print axioms selectedV614JointToBoth_comp
#print axioms selectedV614JointModThree
#print axioms selectedV614Faithfulness_iff

end
end KUOS.Architecture.QiC60SharedEdgeV614
