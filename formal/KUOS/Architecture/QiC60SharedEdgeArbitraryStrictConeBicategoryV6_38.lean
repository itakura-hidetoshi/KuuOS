import KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37

/-!
Qi v6.38 R1: genuine strict compatible cones as independent objects.
Actual site strong transformations and modifications carry overlap
compatibility with dependent boundaries. Reuse fixed-endpoint descent
only to prove compatibility, not to define the site operations.
No weak cone, bilimit, higher strictification or historical F125 claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV638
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
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w
variable {B : Type u} [Bicategory.{w,v} B]

abbrev SelectedV638Leg (A D : SelectedV628StrictCone B) (s : Site) :=
  Pseudofunctor.StrongTrans (A.leg s).toPseudofunctor (D.leg s).toPseudofunctor

/-- No global endpoint is part of the data. Dependent coordinate
boundaries are retained even when the cone legs are not definitional projections. -/
structure SelectedV638Family (A D : SelectedV628StrictCone B) where
  leg : (s : Site) → SelectedV638Leg A D s
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    HEq ((leg s).app a (selectedV623Include h q)) ((leg t).app a q)
  naturality_compat : ∀ {s t : Site} (h : s ≤ t) {a b : B} (f : a ⟶ b)
    (q : SelectedV623Over t),
    HEq (((leg s).naturality f).hom (selectedV623Include h q))
        (((leg t).naturality f).hom q)

