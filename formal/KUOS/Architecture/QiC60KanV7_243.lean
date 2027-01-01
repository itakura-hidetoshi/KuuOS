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
    rw [selectedV7242Cycle,Nat.mul_succ,pow_succ]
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
    rw [show adv242 0 (ix242 4) = ix242 4 by funext i; simp [adv242]]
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

def val243 (X : TopCat.{0}) (n : ℕ) :=
  (comparison236 n X).toAddMonoidHom.comp (QuotientAddGroup.mk' (Bd236 X n))

theorem selectedV7243Zero (z : Cy236 X n) :
    val243 X n z = 0 ↔ ∃ b, boundary236 X (n+1) b = z.val := by
  change comparison236 _ _ (QuotientAddGroup.mk z) = 0 ↔ _
  rw [map_eq_zero_iff _ (comparison236 n X).injective,QuotientAddGroup.eq_zero_iff]
  rfl

theorem selectedV7243Fill (v : C233 5) (h : d 4 v = 0) : ∃ b, d 5 b = v := by
  letI : Subsingleton ((functor236 4).obj U) := selectedV7242Odd 1
  exact (selectedV7243Zero (X := U) (n := 4) ⟨v,h⟩).mp (Subsingleton.elim _ _)

theorem selectedV7243Fourth (v : C233 4) (h : d 3 v = 0) :
    ∃ (m : ℤ) (b : C233 5), d 4 b = v - m • generator240 := by
  let z : Cy236 U 3 := ⟨v,h⟩
  obtain ⟨m,e⟩ := selectedV7241Cyclic (val243 U 3 z)
  refine ⟨m,(selectedV7243Zero (z - m • up240)).mp ?_⟩
  rw [map_sub,map_zsmul,sub_eq_zero]
  exact e.symm

theorem selectedV7243Stair :
    ∃ (y : C233 5) (z : C233 6), d 4 y = generator240 - τ 4 generator240 ∧
      d 5 z = y + τ 5 y := by
  have h : d 3 (generator240 - τ 4 generator240) = 0 := by
    rw [map_sub,selectedV7243Swap,selectedV7240Cycle,map_zero,sub_self]
  obtain ⟨m,b,e⟩ := selectedV7243Fourth _ h
  have a := P243.property b
  rw [e,map_sub,map_sub,map_zsmul,selectedV7243Period,
    show P243.val (τ 4 generator240) = 1 from
      (DFunLike.congr_fun selectedV7243Fixed _).trans selectedV7243Period,
    zsmul_eq_mul,Int.cast_id,mul_one] at a
  rw [show m = 0 by omega,zero_smul,sub_zero] at e
  obtain ⟨z,r⟩ := selectedV7243Fill (b + τ 5 b) (by
    rw [map_add,selectedV7243Swap,e,map_sub,selectedV7235Swap]; abel)
  exact ⟨b,z,e,r⟩

theorem selectedV7243Norm (v w : C233 n) (e : dn n v = dn n w) :
    v + τ n v = w + τ n w := by
  have a := selectedV7238Norm (v-w) (by rw [map_sub,e,sub_self])
  rw [map_sub,sub_add_sub_comm] at a
  exact sub_eq_zero.mp a

theorem selectedV7243Correct (v : C233 (n+2)) (e : d _ v = τ _ (d _ v))
    (f : ∀ z : Cy236 X₀ n, val243 X₀ n z + val243 X₀ n z = 0 → val243 X₀ n z = 0) :
    ∃ w : C233 (n+2), d _ w = 0 ∧ w - τ _ w = v - τ _ v := by
  let t := half238 _ (d _ v)
  have a : t + τ _ t = d _ v := selectedV7240Fixed _ e.symm
  have b := congrArg (d n) a
  rw [map_add,selectedV7243Swap,selectedV7236Complex] at b
  have h : D₀ n (dn _ t) = 0 := by
    rw [selectedV7240Push]
    have r := selectedV7240NormZero (d n t) b
    exact (congrArg (dn n) r).trans (selectedV7238Vanish (proj233 n _))
  let z : Cy236 X₀ n := ⟨dn _ t,h⟩
  have m : val243 X₀ n z + val243 X₀ n z = 0 := by
    rw [← map_add,selectedV7243Zero]
    refine ⟨dn _ v,?_⟩
    rw [selectedV7240Push,← a,map_add,selectedV7243Down]; rfl
  obtain ⟨c,hc⟩ := (selectedV7243Zero z).mp (f z m)
  let l := lift238 _ c
  have k : dn _ (d _ l) = dn _ t := by
    rw [← selectedV7240Push,show dn _ l = c from selectedV7238Lift c]; exact hc
  refine ⟨v - (l + τ _ l),?_,?_⟩
  · rw [map_sub,map_add,selectedV7243Swap,selectedV7243Norm _ _ k,a,sub_self]
  · rw [map_sub,map_add,selectedV7235Swap]; abel

theorem selectedV7243Reduce (x : C233 (n+3)) (h : D₀ _ (dn _ x) = 0)
    (f : ∀ z : Cy236 X₀ n, val243 X₀ n z + val243 X₀ n z = 0 → val243 X₀ n z = 0) :
    ∃ w : C233 (n+2), d _ w = 0 ∧ d _ x = w - τ _ w := by
  rw [selectedV7240Push] at h
  let t := half238 _ (d _ x)
  have a : d _ x = t - τ _ t := selectedV7240NormZero _ (selectedV7238Norm _ h)
  have b := congrArg (d (n+1)) a
  rw [selectedV7236Complex,map_sub,selectedV7243Swap] at b
  obtain ⟨w,e,r⟩ := selectedV7243Correct t (sub_eq_zero.mp b.symm) f
  exact ⟨w,e,a.trans r.symm⟩

theorem selectedV7243ThreeFree (z : Cy236 X₀ 2)
    (_h : val243 X₀ 2 z + val243 X₀ 2 z = 0) : val243 X₀ 2 z = 0 := by
  apply (selectedV7243Zero z).mpr
  obtain ⟨b,e⟩ := selectedV7238Down z.val (by rw [← selectedV7236Three]; exact z.property)
  exact ⟨b,by rw [selectedV7236Four,e]⟩

theorem selectedV7243FourFree (z : Cy236 X₀ 3)
    (h : val243 X₀ 3 z + val243 X₀ 3 z = 0) : val243 X₀ 3 z = 0 := by
  have a := congrArg down241 h
  rw [map_add,map_zero] at a
  apply down241.injective; rw [map_zero]; omega

theorem selectedV7243LiftSix (v : Cy236 X₀ 5) :
    ∃ w : Cy236 U 5, dn 6 w.val = v.val := by
  let x := lift238 6 v.val
  have a : dn 6 x = v.val := selectedV7238Lift _
  obtain ⟨t,h,e⟩ := selectedV7243Reduce x (by rw [a]; exact v.property) selectedV7243FourFree
  obtain ⟨b,r⟩ := selectedV7243Fill t h
  refine ⟨⟨x - (b - τ _ b),?_⟩,?_⟩
  · change d 5 _ = 0
    rw [map_sub,map_sub,selectedV7243Swap,r,e,sub_self]
  · change dn 6 (x - (b - τ _ b)) = _
    rw [map_sub,map_sub,selectedV7243Down,sub_self,sub_zero,a]

def proj243 (n : ℕ) : Cy236 U n →+ Cy236 X₀ n where
  toFun v := ⟨dn _ v.val,by
    change D₀ n _ = 0
    rw [selectedV7240Push,show d _ v.val = 0 from v.property,map_zero]⟩
  map_zero' := Subtype.ext (map_zero _)
  map_add' _ _ := Subtype.ext (map_add _ _ _)

theorem selectedV7243Project (v w : Cy236 U n) (m : ℤ)
    (e : (QuotientAddGroup.mk v : H236 U n) = m • QuotientAddGroup.mk w) :
    val243 X₀ n (proj243 n v) = m • val243 X₀ n (proj243 n w) := by
  change (QuotientAddGroup.mk' (Bd236 U n)) v = m • (QuotientAddGroup.mk' (Bd236 U n)) w at e
  rw [← map_zsmul,← sub_eq_zero,← map_sub] at e
  obtain ⟨b,h⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
  change d _ b = (v - m • w).val at h
  rw [← map_zsmul,← sub_eq_zero,← map_sub,← map_zsmul,← map_sub,selectedV7243Zero]
  exact ⟨dn _ b,by rw [selectedV7240Push,h]; rfl⟩

theorem selectedV7243Six : Subsingleton ((functor236 5).obj X₀) := by
  obtain ⟨u,hu,gen⟩ := selectedV7242Generator 1
  let g := val243 X₀ 5 (proj243 5 u)
  let t : Cy236 U 5 := ⟨τ 6 u.val,by
    change d 5 _ = 0
    rw [selectedV7243Swap,show d 5 u.val = 0 from u.property,map_zero]⟩
  have a : power242 6 t.val = -1 := by
    change power242 6 (τ 6 u.val) = _
    rw [selectedV7243Sign 2 u,hu]; rfl
  have b : proj243 5 t = proj243 5 u := Subtype.ext (selectedV7243Down u.val)
  have c := selectedV7243Project t u _ (gen t)
  rw [a,b] at c
  change g = (-1:ℤ) • g at c
  have two : (2:ℤ) • g = 0 := by
    calc
      _ = g + g := by rw [show (2:ℤ) = 1+1 by decide,add_zsmul,one_zsmul]
      _ = (-1:ℤ) • g + (1:ℤ) • g := congrArg₂ (· + ·) c (one_zsmul g).symm
      _ = 0 := by rw [← add_zsmul,neg_add_cancel,zero_smul]
  obtain ⟨y,z,h,e⟩ := selectedV7243Stair
  let v : Cy236 U 5 := ⟨z - τ 6 z,by
    change d 5 _ = 0
    rw [map_sub,selectedV7243Swap,e,map_add,selectedV7235Swap]; abel⟩
  have odd : ¬ ∃ j : ℤ, power242 6 v.val = 2*j := by
    rintro ⟨j,hj⟩
    obtain ⟨l,P,k⟩ := selectedV7242Universal 4 (mul243 T₂) (by
      intro r
      have r' := (prod242 (unit242 2 1) P243).property r
      change aw242 (unit242 2 1).val P243.val (d 6 r) = 0 at r'
      rw [selectedV7242TagForm,one_smul] at r'
      exact r')
    have m := k v.val
    rw [show d 5 v.val = 0 from v.property,map_zero,add_zero,hj,zsmul_eq_mul,Int.cast_id] at m
    exact selectedV7243Parity y z h e ⟨j*l,m.trans (mul_assoc _ _ _)⟩
  have r := selectedV7243Project v u _ (gen v)
  have s : proj243 5 v = 0 := by
    apply Subtype.ext
    change dn 6 (z - τ 6 z) = 0
    rw [map_sub,selectedV7243Down,sub_self]
  rw [s,map_zero] at r
  have q : power242 6 v.val = 2*(power242 6 v.val / 2) + 1 := by
    have l : power242 6 v.val ≠ 2*(power242 6 v.val / 2) := fun h => odd ⟨_,h⟩
    omega
  change (0 : (functor236 5).obj X₀) = power242 6 v.val • g at r
  have zero (m : ℤ) : m • (0 : (functor236 5).obj X₀) = 0 := by
    have t := map_zsmul (0 : ℤ →+ (functor236 5).obj X₀) m (1:ℤ)
    exact t.symm
  rw [q,add_zsmul,mul_comm (2:ℤ),mul_smul,two,zero,zero_add,one_zsmul] at r
  have kill (x : (functor236 5).obj X₀) : x = 0 := by
    obtain ⟨l,rfl⟩ := (comparison236 5 X₀).surjective x
    obtain ⟨w,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 X₀ 5) l
    obtain ⟨f,j⟩ := selectedV7243LiftSix w
    have m := selectedV7243Project f u _ (gen f)
    rw [show proj243 5 f = w from Subtype.ext j] at m
    exact m.trans ((congrArg (power242 6 f.val • ·) r.symm).trans (zero _))
  exact ⟨fun x y => (kill x).trans (kill y).symm⟩

theorem selectedV7243Two {G : Type} [AddCommGroup G] (g : G) (h : g ≠ 0)
    (a : g + g = 0) (b : ∀ v, ∃ m : ℤ, v = m • g) : Nonempty (G ≃+ ZMod 2) := by
  have cases2 : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
  let f : ZMod 2 →+ G := {
    toFun := fun x => if x = 0 then 0 else g
    map_zero' := if_pos rfl
    map_add' := by
      intro x y
      rcases cases2 x with rfl|rfl <;> rcases cases2 y with rfl|rfl <;> simp [a,show (1:ZMod 2) + 1 = 0 by decide] }
  have i : Function.Injective f := by
    intro x y
    change (if x = 0 then (0:G) else g) = (if y = 0 then 0 else g) → _
    rcases cases2 x with rfl|rfl <;> rcases cases2 y with rfl|rfl <;> simp [h,Ne.symm h]
  have j : Function.Surjective f := by
    intro v
    obtain ⟨m,rfl⟩ := b v
    exact ⟨m • (1:ZMod 2),by rw [map_zsmul,show f 1 = g from rfl]⟩
  exact ⟨(AddEquiv.ofBijective f ⟨i,j⟩).symm⟩

theorem selectedV7243Five : Nonempty ((functor236 4).obj X₀ ≃+ ZMod 2) := by
  obtain ⟨y,z,a,b⟩ := selectedV7243Stair
  let u : Cy236 X₀ 4 := ⟨dn 5 y,by
    change D₀ 4 _ = 0
    rw [selectedV7240Push,a,map_sub,selectedV7243Down,sub_self]⟩
  apply selectedV7243Two (val243 X₀ 4 u)
  · intro h
    obtain ⟨w,e⟩ := (selectedV7243Zero u).mp h
    let l := lift238 6 w
    have k : dn 5 (y - d 5 l) = 0 := by
      rw [map_sub,← selectedV7240Push,show dn 6 l = w from selectedV7238Lift _,e]
      exact sub_self _
    let r := half238 5 (y - d 5 l)
    have t : y - d 5 l = r - τ 5 r := selectedV7240NormZero _ (selectedV7238Norm _ k)
    have m := congrArg (d 4) t
    rw [map_sub,a,selectedV7236Complex,sub_zero,map_sub,selectedV7243Swap] at m
    have q : τ 4 (generator240 - d 4 r) = generator240 - d 4 r := by
      rw [map_sub]
      calc
        _ = generator240 - d 4 r - ((generator240 - τ 4 generator240) - (d 4 r - τ 4 (d 4 r))) := by abel
        _ = _ := by rw [m,sub_self,sub_zero]
    have p := congrArg P243.val (selectedV7240Fixed _ q)
    rw [norm235,map_add,map_sub P243.val,selectedV7243Period,
      show P243.val (d 4 r) = 0 from P243.property _,
      show ∀ c, P243.val (τ 4 c) = P243.val c from DFunLike.congr_fun selectedV7243Fixed] at p
    omega
  · rw [← map_add,selectedV7243Zero]
    exact ⟨dn 6 z,by rw [selectedV7240Push,b,map_add,selectedV7243Down]; rfl⟩
  · intro v
    obtain ⟨c,rfl⟩ := (comparison236 4 X₀).surjective v
    obtain ⟨w,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 X₀ 4) c
    let x := lift238 5 w.val
    have k : dn 5 x = w.val := selectedV7238Lift _
    obtain ⟨l,h,e⟩ := selectedV7243Reduce x (by rw [k]; exact w.property) selectedV7243ThreeFree
    obtain ⟨m,r,t⟩ := selectedV7243Fourth l h
    obtain ⟨f,j⟩ := selectedV7243Fill (x - m • y - (r - τ 5 r)) (by
      rw [map_sub,map_sub,map_zsmul,map_sub,selectedV7243Swap,e,a,t,map_sub,map_zsmul,smul_sub]
      abel)
    refine ⟨m,?_⟩
    change val243 X₀ 4 w = m • val243 X₀ 4 u
    rw [← map_zsmul,← sub_eq_zero,← map_sub,selectedV7243Zero]
    exact ⟨dn 6 f,by
      rw [selectedV7240Push,j,map_sub,map_sub,map_sub,selectedV7243Down,sub_self,sub_zero,map_zsmul,k]
      rfl⟩

