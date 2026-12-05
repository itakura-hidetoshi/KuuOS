import KUOS.Architecture.QiC60SharedEdgeStrictConeDescentV6_29

/-!
Qi v6.30 R1 candidate: natural strict-cone representability.
The exact v6.29 universal lift gives an equivalence of types.
Precomposition by actual mathlib strict pseudofunctors preserves
compatible genuine incidence cones and the equivalence in both directions.
This is naturality on strict pseudofunctors, not yet on transformations
or modifications; no weak cone or bicategorical bilimit is asserted.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV630
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV628
open KUOS.Architecture.QiC60SharedEdgeV629
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uA vA wA uB vB wB uC vC wC uD vD wD

section StrictComposition
variable {A : Type uA} [Bicategory.{wA,vA} A]
variable {B : Type uB} [Bicategory.{wB,vB} B]
variable {C : Type uC} [Bicategory.{wC,vC} C]
variable {D : Type uD} [Bicategory.{wD,vD} D]

/-- Strict composition laws are proved on actual mathlib pseudofunctors
by the certified reflection to their underlying prelax functors. -/
theorem selectedV630Strict_id_comp (F : StrictPseudofunctor A B) :
    (StrictPseudofunctor.id A).comp F = F := by
  apply selectedV627Strict_ext
  rfl

theorem selectedV630Strict_comp_id (F : StrictPseudofunctor A B) :
    F.comp (StrictPseudofunctor.id B) = F := by
  apply selectedV627Strict_ext
  rfl

theorem selectedV630Strict_comp_assoc (F : StrictPseudofunctor A B)
    (G : StrictPseudofunctor B C) (H : StrictPseudofunctor C D) :
    (F.comp G).comp H = F.comp (G.comp H) := by
  apply selectedV627Strict_ext
  rfl
end StrictComposition

section Cones
variable {B : Type uB} [Bicategory.{wB,vB} B]

