import KUOS.Architecture.QiC60KanV7_134

/-! Real observations, oriented crossings and the winding kernel.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7135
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

section Winding
variable (F : C(L₀,A₁)) (h : F z₀ = 0)
local notation "C₂" => (selectedV7131IntegerCover F)
local notation "E₂" => (selectedV7131Labels F h)
local notation "W₂" => selectedV7130Winding C₂ E₂
local notation "T₂" => selectedV7130Travel C₂

/-- All classes, including those outside the known spherical image, act by translations. -/
theorem selectedV7135Action (y : G₀) (j : ℤ) :
    T₂ y (E₂ j) = E₂ (j + W₂ y) := by
  obtain ⟨γ,e⟩ := selectedV7130Onto (s₀ y.toMul)
  obtain ⟨b,k,s,t,l⟩ := selectedV7131LiftPhase F h γ
  have u (i : ℤ) : T₂ y (E₂ i) = E₂ (i+k) := by
    unfold selectedV7130Travel
    have he : (s₀ y.toMul)⁻¹ = FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk γ) := by
      exact (congrArg Inv.inv e.symm).trans (inv_inv _)
    rw [he]
    exact selectedV7131Shift F h γ b k s t l i
  rw [selectedV7130Winding,u,u,zero_add,Equiv.symm_apply_apply]

def selectedV7135Index : G₀ →+ ℤ where
  toFun := W₂
  map_zero' := by rw [selectedV7130Winding,selectedV7130Stationary,Equiv.symm_apply_apply]
  map_add' y v := by
    change W₂ (y+v) = W₂ y + W₂ v
    rw [selectedV7130Winding,selectedV7130Move,selectedV7135Action F h y 0,selectedV7135Action F h v,
      Equiv.symm_apply_apply,zero_add]


local notation "D₂" => selectedV7135Index F h

theorem selectedV7135Kernel (y : G₀) :
    D₂ y = 0 ↔ T₂ y (E₂ 0) = E₂ 0 := by
  rw [selectedV7135Action,zero_add,(E₂).injective.eq_iff]
  rfl

theorem selectedV7135Scale (n : ℤ) :
    D₂ (a₀ n) = n * D₂ (a₀ 1) := by
  rw [selectedV7130Multiple,map_zsmul,zsmul_eq_mul,Int.cast_id]

theorem selectedV7135Unit (b : C(I,ℝ)) (s : b 0 = 0) (t : b 1 = 1)
    (l : ∀ u, π₃ (b u) = F (w₀ 1 u)) : D₂ (a₀ 1) = 1 :=
  selectedV7130Detect C₂ E₂ (selectedV7131Unit F h b s l t) 1

end Winding

section Split
variable (D : G₀ →+ ℤ) (unit : D (a₀ 1) = 1)

include unit in
theorem selectedV7135Retract (n : ℤ) : D (a₀ n) = n := by
  rw [selectedV7130Multiple,map_zsmul,unit,zsmul_eq_mul,Int.cast_id,mul_one]

include unit in
theorem selectedV7135Decompose (y : G₀) :
    ∃! p : ℤ × D.ker, a₀ p.1 + p.2.val = y := by
  have rem : y - a₀ (D y) ∈ D.ker := by
    change D (y - a₀ (D y)) = 0
    rw [map_sub,selectedV7135Retract D unit,sub_self]
  refine ⟨(D y,⟨_,rem⟩),by change a₀ (D y) + (y - a₀ (D y)) = y; rw [add_comm,sub_add_cancel],?_⟩
  rintro ⟨n,v⟩ e
  change a₀ n + v.val = y at e
  have hv : D v.val = 0 := v.property
  have hn : n = D y := by rw [← e,map_add,selectedV7135Retract D unit,hv,add_zero]
  refine Prod.ext hn (Subtype.ext ?_)
  change v.val = y - a₀ (D y)
  rw [← hn,← e,add_sub_cancel_left]

include unit in
theorem selectedV7135Complete :
    Function.Bijective a₀ ↔ ∀ y, D y = 0 → y = 0 := by
  constructor
  · rintro ⟨_,onto⟩ y hy
    obtain ⟨n,rfl⟩ := onto y
    rw [selectedV7135Retract D unit] at hy
    rw [hy,map_zero]
  · intro k
    refine ⟨Function.LeftInverse.injective (show Function.LeftInverse D a₀ from
      selectedV7135Retract D unit),fun y => ⟨D y,?_⟩⟩
    apply sub_eq_zero.mp
    apply k
    rw [map_sub,selectedV7135Retract D unit,sub_self]

end Split

section Crossing
variable (x y : C(L₀,ℝ)) (avoid : ∀ p, y p = 0 → x p ≠ 0)

def selectedV7135Height (p : L₀) : ℝ := max (-x p) 0 / (|x p| + |y p|)
local notation "H₅" => selectedV7135Height x y

