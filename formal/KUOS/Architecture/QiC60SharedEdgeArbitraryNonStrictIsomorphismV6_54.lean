import KUOS.Architecture.QiC60SharedEdgeArbitraryNonStrictHomDescentV6_53

/-!
Qi v6.54 R1 candidate: close the exact-compatible non-strict bicategory
descent in one module, using the certified v6.53 arbitrary-endpoint Hom
categories, v6.48/v6.49 local compatibility and v6.52 fixed-endpoint
isomorphism. The v6.38/v6.40 strict-source construction supplies the
dependent endpoint transport pattern. Define genuine site operations;
reuse the fixed-endpoint compatibility proofs rather than redoing
coordinate descent. Assemble the strict pseudofunctor isomorphism
between genuinely non-strict bicategories, without assuming strict
pseudofunctor legs. Exact restriction compatibility remains required.
Weak-transition equivalences, weak bilimits and hyperdescent are not
claimed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV654
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV630
open KUOS.Architecture.QiC60SharedEdgeV636
open KUOS.Architecture.QiC60SharedEdgeV637
open KUOS.Architecture.QiC60SharedEdgeV643
open KUOS.Architecture.QiC60SharedEdgeV644
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open KUOS.Architecture.QiC60SharedEdgeV648
open KUOS.Architecture.QiC60SharedEdgeV649
open KUOS.Architecture.QiC60SharedEdgeV650
open KUOS.Architecture.QiC60SharedEdgeV652
open KUOS.Architecture.QiC60SharedEdgeV653
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w
variable {B : Type u} [Bicategory.{w,v} B]

section Intrinsic
variable {A D E K : SelectedV643WeakCone B}

def selectedV654Id (A : SelectedV643WeakCone B) : SelectedV653Family A A where
  leg s := Pseudofunctor.StrongTrans.id (A.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    exact heq_of_eq (congrFun ((selectedV648Id F).app_compat h a) q)
  naturality_compat := by
    intro s t h a b f q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    exact (selectedV648Id F).naturality_compat h f q

def selectedV654Comp (T : SelectedV653Family A D) (U : SelectedV653Family D E) :
    SelectedV653Family A E where
  leg s := Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
    change selectedV644ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV644ObjectEquiv (B := B)).surjective E
    change selectedV644ConeOf H = E at eH
    subst E
    exact heq_of_eq (congrFun ((selectedV648Comp (selectedV653ToFixed T) (selectedV653ToFixed U)).app_compat h a) q)
  naturality_compat := by
    intro s t h a b f q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
    change selectedV644ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV644ObjectEquiv (B := B)).surjective E
    change selectedV644ConeOf H = E at eH
    subst E
    exact (selectedV648Comp (selectedV653ToFixed T) (selectedV653ToFixed U)).naturality_compat h f q

def selectedV654WhiskerLeft (T : SelectedV653Family A D)
    {U V : SelectedV653Family D E} (m : SelectedV653Hom U V) :
    SelectedV653Hom (selectedV654Comp T U) (selectedV654Comp T V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerLeft (T.leg s) ⟨m.leg s⟩).as
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
    change selectedV644ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV644ObjectEquiv (B := B)).surjective E
    change selectedV644ConeOf H = E at eH
    subst E
    exact (selectedV648WhiskerLeft (selectedV653ToFixed T) (selectedV653ToFixedHom m)).app_compat h a q

def selectedV654WhiskerRight {T U : SelectedV653Family A D}
    (m : SelectedV653Hom T U) (V : SelectedV653Family D E) :
    SelectedV653Hom (selectedV654Comp T V) (selectedV654Comp U V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerRight ⟨m.leg s⟩ (V.leg s)).as
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
    change selectedV644ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
    change selectedV644ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV644ObjectEquiv (B := B)).surjective E
    change selectedV644ConeOf H = E at eH
    subst E
    exact (selectedV648WhiskerRight (selectedV653ToFixedHom m) (selectedV653ToFixed V)).app_compat h a q

def selectedV654Left (T : SelectedV653Family A D) :
    selectedV654Comp (selectedV654Id A) T ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
      change selectedV644ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
      change selectedV644ConeOf G = D at eG
      subst D
      exact (selectedV649Left (selectedV653ToFixed T)).hom.app_compat h a q }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
      change selectedV644ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
      change selectedV644ConeOf G = D at eG
      subst D
      exact (selectedV649Left (selectedV653ToFixed T)).inv.app_compat h a q }
  hom_inv_id := by
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).inv_hom_id

def selectedV654Right (T : SelectedV653Family A D) :
    selectedV654Comp T (selectedV654Id D) ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
      change selectedV644ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
      change selectedV644ConeOf G = D at eG
      subst D
      exact (selectedV649Right (selectedV653ToFixed T)).hom.app_compat h a q }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
      change selectedV644ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
      change selectedV644ConeOf G = D at eG
      subst D
      exact (selectedV649Right (selectedV653ToFixed T)).inv.app_compat h a q }
  hom_inv_id := by
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).inv_hom_id

