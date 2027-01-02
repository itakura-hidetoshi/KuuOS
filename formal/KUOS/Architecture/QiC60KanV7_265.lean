import KUOS.Architecture.QiC60KanV7_264

/-! Recursive descent, coherent markings, quotient operations and relative fillers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7265
open KUOS.Architecture.QiC60KanV7264
open KUOS.Architecture.QiC60KanV7263
open KUOS.Architecture.QiC60KanV7262
open KUOS.Architecture.QiC60KanV7261
open KUOS.Architecture.QiC60KanV7260
open KUOS.Architecture.QiC60KanV7259
open KUOS.Architecture.QiC60KanV7258
open KUOS.Architecture.QiC60KanV7257
open KUOS.Architecture.QiC60KanV7256
open KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7227
open CategoryTheory
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

open KUOS.Architecture.QiC60KanV7243 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7238 KUOS.Architecture.QiC60KanV7230
local notation "U" => target231
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}


variable {m p q : ℕ} {k : ℤ}

open unitInterval
section Sweep
structure Stages265 (p : ℕ) where
  W : ℕ → Set Real252
  base : W 0 = layer252 p
  grow : Monotone W
  lower : ∀ j z, z ∈ W (j+1) → z ∈ layer252 (p+j) → z ∈ W j
  chartOpen : ∀ j b, IsOpen (chart252 j b ⁻¹' W j)
  H : ∀ j, C(↥(W (j+1)) × I,↥(W (j+1)))
  start : ∀ j x, H j (x,0) = x
  stop : ∀ j x, (H j (x,1)).val ∈ W j
  fix : ∀ j (x : W (j+1)), x.val ∈ W j → ∀ t, H j (x,t) = x

variable (A : Stages265 p)
def union265 := ⋃ j, A.W j

theorem selectedV7265Lower {z : Real252} (a : z ∈ union265 A)
    (b : z ∈ layer252 (p+n)) : z ∈ A.W n := by
  obtain ⟨j,h⟩ := Set.mem_iUnion.mp a
  induction j with
  | zero => exact A.grow (Nat.zero_le n) h
  | succ j ih =>
    rcases le_or_gt n j with e|e
    · exact ih (A.lower j z h (selectedV7261Mono (Nat.add_le_add_left e p) b))
    exact A.grow e h

theorem selectedV7265Open : IsOpen (union265 A) := by
  intro j b
  have e : chart252 j b ⁻¹' union265 A = chart252 j b ⁻¹' A.W j := by
    ext x
    exact ⟨fun h => selectedV7265Lower A h (selectedV7261Mono (Nat.le_add_left j p)
      (selectedV7261Bound j b x)),fun h => Set.mem_iUnion.mpr ⟨j,h⟩⟩
  change IsOpen (chart252 j b ⁻¹' union265 A)
  rw [e]
  exact A.chartOpen _ _

def down265 (j : ℕ) (x : A.W (j+1)) : A.W j :=
  ⟨(A.H j (x,1)).val,A.stop j x⟩

def sweep265 : (j : ℕ) → ↥(A.W j) × I → Real252
  | 0,z => z.1.val
  | j+1,z => if (2:ℝ)^j*z.2.val ≤ 1 then
      (A.H j (z.1,clock264 j z.2)).val else sweep265 j (down265 A j z.1,z.2)

theorem selectedV7265Wait (j : ℕ) (x : A.W j) (t : I) (a : (2:ℝ)^j*t.val ≤ 1) :
    sweep265 A j (x,t) = x.val := by
  cases j with
  | zero => rfl
  | succ j =>
    have e : (2:ℝ)^j*t.val ≤ 1 := by rw [pow_succ] at a; linarith
    rw [sweep265,if_pos e,selectedV7264Early j t a,A.start]

theorem selectedV7265Cont (j : ℕ) : Continuous (sweep265 A j) := by
  induction j with
  | zero => exact continuous_subtype_val.comp continuous_fst
  | succ j ih =>
    have c : Continuous (clock264 j) := by unfold clock264; fun_prop
    have d : Continuous (down265 A j) := by
      unfold down265
      exact (continuous_subtype_val.comp ((A.H j).continuous.comp
        (continuous_id.prodMk continuous_const))).subtype_mk _
    rw [show sweep265 A (j+1) = fun z => if (2:ℝ)^j*z.2.val ≤ 1 then
        (A.H j (z.1,clock264 j z.2)).val else sweep265 A j (down265 A j z.1,z.2) from
      by funext z; rw [sweep265]]
    apply Continuous.if_le (continuous_subtype_val.comp ((A.H j).continuous.comp
      (continuous_fst.prodMk (c.comp continuous_snd))))
      (ih.comp ((d.comp continuous_fst).prodMk continuous_snd))
      (continuous_const.mul (continuous_subtype_val.comp continuous_snd)) continuous_const
    rintro ⟨x,t⟩ e
    change (2:ℝ)^j*t.val = 1 at e
    change (A.H j (x,clock264 j t)).val = sweep265 A j (down265 A j x,t)
    rw [selectedV7265Wait A j _ t e.le,selectedV7264Late j t e.ge]
    rfl

theorem selectedV7265Stay (j : ℕ) (x : A.W j) (t : I) : sweep265 A j (x,t) ∈ A.W j := by
  induction j with
  | zero => exact x.property
  | succ j ih =>
    rw [sweep265]
    split
    · exact (A.H j _).property
    exact A.grow (Nat.le_succ j) (ih _)

theorem selectedV7265End (j : ℕ) (x : A.W j) : sweep265 A j (x,1) ∈ layer252 p := by
  induction j with
  | zero => rw [← A.base]; exact x.property
  | succ j ih =>
    rw [sweep265]
    split
    · rename_i e
      have a : (1:ℝ) ≤ 2^j*(1:I).val := by
        change (1:ℝ) ≤ 2^j * 1
        rw [mul_one]
        exact one_le_pow₀ (by norm_num)
      rw [selectedV7264Late j 1 a]
      have u := ih (down265 A j x)
      rw [selectedV7265Wait A j _ 1 e] at u
      exact u
    exact ih _

theorem selectedV7265Stable {j k : ℕ} (e : j ≤ k) (x : A.W j) (y : A.W k)
    (a : x.val = y.val) (t : I) : sweep265 A k (y,t) = sweep265 A j (x,t) := by
  induction e with
  | refl => rw [show y = x from Subtype.ext a.symm]
  | @step k e ih =>
    have u : y.val ∈ A.W k := by rw [← a]; exact A.grow e x.property
    have h : x.val = (down265 A k y).val := by
      unfold down265
      simp only [A.fix k y u]
      exact a
    rw [sweep265]
    split
    · rename_i d
      rw [A.fix k y u,← ih _ h,selectedV7265Wait A k _ t d]
      exact a.symm.trans h
    exact ih _ h

def into265 (j : ℕ) (b : Labels252) (x : Patch262 (union265 A) j b) : A.W j :=
  ⟨chart252 j b x.val,selectedV7265Lower A x.property
    (selectedV7261Mono (Nat.le_add_left j p) (selectedV7261Bound j b _))⟩

def patch265 (j : ℕ) (b : Labels252) : C(Patch262 (union265 A) j b,C(I,↥(union265 A))) := by
  have d : Continuous (into265 A j b) :=
    ((selectedV7252Continuous j b).comp continuous_subtype_val).subtype_mk _
  let g : C(Patch262 (union265 A) j b × I,↥(union265 A)) :=
    ⟨fun z => ⟨sweep265 A j (into265 A j b z.1,z.2),
      Set.mem_iUnion.mpr ⟨j,selectedV7265Stay A j _ _⟩⟩,
      ((selectedV7265Cont A j).comp ((d.comp continuous_fst).prodMk continuous_snd)).subtype_mk _⟩
  exact g.curry

theorem selectedV7265Global :
    layer252 p ⊆ union265 A ∧ IsOpen (union265 A) ∧
    ∃ H : C(↥(union265 A) × I,↥(union265 A)),
      (∀ z, H (z,0) = z ∧ (H (z,1)).val ∈ layer252 p) ∧
      ∀ z : union265 A, z.val ∈ layer252 p → ∀ t, H (z,t) = z := by
  refine ⟨fun z h => Set.mem_iUnion.mpr ⟨0,by rw [A.base]; exact h⟩,selectedV7265Open A,
    selectedV7262Glue (selectedV7265Open A) (patch265 A) ?_ ?_ ?_⟩
  · intro j b x l c y e
    apply ContinuousMap.ext
    intro t
    apply Subtype.ext
    have a : (into265 A j b x).val = (into265 A l c y).val := congrArg Subtype.val e
    rcases le_total j l with s|s
    · exact (selectedV7265Stable A s _ _ a t).symm
    exact selectedV7265Stable A s _ _ a.symm t
  · intro j b x
    exact ⟨Subtype.ext (selectedV7265Wait A j (into265 A j b x) 0 (by simp)),
      selectedV7265End A j (into265 A j b x)⟩
  intro j b x e t
  let u : A.W 0 := ⟨(at262 x).val,by rw [A.base]; exact e⟩
  exact Subtype.ext (selectedV7265Stable A (Nat.zero_le j) u (into265 A j b x) rfl t)
end Sweep

section Marking
def solid265 (b : Labels252) (j : ℕ) := ∀ i, i ≤ j → b i = b 0

theorem selectedV7265Solid (b : Labels252) (j : ℕ) (a : solid265 b j) :
    Set.range (chart252 j b) ⊆ layer252 0 := by
  apply (selectedV7252Level _ _ _).mpr
  have z (l : ℕ) (c : Labels252) (v : Bool) (h : ∀ i, i < l → c i = v) :
      variation248 v (trace249 l c) = 0 := by
    induction l generalizing c with
    | zero => rfl
    | succ l ih =>
      rw [trace249,variation248,h 0 (by omega),if_pos rfl,Nat.zero_add]
      exact ih _ fun i t => h (i+1) (by omega)
  exact ⟨b 0,(z _ b _ (fun i t => a i (by omega))).le⟩

theorem selectedV7265Blind (v : Bool) (j : ℕ) (g : C(D j,Real252)) :
    coupled264 j g (fun _ => v) := by
  have a (r : ℕ) (u : C(D r,Real252)) : respected264 u (fun _ => v) := by
    intro l _
    exact (selectedV7265Solid (fun _ => v) r (fun _ _ => rfl)).trans
      (selectedV7261Mono (Nat.zero_le l))
  induction j with
  | zero => exact a _ _
  | succ j ih => exact ⟨a _ _,fun _ _ => ih _⟩

def orbit265 (n : ℕ) (b c : Labels252) :=
  (∀ i, i ≤ n → b i = c i) ∨ (∀ i, i ≤ n → b i = !(c i))

theorem selectedV7265Counter :
    ∃ g : C(D 1,Real252), ∃ b c, coupled264 1 g b ∧ coupled264 1 g c ∧ ¬ orbit265 1 b c := by
  let b := labels264 false true false
  refine ⟨cell262 1 b,b,fun _ => false,selectedV7264Chart 1 b,selectedV7265Blind _ _ _,?_⟩
  rintro (a|a)
  · exact Bool.noConfusion (show true = false from a 1 le_rfl)
  exact Bool.noConfusion (show false = true from a 0 (Nat.zero_le _))

theorem selectedV7265Detect (b c : Labels252) :
    orbit265 n b c ↔ ∀ i, i ≤ n → (b 0 = b i ↔ c 0 = c i) := by
  constructor
  · rintro (h|h) i a
    · rw [h 0 (Nat.zero_le _),h i a]
    rw [h 0 (Nat.zero_le _),h i a]
    simp
  intro e
  by_cases h : b 0 = c 0
  · left
    intro i a
    have d := e i a
    rw [h] at d
    revert d
    cases c 0 <;> cases b i <;> cases c i <;> decide
  right
  intro i a
  have d := e i a
  revert h d
  cases b 0 <;> cases c 0 <;> cases b i <;> cases c i <;> decide

theorem selectedV7265Adjust {g : C(D n,Real252)} {b c : Labels252}
    (h : orbit265 n b c) : coupled264 n g b ↔ coupled264 n g c := by
  have cell (l : ℕ) (s t : Labels252) (e : ∀ i, i ≤ l → s i = t i) :
      cell262 l s = cell262 l t := by
    apply ContinuousMap.ext
    intro x
    apply Subtype.ext
    change baseMap251 l s x = baseMap251 l t x
    unfold baseMap251
    rw [selectedV7251TraceEq _ s t (fun i a => e i (by omega))]
  have eq (l : ℕ) (s t : Labels252) (e : orbit265 l s t) : cell262 l s = cell262 l t := by
    rcases e with a|a
    · exact cell l s t a
    exact (cell l s (Bool.not ∘ t) a).trans
      (ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck l t x))
  induction n generalizing b c with
  | zero =>
    change respected264 g b ↔ respected264 g c
    change (∀ p, Set.range g ⊆ layer252 p → Set.range (cell262 0 b) ⊆ layer252 p) ↔
      (∀ p, Set.range g ⊆ layer252 p → Set.range (cell262 0 c) ⊆ layer252 p)
    rw [eq 0 b c h]
  | succ j ih =>
    rw [coupled264,coupled264]
    apply and_congr
    · change (∀ p, Set.range g ⊆ layer252 p → Set.range (cell262 (j+1) b) ⊆ layer252 p) ↔
        (∀ p, Set.range g ⊆ layer252 p → Set.range (cell262 (j+1) c) ⊆ layer252 p)
      rw [eq _ b c h]
    apply forall_congr'
    intro i
    apply forall_congr'
    intro _
    apply ih
    have d (k : ℕ) (a : k ≤ j) : skip242 i k ≤ j+1 := by unfold skip242; split <;> omega
    rcases h with a|a
    · exact Or.inl fun k t => a _ (d k t)
    exact Or.inr fun k t => a _ (d k t)
theorem selectedV7265Edge (b : Labels252) :
    Set.range (chart252 1 b) ⊆ layer252 0 ↔ b 0 = b 1 := by
  rw [selectedV7252Level]
  constructor
  · rintro ⟨v,d⟩
    simp only [trace249,variation248] at d
    split_ifs at d <;> first | assumption | omega
  intro e
  exact ⟨b 0,by simp [trace249,variation248,e]⟩

theorem selectedV7265Same (b c : Labels252) (h : orbit265 n b c) :
    cell262 n b = cell262 n c := by
  have aux (s t : Labels252) (e : ∀ i, i ≤ n → s i = t i) :
      cell262 n s = cell262 n t := by
    apply ContinuousMap.ext
    intro x
    apply Subtype.ext
    change baseMap251 n s x = baseMap251 n t x
    unfold baseMap251
    rw [selectedV7251TraceEq _ s t (fun i a => e i (by omega))]
  rcases h with e|e
  · exact aux b c e
  exact (aux b (Bool.not ∘ c) e).trans
    (ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck n c x))

