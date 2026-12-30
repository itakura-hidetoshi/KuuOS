import KUOS.Architecture.QiC60KanV7_219

/-! The geometric obstruction on the complete boundary of the triangular prism.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7220
open KUOS.Architecture.QiC60KanV7219
open KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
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
set_option maxHeartbeats 1000000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆


local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "J₈" => stdSimplexHomeomorphUnitInterval


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "δ₆" => SimplexCategory.δ
local notation "par₆" => selectedV7120Parity
local notation "vec₆" => selectedV7120Vector
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "d₈" => selectedV7138Winding
local notation "w₀" => selectedV7130Sphere


local notation "D₀" => selectedV7128Face
abbrev Prism220 := S₆ 2 × S₆ 1
abbrev Index220 := Fin 3 ⊕ Fin 2
def weight220 (p : Prism220) : Index220 → ℝ :=
  Sum.elim (fun i => 3 * p.1.val i) (fun j => 2 * p.2.val j)
def shell220 : Set Prism220 := {p | ∃ i, weight220 p i = 0}
abbrev Shell220 := ↥shell220

theorem selectedV7220Point (p q : Prism220) (h : ∀ i, weight220 p i = weight220 q i) :
    p = q := by
  apply Prod.ext
  · apply Subtype.ext
    funext i
    have e := h (.inl i)
    change 3 * p.1.val i = 3 * q.1.val i at e
    linarith
  apply Subtype.ext
  funext i
  have e := h (.inr i)
  change 2 * p.2.val i = 2 * q.2.val i at e
  linarith

theorem selectedV7220Positive (p : Prism220) (i : Index220) : 0 ≤ weight220 p i := by
  cases i with
  | inl i => exact mul_nonneg (by norm_num) (p.1.property.1 i)
  | inr i => exact mul_nonneg (by norm_num) (p.2.property.1 i)

theorem selectedV7220Closed : IsClosed shell220 := by
  have c (i : Index220) : Continuous (fun p : Prism220 => weight220 p i) := by
    cases i with
    | inl i => exact continuous_const.mul ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_fst))
    | inr i => exact continuous_const.mul ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_snd))
  rw [show shell220 = ⋃ i : Index220, setOf (fun p : Prism220 => weight220 p i = 0) by
    ext p; simp [shell220]]
  exact isClosed_iUnion_of_finite (fun i => isClosed_eq (c i) continuous_const)

local instance : CompactSpace Shell220 := isCompact_iff_compactSpace.mp
  selectedV7220Closed.isCompact

def ray220 (p : Prism220) (t : I) : Prism220 :=
  (⟨fun i => (1-t.val)/3 + t.val*p.1.val i,by
      constructor
      · intro i
        exact add_nonneg (div_nonneg (sub_nonneg.mpr t.property.2) (by norm_num))
          (mul_nonneg t.property.1 (p.1.property.1 i))
      have h := p.1.property.2
      rw [Fin.sum_univ_three] at h ⊢
      linarith [congrArg (fun a : ℝ => t.val*a) h]⟩,
   ⟨fun i => (1-t.val)/2 + t.val*p.2.val i,by
      constructor
      · intro i
        exact add_nonneg (div_nonneg (sub_nonneg.mpr t.property.2) (by norm_num))
          (mul_nonneg t.property.1 (p.2.property.1 i))
      have h := p.2.property.2
      rw [Fin.sum_univ_two] at h ⊢
      linarith [congrArg (fun a : ℝ => t.val*a) h]⟩)

def cone220 : C(I × Shell220,Prism220) :=
  ⟨fun u => ray220 u.2.val u.1,by
    unfold ray220
    apply Continuous.prodMk
    · apply Continuous.subtype_mk
      apply continuous_pi
      intro i
      exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).div_const _).add
        ((continuous_subtype_val.comp continuous_fst).mul ((continuous_apply i).comp
          (continuous_subtype_val.comp (continuous_fst.comp (continuous_subtype_val.comp continuous_snd)))))
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).div_const _).add
      ((continuous_subtype_val.comp continuous_fst).mul ((continuous_apply i).comp
        (continuous_subtype_val.comp (continuous_snd.comp (continuous_subtype_val.comp continuous_snd)))))⟩

