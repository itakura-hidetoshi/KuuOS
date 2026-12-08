import KUOS.Architecture.QiC60SharedEdgeNonStrictLocalizationV6_51
import KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37

/-!
Qi v6.52 R1: exact inverse pseudofunctor candidate for the two genuine
NON-STRICT bicategories of v6.50/v6.51. The object type still retains
global endpoints; this does not construct arbitrary weak local objects.
Strictness concerns only comparison isomorphisms of the functors,
not a Strict instance on either bicategory. Reuse v6.37's verified
heterogeneous transport and prelax extensionality with the certified
v6.45-v6.49 non-strict descent equations.
No weak bilimit, hyperdescent or strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV652
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV636
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open KUOS.Architecture.QiC60SharedEdgeV648
open KUOS.Architecture.QiC60SharedEdgeV649
open KUOS.Architecture.QiC60SharedEdgeV650
open KUOS.Architecture.QiC60SharedEdgeV651
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G H I : Pseudofunctor B SelectedV626GlobalObject}

/-- The forward strict pseudofunctor retains v6.51's actual bundled
pseudofunctor, whose comparison isomorphisms are already eqToIso. -/
def selectedV652Localization :
    StrictPseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV650Object B) where
  toStrictlyUnitaryPseudofunctor :=
    { toPseudofunctor := selectedV651Localization
      map_id := fun a => selectedV648ConeOf_id a
      mapId_eq_eqToIso := by intro a; rfl }
  map_comp := fun f g => selectedV648ConeOf_comp f g
  mapComp_eq_eqToIso := by intro a b c f g; rfl

theorem selectedV652Localization_underlying :
    (selectedV652Localization (B := B)).toPseudofunctor =
      selectedV651Localization (B := B) := by
  rfl

/-- The exact inverse on local modifications. The preimage is the
certified v6.46 lift, after transport along the v6.45 inverse identities. -/
def selectedV652LiftHom {T U : SelectedV645Family F G} (m : T ⟶ U) :
    selectedV645Lift T ⟶ selectedV645Lift U :=
  (selectedV647FullyFaithful (F := F) (G := G)).preimage
    (eqToHom (selectedV645ConeOfLift T) ≫ m ≫ eqToHom (selectedV645ConeOfLift U).symm)

theorem selectedV652Localize_liftHom {T U : SelectedV645Family F G} (m : T ⟶ U) :
    HEq (selectedV647LocalizeHom (selectedV652LiftHom m)) m := by
  have e := (selectedV647FullyFaithful (F := F) (G := G)).map_preimage
    (eqToHom (selectedV645ConeOfLift T) ≫ m ≫ eqToHom (selectedV645ConeOfLift U).symm)
  exact (heq_of_eq e).trans
    (selectedV637Transport_heq (selectedV645ConeOfLift T) (selectedV645ConeOfLift U) m)

/-- Reflection of two-cell equality requires equality of both genuine
global boundaries; full faithfulness alone is not an untyped reflection. -/
theorem selectedV652Reflect
    {f g f' g' : Pseudofunctor.StrongTrans F G}
    (hf : f = f') (hg : g = g') {m : f ⟶ g} {n : f' ⟶ g'}
    (h : HEq (selectedV647LocalizeHom m) (selectedV647LocalizeHom n)) :
    HEq m n := by
  subst f'
  subst g'
  exact heq_of_eq ((selectedV647FullyFaithful (F := F) (G := G)).map_injective
    (eq_of_heq h))

theorem selectedV652Lift_localizeHom
    {f g : Pseudofunctor.StrongTrans F G} (m : f ⟶ g) :
    HEq (selectedV652LiftHom (selectedV647LocalizeHom m)) m := by
  exact selectedV652Reflect (selectedV645LiftConeOf f) (selectedV645LiftConeOf g)
    (selectedV652Localize_liftHom (selectedV647LocalizeHom m))

theorem selectedV652Lift_id (F : Pseudofunctor B SelectedV626GlobalObject) :
    selectedV645Lift (selectedV648Id F) = Pseudofunctor.StrongTrans.id F := by
  apply (selectedV645StrongEquiv (F := F) (G := F)).injective
  change selectedV645ConeOf (selectedV645Lift (selectedV648Id F)) =
    selectedV645ConeOf (Pseudofunctor.StrongTrans.id F)
  rw [selectedV645ConeOfLift, selectedV648ConeOf_id]

theorem selectedV652Lift_comp (T : SelectedV645Family F G) (U : SelectedV645Family G H) :
    selectedV645Lift (selectedV648Comp T U) =
      Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T) (selectedV645Lift U) := by
  apply (selectedV645StrongEquiv (F := F) (G := H)).injective
  change selectedV645ConeOf (selectedV645Lift (selectedV648Comp T U)) =
    selectedV645ConeOf (Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T) (selectedV645Lift U))
  simp only [selectedV645ConeOfLift, selectedV648ConeOf_comp]