theorem selectedV7265Mutual (n : ℕ) (b c : Labels252) :
    (coupled264 n (cell262 n b) c ∧ coupled264 n (cell262 n c) b) ↔ orbit265 n b c := by
  constructor
  · intro h
    induction n generalizing b c with
    | zero =>
      apply (selectedV7265Detect b c).mpr
      intro i a
      simp [show i = 0 by omega]
    | succ j ih =>
      apply (selectedV7265Detect b c).mpr
      intro i a
      cases j with
      | zero =>
        rcases (show i = 0 ∨ i = 1 by omega) with rfl|rfl
        · simp
        rw [← selectedV7265Edge b,← selectedV7265Edge c]
        exact ⟨selectedV7264Respects h.1 0,selectedV7264Respects h.2 0⟩
      | succ j =>
        have d (k : ℕ) (u : k < j+3) :=
          And.intro (selectedV7264Faces h.1 k u) (selectedV7264Faces h.2 k u)
        have step (k : ℕ) (u : k < j+3) (l : ℕ) (v : l ≤ j+1) :
            b (skip242 k 0) = b (skip242 k l) ↔ c (skip242 k 0) = c (skip242 k l) := by
          have t := d k u
          rw [selectedV7263Face b k u,selectedV7263Face c k u] at t
          exact (selectedV7265Detect _ _).mp (ih _ _ t) l v
        by_cases z : i ≤ j+1
        · simpa only [skip242,if_pos (show 0 < j+2 by omega),if_pos (show i < j+2 by omega)]
            using step (j+2) (by omega) i z
        have y : i = j+2 := by omega
        subst i
        simpa [skip242] using step 1 (by omega) (j+1) le_rfl
  intro e
  rw [selectedV7265Same b c e]
  exact ⟨selectedV7264Chart _ _,(selectedV7265Adjust e).mpr (selectedV7264Chart _ _)⟩

