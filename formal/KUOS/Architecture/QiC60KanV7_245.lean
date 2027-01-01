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

theorem selectedV7245Basis (s : Sim231 U n) : dn n (B s) = B₀ (down230.comp s) := by
  change push236 (X := U) (Y := X₀) down230 n (B s) = _
  rw [push236,selectedV7231Basis]

theorem selectedV7245Const (W : coc244 0) :
    W = W.val (dn 0 (B root235)) • one245 := by
  have h (c : C233 1) : (W.val.comp (dn 0)) (d 0 c) = 0 := by
    rw [AddMonoidHom.comp_apply,← selectedV7240Push]; exact W.property _
  have e := selectedV7242LowZero _ h
  apply Subtype.ext; apply selectedV7231Ext; intro s
  have t := DFunLike.congr_fun e (B (pick238 s))
  rw [AddMonoidHom.comp_apply,selectedV7245Basis,selectedV7238Pick,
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
      rw [selectedV7245Basis]; exact selectedV7231Basis _ _
    rw [h,one_mul,show adv242 0 (ix242 4) = ix242 4 by funext i; simp [adv242],selectedV7242Id]
  exact DFunLike.congr_fun a c

theorem selectedV7245Times (W : coc244 n) : prod245 W v245 = times244 n W := by
  apply Subtype.ext; apply selectedV7231Ext; intro s
  let u := pick238 s
  have t : B₀ s = dn (n+4) (B u) := by
    rw [selectedV7245Basis,show down230.comp u = s from selectedV7238Pick _]
  change aw245 W.val v245.val (B₀ s) = W.val (baseCap244 n (B₀ s))
  rw [t,selectedV7244Cup,win242,← selectedV7245V]
  simp only [selectedV7245Basis,selectedV7231Basis,aw245,win245]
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


section Crossing
def view245 (W : Co245 p) (s : Sim231 X₀ n) (f : Fin (p+1) → Fin (n+1)) := W (B₀ (pack245 s f))

theorem selectedV7245View (W : Co245 p) (s : Sim231 X₀ n) (f : Fin (q+1) → Fin (n+1))
    (g : Fin (p+1) → Fin (q+1)) (j : Fin (p+1) → Fin (n+1)) (h : f ∘ g = j) :
    view245 W (pack245 s f) g = view245 W s j := by
  subst j
  unfold view245
  apply congrArg W; apply congrArg (basis231 (X := X₀))
  apply ContinuousMap.ext; intro z
  change s (M₀ f (M₀ g z)) = s (M₀ (f ∘ g) z)
  rw [_root_.stdSimplex.map_comp_apply]

theorem selectedV7245Full (s : Sim231 X₀ n) (f : Fin (n+1) → Fin (n+1)) (h : f = id) :
    pack245 s f = s := by
  subst f; apply ContinuousMap.ext; intro z
  change s (M₀ id z) = _
  rw [_root_.stdSimplex.map_id_apply]

theorem selectedV7245Delta2 (W : Co245 2) (s : Sim231 X₀ n) (i0 i1 i2 i3 : Fin (n+1)) :
    del245 W (B₀ (pack245 s ![i0,i1,i2,i3])) =
      view245 W s ![i1,i2,i3] - view245 W s ![i0,i2,i3] + view245 W s ![i0,i1,i3] - view245 W s ![i0,i1,i2] := by
  rw [del245,AddMonoidHom.comp_apply,boundary236,selectedV7231Basis]
  rw [map_sum, Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_one]
  simp only [map_zsmul,zsmul_eq_mul,Int.cast_id]
  have h0 : face231 (pack245 s ![i0,i1,i2,i3]) 0 = pack245 s ![i1,i2,i3] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h1 : face231 (pack245 s ![i0,i1,i2,i3]) 1 = pack245 s ![i0,i2,i3] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h2 : face231 (pack245 s ![i0,i1,i2,i3]) 2 = pack245 s ![i0,i1,i3] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h3 : face231 (pack245 s ![i0,i1,i2,i3]) 3 = pack245 s ![i0,i1,i2] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  change (-1:ℤ)^0 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3]) 0)) + ((-1:ℤ)^1 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3]) 1)) + ((-1:ℤ)^2 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3]) 2)) + ((-1:ℤ)^3 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3]) 3))))) = _
  rw [h0,h1,h2,h3]
  unfold view245; ring