/-- Compatibility witnesses are propositions; actual legs determine a cone. -/
theorem selectedV630Cone_ext {T U : SelectedV628StrictCone B}
    (h : ∀ s : Site, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht =>
    cases U with
    | mk u hu =>
      change ∀ s : Site, t s = u s at h
      have E : t = u := funext h
      subst u
      rfl

theorem selectedV630ConeOfLift (T : SelectedV628StrictCone B) :
    selectedV628ConeOf (selectedV629LiftStrict T) = T := by
  apply selectedV630Cone_ext
  intro s
  exact selectedV629LiftStrict_fac T s

/-- The strict universal mapping property is an actual equivalence of types,
with the canonical restriction and the certified lift as its two maps. -/
def selectedV630StrictConeEquiv :
    StrictPseudofunctor B SelectedV626GlobalObject ≃ SelectedV628StrictCone B where
  toFun := selectedV628ConeOf
  invFun := selectedV629LiftStrict
  left_inv := selectedV629LiftConeOf
  right_inv := selectedV630ConeOfLift

theorem selectedV630StrictConeEquiv_apply
    (F : StrictPseudofunctor B SelectedV626GlobalObject) (s : Site) :
    (selectedV630StrictConeEquiv F).leg s =
      F.comp (selectedV627StrictProject s) := rfl

theorem selectedV630StrictConeEquiv_symm_apply (T : SelectedV628StrictCone B) :
    selectedV630StrictConeEquiv.symm T = selectedV629LiftStrict T := rfl

/-- The genuine strict projections jointly reflect equality of global
strict pseudofunctors, with no assumption about their source objects. -/
theorem selectedV630StrictProject_jointly_injective
    (F G : StrictPseudofunctor B SelectedV626GlobalObject)
    (h : ∀ s : Site, F.comp (selectedV627StrictProject s) =
      G.comp (selectedV627StrictProject s)) : F = G := by
  apply selectedV630StrictConeEquiv.injective
  apply selectedV630Cone_ext
  exact h
end Cones

section Naturality
variable {A : Type uA} [Bicategory.{wA,vA} A]
variable {B : Type uB} [Bicategory.{wB,vB} B]
variable {C : Type uC} [Bicategory.{wC,vC} C]

/-- Change the source by a genuine strict pseudofunctor, retaining every
incidence leg and its exact compatibility equality. -/
def selectedV630Precompose (H : StrictPseudofunctor A B)
    (T : SelectedV628StrictCone B) : SelectedV628StrictCone A where
  leg s := H.comp (T.leg s)
  commutes {s t} h :=
    (selectedV630Strict_comp_assoc H (T.leg s)
      (selectedV627StrictRestrict h)).trans
      (congrArg (fun K : StrictPseudofunctor B (SelectedV626SiteObject t) =>
        H.comp K) (T.commutes h))

theorem selectedV630Precompose_leg (H : StrictPseudofunctor A B)
    (T : SelectedV628StrictCone B) (s : Site) :
    (selectedV630Precompose H T).leg s = H.comp (T.leg s) := rfl

theorem selectedV630Precompose_id (T : SelectedV628StrictCone B) :
    selectedV630Precompose (StrictPseudofunctor.id B) T = T := by
  apply selectedV630Cone_ext
  intro s
  exact selectedV630Strict_id_comp (T.leg s)

theorem selectedV630Precompose_comp (K : StrictPseudofunctor A B)
    (H : StrictPseudofunctor B C) (T : SelectedV628StrictCone C) :
    selectedV630Precompose (K.comp H) T =
      selectedV630Precompose K (selectedV630Precompose H T) := by
  apply selectedV630Cone_ext
  intro s
  exact selectedV630Strict_comp_assoc K H (T.leg s)

theorem selectedV630ConeOf_precompose (H : StrictPseudofunctor A B)
    (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    selectedV628ConeOf (H.comp F) =
      selectedV630Precompose H (selectedV628ConeOf F) := by
  apply selectedV630Cone_ext
  intro s
  exact selectedV630Strict_comp_assoc H F (selectedV627StrictProject s)

theorem selectedV630Lift_precompose (H : StrictPseudofunctor A B)
    (T : SelectedV628StrictCone B) :
    selectedV629LiftStrict (selectedV630Precompose H T) =
      H.comp (selectedV629LiftStrict T) := by
  apply selectedV628StrictLift_uniq (selectedV630Precompose H T)
  · exact selectedV629LiftStrict_fac (selectedV630Precompose H T)
  · intro s
    exact (selectedV630Strict_comp_assoc H (selectedV629LiftStrict T)
      (selectedV627StrictProject s)).trans
      (congrArg (fun F : StrictPseudofunctor B (SelectedV626SiteObject s) =>
        H.comp F) (selectedV629LiftStrict_fac T s))

/-- Naturality as an equality of the two maps around the strict square. -/
theorem selectedV630Equiv_natural (H : StrictPseudofunctor A B) :
    (fun F : StrictPseudofunctor B SelectedV626GlobalObject =>
      selectedV630StrictConeEquiv (H.comp F)) =
    (fun F : StrictPseudofunctor B SelectedV626GlobalObject =>
      selectedV630Precompose H (selectedV630StrictConeEquiv F)) := by
  funext F
  exact selectedV630ConeOf_precompose H F

theorem selectedV630Equiv_symm_natural (H : StrictPseudofunctor A B) :
    (fun T : SelectedV628StrictCone B =>
      selectedV630StrictConeEquiv.symm (selectedV630Precompose H T)) =
    (fun T : SelectedV628StrictCone B =>
      H.comp (selectedV630StrictConeEquiv.symm T)) := by
  funext T
  exact selectedV630Lift_precompose H T
end Naturality

#print axioms selectedV630Strict_id_comp
#print axioms selectedV630Strict_comp_id
#print axioms selectedV630Strict_comp_assoc
#print axioms selectedV630Cone_ext
#print axioms selectedV630ConeOfLift
#print axioms selectedV630StrictConeEquiv
#print axioms selectedV630StrictConeEquiv_apply
#print axioms selectedV630StrictConeEquiv_symm_apply
#print axioms selectedV630StrictProject_jointly_injective
#print axioms selectedV630Precompose
#print axioms selectedV630Precompose_leg
#print axioms selectedV630Precompose_id
#print axioms selectedV630Precompose_comp
#print axioms selectedV630ConeOf_precompose
#print axioms selectedV630Lift_precompose
#print axioms selectedV630Equiv_natural
#print axioms selectedV630Equiv_symm_natural

end
end KUOS.Architecture.QiC60SharedEdgeV630
