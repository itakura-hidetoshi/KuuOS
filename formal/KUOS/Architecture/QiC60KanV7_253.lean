import KUOS.Architecture.QiC60KanV7_252

/-! Finite simplex covers, bar quotients and filtered descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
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

local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ









section Covers
noncomputable def eps253 (n : ℕ) : ℝ := 1 / ((n:ℝ)+2)
noncomputable def ratio253 (n : ℕ) := 1 - eps253 n

theorem selectedV7253Ratio (n : ℕ) : 0 < ratio253 n ∧ ratio253 n < 1 := by
  unfold ratio253 eps253
  have h : 1 / ((n:ℝ)+2) < 1 := by
    rw [div_lt_one (by positivity)]
    linarith [(Nat.cast_nonneg (α := ℝ) n)]
  exact ⟨sub_pos.mpr h,sub_lt_self _ (by positivity)⟩

noncomputable def vertex253 (j : Fin (n+1)) : D n :=
  ⟨fun i => if i = j then 1 else 0,by
    constructor
    · intro i; split <;> norm_num
    simp⟩

noncomputable def step253 (j : Fin (n+1)) (x : D n) : D n :=
  mix252 ⟨ratio253 n,(selectedV7253Ratio n).1.le,(selectedV7253Ratio n).2.le⟩ (vertex253 j) x

theorem selectedV7253Coordinate (j i : Fin (n+1)) (x : D n) :
    (step253 j x).val i = eps253 n * (vertex253 j).val i + ratio253 n * x.val i := by
  simp only [step253,mix252,ratio253]
  ring

theorem selectedV7253Largest (x : D n) : ∃ j, eps253 n ≤ x.val j := by
  by_contra! h
  have e : (∑ j, x.val j) ≤ ∑ _j : Fin (n+1), eps253 n :=
    Finset.sum_le_sum (fun j _ => (h j).le)
  rw [x.property.2,Finset.sum_const,Finset.card_univ,Fintype.card_fin,nsmul_eq_mul,
    eps253,← mul_div_assoc,mul_one,le_div_iff₀ (by positivity)] at e
  push_cast at e
  linarith

