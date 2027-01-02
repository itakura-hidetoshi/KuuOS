import KUOS.Architecture.QiC60KanV7_268

/-! Alternating charts, open radial extensions and relative comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7269
open KUOS.Architecture.QiC60KanV7268
open KUOS.Architecture.QiC60KanV7267
open KUOS.Architecture.QiC60KanV7266
open KUOS.Architecture.QiC60KanV7265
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

section Charts
def alt269 : Labels252 := path252 (fun _ => true)

theorem selectedV7269Alt : alternating268 alt269 := by
  intro i
  unfold alt269
  rw [path252]
  simp

def wt269 (x : D n) (i : ℕ) := x.val (ix242 n i)
def total269 (j : ℕ) (v : ℕ → ℝ) := ∑ i : Fin j, v i.val
def tail269 {X : Type} (v : ℕ → X) (i : ℕ) := v (i+1)
def fuse269 (i : ℕ) (v : ℕ → ℝ) (j : ℕ) :=
  if j < i then v j else if j = i then v j + v (j+1) else v (j+1)

theorem selectedV7269Sum (j : ℕ) (v : ℕ → ℝ) :
    total269 (j+1) v = v 0 + total269 j (tail269 v) := by
  simp [total269,Fin.sum_univ_succ,tail269]

theorem selectedV7269Weight (x : D n) : total269 (n+1) (wt269 x) = 1 := by
  have e (i : Fin (n+1)) : wt269 x i.val = x.val i :=
    congrArg x.val (Fin.ext (min_eq_left (Nat.le_of_lt_succ i.isLt)))
  unfold total269
  exact (Finset.sum_congr rfl (fun i _ => e i)).trans x.property.2

theorem selectedV7269FuseSum (i j : ℕ) (v : ℕ → ℝ) (h : i < j) :
    total269 j (fuse269 i v) = total269 (j+1) v := by
  induction j generalizing i v with
  | zero => omega
  | succ j ih =>
    rw [selectedV7269Sum,selectedV7269Sum (j+1)]
    cases i with
    | zero =>
      have e : tail269 (fuse269 0 v) = tail269 (tail269 v) := by
        funext k
        simp [tail269,fuse269]
      rw [e,selectedV7269Sum]
      simp [fuse269,tail269,add_assoc]
    | succ i =>
      have e : tail269 (fuse269 (i+1) v) = fuse269 i (tail269 v) := by
        funext k
        simp [tail269,fuse269]
      rw [e,ih i _ (by omega)]
      simp [fuse269]

def pack269 (j : ℕ) (v : ℕ → ℝ) (a : ∀ i, 0 ≤ v i) (e : total269 (j+1) v = 1) : D j :=
  ⟨fun i => v i.val,fun i => a i.val,e⟩

theorem selectedV7269Pack (j : ℕ) (b : Labels252) (v : ℕ → ℝ) (a : ∀ i, 0 ≤ v i)
    (e : total269 (j+1) v = 1) :
    baseMap251 j b (pack269 j v a e) = point251 (weighted251 (trace249 (j+1) b) v) := by
  apply congrArg point251
  apply selectedV7263Weights
  intro i h
  exact congrArg v (min_eq_left (by omega : i ≤ j))

def merge269 (i : ℕ) (h : i < n+1) (x : D (n+1)) : D n :=
  pack269 n (fuse269 i (wt269 x)) (by
    intro j
    unfold fuse269
    split
    · exact x.property.1 _
    split
    · exact add_nonneg (x.property.1 _) (x.property.1 _)
    exact x.property.1 _) ((selectedV7269FuseSum i _ _ h).trans (selectedV7269Weight x))

theorem selectedV7269Continuous (i : ℕ) (h : i < n+1) :
    Continuous (merge269 i h) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  have a (k : ℕ) : Continuous (fun x : D (n+1) => wt269 x k) :=
    (continuous_apply _).comp continuous_subtype_val
  change Continuous (fun x : D (n+1) => fuse269 i (wt269 x) j.val)
  unfold fuse269
  split_ifs <;> first | exact a _ | exact (a _).add (a _)

def head269 (b : Labels252) (v : ℕ → ℝ) : Word251 :=
  if 0 < v 0 then [(b 0,v 0)] else []

theorem selectedV7269Cons (j : ℕ) (b : Labels252) (v : ℕ → ℝ) :
    weighted251 (trace249 (j+1) b) v = head269 b v ++ weighted251 (trace249 j (tail269 b)) (tail269 v) := by
  rw [trace249,weighted251]
  unfold head269
  split <;> rfl

theorem selectedV7269MergeWord (i j : ℕ) (b : Labels252) (v : ℕ → ℝ)
    (h : i < j) (e : b i = b (i+1)) (a : ∀ k, 0 ≤ v k) (u : Word251) :
    point251 (u ++ weighted251 (trace249 (j+1) b) v) =
    point251 (u ++ weighted251 (trace249 j (b ∘ skip242 i)) (fuse269 i v)) := by
  induction j generalizing i b v u with
  | zero => omega
  | succ j ih =>
    cases i with
    | zero =>
      rw [selectedV7269Cons,selectedV7269Cons j (tail269 b),selectedV7269Cons j]
      have w : tail269 (fuse269 0 v) = tail269 (tail269 v) := by
        funext k; simp [tail269,fuse269]
      have c : b ∘ skip242 0 = tail269 b := by funext k; simp [skip242,tail269]
      rw [c,w]
      simp only [head269,tail269,fuse269,Nat.not_lt_zero,if_false,if_true,Nat.zero_add,e]
      by_cases l : 0 < v 0
      · by_cases r : 0 < v 1
        · rw [if_pos l,if_pos r,if_pos (add_pos l r)]
          exact Quot.sound (Move251.join u (b 1) (v 0) (v 1) _)
        have z := le_antisymm (not_lt.mp r) (a 1)
        simp [z,l]
      have z := le_antisymm (not_lt.mp l) (a 0)
      simp [z]
    | succ i =>
      rw [selectedV7269Cons,selectedV7269Cons j (b ∘ skip242 (i+1))]
      have w : tail269 (fuse269 (i+1) v) = fuse269 i (tail269 v) := by
        funext k; simp [tail269,fuse269]
      have c : tail269 (b ∘ skip242 (i+1)) = tail269 b ∘ skip242 i := by
        funext k; simp [tail269,skip242]; split <;> rfl
      have f : head269 (b ∘ skip242 (i+1)) (fuse269 (i+1) v) = head269 b v := by
        simp [head269,skip242,fuse269]
      rw [w,c,f,← List.append_assoc,← List.append_assoc]
      exact ih i (tail269 b) (tail269 v) (by omega) e (fun k => a (k+1)) _

theorem selectedV7269Merge (b : Labels252) (i : ℕ) (h : i < n+1) (e : b i = b (i+1)) :
    chart252 (n+1) b = chart252 n (b ∘ skip242 i) ∘ merge269 i h := by
  funext x
  apply Subtype.ext
  change baseMap251 (n+1) b x = baseMap251 n (b ∘ skip242 i) (merge269 i h x)
  unfold merge269
  rw [selectedV7269Pack]
  exact selectedV7269MergeWord i (n+1) b (wt269 x) h e (fun _ => x.property.1 _) []

theorem selectedV7269Cases (b : Labels252) (n : ℕ) :
    chart252 n b = chart252 n alt269 ∨ ∃ i, i < n ∧ b i = b (i+1) := by
  by_cases a : ∃ i, i < n ∧ b i = b (i+1)
  · exact Or.inr a
  left
  suffices e : orbit265 n b alt269 from
    congrArg (fun f : C(D n,Real252) => (fun t => f t)) (selectedV7265Same b alt269 e)
  apply (selectedV7265Detect b alt269).mpr
  intro i
  induction i with
  | zero => simp
  | succ i ih =>
    intro d
    have g := ih (by omega)
    have h : b i ≠ b (i+1) := fun z => a ⟨i,d,z⟩
    have r := selectedV7269Alt i
    have flip (x y : Bool) (u : x ≠ y) : y = !x := by
      cases x <;> cases y <;> first | rfl | contradiction
    rw [flip _ _ h,flip _ _ r]
    have aux (x y : Bool) : x = (!y) ↔ ¬ x = y := by cases x <;> cases y <;> decide
    rw [aux,aux,g]

