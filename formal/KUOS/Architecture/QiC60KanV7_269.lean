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
      rw [selectedV7269Cons,selectedV7269Cons j]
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
    rw [Subsingleton.elim i 0,h]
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
end
end KUOS.Architecture.QiC60KanV7269