theorem selectedV7220Ray (p : Shell220) (t : I) (i : Index220) :
    weight220 (cone220 (t,p)) i = 1-t.val+t.val*weight220 p.val i := by
  cases i <;> simp only [weight220,cone220,ContinuousMap.coe_mk,ray220,Sum.elim_inl,Sum.elim_inr] <;> ring

theorem selectedV7220End (p : Shell220) : cone220 (1,p) = p.val := by
  apply selectedV7220Point
  intro i
  rw [selectedV7220Ray]
  simp

theorem selectedV7220Start (p q : Shell220) : cone220 (0,p) = cone220 (0,q) := by
  apply selectedV7220Point
  intro i
  rw [selectedV7220Ray,selectedV7220Ray]
  simp

theorem selectedV7220Order {p q : Shell220} {t s : I} (h : cone220 (t,p) = cone220 (s,q)) :
    t ≤ s := by
  obtain ⟨i,e⟩ := p.property
  have a := congrArg (fun u => weight220 u i) h
  change weight220 (cone220 (t,p)) i = weight220 (cone220 (s,q)) i at a
  rw [selectedV7220Ray,selectedV7220Ray,e] at a
  change t.val ≤ s.val
  linarith [mul_nonneg s.property.1 (selectedV7220Positive q.val i)]

theorem selectedV7220Fibres {a b : I × Shell220} (h : cone220 a = cone220 b) :
    a = b ∨ (a.1 = 0 ∧ b.1 = 0) := by
  obtain ⟨t,p⟩ := a
  obtain ⟨s,q⟩ := b
  have e := le_antisymm (selectedV7220Order h) (selectedV7220Order h.symm)
  subst s
  by_cases ht : t = 0
  · exact .inr ⟨ht,ht⟩
  left
  refine Prod.ext rfl (Subtype.ext (selectedV7220Point p.val q.val ?_))
  intro i
  have k := congrArg (fun u => weight220 u i) h
  change weight220 (cone220 (t,p)) i = weight220 (cone220 (t,q)) i at k
  rw [selectedV7220Ray,selectedV7220Ray] at k
  exact mul_left_cancel₀ (show t.val ≠ 0 from fun w => ht (Subtype.ext w)) (add_left_cancel k)


theorem selectedV7220Tip : Nonempty Shell220 :=
  ⟨⟨(V₆ 0,V₆ 0),Sum.inr 1,by
    change 2 * (V₆ 0 : S₆ 1).val 1 = 0
    rw [show (V₆ 0 : S₆ 1).val 1 = 0 from Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ),mul_zero]⟩⟩

