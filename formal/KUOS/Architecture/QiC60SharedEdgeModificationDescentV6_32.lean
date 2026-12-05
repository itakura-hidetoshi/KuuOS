import KUOS.Architecture.QiC60SharedEdgeStrongTransformationDescentV6_31
import Mathlib.CategoryTheory.Bicategory.Modification.Pseudo

/-!
Qi v6.32 R1: exact modification descent with fixed global strict
pseudofunctors and fixed actual strong transformations. All local
components are on the original genuine incidence diagram.
This does not assert a weak-cone bilimit or higher strictification.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV632
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

variable {B : Type u} [Bicategory.{w,v} B]
variable {F G : StrictPseudofunctor B SelectedV626GlobalObject}
variable {η θ ι : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}

/-- Actual mathlib modifications between the localized fixed endpoints. -/
abbrev SelectedV632Leg
    (η θ : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (s : Site) :=
  Pseudofunctor.StrongTrans.Modification
    (selectedV631Localize η s) (selectedV631Localize θ s)

/-- Reindex all genuine two-cell components, preserving naturality. -/
def selectedV632Localize (Γ : Pseudofunctor.StrongTrans.Modification η θ)
    (s : Site) : SelectedV632Leg η θ s where
  app a q := Γ.app a q.val
  naturality {a b} f := by
    exact congrArg (selectedV627ProjectHom s (F.obj a) (G.obj b)).map
      (Γ.naturality f)

/-- The endpoints are fixed, so compatibility is ordinary typed equality
of two-cells on each original incidence restriction. -/
structure SelectedV632Family
    (η θ : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) where
  leg : (s : Site) → SelectedV632Leg η θ s
  app_compat : ∀ {s t : Site} (h : s ≤ t) (a : B) (q : SelectedV623Over t),
    (leg s).app a (selectedV623Include h q) = (leg t).app a q

theorem selectedV632Family_ext {T U : SelectedV632Family η θ}
    (h : ∀ s : Site, T.leg s = U.leg s) : T = U := by
  cases T with
  | mk t ht =>
    cases U with
    | mk u hu =>
      change ∀ s : Site, t s = u s at h
      have E : t = u := funext h
      subst u
      rfl

def selectedV632ConeOf (Γ : Pseudofunctor.StrongTrans.Modification η θ) :
    SelectedV632Family η θ where
  leg s := selectedV632Localize Γ s
  app_compat := by intro s t h a q; rfl

/-- Recover the component on a genuine flag from its own supporting face. -/
def selectedV632LiftApp (T : SelectedV632Family η θ) (a : B) :
    η.app a ⟶ θ.app a :=
  fun q => (T.leg (Site.face (selectedV623Face q))).app a ⟨q, le_rfl⟩

theorem selectedV632LiftApp_fac (T : SelectedV632Family η θ)
    (s : Site) (a : B) (q : SelectedV623Over s) :
    selectedV632LiftApp T a q.val = (T.leg s).app a q := by
  exact (T.app_compat q.property a ⟨q.val, le_rfl⟩).symm

/-- Modification naturality is reflected by the full family of flag
coordinates. Its two sides use the actual strong naturality homs. -/
def selectedV632Lift (T : SelectedV632Family η θ) :
    Pseudofunctor.StrongTrans.Modification η θ where
  app := selectedV632LiftApp T
  naturality {a b} f := by
    funext q
    exact congrFun ((T.leg (Site.face (selectedV623Face q))).naturality f)
      ⟨q, le_rfl⟩

theorem selectedV632Lift_fac (T : SelectedV632Family η θ) (s : Site) :
    selectedV632Localize (selectedV632Lift T) s = T.leg s := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a q
  exact selectedV632LiftApp_fac T s a q

theorem selectedV632LiftConeOf
    (Γ : Pseudofunctor.StrongTrans.Modification η θ) :
    selectedV632Lift (selectedV632ConeOf Γ) = Γ := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  rfl

theorem selectedV632ConeOfLift (T : SelectedV632Family η θ) :
    selectedV632ConeOf (selectedV632Lift T) = T := by
  apply selectedV632Family_ext
  exact selectedV632Lift_fac T

/-- Exact type equivalence for fixed-endpoint modifications. -/
def selectedV632ModificationEquiv :
    Pseudofunctor.StrongTrans.Modification η θ ≃ SelectedV632Family η θ where
  toFun := selectedV632ConeOf
  invFun := selectedV632Lift
  left_inv := selectedV632LiftConeOf
  right_inv := selectedV632ConeOfLift

theorem selectedV632Lift_existsUnique (T : SelectedV632Family η θ) :
    ∃! Γ : Pseudofunctor.StrongTrans.Modification η θ,
      ∀ s : Site, selectedV632Localize Γ s = T.leg s := by
  refine ⟨selectedV632Lift T, selectedV632Lift_fac T, ?_⟩
  intro Γ h
  apply selectedV632ModificationEquiv.injective
  exact (selectedV632Family_ext h).trans (selectedV632ConeOfLift T).symm

/-- Localization preserves the actual identity modification. -/
theorem selectedV632Localize_id
    (η : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) (s : Site) :
    selectedV632Localize (Pseudofunctor.StrongTrans.Modification.id η) s =
      Pseudofunctor.StrongTrans.Modification.id (selectedV631Localize η s) := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  rfl

/-- Localization preserves actual vertical composition. -/
theorem selectedV632Localize_vcomp
    (Γ : Pseudofunctor.StrongTrans.Modification η θ)
    (Δ : Pseudofunctor.StrongTrans.Modification θ ι) (s : Site) :
    selectedV632Localize (Pseudofunctor.StrongTrans.Modification.vcomp Γ Δ) s =
      Pseudofunctor.StrongTrans.Modification.vcomp
        (selectedV632Localize Γ s) (selectedV632Localize Δ s) := by
  apply Pseudofunctor.StrongTrans.Modification.ext
  rfl

#print axioms SelectedV632Leg
#print axioms selectedV632Localize
#print axioms SelectedV632Family
#print axioms selectedV632Family_ext
#print axioms selectedV632ConeOf
#print axioms selectedV632LiftApp
#print axioms selectedV632LiftApp_fac
#print axioms selectedV632Lift
#print axioms selectedV632Lift_fac
#print axioms selectedV632LiftConeOf
#print axioms selectedV632ConeOfLift
#print axioms selectedV632ModificationEquiv
#print axioms selectedV632Lift_existsUnique
#print axioms selectedV632Localize_id
#print axioms selectedV632Localize_vcomp
end
end KUOS.Architecture.QiC60SharedEdgeV632