def selectedV654Assoc (T : SelectedV653Family A D) (U : SelectedV653Family D E)
    (V : SelectedV653Family E K) :
    selectedV654Comp (selectedV654Comp T U) V ≅
      selectedV654Comp T (selectedV654Comp U V) where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).hom.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
      change selectedV644ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
      change selectedV644ConeOf G = D at eG
      subst D
      obtain ⟨H, eH⟩ := (selectedV644ObjectEquiv (B := B)).surjective E
      change selectedV644ConeOf H = E at eH
      subst E
      obtain ⟨I, eI⟩ := (selectedV644ObjectEquiv (B := B)).surjective K
      change selectedV644ConeOf I = K at eI
      subst K
      exact (selectedV649Assoc (selectedV653ToFixed T) (selectedV653ToFixed U) (selectedV653ToFixed V)).hom.app_compat h a q }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).inv.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV644ObjectEquiv (B := B)).surjective A
      change selectedV644ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV644ObjectEquiv (B := B)).surjective D
      change selectedV644ConeOf G = D at eG
      subst D
      obtain ⟨H, eH⟩ := (selectedV644ObjectEquiv (B := B)).surjective E
      change selectedV644ConeOf H = E at eH
      subst E
      obtain ⟨I, eI⟩ := (selectedV644ObjectEquiv (B := B)).surjective K
      change selectedV644ConeOf I = K at eI
      subst K
      exact (selectedV649Assoc (selectedV653ToFixed T) (selectedV653ToFixed U) (selectedV653ToFixed V)).inv.app_compat h a q }
  hom_inv_id := by
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a) ((V.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a) ((V.leg s).app a)).inv_hom_id

/-- Every operation has the genuine sitewise value by construction.
Only compatibility proofs use the fixed-endpoint results. -/
instance selectedV654Bicategory : Bicategory (SelectedV643WeakCone B) where
  Hom A D := SelectedV653Family A D
  id A := selectedV654Id A
  comp f g := selectedV654Comp f g
  homCategory A D := selectedV653Category (A := A) (D := D)
  whiskerLeft {_ _ _} f {_ _} m := selectedV654WhiskerLeft f m
  whiskerRight {_ _ _} {_ _} m g := selectedV654WhiskerRight m g
  associator f g h := selectedV654Assoc f g h
  leftUnitor f := selectedV654Left f
  rightUnitor f := selectedV654Right f
  whiskerLeft_id := by
    intro a b c f g
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerLeft_id ((f.leg s).app x) ((g.leg s).app x)
  whiskerLeft_comp := by
    intro a b c f g h i m n
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerLeft_comp ((f.leg s).app x) ((m.leg s).app x) ((n.leg s).app x)
  id_whiskerLeft := by
    intro a b f g m
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.id_whiskerLeft ((m.leg s).app x)
  comp_whiskerLeft := by
    intro a b c d f g h i m
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.comp_whiskerLeft ((f.leg s).app x) ((g.leg s).app x) ((m.leg s).app x)
  id_whiskerRight := by
    intro a b c f g
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.id_whiskerRight ((f.leg s).app x) ((g.leg s).app x)
  comp_whiskerRight := by
    intro a b c f g h m n i
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.comp_whiskerRight ((m.leg s).app x) ((n.leg s).app x) ((i.leg s).app x)
  whiskerRight_id := by
    intro a b f g m
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerRight_id ((m.leg s).app x)
  whiskerRight_comp := by
    intro a b c d f f' m g h
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerRight_comp ((m.leg s).app x) ((g.leg s).app x) ((h.leg s).app x)
  whisker_assoc := by
    intro a b c d f g g' m h
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whisker_assoc ((f.leg s).app x) ((m.leg s).app x) ((h.leg s).app x)
  whisker_exchange := by
    intro a b c f g h i m n
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whisker_exchange ((m.leg s).app x) ((n.leg s).app x)
  pentagon := by
    intro a b c d e f g h i
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.pentagon ((f.leg s).app x) ((g.leg s).app x) ((h.leg s).app x) ((i.leg s).app x)
  triangle := by
    intro a b c f g
    apply selectedV653Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.triangle ((f.leg s).app x) ((g.leg s).app x)

theorem selectedV654Id_leg (A : SelectedV643WeakCone B) (s : Site) :
    (selectedV654Id A).leg s = Pseudofunctor.StrongTrans.id (A.leg s) := rfl

theorem selectedV654Comp_leg (T : SelectedV653Family A D) (U : SelectedV653Family D E)
    (s : Site) : (selectedV654Comp T U).leg s =
      Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s) := rfl

theorem selectedV654HomId_leg (T : SelectedV653Family A D) (s : Site) :
    (selectedV653HomId T).leg s = Pseudofunctor.StrongTrans.Modification.id (T.leg s) := rfl

theorem selectedV654HomComp_leg {T U V : SelectedV653Family A D}
    (m : SelectedV653Hom T U) (n : SelectedV653Hom U V) (s : Site) :
    (selectedV653HomComp m n).leg s =
      Pseudofunctor.StrongTrans.Modification.vcomp (m.leg s) (n.leg s) := rfl

theorem selectedV654Left_leg (T : SelectedV653Family A D) (s : Site) :
    (selectedV654Left T).hom.leg s =
      (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).hom.as := rfl