theorem selectedV7265ChartEq (n : ℕ) (b c : Labels252) :
    cell262 n b = cell262 n c ↔ orbit265 n b c := by
  refine ⟨fun e => (selectedV7265Mutual n b c).mp ?_,selectedV7265Same b c⟩
  exact ⟨by rw [e]; exact selectedV7264Chart _ _,by rw [← e]; exact selectedV7264Chart _ _⟩

theorem selectedV7265Unique (b c : Labels252) (h : cell262 n b = cell262 n c)
    (e : b 0 = c 0) : ∀ i, i ≤ n → b i = c i := by
  rcases (selectedV7265ChartEq n b c).mp h with a|a
  · exact a
  have d := a 0 (Nat.zero_le _)
  rw [e] at d
  revert d
  cases c 0 <;> simp
end Marking

section Fillers
def clip265 (t : I) (x y : Metric248 n) : Metric248 n := by
  let r (i : Chord248 n) : I := min (x.val i) (max (y.val i) t)
  have a (i) (e : r i ≠ 0) : x.val i ≠ 0 := by
    intro z
    apply e
    exact le_antisymm ((min_le_left _ _).trans_eq z) (unitInterval.nonneg _)
  exact ⟨r,fun i e => x.property.1 i (a i e),
    fun i j e f => x.property.2 i j (a i e) (a j f)⟩