theorem selectedV7269SkipSum (i j : ℕ) (v : ℕ → ℝ) (h : i ≤ j) (e : v i = 0) :
    total269 j (v ∘ skip242 i) = total269 (j+1) v := by
  induction i generalizing j v with
  | zero =>
    rw [selectedV7269Sum,e,zero_add]
    have a : v ∘ skip242 0 = tail269 v := by funext k; simp [skip242,tail269]
    rw [a]
  | succ i ih =>
    cases j with
    | zero => omega
    | succ j =>
      have a : tail269 (v ∘ skip242 (i+1)) = tail269 v ∘ skip242 i := by
        funext k; simp [skip242,tail269]; split <;> rfl
      rw [selectedV7269Sum,selectedV7269Sum (j+1),a,ih j (tail269 v) (by omega) e]
      simp [skip242]

theorem selectedV7269Face (x : D (n+1)) (i : Fin (n+2)) (e : x.val i = 0) :
    ∃ y : D n, face262 n i.val y = x := by
  have u : ix242 (n+1) i.val = i := Fin.ext (min_eq_left (by omega))
  have z : wt269 x i.val = 0 := by unfold wt269; rw [u,e]
  let y := pack269 n (wt269 x ∘ skip242 i.val) (fun _ => x.property.1 _)
    ((selectedV7269SkipSum i.val (n+1) (wt269 x) (by omega) z).trans (selectedV7269Weight x))
  refine ⟨y,Subtype.ext ?_⟩
  funext k
  by_cases d : k = i
  · subst k
    rw [e]
    have a := selectedV7263Zero i.val i.isLt y
    rwa [u] at a
  have t : k.val ≠ i.val := fun a => d (Fin.ext a)
  obtain ⟨j,rfl⟩ : ∃ j : Fin (n+1), skip263 n i.val j = k := by
    by_cases a : k.val < i.val
    · refine ⟨⟨k.val,by omega⟩,Fin.ext ?_⟩
      rw [selectedV7263Skip]
      exact if_pos a
    refine ⟨⟨k.val-1,by omega⟩,Fin.ext ?_⟩
    rw [selectedV7263Skip]
    simp only [skip242]
    split <;> omega
  rw [selectedV7263Coordinate]
  rfl

theorem selectedV7269Normal (m : ℕ) (b : Labels252) (x : D m) :
    ∃ j, ∃ y : D j, (∀ i, 0 < y.val i) ∧ chart252 j alt269 y = chart252 m b x := by
  induction m generalizing b with
  | zero =>
    have eq := (selectedV7269Cases b 0).resolve_right (by rintro ⟨i,h,_⟩; omega)
    refine ⟨0,x,?_,by rw [eq]⟩
    intro i
    have h := x.property.2
    rw [Fin.sum_univ_one] at h
    have e : i = 0 := Fin.ext (by simp)
    rw [e,h]
    exact zero_lt_one
  | succ m ih =>
    rcases selectedV7269Cases b (m+1) with e|⟨i,h,a⟩
    · rw [e]
      by_cases d : ∃ i, x.val i = 0
      · obtain ⟨i,r⟩ := d
        obtain ⟨y,rfl⟩ := selectedV7269Face x i r
        have w : chart252 (m+1) alt269 (face262 m i.val y) =
            chart252 m (alt269 ∘ skip242 i.val) y :=
          DFunLike.congr_fun (selectedV7263Face alt269 i.val i.isLt) y
        rw [w]
        exact ih _ _
      exact ⟨m+1,x,fun i => lt_of_le_of_ne (x.property.1 i) (fun t => d ⟨i,t.symm⟩),rfl⟩
    rw [selectedV7269Merge b i h a]
    exact ih _ _

theorem selectedV7269Unique (x y : D n) (u : ∀ i, 0 < x.val i) (v : ∀ i, 0 < y.val i)
    (e : chart252 n alt269 x = chart252 n alt269 y) : x = y := by
  have w : baseMap251 n alt269 x = baseMap251 n alt269 y := congrArg (fun z : Real252 => z.val) e
  apply Subtype.ext
  funext i
  rw [← selectedV7268Read selectedV7269Alt x u i,← selectedV7268Read selectedV7269Alt y v i,w]
end Charts

section Extensions
variable {S : Set Real252} {z : Real252}

