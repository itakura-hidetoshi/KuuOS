import KUOS.Architecture.QiC60KanV7_274

/-! Finite vertex descent, residual cochains and integral rigidity.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7275
open KUOS.Architecture.QiC60KanV7274
open KUOS.Architecture.QiC60KanV7273
open KUOS.Architecture.QiC60KanV7272
open KUOS.Architecture.QiC60KanV7271
open KUOS.Architecture.QiC60KanV7270
open KUOS.Architecture.QiC60KanV7269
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

open KUOS.Architecture.QiC60KanV7239 KUOS.Architecture.QiC60KanV7223
open Homeomorph
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "M₀" => _root_.stdSimplex.map

open Topology


abbrev Bits275 (n : ℕ) := Fin (n+1) → Bool
abbrev Finite275 := ∀ j : ℕ, Sim231 U j → C(D j,Real252) → Bits275 j → ℤ

def head275 (n : ℕ) (b : Labels252) : Bits275 n := fun i => b i.val
def cons275 (a : Bits275 n) (t : Labels252) := set274 n (a ∘ ix242 n) t

theorem selectedV7275Head (a : Bits275 n) (t : Labels252) :
    head275 n (cons275 a t) = a := by
  funext i
  rw [head275,cons275,set274,if_pos (by omega : i.val ≤ n),Function.comp_apply,
    show ix242 n i.val = i from Fin.ext (min_eq_left (by omega))]

theorem selectedV7275Cons (n : ℕ) (b t : Labels252) :
    cons275 (head275 n b) t = set274 n b t := by
  funext i
  unfold cons275 set274
  split
  · exact congrArg b (min_eq_left (by omega) : min i n = i)
  rfl

theorem selectedV7275Restore (n : ℕ) (b : Labels252) :
    cons275 (head275 n b) (tail274 n b) = b := by
  rw [selectedV7275Cons]
  funext i
  unfold set274 tail274
  split
  · rfl
  exact congrArg b (by omega)

def slice275 (A : Mark262) (t : Labels252) : Finite275 :=
  fun j s g a => A j s g (cons275 a t)

def assemble275 (F : Labels252 → Finite275) : Mark262 :=
  fun j s g b => F (tail274 j b) j s g (head275 j b)

def diag275 (A : Finite275) := assemble275 (fun _ => A)

theorem selectedV7275Slice (F : Labels252 → Finite275) :
    slice275 (assemble275 F) = F := by
  funext t j s g a
  rw [slice275,assemble275,selectedV7275Head,cons275,selectedV7274Tail]

theorem selectedV7275Assemble (A : Mark262) :
    assemble275 (slice275 A) = A := by
  funext j s g b
  rw [assemble275,slice275,selectedV7275Restore]

def split275 : Mark262 ≃+ (Labels252 → Finite275) where
  toFun := slice275
  invFun := assemble275
  left_inv := selectedV7275Assemble
  right_inv := selectedV7275Slice
  map_add' _ _ := rfl

theorem selectedV7275Reset (A : Mark262) (t : Labels252) :
    diag275 (slice275 A t) = reset274 t A := by
  funext j s g b
  change A j s g (cons275 (head275 j b) t) = _
  rw [selectedV7275Cons]
  rfl

theorem selectedV7275Diagonal (A : Finite275) (t : Labels252) :
    slice275 (diag275 A) t = A := congrFun (selectedV7275Slice (fun _ => A)) t

theorem selectedV7275Ext {A B : Mark262}
    (h : ∀ t, slice275 A t = slice275 B t) : A = B :=
  split275.injective (funext h)

def d275 (A : Finite275) := slice275 (delta271 (diag275 A)) empty274

theorem selectedV7275Chain (A : Mark262) (t : Labels252) :
    slice275 (delta271 A) t = d275 (slice275 A t) := by
  rw [d275,selectedV7275Reset,selectedV7274Reset,← selectedV7275Reset,selectedV7275Diagonal]

theorem selectedV7275Square (A : Finite275) : d275 (d275 A) = 0 := by
  have e := selectedV7275Chain (delta271 (diag275 A)) empty274
  rw [selectedV7271Square] at e
  exact e.symm

theorem selectedV7275Face (A : Finite275) (s : Sim231 U (n+1))
    (g : C(D (n+1),Real252)) (a : Bits275 (n+1)) :
    d275 A (n+1) s g a = alt242 (n+2) (fun i =>
      A n (pack242 s (skip263 n i)) (g.comp (face262 n i)) (a ∘ skip263 n i)) := by
  change diff262 (diag275 A) s g (cons275 a empty274) = _
  apply selectedV7242Eq
  intro i _
  have h : head275 n (cons275 a empty274 ∘ skip242 i) = a ∘ skip263 n i := by
    funext j
    change cons275 a empty274 (skip242 i j.val) = _
    rw [← selectedV7263Skip i j]
    exact congrFun (selectedV7275Head a empty274) (skip263 n i j)
  unfold diag275 assemble275
  rw [h]
  rfl

