import KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77

/-! Qi v6.78 R1 candidate: classify the zero fibre of the existing natural
weight on the unchanged v6.75 contextual quotient. The supporting induction
uses the actual native five-cell constructors. The main statement concerns
arbitrary quotient arrows and identifies zero-weight arrows with transport
of an identity along an equality of their objects. It does not identify
arbitrary arrows having equal weight or add any replacement relation. -/
namespace KUOS.Architecture.QiC60SharedEdgeV678
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

/-- Zero-weight native five-cells have equal raw endpoints, and their
projected arrows are the corresponding identity transports. Both facts
are established together, before passing to arbitrary quotient arrows. -/
theorem selectedV678ZeroWeightStep {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    selectedV676Weight w = 0 →
      ∃ h : alpha = beta,
        step w = eqToHom
          (congrArg (fun gamma : Four f g => (selectedV675Project f g).obj ⟨gamma⟩) h) := by
  induction w <;> intro hz
  case refl alpha =>
    exact ⟨rfl, selectedV675Refl alpha⟩
  case trans u v ihu ihv =>
    have hz' : selectedV676Weight u + selectedV676Weight v = 0 := hz
    rcases Nat.eq_zero_of_add_eq_zero hz' with ⟨hu0, hv0⟩
    rcases ihu hu0 with ⟨hu, hu'⟩
    rcases ihv hv0 with ⟨hv, hv'⟩
    cases hu
    cases hv
    refine ⟨rfl, ?_⟩
    change step u = 𝟙 _ at hu'
    change step v = 𝟙 _ at hv'
    change step (.trans u v) = 𝟙 _
    exact (selectedV675Comp u v).trans
      ((congrArg₂ (fun k l => k ≫ l) hu' hv').trans (Category.id_comp _))
  case vcomp u v ihu ihv =>
    have hz' : selectedV676Weight u + selectedV676Weight v = 0 := hz
    rcases Nat.eq_zero_of_add_eq_zero hz' with ⟨hu0, hv0⟩
    rcases ihu hu0 with ⟨hu, hu'⟩
    rcases ihv hv0 with ⟨hv, hv'⟩
    cases hu
    cases hv
    refine ⟨rfl, ?_⟩
    change step u = 𝟙 _ at hu'
    change step v = 𝟙 _ at hv'
    change step (.vcomp u v) = 𝟙 _
    have hstep := (selectedV676BifunctorStep _ _ _ u v).symm
    rw [hu', hv'] at hstep
    exact hstep.trans ((selectedV676Bifunctor _ _ _).map_id _)
  case pre pre_r pre_s pre_t k pre_f pre_g alpha beta u ihu =>
    have hu0 : selectedV676Weight u = 0 := hz
    rcases ihu hu0 with ⟨hu, hu'⟩
    cases hu
    refine ⟨rfl, ?_⟩
    change step u = 𝟙 _ at hu'
    change step (.pre k u) = 𝟙 _
    have hstep := (selectedV675PreStep k _ _ u).symm
    rw [hu'] at hstep
    exact hstep.trans ((selectedV675Pre k _ _).map_id _)
  case post u k ihu =>
    have hu0 : selectedV676Weight u = 0 := hz
    rcases ihu hu0 with ⟨hu, hu'⟩
    cases hu
    refine ⟨rfl, ?_⟩
    change step u = 𝟙 _ at hu'
    change step (.post u k) = 𝟙 _
    have hstep := (selectedV675PostStep _ _ k u).symm
    rw [hu'] at hstep
    exact hstep.trans ((selectedV675Post _ _ k).map_id _)
  all_goals exact False.elim (Nat.one_ne_zero hz)

/-- Every zero-weight arrow in the existing contextual quotient is an
identity transported along an equality of its source and target. -/
theorem selectedV678ZeroWeightEqToHom {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (u : X ⟶ Y) :
    selectedV677Weight f g u = 0 → ∃ h : X = Y, u = eqToHom h := by
  refine selectedV676Induction f g
    (fun {A B} w => selectedV677Weight f g w = 0 →
      ∃ h : A = B, w = eqToHom h) ?_ ?_ ?_ u
  · intro A _
    exact ⟨rfl, rfl⟩
  · intro A B C v w ihv ihw hz
    have hz' : selectedV677Weight f g v + selectedV677Weight f g w = 0 :=
      (selectedV677WeightComp f g v w).symm.trans hz
    rcases Nat.eq_zero_of_add_eq_zero hz' with ⟨hv0, hw0⟩
    rcases ihv hv0 with ⟨hv, hv'⟩
    rcases ihw hw0 with ⟨hw, hw'⟩
    refine ⟨hv.trans hw, ?_⟩
    exact (congrArg₂ (fun k l => k ≫ l) hv' hw').trans (eqToHom_trans hv hw)
  · intro alpha beta w hz
    have hz' : selectedV676Weight w = 0 :=
      (selectedV677WeightStep w).symm.trans hz
    rcases selectedV678ZeroWeightStep w hz' with ⟨h, hs⟩
    exact ⟨congrArg (fun gamma : Four f g => (selectedV675Project f g).obj ⟨gamma⟩) h, hs⟩

#print axioms selectedV678ZeroWeightStep
#print axioms selectedV678ZeroWeightEqToHom
end
end KUOS.Architecture.QiC60SharedEdgeV678