theorem selectedV652LiftHom_id (T : SelectedV645Family F G) :
    selectedV652LiftHom (𝟙 T) = 𝟙 (selectedV645Lift T) := by
  apply eq_of_heq
  apply selectedV652Reflect rfl rfl
  have e := (selectedV647LocalizeFunctor (F := F) (G := G)).map_id (selectedV645Lift T)
  exact (selectedV652Localize_liftHom (𝟙 T)).trans
    ((heq_of_eq e).trans (selectedV647Id_heq (selectedV645ConeOfLift T))).symm

theorem selectedV652LiftHom_comp {T U V : SelectedV645Family F G}
    (m : T ⟶ U) (n : U ⟶ V) :
    selectedV652LiftHom (m ≫ n) = selectedV652LiftHom m ≫ selectedV652LiftHom n := by
  apply eq_of_heq
  apply selectedV652Reflect rfl rfl
  have e := (selectedV647LocalizeFunctor (F := F) (G := G)).map_comp
    (selectedV652LiftHom m) (selectedV652LiftHom n)
  exact (selectedV652Localize_liftHom (m ≫ n)).trans
    ((heq_of_eq e).trans (selectedV647Comp_heq
      (selectedV645ConeOfLift T) (selectedV645ConeOfLift U) (selectedV645ConeOfLift V)
      (selectedV652Localize_liftHom m) (selectedV652Localize_liftHom n))).symm