theorem selectedV638Family_ext {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} (h : ∀ s, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht hn =>
    cases U with
    | mk z hz hm =>
      change ∀ s, t s = z s at h
      have E : t = z := funext h
      subst z
      rfl

def selectedV638ToFixed {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    (T : SelectedV638Family (selectedV628ConeOf F) (selectedV628ConeOf G)) :
    SelectedV631Family F G where
  leg := T.leg
  app_compat := by
    intro s t h a
    funext q
    exact eq_of_heq (T.app_compat h a q)
  naturality_compat := T.naturality_compat

def selectedV638FromFixed {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    (T : SelectedV631Family F G) :
    SelectedV638Family (selectedV628ConeOf F) (selectedV628ConeOf G) where
  leg := T.leg
  app_compat := by
    intro s t h a q
    exact heq_of_eq (congrFun (T.app_compat h a) q)
  naturality_compat := T.naturality_compat

def selectedV638ProjectedEquiv (F G : StrictPseudofunctor B SelectedV626GlobalObject) :
    SelectedV638Family (selectedV628ConeOf F) (selectedV628ConeOf G) ≃
      SelectedV631Family F G where
  toFun := selectedV638ToFixed
  invFun := selectedV638FromFixed
  left_inv T := by
    apply selectedV638Family_ext
    intro s
    rfl
  right_inv T := by
    apply selectedV631Family_ext
    intro s
    rfl

/-- Exact transport uses both certified endpoint equalities. -/
def selectedV638TransportEquiv {A D A' D' : SelectedV628StrictCone B}
    (h : A = A') (k : D = D') :
    SelectedV638Family A D ≃ SelectedV638Family A' D' := by
  subst A'
  subst D'
  exact Equiv.refl _

theorem selectedV638Transport_leg {A D A' D' : SelectedV628StrictCone B}
    (h : A = A') (k : D = D') (T : SelectedV638Family A D) (s : Site) :
    HEq ((selectedV638TransportEquiv h k T).leg s) (T.leg s) := by
  subst A'
  subst D'
  rfl

def selectedV638Normalize (A D : SelectedV628StrictCone B) :
    SelectedV638Family A D ≃
      SelectedV631Family (selectedV629LiftStrict A) (selectedV629LiftStrict D) :=
  (selectedV638TransportEquiv (selectedV630ConeOfLift A).symm
    (selectedV630ConeOfLift D).symm).trans (selectedV638ProjectedEquiv _ _)

theorem selectedV638Normalize_leg {A D : SelectedV628StrictCone B}
    (T : SelectedV638Family A D) (s : Site) :
    HEq ((selectedV638Normalize A D T).leg s) (T.leg s) :=
  selectedV638Transport_leg (selectedV630ConeOfLift A).symm
    (selectedV630ConeOfLift D).symm T s

structure SelectedV638Hom {A D : SelectedV628StrictCone B}
    (T U : SelectedV638Family A D) where
  leg : (s : Site) → Pseudofunctor.StrongTrans.Modification (T.leg s) (U.leg s)
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    HEq ((leg s).app a (selectedV623Include h q)) ((leg t).app a q)

theorem selectedV638Hom_ext {A D : SelectedV628StrictCone B}
    {T U : SelectedV638Family A D} {m n : SelectedV638Hom T U}
    (h : ∀ s, m.leg s = n.leg s) : m = n := by
  cases m with
  | mk m hm =>
    cases n with
    | mk n hn =>
      change ∀ s, m s = n s at h
      have E : m = n := funext h
      subst n
      rfl

def selectedV638ToFixedHom {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    {T U : SelectedV638Family (selectedV628ConeOf F) (selectedV628ConeOf G)}
    (m : SelectedV638Hom T U) :
    SelectedV633Hom (selectedV638ToFixed T) (selectedV638ToFixed U) where
  leg := m.leg
  app_compat := m.app_compat

def selectedV638ProjectedHomEquiv {F G : StrictPseudofunctor B SelectedV626GlobalObject}
    (T U : SelectedV638Family (selectedV628ConeOf F) (selectedV628ConeOf G)) :
    SelectedV638Hom T U ≃ SelectedV633Hom (selectedV638ToFixed T) (selectedV638ToFixed U) where
  toFun := selectedV638ToFixedHom
  invFun m := ⟨m.leg, m.app_compat⟩
  left_inv m := by
    apply selectedV638Hom_ext
    intro s
    rfl
  right_inv m := by
    apply selectedV633Hom_ext
    intro s
    rfl

variable {A D E K : SelectedV628StrictCone B}

def selectedV638HomId (T : SelectedV638Family A D) : SelectedV638Hom T T where
  leg s := Pseudofunctor.StrongTrans.Modification.id (T.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
    change selectedV628ConeOf G = D at eG
    subst D
    exact (selectedV633Id (selectedV638ToFixed T)).app_compat h a q

def selectedV638HomComp {T U V : SelectedV638Family A D}
    (m : SelectedV638Hom T U) (n : SelectedV638Hom U V) : SelectedV638Hom T V where
  leg s := Pseudofunctor.StrongTrans.Modification.vcomp (m.leg s) (n.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
    change selectedV628ConeOf G = D at eG
    subst D
    exact (selectedV633Comp (selectedV638ToFixedHom m) (selectedV638ToFixedHom n)).app_compat h a q

instance selectedV638Category : Category (SelectedV638Family A D) where
  Hom := SelectedV638Hom
  id := selectedV638HomId
  comp := selectedV638HomComp
  id_comp := by
    intro T U m
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.id_comp _
  comp_id := by
    intro T U m
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.comp_id _
  assoc := by
    intro T U V W m n k
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Category.assoc _ _ _

def selectedV638Id (A : SelectedV628StrictCone B) : SelectedV638Family A A where
  leg s := Pseudofunctor.StrongTrans.id (A.leg s).toPseudofunctor
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    exact heq_of_eq (congrFun ((selectedV634Id F).app_compat h a) q)
  naturality_compat := by
    intro s t h a b f q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    exact (selectedV634Id F).naturality_compat h f q

def selectedV638Comp (T : SelectedV638Family A D) (U : SelectedV638Family D E) :
    SelectedV638Family A E where
  leg s := Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s)
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
    change selectedV628ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV630StrictConeEquiv (B := B)).surjective E
    change selectedV628ConeOf H = E at eH
    subst E
    exact heq_of_eq (congrFun ((selectedV634Comp (selectedV638ToFixed T) (selectedV638ToFixed U)).app_compat h a) q)
  naturality_compat := by
    intro s t h a b f q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
    change selectedV628ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV630StrictConeEquiv (B := B)).surjective E
    change selectedV628ConeOf H = E at eH
    subst E
    exact (selectedV634Comp (selectedV638ToFixed T) (selectedV638ToFixed U)).naturality_compat h f q

def selectedV638WhiskerLeft (T : SelectedV638Family A D)
    {U V : SelectedV638Family D E} (m : SelectedV638Hom U V) :
    SelectedV638Hom (selectedV638Comp T U) (selectedV638Comp T V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerLeft (T.leg s) ⟨m.leg s⟩).as
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
    change selectedV628ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV630StrictConeEquiv (B := B)).surjective E
    change selectedV628ConeOf H = E at eH
    subst E
    exact (selectedV634WhiskerLeft (selectedV638ToFixed T) (selectedV638ToFixedHom m)).app_compat h a q

def selectedV638WhiskerRight {T U : SelectedV638Family A D}
    (m : SelectedV638Hom T U) (V : SelectedV638Family D E) :
    SelectedV638Hom (selectedV638Comp T V) (selectedV638Comp U V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerRight ⟨m.leg s⟩ (V.leg s)).as
  app_compat := by
    intro s t h a q
    obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
    change selectedV628ConeOf F = A at eF
    subst A
    obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
    change selectedV628ConeOf G = D at eG
    subst D
    obtain ⟨H, eH⟩ := (selectedV630StrictConeEquiv (B := B)).surjective E
    change selectedV628ConeOf H = E at eH
    subst E
    exact (selectedV634WhiskerRight (selectedV638ToFixedHom m) (selectedV638ToFixed V)).app_compat h a q

def selectedV638Left (T : SelectedV638Family A D) :
    selectedV638Comp (selectedV638Id A) T ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
      change selectedV628ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
      change selectedV628ConeOf G = D at eG
      subst D
      exact (selectedV635Left (selectedV638ToFixed T)).hom.app_compat h a q }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
      change selectedV628ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
      change selectedV628ConeOf G = D at eG
      subst D
      exact (selectedV635Left (selectedV638ToFixed T)).inv.app_compat h a q }
  hom_inv_id := by
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).inv_hom_id

