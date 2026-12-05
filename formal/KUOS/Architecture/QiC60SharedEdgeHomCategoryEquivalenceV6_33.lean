import KUOS.Architecture.QiC60SharedEdgeModificationDescentV6_32
import Mathlib.CategoryTheory.Equivalence

/-!
Qi v6.33 R1 candidate: fixed-endpoint Hom-category equivalence for the
genuine C60 incidence diagram. Construct the category of compatible
actual local strong transformations and actual local modifications
before constructing its localization functor. Do not transport the
category structure from the global category. Retain dependent boundaries
in compatibility of local modifications. No weak-cone bilimit,
bicategory-level equivalence or higher strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV633
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV632
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v'

/-- Transport identities along equality of genuine boundary objects. -/
theorem selectedV633Id_heq {C : Type u'} [Category.{v'} C]
    {X Y : C} (h : X = Y) : HEq (𝟙 X) (𝟙 Y) := by
  subst Y
  rfl

/-- Composition respects heterogeneous equality only with all three
boundary objects identified. -/
theorem selectedV633Comp_heq {C : Type u'} [Category.{v'} C]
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
variable {F G : StrictPseudofunctor B SelectedV626GlobalObject}

/-- A genuine local arrow has actual mathlib modifications at every
original site, with heterogeneous coordinate compatibility. Its source
and target may be arbitrary compatible strong transformation families. -/
structure SelectedV633Hom (T U : SelectedV631Family F G) where
  leg : (s : Site) → Pseudofunctor.StrongTrans.Modification (T.leg s) (U.leg s)
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    HEq ((leg s).app a (selectedV623Include h q)) ((leg t).app a q)

theorem selectedV633Hom_ext {T U : SelectedV631Family F G}
    {m n : SelectedV633Hom T U} (h : ∀ s : Site, m.leg s = n.leg s) : m = n := by
  cases m with
  | mk m hm =>
    cases n with
    | mk n hn =>
      change ∀ s : Site, m s = n s at h
      have H : m = n := funext h
      subst n
      rfl

/-- Identity is constructed locally, using actual modification identities. -/
def selectedV633Id (T : SelectedV631Family F G) : SelectedV633Hom T T where
  leg s := Pseudofunctor.StrongTrans.Modification.id (T.leg s)
  app_compat := by
    intro s t h a q
    exact selectedV633Id_heq (congrFun (T.app_compat h a) q)

/-- Composition is actual vertical composition at each site, with
the original source, middle and target compatibility witnesses. -/
def selectedV633Comp {T U V : SelectedV631Family F G}
    (m : SelectedV633Hom T U) (n : SelectedV633Hom U V) : SelectedV633Hom T V where
  leg s := Pseudofunctor.StrongTrans.Modification.vcomp (m.leg s) (n.leg s)
  app_compat := by
    intro s t h a q
    exact selectedV633Comp_heq
      (congrFun (T.app_compat h a) q)
      (congrFun (U.app_compat h a) q)
      (congrFun (V.app_compat h a) q)
      (m.app_compat h a q) (n.app_compat h a q)

/-- Intrinsic category structure on compatible genuine local families.
The category laws are proved componentwise, not assumed from descent. -/
instance selectedV633Category : Category (SelectedV631Family F G) where
  Hom := SelectedV633Hom
  id := selectedV633Id
  comp := selectedV633Comp
  id_comp := by
    intro T U m
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.id_comp _
  comp_id := by
    intro T U m
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.comp_id _
  assoc := by
    intro T U V W m n k
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.assoc _ _ _