theorem selectedV7253Inverse (j : Fin (n+1)) (x : D n) (h : eps253 n ≤ x.val j) :
    ∃ y, step253 j y = x ∧ ∀ i, x.val i = 0 → y.val i = 0 := by
  let z (i : Fin (n+1)) := (x.val i - eps253 n * (vertex253 j).val i) / ratio253 n
  have t := (selectedV7253Ratio n).1
  have hz : z ∈ D n := by
    constructor
    · intro i
      apply div_nonneg _ t.le
      by_cases e : i = j
      · subst i; simpa [vertex253] using sub_nonneg.mpr h
      simpa [vertex253,e] using x.property.1 i
    simp only [z,← Finset.sum_div,Finset.sum_sub_distrib,← Finset.mul_sum,
      x.property.2,(vertex253 j).property.2,mul_one]
    exact div_self t.ne'
  refine ⟨⟨z,hz⟩,?_,?_⟩
  · apply Subtype.ext
    funext i
    rw [selectedV7253Coordinate]
    change eps253 n * (vertex253 j).val i + ratio253 n * z i = _
    unfold z
    rw [mul_div_cancel₀ _ t.ne']
    ring
  intro i a
  have e : i ≠ j := by
    rintro rfl
    exact (show 0 < eps253 n by unfold eps253; positivity).not_ge (a ▸ h)
  change z i = 0
  simp [z,vertex253,e,a]

noncomputable def tile253 : List (Fin (n+1)) → D n → D n
  | [],x => x
  | j::l,x => step253 j (tile253 l x)

theorem selectedV7253Cover (x : D n) (m : ℕ) :
    ∃ l : List (Fin (n+1)), l.length = m ∧ ∃ y, tile253 l y = x ∧
      ∀ i, x.val i = 0 → i ∉ l ∧ y.val i = 0 := by
  induction m generalizing x with
  | zero => exact ⟨[],rfl,x,rfl,fun _ a => ⟨by simp,a⟩⟩
  | succ m ih =>
    obtain ⟨j,h⟩ := selectedV7253Largest x
    obtain ⟨z,g,a⟩ := selectedV7253Inverse j x h
    obtain ⟨l,t,y,r,b⟩ := ih z
    refine ⟨j::l,by simp [t],y,by rw [tile253,r,g],?_⟩
    intro i e
    have u : i ≠ j := by
      rintro rfl
      exact (show 0 < eps253 n by unfold eps253; positivity).not_ge (e ▸ h)
    obtain ⟨v,w⟩ := b i (a i e)
    exact ⟨by simp [u,v],w⟩

theorem selectedV7253Continuous (l : List (Fin (n+1))) : Continuous (tile253 l) := by
  induction l with
  | nil => exact continuous_id
  | cons j l ih =>
    change Continuous (fun x => step253 j (tile253 l x))
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact continuous_const.add (continuous_const.mul
      ((continuous_apply i).comp (continuous_subtype_val.comp ih)))

theorem selectedV7253Face (l : List (Fin (n+1))) (x : D n) (i : Fin (n+1))
    (h : i ∉ l) (e : x.val i = 0) : (tile253 l x).val i = 0 := by
  induction l with
  | nil => exact e
  | cons j l ih =>
    simp only [List.mem_cons,not_or] at h
    rw [tile253,selectedV7253Coordinate,ih h.2]
    simp [vertex253,h.1]

theorem selectedV7253Difference (l : List (Fin (n+1))) (x y : D n) (i : Fin (n+1)) :
    (tile253 l x).val i - (tile253 l y).val i =
      ratio253 n ^ l.length * (x.val i - y.val i) := by
  induction l with
  | nil => simp [tile253]
  | cons j l ih =>
    rw [tile253,tile253,selectedV7253Coordinate,selectedV7253Coordinate,
      add_sub_add_left_eq_sub,← mul_sub,ih,List.length_cons,pow_succ]
    ring

theorem selectedV7253Mesh (l : List (Fin (n+1))) (x y : D n) :
    dist (tile253 l x) (tile253 l y) ≤ ratio253 n ^ l.length := by
  have t := pow_nonneg (selectedV7253Ratio n).1.le l.length
  change dist (tile253 l x).val (tile253 l y).val ≤ _
  apply (dist_pi_le_iff t).mpr
  intro i
  rw [Real.dist_eq,selectedV7253Difference,abs_mul,abs_of_nonneg t]
  apply mul_le_of_le_one_right t
  rw [abs_le]
  constructor <;> linarith [selectedV7252Unit x i,selectedV7252Unit y i,
    x.property.1 i,y.property.1 i]

variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7253Small {J : Type} (s : C(D n,Z)) (V : J → Set Z)
    (h : ∀ j, IsOpen (V j)) (a : ∀ x, ∃ j, s x ∈ V j) :
    ∃ m : ℕ, ∀ l : List (Fin (n+1)), m ≤ l.length →
      ∃ j, Set.range (s ∘ tile253 l) ⊆ V j := by
  have c : (Set.univ : Set (D n)) ⊆ ⋃ j, s ⁻¹' V j := by
    intro x _
    exact Set.mem_iUnion.mpr (a x)
  obtain ⟨d,hd,g⟩ := lebesgue_number_lemma_of_metric isCompact_univ
    (fun j => (h j).preimage s.continuous) c
  obtain ⟨m,b⟩ := Filter.eventually_atTop.1
    ((tendsto_pow_atTop_nhds_zero_of_lt_one (selectedV7253Ratio n).1.le
      (selectedV7253Ratio n).2).eventually (gt_mem_nhds hd))
  refine ⟨m,?_⟩
  intro l e
  obtain ⟨j,r⟩ := g (tile253 l (center251 n)) (Set.mem_univ _)
  refine ⟨j,?_⟩
  rintro _ ⟨x,rfl⟩
  exact r (Metric.mem_ball.mpr ((selectedV7253Mesh l x _).trans_lt (b _ e)))

theorem selectedV7253Relative (s : C(D n,Z)) (l : List (Fin (n+1))) :
    ∃ H : C(I × D n,Z), (∀ x, H (0,x) = s x) ∧ (∀ x, H (1,x) = s (tile253 l x)) ∧
      (∀ t x, tile253 l x = x → H (t,x) = s x) ∧ Set.range H ⊆ Set.range s := by
  exact selectedV7252Homotopy s (ContinuousMap.id _) ⟨_,selectedV7253Continuous l⟩
    {x | tile253 l x = x} (fun _ e => Eq.symm e)
end Covers

section Edges
abbrev Cell253 := Σ m : ℕ, Σ _e : Labels252, D m
noncomputable def read253 (z : Cell253) : Real252 :=
  chart252 z.1 (path252 z.2.1) z.2.2
def nerve253 := Quotient (Setoid.ker read253)
noncomputable def edgeCell253 (m : ℕ) (e : Labels252) (t : D m) : nerve253 :=
  Quotient.mk (Setoid.ker read253) ⟨m,e,t⟩
noncomputable def forget253 : nerve253 → Real252 :=
  Quotient.lift read253 (fun _ _ h => h)

theorem selectedV7253Identify (x y : Cell253) :
    Quotient.mk (Setoid.ker read253) x = Quotient.mk (Setoid.ker read253) y ↔
      read253 x = read253 y := ⟨Quotient.exact,Quotient.sound⟩

theorem selectedV7253Bijective : Function.Bijective forget253 := by
  constructor
  · intro x y
    refine Quotient.inductionOn₂ x y ?_
    intro u v h
    exact Quotient.sound h
  intro z
  obtain ⟨m,e,t,h⟩ := selectedV7252Coverage z
  exact ⟨edgeCell253 m e t,h⟩

instance : TopologicalSpace nerve253 where
  IsOpen s := ∀ m e, IsOpen (edgeCell253 m e ⁻¹' s)
  isOpen_univ := by intro m e; simp
  isOpen_inter := by intro s t h g m e; exact (h m e).inter (g m e)
  isOpen_sUnion := by
    intro S h m e
    rw [Set.preimage_sUnion]
    exact isOpen_biUnion (fun s a => h s a m e)

noncomputable def edgeEquiv253 : nerve253 ≃ Real252 :=
  Equiv.ofBijective forget253 selectedV7253Bijective

theorem selectedV7253Chart (m : ℕ) (b : Labels252) :
    edgeEquiv253.symm ∘ chart252 m b = edgeCell253 m (edge252 b) := by
  funext t
  apply edgeEquiv253.injective
  rw [Function.comp_apply,Equiv.apply_symm_apply]
  exact (congrFun (selectedV7252Normalize m b) t).symm

noncomputable def edgeHomeo253 : nerve253 ≃ₜ Real252 where
  toEquiv := edgeEquiv253
  continuous_toFun := by
    apply continuous_def.mpr
    intro s h m e
    exact (selectedV7252Continuous m (path252 e)).isOpen_preimage s h
  continuous_invFun := by
    apply continuous_def.mpr
    intro s h m b
    change IsOpen (chart252 m b ⁻¹' (edgeEquiv253.symm ⁻¹' s))
    rw [← Set.preimage_comp,selectedV7253Chart]
    exact h m (edge252 b)

theorem selectedV7253Skeletal (m p : ℕ) (e : Labels252) :
    Set.range (edgeCell253 m e) ⊆ edgeHomeo253 ⁻¹' layer252 p ↔
      skeleton248 p (trace249 (m+1) (path252 e)) := by
  rw [← selectedV7252Level]
  constructor
  · rintro h _ ⟨t,rfl⟩
    exact h ⟨t,rfl⟩
  rintro h _ ⟨t,rfl⟩
  exact h ⟨t,rfl⟩

theorem selectedV7253Tiles (m p r : ℕ) (b : Labels252) :
    (∀ l : List (Fin (m+1)), l.length = r →
      Set.range (chart252 m b ∘ tile253 l) ⊆ layer252 p) ↔
      skeleton248 p (trace249 (m+1) b) := by
  rw [← selectedV7252Level]
  constructor
  · rintro h _ ⟨t,rfl⟩
    obtain ⟨l,g,y,rfl,_⟩ := selectedV7253Cover t r
    exact h l g ⟨y,rfl⟩
  rintro h l _ _ ⟨t,rfl⟩
  exact h ⟨tile253 l t,rfl⟩

theorem selectedV7253Test (k i : ℤ) (F : sections251 k) (r : ℕ) :
    F ∈ relative251 k i ↔
      ∀ m s b (p : ℕ), (p:ℤ) < i →
        (∀ l : List (Fin (m+1)), l.length = r →
          Set.range (chart252 m b ∘ tile253 l) ⊆ layer252 p) → F.val m s b = 0 := by
  rw [selectedV7252Relative]
  simp only [selectedV7253Tiles,selectedV7252Level]
end Edges

section Comparison
variable {M N : Type} [AddCommGroup M] [AddCommGroup N]
variable {S : Tower245 M} {T : Tower245 N} (F : FilterMap245 S T)

def coneExact253 (i : ℤ) :=
  ∀ x : cycle245 S 0 i, ∀ y ∈ T.level i, F.f x.val - T.delta y ∈ T.level (i+1) →
    ∃ u ∈ S.level i, ∃ v ∈ T.level i,
      x.val - S.delta u ∈ S.level (i+1) ∧ y - F.f u - T.delta v ∈ T.level (i+1)

theorem selectedV7253Mono (i : ℤ) (h : coneExact253 F i) :
    Function.Injective (pageMap245 F 0 i) := by
  apply (injective_iff_map_eq_zero _).mpr
  intro x e
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 S 0 i) x
  change pageClass245 T 0 i (onCycle245 F 0 i z) = 0 at e
  change pageClass245 S 0 i z = 0
  rw [selectedV7245Boundary] at e ⊢
  obtain ⟨y,a,b⟩ := e
  obtain ⟨u,c,_,_,d,_⟩ := h z y (by simpa using a) b
  exact ⟨u,by simpa using c,d⟩