theorem selectedV654Right_leg (T : SelectedV653Family A D) (s : Site) :
    (selectedV654Right T).hom.leg s =
      (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).hom.as := rfl

theorem selectedV654Assoc_leg (T : SelectedV653Family A D) (U : SelectedV653Family D E)
    (V : SelectedV653Family E K) (s : Site) :
    (selectedV654Assoc T U V).hom.leg s =
      (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).hom.as := rfl

theorem selectedV654WhiskerLeft_leg (T : SelectedV653Family A D)
    {U V : SelectedV653Family D E} (m : SelectedV653Hom U V) (s : Site) :
    (selectedV654WhiskerLeft T m).leg s =
      (Pseudofunctor.StrongTrans.whiskerLeft (T.leg s) ⟨m.leg s⟩).as := rfl

theorem selectedV654WhiskerRight_leg {T U : SelectedV653Family A D}
    (m : SelectedV653Hom T U) (V : SelectedV653Family D E) (s : Site) :
    (selectedV654WhiskerRight m V).leg s =
      (Pseudofunctor.StrongTrans.whiskerRight ⟨m.leg s⟩ (V.leg s)).as := rfl


end Intrinsic

/-- The two actual one-cell boundaries must agree before comparing the
site modifications. This is not untyped reflection. -/
theorem selectedV654LocalHom_heq {A D : SelectedV643WeakCone B}
    {T U T' U' : SelectedV653Family A D} (ht : T = T') (hu : U = U')
    {m : SelectedV653Hom T U} {n : SelectedV653Hom T' U'}
    (h : ∀ s : Site, HEq (m.leg s) (n.leg s)) : HEq m n := by
  subst T'
  subst U'
  exact heq_of_eq (selectedV653Hom_ext (fun s => eq_of_heq (h s)))

theorem selectedV654FixedHom_heq
    {F G : Pseudofunctor B SelectedV626GlobalObject}
    {T U T' U' : SelectedV645Family F G} (ht : T = T') (hu : U = U')
    {m : SelectedV647Hom T U} {n : SelectedV647Hom T' U'}
    (h : ∀ s : Site, HEq (m.leg s) (n.leg s)) : HEq m n := by
  subst T'
  subst U'
  exact heq_of_eq (selectedV647Hom_ext (fun s => eq_of_heq (h s)))

section Expand
variable {F G H I : Pseudofunctor B SelectedV626GlobalObject}

/-- Expand a genuine fixed-endpoint modification without altering any
site component. The endpoint objects are now actual compatible cones. -/
def selectedV654ExpandHom {T U : SelectedV645Family F G}
    (m : SelectedV647Hom T U) :
    SelectedV653Hom (selectedV653FromFixed T) (selectedV653FromFixed U) :=
  ⟨m.leg, m.app_compat⟩

theorem selectedV654Expand_id (F : Pseudofunctor B SelectedV626GlobalObject) :
    selectedV653FromFixed (selectedV648Id F) = selectedV654Id (selectedV644ConeOf F) := by
  apply selectedV653Family_ext
  intro s
  rfl

theorem selectedV654Expand_comp (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) :
    selectedV653FromFixed (selectedV648Comp T U) =
      selectedV654Comp (selectedV653FromFixed T) (selectedV653FromFixed U) := by
  apply selectedV653Family_ext
  intro s
  rfl

theorem selectedV654ExpandHom_id (T : SelectedV645Family F G) :
    selectedV654ExpandHom (selectedV647Id T) =
      selectedV653HomId (selectedV653FromFixed T) := by
  apply selectedV653Hom_ext
  intro s
  rfl

theorem selectedV654ExpandHom_comp {T U V : SelectedV645Family F G}
    (m : SelectedV647Hom T U) (n : SelectedV647Hom U V) :
    selectedV654ExpandHom (selectedV647Comp m n) =
      selectedV653HomComp (selectedV654ExpandHom m) (selectedV654ExpandHom n) := by
  apply selectedV653Hom_ext
  intro s
  rfl

theorem selectedV654ExpandHom_left (T : SelectedV645Family F G)
    {U V : SelectedV645Family G H} (m : SelectedV647Hom U V) :
    HEq (selectedV654ExpandHom (selectedV648WhiskerLeft T m))
      (selectedV654WhiskerLeft (selectedV653FromFixed T) (selectedV654ExpandHom m)) := by
  apply selectedV654LocalHom_heq (selectedV654Expand_comp T U) (selectedV654Expand_comp T V)
  intro s
  rfl

theorem selectedV654ExpandHom_right {T U : SelectedV645Family F G}
    (m : SelectedV647Hom T U) (V : SelectedV645Family G H) :
    HEq (selectedV654ExpandHom (selectedV648WhiskerRight m V))
      (selectedV654WhiskerRight (selectedV654ExpandHom m) (selectedV653FromFixed V)) := by
  apply selectedV654LocalHom_heq (selectedV654Expand_comp T V) (selectedV654Expand_comp U V)
  intro s
  rfl

theorem selectedV654ExpandLeftBoundary (T : SelectedV645Family F G) :
    selectedV653FromFixed (selectedV648Comp (selectedV648Id F) T) =
      selectedV654Comp (selectedV654Id (selectedV644ConeOf F)) (selectedV653FromFixed T) := by
  rw [selectedV654Expand_comp, selectedV654Expand_id]

