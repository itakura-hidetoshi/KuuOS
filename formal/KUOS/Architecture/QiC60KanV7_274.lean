import KUOS.Architecture.QiC60KanV7_273

/-! Tailwise normalized bar splitting and relative obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7274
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

def tail274 (n : ℕ) (b : Labels252) : Labels252 := fun k => b (k+(n+1))

def set274 (n : ℕ) (b t : Labels252) : Labels252 :=
  fun i => if i ≤ n then b i else t (i-(n+1))

theorem selectedV7274Tail (n : ℕ) (b t : Labels252) :
    tail274 n (set274 n b t) = t := by
  funext k
  simp only [tail274,set274,if_neg (by omega : ¬ k+(n+1) ≤ n),Nat.add_sub_cancel]

theorem selectedV7274Skip (b : Labels252) (i : ℕ) (h : i < n+2) :
    tail274 n (b ∘ skip242 i) = tail274 (n+1) b := by
  funext k
  simp only [tail274,Function.comp_apply,skip242,if_neg (by omega : ¬ k+(n+1) < i)]
  rfl

theorem selectedV7274Set (b t : Labels252) (i : ℕ) (h : i < n+2) :
    set274 n (b ∘ skip242 i) t = set274 (n+1) b t ∘ skip242 i := by
  funext j
  simp only [set274,Function.comp_apply,skip242]
  split_ifs <;> first | rfl | omega | congr 1 <;> omega

def reset274 (t : Labels252) (A : Mark262) : Mark262 :=
  fun n s g b => A n s g (set274 n b t)

def glue274 (F : Labels252 → Mark262) : Mark262 :=
  fun n s g b => F (tail274 n b) n s g b

theorem selectedV7274Reset (t : Labels252) (A : Mark262) :
    delta271 (reset274 t A) = reset274 t (delta271 A) := by
  funext j s g b
  cases j with
  | zero => rfl
  | succ j =>
    change diff262 (reset274 t A) s g b = diff262 A s g (set274 (j+1) b t)
    apply selectedV7242Eq
    intro i hi
    unfold reset274
    rw [selectedV7274Set b t i hi]

theorem selectedV7274Glue (F : Labels252 → Mark262) :
    delta271 (glue274 F) = glue274 (fun t => delta271 (F t)) := by
  funext j s g b
  cases j with
  | zero => rfl
  | succ j =>
    change diff262 (glue274 F) s g b = diff262 (F (tail274 (j+1) b)) s g b
    apply selectedV7242Eq
    intro i hi
    unfold glue274
    rw [selectedV7274Skip b i hi]

theorem selectedV7274Hidden (t : Labels252) (A : Mark262) (a : hidden272 A) :
    hidden272 (reset274 t A) := by
  rintro n s g b ⟨L,d,e⟩
  refine a _ _ _ _ ⟨L,d,?_⟩
  intro i
  rw [e,set274,if_pos (by omega : i.val ≤ n)]

theorem selectedV7274Defect (t : Labels252) (c : ℕ → ℤ) :
    reset274 t (defect273 c) = defect273 c := by
  funext n s g b
  unfold reset274 defect273 inflate273
  apply congrArg (form273 c)
  apply selectedV7251TraceEq
  intro i hi
  rw [code273,code273,set274,if_pos (by omega : i ≤ n)]

abbrev Family274 := Labels252 → ℕ → ℤ

def bar274 (c : Family274) := glue274 (fun t => defect273 (c t))

def coeff274 (A : Mark262) : Family274 := fun t => extract273 (reset274 t A)

theorem selectedV7274Read (t : Labels252) (c : Family274) :
    reset274 t (bar274 c) = defect273 (c t) := by
  funext n s g b
  unfold reset274 bar274 glue274
  rw [selectedV7274Tail]
  exact congrFun (congrFun (congrFun (congrFun (selectedV7274Defect t (c t)) n) s) g) b

theorem selectedV7274Left (c : Family274) (h : ∀ t, c t 0 = 0) :
    coeff274 (bar274 c) = c := by
  funext t
  rw [coeff274,selectedV7274Read,selectedV7273Left _ (h t)]

theorem selectedV7274Extend (c : Family274) (h : ∀ t, c t 0 = 0) :
    hidden272 (bar274 c) := by
  intro n s g b a
  exact selectedV7273Hidden _ (h (tail274 n b)) n s g b a

theorem selectedV7274Chain (c : Family274) :
    delta271 (bar274 c) = bar274 (fun t => next273 (c t)) := by
  simp only [bar274,selectedV7274Glue,selectedV7273Chain]