section AllLengths
local notation "Z" => (SSet.toTop.obj K208)
local notation "D₉" => deck233.hom

def word243 : ℕ → C(Z,Z)
  | 0 => flip238
  | n+1 => flip238.comp (word243 n)

def cube243 : (k : ℕ) → (Fin k → I) → Z → Cover230
  | 0, _, x => D₉ (inc209 x)
  | k+1, t, x => D₉ (bridge239 (t 0) (cube243 k (fun i => t i.succ) x))

theorem selectedV7243Continuous (k : ℕ) :
    Continuous (fun x : (Fin k → I) × Z => cube243 k x.1 x.2) := by
  induction k with
  | zero => exact (deck233.hom.comp inc209).continuous.comp continuous_snd
  | succ k ih =>
    have a : Continuous (fun x : (Fin (k+1) → I) × Z => (fun i : Fin k => x.1 i.succ, x.2)) :=
      (continuous_pi fun i => (continuous_apply i.succ).comp continuous_fst).prodMk continuous_snd
    have b : Continuous (fun x : (Fin (k+1) → I) × Z => (x.1 0,cube243 k (fun i => x.1 i.succ) x.2)) :=
      ((continuous_apply 0).comp continuous_fst).prodMk (ih.comp a)
    exact deck233.hom.continuous.comp (selectedV7239Bridge.comp b)

