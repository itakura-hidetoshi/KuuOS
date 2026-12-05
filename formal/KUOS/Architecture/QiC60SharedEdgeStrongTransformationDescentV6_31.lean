import KUOS.Architecture.QiC60SharedEdgeStrictConeNaturalityV6_30
import Mathlib.CategoryTheory.Bicategory.NaturalTransformation.Pseudo

/-!
Qi v6.31 R1 candidate: exact strong transformation descent between fixed
global strict pseudofunctors. Use the genuine face-supported flag products
and actual mathlib Pseudofunctor.StrongTrans. Local compatibility retains
dependent boundaries, not a quotient of distinct one- or two-cells.
No weak cone, modification descent or general bicategorical bilimit claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV631
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV630
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v' w' uI uC vC

/-- Extensionality of the actual strong transformation, retaining the
dependent type of the naturality cell after equality of components. -/
theorem selectedV631Strong_ext {B : Type u} [Bicategory.{w,v} B]
    {C : Type u'} [Bicategory.{w',v'} C]
    {F G : Pseudofunctor B C} {η θ : Pseudofunctor.StrongTrans F G}
    (ha : η.app = θ.app)
    (hn : ∀ {a b : B} (f : a ⟶ b),
      HEq (η.naturality f).hom (θ.naturality f).hom) : η = θ := by
  cases η with
  | mk e n en ei ec =>
    cases θ with
    | mk e' n' en' ei' ec' =>
      change e = e' at ha
      subst e'
      have H : @n = @n' := by
        funext a b f
        apply Iso.ext
        exact eq_of_heq (hn f)
      subst n'
      rfl

/-- Equality of dependent product two-cells follows from equality of
their boundaries and heterogeneous coordinate equalities. -/
theorem selectedV631PiHom_heq {I : Type uI} {C : I → Type uC}
    [∀ i, Category.{vC} (C i)]
    {X Y X' Y' : (i : I) → C i}
    (hx : X = X') (hy : Y = Y') (f : X ⟶ Y) (g : X' ⟶ Y')
    (h : ∀ i, HEq (f i) (g i)) : HEq f g := by
  subst X'
  subst Y'
  exact heq_of_eq (funext (fun i => eq_of_heq (h i)))

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G : StrictPseudofunctor B SelectedV626GlobalObject}

/-- The comparison cells of a strict composite are the projections of
the global comparison cells. The equality transports are not ignored. -/
theorem selectedV631MapId_hom (F : StrictPseudofunctor B SelectedV626GlobalObject)
    (s : Site) (a : B) :
    ((F.comp (selectedV627StrictProject s)).mapId a).hom =
      (selectedV627ProjectHom s (F.obj a) (F.obj a)).map (F.mapId a).hom := by
  simp only [(F.comp (selectedV627StrictProject s)).mapId_eq_eqToIso,
    F.mapId_eq_eqToIso, eqToIso.hom, eqToHom_map] <;> rfl

theorem selectedV631MapComp_hom (F : StrictPseudofunctor B SelectedV626GlobalObject)
    (s : Site) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    ((F.comp (selectedV627StrictProject s)).mapComp f g).hom =
      (selectedV627ProjectHom s (F.obj a) (F.obj c)).map (F.mapComp f g).hom := by
  simp only [(F.comp (selectedV627StrictProject s)).mapComp_eq_eqToIso,
    F.mapComp_eq_eqToIso, eqToIso.hom, eqToHom_map] <;> rfl

abbrev SelectedV631Leg (F G : StrictPseudofunctor B SelectedV626GlobalObject)
    (s : Site) :=
  Pseudofunctor.StrongTrans
    (F.comp (selectedV627StrictProject s)).toPseudofunctor
    (G.comp (selectedV627StrictProject s)).toPseudofunctor

/-- Postcompose a genuine strong transformation with a site projection.
The projection is reindexing and preserves the actual coherence cells. -/
def selectedV631Localize (η : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (s : Site) : SelectedV631Leg F G s where
  app a q := η.app a q.val
  naturality {a b} f :=
    (selectedV627ProjectHom s (F.obj a) (G.obj b)).mapIso (η.naturality f)
  naturality_naturality := by
    intro a b f g δ
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj b)).map
      (η.naturality_naturality δ)
  naturality_id := by
    intro a
    simp only [selectedV631MapId_hom]
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj a)).map
      (η.naturality_id a)
  naturality_comp := by
    intro a b c f g
    simp only [selectedV631MapComp_hom]
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj c)).map
      (η.naturality_comp f g)

/-- All site legs are genuine StrongTrans values. Compatibility compares
actual reindexed components and naturality homs, with their dependent
endpoints retained by HEq. Inverses are then determined by the homs. -/
structure SelectedV631Family (F G : StrictPseudofunctor B SelectedV626GlobalObject) where
  leg : (s : Site) → SelectedV631Leg F G s
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B),
    (fun q : SelectedV623Over t => (leg s).app a (selectedV623Include h q)) =
      (leg t).app a
  naturality_compat : ∀ {s t : Site} (h : s ≤ t) {a b : B} (f : a ⟶ b)
    (q : SelectedV623Over t),
    HEq (((leg s).naturality f).hom (selectedV623Include h q))
        (((leg t).naturality f).hom q)

