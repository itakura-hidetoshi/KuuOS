import Mathlib.Algebra.TrivSqZeroExt.Basic
import Mathlib.RingTheory.Ideal.Quotient.Operations
import Mathlib.Algebra.Polynomial.Eval.Defs
import KUOS.Architecture.QiC60KanV7_244

/-! Integral cup products on the original space.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7245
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

def pack245 (s : Sim231 X₀ n) {m : ℕ} (f : Fin (m+1) → Fin (n+1)) : Sim231 X₀ m :=
  s.comp ⟨M₀ f,_root_.stdSimplex.continuous_map _⟩
theorem selectedV7245Pack (s : Sim231 X₀ n) {m : ℕ} (f : Fin (m+2) → Fin (n+1)) (i : Fin (m+2)) :
    face231 (pack245 s f) i = pack245 s (f ∘ i.succAbove) := by
  apply ContinuousMap.ext; intro y
  change s (M₀ f (M₀ (δ₀ i).toOrderHom y)) = s (M₀ (f ∘ i.succAbove) y)
  rw [_root_.stdSimplex.map_comp_apply]; rfl

abbrev Co245 (n : ℕ) := Ch231 X₀ n →+ ℤ
def del245 (F : Co245 n) := F.comp (boundary236 X₀ n)
def win245 (F : Co245 n) (s : Sim231 X₀ p) (x : ℕ → Fin (p+1)) :=
  F (B₀ (pack245 s (fun i => x i.val)))
def aw245 (F : Co245 p) (H : Co245 q) : Co245 (p+q) :=
  extend231 (X := X₀) (fun s => win245 F s (ix242 (p+q)) * win245 H s (adv242 p (ix242 (p+q))))

theorem selectedV7245Win (F : Co245 n) (s : Sim231 X₀ p) {x y : ℕ → Fin (p+1)}
    (h : ∀ i, i ≤ n → x i = y i) : win245 F s x = win245 F s y := by
  unfold win245
  rw [show (fun i : Fin (n+1) => x i.val) = (fun i => y i.val) from funext fun i => h _ (by omega)]

theorem selectedV7245Id (F : Co245 n) (s : Sim231 X₀ n) : win245 F s (ix242 n) = F (B₀ s) := by
  unfold win245
  have e : (fun i : Fin (n+1) => ix242 n i.val) = id := by
    funext i; apply Fin.ext; exact min_eq_left (by omega)
  rw [e,show pack245 s (m := n) id = s by
    apply ContinuousMap.ext; intro y
    change s (M₀ id y) = _
    rw [_root_.stdSimplex.map_id_apply]]

theorem selectedV7245Window (F : Co245 n) (s : Sim231 X₀ p) (x : ℕ → Fin (p+1)) (y : ℕ → Fin (q+1)) :
    win245 F (pack245 s (m := q) (fun i => x i.val)) y =
      win245 F s (fun j => x (y j).val) := by
  unfold win245
  apply congrArg F
  apply congrArg (basis231 (X := X₀))
  apply ContinuousMap.ext; intro z
  change s (M₀ (fun i : Fin (q+1) => x i.val) (M₀ (fun i : Fin (n+1) => y i.val) z)) = _
  rw [_root_.stdSimplex.map_comp_apply]; rfl

theorem selectedV7245AW (F : Co245 p) (H : Co245 q) (s : Sim231 X₀ n) (x : ℕ → Fin (n+1)) :
    win245 (aw245 F H) s x = win245 F s x * win245 H s (adv242 p x) := by
  rw [win245,aw245,selectedV7231Basis,selectedV7245Window,selectedV7245Window]
  congr 1
  · apply selectedV7245Win; intro i h
    simp only [ix242,min_eq_left (by omega : i ≤ p+q)]
  apply selectedV7245Win; intro i h
  simp only [ix242,adv242,min_eq_left (by omega : p+i ≤ p+q)]