def residual275 (A : Finite275) :=
  hidden272 (diag275 A) ∧ extract273 (diag275 A) = 0

def kernel275 (A : Mark262) := hidden272 A ∧ coeff274 A = 0

theorem selectedV7275Kernel (A : Mark262) :
    kernel275 A ↔ ∀ t, residual275 (slice275 A t) := by
  constructor
  · rintro ⟨h,d⟩ t
    rw [residual275,selectedV7275Reset]
    exact ⟨selectedV7274Hidden t A h,congrFun d t⟩
  intro h
  constructor
  · intro j s g b u
    have e := (h (tail274 j b)).1 j s g b u
    change A j s g (cons275 (head275 j b) (tail274 j b)) = 0 at e
    rwa [selectedV7275Restore] at e
  funext t
  have e := (h t).2
  rwa [selectedV7275Reset] at e

theorem selectedV7275Exact (A : Mark262) :
    (∃ B, kernel275 B ∧ delta271 B = A) ↔
      ∀ t, ∃ C, residual275 C ∧ d275 C = slice275 A t := by
  constructor
  · rintro ⟨B,h,rfl⟩ t
    exact ⟨_,(selectedV7275Kernel B).mp h t,(selectedV7275Chain B t).symm⟩
  intro h
  choose C k e using h
  refine ⟨assemble275 C,?_,?_⟩
  · rwa [selectedV7275Kernel,selectedV7275Slice]
  apply selectedV7275Ext
  intro t
  rw [selectedV7275Chain,selectedV7275Slice,e]

theorem selectedV7275Acyclic :
    (∀ A, kernel275 A → delta271 A = 0 → ∃ B, kernel275 B ∧ delta271 B = A) ↔
    (∀ C, residual275 C → d275 C = 0 → ∃ D, residual275 D ∧ d275 D = C) := by
  constructor
  · intro h C k d
    have a : kernel275 (diag275 C) := by
      rw [selectedV7275Kernel]
      intro t
      rwa [selectedV7275Diagonal]
    have b : delta271 (diag275 C) = 0 := by
      apply selectedV7275Ext
      intro t
      rw [selectedV7275Chain,selectedV7275Diagonal,d]
      rfl
    have w := (selectedV7275Exact _).mp (h _ a b) empty274
    rwa [selectedV7275Diagonal] at w
  intro h A k d
  apply (selectedV7275Exact A).mpr
  intro t
  apply h _ ((selectedV7275Kernel A).mp k t)
  rw [← selectedV7275Chain,d]
  rfl

def product275 (p q : ℕ) (A B : Finite275) :=
  slice275 (cup274 p q (diag275 A) (diag275 B)) empty274

theorem selectedV7275Sub (f : Fin (m+1) → Fin (n+1)) (b t : Labels252) :
    sub274 f (set274 n b t) = set274 m (sub274 f b) t := by
  funext i
  unfold sub274
  rw [selectedV7274Tail]
  simp only [set274,if_pos (show (f (ix242 m i)).val ≤ n by omega)]
  split <;> rfl

theorem selectedV7275CupReset (p q : ℕ) (A B : Mark262) (t : Labels252) :
    reset274 t (cup274 p q A B) = cup274 p q (reset274 t A) (reset274 t B) := by
  funext j s g b
  by_cases h : j = p+q
  · subst j
    simp only [reset274,cup274,↓reduceDIte,selectedV7275Sub]
  simp [reset274,cup274,h]

theorem selectedV7275Product (p q : ℕ) (A B : Mark262) (t : Labels252) :
    slice275 (cup274 p q A B) t = product275 p q (slice275 A t) (slice275 B t) := by
  rw [product275,selectedV7275Reset,selectedV7275Reset,← selectedV7275CupReset,
    ← selectedV7275Reset,selectedV7275Diagonal]

theorem selectedV7275Filter (i : ℤ) (A : Mark262) :
    markedRel262 i A ↔ ∀ t, markedRel262 i (diag275 (slice275 A t)) := by
  constructor
  · intro h t j s g b k u v
    exact h j s g _ k u v
  intro h j s g b k u v
  have e := h (tail274 j b) j s g b k u v
  change A j s g (cons275 (head275 j b) (tail274 j b)) = 0 at e
  rwa [selectedV7275Restore] at e
#print axioms selectedV7275Head
#print axioms selectedV7275Cons
#print axioms selectedV7275Restore
#print axioms selectedV7275Slice
#print axioms selectedV7275Assemble
#print axioms selectedV7275Reset
#print axioms selectedV7275Diagonal
#print axioms selectedV7275Ext
#print axioms selectedV7275Chain
#print axioms selectedV7275Square
#print axioms selectedV7275Face
#print axioms selectedV7275Kernel
#print axioms selectedV7275Exact
#print axioms selectedV7275Acyclic
#print axioms selectedV7275Sub
#print axioms selectedV7275CupReset
#print axioms selectedV7275Product
#print axioms selectedV7275Filter
end
end KUOS.Architecture.QiC60KanV7275
