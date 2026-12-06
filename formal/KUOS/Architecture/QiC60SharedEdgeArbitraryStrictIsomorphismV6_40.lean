import KUOS.Architecture.QiC60SharedEdgeArbitraryEndpointHomDescentV6_39

/-!
Qi v6.40 R1: strict bicategory isomorphism for arbitrary genuine strict
compatible cones. First identify the fixed-endpoint local bicategory with
the intrinsic arbitrary-cone bicategory by exact endpoint transport.
Then compose with the certified v6.37 strict isomorphism. No weak cones,
bilimit, strictification, or higher hyperdescent is asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV640
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV628
open KUOS.Architecture.QiC60SharedEdgeV629
open KUOS.Architecture.QiC60SharedEdgeV630
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV633
open KUOS.Architecture.QiC60SharedEdgeV634
open KUOS.Architecture.QiC60SharedEdgeV635
open KUOS.Architecture.QiC60SharedEdgeV636
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV638
open KUOS.Architecture.QiC60SharedEdgeV639
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w
variable {B : Type u} [Bicategory.{w,v} B]

/-- The two actual one-cell boundaries must agree before comparing the
site modifications. This is not untyped reflection. -/
theorem selectedV640LocalHom_heq {A D : SelectedV628StrictCone B}
    {T U T' U' : SelectedV638Family A D} (ht : T = T') (hu : U = U')
    {m : SelectedV638Hom T U} {n : SelectedV638Hom T' U'}
    (h : ∀ s : Site, HEq (m.leg s) (n.leg s)) : HEq m n := by
  subst T'
  subst U'
  exact heq_of_eq (selectedV638Hom_ext (fun s => eq_of_heq (h s)))

