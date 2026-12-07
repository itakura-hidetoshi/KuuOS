import KUOS.Architecture.QiC60SharedEdgeNonStrictModificationDescentV6_46
import Mathlib.CategoryTheory.Equivalence

/-!
Qi v6.47 R1 candidate: arbitrary non-strict fixed-global-endpoint Hom-category equivalence for the
genuine C60 incidence diagram. Construct the category of compatible
actual local strong transformations and actual local modifications
before constructing its localization functor. Do not transport the
category structure from the global category. Retain dependent boundaries
in compatibility of local modifications. No weak-cone bilimit,
bicategory-level equivalence or higher strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV647
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV646
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v'

/-- Transport identities along equality of genuine boundary objects. -/
theorem selectedV647Id_heq {C : Type u'} [Category.{v'} C]
    {X Y : C} (h : X = Y) : HEq (𝟙 X) (𝟙 Y) := by
  subst Y
  rfl

/-- Composition respects heterogeneous equality only with all three
boundary objects identified. -/
theorem selectedV647Comp_heq {C : Type u'} [Category.{v'} C]
    {X Y Z X' Y' Z' : C} (hx : X = X') (hy : Y = Y') (hz : Z = Z')
    {f : X ⟶ Y} {g : Y ⟶ Z} {f' : X' ⟶ Y'} {g' : Y' ⟶ Z'}
    (hf : HEq f f') (hg : HEq g g') :
    HEq (f ≫ g) (f' ≫ g') := by
  subst X'
  subst Y'
  subst Z'
  have Hf : f = f' := eq_of_heq hf
  have Hg : g = g' := eq_of_heq hg
  subst f'
  subst g'
  rfl

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G : Pseudofunctor B SelectedV626GlobalObject}

/-- A genuine local arrow has actual mathlib modifications at every
original site, with heterogeneous coordinate compatibility. Its source
and target may be arbitrary compatible strong transformation families. -/
structure SelectedV647Hom (T U : SelectedV645Family F G) where
  leg : (s : Site) → Pseudofunctor.StrongTrans.Modification (T.leg s) (U.leg s)
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    HEq ((leg s).app a (selectedV623Include h q)) ((leg t).app a q)

theorem selectedV647Hom_ext {T U : SelectedV645Family F G}
    {m n : SelectedV647Hom T U} (h : ∀ s : Site, m.leg s = n.leg s) : m = n := by
  cases m with
  | mk m hm =>
    cases n with
    | mk n hn =>
      change ∀ s : Site, m s = n s at h
      have H : m = n := funext h
      subst n
      rfl

/-- Identity is constructed locally, using actual modification identities. -/
def selectedV647Id (T : SelectedV645Family F G) : SelectedV647Hom T T where
  leg s := Pseudofunctor.StrongTrans.Modification.id (T.leg s)
  app_compat := by
    intro s t h a q
    exact selectedV647Id_heq (congrFun (T.app_compat h a) q)

/-- Composition is actual vertical composition at each site, with
the original source, middle and target compatibility witnesses. -/
def selectedV647Comp {T U V : SelectedV645Family F G}
    (m : SelectedV647Hom T U) (n : SelectedV647Hom U V) : SelectedV647Hom T V where
  leg s := Pseudofunctor.StrongTrans.Modification.vcomp (m.leg s) (n.leg s)
  app_compat := by
    intro s t h a q
    exact selectedV647Comp_heq
      (congrFun (T.app_compat h a) q)
      (congrFun (U.app_compat h a) q)
      (congrFun (V.app_compat h a) q)
      (m.app_compat h a q) (n.app_compat h a q)

/-- Intrinsic category structure on compatible genuine local families.
The category laws are proved componentwise, not assumed from descent. -/
instance selectedV647Category : Category (SelectedV645Family F G) where
  Hom := SelectedV647Hom
  id := selectedV647Id
  comp := selectedV647Comp
  id_comp := by
    intro T U m
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.id_comp _
  comp_id := by
    intro T U m
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.comp_id _
  assoc := by
    intro T U V W m n k
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.assoc _ _ _

/-- Expose the actual mathlib Hom-category instance at the fixed arbitrary
pseudofunctor endpoints, without reconstructing its category structure. -/
instance selectedV647GlobalHomCategory :
    Category (Pseudofunctor.StrongTrans F G) :=
  Pseudofunctor.StrongTrans.homCategory (F := F) (G := G)

/-- Expose the same actual mathlib instance at each genuine site. -/
instance selectedV647SiteHomCategory (s : Site) :
    Category (SelectedV645Leg F G s) :=
  Pseudofunctor.StrongTrans.homCategory
    (F := (F.comp (selectedV627StrictProject s).toPseudofunctor))
    (G := (G.comp (selectedV627StrictProject s).toPseudofunctor))

