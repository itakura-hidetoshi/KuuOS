import KUOS.Architecture.QiC60KanV7_139

/-! Continuous transition phases and integral obstruction on common strip edges.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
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

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

theorem selectedV7140Phase {Y : Type} [TopologicalSpace Y] (U V : C(Y,Z₉))
    (p : ∀ x, (U x).val.1 = (V x).val.1) :
    ∃ g : C(Y,Circle), (∀ x, s₇ (g x) (U x).val.2 = (V x).val.2) ∧
      ∀ x a, s₇ a (U x).val.2 = (V x).val.2 → a = g x := by
  have h (x : Y) := selectedV7137Torsor (U x).val.1 _ (V x).val.2 (U x).property
    (by rw [p x]; exact (V x).property)
  have q (x : Y) : ∃ a : Circle, s₇ a (U x).val.2 = (V x).val.2 ∧
      ∀ b, s₇ b (U x).val.2 = (V x).val.2 → b = a := h x
  choose g e u using q
  have c (W : C(Y,Z₉)) (i : ℝ) : Continuous (fun x => (W x).val.2 i) :=
    (continuous_apply i).comp (continuous_snd.comp (continuous_subtype_val.comp W.continuous))
  have cg : Continuous (fun x => (g x : ℂ)) := by
    rw [continuous_iff_continuousAt]
    intro x
    obtain ⟨i,hi⟩ := (selectedV7137Regular _ _ (U x).property).2
    have d : ContinuousAt (fun y => (V y).val.2 i / (U y).val.2 i) x :=
      (c V i).continuousAt.div (c U i).continuousAt hi
    apply d.congr_of_eventuallyEq
    filter_upwards [(c U i).continuousAt.eventually_ne hi] with y hy
    exact ((div_eq_iff hy).mpr (congrFun (e y) i).symm).symm
  exact ⟨⟨g,cg.subtype_mk _⟩,e,u⟩

theorem selectedV7140Identity (v : Z₉) (a : Circle)
    (h : s₇ a v.val.2 = v.val.2) : a = 1 := by
  apply (selectedV7137Torsor _ _ _ v.property v.property).unique h
  funext i
  simp [selectedV7137Scale]

theorem selectedV7140Edge (U V : C(I,Z₉)) (p : ∀ t, (U t).val.1 = (V t).val.1)
    (h₀ : U 0 = V 0) (h₁ : U 1 = V 1) :
    ∃ (n : ℤ) (b : C(I,ℝ)), b 0 = 0 ∧ b 1 = (n : ℝ) ∧
      ∀ t, s₇ (E₇ (π₃ (b t))) (U t).val.2 = (V t).val.2 := by
  obtain ⟨g,e,_⟩ := selectedV7140Phase U V p
  let f : C(I,A₁) := ⟨fun t => (E₇).symm (g t),(E₇).symm.continuous.comp g.continuous⟩
  have a (t : I) : E₇ (f t) = g t := (E₇).apply_symm_apply _
  have z (t : I) (h : U t = V t) : f t = 0 := by
    apply (E₇).injective
    rw [a,selectedV7138Zero]
    exact selectedV7140Identity (U t) _ (by rw [e,h])
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  have start : f 0 = π₃ 0 := (z 0 h₀).trans (AddCircle.coe_zero _).symm
  let b := c.liftPath f 0 start
  have l : π₃ ∘ b = f := c.liftPath_lifts ..
  obtain ⟨n,hn⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp ((congrFun l 1).trans (z 1 h₁))
  rw [zsmul_eq_mul,mul_one] at hn
  refine ⟨n,b,c.liftPath_zero ..,hn.symm,?_⟩
  intro t
  have ht : π₃ (b t) = f t := congrFun l t
  rw [ht,a,e]

def SelectedV7140Shift (U V : C(I,Z₉)) (n : ℤ) : Prop :=
  ∃ b : C(I,ℝ), b 0 = 0 ∧ b 1 = (n : ℝ) ∧
    ∀ t, s₇ (E₇ (π₃ (b t))) (U t).val.2 = (V t).val.2

theorem selectedV7140Add (U V W : C(I,Z₉)) {m n : ℤ}
    (h : SelectedV7140Shift U V m) (k : SelectedV7140Shift V W n) :
    SelectedV7140Shift U W (m+n) := by
  obtain ⟨b,b₀,b₁,e⟩ := h
  obtain ⟨d,d₀,d₁,f⟩ := k
  refine ⟨⟨fun t => d t + b t,d.continuous.add b.continuous⟩,?_,?_,?_⟩
  · change d 0 + b 0 = 0
    rw [d₀,b₀,zero_add]
  · change d 1 + b 1 = _
    rw [d₁,b₁,Int.cast_add,add_comm]
  · intro t
    change s₇ (E₇ (π₃ (d t + b t))) _ = _
    rw [AddCircle.coe_add,AddCircle.homeomorphCircle_apply,AddCircle.toCircle_add]
    rw [← selectedV7137Mul]
    simp only [AddCircle.homeomorphCircle_apply] at e f
    rw [e,f]

