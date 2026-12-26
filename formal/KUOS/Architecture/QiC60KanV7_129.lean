import KUOS.Architecture.QiC60KanV7_128
import Mathlib.Topology.Homotopy.Lifting
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-! Parity on the realization. A nonzero continuous family of real functions
on each simplex transforms by a common sign. Pairwise products descend.
Their two lifts are distinguished by a local nonzero coordinate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite
open scoped unitInterval Topology
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

def selectedV7129Sign (b : Bool) : ℝ := if b then -1 else 1
local notation "s₉" => selectedV7129Sign

theorem selectedV7129Xor (a b : Bool) : s₉ (xor a b) = s₉ a * s₉ b := by
  cases a <;> cases b <;> norm_num [selectedV7129Sign]

local notation "E₉" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}

def selectedV7129Matrix (v : E₉) (i j : ℝ) : ℝ := v.val i * v.val j
local notation "M₉" => selectedV7129Matrix
local notation "B₉" => Set.range selectedV7129Matrix

def selectedV7129Proj (v : E₉) : B₉ := ⟨M₉ v,v,rfl⟩
local notation "p₉" => selectedV7129Proj

theorem selectedV7129Continuous : Continuous p₉ := by
  unfold selectedV7129Proj selectedV7129Matrix
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  apply continuous_pi
  intro j
  exact ((continuous_apply i).comp continuous_subtype_val).mul
    ((continuous_apply j).comp continuous_subtype_val)

def selectedV7129Branch (t : ℝ) : Bool := decide (t < 0)

theorem selectedV7129BranchCont {A : Type} [TopologicalSpace A] (f : A → ℝ)
    (h : Continuous f) (k : ∀ a, f a ≠ 0) : Continuous (fun a => selectedV7129Branch (f a)) := by
  apply continuous_iff_continuousAt.mpr
  intro a
  rcases lt_or_gt_of_ne (k a) with e | e
  · refine (continuousAt_const (y := true)).congr ?_
    filter_upwards [h.continuousAt.eventually (gt_mem_nhds e)] with b hb
    exact (decide_eq_true (show f b < 0 from hb)).symm
  · refine (continuousAt_const (y := false)).congr ?_
    filter_upwards [h.continuousAt.eventually (lt_mem_nhds e)] with b hb
    exact (decide_eq_false (not_lt.mpr (show 0 < f b from hb).le)).symm

def selectedV7129Root (i : ℝ) (a : B₉) (b : Bool) (j : ℝ) : ℝ :=
  s₉ b * (a.val i j / Real.sqrt (a.val i i))
local notation "R₉" => selectedV7129Root