theorem selectedV7243Top (k : ℕ) (x : Z) :
    red209 (cube243 k (fun _ => 1) x) = word243 k x := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [cube243,Path.target,word243,ContinuousMap.comp_apply flip238,← ih]
    rfl

theorem selectedV7243Cancel (k : ℕ) (t : Fin (k+2) → I) (x : Z) (a : t 0 = 0) (b : t 1 = 0) :
    cube243 (k+2) t x = cube243 k (fun i => t i.succ.succ) x := by
  rw [cube243,cube243,a,show (0 : Fin (k+1)).succ = (1 : Fin (k+2)) by rfl,b,
    Path.source]
  exact selectedV7239Involution _

theorem selectedV7243Pairs (k : ℕ) (x : Z) :
    cube243 (2*k) (fun _ => 0) x = D₉ (inc209 x) ∧
    cube243 (2*k+1) (fun _ => 0) x = inc209 x := by
  induction k with
  | zero =>
    refine ⟨rfl,?_⟩
    rw [cube243,Path.source]
    exact selectedV7239Involution _
  | succ k ih =>
    rw [Nat.mul_succ,selectedV7243Cancel _ _ _ rfl rfl,
      selectedV7243Cancel (2*k+1) _ _ rfl rfl]
    exact ih

def motion243 (k : ℕ) : C((Fin k → I), C(Z,Z)) :=
  ⟨fun t => ⟨fun x => red209 (cube243 k t x),
    red209.continuous.comp ((selectedV7243Continuous k).comp
      (continuous_const.prodMk continuous_id))⟩,
    ContinuousMap.continuous_of_continuous_uncurry _
      (red209.continuous.comp (selectedV7243Continuous k))⟩

