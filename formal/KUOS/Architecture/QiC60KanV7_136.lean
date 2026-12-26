import KUOS.Architecture.QiC60KanV7_135
import Mathlib.Analysis.SpecialFunctions.Complex.Circle

/-! Lifted integral triangles, barycentric transition functions and the clutching path.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "p₀" => selectedV7128Parity
local notation "e₀" => HomotopyGroup.pi1MulEquivFundamentalGroup
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere


local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

def selectedV7136Color (q : D₆ n) (b : Bool) (i : Fin (n+1)) :=
  xor b (selectedV7129Color q i)

local notation "c₆" => selectedV7136Color

theorem selectedV7136Step (q : D₆ n) (b : Bool) (i j : Fin (n+1)) (h : i ≤ j) :
    c₆ q b j = xor (c₆ q b i) (selectedV7120Parity (q.val.1 i j)) := by
  have e : selectedV7129Color q j =
      xor (selectedV7129Color q i) (selectedV7120Parity (q.val.1 i j)) :=
    selectedV7123LoopProduct _ _ _ _ (q.property.2.2.1 0 i j (Fin.zero_le _) h)
  unfold selectedV7136Color
  rw [e,Bool.xor_assoc]

theorem selectedV7136Change (f : Fin (m+1) →o Fin (n+1)) (q : D₆ n) (b : Bool) :
    c₆ (P₆ f q) (c₆ q b (f 0)) = (c₆ q b) ∘ f := by
  funext j
  exact (selectedV7136Step q b (f 0) (f j) (f.monotone (Fin.zero_le _))).symm

theorem selectedV7136Over (q : D₆ n) (b : Bool) (x : S₆ n) :
    selectedV7129Proj (selectedV7129Vector (c₆ q b) x) =
      selectedV7131Real (selectedV7133Cell q x) := by
  have e := congrArg (fun a : N₆ ⟶ TopCat.toSSet.obj Y₆ =>
    TopCat.toSSetObjEquiv Y₆ (op ⦋n⦌) (a.app _ q) x) selectedV7129Unit
  refine Eq.trans ?_ e.symm
  apply Subtype.ext
  funext i j
  change selectedV7129Signal (c₆ q b) x.val i * selectedV7129Signal (c₆ q b) x.val j =
    selectedV7129Signal (selectedV7129Color q) x.val i *
      selectedV7129Signal (selectedV7129Color q) x.val j
  unfold selectedV7136Color
  rw [selectedV7129Flip,selectedV7129Flip,mul_mul_mul_comm]
  rw [show selectedV7129Sign b * selectedV7129Sign b = 1 by
    cases b <;> norm_num [selectedV7129Sign],one_mul]

def selectedV7136Lift (q : D₆ n) (b : Bool) : C(S₆ n,B₆) :=
  ⟨fun x => ⟨(selectedV7133Cell q x,selectedV7129Vector (c₆ q b) x),selectedV7136Over q b x⟩,
    Continuous.subtype_mk ((selectedV7133Cell q).continuous.prodMk
      (selectedV7129Vector (c₆ q b)).continuous) _⟩

theorem selectedV7136LiftMap (f : Fin (m+1) →o Fin (n+1)) (q : D₆ n) (b : Bool) (x : S₆ m) :
    selectedV7136Lift (P₆ f q) (c₆ q b (f 0)) x = selectedV7136Lift q b (M₆ f x) := by
  refine Subtype.ext (Prod.ext (selectedV7133Natural f q x) (Subtype.ext ?_))
  funext t
  change selectedV7129Signal (c₆ (P₆ f q) (c₆ q b (f 0))) x.val t =
    selectedV7129Signal (c₆ q b) (M₆ f x).val t
  rw [selectedV7136Change,selectedV7129Push f f.monotone]

def selectedV7136Read (b : Bool) (a : ℤ × ℤ) : ℤ := if b then a.1 else a.2

theorem selectedV7136Add (b : Bool) (a d : ℤ × ℤ) :
    selectedV7136Read b (a+d) = selectedV7136Read b a + selectedV7136Read b d := by
  cases b <;> rfl

theorem selectedV7136Act (b : Bool) (g : ℤ) (a : ℤ × ℤ) :
    selectedV7136Read b (selectedV7120Act g a) =
      selectedV7136Read (xor b (selectedV7120Parity g)) a := by
  by_cases e : g % 2 = 0 <;> cases b <;>
    simp [selectedV7136Read,selectedV7120Act,selectedV7120Parity,e]

