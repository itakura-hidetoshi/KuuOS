import KUOS.Architecture.QiC60SharedEdgeArbitraryStrictIsomorphismV6_40
import KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61

/-!
Qi v6.41 R1: genuine C60 strict-cone bicategorical naturality.
Use the actual v5.61 precomposition of strong transformations and
modifications and the intrinsic v6.38 operations. Prove strict
pseudofunctoriality and the localization/descent naturality squares
at arbitrary strict test-bicategory maps, with typed endpoint transport.
No weak-cone, non-strict-leg or bilimit claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV641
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
open KUOS.Architecture.QiC60SharedEdgeV636
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV638
open KUOS.Architecture.QiC60SharedEdgeV640
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uA vA wA uB vB wB uC vC wC uX vX wX
variable {A : Type uA} [Bicategory.{wA,vA} A]
variable {B : Type uB} [Bicategory.{wB,vB} B]
variable {C : Type uC} [Bicategory.{wC,vC} C]

/-- Explicitly retain the two pseudofunctor boundaries of a strong
transformation before reflecting equality of its components. -/
theorem selectedV641Strong_heq
    {F G F' G' : Pseudofunctor A C} (hF : F = F') (hG : G = G')
    {T : Pseudofunctor.StrongTrans F G}
    {U : Pseudofunctor.StrongTrans F' G'}
    (ha : ∀ a, HEq (T.app a) (U.app a))
    (hn : ∀ {a b : A} (f : a ⟶ b),
      HEq (T.naturality f).hom (U.naturality f).hom) : HEq T U := by
  subst F'
  subst G'
  apply heq_of_eq
  apply selectedV631Strong_ext
  · funext a
    exact eq_of_heq (ha a)
  · exact hn

theorem selectedV641Modification_heq
    {F G F' G' : Pseudofunctor A C} (hF : F = F') (hG : G = G')
    {T U : Pseudofunctor.StrongTrans F G}
    {T' U' : Pseudofunctor.StrongTrans F' G'}
    (ht : HEq T T') (hu : HEq U U')
    {m : Pseudofunctor.StrongTrans.Modification T U}
    {n : Pseudofunctor.StrongTrans.Modification T' U'}
    (ha : ∀ a, HEq (m.app a) (n.app a)) : HEq m n := by
  subst F'
  subst G'
  have et : T = T' := eq_of_heq ht
  have eu : U = U' := eq_of_heq hu
  subst T'
  subst U'
  apply heq_of_eq
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact eq_of_heq (ha a)