def weak269 (S : Set Real252) (n : ℕ) :=
  ∀ m, m ≤ n → ∀ b, IsOpen (chart252 m b ⁻¹' S)

def step269 (S : Set Real252) (n : ℕ) :=
  S ∪ Set.range (cell268 (S := S) (b := alt269) (n := n))

theorem selectedV7269Lower (h : z ∈ step269 S n) (e : z ∈ layer252 n) : z ∈ S := by
  rcases h with a|⟨x,rfl⟩
  · exact a
  have d := (selectedV7268Boundary (selectedV7268Top selectedV7269Alt) _).mp e
  have r : radial262 x.val = x.val.val := by
    have k := selectedV7262Fixed x.val d 1
    unfold deform262 at k
    rwa [selectedV7252End] at k
  have a : chart252 (n+1) alt269 (radial262 x.val) ∈ S := x.property
  rw [r] at a
  exact a

theorem selectedV7269Radial (x : D (n+1)) (e : chart252 (n+1) alt269 x ∈ S)
    (a : chart252 (n+1) alt269 x ∈ layer252 n) :
    x ∈ (Subtype.val '' tube264 (chart252 (n+1) alt269 ⁻¹' S) : Set (D (n+1))) := by
  have d := (selectedV7268Boundary (selectedV7268Top selectedV7269Alt) x).mp a
  let y : Collar262 (n+1) := ⟨x,by rw [(selectedV7262Boundary x d).2]; exact zero_lt_one⟩
  have r : radial262 y = x := by
    have k := selectedV7262Fixed y d 1
    unfold deform262 at k
    rw [selectedV7252End] at k
    exact k
  refine ⟨y,?_,rfl⟩
  change chart252 (n+1) alt269 (radial262 y) ∈ S
  rwa [r]

theorem selectedV7269Preimage (a : S ⊆ layer252 n) :
    chart252 (n+1) alt269 ⁻¹' step269 S n =
      (Subtype.val '' tube264 (chart252 (n+1) alt269 ⁻¹' S) : Set (D (n+1))) := by
  ext x
  constructor
  · intro h
    by_cases e : chart252 (n+1) alt269 x ∈ layer252 n
    · exact selectedV7269Radial x (selectedV7269Lower h e) e
    rcases h with d|⟨y,r⟩
    · exact False.elim (e (a d))
    have pos (v : D (n+1)) (k : chart252 (n+1) alt269 v ∉ layer252 n) (i : Fin (n+2)) :
        0 < v.val i := lt_of_le_of_ne (v.property.1 i) (fun w => k (selectedV7262Face _ _ ⟨i,w.symm⟩))
    have t : cell268 y ∉ layer252 n := by rw [r]; exact e
    exact ⟨y.val,y.property,selectedV7269Unique _ _ (pos _ t) (pos _ e) r⟩
  rintro ⟨y,e,rfl⟩
  exact Or.inr ⟨⟨y,e⟩,rfl⟩

theorem selectedV7269Bad (h : weak269 S n) :
    IsClosed {x : D (n+1) | (∃ i, x.val i = 0) ∧ chart252 (n+1) alt269 x ∉ S} := by
  let B (i : Fin (n+2)) := (chart252 n (alt269 ∘ skip242 i.val) ⁻¹' S)ᶜ
  have e (i : Fin (n+2)) (y : D n) : chart252 (n+1) alt269 (face262 n i.val y) =
      chart252 n (alt269 ∘ skip242 i.val) y :=
    DFunLike.congr_fun (selectedV7263Face alt269 i.val i.isLt) y
  have eq : {x : D (n+1) | (∃ i, x.val i = 0) ∧ chart252 (n+1) alt269 x ∉ S} =
      ⋃ i : Fin (n+2), face262 n i.val '' B i := by
    ext x
    constructor
    · rintro ⟨⟨i,a⟩,d⟩
      obtain ⟨y,rfl⟩ := selectedV7269Face x i a
      rw [e] at d
      exact Set.mem_iUnion.mpr ⟨i,y,d,rfl⟩
    intro t
    obtain ⟨i,y,v,rfl⟩ := Set.mem_iUnion.mp t
    exact ⟨⟨_,selectedV7263Zero i.val i.isLt y⟩,by rw [e]; exact v⟩
  rw [eq]
  apply isClosed_iUnion_of_finite
  intro i
  have k : IsClosed (B i) := (h n le_rfl _).isClosed_compl
  exact (k.isCompact.image (face262 n i.val).continuous).isClosed

theorem selectedV7269OpenTube (h : weak269 S n) :
    IsOpen (Subtype.val '' tube264 (chart252 (n+1) alt269 ⁻¹' S) : Set (D (n+1))) := by
  have eq : tube264 (chart252 (n+1) alt269 ⁻¹' S) =
      tube264 {x : D (n+1) | (∃ i, x.val i = 0) ∧ chart252 (n+1) alt269 x ∉ S}ᶜ := by
    ext x
    change chart252 (n+1) alt269 (radial262 x) ∈ S ↔
      ¬ ((∃ i, (radial262 x).val i = 0) ∧ chart252 (n+1) alt269 (radial262 x) ∉ S)
    simp only [selectedV7262Hit x,true_and,not_not]
  rw [eq]
  exact selectedV7264Open (selectedV7269Bad h).isOpen_compl

theorem selectedV7269Weak (h : weak269 S n) (a : S ⊆ layer252 n) :
    weak269 (step269 S n) (n+1) := by
  have small (j : ℕ) (d : j ≤ n) (b : Labels252) : IsOpen (chart252 j b ⁻¹' step269 S n) := by
    have e : chart252 j b ⁻¹' step269 S n = chart252 j b ⁻¹' S := by
      ext x
      exact ⟨fun t => selectedV7269Lower t (selectedV7261Mono d (selectedV7261Bound _ _ x)),
        fun t => Or.inl t⟩
    rw [e]
    exact h j d b
  intro m k b
  rcases Nat.eq_or_lt_of_le k with rfl|d
  · rcases selectedV7269Cases b (n+1) with e|⟨i,r,t⟩
    · rw [e,selectedV7269Preimage a]
      exact selectedV7269OpenTube h
    rw [selectedV7269Merge b i r t]
    exact (small n le_rfl _).preimage (selectedV7269Continuous i r)
  exact small m (by omega) b

def stage269 (S : Set Real252) (p : ℕ) : ℕ → Set Real252
  | 0 => S
  | j+1 => step269 (stage269 S p j) (p+j)

def extend269 (S : Set Real252) (p : ℕ) := ⋃ j, stage269 S p j

theorem selectedV7269Bound (a : S ⊆ layer252 p) (j : ℕ) :
    stage269 S p j ⊆ layer252 (p+j) := by
  induction j with
  | zero => exact a
  | succ j ih =>
    intro x h
    rw [stage269] at h
    rcases h with h|⟨y,rfl⟩
    · exact selectedV7261Mono (Nat.le_succ _) (ih h)
    exact selectedV7261Bound (p+j+1) alt269 y.val.val

theorem selectedV7269Trace (j : ℕ) (a : z ∈ layer252 (p+j)) :
    z ∈ extend269 S p ↔ z ∈ stage269 S p j := by
  refine ⟨?_,fun h => Set.mem_iUnion.mpr ⟨j,h⟩⟩
  intro h
  obtain ⟨m,d⟩ := Set.mem_iUnion.mp h
  have grow : Monotone (stage269 S p) := monotone_nat_of_le_succ (by
    intro l x e
    rw [stage269]
    exact Or.inl e)
  induction m with
  | zero => exact grow (Nat.zero_le _) d
  | succ m ih =>
    rcases le_or_gt (m+1) j with e|e
    · exact grow e d
    rw [stage269] at d
    exact ih (selectedV7269Lower d (selectedV7261Mono (by omega : p+j ≤ p+m) a))

theorem selectedV7269Open (h : weak269 S p) (a : S ⊆ layer252 p) :
    IsOpen (extend269 S p) := by
  have w (j : ℕ) : weak269 (stage269 S p j) (p+j) := by
    induction j with
    | zero => exact h
    | succ j ih =>
      rw [stage269]
      exact selectedV7269Weak ih (selectedV7269Bound a j)
  intro m b
  change IsOpen (chart252 m b ⁻¹' extend269 S p)
  have e : chart252 m b ⁻¹' extend269 S p = chart252 m b ⁻¹' stage269 S p m := by
    ext x
    exact selectedV7269Trace m (selectedV7261Mono (Nat.le_add_left m p) (selectedV7261Bound _ _ x))
  rw [e]
  exact w m m (Nat.le_add_left m p) b


def hood269 (p : ℕ) := extend269 (layer252 p) p

theorem selectedV7269Hood (p : ℕ) : IsOpen (hood269 p) ∧ layer252 p ⊆ hood269 p := by
  refine ⟨selectedV7269Open ?_ (Set.Subset.refl _),fun z h => Set.mem_iUnion.mpr ⟨0,h⟩⟩
  intro m e b
  have u : chart252 m b ⁻¹' layer252 p = Set.univ :=
    Set.eq_univ_of_forall fun x => selectedV7261Mono e (selectedV7261Bound _ _ x)
  rw [u]
  exact isOpen_univ

theorem selectedV7269Chart (p j : ℕ) :
    chart252 (p+j+1) alt269 ⁻¹' hood269 p =
      (Subtype.val '' tube264 (chart252 (p+j+1) alt269 ⁻¹' hood269 p) : Set (D (p+j+1))) := by
  let R := stage269 (layer252 p) p j
  have a : chart252 (p+j+1) alt269 ⁻¹' hood269 p = chart252 (p+j+1) alt269 ⁻¹' step269 R (p+j) := by
    ext x
    have e := selectedV7269Trace (S := layer252 p) (p := p) (j+1)
      (selectedV7261Bound (p+j+1) alt269 x)
    rw [stage269] at e
    exact e
  have b : tube264 (chart252 (p+j+1) alt269 ⁻¹' hood269 p) =
      tube264 (chart252 (p+j+1) alt269 ⁻¹' R) := by
    ext x
    exact selectedV7269Trace j (selectedV7262Face alt269 _ (selectedV7262Hit x))
  rw [b,a]
  exact selectedV7269Preimage (selectedV7269Bound (Set.Subset.refl _) j)

theorem selectedV7269Final (o : IsOpen S)
    (eq : chart252 (n+1) alt269 ⁻¹' S =
      (Subtype.val '' tube264 (chart252 (n+1) alt269 ⁻¹' S) : Set (D (n+1))))
    (inside : ∀ x : T268 S alt269 n, cell268 x ∈ S)
    (V : Set (W268 S (n+1))) (lo : IsOpen (old268 ⁻¹' V))
    (hi : IsOpen ((fun x : T268 S alt269 n =>
      (⟨cell268 x,inside x,selectedV7261Bound _ _ _⟩ : W268 S (n+1))) ⁻¹' V)) :
    IsOpen V := by
  let R : Set Real252 := Subtype.val '' V
  obtain ⟨O,u,d⟩ := isOpen_induced_iff.mp lo
  have small (m : ℕ) (e : m ≤ n) (b : Labels252) : IsOpen (chart252 m b ⁻¹' R) := by
    have r : chart252 m b ⁻¹' R = chart252 m b ⁻¹' (S ∩ O) := by
      ext x
      have k := selectedV7261Mono e (selectedV7261Bound m b x)
      constructor
      · rintro ⟨z,h,t⟩
        have a : chart252 m b x ∈ S := t ▸ z.property.1
        let y : W268 S n := ⟨_,a,k⟩
        have l : y ∈ old268 ⁻¹' V := by
          change old268 y ∈ V
          rwa [show old268 y = z from Subtype.ext t.symm]
        rw [← d] at l
        exact ⟨a,l⟩
      rintro ⟨a,l⟩
      let y : W268 S n := ⟨_,a,k⟩
      have h : y ∈ Subtype.val ⁻¹' O := l
      rw [d] at h
      exact ⟨old268 y,h,rfl⟩
    rw [r]
    exact (o.inter u).preimage (selectedV7252Continuous _ _)
  have top : IsOpen (chart252 (n+1) alt269 ⁻¹' R) := by
    let f (x : T268 S alt269 n) : W268 S (n+1) := ⟨cell268 x,inside x,selectedV7261Bound _ _ _⟩
    have v : chart252 (n+1) alt269 ⁻¹' R =
        Subtype.val '' (Subtype.val '' (f ⁻¹' V)) := by
      ext x
      constructor
      · rintro ⟨z,h,t⟩
        have a : x ∈ chart252 (n+1) alt269 ⁻¹' S := by
          change chart252 (n+1) alt269 x ∈ S
          rw [← t]
          exact z.property.1
        rw [eq] at a
        obtain ⟨y,g,rfl⟩ := a
        have l : f ⟨y,g⟩ = z := Subtype.ext t.symm
        exact ⟨y,⟨⟨y,g⟩,show f ⟨y,g⟩ ∈ V by rwa [l],rfl⟩,rfl⟩
      rintro ⟨_,⟨y,h,rfl⟩,rfl⟩
      exact ⟨f y,h,rfl⟩
    rw [v]
    have w : IsOpen (tube264 (chart252 (n+1) alt269 ⁻¹' S)) :=
      (o.preimage (selectedV7252Continuous _ _)).preimage (selectedV7262Radial _)
    exact (selectedV7262Open _).isOpenMap_subtype_val _ (w.isOpenMap_subtype_val _ hi)
  have a : R ⊆ layer252 (n+1) := by rintro _ ⟨z,_,rfl⟩; exact z.property.2
  have h : weak269 R (n+1) := by
    intro m e b
    rcases Nat.eq_or_lt_of_le e with rfl|l
    · rcases selectedV7269Cases b (n+1) with r|⟨i,k,t⟩
      · rwa [r]
      rw [selectedV7269Merge b i k t]
      exact (small n le_rfl _).preimage (selectedV7269Continuous i k)
    exact small m (by omega) b
  have r : V = (Subtype.val : W268 S (n+1) → Real252) ⁻¹' extend269 R (n+1) := by
    ext z
    have e := selectedV7269Trace (S := R) (p := n+1) 0 z.property.2
    refine Iff.trans ?_ e.symm
    constructor
    · intro u
      exact ⟨z,u,rfl⟩
    rintro ⟨y,u,t⟩
    exact (show y = z from Subtype.ext t) ▸ u
  rw [r]
  exact (selectedV7269Open h a).preimage continuous_subtype_val

theorem selectedV7269Inside (p j : ℕ) (x : T268 (hood269 p) alt269 (p+j)) :
    cell268 x ∈ hood269 p := by
  change x.val.val ∈ chart252 (p+j+1) alt269 ⁻¹' hood269 p
  exact (Set.ext_iff.mp (selectedV7269Chart p j) x.val.val).mpr ⟨x.val,x.property,rfl⟩

def attach269 (p j : ℕ) : Attach268 (hood269 p) (p+j) where
  label := alt269
  alternating := selectedV7269Alt
  inside := selectedV7269Inside p j
  cover := by
    intro z d
    obtain ⟨m,b,t,e⟩ := selectedV7252Coverage z.val
    obtain ⟨k,y,pos,u⟩ := selectedV7269Normal m (path252 b) t
    have r := u.trans e
    have l : p+j < k := by
      by_contra! a
      exact d (r ▸ selectedV7261Mono a (selectedV7261Bound _ _ y))
    have a : k = p+j+1 := by
      by_contra h
      cases k with
      | zero => omega
      | succ k =>
        have v := selectedV7261Mono (by omega : p+j+1 ≤ k) z.property.2
        rw [← r] at v
        obtain ⟨i,q⟩ := (selectedV7268Boundary (selectedV7268Top selectedV7269Alt) y).mp v
        exact (pos i).ne q.symm
    subst k
    have h : y ∈ chart252 (p+j+1) alt269 ⁻¹' hood269 p := by
      change chart252 (p+j+1) alt269 y ∈ hood269 p
      rw [r]
      exact z.property.1
    rw [selectedV7269Chart p j] at h
    obtain ⟨x,t,rfl⟩ := h
    exact ⟨⟨x,t⟩,r⟩
  finalOpen := selectedV7269Final (selectedV7269Hood p).1 (selectedV7269Chart p j) (selectedV7269Inside p j)

theorem selectedV7269Global (p : ℕ) :
    ∃ S : Set Real252, IsOpen S ∧ layer252 p ⊆ S ∧
      ∃ K : C(↥S × I,↥S), (∀ z, K (z,0) = z ∧ (K (z,1)).val ∈ layer252 p) ∧
        ∀ z : S, z.val ∈ layer252 p → ∀ t, K (z,t) = z :=
  ⟨hood269 p,(selectedV7269Hood p).1,(selectedV7269Hood p).2,
    selectedV7268Global (selectedV7269Hood p).1 (selectedV7269Hood p).2 (attach269 p)⟩
end Extensions

section Kernel

theorem selectedV7269Point (x y : D 0) : x = y := by
  apply Subtype.ext
  funext i
  have h := x.property.2
  have k := y.property.2
  rw [Fin.sum_univ_one] at h k
  have e : i = 0 := Fin.ext (by omega)
  rw [e,h,k]

def time269 (x : D 1) : I :=
  ⟨x.val 0,x.property.1 _,by
    have e := x.property.2
    rw [Fin.sum_univ_two] at e
    linarith [x.property.1 1]⟩

theorem selectedV7269Edge (b : Labels252) (x y : D n) :
    ∃ g : C(D 1,Real252),
      g.comp (face262 0 0) = ContinuousMap.const _ (chart252 n b x) ∧
      g.comp (face262 0 1) = ContinuousMap.const _ (chart252 n b y) := by
  obtain ⟨H,a,d,_,_⟩ := selectedV7252Homotopy (cell262 n b)
    (ContinuousMap.const (D 0) x) (ContinuousMap.const _ y) ∅ (by simp)
  have c : Continuous time269 :=
    ((continuous_apply (0 : Fin 2)).comp continuous_subtype_val).subtype_mk _
  refine ⟨⟨fun t => H (time269 t,center251 0),H.continuous.comp (c.prodMk continuous_const)⟩,?_,?_⟩
  · apply ContinuousMap.ext
    intro z
    have e : time269 (face262 0 0 z) = 0 :=
      Subtype.ext (selectedV7263Zero 0 (by decide) z)
    change H (time269 (face262 0 0 z),center251 0) = _
    rw [e]
    exact a _
  apply ContinuousMap.ext
  intro z
  have e : time269 (face262 0 1 z) = 1 := by
    apply Subtype.ext
    have t := (face262 0 1 z).property.2
    have r : (face262 0 1 z).val 1 = 0 := selectedV7263Zero 1 (by decide) z
    rw [Fin.sum_univ_two,r,add_zero] at t
    exact t
  change H (time269 (face262 0 1 z),center251 0) = _
  rw [e]
  exact d _

theorem selectedV7269HZero (A : Mark262) (h : invisible268 A)
    (closed : ∀ (s : Sim231 U 1) g b, diff262 A s g b = 0)
    (s : Sim231 U 0) (g : C(D 0,Real252)) (b : Labels252) : A 0 s g b = 0 := by
  have step (j : ℕ) (l : Labels252) (x : D j) (c : Labels252) :
      A 0 s (ContinuousMap.const _ (chart252 j l x)) c = 0 := by
    induction j generalizing l c with
    | zero =>
      apply h
      apply (selectedV7267Vertex _ _).mpr
      rintro _ ⟨v,rfl⟩
      exact selectedV7261Bound 0 l x
    | succ j ih =>
      let y := face262 j 0 (center251 j)
      obtain ⟨G,r,t⟩ := selectedV7269Edge l x y
      let S : Sim231 U 1 := ContinuousMap.const _ (s (center251 0))
      let u : Labels252 := fun k => c (k-1)
      let f (i : ℕ) := A 0 (pack242 S (fun k : Index249 0 => ix242 1 (skip242 i k.val)))
        (G.comp (face262 0 i)) (u ∘ skip242 i)
      have eq : alt242 2 f = 0 := closed S G u
      have z : f 0 - f 1 = 0 := by
        rw [selectedV7242Next,selectedV7242Next] at eq
        simpa [alt242,sub_eq_add_neg] using eq
      have p (i : ℕ) : pack242 S (fun k : Index249 0 => ix242 1 (skip242 i k.val)) = s := by
        apply ContinuousMap.ext
        intro v
        exact congrArg s (selectedV7269Point (center251 0) v)
      have e : u ∘ skip242 0 = c := by funext k; simp [u,skip242]
      have w : chart252 (j+1) l y = chart252 j (l ∘ skip242 0) (center251 j) :=
        DFunLike.congr_fun (selectedV7263Face l 0 (by omega : 0 < j+2)) _
      unfold f at z
      rw [p,p,r,t,e,w] at z
      exact (sub_eq_zero.mp z).trans (ih _ _ _)
  obtain ⟨m,e,x,a⟩ := selectedV7252Coverage (g (center251 0))
  have r : g = ContinuousMap.const _ (chart252 m (path252 e) x) := by
    apply ContinuousMap.ext
    intro v
    exact (congrArg g (selectedV7269Point v (center251 0))).trans a.symm
  rw [r]
  exact step _ _ _ _

theorem selectedV7269Base (z : Real252) (e : z ∈ layer252 0) (b : Labels252) (x : D 0) :
    z = chart252 0 b x := by
  obtain ⟨m,c,t,rfl⟩ := selectedV7252Coverage z
  obtain ⟨k,y,pos,r⟩ := selectedV7269Normal m (path252 c) t
  rw [← r] at e ⊢
  cases k with
  | zero =>
    rw [selectedV7269Point y x,(selectedV7269Cases b 0).resolve_right (by rintro ⟨_,h,_⟩; omega)]
  | succ k =>
    have a := selectedV7261Mono (Nat.zero_le k) e
    obtain ⟨i,h⟩ := (selectedV7268Boundary (selectedV7268Top selectedV7269Alt) y).mp a
    exact False.elim ((pos i).ne h.symm)

def cut269 (A : Mark262) : Mark262 :=
  fun j s g b => if j = 0 then residual267 A j s g b else 0

theorem selectedV7269Cut (A : Mark262) : invisible268 (cut269 A) := by
  intro j s g b h
  cases j with
  | zero =>
    have e : g = cell262 0 b := ContinuousMap.ext fun x =>
      selectedV7269Base (g x) ((selectedV7267Vertex g b).mp h ⟨x,rfl⟩) b x
    rw [e]
    exact sub_self _
  | succ j => rfl

def exactOne269 (A K : Mark262) := ∀ (s : Sim231 U 1) g b,
  diff262 A s g b = K 1 s g b

theorem selectedV7269HOne (K : Mark262) (h : invisible268 K) :
    (∃ A, exactOne269 A K) ↔ ∃ A, invisible268 A ∧ exactOne269 A K := by
  constructor
  · rintro ⟨A,d⟩
    refine ⟨cut269 A,selectedV7269Cut A,?_⟩
    intro s g b
    change diff262 (residual267 A) s g b = _
    rw [selectedV7267Chain,d s g b,d s (cell262 1 b) b,
      h 1 s _ b ⟨selectedV7264Chart _ _,selectedV7266Reverse _ _⟩,sub_zero]
  · rintro ⟨A,_,d⟩
    exact ⟨A,d⟩
end Kernel

section Local
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
variable {b : Bool} {x y : X₀}
def at269 (x : X₀) : Sim231 X₀ 0 := ContinuousMap.const _ x
abbrev Point269 (x : X₀) := Sheet263 (at269 x)
abbrev Line269 (b : Bool) (x : X₀) := Fibre263 b (at269 x)

def start269 (u : Point269 x) := u.val (center251 0)

theorem selectedV7269Start (u : Point269 x) : down230 (start269 u) = x :=
  DFunLike.congr_fun u.property (center251 0)

theorem selectedV7269Pin {u v : Point269 x} (h : start269 u = start269 v) : u = v := by
  apply Subtype.ext
  apply ContinuousMap.ext
  intro z
  rw [selectedV7269Point z (center251 0)]
  exact h

def path269 (P : Path x y) (u : Point269 x) : C(I,Cover230) :=
  selectedV7230Universal.1.liftPath P.toContinuousMap (start269 u)
    (P.source.trans (selectedV7269Start u).symm)

theorem selectedV7269Path (P : Path x y) (u : Point269 x) :
    path269 P u 0 = start269 u ∧ ∀ t, down230 (path269 P u t) = P t :=
  ⟨selectedV7230Universal.1.liftPath_zero _ _ _,
    fun t => congrFun (selectedV7230Universal.1.liftPath_lifts P.toContinuousMap (start269 u)
      (P.source.trans (selectedV7269Start u).symm)) t⟩

def end269 (P : Path x y) (u : Point269 x) : Point269 y :=
  ⟨ContinuousMap.const _ (path269 P u 1),ContinuousMap.ext fun _ =>
    ((selectedV7269Path P u).2 1).trans P.target⟩

theorem selectedV7269Lift (P : Path x y) (u : Point269 x) (L : C(I,Cover230))
    (l : ∀ t, down230 (L t) = P t) (e : L 0 = start269 u) : L = path269 P u :=
  (selectedV7230Universal.1.eq_liftPath_iff'
    (show P.toContinuousMap 0 = down230 (start269 u) from P.source.trans (selectedV7269Start u).symm)).mpr
      ⟨funext l,e⟩

theorem selectedV7269Turn (P : Path x y) (u : Point269 x) :
    end269 P (turn263 u) = turn263 (end269 P u) := by
  have e := selectedV7269Lift P (turn263 u) (deck233.hom.comp (path269 P u))
    (selectedV7269Path P u).2 (congrArg deck233.hom (selectedV7269Path P u).1)
  exact selectedV7269Pin (DFunLike.congr_fun e.symm 1)

def carry269 (b : Bool) (P : Path x y) : Line269 b x ≃ Line269 b y :=
  let u : Point269 x := ⟨pick238 (at269 x),selectedV7238Pick _⟩
  transport263 b u (end269 P u)

theorem selectedV7269Carry (P : Path x y) (u : Point269 x) :
    carry269 b P = transport263 b u (end269 P u) := by
  let v : Point269 x := ⟨pick238 (at269 x),selectedV7238Pick _⟩
  rcases selectedV7263Two v u with e|e
  · rw [e]; rfl
  rw [e,selectedV7269Turn]
  exact (selectedV7263Parallel v (end269 P v)).symm

theorem selectedV7269Homotopy (P Q : Path x y) (H : C(I × I,X₀))
    (a : ∀ s, H (0,s) = P s) (d : ∀ s, H (1,s) = Q s)
    (l : ∀ t, H (t,0) = x) (r : ∀ t, H (t,1) = y) :
    carry269 b P = carry269 b Q := by
  let u : Point269 x := ⟨pick238 (at269 x),selectedV7238Pick _⟩
  let c := selectedV7230Universal.1
  have h : ∀ s, H (0,s) = down230 (path269 P u s) :=
    fun s => (a s).trans ((selectedV7269Path P u).2 s).symm
  let W := c.liftHomotopy H (path269 P u) h
  have w (t s) : down230 (W (t,s)) = H (t,s) :=
    congrFun (c.liftHomotopy_lifts H (path269 P u) h) (t,s)
  have k (s) : W (0,s) = path269 P u s := c.liftHomotopy_zero H (path269 P u) h s
  have fixed (s : I) (v : X₀) (e : ∀ t, H (t,s) = v) : W (1,s) = path269 P u s :=
    (c.const_of_comp
      (show Continuous (fun t => W (t,s)) from W.continuous.comp (continuous_id.prodMk continuous_const))
      (fun t j => ((w t s).trans (e t)).trans ((w j s).trans (e j)).symm) 1 0).trans (k s)
  let L : C(I,Cover230) := ⟨fun s => W (1,s),W.continuous.comp (continuous_const.prodMk continuous_id)⟩
  have e := selectedV7269Lift Q u L (fun s => (w 1 s).trans (d s))
    ((fixed 0 x l).trans (selectedV7269Path P u).1)
  have t : end269 P u = end269 Q u :=
    selectedV7269Pin ((fixed 1 y r).symm.trans (DFunLike.congr_fun e 1))
  rw [selectedV7269Carry P u,selectedV7269Carry Q u,t]


theorem selectedV7269Times {c : Bool} (P : Path x y) (F : Line269 b x) (G : Line269 c x) :
    carry269 (b ^^ c) P (times263 F G) = times263 (carry269 b P F) (carry269 c P G) := by
  let u : Point269 x := ⟨pick238 (at269 x),selectedV7238Pick _⟩
  rw [selectedV7269Carry P u,selectedV7269Carry P u,selectedV7269Carry P u]
  apply (selectedV7263Eval (b := b ^^ c) (end269 P u)).injective
  exact (selectedV7263Value u (end269 P u) (times263 F G)).trans
    (congrArg₂ (· * ·) (selectedV7263Value u (end269 P u) F)
      (selectedV7263Value u (end269 P u) G)).symm

theorem selectedV7269Compare (s : Sim231 X₀ n) (z w : D n) (P : Path z w) :
    carry269 b (P.map s.continuous) =
      route267 b s (ContinuousMap.const (D 0) z) (ContinuousMap.const (D 0) w) := by
  let u : Sheet263 s := ⟨pick238 s,selectedV7238Pick _⟩
  let g := ContinuousMap.const (D 0) z
  let l := ContinuousMap.const (D 0) w
  let v : Point269 (s z) := restrict263 u g
  have h : u.val.comp P.toContinuousMap = path269 (P.map s.continuous) v := by
    apply selectedV7269Lift
    · intro t
      exact DFunLike.congr_fun u.property (P t)
    exact congrArg u.val P.source
  have e : end269 (P.map s.continuous) v = restrict263 u l :=
    selectedV7269Pin ((DFunLike.congr_fun h.symm 1).trans (congrArg u.val P.target))
  exact (selectedV7269Carry (b := b) (P.map s.continuous) v).trans
    ((congrArg (transport263 b v) e).trans (selectedV7267Transport u g l).symm)

def straight269 (z w : D n) : Path z w := by
  have c : Continuous (fun t : I => mix252 t z w) := by
    unfold mix252
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact ((continuous_const.sub continuous_subtype_val).mul continuous_const).add
      (continuous_subtype_val.mul continuous_const)
  exact ⟨⟨_,c⟩,selectedV7252Start z w,selectedV7252End z w⟩

def vertex269 (n : ℕ) : D n := _root_.stdSimplex.vertex 0

def anchor269 (b : Bool) (s : Sim231 X₀ n) :
    Fibre263 b s ≃ Line269 b (s (vertex269 n)) :=
  (along263 b s (ContinuousMap.const (D 0) (vertex269 n))).symm

def transfer269 (b : Bool) (s : Sim231 X₀ n) (g : C(D m,D n)) :=
  carry269 b ((straight269 (g (vertex269 m)) (vertex269 n)).map s.continuous)

theorem selectedV7269Anchor (s : Sim231 X₀ n) (g : C(D m,D n)) (F : Fibre263 b (s.comp g)) :
    anchor269 b s (along263 b s g F) =
      transfer269 b s g (anchor269 b (s.comp g) F) := by
  unfold transfer269
  rw [selectedV7269Compare]
  let a := ContinuousMap.const (D 0) (vertex269 m)
  let v := ContinuousMap.const (D 0) (vertex269 n)
  let T := (along263 b (s.comp g) a).symm F
  change (along263 b s v).symm (along263 b s g F) =
    (along263 b s v).symm (along263 b s (g.comp a) T)
  rw [← selectedV7263Compose g a T]
  unfold T
  rw [Equiv.apply_symm_apply]

abbrev Vertex269 (b : Bool) (n : ℕ) := ∀ s : Sim231 X₀ n, Line269 b (s (vertex269 n))

def first269 (b : Bool) (n : ℕ) : Local264 b n ≃ Vertex269 b n where
  toFun F s := anchor269 b s (F s)
  invFun F s := (anchor269 b s).symm (F s)
  left_inv _ := funext fun s => (anchor269 b s).symm_apply_apply _
  right_inv _ := funext fun s => (anchor269 b s).apply_symm_apply _

def front269 (p q : ℕ) : C(D p,D (p+q)) :=
  ⟨_root_.stdSimplex.map (fun i : Index249 p => ix242 (p+q) i.val),
    _root_.stdSimplex.continuous_map _⟩

def back269 (p q : ℕ) : C(D q,D (p+q)) :=
  ⟨_root_.stdSimplex.map (fun i : Index249 q => ix242 (p+q) (p+i.val)),
    _root_.stdSimplex.continuous_map _⟩

def vertexCup269 {c : Bool} (F : Vertex269 b p) (G : Vertex269 c q) : Vertex269 (b ^^ c) (p+q) :=
  fun s => times263 (transfer269 b s (front269 p q) (F (s.comp (front269 p q))))
    (transfer269 c s (back269 p q) (G (s.comp (back269 p q))))

theorem selectedV7269Multiply {c : Bool} (s : Sim231 X₀ n) (F : Fibre263 b s) (G : Fibre263 c s) :
    anchor269 (b ^^ c) s (times263 F G) =
      times263 (anchor269 b s F) (anchor269 c s G) := by
  let v := ContinuousMap.const (D 0) (vertex269 n)
  let u : Sheet263 s := ⟨pick238 s,selectedV7238Pick _⟩
  apply (along263 (b ^^ c) s v).injective
  change along263 (b ^^ c) s v ((along263 (b ^^ c) s v).symm (times263 F G)) = _
  rw [Equiv.apply_symm_apply]
  have ev {d : Bool} (A : Fibre263 d s) : (anchor269 d s A).val (restrict263 u v) = A.val u := by
    have e := selectedV7263Value (restrict263 u v) u (anchor269 d s A)
    rw [← selectedV7263Along u v] at e
    exact e.symm.trans (congrArg (fun W : Fibre263 d s => W.val u) ((along263 d s v).apply_symm_apply A))
  apply (selectedV7263Eval (b := b ^^ c) u).injective
  rw [selectedV7263Along u v]
  exact (congrArg₂ (· * ·) (ev F) (ev G)).symm.trans
    (selectedV7263Value (restrict263 u v) u (times263 (anchor269 b s F) (anchor269 c s G))).symm

theorem selectedV7269AW {c : Bool} (F : Local264 b p) (G : Local264 c q) :
    first269 (b ^^ c) (p+q) (cup263 F G) = vertexCup269 (first269 b p F) (first269 c q G) := by
  funext s
  change anchor269 (b ^^ c) s (times263
    (along263 b s (front269 p q) (F (s.comp (front269 p q))))
    (along263 c s (back269 p q) (G (s.comp (back269 p q))))) = _
  rw [selectedV7269Multiply,selectedV7269Anchor,selectedV7269Anchor]
  rfl

def vertexDiff269 (F : Vertex269 b n) (s : Sim231 X₀ (n+1))
    (u : Point269 (s (vertex269 (n+1)))) :=
  alt242 (n+2) (fun i =>
    (transfer269 b s (face262 n i) (F (s.comp (face262 n i)))).val u)

theorem selectedV7269Delta (F : Local264 b n) (s : Sim231 X₀ (n+1)) (u : Sheet263 s) :
    vertexDiff269 (first269 b n F) s
      (restrict263 u (ContinuousMap.const (D 0) (vertex269 (n+1)))) = dl264 F s u := by
  apply selectedV7242Eq
  intro i _
  let g := face262 n i
  let v := ContinuousMap.const (D 0) (vertex269 (n+1))
  let A := along263 b s g (F (s.comp g))
  change (transfer269 b s g (anchor269 b (s.comp g) (F (s.comp g)))).val (restrict263 u v) = A.val u
  rw [← selectedV7269Anchor]
  have e := selectedV7263Value (restrict263 u v) u (anchor269 b s A)
  rw [← selectedV7263Along u v] at e
  exact e.symm.trans (congrArg (fun W : Fibre263 b s => W.val u) ((along263 b s v).apply_symm_apply A))

def pin269 {j : ℕ} {s : Sim231 X₀ j} (u : Sheet263 s) : Point269 (s (vertex269 j)) :=
  restrict263 u (ContinuousMap.const (D 0) (vertex269 j))

theorem selectedV7269Eval {s : Sim231 X₀ n} (u : Sheet263 s) (F : Fibre263 b s) :
    (anchor269 b s F).val (pin269 u) = F.val u := by
  let v := ContinuousMap.const (D 0) (vertex269 n)
  have e := selectedV7263Value (restrict263 u v) u (anchor269 b s F)
  rw [← selectedV7263Along u v] at e
  exact e.symm.trans (congrArg (fun W : Fibre263 b s => W.val u) ((along263 b s v).apply_symm_apply F))

theorem selectedV7269Pins (s : Sim231 X₀ n) :
    Function.Surjective (pin269 (s := s)) :=
  (selectedV7267Restrict (s := s) (ContinuousMap.const (D 0) (vertex269 n))).2

abbrev ZV269 (b : Bool) (n : ℕ) :=
  {F : Vertex269 b n // ∀ s u, vertexDiff269 F s u = 0}

def cycle269 (b : Bool) (n : ℕ) : ZL264 b n ≃ ZV269 b n where
  toFun F := ⟨first269 b n F.val,by
    intro s u
    obtain ⟨v,rfl⟩ := selectedV7269Pins s u
    exact (selectedV7269Delta F.val s v).trans (F.property s v)⟩
  invFun G := ⟨(first269 b n).symm G.val,by
    intro s u
    rw [← selectedV7269Delta,Equiv.apply_symm_apply]
    exact G.property _ _⟩
  left_inv F := Subtype.ext ((first269 b n).symm_apply_apply F.val)
  right_inv F := Subtype.ext ((first269 b n).apply_symm_apply F.val)

def vRel269 (b : Bool) : (j : ℕ) → ZV269 b j → ZV269 b j → Prop
  | 0 => Eq
  | j+1 => fun F G => ∃ H : Vertex269 b j, ∀ s u,
      (F.val s).val u - (G.val s).val u = vertexDiff269 H s u

theorem selectedV7269Exact (F G : ZL264 b n) :
    locRel266 b n F G ↔ vRel269 b n (cycle269 b n F) (cycle269 b n G) := by
  cases n with
  | zero => exact (cycle269 b 0).injective.eq_iff.symm
  | succ n =>
    constructor
    · rintro ⟨H,h⟩
      refine ⟨first269 b n H,?_⟩
      intro s u
      obtain ⟨v,rfl⟩ := selectedV7269Pins s u
      exact (congrArg₂ (· - ·) (selectedV7269Eval v (F.val s))
        (selectedV7269Eval v (G.val s))).trans ((h s v).trans (selectedV7269Delta H s v).symm)
    rintro ⟨H,h⟩
    obtain ⟨A,rfl⟩ := (first269 b n).surjective H
    refine ⟨A,fun s v => ?_⟩
    exact (congrArg₂ (· - ·) (selectedV7269Eval v (F.val s))
      (selectedV7269Eval v (G.val s))).symm.trans ((h s (pin269 v)).trans (selectedV7269Delta A s v))

abbrev HV269 (b : Bool) (n : ℕ) := Quot (vRel269 b n)

def iso269 (b : Bool) (n : ℕ) : L266 b n ≃ HV269 b n where
  toFun := Quot.map (cycle269 b n) (fun _ _ h => (selectedV7269Exact _ _).mp h)
  invFun := Quot.map (cycle269 b n).symm (by
    intro F G h
    rw [selectedV7269Exact,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
    exact h)
  left_inv x := by
    refine Quot.inductionOn x ?_
    intro F
    exact congrArg (Quot.mk _) ((cycle269 b n).symm_apply_apply F)
  right_inv x := by
    refine Quot.inductionOn x ?_
    intro F
    exact congrArg (Quot.mk _) ((cycle269 b n).apply_symm_apply F)

def vTimes269 {c : Bool} (x : HV269 b p) (y : HV269 c q) : HV269 (b ^^ c) (p+q) :=
  iso269 _ _ (localTimes266 ((iso269 b p).symm x) ((iso269 c q).symm y))

theorem selectedV7269Cup {c : Bool} (F : ZV269 b p) (G : ZV269 c q) :
    ∃ H : ZV269 (b ^^ c) (p+q), H.val = vertexCup269 F.val G.val ∧
      vTimes269 (Quot.mk _ F) (Quot.mk _ G) = Quot.mk _ H := by
  obtain ⟨A,rfl⟩ := (cycle269 b p).surjective F
  obtain ⟨B,rfl⟩ := (cycle269 c q).surjective G
  obtain ⟨C,e,w⟩ := selectedV7266Cup A B
  refine ⟨cycle269 _ _ C,?_,?_⟩
  · exact (congrArg (first269 _ _) e).trans (selectedV7269AW A.val B.val)
  change vTimes269 (iso269 b p (Quot.mk _ A)) (iso269 c q (Quot.mk _ B)) = _
  rw [vTimes269,Equiv.symm_apply_apply,Equiv.symm_apply_apply,w]
  rfl

def vertexPull269 (f : Map259) (F : Vertex269 b n) : Vertex269 b n :=
  fun s => pull263 (s := at269 (s (vertex269 n))) f (F (f.bot.comp s))

theorem selectedV7269Pull (f : Map259) (F : Local264 b n) :
    first269 b n (locPull264 f F) = vertexPull269 f (first269 b n F) := by
  funext s
  apply Subtype.ext
  funext v
  obtain ⟨u,rfl⟩ := selectedV7269Pins s v
  exact (selectedV7269Eval u (locPull264 f F s)).trans
    (selectedV7269Eval (map263 f u) (F (f.bot.comp s))).symm

def vz269 (f : Map259) (F : ZV269 b n) : ZV269 b n :=
  ⟨vertexPull269 f F.val,by
    obtain ⟨A,rfl⟩ := (cycle269 b n).surjective F
    change ∀ s u, vertexDiff269 (vertexPull269 f (first269 b n A.val)) s u = 0
    rw [← selectedV7269Pull]
    exact (cycle269 b n (lz264 f A)).property⟩

theorem selectedV7269Map (f : Map259) (F : ZL264 b n) :
    vz269 f (cycle269 b n F) = cycle269 b n (lz264 f F) :=
  Subtype.ext (selectedV7269Pull f F.val).symm

def vPull269 (f : Map259) : HV269 b n → HV269 b n :=
  Quot.map (vz269 f) (by
    intro F G h
    obtain ⟨A,rfl⟩ := (cycle269 b n).surjective F
    obtain ⟨B,rfl⟩ := (cycle269 b n).surjective G
    rw [selectedV7269Map,selectedV7269Map,← selectedV7269Exact]
    have e := (selectedV7269Exact A B).mpr h
    cases n with
    | zero => exact congrArg (lz264 f) (show A = B from e)
    | succ n => exact selectedV7264LocalExact f A B e)

theorem selectedV7269Natural (f : Map259) (x : L266 b n) :
    vPull269 f (iso269 b n x) = iso269 b n (pull266 f x) := by
  refine Quot.inductionOn x ?_
  intro F
  exact congrArg (Quot.mk _) (selectedV7269Map f F)

def vAdd269 (x y : HV269 b n) : HV269 b n :=
  iso269 _ _ (localSum267 ((iso269 b n).symm x) ((iso269 b n).symm y))

theorem selectedV7269SumClass (F G : ZV269 b n) :
    ∃ H : ZV269 b n, (∀ s u, (H.val s).val u = (F.val s).val u + (G.val s).val u) ∧
      vAdd269 (Quot.mk _ F) (Quot.mk _ G) = Quot.mk _ H := by
  obtain ⟨A,rfl⟩ := (cycle269 b n).surjective F
  obtain ⟨B,rfl⟩ := (cycle269 b n).surjective G
  obtain ⟨C,e,w⟩ := selectedV7267Sum A B
  refine ⟨cycle269 _ _ C,?_,?_⟩
  · intro s u
    obtain ⟨v,rfl⟩ := selectedV7269Pins s u
    exact (selectedV7269Eval v (C.val s)).trans ((e s v).trans
      (congrArg₂ (· + ·) (selectedV7269Eval v (A.val s)) (selectedV7269Eval v (B.val s))).symm)
  change vAdd269 (iso269 b n (Quot.mk _ A)) (iso269 b n (Quot.mk _ B)) = _
  rw [vAdd269,Equiv.symm_apply_apply,Equiv.symm_apply_apply,w]
  rfl

theorem selectedV7269Unit :
    ∃ E : ZV269 false 0, (∀ s u, (E.val s).val u = 1) ∧
      iso269 false 0 (cls268 one265) = Quot.mk _ E := by
  let A := cycle264 false 0 one265
  refine ⟨cycle269 false 0 A,?_,rfl⟩
  intro s u
  obtain ⟨v,rfl⟩ := selectedV7269Pins s u
  exact selectedV7269Eval v (A.val s)

theorem selectedV7269Structure {c : Bool} (x y : L266 b n) (z : L266 c m) (f : Map259) :
    iso269 b n (localSum267 x y) = vAdd269 (iso269 b n x) (iso269 b n y) ∧
    iso269 (b ^^ c) (n+m) (localTimes266 x z) = vTimes269 (iso269 b n x) (iso269 c m z) ∧
    vPull269 f (iso269 b n x) = iso269 b n (pull266 f x) := by
  refine ⟨?_,?_,selectedV7269Natural f x⟩
  · rw [vAdd269,Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rw [vTimes269,Equiv.symm_apply_apply,Equiv.symm_apply_apply]
end Local

section Trees
variable {Z : Type} [TopologicalSpace Z]

theorem selectedV7269Graft (i : Fin (m+1)) {u v : Tree254 Z n} {s t : Tree254 Z m}
    (a : Relation.EqvGen Step255 u v) (d : Relation.EqvGen Step255 s t) :
    Relation.ReflTransGen Sub262 (.insertAt i u s) (.insertAt i v t) :=
  .single (.both i (selectedV7259Path.mp a) (selectedV7259Path.mp d))

theorem selectedV7269Family {ι : Type} (h : 2 ≤ p) (i : Fin (m+1))
    (u v : ι → Tree254 (Rim248 p) n) (s t : ι → Tree254 (Rim248 p) m)
    (a : ∀ j, Relation.EqvGen Step255 (u j) (v j))
    (d : ∀ j, Relation.EqvGen Step255 (s j) (t j)) :
    let L := fun j => Tree254.insertAt i (u j) (s j)
    let R := fun j => Tree254.insertAt i (v j) (t j)
    ∃ H : ι → C(Metric248 p × I,Metric248 (n+m)),
      (∀ j z, H j (z,0) = eval254 (extendTree264 h (L j)) z ∧
        H j (z,1) = eval254 (extendTree264 h (R j)) z) ∧
      (∀ j (x : Rim248 p) r, H j (x.val,r) = eval254 (L j) x) ∧
      ∀ j k, Relation.EqvGen Step255 (u j) (u k) → Relation.EqvGen Step255 (s j) (s k) →
        ∀ (x : Rim248 p) r, H j (x.val,r) = H k (x.val,r) := by
  intro L R
  obtain ⟨H,e,g,_⟩ := selectedV7268Trees h L R (fun j => selectedV7269Graft i (a j) (d j))
  refine ⟨H,e,g,?_⟩
  intro j k l w x r
  rw [g,g]
  exact congrFun (selectedV7262Sub (selectedV7269Graft i l w)) x
end Trees

#print axioms selectedV7269Alt
#print axioms selectedV7269Sum
#print axioms selectedV7269Weight
#print axioms selectedV7269FuseSum
#print axioms selectedV7269Pack
#print axioms selectedV7269Continuous
#print axioms selectedV7269Cons
#print axioms selectedV7269MergeWord
#print axioms selectedV7269Merge
#print axioms selectedV7269Cases
#print axioms selectedV7269SkipSum
#print axioms selectedV7269Face
#print axioms selectedV7269Normal
#print axioms selectedV7269Unique
#print axioms selectedV7269Lower
#print axioms selectedV7269Radial
#print axioms selectedV7269Preimage
#print axioms selectedV7269Bad
#print axioms selectedV7269OpenTube
#print axioms selectedV7269Weak
#print axioms selectedV7269Bound
#print axioms selectedV7269Trace
#print axioms selectedV7269Open
#print axioms selectedV7269Hood
#print axioms selectedV7269Chart
#print axioms selectedV7269Final
#print axioms selectedV7269Inside
#print axioms selectedV7269Global
#print axioms selectedV7269Point
#print axioms selectedV7269Edge
#print axioms selectedV7269HZero
#print axioms selectedV7269Base
#print axioms selectedV7269Cut
#print axioms selectedV7269HOne
#print axioms selectedV7269Start
#print axioms selectedV7269Pin
#print axioms selectedV7269Path
#print axioms selectedV7269Lift
#print axioms selectedV7269Turn
#print axioms selectedV7269Carry
#print axioms selectedV7269Homotopy
#print axioms selectedV7269Times
#print axioms selectedV7269Compare
#print axioms selectedV7269Anchor
#print axioms selectedV7269Multiply
#print axioms selectedV7269AW
#print axioms selectedV7269Delta
#print axioms selectedV7269Eval
#print axioms selectedV7269Pins
#print axioms selectedV7269Exact
#print axioms selectedV7269Cup
#print axioms selectedV7269Pull
#print axioms selectedV7269Map
#print axioms selectedV7269Natural
#print axioms selectedV7269SumClass
#print axioms selectedV7269Unit
#print axioms selectedV7269Structure
#print axioms selectedV7269Graft
#print axioms selectedV7269Family
end
end KUOS.Architecture.QiC60KanV7269
