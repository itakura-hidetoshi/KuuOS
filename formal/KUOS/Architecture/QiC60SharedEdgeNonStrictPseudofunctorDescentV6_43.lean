import KUOS.Architecture.QiC60SharedEdgePrecompositionCoherenceV6_42

/-!
Qi v6.43 candidate: arbitrary pseudofunctor legs, exact genuine incidence
compatibility, and native comparison two-cells. Reuse v6.28's explicit
prelax reconstruction and v5.61's arbitrary source precomposition.
Each global comparator and all five pseudo coherence laws are built from
the native face coordinate, without replacing an isomorphism by equality.
Exact projection of the new comparators to every site and descent of
arbitrary weak transformations are subsequent obligations, not claimed here.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV643
open CategoryTheory CategoryTheory.Limits Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV628
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v' w'
variable {B : Type u} [Bicategory.{w,v} B]
variable {C : Type u'} [Bicategory.{w',v'} C]

/-- Exact restriction compatibility, but the legs may be genuinely non-strict. -/
structure SelectedV643WeakCone (B : Type u) [Bicategory.{w,v} B] where
  leg : (s : Site) → Pseudofunctor B (SelectedV626SiteObject s)
  commutes : ∀ {s t : Site} (h : s ≤ t),
    (leg s).comp (selectedV627StrictRestrict h).toPseudofunctor = leg t

def selectedV643ConeIndex (T : SelectedV643WeakCone B) (a : B) : Fin 9 :=
  ((T.leg selectedV628Anchor).obj a).index

theorem selectedV643ConeIndex_eq (T : SelectedV643WeakCone B) (s : Site) :
    (fun a => ((T.leg s).obj a).index) = selectedV643ConeIndex T := by
  funext a
  apply selectedV628IncidenceConstant (fun t => ((T.leg t).obj a).index)
  intro s t h
  exact congrArg (fun F : Pseudofunctor B (SelectedV626SiteObject t) =>
    (F.obj a).index) (T.commutes h)


def selectedV643LegHom (T : SelectedV643WeakCone B) (s : Site) (a b : B) :
    (a ⟶ b) ⥤ SelectedV623Fibre s (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) :=
  selectedV628FixedHom (T.leg s).toPrelaxFunctor (selectedV643ConeIndex T)
    (selectedV643ConeIndex_eq T s) a b

theorem selectedV643LegHom_restrict (T : SelectedV643WeakCone B)
    {s t : Site} (k : s ≤ t) (a b : B) :
    selectedV643LegHom T s a b ⋙
      selectedV623Restrict k (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) =
    selectedV643LegHom T t a b := by
  let F := (T.leg s).toPrelaxFunctor
  let G := (T.leg t).toPrelaxFunctor
  have E : F.comp (selectedV627StrictRestrict k).toPrelaxFunctor = G :=
    congrArg (fun U : Pseudofunctor B (SelectedV626SiteObject t) =>
      U.toPrelaxFunctor) (T.commutes k)
  have h' : (fun a => ((F.comp (selectedV627StrictRestrict k).toPrelaxFunctor).obj a).index) =
      selectedV643ConeIndex T := selectedV643ConeIndex_eq T s
  exact (selectedV628FixedHom_restrict k F _ (selectedV643ConeIndex_eq T s) h' a b).trans
    (selectedV628FixedHom_congr E _ h' (selectedV643ConeIndex_eq T t) a b)

/-- The explicit v6.25 limit formula, now universe-polymorphic in the
source Hom category. Recover each native flag from its own face. -/
def selectedV643LiftHom (T : SelectedV643WeakCone B) (a b : B) :
    (a ⟶ b) ⥤ SelectedV625Global (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) :=
  Functor.pi' (fun q : SelectedV623Flag =>
    selectedV643LegHom T (Site.face (selectedV623Face q)) a b ⋙
      selectedV625FaceEval q (selectedV643ConeIndex T a) (selectedV643ConeIndex T b))

theorem selectedV643LiftHom_fac (T : SelectedV643WeakCone B) (s : Site) (a b : B) :
    selectedV643LiftHom T a b ⋙
      selectedV625Project s (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) =
    selectedV643LegHom T s a b := by
  apply Functor.pi_ext
  intro q
  have H := selectedV643LegHom_restrict T q.property a b
  exact (congrArg (fun G : (a ⟶ b) ⥤
      SelectedV623Fibre (Site.face (selectedV623Face q.val))
        (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) =>
        G ⋙ selectedV625FaceEval q.val (selectedV643ConeIndex T a) (selectedV643ConeIndex T b)) H).symm

theorem selectedV643LiftHom_uniq (T : SelectedV643WeakCone B) (a b : B)
    (F : (a ⟶ b) ⥤ SelectedV625Global (selectedV643ConeIndex T a) (selectedV643ConeIndex T b))
    (h : ∀ s : Site, F ⋙
      selectedV625Project s (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) =
        selectedV643LegHom T s a b) :
    F = selectedV643LiftHom T a b := by
  apply Functor.pi_ext
  intro q
  exact congrArg (fun G : (a ⟶ b) ⥤
    SelectedV623Fibre (Site.face (selectedV623Face q))
      (selectedV643ConeIndex T a) (selectedV643ConeIndex T b) =>
      G ⋙ selectedV625FaceEval q (selectedV643ConeIndex T a) (selectedV643ConeIndex T b))
    (h (Site.face (selectedV623Face q)))

/-- The global underlying lift is an actual mathlib prelax functor. -/
def selectedV643LiftPrelax (T : SelectedV643WeakCone B) :
    PrelaxFunctor B SelectedV626GlobalObject :=
  PrelaxFunctor.mkOfHomFunctors
    (fun a => ⟨selectedV643ConeIndex T a⟩) (selectedV643LiftHom T)

theorem selectedV643LiftPrelax_fac (T : SelectedV643WeakCone B) (s : Site) :
    (selectedV643LiftPrelax T).comp (selectedV627StrictProject s).toPrelaxFunctor =
      (T.leg s).toPrelaxFunctor := by
  calc
    _ = PrelaxFunctor.mkOfHomFunctors
        (fun a => (⟨selectedV643ConeIndex T a⟩ : SelectedV626SiteObject s))
        (fun a b => selectedV643LiftHom T a b ⋙
          selectedV625Project s (selectedV643ConeIndex T a) (selectedV643ConeIndex T b)) := rfl
    _ = PrelaxFunctor.mkOfHomFunctors
        (fun a => (⟨selectedV643ConeIndex T a⟩ : SelectedV626SiteObject s))
        (selectedV643LegHom T s) := by
      exact congrArg
        (PrelaxFunctor.mkOfHomFunctors
          (fun a => (⟨selectedV643ConeIndex T a⟩ : SelectedV626SiteObject s)))
        (funext (fun a => funext (fun b => selectedV643LiftHom_fac T s a b)))
    _ = _ := selectedV628FixedHom_rebuild (T.leg s).toPrelaxFunctor _
      (selectedV643ConeIndex_eq T s)

theorem selectedV643LiftPrelax_uniq (T : SelectedV643WeakCone B)
    (F : PrelaxFunctor B SelectedV626GlobalObject)
    (h : ∀ s : Site, F.comp (selectedV627StrictProject s).toPrelaxFunctor =
      (T.leg s).toPrelaxFunctor) :
    F = selectedV643LiftPrelax T := by
  have H : (fun a => (F.obj a).index) = selectedV643ConeIndex T := by
    funext a
    exact congrArg (fun G : PrelaxFunctor B (SelectedV626SiteObject selectedV628Anchor) =>
      (G.obj a).index) (h selectedV628Anchor)
  have K : ∀ a b : B, selectedV628FixedHom F _ H a b = selectedV643LiftHom T a b := by
    intro a b
    apply selectedV643LiftHom_uniq
    intro s
    have H' : (fun a => ((F.comp (selectedV627StrictProject s).toPrelaxFunctor).obj a).index) =
        selectedV643ConeIndex T := H
    exact (selectedV628FixedHom_project s F _ H H' a b).trans
      (selectedV628FixedHom_congr (h s) _ H' (selectedV643ConeIndex_eq T s) a b)
  calc
    F = PrelaxFunctor.mkOfHomFunctors
        (fun a => (⟨selectedV643ConeIndex T a⟩ : SelectedV626GlobalObject))
        (selectedV628FixedHom F _ H) := (selectedV628FixedHom_rebuild F _ H).symm
    _ = selectedV643LiftPrelax T := by
      exact congrArg
        (PrelaxFunctor.mkOfHomFunctors
          (fun a => (⟨selectedV643ConeIndex T a⟩ : SelectedV626GlobalObject)))
        (funext (fun a => funext (K a)))

/-- There is exactly one global prelax lift of an arbitrary weak cone with exact incidence compatibility. -/
theorem selectedV643LiftPrelax_existsUnique (T : SelectedV643WeakCone B) :
    ∃! F : PrelaxFunctor B SelectedV626GlobalObject,
      ∀ s : Site, F.comp (selectedV627StrictProject s).toPrelaxFunctor =
        (T.leg s).toPrelaxFunctor :=
  ⟨selectedV643LiftPrelax T, selectedV643LiftPrelax_fac T, selectedV643LiftPrelax_uniq T⟩


/-- Keep comparator isomorphisms at their actual prelax boundaries, with
all five Mathlib pseudofunctor laws. This is data, not proof irrelevance. -/
structure SelectedV643Core (F : PrelaxFunctor B C) where
  mapId (a : B) : F.map (𝟙 a) ≅ 𝟙 (F.obj a)
  mapComp {a b c : B} (f : a ⟶ b) (g : b ⟶ c) : F.map (f ≫ g) ≅ F.map f ≫ F.map g
  map₂_whisker_left :
    ∀ {a b c : B} (f : a ⟶ b) {g h : b ⟶ c} (η : g ⟶ h),
      F.map₂ (f ◁ η) = (mapComp f g).hom ≫ F.map f ◁ F.map₂ η ≫ (mapComp f h).inv
  map₂_whisker_right :
    ∀ {a b c : B} {f g : a ⟶ b} (η : f ⟶ g) (h : b ⟶ c),
      F.map₂ (η ▷ h) = (mapComp f h).hom ≫ F.map₂ η ▷ F.map h ≫ (mapComp g h).inv
  map₂_associator :
    ∀ {a b c d : B} (f : a ⟶ b) (g : b ⟶ c) (h : c ⟶ d),
      F.map₂ (α_ f g h).hom = (mapComp (f ≫ g) h).hom ≫ (mapComp f g).hom ▷ F.map h ≫
      (α_ (F.map f) (F.map g) (F.map h)).hom ≫ F.map f ◁ (mapComp g h).inv ≫
      (mapComp f (g ≫ h)).inv
  map₂_left_unitor :
    ∀ {a b : B} (f : a ⟶ b),
      F.map₂ (λ_ f).hom = (mapComp (𝟙 a) f).hom ≫ (mapId a).hom ▷ F.map f ≫ (λ_ (F.map f)).hom
  map₂_right_unitor :
    ∀ {a b : B} (f : a ⟶ b),
      F.map₂ (ρ_ f).hom = (mapComp f (𝟙 b)).hom ≫ F.map f ◁ (mapId b).hom ≫ (ρ_ (F.map f)).hom

def selectedV643CoreOf (F : Pseudofunctor B C) : SelectedV643Core F.toPrelaxFunctor where
  mapId := F.mapId
  mapComp := @F.mapComp
  map₂_whisker_left := @F.map₂_whisker_left
  map₂_whisker_right := @F.map₂_whisker_right
  map₂_associator := @F.map₂_associator
  map₂_left_unitor := @F.map₂_left_unitor
  map₂_right_unitor := @F.map₂_right_unitor

def selectedV643CoreAt (F : Pseudofunctor B C) (P : PrelaxFunctor B C)
    (h : F.toPrelaxFunctor = P) : SelectedV643Core P := by
  subst P
  exact selectedV643CoreOf F

/-- Rebase local comparator data only at the exact certified prelax boundaries. -/
def selectedV643LocalCore (T : SelectedV643WeakCone B) (s : Site) :
    SelectedV643Core ((selectedV643LiftPrelax T).comp
      (selectedV627StrictProject s).toPrelaxFunctor) :=
  selectedV643CoreAt (T.leg s) _ (selectedV643LiftPrelax_fac T s).symm

section Coordinate
variable (P : PrelaxFunctor B SelectedV626GlobalObject)
variable (L : ∀ s : Site, SelectedV643Core (P.comp (selectedV627StrictProject s).toPrelaxFunctor))

/-- Both directions of each actual native comparison two-cell are retained. -/
def selectedV643CoordinateId (a : B) : P.map (𝟙 a) ≅ 𝟙 (P.obj a) where
  hom q := ((L (Site.face (selectedV623Face q))).mapId a).hom ⟨q, le_rfl⟩
  inv q := ((L (Site.face (selectedV623Face q))).mapId a).inv ⟨q, le_rfl⟩
  hom_inv_id := by
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).mapId a).hom_inv_id
  inv_hom_id := by
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).mapId a).inv_hom_id