/-- The v5.61 operations, at the actual strict-composite boundaries. -/
def selectedV641PreStrong (K : StrictPseudofunctor A B)
    {F G : StrictPseudofunctor B C}
    (T : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    Pseudofunctor.StrongTrans (K.comp F).toPseudofunctor
      (K.comp G).toPseudofunctor :=
  StrongTransPrecomposition.strongTrans K.toPseudofunctor T

def selectedV641PreModification (K : StrictPseudofunctor A B)
    {F G : StrictPseudofunctor B C}
    {T U : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}
    (m : Pseudofunctor.StrongTrans.Modification T U) :
    Pseudofunctor.StrongTrans.Modification
      (selectedV641PreStrong K T) (selectedV641PreStrong K U) :=
  StrongTransPrecomposition.modification K.toPseudofunctor m

theorem selectedV641PreStrong_app (K : StrictPseudofunctor A B)
    {F G : StrictPseudofunctor B C}
    (T : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) (a : A) :
    (selectedV641PreStrong K T).app a = T.app (K.obj a) := rfl

theorem selectedV641PreStrong_naturality (K : StrictPseudofunctor A B)
    {F G : StrictPseudofunctor B C}
    (T : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    {a b : A} (f : a ⟶ b) :
    (selectedV641PreStrong K T).naturality f = T.naturality (K.map f) := rfl

theorem selectedV641PreModification_app (K : StrictPseudofunctor A B)
    {F G : StrictPseudofunctor B C}
    {T U : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}
    (m : Pseudofunctor.StrongTrans.Modification T U) (a : A) :
    (selectedV641PreModification K m).app a = m.app (K.obj a) := rfl

section SourceChange
variable (K : StrictPseudofunctor A B)

set_option backward.isDefEq.respectTransparency false in
/-- Native global precomposition; all operations are pointwise
reindexing at K.obj and K.map, not a transported local structure. -/
def selectedV641GlobalCore :
    StrictPseudofunctorCore (SelectedV636Global B) (SelectedV636Global A) where
  obj F := ⟨K.comp F.strict⟩
  map {F G} T := selectedV641PreStrong K (F := F.strict) (G := G.strict) T
  map₂ {F G} {_ _} m := ⟨selectedV641PreModification K
    (F := F.strict) (G := G.strict) m.as⟩
  map₂_id := by intros; rfl
  map₂_comp := by intros; rfl
  map_id := by intro F; rfl
  map_comp := by intros; rfl
  map₂_whisker_left := by intros; simp only [eqToHom_refl, Category.id_comp, Category.comp_id]; rfl
  map₂_whisker_right := by intros; simp only [eqToHom_refl, Category.id_comp, Category.comp_id]; rfl
  map₂_left_unitor := by intros; simp only [eqToHom_refl, Category.id_comp]; rfl
  map₂_right_unitor := by intros; simp only [eqToHom_refl, Category.id_comp]; rfl
  map₂_associator := by intros; simp only [eqToHom_refl, Category.id_comp, Category.comp_id]; rfl

def selectedV641GlobalPrecompose :
    StrictPseudofunctor (SelectedV636Global B) (SelectedV636Global A) :=
  StrictPseudofunctor.mk' (selectedV641GlobalCore K)

/-- Local precomposition is defined on the original arbitrary local
cones, without first descending them to a global object. -/
def selectedV641LocalMap {F G : SelectedV628StrictCone B}
    (T : SelectedV638Family F G) :
    SelectedV638Family (selectedV630Precompose K F) (selectedV630Precompose K G) where
  leg s := selectedV641PreStrong K (F := F.leg s) (G := G.leg s) (T.leg s)
  app_compat := by
    intro s t h a q
    exact T.app_compat h (K.obj a) q
  naturality_compat := by
    intro s t h a b f q
    exact T.naturality_compat h (K.map f) q

def selectedV641LocalMapTwo {F G : SelectedV628StrictCone B}
    {T U : SelectedV638Family F G} (m : SelectedV638Hom T U) :
    SelectedV638Hom (selectedV641LocalMap K T) (selectedV641LocalMap K U) where
  leg s := selectedV641PreModification K (F := F.leg s) (G := G.leg s) (m.leg s)
  app_compat := by
    intro s t h a q
    exact m.app_compat h (K.obj a) q

theorem selectedV641LocalMap_leg {F G : SelectedV628StrictCone B}
    (T : SelectedV638Family F G) (s : Site) :
    (selectedV641LocalMap K T).leg s =
      selectedV641PreStrong K (F := F.leg s) (G := G.leg s) (T.leg s) := rfl

theorem selectedV641LocalMapTwo_leg {F G : SelectedV628StrictCone B}
    {T U : SelectedV638Family F G} (m : SelectedV638Hom T U) (s : Site) :
    (selectedV641LocalMapTwo K m).leg s =
      selectedV641PreModification K (F := F.leg s) (G := G.leg s) (m.leg s) := rfl

set_option backward.isDefEq.respectTransparency false in
def selectedV641LocalCore :
    StrictPseudofunctorCore (SelectedV628StrictCone B) (SelectedV628StrictCone A) where
  obj := selectedV630Precompose K
  map {F G} T := selectedV641LocalMap K (F := F) (G := G) T
  map₂ {F G} {_ _} m := selectedV641LocalMapTwo K (F := F) (G := G) m
  map₂_id := by intros; rfl
  map₂_comp := by intros; rfl
  map_id := by intro F; rfl
  map_comp := by intros; rfl
  map₂_whisker_left := by intros; simp only [eqToHom_refl, Category.id_comp, Category.comp_id]; rfl
  map₂_whisker_right := by intros; simp only [eqToHom_refl, Category.id_comp, Category.comp_id]; rfl
  map₂_left_unitor := by intros; simp only [eqToHom_refl, Category.id_comp]; rfl
  map₂_right_unitor := by intros; simp only [eqToHom_refl, Category.id_comp]; rfl
  map₂_associator := by intros; simp only [eqToHom_refl, Category.id_comp, Category.comp_id]; rfl

def selectedV641LocalPrecompose :
    StrictPseudofunctor (SelectedV628StrictCone B) (SelectedV628StrictCone A) :=
  StrictPseudofunctor.mk' (selectedV641LocalCore K)

theorem selectedV641Localization_obj (F : SelectedV636Global B) :
    (selectedV640Localization (B := A)).obj ((selectedV641GlobalPrecompose K).obj F) =
      (selectedV641LocalPrecompose K).obj ((selectedV640Localization (B := B)).obj F) :=
  selectedV630ConeOf_precompose K F.strict

/-- The actual site comparison of the two localization/precomposition
paths, using the certified equality of the two leg boundaries. -/
theorem selectedV641LocalizeStrong_heq
    {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    (T : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) (s : Site) :
    HEq (selectedV631Localize (selectedV641PreStrong K T) s)
      (selectedV641PreStrong K (F := F.comp (selectedV627StrictProject s))
        (G := G.comp (selectedV627StrictProject s)) (selectedV631Localize T s)) := by
  apply selectedV641Strong_heq
    (congrArg (fun H : StrictPseudofunctor A (SelectedV626SiteObject s) => H.toPseudofunctor)
      (selectedV630Strict_comp_assoc K F (selectedV627StrictProject s)))
    (congrArg (fun H : StrictPseudofunctor A (SelectedV626SiteObject s) => H.toPseudofunctor)
      (selectedV630Strict_comp_assoc K G (selectedV627StrictProject s)))
  · intro a
    rfl
  · intro a b f
    rfl

theorem selectedV641Family_heq {F G F' G' : SelectedV628StrictCone A}
    (hF : F = F') (hG : G = G')
    {T : SelectedV638Family F G} {U : SelectedV638Family F' G'}
    (h : ∀ s : Site, HEq (T.leg s) (U.leg s)) : HEq T U := by
  subst F'
  subst G'
  exact heq_of_eq (selectedV638Family_ext (fun s => eq_of_heq (h s)))

theorem selectedV641FamilyHom_heq {F G F' G' : SelectedV628StrictCone A}
    (hF : F = F') (hG : G = G')
    {T U : SelectedV638Family F G} {T' U' : SelectedV638Family F' G'}
    (ht : HEq T T') (hu : HEq U U')
    {m : SelectedV638Hom T U} {n : SelectedV638Hom T' U'}
    (h : ∀ s : Site, HEq (m.leg s) (n.leg s)) : HEq m n := by
  subst F'
  subst G'
  exact selectedV640LocalHom_heq (eq_of_heq ht) (eq_of_heq hu) h

set_option backward.isDefEq.respectTransparency false in
theorem selectedV641Localization_map {F G : SelectedV636Global B} (T : F ⟶ G) :
    HEq ((selectedV640Localization (B := A)).map
        ((selectedV641GlobalPrecompose K).map T))
      ((selectedV641LocalPrecompose K).map
        ((selectedV640Localization (B := B)).map T)) := by
  apply selectedV641Family_heq (selectedV641Localization_obj K F)
    (selectedV641Localization_obj K G)
  intro s
  exact selectedV641LocalizeStrong_heq K (F := F.strict) (G := G.strict) T s

set_option backward.isDefEq.respectTransparency false in
theorem selectedV641Localization_mapTwo {F G : SelectedV636Global B}
    {T U : F ⟶ G} (m : T ⟶ U) :
    HEq ((selectedV640Localization (B := A)).map₂
        ((selectedV641GlobalPrecompose K).map₂ m))
      ((selectedV641LocalPrecompose K).map₂
        ((selectedV640Localization (B := B)).map₂ m)) := by
  apply selectedV641FamilyHom_heq (selectedV641Localization_obj K F)
    (selectedV641Localization_obj K G)
    (selectedV641Localization_map K T) (selectedV641Localization_map K U)
  intro s
  apply selectedV641Modification_heq
    (congrArg (fun H : StrictPseudofunctor A (SelectedV626SiteObject s) => H.toPseudofunctor)
      (selectedV630Strict_comp_assoc K F.strict (selectedV627StrictProject s)))
    (congrArg (fun H : StrictPseudofunctor A (SelectedV626SiteObject s) => H.toPseudofunctor)
      (selectedV630Strict_comp_assoc K G.strict (selectedV627StrictProject s)))
    (selectedV641LocalizeStrong_heq K (F := F.strict) (G := G.strict) T s)
    (selectedV641LocalizeStrong_heq K (F := F.strict) (G := G.strict) U s)
  intro a
  rfl

set_option backward.isDefEq.respectTransparency false in
/-- Full strict-pseudofunctor equality, not merely object naturality. -/
theorem selectedV641Localization_natural :
    (selectedV641GlobalPrecompose K).comp (selectedV640Localization (B := A)) =
      (selectedV640Localization (B := B)).comp (selectedV641LocalPrecompose K) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext F
    exact selectedV641Localization_obj K F
  · intro F G T
    exact selectedV641Localization_map K T
  · intro F G T U m
    exact selectedV641Localization_mapTwo K m

theorem selectedV641Descent_natural :
    (selectedV641LocalPrecompose K).comp (selectedV640Descent (B := A)) =
      (selectedV640Descent (B := B)).comp (selectedV641GlobalPrecompose K) := by
  let L := selectedV640Localization (B := B)
  let D := selectedV640Descent (B := B)
  let l := selectedV640Localization (B := A)
  let d := selectedV640Descent (B := A)
  let P := selectedV641GlobalPrecompose K
  let Q := selectedV641LocalPrecompose K
  have h : P.comp l = L.comp Q := selectedV641Localization_natural K
  have hDL : D.comp L = StrictPseudofunctor.id _ := selectedV640Descent_comp_localization
  have hld : l.comp d = StrictPseudofunctor.id _ := selectedV640Localization_comp_descent
  change Q.comp d = D.comp P
  calc
    Q.comp d = (D.comp L).comp (Q.comp d) := by
      rw [hDL, selectedV630Strict_id_comp]
    _ = D.comp ((L.comp Q).comp d) := by
      rw [selectedV630Strict_comp_assoc D L (Q.comp d),
        selectedV630Strict_comp_assoc L Q d]
    _ = D.comp ((P.comp l).comp d) := by rw [h]
    _ = D.comp P := by rw [selectedV630Strict_comp_assoc P l d, hld,
        selectedV630Strict_comp_id]
end SourceChange

section Universal
variable {X : Type uX} [Bicategory.{wX,vX} X]

/-- The strict isomorphism represents the intrinsic strict cone
bicategory on arbitrary test sources. This is not a weak bilimit. -/
theorem selectedV641UniqueFactor
    (J : StrictPseudofunctor X (SelectedV628StrictCone B)) :
    ∃! F : StrictPseudofunctor X (SelectedV636Global B),
      F.comp (selectedV640Localization (B := B)) = J := by
  let L := selectedV640Localization (B := B)
  let D := selectedV640Descent (B := B)
  have hLD : L.comp D = StrictPseudofunctor.id _ :=
    selectedV640Localization_comp_descent
  have hDL : D.comp L = StrictPseudofunctor.id _ :=
    selectedV640Descent_comp_localization
  change ∃! F : StrictPseudofunctor X (SelectedV636Global B), F.comp L = J
  refine ⟨J.comp D, ?_, ?_⟩
  · change (J.comp D).comp L = J
    rw [selectedV630Strict_comp_assoc, hDL, selectedV630Strict_comp_id]
  · intro F hF
    calc
      F = F.comp (StrictPseudofunctor.id _) := (selectedV630Strict_comp_id F).symm
      _ = F.comp (L.comp D) := by rw [hLD]
      _ = (F.comp L).comp D := (selectedV630Strict_comp_assoc F L D).symm
      _ = J.comp D := by rw [hF]

def selectedV641StrictFactorEquiv :
    StrictPseudofunctor X (SelectedV636Global B) ≃
      StrictPseudofunctor X (SelectedV628StrictCone B) where
  toFun F := F.comp (selectedV640Localization (B := B))
  invFun J := J.comp (selectedV640Descent (B := B))
  left_inv F := by
    change (F.comp (selectedV640Localization (B := B))).comp
      (selectedV640Descent (B := B)) = F
    rw [selectedV630Strict_comp_assoc, selectedV640Localization_comp_descent,
      selectedV630Strict_comp_id]
  right_inv J := by
    change (J.comp (selectedV640Descent (B := B))).comp
      (selectedV640Localization (B := B)) = J
    rw [selectedV630Strict_comp_assoc, selectedV640Descent_comp_localization,
      selectedV630Strict_comp_id]
end Universal

#print axioms selectedV641Strong_heq
#print axioms selectedV641Modification_heq
#print axioms selectedV641PreStrong
#print axioms selectedV641PreModification
#print axioms selectedV641PreStrong_app
#print axioms selectedV641PreStrong_naturality
#print axioms selectedV641PreModification_app
#print axioms selectedV641GlobalCore
#print axioms selectedV641GlobalPrecompose
#print axioms selectedV641LocalMap
#print axioms selectedV641LocalMapTwo
#print axioms selectedV641LocalMap_leg
#print axioms selectedV641LocalMapTwo_leg
#print axioms selectedV641LocalCore
#print axioms selectedV641LocalPrecompose
#print axioms selectedV641Localization_obj
#print axioms selectedV641LocalizeStrong_heq
#print axioms selectedV641Family_heq
#print axioms selectedV641FamilyHom_heq
#print axioms selectedV641Localization_map
#print axioms selectedV641Localization_mapTwo
#print axioms selectedV641Localization_natural
#print axioms selectedV641Descent_natural
#print axioms selectedV641UniqueFactor
#print axioms selectedV641StrictFactorEquiv
end
end KUOS.Architecture.QiC60SharedEdgeV641
