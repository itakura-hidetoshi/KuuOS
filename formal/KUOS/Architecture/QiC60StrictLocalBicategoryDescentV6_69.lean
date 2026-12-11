import KUOS.Architecture.QiC60StrictReceiverBicategoryDescentV6_68
import Mathlib.CategoryTheory.Bicategory.Functor.Pseudofunctor

/-! Qi v6.69 R1 bounded authored proposal, not certified.
Use actual compatible comparison composition and preserve native
coherence via faithful descent. No equality of raw witness terms,
strictification, global hyperdescent or proof-relevant strict 3-category. -/
namespace KUOS.Architecture.QiC60SharedEdgeV669
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV668
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
variable {a b c d : Fin 9}

structure SelectedV669Object where
  index : Fin 9

/-- The inverse of descent retains compatible local data. -/
def selectedV669ReadIso {F G : SelectedV665Receiver a b} (i : F ≅ G) :
    (⟨F⟩ : SelectedV668LocalReceiver a b) ≅ ⟨G⟩ where
  hom := selectedV665Read i.hom
  inv := selectedV665Read i.inv
  hom_inv_id := by
    change selectedV665Comp (selectedV665Read i.hom) (selectedV665Read i.inv) =
      selectedV665Id F
    apply (selectedV665ComparisonEquiv F F).symm.injective
    change selectedV665Lift (selectedV665Comp (selectedV665Read i.hom) (selectedV665Read i.inv)) =
      selectedV665Lift (selectedV665Id F)
    simpa only [selectedV665Lift_comp, selectedV665Lift_read, selectedV665Lift_id]
      using i.hom_inv_id
  inv_hom_id := by
    change selectedV665Comp (selectedV665Read i.inv) (selectedV665Read i.hom) =
      selectedV665Id G
    apply (selectedV665ComparisonEquiv G G).symm.injective
    change selectedV665Lift (selectedV665Comp (selectedV665Read i.inv) (selectedV665Read i.hom)) =
      selectedV665Lift (selectedV665Id G)
    simpa only [selectedV665Lift_comp, selectedV665Lift_read, selectedV665Lift_id]
      using i.inv_hom_id

def selectedV669Assoc (F : SelectedV668LocalReceiver a b)
    (G : SelectedV668LocalReceiver b c) (H : SelectedV668LocalReceiver c d) :
    (⟨selectedV666Receiver (selectedV666Receiver F.receiver G.receiver) H.receiver⟩ :
      SelectedV668LocalReceiver a d) ≅
      ⟨selectedV666Receiver F.receiver (selectedV666Receiver G.receiver H.receiver)⟩ :=
  selectedV669ReadIso (selectedV667Assoc F.receiver G.receiver H.receiver)

def selectedV669Left (F : SelectedV668LocalReceiver a b) :
    (⟨selectedV666Receiver (selectedV667Unit a) F.receiver⟩ :
      SelectedV668LocalReceiver a b) ≅ F :=
  selectedV669ReadIso (selectedV667Left F.receiver)

def selectedV669Right (F : SelectedV668LocalReceiver a b) :
    (⟨selectedV666Receiver F.receiver (selectedV667Unit b)⟩ :
      SelectedV668LocalReceiver a b) ≅ F :=
  selectedV669ReadIso (selectedV667Right F.receiver)

/-- Reflect local equality using the exact, already constructed lift/read bijection. -/
theorem selectedV669Reflect {F G : SelectedV665Receiver a b}
    (x y : SelectedV665Compatible F G)
    (h : selectedV665Lift x = selectedV665Lift y) : x = y :=
  (selectedV665ComparisonEquiv F G).symm.injective h

