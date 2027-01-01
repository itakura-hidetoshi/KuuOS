import KUOS.Architecture.QiC60KanV7_246

/-! Normalized bar differential and shuffles.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d" => boundary236 U
local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ



abbrev Labels247 := ℕ → Bool
def bit247 (a b : Bool) : ℤ := if a = b then 0 else 1
def weight247 (t : Labels247) : ℕ → ℤ
  | 0 => 1
  | k+1 => weight247 t k * bit247 (t k) (t (k+1))

theorem selectedV7247Prefix (p : ℕ) (t : Labels247) (i : ℕ) (h : p < i) :
    weight247 (t ∘ skip242 i) p = weight247 t p := by
  induction p with
  | zero => rfl
  | succ p ih =>
    rw [weight247,weight247,ih (by omega),Function.comp_apply,Function.comp_apply,
      skip242,if_pos (by omega),skip242,if_pos (by omega)]

theorem selectedV7247Bit (a b c : Bool) :
    bit247 a c = bit247 a b + bit247 b c - 2 * bit247 a b * bit247 b c := by
  cases a <;> cases b <;> cases c <;> decide

def base247 (t : Labels247) (p : ℕ) (f : Bool → ℤ) :=
  alt242 (p+1) fun i => weight247 (t ∘ skip242 i) p * f (t (skip242 i 0))

theorem selectedV7247Rec (t : Labels247) (p : ℕ) (f : Bool → ℤ) :
    base247 t (p+1) f = base247 t p f * bit247 (t (p+1)) (t (p+2)) +
      (-1:ℤ)^(p+1) * (weight247 t p * bit247 (t p) (t (p+2)) * f (t 0)) := by
  unfold base247
  rw [selectedV7242Split (p+1) 1,show ∀ g : ℕ → ℤ, alt242 1 g = g 0 by simp [alt242],
    Nat.add_zero,zsmul_eq_mul,Int.cast_id]
  congr 1
  · rw [alt242,alt242,Finset.sum_mul]
    apply Finset.sum_congr rfl; intro i _
    rw [weight247,Function.comp_apply,Function.comp_apply,
      show skip242 i.val p = p+1 by unfold skip242; split <;> omega,
      show skip242 i.val (p+1) = p+2 by unfold skip242; split <;> omega,
      zsmul_eq_mul,zsmul_eq_mul]
    ring
  rw [weight247,selectedV7247Prefix _ _ _ (by omega),Function.comp_apply,Function.comp_apply,
    show skip242 (p+1) p = p by simp [skip242],
    show skip242 (p+1) (p+1) = p+2 by simp [skip242],
    show skip242 (p+1) 0 = 0 by simp [skip242]]

theorem selectedV7247Horizontal (t : Labels247) (p : ℕ) (f : Bool → ℤ) :
    base247 t p f = weight247 t (p+1) * (f (!t 0) - (-1:ℤ)^p * f (t 0)) +
      (-1:ℤ)^p * (weight247 t p * f (t 0)) := by
  induction p with
  | zero =>
    simp [base247,alt242,weight247,skip242,bit247]
    cases h : t 0 <;> cases k : t 1 <;> simp [h,k]
  | succ p ih =>
    rw [selectedV7247Rec,ih,selectedV7247Bit (t p) (t (p+1)) (t (p+2)),weight247 t (p+2),
      weight247 t (p+1),pow_succ]
    ring

def col247 (p : ℕ) (W : Co242 q) (s : Sim231 U n) (t : Labels247) (x : ℕ → Fin (n+1)) :=
  weight247 t p * win242 (act243 (t 0) W) s (adv242 p x)

theorem selectedV7247Act (W : Co242 q) (a : Bool) :
    del242 (act243 a W) = act243 a (del242 W) := by
  cases a
  · rfl
  apply AddMonoidHom.ext; intro c
  change -W (τ q (d q c)) = -W (d q (τ _ c))
  rw [selectedV7243Swap]

theorem selectedV7247Column (p : ℕ) (W : Co242 q) (s : Sim231 U n)
    (t : Labels247) (x : ℕ → Fin (n+1)) :
    (alt242 (p+q+2) fun i => col247 p W s (t ∘ skip242 i) (x ∘ skip242 i)) =
      (col247 (p+1) W s (fun i => !t i) x -
        (-1:ℤ)^p * col247 (p+1) W s t x) +
      (-1:ℤ)^p * col247 p (del242 W) s t x := by
  let f (a : Bool) := win242 (act243 a W) s (adv242 (p+1) x)
  let g (i : ℕ) := win242 (act243 (t 0) W) s (adv242 p x ∘ skip242 i)
  let u (i : ℕ) := col247 p W s (t ∘ skip242 i) (x ∘ skip242 i)
  have a : alt242 (p+1) u = base247 t p f := by
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 i.val) = adv242 (p+1) x := by
      funext j; apply congrArg x; unfold skip242; split <;> omega
    unfold u col247; rw [e]; rfl
  have b : alt242 (q+1) (fun i => u (p+1+i)) =
      weight247 t p * alt242 (q+1) (fun i => g (i+1)) := by
    rw [alt242,alt242,Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 (p+1+i.val)) = adv242 p x ∘ skip242 (i.val+1) := by
      funext j
      change x (skip242 _ _) = x (p+skip242 _ _)
      apply congrArg x; unfold skip242; split_ifs <;> omega
    unfold u col247 g
    rw [e,selectedV7247Prefix _ _ _ (by omega),Function.comp_apply,
      show skip242 (p+1+i.val) 0 = 0 by simp [skip242],zsmul_eq_mul,zsmul_eq_mul]
    ring
  have m : g 0 = f (t 0) := by
    have e : adv242 p x ∘ skip242 0 = adv242 (p+1) x := by
      funext i; change x (p+skip242 _ _) = x _
      apply congrArg x; unfold skip242; split <;> omega
    unfold g f; rw [e]
  have z (k : ℕ) : weight247 (fun i => !t i) k = weight247 t k := by
    induction k with
    | zero => rfl
    | succ k ih => rw [weight247,weight247,ih]; simp [bit247]
  have l : col247 p (del242 W) s t x = weight247 t p * alt242 (q+2) g := by
    rw [col247,← selectedV7247Act,selectedV7242Del]; rfl
  change alt242 (p+q+2) u = _
  rw [show p+q+2=p+1+(q+1) by omega,selectedV7242Split,a,b,selectedV7247Horizontal,l,
    selectedV7242Next (q+1),m,zsmul_eq_mul,Int.cast_id,pow_succ,col247,col247,z]
  unfold f
  ring

#print axioms selectedV7247Prefix
#print axioms selectedV7247Bit
#print axioms selectedV7247Rec
#print axioms selectedV7247Horizontal
#print axioms selectedV7247Act
#print axioms selectedV7247Column
end
end KUOS.Architecture.QiC60KanV7247
