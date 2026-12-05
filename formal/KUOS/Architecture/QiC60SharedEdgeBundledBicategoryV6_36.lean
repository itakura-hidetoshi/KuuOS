import KUOS.Architecture.QiC60SharedEdgeCoherenceDescentV6_35

/-!
Qi v6.36 R2 candidate: actual bicategories on fixed global strict
pseudofunctor endpoints and their genuine compatible local transformations.
Bundle the already certified intrinsic local operations, then construct
localization as a strict pseudofunctor with explicit boundary transports.
No assertion about arbitrary local objects, weak bilimits or strictification.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV636
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV633
open KUOS.Architecture.QiC60SharedEdgeV634
open KUOS.Architecture.QiC60SharedEdgeV635
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w uC vC

/-- Separate object wrappers keep the two actual bicategory structures
distinct, while retaining the exact strict global endpoint. -/
structure SelectedV636Global (B : Type u) [Bicategory.{w,v} B] where
  strict : StrictPseudofunctor B SelectedV626GlobalObject

structure SelectedV636Local (B : Type u) [Bicategory.{w,v} B] where
  strict : StrictPseudofunctor B SelectedV626GlobalObject

variable {B : Type u} [Bicategory.{w,v} B]

/-- Restriction of the actual mathlib pseudofunctor bicategory to the
strict global endpoints. No strictness of its associator is asserted. -/
instance selectedV636GlobalBicategory : Bicategory (SelectedV636Global B) where
  Hom a b := Pseudofunctor.StrongTrans a.strict.toPseudofunctor b.strict.toPseudofunctor
  id a := Pseudofunctor.StrongTrans.id a.strict.toPseudofunctor
  comp f g := Pseudofunctor.StrongTrans.vcomp f g
  homCategory a b := selectedV633GlobalHomCategory (F := a.strict) (G := b.strict)
  whiskerLeft {_ _ _} f {_ _} m := Pseudofunctor.StrongTrans.whiskerLeft f m
  whiskerRight {_ _ _} {_ _} m g := Pseudofunctor.StrongTrans.whiskerRight m g
  associator f g h := Pseudofunctor.StrongTrans.associator f g h
  leftUnitor f := Pseudofunctor.StrongTrans.leftUnitor f
  rightUnitor f := Pseudofunctor.StrongTrans.rightUnitor f
  whiskerLeft_id := by
    intro a b c f g
    exact Bicategory.whiskerLeft_id (B := Pseudofunctor B SelectedV626GlobalObject) f g
  whiskerLeft_comp := by
    intro a b c f g h i m n
    exact Bicategory.whiskerLeft_comp (B := Pseudofunctor B SelectedV626GlobalObject) f m n
  id_whiskerLeft := by
    intro a b f g m
    exact Bicategory.id_whiskerLeft (B := Pseudofunctor B SelectedV626GlobalObject) m
  comp_whiskerLeft := by
    intro a b c d f g h i m
    exact Bicategory.comp_whiskerLeft (B := Pseudofunctor B SelectedV626GlobalObject) f g m
  id_whiskerRight := by
    intro a b c f g
    exact Bicategory.id_whiskerRight (B := Pseudofunctor B SelectedV626GlobalObject) f g
  comp_whiskerRight := by
    intro a b c f g h m n i
    exact Bicategory.comp_whiskerRight (B := Pseudofunctor B SelectedV626GlobalObject) m n i
  whiskerRight_id := by
    intro a b f g m
    exact Bicategory.whiskerRight_id (B := Pseudofunctor B SelectedV626GlobalObject) m
  whiskerRight_comp := by
    intro a b c d f f' m g h
    exact Bicategory.whiskerRight_comp (B := Pseudofunctor B SelectedV626GlobalObject) m g h
  whisker_assoc := by
    intro a b c d f g g' m h
    exact Bicategory.whisker_assoc (B := Pseudofunctor B SelectedV626GlobalObject) f m h
  whisker_exchange := by
    intro a b c f g h i m n
    exact Bicategory.whisker_exchange (B := Pseudofunctor B SelectedV626GlobalObject) m n
  pentagon := by
    intro a b c d e f g h i
    exact Bicategory.pentagon (B := Pseudofunctor B SelectedV626GlobalObject) f g h i
  triangle := by
    intro a b c f g
    exact Bicategory.triangle (B := Pseudofunctor B SelectedV626GlobalObject) f g

/-- The local instance is built from genuine compatible families, not
transported from the global bicategory. All twelve laws are explicit. -/
instance selectedV636LocalBicategory : Bicategory (SelectedV636Local B) where
  Hom a b := SelectedV631Family a.strict b.strict
  id a := selectedV634Id a.strict
  comp f g := selectedV634Comp f g
  homCategory a b := selectedV633Category (F := a.strict) (G := b.strict)
  whiskerLeft {_ _ _} f {_ _} m := selectedV634WhiskerLeft f m
  whiskerRight {_ _ _} {_ _} m g := selectedV634WhiskerRight m g
  associator f g h := selectedV635Assoc f g h
  leftUnitor f := selectedV635Left f
  rightUnitor f := selectedV635Right f
  whiskerLeft_id := by
    intro a b c f g
    exact (selectedV634LeftFunctor f).map_id g
  whiskerLeft_comp := by
    intro a b c f g h i m n
    exact (selectedV634LeftFunctor f).map_comp m n
  id_whiskerLeft := by
    intro a b f g m
    exact selectedV635Id_whiskerLeft m
  comp_whiskerLeft := by
    intro a b c d f g h i m
    exact selectedV635Comp_whiskerLeft f g m
  id_whiskerRight := by
    intro a b c f g
    exact (selectedV634RightFunctor g).map_id f
  comp_whiskerRight := by
    intro a b c f g h m n i
    exact (selectedV634RightFunctor i).map_comp m n
  whiskerRight_id := by
    intro a b f g m
    exact selectedV635WhiskerRight_id m
  whiskerRight_comp := by
    intro a b c d f f' m g h
    exact selectedV635WhiskerRight_comp m g h
  whisker_assoc := by
    intro a b c d f g g' m h
    exact selectedV635Whisker_assoc f m h
  whisker_exchange := by
    intro a b c f g h i m n
    exact selectedV634Exchange m n
  pentagon := by
    intro a b c d e f g h i
    exact selectedV635Pentagon f g h i
  triangle := by
    intro a b c f g
    exact selectedV635Triangle f g