def selectedV7136Face (q : D₆ n) (b : Bool) (i j k : Fin (n+1)) : ℤ :=
  selectedV7136Read (c₆ q b i) (q.val.2 i j k)

local notation "K₆" => selectedV7136Face

theorem selectedV7136Natural (f : Fin (m+1) →o Fin (n+1)) (q : D₆ n) (b : Bool)
    (i j k : Fin (m+1)) :
    K₆ (P₆ f q) (c₆ q b (f 0)) i j k = K₆ q b (f i) (f j) (f k) := by
  unfold selectedV7136Face
  exact congrArg (fun b => selectedV7136Read b (q.val.2 (f i) (f j) (f k)))
    (congrFun (selectedV7136Change f q b) i)

theorem selectedV7136Thin (q : D₆ n) (b : Bool) (i j k : Fin (n+1))
    (h : j ≤ i ∨ k ≤ j) : K₆ q b i j k = 0 := by
  unfold selectedV7136Face
  rw [q.property.2.1 i j k h]
  cases c₆ q b i <;> rfl

theorem selectedV7136Cocycle (q : D₆ n) (b : Bool) (i j k l : Fin (n+1))
    (u : i ≤ j) (v : j ≤ k) (w : k ≤ l) :
    K₆ q b i j k + K₆ q b i k l = K₆ q b j k l + K₆ q b i j l := by
  have e := q.property.2.2.2 i j k l u v w
  unfold SelectedV7120Tetra at e
  have r := congrArg (selectedV7136Read (c₆ q b i)) e
  rw [selectedV7136Add,selectedV7136Add,selectedV7136Act,← selectedV7136Step q b i j u] at r
  exact r

theorem selectedV7136Sphere (z : ℤ) (b : Bool) :
    K₆ (selectedV7120Sphere z) b 0 1 2 = if b then -z else z := by
  cases b <;> rfl

/-- No integer edge potential on the lifted nerve can realize this defect.
All three edges of every standard sphere have the very same label. -/
theorem selectedV7136Obstruction :
    ¬ ∃ d : Bool → ℤ → ℤ, ∀ (q : D₆ 2) (b : Bool),
      K₆ q b 0 1 2 = d b (q.val.1 0 1) + d (c₆ q b 1) (q.val.1 1 2) - d b (q.val.1 0 2) := by
  rintro ⟨d,h⟩
  have e : (0 : ℤ) = d false 0 + d false 0 - d false 0 := h (selectedV7120Sphere 0) false
  have t : (1 : ℤ) = d false 0 + d false 0 - d false 0 := h (selectedV7120Sphere 1) false
  omega

/-- Insertion in the three ordered slots. Repeated indices contribute zero. -/
def selectedV7136Insert (q : D₆ n) (b : Bool) (i j l : Fin (n+1)) : ℤ :=
  K₆ q b l i j - K₆ q b i l j + K₆ q b i j l

local notation "J₆" => selectedV7136Insert

theorem selectedV7136Identity (q : D₆ n) (b : Bool) (i j k l : Fin (n+1))
    (u : i ≤ j) (v : j ≤ k) :
    J₆ q b i j l + J₆ q b j k l - J₆ q b i k l = K₆ q b i j k := by
  unfold selectedV7136Insert
  have z (a d e : Fin (n+1)) (h : d ≤ a ∨ e ≤ d) := selectedV7136Thin q b a d e h
  rcases le_total l i with h | h
  · have t := selectedV7136Cocycle q b l i j k h u v
    rw [z i l j (by omega),z i j l (by omega),z j l k (by omega),z j k l (by omega),
      z i l k (by omega),z i k l (by omega)]
    omega
  rcases le_total l j with r | r
  · have t := selectedV7136Cocycle q b i l j k h r v
    rw [z l i j (by omega),z i j l (by omega),z j l k (by omega),z j k l (by omega),
      z l i k (by omega),z i k l (by omega)]
    omega
  rcases le_total l k with s | s
  · have t := selectedV7136Cocycle q b i j l k u r s
    rw [z l i j (by omega),z i l j (by omega),z l j k (by omega),z j k l (by omega),
      z l i k (by omega),z i k l (by omega)]
    omega
  · have t := selectedV7136Cocycle q b i j k l u v s
    rw [z l i j (by omega),z i l j (by omega),z l j k (by omega),z j l k (by omega),
      z l i k (by omega),z i l k (by omega)]
    omega

