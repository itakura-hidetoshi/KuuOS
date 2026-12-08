import KUOS.Architecture.QiC60SharedEdgeNonStrictBicategoryV6_50

/-! Qi v6.51 R1: bundle the actual localization as a Mathlib pseudofunctor.
Explicit boundary equality transports turn v6.48/v6.49 heterogeneous
cell equalities into the five native pseudofunctor laws.
No bicategory equivalence, weak bilimit or hyperdescent claim. -/
namespace KUOS.Architecture.QiC60SharedEdgeV651
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open KUOS.Architecture.QiC60SharedEdgeV648
open KUOS.Architecture.QiC60SharedEdgeV649
open KUOS.Architecture.QiC60SharedEdgeV650
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w uC vC

/-- No heterogeneous equality is converted without the endpoint equalities. -/
theorem selectedV651Transport {C : Type uC} [Category.{vC} C]
    {X Y X' Y' : C} (hx : X = X') (hy : Y = Y')
    (m : X ⟶ Y) (n : X' ⟶ Y') (hm : HEq m n) :
    m = eqToHom hx ≫ n ≫ eqToHom hy.symm := by
  subst X'
  subst Y'
  have h : m = n := eq_of_heq hm
  simpa only [eqToHom_refl, Category.id_comp, Category.comp_id] using h

variable {B : Type u} [Bicategory.{w,v} B]
variable {F G H : Pseudofunctor B SelectedV626GlobalObject}

/-- Whiskering a dependent endpoint transport is again endpoint transport. -/
theorem selectedV651LeftTransport (T : SelectedV645Family F G)
    {U V : SelectedV645Family G H} (e : U = V) :
    selectedV648WhiskerLeft T (eqToHom e) =
      eqToHom (congrArg (fun W : SelectedV645Family G H => selectedV648Comp T W) e) := by
  subst V
  exact (selectedV648LeftFunctor T).map_id U

theorem selectedV651RightTransport {T U : SelectedV645Family F G}
    (e : T = U) (V : SelectedV645Family G H) :
    selectedV648WhiskerRight (eqToHom e) V =
      eqToHom (congrArg (fun W : SelectedV645Family F G => selectedV648Comp W V) e) := by
  subst U
  exact (selectedV648RightFunctor V).map_id T

/-- The genuine local Hom functor supplies both vertical composition laws. -/
def selectedV651Prelax :
    PrelaxFunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV650Object B) :=
  PrelaxFunctor.mkOfHomFunctors (fun X => ⟨X⟩)
    (fun X Y => selectedV647LocalizeFunctor (F := X) (G := Y))