theorem selectedV7220Onto : Function.Surjective cone220 := by
  intro p
  obtain ⟨i,_,hi⟩ := Finset.exists_min_image Finset.univ (weight220 p) Finset.univ_nonempty
  let m := weight220 p i
  have low (j : Fin 3) : m ≤ 3 * p.1.val j := hi (.inl j) (Finset.mem_univ _)
  have up (j : Fin 2) : m ≤ 2 * p.2.val j := hi (.inr j) (Finset.mem_univ _)
  have a := p.1.property.2
  have b := p.2.property.2
  rw [Fin.sum_univ_three] at a
  rw [Fin.sum_univ_two] at b
  have hm : m ≤ 1 := by linarith [up 0,up 1]
  rcases hm.eq_or_lt with e|e
  · obtain ⟨q⟩ := selectedV7220Tip
    refine ⟨(0,q),selectedV7220Point _ _ ?_⟩
    intro j
    rw [selectedV7220Ray]
    simp only [show (0 : I).val = 0 from rfl,sub_zero,zero_mul,add_zero]
    cases j with
    | inl j =>
      change 1 = 3 * p.1.val j
      fin_cases j
      · change 1 = 3 * p.1.val 0
        linarith [low 0,low 1,low 2]
      · change 1 = 3 * p.1.val 1
        linarith [low 0,low 1,low 2]
      change 1 = 3 * p.1.val 2
      linarith [low 0,low 1,low 2]
    | inr j =>
      change 1 = 2 * p.2.val j
      fin_cases j <;> norm_num <;> linarith [up 0,up 1]
  have d : 0 < 1-m := sub_pos.mpr e
  let t : I := ⟨1-m,d.le,sub_le_self _ (selectedV7220Positive p i)⟩
  let q : Prism220 :=
    (⟨fun j => (p.1.val j - m/3)/(1-m),by
        constructor
        · exact fun j => div_nonneg (by linarith [low j]) d.le
        rw [Fin.sum_univ_three,← add_div,← add_div,div_eq_iff d.ne']
        linarith⟩,
     ⟨fun j => (p.2.val j - m/2)/(1-m),by
        constructor
        · exact fun j => div_nonneg (by linarith [up j]) d.le
        rw [Fin.sum_univ_two,← add_div,div_eq_iff d.ne']
        linarith⟩)
  have eqn (j : Index220) : t.val * weight220 q j = weight220 p j - m := by
    cases j with
    | inl j =>
      change (1-m)*(3*((p.1.val j - m/3)/(1-m))) = 3*p.1.val j - m
      rw [mul_left_comm,mul_div_cancel₀ _ d.ne']
      ring
    | inr j =>
      change (1-m)*(2*((p.2.val j - m/2)/(1-m))) = 2*p.2.val j - m
      rw [mul_left_comm,mul_div_cancel₀ _ d.ne']
      ring
  have w : weight220 q i = 0 :=
    (mul_eq_zero.mp ((eqn i).trans (sub_self m))).resolve_left d.ne'
  refine ⟨(t,⟨q,i,w⟩),selectedV7220Point _ _ ?_⟩
  intro j
  rw [selectedV7220Ray]
  change 1-(1-m)+t.val*weight220 q j = _
  rw [eqn]
  ring

theorem selectedV7220Descend {A B : Type} [TopologicalSpace A] [TopologicalSpace B]
    [CompactSpace A] [T2Space B] (f : C(A,B)) (hf : Function.Surjective f)
    (g : C(A,X₀)) (hg : ∀ a b, f a = f b → g a = g b) :
    ∃ F : C(B,X₀), ∀ a, F (f a) = g a := by
  have surj := hf
  choose r hr using surj
  have e (a : A) : g (r (f a)) = g a := hg _ _ (hr _)
  have c : Continuous (fun b => g (r b)) := by
    apply (f.continuous.isClosedMap.isQuotientMap f.continuous hf).continuous_iff.mpr
    rw [show (fun b => g (r b)) ∘ f = ⇑g from funext e]
    exact g.continuous
  exact ⟨⟨_,c⟩,e⟩

def null220 (g : C(Shell220,X₀)) : Prop :=
  ∃ H : C(I × Shell220,X₀), (∀ p q, H (0,p) = H (0,q)) ∧ ∀ p, H (1,p) = g p

theorem selectedV7220Cone (g : C(Shell220,X₀)) :
    null220 g ↔ ∃ F : C(Prism220,X₀), ∀ p : Shell220, F p.val = g p := by
  constructor
  · rintro ⟨H,a,b⟩
    obtain ⟨F,h⟩ := selectedV7220Descend cone220 selectedV7220Onto H (by
      rintro ⟨t,p⟩ ⟨s,q⟩ e
      rcases selectedV7220Fibres e with k|⟨u,v⟩
      · exact congrArg H k
      change t = 0 at u
      change s = 0 at v
      subst t
      subst s
      exact a p q)
    refine ⟨F,fun p => ?_⟩
    exact (congrArg F (selectedV7220End p).symm).trans ((h (1,p)).trans (b p))
  rintro ⟨F,h⟩
  exact ⟨F.comp cone220,fun p q => congrArg F (selectedV7220Start p q),
    fun p => (congrArg F (selectedV7220End p)).trans (h p)⟩

def skip220 (i : Fin 3) (j : Fin 2) : Fin 3 := (δ₆ i).toOrderHom j

theorem selectedV7220Skip :
    (∀ i, skip220 i 0 ≠ skip220 i 1 ∧ skip220 i 0 ≠ i ∧ skip220 i 1 ≠ i) ∧
    (∀ i j, j = i ∨ j = skip220 i 0 ∨ j = skip220 i 1) := by decide

theorem selectedV7220Face (i : Fin 3) (y : S₆ 1) :
    (D₀ i y).val i = 0 ∧ ∀ j, (D₀ i y).val (skip220 i j) = y.val j := by
  have calc' (k : Fin 3) : (D₀ i y).val k =
      (if skip220 i 0 = k then y.val 0 else 0) + (if skip220 i 1 = k then y.val 1 else 0) := by
    change FunOnFinite.linearMap ℝ ℝ (skip220 i) y.val k = _
    rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter,Fin.sum_univ_two]
  obtain ⟨a,b,c⟩ := selectedV7220Skip.1 i
  constructor
  · simp [calc',b,c]
  intro j
  fin_cases j
  · simpa [a.symm] using calc' (skip220 i 0)
  simpa [a] using calc' (skip220 i 1)

theorem selectedV7220Cover (p : S₆ 2) (i : Fin 3) (h : p.val i = 0) :
    ∃ y, D₀ i y = p := by
  let y : S₆ 1 := ⟨fun j => p.val (skip220 i j),fun j => p.property.1 _,by
    have u := p.property.2
    rw [Fin.sum_univ_three] at u
    rw [Fin.sum_univ_two]
    fin_cases i
    · change p.val 0 = 0 at h
      change p.val 1 + p.val 2 = 1
      linarith
    · change p.val 1 = 0 at h
      change p.val 0 + p.val 2 = 1
      linarith
    change p.val 2 = 0 at h
    change p.val 0 + p.val 1 = 1
    linarith⟩
  refine ⟨y,Subtype.ext (funext fun j => ?_)⟩
  rcases selectedV7220Skip.2 i j with rfl|rfl|rfl
  · exact (selectedV7220Face _ _).1.trans h.symm
  · exact (selectedV7220Face _ _).2 0
  exact (selectedV7220Face _ _).2 1

theorem selectedV7220Vertex (y : S₆ 1) (j : Fin 2) (h : y.val j = 0) :
    ∃ k : Fin 2, y = V₆ k := by
  have u := y.property.2
  rw [Fin.sum_univ_two] at u
  have e (k l : Fin 2) : (V₆ k : S₆ 1).val l = if l = k then 1 else 0 := by
    by_cases t : l = k
    · subst l
      rw [if_pos rfl]
      exact Pi.single_eq_same _ _
    rw [if_neg t]
    exact Pi.single_eq_of_ne t _
  fin_cases j
  · refine ⟨1,Subtype.ext (funext fun k => ?_)⟩
    rw [e]
    fin_cases k <;> norm_num at h ⊢ <;> linarith
  refine ⟨0,Subtype.ext (funext fun k => ?_)⟩
  rw [e]
  fin_cases k <;> norm_num at h ⊢ <;> linarith

theorem selectedV7220Cross {i j : Fin 3} {y w : S₆ 1}
    (h : D₀ i y = D₀ j w) (a : i ≠ j) : ∃ k : Fin 2, y = V₆ k := by
  have b : (D₀ i y).val j = 0 := by rw [h]; exact (selectedV7220Face j w).1
  rcases selectedV7220Skip.2 i j with t|t|t
  · exact (a t.symm).elim
  · rw [t,(selectedV7220Face i y).2] at b
    exact selectedV7220Vertex y _ b
  rw [t,(selectedV7220Face i y).2] at b
  exact selectedV7220Vertex y _ b

variable (L : Layer219) (x : Y₇ _⦋2⦌) (z : ℤ)

theorem selectedV7220Seam {i j : Fin 3} {y w : S₆ 1} (s : S₆ 1)
    (h : D₀ i y = D₀ j w) : (rim219 L x i).2 (y,s) = (rim219 L x j).2 (w,s) := by
  by_cases a : i = j
  · subst j
    have b : y = w := by
      apply Subtype.ext
      funext k
      rw [← (selectedV7220Face i y).2 k,← (selectedV7220Face i w).2 k,h]
    rw [b]
  obtain ⟨k,rfl⟩ := selectedV7220Cross h a
  obtain ⟨l,rfl⟩ := selectedV7220Cross h.symm (Ne.symm a)
  rw [selectedV7128Vertex,selectedV7128Vertex] at h
  have u : skip220 i k = skip220 j l := by
    by_contra b
    have e := congrArg (fun p : S₆ 2 => p.val (skip220 i k)) h
    change (V₆ (skip220 i k) : S₆ 2).val (skip220 i k) =
      (V₆ (skip220 j l) : S₆ 2).val (skip220 i k) at e
    have diag (m : Fin 3) : (V₆ m : S₆ 2).val m = 1 := by
      exact Pi.single_eq_same _ _
    have off (m n : Fin 3) (hm : m ≠ n) : (V₆ n : S₆ 2).val m = 0 := by
      exact Pi.single_eq_of_ne hm _
    rw [diag,off _ _ b] at e
    exact one_ne_zero e
  have e : interval219 (J₈ s) = s := (J₈).symm_apply_apply s
  rw [← e,selectedV7219Rim,selectedV7219Rim]
  exact congrArg (fun n => track219 L x n (J₈ s)) u

theorem selectedV7220Bottom (i : Fin 3) (y : S₆ 1) :
    (rim219 L x i).2 (y,V₆ 0) = R₉ N₆ (tile219 L x z) (D₀ i y) := by
  have h : valid217 (face219 x i) (rim219 L x i) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  have a : fits219 L x (tile219 L x z) := ((tiles219 L x).symm z).property
  refine (h.1 y).trans ?_
  rw [← a i]
  exact selectedV7143Unit N₆ (δ₆ i) (tile219 L x z) y

theorem selectedV7220Top (i : Fin 3) (y : S₆ 1) :
    (rim219 L x i).2 (y,V₆ 1) = geo213 x (D₀ i y) := by
  have h : valid217 (face219 x i) (rim219 L x i) :=
    L.ok _ (Nat.lt_succ_of_le (selectedV7217Rank _))
  exact h.2 y

abbrev Panels220 := S₆ 2 ⊕ (S₆ 2 ⊕ (Fin 3 × S₆ 1 × S₆ 1))
def enter220 : Panels220 → Prism220 :=
  Sum.elim (fun y => (y,V₆ 0)) (Sum.elim (fun y => (y,V₆ 1))
    (fun p => (D₀ p.1 p.2.1,p.2.2)))

theorem selectedV7220Enter (a : Panels220) : enter220 a ∈ shell220 := by
  rcases a with y|y|⟨i,y,t⟩
  · refine ⟨.inr 1,?_⟩
    change 2 * (V₆ 0 : S₆ 1).val 1 = 0
    exact mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (1 : Fin 2) ≠ 0) (1 : ℝ))
  · refine ⟨.inr 0,?_⟩
    change 2 * (V₆ 1 : S₆ 1).val 0 = 0
    exact mul_eq_zero_of_right _ (Pi.single_eq_of_ne (by decide : (0 : Fin 2) ≠ 1) (1 : ℝ))
  exact ⟨.inl i,mul_eq_zero_of_right _ (selectedV7220Face i y).1⟩

def cover220 : C(Panels220,Shell220) :=
  ⟨fun a => ⟨enter220 a,selectedV7220Enter a⟩,by
    apply Continuous.subtype_mk
    refine continuous_sum_dom.mpr ⟨continuous_id.prodMk continuous_const,?_⟩
    refine continuous_sum_dom.mpr ⟨continuous_id.prodMk continuous_const,?_⟩
    apply continuous_prod_of_discrete_left.mpr
    intro i
    exact ((D₀ i).continuous.comp continuous_fst).prodMk continuous_snd⟩

theorem selectedV7220CoverOnto : Function.Surjective cover220 := by
  rintro ⟨⟨y,t⟩,i,h⟩
  cases i with
  | inl i =>
    change 3 * y.val i = 0 at h
    obtain ⟨u,rfl⟩ := selectedV7220Cover y i ((mul_eq_zero.mp h).resolve_left (by norm_num))
    exact ⟨.inr (.inr (i,u,t)),Subtype.ext rfl⟩
  | inr i =>
    change 2 * t.val i = 0 at h
    obtain ⟨k,rfl⟩ := selectedV7220Vertex t i ((mul_eq_zero.mp h).resolve_left (by norm_num))
    fin_cases k
    · exact ⟨.inl y,Subtype.ext rfl⟩
    exact ⟨.inr (.inl y),Subtype.ext rfl⟩

def panels220 : C(Panels220,X₀) :=
  ⟨Sum.elim (R₉ N₆ (tile219 L x z)) (Sum.elim (geo213 x)
    (fun p => (rim219 L x p.1).2 p.2)),by
    refine continuous_sum_dom.mpr ⟨(R₉ N₆ (tile219 L x z)).continuous,?_⟩
    refine continuous_sum_dom.mpr ⟨(geo213 x).continuous,?_⟩
    apply continuous_prod_of_discrete_left.mpr
    intro i
    exact (rim219 L x i).2.continuous⟩

theorem selectedV7220Paste (a b : Panels220) (e : cover220 a = cover220 b) :
    panels220 L x z a = panels220 L x z b := by
  have h : enter220 a = enter220 b := congrArg Subtype.val e
  have ne : (V₆ 0 : S₆ 1) ≠ V₆ 1 := by
    intro k
    have w := congrArg (⇑J₈) k
    rw [stdSimplexHomeomorphUnitInterval_zero,stdSimplexHomeomorphUnitInterval_one] at w
    exact zero_ne_one w
  rcases a with y|y|⟨i,y,t⟩ <;> rcases b with w|w|⟨j,w,s⟩ <;>
    simp only [enter220,Sum.elim_inl,Sum.elim_inr,Prod.mk.injEq] at h
  · exact congrArg (R₉ N₆ (tile219 L x z)) h.1
  · exact (ne h.2).elim
  · obtain ⟨rfl,rfl⟩ := h
    exact (selectedV7220Bottom L x z j w).symm
  · exact (ne h.2.symm).elim
  · exact congrArg (geo213 x) h.1
  · obtain ⟨rfl,rfl⟩ := h
    exact (selectedV7220Top L x j w).symm
  · obtain ⟨rfl,rfl⟩ := h
    exact selectedV7220Bottom L x z i y
  · obtain ⟨rfl,rfl⟩ := h
    exact selectedV7220Top L x i y
  obtain ⟨a,rfl⟩ := h
  exact selectedV7220Seam L x t a

def boundary220 : C(Shell220,X₀) :=
  (selectedV7220Descend cover220 selectedV7220CoverOnto (panels220 L x z)
    (selectedV7220Paste L x z)).choose

theorem selectedV7220Trace (a : Panels220) :
    boundary220 L x z (cover220 a) = panels220 L x z a :=
  (selectedV7220Descend cover220 selectedV7220CoverOnto (panels220 L x z)
    (selectedV7220Paste L x z)).choose_spec a

theorem selectedV7220Exact :
    film219 L x z ↔ null220 (boundary220 L x z) := by
  rw [selectedV7220Cone]
  constructor
  · rintro ⟨F,h,e⟩
    refine ⟨F,fun p => ?_⟩
    obtain ⟨a,rfl⟩ := selectedV7220CoverOnto p
    rw [selectedV7220Trace]
    rcases a with y|y|⟨i,y,t⟩
    · exact h.1 y
    · exact h.2 y
    exact (ContinuousMap.congr_fun (e i) (y,t)).symm
  rintro ⟨F,h⟩
  have k (a : Panels220) := (h (cover220 a)).trans (selectedV7220Trace L x z a)
  refine ⟨F,⟨fun y => k (.inl y),fun y => k (.inr (.inl y))⟩,?_⟩
  intro i
  apply ContinuousMap.ext
  intro u
  exact (k (.inr (.inr (i,u)))).symm

theorem selectedV7220Criterion : faces217 scheme217 1 ↔
    ∀ (M : Layer219) (q : (Y₇).nonDegenerate 2), ∃ n, null220 (boundary220 M q.val n) := by
  simp only [selectedV7219Criterion,selectedV7220Exact]

theorem selectedV7220Correction (D : ℤ → M₂)
    (step : ∀ n, d₈ (D (n+1)) = d₈ (D n) + 1)
    (detect : ∀ n, D n = 0 → null220 (boundary220 L x n)) :
    film219 L x (-(d₈ (D 0))) :=
  selectedV7219Correction L x D step (fun n h => (selectedV7220Exact L x n).mpr (detect n h))

def pole220 : Shell220 := cover220 (.inl (V₆ 0))

theorem selectedV7220Pole : boundary220 L x z pole220 = o₀ :=
  (selectedV7220Trace L x z (.inl (V₆ 0))).trans (selectedV7133Vertex _ 0)

def segment220 {n : ℕ} (a : S₆ n) : C(I × S₆ n,S₆ n) :=
  ⟨fun u => ⟨(1-u.1.val) • a.val + u.1.val • u.2.val,
    (convex_stdSimplex ℝ (Fin (n+1))) a.property u.2.property
      (sub_nonneg.mpr u.1.property.2) u.1.property.1 (sub_add_cancel _ _)⟩,by
    apply Continuous.subtype_mk
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).smul continuous_const).add
      ((continuous_subtype_val.comp continuous_fst).smul (continuous_subtype_val.comp continuous_snd))⟩