include avoid in
theorem selectedV7135Continuous : Continuous (selectedV7135Height x y) := by
  refine (x.continuous.neg.max continuous_const).div (x.continuous.abs.add y.continuous.abs) ?_
  intro p
  by_cases hy : y p = 0
  · exact ne_of_gt (add_pos_of_pos_of_nonneg (abs_pos.mpr (avoid p hy)) (abs_nonneg _))
  · exact ne_of_gt (add_pos_of_nonneg_of_pos (abs_nonneg _) (abs_pos.mpr hy))

theorem selectedV7135Positive (p : L₀) (hx : 0 < x p) : H₅ p = 0 := by
  rw [selectedV7135Height,max_eq_right (neg_nonpos.mpr hx.le),zero_div]

theorem selectedV7135Negative (p : L₀) (hx : x p < 0) (hy : y p = 0) : H₅ p = 1 := by
  rw [selectedV7135Height,hy,abs_zero,add_zero,abs_of_neg hx,
    max_eq_left (neg_nonneg.mpr hx.le),div_self (neg_ne_zero.mpr hx.ne)]

theorem selectedV7135One : π₃ 1 = 0 := by
  simpa only [Int.cast_one] using selectedV7131Zero 1

include avoid in
theorem selectedV7135Seam (p : L₀) (hy : y p = 0) : π₃ (H₅ p) = 0 := by
  rcases lt_or_gt_of_ne (avoid p hy) with hx | hx
  · rw [selectedV7135Negative x y p hx hy,selectedV7135One]
  · rw [selectedV7135Positive x y p hx,AddCircle.coe_zero]

def selectedV7135Circle (a : ∀ p, y p = 0 → x p ≠ 0) : C(L₀,A₁) where
  toFun p := if 0 ≤ y p then π₃ (H₅ p) else 0
  continuous_toFun := by
    have cc := (AddCircle.isCoveringMap_coe (1 : ℝ)).continuous
    exact (cc.comp (selectedV7135Continuous x y a)).if_le continuous_const
      continuous_const y.continuous (fun p e => selectedV7135Seam x y a p e.symm)

local notation "F₅" => selectedV7135Circle x y avoid

theorem selectedV7135Bottom (p : L₀) (hy : y p ≤ 0) : F₅ p = 0 := by
  change (if 0 ≤ y p then π₃ (H₅ p) else 0) = 0
  split
  · next h => exact selectedV7135Seam x y avoid p (le_antisymm hy h)
  · rfl

variable (r : I) (hr : r < 1) (base : 0 < x z₀) (tip : x (w₀ 1 r) < 0)
  (up : ∀ t ≤ r, 0 ≤ y (w₀ 1 t)) (down : ∀ t ≥ r, y (w₀ 1 t) ≤ 0)

