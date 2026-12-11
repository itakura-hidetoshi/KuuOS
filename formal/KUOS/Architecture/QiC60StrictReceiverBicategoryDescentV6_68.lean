import KUOS.Architecture.QiC60StrictNativeCoherenceDescentV6_67

/-!
Qi v6.68 R1 authored candidate, not certified.
Actual receiver bicategory on the existing physical C60 presentation.
Hom categories are the v6.65 receiver functor categories. Horizontal
comparison is exactly v6.66, associators and unitors exactly v6.67.
A separately constructed category of compatible local comparisons
is equivalent to each receiver hom category by the existing descent.
No new replacement relations, raw witness identifications, geometric
fillers, or proof-relevant strict 3-category are asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV668
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV667
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b c d : Fin 9}

theorem selectedV668LeftNatural {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) :
    selectedV666GlobalHorizontal (𝟙 (selectedV667Unit a)) α ≫
      (selectedV667Left G).hom = (selectedV667Left F).hom ≫ α := by
  apply NatTrans.ext
  funext X q
  change nativeV622Comp
    (nativeV622HorizontalClass
      (nativeV621Class (.ident ((selectedV625Identity a) q).term)) (α.app X q))
    (nativeV621Class (.leftUnit (G.obj X q).term)) =
    nativeV622Comp (nativeV621Class (.leftUnit (F.obj X q).term)) (α.app X q)
  rw [nativeV626Horizontal_pre]
  exact nativeV622Left_natural (α.app X q)

theorem selectedV668RightNatural {F G : SelectedV665Receiver a b}
    (α : F ⟶ G) :
    selectedV666GlobalHorizontal α (𝟙 (selectedV667Unit b)) ≫
      (selectedV667Right G).hom = (selectedV667Right F).hom ≫ α := by
  apply NatTrans.ext
  funext X q
  change nativeV622Comp
    (nativeV622HorizontalClass (α.app X q)
      (nativeV621Class (.ident ((selectedV625Identity b) q).term)))
    (nativeV621Class (.rightUnit (G.obj X q).term)) =
    nativeV622Comp (nativeV621Class (.rightUnit (F.obj X q).term)) (α.app X q)
  rw [nativeV626Horizontal_post]
  exact nativeV622Right_natural (α.app X q)

theorem selectedV668AssocNatural
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {J L : SelectedV665Receiver c d}
    (α : F ⟶ G) (β : H ⟶ I) (γ : J ⟶ L) :
    selectedV666GlobalHorizontal (selectedV666GlobalHorizontal α β) γ ≫
      (selectedV667Assoc G I L).hom =
    (selectedV667Assoc F H J).hom ≫
      selectedV666GlobalHorizontal α (selectedV666GlobalHorizontal β γ) := by
  apply NatTrans.ext
  funext X
  exact selectedV666NativeAssoc α β γ X

structure SelectedV668Object where
  index : Fin 9