theorem selectedV631Family_ext {T U : SelectedV631Family F G}
    (h : ∀ s : Site, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht hn =>
    cases U with
    | mk u hu hm =>
      change ∀ s : Site, t s = u s at h
      have E : t = u := funext h
      subst u
      rfl

def selectedV631ConeOf (η : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    SelectedV631Family F G where
  leg s := selectedV631Localize η s
  app_compat := by intro s t h a; rfl
  naturality_compat := by intro s t h a b f q; rfl

/-- Recover each original flag from its own face, not from a new site. -/
def selectedV631LiftApp (T : SelectedV631Family F G) (a : B) :
    F.obj a ⟶ G.obj a :=
  fun q => (T.leg (Site.face (selectedV623Face q))).app a ⟨q, le_rfl⟩

theorem selectedV631LiftApp_fac (T : SelectedV631Family F G) (s : Site) (a : B) :
    (fun q : SelectedV623Over s => selectedV631LiftApp T a q.val) =
      (T.leg s).app a := by
  funext q
  exact (congrFun (T.app_compat q.property a) ⟨q.val, le_rfl⟩).symm

/-- Construct the invertible naturality two-cell coordinate by coordinate.
Both inverse identities are inherited from the actual local isomorphism. -/
def selectedV631LiftNat (T : SelectedV631Family F G) {a b : B} (f : a ⟶ b) :
    F.map f ≫ selectedV631LiftApp T b ≅ selectedV631LiftApp T a ≫ G.map f :=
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
For the unit and composite use the explicit strict comparison transport. -/
def selectedV631Lift (T : SelectedV631Family F G) :
    Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor where
  app := selectedV631LiftApp T
  naturality f := selectedV631LiftNat T f
  naturality_naturality := by
    intro a b f g δ
    funext q
    exact congrFun ((T.leg (Site.face (selectedV623Face q))).naturality_naturality δ)
      ⟨q, le_rfl⟩
  naturality_id := by
    intro a
    funext q
    have H := (T.leg (Site.face (selectedV623Face q))).naturality_id a
    simp only [selectedV631MapId_hom] at H
    exact congrFun H ⟨q, le_rfl⟩
  naturality_comp := by
    intro a b c f g
    funext q
    have H := (T.leg (Site.face (selectedV623Face q))).naturality_comp f g
    simp only [selectedV631MapComp_hom] at H
    exact congrFun H ⟨q, le_rfl⟩

/-- The reconstructed transformation factors through every genuine site,
including edges and vertices, not merely the covering faces. -/
theorem selectedV631Lift_fac (T : SelectedV631Family F G) (s : Site) :
    selectedV631Localize (selectedV631Lift T) s = T.leg s := by
  apply selectedV631Strong_ext
  · funext a
    exact selectedV631LiftApp_fac T s a
  · intro a b f
    apply selectedV631PiHom_heq
    · exact congrArg (fun k => (F.comp (selectedV627StrictProject s)).map f ≫ k)
        (selectedV631LiftApp_fac T s b)
    · exact congrArg (fun k => k ≫ (G.comp (selectedV627StrictProject s)).map f)
        (selectedV631LiftApp_fac T s a)
    · intro q
      exact (T.naturality_compat q.property f ⟨q.val, le_rfl⟩).symm

theorem selectedV631LiftConeOf
    (η : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    selectedV631Lift (selectedV631ConeOf η) = η := by
  apply selectedV631Strong_ext
  · rfl
  · intro a b f
    rfl

theorem selectedV631ConeOfLift (T : SelectedV631Family F G) :
    selectedV631ConeOf (selectedV631Lift T) = T := by
  apply selectedV631Family_ext
  exact selectedV631Lift_fac T

/-- Exact type equivalence on strong transformations with fixed global
endpoints. No equivalence of Hom categories is asserted yet. -/
def selectedV631StrongEquiv :
    Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor ≃
      SelectedV631Family F G where
  toFun := selectedV631ConeOf
  invFun := selectedV631Lift
  left_inv := selectedV631LiftConeOf
  right_inv := selectedV631ConeOfLift

theorem selectedV631Lift_existsUnique (T : SelectedV631Family F G) :
    ∃! η : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor,
      ∀ s : Site, selectedV631Localize η s = T.leg s := by
  refine ⟨selectedV631Lift T, selectedV631Lift_fac T, ?_⟩
  intro η h
  apply selectedV631StrongEquiv.injective
  exact (selectedV631Family_ext h).trans (selectedV631ConeOfLift T).symm

end Descent
#print axioms selectedV631Strong_ext
#print axioms selectedV631PiHom_heq
#print axioms selectedV631MapId_hom
#print axioms selectedV631MapComp_hom
#print axioms SelectedV631Leg
#print axioms selectedV631Localize
#print axioms SelectedV631Family
#print axioms selectedV631Family_ext
#print axioms selectedV631ConeOf
#print axioms selectedV631LiftApp
#print axioms selectedV631LiftApp_fac
#print axioms selectedV631LiftNat
#print axioms selectedV631Lift
#print axioms selectedV631Lift_fac
#print axioms selectedV631LiftConeOf
#print axioms selectedV631ConeOfLift
#print axioms selectedV631StrongEquiv
#print axioms selectedV631Lift_existsUnique
end
end KUOS.Architecture.QiC60SharedEdgeV631
