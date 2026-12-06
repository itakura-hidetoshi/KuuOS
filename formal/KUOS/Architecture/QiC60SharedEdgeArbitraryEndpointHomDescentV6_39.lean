import KUOS.Architecture.QiC60SharedEdgeArbitraryStrictConeBicategoryV6_38

/-!
Qi v6.39 R1: exact Hom-category descent at arbitrary genuine strict
compatible cone endpoints. Transport both endpoint equalities and both
one-cell boundaries. The actual local modification category of v6.38
is unchanged. The lift is fully faithful and surjective on objects,
and agrees with genuine site evaluations. No weak cone or bilimit claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV639
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV628
open KUOS.Architecture.QiC60SharedEdgeV629
open KUOS.Architecture.QiC60SharedEdgeV630
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV632
open KUOS.Architecture.QiC60SharedEdgeV633
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV638
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w
variable {B : Type u} [Bicategory.{w,v} B]

/-- Transport the actual modification type along both cone equalities
and the induced equalities of the two transformation families. -/
def selectedV639TransportHomEquiv
    {A D A' D' : SelectedV628StrictCone B} (h : A = A') (k : D = D')
    (T U : SelectedV638Family A D) :
    SelectedV638Hom T U ≃ SelectedV638Hom
      (selectedV638TransportEquiv h k T) (selectedV638TransportEquiv h k U) := by
  subst A'
  subst D'
  exact Equiv.refl _

theorem selectedV639TransportHom_leg
    {A D A' D' : SelectedV628StrictCone B} (h : A = A') (k : D = D')
    {T U : SelectedV638Family A D} (m : SelectedV638Hom T U) (s : Site) :
    HEq ((selectedV639TransportHomEquiv h k T U m).leg s) (m.leg s) := by
  subst A'
  subst D'
  rfl

/-- Transport respects the existing intrinsic vertical operations. -/
def selectedV639TransportFunctor
    {A D A' D' : SelectedV628StrictCone B} (h : A = A') (k : D = D') :
    SelectedV638Family A D ⥤ SelectedV638Family A' D' where
  obj := selectedV638TransportEquiv h k
  map {T U} m := selectedV639TransportHomEquiv h k T U m
  map_id T := by
    subst A'
    subst D'
    rfl
  map_comp m n := by
    subst A'
    subst D'
    rfl

/-- For actual projected cones, the v6.38 modification equivalence
is functorial on the two existing intrinsic Hom categories. -/
def selectedV639ProjectedFunctor (F G : StrictPseudofunctor B SelectedV626GlobalObject) :
    SelectedV638Family (selectedV628ConeOf F) (selectedV628ConeOf G) ⥤
      SelectedV631Family F G where
  obj := selectedV638ToFixed
  map m := selectedV638ToFixedHom m
  map_id T := by
    apply selectedV633Hom_ext
    intro s
    rfl
  map_comp m n := by
    apply selectedV633Hom_ext
    intro s
    rfl

def selectedV639NormalizeFunctor (A D : SelectedV628StrictCone B) :
    SelectedV638Family A D ⥤
      SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict D) :=
  selectedV639TransportFunctor (selectedV630ConeOfLift A).symm
    (selectedV630ConeOfLift D).symm ⋙ selectedV639ProjectedFunctor _ _

theorem selectedV639Normalize_obj {A D : SelectedV628StrictCone B}
    (T : SelectedV638Family A D) :
    (selectedV639NormalizeFunctor A D).obj T = selectedV638Normalize A D T := rfl

def selectedV639NormalizeHomEquiv {A D : SelectedV628StrictCone B}
    (T U : SelectedV638Family A D) :
    SelectedV638Hom T U ≃ SelectedV633Hom
      (selectedV638Normalize A D T) (selectedV638Normalize A D U) :=
  (selectedV639TransportHomEquiv (selectedV630ConeOfLift A).symm
    (selectedV630ConeOfLift D).symm T U).trans (selectedV638ProjectedHomEquiv _ _)