theorem selectedV7265Clip (n : ℕ) :
    Continuous (fun z : I × Metric248 n × Metric248 n => clip265 z.1 z.2.1 z.2.2) := by
  unfold clip265
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  have e : Continuous (fun w : Metric248 n => w.val i) :=
    (continuous_apply i).comp continuous_subtype_val
  exact (e.comp (continuous_fst.comp continuous_snd)).min
    ((e.comp (continuous_snd.comp continuous_snd)).max continuous_fst)

theorem selectedV7265Top (x y : Metric248 n) : clip265 1 x y = x := by
  apply Subtype.ext
  funext i
  exact min_eq_left ((unitInterval.le_one _).trans (le_max_right _ _))

theorem selectedV7265Bottom (x y : Metric248 n) : clip265 0 x y = clip265 0 y x := by
  apply Subtype.ext
  funext i
  change min (x.val i) (max (y.val i) 0) = min (y.val i) (max (x.val i) 0)
  rw [max_eq_left (show (0:I) ≤ y.val i from (y.val i).property.1),
    max_eq_left (show (0:I) ≤ x.val i from (x.val i).property.1),min_comm]

theorem selectedV7265Fix (x : Metric248 n) (t : I) : clip265 t x x = x := by
  apply Subtype.ext
  funext i
  exact min_eq_left (le_max_left _ _)