theorem selectedV7274Extract (A : Mark262) :
    coeff274 (delta271 A) = fun t => next273 (coeff274 A t) := by
  funext t
  rw [coeff274,← selectedV7274Reset,selectedV7273Extract]
  rfl

def project274 (A : Mark262) := bar274 (coeff274 A)

theorem selectedV7274Project (A : Mark262) :
    hidden272 (project274 A) ∧ project274 (project274 A) = project274 A ∧
    project274 (delta271 A) = delta271 (project274 A) ∧
    coeff274 (A - project274 A) = 0 := by
  have e := selectedV7274Left (coeff274 A) (fun _ => rfl)
  refine ⟨selectedV7274Extend (coeff274 A) (fun _ => rfl),?_,?_,?_⟩
  · unfold project274
    rw [e]
  · unfold project274
    rw [selectedV7274Extract,selectedV7274Chain]
  funext t
  change extract273 (reset274 t A - reset274 t (project274 A)) = (0 : ℕ → ℤ)
  rw [selectedV7273Subtract]
  change coeff274 A t - coeff274 (bar274 (coeff274 A)) t = _
  rw [e,sub_self]

def empty274 : Labels252 := fun _ => false

theorem selectedV7274Old (A : Mark262) : coeff274 A empty274 = extract273 A := by
  have e : sample273 (reset274 empty274 A) = sample273 A := by
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      have d : set274 l.length empty274 empty274 = empty274 := by
        funext i
        simp [set274,empty274]
      change A _ _ _ (set274 l.length empty274 empty274) = _
      rw [d]
      rfl
  funext n
  cases n with
  | zero => rfl
  | succ n => rw [coeff274,extract273,e]; rfl

def family274 (j : ℕ) (a : Labels252 → ℤ) :=
  bar274 (fun t => spike273 (2*j+2) (a t))

theorem selectedV7274Closed (j : ℕ) (a : Labels252 → ℤ) :
    hidden272 (family274 j a) ∧ delta271 (family274 j a) = 0 := by
  refine ⟨selectedV7274Extend _ (fun t => by simp [spike273]),?_⟩
  unfold family274 bar274
  rw [selectedV7274Glue]
  simp only [selectedV7273Closed]
  rfl

theorem selectedV7274Exact (j : ℕ) (a : Labels252 → ℤ) :
    (∃ A, delta271 A = family274 j a) ↔ ∀ t, 2 ∣ a t := by
  constructor
  · rintro ⟨A,e⟩ t
    have h := selectedV7273Necessary (reset274 t A) j
    rw [selectedV7274Reset,e,family274,selectedV7274Read,
      selectedV7273Detect _ (by simp [spike273])] at h
    exact ⟨norm248 (sample273 (reset274 t A)) (zig273 false (2*j+1)),by simpa [spike273] using h⟩
  intro h
  choose B _ e using fun t => (selectedV7273Order j (a t)).mpr (h t)
  refine ⟨glue274 B,?_⟩
  rw [selectedV7274Glue]
  simp only [e]
  rfl

theorem selectedV7274Residual (j : ℕ) :
    ∃ A, hidden272 A ∧ extract273 A = 0 ∧ delta271 A = 0 ∧
      (∀ n s g b, n ≠ 2*j+2 → A n s g b = 0) ∧ ¬ ∃ B, delta271 B = A := by
  let a : Labels252 → ℤ := fun t => if t 0 then 1 else 0
  obtain ⟨h,d⟩ := selectedV7274Closed j a
  refine ⟨family274 j a,h,?_,d,?_,?_⟩
  · rw [← selectedV7274Old,family274,selectedV7274Left _ (fun _ => by simp [spike273])]
    funext i
    simp [spike273,a,empty274]
  · intro n s g b e
    simp [family274,bar274,glue274,defect273,inflate273,form273,spike273,selectedV7250Trace,e]
  intro e
  have k := (selectedV7274Exact j a).mp e (fun _ => true)
  norm_num [a] at k
#print axioms selectedV7274Tail
#print axioms selectedV7274Skip
#print axioms selectedV7274Set
#print axioms selectedV7274Reset
#print axioms selectedV7274Glue
#print axioms selectedV7274Hidden
#print axioms selectedV7274Defect
#print axioms selectedV7274Read
#print axioms selectedV7274Left
#print axioms selectedV7274Extend
#print axioms selectedV7274Chain
#print axioms selectedV7274Extract
#print axioms selectedV7274Project
#print axioms selectedV7274Old
#print axioms selectedV7274Closed
#print axioms selectedV7274Exact
#print axioms selectedV7274Residual
end
end KUOS.Architecture.QiC60KanV7274