def selectedV7136Phase (q : D₆ n) (b : Bool) (i j : Fin (n+1)) : C(S₆ n,ℝ) where
  toFun x := ∑ l, x.val l * (J₆ q b i j l : ℝ)
  continuous_toFun := by
    apply continuous_finset_sum
    intro l _
    exact ((continuous_apply l).comp continuous_subtype_val).mul continuous_const

local notation "T₆" => selectedV7136Phase

theorem selectedV7136Pull (f : Fin (m+1) →o Fin (n+1)) (q : D₆ n) (b : Bool)
    (i j : Fin (m+1)) (x : S₆ m) :
    T₆ (P₆ f q) (c₆ q b (f 0)) i j x = T₆ q b (f i) (f j) (M₆ f x) := by
  refine Eq.trans ?_ (selectedV7129Sum f x (fun l => (J₆ q b (f i) (f j) l : ℝ))).symm
  change (∑ l, x.val l * (J₆ (P₆ f q) (c₆ q b (f 0)) i j l : ℝ)) = _
  apply Finset.sum_congr rfl
  intro l _
  simp only [selectedV7136Insert,selectedV7136Natural]

theorem selectedV7136Defect (q : D₆ n) (b : Bool) (i j k : Fin (n+1))
    (u : i ≤ j) (v : j ≤ k) (x : S₆ n) :
    T₆ q b i j x + T₆ q b j k x - T₆ q b i k x = (K₆ q b i j k : ℝ) := by
  have e : ∑ l, x.val l = 1 := x.property.2
  simp only [selectedV7136Phase,ContinuousMap.coe_mk,← Finset.sum_add_distrib,
    ← Finset.sum_sub_distrib]
  refine Eq.trans ?_ (show (∑ l, x.val l * (K₆ q b i j k : ℝ)) = _ by
    rw [← Finset.sum_mul,e,one_mul])
  apply Finset.sum_congr rfl
  intro l _
  rw [← mul_add,← mul_sub,← Int.cast_add,← Int.cast_sub,selectedV7136Identity q b i j k l u v]

def selectedV7136Transition (q : D₆ n) (b : Bool) (i j : Fin (n+1)) : C(S₆ n,A₁) :=
  ⟨fun x => π₃ (T₆ q b i j x),
    (AddCircle.isCoveringMap_coe (1 : ℝ)).continuous.comp (T₆ q b i j).continuous⟩

local notation "U₆" => selectedV7136Transition

theorem selectedV7136Compose (q : D₆ n) (b : Bool) (i j k : Fin (n+1))
    (u : i ≤ j) (v : j ≤ k) (x : S₆ n) :
    U₆ q b i j x + U₆ q b j k x = U₆ q b i k x := by
  change π₃ (T₆ q b i j x) + π₃ (T₆ q b j k x) = π₃ (T₆ q b i k x)
  rw [← sub_eq_zero,← AddCircle.coe_add,← AddCircle.coe_sub,
    selectedV7136Defect q b i j k u v,selectedV7131Zero]

theorem selectedV7136Trace (z : ℤ) (x : S₆ 2) :
    T₆ (selectedV7120Sphere z) false 0 1 x = x.val 2 * (z : ℝ) := by
  let q := selectedV7120Sphere z
  have h₀ : J₆ q false 0 1 0 = 0 := by
    unfold selectedV7136Insert
    rw [selectedV7136Thin q false 0 0 1 (by decide),
      selectedV7136Thin q false 0 1 0 (by decide)]
    omega
  have h₁ : J₆ q false 0 1 1 = 0 := by
    unfold selectedV7136Insert
    rw [selectedV7136Thin q false 1 0 1 (by decide),
      selectedV7136Thin q false 0 1 1 (by decide)]
    omega
  have h₂ : J₆ q false 0 1 2 = z := by
    unfold selectedV7136Insert
    rw [selectedV7136Thin q false 2 0 1 (by decide),
      selectedV7136Thin q false 0 2 1 (by decide)]
    change 0 - 0 + z = z
    omega
  change (∑ l : Fin 3, x.val l * (J₆ q false 0 1 l : ℝ)) = _
  rw [Fin.sum_univ_three,h₀,h₁,h₂,Int.cast_zero,mul_zero,mul_zero,zero_add,zero_add]