theorem selectedV654ExpandRightBoundary (T : SelectedV645Family F G) :
    selectedV653FromFixed (selectedV648Comp T (selectedV648Id G)) =
      selectedV654Comp (selectedV653FromFixed T) (selectedV654Id (selectedV644ConeOf G)) := by
  rw [selectedV654Expand_comp, selectedV654Expand_id]

theorem selectedV654ExpandAssocLeftBoundary (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I) :
    selectedV653FromFixed (selectedV648Comp (selectedV648Comp T U) V) =
      selectedV654Comp (selectedV654Comp (selectedV653FromFixed T)
        (selectedV653FromFixed U)) (selectedV653FromFixed V) := by
  simp only [selectedV654Expand_comp]

theorem selectedV654ExpandAssocRightBoundary (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I) :
    selectedV653FromFixed (selectedV648Comp T (selectedV648Comp U V)) =
      selectedV654Comp (selectedV653FromFixed T)
        (selectedV654Comp (selectedV653FromFixed U) (selectedV653FromFixed V)) := by
  simp only [selectedV654Expand_comp]

theorem selectedV654ExpandHom_left_unitor (T : SelectedV645Family F G) :
    HEq (selectedV654ExpandHom (selectedV649Left T).hom)
      (selectedV654Left (selectedV653FromFixed T)).hom := by
  apply selectedV654LocalHom_heq (selectedV654ExpandLeftBoundary T) rfl
  intro s
  rfl

theorem selectedV654ExpandHom_right_unitor (T : SelectedV645Family F G) :
    HEq (selectedV654ExpandHom (selectedV649Right T).hom)
      (selectedV654Right (selectedV653FromFixed T)).hom := by
  apply selectedV654LocalHom_heq (selectedV654ExpandRightBoundary T) rfl
  intro s
  rfl

theorem selectedV654ExpandHom_assoc (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I) :
    HEq (selectedV654ExpandHom (selectedV649Assoc T U V).hom)
      (selectedV654Assoc (selectedV653FromFixed T) (selectedV653FromFixed U)
        (selectedV653FromFixed V)).hom := by
  apply selectedV654LocalHom_heq (selectedV654ExpandAssocLeftBoundary T U V)
    (selectedV654ExpandAssocRightBoundary T U V)
  intro s
  rfl

set_option backward.isDefEq.respectTransparency false in
def selectedV654ExpandCore :
    StrictPseudofunctorCore (SelectedV650Object B) (SelectedV643WeakCone B) where
  obj a := selectedV644ConeOf a.diagram
  map {a b} T := selectedV653FromFixed (F := a.diagram) (G := b.diagram) T
  map₂ {a b} {_ _} m := selectedV654ExpandHom (F := a.diagram) (G := b.diagram) m
  map₂_id := by
    intro a b T
    exact selectedV654ExpandHom_id T
  map₂_comp := by
    intro a b T U V m n
    exact selectedV654ExpandHom_comp m n
  map_id a := selectedV654Expand_id a.diagram
  map_comp {a b c} T U := selectedV654Expand_comp (F := a.diagram) (G := b.diagram) (H := c.diagram) T U
  map₂_whisker_left := by
    intro a b c T U V m
    exact selectedV636Hom_transport
      (C := SelectedV653Family (selectedV644ConeOf a.diagram) (selectedV644ConeOf c.diagram))
      (selectedV654Expand_comp T U) (selectedV654Expand_comp T V)
      (selectedV654ExpandHom_left T m)
  map₂_whisker_right := by
    intro a b c T U m V
    exact selectedV636Hom_transport
      (C := SelectedV653Family (selectedV644ConeOf a.diagram) (selectedV644ConeOf c.diagram))
      (selectedV654Expand_comp T V) (selectedV654Expand_comp U V)
      (selectedV654ExpandHom_right m V)
  map₂_left_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV653Family (selectedV644ConeOf a.diagram) (selectedV644ConeOf b.diagram))
        (selectedV654ExpandLeftBoundary T) rfl (selectedV654ExpandHom_left_unitor T))
  map₂_right_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV653Family (selectedV644ConeOf a.diagram) (selectedV644ConeOf b.diagram))
        (selectedV654ExpandRightBoundary T) rfl (selectedV654ExpandHom_right_unitor T))
  map₂_associator := by
    intro a b c d T U V
    exact selectedV636Hom_transport
      (C := SelectedV653Family (selectedV644ConeOf a.diagram) (selectedV644ConeOf d.diagram))
      (selectedV654ExpandAssocLeftBoundary T U V)
      (selectedV654ExpandAssocRightBoundary T U V) (selectedV654ExpandHom_assoc T U V)

def selectedV654Expand : StrictPseudofunctor (SelectedV650Object B) (SelectedV643WeakCone B) :=
  StrictPseudofunctor.mk' (selectedV654ExpandCore (B := B))

end Expand

section Normalize
variable {A D E K : SelectedV643WeakCone B}
variable {F G H I : Pseudofunctor B SelectedV626GlobalObject}

