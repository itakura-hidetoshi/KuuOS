import KUOS.Architecture.QiC60KanV7_272

/-! Normalized bar retraction and integral defects of marked descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7273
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
def zig273 (a : Bool) : ℕ → List Bool
  | 0 => [a]
  | j+1 => a :: zig273 (!a) j

theorem selectedV7273Length (a : Bool) (j : ℕ) : (zig273 a j).length = j+1 := by
  induction j generalizing a with
  | zero => rfl
  | succ j ih => rw [zig273,List.length_cons,ih]

theorem selectedV7273Flip (a : Bool) (j : ℕ) :
    (zig273 a j).map Bool.not = zig273 (!a) j := by
  induction j generalizing a with
  | zero => rfl
  | succ j ih => rw [zig273,List.map_cons,ih,zig273 (!a) (j+1)]

def repeat273 (l : List Bool) := ∃ x a y, l = x ++ a::a::y

theorem selectedV7273Clean (a : Bool) (j : ℕ) : ¬ repeat273 (zig273 a j) := by
  induction j generalizing a with
  | zero =>
    rintro ⟨x,b,y,h⟩
    have d := congrArg List.length h
    simp [zig273] at d
  | succ j ih =>
    rintro ⟨x,b,y,h⟩
    rw [zig273] at h
    cases x with
    | nil =>
      cases j <;> cases a <;> simp [zig273] at h
    | cons c x =>
      exact ih (!a) ⟨x,b,y,(List.cons.inj h).2⟩

theorem selectedV7273Classify (a : Bool) (l : List Bool) :
    repeat273 (a::l) ∨ a::l = zig273 a l.length := by
  induction l generalizing a with
  | nil => exact Or.inr rfl
  | cons b l ih =>
    by_cases e : a = b
    · subst b
      exact Or.inl ⟨[],a,l,rfl⟩
    have k : b = !a := by cases a <;> cases b <;> simp_all
    rcases ih b with ⟨x,c,y,h⟩|h
    · exact Or.inl ⟨a::x,c,y,congrArg (List.cons a) h⟩
    right
    rw [List.length_cons,zig273,← k,← h]

def invariant273 (f : Fn248 Bool) := ∀ l, f (l.map Bool.not) = f l

open Classical in
def form273 (c : ℕ → ℤ) (l : List Bool) :=
  if repeat273 l then 0 else c (l.length-1)

theorem selectedV7273Form (c : ℕ → ℤ) (a : Bool) (j : ℕ) :
    form273 c (zig273 a j) = c j := by
  rw [form273,if_neg (selectedV7273Clean _ _),selectedV7273Length,Nat.add_sub_cancel]

theorem selectedV7273Reduced (c : ℕ → ℤ) : reduced248 (form273 c) := by
  intro x a y
  rw [form273,if_pos (show repeat273 _ from ⟨x,a,y,rfl⟩)]

theorem selectedV7273Invariant (c : ℕ → ℤ) : invariant273 (form273 c) := by
  rintro (_|⟨a,l⟩)
  · rfl
  rcases selectedV7273Classify a l with ⟨x,b,y,h⟩|h
  · rw [h,List.map_append,List.map_cons,List.map_cons,
      selectedV7273Reduced,selectedV7273Reduced]
  rw [h,selectedV7273Flip,selectedV7273Form,selectedV7273Form]

theorem selectedV7273Ends (f : Fn248 Bool) (d : reduced248 f) (a : Bool) (j : ℕ) :
    faces248 f (zig273 a (j+1)) =
      f (zig273 (!a) j) + (-1 : ℤ)^(j+1) * f (zig273 a j) := by
  induction j generalizing f a with
  | zero => simp [zig273,faces248,sub_eq_add_neg]
  | succ j ih =>
    rw [zig273 a (j+1+1),faces248,ih _ (fun x b y => d (a::x) b y)]
    have z : f (a::zig273 (!(!a)) j) = 0 := by
      rw [Bool.not_not]
      cases j with
      | zero => exact d [] a []
      | succ j => exact d [] a (zig273 (!a) j)
    dsimp only
    rw [z,zero_add,← show zig273 a (j+1) = a::zig273 (!a) j from rfl,pow_succ _ (j+1)]
    ring

def next273 (c : ℕ → ℤ) : ℕ → ℤ
  | 0 => 0
  | j+1 => c j + (-1 : ℤ)^(j+1) * c j

theorem selectedV7273Differential (c : ℕ → ℤ) (l : List Bool) (h : 2 ≤ l.length) :
    faces248 (form273 c) l = form273 (next273 c) l := by
  cases l with
  | nil => simp at h
  | cons a l =>
    rcases selectedV7273Classify a l with ⟨x,b,y,e⟩|e
    · have u := selectedV7248NormChain (form273 c) (a::l) h
      rw [selectedV7248Reduced _ (selectedV7273Reduced c)] at u
      rw [← u,e,selectedV7248Degenerate,selectedV7273Reduced]
    cases l with
    | nil => simp at h
    | cons b l =>
      rw [e,List.length_cons,selectedV7273Ends _ (selectedV7273Reduced c),
        selectedV7273Form,selectedV7273Form,selectedV7273Form,next273]

theorem selectedV7273Normalize (f : Fn248 Bool) (h : invariant273 f) :
    invariant273 (norm248 f) := by
  have a : intertwine249 Bool.not 1 f f := fun l => by rw [h,one_mul]
  intro l
  exact (selectedV7249Norm _ _ f f a l).trans (one_mul _)

theorem selectedV7273Even (f : Fn248 Bool) (h : invariant273 f) (j : ℕ) :
    norm248 (faces248 f) (zig273 false (2*j+2)) =
      2 * norm248 f (zig273 false (2*j+1)) := by
  rw [selectedV7248NormChain _ _ (by rw [selectedV7273Length]; omega),
    selectedV7273Ends _ (selectedV7248Degenerate f) false (2*j+1),
    ← selectedV7273Flip,selectedV7273Normalize f h]
  rw [show 2*j+1+1 = 2*(j+1) by omega,pow_mul]
  norm_num
  ring

#print axioms selectedV7273Length
#print axioms selectedV7273Flip
#print axioms selectedV7273Clean
#print axioms selectedV7273Classify
#print axioms selectedV7273Form
#print axioms selectedV7273Reduced
#print axioms selectedV7273Invariant
#print axioms selectedV7273Ends
#print axioms selectedV7273Differential
#print axioms selectedV7273Normalize
#print axioms selectedV7273Even
end
end KUOS.Architecture.QiC60KanV7273
