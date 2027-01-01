import KUOS.Architecture.QiC60KanV7_242

/-! Deck action and integral descent. The chain staircase over the primitive
four-cycle detects the parity that the norm alone cannot detect.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7243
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
local notation "T₂" => (extend231 (X := U) tag238)
local notation "L₁" => (extend231 (X := U) edge240)

theorem selectedV7243Swap (c : C233 (n+1)) :
    d n (τ (n+1) c) = τ n (d n c) :=
  selectedV7240Push (X := U) (Y := U) deck233.hom n c

theorem selectedV7243Down (c : C233 n) : dn n (τ n c) = dn n c := by
  have e : (dn n).comp (τ n) = dn n := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,swap233,push236,selectedV7231Basis]
    rfl
  exact DFunLike.congr_fun e c

def turn243 (F : Co242 n) := F.comp (τ n)
def deck243 (F : closed242 n) : closed242 n :=
  ⟨turn243 F.val,fun c => by
    rw [turn243,AddMonoidHom.comp_apply,← selectedV7243Swap]
    exact F.property _⟩

theorem selectedV7243Window (F : Co242 n) (s : Sim231 U p) (x : ℕ → Fin (p+1)) :
    win242 (turn243 F) s x = win242 F (deck233.hom.comp s) x := by
  simp only [win242,turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis]
  rfl

theorem selectedV7243AW (F : Co242 p) (H : Co242 q) :
    turn243 (aw242 F H) = aw242 (turn243 F) (turn243 H) := by
  apply selectedV7231Ext; intro s
  rw [← selectedV7242Id,selectedV7243Window,selectedV7242AW,
    ← selectedV7242Id (aw242 (turn243 F) _),selectedV7242AW,
    selectedV7243Window,selectedV7243Window]

theorem selectedV7243Tag :
    class242 2 (deck243 (unit242 2 1)) = cyclic242 1 (-1) := by
  rw [selectedV7242Cycle,← sub_eq_zero,← map_sub]
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨L₁,?_⟩
  change del242 L₁ = turn243 (unit242 2 1).val - (unit242 2 (-1)).val
  rw [selectedV7242TagForm,selectedV7242TagForm,one_smul,neg_one_smul,sub_neg_eq_add]
  apply AddMonoidHom.ext; intro c
  rw [del242,AddMonoidHom.comp_apply,selectedV7242D2,selectedV7242Zig,add_comm]
  rfl

theorem selectedV7243Powers (k : ℕ) :
    class242 _ (deck243 (unit242 (2*k) 1)) = cyclic242 k ((-1)^k) := by
  induction k with
  | zero =>
    rw [pow_zero,selectedV7242Cycle]
    apply congrArg (class242 _); apply Subtype.ext
    apply selectedV7231Ext; intro s
    change form242 0 (1:ℤ) (τ 0 (B s)) = form242 0 (1:ℤ) (B s)
    simp only [swap233,selectedV7231Basis,form242,read242,rep242]
  | succ k ih =>
    have a := selectedV7242Product k 1 _ _ _ _ ih selectedV7243Tag
    rw [Nat.mul_succ,pow_succ,selectedV7242Cycle]
    refine Eq.trans ?_ a
    apply congrArg (class242 _); apply Subtype.ext
    change turn243 (form242 (2*k+2) (1:ℤ)) =
      aw242 (turn243 (form242 (2*k) (1:ℤ))) (turn243 (form242 2 (1:ℤ)))
    rw [← selectedV7243AW,selectedV7242Powers,mul_one]

theorem selectedV7243Sign (k : ℕ) (v : Cy236 U (2*k+1)) :
    power242 (2*k+2) (τ _ v.val) = (-1:ℤ)^(k+1) * power242 (2*k+2) v.val := by
  have h := selectedV7243Powers (k+1)
  rw [selectedV7242Cycle,Nat.mul_succ,← sub_eq_zero,← map_sub] at h
  obtain ⟨P,e⟩ := (QuotientAddGroup.eq_zero_iff _).mp h
  change del242 (n := 2*k+1) P = turn243 (unit242 (2*k+2) 1).val -
    (unit242 (2*k+2) ((-1)^(k+1))).val at e
  have a := DFunLike.congr_fun e v.val
  rw [del242,AddMonoidHom.comp_apply,show d _ v.val = 0 from v.property,map_zero,
    AddMonoidHom.sub_apply,selectedV7242Unit _ ((-1)^(k+1))] at a
  have b := sub_eq_zero.mp a.symm
  change power242 _ (τ _ v.val) = ((-1:ℤ)^(k+1)) • power242 _ v.val at b
  rwa [zsmul_eq_mul,Int.cast_id] at b

