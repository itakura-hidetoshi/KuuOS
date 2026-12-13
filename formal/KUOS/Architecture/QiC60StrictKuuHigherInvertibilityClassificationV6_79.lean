import KUOS.Architecture.QiC60StrictKuuHigherInvertibilityObstructionV6_78

/-! Derived classification in the unchanged strict Kuu contextual quotient.
The additive observer gives the forward implication; the certified zero-weight
identity-transport theorem gives the converse. No new replacement relation. -/
namespace KUOS.Architecture.QiC60SharedEdgeV679
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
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
local notation "S" => SelectedV675Space

/-- Exact invertibility criterion for arbitrary arrows of the retained
contextual quotient. The zero fibre, not the whole observer kernel,
consists of identity transports. -/
theorem selectedV679IsIso_iff_weight_zero {r s : Rte} (f g : Tri r s)
    {X Y : S f g} (u : X ⟶ Y) :
    IsIso u ↔ selectedV677Weight f g u = 0 := by
  constructor
  · intro hi
    letI : IsIso u := hi
    have hw : selectedV677Weight f g u + selectedV677Weight f g (inv u) = 0 :=
      (selectedV677WeightComp f g u (inv u)).symm.trans
        ((congrArg (fun w : X ⟶ X => selectedV677Weight f g w)
          (IsIso.hom_inv_id u)).trans (selectedV677WeightId f g X))
    exact (Nat.eq_zero_of_add_eq_zero hw).1
  · intro hz
    rcases selectedV678ZeroWeightEqToHom f g u hz with ⟨h, hu⟩
    subst u
    cases h
    change IsIso (𝟙 X)
    infer_instance

#print axioms selectedV679IsIso_iff_weight_zero
end
end KUOS.Architecture.QiC60SharedEdgeV679
