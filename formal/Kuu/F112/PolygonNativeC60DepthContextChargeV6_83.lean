import Kuu.F112.PolygonNativeC60RootLocalContextChargeV6_82
import Kuu.F112.PolygonNativeC60AQFullPentagonPhysicalNativeGK4WCastChargeInvariant
import Mathlib.Tactic

/-! Qi v6.83 R1: assistant-authored material for gated CodeAI and Lean evaluation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace Kuu.F112.Physical
open CategoryTheory
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section
universe uD vD uE vE

theorem nativeV683_tail (weight : Nat → Int)
    (h : ∀ d : Nat, weight (d+1) = weight (d+2)) (d : Nat) :
    weight (d+1) = weight 1 := by
  induction d with
  | zero => rfl
  | succ d ih => exact (h d).symm.trans ih

section Generic
variable {p : Polygon}
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E}
variable {ma mb : KuuNativeBlocks a b}
variable {pa pb : KuuNativeBlocks x y}
variable {n n' m m' : Nat}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}

def nativeV683DepthCharge (weight : Nat → Int)
    (route : KuuNativeF45Tree.DepthRotationRoute p first last) : Nat → Int := by
  induction route with
  | chain path => exact fun d => -(weight d) * (Int.ofNat path.length)
  | castDepths _ _ _ => exact weight
  | trans _ _ ihLeft ihRight => exact fun d => ihLeft d + ihRight d
  | leftContext _ _ ih => exact fun d => ih (d+1)
  | rightContext _ _ ih => exact fun d => ih (d+1)

theorem nativeV683_linear (weight : Nat → Int)
    (h : ∀ d : Nat, weight (d+1) = weight (d+2))
    (route : KuuNativeF45Tree.DepthRotationRoute p first last) :
    ∀ d : Nat, nativeV683DepthCharge weight route d =
      weight 1 * route.gk4wCastCharge +
        (weight d - weight 1) * nativeV682RootCharge route := by
  induction route with
  | chain path =>
      intro d
      change -(weight d) * (path.length : Int) =
        weight 1 * (0 - (path.length : Int)) +
          (weight d - weight 1) * -(path.length : Int)
      ring
  | castDepths _ _ _ =>
      intro d
      change weight d = weight 1 * (1 - 0) + (weight d - weight 1) * 1
      ring
  | trans left right ihLeft ihRight =>
      intro d
      change nativeV683DepthCharge weight left d +
          nativeV683DepthCharge weight right d =
        weight 1 * (KuuNativeF45Tree.DepthRotationRoute.trans left right).gk4wCastCharge +
          (weight d - weight 1) *
            nativeV682RootCharge (.trans left right)
      rw [nativeGK4W_charge_trans, nativeV682RootCharge_trans, ihLeft d, ihRight d]
      ring
  | leftContext path _ ih =>
      intro d
      change nativeV683DepthCharge weight path (d+1) =
        weight 1 * path.gk4wCastCharge + (weight d - weight 1) * 0
      rw [ih (d+1), nativeV683_tail weight h d]
      ring
  | rightContext _ path ih =>
      intro d
      change nativeV683DepthCharge weight path (d+1) =
        weight 1 * path.gk4wCastCharge + (weight d - weight 1) * 0
      rw [ih (d+1), nativeV683_tail weight h d]
      ring