/-- The twelve local bicategory laws are reflected from the certified
global laws using preservation of each actual local operation. -/
instance selectedV669Bicategory : Bicategory SelectedV669Object where
  Hom a b := SelectedV668LocalReceiver a.index b.index
  id a := ⟨selectedV667Unit a.index⟩
  comp F G := ⟨selectedV666Receiver F.receiver G.receiver⟩
  homCategory a b := selectedV668LocalCategory a.index b.index
  whiskerLeft {_ _ _} f {_ _} η :=
    selectedV666LocalHorizontal (selectedV665Id f.receiver) η
  whiskerRight {_ _ _} {_ _} η h :=
    selectedV666LocalHorizontal η (selectedV665Id h.receiver)
  associator f g h := selectedV669Assoc f g h
  leftUnitor f := selectedV669Left f
  rightUnitor f := selectedV669Right f
  whiskerLeft_id := by
    intro a b c f g
    change (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV665Id g.receiver)) =
      (selectedV665Id (selectedV666Receiver f.receiver g.receiver))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.whiskerLeft_id SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object)
      f.receiver g.receiver
  whiskerLeft_comp := by
    intro a b c f g h i η θ
    change (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV665Comp η θ)) =
      (selectedV665Comp (selectedV666LocalHorizontal (selectedV665Id f.receiver) η) (selectedV666LocalHorizontal (selectedV665Id f.receiver) θ))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.whiskerLeft_comp SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object)
      f.receiver g.receiver h.receiver i.receiver (selectedV665Lift η) (selectedV665Lift θ)
  id_whiskerLeft := by
    intro a b f g η
    change (selectedV666LocalHorizontal (selectedV665Id (selectedV667Unit a.index)) η) =
      (selectedV665Comp (selectedV665Read (selectedV667Left f.receiver).hom) (selectedV665Comp η (selectedV665Read (selectedV667Left g.receiver).inv)))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.id_whiskerLeft SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object)
      f.receiver g.receiver (selectedV665Lift η)
  comp_whiskerLeft := by
    intro a b c d f g h h' η
    change (selectedV666LocalHorizontal (selectedV665Id (selectedV666Receiver f.receiver g.receiver)) η) =
      (selectedV665Comp (selectedV665Read (selectedV667Assoc f.receiver g.receiver h.receiver).hom) (selectedV665Comp (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV666LocalHorizontal (selectedV665Id g.receiver) η)) (selectedV665Read (selectedV667Assoc f.receiver g.receiver h'.receiver).inv)))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.comp_whiskerLeft SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object) (⟨d.index⟩ : SelectedV668Object)
      f.receiver g.receiver h.receiver h'.receiver (selectedV665Lift η)
  id_whiskerRight := by
    intro a b c f g
    change (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV665Id g.receiver)) =
      (selectedV665Id (selectedV666Receiver f.receiver g.receiver))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.id_whiskerRight SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object)
      f.receiver g.receiver
  comp_whiskerRight := by
    intro a b c f g h η θ i
    change (selectedV666LocalHorizontal (selectedV665Comp η θ) (selectedV665Id i.receiver)) =
      (selectedV665Comp (selectedV666LocalHorizontal η (selectedV665Id i.receiver)) (selectedV666LocalHorizontal θ (selectedV665Id i.receiver)))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.comp_whiskerRight SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object)
      f.receiver g.receiver h.receiver (selectedV665Lift η) (selectedV665Lift θ) i.receiver
  whiskerRight_id := by
    intro a b f g η
    change (selectedV666LocalHorizontal η (selectedV665Id (selectedV667Unit b.index))) =
      (selectedV665Comp (selectedV665Read (selectedV667Right f.receiver).hom) (selectedV665Comp η (selectedV665Read (selectedV667Right g.receiver).inv)))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.whiskerRight_id SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object)
      f.receiver g.receiver (selectedV665Lift η)
  whiskerRight_comp := by
    intro a b c d f f' η g h
    change (selectedV666LocalHorizontal η (selectedV665Id (selectedV666Receiver g.receiver h.receiver))) =
      (selectedV665Comp (selectedV665Read (selectedV667Assoc f.receiver g.receiver h.receiver).inv) (selectedV665Comp (selectedV666LocalHorizontal (selectedV666LocalHorizontal η (selectedV665Id g.receiver)) (selectedV665Id h.receiver)) (selectedV665Read (selectedV667Assoc f'.receiver g.receiver h.receiver).hom)))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.whiskerRight_comp SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object) (⟨d.index⟩ : SelectedV668Object)
      f.receiver f'.receiver (selectedV665Lift η) g.receiver h.receiver
  whisker_assoc := by
    intro a b c d f g g' η h
    change (selectedV666LocalHorizontal (selectedV666LocalHorizontal (selectedV665Id f.receiver) η) (selectedV665Id h.receiver)) =
      (selectedV665Comp (selectedV665Read (selectedV667Assoc f.receiver g.receiver h.receiver).hom) (selectedV665Comp (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV666LocalHorizontal η (selectedV665Id h.receiver))) (selectedV665Read (selectedV667Assoc f.receiver g'.receiver h.receiver).inv)))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.whisker_assoc SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object) (⟨d.index⟩ : SelectedV668Object)
      f.receiver g.receiver g'.receiver (selectedV665Lift η) h.receiver
  whisker_exchange := by
    intro a b c f g h i η θ
    change (selectedV665Comp (selectedV666LocalHorizontal (selectedV665Id f.receiver) θ) (selectedV666LocalHorizontal η (selectedV665Id i.receiver))) =
      (selectedV665Comp (selectedV666LocalHorizontal η (selectedV665Id h.receiver)) (selectedV666LocalHorizontal (selectedV665Id g.receiver) θ))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.whisker_exchange SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object)
      f.receiver g.receiver h.receiver i.receiver (selectedV665Lift η) (selectedV665Lift θ)
  pentagon := by
    intro a b c d e f g h i
    change (selectedV665Comp (selectedV666LocalHorizontal (selectedV665Read (selectedV667Assoc f.receiver g.receiver h.receiver).hom) (selectedV665Id i.receiver)) (selectedV665Comp (selectedV665Read (selectedV667Assoc f.receiver (selectedV666Receiver g.receiver h.receiver) i.receiver).hom) (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV665Read (selectedV667Assoc g.receiver h.receiver i.receiver).hom)))) =
      (selectedV665Comp (selectedV665Read (selectedV667Assoc (selectedV666Receiver f.receiver g.receiver) h.receiver i.receiver).hom) (selectedV665Read (selectedV667Assoc f.receiver g.receiver (selectedV666Receiver h.receiver i.receiver)).hom))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.pentagon SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object) (⟨d.index⟩ : SelectedV668Object) (⟨e.index⟩ : SelectedV668Object)
      f.receiver g.receiver h.receiver i.receiver
  triangle := by
    intro a b c f g
    change (selectedV665Comp (selectedV665Read (selectedV667Assoc f.receiver (selectedV667Unit b.index) g.receiver).hom) (selectedV666LocalHorizontal (selectedV665Id f.receiver) (selectedV665Read (selectedV667Left g.receiver).hom))) =
      (selectedV666LocalHorizontal (selectedV665Read (selectedV667Right f.receiver).hom) (selectedV665Id g.receiver))
    apply selectedV669Reflect
    simp only [selectedV665Lift_comp, selectedV665Lift_id,
      selectedV666Lift_horizontal, selectedV665Lift_read] <;>
      exact @Bicategory.triangle SelectedV668Object selectedV668Bicategory
      (⟨a.index⟩ : SelectedV668Object) (⟨b.index⟩ : SelectedV668Object) (⟨c.index⟩ : SelectedV668Object)
      f.receiver g.receiver

/-- No choice of a new map on 2-cells: use exactly the certified Hom lift. -/
def selectedV669Prelax : PrelaxFunctor SelectedV669Object SelectedV668Object :=
  PrelaxFunctor.mkOfHomFunctors (fun X => ⟨X.index⟩)
    (fun X Y => selectedV668LocalLiftFunctor X.index Y.index)

/-- Identity comparison isos are justified by definitional equality of
the 1-cell boundaries, not by replacing native associators or unitors. -/
def selectedV669Descent : Pseudofunctor SelectedV669Object SelectedV668Object where
  toPrelaxFunctor := selectedV669Prelax
  mapId X := Iso.refl _
  mapComp f g := Iso.refl _
  map₂_whisker_left := by
    intro a b c f g h η
    change selectedV665Lift (selectedV666LocalHorizontal (selectedV665Id f.receiver) η) =
      𝟙 _ ≫ selectedV666GlobalHorizontal (𝟙 f.receiver) (selectedV665Lift η) ≫ 𝟙 _
    simp only [selectedV666Lift_horizontal, selectedV665Lift_id, Category.id_comp, Category.comp_id]
  map₂_whisker_right := by
    intro a b c f g η h
    change selectedV665Lift (selectedV666LocalHorizontal η (selectedV665Id h.receiver)) =
      𝟙 _ ≫ selectedV666GlobalHorizontal (selectedV665Lift η) (𝟙 h.receiver) ≫ 𝟙 _
    simp only [selectedV666Lift_horizontal, selectedV665Lift_id, Category.id_comp, Category.comp_id]
  map₂_associator := by
    intro a b c d f g h
    change selectedV665Lift (selectedV665Read (selectedV667Assoc f.receiver g.receiver h.receiver).hom) =
      𝟙 _ ≫ selectedV666GlobalHorizontal (𝟙 (selectedV666Receiver f.receiver g.receiver)) (𝟙 h.receiver) ≫
      (selectedV667Assoc f.receiver g.receiver h.receiver).hom ≫
      selectedV666GlobalHorizontal (𝟙 f.receiver) (𝟙 (selectedV666Receiver g.receiver h.receiver)) ≫ 𝟙 _
    simp only [selectedV665Lift_read, selectedV666Global_id, Category.id_comp, Category.comp_id]
  map₂_left_unitor := by
    intro a b f
    change selectedV665Lift (selectedV665Read (selectedV667Left f.receiver).hom) =
      𝟙 _ ≫ selectedV666GlobalHorizontal (𝟙 (selectedV667Unit a.index)) (𝟙 f.receiver) ≫
        (selectedV667Left f.receiver).hom
    simp only [selectedV665Lift_read, selectedV666Global_id, Category.id_comp]
  map₂_right_unitor := by
    intro a b f
    change selectedV665Lift (selectedV665Read (selectedV667Right f.receiver).hom) =
      𝟙 _ ≫ selectedV666GlobalHorizontal (𝟙 f.receiver) (𝟙 (selectedV667Unit b.index)) ≫
        (selectedV667Right f.receiver).hom
    simp only [selectedV665Lift_read, selectedV666Global_id, Category.id_comp]

theorem selectedV669HomFunctor (X Y : SelectedV669Object) :
    selectedV669Descent.mapFunctor X Y = selectedV668LocalLiftFunctor X.index Y.index := rfl

def selectedV669HomEquivalence (X Y : SelectedV669Object) :
    (X ⟶ Y) ≌ (selectedV669Descent.obj X ⟶ selectedV669Descent.obj Y) :=
  selectedV668LocalHomEquivalence X.index Y.index

theorem selectedV669HomEquivalence_functor (X Y : SelectedV669Object) :
    (selectedV669HomEquivalence X Y).functor = selectedV669Descent.mapFunctor X Y := rfl

theorem selectedV669ObjectSurjective : Function.Surjective selectedV669Descent.obj := by
  intro X
  exact ⟨⟨X.index⟩, by cases X; rfl⟩

theorem selectedV669MapOneSurjective (X Y : SelectedV669Object) :
    Function.Surjective (selectedV669Descent.map : (X ⟶ Y) →
      (selectedV669Descent.obj X ⟶ selectedV669Descent.obj Y)) :=
  selectedV668LocalSurjective X.index Y.index

theorem selectedV669AssocRetained (F : SelectedV668LocalReceiver a b)
    (G : SelectedV668LocalReceiver b c) (H : SelectedV668LocalReceiver c d) :
    (selectedV669Assoc F G H).hom = selectedV667AssocLocal F.receiver G.receiver H.receiver := rfl

theorem selectedV669LocalObstruction {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G) (h : ¬ SelectedV665GeneratorNatural η) :
    ¬ ∃ α : (⟨F⟩ : SelectedV668LocalReceiver a b) ⟶ ⟨G⟩, α.val = η :=
  selectedV668LocalObstruction η h

#print axioms SelectedV669Object
#print axioms selectedV669ReadIso
#print axioms selectedV669Assoc
#print axioms selectedV669Left
#print axioms selectedV669Right
#print axioms selectedV669Reflect
#print axioms selectedV669Bicategory
#print axioms selectedV669Prelax
#print axioms selectedV669Descent
#print axioms selectedV669HomFunctor
#print axioms selectedV669HomEquivalence
#print axioms selectedV669HomEquivalence_functor
#print axioms selectedV669ObjectSurjective
#print axioms selectedV669MapOneSurjective
#print axioms selectedV669AssocRetained
#print axioms selectedV669LocalObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV669