theorem selectedV7243FiveFold : motion243 4 = cube241 := by
  apply ContinuousMap.ext; intro t
  apply ContinuousMap.ext; intro x
  rfl
end AllLengths

section Filtered
/- The sign-twisted normalized bar columns for the free C₂ action.
Only the word consisting entirely of the nonidentity letter survives.
Signs use the coordinates (W,L,-A) and the negative of column three.
The page denominator in (3,0) is the image of D on F¹ in degree two
intersected with F³. No extension to higher pages is assumed. -/
abbrev Tot243 := Co242 2 × Co242 1 × Co242 0
abbrev Out243 := Co242 3 × Co242 2 × Co242 1 × Co242 0
def N243 (F : Co242 n) := F + turn243 F
def M243 (F : Co242 n) := F - turn243 F

theorem selectedV7243Mixed (F : Co242 n) :
    del242 (N243 F) = N243 (del242 F) ∧ del242 (M243 F) = M243 (del242 F) ∧
    N243 (M243 F) = 0 ∧ M243 (N243 F) = 0 := by
  refine ⟨?_,?_,?_,?_⟩ <;> apply AddMonoidHom.ext <;> intro c <;>
    simp only [N243,M243,del242,turn243,AddMonoidHom.comp_apply,AddMonoidHom.add_apply,
      AddMonoidHom.sub_apply,AddMonoidHom.zero_apply,selectedV7243Swap,selectedV7235Swap] <;> abel