def ramp265 (t : I) : I := ⟨max 0 (2*t.val-1),le_max_left _ _,
  max_le zero_le_one (by linarith [t.property.2])⟩

def bridge265 (x y : Metric248 n) (t : I) :=
  if t.val ≤ (1/2:ℝ) then clip265 (ramp265 (unitInterval.symm t)) x y
  else clip265 (ramp265 t) y x

theorem selectedV7265Bridge {Z : Type} [TopologicalSpace Z]
    (f g : C(Z,Metric248 n)) :
    ∃ H : C(Z × I,Metric248 n), (∀ z, H (z,0) = f z ∧ H (z,1) = g z) ∧
      ∀ z, f z = g z → ∀ t, H (z,t) = f z := by
  have c : Continuous (fun z : Z × I => bridge265 (f z.1) (g z.1) z.2) := by
    have r : Continuous ramp265 := by unfold ramp265; fun_prop
    unfold bridge265
    apply Continuous.if_le ((selectedV7265Clip n).comp
      ((r.comp (unitInterval.continuous_symm.comp continuous_snd)).prodMk
      ((f.continuous.comp continuous_fst).prodMk (g.continuous.comp continuous_fst))))
      ((selectedV7265Clip n).comp ((r.comp continuous_snd).prodMk
      ((g.continuous.comp continuous_fst).prodMk (f.continuous.comp continuous_fst))))
      (continuous_subtype_val.comp continuous_snd) continuous_const
    rintro ⟨z,t⟩ e
    change t.val = (1/2:ℝ) at e
    have a : ramp265 t = 0 := by apply Subtype.ext; norm_num [ramp265,e]
    have b : ramp265 (unitInterval.symm t) = 0 := by apply Subtype.ext; norm_num [ramp265,e]
    change clip265 (ramp265 (unitInterval.symm t)) (f z) (g z) =
      clip265 (ramp265 t) (g z) (f z)
    rw [a,b,selectedV7265Bottom]
  refine ⟨⟨_,c⟩,?_,?_⟩
  · intro z
    have a : ramp265 1 = 1 := by apply Subtype.ext; norm_num [ramp265]
    change bridge265 (f z) (g z) 0 = f z ∧ bridge265 (f z) (g z) 1 = g z
    norm_num [bridge265,a,selectedV7265Top]
  intro z h t
  change bridge265 (f z) (g z) t = f z
  rw [h]
  unfold bridge265
  split <;> exact selectedV7265Fix _ _

theorem selectedV7265Interior (h : 2 ≤ m) (u v : Tree254 (Rim248 m) n)
    (a : Relation.ReflTransGen Sub262 u v) :
    ∃ H : C(Metric248 m × I,Metric248 n),
      (∀ z, H (z,0) = eval254 (extendTree264 h u) z ∧ H (z,1) = eval254 (extendTree264 h v) z) ∧
      ∀ z : Rim248 m, ∀ t, H (z.val,t) = eval254 u z := by
  obtain ⟨H,e,k⟩ := selectedV7265Bridge
    (⟨eval254 (extendTree264 h u),selectedV7254Continuous _⟩ : C(Metric248 m,Metric248 n))
    ⟨eval254 (extendTree264 h v),selectedV7254Continuous _⟩
  exact ⟨H,e,fun z t => (k z.val (selectedV7264Nested h u v a z) t).trans
    (selectedV7264Tree h u z)⟩
end Fillers

section Local
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
variable {b c : Bool}

def plus265 (F G : Raw263 b n) : Raw263 b n :=
  ⟨fun u => F.val u + G.val u,fun u => by
    change F.val (deck233.hom.comp u) + G.val (deck233.hom.comp u) =
      act263 b (F.val u + G.val u)
    rw [F.property,G.property]
    cases b <;> simp [act263,add_comm]⟩

theorem selectedV7265AddD (F G : Raw263 b n) (u : Sim231 U (n+1)) :
    dr264 (plus265 F G) u = dr264 F u + dr264 G u := by
  simp [dr264,alt242,plus265,mul_add,Finset.sum_add_distrib]

def addZ265 (F G : ZR264 b n) : ZR264 b n :=
  ⟨plus265 F.val G.val,fun u => by rw [selectedV7265AddD,F.property,G.property,add_zero]⟩