include hr base tip up down in
theorem selectedV7135Cross :
    F₅ z₀ = 0 ∧ ∃ b : C(I,ℝ), b 0 = 0 ∧ b 1 = 1 ∧ ∀ t, π₃ (b t) = F₅ (w₀ 1 t) := by
  have top : H₅ (w₀ 1 r) = 1 := selectedV7135Negative x y _ tip
    (le_antisymm (down r le_rfl) (up r le_rfl))
  have last := down 1 hr.le
  rw [Path.target] at last
  let b : C(I,ℝ) := ⟨fun t => if t ≤ r then H₅ (w₀ 1 t) else 1,
    ((selectedV7135Continuous x y avoid).comp (w₀ 1).continuous).if_le
      continuous_const continuous_id continuous_const (by intro t e; change t = r at e; subst t; exact top)⟩
  refine ⟨selectedV7135Bottom x y avoid _ last,b,?_,?_,?_⟩
  · change (if (0 : I) ≤ r then H₅ (w₀ 1 0) else 1) = 0
    rw [if_pos (show (0 : I) ≤ r from unitInterval.nonneg'),Path.source,
      selectedV7135Positive x y _ base]
  · exact if_neg (not_le.mpr hr)
  · intro t
    change π₃ (if t ≤ r then H₅ (w₀ 1 t) else 1) = _
    by_cases ht : t ≤ r
    · rw [if_pos ht]
      change _ = (if 0 ≤ y (w₀ 1 t) then π₃ (H₅ (w₀ 1 t)) else 0)
      rw [if_pos (up t ht)]
    · rw [if_neg ht,selectedV7135One,selectedV7135Bottom x y avoid _ (down t (le_of_not_ge ht))]

include hr base tip up down in
theorem selectedV7135Result :
    selectedV7130Period = 0 ∧
    (¬ ∃ B : C(L₀,ℝ), ∀ p, π₃ (B p) = F₅ p) ∧
    (∀ n m : ℤ, (w₀ n).Homotopic (w₀ m) ↔ n = m) ∧
    ∃ D : G₀ →+ ℤ, D (a₀ 1) = 1 ∧
      (∀ y, ∃! p : ℤ × D.ker, a₀ p.1 + p.2.val = y) ∧
      (Function.Bijective a₀ ↔ ∀ y, D y = 0 → y = 0) := by
  obtain ⟨h,b,s,t,l⟩ := selectedV7135Cross x y avoid r hr base tip up down
  have endpt : b 1 = ((1 : ℤ) : ℝ) := by rw [t,Int.cast_one]
  have d := selectedV7135Unit F₅ h b s t l
  refine ⟨selectedV7131Infinite F₅ h b s endpt l one_ne_zero,?_,
    selectedV7130Relative _ _ (selectedV7131Unit F₅ h b s l t),
    selectedV7135Index F₅ h,d,selectedV7135Decompose _ d,selectedV7135Complete _ d⟩
  rintro ⟨B,hB⟩
  exact one_ne_zero (selectedV7132NoLift F₅ h b 1 s endpt l B hB)

end Crossing

section Sampling
local notation "J₅" => { j : Fin 2 // j ≠ i₀ }
variable {ι : Type} (u : ι → C(L₀,J₅ → I))

/-- Even adaptive samples can be moved to the initial face if the readout
extends continuously to the entire product of point values. -/
def selectedV7135Scan : C(I × L₀, ι → X₀) where
  toFun p i := p.2 (fun j => Set.Icc.convexCombo (0 : I) (u i p.2 j) p.1)
  continuous_toFun := by
    apply continuous_pi
    intro i
    have ct : Continuous (fun p : I × L₀ => fun j => Set.Icc.convexCombo (0 : I) (u i p.2 j) p.1) := by
      apply continuous_pi
      intro j
      fun_prop
    exact continuous_eval.comp (continuous_snd.prodMk ct)

theorem selectedV7135Start (p : L₀) :
    selectedV7135Scan u (0,p) = fun _ => o₀ := by
  funext i
  change p (fun j => Set.Icc.convexCombo (0 : I) (u i p j) 0) = o₀
  simp only [Set.Icc.convexCombo_zero]
  exact GenLoop.boundary p _ ⟨selectedV7128Index,Or.inl rfl⟩

theorem selectedV7135End (p : L₀) :
    selectedV7135Scan u (1,p) = fun i => p (u i p) := by
  funext i
  change p (fun j => Set.Icc.convexCombo (0 : I) (u i p j) 1) = p (u i p)
  exact congrArg (fun t : J₅ → I => p t) (funext fun j => by rw [Set.Icc.convexCombo_one])

variable (R : C(ι → X₀,A₁)) (F : C(L₀,A₁)) (h : F z₀ = 0)
    (fac : ∀ p, F p = R (fun i => p (u i p)))

include h fac in
theorem selectedV7135SampleLift : ∃ B : C(L₀,ℝ), ∀ p, π₃ (B p) = F p := by
  let H := R.comp (selectedV7135Scan u)
  let f : C(L₀,ℝ) := ContinuousMap.const _ 0
  have atZero (p : L₀) : H (0,p) = π₃ (f p) := by
    change R (selectedV7135Scan u (0,p)) = π₃ 0
    rw [selectedV7135Start,AddCircle.coe_zero]
    exact (fac z₀).symm.trans h
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  let B := c.liftHomotopy H f atZero
  refine ⟨⟨fun p => B (1,p),B.continuous.comp (continuous_const.prodMk continuous_id)⟩,?_⟩
  intro p
  have e : π₃ (B (1,p)) = H (1,p) := congrFun (c.liftHomotopy_lifts H f atZero) (1,p)
  refine e.trans ?_
  change R (selectedV7135Scan u (1,p)) = F p
  rw [selectedV7135End,fac]

include h fac in
theorem selectedV7135SampleZero : selectedV7135Index F h (a₀ 1) = 0 := by
  obtain ⟨B,hB⟩ := selectedV7135SampleLift u R F h fac
  obtain ⟨b,k,s,t,l⟩ := selectedV7131LiftPhase F h (w₀ 1)
  have e := selectedV7132NoLift F h b k s t l B hB
  change selectedV7130Winding (selectedV7131IntegerCover F) (selectedV7131Labels F h) (a₀ 1) = 0
  rw [selectedV7130Winding,selectedV7131Power F h b s t l,Equiv.symm_apply_apply,e,
    mul_zero,zero_add]

end Sampling

#print axioms selectedV7135Action
#print axioms selectedV7135Index
#print axioms selectedV7135Kernel
#print axioms selectedV7135Scale
#print axioms selectedV7135Unit
#print axioms selectedV7135Retract
#print axioms selectedV7135Decompose
#print axioms selectedV7135Complete
#print axioms selectedV7135Height
#print axioms selectedV7135Continuous
#print axioms selectedV7135Positive
#print axioms selectedV7135Negative
#print axioms selectedV7135One
#print axioms selectedV7135Seam
#print axioms selectedV7135Circle
#print axioms selectedV7135Bottom
#print axioms selectedV7135Cross
#print axioms selectedV7135Result
#print axioms selectedV7135Scan
#print axioms selectedV7135Start
#print axioms selectedV7135End
#print axioms selectedV7135SampleLift
#print axioms selectedV7135SampleZero
end
end KUOS.Architecture.QiC60KanV7135