theorem selectedV652WhiskerLeft_heq
    {T T' : SelectedV645Family F G} {U V U' V' : SelectedV645Family G H}
    (ht : T = T') (hu : U = U') (hv : V = V')
    {m : U ⟶ V} {n : U' ⟶ V'} (hm : HEq m n) :
    HEq (selectedV648WhiskerLeft T m) (selectedV648WhiskerLeft T' n) := by
  subst T'
  subst U'
  subst V'
  have e : m = n := eq_of_heq hm
  subst n
  rfl

theorem selectedV652WhiskerRight_heq
    {T U T' U' : SelectedV645Family F G} {V V' : SelectedV645Family G H}
    (ht : T = T') (hu : U = U') (hv : V = V')
    {m : T ⟶ U} {n : T' ⟶ U'} (hm : HEq m n) :
    HEq (selectedV648WhiskerRight m V) (selectedV648WhiskerRight n V') := by
  subst T'
  subst U'
  subst V'
  have e : m = n := eq_of_heq hm
  subst n
  rfl

theorem selectedV652Left_heq {T U : SelectedV645Family F G} (h : T = U) :
    HEq (selectedV649Left T).hom (selectedV649Left U).hom := by
  subst U
  rfl

theorem selectedV652Right_heq {T U : SelectedV645Family F G} (h : T = U) :
    HEq (selectedV649Right T).hom (selectedV649Right U).hom := by
  subst U
  rfl

theorem selectedV652Assoc_heq
    {T T' : SelectedV645Family F G} {U U' : SelectedV645Family G H}
    {V V' : SelectedV645Family H I} (ht : T = T') (hu : U = U') (hv : V = V') :
    HEq (selectedV649Assoc T U V).hom (selectedV649Assoc T' U' V').hom := by
  subst T'
  subst U'
  subst V'
  rfl

theorem selectedV652LiftHom_left (T : SelectedV645Family F G)
    {U V : SelectedV645Family G H} (m : U ⟶ V) :
    HEq (selectedV652LiftHom (selectedV648WhiskerLeft T m))
      (Pseudofunctor.StrongTrans.whiskerLeft (selectedV645Lift T) (selectedV652LiftHom m)) := by
  apply selectedV652Reflect (selectedV652Lift_comp T U) (selectedV652Lift_comp T V)
  exact (selectedV652Localize_liftHom (selectedV648WhiskerLeft T m)).trans
    ((selectedV648Localize_left (selectedV645Lift T) (selectedV652LiftHom m)).trans
      (selectedV652WhiskerLeft_heq (selectedV645ConeOfLift T) (selectedV645ConeOfLift U)
        (selectedV645ConeOfLift V) (selectedV652Localize_liftHom m))).symm

theorem selectedV652LiftHom_right {T U : SelectedV645Family F G}
    (m : T ⟶ U) (V : SelectedV645Family G H) :
    HEq (selectedV652LiftHom (selectedV648WhiskerRight m V))
      (Pseudofunctor.StrongTrans.whiskerRight (selectedV652LiftHom m) (selectedV645Lift V)) := by
  apply selectedV652Reflect (selectedV652Lift_comp T V) (selectedV652Lift_comp U V)
  exact (selectedV652Localize_liftHom (selectedV648WhiskerRight m V)).trans
    ((selectedV648Localize_right (selectedV652LiftHom m) (selectedV645Lift V)).trans
      (selectedV652WhiskerRight_heq (selectedV645ConeOfLift T) (selectedV645ConeOfLift U)
        (selectedV645ConeOfLift V) (selectedV652Localize_liftHom m))).symm

theorem selectedV652LeftBoundary (T : SelectedV645Family F G) :
    selectedV645Lift (selectedV648Comp (selectedV648Id F) T) =
      Pseudofunctor.StrongTrans.vcomp (Pseudofunctor.StrongTrans.id F)
        (selectedV645Lift T) := by
  rw [selectedV652Lift_comp, selectedV652Lift_id]

theorem selectedV652RightBoundary (T : SelectedV645Family F G) :
    selectedV645Lift (selectedV648Comp T (selectedV648Id G)) =
      Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T)
        (Pseudofunctor.StrongTrans.id G) := by
  rw [selectedV652Lift_comp, selectedV652Lift_id]

theorem selectedV652AssocLeftBoundary (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I) :
    selectedV645Lift (selectedV648Comp (selectedV648Comp T U) V) =
      Pseudofunctor.StrongTrans.vcomp
        (Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T) (selectedV645Lift U))
        (selectedV645Lift V) := by
  simp only [selectedV652Lift_comp]

theorem selectedV652AssocRightBoundary (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I) :
    selectedV645Lift (selectedV648Comp T (selectedV648Comp U V)) =
      Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T)
        (Pseudofunctor.StrongTrans.vcomp (selectedV645Lift U) (selectedV645Lift V)) := by
  simp only [selectedV652Lift_comp]

theorem selectedV652LiftHom_left_unitor (T : SelectedV645Family F G) :
    HEq (selectedV652LiftHom (selectedV649Left T).hom)
      (Pseudofunctor.StrongTrans.leftUnitor (selectedV645Lift T)).hom := by
  apply selectedV652Reflect (selectedV652LeftBoundary T) rfl
  exact (selectedV652Localize_liftHom (selectedV649Left T).hom).trans
    ((selectedV649Localize_left_hom (selectedV645Lift T)).trans
      (selectedV652Left_heq (selectedV645ConeOfLift T))).symm

theorem selectedV652LiftHom_right_unitor (T : SelectedV645Family F G) :
    HEq (selectedV652LiftHom (selectedV649Right T).hom)
      (Pseudofunctor.StrongTrans.rightUnitor (selectedV645Lift T)).hom := by
  apply selectedV652Reflect (selectedV652RightBoundary T) rfl
  exact (selectedV652Localize_liftHom (selectedV649Right T).hom).trans
    ((selectedV649Localize_right_hom (selectedV645Lift T)).trans
      (selectedV652Right_heq (selectedV645ConeOfLift T))).symm

theorem selectedV652LiftHom_assoc (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I) :
    HEq (selectedV652LiftHom (selectedV649Assoc T U V).hom)
      (Pseudofunctor.StrongTrans.associator (selectedV645Lift T)
        (selectedV645Lift U) (selectedV645Lift V)).hom := by
  apply selectedV652Reflect (selectedV652AssocLeftBoundary T U V)
    (selectedV652AssocRightBoundary T U V)
  exact (selectedV652Localize_liftHom (selectedV649Assoc T U V).hom).trans
    ((selectedV649Localize_assoc_hom (selectedV645Lift T) (selectedV645Lift U)
      (selectedV645Lift V)).trans
      (selectedV652Assoc_heq (selectedV645ConeOfLift T) (selectedV645ConeOfLift U)
        (selectedV645ConeOfLift V))).symm

set_option backward.isDefEq.respectTransparency false in
/-- Bundle the inverse on actual compatible families as an actual strict
pseudofunctor. Every coherence comparison is supplied by boundary equality. -/
def selectedV652DescentCore :
    StrictPseudofunctorCore (SelectedV650Object B) (Pseudofunctor B SelectedV626GlobalObject) where
  obj a := a.diagram
  map {a b} T := selectedV645Lift (F := a.diagram) (G := b.diagram) T
  map₂ {a b} {_ _} m := selectedV652LiftHom (F := a.diagram) (G := b.diagram) m
  map₂_id := by
    intro a b T
    exact selectedV652LiftHom_id T
  map₂_comp := by
    intro a b T U V m n
    exact selectedV652LiftHom_comp m n
  map_id a := selectedV652Lift_id a.diagram
  map_comp {a b c} T U := selectedV652Lift_comp (F := a.diagram) (G := b.diagram) (H := c.diagram) T U
  map₂_whisker_left := by
    intro a b c T U V m
    exact selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.diagram c.diagram)
      (selectedV652Lift_comp T U) (selectedV652Lift_comp T V) (selectedV652LiftHom_left T m)
  map₂_whisker_right := by
    intro a b c T U m V
    exact selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.diagram c.diagram)
      (selectedV652Lift_comp T V) (selectedV652Lift_comp U V) (selectedV652LiftHom_right m V)
  map₂_left_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.diagram b.diagram)
        (selectedV652LeftBoundary T) rfl (selectedV652LiftHom_left_unitor T))
  map₂_right_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.diagram b.diagram)
        (selectedV652RightBoundary T) rfl (selectedV652LiftHom_right_unitor T))
  map₂_associator := by
    intro a b c d T U V
    exact selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.diagram d.diagram)
      (selectedV652AssocLeftBoundary T U V) (selectedV652AssocRightBoundary T U V)
      (selectedV652LiftHom_assoc T U V)