theorem selectedV7140Unique (U V : C(I,Z₉)) {m n : ℤ}
    (h : SelectedV7140Shift U V m) (k : SelectedV7140Shift U V n) : m = n := by
  obtain ⟨b,b₀,b₁,e⟩ := h
  obtain ⟨d,d₀,d₁,f⟩ := k
  have z (t : I) : π₃ (b t - d t) = 0 := by
    rw [AddCircle.coe_sub,sub_eq_zero]
    apply (E₇).injective
    obtain ⟨i,hi⟩ := (selectedV7137Regular _ _ (U t).property).2
    exact Subtype.ext (mul_right_cancel₀ hi (congrFun ((e t).trans (f t).symm) i))
  have a := (AddCircle.isCoveringMap_coe (1 : ℝ)).const_of_comp
    (show Continuous (fun t => b t - d t) from b.continuous.sub d.continuous)
    (fun t u => (z t).trans (z u).symm) 1 0
  change b 1 - d 1 = b 0 - d 0 at a
  rw [b₁,d₁,b₀,d₀,sub_self,sub_eq_zero] at a
  exact_mod_cast a

theorem selectedV7140Chain (U : ℕ → C(I,Z₉)) (r : ℕ → ℤ)
    (h : ∀ k, SelectedV7140Shift (U k) (U (k+1)) (r k)) (n : ℕ) :
    SelectedV7140Shift (U 0) (U n) (∑ k ∈ Finset.range n, r k) := by
  induction n with
  | zero =>
    rw [Finset.range_zero,Finset.sum_empty]
    refine ⟨ContinuousMap.const I 0,rfl,by simp,?_⟩
    intro t
    change s₇ (E₇ (π₃ 0)) _ = _
    rw [AddCircle.coe_zero,selectedV7138Zero]
    funext i
    simp [selectedV7137Scale]
  | succ n ih =>
    rw [Finset.sum_range_succ]
    exact selectedV7140Add _ _ _ ih (h n)

theorem selectedV7140Cancel (U : ℕ → C(I,Z₉)) (r : ℕ → ℤ)
    (h : ∀ k, SelectedV7140Shift (U k) (U (k+1)) (r k)) (n : ℕ) :
    (∑ k ∈ Finset.range n, r k) = 0 ↔ SelectedV7140Shift (U 0) (U n) 0 := by
  have a := selectedV7140Chain U r h n
  exact ⟨fun e => e ▸ a,fun b => selectedV7140Unique _ _ a b⟩

theorem selectedV7140Joint (U : C(T₈,Z₉)) (J K : Set I) (r : I)
    (j : r ∈ J) (k : r ∈ K) (V : C(↥J × I,Z₉)) (W : C(↥K × I,Z₉))
    (v : ∀ x, (V x).val.1 = (U (x.1.val,x.2)).val.1)
    (w : ∀ x, (W x).val.1 = (U (x.1.val,x.2)).val.1)
    (z : V (⟨r,j⟩,0) = W (⟨r,k⟩,0)) (o : V (⟨r,j⟩,1) = W (⟨r,k⟩,1)) :
    ∃! n : ℤ, SelectedV7140Shift
      ⟨fun t => V (⟨r,j⟩,t),V.continuous.comp (continuous_const.prodMk continuous_id)⟩
      ⟨fun t => W (⟨r,k⟩,t),W.continuous.comp (continuous_const.prodMk continuous_id)⟩ n := by
  let A : C(I,Z₉) := ⟨fun t => V (⟨r,j⟩,t),V.continuous.comp (continuous_const.prodMk continuous_id)⟩
  let B : C(I,Z₉) := ⟨fun t => W (⟨r,k⟩,t),W.continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨n,h⟩ := selectedV7140Edge A B
    (fun t => (v (⟨r,j⟩,t)).trans (w (⟨r,k⟩,t)).symm) z o
  exact ⟨n,h,fun _ h' => selectedV7140Unique A B h' h⟩