/-- The mapId and mapComp isomorphisms are exactly the proved boundaries.
All structural laws use actual local operations and genuine localization. -/
def selectedV651Localization :
    Pseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV650Object B) where
  toPrelaxFunctor := selectedV651Prelax
  mapId X := eqToIso (selectedV648ConeOf_id X)
  mapComp f g := eqToIso (selectedV648ConeOf_comp f g)
  map₂_whisker_left := by
    intro X Y Z f g h m
    change selectedV647LocalizeHom (Pseudofunctor.StrongTrans.whiskerLeft f m) =
      eqToHom (selectedV648ConeOf_comp f g) ≫
        selectedV648WhiskerLeft (selectedV645ConeOf f) (selectedV647LocalizeHom m) ≫
        eqToHom (selectedV648ConeOf_comp f h).symm
    exact selectedV651Transport (selectedV648ConeOf_comp f g)
      (selectedV648ConeOf_comp f h) _ _ (selectedV648Localize_left f m)
  map₂_whisker_right := by
    intro X Y Z f g m h
    change selectedV647LocalizeHom (Pseudofunctor.StrongTrans.whiskerRight m h) =
      eqToHom (selectedV648ConeOf_comp f h) ≫
        selectedV648WhiskerRight (selectedV647LocalizeHom m) (selectedV645ConeOf h) ≫
        eqToHom (selectedV648ConeOf_comp g h).symm
    exact selectedV651Transport (selectedV648ConeOf_comp f h)
      (selectedV648ConeOf_comp g h) _ _ (selectedV648Localize_right m h)
  map₂_associator := by
    intro W X Y Z f g h
    change selectedV647LocalizeHom (Pseudofunctor.StrongTrans.associator f g h).hom =
      eqToHom (selectedV648ConeOf_comp (f ≫ g) h) ≫
        selectedV648WhiskerRight (eqToHom (selectedV648ConeOf_comp f g))
          (selectedV645ConeOf h) ≫
        (selectedV649Assoc (selectedV645ConeOf f) (selectedV645ConeOf g)
          (selectedV645ConeOf h)).hom ≫
        selectedV648WhiskerLeft (selectedV645ConeOf f)
          (eqToHom (selectedV648ConeOf_comp g h).symm) ≫
        eqToHom (selectedV648ConeOf_comp f (g ≫ h)).symm
    calc
      _ = eqToHom (selectedV649AssocLeftBoundary f g h) ≫
          (selectedV649Assoc (selectedV645ConeOf f) (selectedV645ConeOf g)
            (selectedV645ConeOf h)).hom ≫
          eqToHom (selectedV649AssocRightBoundary f g h).symm :=
        selectedV651Transport (selectedV649AssocLeftBoundary f g h)
          (selectedV649AssocRightBoundary f g h) _ _
          (selectedV649Localize_assoc_hom f g h)
      _ = _ := by
        rw [selectedV651RightTransport, selectedV651LeftTransport]
        simp only [Category.assoc, eqToHom_trans, eqToHom_trans_assoc]
  map₂_left_unitor := by
    intro X Y f
    change selectedV647LocalizeHom (Pseudofunctor.StrongTrans.leftUnitor f).hom =
      eqToHom (selectedV648ConeOf_comp (Pseudofunctor.StrongTrans.id X) f) ≫
        selectedV648WhiskerRight (eqToHom (selectedV648ConeOf_id X))
          (selectedV645ConeOf f) ≫ (selectedV649Left (selectedV645ConeOf f)).hom
    calc
      _ = eqToHom (selectedV649LeftBoundary f) ≫
          (selectedV649Left (selectedV645ConeOf f)).hom := by
        simpa only [eqToHom_refl, Category.comp_id] using
          (selectedV651Transport (selectedV649LeftBoundary f) rfl _ _
            (selectedV649Localize_left_hom f))
      _ = _ := by
        rw [selectedV651RightTransport]
        simp only [Category.assoc, eqToHom_trans_assoc]
  map₂_right_unitor := by
    intro X Y f
    change selectedV647LocalizeHom (Pseudofunctor.StrongTrans.rightUnitor f).hom =
      eqToHom (selectedV648ConeOf_comp f (Pseudofunctor.StrongTrans.id Y)) ≫
        selectedV648WhiskerLeft (selectedV645ConeOf f)
          (eqToHom (selectedV648ConeOf_id Y)) ≫ (selectedV649Right (selectedV645ConeOf f)).hom
    calc
      _ = eqToHom (selectedV649RightBoundary f) ≫
          (selectedV649Right (selectedV645ConeOf f)).hom := by
        simpa only [eqToHom_refl, Category.comp_id] using
          (selectedV651Transport (selectedV649RightBoundary f) rfl _ _
            (selectedV649Localize_right_hom f))
      _ = _ := by
        rw [selectedV651LeftTransport]
        simp only [Category.assoc, eqToHom_trans_assoc]

theorem selectedV651HomFunctor (X Y : Pseudofunctor B SelectedV626GlobalObject) :
    (selectedV651Localization (B := B)).mapFunctor X Y =
      (selectedV650HomEquivalence (⟨X⟩ : SelectedV650Object B)
        (⟨Y⟩ : SelectedV650Object B)).functor := by
  rfl

theorem selectedV651ObjectSurjective :
    Function.Surjective (selectedV651Localization (B := B)).obj := by
  intro X
  exact ⟨X.diagram, by cases X; rfl⟩

#print axioms selectedV651Transport
#print axioms selectedV651LeftTransport
#print axioms selectedV651RightTransport
#print axioms selectedV651Prelax
#print axioms selectedV651Localization
#print axioms selectedV651HomFunctor
#print axioms selectedV651ObjectSurjective
end
end KUOS.Architecture.QiC60SharedEdgeV651