theorem selectedV7220Segment {n : ℕ} (a b : S₆ n) (t : I) :
    segment220 a (0,b) = a ∧ segment220 a (1,b) = b ∧ segment220 a (t,a) = a := by
  refine ⟨Subtype.ext ?_,Subtype.ext ?_,Subtype.ext ?_⟩
  · change (1-(0 : I).val) • a.val + (0 : I).val • b.val = a.val
    simp
  · change (1-(1 : I).val) • a.val + (1 : I).val • b.val = b.val
    simp
  change (1-t.val) • a.val + t.val • a.val = a.val
  rw [← add_smul,sub_add_cancel,one_smul]

def based220 (g : C(Shell220,X₀)) : Prop :=
  ∃ H : C(I × Shell220,X₀), (∀ p, H (0,p) = o₀) ∧ (∀ p, H (1,p) = g p) ∧
    ∀ t, H (t,pole220) = o₀

theorem selectedV7220Based : film219 L x z ↔ based220 (boundary220 L x z) := by
  rw [selectedV7220Exact]
  constructor
  · intro h
    obtain ⟨F,f⟩ := (selectedV7220Cone _).mp h
    let a := pole220.val
    let G : C(I × Shell220,Prism220) :=
      ⟨fun u => (segment220 a.1 (u.1,u.2.val.1),segment220 a.2 (u.1,u.2.val.2)),by
        exact ((segment220 a.1).continuous.comp (continuous_fst.prodMk
          (continuous_fst.comp (continuous_subtype_val.comp continuous_snd)))).prodMk
          ((segment220 a.2).continuous.comp (continuous_fst.prodMk
          (continuous_snd.comp (continuous_subtype_val.comp continuous_snd))))⟩
    have e : F a = o₀ := (f pole220).trans (selectedV7220Pole L x z)
    refine ⟨F.comp G,fun p => ?_,fun p => ?_,fun t => ?_⟩
    · exact (congrArg F (show G (0,p) = a from Prod.ext
        (selectedV7220Segment a.1 p.val.1 0).1 (selectedV7220Segment a.2 p.val.2 0).1)).trans e
    · exact (congrArg F (show G (1,p) = p.val from Prod.ext
        (selectedV7220Segment a.1 p.val.1 1).2.1 (selectedV7220Segment a.2 p.val.2 1).2.1)).trans (f p)
    exact (congrArg F (show G (t,pole220) = a from Prod.ext
      (selectedV7220Segment a.1 a.1 t).2.2 (selectedV7220Segment a.2 a.2 t).2.2)).trans e
  rintro ⟨H,h,k,_⟩
  exact ⟨H,fun p q => (h p).trans (h q).symm,k⟩

#print axioms selectedV7220Point
#print axioms selectedV7220Positive
#print axioms selectedV7220Closed
#print axioms selectedV7220Ray
#print axioms selectedV7220End
#print axioms selectedV7220Start
#print axioms selectedV7220Order
#print axioms selectedV7220Fibres
#print axioms selectedV7220Tip
#print axioms selectedV7220Onto
#print axioms selectedV7220Descend
#print axioms selectedV7220Cone
#print axioms selectedV7220Skip
#print axioms selectedV7220Face
#print axioms selectedV7220Cover
#print axioms selectedV7220Vertex
#print axioms selectedV7220Cross
#print axioms selectedV7220Seam
#print axioms selectedV7220Bottom
#print axioms selectedV7220Top
#print axioms selectedV7220Enter
#print axioms selectedV7220CoverOnto
#print axioms selectedV7220Paste
#print axioms selectedV7220Trace
#print axioms selectedV7220Exact
#print axioms selectedV7220Criterion
#print axioms selectedV7220Correction
#print axioms selectedV7220Pole
#print axioms selectedV7220Segment
#print axioms selectedV7220Based
end
end KUOS.Architecture.QiC60KanV7220
