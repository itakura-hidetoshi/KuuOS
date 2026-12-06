import KUOS.Architecture.QiC60SharedEdgeNonStrictPseudofunctorFactorizationV6_44
import KUOS.Architecture.QiC60SharedEdgeStrongTransformationDescentV6_31

/-! Candidate only: genuine C60 exact strong transformation descent
between arbitrary global pseudofunctors with fixed endpoints. -/
namespace KUOS.Architecture.QiC60SharedEdgeV645
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G : Pseudofunctor B SelectedV626GlobalObject}

/-- Actual non-strict comparator homs are preserved by the strict coordinate projection. -/
set_option backward.isDefEq.respectTransparency false in
theorem selectedV645MapId_hom (F : Pseudofunctor B SelectedV626GlobalObject)
    (s : Site) (a : B) :
    ((F.comp (selectedV627StrictProject s).toPseudofunctor).mapId a).hom =
      (selectedV627ProjectHom s (F.obj a) (F.obj a)).map (F.mapId a).hom := by
  funext q
  change (F.mapId a).hom q.val ≫ 𝟙 _ = (F.mapId a).hom q.val
  exact Category.comp_id _

set_option backward.isDefEq.respectTransparency false in
theorem selectedV645MapComp_hom (F : Pseudofunctor B SelectedV626GlobalObject)
    (s : Site) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    ((F.comp (selectedV627StrictProject s).toPseudofunctor).mapComp f g).hom =
      (selectedV627ProjectHom s (F.obj a) (F.obj c)).map (F.mapComp f g).hom := by
  funext q
  change (F.mapComp f g).hom q.val ≫ 𝟙 _ = (F.mapComp f g).hom q.val
  exact Category.comp_id _

abbrev SelectedV645Leg (F G : Pseudofunctor B SelectedV626GlobalObject)
    (s : Site) :=
  Pseudofunctor.StrongTrans
    (F.comp (selectedV627StrictProject s).toPseudofunctor)
    (G.comp (selectedV627StrictProject s).toPseudofunctor)

/-- Postcompose a genuine strong transformation with a site projection.
The projection is reindexing and preserves the actual coherence cells. -/
def selectedV645Localize (η : Pseudofunctor.StrongTrans F G)
    (s : Site) : SelectedV645Leg F G s where
  app a q := η.app a q.val
  naturality {a b} f :=
    (selectedV627ProjectHom s (F.obj a) (G.obj b)).mapIso (η.naturality f)
  naturality_naturality := by
    intro a b f g δ
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj b)).map
      (η.naturality_naturality δ)
  naturality_id := by
    intro a
    simp only [selectedV645MapId_hom]
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj a)).map
      (η.naturality_id a)
  naturality_comp := by
    intro a b c f g
    simp only [selectedV645MapComp_hom]
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj c)).map
      (η.naturality_comp f g)

/-- All site legs are genuine StrongTrans values. Compatibility compares
actual reindexed components and naturality homs, with their dependent
endpoints retained by HEq. Inverses are then determined by the homs. -/
structure SelectedV645Family (F G : Pseudofunctor B SelectedV626GlobalObject) where
  leg : (s : Site) → SelectedV645Leg F G s
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B),
    (fun q : SelectedV623Over t => (leg s).app a (selectedV623Include h q)) =
      (leg t).app a
  naturality_compat : ∀ {s t : Site} (h : s ≤ t) {a b : B} (f : a ⟶ b)
    (q : SelectedV623Over t),
    HEq (((leg s).naturality f).hom (selectedV623Include h q))
        (((leg t).naturality f).hom q)