def P243 : closed242 4 := ⟨(pull241 (represent241 halfPeriod240)).val,
  (pull241 (represent241 halfPeriod240)).property⟩

theorem selectedV7243Period : P243.val generator240 = 1 := by
  change period241Z down240 (represent241 halfPeriod240) = 1
  rw [selectedV7241Represent]
  change testDown240 classDown240 / 2 = 1
  rw [selectedV7240Integral.2]; rfl

theorem selectedV7243Fixed : turn243 P243.val = P243.val := by
  apply AddMonoidHom.ext; intro c
  change (represent241 halfPeriod240).val (dn 4 (τ 4 c)) =
    (represent241 halfPeriod240).val (dn 4 c)
  rw [selectedV7243Down]

def mul243 (F : Co242 n) := aw242 F P243.val

theorem selectedV7243Del (F : Co242 n) (c : C233 (n+4+1)) :
    mul243 F (d _ c) = mul243 (del242 F) c := by
  have a : del242 (mul243 F) = mul243 (del242 F) := by
    apply selectedV7231Ext; intro s
    unfold mul243
    rw [← selectedV7242Id,selectedV7242Leibniz,selectedV7242AW F _,
      selectedV7242ClosedWin,mul_zero,mul_zero,add_zero,selectedV7242Id]
  exact DFunLike.congr_fun a c

theorem selectedV7243Linear (F G : Co242 n) :
    mul243 (F + G) = mul243 F + mul243 G := by
  apply selectedV7231Ext; intro s
  simp only [mul243,aw242,selectedV7231Basis,win242,AddMonoidHom.add_apply,add_mul]

theorem selectedV7243Turn (F : Co242 n) :
    mul243 (turn243 F) = turn243 (mul243 F) := by
  rw [mul243,mul243,selectedV7243AW,selectedV7243Fixed]

theorem selectedV7243Parity (y : C233 5) (z : C233 6)
    (a : d 4 y = generator240 - τ 4 generator240) (b : d 5 z = y + τ 5 y) :
    ¬ ∃ j : ℤ, mul243 T₂ (z - τ 6 z) = 2*j := by
  obtain ⟨A,h⟩ := selectedV7242Zag
  have e : del242 L₁ = T₂ + turn243 T₂ := by
    apply AddMonoidHom.ext; intro c
    rw [del242,AddMonoidHom.comp_apply,selectedV7242D2,selectedV7242Zig]; rfl
  have f : del242 A + turn243 L₁ = L₁ := by
    apply AddMonoidHom.ext; intro c
    rw [AddMonoidHom.add_apply,del242,AddMonoidHom.comp_apply,selectedV7242D1,h]
    exact sub_add_cancel _ _
  have g : mul243 A + turn243 (mul243 A) = obstruction242 A • P243.val := by
    rw [← selectedV7243Turn,← selectedV7243Linear]
    apply selectedV7231Ext; intro s
    simp only [mul243,aw242,selectedV7231Basis,win242,AddMonoidHom.add_apply,
      turn243,AddMonoidHom.comp_apply,selectedV7242Final A h,aug235,one_mul,
      AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
    change obstruction242 A * win242 P243.val s (ix242 4) = _
    rw [selectedV7242Id]
  have u := selectedV7243Del L₁ z
  rw [e,selectedV7243Linear,selectedV7243Turn,b,map_add,AddMonoidHom.add_apply,
    turn243,AddMonoidHom.comp_apply] at u
  have v := DFunLike.congr_fun (congrArg (mul243 (n := 1)) f) y
  rw [selectedV7243Linear,selectedV7243Turn,AddMonoidHom.add_apply,← selectedV7243Del,
    a,map_sub,turn243,AddMonoidHom.comp_apply] at v
  have w := DFunLike.congr_fun g generator240
  rw [AddMonoidHom.add_apply,turn243,AddMonoidHom.comp_apply,AddMonoidHom.smul_apply,
    selectedV7243Period,zsmul_eq_mul,Int.cast_id,mul_one] at w
  rintro ⟨j,r⟩
  rw [map_sub] at r
  apply selectedV7242OddTrans A h
  exact ⟨mul243 T₂ z - j - mul243 L₁ y + mul243 A generator240,by linarith⟩
#print axioms selectedV7243Swap
#print axioms selectedV7243Down
#print axioms selectedV7243Window
#print axioms selectedV7243AW
#print axioms selectedV7243Tag
#print axioms selectedV7243Powers
#print axioms selectedV7243Sign
#print axioms selectedV7243Period
#print axioms selectedV7243Fixed
#print axioms selectedV7243Del
#print axioms selectedV7243Linear
#print axioms selectedV7243Turn
#print axioms selectedV7243Parity
end
end KUOS.Architecture.QiC60KanV7243