theorem selectedV640FixedHom_heq
    {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    {T U T' U' : SelectedV631Family F G} (ht : T = T') (hu : U = U')
    {m : SelectedV633Hom T U} {n : SelectedV633Hom T' U'}
    (h : ∀ s : Site, HEq (m.leg s) (n.leg s)) : HEq m n := by
  subst T'
  subst U'
  exact heq_of_eq (selectedV633Hom_ext (fun s => eq_of_heq (h s)))

section Expand
variable {F G H I : StrictPseudofunctor B SelectedV626GlobalObject}

/-- Expand a genuine fixed-endpoint modification without altering any
site component. The endpoint objects are now actual compatible cones. -/
def selectedV640ExpandHom {T U : SelectedV631Family F G}
    (m : SelectedV633Hom T U) :
    SelectedV638Hom (selectedV638FromFixed T) (selectedV638FromFixed U) :=
  ⟨m.leg, m.app_compat⟩

theorem selectedV640Expand_id (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    selectedV638FromFixed (selectedV634Id F) = selectedV638Id (selectedV628ConeOf F) := by
  apply selectedV638Family_ext
  intro s
  rfl

theorem selectedV640Expand_comp (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) :
    selectedV638FromFixed (selectedV634Comp T U) =
      selectedV638Comp (selectedV638FromFixed T) (selectedV638FromFixed U) := by
  apply selectedV638Family_ext
  intro s
  rfl

theorem selectedV640ExpandHom_id (T : SelectedV631Family F G) :
    selectedV640ExpandHom (selectedV633Id T) =
      selectedV638HomId (selectedV638FromFixed T) := by
  apply selectedV638Hom_ext
  intro s
  rfl

theorem selectedV640ExpandHom_comp {T U V : SelectedV631Family F G}
    (m : SelectedV633Hom T U) (n : SelectedV633Hom U V) :
    selectedV640ExpandHom (selectedV633Comp m n) =
      selectedV638HomComp (selectedV640ExpandHom m) (selectedV640ExpandHom n) := by
  apply selectedV638Hom_ext
  intro s
  rfl

theorem selectedV640ExpandHom_left (T : SelectedV631Family F G)
    {U V : SelectedV631Family G H} (m : SelectedV633Hom U V) :
    HEq (selectedV640ExpandHom (selectedV634WhiskerLeft T m))
      (selectedV638WhiskerLeft (selectedV638FromFixed T) (selectedV640ExpandHom m)) := by
  apply selectedV640LocalHom_heq (selectedV640Expand_comp T U) (selectedV640Expand_comp T V)
  intro s
  rfl

theorem selectedV640ExpandHom_right {T U : SelectedV631Family F G}
    (m : SelectedV633Hom T U) (V : SelectedV631Family G H) :
    HEq (selectedV640ExpandHom (selectedV634WhiskerRight m V))
      (selectedV638WhiskerRight (selectedV640ExpandHom m) (selectedV638FromFixed V)) := by
  apply selectedV640LocalHom_heq (selectedV640Expand_comp T V) (selectedV640Expand_comp U V)
  intro s
  rfl

theorem selectedV640ExpandLeftBoundary (T : SelectedV631Family F G) :
    selectedV638FromFixed (selectedV634Comp (selectedV634Id F) T) =
      selectedV638Comp (selectedV638Id (selectedV628ConeOf F)) (selectedV638FromFixed T) := by
  rw [selectedV640Expand_comp, selectedV640Expand_id]

theorem selectedV640ExpandRightBoundary (T : SelectedV631Family F G) :
    selectedV638FromFixed (selectedV634Comp T (selectedV634Id G)) =
      selectedV638Comp (selectedV638FromFixed T) (selectedV638Id (selectedV628ConeOf G)) := by
  rw [selectedV640Expand_comp, selectedV640Expand_id]

theorem selectedV640ExpandAssocLeftBoundary (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I) :
    selectedV638FromFixed (selectedV634Comp (selectedV634Comp T U) V) =
      selectedV638Comp (selectedV638Comp (selectedV638FromFixed T)
        (selectedV638FromFixed U)) (selectedV638FromFixed V) := by
  simp only [selectedV640Expand_comp]

theorem selectedV640ExpandAssocRightBoundary (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I) :
    selectedV638FromFixed (selectedV634Comp T (selectedV634Comp U V)) =
      selectedV638Comp (selectedV638FromFixed T)
        (selectedV638Comp (selectedV638FromFixed U) (selectedV638FromFixed V)) := by
  simp only [selectedV640Expand_comp]

theorem selectedV640ExpandHom_left_unitor (T : SelectedV631Family F G) :
    HEq (selectedV640ExpandHom (selectedV635Left T).hom)
      (selectedV638Left (selectedV638FromFixed T)).hom := by
  apply selectedV640LocalHom_heq (selectedV640ExpandLeftBoundary T) rfl
  intro s
  rfl

theorem selectedV640ExpandHom_right_unitor (T : SelectedV631Family F G) :
    HEq (selectedV640ExpandHom (selectedV635Right T).hom)
      (selectedV638Right (selectedV638FromFixed T)).hom := by
  apply selectedV640LocalHom_heq (selectedV640ExpandRightBoundary T) rfl
  intro s
  rfl

theorem selectedV640ExpandHom_assoc (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I) :
    HEq (selectedV640ExpandHom (selectedV635Assoc T U V).hom)
      (selectedV638Assoc (selectedV638FromFixed T) (selectedV638FromFixed U)
        (selectedV638FromFixed V)).hom := by
  apply selectedV640LocalHom_heq (selectedV640ExpandAssocLeftBoundary T U V)
    (selectedV640ExpandAssocRightBoundary T U V)
  intro s
  rfl

set_option backward.isDefEq.respectTransparency false in
def selectedV640ExpandCore :
    StrictPseudofunctorCore (SelectedV636Local B) (SelectedV628StrictCone B) where
  obj a := selectedV628ConeOf a.strict
  map {a b} T := selectedV638FromFixed (F := a.strict) (G := b.strict) T
  map₂ {a b} {_ _} m := selectedV640ExpandHom (F := a.strict) (G := b.strict) m
  map₂_id := by
    intro a b T
    exact selectedV640ExpandHom_id T
  map₂_comp := by
    intro a b T U V m n
    exact selectedV640ExpandHom_comp m n
  map_id a := selectedV640Expand_id a.strict
  map_comp {a b c} T U := selectedV640Expand_comp (F := a.strict) (G := b.strict) (H := c.strict) T U
  map₂_whisker_left := by
    intro a b c T U V m
    exact selectedV636Hom_transport
      (C := SelectedV638Family (selectedV628ConeOf a.strict) (selectedV628ConeOf c.strict))
      (selectedV640Expand_comp T U) (selectedV640Expand_comp T V)
      (selectedV640ExpandHom_left T m)
  map₂_whisker_right := by
    intro a b c T U m V
    exact selectedV636Hom_transport
      (C := SelectedV638Family (selectedV628ConeOf a.strict) (selectedV628ConeOf c.strict))
      (selectedV640Expand_comp T V) (selectedV640Expand_comp U V)
      (selectedV640ExpandHom_right m V)
  map₂_left_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV638Family (selectedV628ConeOf a.strict) (selectedV628ConeOf b.strict))
        (selectedV640ExpandLeftBoundary T) rfl (selectedV640ExpandHom_left_unitor T))
  map₂_right_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV638Family (selectedV628ConeOf a.strict) (selectedV628ConeOf b.strict))
        (selectedV640ExpandRightBoundary T) rfl (selectedV640ExpandHom_right_unitor T))
  map₂_associator := by
    intro a b c d T U V
    exact selectedV636Hom_transport
      (C := SelectedV638Family (selectedV628ConeOf a.strict) (selectedV628ConeOf d.strict))
      (selectedV640ExpandAssocLeftBoundary T U V)
      (selectedV640ExpandAssocRightBoundary T U V) (selectedV640ExpandHom_assoc T U V)