theorem selectedV7245Delta4 (W : Co245 4) (s : Sim231 X₀ n) (i0 i1 i2 i3 i4 i5 : Fin (n+1)) :
    del245 W (B₀ (pack245 s ![i0,i1,i2,i3,i4,i5])) =
      view245 W s ![i1,i2,i3,i4,i5] - view245 W s ![i0,i2,i3,i4,i5] + view245 W s ![i0,i1,i3,i4,i5] - view245 W s ![i0,i1,i2,i4,i5] + view245 W s ![i0,i1,i2,i3,i5] - view245 W s ![i0,i1,i2,i3,i4] := by
  rw [del245,AddMonoidHom.comp_apply,boundary236,selectedV7231Basis]
  rw [map_sum, Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_one]
  simp only [map_zsmul,zsmul_eq_mul,Int.cast_id]
  have h0 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 0 = pack245 s ![i1,i2,i3,i4,i5] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h1 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 1 = pack245 s ![i0,i2,i3,i4,i5] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h2 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 2 = pack245 s ![i0,i1,i3,i4,i5] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h3 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 3 = pack245 s ![i0,i1,i2,i4,i5] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h4 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 4 = pack245 s ![i0,i1,i2,i3,i5] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h5 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 5 = pack245 s ![i0,i1,i2,i3,i4] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  change (-1:ℤ)^0 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 0)) + ((-1:ℤ)^1 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 1)) + ((-1:ℤ)^2 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 2)) + ((-1:ℤ)^3 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 3)) + ((-1:ℤ)^4 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 4)) + ((-1:ℤ)^5 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5]) 5))))))) = _
  rw [h0,h1,h2,h3,h4,h5]
  unfold view245; ring

theorem selectedV7245Delta5 (W : Co245 5) (s : Sim231 X₀ n) (i0 i1 i2 i3 i4 i5 i6 : Fin (n+1)) :
    del245 W (B₀ (pack245 s ![i0,i1,i2,i3,i4,i5,i6])) =
      view245 W s ![i1,i2,i3,i4,i5,i6] - view245 W s ![i0,i2,i3,i4,i5,i6] + view245 W s ![i0,i1,i3,i4,i5,i6] - view245 W s ![i0,i1,i2,i4,i5,i6] + view245 W s ![i0,i1,i2,i3,i5,i6] - view245 W s ![i0,i1,i2,i3,i4,i6] + view245 W s ![i0,i1,i2,i3,i4,i5] := by
  rw [del245,AddMonoidHom.comp_apply,boundary236,selectedV7231Basis]
  rw [map_sum, Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_one]
  simp only [map_zsmul,zsmul_eq_mul,Int.cast_id]
  have h0 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 0 = pack245 s ![i1,i2,i3,i4,i5,i6] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h1 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 1 = pack245 s ![i0,i2,i3,i4,i5,i6] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h2 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 2 = pack245 s ![i0,i1,i3,i4,i5,i6] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h3 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 3 = pack245 s ![i0,i1,i2,i4,i5,i6] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h4 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 4 = pack245 s ![i0,i1,i2,i3,i5,i6] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h5 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 5 = pack245 s ![i0,i1,i2,i3,i4,i6] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  have h6 : face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 6 = pack245 s ![i0,i1,i2,i3,i4,i5] := by
    rw [selectedV7245Pack]
    exact congrArg (pack245 s) (by funext u; fin_cases u <;> rfl)
  change (-1:ℤ)^0 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 0)) + ((-1:ℤ)^1 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 1)) + ((-1:ℤ)^2 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 2)) + ((-1:ℤ)^3 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 3)) + ((-1:ℤ)^4 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 4)) + ((-1:ℤ)^5 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 5)) + ((-1:ℤ)^6 * W (B₀ (face231 (pack245 s ![i0,i1,i2,i3,i4,i5,i6]) 6)))))))) = _
  rw [h0,h1,h2,h3,h4,h5,h6]
  unfold view245; ring

def bridge245 (T : Co245 2) (G : Co245 4) : Co245 5 :=
  extend231 (X := X₀) fun s =>
    view245 G s ![0,2,3,4,5] * view245 T s ![0,1,2] - view245 G s ![0,1,3,4,5] * view245 T s ![1,2,3] + view245 G s ![0,1,2,4,5] * view245 T s ![2,3,4] - view245 G s ![0,1,2,3,5] * view245 T s ![3,4,5]

theorem selectedV7245Bridge (T : Co245 2) (G : Co245 4) (s : Sim231 X₀ n)
    (i0 i1 i2 i3 i4 i5 : Fin (n+1)) :
    view245 (bridge245 T G) s ![i0,i1,i2,i3,i4,i5] =
      view245 G s ![i0,i2,i3,i4,i5] * view245 T s ![i0,i1,i2] - view245 G s ![i0,i1,i3,i4,i5] * view245 T s ![i1,i2,i3] + view245 G s ![i0,i1,i2,i4,i5] * view245 T s ![i2,i3,i4] - view245 G s ![i0,i1,i2,i3,i5] * view245 T s ![i3,i4,i5] := by
  rw [view245,bridge245,selectedV7231Basis]
  rw [selectedV7245View _ _ _ _ ![i0,i2,i3,i4,i5] (by funext u; fin_cases u <;> rfl),
    selectedV7245View _ _ _ _ ![i0,i1,i2] (by funext u; fin_cases u <;> rfl)]
  rw [selectedV7245View _ _ _ _ ![i0,i1,i3,i4,i5] (by funext u; fin_cases u <;> rfl),
    selectedV7245View _ _ _ _ ![i1,i2,i3] (by funext u; fin_cases u <;> rfl)]
  rw [selectedV7245View _ _ _ _ ![i0,i1,i2,i4,i5] (by funext u; fin_cases u <;> rfl),
    selectedV7245View _ _ _ _ ![i2,i3,i4] (by funext u; fin_cases u <;> rfl)]
  rw [selectedV7245View _ _ _ _ ![i0,i1,i2,i3,i5] (by funext u; fin_cases u <;> rfl),
    selectedV7245View _ _ _ _ ![i3,i4,i5] (by funext u; fin_cases u <;> rfl)]