def total243 (x : Tot243) : Out243 := (del242 x.1,N243 x.1 - del242 x.2.1,
  M243 x.2.1 - del242 x.2.2,N243 x.2.2)
def next243 (x : Out243) : Co242 4 × Co242 3 × Co242 2 × Co242 1 × Co242 0 :=
  (del242 x.1,N243 x.1 - del242 x.2.1,M243 x.2.1 + del242 x.2.2.1,
    N243 x.2.2.1 + del242 x.2.2.2,M243 x.2.2.2)
theorem selectedV7243Complex (x : Tot243) : next243 (total243 x) = 0 := by
  refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ ?_))) <;>
    apply AddMonoidHom.ext <;> intro c <;>
    simp only [next243,total243,N243,M243,del242,turn243,AddMonoidHom.comp_apply,
      AddMonoidHom.add_apply,AddMonoidHom.sub_apply,AddMonoidHom.zero_apply,
      Prod.fst_zero,Prod.snd_zero,selectedV7243Swap,selectedV7235Swap,selectedV7236Complex,map_zero] <;>
    abel

def last243 (m : ℤ) : Out243 := (0,0,0,m • aug235)

theorem selectedV7243Page (W : closed242 2) (L : Co242 1) (A : Co242 0) (m : ℤ) :
    total243 (W.val,L,A) = last243 m ↔ lifts242 W L A m := by
  have e : del242 W.val = 0 := AddMonoidHom.ext fun c => W.property c
  simp only [total243,last243,e,Prod.mk.injEq,true_and,sub_eq_zero]
  constructor
  · rintro ⟨a,b,h⟩
    refine ⟨fun c => ?_,fun c => ?_,fun c => ?_⟩
    · rw [← selectedV7242D2]; exact DFunLike.congr_fun a.symm c
    · rw [← selectedV7242D1]; exact DFunLike.congr_fun b.symm c
    · have j := DFunLike.congr_fun h c
      rw [AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,mul_comm] at j
      exact j
  · rintro ⟨a,b,h⟩
    refine ⟨AddMonoidHom.ext fun c => ?_,AddMonoidHom.ext fun c => ?_,AddMonoidHom.ext fun c => ?_⟩
    · rw [del242,AddMonoidHom.comp_apply,selectedV7242D2,a]; rfl
    · rw [del242,AddMonoidHom.comp_apply,selectedV7242D1,b]; rfl
    · rw [AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,mul_comm]; exact h c

theorem selectedV7243Bar (W : closed242 2) (m : ℤ) (e : class242 _ W = cyclic242 1 m)
    (r : ℤ) :
    (∃ L A, total243 (W.val,L,A) = last243 r) ↔ r • postnikov207 =
      obstruction240 (m • number234.toAddMonoidHom) := by
  constructor
  · rintro ⟨L,A,h⟩
    exact selectedV7242D3 W m e ((selectedV7243Page W L A r).mp h)
  intro hr
  obtain ⟨L,A,l,h,t⟩ := selectedV7242Lifts W m e
  have j : obstruction240 ((r-l) • number234.toAddMonoidHom) = 0 := by
    change (((r-l) • number234.toAddMonoidHom) (number234.symm 1)) • postnikov207 = 0
    rw [AddMonoidHom.smul_apply,AddEquiv.coe_toAddMonoidHom,AddEquiv.apply_symm_apply,
      zsmul_eq_mul,Int.cast_id,mul_one,sub_smul,hr,t,sub_self]
  obtain ⟨k,hk⟩ := (selectedV7240Parity _).mp j
  rw [AddMonoidHom.smul_apply,AddEquiv.coe_toAddMonoidHom,AddEquiv.apply_symm_apply,
    zsmul_eq_mul,Int.cast_id,mul_one] at hk
  refine ⟨L,A + k • aug235,(selectedV7243Page _ _ _ _).mpr ⟨h.1,fun c => ?_,fun c => ?_⟩⟩
  · have z : aug235.comp bd235 = 0 := by
      apply selectedV7231Ext; intro s
      simp only [AddMonoidHom.comp_apply,bd235,selectedV7231Basis,map_sub,aug235,
        sub_self,AddMonoidHom.zero_apply]
    rw [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
      show aug235 (bd235 c) = 0 from DFunLike.congr_fun z c,smul_zero,add_zero,h.2.1]
  · have z : aug235.comp (τ 0) = aug235 := by
      apply selectedV7231Ext; intro s
      simp only [AddMonoidHom.comp_apply,swap233,selectedV7231Basis,aug235]
    simp only [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,
      show aug235 (τ 0 c) = aug235 c from DFunLike.congr_fun z c]
    linear_combination h.2.2 c - aug235 c * hk