theorem selectedV7265AddExact {F G R S : ZR264 b (n+1)}
    (a : exactR264 F G) (d : exactR264 R S) :
    exactR264 (addZ265 F R) (addZ265 G S) := by
  obtain ⟨P,h⟩ := a
  obtain ⟨Q,k⟩ := d
  refine ⟨plus265 P Q,fun u => ?_⟩
  rw [selectedV7265AddD,← h,← k]
  change F.val.val u + R.val.val u - (G.val.val u + S.val.val u) = _
  ring

theorem selectedV7265Refl (F : ZR264 b (n+1)) : exactR264 F F := by
  let z : Raw263 b n := ⟨fun _ => 0,fun _ => by cases b <;> simp [act263]⟩
  exact ⟨z,fun u => by simp [dr264,alt242,z]⟩

def addR265 (x y : HR264 b n) : HR264 b n :=
  Quot.lift (fun F : ZR264 b (n+1) => Quot.map (addZ265 F)
    (fun _ _ e => selectedV7265AddExact (selectedV7265Refl F) e))
    (by
      intro F G e
      funext z
      refine Quot.inductionOn z ?_
      intro T
      exact Quot.sound (selectedV7265AddExact e (selectedV7265Refl T))) x y

def addL265 (x y : HL264 b n) : HL264 b n :=
  cohom264 b n (addR265 ((cohom264 b n).symm x) ((cohom264 b n).symm y))