theorem selectedV7245Block24 (T : Co245 2) (G : Co245 4) (s : Sim231 X₀ 6) :
    aw245 T G (B₀ s) = view245 T s ![0,1,2] * view245 G s ![2,3,4,5,6] := by
  rw [aw245,selectedV7231Basis]
  unfold view245 win245
  rw [show (fun i : Fin 3 => ix242 6 i.val) = ![0,1,2] by funext u; fin_cases u <;> rfl,
    show (fun i : Fin 5 => adv242 2 (ix242 6) i.val) = ![2,3,4,5,6] by funext u; fin_cases u <;> rfl]

theorem selectedV7245Block42 (T : Co245 4) (G : Co245 2) (s : Sim231 X₀ 6) :
    aw245 T G (B₀ s) = view245 T s ![0,1,2,3,4] * view245 G s ![4,5,6] := by
  rw [aw245,selectedV7231Basis]
  unfold view245 win245
  rw [show (fun i : Fin 5 => ix242 6 i.val) = ![0,1,2,3,4] by funext u; fin_cases u <;> rfl,
    show (fun i : Fin 3 => adv242 4 (ix242 6) i.val) = ![4,5,6] by funext u; fin_cases u <;> rfl]

theorem selectedV7245Block22 (T : Co245 2) (G : Co245 2) (s : Sim231 X₀ 4) :
    aw245 T G (B₀ s) = view245 T s ![0,1,2] * view245 G s ![2,3,4] := by
  rw [aw245,selectedV7231Basis]
  unfold view245 win245
  rw [show (fun i : Fin 3 => ix242 4 i.val) = ![0,1,2] by funext u; fin_cases u <;> rfl,
    show (fun i : Fin 3 => adv242 2 (ix242 4) i.val) = ![2,3,4] by funext u; fin_cases u <;> rfl]