theorem selectedV7243Denominator (r : ℤ) :
    (∃ L A, total243 (0,L,A) = last243 r) ↔ ∃ k : ℤ, r = 2*k := by
  have h := selectedV7243Bar 0 0 (by rw [map_zero,map_zero]) r
  rw [zero_smul,map_zero] at h
  refine h.trans ?_
  have e := selectedV7240Parity (r • number234.toAddMonoidHom)
  change (((r:ℤ) • number234.toAddMonoidHom) (number234.symm 1)) • postnikov207 = 0 ↔ _ at e
  rw [AddMonoidHom.smul_apply,AddEquiv.coe_toAddMonoidHom,AddEquiv.apply_symm_apply,
    zsmul_eq_mul,Int.cast_id,mul_one] at e
  exact e
end Filtered

section Image
/-- Integral classes on X in the cochain model of invariant cochains.
Invariance here is strict at the cochain level. -/
def fromBase243 (n : ℕ) (v : Coh242 n) :=
  ∃ F : closed242 n, turn243 F.val = F.val ∧ class242 n F = v

theorem selectedV7243Descend (F : closed242 n) (h : turn243 F.val = F.val) :
    ∃ W : Ch231 X₀ n →+ ℤ, (∀ c, W (D₀ n c) = 0) ∧ W.comp (dn n) = F.val := by
  let W := F.val.comp (lift238 n)
  have a : W.comp (dn n) = F.val := by
    apply AddMonoidHom.ext; intro c
    have e := congrArg F.val (selectedV7243Norm (lift238 n (dn n c)) c (selectedV7238Lift _))
    have f (z : C233 n) : F.val (τ n z) = F.val z := DFunLike.congr_fun h z
    rw [map_add,map_add,f,f] at e
    change F.val (lift238 n (dn n c)) = F.val c
    omega
  refine ⟨W,fun c => ?_,a⟩
  have t : D₀ n c = dn n (d n (lift238 _ c)) := by
    rw [← selectedV7240Push,selectedV7238Lift]
  rw [t]
  exact (DFunLike.congr_fun a _).trans (F.property _)

theorem selectedV7243BaseUnit : fromBase243 4 (cyclic242 2 1) := by
  obtain ⟨m,e⟩ := (selectedV7242Free 2).2 (class242 4 P243)
  have a := e
  rw [selectedV7242Cycle,← sub_eq_zero,← map_sub] at a
  obtain ⟨Q,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp a
  change del242 (n := 3) Q = (unit242 4 m).val - P243.val at t
  have b := DFunLike.congr_fun t generator240
  rw [del242,AddMonoidHom.comp_apply,selectedV7240Cycle,map_zero,AddMonoidHom.sub_apply,
    selectedV7243Period] at b
  change 0 = form242 4 m generator240 - 1 at b
  rw [selectedV7242Scalar,zsmul_eq_mul,Int.cast_id] at b
  have j : m * power242 4 generator240 = 1 := by rw [mul_comm]; omega
  refine ⟨power242 4 generator240 • P243,?_,?_⟩
  · apply AddMonoidHom.ext; intro c
    change power242 4 generator240 • P243.val (τ 4 c) = power242 4 generator240 • P243.val c
    rw [show P243.val (τ 4 c) = P243.val c from DFunLike.congr_fun selectedV7243Fixed _]
  · rw [map_zsmul,← e,← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_comm (power242 4 generator240) m,j]

theorem selectedV7243BasePowers (k : ℕ) :
    fromBase243 (2*(2*k)) (cyclic242 (2*k) 1) := by
  induction k with
  | zero =>
    refine ⟨unit242 0 1,?_,(selectedV7242Cycle 0 1).symm⟩
    apply selectedV7231Ext; intro s
    change form242 0 (1:ℤ) (τ 0 (B s)) = form242 0 (1:ℤ) (B s)
    simp only [swap233,selectedV7231Basis,form242,read242,rep242]
  | succ k ih =>
    obtain ⟨F,h,e⟩ := ih
    obtain ⟨H,b,t⟩ := selectedV7243BaseUnit
    rw [Nat.mul_succ,selectedV7242Cycle,Nat.mul_add]
    refine ⟨prod242 F H,?_,?_⟩
    · change turn243 (aw242 F.val H.val) = aw242 F.val H.val
      rw [selectedV7243AW,h,b]
    · exact selectedV7242Product (2*k) 2 F H 1 1 e t