def selectedV640Expand : StrictPseudofunctor (SelectedV636Local B) (SelectedV628StrictCone B) :=
  StrictPseudofunctor.mk' (selectedV640ExpandCore (B := B))

end Expand

section Normalize
variable {A D E K : SelectedV628StrictCone B}
variable {F G H I : StrictPseudofunctor B SelectedV626GlobalObject}

/-- Normalize at arbitrary explicitly witnessed projected endpoints.
The canonical choice below is exactly the v6.39 normalization functor. -/
def selectedV640AtFunctor (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) :
    SelectedV638Family A D ⥤ SelectedV631Family F G :=
  selectedV639TransportFunctor h k ⋙ selectedV639ProjectedFunctor F G

theorem selectedV640At_id (h : A = selectedV628ConeOf F) :
    (selectedV640AtFunctor h h).obj (selectedV638Id A) = selectedV634Id F := by
  subst A
  apply selectedV631Family_ext
  intro s
  rfl

theorem selectedV640At_comp (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (l : E = selectedV628ConeOf H)
    (T : SelectedV638Family A D) (U : SelectedV638Family D E) :
    (selectedV640AtFunctor h l).obj (selectedV638Comp T U) =
      selectedV634Comp ((selectedV640AtFunctor h k).obj T)
        ((selectedV640AtFunctor k l).obj U) := by
  subst A
  subst D
  subst E
  apply selectedV631Family_ext
  intro s
  rfl

theorem selectedV640At_left (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (l : E = selectedV628ConeOf H)
    (T : SelectedV638Family A D) {U V : SelectedV638Family D E}
    (m : SelectedV638Hom U V) :
    HEq ((selectedV640AtFunctor h l).map (selectedV638WhiskerLeft T m))
      (selectedV634WhiskerLeft ((selectedV640AtFunctor h k).obj T)
        ((selectedV640AtFunctor k l).map m)) := by
  apply selectedV640FixedHom_heq (selectedV640At_comp h k l T U)
    (selectedV640At_comp h k l T V)
  intro s
  subst A
  subst D
  subst E
  rfl

theorem selectedV640At_right (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (l : E = selectedV628ConeOf H)
    {T U : SelectedV638Family A D} (m : SelectedV638Hom T U)
    (V : SelectedV638Family D E) :
    HEq ((selectedV640AtFunctor h l).map (selectedV638WhiskerRight m V))
      (selectedV634WhiskerRight ((selectedV640AtFunctor h k).map m)
        ((selectedV640AtFunctor k l).obj V)) := by
  apply selectedV640FixedHom_heq (selectedV640At_comp h k l T V)
    (selectedV640At_comp h k l U V)
  intro s
  subst A
  subst D
  subst E
  rfl

theorem selectedV640AtLeftBoundary (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (T : SelectedV638Family A D) :
    (selectedV640AtFunctor h k).obj (selectedV638Comp (selectedV638Id A) T) =
      selectedV634Comp (selectedV634Id F) ((selectedV640AtFunctor h k).obj T) := by
  rw [selectedV640At_comp h h k, selectedV640At_id]

theorem selectedV640AtRightBoundary (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (T : SelectedV638Family A D) :
    (selectedV640AtFunctor h k).obj (selectedV638Comp T (selectedV638Id D)) =
      selectedV634Comp ((selectedV640AtFunctor h k).obj T) (selectedV634Id G) := by
  rw [selectedV640At_comp h k k, selectedV640At_id]

theorem selectedV640AtAssocLeftBoundary (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (l : E = selectedV628ConeOf H)
    (j : K = selectedV628ConeOf I) (T : SelectedV638Family A D)
    (U : SelectedV638Family D E) (V : SelectedV638Family E K) :
    (selectedV640AtFunctor h j).obj (selectedV638Comp (selectedV638Comp T U) V) =
      selectedV634Comp (selectedV634Comp ((selectedV640AtFunctor h k).obj T)
        ((selectedV640AtFunctor k l).obj U)) ((selectedV640AtFunctor l j).obj V) := by
  rw [selectedV640At_comp h l j, selectedV640At_comp h k l]

theorem selectedV640AtAssocRightBoundary (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (l : E = selectedV628ConeOf H)
    (j : K = selectedV628ConeOf I) (T : SelectedV638Family A D)
    (U : SelectedV638Family D E) (V : SelectedV638Family E K) :
    (selectedV640AtFunctor h j).obj (selectedV638Comp T (selectedV638Comp U V)) =
      selectedV634Comp ((selectedV640AtFunctor h k).obj T)
        (selectedV634Comp ((selectedV640AtFunctor k l).obj U)
          ((selectedV640AtFunctor l j).obj V)) := by
  rw [selectedV640At_comp h k j, selectedV640At_comp k l j]

theorem selectedV640At_left_unitor (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (T : SelectedV638Family A D) :
    HEq ((selectedV640AtFunctor h k).map (selectedV638Left T).hom)
      (selectedV635Left ((selectedV640AtFunctor h k).obj T)).hom := by
  apply selectedV640FixedHom_heq (selectedV640AtLeftBoundary h k T) rfl
  intro s
  subst A
  subst D
  rfl

theorem selectedV640At_right_unitor (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (T : SelectedV638Family A D) :
    HEq ((selectedV640AtFunctor h k).map (selectedV638Right T).hom)
      (selectedV635Right ((selectedV640AtFunctor h k).obj T)).hom := by
  apply selectedV640FixedHom_heq (selectedV640AtRightBoundary h k T) rfl
  intro s
  subst A
  subst D
  rfl

theorem selectedV640At_assoc (h : A = selectedV628ConeOf F)
    (k : D = selectedV628ConeOf G) (l : E = selectedV628ConeOf H)
    (j : K = selectedV628ConeOf I) (T : SelectedV638Family A D)
    (U : SelectedV638Family D E) (V : SelectedV638Family E K) :
    HEq ((selectedV640AtFunctor h j).map (selectedV638Assoc T U V).hom)
      (selectedV635Assoc ((selectedV640AtFunctor h k).obj T)
        ((selectedV640AtFunctor k l).obj U) ((selectedV640AtFunctor l j).obj V)).hom := by
  apply selectedV640FixedHom_heq (selectedV640AtAssocLeftBoundary h k l j T U V)
    (selectedV640AtAssocRightBoundary h k l j T U V)
  intro s
  subst A
  subst D
  subst E
  subst K
  rfl

end Normalize

set_option backward.isDefEq.respectTransparency false in
def selectedV640NormalizeCore :
    StrictPseudofunctorCore (SelectedV628StrictCone B) (SelectedV636Local B) where
  obj A := ⟨selectedV629LiftStrict A⟩
  map {A D} T := (selectedV639NormalizeFunctor A D).obj T
  map₂ {A D} {_ _} m := (selectedV639NormalizeFunctor A D).map m
  map₂_id := by
    intro A D T
    exact (selectedV639NormalizeFunctor A D).map_id T
  map₂_comp := by
    intro A D T U V m n
    exact (selectedV639NormalizeFunctor A D).map_comp m n
  map_id A := selectedV640At_id (selectedV630ConeOfLift A).symm
  map_comp {A D E} T U := selectedV640At_comp
    (selectedV630ConeOfLift A).symm (selectedV630ConeOfLift D).symm
    (selectedV630ConeOfLift E).symm T U
  map₂_whisker_left := by
    intro A D E T U V m
    let h := (selectedV630ConeOfLift A).symm
    let k := (selectedV630ConeOfLift D).symm
    let l := (selectedV630ConeOfLift E).symm
    exact selectedV636Hom_transport
      (C := SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict E))
      (selectedV640At_comp h k l T U) (selectedV640At_comp h k l T V)
      (selectedV640At_left h k l T m)
  map₂_whisker_right := by
    intro A D E T U m V
    let h := (selectedV630ConeOfLift A).symm
    let k := (selectedV630ConeOfLift D).symm
    let l := (selectedV630ConeOfLift E).symm
    exact selectedV636Hom_transport
      (C := SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict E))
      (selectedV640At_comp h k l T V) (selectedV640At_comp h k l U V)
      (selectedV640At_right h k l m V)
  map₂_left_unitor := by
    intro A D T
    let h := (selectedV630ConeOfLift A).symm
    let k := (selectedV630ConeOfLift D).symm
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict D))
        (selectedV640AtLeftBoundary h k T) rfl (selectedV640At_left_unitor h k T))
  map₂_right_unitor := by
    intro A D T
    let h := (selectedV630ConeOfLift A).symm
    let k := (selectedV630ConeOfLift D).symm
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict D))
        (selectedV640AtRightBoundary h k T) rfl (selectedV640At_right_unitor h k T))
  map₂_associator := by
    intro A D E K T U V
    let h := (selectedV630ConeOfLift A).symm
    let k := (selectedV630ConeOfLift D).symm
    let l := (selectedV630ConeOfLift E).symm
    let j := (selectedV630ConeOfLift K).symm
    exact selectedV636Hom_transport
      (C := SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict K))
      (selectedV640AtAssocLeftBoundary h k l j T U V)
      (selectedV640AtAssocRightBoundary h k l j T U V) (selectedV640At_assoc h k l j T U V)