theorem selectedV645Family_ext {T U : SelectedV645Family F G}
    (h : ∀ s : Site, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht hn =>
    cases U with
    | mk u hu hm =>
      change ∀ s : Site, t s = u s at h
      have E : t = u := funext h
      subst u
      rfl

def selectedV645ConeOf (η : Pseudofunctor.StrongTrans F G) :
    SelectedV645Family F G where
  leg s := selectedV645Localize η s
  app_compat := by intro s t h a; rfl
  naturality_compat := by intro s t h a b f q; rfl

/-- Recover each original flag from its own face, not from a new site. -/
def selectedV645LiftApp (T : SelectedV645Family F G) (a : B) :
    F.obj a ⟶ G.obj a :=
  fun q => (T.leg (Site.face (selectedV623Face q))).app a ⟨q, le_rfl⟩

theorem selectedV645LiftApp_fac (T : SelectedV645Family F G) (s : Site) (a : B) :
    (fun q : SelectedV623Over s => selectedV645LiftApp T a q.val) =
      (T.leg s).app a := by
  funext q
  exact (congrFun (T.app_compat q.property a) ⟨q.val, le_rfl⟩).symm

/-- Construct the invertible naturality two-cell coordinate by coordinate.
Both inverse identities are inherited from the actual local isomorphism. -/
def selectedV645LiftNat (T : SelectedV645Family F G) {a b : B} (f : a ⟶ b) :
    F.map f ≫ selectedV645LiftApp T b ≅ selectedV645LiftApp T a ≫ G.map f :=
  Pi.isoMk (C := fun q : SelectedV623Flag =>
    SelectedV623Local q (F.obj a).index (G.obj b).index)
    (fun q =>
      let η := (T.leg (Site.face (selectedV623Face q))).naturality f
      let j : SelectedV623Over (Site.face (selectedV623Face q)) := ⟨q, le_rfl⟩
      { hom := η.hom j
        inv := η.inv j
        hom_inv_id := congrFun η.hom_inv_id j
        inv_hom_id := congrFun η.inv_hom_id j })

/-- All three coherence laws are checked on the real face coordinates.
For the unit and composite use the actual projected comparison homs. -/
def selectedV645Lift (T : SelectedV645Family F G) :
    Pseudofunctor.StrongTrans F G where
  app := selectedV645LiftApp T
  naturality f := selectedV645LiftNat T f
  naturality_naturality := by
    intro a b f g δ
    funext q
    exact congrFun ((T.leg (Site.face (selectedV623Face q))).naturality_naturality δ)
      ⟨q, le_rfl⟩
  naturality_id := by
    intro a
    funext q
    have H := (T.leg (Site.face (selectedV623Face q))).naturality_id a
    simp only [selectedV645MapId_hom] at H
    exact congrFun H ⟨q, le_rfl⟩
  naturality_comp := by
    intro a b c f g
    funext q
    have H := (T.leg (Site.face (selectedV623Face q))).naturality_comp f g
    simp only [selectedV645MapComp_hom] at H
    exact congrFun H ⟨q, le_rfl⟩

/-- The reconstructed transformation factors through every genuine site,
including edges and vertices, not merely the covering faces. -/
theorem selectedV645Lift_fac (T : SelectedV645Family F G) (s : Site) :
    selectedV645Localize (selectedV645Lift T) s = T.leg s := by
  apply selectedV631Strong_ext
  · funext a
    exact selectedV645LiftApp_fac T s a
  · intro a b f
    apply selectedV631PiHom_heq
    · exact congrArg (fun k => (F.comp (selectedV627StrictProject s).toPseudofunctor).map f ≫ k)
        (selectedV645LiftApp_fac T s b)
    · exact congrArg (fun k => k ≫ (G.comp (selectedV627StrictProject s).toPseudofunctor).map f)
        (selectedV645LiftApp_fac T s a)
    · intro q
      exact (T.naturality_compat q.property f ⟨q.val, le_rfl⟩).symm

theorem selectedV645LiftConeOf
    (η : Pseudofunctor.StrongTrans F G) :
    selectedV645Lift (selectedV645ConeOf η) = η := by
  apply selectedV631Strong_ext
  · rfl
  · intro a b f
    rfl

theorem selectedV645ConeOfLift (T : SelectedV645Family F G) :
    selectedV645ConeOf (selectedV645Lift T) = T := by
  apply selectedV645Family_ext
  exact selectedV645Lift_fac T

/-- Exact type equivalence on strong transformations with fixed global
endpoints. No equivalence of Hom categories is asserted yet. -/
def selectedV645StrongEquiv :
    Pseudofunctor.StrongTrans F G ≃
      SelectedV645Family F G where
  toFun := selectedV645ConeOf
  invFun := selectedV645Lift
  left_inv := selectedV645LiftConeOf
  right_inv := selectedV645ConeOfLift

theorem selectedV645Lift_existsUnique (T : SelectedV645Family F G) :
    ∃! η : Pseudofunctor.StrongTrans F G,
      ∀ s : Site, selectedV645Localize η s = T.leg s := by
  refine ⟨selectedV645Lift T, selectedV645Lift_fac T, ?_⟩
  intro η h
  apply selectedV645StrongEquiv.injective
  exact (selectedV645Family_ext h).trans (selectedV645ConeOfLift T).symm

end Descent
#print axioms selectedV645MapId_hom
#print axioms selectedV645MapComp_hom
#print axioms SelectedV645Leg
#print axioms selectedV645Localize
#print axioms SelectedV645Family
#print axioms selectedV645Family_ext
#print axioms selectedV645ConeOf
#print axioms selectedV645LiftApp
#print axioms selectedV645LiftApp_fac
#print axioms selectedV645LiftNat
#print axioms selectedV645Lift
#print axioms selectedV645Lift_fac
#print axioms selectedV645LiftConeOf
#print axioms selectedV645ConeOfLift
#print axioms selectedV645StrongEquiv
#print axioms selectedV645Lift_existsUnique
end
end KUOS.Architecture.QiC60SharedEdgeV645
