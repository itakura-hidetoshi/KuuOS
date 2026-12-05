import KUOS.Architecture.QiC60SharedEdgeStrictConePrelaxDescentV6_28

/-!
Qi v6.29 R1 candidate: strict pseudofunctor descent over the genuine
C60 incidence diagram. Use the unique v6.28 prelax lift, preserve
the two strict 1-cell laws, and reflect all five coherence laws
through the actual face projections of the dependent Hom categories.
No new logical axioms, no weak-cone or general bilimit claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV629
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV628
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w u' v' w'

section Transfer
variable {B : Type u} [Bicategory.{w,v} B]
variable {C : Type u'} [Bicategory.{w',v'} C]

/-- Whiskering equality transport is itself equality transport. -/
theorem selectedV629WhiskerLeftEqToHom {a b c : C} (f : a ⟶ b)
    {g g' : b ⟶ c} (e : g = g') :
    f ◁ eqToHom e = eqToHom (congrArg (fun k => f ≫ k) e) := by
  subst g'
  simp only [eqToHom_refl, Bicategory.whiskerLeft_id]

theorem selectedV629WhiskerRightEqToHom {a b c : C}
    {f f' : a ⟶ b} (e : f = f') (g : b ⟶ c) :
    eqToHom e ▷ g = eqToHom (congrArg (fun k => k ≫ g) e) := by
  subst f'
  simp only [eqToHom_refl, Bicategory.id_whiskerRight]

/-- The five remaining strict coherence laws on fixed prelax data.
Equality proofs of the boundaries are retained explicitly. -/
structure SelectedV629Coherence (F : PrelaxFunctor B C)
    (hi : ∀ a : B, F.map (𝟙 a) = 𝟙 (F.obj a))
    (hc : ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
      F.map (f ≫ g) = F.map f ≫ F.map g) : Prop where
  map₂_whisker_left :
    ∀ {a b c : B} (f : a ⟶ b) {g g' : b ⟶ c} (η : g ⟶ g'),
      F.map₂ (f ◁ η) = eqToHom (hc f g) ≫
        F.map f ◁ F.map₂ η ≫ eqToHom (hc f g').symm
  map₂_whisker_right :
    ∀ {a b c : B} {f f' : a ⟶ b} (η : f ⟶ f') (g : b ⟶ c),
      F.map₂ (η ▷ g) = eqToHom (hc f g) ≫
        F.map₂ η ▷ F.map g ≫ eqToHom (hc f' g).symm
  map₂_left_unitor :
    ∀ {a b : B} (f : a ⟶ b),
      F.map₂ (λ_ f).hom = eqToHom (by rw [hc (𝟙 a) f, hi a]) ≫
        (λ_ (F.map f)).hom
  map₂_right_unitor :
    ∀ {a b : B} (f : a ⟶ b),
      F.map₂ (ρ_ f).hom = eqToHom (by rw [hc f (𝟙 b), hi b]) ≫
        (ρ_ (F.map f)).hom
  map₂_associator :
    ∀ {a b c d : B} (f : a ⟶ b) (g : b ⟶ c) (h : c ⟶ d),
      F.map₂ (α_ f g h).hom = eqToHom (by simp only [hc]) ≫
        (α_ (F.map f) (F.map g) (F.map h)).hom ≫
        eqToHom (by simp only [hc])

/-- Recover the strict core laws from a genuine strict pseudofunctor,
also when its underlying prelax data are presented by an equal functor. -/
theorem selectedV629CoherenceOfStrict (G : PrelaxFunctor B C)
    (F : StrictPseudofunctor B C) (e : G = F.toPrelaxFunctor)
    (hi : ∀ a : B, G.map (𝟙 a) = 𝟙 (G.obj a))
    (hc : ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
      G.map (f ≫ g) = G.map f ≫ G.map g) :
    SelectedV629Coherence G hi (@hc) := by
  subst G
  constructor
  · intro a b c f g g' η
    simpa only [F.mapComp_eq_eqToIso, eqToIso.hom, eqToIso.inv] using
      F.map₂_whisker_left f η
  · intro a b c f f' η g
    simpa only [F.mapComp_eq_eqToIso, eqToIso.hom, eqToIso.inv] using
      F.map₂_whisker_right η g
  · intro a b f
    simpa only [F.mapComp_eq_eqToIso, F.mapId_eq_eqToIso, eqToIso.hom,
      selectedV629WhiskerRightEqToHom, Category.assoc, eqToHom_trans_assoc] using
      F.map₂_left_unitor f
  · intro a b f
    simpa only [F.mapComp_eq_eqToIso, F.mapId_eq_eqToIso, eqToIso.hom,
      selectedV629WhiskerLeftEqToHom, Category.assoc, eqToHom_trans_assoc] using
      F.map₂_right_unitor f
  · intro a b c d f g h
    simpa only [F.mapComp_eq_eqToIso, eqToIso.hom, eqToIso.inv,
      selectedV629WhiskerLeftEqToHom, selectedV629WhiskerRightEqToHom,
      Category.assoc, eqToHom_trans, eqToHom_trans_assoc] using
      F.map₂_associator f g h
end Transfer

section Cones
variable {B : Type u} [Bicategory.{w,v} B]

def selectedV629Projected (T : SelectedV628StrictCone B) (s : Site) :
    PrelaxFunctor B (SelectedV626SiteObject s) :=
  (selectedV628LiftPrelax T).comp (selectedV627StrictProject s).toPrelaxFunctor

theorem selectedV629Projected_id (T : SelectedV628StrictCone B) (s : Site) (a : B) :
    (selectedV629Projected T s).map (𝟙 a) = 𝟙 ((selectedV629Projected T s).obj a) :=
  (congrArg (fun k => (selectedV627StrictProject s).map k)
    (selectedV628Lift_id T a)).trans
      ((selectedV627StrictProject s).map_id ((selectedV628LiftPrelax T).obj a))

theorem selectedV629Projected_comp (T : SelectedV628StrictCone B) (s : Site)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (selectedV629Projected T s).map (f ≫ g) =
      (selectedV629Projected T s).map f ≫ (selectedV629Projected T s).map g :=
  (congrArg (fun k => (selectedV627StrictProject s).map k)
    (selectedV628Lift_comp T f g)).trans
      ((selectedV627StrictProject s).map_comp
        ((selectedV628LiftPrelax T).map f) ((selectedV628LiftPrelax T).map g))

theorem selectedV629ProjectedCoherence (T : SelectedV628StrictCone B) (s : Site) :
    SelectedV629Coherence (selectedV629Projected T s)
      (selectedV629Projected_id T s) (@selectedV629Projected_comp B _ T s) :=
  selectedV629CoherenceOfStrict (selectedV629Projected T s) (T.leg s)
    (selectedV628LiftPrelax_fac T s) (selectedV629Projected_id T s)
    (@selectedV629Projected_comp B _ T s)

/-- Equalities of two-cells in the global native Hom category are
reflected by the genuine faces. The projection is reindexing, so it
commutes definitionally with the pointwise whiskers and coherence isos.
The only non-definitional transports are handled by eqToHom_map. -/
theorem selectedV629LiftCoherence (T : SelectedV628StrictCone B) :
    SelectedV629Coherence (selectedV628LiftPrelax T)
      (selectedV628Lift_id T) (@selectedV628Lift_comp B _ T) := by
  constructor
  · intro a b c f g g' η
    apply (selectedV627GlobalFaces_hom_reflect
      (a := (selectedV628LiftPrelax T).obj a)
      (b := (selectedV628LiftPrelax T).obj c) _ _).2
    intro p
    simp only [Functor.map_comp, eqToHom_map]
    exact (selectedV629ProjectedCoherence T (Site.face p)).map₂_whisker_left f η
  · intro a b c f f' η g
    apply (selectedV627GlobalFaces_hom_reflect
      (a := (selectedV628LiftPrelax T).obj a)
      (b := (selectedV628LiftPrelax T).obj c) _ _).2
    intro p
    simp only [Functor.map_comp, eqToHom_map]
    exact (selectedV629ProjectedCoherence T (Site.face p)).map₂_whisker_right η g
  · intro a b f
    apply (selectedV627GlobalFaces_hom_reflect
      (a := (selectedV628LiftPrelax T).obj a)
      (b := (selectedV628LiftPrelax T).obj b) _ _).2
    intro p
    simp only [Functor.map_comp, eqToHom_map]
    exact (selectedV629ProjectedCoherence T (Site.face p)).map₂_left_unitor f
  · intro a b f
    apply (selectedV627GlobalFaces_hom_reflect
      (a := (selectedV628LiftPrelax T).obj a)
      (b := (selectedV628LiftPrelax T).obj b) _ _).2
    intro p
    simp only [Functor.map_comp, eqToHom_map]
    exact (selectedV629ProjectedCoherence T (Site.face p)).map₂_right_unitor f
  · intro a b c d f g h
    apply (selectedV627GlobalFaces_hom_reflect
      (a := (selectedV628LiftPrelax T).obj a)
      (b := (selectedV628LiftPrelax T).obj d) _ _).2
    intro p
    simp only [Functor.map_comp, eqToHom_map]
    exact (selectedV629ProjectedCoherence T (Site.face p)).map₂_associator f g h

/-- Actual mathlib strict pseudofunctor core on the existing lift. -/
def selectedV629LiftCore (T : SelectedV628StrictCone B) :
    StrictPseudofunctorCore B SelectedV626GlobalObject where
  toPrelaxFunctor := selectedV628LiftPrelax T
  map_id := selectedV628Lift_id T
  map_comp := selectedV628Lift_comp T
  map₂_whisker_left := (selectedV629LiftCoherence T).map₂_whisker_left
  map₂_whisker_right := (selectedV629LiftCoherence T).map₂_whisker_right
  map₂_left_unitor := (selectedV629LiftCoherence T).map₂_left_unitor
  map₂_right_unitor := (selectedV629LiftCoherence T).map₂_right_unitor
  map₂_associator := (selectedV629LiftCoherence T).map₂_associator

def selectedV629LiftStrict (T : SelectedV628StrictCone B) :
    StrictPseudofunctor B SelectedV626GlobalObject :=
  StrictPseudofunctor.mk' (selectedV629LiftCore T)

theorem selectedV629LiftStrict_underlying (T : SelectedV628StrictCone B) :
    (selectedV629LiftStrict T).toPrelaxFunctor = selectedV628LiftPrelax T := rfl

theorem selectedV629LiftStrict_fac (T : SelectedV628StrictCone B) (s : Site) :
    (selectedV629LiftStrict T).comp (selectedV627StrictProject s) = T.leg s := by
  apply selectedV627Strict_ext
  exact selectedV628LiftPrelax_fac T s

/-- Existence and uniqueness for strict compatible cones, with arbitrary
source bicategory. No weak or pseudonatural cone is asserted. -/
theorem selectedV629LiftStrict_existsUnique (T : SelectedV628StrictCone B) :
    ∃! F : StrictPseudofunctor B SelectedV626GlobalObject,
      ∀ s : Site, F.comp (selectedV627StrictProject s) = T.leg s :=
  ⟨selectedV629LiftStrict T, selectedV629LiftStrict_fac T,
    fun F h => selectedV628StrictLift_uniq T F (selectedV629LiftStrict T)
      h (selectedV629LiftStrict_fac T)⟩

theorem selectedV629LiftConeOf (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    selectedV629LiftStrict (selectedV628ConeOf F) = F :=
  selectedV628StrictLift_uniq (selectedV628ConeOf F) _ F
    (selectedV629LiftStrict_fac (selectedV628ConeOf F)) (fun _ => rfl)

end Cones

#print axioms selectedV629WhiskerLeftEqToHom
#print axioms selectedV629WhiskerRightEqToHom
#print axioms SelectedV629Coherence
#print axioms selectedV629CoherenceOfStrict
#print axioms selectedV629Projected
#print axioms selectedV629Projected_id
#print axioms selectedV629Projected_comp
#print axioms selectedV629ProjectedCoherence
#print axioms selectedV629LiftCoherence
#print axioms selectedV629LiftCore
#print axioms selectedV629LiftStrict
#print axioms selectedV629LiftStrict_underlying
#print axioms selectedV629LiftStrict_fac
#print axioms selectedV629LiftStrict_existsUnique
#print axioms selectedV629LiftConeOf

end
end KUOS.Architecture.QiC60SharedEdgeV629