def selectedV638Right (T : SelectedV638Family A D) :
    selectedV638Comp T (selectedV638Id D) ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
      change selectedV628ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
      change selectedV628ConeOf G = D at eG
      subst D
      exact (selectedV635Right (selectedV638ToFixed T)).hom.app_compat h a q }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
      change selectedV628ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
      change selectedV628ConeOf G = D at eG
      subst D
      exact (selectedV635Right (selectedV638ToFixed T)).inv.app_compat h a q }
  hom_inv_id := by
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).inv_hom_id

def selectedV638Assoc (T : SelectedV638Family A D) (U : SelectedV638Family D E)
    (V : SelectedV638Family E K) :
    selectedV638Comp (selectedV638Comp T U) V ≅
      selectedV638Comp T (selectedV638Comp U V) where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).hom.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
      change selectedV628ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
      change selectedV628ConeOf G = D at eG
      subst D
      obtain ⟨H, eH⟩ := (selectedV630StrictConeEquiv (B := B)).surjective E
      change selectedV628ConeOf H = E at eH
      subst E
      obtain ⟨I, eI⟩ := (selectedV630StrictConeEquiv (B := B)).surjective K
      change selectedV628ConeOf I = K at eI
      subst K
      exact (selectedV635Assoc (selectedV638ToFixed T) (selectedV638ToFixed U) (selectedV638ToFixed V)).hom.app_compat h a q }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).inv.as
    app_compat := by
      intro s t h a q
      obtain ⟨F, eF⟩ := (selectedV630StrictConeEquiv (B := B)).surjective A
      change selectedV628ConeOf F = A at eF
      subst A
      obtain ⟨G, eG⟩ := (selectedV630StrictConeEquiv (B := B)).surjective D
      change selectedV628ConeOf G = D at eG
      subst D
      obtain ⟨H, eH⟩ := (selectedV630StrictConeEquiv (B := B)).surjective E
      change selectedV628ConeOf H = E at eH
      subst E
      obtain ⟨I, eI⟩ := (selectedV630StrictConeEquiv (B := B)).surjective K
      change selectedV628ConeOf I = K at eI
      subst K
      exact (selectedV635Assoc (selectedV638ToFixed T) (selectedV638ToFixed U) (selectedV638ToFixed V)).inv.app_compat h a q }
  hom_inv_id := by
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a) ((V.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a) ((V.leg s).app a)).inv_hom_id