theorem selectedV7245Del (F : Co245 p) (s : Sim231 X₀ n) (x : ℕ → Fin (n+1)) :
    win245 (del245 F) s x = alt242 (p+2) (fun i => win245 F s (x ∘ skip242 i)) := by
  simp only [win245,del245,AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
    selectedV7245Pack,alt242]
  apply Finset.sum_congr rfl; intro i _
  have e : (fun j : Fin (p+2) => x j.val) ∘ i.succAbove =
      (fun j : Fin (p+1) => (x ∘ skip242 i.val) j.val) := by
    funext j; simp only [Function.comp_apply,selectedV7239Skip,skip242]
  rw [e]

theorem selectedV7245Leibniz (F : Co245 p) (H : Co245 q) (s : Sim231 X₀ n) (x : ℕ → Fin (n+1)) :
    win245 (del245 (aw245 F H)) s x =
      win245 (aw245 (del245 F) H) s x + (-1:ℤ)^p * win245 (aw245 F (del245 H)) s x := by
  let f (i : ℕ) := win245 F s (x ∘ skip242 i)
  let g (i : ℕ) := win245 H s (adv242 p x ∘ skip242 i)
  let A := win245 F s x
  let C := win245 H s (adv242 (p+1) x)
  let t (i : ℕ) := win245 (aw245 F H) s (x ∘ skip242 i)
  have a : alt242 (p+1) t = alt242 (p+1) f * C := by
    rw [alt242,alt242,Finset.sum_mul]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 i.val) = adv242 (p+1) x := by
      funext j; apply congrArg x; unfold skip242; split <;> omega
    unfold t f C
    rw [selectedV7245AW,e,zsmul_eq_mul,zsmul_eq_mul,mul_assoc]
  have b : alt242 (q+1) (fun i => t (p+1+i)) = A * alt242 (q+1) (fun i => g (i+1)) := by
    rw [alt242,alt242,Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 (p+1+i.val)) = adv242 p x ∘ skip242 (i.val+1) := by
      funext j
      change x (skip242 _ _) = x (p+skip242 _ _)
      apply congrArg x; unfold skip242; split_ifs <;> omega
    have l : win245 F s (x ∘ skip242 (p+1+i.val)) = A := by
      apply selectedV7245Win; intro j h
      change x (skip242 _ _) = x j
      rw [skip242,if_pos (by omega)]
    unfold t g
    rw [selectedV7245AW,l,e,zsmul_eq_mul,zsmul_eq_mul]; ring
  have r : f (p+1) = A := by
    apply selectedV7245Win; intro j h
    change x (skip242 _ _) = x j
    rw [skip242,if_pos (by omega)]
  have m : g 0 = C := by
    have e : adv242 p x ∘ skip242 0 = adv242 (p+1) x := by
      funext i; change x (p+skip242 _ _) = x _
      apply congrArg x; unfold skip242; split <;> omega
    unfold g C; rw [e]
  rw [selectedV7245Del,selectedV7245AW,selectedV7245AW,selectedV7245Del,selectedV7245Del]
  change alt242 (p+q+2) t = alt242 (p+2) f * C + (-1:ℤ)^p * (A * alt242 (q+2) g)
  rw [show p+q+2=p+1+(q+1) by omega,selectedV7242Split,a,b,selectedV7242Split (p+1) 1,
    selectedV7242Next (q+1),m]
  simp only [show ∀ h : ℕ → ℤ, alt242 1 h = h 0 by simp [alt242],add_zero,r,zsmul_eq_mul,
    Int.cast_id,pow_succ]
  ring


