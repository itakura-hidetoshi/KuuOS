import KUOS.Architecture.QiC60StrictComparisonDescentV6_65

/-!
Qi v6.66 R1 authored candidate, not certified.
Use the same physical presentation, all its genuine generators and all
360 flags. Distinguish strict horizontal composition of natural
transformations (Kuu.Strict) from the native horizontal bifunctor on
composable boundary fibres (v6.25). The native associator is retained,
not replaced by equality. No new presentation relations or raw witness
identifications; no proof-relevant strict 3-category is asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV666
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v uE vE uD vD
variable {a b c d : Fin 9}

/-- Both receivers have the very same physical source. Their target
boundaries must compose, not merely be equivalent or isomorphic. -/
def selectedV666Pair (F : SelectedV665Receiver a b)
    (H : SelectedV665Receiver b c) :
    SelectedV664Space ⥤ (SelectedV625Global a b × SelectedV625Global b c) where
  obj X := (F.obj X, H.obj X)
  map f := (F.map f, H.map f)
  map_id X := Prod.ext (F.map_id X) (H.map_id X)
  map_comp f g := Prod.ext (F.map_comp f g) (H.map_comp f g)

def selectedV666Receiver (F : SelectedV665Receiver a b)
    (H : SelectedV665Receiver b c) : SelectedV665Receiver a c :=
  selectedV666Pair F H ⋙ selectedV625Horizontal a b c

/-- The native bifunctor acts on genuine comparison morphisms. -/
def selectedV666GlobalHorizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : F ⟶ G) (β : H ⟶ I) :
    selectedV666Receiver F H ⟶ selectedV666Receiver G I where
  app X := (selectedV625Horizontal a b c).map (α.app X, β.app X)
  naturality X Y f := by
    let T := selectedV625Horizontal a b c
    let p : (F.obj X, H.obj X) ⟶ (F.obj Y, H.obj Y) := (F.map f, H.map f)
    let q : (F.obj Y, H.obj Y) ⟶ (G.obj Y, I.obj Y) := (α.app Y, β.app Y)
    let r : (F.obj X, H.obj X) ⟶ (G.obj X, I.obj X) := (α.app X, β.app X)
    let s : (G.obj X, I.obj X) ⟶ (G.obj Y, I.obj Y) := (G.map f, I.map f)
    have hn : p ≫ q = r ≫ s := by
      change ((F.map f ≫ α.app Y, H.map f ≫ β.app Y) :
        (F.obj X ⟶ G.obj Y) × (H.obj X ⟶ I.obj Y)) =
        (α.app X ≫ G.map f, β.app X ≫ I.map f)
      exact Prod.ext (α.naturality f) (β.naturality f)
    change T.map p ≫ T.map q = T.map r ≫ T.map s
    have hl := T.map_comp (X := (F.obj X, H.obj X))
      (Y := (F.obj Y, H.obj Y)) (Z := (G.obj Y, I.obj Y)) p q
    have hr := T.map_comp (X := (F.obj X, H.obj X))
      (Y := (G.obj X, I.obj X)) (Z := (G.obj Y, I.obj Y)) r s
    exact Eq.trans hl.symm
      (Eq.trans (congrArg (fun k : (F.obj X, H.obj X) ⟶
        (G.obj Y, I.obj Y) => T.map k) hn) hr)

/-- Defined before checking compatibility, so a failed horizontal
local condition remains representable and cannot be erased. -/
def selectedV666Components
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Components F G) (β : SelectedV665Components H I) :
    SelectedV665Components (selectedV666Receiver F H) (selectedV666Receiver G I) :=
  fun e => (selectedV625Horizontal a b c).map (α e, β e)

theorem selectedV666GeneratorClosed
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible H I) :
    SelectedV665GeneratorNatural (selectedV666Components α.val β.val) :=
  (selectedV665Read
    (selectedV666GlobalHorizontal (selectedV665Lift α) (selectedV665Lift β))).property

def selectedV666LocalHorizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible H I) :
    SelectedV665Compatible (selectedV666Receiver F H) (selectedV666Receiver G I) :=
  ⟨selectedV666Components α.val β.val, selectedV666GeneratorClosed α β⟩

theorem selectedV666Lift_horizontal
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible H I) :
    selectedV665Lift (selectedV666LocalHorizontal α β) =
      selectedV666GlobalHorizontal (selectedV665Lift α) (selectedV665Lift β) := by
  apply CategoryTheory.Quotient.natTrans_ext (r := selectedV664Relations)
  apply NatTrans.ext
  funext e
  rfl

