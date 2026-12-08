import KUOS.Architecture.QiC60SharedEdgeNonStrictIsomorphismV6_52

/-!
Qi v6.53 R1 candidate: intrinsic Hom categories on arbitrary compatible
non-strict pseudofunctor legs. The object type is SelectedV643WeakCone,
not SelectedV650Object; overlap compatibility is exact equality of
restrictions, not a weak transition equivalence. Site operations are
actual Mathlib strong transformations and modifications. Use the proved
v6.44 object inverse only for endpoint transport and v6.52 for descent.
No arbitrary weak-transition cone, bicategory isomorphism, bilimit, or
hyperdescent claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV653
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV643
open KUOS.Architecture.QiC60SharedEdgeV644
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open KUOS.Architecture.QiC60SharedEdgeV652
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w
variable {B : Type u} [Bicategory.{w,v} B]

abbrev SelectedV653Leg (A D : SelectedV643WeakCone B) (s : Site) :=
  Pseudofunctor.StrongTrans (A.leg s) (D.leg s)

/-- No global endpoint is part of the data. Dependent coordinate
boundaries are retained even when the cone legs are not definitional projections. -/
structure SelectedV653Family (A D : SelectedV643WeakCone B) where
  leg : (s : Site) → SelectedV653Leg A D s
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    HEq ((leg s).app a (selectedV623Include h q)) ((leg t).app a q)
  naturality_compat : ∀ {s t : Site} (h : s ≤ t) {a b : B} (f : a ⟶ b)
    (q : SelectedV623Over t),
    HEq (((leg s).naturality f).hom (selectedV623Include h q))
        (((leg t).naturality f).hom q)