def dprev245 : (n : ℕ) → Co245 (n-1) →+ Co245 n
  | 0 => 0
  | n+1 => {
    toFun := fun f => del245 (n := n) f
    map_zero' := rfl
    map_add' _ _ := rfl }

def cobound245 (n : ℕ) := (dprev245 n).range.comap (coc244 n).subtype
abbrev H245 (n : ℕ) := coc244 n ⧸ cobound245 n
def class245 (n : ℕ) := QuotientAddGroup.mk' (cobound245 n)

theorem selectedV7245ClosedWin (F : coc244 p) (s : Sim231 X₀ n) (x : ℕ → Fin (n+1)) :
    win245 (del245 F.val) s x = 0 := F.property _

def prod245 (F : coc244 p) (H : coc244 q) : coc244 (p+q) :=
  ⟨aw245 F.val H.val,by
    have e : del245 (aw245 F.val H.val) = 0 := by
      apply selectedV7231Ext; intro s
      rw [← selectedV7245Id,selectedV7245Leibniz,selectedV7245AW,selectedV7245AW,
        selectedV7245ClosedWin,selectedV7245ClosedWin,zero_mul,mul_zero,mul_zero,add_zero]
      rfl
    exact fun c => DFunLike.congr_fun e c⟩

theorem selectedV7245Left (A F : coc244 p) (H : coc244 q)
    (e : class245 p A = class245 p F) :
    class245 (p+q) (prod245 A H) = class245 (p+q) (prod245 F H) := by
  rw [← sub_eq_zero,← map_sub] at e ⊢
  obtain ⟨P,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
  change dprev245 p P = A.val - F.val at t
  cases p with
  | zero =>
    have a : A = F := Subtype.ext (sub_eq_zero.mp t.symm)
    rw [a,sub_self,map_zero]
  | succ p =>
    change Co245 p at P
    change del245 (n := p) P = A.val - F.val at t
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    change ∃ S, dprev245 (p+1+q) S = aw245 A.val H.val - aw245 F.val H.val
    have r : ∀ (m : ℕ) (u : m = p+q+1) (W : Co245 m),
        (∀ (s : Sim231 X₀ m), W (B₀ s) = win245 (del245 (aw245 P H.val)) s (ix242 m)) →
        ∃ S, dprev245 m S = W := by
      rintro _ rfl W h
      exact ⟨aw245 P H.val,selectedV7231Ext _ _ fun s =>
        (selectedV7245Id (del245 (aw245 P H.val)) s).symm.trans (h s).symm⟩
    apply r _ (by omega)
    intro s
    rw [selectedV7245Leibniz,selectedV7245AW,selectedV7245AW,selectedV7245ClosedWin,mul_zero,mul_zero,
      add_zero,t,AddMonoidHom.sub_apply,← selectedV7245Id,← selectedV7245Id (aw245 F.val H.val),
      selectedV7245AW,selectedV7245AW]
    simp only [win245,AddMonoidHom.sub_apply,sub_mul]

theorem selectedV7245Right (F : coc244 p) (A H : coc244 q)
    (e : class245 q A = class245 q H) :
    class245 (p+q) (prod245 F A) = class245 (p+q) (prod245 F H) := by
  rw [← sub_eq_zero,← map_sub] at e ⊢
  obtain ⟨P,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
  change dprev245 q P = A.val - H.val at t
  cases q with
  | zero =>
    have a : A = H := Subtype.ext (sub_eq_zero.mp t.symm)
    rw [a,sub_self,map_zero]
  | succ q =>
    change Co245 q at P
    change del245 (n := q) P = A.val - H.val at t
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨(-1:ℤ)^p • aw245 F.val P,?_⟩
    change del245 ((-1:ℤ)^p • aw245 F.val P) = aw245 F.val A.val - aw245 F.val H.val
    apply selectedV7231Ext; intro s
    change (-1:ℤ)^p • del245 (aw245 F.val P) (B₀ s) = _
    rw [← selectedV7245Id,selectedV7245Leibniz,selectedV7245AW,selectedV7245AW,selectedV7245ClosedWin,
      zero_mul,zero_add,t,AddMonoidHom.sub_apply,← selectedV7245Id (aw245 F.val A.val),
      ← selectedV7245Id (aw245 F.val H.val),selectedV7245AW,selectedV7245AW,zsmul_eq_mul,Int.cast_id,
      ← mul_assoc,← mul_pow,neg_one_mul,neg_neg,one_pow,one_mul]
    simp only [win245,AddMonoidHom.sub_apply,mul_sub]
    rfl


theorem selectedV7245Succ (W : coc244 (n+1)) :
    class245 _ W = 0 ↔ cls244 n W = 0 := by
  rw [selectedV7244Exact]
  change (QuotientAddGroup.mk W : H245 (n+1)) = 0 ↔ _
  rw [QuotientAddGroup.eq_zero_iff]
  constructor
  · rintro ⟨P,h⟩
    exact ⟨P,fun b => DFunLike.congr_fun (show del245 (n := n) P = W.val from h) b |>.symm⟩
  · rintro ⟨P,h⟩
    exact ⟨P,AddMonoidHom.ext fun b => (h b).symm⟩

theorem selectedV7245Bottom (W : coc244 0) : class245 0 W = 0 ↔ W = 0 := by
  refine ⟨fun h => ?_,fun h => by rw [h,map_zero]⟩
  obtain ⟨P,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp h
  exact Subtype.ext t.symm

def one245 : coc244 0 := ⟨extend231 (X := X₀) (fun _ => (1:ℤ)),by
  have a : (extend231 (X := X₀) (fun _ : Sim231 X₀ 0 => (1:ℤ))).comp (D₀ 0) = 0 := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
      AddMonoidHom.zero_apply]
    decide
  exact fun c => DFunLike.congr_fun a c⟩