theorem selectedV7243Obstruction (k : ℕ) (m : ℤ)
    (h : fromBase243 (2*(2*k+1)) (cyclic242 (2*k+1) m)) : m = 0 := by
  obtain ⟨F,h,e⟩ := h
  have u : class242 _ (deck243 F) = class242 _ (deck243 (unit242 _ m)) := by
    rw [selectedV7242Cycle,← sub_eq_zero,← map_sub] at e
    obtain ⟨Q,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
    rw [← sub_eq_zero,← map_sub]
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨turn243 Q,?_⟩
    let p := 2*(2*k)+1
    change del242 (n := p) Q = F.val - (unit242 _ m).val at t
    change del242 (n := p) (turn243 Q) = turn243 F.val - turn243 (unit242 _ m).val
    apply AddMonoidHom.ext; intro c
    have r := DFunLike.congr_fun t (τ _ c)
    rw [del242,AddMonoidHom.comp_apply,selectedV7243Swap] at r
    exact r
  have b : deck243 (unit242 (2*(2*k+1)) m) = m • deck243 (unit242 _ 1) := by
    rw [selectedV7242Unit _ m]; rfl
  rw [show deck243 F = F from Subtype.ext h,e,b,map_zsmul,selectedV7243Powers,
    ← map_zsmul,zsmul_eq_mul,Int.cast_id,pow_succ,pow_mul] at u
  have r := (selectedV7242Free _).1 u
  rw [show (-1:ℤ)^2 = 1 by decide,one_pow] at r
  omega
end Image

/-- In the F³ corner, being closed forces an actual constant cochain. -/
theorem selectedV7243Corner (R : Co242 0) (h : next243 (0,0,0,R) = 0) :
    (0,0,0,R) = last243 (R (B root235)) := by
  have e := congrArg (fun x : Co242 4 × Co242 3 × Co242 2 × Co242 1 × Co242 0 =>
    x.2.2.2.1) h
  change N243 (0 : Co242 1) + del242 R = 0 at e
  rw [show N243 (0 : Co242 1) = 0 from zero_add _,zero_add] at e
  have a := selectedV7242LowZero R (fun c => DFunLike.congr_fun e c)
  have j : R = R (B root235) • aug235 := by
    apply selectedV7231Ext; intro s
    rw [AddMonoidHom.smul_apply,aug235,selectedV7231Basis,zsmul_eq_mul,Int.cast_id,mul_one]
    exact (DFunLike.congr_fun a (B s)).trans (by
      rw [selectedV7242Scalar,power242,form242,read242,selectedV7231Basis]
      exact one_zsmul _)
  exact congrArg (fun F : Co242 0 => ((0,0,0,F) : Out243)) j

def edgeMap243 : Coh242 2 →+ H3₇ :=
  obstruction240.comp (⟨⟨fun x => cohom242 1 x • number234.toAddMonoidHom,
    by simp⟩,fun x y => by simp [add_smul]⟩ : Coh242 2 →+ Dual240)

theorem selectedV7243Differential (W : closed242 2) (R : Co242 0)
    (h : next243 (0,0,0,R) = 0) :
    (∃ L A, total243 (W.val,L,A) = (0,0,0,R)) ↔
      R (B root235) • postnikov207 = edgeMap243 (class242 2 W) := by
  rw [selectedV7243Corner R h]
  exact selectedV7243Bar W (cohom242 1 (class242 2 W))
    ((cohom242 1).symm_apply_apply (class242 2 W)).symm _

theorem selectedV7243Survival (W : closed242 2) :
    (∃ L A, total243 (W.val,L,A) = 0) ↔
      (cohom242 1 (class242 2 W)) • number234.toAddMonoidHom ∈ restriction240.range := by
  rw [← selectedV7240Exact,AddMonoidHom.mem_ker]
  have h := selectedV7243Bar W (cohom242 1 (class242 2 W))
    ((cohom242 1).symm_apply_apply (class242 2 W)).symm 0
  rw [zero_smul,show last243 0 = 0 by
    unfold last243; rw [zero_smul]; rfl] at h
  exact h.trans eq_comm

section Normalized
/- Normalized group cochains on the nerve of C₂ with values in singular
cochains. The generator acts by minus deck pullback. In the Borel
bicomplex the filtration counts base edges. Work in total degrees 2 and 3. -/
def act243 (i : Bool) (F : Co242 n) := if i then -turn243 F else F
def barOne243 (F : Co242 n) (i : Bool) := act243 i F - F
def barTwo243 (L : Bool → Co242 n) (i j : Bool) :=
  act243 i (L j) - L (xor i j) + L i
def barThree243 (A : Bool → Bool → Co242 n) (i j k : Bool) :=
  act243 i (A j k) - A (xor i j) k + A i (xor j k) - A i j

def normBar243 (L : Bool → Co242 1) (A : Bool → Bool → Co242 0) :=
  L false = 0 ∧ (∀ i, A false i = 0) ∧ ∀ i, A i false = 0

def filtered243 (F : Co242 2) (L : Bool → Co242 1) (A : Bool → Bool → Co242 0)
    (R : Co242 0) :=
  del242 F = 0 ∧ (∀ i, barOne243 F i - del242 (L i) = 0) ∧
    (∀ i j, barTwo243 L i j + del242 (A i j) = 0) ∧
    ∀ i j k, barThree243 A i j k = if i && j && k then R else 0