def selectedV643CoordinateComp {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    P.map (f ≫ g) ≅ P.map f ≫ P.map g where
  hom q := ((L (Site.face (selectedV623Face q))).mapComp f g).hom ⟨q, le_rfl⟩
  inv q := ((L (Site.face (selectedV623Face q))).mapComp f g).inv ⟨q, le_rfl⟩
  hom_inv_id := by
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).mapComp f g).hom_inv_id
  inv_hom_id := by
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).mapComp f g).inv_hom_id

set_option backward.isDefEq.respectTransparency false in
/-- All five pseudofunctor laws hold coordinate by coordinate in the
existing genuine C60 global bicategory, including inverse comparisons. -/
def selectedV643CoordinatePseudo : Pseudofunctor B SelectedV626GlobalObject where
  toPrelaxFunctor := P
  mapId := selectedV643CoordinateId P L
  mapComp := fun f g => selectedV643CoordinateComp P L f g
  map₂_whisker_left := by
    intro a b c f g h η
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).map₂_whisker_left f η)
  map₂_whisker_right := by
    intro a b c f g η h
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).map₂_whisker_right η h)
  map₂_associator := by
    intro a b c d f g h
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).map₂_associator f g h)
  map₂_left_unitor := by
    intro a b f
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).map₂_left_unitor f)
  map₂_right_unitor := by
    intro a b f
    funext q
    exact congrArg (fun θ => θ ⟨q, le_rfl⟩)
      ((L (Site.face (selectedV623Face q))).map₂_right_unitor f)