theorem selectedV7140Rotate {Y : Type} [TopologicalSpace Y] (U : C(Y,Z₉)) (b : C(Y,ℝ)) :
    ∃ V : C(Y,Z₉), (∀ x, (V x).val.1 = (U x).val.1) ∧
      (∀ x, (V x).val.2 = s₇ (E₇ (π₃ (b x))) (U x).val.2) ∧
      ∀ x, π₃ (b x) = 0 → V x = U x := by
  let a := fun x => E₇ (π₃ (b x))
  have c : Continuous a := (E₇).continuous.comp
    ((AddCircle.isCoveringMap_coe (1 : ℝ)).continuous.comp b.continuous)
  have m (x : Y) : s₇ (a x) (U x).val.2 ∈ D₇ (U x).val.1 := by
    rw [(selectedV7137Regular _ _ (U x).property).1]
    exact ⟨a x,rfl⟩
  have u := continuous_subtype_val.comp U.continuous
  let V : C(Y,Z₉) := ⟨fun x => ⟨((U x).val.1,s₇ (a x) (U x).val.2),m x⟩,by
    apply Continuous.subtype_mk
    exact (continuous_fst.comp u).prodMk (continuous_pi fun i =>
      (continuous_subtype_val.comp c).mul ((continuous_apply i).comp (continuous_snd.comp u)))⟩
  refine ⟨V,fun _ => rfl,fun _ => rfl,?_⟩
  intro x e
  apply Subtype.ext
  refine Prod.ext rfl ?_
  change s₇ (E₇ (π₃ (b x))) (U x).val.2 = (U x).val.2
  rw [e,selectedV7138Zero]
  funext i
  simp [selectedV7137Scale]

theorem selectedV7140Match {Y : Type} [TopologicalSpace Y] (y : Y)
    (U : C(Y × I,Z₉)) (V : C(I,Z₉)) (p : ∀ t, (U (y,t)).val.1 = (V t).val.1)
    (z : U (y,0) = V 0) (o : U (y,1) = V 1) :
    ∃ W : C(Y × I,Z₉), (∀ x, (W x).val.1 = (U x).val.1) ∧
      (∀ t, W (y,t) = V t) ∧ ∀ a, W (a,0) = U (a,0) ∧ W (a,1) = U (a,1) := by
  let A : C(I,Z₉) := ⟨fun t => U (y,t),U.continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨n,b,h,k,e⟩ := selectedV7140Edge A V p z o
  obtain ⟨W,q,f,g⟩ := selectedV7140Rotate U
    ⟨fun x => b x.2,b.continuous.comp continuous_snd⟩
  refine ⟨W,q,fun t => Subtype.ext (Prod.ext ((q _).trans (p t)) ((f _).trans (e t))),?_⟩
  intro a
  constructor
  · apply g
    change π₃ (b 0) = 0
    rw [h,AddCircle.coe_zero]
  · apply g
    change π₃ (b 1) = 0
    rw [k,selectedV7131Zero]

theorem selectedV7140Glue (U V : C(T₈,Z₉)) (r : I)
    (p : ∀ t, (V (r,t)).val.1 = (U (r,t)).val.1)
    (z : V (r,0) = U (r,0)) (o : V (r,1) = U (r,1)) :
    ∃ G : C(T₈,Z₉), (∀ x, x.1 ≤ r → G x = U x) ∧
      (∀ x, r ≤ x.1 → (G x).val.1 = (V x).val.1) ∧
      ∀ a, r ≤ a → G (a,0) = V (a,0) ∧ G (a,1) = V (a,1) := by
  let A : C(I,Z₉) := ⟨fun t => U (r,t),U.continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨W,q,f,g⟩ := selectedV7140Match r V A p z o
  have e (x : T₈) (h : x.1 = r) : U x = W x := by
    rcases x with ⟨a,b⟩
    change a = r at h
    subst a
    exact (f b).symm
  let G : C(T₈,Z₉) := ⟨fun x => if x.1 ≤ r then U x else W x,
    continuous_if_le continuous_fst continuous_const U.continuous.continuousOn
      W.continuous.continuousOn e⟩
  have right (x : T₈) (h : r ≤ x.1) : G x = W x := by
    change (if x.1 ≤ r then U x else W x) = W x
    split
    · exact e x (le_antisymm (by assumption) h)
    · rfl
  refine ⟨G,fun x h => show (if x.1 ≤ r then U x else W x) = U x from if_pos h,fun x h => ?_,?_⟩
  · rw [right x h,q]
  · intro a h
    rw [right (a,0) h,right (a,1) h]
    exact g a

#print axioms selectedV7140Phase
#print axioms selectedV7140Identity
#print axioms selectedV7140Edge
#print axioms SelectedV7140Shift
#print axioms selectedV7140Add
#print axioms selectedV7140Unique
#print axioms selectedV7140Chain
#print axioms selectedV7140Cancel
#print axioms selectedV7140Joint
#print axioms selectedV7140Rotate
#print axioms selectedV7140Match
#print axioms selectedV7140Glue
end
end KUOS.Architecture.QiC60KanV7140
