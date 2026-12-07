import KUOS.Architecture.QiC60SharedEdgeNonStrictStrongTransformationDescentV6_45
import Mathlib.CategoryTheory.Bicategory.Modification.Pseudo

/-!
Qi v6.46 R1 candidate: exact modification descent with fixed global arbitrary
pseudofunctors and fixed actual strong transformations. All local
components are on the original genuine incidence diagram.
This does not assert a weak-cone bilimit or higher strictification.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV646
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV645
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

variable {B : Type u} [Bicategory.{w,v} B]
variable {F G : Pseudofunctor B SelectedV626GlobalObject}
variable {η θ ι : Pseudofunctor.StrongTrans F G}

/-- Actual mathlib modifications between the localized fixed endpoints. -/
abbrev SelectedV646Leg
    (η θ : Pseudofunctor.StrongTrans F G)
    (s : Site) :=
  Pseudofunctor.StrongTrans.Modification
    (selectedV645Localize η s) (selectedV645Localize θ s)

/-- Reindex all genuine two-cell components, preserving naturality. -/
def selectedV646Localize (Γ : Pseudofunctor.StrongTrans.Modification η θ)
    (s : Site) : SelectedV646Leg η θ s where
  app a q := Γ.app a q.val
  naturality {a b} f := by
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj b)).map
      (Γ.naturality f)

/-- The endpoints are fixed, so compatibility is ordinary typed equality
of two-cells on each original incidence restriction. -/
structure SelectedV646Family
    (η θ : Pseudofunctor.StrongTrans F G) where
  leg : (s : Site) → SelectedV646Leg η θ s
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    (leg s).app a (selectedV623Include h q) = (leg t).app a q

theorem selectedV646Family_ext {T U : SelectedV646Family η θ}
    (h : ∀ s : Site, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht =>
    cases U with
    | mk u hu =>
      change ∀ s : Site, t s = u s at h
      have E : t = u := funext h
      subst u
      rfl

def selectedV646ConeOf (Γ : Pseudofunctor.StrongTrans.Modification η θ) :
    SelectedV646Family η θ where
  leg s := selectedV646Localize Γ s
  app_compat := by intro s t h a q; rfl

/-- Recover the component on a genuine flag from its own supporting face. -/
def selectedV646LiftApp (T : SelectedV646Family η θ) (a : B) :
    η.app a ⟶ θ.app a :=
  fun q => (T.leg (Site.face (selectedV623Face q))).app a ⟨q, le_rfl⟩

theorem selectedV646LiftApp_fac (T : SelectedV646Family η θ)
    (s : Site) (a : B) (q : SelectedV623Over s) :
    selectedV646LiftApp T a q.val = (T.leg s).app a q := by
  exact (T.app_compat q.property a ⟨q.val, le_rfl⟩).symm

/-- Modification naturality is reflected by the full family of flag
coordinates. Its two sides use the actual strong naturality homs. -/
def selectedV646Lift (T : SelectedV646Family η θ) :
    Pseudofunctor.StrongTrans.Modification η θ where
  app := selectedV646LiftApp T
  naturality {a b} f := by
    funext q
    exact congrFun ((T.leg (Site.face (selectedV623Face q))).naturality f)
      ⟨q, le_rfl⟩

theorem selectedV646Lift_fac (T : SelectedV646Family η θ) (s : Site) :
    selectedV646Localize (selectedV646Lift T) s = T.leg s := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a q
  exact selectedV646LiftApp_fac T s a q

theorem selectedV646LiftConeOf
    (Γ : Pseudofunctor.StrongTrans.Modification η θ) :
    selectedV646Lift (selectedV646ConeOf Γ) = Γ := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  rfl

theorem selectedV646ConeOfLift (T : SelectedV646Family η θ) :
    selectedV646ConeOf (selectedV646Lift T) = T := by
  apply selectedV646Family_ext
  exact selectedV646Lift_fac T

/-- Exact type equivalence for fixed-endpoint modifications. -/
def selectedV646ModificationEquiv :
    Pseudofunctor.StrongTrans.Modification η θ ≃ SelectedV646Family η θ where
  toFun := selectedV646ConeOf
  invFun := selectedV646Lift
  left_inv := selectedV646LiftConeOf
  right_inv := selectedV646ConeOfLift

theorem selectedV646Lift_existsUnique (T : SelectedV646Family η θ) :
    ∃! Γ : Pseudofunctor.StrongTrans.Modification η θ,
      ∀ s : Site, selectedV646Localize Γ s = T.leg s := by
  refine ⟨selectedV646Lift T, selectedV646Lift_fac T, ?_⟩
  intro Γ h
  apply selectedV646ModificationEquiv.injective
  exact (selectedV646Family_ext h).trans (selectedV646ConeOfLift T).symm

/-- Localization preserves the actual identity modification. -/
theorem selectedV646Localize_id
    (η : Pseudofunctor.StrongTrans F G) (s : Site) :
    selectedV646Localize (Pseudofunctor.StrongTrans.Modification.id η) s =
      Pseudofunctor.StrongTrans.Modification.id (selectedV645Localize η s) := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  rfl

/-- Localization preserves actual vertical composition. -/
theorem selectedV646Localize_vcomp
    (Γ : Pseudofunctor.StrongTrans.Modification η θ)
    (D : Pseudofunctor.StrongTrans.Modification θ ι) (s : Site) :
    selectedV646Localize (Pseudofunctor.StrongTrans.Modification.vcomp Γ D) s =
      Pseudofunctor.StrongTrans.Modification.vcomp
        (selectedV646Localize Γ s) (selectedV646Localize D s) := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  rfl

#print axioms SelectedV646Leg
#print axioms selectedV646Localize
#print axioms SelectedV646Family
#print axioms selectedV646Family_ext
#print axioms selectedV646ConeOf
#print axioms selectedV646LiftApp
#print axioms selectedV646LiftApp_fac
#print axioms selectedV646Lift
#print axioms selectedV646Lift_fac
#print axioms selectedV646LiftConeOf
#print axioms selectedV646ConeOfLift
#print axioms selectedV646ModificationEquiv
#print axioms selectedV646Lift_existsUnique
#print axioms selectedV646Localize_id
#print axioms selectedV646Localize_vcomp
end
end KUOS.Architecture.QiC60SharedEdgeV646