theorem selectedV653Family_ext {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (h : ∀ s, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht hn =>
    cases U with
    | mk z hz hm =>
      change ∀ s, t s = z s at h
      have E : t = z := funext h
      subst z
      rfl

def selectedV653ToFixed {F G : Pseudofunctor B SelectedV626GlobalObject}
    (T : SelectedV653Family (selectedV644ConeOf F) (selectedV644ConeOf G)) :
    SelectedV645Family F G where
  leg := T.leg
  app_compat := by
    intro s t h a
    funext q
    exact eq_of_heq (T.app_compat h a q)
  naturality_compat := T.naturality_compat

def selectedV653FromFixed {F G : Pseudofunctor B SelectedV626GlobalObject}
    (T : SelectedV645Family F G) :
    SelectedV653Family (selectedV644ConeOf F) (selectedV644ConeOf G) where
  leg := T.leg
  app_compat := by
    intro s t h a q
    exact heq_of_eq (congrFun (T.app_compat h a) q)
  naturality_compat := T.naturality_compat

def selectedV653ProjectedEquiv (F G : Pseudofunctor B SelectedV626GlobalObject) :
    SelectedV653Family (selectedV644ConeOf F) (selectedV644ConeOf G) ≃
      SelectedV645Family F G where
  toFun := selectedV653ToFixed
  invFun := selectedV653FromFixed
  left_inv T := by
    apply selectedV653Family_ext
    intro s
    rfl
  right_inv T := by
    apply selectedV645Family_ext
    intro s
    rfl

/-- Exact transport uses both certified endpoint equalities. -/
def selectedV653TransportEquiv {A D A' D' : SelectedV643WeakCone B}
    (h : A = A') (k : D = D') :
    SelectedV653Family A D ≃ SelectedV653Family A' D' := by
  subst A'
  subst D'
  exact Equiv.refl _

theorem selectedV653Transport_leg {A D A' D' : SelectedV643WeakCone B}
    (h : A = A') (k : D = D') (T : SelectedV653Family A D) (s : Site) :
    HEq ((selectedV653TransportEquiv h k T).leg s) (T.leg s) := by
  subst A'
  subst D'
  rfl

def selectedV653Normalize (A D : SelectedV643WeakCone B) :
    SelectedV653Family A D ≃
      SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo D) :=
  (selectedV653TransportEquiv (selectedV644ConeOf_lift A).symm
    (selectedV644ConeOf_lift D).symm).trans (selectedV653ProjectedEquiv _ _)

theorem selectedV653Normalize_leg {A D : SelectedV643WeakCone B}
    (T : SelectedV653Family A D) (s : Site) :
    HEq ((selectedV653Normalize A D T).leg s) (T.leg s) :=
  selectedV653Transport_leg (selectedV644ConeOf_lift A).symm
    (selectedV644ConeOf_lift D).symm T s

structure SelectedV653Hom {A D : SelectedV643WeakCone B}
    (T U : SelectedV653Family A D) where
  leg : (s : Site) → Pseudofunctor.StrongTrans.Modification (T.leg s) (U.leg s)
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    HEq ((leg s).app a (selectedV623Include h q)) ((leg t).app a q)

theorem selectedV653Hom_ext {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} {m n : SelectedV653Hom T U}
    (h : ∀ s, m.leg s = n.leg s) : m = n := by
  cases m with
  | mk m hm =>
    cases n with
    | mk n hn =>
      change ∀ s, m s = n s at h
      have E : m = n := funext h
      subst n
      rfl

def selectedV653ToFixedHom {F G : Pseudofunctor B SelectedV626GlobalObject}
    {T U : SelectedV653Family (selectedV644ConeOf F) (selectedV644ConeOf G)}
    (m : SelectedV653Hom T U) :
    SelectedV647Hom (selectedV653ToFixed T) (selectedV653ToFixed U) where
  leg := m.leg
  app_compat := m.app_compat

def selectedV653ProjectedHomEquiv {F G : Pseudofunctor B SelectedV626GlobalObject}
    (T U : SelectedV653Family (selectedV644ConeOf F) (selectedV644ConeOf G)) :
    SelectedV653Hom T U ≃ SelectedV647Hom (selectedV653ToFixed T) (selectedV653ToFixed U) where
  toFun := selectedV653ToFixedHom
  invFun m := ⟨m.leg, m.app_compat⟩
  left_inv m := by
    apply selectedV653Hom_ext
    intro s
    rfl
  right_inv m := by
    apply selectedV647Hom_ext
    intro s
    rfl

variable {A D : SelectedV643WeakCone B}

def selectedV653HomId (T : SelectedV653Family A D) : SelectedV653Hom T T where
  leg s := Pseudofunctor.StrongTrans.Modification.id (T.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
    change selectedV644ConeOf G = D at eG
    subst D
    exact (selectedV647Id (selectedV653ToFixed T)).app_compat h a q

def selectedV653HomComp {T U V : SelectedV653Family A D}
    (m : SelectedV653Hom T U) (n : SelectedV653Hom U V) : SelectedV653Hom T V where
  leg s := Pseudofunctor.StrongTrans.Modification.vcomp (m.leg s) (n.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
    change selectedV644ConeOf G = D at eG
    subst D
    exact (selectedV647Comp (selectedV653ToFixedHom m) (selectedV653ToFixedHom n)).app_compat h a q

instance selectedV653Category : Category (SelectedV653Family A D) where
  Hom := SelectedV653Hom
  id := selectedV653HomId
  comp := selectedV653HomComp
  id_comp := by
    intro T U m
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.id_comp _
  comp_id := by
    intro T U m
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.comp_id _
  assoc := by
    intro T U V W m n k
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.assoc _ _ _

/-- The intrinsic local 1-cells descend via the previously proved object
and fixed-endpoint transformation inverse, not a chosen global endpoint. -/
def selectedV653DescentEquiv (A D : SelectedV643WeakCone B) :
    SelectedV653Family A D ≃ Pseudofunctor.StrongTrans
      (selectedV643LiftPseudo A) (selectedV643LiftPseudo D) :=
  (selectedV653Normalize A D).trans (selectedV645StrongEquiv
    (F := selectedV643LiftPseudo A) (G := selectedV643LiftPseudo D)).symm

/-- Transport the actual modification type along both cone equalities
and the induced equalities of the two transformation families. -/
def selectedV653TransportHomEquiv
    {A D A' D' : SelectedV643WeakCone B} (h : A = A') (k : D = D')
    (T U : SelectedV653Family A D) :
    SelectedV653Hom T U ≃ SelectedV653Hom
      (selectedV653TransportEquiv h k T) (selectedV653TransportEquiv h k U) := by
  subst A'
  subst D'
  exact Equiv.refl _

theorem selectedV653TransportHom_leg
    {A D A' D' : SelectedV643WeakCone B} (h : A = A') (k : D = D')
    {T U : SelectedV653Family A D} (m : SelectedV653Hom T U) (s : Site) :
    HEq ((selectedV653TransportHomEquiv h k T U m).leg s) (m.leg s) := by
  subst A'
  subst D'
  rfl

/-- Transport respects the existing intrinsic vertical operations. -/
def selectedV653TransportFunctor
    {A D A' D' : SelectedV643WeakCone B} (h : A = A') (k : D = D') :
    SelectedV653Family A D ⥤ SelectedV653Family A' D' where
  obj := selectedV653TransportEquiv h k
  map {T U} m := selectedV653TransportHomEquiv h k T U m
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
def selectedV653ProjectedFunctor (F G : Pseudofunctor B SelectedV626GlobalObject) :
    SelectedV653Family (selectedV644ConeOf F) (selectedV644ConeOf G) ⥤
      SelectedV645Family F G where
  obj := selectedV653ToFixed
  map m := selectedV653ToFixedHom m
  map_id T := by
    apply selectedV647Hom_ext
    intro s
    rfl
  map_comp m n := by
    apply selectedV647Hom_ext
    intro s
    rfl

def selectedV653NormalizeFunctor (A D : SelectedV643WeakCone B) :
    SelectedV653Family A D ⥤
      SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo D) :=
  selectedV653TransportFunctor (selectedV644ConeOf_lift A).symm
    (selectedV644ConeOf_lift D).symm ⋙ selectedV653ProjectedFunctor _ _

theorem selectedV653Normalize_obj {A D : SelectedV643WeakCone B}
    (T : SelectedV653Family A D) :
    (selectedV653NormalizeFunctor A D).obj T = selectedV653Normalize A D T := rfl

def selectedV653NormalizeHomEquiv {A D : SelectedV643WeakCone B}
    (T U : SelectedV653Family A D) :
    SelectedV653Hom T U ≃ SelectedV647Hom
      (selectedV653Normalize A D T) (selectedV653Normalize A D U) :=
  (selectedV653TransportHomEquiv (selectedV644ConeOf_lift A).symm
    (selectedV644ConeOf_lift D).symm T U).trans (selectedV653ProjectedHomEquiv _ _)

theorem selectedV653Normalize_map {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (m : SelectedV653Hom T U) :
    (selectedV653NormalizeFunctor A D).map m = selectedV653NormalizeHomEquiv T U m := rfl

theorem selectedV653NormalizeHom_leg {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (m : SelectedV653Hom T U) (s : Site) :
    HEq ((selectedV653NormalizeHomEquiv T U m).leg s) (m.leg s) :=
  selectedV653TransportHom_leg (selectedV644ConeOf_lift A).symm
    (selectedV644ConeOf_lift D).symm m s

section Fixed
variable {F G : Pseudofunctor B SelectedV626GlobalObject}

/-- The fixed-endpoint inverse uses the actual localization with both
source and target transported back along the certified inverse equalities. -/
def selectedV653FixedReturn {T U : SelectedV645Family F G}
    (m : selectedV645Lift T ⟶ selectedV645Lift U) : T ⟶ U :=
  eqToHom (selectedV645ConeOfLift T).symm ≫
    selectedV647LocalizeHom m ≫ eqToHom (selectedV645ConeOfLift U)

theorem selectedV653FixedReturn_heq {T U : SelectedV645Family F G}
    (m : selectedV645Lift T ⟶ selectedV645Lift U) :
    HEq (selectedV653FixedReturn m) (selectedV647LocalizeHom m) :=
  selectedV637Transport_heq (selectedV645ConeOfLift T).symm
    (selectedV645ConeOfLift U).symm (selectedV647LocalizeHom m)

theorem selectedV653FixedReturn_lift {T U : SelectedV645Family F G}
    (m : T ⟶ U) : selectedV653FixedReturn (selectedV652LiftHom m) = m := by
  apply eq_of_heq
  exact (selectedV653FixedReturn_heq (selectedV652LiftHom m)).trans
    (selectedV652Localize_liftHom m)

theorem selectedV653FixedLift_return {T U : SelectedV645Family F G}
    (m : selectedV645Lift T ⟶ selectedV645Lift U) :
    selectedV652LiftHom (selectedV653FixedReturn m) = m := by
  apply eq_of_heq
  apply selectedV652Reflect rfl rfl
  exact (selectedV652Localize_liftHom (selectedV653FixedReturn m)).trans
    (selectedV653FixedReturn_heq m)

def selectedV653FixedLiftHomEquiv (T U : SelectedV645Family F G) :
    (T ⟶ U) ≃ (selectedV645Lift T ⟶ selectedV645Lift U) where
  toFun := selectedV652LiftHom
  invFun := selectedV653FixedReturn
  left_inv := selectedV653FixedReturn_lift
  right_inv := selectedV653FixedLift_return

def selectedV653FixedLiftFunctor (F G : Pseudofunctor B SelectedV626GlobalObject) :
    SelectedV645Family F G ⥤ Pseudofunctor.StrongTrans F G where
  obj := selectedV645Lift
  map m := selectedV652LiftHom m
  map_id := selectedV652LiftHom_id
  map_comp := selectedV652LiftHom_comp

/-- Heterogeneous equality of fixed-endpoint modifications can be
evaluated only after identifying their two actual transformation boundaries. -/
theorem selectedV653FixedHom_leg_heq
    {T U T' U' : SelectedV645Family F G} (hT : T = T') (hU : U = U')
    {m : SelectedV647Hom T U} {n : SelectedV647Hom T' U'}
    (e : HEq m n) (s : Site) : HEq (m.leg s) (n.leg s) := by
  subst T'
  subst U'
  exact heq_of_eq (congrArg (fun z : SelectedV647Hom T U => z.leg s) (eq_of_heq e))

end Fixed

/-- This is the actual descent functor on the intrinsic v6.38 Hom
category, not an abstract existence assertion about an equivalence. -/
def selectedV653DescentFunctor (A D : SelectedV643WeakCone B) :
    SelectedV653Family A D ⥤ Pseudofunctor.StrongTrans
      (selectedV643LiftPseudo A) (selectedV643LiftPseudo D) :=
  selectedV653NormalizeFunctor A D ⋙ selectedV653FixedLiftFunctor _ _

theorem selectedV653Descent_obj {A D : SelectedV643WeakCone B}
    (T : SelectedV653Family A D) :
    (selectedV653DescentFunctor A D).obj T = selectedV653DescentEquiv A D T := rfl

/-- The two-cell lift has an explicit two-sided inverse at arbitrary
local cone endpoints. No global endpoint is part of the source data. -/
def selectedV653DescentHomEquiv {A D : SelectedV643WeakCone B}
    (T U : SelectedV653Family A D) :
    (T ⟶ U) ≃ ((selectedV653DescentFunctor A D).obj T ⟶
      (selectedV653DescentFunctor A D).obj U) :=
  (selectedV653NormalizeHomEquiv T U).trans (selectedV653FixedLiftHomEquiv _ _)

theorem selectedV653Descent_map {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (m : T ⟶ U) :
    (selectedV653DescentFunctor A D).map m = selectedV653DescentHomEquiv T U m := rfl

def selectedV653ReturnHom {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D}
    (m : (selectedV653DescentFunctor A D).obj T ⟶
      (selectedV653DescentFunctor A D).obj U) : T ⟶ U :=
  (selectedV653DescentHomEquiv T U).symm m

theorem selectedV653Return_map {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (m : T ⟶ U) :
    selectedV653ReturnHom ((selectedV653DescentFunctor A D).map m) = m :=
  (selectedV653DescentHomEquiv T U).left_inv m

theorem selectedV653Map_return {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D}
    (m : (selectedV653DescentFunctor A D).obj T ⟶
      (selectedV653DescentFunctor A D).obj U) :
    (selectedV653DescentFunctor A D).map (selectedV653ReturnHom m) = m :=
  (selectedV653DescentHomEquiv T U).right_inv m

def selectedV653FullyFaithful (A D : SelectedV643WeakCone B) :
    (selectedV653DescentFunctor A D).FullyFaithful where
  preimage m := selectedV653ReturnHom m
  map_preimage m := selectedV653Map_return m
  preimage_map m := selectedV653Return_map m

theorem selectedV653ObjectSurjective (A D : SelectedV643WeakCone B) :
    Function.Surjective (selectedV653DescentFunctor A D).obj :=
  (selectedV653DescentEquiv A D).surjective

/-- Sitewise factorization of the actual descended one-cell, including
the necessary endpoint transport. -/
theorem selectedV653Descent_leg {A D : SelectedV643WeakCone B}
    (T : SelectedV653Family A D) (s : Site) :
    HEq (selectedV645Localize ((selectedV653DescentFunctor A D).obj T) s) (T.leg s) :=
  (heq_of_eq (selectedV645Lift_fac (selectedV653Normalize A D T) s)).trans
    (selectedV653Normalize_leg T s)

/-- The localized lifted two-cell has exactly the original site
modification after dependent boundary transport. -/
theorem selectedV653DescentHom_leg {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (m : T ⟶ U) (s : Site) :
    HEq ((selectedV647LocalizeHom ((selectedV653DescentFunctor A D).map m)).leg s)
      (m.leg s) := by
  let n := selectedV653NormalizeHomEquiv T U m
  exact (selectedV653FixedHom_leg_heq
    (selectedV645ConeOfLift (selectedV653Normalize A D T))
    (selectedV645ConeOfLift (selectedV653Normalize A D U))
    (selectedV652Localize_liftHom n) s).trans (selectedV653NormalizeHom_leg m s)

theorem selectedV653Descent_map_id {A D : SelectedV643WeakCone B}
    (T : SelectedV653Family A D) :
    (selectedV653DescentFunctor A D).map (𝟙 T) =
      𝟙 ((selectedV653DescentFunctor A D).obj T) :=
  (selectedV653DescentFunctor A D).map_id T

theorem selectedV653Descent_map_comp {A D : SelectedV643WeakCone B}
    {T U V : SelectedV653Family A D} (m : T ⟶ U) (n : U ⟶ V) :
    (selectedV653DescentFunctor A D).map (m ≫ n) =
      (selectedV653DescentFunctor A D).map m ≫ (selectedV653DescentFunctor A D).map n :=
  (selectedV653DescentFunctor A D).map_comp m n

theorem selectedV653UniqueLift {A D : SelectedV643WeakCone B}
    {T U : SelectedV653Family A D} (m : T ⟶ U) :
    ∃! n : (selectedV653DescentFunctor A D).obj T ⟶
      (selectedV653DescentFunctor A D).obj U, selectedV653ReturnHom n = m := by
  refine ⟨(selectedV653DescentFunctor A D).map m, selectedV653Return_map m, ?_⟩
  intro n hn
  exact (selectedV653Map_return n).symm.trans
    (congrArg (fun x : T ⟶ U => (selectedV653DescentFunctor A D).map x) hn)

/-- Actual Hom-category equivalence with the exact descent as forward
functor. Essential surjectivity follows from the object-level inverse. -/
def selectedV653HomCategoryEquivalence (A D : SelectedV643WeakCone B) :
    SelectedV653Family A D ≌ Pseudofunctor.StrongTrans
      (selectedV643LiftPseudo A) (selectedV643LiftPseudo D) := by
  let L := selectedV653DescentFunctor A D
  let ff := selectedV653FullyFaithful A D
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨fun T => by
        obtain ⟨U, h⟩ := selectedV653ObjectSurjective A D T
        exact ⟨U, ⟨eqToIso h⟩⟩⟩ }
  exact L.asEquivalence

theorem selectedV653Equivalence_functor (A D : SelectedV643WeakCone B) :
    (selectedV653HomCategoryEquivalence A D).functor = selectedV653DescentFunctor A D := rfl

#print axioms SelectedV653Leg
#print axioms SelectedV653Family
#print axioms selectedV653Family_ext
#print axioms selectedV653ToFixed
#print axioms selectedV653FromFixed
#print axioms selectedV653ProjectedEquiv
#print axioms selectedV653TransportEquiv
#print axioms selectedV653Transport_leg
#print axioms selectedV653Normalize
#print axioms selectedV653Normalize_leg
#print axioms SelectedV653Hom
#print axioms selectedV653Hom_ext
#print axioms selectedV653ToFixedHom
#print axioms selectedV653ProjectedHomEquiv
#print axioms selectedV653HomId
#print axioms selectedV653HomComp
#print axioms selectedV653Category
#print axioms selectedV653DescentEquiv
#print axioms selectedV653TransportHomEquiv
#print axioms selectedV653TransportHom_leg
#print axioms selectedV653TransportFunctor
#print axioms selectedV653ProjectedFunctor
#print axioms selectedV653NormalizeFunctor
#print axioms selectedV653Normalize_obj
#print axioms selectedV653NormalizeHomEquiv
#print axioms selectedV653Normalize_map
#print axioms selectedV653NormalizeHom_leg
#print axioms selectedV653FixedReturn
#print axioms selectedV653FixedReturn_heq
#print axioms selectedV653FixedReturn_lift
#print axioms selectedV653FixedLift_return
#print axioms selectedV653FixedLiftHomEquiv
#print axioms selectedV653FixedLiftFunctor
#print axioms selectedV653FixedHom_leg_heq
#print axioms selectedV653DescentFunctor
#print axioms selectedV653Descent_obj
#print axioms selectedV653DescentHomEquiv
#print axioms selectedV653Descent_map
#print axioms selectedV653ReturnHom
#print axioms selectedV653Return_map
#print axioms selectedV653Map_return
#print axioms selectedV653FullyFaithful
#print axioms selectedV653ObjectSurjective
#print axioms selectedV653Descent_leg
#print axioms selectedV653DescentHom_leg
#print axioms selectedV653Descent_map_id
#print axioms selectedV653Descent_map_comp
#print axioms selectedV653UniqueLift
#print axioms selectedV653HomCategoryEquivalence
#print axioms selectedV653Equivalence_functor
end
end KUOS.Architecture.QiC60SharedEdgeV653