theorem selectedV7129Recover (i : ℝ) (v : E₉) (h : 0 < (p₉ v).val i i) :
    R₉ i (p₉ v) (selectedV7129Branch (v.val i)) = v.val := by
  change 0 < v.val i * v.val i at h
  funext j
  change s₉ (selectedV7129Branch (v.val i)) * (v.val i * v.val j /
    Real.sqrt (v.val i * v.val i)) = v.val j
  rw [Real.sqrt_mul_self_eq_abs]
  rcases lt_or_gt_of_ne (left_ne_zero_of_mul h.ne') with e | e
  · rw [abs_of_neg e]
    simp only [selectedV7129Branch,decide_eq_true e,selectedV7129Sign,if_true]
    have ne := e.ne
    field_simp
  · rw [abs_of_pos e]
    simp only [selectedV7129Branch,decide_eq_false (not_lt.mpr e.le),selectedV7129Sign,
      Bool.false_eq_true,if_false,one_mul]
    exact mul_div_cancel_left₀ _ e.ne'

theorem selectedV7129RootSpec (i : ℝ) (a : B₉) (h : 0 < a.val i i) (b : Bool) :
    (∃ t, R₉ i a b t ≠ 0) ∧ (∀ j k, R₉ i a b j * R₉ i a b k = a.val j k) ∧
    selectedV7129Branch (R₉ i a b i) = b := by
  obtain ⟨_,v,rfl⟩ := a
  change 0 < v.val i * v.val i at h
  have d := Real.sqrt_pos.mpr h
  have g : 0 < v.val i * v.val i / Real.sqrt (v.val i * v.val i) := div_pos h d
  have w : R₉ i (p₉ v) b i = s₉ b * (v.val i * v.val i / Real.sqrt (v.val i * v.val i)) := rfl
  change (∃ t, R₉ i (p₉ v) b t ≠ 0) ∧ (∀ j k, R₉ i (p₉ v) b j * R₉ i (p₉ v) b k =
    v.val j * v.val k) ∧ selectedV7129Branch (R₉ i (p₉ v) b i) = b
  refine ⟨⟨i,?_⟩,?_,?_⟩
  · rw [w]
    exact mul_ne_zero (by cases b <;> norm_num [selectedV7129Sign]) g.ne'
  · intro j k
    have l : s₉ b * s₉ b = 1 := by cases b <;> norm_num [selectedV7129Sign]
    change s₉ b * (v.val i * v.val j / Real.sqrt (v.val i * v.val i)) *
      (s₉ b * (v.val i * v.val k / Real.sqrt (v.val i * v.val i))) = _
    rw [mul_mul_mul_comm,l,one_mul,div_mul_div_comm,← sq,Real.sq_sqrt h.le,div_eq_iff h.ne']
    ring
  · rw [w]
    cases b
    · simp [selectedV7129Sign,selectedV7129Branch]
    · simp [selectedV7129Sign,selectedV7129Branch,left_ne_zero_of_mul h.ne']

def selectedV7129Patch (i : ℝ) : Set B₉ := {a | 0 < a.val i i}
local notation "U₉" => selectedV7129Patch

def selectedV7129Chart (i : ℝ) : (p₉ ⁻¹' U₉ i) ≃ₜ (U₉ i) × Bool where
  toFun v := (⟨p₉ v.val,v.property⟩,selectedV7129Branch (v.val.val i))
  invFun a := by
    let h := selectedV7129RootSpec i a.1.val a.1.property a.2
    let v : E₉ := ⟨R₉ i a.1.val a.2,h.1⟩
    have e : p₉ v = a.1.val := Subtype.ext (funext fun j => funext (h.2.1 j))
    exact ⟨v,show p₉ v ∈ U₉ i from e.symm ▸ a.1.property⟩
  left_inv v := Subtype.ext (Subtype.ext (selectedV7129Recover i v.val v.property))
  right_inv a := by
    have h := selectedV7129RootSpec i a.1.val a.1.property a.2
    exact Prod.ext (Subtype.ext (Subtype.ext (funext fun j => funext (h.2.1 j)))) h.2.2
  continuous_toFun := by
    apply Continuous.prodMk
    · exact (selectedV7129Continuous.comp continuous_subtype_val).subtype_mk _
    · apply selectedV7129BranchCont
      · exact (continuous_apply i).comp (continuous_subtype_val.comp continuous_subtype_val)
      · intro v
        exact left_ne_zero_of_mul (show 0 < v.val.val i * v.val.val i from v.property).ne'
  continuous_invFun := by
    apply Continuous.subtype_mk
    apply Continuous.subtype_mk
    apply continuous_pi
    intro j
    have c (t : ℝ) : Continuous (fun a : (U₉ i) × Bool => a.1.val.val i t) :=
      (continuous_apply t).comp ((continuous_apply i).comp
        (continuous_subtype_val.comp (continuous_subtype_val.comp continuous_fst)))
    exact ((continuous_of_discreteTopology (f := selectedV7129Sign)).comp continuous_snd).mul
      ((c j).div (c i).sqrt (fun a => (Real.sqrt_pos.mpr
        (show 0 < a.1.val.val i i from a.1.property)).ne'))

theorem selectedV7129Double (a : B₉) : IsEvenlyCovered p₉ a Bool := by
  obtain ⟨_,v,rfl⟩ := a
  obtain ⟨t,ht⟩ := v.property
  have o : IsOpen (U₉ t) := isOpen_lt continuous_const
    ((continuous_apply t).comp ((continuous_apply t).comp continuous_subtype_val))
  exact ⟨inferInstance,U₉ t,mul_self_pos.mpr ht,o,o.preimage selectedV7129Continuous,
    selectedV7129Chart t,fun _ => rfl⟩

theorem selectedV7129Cover : IsCoveringMap p₉ :=
  fun a => (selectedV7129Double a).to_isEvenlyCovered_preimage

section Weights
variable {A B : Type} [Fintype A] [LinearOrder A] [Fintype B] [LinearOrder B]

def selectedV7129Earlier (c : A → Bool) (x : A → ℝ) (i : A) : ℝ :=
  ∑ j, if j < i ∧ c j ≠ c i then x j else 0

local notation "H₉" => selectedV7129Earlier

def selectedV7129Signal (c : A → Bool) (x : A → ℝ) (t : ℝ) : ℝ :=
  ∑ i, x i * (s₉ (c i) * max (t - H₉ c x i) 0)

local notation "V₉" => selectedV7129Signal

theorem selectedV7129Nonzero (c : A → Bool) (x : _root_.stdSimplex ℝ A) :
    ∃ t, V₉ c x.val t ≠ 0 := by
  let S := Finset.univ.filter (fun i => 0 < x.val i)
  have ne : S.Nonempty := by
    by_contra e
    have z : ∑ i, x.val i = 0 := Finset.sum_eq_zero fun i _ =>
      le_antisymm (le_of_not_gt fun h => e ⟨i,Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩⟩)
        (x.property.1 i)
    exact zero_ne_one (z.symm.trans x.property.2)
  let k := S.min' ne
  have pos : 0 < x.val k := (Finset.mem_filter.mp (S.min'_mem ne)).2
  have lo (j : A) (hj : 0 < x.val j) : k ≤ j :=
    S.min'_le _ (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hj⟩)
  have first : H₉ c x.val k = 0 := by
    apply Finset.sum_eq_zero
    intro j _
    split
    · next h => exact le_antisymm (le_of_not_gt fun hj => h.1.not_ge (lo j hj)) (x.property.1 j)
    · rfl
  have cut (i : A) (hi : 0 < x.val i) (e : c i ≠ c k) : x.val k ≤ H₉ c x.val i := by
    have a : k < i := lt_of_le_of_ne (lo i hi) (fun h => e (congrArg c h.symm))
    let f := fun j => if j < i ∧ c j ≠ c i then x.val j else 0
    have b : f k = x.val k := if_pos ⟨a,Ne.symm e⟩
    exact b.symm.le.trans (Finset.single_le_sum (f := f)
      (fun j _ => by unfold f; split; exact x.property.1 j; exact le_rfl) (Finset.mem_univ k))
  refine ⟨x.val k,fun hz => ?_⟩
  have p : 0 < s₉ (c k) * V₉ c x.val (x.val k) := by
    rw [selectedV7129Signal,Finset.mul_sum]
    have sqr : s₉ (c k) * s₉ (c k) = 1 := by cases c k <;> norm_num [selectedV7129Sign]
    apply Finset.sum_pos'
    · intro i _
      rcases (x.property.1 i).eq_or_lt with e | e
      · rw [← e,zero_mul,mul_zero]
      by_cases h : c i = c k
      · rw [h,← mul_assoc (s₉ (c k)) (x.val i),mul_comm (s₉ (c k)) (x.val i),
          mul_assoc,← mul_assoc (s₉ (c k)),sqr,one_mul]
        exact mul_nonneg e.le (le_max_right _ _)
      · rw [max_eq_right (sub_nonpos.mpr (cut i e h)),mul_zero,mul_zero,mul_zero]
    · refine ⟨k,Finset.mem_univ _,?_⟩
      rw [first,sub_zero,max_eq_left pos.le]
      cases h : c k <;> simp [selectedV7129Sign,mul_pos pos pos]
  rw [hz,mul_zero] at p
  exact lt_irrefl _ p

omit [LinearOrder A] in
theorem selectedV7129Sum (f : A → B) (x : _root_.stdSimplex ℝ A) (g : B → ℝ) :
    ∑ i, (_root_.stdSimplex.map f x).val i * g i = ∑ j, x.val j * g (f j) := by
  classical
  rw [← Finset.sum_fiberwise Finset.univ f (fun j => x.val j * g (f j))]
  apply Finset.sum_congr rfl
  intro i _
  change FunOnFinite.linearMap ℝ ℝ f x.val i * g i = _
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro j hj
  rw [(Finset.mem_filter.mp hj).2]

theorem selectedV7129Group (f : A → B) (hf : Monotone f) (c : B → Bool)
    (x : _root_.stdSimplex ℝ A) (i : A) :
    H₉ c (_root_.stdSimplex.map f x).val (f i) = H₉ (c ∘ f) x.val i := by
  let g := fun j => if j < f i ∧ c j ≠ c (f i) then (1 : ℝ) else 0
  have e := selectedV7129Sum f x g
  unfold g at e
  simp only [mul_ite,mul_one,mul_zero] at e
  unfold selectedV7129Earlier
  refine e.trans (Finset.sum_congr rfl ?_)
  intro j _
  have he : (f j < f i ∧ c (f j) ≠ c (f i)) ↔ (j < i ∧ c (f j) ≠ c (f i)) :=
    ⟨fun h => ⟨lt_of_not_ge fun k => h.1.not_ge (hf k),h.2⟩,
      fun h => ⟨lt_of_le_of_ne (hf h.1.le) fun k => h.2 (congrArg c k),h.2⟩⟩
  by_cases w : j < i ∧ c (f j) ≠ c (f i)
  · exact (if_pos (he.mpr w)).trans (if_pos w).symm
  · exact (if_neg (mt he.mp w)).trans (if_neg w).symm

theorem selectedV7129Push (f : A → B) (hf : Monotone f) (c : B → Bool)
    (x : _root_.stdSimplex ℝ A) (t : ℝ) :
    V₉ c (_root_.stdSimplex.map f x).val t = V₉ (c ∘ f) x.val t := by
  unfold selectedV7129Signal
  rw [selectedV7129Sum]
  apply Finset.sum_congr rfl
  intro j _
  rw [selectedV7129Group f hf]
  rfl

theorem selectedV7129Flip (c : A → Bool) (x : A → ℝ) (a : Bool) (t : ℝ) :
    V₉ (fun i => xor a (c i)) x t = s₉ a * V₉ c x t := by
  unfold selectedV7129Signal
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  have e : H₉ (fun j => xor a (c j)) x i = H₉ c x i := by
    apply Finset.sum_congr rfl
    intro j _
    have w : xor a (c j) ≠ xor a (c i) ↔ c j ≠ c i := by
      cases a <;> cases c j <;> cases c i <;> decide
    simp only [w]
  rw [e,selectedV7129Xor]
  ring

theorem selectedV7129Corner (c : A → Bool) (i : A) (t : ℝ) :
    V₉ c (_root_.stdSimplex.vertex (S := ℝ) i).val t = s₉ (c i) * max t 0 := by
  have e : H₉ c (_root_.stdSimplex.vertex (S := ℝ) i).val i = 0 := by
    apply Finset.sum_eq_zero
    intro j _
    split
    · next h => exact Pi.single_eq_of_ne h.1.ne _
    · rfl
  rw [selectedV7129Signal,Finset.sum_eq_single i]
  · rw [e,sub_zero]
    simp
  · intro j _ h
    rw [show (_root_.stdSimplex.vertex (S := ℝ) i).val j = 0 from Pi.single_eq_of_ne h _,zero_mul]
  · simp

def selectedV7129Vector (c : A → Bool) : C(_root_.stdSimplex ℝ A,E₉) where
  toFun x := ⟨V₉ c x.val,selectedV7129Nonzero c x⟩
  continuous_toFun := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro t
    have h (i : A) : Continuous (fun x : _root_.stdSimplex ℝ A => H₉ c x.val i) := by
      unfold selectedV7129Earlier
      apply continuous_finset_sum
      intro j _
      by_cases e : j < i ∧ c j ≠ c i
      · simp only [if_pos e]
        exact (continuous_apply j).comp continuous_subtype_val
      · simp only [if_neg e]
        exact continuous_const
    unfold selectedV7129Signal
    apply continuous_finset_sum
    intro i _
    exact ((continuous_apply i).comp continuous_subtype_val).mul
      (continuous_const.mul ((continuous_const.sub (h i)).max continuous_const))

end Weights
local notation "V₉" => selectedV7129Signal

local notation "N₉" => selectedV7120Nerve
local notation "T₉" => SSet.toTop.obj N₉
local notation "D₉" => SelectedV7120Data
local notation "A₉" => selectedV7129Vector
local notation "P₉" => selectedV7120Parity
local notation "Y₉" => TopCat.of (↥B₉)

def selectedV7129Color {n : ℕ} (q : D₉ (Fin (n+1))) (j : Fin (n+1)) : Bool :=
  P₉ (q.val.1 0 j)

local notation "c₉" => selectedV7129Color

def selectedV7129Pair {n : ℕ} (q : D₉ (Fin (n+1))) :
    C(_root_.stdSimplex ℝ (Fin (n+1)),Y₉) :=
  ⟨fun x => p₉ (A₉ (c₉ q) x),selectedV7129Continuous.comp (A₉ (c₉ q)).continuous⟩

theorem selectedV7129Natural {n m : ℕ} (f : Fin (m+1) →o Fin (n+1))
    (q : D₉ (Fin (n+1))) (x : _root_.stdSimplex ℝ (Fin (m+1))) :
    selectedV7129Pair (selectedV7120Pull f q) x =
      selectedV7129Pair q (_root_.stdSimplex.map f x) := by
  have e : (c₉ q) ∘ f = fun j => xor (c₉ q (f 0)) (c₉ (selectedV7120Pull f q) j) := by
    funext j
    exact selectedV7123LoopProduct _ _ _ _ (q.property.2.2.1 0 (f 0) (f j)
      (Fin.zero_le _) (f.monotone (Fin.zero_le _)))
  apply Subtype.ext
  funext i j
  change V₉ (c₉ (selectedV7120Pull f q)) x.val i * V₉ (c₉ (selectedV7120Pull f q)) x.val j =
    V₉ (c₉ q) (_root_.stdSimplex.map f x).val i * V₉ (c₉ q) (_root_.stdSimplex.map f x).val j
  rw [selectedV7129Push f f.monotone,selectedV7129Push f f.monotone,e,
    selectedV7129Flip,selectedV7129Flip,mul_mul_mul_comm (s₉ _) _ (s₉ _) _]
  rw [show s₉ (c₉ q (f 0)) * s₉ (c₉ q (f 0)) = 1 by
    cases c₉ q (f 0) <;> norm_num [selectedV7129Sign],one_mul]

def selectedV7129Detector : N₉ ⟶ TopCat.toSSet.obj Y₉ where
  app i := TypeCat.ofHom fun q => (TopCat.toSSetObjEquiv Y₉ i).symm (selectedV7129Pair q)
  naturality {i j} f := by
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv Y₉ j).injective
    apply ContinuousMap.ext
    intro x
    exact selectedV7129Natural f.unop.toOrderHom q x

def selectedV7129Real : T₉ ⟶ Y₉ :=
  (sSetTopAdj.homEquiv N₉ Y₉).symm selectedV7129Detector

theorem selectedV7129Unit :
    sSetTopAdj.unit.app N₉ ≫ TopCat.toSSet.map selectedV7129Real = selectedV7129Detector := by
  exact (sSetTopAdj.homEquiv N₉ Y₉).apply_symm_apply _

local notation "l₉" => selectedV7126Loop
local notation "u₉" => selectedV7124Unit
local notation "o₉" => selectedV7128Base

def selectedV7129Loop (b : Bool) : Path o₉ o₉ :=
  selectedV7128Path (u₉ (l₉ b))

def selectedV7129Lift (b : Bool) : C(I,E₉) :=
  (A₉ (c₉ (selectedV7124Read (l₉ b).map))).comp
    ⟨stdSimplexHomeomorphUnitInterval.symm,stdSimplexHomeomorphUnitInterval.symm.continuous⟩

local notation "g₉" => selectedV7129Loop
local notation "h₉" => selectedV7129Lift

theorem selectedV7129Over (b : Bool) (t : I) :
    p₉ (h₉ b t) = selectedV7129Real (g₉ b t) := by
  have e := congrArg (fun a : N₉ ⟶ TopCat.toSSet.obj Y₉ =>
    TopCat.toSSetObjEquiv Y₉ (op ⦋1⦌) (a.app _ (selectedV7124Read (l₉ b).map))
      (stdSimplexHomeomorphUnitInterval.symm t)) selectedV7129Unit
  exact e.symm

theorem selectedV7129Start (b : Bool) (t : ℝ) : (h₉ b 0).val t = max t 0 := by
  let q := selectedV7124Read (l₉ b).map
  change V₉ (c₉ q) (stdSimplexHomeomorphUnitInterval.symm 0).val t = _
  rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply,selectedV7129Corner]
  have e : c₉ q 0 = false := by
    unfold selectedV7129Color
    rw [q.property.1 0 0 le_rfl]
    rfl
  rw [e,show s₉ false = 1 from rfl,one_mul]

theorem selectedV7129Finish (b : Bool) (t : ℝ) : (h₉ b 1).val t = s₉ b * max t 0 := by
  let q := selectedV7124Read (l₉ b).map
  change V₉ (c₉ q) (stdSimplexHomeomorphUnitInterval.symm 1).val t = _
  rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply,selectedV7129Corner,
    show c₉ q 1 = b from selectedV7126Parity b]

theorem selectedV7129Monodromy (a b : Bool) (e : (g₉ a).Homotopic (g₉ b)) :
    h₉ a 1 = h₉ b 1 := by
  let d : C(T₉,Y₉) := ⟨selectedV7129Real,selectedV7129Real.hom.continuous⟩
  let γ := fun i => ((g₉ i).map d.continuous).toContinuousMap
  have k (i : Bool) : p₉ ∘ (h₉ i) = γ i := funext (selectedV7129Over i)
  have z (i : Bool) : h₉ i 0 = h₉ a 0 := by
    apply Subtype.ext
    funext t
    rw [selectedV7129Start,selectedV7129Start]
  have w (i : Bool) : γ i 0 = p₉ (h₉ a 0) :=
    (congrFun (k i) 0).symm.trans (congrArg p₉ (z i))
  have l (i : Bool) : h₉ i = selectedV7129Cover.liftPath (γ i) (h₉ a 0) (w i) :=
    (selectedV7129Cover.eq_liftPath_iff' (w i)).mpr ⟨k i,z i⟩
  have p : (γ a).HomotopicRel (γ b) {0,1} := e.map d
  exact (DFunLike.congr_fun (l a) 1).trans
    ((selectedV7129Cover.liftPath_apply_one_eq_of_homotopicRel p _ (w a) (w b)).trans
      (DFunLike.congr_fun (l b) 1).symm)

theorem selectedV7129Injective : Function.Injective selectedV7128Parity := by
  intro a b e
  have h : selectedV7128Class (g₉ a) = selectedV7128Class (g₉ b) :=
    HomotopyGroup.pi1MulEquivFundamentalGroup.symm.injective e
  unfold selectedV7128Class at h
  have u := inv_injective h
  have r : (g₉ a).Homotopic (g₉ b) := Path.Homotopic.Quotient.exact u
  have q := congrArg (fun v : E₉ => v.val 1) (selectedV7129Monodromy a b r)
  change (h₉ a 1).val 1 = (h₉ b 1).val 1 at q
  rw [selectedV7129Finish,selectedV7129Finish] at q
  cases a <;> cases b
  · rfl
  · norm_num [selectedV7129Sign] at q
  · norm_num [selectedV7129Sign] at q
  · rfl

theorem selectedV7129Nontrivial : selectedV7128Parity true ≠ 1 := by
  have h := selectedV7128Xor false false
  change selectedV7128Parity false = selectedV7128Parity false * selectedV7128Parity false at h
  have k := mul_left_cancel ((mul_one (selectedV7128Parity false)).trans h)
  exact fun e => Bool.noConfusion (selectedV7129Injective (e.trans k))

theorem selectedV7129Reflect (f g : SSet.PtSimplex N₉ 1 (show N₉ _⦋0⦌ from selectedV7124Base 0)) :
    selectedV7128One (u₉ f) = selectedV7128One (u₉ g) ↔
      Nonempty (SSet.PtSimplex.RelStruct f g 1) := by
  rw [← selectedV7128Reduce,← selectedV7128Reduce,selectedV7124PiOne]
  exact selectedV7129Injective.eq_iff

theorem selectedV7129PiOne
    (span : ∀ y, y = selectedV7128Parity false ∨ y = selectedV7128Parity true) :
    ∃ e : Bool ≃ HomotopyGroup.Pi 1 T₉ o₉, (∀ b c, e (xor b c) = e b * e c) ∧
      ∀ f : SSet.PtSimplex N₉ 1 (show N₉ _⦋0⦌ from selectedV7124Base 0),
        e (P₉ (selectedV7124Edge f)) = selectedV7128One (u₉ f) :=
  selectedV7128PiOne (fun h => Bool.noConfusion (selectedV7129Injective h)) span

#print axioms selectedV7129Sign
#print axioms selectedV7129Xor
#print axioms selectedV7129Matrix
#print axioms selectedV7129Proj
#print axioms selectedV7129Continuous
#print axioms selectedV7129Branch
#print axioms selectedV7129BranchCont
#print axioms selectedV7129Root
#print axioms selectedV7129Recover
#print axioms selectedV7129RootSpec
#print axioms selectedV7129Patch
#print axioms selectedV7129Chart
#print axioms selectedV7129Double
#print axioms selectedV7129Cover
#print axioms selectedV7129Earlier
#print axioms selectedV7129Signal
#print axioms selectedV7129Nonzero
#print axioms selectedV7129Sum
#print axioms selectedV7129Group
#print axioms selectedV7129Push
#print axioms selectedV7129Flip
#print axioms selectedV7129Corner
#print axioms selectedV7129Vector
#print axioms selectedV7129Color
#print axioms selectedV7129Pair
#print axioms selectedV7129Natural
#print axioms selectedV7129Detector
#print axioms selectedV7129Real
#print axioms selectedV7129Unit
#print axioms selectedV7129Loop
#print axioms selectedV7129Lift
#print axioms selectedV7129Over
#print axioms selectedV7129Start
#print axioms selectedV7129Finish
#print axioms selectedV7129Monodromy
#print axioms selectedV7129Injective
#print axioms selectedV7129Nontrivial
#print axioms selectedV7129Reflect
#print axioms selectedV7129PiOne
end
end KUOS.Architecture.QiC60KanV7129