set_option maxHeartbeats 7400000 in
theorem selectedV7245Exchange (T : coc244 2) (G : coc244 4) :
    class245 6 (prod245 T G) = class245 6 (prod245 G T) := by
  rw [← sub_eq_zero,← map_sub,selectedV7245Succ,selectedV7244Exact]
  refine ⟨bridge245 T.val G.val,fun c => ?_⟩
  have h : aw245 T.val G.val - aw245 G.val T.val = del245 (bridge245 T.val G.val) := by
    apply selectedV7231Ext; intro s
    have b := selectedV7245Delta5 (bridge245 T.val G.val) s 0 1 2 3 4 5 6
    rw [selectedV7245Full _ _ (by funext u; fin_cases u <;> rfl)] at b
    simp only [selectedV7245Bridge] at b
    rw [AddMonoidHom.sub_apply,selectedV7245Block24,selectedV7245Block42,b]
    have e13456 := selectedV7245Delta4 G.val s 0 1 3 4 5 6
    rw [show del245 G.val = 0 from AddMonoidHom.ext fun x => G.property x,AddMonoidHom.zero_apply] at e13456
    have e123 := selectedV7245Delta2 T.val s 0 1 2 3
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e123
    have e12456 := selectedV7245Delta4 G.val s 0 1 2 4 5 6
    rw [show del245 G.val = 0 from AddMonoidHom.ext fun x => G.property x,AddMonoidHom.zero_apply] at e12456
    have e234 := selectedV7245Delta2 T.val s 0 2 3 4
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e234
    have e12356 := selectedV7245Delta4 G.val s 0 1 2 3 5 6
    rw [show del245 G.val = 0 from AddMonoidHom.ext fun x => G.property x,AddMonoidHom.zero_apply] at e12356
    have e345 := selectedV7245Delta2 T.val s 0 3 4 5
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e345
    have e12346 := selectedV7245Delta4 G.val s 0 1 2 3 4 6
    rw [show del245 G.val = 0 from AddMonoidHom.ext fun x => G.property x,AddMonoidHom.zero_apply] at e12346
    have e456 := selectedV7245Delta2 T.val s 0 4 5 6
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e456
    have e134 := selectedV7245Delta2 T.val s 0 1 3 4
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e134
    have e124 := selectedV7245Delta2 T.val s 0 1 2 4
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e124
    have e245 := selectedV7245Delta2 T.val s 0 2 4 5
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e245
    have e235 := selectedV7245Delta2 T.val s 0 2 3 5
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e235
    have e356 := selectedV7245Delta2 T.val s 0 3 5 6
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e356
    have e346 := selectedV7245Delta2 T.val s 0 3 4 6
    rw [show del245 T.val = 0 from AddMonoidHom.ext fun x => T.property x,AddMonoidHom.zero_apply] at e346
    have e23456 := selectedV7245Delta4 G.val s 0 2 3 4 5 6
    rw [show del245 G.val = 0 from AddMonoidHom.ext fun x => G.property x,AddMonoidHom.zero_apply] at e23456
    have r13456 : view245 G.val s ![1,3,4,5,6] = view245 G.val s ![0,3,4,5,6] - view245 G.val s ![0,1,4,5,6] + view245 G.val s ![0,1,3,5,6] - view245 G.val s ![0,1,3,4,6] + view245 G.val s ![0,1,3,4,5] := by linarith only [e13456]
    have r123 : view245 T.val s ![1,2,3] = view245 T.val s ![0,2,3] - view245 T.val s ![0,1,3] + view245 T.val s ![0,1,2] := by linarith only [e123]
    have r12456 : view245 G.val s ![1,2,4,5,6] = view245 G.val s ![0,2,4,5,6] - view245 G.val s ![0,1,4,5,6] + view245 G.val s ![0,1,2,5,6] - view245 G.val s ![0,1,2,4,6] + view245 G.val s ![0,1,2,4,5] := by linarith only [e12456]
    have r234 : view245 T.val s ![2,3,4] = view245 T.val s ![0,3,4] - view245 T.val s ![0,2,4] + view245 T.val s ![0,2,3] := by linarith only [e234]
    have r12356 : view245 G.val s ![1,2,3,5,6] = view245 G.val s ![0,2,3,5,6] - view245 G.val s ![0,1,3,5,6] + view245 G.val s ![0,1,2,5,6] - view245 G.val s ![0,1,2,3,6] + view245 G.val s ![0,1,2,3,5] := by linarith only [e12356]
    have r345 : view245 T.val s ![3,4,5] = view245 T.val s ![0,4,5] - view245 T.val s ![0,3,5] + view245 T.val s ![0,3,4] := by linarith only [e345]
    have r12346 : view245 G.val s ![1,2,3,4,6] = view245 G.val s ![0,2,3,4,6] - view245 G.val s ![0,1,3,4,6] + view245 G.val s ![0,1,2,4,6] - view245 G.val s ![0,1,2,3,6] + view245 G.val s ![0,1,2,3,4] := by linarith only [e12346]
    have r456 : view245 T.val s ![4,5,6] = view245 T.val s ![0,5,6] - view245 T.val s ![0,4,6] + view245 T.val s ![0,4,5] := by linarith only [e456]
    have r134 : view245 T.val s ![1,3,4] = view245 T.val s ![0,3,4] - view245 T.val s ![0,1,4] + view245 T.val s ![0,1,3] := by linarith only [e134]
    have r124 : view245 T.val s ![1,2,4] = view245 T.val s ![0,2,4] - view245 T.val s ![0,1,4] + view245 T.val s ![0,1,2] := by linarith only [e124]
    have r245 : view245 T.val s ![2,4,5] = view245 T.val s ![0,4,5] - view245 T.val s ![0,2,5] + view245 T.val s ![0,2,4] := by linarith only [e245]
    have r235 : view245 T.val s ![2,3,5] = view245 T.val s ![0,3,5] - view245 T.val s ![0,2,5] + view245 T.val s ![0,2,3] := by linarith only [e235]
    have r356 : view245 T.val s ![3,5,6] = view245 T.val s ![0,5,6] - view245 T.val s ![0,3,6] + view245 T.val s ![0,3,5] := by linarith only [e356]
    have r346 : view245 T.val s ![3,4,6] = view245 T.val s ![0,4,6] - view245 T.val s ![0,3,6] + view245 T.val s ![0,3,4] := by linarith only [e346]
    have r23456 : view245 G.val s ![2,3,4,5,6] = view245 G.val s ![0,3,4,5,6] - view245 G.val s ![0,2,4,5,6] + view245 G.val s ![0,2,3,5,6] - view245 G.val s ![0,2,3,4,6] + view245 G.val s ![0,2,3,4,5] := by linarith only [e23456]
    rw [r13456,r123,r12456,r234,r12356,r345,r12346,r456,r134,r124,r245,r235,r356,r346,r23456]
    ring
  exact DFunLike.congr_fun h c

end Crossing

open Polynomial
def rel245 : Ideal (Polynomial ℤ) := Ideal.span {Polynomial.X^2,2*Polynomial.X}
abbrev A245 := Polynomial ℤ ⧸ rel245
abbrev R245 := Polynomial A245
def red245 := Ideal.Quotient.mk rel245
def eps245 : A245 := red245 Polynomial.X
theorem selectedV7245Nil : eps245 * eps245 = 0 := by
  rw [eps245,← map_mul,← sq]
  exact Ideal.Quotient.eq_zero_iff_mem.mpr (Ideal.subset_span (by simp))

theorem selectedV7245Double : eps245 + eps245 = 0 := by
  rw [eps245,← map_add,← two_mul]
  exact Ideal.Quotient.eq_zero_iff_mem.mpr (Ideal.subset_span (by simp))