/-- The actual mathlib bicategory of strict receivers. The twelve laws
are consequences of the certified comparison and native coherence. -/
instance selectedV668Bicategory : Bicategory SelectedV668Object where
  Hom a b := SelectedV665Receiver a.index b.index
  id a := selectedV667Unit a.index
  comp F G := selectedV666Receiver F G
  homCategory a b := inferInstanceAs (Category (SelectedV665Receiver a.index b.index))
  whiskerLeft {_ _ _} f {_ _} η := selectedV666GlobalHorizontal (𝟙 f) η
  whiskerRight {_ _ _} {_ _} η h := selectedV666GlobalHorizontal η (𝟙 h)
  associator f g h := selectedV667Assoc f g h
  leftUnitor f := selectedV667Left f
  rightUnitor f := selectedV667Right f
  whiskerLeft_id := by
    intro a b c f g
    exact selectedV666Global_id f g
  whiskerLeft_comp := by
    intro a b c f g h i η θ
    change selectedV666GlobalHorizontal (𝟙 f) (η ≫ θ) =
      selectedV666GlobalHorizontal (𝟙 f) η ≫ selectedV666GlobalHorizontal (𝟙 f) θ
    rw [← selectedV666Global_interchange, Category.id_comp]
  id_whiskerLeft := by
    intro a b f g η
    exact nativeV626ConjugateLeft
      (selectedV666GlobalHorizontal (𝟙 (selectedV667Unit a.index)) η)
      η (selectedV667Left f) (selectedV667Left g) (selectedV668LeftNatural η)
  comp_whiskerLeft := by
    intro a b c d f g h h' η
    have H := selectedV668AssocNatural (𝟙 f) (𝟙 g) η
    rw [selectedV666Global_id] at H
    exact nativeV626ConjugateLeft
      (selectedV666GlobalHorizontal (𝟙 (selectedV666Receiver f g)) η)
      (selectedV666GlobalHorizontal (𝟙 f) (selectedV666GlobalHorizontal (𝟙 g) η))
      (selectedV667Assoc f g h) (selectedV667Assoc f g h') H
  id_whiskerRight := by
    intro a b c f g
    exact selectedV666Global_id f g
  comp_whiskerRight := by
    intro a b c f g h η θ i
    change selectedV666GlobalHorizontal (η ≫ θ) (𝟙 i) =
      selectedV666GlobalHorizontal η (𝟙 i) ≫ selectedV666GlobalHorizontal θ (𝟙 i)
    rw [← selectedV666Global_interchange, Category.id_comp]
  whiskerRight_id := by
    intro a b f g η
    exact nativeV626ConjugateLeft
      (selectedV666GlobalHorizontal η (𝟙 (selectedV667Unit b.index)))
      η (selectedV667Right f) (selectedV667Right g) (selectedV668RightNatural η)
  whiskerRight_comp := by
    intro a b c d f f' η g h
    have H := selectedV668AssocNatural η (𝟙 g) (𝟙 h)
    rw [selectedV666Global_id] at H
    exact nativeV626ConjugateRight
      (selectedV666GlobalHorizontal (selectedV666GlobalHorizontal η (𝟙 g)) (𝟙 h))
      (selectedV666GlobalHorizontal η (𝟙 (selectedV666Receiver g h)))
      (selectedV667Assoc f g h) (selectedV667Assoc f' g h) H
  whisker_assoc := by
    intro a b c d f g g' η h
    exact nativeV626ConjugateLeft
      (selectedV666GlobalHorizontal (selectedV666GlobalHorizontal (𝟙 f) η) (𝟙 h))
      (selectedV666GlobalHorizontal (𝟙 f) (selectedV666GlobalHorizontal η (𝟙 h)))
      (selectedV667Assoc f g h) (selectedV667Assoc f g' h)
      (selectedV668AssocNatural (𝟙 f) η (𝟙 h))
  whisker_exchange := by
    intro a b c f g h i η θ
    change selectedV666GlobalHorizontal (𝟙 f) θ ≫ selectedV666GlobalHorizontal η (𝟙 i) =
      selectedV666GlobalHorizontal η (𝟙 h) ≫ selectedV666GlobalHorizontal (𝟙 g) θ
    simp only [← selectedV666Global_interchange, Category.id_comp, Category.comp_id]
  pentagon := by
    intro a b c d e f g h i
    have H := (selectedV667Pentagon f g h i).symm
    rw [Category.assoc] at H
    exact H
  triangle := by
    intro a b c f g
    exact selectedV667Triangle f g

theorem selectedV668Hom_eq (a b : SelectedV668Object) :
    (a ⟶ b) = SelectedV665Receiver a.index b.index := rfl

/-- Evaluation is an actual functor on the receiver hom category. -/
def selectedV668Eval (a b : Fin 9) (X : SelectedV664Space) :
    SelectedV665Receiver a b ⥤ SelectedV625Global a b where
  obj F := F.obj X
  map α := α.app X
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV668Eval_horizontal {F G : SelectedV665Receiver a b}
    {H I : SelectedV665Receiver b c} (α : F ⟶ G) (β : H ⟶ I)
    (X : SelectedV664Space) :
    (selectedV668Eval a c X).map (selectedV666GlobalHorizontal α β) =
      (selectedV625Horizontal a b c).map
        ((selectedV668Eval a b X).map α, (selectedV668Eval b c X).map β) := rfl

theorem selectedV668Eval_assoc (F : SelectedV665Receiver a b)
    (G : SelectedV665Receiver b c) (H : SelectedV665Receiver c d)
    (X : SelectedV664Space) :
    (selectedV668Eval a d X).map ((selectedV667Assoc F G H).hom) =
      (selectedV626Assoc (flag := fun q : SelectedV623Flag => q)
        (F.obj X) (G.obj X) (H.obj X)).hom := rfl

/-- Distinct local comparison category; identities and composition are
defined from local components, not transported from global equality. -/
structure SelectedV668LocalReceiver (a b : Fin 9) where
  receiver : SelectedV665Receiver a b

instance selectedV668LocalCategory (a b : Fin 9) :
    Category (SelectedV668LocalReceiver a b) where
  Hom F G := SelectedV665Compatible F.receiver G.receiver
  id F := selectedV665Id F.receiver
  comp α β := selectedV665Comp α β
  id_comp α := by
    apply Subtype.ext
    funext e
    exact Category.id_comp (α.val e)
  comp_id α := by
    apply Subtype.ext
    funext e
    exact Category.comp_id (α.val e)
  assoc α β γ := by
    apply Subtype.ext
    funext e
    exact Category.assoc (α.val e) (β.val e) (γ.val e)

/-- The forward functor is the existing exact comparison descent. -/
def selectedV668LocalLiftFunctor (a b : Fin 9) :
    SelectedV668LocalReceiver a b ⥤ SelectedV665Receiver a b where
  obj F := F.receiver
  map α := selectedV665Lift α
  map_id F := selectedV665Lift_id F.receiver
  map_comp α β := selectedV665Lift_comp α β

def selectedV668LocalFullyFaithful (a b : Fin 9) :
    (selectedV668LocalLiftFunctor a b).FullyFaithful where
  preimage α := selectedV665Read α
  map_preimage α := selectedV665Lift_read α
  preimage_map α := selectedV665Read_lift α

theorem selectedV668LocalSurjective (a b : Fin 9) :
    Function.Surjective (selectedV668LocalLiftFunctor a b).obj := by
  intro F
  exact ⟨⟨F⟩, rfl⟩

def selectedV668LocalHomEquivalence (a b : Fin 9) :
    SelectedV668LocalReceiver a b ≌ SelectedV665Receiver a b := by
  let L := selectedV668LocalLiftFunctor a b
  let ff := selectedV668LocalFullyFaithful a b
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨fun F => ⟨⟨F⟩, ⟨Iso.refl F⟩⟩⟩ }
  exact L.asEquivalence

theorem selectedV668LocalHomEquivalence_functor (a b : Fin 9) :
    (selectedV668LocalHomEquivalence a b).functor =
      selectedV668LocalLiftFunctor a b := by
  rfl

def selectedV668LocalHorizontalFunctor (a b c : Fin 9) :
    (SelectedV668LocalReceiver a b × SelectedV668LocalReceiver b c) ⥤
      SelectedV668LocalReceiver a c where
  obj X := ⟨selectedV666Receiver X.1.receiver X.2.receiver⟩
  map f := selectedV666LocalHorizontal f.1 f.2
  map_id X := selectedV666Local_id X.1.receiver X.2.receiver
  map_comp f g := selectedV666Local_interchange f.1 g.1 f.2 g.2

def selectedV668GlobalHorizontalFunctor (a b c : Fin 9) :
    (SelectedV665Receiver a b × SelectedV665Receiver b c) ⥤ SelectedV665Receiver a c where
  obj X := selectedV666Receiver X.1 X.2
  map f := selectedV666GlobalHorizontal f.1 f.2
  map_id X := selectedV666Global_id X.1 X.2
  map_comp f g := selectedV666Global_interchange f.1 g.1 f.2 g.2

theorem selectedV668HorizontalLift
    {F G : SelectedV668LocalReceiver a b} {H I : SelectedV668LocalReceiver b c}
    (α : F ⟶ G) (β : H ⟶ I) :
    (selectedV668LocalLiftFunctor a c).map
      ((selectedV668LocalHorizontalFunctor a b c).map
        (X := (F,H)) (Y := (G,I)) (α,β)) =
      (selectedV668GlobalHorizontalFunctor a b c).map
        (X := (F.receiver,H.receiver)) (Y := (G.receiver,I.receiver))
        ((selectedV668LocalLiftFunctor a b).map α,
          (selectedV668LocalLiftFunctor b c).map β) :=
  selectedV666Lift_horizontal α β

/-- Recover global equality from physical edge and genuine flag data.
No distinct raw native terms are identified by this assertion. -/
theorem selectedV668FlagReflect {F G : SelectedV665Receiver a b} (α β : F ⟶ G) :
    α = β ↔ ∀ (e : Edge) (q : SelectedV623Flag),
      α.app (selectedV664Project.obj e) q = β.app (selectedV664Project.obj e) q := by
  constructor
  · intro h e q
    rw [h]
  · intro h
    apply (selectedV665ComparisonEquiv F G).injective
    apply Subtype.ext
    funext e q
    exact h e q

theorem selectedV668LocalFaceReflect {F G : SelectedV668LocalReceiver a b}
    (α β : F ⟶ G) :
    α = β ↔ ∀ p : Polygon,
      Functor.whiskerRight ((selectedV668LocalLiftFunctor a b).map α)
        (selectedV625Project (Site.face p) a b) =
      Functor.whiskerRight ((selectedV668LocalLiftFunctor a b).map β)
        (selectedV625Project (Site.face p) a b) := by
  constructor
  · intro h p
    rw [h]
  · intro h
    apply (selectedV665ComparisonEquiv F.receiver G.receiver).symm.injective
    exact (selectedV665FaceReflect (selectedV665Lift α) (selectedV665Lift β)).2 h

/-- A native nontrivial-count obstruction remains an obstruction
even inside the assembled receiver bicategory. -/
theorem selectedV668NoNOne (F : SelectedV665Receiver a a)
    (X : SelectedV664Space) (q : SelectedV623Flag)
    (h : nativeK5NaturalityCount (F.obj X q).term.p94cGroupWord = 1) :
    ¬ Nonempty (F ⟶ selectedV667Unit a) := by
  rintro ⟨α⟩
  exact (selectedV625NoNOne (F.obj X) q h) ⟨α.app X⟩

theorem selectedV668LocalObstruction {F G : SelectedV665Receiver a b}
    (η : SelectedV665Components F G) (h : ¬ SelectedV665GeneratorNatural η) :
    ¬ ∃ α : (⟨F⟩ : SelectedV668LocalReceiver a b) ⟶ ⟨G⟩, α.val = η := by
  rintro ⟨α, eq⟩
  exact h (eq ▸ α.property)

#print axioms selectedV668LeftNatural
#print axioms selectedV668RightNatural
#print axioms selectedV668AssocNatural
#print axioms SelectedV668Object
#print axioms selectedV668Bicategory
#print axioms selectedV668Hom_eq
#print axioms selectedV668Eval
#print axioms selectedV668Eval_horizontal
#print axioms selectedV668Eval_assoc
#print axioms SelectedV668LocalReceiver
#print axioms selectedV668LocalCategory
#print axioms selectedV668LocalLiftFunctor
#print axioms selectedV668LocalFullyFaithful
#print axioms selectedV668LocalSurjective
#print axioms selectedV668LocalHomEquivalence
#print axioms selectedV668LocalHomEquivalence_functor
#print axioms selectedV668LocalHorizontalFunctor
#print axioms selectedV668GlobalHorizontalFunctor
#print axioms selectedV668HorizontalLift
#print axioms selectedV668FlagReflect
#print axioms selectedV668LocalFaceReflect
#print axioms selectedV668NoNOne
#print axioms selectedV668LocalObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV668