theorem nativeV683_structural_sound (weight : Nat → Int)
    (h : ∀ d : Nat, weight (d+1) = weight (d+2))
    {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
    (cell : NativeF55StructuralComparison p r s) (d : Nat) :
    nativeV683DepthCharge weight r d =
      nativeV683DepthCharge weight s d := by
  rw [nativeV683_linear weight h r d, nativeV683_linear weight h s d,
    nativeGK4W_structural_charge_sound cell, nativeV682RootCharge_structural_sound cell]

theorem nativeV683_factor (weight : Nat → Int)
    (h : ∀ d : Nat, weight (d+1) = weight (d+2)) (d : Nat) :
    ∃ lift : NativeGK4EStructuralRouteClasses first last → Int,
      ∀ route : KuuNativeF45Tree.DepthRotationRoute p first last,
        lift (nativeGK4EStructuralRouteClass first last route) =
          nativeV683DepthCharge weight route d :=
  (nativeGK4N_raw_factor_iff_two_generators first last
    (fun route => nativeV683DepthCharge weight route d)).mpr
    ⟨fun _ _ w => nativeV683_structural_sound weight h (.original w) d,
     fun _ _ w => nativeV683_structural_sound weight h (.structural w) d⟩
end Generic

abbrev NativeV683NorthTree :=
  KuuNativeF45Tree (.hexagon (.top 0)) 0 0
    northHexagonNativeFrame.firstAxis northHexagonNativeFrame.secondAxis
    northHexagonNativeFrame.firstAxis northHexagonNativeFrame.secondAxis

def nativeV683NorthP92Sound (weight : Nat → Int) (d : Nat) : Prop :=
  ∀ (first last : NativeV683NorthTree)
    (r s : KuuNativeF45Tree.DepthRotationRoute (.hexagon (.top 0)) first last),
    NativeF55P92AssocComparison (.hexagon (.top 0)) r s →
      nativeV683DepthCharge weight r d = nativeV683DepthCharge weight s d

def nativeV683NorthStructuralSound (weight : Nat → Int) : Prop :=
  ∀ (first last : NativeV683NorthTree)
    (r s : KuuNativeF45Tree.DepthRotationRoute (.hexagon (.top 0)) first last),
    NativeF55StructuralComparison (.hexagon (.top 0)) r s →
      nativeV683DepthCharge weight r 0 = nativeV683DepthCharge weight s 0

theorem nativeV683_north_depthStep (weight : Nat → Int) (d : Nat)
    (h : nativeV683NorthP92Sound weight d) :
    nativeV683NorthP92Sound weight (d+1) := by
  intro first last r s cell
  exact h
    (KuuNativeF45Tree.node first (northHexagonNativeUnit 0))
    (KuuNativeF45Tree.node last (northHexagonNativeUnit 0))
    (.leftContext r (northHexagonNativeUnit 0))
    (.leftContext s (northHexagonNativeUnit 0))
    (.leftContext cell (northHexagonNativeUnit 0))

theorem nativeV683_north_necessary (weight : Nat → Int)
    (h : nativeV683NorthStructuralSound weight) :
    ∀ d : Nat, weight (d+1) = weight (d+2) := by
  have hbase : nativeV683NorthP92Sound weight 0 :=
    fun first last r s cell => h first last r s (.original cell)
  have hall : ∀ d : Nat, nativeV683NorthP92Sound weight d := by
    intro d
    induction d with
    | zero => exact hbase
    | succ d ih => exact nativeV683_north_depthStep weight d ih
  intro d
  let t := northHexagonNativeUnit 0
  let c : KuuNativeF45Tree.DepthRotationRoute (.hexagon (.top 0)) t t :=
    .castDepths rfl rfl t
  let i : KuuNativeF45Tree.DepthRotationRoute (.hexagon (.top 0)) t t :=
    .chain (.refl t)
  have hw := hall d _ _ _ _ (.assocNaturality c i i)
  change (weight (d+1+1) + -(weight (d+1+1)) * 0 +
      -(weight (d+1)) * 0) + (weight d + -(weight d) * 1) =
    (weight d + -(weight d) * 1) +
      (weight (d+1) + (-(weight (d+1+1)) * 0 +
        -(weight (d+1+1)) * 0)) at hw
  have hd : d+1+1 = d+2 := by omega
  rw [hd] at hw
  simpa only [mul_zero, mul_one, add_zero, zero_add, add_neg_cancel] using hw.symm

theorem nativeV683_north_classification (weight : Nat → Int) :
    nativeV683NorthStructuralSound weight ↔
      ∀ d : Nat, weight (d+1) = weight (d+2) := by
  constructor
  · exact nativeV683_north_necessary weight
  · intro h first last r s cell
    exact nativeV683_structural_sound weight h cell 0

theorem nativeV683_coefficients_unique (c e c' e' : Int)
    (h : ∀ route : KuuNativeF45Tree.DepthRotationRoute (.hexagon (.top 0))
        (KuuNativeF45Tree.node (northHexagonNativeUnit 0) (northHexagonNativeUnit 0))
        (KuuNativeF45Tree.node (northHexagonNativeUnit 0) (northHexagonNativeUnit 0)),
      c * route.gk4wCastCharge + e * nativeV682RootCharge route =
        c' * route.gk4wCastCharge + e' * nativeV682RootCharge route) :
    c = c' ∧ e = e' := by
  let t := northHexagonNativeUnit 0
  let u : KuuNativeF45Tree.DepthRotationRoute (.hexagon (.top 0)) t t :=
    .castDepths rfl rfl t
  have h₁ := h (.castDepths rfl rfl (KuuNativeF45Tree.node t t))
  have h₂ := h (.leftContext u t)
  change c * 1 + e * 1 = c' * 1 + e' * 1 at h₁
  change c * 1 + e * 0 = c' * 1 + e' * 0 at h₂
  constructor <;> omega

#print axioms nativeV683_tail
#print axioms nativeV683DepthCharge
#print axioms nativeV683_linear
#print axioms nativeV683_structural_sound
#print axioms nativeV683_factor
#print axioms NativeV683NorthTree
#print axioms nativeV683NorthP92Sound
#print axioms nativeV683NorthStructuralSound
#print axioms nativeV683_north_depthStep
#print axioms nativeV683_north_necessary
#print axioms nativeV683_north_classification
#print axioms nativeV683_coefficients_unique
end
end Kuu.F112.Physical