def small245 : Ideal (Polynomial ℤ) where
  carrier := {f | f.coeff 0 = 0 ∧ (2:ℤ) ∣ f.coeff 1}
  zero_mem' := by simp
  add_mem' := by
    intro f g a b
    exact ⟨by rw [coeff_add,a.1,b.1,zero_add],by rw [coeff_add]; exact dvd_add a.2 b.2⟩
  smul_mem' := by
    intro f g h
    change (f*g).coeff 0 = 0 ∧ (2:ℤ) ∣ (f*g).coeff 1
    constructor
    · have e : Finset.antidiagonal (0:ℕ) = {(0,0)} := by decide
      rw [coeff_mul,e,Finset.sum_singleton]; exact (congrArg (f.coeff 0 * ·) h.1).trans (mul_zero _)
    have e : Finset.antidiagonal (1:ℕ) = {(0,1),(1,0)} := by decide
    rw [coeff_mul,e,Finset.sum_insert (by decide),Finset.sum_singleton]
    simp only [h.1,mul_zero,add_zero]
    exact dvd_mul_of_dvd_right h.2 _

theorem selectedV7245Small : rel245 ≤ small245 := by
  apply Ideal.span_le.mpr
  intro x h
  rcases h with rfl|h
  · change (Polynomial.X ^ 2 : Polynomial ℤ).coeff 0 = 0 ∧ (2:ℤ) ∣ (Polynomial.X ^ 2 : Polynomial ℤ).coeff 1
    simp [coeff_X_pow]
  have e : x = 2 * Polynomial.X := h
  subst x
  change (2 * Polynomial.X : Polynomial ℤ).coeff 0 = 0 ∧ (2:ℤ) ∣ (2 * Polynomial.X : Polynomial ℤ).coeff 1
  simp [two_mul]

def free245 : ℤ →+ A245 := Int.castAddHom A245
def bit245 : ZMod 2 →+ A245 where
  toFun x := if x = 0 then 0 else eps245
  map_zero' := if_pos rfl
  map_add' x y := by
    have t : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
    rcases t x with rfl|rfl <;> rcases t y with rfl|rfl <;>
      simp [selectedV7245Double,show (1:ZMod 2) + 1 = 0 by decide]

theorem selectedV7245Bit : bit245 1 = eps245 := rfl

def pair245 : ℤ × ZMod 2 →+ A245 := free245.coprod bit245
theorem selectedV7245Pair (x : ℤ) (y : ZMod 2) :
    pair245 (x,y) = red245 (C x + C (y.val:ℤ) * Polynomial.X) := by
  have a (m : ℤ) : red245 (C m) = (m : A245) := by rw [show C m = (m : Polynomial ℤ) from map_intCast C m, map_intCast]
  change (x : A245) + bit245 y = _
  rw [map_add,map_mul,a,a]
  have t : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
  rcases t y with rfl|rfl <;> simp [selectedV7245Bit,eps245]

theorem selectedV7245PairInject : Function.Injective pair245 := by
  have ker (z : ℤ × ZMod 2) (h : pair245 z = 0) : z = 0 := by
    obtain ⟨x,y⟩ := z
    rw [selectedV7245Pair] at h
    have t := selectedV7245Small (Ideal.Quotient.eq_zero_iff_mem.mp h)
    let f := C x + C (y.val:ℤ) * Polynomial.X
    change f.coeff 0 = 0 ∧ (2:ℤ) ∣ f.coeff 1 at t
    have a : x = 0 := by simpa [f] using t.1
    have b : (2:ℤ) ∣ (y.val:ℤ) := by simpa [f] using t.2
    have d : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
    rcases d y with rfl|rfl
    · rw [a]; rfl
    · exact False.elim (by revert b; decide)
  intro x y e
  exact sub_eq_zero.mp (ker (x-y) (by rw [map_sub,e,sub_self]))

theorem selectedV7245PairSurj : Function.Surjective pair245 := by
  intro x
  obtain ⟨f,rfl⟩ := Ideal.Quotient.mk_surjective x
  change ∃ z, pair245 z = red245 f
  induction f using Polynomial.induction_on' with
  | add f g hf hg =>
    obtain ⟨a,e⟩ := hf
    obtain ⟨b,t⟩ := hg
    exact ⟨a+b,by rw [map_add,e,t,map_add]⟩
  | monomial n m =>
    rw [← C_mul_X_pow_eq_monomial,map_mul,map_pow,show red245 (C m) = (m:A245) by
      rw [show C m = (m : Polynomial ℤ) from map_intCast C m,map_intCast]]
    match n with
    | 0 =>
      refine ⟨(m,0),?_⟩
      change (m:A245) + bit245 0 = _
      rw [map_zero,add_zero,pow_zero,mul_one]
    | 1 =>
      refine ⟨m • ((0,1) : ℤ × ZMod 2),?_⟩
      have e : pair245 (0,1) = eps245 := by
        change free245 0 + bit245 1 = _
        rw [map_zero,zero_add,selectedV7245Bit]
      rw [map_zsmul,e,zsmul_eq_mul,pow_one]; rfl
    | k+2 =>
      exact ⟨0,by rw [map_zero,pow_add,pow_two,show red245 Polynomial.X = eps245 from rfl,
        selectedV7245Nil,mul_zero,mul_zero]⟩