end Coordinate

def selectedV643LiftPseudo (T : SelectedV643WeakCone B) :
    Pseudofunctor B SelectedV626GlobalObject :=
  selectedV643CoordinatePseudo (selectedV643LiftPrelax T) (selectedV643LocalCore T)

theorem selectedV643LiftPseudo_pre (T : SelectedV643WeakCone B) :
    (selectedV643LiftPseudo T).toPrelaxFunctor = selectedV643LiftPrelax T := rfl

theorem selectedV643LiftPseudo_id_hom (T : SelectedV643WeakCone B) (a : B)
    (q : SelectedV623Flag) :
    ((selectedV643LiftPseudo T).mapId a).hom q =
      ((selectedV643LocalCore T (Site.face (selectedV623Face q))).mapId a).hom ⟨q, le_rfl⟩ := rfl

theorem selectedV643LiftPseudo_id_inv (T : SelectedV643WeakCone B) (a : B)
    (q : SelectedV623Flag) :
    ((selectedV643LiftPseudo T).mapId a).inv q =
      ((selectedV643LocalCore T (Site.face (selectedV623Face q))).mapId a).inv ⟨q, le_rfl⟩ := rfl

theorem selectedV643LiftPseudo_comp_hom (T : SelectedV643WeakCone B)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) (q : SelectedV623Flag) :
    ((selectedV643LiftPseudo T).mapComp f g).hom q =
      ((selectedV643LocalCore T (Site.face (selectedV623Face q))).mapComp f g).hom ⟨q, le_rfl⟩ := rfl

