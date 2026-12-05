import KUOS.Architecture.QiC60SharedEdgeStrictPseudofunctorIncidenceV6_27

/-!
Qi v6.28 R1 candidate: exact compatible strict-cone descent, first step.
Derive the common object labels from the genuine C60 incidence geometry.
For an arbitrary source bicategory, reconstruct all hom functors and the
underlying prelax functor of a compatible cone of strict pseudofunctors.
Prove exact factorization and uniqueness of the underlying lift. Identity and 1-cell composition are
also preserved strictly. The remaining step is the five coherence laws;
no bilimit or general higher hyperdescent is claimed here.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV628
open CategoryTheory
open CategoryTheory.Limits
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v' w'

/-- The original north pentagon is an anchor, not a new incidence site. -/
def selectedV628Anchor : Site := Site.face (.pentagon .north)

/-- A function agreeing on all genuine incidence arrows agrees on the
pentagons connected by a true cross-dart edge. -/
theorem selectedV628AcrossOriginalEdge {A : Type u} (F : Site → A)
    (h : ∀ {s t : Site}, s ≤ t → F s = F t) (e : OrigEdge) :
    F (Site.face (.pentagon (endpoints e).1)) =
      F (Site.face (.pentagon (endpoints e).2)) := by
  have h₁ : Site.vertex (.first e) ≤ Site.face (.pentagon (endpoints e).1) := by
    change (Dart.first e).endpoint = (endpoints e).1
    rfl
  have h₂ : Site.vertex (.second e) ≤ Site.face (.pentagon (endpoints e).2) := by
    change (Dart.second e).endpoint = (endpoints e).2
    rfl
  have h₃ : Site.vertex (.first e) ≤ Site.edge (.cross e) := by
    change incidence (Site.vertex (.first e)) (Site.edge (.cross e))
    exact Or.inl rfl
  have h₄ : Site.vertex (.second e) ≤ Site.edge (.cross e) := by
    change incidence (Site.vertex (.second e)) (Site.edge (.cross e))
    exact Or.inr rfl
  exact (h h₁).symm.trans ((h h₃).trans ((h h₄).symm.trans (h h₂)))

theorem selectedV628PentagonConstant {A : Type u} (F : Site → A)
    (h : ∀ {s t : Site}, s ≤ t → F s = F t) (x : Vertex) :
    F (Site.face (.pentagon x)) = F selectedV628Anchor := by
  cases x with
  | north => rfl
  | upper i => exact (selectedV628AcrossOriginalEdge F h (.northSpoke i)).symm
  | lower i =>
    exact (selectedV628AcrossOriginalEdge F h (.crossAligned i)).symm.trans
      (selectedV628AcrossOriginalEdge F h (.northSpoke i)).symm
  | south =>
    exact (selectedV628AcrossOriginalEdge F h (.southSpoke 0)).trans
      ((selectedV628AcrossOriginalEdge F h (.crossAligned 0)).symm.trans
        (selectedV628AcrossOriginalEdge F h (.northSpoke 0)).symm)

theorem selectedV628DartConstant {A : Type u} (F : Site → A)
    (h : ∀ {s t : Site}, s ≤ t → F s = F t) (d : Dart) :
    F (Site.vertex d) = F selectedV628Anchor := by
  have H : Site.vertex d ≤ Site.face (.pentagon d.endpoint) := by
    change d.endpoint = d.endpoint
    rfl
  exact (h H).trans (selectedV628PentagonConstant F h d.endpoint)