/-- Exact criterion for the composed family itself. Compatibility of
both factors is sufficient, not asserted necessary. -/
theorem selectedV666Unique_iff
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Components F G) (β : SelectedV665Components H I) :
    (∃! η : selectedV666Receiver F H ⟶ selectedV666Receiver G I,
      ∀ e : Edge, η.app (selectedV664Project.obj e) =
        selectedV666Components α β e) ↔
      SelectedV665GeneratorNatural (selectedV666Components α β) :=
  selectedV665Unique_iff (selectedV666Components α β)

theorem selectedV666Obstruction
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Components F G) (β : SelectedV665Components H I)
    (h : ¬ SelectedV665GeneratorNatural (selectedV666Components α β)) :
    ¬ ∃ η : selectedV666Receiver F H ⟶ selectedV666Receiver G I,
      ∀ e : Edge, η.app (selectedV664Project.obj e) =
        selectedV666Components α β e :=
  selectedV665Obstruction (selectedV666Components α β) h

theorem selectedV666Global_id (F : SelectedV665Receiver a b)
    (H : SelectedV665Receiver b c) :
    selectedV666GlobalHorizontal (𝟙 F) (𝟙 H) =
      𝟙 (selectedV666Receiver F H) := by
  apply NatTrans.ext
  funext X
  exact (selectedV625Horizontal a b c).map_id (F.obj X, H.obj X)

/-- Actual strict middle-four interchange of the native comparison
morphisms, without asserting strict associativity of native objects. -/
theorem selectedV666Global_interchange
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    (α : F ⟶ G) (α' : G ⟶ K) (β : H ⟶ I) (β' : I ⟶ L) :
    selectedV666GlobalHorizontal (α ≫ α') (β ≫ β') =
      selectedV666GlobalHorizontal α β ≫ selectedV666GlobalHorizontal α' β' := by
  apply NatTrans.ext
  funext X
  exact (selectedV625Horizontal a b c).map_comp
    (X := (F.obj X, H.obj X)) (Y := (G.obj X, I.obj X))
    (Z := (K.obj X, L.obj X)) (α.app X, β.app X) (α'.app X, β'.app X)

theorem selectedV666Local_id (F : SelectedV665Receiver a b)
    (H : SelectedV665Receiver b c) :
    selectedV666LocalHorizontal (selectedV665Id F) (selectedV665Id H) =
      selectedV665Id (selectedV666Receiver F H) := by
  apply Subtype.ext
  funext e
  exact (selectedV625Horizontal a b c).map_id
    (F.obj (selectedV664Project.obj e), H.obj (selectedV664Project.obj e))