theorem selectedV7245Const (W : coc244 0) :
    W = W.val (dn 0 (B root235)) • one245 := by
  have h (c : C233 1) : (W.val.comp (dn 0)) (d 0 c) = 0 := by
    rw [AddMonoidHom.comp_apply,← selectedV7240Push]; exact W.property _
  have e := selectedV7242LowZero _ h
  apply Subtype.ext; apply selectedV7231Ext; intro s
  have t := DFunLike.congr_fun e (B (pick238 s))
  rw [AddMonoidHom.comp_apply,push236,selectedV7231Basis,selectedV7238Pick,
    form242,read242,selectedV7231Basis] at t
  change W.val (B₀ s) = W.val (dn 0 (B root235)) • one245.val (B₀ s)
  rw [show one245.val (B₀ s) = 1 from selectedV7231Basis _ _,zsmul_eq_mul,Int.cast_id,mul_one]
  exact t

def v245 := times244 0 one245

theorem selectedV7245V (c : C233 4) : v245.val (dn 4 c) = F244.val c := by
  have a : v245.val.comp (dn 4) = F244.val := by
    apply selectedV7231Ext; intro s
    change one245.val (baseCap244 0 (dn 4 (B s))) = _
    rw [selectedV7244Cup]
    have h (x : Sim231 U 0) : one245.val (dn 0 (B x)) = 1 := by
      rw [push236,selectedV7231Basis]; exact selectedV7231Basis _ _
    rw [h,one_mul,show adv242 0 (ix242 4) = ix242 4 by funext i; simp [adv242],selectedV7242Id]
  exact DFunLike.congr_fun a c

theorem selectedV7245Times (W : coc244 n) : prod245 W v245 = times244 n W := by
  apply Subtype.ext; apply selectedV7231Ext; intro s
  let u := pick238 s
  have t : B₀ s = dn (n+4) (B u) := by
    rw [push236,selectedV7231Basis,show down230.comp u = s from selectedV7238Pick _]
  change aw245 W.val v245.val (B₀ s) = W.val (baseCap244 n (B₀ s))
  rw [t,selectedV7244Cup,← selectedV7245V]
  simp only [push236,selectedV7231Basis,aw245,win245,win242]
  rfl