theorem selectedV628HexagonConstant {A : Type u} (F : Site → A)
    (h : ∀ {s t : Site}, s ≤ t → F s = F t) (t : Triangle) :
    F (Site.face (.hexagon t)) = F selectedV628Anchor := by
  cases t with
  | top i =>
    have H : Site.vertex (.first (.northSpoke i)) ≤ Site.face (.hexagon (.top i)) := by
      change OrigEdge.northSpoke i ∈ triangleEdges (.top i)
      simp [triangleEdges]
    exact (h H).symm.trans (selectedV628DartConstant F h _)
  | bottom i =>
    have H : Site.vertex (.first (.southSpoke i)) ≤ Site.face (.hexagon (.bottom i)) := by
      change OrigEdge.southSpoke i ∈ triangleEdges (.bottom i)
      simp [triangleEdges]
    exact (h H).symm.trans (selectedV628DartConstant F h _)
  | beltUpper i =>
    have H : Site.vertex (.first (.upperRing i)) ≤ Site.face (.hexagon (.beltUpper i)) := by
      change OrigEdge.upperRing i ∈ triangleEdges (.beltUpper i)
      simp [triangleEdges]
    exact (h H).symm.trans (selectedV628DartConstant F h _)
  | beltLower i =>
    have H : Site.vertex (.first (.crossShifted i)) ≤ Site.face (.hexagon (.beltLower i)) := by
      change OrigEdge.crossShifted i ∈ triangleEdges (.beltLower i)
      simp [triangleEdges]
    exact (h H).symm.trans (selectedV628DartConstant F h _)

/-- Connectedness in the exact form needed by strict cone object maps.
Uses the actual original 60/90/32 incidence, without an untrusted decision procedure. -/
theorem selectedV628IncidenceConstant {A : Type u} (F : Site → A)
    (h : ∀ {s t : Site}, s ≤ t → F s = F t) (s : Site) :
    F s = F selectedV628Anchor := by
  cases s with
  | vertex d => exact selectedV628DartConstant F h d
  | edge e =>
    exact (h (flag_vertex_edge e false)).symm.trans
      (selectedV628DartConstant F h (flagVertex e false))
  | face p =>
    cases p with
    | pentagon v => exact selectedV628PentagonConstant F h v
    | hexagon t => exact selectedV628HexagonConstant F h t

section Cones
variable {B : Type u} [Bicategory.{w,v} B]

/-- A strict compatible cone with arbitrary source bicategory. Equality
of the legs is required only along actual incidence restrictions. -/
structure SelectedV628StrictCone (B : Type u) [Bicategory.{w,v} B] where
  leg : (s : Site) → StrictPseudofunctor B (SelectedV626SiteObject s)
  commutes : ∀ {s t : Site} (h : s ≤ t),
    (leg s).comp (selectedV627StrictRestrict h) = leg t

def selectedV628ConeIndex (T : SelectedV628StrictCone B) (a : B) : Fin 9 :=
  ((T.leg selectedV628Anchor).obj a).index

theorem selectedV628ConeIndex_eq (T : SelectedV628StrictCone B) (s : Site) :
    (fun a => ((T.leg s).obj a).index) = selectedV628ConeIndex T := by
  funext a
  apply selectedV628IncidenceConstant (fun t => ((T.leg t).obj a).index)
  intro s t h
  exact congrArg (fun F : StrictPseudofunctor B (SelectedV626SiteObject t) =>
    (F.obj a).index) (T.commutes h)