def selectedV7136Edge : Path (V₆ (1 : Fin 3) : S₆ 2) (V₆ 2) :=
  selectedV7133Line _ _

theorem selectedV7136Coordinate (t : I) :
    (selectedV7136Edge t).val 2 = t.val := by
  change (1 - t.val) * (V₆ (1 : Fin 3) : S₆ 2).val 2 +
    t.val * (V₆ (2 : Fin 3) : S₆ 2).val 2 = t.val
  simp

def selectedV7136Clutch (z : ℤ) : C(I,A₁) :=
  (U₆ (selectedV7120Sphere z) false 0 1).comp selectedV7136Edge.toContinuousMap

local notation "W₆" => selectedV7136Clutch

theorem selectedV7136Degree (z : ℤ) (t : I) : W₆ z t = π₃ (t.val * (z : ℝ)) := by
  change π₃ (T₆ (selectedV7120Sphere z) false 0 1 (selectedV7136Edge t)) = _
  rw [selectedV7136Trace,selectedV7136Coordinate]

theorem selectedV7136Endpoints (z : ℤ) : W₆ z 0 = 0 ∧ W₆ z 1 = 0 := by
  rw [selectedV7136Degree,selectedV7136Degree,show (0 : I).val = 0 from rfl,show (1 : I).val = 1 from rfl,
    zero_mul,one_mul,AddCircle.coe_zero,selectedV7131Zero]
  exact ⟨rfl,rfl⟩