theorem selectedV7243Normalize (F : Co242 2) (L : Bool → Co242 1)
    (A : Bool → Bool → Co242 0) (h : normBar243 L A) (R : Co242 0) :
    filtered243 F L A R ↔ total243 (F,-L true,A true true) = (0,0,0,-R) := by
  obtain ⟨l,a,b⟩ := h
  have z : ∀ n, turn243 (0 : Co242 n) = 0 := fun _ => rfl
  have w : ∀ n, del242 (0 : Co242 n) = 0 := fun _ => rfl
  have t : turn243 (-L true) = -turn243 (L true) := rfl
  have u : del242 (-L true) = -del242 (L true) := rfl
  simp only [total243,Prod.mk.injEq,N243,M243,t,u]
  constructor
  · rintro ⟨r,s,v,y⟩
    have s' : -turn243 F - F - del242 (L true) = 0 := s true
    have v' : -turn243 (L true) - L false + L true + del242 (A true true) = 0 := v true true
    have y' : -turn243 (A true true) - A false true + A true false - A true true = R :=
      y true true true
    rw [l] at v'
    rw [a,b] at y'
    refine ⟨r,?_,?_,?_⟩
    · rw [← neg_eq_zero]; convert s' using 1; abel
    · rw [← neg_eq_zero]; convert v' using 1; abel
    · rw [← neg_inj,neg_neg]; convert y' using 1; abel
  · rintro ⟨r,s,v,y⟩
    refine ⟨r,?_,?_,?_⟩
    · intro i
      cases i
      · change F - F - del242 (L false) = 0
        rw [l,w,sub_self,sub_zero]
      change -turn243 F - F - del242 (L true) = 0
      rw [← neg_eq_zero]; convert s using 1; abel
    · intro i j
      cases i <;> cases j <;> simp [barTwo243,act243,l,a,b,w,z]
      rw [← neg_eq_zero]; convert v using 1; abel
    · intro i j k
      cases i <;> cases j <;> cases k <;> simp [barThree243,act243,a,b,z]
      rw [← neg_inj]; convert y using 1; abel

theorem selectedV7243BarPage (F : Co242 2) (R : Co242 0) :
    (∃ L A, normBar243 L A ∧ filtered243 F L A R) ↔
    ∃ L A, total243 (F,L,A) = (0,0,0,-R) := by
  constructor
  · rintro ⟨L,A,h,e⟩
    exact ⟨_,_,(selectedV7243Normalize F L A h R).mp e⟩
  rintro ⟨L,A,e⟩
  let l := fun i : Bool => if i then -L else 0
  let a := fun i j : Bool => if i && j then A else 0
  have h : normBar243 l a := ⟨rfl,fun _ => rfl,fun i => by cases i <;> rfl⟩
  refine ⟨l,a,h,(selectedV7243Normalize F l a h R).mpr ?_⟩
  change total243 (F,- -L,A) = _
  rw [neg_neg,e]

theorem selectedV7243BarDifferential (W : closed242 2) (r : ℤ) :
    (∃ L A, normBar243 L A ∧ filtered243 W.val L A (r • aug235)) ↔
      r • postnikov207 = edgeMap243 (class242 2 W) := by
  rw [selectedV7243BarPage]
  have h := selectedV7243Bar W (cohom242 1 (class242 2 W))
    ((cohom242 1).symm_apply_apply (class242 2 W)).symm (-r)
  rw [last243,neg_smul,neg_smul] at h
  have e : -(r • postnikov207) = r • postnikov207 := by
    symm; apply eq_neg_iff_add_eq_zero.mpr
    calc
      _ = r • (postnikov207 + postnikov207) := (smul_add r postnikov207 postnikov207).symm
      _ = 0 := by rw [selectedV7207Order.2]; exact smul_zero r
  rw [e] at h
  exact h
end Normalized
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
#print axioms selectedV7243Zero
#print axioms selectedV7243Fill
#print axioms selectedV7243Fourth
#print axioms selectedV7243Stair
#print axioms selectedV7243Norm
#print axioms selectedV7243Correct
#print axioms selectedV7243Reduce
#print axioms selectedV7243ThreeFree
#print axioms selectedV7243FourFree
#print axioms selectedV7243LiftSix
#print axioms selectedV7243Project
#print axioms selectedV7243Six
#print axioms selectedV7243Two
#print axioms selectedV7243Five
#print axioms selectedV7243Continuous
#print axioms selectedV7243Top
#print axioms selectedV7243Cancel
#print axioms selectedV7243Pairs
#print axioms selectedV7243FiveFold
#print axioms selectedV7243Mixed
#print axioms selectedV7243Complex
#print axioms selectedV7243Page
#print axioms selectedV7243Bar
#print axioms selectedV7243Denominator
#print axioms selectedV7243Descend
#print axioms selectedV7243BaseUnit
#print axioms selectedV7243BasePowers
#print axioms selectedV7243Obstruction
#print axioms selectedV7243Corner
#print axioms selectedV7243Differential
#print axioms selectedV7243Survival
#print axioms selectedV7243Normalize
#print axioms selectedV7243BarPage
#print axioms selectedV7243BarDifferential
end
end KUOS.Architecture.QiC60KanV7243