theorem selectedV636LocalHom_eq (a b : SelectedV636Local B) :
    (a ⟶ b) = SelectedV631Family a.strict b.strict := rfl

/-- The two endpoint equalities determine the required conjugation.
Heterogeneous equality alone does not discard the boundary data. -/
theorem selectedV636Hom_transport {C : Type uC} [Category.{vC} C]
    {X Y X' Y' : C} (hx : X = X') (hy : Y = Y')
    {m : X ⟶ Y} {n : X' ⟶ Y'} (h : HEq m n) :
    m = eqToHom hx ≫ n ≫ eqToHom hy.symm := by
  subst X'
  subst Y'
  simpa only [eqToHom_refl, Category.id_comp, Category.comp_id] using eq_of_heq h

/-- The localization core fixes all endpoint parameters before proving
the five coherence equations. The comparison boundaries are the certified
equalities of genuine families, not definitional identifications. -/
set_option backward.isDefEq.respectTransparency false in
def selectedV636LocalizationCore :
    StrictPseudofunctorCore (SelectedV636Global B) (SelectedV636Local B) where
  obj a := ⟨a.strict⟩
  map {a b} f := selectedV631ConeOf (F := a.strict) (G := b.strict) f
  map₂ {a b} {_ _} m := selectedV633LocalizeHom (F := a.strict) (G := b.strict) m
  map₂_id := by
    intro a b f
    exact (selectedV633LocalizeFunctor (F := a.strict) (G := b.strict)).map_id f
  map₂_comp := by
    intro a b f g h m n
    exact (selectedV633LocalizeFunctor (F := a.strict) (G := b.strict)).map_comp m n
  map_id a := selectedV634ConeOf_id a.strict
  map_comp {a b c} f g :=
    selectedV634ConeOf_comp (F := a.strict) (G := b.strict) (H := c.strict) f g
  map₂_whisker_left := by
    intro a b c f g h m
    exact selectedV636Hom_transport (C := SelectedV631Family a.strict c.strict)
      (selectedV634ConeOf_comp f g) (selectedV634ConeOf_comp f h)
      (selectedV634Localize_left f m)
  map₂_whisker_right := by
    intro a b c f g m h
    exact selectedV636Hom_transport (C := SelectedV631Family a.strict c.strict)
      (selectedV634ConeOf_comp f h) (selectedV634ConeOf_comp g h)
      (selectedV634Localize_right m h)
  map₂_left_unitor := by
    intro a b f
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport (C := SelectedV631Family a.strict b.strict)
        (selectedV635LeftBoundary f) rfl (selectedV635Localize_left_hom f))
  map₂_right_unitor := by
    intro a b f
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport (C := SelectedV631Family a.strict b.strict)
        (selectedV635RightBoundary f) rfl (selectedV635Localize_right_hom f))
  map₂_associator := by
    intro a b c d f g h
    exact selectedV636Hom_transport (C := SelectedV631Family a.strict d.strict)
      (selectedV635AssocLeftBoundary f g h) (selectedV635AssocRightBoundary f g h)
      (selectedV635Localize_assoc_hom f g h)

/-- Actual strict pseudofunctor between the two bundled bicategories. -/
def selectedV636Localization :
    StrictPseudofunctor (SelectedV636Global B) (SelectedV636Local B) :=
  StrictPseudofunctor.mk' (selectedV636LocalizationCore (B := B))

/-- The certified Hom-equivalence has exactly the bundled endpoints of
localization. This is not yet a bicategorical equivalence theorem. -/
def selectedV636HomEquivalence (a b : SelectedV636Global B) :
    (a ⟶ b) ≌ ((selectedV636Localization (B := B)).obj a ⟶
      (selectedV636Localization (B := B)).obj b) :=
  selectedV633HomCategoryEquivalence (F := a.strict) (G := b.strict)

theorem selectedV636Localize_obj_surjective :
    Function.Surjective (selectedV636Localization (B := B)).obj := by
  intro a
  exact ⟨⟨a.strict⟩, by cases a; rfl⟩

theorem selectedV636HomEquivalence_obj (a b : SelectedV636Global B) (f : a ⟶ b) :
    (selectedV636HomEquivalence a b).functor.obj f =
      (selectedV636Localization (B := B)).map f := rfl

theorem selectedV636HomEquivalence_map (a b : SelectedV636Global B)
    {f g : a ⟶ b} (m : f ⟶ g) :
    (selectedV636HomEquivalence a b).functor.map m =
      (selectedV636Localization (B := B)).map₂ m := rfl

#print axioms SelectedV636Global
#print axioms SelectedV636Local
#print axioms selectedV636GlobalBicategory
#print axioms selectedV636LocalBicategory
#print axioms selectedV636LocalHom_eq
#print axioms selectedV636Hom_transport
#print axioms selectedV636LocalizationCore
#print axioms selectedV636Localization
#print axioms selectedV636HomEquivalence
#print axioms selectedV636Localize_obj_surjective
#print axioms selectedV636HomEquivalence_obj
#print axioms selectedV636HomEquivalence_map
end
end KUOS.Architecture.QiC60SharedEdgeV636