def pairEquiv245 := AddEquiv.ofBijective pair245 ⟨selectedV7245PairInject,selectedV7245PairSurj⟩

def zeroAxis245 : ℤ →+ H245 0 :=
  ⟨⟨fun m => m • class245 0 one245,zero_zsmul _⟩,fun _ _ => add_zsmul _ _ _⟩

theorem selectedV7245Axis : Function.Bijective zeroAxis245 := by
  constructor
  · intro x y e
    change x • class245 0 one245 = y • class245 0 one245 at e
    rw [← map_zsmul,← map_zsmul,← sub_eq_zero,← map_sub,selectedV7245Bottom] at e
    have t := congrArg (fun W : coc244 0 => W.val (B₀ (down230.comp root235))) e
    change x • one245.val _ - y • one245.val _ = (0:ℤ) at t
    rw [show one245.val (B₀ (down230.comp root235)) = 1 from selectedV7231Basis _ _,
      zsmul_eq_mul,Int.cast_id,zsmul_eq_mul,Int.cast_id,mul_one,mul_one] at t
    exact sub_eq_zero.mp t
  · intro z
    obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (cobound245 0) z
    exact ⟨_,(map_zsmul (class245 0) _ one245).symm.trans
      (congrArg (class245 0) (selectedV7245Const W).symm)⟩

def low245 := (AddEquiv.ofBijective _ selectedV7245Axis).symm

theorem selectedV7245Second : Nonempty (H245 2 ≃+ ZMod 2) := by
  obtain ⟨T,L,h,e,a,g⟩ := selectedV7244Generator
  let F : coc244 2 := ⟨T,h⟩
  apply selectedV7243Two (class245 2 F)
  · rw [Ne,selectedV7245Succ,selectedV7244Exact]; exact a
  · rw [← map_add,selectedV7245Succ,selectedV7244Exact]
    exact ⟨L,fun b => (two_mul (T b)).symm.trans (e b)⟩
  intro v
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (cobound245 2) v
  obtain ⟨m,P,t⟩ := g W.val W.property
  refine ⟨m,?_⟩
  change class245 2 W = m • class245 2 F
  rw [← map_zsmul,← sub_eq_zero,← map_sub,selectedV7245Succ,selectedV7244Exact]
  refine ⟨P,fun b => ?_⟩
  change W.val b - m • T b = _
  rw [zsmul_eq_mul,Int.cast_id,t]; abel

def mid245 := selectedV7245Second.some

theorem selectedV7245Odd (k : ℕ) (x : H245 (2*k+1)) : x = 0 := by
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (cobound245 (2*k+1)) x
  exact (selectedV7245Succ W).mpr ((selectedV7244CohOdd k).elim _ _)