def selectedV628ConeOf (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    SelectedV628StrictCone B where
  leg s := F.comp (selectedV627StrictProject s)
  commutes {s t} h := by
    apply selectedV627Strict_ext
    change (F.toPrelaxFunctor.comp (selectedV627StrictProject s).toPrelaxFunctor).comp
        (selectedV627StrictRestrict h).toPrelaxFunctor =
      F.toPrelaxFunctor.comp (selectedV627StrictProject t).toPrelaxFunctor
    rfl

/-- Fix the object labels by the proved equality, retaining dependent
source and target types; no quotienting of different labels. -/
def selectedV628FixedHom {I : Type} {flag : I → SelectedV623Flag}
    (F : PrelaxFunctor B (SelectedV626Object flag)) (o : B → Fin 9)
    (h : (fun a => (F.obj a).index) = o) (a b : B) :
    (a ⟶ b) ⥤ SelectedV626Family flag (o a) (o b) :=
  cast (congrArg (fun k : B → Fin 9 =>
    ((a ⟶ b) ⥤ SelectedV626Family flag (k a) (k b))) h)
    (F.mapFunctor a b)

theorem selectedV628FixedHom_congr {I : Type} {flag : I → SelectedV623Flag}
    {F G : PrelaxFunctor B (SelectedV626Object flag)} (e : F = G)
    (o : B → Fin 9) (hF : (fun a => (F.obj a).index) = o)
    (hG : (fun a => (G.obj a).index) = o) (a b : B) :
    selectedV628FixedHom F o hF a b = selectedV628FixedHom G o hG a b := by
  subst G
  rfl

theorem selectedV628FixedHom_restrict {s t : Site} (k : s ≤ t)
    (F : PrelaxFunctor B (SelectedV626SiteObject s)) (o : B → Fin 9)
    (h : (fun a => (F.obj a).index) = o)
    (h' : (fun a => ((F.comp (selectedV627StrictRestrict k).toPrelaxFunctor).obj a).index) = o)
    (a b : B) :
    selectedV628FixedHom F o h a b ⋙ selectedV623Restrict k (o a) (o b) =
      selectedV628FixedHom (F.comp (selectedV627StrictRestrict k).toPrelaxFunctor)
        o h' a b := by
  subst o
  rfl

theorem selectedV628FixedHom_project (s : Site)
    (F : PrelaxFunctor B SelectedV626GlobalObject) (o : B → Fin 9)
    (h : (fun a => (F.obj a).index) = o)
    (h' : (fun a => ((F.comp (selectedV627StrictProject s).toPrelaxFunctor).obj a).index) = o)
    (a b : B) :
    selectedV628FixedHom F o h a b ⋙ selectedV625Project s (o a) (o b) =
      selectedV628FixedHom (F.comp (selectedV627StrictProject s).toPrelaxFunctor)
        o h' a b := by
  subst o
  rfl

theorem selectedV628Prelax_rebuild {C : Type u'} [Bicategory.{w',v'} C]
    (F : PrelaxFunctor B C) :
    PrelaxFunctor.mkOfHomFunctors F.obj F.mapFunctor = F := by
  cases F with
  | mk F hI hC =>
    cases F with
    | mk F F₂ =>
      cases F
      rfl

theorem selectedV628FixedHom_rebuild {I : Type} {flag : I → SelectedV623Flag}
    (F : PrelaxFunctor B (SelectedV626Object flag)) (o : B → Fin 9)
    (h : (fun a => (F.obj a).index) = o) :
    PrelaxFunctor.mkOfHomFunctors
      (fun a => (⟨o a⟩ : SelectedV626Object flag))
      (selectedV628FixedHom F o h) = F := by
  subst o
  exact selectedV628Prelax_rebuild F

def selectedV628LegHom (T : SelectedV628StrictCone B) (s : Site) (a b : B) :
    (a ⟶ b) ⥤ SelectedV623Fibre s (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) :=
  selectedV628FixedHom (T.leg s).toPrelaxFunctor (selectedV628ConeIndex T)
    (selectedV628ConeIndex_eq T s) a b

theorem selectedV628LegHom_restrict (T : SelectedV628StrictCone B)
    {s t : Site} (k : s ≤ t) (a b : B) :
    selectedV628LegHom T s a b ⋙
      selectedV623Restrict k (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) =
    selectedV628LegHom T t a b := by
  let F := (T.leg s).toPrelaxFunctor
  let G := (T.leg t).toPrelaxFunctor
  have E : F.comp (selectedV627StrictRestrict k).toPrelaxFunctor = G :=
    congrArg (fun U : StrictPseudofunctor B (SelectedV626SiteObject t) =>
      U.toPrelaxFunctor) (T.commutes k)
  have h' : (fun a => ((F.comp (selectedV627StrictRestrict k).toPrelaxFunctor).obj a).index) =
      selectedV628ConeIndex T := selectedV628ConeIndex_eq T s
  exact (selectedV628FixedHom_restrict k F _ (selectedV628ConeIndex_eq T s) h' a b).trans
    (selectedV628FixedHom_congr E _ h' (selectedV628ConeIndex_eq T t) a b)

/-- The explicit v6.25 limit formula, now universe-polymorphic in the
source Hom category. Recover each native flag from its own face. -/
def selectedV628LiftHom (T : SelectedV628StrictCone B) (a b : B) :
    (a ⟶ b) ⥤ SelectedV625Global (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) :=
  Functor.pi' (fun q : SelectedV623Flag =>
    selectedV628LegHom T (Site.face (selectedV623Face q)) a b ⋙
      selectedV625FaceEval q (selectedV628ConeIndex T a) (selectedV628ConeIndex T b))

theorem selectedV628LiftHom_fac (T : SelectedV628StrictCone B) (s : Site) (a b : B) :
    selectedV628LiftHom T a b ⋙
      selectedV625Project s (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) =
    selectedV628LegHom T s a b := by
  apply Functor.pi_ext
  intro q
  have H := selectedV628LegHom_restrict T q.property a b
  exact (congrArg (fun G : (a ⟶ b) ⥤
      SelectedV623Fibre (Site.face (selectedV623Face q.val))
        (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) =>
        G ⋙ selectedV625FaceEval q.val (selectedV628ConeIndex T a) (selectedV628ConeIndex T b)) H).symm

theorem selectedV628LiftHom_uniq (T : SelectedV628StrictCone B) (a b : B)
    (F : (a ⟶ b) ⥤ SelectedV625Global (selectedV628ConeIndex T a) (selectedV628ConeIndex T b))
    (h : ∀ s : Site, F ⋙
      selectedV625Project s (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) =
        selectedV628LegHom T s a b) :
    F = selectedV628LiftHom T a b := by
  apply Functor.pi_ext
  intro q
  exact congrArg (fun G : (a ⟶ b) ⥤
    SelectedV623Fibre (Site.face (selectedV623Face q))
      (selectedV628ConeIndex T a) (selectedV628ConeIndex T b) =>
      G ⋙ selectedV625FaceEval q (selectedV628ConeIndex T a) (selectedV628ConeIndex T b))
    (h (Site.face (selectedV623Face q)))

/-- The global underlying lift is an actual mathlib prelax functor. -/
def selectedV628LiftPrelax (T : SelectedV628StrictCone B) :
    PrelaxFunctor B SelectedV626GlobalObject :=
  PrelaxFunctor.mkOfHomFunctors
    (fun a => ⟨selectedV628ConeIndex T a⟩) (selectedV628LiftHom T)

theorem selectedV628LiftPrelax_fac (T : SelectedV628StrictCone B) (s : Site) :
    (selectedV628LiftPrelax T).comp (selectedV627StrictProject s).toPrelaxFunctor =
      (T.leg s).toPrelaxFunctor := by
  calc
    _ = PrelaxFunctor.mkOfHomFunctors
        (fun a => (⟨selectedV628ConeIndex T a⟩ : SelectedV626SiteObject s))
        (fun a b => selectedV628LiftHom T a b ⋙
          selectedV625Project s (selectedV628ConeIndex T a) (selectedV628ConeIndex T b)) := rfl
    _ = PrelaxFunctor.mkOfHomFunctors
        (fun a => (⟨selectedV628ConeIndex T a⟩ : SelectedV626SiteObject s))
        (selectedV628LegHom T s) := by
      exact congrArg
        (PrelaxFunctor.mkOfHomFunctors
          (fun a => (⟨selectedV628ConeIndex T a⟩ : SelectedV626SiteObject s)))
        (funext (fun a => funext (fun b => selectedV628LiftHom_fac T s a b)))
    _ = _ := selectedV628FixedHom_rebuild (T.leg s).toPrelaxFunctor _
      (selectedV628ConeIndex_eq T s)

theorem selectedV628LiftPrelax_uniq (T : SelectedV628StrictCone B)
    (F : PrelaxFunctor B SelectedV626GlobalObject)
    (h : ∀ s : Site, F.comp (selectedV627StrictProject s).toPrelaxFunctor =
      (T.leg s).toPrelaxFunctor) :
    F = selectedV628LiftPrelax T := by
  have H : (fun a => (F.obj a).index) = selectedV628ConeIndex T := by
    funext a
    exact congrArg (fun G : PrelaxFunctor B (SelectedV626SiteObject selectedV628Anchor) =>
      (G.obj a).index) (h selectedV628Anchor)
  have K : ∀ a b : B, selectedV628FixedHom F _ H a b = selectedV628LiftHom T a b := by
    intro a b
    apply selectedV628LiftHom_uniq
    intro s
    have H' : (fun a => ((F.comp (selectedV627StrictProject s).toPrelaxFunctor).obj a).index) =
        selectedV628ConeIndex T := H
    exact (selectedV628FixedHom_project s F _ H H' a b).trans
      (selectedV628FixedHom_congr (h s) _ H' (selectedV628ConeIndex_eq T s) a b)
  calc
    F = PrelaxFunctor.mkOfHomFunctors
        (fun a => (⟨selectedV628ConeIndex T a⟩ : SelectedV626GlobalObject))
        (selectedV628FixedHom F _ H) := (selectedV628FixedHom_rebuild F _ H).symm
    _ = selectedV628LiftPrelax T := by
      exact congrArg
        (PrelaxFunctor.mkOfHomFunctors
          (fun a => (⟨selectedV628ConeIndex T a⟩ : SelectedV626GlobalObject)))
        (funext (fun a => funext (K a)))

/-- There is exactly one global prelax lift of an arbitrary strict cone. -/
theorem selectedV628LiftPrelax_existsUnique (T : SelectedV628StrictCone B) :
    ∃! F : PrelaxFunctor B SelectedV626GlobalObject,
      ∀ s : Site, F.comp (selectedV627StrictProject s).toPrelaxFunctor =
        (T.leg s).toPrelaxFunctor :=
  ⟨selectedV628LiftPrelax T, selectedV628LiftPrelax_fac T, selectedV628LiftPrelax_uniq T⟩

/-- Transport strict preservation of the unit to a common label function. -/
theorem selectedV628FixedHom_id {I : Type} {flag : I → SelectedV623Flag}
    (F : StrictPseudofunctor B (SelectedV626Object flag)) (o : B → Fin 9)
    (h : (fun a => (F.obj a).index) = o) (a : B) :
    (selectedV628FixedHom F.toPrelaxFunctor o h a a).obj (𝟙 a) =
      selectedV626Id flag (o a) := by
  subst o
  exact F.map_id a

theorem selectedV628FixedHom_comp {I : Type} {flag : I → SelectedV623Flag}
    (F : StrictPseudofunctor B (SelectedV626Object flag)) (o : B → Fin 9)
    (h : (fun a => (F.obj a).index) = o)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (selectedV628FixedHom F.toPrelaxFunctor o h a c).obj (f ≫ g) =
      selectedV626Compose
        ((selectedV628FixedHom F.toPrelaxFunctor o h a b).obj f)
        ((selectedV628FixedHom F.toPrelaxFunctor o h b c).obj g) := by
  subst o
  exact F.map_comp f g

theorem selectedV628Lift_id (T : SelectedV628StrictCone B) (a : B) :
    (selectedV628LiftPrelax T).map (𝟙 a) = 𝟙 ((selectedV628LiftPrelax T).obj a) := by
  change (selectedV628LiftHom T a a).obj (𝟙 a) =
    selectedV626Id (fun q : SelectedV623Flag => q) (selectedV628ConeIndex T a)
  funext q
  exact congrArg
    (fun X : SelectedV623Fibre (Site.face (selectedV623Face q))
      (selectedV628ConeIndex T a) (selectedV628ConeIndex T a) => X ⟨q, le_rfl⟩)
    (selectedV628FixedHom_id (T.leg (Site.face (selectedV623Face q)))
      (selectedV628ConeIndex T) (selectedV628ConeIndex_eq T _) a)

theorem selectedV628Lift_comp (T : SelectedV628StrictCone B)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (selectedV628LiftPrelax T).map (f ≫ g) =
      (selectedV628LiftPrelax T).map f ≫ (selectedV628LiftPrelax T).map g := by
  change (selectedV628LiftHom T a c).obj (f ≫ g) =
    selectedV626Compose ((selectedV628LiftHom T a b).obj f)
      ((selectedV628LiftHom T b c).obj g)
  funext q
  exact congrArg
    (fun X : SelectedV623Fibre (Site.face (selectedV623Face q))
      (selectedV628ConeIndex T a) (selectedV628ConeIndex T c) => X ⟨q, le_rfl⟩)
    (selectedV628FixedHom_comp (T.leg (Site.face (selectedV623Face q)))
      (selectedV628ConeIndex T) (selectedV628ConeIndex_eq T _) f g)

/-- Any strict lift is unique as an actual strict pseudofunctor.
Existence of a strict lift is not inferred merely from the prelax lift. -/
theorem selectedV628StrictLift_uniq (T : SelectedV628StrictCone B)
    (F G : StrictPseudofunctor B SelectedV626GlobalObject)
    (hF : ∀ s : Site, F.comp (selectedV627StrictProject s) = T.leg s)
    (hG : ∀ s : Site, G.comp (selectedV627StrictProject s) = T.leg s) : F = G := by
  apply selectedV627Strict_ext
  exact (selectedV628LiftPrelax_uniq T F.toPrelaxFunctor
    (fun s => congrArg (fun U : StrictPseudofunctor B (SelectedV626SiteObject s) =>
      U.toPrelaxFunctor) (hF s))).trans
    (selectedV628LiftPrelax_uniq T G.toPrelaxFunctor
      (fun s => congrArg (fun U : StrictPseudofunctor B (SelectedV626SiteObject s) =>
        U.toPrelaxFunctor) (hG s))).symm

end Cones

#print axioms selectedV628Anchor
#print axioms selectedV628AcrossOriginalEdge
#print axioms selectedV628PentagonConstant
#print axioms selectedV628DartConstant
#print axioms selectedV628HexagonConstant
#print axioms selectedV628IncidenceConstant
#print axioms SelectedV628StrictCone
#print axioms selectedV628ConeIndex
#print axioms selectedV628ConeIndex_eq
#print axioms selectedV628ConeOf
#print axioms selectedV628FixedHom
#print axioms selectedV628FixedHom_congr
#print axioms selectedV628FixedHom_restrict
#print axioms selectedV628FixedHom_project
#print axioms selectedV628Prelax_rebuild
#print axioms selectedV628FixedHom_rebuild
#print axioms selectedV628LegHom
#print axioms selectedV628LegHom_restrict
#print axioms selectedV628LiftHom
#print axioms selectedV628LiftHom_fac
#print axioms selectedV628LiftHom_uniq
#print axioms selectedV628LiftPrelax
#print axioms selectedV628LiftPrelax_fac
#print axioms selectedV628LiftPrelax_uniq
#print axioms selectedV628LiftPrelax_existsUnique
#print axioms selectedV628FixedHom_id
#print axioms selectedV628FixedHom_comp
#print axioms selectedV628Lift_id
#print axioms selectedV628Lift_comp
#print axioms selectedV628StrictLift_uniq

end
end KUOS.Architecture.QiC60SharedEdgeV628