/-- Evaluation is a functor to the actual local Hom-category. -/
def selectedV647Evaluation (s : Site) :
    SelectedV645Family F G ⥤ SelectedV645Leg F G s where
  obj T := T.leg s
  map m := ⟨m.leg s⟩
  map_id _ := rfl
  map_comp _ _ := rfl

/-- The v6.46 fixed-endpoint local family is precisely a local arrow
between localized global objects, not an independently assumed axiom. -/
def selectedV647FixedHomEquiv
    (η θ : Pseudofunctor.StrongTrans F G) :
    SelectedV647Hom (selectedV645ConeOf η) (selectedV645ConeOf θ) ≃
      SelectedV646Family η θ where
  toFun m :=
    { leg := m.leg
      app_compat := by
        intro s t h a q
        exact eq_of_heq (m.app_compat h a q) }
  invFun m :=
    { leg := m.leg
      app_compat := by
        intro s t h a q
        exact heq_of_eq (m.app_compat h a q) }
  left_inv m := by
    apply selectedV647Hom_ext
    intro s
    rfl
  right_inv m := by
    apply selectedV646Family_ext
    intro s
    rfl

/-- Genuine localization on morphisms, retaining all original sites. -/
def selectedV647LocalizeHom
    {η θ : Pseudofunctor.StrongTrans F G}
    (m : η ⟶ θ) :
    SelectedV647Hom (selectedV645ConeOf η) (selectedV645ConeOf θ) :=
  (selectedV647FixedHomEquiv η θ).symm (selectedV646ConeOf m.as)

/-- Actual mathlib Hom-category localization functor. -/
def selectedV647LocalizeFunctor :
    Pseudofunctor.StrongTrans F G ⥤
      SelectedV645Family F G where
  obj η := selectedV645ConeOf η
  map m := selectedV647LocalizeHom m
  map_id η := by
    apply selectedV647Hom_ext
    intro s
    exact selectedV646Localize_id η s
  map_comp m n := by
    apply selectedV647Hom_ext
    intro s
    exact selectedV646Localize_vcomp m.as n.as s

/-- Full faithfulness has an explicit preimage using the v6.46 lift. -/
def selectedV647FullyFaithful :
    (selectedV647LocalizeFunctor (F := F) (G := G)).FullyFaithful where
  preimage {η θ} m := ⟨selectedV646Lift ((selectedV647FixedHomEquiv η θ) m)⟩
  map_preimage {η θ} m := by
    apply selectedV647Hom_ext
    intro s
    exact selectedV646Lift_fac ((selectedV647FixedHomEquiv η θ) m) s
  preimage_map {η θ} m := by
    apply Pseudofunctor.StrongTrans.Hom.ext
    exact selectedV646LiftConeOf m.as

/-- In fact the localization functor is surjective on objects by v6.45. -/
theorem selectedV647ObjectSurjective :
    Function.Surjective (selectedV647LocalizeFunctor (F := F) (G := G)).obj := by
  intro T
  exact ⟨selectedV645Lift T, selectedV645ConeOfLift T⟩

/-- Full faithfulness and essential surjectivity assemble the actual
category equivalence with the genuine localization as forward functor. -/
def selectedV647HomCategoryEquivalence :
    Pseudofunctor.StrongTrans F G ≌
      SelectedV645Family F G := by
  let L := selectedV647LocalizeFunctor (F := F) (G := G)
  let ff := selectedV647FullyFaithful (F := F) (G := G)
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨fun T => ⟨selectedV645Lift T, ⟨eqToIso (selectedV645ConeOfLift T)⟩⟩⟩ }
  exact L.asEquivalence

theorem selectedV647Equivalence_functor :
    (selectedV647HomCategoryEquivalence (F := F) (G := G)).functor =
      selectedV647LocalizeFunctor (F := F) (G := G) := by
  rfl

end Descent

#print axioms selectedV647Id_heq
#print axioms selectedV647Comp_heq
#print axioms SelectedV647Hom
#print axioms selectedV647Hom_ext
#print axioms selectedV647Id
#print axioms selectedV647Comp
#print axioms selectedV647Category
#print axioms selectedV647GlobalHomCategory
#print axioms selectedV647SiteHomCategory
#print axioms selectedV647Evaluation
#print axioms selectedV647FixedHomEquiv
#print axioms selectedV647LocalizeHom
#print axioms selectedV647LocalizeFunctor
#print axioms selectedV647FullyFaithful
#print axioms selectedV647ObjectSurjective
#print axioms selectedV647HomCategoryEquivalence
#print axioms selectedV647Equivalence_functor
end
end KUOS.Architecture.QiC60SharedEdgeV647