/-- Normalize at arbitrary explicitly witnessed projected endpoints.
The canonical choice below is exactly the v6.39 normalization functor. -/
def selectedV654AtFunctor (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) :
    SelectedV653Family A D ⥤ SelectedV645Family F G :=
  selectedV653TransportFunctor h k ⋙ selectedV653ProjectedFunctor F G

theorem selectedV654At_id (h : A = selectedV644ConeOf F) :
    (selectedV654AtFunctor h h).obj (selectedV654Id A) = selectedV648Id F := by
  subst A
  apply selectedV645Family_ext
  intro s
  rfl

theorem selectedV654At_comp (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (l : E = selectedV644ConeOf H)
    (T : SelectedV653Family A D) (U : SelectedV653Family D E) :
    (selectedV654AtFunctor h l).obj (selectedV654Comp T U) =
      selectedV648Comp ((selectedV654AtFunctor h k).obj T)
        ((selectedV654AtFunctor k l).obj U) := by
  subst A
  subst D
  subst E
  apply selectedV645Family_ext
  intro s
  rfl

theorem selectedV654At_left (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (l : E = selectedV644ConeOf H)
    (T : SelectedV653Family A D) {U V : SelectedV653Family D E}
    (m : SelectedV653Hom U V) :
    HEq ((selectedV654AtFunctor h l).map (selectedV654WhiskerLeft T m))
      (selectedV648WhiskerLeft ((selectedV654AtFunctor h k).obj T)
        ((selectedV654AtFunctor k l).map m)) := by
  apply selectedV654FixedHom_heq (selectedV654At_comp h k l T U)
    (selectedV654At_comp h k l T V)
  intro s
  subst A
  subst D
  subst E
  rfl

theorem selectedV654At_right (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (l : E = selectedV644ConeOf H)
    {T U : SelectedV653Family A D} (m : SelectedV653Hom T U)
    (V : SelectedV653Family D E) :
    HEq ((selectedV654AtFunctor h l).map (selectedV654WhiskerRight m V))
      (selectedV648WhiskerRight ((selectedV654AtFunctor h k).map m)
        ((selectedV654AtFunctor k l).obj V)) := by
  apply selectedV654FixedHom_heq (selectedV654At_comp h k l T V)
    (selectedV654At_comp h k l U V)
  intro s
  subst A
  subst D
  subst E
  rfl

theorem selectedV654AtLeftBoundary (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (T : SelectedV653Family A D) :
    (selectedV654AtFunctor h k).obj (selectedV654Comp (selectedV654Id A) T) =
      selectedV648Comp (selectedV648Id F) ((selectedV654AtFunctor h k).obj T) := by
  rw [selectedV654At_comp h h k, selectedV654At_id]

theorem selectedV654AtRightBoundary (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (T : SelectedV653Family A D) :
    (selectedV654AtFunctor h k).obj (selectedV654Comp T (selectedV654Id D)) =
      selectedV648Comp ((selectedV654AtFunctor h k).obj T) (selectedV648Id G) := by
  rw [selectedV654At_comp h k k, selectedV654At_id]

theorem selectedV654AtAssocLeftBoundary (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (l : E = selectedV644ConeOf H)
    (j : K = selectedV644ConeOf I) (T : SelectedV653Family A D)
    (U : SelectedV653Family D E) (V : SelectedV653Family E K) :
    (selectedV654AtFunctor h j).obj (selectedV654Comp (selectedV654Comp T U) V) =
      selectedV648Comp (selectedV648Comp ((selectedV654AtFunctor h k).obj T)
        ((selectedV654AtFunctor k l).obj U)) ((selectedV654AtFunctor l j).obj V) := by
  rw [selectedV654At_comp h l j, selectedV654At_comp h k l]

theorem selectedV654AtAssocRightBoundary (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (l : E = selectedV644ConeOf H)
    (j : K = selectedV644ConeOf I) (T : SelectedV653Family A D)
    (U : SelectedV653Family D E) (V : SelectedV653Family E K) :
    (selectedV654AtFunctor h j).obj (selectedV654Comp T (selectedV654Comp U V)) =
      selectedV648Comp ((selectedV654AtFunctor h k).obj T)
        (selectedV648Comp ((selectedV654AtFunctor k l).obj U)
          ((selectedV654AtFunctor l j).obj V)) := by
  rw [selectedV654At_comp h k j, selectedV654At_comp k l j]

theorem selectedV654At_left_unitor (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (T : SelectedV653Family A D) :
    HEq ((selectedV654AtFunctor h k).map (selectedV654Left T).hom)
      (selectedV649Left ((selectedV654AtFunctor h k).obj T)).hom := by
  apply selectedV654FixedHom_heq (selectedV654AtLeftBoundary h k T) rfl
  intro s
  subst A
  subst D
  rfl

theorem selectedV654At_right_unitor (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (T : SelectedV653Family A D) :
    HEq ((selectedV654AtFunctor h k).map (selectedV654Right T).hom)
      (selectedV649Right ((selectedV654AtFunctor h k).obj T)).hom := by
  apply selectedV654FixedHom_heq (selectedV654AtRightBoundary h k T) rfl
  intro s
  subst A
  subst D
  rfl

theorem selectedV654At_assoc (h : A = selectedV644ConeOf F)
    (k : D = selectedV644ConeOf G) (l : E = selectedV644ConeOf H)
    (j : K = selectedV644ConeOf I) (T : SelectedV653Family A D)
    (U : SelectedV653Family D E) (V : SelectedV653Family E K) :
    HEq ((selectedV654AtFunctor h j).map (selectedV654Assoc T U V).hom)
      (selectedV649Assoc ((selectedV654AtFunctor h k).obj T)
        ((selectedV654AtFunctor k l).obj U) ((selectedV654AtFunctor l j).obj V)).hom := by
  apply selectedV654FixedHom_heq (selectedV654AtAssocLeftBoundary h k l j T U V)
    (selectedV654AtAssocRightBoundary h k l j T U V)
  intro s
  subst A
  subst D
  subst E
  subst K
  rfl

end Normalize

set_option backward.isDefEq.respectTransparency false in
def selectedV654NormalizeCore :
    StrictPseudofunctorCore (SelectedV643WeakCone B) (SelectedV650Object B) where
  obj A := ⟨selectedV643LiftPseudo A⟩
  map {A D} T := (selectedV653NormalizeFunctor A D).obj T
  map₂ {A D} {_ _} m := (selectedV653NormalizeFunctor A D).map m
  map₂_id := by
    intro A D T
    exact (selectedV653NormalizeFunctor A D).map_id T
  map₂_comp := by
    intro A D T U V m n
    exact (selectedV653NormalizeFunctor A D).map_comp m n
  map_id A := selectedV654At_id (selectedV644ConeOf_lift A).symm
  map_comp {A D E} T U := selectedV654At_comp
    (selectedV644ConeOf_lift A).symm (selectedV644ConeOf_lift D).symm
    (selectedV644ConeOf_lift E).symm T U
  map₂_whisker_left := by
    intro A D E T U V m
    let h := (selectedV644ConeOf_lift A).symm
    let k := (selectedV644ConeOf_lift D).symm
    let l := (selectedV644ConeOf_lift E).symm
    exact selectedV636Hom_transport
      (C := SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo E))
      (selectedV654At_comp h k l T U) (selectedV654At_comp h k l T V)
      (selectedV654At_left h k l T m)
  map₂_whisker_right := by
    intro A D E T U m V
    let h := (selectedV644ConeOf_lift A).symm
    let k := (selectedV644ConeOf_lift D).symm
    let l := (selectedV644ConeOf_lift E).symm
    exact selectedV636Hom_transport
      (C := SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo E))
      (selectedV654At_comp h k l T V) (selectedV654At_comp h k l U V)
      (selectedV654At_right h k l m V)
  map₂_left_unitor := by
    intro A D T
    let h := (selectedV644ConeOf_lift A).symm
    let k := (selectedV644ConeOf_lift D).symm
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo D))
        (selectedV654AtLeftBoundary h k T) rfl (selectedV654At_left_unitor h k T))
  map₂_right_unitor := by
    intro A D T
    let h := (selectedV644ConeOf_lift A).symm
    let k := (selectedV644ConeOf_lift D).symm
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport
        (C := SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo D))
        (selectedV654AtRightBoundary h k T) rfl (selectedV654At_right_unitor h k T))
  map₂_associator := by
    intro A D E K T U V
    let h := (selectedV644ConeOf_lift A).symm
    let k := (selectedV644ConeOf_lift D).symm
    let l := (selectedV644ConeOf_lift E).symm
    let j := (selectedV644ConeOf_lift K).symm
    exact selectedV636Hom_transport
      (C := SelectedV645Family (selectedV643LiftPseudo A) (selectedV643LiftPseudo K))
      (selectedV654AtAssocLeftBoundary h k l j T U V)
      (selectedV654AtAssocRightBoundary h k l j T U V) (selectedV654At_assoc h k l j T U V)

def selectedV654Normalize : StrictPseudofunctor (SelectedV643WeakCone B) (SelectedV650Object B) :=
  StrictPseudofunctor.mk' (selectedV654NormalizeCore (B := B))

/-- Exact inverse on arbitrary local endpoints, keeping all dependency
transports until the endpoint equations have been eliminated. -/
theorem selectedV654At_return {A D : SelectedV643WeakCone B}
    {F G : Pseudofunctor B SelectedV626GlobalObject}
    (h : A = selectedV644ConeOf F) (k : D = selectedV644ConeOf G)
    (T : SelectedV653Family A D) :
    HEq (selectedV653FromFixed ((selectedV654AtFunctor h k).obj T)) T := by
  subst A
  subst D
  apply heq_of_eq
  apply selectedV653Family_ext
  intro s
  rfl

theorem selectedV654At_returnHom {A D : SelectedV643WeakCone B}
    {F G : Pseudofunctor B SelectedV626GlobalObject}
    (h : A = selectedV644ConeOf F) (k : D = selectedV644ConeOf G)
    {T U : SelectedV653Family A D} (m : SelectedV653Hom T U) :
    HEq (selectedV654ExpandHom ((selectedV654AtFunctor h k).map m)) m := by
  subst A
  subst D
  apply selectedV654LocalHom_heq
    (eq_of_heq (selectedV654At_return rfl rfl T))
    (eq_of_heq (selectedV654At_return rfl rfl U))
  intro s
  rfl

/-- Exact inverse at the original fixed endpoints. The two actual
pseudofunctor endpoint equalities are essential here. -/
theorem selectedV654At_expand
    {F G F' G' : Pseudofunctor B SelectedV626GlobalObject}
    (eF : F = F') (eG : G = G')
    (h : selectedV644ConeOf F = selectedV644ConeOf F')
    (k : selectedV644ConeOf G = selectedV644ConeOf G')
    (T : SelectedV645Family F G) :
    HEq ((selectedV654AtFunctor h k).obj (selectedV653FromFixed T)) T := by
  subst F'
  subst G'
  apply heq_of_eq
  apply selectedV645Family_ext
  intro s
  rfl

theorem selectedV654At_expandHom
    {F G F' G' : Pseudofunctor B SelectedV626GlobalObject}
    (eF : F = F') (eG : G = G')
    (h : selectedV644ConeOf F = selectedV644ConeOf F')
    (k : selectedV644ConeOf G = selectedV644ConeOf G')
    {T U : SelectedV645Family F G} (m : SelectedV647Hom T U) :
    HEq ((selectedV654AtFunctor h k).map (selectedV654ExpandHom m)) m := by
  subst F'
  subst G'
  apply selectedV654FixedHom_heq
    (eq_of_heq (selectedV654At_expand rfl rfl rfl rfl T))
    (eq_of_heq (selectedV654At_expand rfl rfl rfl rfl U))
  intro s
  rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV654Normalize_comp_expand :
    (selectedV654Normalize (B := B)).comp (selectedV654Expand (B := B)) =
      StrictPseudofunctor.id (SelectedV643WeakCone B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext A
    exact selectedV644ConeOf_lift A
  · intro A D T
    exact selectedV654At_return (selectedV644ConeOf_lift A).symm
      (selectedV644ConeOf_lift D).symm T
  · intro A D T U m
    exact selectedV654At_returnHom (selectedV644ConeOf_lift A).symm
      (selectedV644ConeOf_lift D).symm m

set_option backward.isDefEq.respectTransparency false in
theorem selectedV654Expand_comp_normalize :
    (selectedV654Expand (B := B)).comp (selectedV654Normalize (B := B)) =
      StrictPseudofunctor.id (SelectedV650Object B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext a
    cases a with
    | mk F => exact congrArg (fun X => (⟨X⟩ : SelectedV650Object B)) (selectedV644Lift_coneOf F)
  · intro a b T
    exact selectedV654At_expand (selectedV644Lift_coneOf a.diagram).symm
      (selectedV644Lift_coneOf b.diagram).symm
      (selectedV644ConeOf_lift (selectedV644ConeOf a.diagram)).symm
      (selectedV644ConeOf_lift (selectedV644ConeOf b.diagram)).symm T
  · intro a b T U m
    exact selectedV654At_expandHom (selectedV644Lift_coneOf a.diagram).symm
      (selectedV644Lift_coneOf b.diagram).symm
      (selectedV644ConeOf_lift (selectedV644ConeOf a.diagram)).symm
      (selectedV644ConeOf_lift (selectedV644ConeOf b.diagram)).symm m

def selectedV654Localization :
    StrictPseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV643WeakCone B) :=
  (selectedV652Localization (B := B)).comp (selectedV654Expand (B := B))

def selectedV654Descent :
    StrictPseudofunctor (SelectedV643WeakCone B) (Pseudofunctor B SelectedV626GlobalObject) :=
  (selectedV654Normalize (B := B)).comp (selectedV652Descent (B := B))

theorem selectedV654Descent_obj (A : SelectedV643WeakCone B) :
    (selectedV654Descent (B := B)).obj A = selectedV643LiftPseudo A := rfl

theorem selectedV654Descent_map {A D : SelectedV643WeakCone B}
    (T : A ⟶ D) :
    (selectedV654Descent (B := B)).map T = (selectedV653DescentFunctor A D).obj T := rfl

theorem selectedV654Descent_mapTwo {A D : SelectedV643WeakCone B}
    {T U : A ⟶ D} (m : T ⟶ U) :
    (selectedV654Descent (B := B)).map₂ m = (selectedV653DescentFunctor A D).map m := rfl

theorem selectedV654Localization_comp_descent :
    (selectedV654Localization (B := B)).comp (selectedV654Descent (B := B)) =
      StrictPseudofunctor.id (Pseudofunctor B SelectedV626GlobalObject) := by
  unfold selectedV654Localization selectedV654Descent
  rw [← selectedV630Strict_comp_assoc
    ((selectedV652Localization (B := B)).comp (selectedV654Expand (B := B)))
    (selectedV654Normalize (B := B)) (selectedV652Descent (B := B))]
  rw [selectedV630Strict_comp_assoc (selectedV652Localization (B := B))
    (selectedV654Expand (B := B)) (selectedV654Normalize (B := B))]
  rw [selectedV654Expand_comp_normalize, selectedV630Strict_comp_id,
    selectedV652Localization_comp_descent]

theorem selectedV654Descent_comp_localization :
    (selectedV654Descent (B := B)).comp (selectedV654Localization (B := B)) =
      StrictPseudofunctor.id (SelectedV643WeakCone B) := by
  unfold selectedV654Localization selectedV654Descent
  rw [← selectedV630Strict_comp_assoc
    ((selectedV654Normalize (B := B)).comp (selectedV652Descent (B := B)))
    (selectedV652Localization (B := B)) (selectedV654Expand (B := B))]
  rw [selectedV630Strict_comp_assoc (selectedV654Normalize (B := B))
    (selectedV652Descent (B := B)) (selectedV652Localization (B := B))]
  rw [selectedV652Descent_comp_localization, selectedV630Strict_comp_id,
    selectedV654Normalize_comp_expand]

/-- Exact strict inverse data for the intrinsic arbitrary-cone
bicategory and the actual global bicategory. -/
universe uF uI

/-- The record container has no dependence on a chosen bicategory.
All original inverse laws are retained as explicit relation arguments. -/
structure SelectedV654InverseData (F : Type uF) (I : Type uI)
    (left right : F → I → Prop) where
  forward : F
  inverse : I
  forward_inverse : left forward inverse
  inverse_forward : right forward inverse

/-- The same exact inverse data specialized to the actual two bicategories.
Keep the instance dependencies in a reducible definition rather than
hiding them in the fields of an imported inductive type. -/
abbrev SelectedV654NonStrictIsomorphism (B : Type u) [Bicategory.{w,v} B] :=
  SelectedV654InverseData
    (StrictPseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV643WeakCone B))
    (StrictPseudofunctor (SelectedV643WeakCone B) (Pseudofunctor B SelectedV626GlobalObject))
    (fun forward inverse => forward.comp inverse = StrictPseudofunctor.id (Pseudofunctor B SelectedV626GlobalObject))
    (fun forward inverse => inverse.comp forward = StrictPseudofunctor.id (SelectedV643WeakCone B))

def selectedV654NonStrictIsomorphism : SelectedV654NonStrictIsomorphism B where
  forward := selectedV654Localization
  inverse := selectedV654Descent
  forward_inverse := selectedV654Localization_comp_descent
  inverse_forward := selectedV654Descent_comp_localization

#print axioms selectedV654Id
#print axioms selectedV654Comp
#print axioms selectedV654WhiskerLeft
#print axioms selectedV654WhiskerRight
#print axioms selectedV654Left
#print axioms selectedV654Right
#print axioms selectedV654Assoc
#print axioms selectedV654Bicategory
#print axioms selectedV654Id_leg
#print axioms selectedV654Comp_leg
#print axioms selectedV654HomId_leg
#print axioms selectedV654HomComp_leg
#print axioms selectedV654Left_leg
#print axioms selectedV654Right_leg
#print axioms selectedV654Assoc_leg
#print axioms selectedV654WhiskerLeft_leg
#print axioms selectedV654WhiskerRight_leg
#print axioms selectedV654LocalHom_heq
#print axioms selectedV654FixedHom_heq
#print axioms selectedV654ExpandHom
#print axioms selectedV654Expand_id
#print axioms selectedV654Expand_comp
#print axioms selectedV654ExpandHom_id
#print axioms selectedV654ExpandHom_comp
#print axioms selectedV654ExpandHom_left
#print axioms selectedV654ExpandHom_right
#print axioms selectedV654ExpandLeftBoundary
#print axioms selectedV654ExpandRightBoundary
#print axioms selectedV654ExpandAssocLeftBoundary
#print axioms selectedV654ExpandAssocRightBoundary
#print axioms selectedV654ExpandHom_left_unitor
#print axioms selectedV654ExpandHom_right_unitor
#print axioms selectedV654ExpandHom_assoc
#print axioms selectedV654ExpandCore
#print axioms selectedV654Expand
#print axioms selectedV654AtFunctor
#print axioms selectedV654At_id
#print axioms selectedV654At_comp
#print axioms selectedV654At_left
#print axioms selectedV654At_right
#print axioms selectedV654AtLeftBoundary
#print axioms selectedV654AtRightBoundary
#print axioms selectedV654AtAssocLeftBoundary
#print axioms selectedV654AtAssocRightBoundary
#print axioms selectedV654At_left_unitor
#print axioms selectedV654At_right_unitor
#print axioms selectedV654At_assoc
#print axioms selectedV654NormalizeCore
#print axioms selectedV654Normalize
#print axioms selectedV654At_return
#print axioms selectedV654At_returnHom
#print axioms selectedV654At_expand
#print axioms selectedV654At_expandHom
#print axioms selectedV654Normalize_comp_expand
#print axioms selectedV654Expand_comp_normalize
#print axioms selectedV654Localization
#print axioms selectedV654Descent
#print axioms selectedV654Descent_obj
#print axioms selectedV654Descent_map
#print axioms selectedV654Descent_mapTwo
#print axioms selectedV654Localization_comp_descent
#print axioms selectedV654Descent_comp_localization
#print axioms SelectedV654InverseData
#print axioms SelectedV654NonStrictIsomorphism
#print axioms selectedV654NonStrictIsomorphism
end
end KUOS.Architecture.QiC60SharedEdgeV654