theorem selectedV666Local_interchange
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (α' : SelectedV665Compatible G K)
    (β : SelectedV665Compatible H I) (β' : SelectedV665Compatible I L) :
    selectedV666LocalHorizontal (selectedV665Comp α α') (selectedV665Comp β β') =
      selectedV665Comp (selectedV666LocalHorizontal α β)
        (selectedV666LocalHorizontal α' β') := by
  apply Subtype.ext
  funext e
  exact (selectedV625Horizontal a b c).map_comp
    (X := (F.obj (selectedV664Project.obj e), H.obj (selectedV664Project.obj e)))
    (Y := (G.obj (selectedV664Project.obj e), I.obj (selectedV664Project.obj e)))
    (Z := (K.obj (selectedV664Project.obj e), L.obj (selectedV664Project.obj e)))
    (α.val e, β.val e) (α'.val e, β'.val e)

theorem selectedV666Lift_interchange
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (α' : SelectedV665Compatible G K)
    (β : SelectedV665Compatible H I) (β' : SelectedV665Compatible I L) :
    selectedV665Lift
        (selectedV666LocalHorizontal (selectedV665Comp α α') (selectedV665Comp β β')) =
      selectedV665Lift (selectedV666LocalHorizontal α β) ≫
        selectedV665Lift (selectedV666LocalHorizontal α' β') := by
  rw [selectedV666Local_interchange, selectedV665Lift_comp]

theorem selectedV666Site_app
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible H I)
    (s : Site) (e : Edge) (q : SelectedV623Over s) :
    (Functor.whiskerRight (selectedV665Lift (selectedV666LocalHorizontal α β))
      (selectedV625Project s a c)).app (selectedV664Project.obj e) q =
      (selectedV623LocalHorizontal q.val a b c).map (α.val e q.val, β.val e q.val) :=
  rfl

theorem selectedV666Restrict
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible H I)
    {s t : Site} (h : s ≤ t) :
    Functor.whiskerRight
      (Functor.whiskerRight (selectedV665Lift (selectedV666LocalHorizontal α β))
        (selectedV625Project s a c)) (selectedV623Restrict h a c) =
      Functor.whiskerRight (selectedV665Lift (selectedV666LocalHorizontal α β))
        (selectedV625Project t a c) :=
  selectedV665Restrict (selectedV665Lift (selectedV666LocalHorizontal α β)) h

/-- Native associativity is natural through the retained associator;
its source and target are not forcibly identified. -/
theorem selectedV666NativeAssoc
    {F G : SelectedV665Receiver a b} {H I : SelectedV665Receiver b c}
    {J L : SelectedV665Receiver c d}
    (α : F ⟶ G) (β : H ⟶ I) (γ : J ⟶ L) (X : SelectedV664Space) :
    (selectedV666GlobalHorizontal (selectedV666GlobalHorizontal α β) γ).app X ≫
      (selectedV626Assoc (flag := fun q : SelectedV623Flag => q)
        (G.obj X) (I.obj X) (L.obj X)).hom =
    (selectedV626Assoc (flag := fun q : SelectedV623Flag => q)
      (F.obj X) (H.obj X) (J.obj X)).hom ≫
      (selectedV666GlobalHorizontal α (selectedV666GlobalHorizontal β γ)).app X := by
  funext q
  exact nativeV622Assoc_natural
    (f := (F.obj X q).term) (f' := (G.obj X q).term)
    (g := (H.obj X q).term) (g' := (I.obj X q).term)
    (h := (J.obj X q).term) (h' := (L.obj X q).term)
    (α.app X q) (β.app X q) (γ.app X q)

/-- Separate strict Cat calculus: composable functor-chain comparison,
not a replacement relation on native witnesses. -/
theorem selectedV666StrictInterchange
    {D : Type u} [Category.{v} D]
    {F G K : SelectedV665Receiver a b}
    {P Q R : SelectedV625Global a b ⥤ D}
    (α : SelectedV665Compatible F G) (β : SelectedV665Compatible G K)
    (γ : P ⟶ Q) (δ : Q ⟶ R) :
    (selectedV665Lift (selectedV665Comp α β)) ◫ (γ ≫ δ) =
      (selectedV665Lift α ◫ γ) ≫ (selectedV665Lift β ◫ δ) := by
  rw [selectedV665Lift_comp]
  exact Kuu.two_interchange (selectedV665Lift α) (selectedV665Lift β) γ δ

theorem selectedV666StrictLeftUnit
    {F G : SelectedV665Receiver a b} (α : SelectedV665Compatible F G) :
    (𝟙 (𝟭 SelectedV664Space)) ◫ selectedV665Lift α = selectedV665Lift α :=
  Kuu.two_horizontal_left_unit (selectedV665Lift α)

theorem selectedV666StrictRightUnit
    {F G : SelectedV665Receiver a b} (α : SelectedV665Compatible F G) :
    selectedV665Lift α ◫ (𝟙 (𝟭 (SelectedV625Global a b))) = selectedV665Lift α :=
  Kuu.two_horizontal_right_unit (selectedV665Lift α)

theorem selectedV666StrictAssoc
    {D : Type u} [Category.{v} D] {E : Type uE} [Category.{vE} E]
    {F G : SelectedV665Receiver a b} {P Q : SelectedV625Global a b ⥤ D}
    {R S : D ⥤ E} (α : SelectedV665Compatible F G)
    (β : P ⟶ Q) (γ : R ⟶ S) :
    (selectedV665Lift α ◫ β) ◫ γ = selectedV665Lift α ◫ (β ◫ γ) :=
  Kuu.two_horizontal_assoc (selectedV665Lift α) β γ

#print axioms selectedV666Pair
#print axioms selectedV666Receiver
#print axioms selectedV666GlobalHorizontal
#print axioms selectedV666Components
#print axioms selectedV666GeneratorClosed
#print axioms selectedV666LocalHorizontal
#print axioms selectedV666Lift_horizontal
#print axioms selectedV666Unique_iff
#print axioms selectedV666Obstruction
#print axioms selectedV666Global_id
#print axioms selectedV666Global_interchange
#print axioms selectedV666Local_id
#print axioms selectedV666Local_interchange
#print axioms selectedV666Lift_interchange
#print axioms selectedV666Site_app
#print axioms selectedV666Restrict
#print axioms selectedV666NativeAssoc
#print axioms selectedV666StrictInterchange
#print axioms selectedV666StrictLeftUnit
#print axioms selectedV666StrictRightUnit
#print axioms selectedV666StrictAssoc

end
end KUOS.Architecture.QiC60SharedEdgeV666