theorem selectedV7136Unique (z : ℤ) (p : C(I,ℝ)) (s : p 0 = 0)
    (l : ∀ t, π₃ (p t) = W₆ z t) : p 1 = (z : ℝ) := by
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  have h : W₆ z 0 = π₃ 0 := (selectedV7136Endpoints z).1.trans (AddCircle.coe_zero _).symm
  let a : C(I,ℝ) := ⟨fun t => t.val * (z : ℝ),continuous_subtype_val.mul continuous_const⟩
  have e : p = c.liftPath (W₆ z) 0 h := (c.eq_liftPath_iff' h).mpr ⟨funext l,s⟩
  have d : a = c.liftPath (W₆ z) 0 h := (c.eq_liftPath_iff' h).mpr
    ⟨funext (fun t => (selectedV7136Degree z t).symm),zero_mul _⟩
  rw [e,← d]
  exact one_mul _

def selectedV7136X {Z : Type} [TopologicalSpace Z] (F : C(Z,A₁)) : C(Z,ℝ) :=
  ⟨fun p => (AddCircle.toCircle (F p) : ℂ).re,by fun_prop⟩

def selectedV7136Y {Z : Type} [TopologicalSpace Z] (F : C(Z,A₁)) : C(Z,ℝ) :=
  ⟨fun p => (AddCircle.toCircle (F p) : ℂ).im,by fun_prop⟩

theorem selectedV7136Avoid {Z : Type} [TopologicalSpace Z] (F : C(Z,A₁)) (p : Z)
    (hy : selectedV7136Y F p = 0) : selectedV7136X F p ≠ 0 := by
  intro hx
  exact Circle.coe_ne_zero (AddCircle.toCircle (F p)) (Complex.ext hx hy)

theorem selectedV7136Pair (t : I) :
    selectedV7136X (W₆ 1) t = Real.cos (2 * Real.pi * t.val) ∧
    selectedV7136Y (W₆ 1) t = Real.sin (2 * Real.pi * t.val) := by
  change (AddCircle.toCircle (W₆ 1 t) : ℂ).re = _ ∧ (AddCircle.toCircle (W₆ 1 t) : ℂ).im = _
  rw [selectedV7136Degree,Int.cast_one,mul_one,AddCircle.toCircle_apply_mk,div_one,
    Circle.coe_exp,Complex.exp_mul_I,← Complex.ofReal_cos,← Complex.ofReal_sin]
  constructor
  · rw [Complex.add_re,Complex.mul_I_re,Complex.ofReal_re,Complex.ofReal_im,neg_zero,add_zero]
  · rw [Complex.add_im,Complex.mul_I_im,Complex.ofReal_re,Complex.ofReal_im,zero_add]

def selectedV7136Half : I := ⟨1/2,by constructor <;> norm_num⟩

theorem selectedV7136Cross :
    0 < selectedV7136X (W₆ 1) 0 ∧ selectedV7136X (W₆ 1) selectedV7136Half < 0 ∧
    (∀ t ≤ selectedV7136Half, 0 ≤ selectedV7136Y (W₆ 1) t) ∧
    (∀ t ≥ selectedV7136Half, selectedV7136Y (W₆ 1) t ≤ 0) := by
  have mid : 2 * Real.pi * selectedV7136Half.val = Real.pi := by
    change 2 * Real.pi * (1/2) = Real.pi
    ring
  refine ⟨?_,?_,?_,?_⟩
  · rw [(selectedV7136Pair 0).1,show (0 : I).val = 0 from rfl,mul_zero,Real.cos_zero]
    exact zero_lt_one
  · rw [(selectedV7136Pair _).1,mid,Real.cos_pi]
    norm_num
  · intro t ht
    rw [(selectedV7136Pair _).2]
    exact Real.sin_nonneg_of_nonneg_of_le_pi
      (mul_nonneg (by positivity) t.property.1)
      ((mul_le_mul_of_nonneg_left (show t.val ≤ selectedV7136Half.val from ht)
        (by positivity : 0 ≤ 2 * Real.pi)).trans_eq mid)
  · intro t ht
    have a := mul_le_mul_of_nonneg_left (show selectedV7136Half.val ≤ t.val from ht)
      (by positivity : 0 ≤ 2 * Real.pi)
    rw [mid] at a
    have d := mul_le_mul_of_nonneg_left t.property.2 (by positivity : 0 ≤ 2 * Real.pi)
    rw [mul_one] at d
    rw [(selectedV7136Pair _).2,← neg_nonneg,← Real.sin_two_pi_sub]
    exact Real.sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith)

section Extension
variable (F : C(L₀,A₁)) (extn : ∀ t, F (w₀ 1 t) = W₆ 1 t)
local notation "C₆" => selectedV7131IntegerCover F
def selectedV7136Time : C(I,ℝ) := ⟨fun t => t.val,continuous_subtype_val⟩
local notation "R₆" => selectedV7136Time

include extn in
theorem selectedV7136Restriction : F z₀ = 0 ∧ ∀ t, π₃ (R₆ t) = F (w₀ 1 t) := by
  have e := extn 0
  rw [Path.source] at e
  refine ⟨e.trans (selectedV7136Endpoints 1).1,fun t => ?_⟩
  change π₃ t.val = _
  rw [extn,selectedV7136Degree,Int.cast_one,mul_one]

include extn in
theorem selectedV7136Infinite :
    selectedV7130Period = 0 ∧ ¬ ∃ B : C(L₀,ℝ), ∀ p, π₃ (B p) = F p := by
  obtain ⟨h,l⟩ := selectedV7136Restriction F extn
  have t : R₆ 1 = ((1 : ℤ) : ℝ) := by change (1 : ℝ) = _; rw [Int.cast_one]
  refine ⟨selectedV7131Infinite F h R₆ rfl t l one_ne_zero,?_⟩
  rintro ⟨B,hB⟩
  exact one_ne_zero (selectedV7132NoLift F h R₆ 1 rfl t l B hB)

include extn in
theorem selectedV7136Kernel (h : F z₀ = 0) :
    (∀ y, selectedV7135Index F h y = 0 → y = 0) ↔
      SelectedV7131Null (selectedV7131Labels F h 0).val := by
  have l := (selectedV7136Restriction F extn).2
  have t : R₆ 1 = ((1 : ℤ) : ℝ) := by change (1 : ℝ) = _; rw [Int.cast_one]
  have d := selectedV7135Unit F h R₆ rfl rfl l
  rw [← selectedV7135Complete _ d]
  have c := selectedV7132Criterion F h R₆ rfl t l one_ne_zero
  constructor
  · exact fun u => (c.mp u.2).1
  · intro u
    exact ⟨selectedV7130Kernel.mpr (selectedV7136Infinite F extn).1,
      c.mpr ⟨u,fun _ => one_dvd _⟩⟩

end Extension

/-- The clutching paths already classify the simplicial sphere labels. -/
def selectedV7136Loop (z : ℤ) : Path (0 : A₁) 0 where
  toFun := W₆ z
  continuous_toFun := (W₆ z).continuous
  source' := (selectedV7136Endpoints z).1
  target' := (selectedV7136Endpoints z).2

local notation "Q₆" => Path.Homotopic.Quotient.mk
local notation "L₆" => selectedV7136Loop
local notation "A₆" => (AddCircle.isCoveringMap_coe (1 : ℝ))

def selectedV7136Origin : ↥(π₃ ⁻¹' {(0 : A₁)}) := ⟨0,AddCircle.coe_zero _⟩

theorem selectedV7136Transport (z : ℤ) :
    ((A₆).monodromy (Q₆ (L₆ z)) selectedV7136Origin).val = (z : ℝ) := by
  let p : C(I,ℝ) := ⟨fun t => t.val * (z : ℝ),continuous_subtype_val.mul continuous_const⟩
  exact (selectedV7131End A₆ (L₆ z) p (fun t => (selectedV7136Degree z t).symm)
    selectedV7136Origin (zero_mul _)).trans (one_mul _)

theorem selectedV7136Classify (z d : ℤ) :
    (L₆ z).Homotopic (L₆ d) ↔ z = d := by
  constructor
  · intro e
    have t := selectedV7136Transport z
    rw [Path.Homotopic.Quotient.eq.mpr e,selectedV7136Transport] at t
    exact_mod_cast t.symm
  · rintro rfl
    exact Path.Homotopic.refl _

theorem selectedV7136Relative (z d : ℤ) :
    (L₆ z).Homotopic (L₆ d) ↔ Nonempty
      (SSet.PtSimplex.RelStruct (selectedV7124Sphere z) (selectedV7124Sphere d) 2) := by
  rw [selectedV7136Classify,selectedV7124Rel]

theorem selectedV7136Criterion :
    selectedV7130Period = 0 ↔
      ∀ z d : ℤ, (w₀ z).Homotopic (w₀ d) → (L₆ z).Homotopic (L₆ d) := by
  constructor
  · intro h z d e
    rw [selectedV7130RelPeriod,h,Nat.cast_zero,Int.emod_zero,Int.emod_zero] at e
    exact (selectedV7136Classify z d).mpr e
  · intro h
    apply selectedV7130Kernel.mp
    intro z d e
    apply (selectedV7136Classify z d).mp
    apply h
    rw [selectedV7130RelPeriod,← selectedV7130Residue]
    exact e

#print axioms selectedV7136Color
#print axioms selectedV7136Step
#print axioms selectedV7136Change
#print axioms selectedV7136Over
#print axioms selectedV7136Lift
#print axioms selectedV7136LiftMap
#print axioms selectedV7136Read
#print axioms selectedV7136Add
#print axioms selectedV7136Act
#print axioms selectedV7136Face
#print axioms selectedV7136Natural
#print axioms selectedV7136Thin
#print axioms selectedV7136Cocycle
#print axioms selectedV7136Sphere
#print axioms selectedV7136Obstruction
#print axioms selectedV7136Insert
#print axioms selectedV7136Identity
#print axioms selectedV7136Phase
#print axioms selectedV7136Pull
#print axioms selectedV7136Defect
#print axioms selectedV7136Transition
#print axioms selectedV7136Compose
#print axioms selectedV7136Trace
#print axioms selectedV7136Edge
#print axioms selectedV7136Coordinate
#print axioms selectedV7136Clutch
#print axioms selectedV7136Degree
#print axioms selectedV7136Endpoints
#print axioms selectedV7136Unique
#print axioms selectedV7136X
#print axioms selectedV7136Y
#print axioms selectedV7136Avoid
#print axioms selectedV7136Pair
#print axioms selectedV7136Half
#print axioms selectedV7136Cross
#print axioms selectedV7136Time
#print axioms selectedV7136Restriction
#print axioms selectedV7136Infinite
#print axioms selectedV7136Kernel
#print axioms selectedV7136Loop
#print axioms selectedV7136Origin
#print axioms selectedV7136Transport
#print axioms selectedV7136Classify
#print axioms selectedV7136Relative
#print axioms selectedV7136Criterion
end
end KUOS.Architecture.QiC60KanV7136