/-- Expose the actual mathlib Hom-category instance at the fixed strict
pseudofunctor endpoints, without reconstructing its category structure. -/
instance selectedV633GlobalHomCategory :
    Category (Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :=
  Pseudofunctor.StrongTrans.homCategory (F := F.toPseudofunctor) (G := G.toPseudofunctor)

/-- Expose the same actual mathlib instance at each genuine site. -/
instance selectedV633SiteHomCategory (s : Site) :
    Category (SelectedV631Leg F G s) :=
  Pseudofunctor.StrongTrans.homCategory
    (F := (F.comp (selectedV627StrictProject s)).toPseudofunctor)
    (G := (G.comp (selectedV627StrictProject s)).toPseudofunctor)

/-- Evaluation is a functor to the actual local Hom-category. -/
def selectedV633Evaluation (s : Site) :
    SelectedV631Family F G ⥤ SelectedV631Leg F G s where
  obj T := T.leg s
  map m := ⟨m.leg s⟩
  map_id T := rfl
  map_comp m n := rfl

/-- The v6.32 fixed-endpoint local family is precisely a local arrow
between localized global objects, not an independently assumed axiom. -/
def selectedV633FixedHomEquiv
    (η θ : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    SelectedV633Hom (selectedV631ConeOf η) (selectedV631ConeOf θ) ≃
      SelectedV632Family η θ where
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
    apply selectedV633Hom_ext
    intro s
    rfl
  right_inv m := by
    apply selectedV632Family_ext
    intro s
    rfl

/-- Genuine localization on morphisms, retaining all original sites. -/
def selectedV633LocalizeHom
    {η θ : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}
    (m : η ⟶ θ) :
    SelectedV633Hom (selectedV631ConeOf η) (selectedV631ConeOf θ) :=
  (selectedV633FixedHomEquiv η θ).symm (selectedV632ConeOf m.as)

/-- Actual mathlib Hom-category localization functor. -/
def selectedV633LocalizeFunctor :
    Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor ⥤
      SelectedV631Family F G where
  obj η := selectedV631ConeOf η
  map m := selectedV633LocalizeHom m
  map_id η := by
    apply selectedV633Hom_ext
    intro s
    exact selectedV632Localize_id η s
  map_comp m n := by
    apply selectedV633Hom_ext
    intro s
    exact selectedV632Localize_vcomp m.as n.as s

/-- Full faithfulness has an explicit preimage using the v6.32 lift. -/
def selectedV633FullyFaithful :
    (selectedV633LocalizeFunctor (F := F) (G := G)).FullyFaithful where
  preimage {η θ} m := ⟨selectedV632Lift ((selectedV633FixedHomEquiv η θ) m)⟩
  map_preimage {η θ} m := by
    apply selectedV633Hom_ext
    intro s
    exact selectedV632Lift_fac ((selectedV633FixedHomEquiv η θ) m) s
  preimage_map {η θ} m := by
    apply Pseudofunctor.StrongTrans.Hom.ext
    exact selectedV632LiftConeOf m.as

/-- In fact the localization functor is surjective on objects by v6.31. -/
theorem selectedV633ObjectSurjective :
    Function.Surjective (selectedV633LocalizeFunctor (F := F) (G := G)).obj := by
  intro T
  exact ⟨selectedV631Lift T, selectedV631ConeOfLift T⟩

/-- Full faithfulness and essential surjectivity assemble the actual
category equivalence with the genuine localization as forward functor. -/
def selectedV633HomCategoryEquivalence :
    Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor ≌
      SelectedV631Family F G := by
  let L := selectedV633LocalizeFunctor (F := F) (G := G)
  let ff := selectedV633FullyFaithful (F := F) (G := G)
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨fun T => ⟨selectedV631Lift T, ⟨eqToIso (selectedV631ConeOfLift T)⟩⟩⟩ }
  exact L.asEquivalence

theorem selectedV633Equivalence_functor :
    (selectedV633HomCategoryEquivalence (F := F) (G := G)).functor =
      selectedV633LocalizeFunctor (F := F) (G := G) := by
  rfl

end Descent

#print axioms selectedV633Id_heq
#print axioms selectedV633Comp_heq
#print axioms SelectedV633Hom
#print axioms selectedV633Hom_ext
#print axioms selectedV633Id
#print axioms selectedV633Comp
#print axioms selectedV633Category
#print axioms selectedV633GlobalHomCategory
#print axioms selectedV633SiteHomCategory
#print axioms selectedV633Evaluation
#print axioms selectedV633FixedHomEquiv
#print axioms selectedV633LocalizeHom
#print axioms selectedV633LocalizeFunctor
#print axioms selectedV633FullyFaithful
#print axioms selectedV633ObjectSurjective
#print axioms selectedV633HomCategoryEquivalence
#print axioms selectedV633Equivalence_functor
end
end KUOS.Architecture.QiC60SharedEdgeV633