theorem selectedV639Normalize_map {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (m : SelectedV638Hom T U) :
    (selectedV639NormalizeFunctor A D).map m = selectedV639NormalizeHomEquiv T U m := rfl

theorem selectedV639NormalizeHom_leg {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (m : SelectedV638Hom T U) (s : Site) :
    HEq ((selectedV639NormalizeHomEquiv T U m).leg s) (m.leg s) :=
  selectedV639TransportHom_leg (selectedV630ConeOfLift A).symm
    (selectedV630ConeOfLift D).symm m s

section Fixed
variable {F G : StrictPseudofunctor B SelectedV626GlobalObject}

/-- The fixed-endpoint inverse uses the actual localization with both
source and target transported back along the certified inverse equalities. -/
def selectedV639FixedReturn {T U : SelectedV631Family F G}
    (m : selectedV631Lift T ⟶ selectedV631Lift U) : T ⟶ U :=
  eqToHom (selectedV631ConeOfLift T).symm ≫
    selectedV633LocalizeHom m ≫ eqToHom (selectedV631ConeOfLift U)

theorem selectedV639FixedReturn_heq {T U : SelectedV631Family F G}
    (m : selectedV631Lift T ⟶ selectedV631Lift U) :
    HEq (selectedV639FixedReturn m) (selectedV633LocalizeHom m) :=
  selectedV637Transport_heq (selectedV631ConeOfLift T).symm
    (selectedV631ConeOfLift U).symm (selectedV633LocalizeHom m)

theorem selectedV639FixedReturn_lift {T U : SelectedV631Family F G}
    (m : T ⟶ U) : selectedV639FixedReturn (selectedV637LiftHom m) = m := by
  apply eq_of_heq
  exact (selectedV639FixedReturn_heq (selectedV637LiftHom m)).trans
    (selectedV637Localize_liftHom m)

theorem selectedV639FixedLift_return {T U : SelectedV631Family F G}
    (m : selectedV631Lift T ⟶ selectedV631Lift U) :
    selectedV637LiftHom (selectedV639FixedReturn m) = m := by
  apply eq_of_heq
  apply selectedV637Reflect rfl rfl
  exact (selectedV637Localize_liftHom (selectedV639FixedReturn m)).trans
    (selectedV639FixedReturn_heq m)

def selectedV639FixedLiftHomEquiv (T U : SelectedV631Family F G) :
    (T ⟶ U) ≃ (selectedV631Lift T ⟶ selectedV631Lift U) where
  toFun := selectedV637LiftHom
  invFun := selectedV639FixedReturn
  left_inv := selectedV639FixedReturn_lift
  right_inv := selectedV639FixedLift_return

def selectedV639FixedLiftFunctor (F G : StrictPseudofunctor B SelectedV626GlobalObject) :
    SelectedV631Family F G ⥤ Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor where
  obj := selectedV631Lift
  map m := selectedV637LiftHom m
  map_id := selectedV637LiftHom_id
  map_comp := selectedV637LiftHom_comp

/-- Heterogeneous equality of fixed-endpoint modifications can be
evaluated only after identifying their two actual transformation boundaries. -/
theorem selectedV639FixedHom_leg_heq
    {T U T' U' : SelectedV631Family F G} (hT : T = T') (hU : U = U')
    {m : SelectedV633Hom T U} {n : SelectedV633Hom T' U'}
    (e : HEq m n) (s : Site) : HEq (m.leg s) (n.leg s) := by
  subst T'
  subst U'
  exact heq_of_eq (congrArg (fun z : SelectedV633Hom T U => z.leg s) (eq_of_heq e))

end Fixed

/-- This is the actual descent functor on the intrinsic v6.38 Hom
category, not an abstract existence assertion about an equivalence. -/
def selectedV639DescentFunctor (A D : SelectedV628StrictCone B) :
    SelectedV638Family A D ⥤ Pseudofunctor.StrongTrans
      (selectedV629LiftStrict A).toPseudofunctor (selectedV629LiftStrict D).toPseudofunctor :=
  selectedV639NormalizeFunctor A D ⋙ selectedV639FixedLiftFunctor _ _

theorem selectedV639Descent_obj {A D : SelectedV628StrictCone B}
    (T : SelectedV638Family A D) :
    (selectedV639DescentFunctor A D).obj T = selectedV638DescentEquiv A D T := rfl

/-- The two-cell lift has an explicit two-sided inverse at arbitrary
local cone endpoints. No global endpoint is part of the source data. -/
def selectedV639DescentHomEquiv {A D : SelectedV628StrictCone B}
    (T U : SelectedV638Family A D) :
    (T ⟶ U) ≃ ((selectedV639DescentFunctor A D).obj T ⟶
      (selectedV639DescentFunctor A D).obj U) :=
  (selectedV639NormalizeHomEquiv T U).trans (selectedV639FixedLiftHomEquiv _ _)

theorem selectedV639Descent_map {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (m : T ⟶ U) :
    (selectedV639DescentFunctor A D).map m = selectedV639DescentHomEquiv T U m := rfl

def selectedV639ReturnHom {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D}
    (m : (selectedV639DescentFunctor A D).obj T ⟶
      (selectedV639DescentFunctor A D).obj U) : T ⟶ U :=
  (selectedV639DescentHomEquiv T U).symm m

theorem selectedV639Return_map {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (m : T ⟶ U) :
    selectedV639ReturnHom ((selectedV639DescentFunctor A D).map m) = m :=
  (selectedV639DescentHomEquiv T U).left_inv m

theorem selectedV639Map_return {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D}
    (m : (selectedV639DescentFunctor A D).obj T ⟶
      (selectedV639DescentFunctor A D).obj U) :
    (selectedV639DescentFunctor A D).map (selectedV639ReturnHom m) = m :=
  (selectedV639DescentHomEquiv T U).right_inv m

def selectedV639FullyFaithful (A D : SelectedV628StrictCone B) :
    (selectedV639DescentFunctor A D).FullyFaithful where
  preimage m := selectedV639ReturnHom m
  map_preimage m := selectedV639Map_return m
  preimage_map m := selectedV639Return_map m

theorem selectedV639ObjectSurjective (A D : SelectedV628StrictCone B) :
    Function.Surjective (selectedV639DescentFunctor A D).obj :=
  (selectedV638DescentEquiv A D).surjective

/-- Sitewise factorization of the actual descended one-cell, including
the necessary endpoint transport. -/
theorem selectedV639Descent_leg {A D : SelectedV628StrictCone B}
    (T : SelectedV638Family A D) (s : Site) :
    HEq (selectedV631Localize ((selectedV639DescentFunctor A D).obj T) s) (T.leg s) :=
  (heq_of_eq (selectedV631Lift_fac (selectedV638Normalize A D T) s)).trans
    (selectedV638Normalize_leg T s)

/-- The localized lifted two-cell has exactly the original site
modification after dependent boundary transport. -/
theorem selectedV639DescentHom_leg {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (m : T ⟶ U) (s : Site) :
    HEq ((selectedV633LocalizeHom ((selectedV639DescentFunctor A D).map m)).leg s)
      (m.leg s) := by
  let n := selectedV639NormalizeHomEquiv T U m
  exact (selectedV639FixedHom_leg_heq
    (selectedV631ConeOfLift (selectedV638Normalize A D T))
    (selectedV631ConeOfLift (selectedV638Normalize A D U))
    (selectedV637Localize_liftHom n) s).trans (selectedV639NormalizeHom_leg m s)

theorem selectedV639Descent_map_id {A D : SelectedV628StrictCone B}
    (T : SelectedV638Family A D) :
    (selectedV639DescentFunctor A D).map (𝟙 T) =
      𝟙 ((selectedV639DescentFunctor A D).obj T) :=
  (selectedV639DescentFunctor A D).map_id T

theorem selectedV639Descent_map_comp {A D : SelectedV628StrictCone B}
    {T U V : SelectedV638Family A D} (m : T ⟶ U) (n : U ⟶ V) :
    (selectedV639DescentFunctor A D).map (m ≫ n) =
      (selectedV639DescentFunctor A D).map m ≫ (selectedV639DescentFunctor A D).map n :=
  (selectedV639DescentFunctor A D).map_comp m n

theorem selectedV639UniqueLift {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (m : T ⟶ U) :
    ∃! n : (selectedV639DescentFunctor A D).obj T ⟶
      (selectedV639DescentFunctor A D).obj U, selectedV639ReturnHom n = m := by
  refine ⟨(selectedV639DescentFunctor A D).map m, selectedV639Return_map m, ?_⟩
  intro n hn
  exact (selectedV639Map_return n).symm.trans
    (congrArg (fun x : T ⟶ U => (selectedV639DescentFunctor A D).map x) hn)

/-- Actual Hom-category equivalence with the exact descent as forward
functor. Essential surjectivity follows from the object-level inverse. -/
def selectedV639HomCategoryEquivalence (A D : SelectedV628StrictCone B) :
    SelectedV638Family A D ≌ Pseudofunctor.StrongTrans
      (selectedV629LiftStrict A).toPseudofunctor (selectedV629LiftStrict D).toPseudofunctor := by
  let L := selectedV639DescentFunctor A D
  let ff := selectedV639FullyFaithful A D
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨fun T => by
        obtain ⟨U, h⟩ := selectedV639ObjectSurjective A D T
        exact ⟨U, ⟨eqToIso h⟩⟩⟩ }
  exact L.asEquivalence

theorem selectedV639Equivalence_functor (A D : SelectedV628StrictCone B) :
    (selectedV639HomCategoryEquivalence A D).functor = selectedV639DescentFunctor A D := rfl

#print axioms selectedV639TransportHomEquiv
#print axioms selectedV639TransportHom_leg
#print axioms selectedV639TransportFunctor
#print axioms selectedV639ProjectedFunctor
#print axioms selectedV639NormalizeFunctor
#print axioms selectedV639Normalize_obj
#print axioms selectedV639NormalizeHomEquiv
#print axioms selectedV639Normalize_map
#print axioms selectedV639NormalizeHom_leg
#print axioms selectedV639FixedReturn
#print axioms selectedV639FixedReturn_heq
#print axioms selectedV639FixedReturn_lift
#print axioms selectedV639FixedLift_return
#print axioms selectedV639FixedLiftHomEquiv
#print axioms selectedV639FixedLiftFunctor
#print axioms selectedV639FixedHom_leg_heq
#print axioms selectedV639DescentFunctor
#print axioms selectedV639Descent_obj
#print axioms selectedV639DescentHomEquiv
#print axioms selectedV639Descent_map
#print axioms selectedV639ReturnHom
#print axioms selectedV639Return_map
#print axioms selectedV639Map_return
#print axioms selectedV639FullyFaithful
#print axioms selectedV639ObjectSurjective
#print axioms selectedV639Descent_leg
#print axioms selectedV639DescentHom_leg
#print axioms selectedV639Descent_map_id
#print axioms selectedV639Descent_map_comp
#print axioms selectedV639UniqueLift
#print axioms selectedV639HomCategoryEquivalence
#print axioms selectedV639Equivalence_functor
end
end KUOS.Architecture.QiC60SharedEdgeV639