/-- Every operation has the genuine sitewise value by construction.
Only compatibility proofs use the fixed-endpoint results. -/
instance selectedV638Bicategory : Bicategory (SelectedV628StrictCone B) where
  Hom A D := SelectedV638Family A D
  id A := selectedV638Id A
  comp f g := selectedV638Comp f g
  homCategory A D := selectedV638Category (A := A) (D := D)
  whiskerLeft {_ _ _} f {_ _} m := selectedV638WhiskerLeft f m
  whiskerRight {_ _ _} {_ _} m g := selectedV638WhiskerRight m g
  associator f g h := selectedV638Assoc f g h
  leftUnitor f := selectedV638Left f
  rightUnitor f := selectedV638Right f
  whiskerLeft_id := by
    intro a b c f g
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerLeft_id ((f.leg s).app x) ((g.leg s).app x)
  whiskerLeft_comp := by
    intro a b c f g h i m n
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerLeft_comp ((f.leg s).app x) ((m.leg s).app x) ((n.leg s).app x)
  id_whiskerLeft := by
    intro a b f g m
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.id_whiskerLeft ((m.leg s).app x)
  comp_whiskerLeft := by
    intro a b c d f g h i m
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.comp_whiskerLeft ((f.leg s).app x) ((g.leg s).app x) ((m.leg s).app x)
  id_whiskerRight := by
    intro a b c f g
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.id_whiskerRight ((f.leg s).app x) ((g.leg s).app x)
  comp_whiskerRight := by
    intro a b c f g h m n i
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.comp_whiskerRight ((m.leg s).app x) ((n.leg s).app x) ((i.leg s).app x)
  whiskerRight_id := by
    intro a b f g m
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerRight_id ((m.leg s).app x)
  whiskerRight_comp := by
    intro a b c d f f' m g h
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whiskerRight_comp ((m.leg s).app x) ((g.leg s).app x) ((h.leg s).app x)
  whisker_assoc := by
    intro a b c d f g g' m h
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whisker_assoc ((f.leg s).app x) ((m.leg s).app x) ((h.leg s).app x)
  whisker_exchange := by
    intro a b c f g h i m n
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.whisker_exchange ((m.leg s).app x) ((n.leg s).app x)
  pentagon := by
    intro a b c d e f g h i
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.pentagon ((f.leg s).app x) ((g.leg s).app x) ((h.leg s).app x) ((i.leg s).app x)
  triangle := by
    intro a b c f g
    apply selectedV638Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext x
    exact Bicategory.triangle ((f.leg s).app x) ((g.leg s).app x)

theorem selectedV638Id_leg (A : SelectedV628StrictCone B) (s : Site) :
    (selectedV638Id A).leg s = Pseudofunctor.StrongTrans.id (A.leg s).toPseudofunctor := rfl

theorem selectedV638Comp_leg (T : SelectedV638Family A D) (U : SelectedV638Family D E)
    (s : Site) : (selectedV638Comp T U).leg s =
      Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s) := rfl