def coord245 : (n : ℕ) → H245 n →+ R245
  | 0 => (Polynomial.C : A245 →+* R245).toAddMonoidHom.comp (free245.comp low245.toAddMonoidHom)
  | 1 => 0
  | 2 => (Polynomial.C : A245 →+* R245).toAddMonoidHom.comp (bit245.comp mid245.toAddMonoidHom)
  | 3 => 0
  | n+4 => {
    toFun := fun x => coord245 n ((step245 n).symm x) * Polynomial.X
    map_zero' := by rw [map_zero,map_zero,zero_mul]
    map_add' := fun _ _ => by rw [map_add,map_add,add_mul] }

def code245 (W : coc244 n) := coord245 n (class245 n W)
theorem selectedV7245Code (W : coc244 n) :
    code245 (prod245 W v245) = code245 W * Polynomial.X := by
  unfold code245
  rw [selectedV7245Times,← selectedV7245Step,coord245]
  change coord245 n ((step245 n).symm (step245 n _)) * Polynomial.X = _
  rw [AddEquiv.symm_apply_apply]

theorem selectedV7245One : code245 one245 = 1 := by
  have e : low245 (class245 0 one245) = 1 := by
    apply low245.symm.injective
    rw [AddEquiv.symm_apply_apply]
    exact (one_zsmul _).symm
  change Polynomial.C (free245 (low245 (class245 0 one245))) = (1:R245)
  rw [e,show free245 1 = 1 from Int.cast_one,map_one]

theorem selectedV7245CodeV : code245 v245 = Polynomial.X := by
  have h := selectedV7245Code one245
  rw [selectedV7245One,one_mul,selectedV7245Times] at h
  exact h

theorem selectedV7245Assoc (F : coc244 n) (G : coc244 p) (H : coc244 q) :
    code245 (prod245 (prod245 F G) H) = code245 (prod245 F (prod245 G H)) := by
  have h (a b : ℕ) (u : a = b) (Y : coc244 a) (Z : coc244 b)
      (t : ∀ (m : ℕ) (s : Sim231 X₀ m) (x : ℕ → Fin (m+1)), win245 Y.val s x = win245 Z.val s x) :
      code245 Y = code245 Z := by
    subst b
    apply congrArg (fun V' : coc244 a => code245 V')
    apply Subtype.ext; apply selectedV7231Ext; intro s
    rw [← selectedV7245Id,← selectedV7245Id Z.val,t]
  apply h _ _ (Nat.add_assoc _ _ _)
  intro m s x
  change win245 (aw245 (aw245 F.val G.val) H.val) s x =
    win245 (aw245 F.val (aw245 G.val H.val)) s x
  rw [selectedV7245AW,selectedV7245AW,selectedV7245AW,selectedV7245AW,mul_assoc,
    show adv242 (n+p) x = adv242 p (adv242 n x) by funext i; simp [adv242,Nat.add_assoc]]

theorem selectedV7245Smul (m : ℤ) (F : coc244 n) :
    code245 (m • F) = m • code245 F := by rw [code245,map_zsmul,map_zsmul]; rfl

theorem selectedV7245Self (F : coc244 n) : code245 (prod245 F one245) = code245 F := by
  have e : prod245 F one245 = F := by
    apply Subtype.ext; apply selectedV7231Ext; intro s
    change aw245 F.val one245.val (B₀ s) = _
    rw [aw245,selectedV7231Basis,selectedV7245Id]
    change _ * one245.val (B₀ _) = _
    rw [show ∀ t : Sim231 X₀ 0, one245.val (B₀ t) = 1 from fun _ => selectedV7231Basis _ _,mul_one]
  rw [e]

theorem selectedV7245Unit (F : coc244 n) : code245 (prod245 one245 F) = code245 F := by
  have h (a b : ℕ) (u : a = b) (Y : coc244 a) (Z : coc244 b)
      (t : ∀ (m : ℕ) (s : Sim231 X₀ m) (x : ℕ → Fin (m+1)), win245 Y.val s x = win245 Z.val s x) :
      code245 Y = code245 Z := by
    subst b
    apply congrArg (fun V' : coc244 a => code245 V')
    apply Subtype.ext; apply selectedV7231Ext; intro s
    rw [← selectedV7245Id,← selectedV7245Id Z.val,t]
  apply h _ _ (Nat.zero_add _)
  intro m s x
  change win245 (aw245 one245.val F.val) s x = _
  rw [selectedV7245AW,show win245 one245.val s x = 1 from selectedV7231Basis _ _,one_mul,
    show adv242 0 x = x by funext i; simp [adv242]]

theorem selectedV7245Scale (m : ℤ) (F : coc244 p) (G : coc244 q) :
    prod245 (m • F) G = m • prod245 F G ∧ prod245 F (m • G) = m • prod245 F G := by
  constructor <;> apply Subtype.ext <;> apply selectedV7231Ext <;> intro s <;>
    simp only [prod245,AddSubgroup.coe_zsmul,aw245,selectedV7231Basis,win245,
      AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id] <;> ring

theorem selectedV7245TwoZero (F G : coc244 2) :
    code245 (prod245 F G) = code245 F * code245 G := by
  have a : class245 _ ((2:ℤ) • F) = 0 := by
    rw [map_zsmul,← mid245.injective.eq_iff,map_zsmul,map_zero]
    exact (show ∀ z : ZMod 2, (2:ℤ) • z = 0 by decide) _
  have b : class245 4 ((2:ℤ) • prod245 F G) = 0 := by
    rw [← (selectedV7245Scale _ F G).1,selectedV7245Left _ 0 G (a.trans (map_zero _).symm)]
    have t := (selectedV7245Scale 0 F G).1
    rw [zero_zsmul,zero_zsmul] at t
    rw [t,map_zero]
  rw [selectedV7245Succ,map_zsmul] at b
  obtain ⟨i⟩ := selectedV7244CohFour
  have e := congrArg i b
  rw [map_zsmul,zsmul_eq_mul,Int.cast_id,map_zero] at e
  have u : class245 4 (prod245 F G) = 0 := by
    rw [selectedV7245Succ]
    apply i.injective; rw [map_zero]; omega
  have t (x y : ZMod 2) : bit245 x * bit245 y = 0 := by
    have z : ∀ v : ZMod 2, v = 0 ∨ v = 1 := by decide
    rcases z x with rfl|rfl <;> rcases z y with rfl|rfl <;> simp [selectedV7245Bit,selectedV7245Nil]
  rw [code245,u,map_zero]
  change (0:R245) = Polynomial.C (bit245 (mid245 (class245 _ F))) *
    Polynomial.C (bit245 (mid245 (class245 _ G)))
  rw [← map_mul,t,map_zero]

section Local
/-- Sign-local chains as the anti-invariant subcomplex of the double cover.
The half operator in v7.244 gives integral preimages, with no averaging. -/
def localCy245 (n : ℕ) : AddSubgroup (C233 (n+1)) := (d n).ker ⊓ (sign244 true (n+1)).ker
def localBd245 (n : ℕ) :=
  ((d (n+1)).comp (sign244 false (n+2))).range.comap (localCy245 n).subtype
abbrev Local245 (n : ℕ) := localCy245 n ⧸ localBd245 n
def localMap245 (n : ℕ) : localCy245 (n+4) →+ localCy245 n where
  toFun x := ⟨cap244 (n+1) x.val,by
    have a : d (n+4) x.val = 0 := x.property.1
    have b : x.val + τ _ x.val = 0 := x.property.2
    constructor
    · change d n (cap244 _ _) = 0
      rw [selectedV7244Chain,a,map_zero]
    · change cap244 _ x.val + τ _ (cap244 _ x.val) = 0
      rw [← selectedV7244Turn,← map_add,b,map_zero]⟩
  map_zero' := Subtype.ext (map_zero _)
  map_add' _ _ := Subtype.ext (map_add _ _ _)

def localTrace245 (n : ℕ) := (QuotientAddGroup.mk' (localBd245 n)).comp (localMap245 n)

theorem selectedV7245LocalKer (n : ℕ) : (localTrace245 n).ker = localBd245 (n+4) := by
  ext x
  change (QuotientAddGroup.mk (localMap245 n x) : Local245 n) = 0 ↔ _
  rw [QuotientAddGroup.eq_zero_iff]
  constructor
  · rintro ⟨w,e⟩
    let z : E244 (n+2) := (x.val,sign244 false _ w)
    have a : closed244 (n+2) z := (selectedV7244Next z).mpr
      (Prod.ext (show d _ x.val = 0 from x.property.1) (sub_eq_zero.mpr e.symm))
    have b : cross244 true _ z = 0 :=
      Prod.ext (show norm235 _ x.val = 0 from x.property.2) (selectedV7244Zero true w)
    obtain ⟨y,t⟩ := selectedV7244Signed _ true z a b
    exact ⟨y.1,congrArg Prod.fst t⟩
  · rintro ⟨y,e⟩
    change d _ (y - τ _ y) = x.val at e
    refine ⟨cap244 (n+2) y,?_⟩
    change d _ (cap244 _ y - τ _ (cap244 _ y)) = cap244 _ x.val
    rw [← selectedV7244Turn,← map_sub,selectedV7244Chain,e]

theorem selectedV7245LocalSurj (n : ℕ) : Function.Surjective (localTrace245 n) := by
  intro c
  obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (localBd245 n) c
  let z : E244 (n+1) := (0,x.val)
  have a : closed244 (n+1) z := by
    apply (selectedV7244Next z).mpr
    refine Prod.ext (map_zero _) ?_
    change cap244 n 0 - d n x.val = 0
    rw [map_zero,show d n x.val = 0 from x.property.1,sub_self]
  have b : cross244 true _ z = 0 :=
    Prod.ext (map_zero (sign244 true (n+4))) (show norm235 _ x.val = 0 from x.property.2)
  obtain ⟨y,t⟩ := selectedV7244Signed _ true z a b
  let u : localCy245 (n+4) := ⟨sign244 false _ y.1,congrArg Prod.fst t,selectedV7244Zero true _⟩
  refine ⟨u,?_⟩
  change (QuotientAddGroup.mk' (localBd245 n)) (localMap245 n u) = _ 
  rw [← sub_eq_zero,← map_sub]
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  have l : cap244 _ u.val - d _ (sign244 false _ y.2) = x.val := congrArg Prod.snd t
  refine ⟨y.2,?_⟩
  change d _ (sign244 false _ y.2) = cap244 _ u.val - x.val
  rw [← l]; abel

def localPeriod245 (n : ℕ) : Local245 (n+4) ≃+ Local245 n := by
  unfold Local245
  rw [← selectedV7245LocalKer]
  exact QuotientAddGroup.quotientKerEquivOfSurjective _ (selectedV7245LocalSurj n)

theorem selectedV7245Local (n : ℕ) : Nonempty (Local245 (n+4) ≃+ Local245 n) :=
  ⟨localPeriod245 n⟩
end Local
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
#print axioms selectedV7245Basis
#print axioms selectedV7245Const
#print axioms selectedV7245V
#print axioms selectedV7245Times
#print axioms selectedV7245Ker
#print axioms selectedV7245Surj
#print axioms selectedV7245Step
#print axioms selectedV7245View
#print axioms selectedV7245Full
#print axioms selectedV7245Delta2
#print axioms selectedV7245Delta4
#print axioms selectedV7245Delta5
#print axioms selectedV7245Bridge
#print axioms selectedV7245Block24
#print axioms selectedV7245Block42
#print axioms selectedV7245Block22
#print axioms selectedV7245Exchange
#print axioms selectedV7245Nil
#print axioms selectedV7245Double
#print axioms selectedV7245Small
#print axioms selectedV7245Bit
#print axioms selectedV7245Pair
#print axioms selectedV7245PairInject
#print axioms selectedV7245PairSurj
#print axioms selectedV7245Axis
#print axioms selectedV7245Second
#print axioms selectedV7245Odd
#print axioms selectedV7245Code
#print axioms selectedV7245One
#print axioms selectedV7245CodeV
#print axioms selectedV7245Assoc
#print axioms selectedV7245Smul
#print axioms selectedV7245Self
#print axioms selectedV7245Unit
#print axioms selectedV7245Scale
#print axioms selectedV7245TwoZero
#print axioms selectedV7245LocalKer
#print axioms selectedV7245LocalSurj
#print axioms selectedV7245Local
end
end KUOS.Architecture.QiC60KanV7245