def selectedV640Normalize : StrictPseudofunctor (SelectedV628StrictCone B) (SelectedV636Local B) :=
  StrictPseudofunctor.mk' (selectedV640NormalizeCore (B := B))

/-- Exact inverse on arbitrary local endpoints, keeping all dependency
transports until the endpoint equations have been eliminated. -/
theorem selectedV640At_return {A D : SelectedV628StrictCone B}
    {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    (h : A = selectedV628ConeOf F) (k : D = selectedV628ConeOf G)
    (T : SelectedV638Family A D) :
    HEq (selectedV638FromFixed ((selectedV640AtFunctor h k).obj T)) T := by
  subst A
  subst D
  apply heq_of_eq
  apply selectedV638Family_ext
  intro s
  rfl

theorem selectedV640At_returnHom {A D : SelectedV628StrictCone B}
    {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    (h : A = selectedV628ConeOf F) (k : D = selectedV628ConeOf G)
    {T U : SelectedV638Family A D} (m : SelectedV638Hom T U) :
    HEq (selectedV640ExpandHom ((selectedV640AtFunctor h k).map m)) m := by
  subst A
  subst D
  apply selectedV640LocalHom_heq
    (eq_of_heq (selectedV640At_return rfl rfl T))
    (eq_of_heq (selectedV640At_return rfl rfl U))
  intro s
  rfl

/-- Exact inverse at the original fixed endpoints. The two strict
pseudofunctor endpoint equalities are essential here. -/
theorem selectedV640At_expand
    {F G F' G' : StrictPseudofunctor B SelectedV626GlobalObject}
    (eF : F = F') (eG : G = G')
    (h : selectedV628ConeOf F = selectedV628ConeOf F')
    (k : selectedV628ConeOf G = selectedV628ConeOf G')
    (T : SelectedV631Family F G) :
    HEq ((selectedV640AtFunctor h k).obj (selectedV638FromFixed T)) T := by
  subst F'
  subst G'
  apply heq_of_eq
  apply selectedV631Family_ext
  intro s
  rfl

theorem selectedV640At_expandHom
    {F G F' G' : StrictPseudofunctor B SelectedV626GlobalObject}
    (eF : F = F') (eG : G = G')
    (h : selectedV628ConeOf F = selectedV628ConeOf F')
    (k : selectedV628ConeOf G = selectedV628ConeOf G')
    {T U : SelectedV631Family F G} (m : SelectedV633Hom T U) :
    HEq ((selectedV640AtFunctor h k).map (selectedV640ExpandHom m)) m := by
  subst F'
  subst G'
  apply selectedV640FixedHom_heq
    (eq_of_heq (selectedV640At_expand rfl rfl rfl rfl T))
    (eq_of_heq (selectedV640At_expand rfl rfl rfl rfl U))
  intro s
  rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV640Normalize_comp_expand :
    (selectedV640Normalize (B := B)).comp (selectedV640Expand (B := B)) =
      StrictPseudofunctor.id (SelectedV628StrictCone B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext A
    exact selectedV630ConeOfLift A
  · intro A D T
    exact selectedV640At_return (selectedV630ConeOfLift A).symm
      (selectedV630ConeOfLift D).symm T
  · intro A D T U m
    exact selectedV640At_returnHom (selectedV630ConeOfLift A).symm
      (selectedV630ConeOfLift D).symm m

set_option backward.isDefEq.respectTransparency false in
theorem selectedV640Expand_comp_normalize :
    (selectedV640Expand (B := B)).comp (selectedV640Normalize (B := B)) =
      StrictPseudofunctor.id (SelectedV636Local B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext a
    cases a with
    | mk F => exact congrArg (fun X => (⟨X⟩ : SelectedV636Local B)) (selectedV629LiftConeOf F)
  · intro a b T
    exact selectedV640At_expand (selectedV629LiftConeOf a.strict).symm
      (selectedV629LiftConeOf b.strict).symm
      (selectedV630ConeOfLift (selectedV628ConeOf a.strict)).symm
      (selectedV630ConeOfLift (selectedV628ConeOf b.strict)).symm T
  · intro a b T U m
    exact selectedV640At_expandHom (selectedV629LiftConeOf a.strict).symm
      (selectedV629LiftConeOf b.strict).symm
      (selectedV630ConeOfLift (selectedV628ConeOf a.strict)).symm
      (selectedV630ConeOfLift (selectedV628ConeOf b.strict)).symm m

def selectedV640Localization :
    StrictPseudofunctor (SelectedV636Global B) (SelectedV628StrictCone B) :=
  (selectedV636Localization (B := B)).comp (selectedV640Expand (B := B))

def selectedV640Descent :
    StrictPseudofunctor (SelectedV628StrictCone B) (SelectedV636Global B) :=
  (selectedV640Normalize (B := B)).comp (selectedV637Lift (B := B))

theorem selectedV640Descent_obj (A : SelectedV628StrictCone B) :
    ((selectedV640Descent (B := B)).obj A).strict = selectedV629LiftStrict A := rfl

theorem selectedV640Descent_map {A D : SelectedV628StrictCone B}
    (T : A ⟶ D) :
    (selectedV640Descent (B := B)).map T = (selectedV639DescentFunctor A D).obj T := rfl

theorem selectedV640Descent_mapTwo {A D : SelectedV628StrictCone B}
    {T U : A ⟶ D} (m : T ⟶ U) :
    (selectedV640Descent (B := B)).map₂ m = (selectedV639DescentFunctor A D).map m := rfl

theorem selectedV640Localization_comp_descent :
    (selectedV640Localization (B := B)).comp (selectedV640Descent (B := B)) =
      StrictPseudofunctor.id (SelectedV636Global B) := by
  unfold selectedV640Localization selectedV640Descent
  rw [← selectedV630Strict_comp_assoc
    ((selectedV636Localization (B := B)).comp (selectedV640Expand (B := B)))
    (selectedV640Normalize (B := B)) (selectedV637Lift (B := B))]
  rw [selectedV630Strict_comp_assoc (selectedV636Localization (B := B))
    (selectedV640Expand (B := B)) (selectedV640Normalize (B := B))]
  rw [selectedV640Expand_comp_normalize, selectedV630Strict_comp_id,
    selectedV637Localization_comp_lift]

theorem selectedV640Descent_comp_localization :
    (selectedV640Descent (B := B)).comp (selectedV640Localization (B := B)) =
      StrictPseudofunctor.id (SelectedV628StrictCone B) := by
  unfold selectedV640Localization selectedV640Descent
  rw [← selectedV630Strict_comp_assoc
    ((selectedV640Normalize (B := B)).comp (selectedV637Lift (B := B)))
    (selectedV636Localization (B := B)) (selectedV640Expand (B := B))]
  rw [selectedV630Strict_comp_assoc (selectedV640Normalize (B := B))
    (selectedV637Lift (B := B)) (selectedV636Localization (B := B))]
  rw [selectedV637Lift_comp_localization, selectedV630Strict_comp_id,
    selectedV640Normalize_comp_expand]

/-- Exact strict inverse data for the intrinsic arbitrary-cone
bicategory and the actual global bicategory. -/
structure SelectedV640StrictIsomorphism (B : Type u) [Bicategory.{w,v} B] where
  forward : StrictPseudofunctor (SelectedV636Global B) (SelectedV628StrictCone B)
  inverse : StrictPseudofunctor (SelectedV628StrictCone B) (SelectedV636Global B)
  forward_inverse : forward.comp inverse = StrictPseudofunctor.id (SelectedV636Global B)
  inverse_forward : inverse.comp forward = StrictPseudofunctor.id (SelectedV628StrictCone B)

def selectedV640StrictIsomorphism : SelectedV640StrictIsomorphism B where
  forward := selectedV640Localization
  inverse := selectedV640Descent
  forward_inverse := selectedV640Localization_comp_descent
  inverse_forward := selectedV640Descent_comp_localization

#print axioms selectedV640LocalHom_heq
#print axioms selectedV640FixedHom_heq
#print axioms selectedV640ExpandHom
#print axioms selectedV640Expand_id
#print axioms selectedV640Expand_comp
#print axioms selectedV640ExpandHom_id
#print axioms selectedV640ExpandHom_comp
#print axioms selectedV640ExpandHom_left
#print axioms selectedV640ExpandHom_right
#print axioms selectedV640ExpandLeftBoundary
#print axioms selectedV640ExpandRightBoundary
#print axioms selectedV640ExpandAssocLeftBoundary
#print axioms selectedV640ExpandAssocRightBoundary
#print axioms selectedV640ExpandHom_left_unitor
#print axioms selectedV640ExpandHom_right_unitor
#print axioms selectedV640ExpandHom_assoc
#print axioms selectedV640ExpandCore
#print axioms selectedV640Expand
#print axioms selectedV640AtFunctor
#print axioms selectedV640At_id
#print axioms selectedV640At_comp
#print axioms selectedV640At_left
#print axioms selectedV640At_right
#print axioms selectedV640AtLeftBoundary
#print axioms selectedV640AtRightBoundary
#print axioms selectedV640AtAssocLeftBoundary
#print axioms selectedV640AtAssocRightBoundary
#print axioms selectedV640At_left_unitor
#print axioms selectedV640At_right_unitor
#print axioms selectedV640At_assoc
#print axioms selectedV640NormalizeCore
#print axioms selectedV640Normalize
#print axioms selectedV640At_return
#print axioms selectedV640At_returnHom
#print axioms selectedV640At_expand
#print axioms selectedV640At_expandHom
#print axioms selectedV640Normalize_comp_expand
#print axioms selectedV640Expand_comp_normalize
#print axioms selectedV640Localization
#print axioms selectedV640Descent
#print axioms selectedV640Descent_obj
#print axioms selectedV640Descent_map
#print axioms selectedV640Descent_mapTwo
#print axioms selectedV640Localization_comp_descent
#print axioms selectedV640Descent_comp_localization
#print axioms SelectedV640StrictIsomorphism
#print axioms selectedV640StrictIsomorphism
end
end KUOS.Architecture.QiC60SharedEdgeV640