theorem selectedV643LiftPseudo_comp_inv (T : SelectedV643WeakCone B)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) (q : SelectedV623Flag) :
    ((selectedV643LiftPseudo T).mapComp f g).inv q =
      ((selectedV643LocalCore T (Site.face (selectedV623Face q))).mapComp f g).inv ⟨q, le_rfl⟩ := rfl

section WeakPrecompose
variable (K : Pseudofunctor C B)
variable {F G : Pseudofunctor B SelectedV626GlobalObject}

theorem selectedV643WeakPrecompose_id (F : Pseudofunctor B SelectedV626GlobalObject)
    (a : C) :
    (K.comp F).mapId a = F.map₂Iso (K.mapId a) ≪≫ F.mapId (K.obj a) := rfl

theorem selectedV643WeakPrecompose_comp (F : Pseudofunctor B SelectedV626GlobalObject)
    {a b c : C} (f : a ⟶ b) (g : b ⟶ c) :
    (K.comp F).mapComp f g =
      F.map₂Iso (K.mapComp f g) ≪≫ F.mapComp (K.map f) (K.map g) := rfl

def selectedV643WeakPreStrong (T : Pseudofunctor.StrongTrans F G) :
    Pseudofunctor.StrongTrans (K.comp F) (K.comp G) :=
  StrongTransPrecomposition.strongTrans K T