theorem selectedV7245Ker (n : ℕ) : ((class245 (n+4)).comp (times244 n)).ker = cobound245 n := by
  ext W
  change class245 _ (times244 n W) = 0 ↔ W ∈ cobound245 n
  cases n with
  | succ n =>
    rw [selectedV7245Succ]
    change W ∈ (cupMap244 n).ker ↔ _
    rw [selectedV7244CupKernel]
    exact ((QuotientAddGroup.eq_zero_iff _).symm.trans
      ((selectedV7245Succ _).symm.trans (QuotientAddGroup.eq_zero_iff _)))
  | zero =>
    rw [← QuotientAddGroup.eq_zero_iff]
    change _ ↔ class245 0 W = 0
    rw [selectedV7245Bottom]
    refine ⟨fun h => ?_,fun h => by rw [h,map_zero,map_zero]⟩
    obtain ⟨P,e⟩ := (selectedV7244Exact _).mp ((selectedV7245Succ _).mp h)
    let m := W.val (dn 0 (B root235))
    have a : class242 4 (m • F244) = 0 := by
      apply (QuotientAddGroup.eq_zero_iff _).mpr
      refine ⟨P.comp (dn 3),?_⟩
      change del242 (n := 3) _ = (m • F244).val
      apply AddMonoidHom.ext; intro c
      change P (dn 3 (d 3 c)) = m • F244.val c
      rw [← selectedV7240Push,← e,selectedV7245Const W,map_zsmul,← selectedV7245V]
      rfl
    rw [map_zsmul,selectedV7244Square,← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one] at a
    have b : m = 0 := (selectedV7242Free 2).1 (a.trans (map_zero _).symm)
    exact (selectedV7245Const W).trans (by change m • one245 = 0; rw [b,zero_zsmul])

theorem selectedV7245Surj (n : ℕ) : Function.Surjective ((class245 (n+4)).comp (times244 n)) := by
  intro y
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (cobound245 (n+4)) y
  obtain ⟨A,P,h,e⟩ := selectedV7244CupOnto W.val W.property
  let F : coc244 n := ⟨A,h⟩
  refine ⟨F,?_⟩
  change class245 _ (times244 _ F) = class245 _ W
  symm
  rw [← sub_eq_zero,← map_sub,selectedV7245Succ,selectedV7244Exact]
  refine ⟨P,fun b => ?_⟩
  change W.val b - A (baseCap244 _ b) = _
  rw [e]; abel

def step245 (n : ℕ) : H245 n ≃+ H245 (n+4) :=
  AddEquiv.ofBijective (QuotientAddGroup.lift _ ((class245 (n+4)).comp (times244 n))
    (le_of_eq (selectedV7245Ker n).symm)) (by
      constructor
      · intro a b
        obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (cobound245 n) a
        obtain ⟨y,rfl⟩ := QuotientAddGroup.mk'_surjective (cobound245 n) b
        let f := (class245 (n+4)).comp (times244 n)
        change f x = f y → class245 n x = class245 n y
        intro e
        rw [← sub_eq_zero,← map_sub]
        apply (QuotientAddGroup.eq_zero_iff _).mpr
        rw [← selectedV7245Ker]
        exact show f (x-y) = 0 by rw [map_sub,e,sub_self]
      · intro z
        obtain ⟨x,e⟩ := selectedV7245Surj n z
        exact ⟨class245 _ x,e⟩)

theorem selectedV7245Step (W : coc244 n) : step245 n (class245 _ W) = class245 _ (times244 n W) := rfl

abbrev A245 := TrivSqZeroExt ℤ (ZMod 2)
abbrev R245 := Polynomial A245
def eps245 : A245 := TrivSqZeroExt.inr (1 : ZMod 2)
theorem selectedV7245Nil : eps245 * eps245 = 0 := by simp [eps245]
theorem selectedV7245Double : eps245 + eps245 = 0 := by
  unfold eps245
  rw [← map_add,show (1 : ZMod 2) + 1 = 0 by decide,map_zero]
#print axioms selectedV7245Pack
#print axioms selectedV7245Win
#print axioms selectedV7245Id
#print axioms selectedV7245Window
#print axioms selectedV7245AW
#print axioms selectedV7245Del
#print axioms selectedV7245Leibniz
#print axioms selectedV7245ClosedWin
#print axioms selectedV7245Left
#print axioms selectedV7245Right
#print axioms selectedV7245Succ
#print axioms selectedV7245Bottom
#print axioms selectedV7245Const
#print axioms selectedV7245V
#print axioms selectedV7245Times
#print axioms selectedV7245Ker
#print axioms selectedV7245Surj
#print axioms selectedV7245Step
#print axioms selectedV7245Nil
#print axioms selectedV7245Double
end
end KUOS.Architecture.QiC60KanV7245