theorem selectedV638HomId_leg (T : SelectedV638Family A D) (s : Site) :
    (selectedV638HomId T).leg s = Pseudofunctor.StrongTrans.Modification.id (T.leg s) := rfl

theorem selectedV638HomComp_leg {T U V : SelectedV638Family A D}
    (m : SelectedV638Hom T U) (n : SelectedV638Hom U V) (s : Site) :
    (selectedV638HomComp m n).leg s =
      Pseudofunctor.StrongTrans.Modification.vcomp (m.leg s) (n.leg s) := rfl

theorem selectedV638Left_leg (T : SelectedV638Family A D) (s : Site) :
    (selectedV638Left T).hom.leg s =
      (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).hom.as := rfl

theorem selectedV638Right_leg (T : SelectedV638Family A D) (s : Site) :
    (selectedV638Right T).hom.leg s =
      (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).hom.as := rfl

theorem selectedV638Assoc_leg (T : SelectedV638Family A D) (U : SelectedV638Family D E)
    (V : SelectedV638Family E K) (s : Site) :
    (selectedV638Assoc T U V).hom.leg s =
      (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).hom.as := rfl

theorem selectedV638WhiskerLeft_leg (T : SelectedV638Family A D)
    {U V : SelectedV638Family D E} (m : SelectedV638Hom U V) (s : Site) :
    (selectedV638WhiskerLeft T m).leg s =
      (Pseudofunctor.StrongTrans.whiskerLeft (T.leg s) ⟨m.leg s⟩).as := rfl

theorem selectedV638WhiskerRight_leg {T U : SelectedV638Family A D}
    (m : SelectedV638Hom T U) (V : SelectedV638Family D E) (s : Site) :
    (selectedV638WhiskerRight m V).leg s =
      (Pseudofunctor.StrongTrans.whiskerRight ⟨m.leg s⟩ (V.leg s)).as := rfl

/-- Exact descent of one-cells for arbitrary compatible local endpoints. -/
def selectedV638DescentEquiv (A D : SelectedV628StrictCone B) :
    SelectedV638Family A D ≃ Pseudofunctor.StrongTrans
      (selectedV629LiftStrict A).toPseudofunctor (selectedV629LiftStrict D).toPseudofunctor :=
  (selectedV638Normalize A D).trans selectedV631StrongEquiv.symm

#print axioms SelectedV638Leg
#print axioms SelectedV638Family
#print axioms selectedV638Family_ext
#print axioms selectedV638ToFixed
#print axioms selectedV638FromFixed
#print axioms selectedV638ProjectedEquiv
#print axioms selectedV638TransportEquiv
#print axioms selectedV638Transport_leg
#print axioms selectedV638Normalize
#print axioms selectedV638Normalize_leg
#print axioms SelectedV638Hom
#print axioms selectedV638Hom_ext
#print axioms selectedV638ToFixedHom
#print axioms selectedV638ProjectedHomEquiv
#print axioms selectedV638HomId
#print axioms selectedV638HomComp
#print axioms selectedV638Category
#print axioms selectedV638Id
#print axioms selectedV638Comp
#print axioms selectedV638WhiskerLeft
#print axioms selectedV638WhiskerRight
#print axioms selectedV638Left
#print axioms selectedV638Right
#print axioms selectedV638Assoc
#print axioms selectedV638Bicategory
#print axioms selectedV638Id_leg
#print axioms selectedV638Comp_leg
#print axioms selectedV638HomId_leg
#print axioms selectedV638HomComp_leg
#print axioms selectedV638Left_leg
#print axioms selectedV638Right_leg
#print axioms selectedV638Assoc_leg
#print axioms selectedV638WhiskerLeft_leg
#print axioms selectedV638WhiskerRight_leg
#print axioms selectedV638DescentEquiv
end
end KUOS.Architecture.QiC60SharedEdgeV638