def selectedV643WeakPreModification
    {T U : Pseudofunctor.StrongTrans F G}
    (m : Pseudofunctor.StrongTrans.Modification T U) :
    Pseudofunctor.StrongTrans.Modification
      (selectedV643WeakPreStrong K T) (selectedV643WeakPreStrong K U) :=
  StrongTransPrecomposition.modification K m

theorem selectedV643WeakPreStrong_app (T : Pseudofunctor.StrongTrans F G) (a : C) :
    (selectedV643WeakPreStrong K T).app a = T.app (K.obj a) := rfl

theorem selectedV643WeakPreModification_app
    {T U : Pseudofunctor.StrongTrans F G}
    (m : Pseudofunctor.StrongTrans.Modification T U) (a : C) :
    (selectedV643WeakPreModification K m).app a = m.app (K.obj a) := rfl

end WeakPrecompose

#print axioms SelectedV643WeakCone
#print axioms selectedV643ConeIndex
#print axioms selectedV643ConeIndex_eq
#print axioms selectedV643LegHom
#print axioms selectedV643LegHom_restrict
#print axioms selectedV643LiftHom
#print axioms selectedV643LiftHom_fac
#print axioms selectedV643LiftHom_uniq
#print axioms selectedV643LiftPrelax
#print axioms selectedV643LiftPrelax_fac
#print axioms selectedV643LiftPrelax_uniq
#print axioms selectedV643LiftPrelax_existsUnique
#print axioms SelectedV643Core
#print axioms selectedV643CoreOf
#print axioms selectedV643CoreAt
#print axioms selectedV643LocalCore
#print axioms selectedV643CoordinateId
#print axioms selectedV643CoordinateComp
#print axioms selectedV643CoordinatePseudo
#print axioms selectedV643LiftPseudo
#print axioms selectedV643LiftPseudo_pre
#print axioms selectedV643LiftPseudo_id_hom
#print axioms selectedV643LiftPseudo_id_inv
#print axioms selectedV643LiftPseudo_comp_hom
#print axioms selectedV643LiftPseudo_comp_inv
#print axioms selectedV643WeakPrecompose_id
#print axioms selectedV643WeakPrecompose_comp
#print axioms selectedV643WeakPreStrong
#print axioms selectedV643WeakPreModification
#print axioms selectedV643WeakPreStrong_app
#print axioms selectedV643WeakPreModification_app
end
end KUOS.Architecture.QiC60SharedEdgeV643