def selectedV652Descent :
    StrictPseudofunctor (SelectedV650Object B) (Pseudofunctor B SelectedV626GlobalObject) :=
  StrictPseudofunctor.mk' (selectedV652DescentCore (B := B))

set_option backward.isDefEq.respectTransparency false in
/-- Exact inverse laws retain both dependent levels of maps. -/
theorem selectedV652Localization_comp_descent :
    (selectedV652Localization (B := B)).comp (selectedV652Descent (B := B)) =
      StrictPseudofunctor.id (Pseudofunctor B SelectedV626GlobalObject) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · rfl
  · intro a b f
    exact heq_of_eq (selectedV645LiftConeOf f)
  · intro a b f g m
    exact selectedV652Lift_localizeHom m

set_option backward.isDefEq.respectTransparency false in
theorem selectedV652Descent_comp_localization :
    (selectedV652Descent (B := B)).comp (selectedV652Localization (B := B)) =
      StrictPseudofunctor.id (SelectedV650Object B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext a
    cases a
    rfl
  · intro a b T
    exact heq_of_eq (selectedV645ConeOfLift T)
  · intro a b T U m
    exact selectedV652Localize_liftHom m

/-- Actual inverse-pseudofunctor data on the intrinsic non-strict
fixed-global-endpoint bicategory. The forward map is the certified v6.51
localization, and both composites are identities, not just Hom equivalences. -/
structure SelectedV652NonStrictIsomorphism (B : Type u) [Bicategory.{w,v} B] where
  forward : StrictPseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV650Object B)
  inverse : StrictPseudofunctor (SelectedV650Object B) (Pseudofunctor B SelectedV626GlobalObject)
  forward_underlying : forward.toPseudofunctor = selectedV651Localization
  forward_inverse : forward.comp inverse = StrictPseudofunctor.id (Pseudofunctor B SelectedV626GlobalObject)
  inverse_forward : inverse.comp forward = StrictPseudofunctor.id (SelectedV650Object B)

def selectedV652NonStrictIsomorphism : SelectedV652NonStrictIsomorphism B where
  forward := selectedV652Localization
  inverse := selectedV652Descent
  forward_underlying := selectedV652Localization_underlying
  forward_inverse := selectedV652Localization_comp_descent
  inverse_forward := selectedV652Descent_comp_localization

end Descent
#print axioms selectedV652Localization
#print axioms selectedV652Localization_underlying
#print axioms selectedV652LiftHom
#print axioms selectedV652Localize_liftHom
#print axioms selectedV652Reflect
#print axioms selectedV652Lift_localizeHom
#print axioms selectedV652Lift_id
#print axioms selectedV652Lift_comp
#print axioms selectedV652LiftHom_id
#print axioms selectedV652LiftHom_comp
#print axioms selectedV652WhiskerLeft_heq
#print axioms selectedV652WhiskerRight_heq
#print axioms selectedV652Left_heq
#print axioms selectedV652Right_heq
#print axioms selectedV652Assoc_heq
#print axioms selectedV652LiftHom_left
#print axioms selectedV652LiftHom_right
#print axioms selectedV652LeftBoundary
#print axioms selectedV652RightBoundary
#print axioms selectedV652AssocLeftBoundary
#print axioms selectedV652AssocRightBoundary
#print axioms selectedV652LiftHom_left_unitor
#print axioms selectedV652LiftHom_right_unitor
#print axioms selectedV652LiftHom_assoc
#print axioms selectedV652DescentCore
#print axioms selectedV652Descent
#print axioms selectedV652Localization_comp_descent
#print axioms selectedV652Descent_comp_localization
#print axioms SelectedV652NonStrictIsomorphism
#print axioms selectedV652NonStrictIsomorphism
end
end KUOS.Architecture.QiC60SharedEdgeV652