theorem selectedV7265LocalSum (F G : ZL264 b (n+1)) :
    ∃ H : ZL264 b (n+1), (∀ s u, (H.val s).val u = (F.val s).val u + (G.val s).val u) ∧
      addL265 (Quot.mk _ F) (Quot.mk _ G) = Quot.mk _ H := by
  obtain ⟨A,rfl⟩ := (cycle264 b (n+1)).surjective F
  obtain ⟨B,rfl⟩ := (cycle264 b (n+1)).surjective G
  refine ⟨cycle264 b _ (addZ265 A B),fun _ _ => rfl,?_⟩
  rw [addL265,← selectedV7264Class,← selectedV7264Class,
    Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rfl

theorem selectedV7265NaturalSum (f : Map259) (x y : HL264 b n) :
    hlPull264 f (addL265 x y) = addL265 (hlPull264 f x) (hlPull264 f y) := by
  obtain ⟨a,rfl⟩ := (cohom264 b n).surjective x
  obtain ⟨d,rfl⟩ := (cohom264 b n).surjective y
  simp only [addL265,← selectedV7264Natural,Equiv.symm_apply_apply]
  refine Quot.inductionOn a ?_
  intro F
  refine Quot.inductionOn d ?_
  intro G
  rfl

def one265 : ZR264 false 0 :=
  ⟨⟨fun _ => 1,fun _ => rfl⟩,fun _ => by norm_num [dr264,alt242,Fin.sum_univ_succ]⟩

theorem selectedV7265Zero (f : Map259) (F : ZR264 b 0) :
    cycle264 b 0 (rz264 f F) = lz264 f (cycle264 b 0 F) := rfl

theorem selectedV7265One (f : Map259) :
    lz264 f (cycle264 false 0 one265) = cycle264 false 0 one265 := rfl
def co265 (F : Raw263 b n) : Co242 n := extend231 (X := U) F.val

theorem selectedV7265Linear (F : Raw263 b n) (u : Sim231 U (n+1)) :
    del242 (co265 F) (basis231 (X := U) u) = dr264 F u := by
  rw [← selectedV7242Id,selectedV7242Del]
  unfold dr264
  apply selectedV7242Eq
  intro i _
  rw [win242,co265,selectedV7231Basis]
  rfl

theorem selectedV7265Closed (F : ZR264 b n) : del242 (co265 F.val) = 0 := by
  apply selectedV7231Ext
  intro u
  exact (selectedV7265Linear F.val u).trans (F.property u)

def product265 (F : Raw263 b p) (G : Raw263 c q) : Raw263 (b ^^ c) (p+q) :=
  (local263 _ _).symm (cup263 (local263 b p F) (local263 c q G))

theorem selectedV7265Product (F : Raw263 b p) (G : Raw263 c q) :
    co265 (product265 F G) = aw242 (co265 F) (co265 G) := by
  apply selectedV7231Ext
  intro u
  rw [co265,selectedV7231Basis,aw242,selectedV7231Basis,win242,win242,co265,co265,
    selectedV7231Basis,selectedV7231Basis]
  exact selectedV7263Cup F G (down230.comp u) ⟨u,rfl⟩

theorem selectedV7265Leibniz (F : Raw263 b p) (G : Raw263 c q) (u : Sim231 U n)
    (x : ℕ → Index249 n) :
    win242 (del242 (co265 (product265 F G))) u x =
      win242 (del242 (co265 F)) u x * win242 (co265 G) u (adv242 (p+1) x) +
      (-1:ℤ)^p * (win242 (co265 F) u x * win242 (del242 (co265 G)) u (adv242 p x)) := by
  rw [selectedV7265Product,selectedV7242Leibniz,selectedV7242AW,selectedV7242AW]

def cupZ265 (F : ZR264 b p) (G : ZR264 c q) : ZR264 (b ^^ c) (p+q) :=
  ⟨product265 F.val G.val,fun u => by
    rw [← selectedV7265Linear,← selectedV7242Id,selectedV7265Leibniz,
      selectedV7265Closed F,selectedV7265Closed G]
    simp [win242]⟩

theorem selectedV7265Diff {F G : ZR264 b (n+1)}
    (H : Raw263 b n) (h : ∀ u, F.val.val u - G.val.val u = dr264 H u) :
    del242 (co265 H) = co265 F.val - co265 G.val := by
  apply selectedV7231Ext
  intro u
  rw [selectedV7265Linear,← h,AddMonoidHom.sub_apply,co265,co265,
    selectedV7231Basis,selectedV7231Basis]

theorem selectedV7265At (F : Raw263 b n) (u : Sim231 U n) :
    F.val u = win242 (co265 F) u (ix242 n) := by
  rw [selectedV7242Id,co265,selectedV7231Basis]

theorem selectedV7265Left (A F : ZR264 b (p+1)) (G : ZR264 c (q+1)) (e : exactR264 A F) :
    exactR264 (n := p+1+q) (cupZ265 (p := p+1) (q := q+1) A G) (cupZ265 (p := p+1) (q := q+1) F G) := by
  obtain ⟨P,h⟩ := e
  have aux (j : ℕ) (a : j = p+(q+1)) (V W : ZR264 (b ^^ c) (j+1))
      (t : ∀ u : Sim231 U (j+1), V.val.val u - W.val.val u =
        win242 (del242 (co265 (product265 P G.val))) u (ix242 (j+1))) : exactR264 V W := by
    subst j
    refine ⟨product265 P G.val,fun u => ?_⟩
    rw [t,selectedV7242Id,selectedV7265Linear]
  apply aux (p+1+q) (by omega)
  intro u
  have v (B : ZR264 b (p+1)) :
      (cupZ265 (p := p+1) (q := q+1) B G).val.val u = win242 (aw242 (co265 B.val) (co265 G.val)) u (ix242 (p+1+q+1)) := by
    rw [← selectedV7265Product]
    exact selectedV7265At (product265 B.val G.val) u
  rw [v,v,selectedV7242AW,selectedV7242AW,selectedV7265Leibniz,
    selectedV7265Diff (F := A) (G := F) P h,selectedV7265Closed G]
  simp [win242,sub_mul]

def scale265 (r : ℤ) (F : Raw263 b n) : Raw263 b n :=
  ⟨fun u => r * F.val u,fun u => by
    change r * F.val (deck233.hom.comp u) = act263 b (r * F.val u)
    rw [F.property]
    cases b <;> simp [act263]⟩

theorem selectedV7265Scale (r : ℤ) (F : Raw263 b n) (u : Sim231 U (n+1)) :
    dr264 (scale265 r F) u = r * dr264 F u := by
  simp only [dr264,alt242,scale265,Finset.mul_sum,zsmul_eq_mul,Int.cast_id]
  apply Finset.sum_congr rfl
  intro i _
  ring

theorem selectedV7265Right (F : ZR264 b (p+1)) (A G : ZR264 c (q+1)) (e : exactR264 A G) :
    exactR264 (n := p+1+q) (cupZ265 (p := p+1) (q := q+1) F A) (cupZ265 (p := p+1) (q := q+1) F G) := by
  obtain ⟨P,h⟩ := e
  refine ⟨scale265 ((-1:ℤ)^(p+1)) (product265 F.val P),fun u => ?_⟩
  have v (B : ZR264 c (q+1)) :
      (cupZ265 (p := p+1) (q := q+1) F B).val.val u = win242 (aw242 (co265 F.val) (co265 B.val)) u (ix242 (p+1+q+1)) := by
    rw [← selectedV7265Product]
    exact selectedV7265At (product265 F.val B.val) u
  rw [v,v,selectedV7242AW,selectedV7242AW,selectedV7265Scale,← selectedV7265Linear,
    ← selectedV7242Id,selectedV7265Leibniz,selectedV7265Diff (F := A) (G := G) P h,
    selectedV7265Closed F]
  simp only [win242,AddMonoidHom.zero_apply,zero_mul,zero_add,← mul_assoc,← mul_pow,
    neg_one_mul,neg_neg,one_pow,one_mul,AddMonoidHom.sub_apply,mul_sub]

def cupR265 (x : HR264 b p) (y : HR264 c q) : HR264 (b ^^ c) (p+1+q) :=
  Quot.lift (fun F : ZR264 b (p+1) => Quot.map (cupZ265 (p := p+1) (q := q+1) F)
    (fun A G e => selectedV7265Right F A G e))
    (by
      intro F G e
      funext z
      refine Quot.inductionOn z ?_
      intro T
      exact Quot.sound (selectedV7265Left F G T e)) x y

def cupL265 (x : HL264 b p) (y : HL264 c q) : HL264 (b ^^ c) (p+1+q) :=
  cohom264 _ _ (cupR265 ((cohom264 b p).symm x) ((cohom264 c q).symm y))

theorem selectedV7265LocalCup (F : ZL264 b (p+1)) (G : ZL264 c (q+1)) :
    ∃ H : ZL264 (b ^^ c) (p+1+q+1), H.val = cup263 F.val G.val ∧
      cupL265 (Quot.mk _ F) (Quot.mk _ G) = Quot.mk _ H := by
  obtain ⟨A,rfl⟩ := (cycle264 b _).surjective F
  obtain ⟨B,rfl⟩ := (cycle264 c _).surjective G
  refine ⟨cycle264 _ _ (cupZ265 (p := p+1) (q := q+1) A B),?_,?_⟩
  · exact (local263 _ _).apply_symm_apply _
  rw [cupL265,← selectedV7264Class,← selectedV7264Class,
    Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rfl
theorem selectedV7265PullProduct (f : Map259) (F : Raw263 b p) (G : Raw263 c q) :
    rawPull264 f (product265 F G) = product265 (rawPull264 f F) (rawPull264 f G) := by
  apply (local263 (b ^^ c) (p+q)).injective
  change locPull264 f (local263 (b ^^ c) (p+q) (product265 F G)) = _
  unfold product265
  rw [Equiv.apply_symm_apply,Equiv.apply_symm_apply]
  funext s
  exact selectedV7263PullCup f (local263 b p F) (local263 c q G) s

theorem selectedV7265NaturalCup (f : Map259) (x : HL264 b p) (y : HL264 c q) :
    hlPull264 f (cupL265 x y) = cupL265 (hlPull264 f x) (hlPull264 f y) := by
  obtain ⟨a,rfl⟩ := (cohom264 b p).surjective x
  obtain ⟨d,rfl⟩ := (cohom264 c q).surjective y
  simp only [cupL265,← selectedV7264Natural,Equiv.symm_apply_apply]
  apply congrArg (cohom264 _ _)
  refine Quot.inductionOn a ?_
  intro F
  refine Quot.inductionOn d ?_
  intro G
  have e : rz264 f (cupZ265 (p := p+1) (q := q+1) F G) =
      cupZ265 (p := p+1) (q := q+1) (rz264 f F) (rz264 f G) :=
    Subtype.ext (selectedV7265PullProduct f F.val G.val)
  exact congrArg (Quot.mk (exactR264 (n := p+1+q) (b := b ^^ c))) e
end Local

#print axioms selectedV7265Lower
#print axioms selectedV7265Open
#print axioms selectedV7265Wait
#print axioms selectedV7265Cont
#print axioms selectedV7265Stay
#print axioms selectedV7265End
#print axioms selectedV7265Stable
#print axioms selectedV7265Global
#print axioms selectedV7265Solid
#print axioms selectedV7265Blind
#print axioms selectedV7265Counter
#print axioms selectedV7265Detect
#print axioms selectedV7265Adjust
#print axioms selectedV7265Edge
#print axioms selectedV7265Same
#print axioms selectedV7265Mutual
#print axioms selectedV7265ChartEq
#print axioms selectedV7265Unique
#print axioms selectedV7265Clip
#print axioms selectedV7265Top
#print axioms selectedV7265Bottom
#print axioms selectedV7265Fix
#print axioms selectedV7265Bridge
#print axioms selectedV7265Interior
#print axioms selectedV7265AddD
#print axioms selectedV7265AddExact
#print axioms selectedV7265Refl
#print axioms selectedV7265LocalSum
#print axioms selectedV7265NaturalSum
#print axioms selectedV7265Zero
#print axioms selectedV7265One
#print axioms selectedV7265Linear
#print axioms selectedV7265Closed
#print axioms selectedV7265Product
#print axioms selectedV7265Leibniz
#print axioms selectedV7265Diff
#print axioms selectedV7265At
#print axioms selectedV7265Left
#print axioms selectedV7265Scale
#print axioms selectedV7265Right
#print axioms selectedV7265LocalCup
#print axioms selectedV7265PullProduct
#print axioms selectedV7265NaturalCup
end
end KUOS.Architecture.QiC60KanV7265