theorem selectedV7253Onto (i : ℤ) (h : coneExact253 F i) :
    Function.Surjective (pageMap245 F 0 i) := by
  intro y
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 T 0 i) y
  have a : F.f (0 : cycle245 S 0 i).val - T.delta z.val ∈ T.level (i+1) := by
    change F.f 0 - T.delta z.val ∈ _
    rw [map_zero,zero_sub]
    exact (T.level _).neg_mem (by simpa using z.property.2)
  obtain ⟨u,c,v,d,e,g⟩ := h 0 z.val z.property.1 a
  have b : S.delta u ∈ S.level (i+1) := by
    change 0 - S.delta u ∈ S.level (i+1) at e
    simpa using e
  let x : cycle245 S 0 i := ⟨u,c,by change S.delta u ∈ S.level _; simpa using b⟩
  refine ⟨pageClass245 S 0 i x,?_⟩
  change pageClass245 T 0 i (onCycle245 F 0 i x) = pageClass245 T 0 i z
  symm
  rw [← sub_eq_zero,← map_sub,selectedV7245Boundary]
  exact ⟨v,by simpa using d,g⟩

theorem selectedV7253Pages (h : ∀ i, coneExact253 F i) (r : ℕ) :
    ∃ e : ∀ i, Page245 S r i ≃+ Page245 T r i,
      (∀ i x, e i x = pageMap245 F r i x) ∧
      ∀ i x, pageD245 T r i (e i x) = e (i+r+1) (pageD245 S r i x) :=
  selectedV7246Comparison F 0
    (fun i => ⟨selectedV7253Mono F i (h i),selectedV7253Onto F i (h i)⟩) r (Nat.zero_le _)
end Comparison


#print axioms selectedV7253Ratio
#print axioms selectedV7253Coordinate
#print axioms selectedV7253Largest
#print axioms selectedV7253Inverse
#print axioms selectedV7253Cover
#print axioms selectedV7253Continuous
#print axioms selectedV7253Face
#print axioms selectedV7253Difference
#print axioms selectedV7253Mesh
#print axioms selectedV7253Small
#print axioms selectedV7253Relative
#print axioms selectedV7253Identify
#print axioms selectedV7253Bijective
#print axioms selectedV7253Chart
#print axioms selectedV7253Skeletal
#print axioms selectedV7253Tiles
#print axioms selectedV7253Test
#print axioms selectedV7253Mono
#print axioms selectedV7253Onto
#print axioms selectedV7253Pages
end
end KUOS.Architecture.QiC60KanV7253
