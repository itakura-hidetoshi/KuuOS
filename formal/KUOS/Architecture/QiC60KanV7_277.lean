import KUOS.Architecture.QiC60KanV7_276

/-! Bigraded integral shuffle coordinates in the marked comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7277
open KUOS.Architecture.QiC60KanV7276
open KUOS.Architecture.QiC60KanV7275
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



open KUOS.Architecture.QiC60KanV7240
local notation "B" => basis231 (X := U)
local notation "O" => base230


def raw277 (s : Sim231 U n) : Fn248 (Index249 n)
  | [] => 0
  | a::l => local249 (power242 l.length) s (a::l)

theorem selectedV7277Raw (s : Sim231 U n) (l : List (Index249 n)) (e : l.length = p+1) :
    raw277 s l = local249 (power242 p) s l := by
  cases l with
  | nil => simp at e
  | cons a l =>
    have h := Nat.succ.inj e
    change l.length = p at h
    subst p
    rfl

theorem selectedV7277Natural (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 θ 1 (raw277 (pack242 s θ)) (raw277 s) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    rw [← show trace249 (l.length+1) v = a::l from selectedV7251List a (a::l),
      selectedV7250MapTrace,selectedV7277Raw _ _ (selectedV7250Trace _ _),
      selectedV7277Raw _ _ (selectedV7250Trace _ _),selectedV7249Natural]

theorem selectedV7277Closed (s : Sim231 U n) : faces248 (raw277 s) = 0 := by
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    have e := selectedV7259Vertical s (a::b::l) (show (a::b::l).length = l.length+2 from rfl) (raw277 s) (power242 l.length)
      (fun z h => selectedV7277Raw s z h)
    rw [e]
    exact selectedV7242Closed _ _ _

def vertical277 (s : Sim231 U n) := norm248 (raw277 s)

theorem selectedV7277Norm (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 θ 1 (vertical277 (pack242 s θ)) (vertical277 s) :=
  selectedV7249Norm θ 1 _ _ (selectedV7277Natural s θ)

theorem selectedV7277NormClosed (s : Sim231 U n) : faces248 (vertical277 s) = 0 := by
  have e : norm248 (0 : Fn248 (Index249 n)) = 0 := by
    have d := selectedV7248NormSub (raw277 s) (raw277 s)
    rwa [sub_self,sub_self] at d
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    rw [vertical277,← selectedV7248NormChain _ _ (by simp),selectedV7277Closed,e]


abbrev Field277 := ∀ n : ℕ, Sim231 U n → Fn248 (Index249 n)
def natural277 (F : Field277) := ∀ {m n : ℕ} (s : Sim231 U n) (θ : Index249 m → Index249 n),
  intertwine249 θ 1 (F m (pack242 s θ)) (F n s)

def read277 (F : Field277) (q : ℕ) : Co242 q :=
  extend231 (X := U) fun s => F q s (trace249 (q+1) (ix242 q))

theorem selectedV7277Read (F : Field277) (h : natural277 F) (s : Sim231 U n)
    (l : List (Index249 n)) (e : l.length = p+1) :
    local249 (read277 F p) s l = F n s l := by
  let θ := fun i : Index249 p => read249 0 l i.val
  have u := h s θ (trace249 (p+1) (ix242 p))
  have a : trace249 (p+1) (θ ∘ ix242 p) = l := by
    calc
      _ = trace249 (p+1) (read249 0 l) := by
        apply selectedV7251TraceEq
        intro i hi
        simp [θ,ix242,min_eq_left (by omega : i ≤ p)]
      _ = l := by rw [← e,selectedV7251List]
  rw [selectedV7250MapTrace,a,one_mul] at u
  rw [local249,win242,read277,selectedV7231Basis]
  exact u.symm

def normalized277 := read277 (fun _ s => vertical277 s)
def hom277 (p : ℕ) : Field277 := fun _ s => prism248 norm248 p (raw277 s)

theorem selectedV7277Hom (p : ℕ) : natural277 (hom277 p) := by
  intro m n s θ
  exact selectedV7249Prism θ 1 norm248 norm248 (selectedV7249Norm θ 1)
    p _ _ (selectedV7277Natural s θ)

theorem selectedV7277Period (p : ℕ) :
    power242 (p+1) - normalized277 (p+1) = del242 (read277 (hom277 p) p) := by
  apply selectedV7231Ext
  intro s
  let y := trace249 (p+2) (ix242 (p+1))
  have a : y.length = p+2 := selectedV7250Trace _ _
  have b := selectedV7248Normalize (p+1) (raw277 s) y a
  have z := selectedV7248PrismSub norm248 selectedV7248NormSub (p+1) (raw277 s) (raw277 s)
  rw [sub_self,sub_self] at z
  rw [selectedV7277Closed,z,Pi.zero_apply,zero_add,selectedV7277Raw s y a] at b
  have e := selectedV7259Vertical s y a (hom277 p _ s) (read277 (hom277 p) p)
    (fun l h => (selectedV7277Read _ (selectedV7277Hom p) s l h).symm)
  change faces248 (prism248 norm248 p (raw277 s)) y = _ at e
  change faces248 (prism248 norm248 p (raw277 s)) y = _ at b
  rw [e] at b
  unfold y at b
  rw [selectedV7249Eval,selectedV7249Eval,selectedV7242Id,selectedV7242Id] at b
  rw [AddMonoidHom.sub_apply,normalized277,read277,selectedV7231Basis]
  exact b.symm

theorem selectedV7277Cycle (j : ℕ) :
    ∃ z : Ch231 U (2*j+2), boundary236 U (2*j+1) z = 0 ∧ normalized277 (2*j+2) z = 1 := by
  have e : ∃ z : Ch231 U (2*j+2), boundary236 U (2*j+1) z = 0 ∧ power242 (2*j+2) z = 1 := by
    cases j with
    | zero => exact ⟨cycle276,selectedV7276Cycle,selectedV7276Value⟩
    | succ j =>
      obtain ⟨z,h,_⟩ := selectedV7242Generator j
      exact ⟨z.val,z.property,h⟩
  obtain ⟨z,d,v⟩ := e
  refine ⟨z,d,?_⟩
  have k := DFunLike.congr_fun (selectedV7277Period (2*j+1)) z
  rw [AddMonoidHom.sub_apply,del242,AddMonoidHom.comp_apply,d,map_zero] at k
  exact (sub_eq_zero.mp k).symm.trans v

def period277 (j : ℕ) := (selectedV7277Cycle j).choose

def test277 (A : Mark262) (j : ℕ) (x : List Bool) :=
  pair276 A x (2*j+2) (period277 j)

theorem selectedV7277Invariant (A : Mark262) (j : ℕ) : invariant273 (test277 A j) := by
  intro l
  have e : pair276 A (l.map Bool.not) (2*j+2) = pair276 A l (2*j+2) := by
    apply selectedV7231Ext
    intro s
    have h := selectedV7249Grid Bool.not id 1 _ _ (selectedV7276Flip A s) l
      (trace249 (2*j+3) (ix242 (2*j+2)))
    rw [List.map_id,one_mul] at h
    rw [pair276,pair276,selectedV7231Basis,selectedV7231Basis]
    exact h
  unfold test277
  rw [e]

theorem selectedV7277Boundary (A : Mark262) (j : ℕ) :
    test277 (delta271 A) j = faces248 (test277 A j) := by
  funext l
  cases l with
  | nil =>
    have e : pair276 (delta271 A) [] (2*j+2) = 0 := by
      apply selectedV7231Ext
      intro s
      rw [pair276,selectedV7231Basis]
      rfl
    rw [test277,e]
    rfl
  | cons a l =>
    unfold test277
    have h : boundary236 U (2*j+1) (period277 j) = 0 := (selectedV7277Cycle j).choose_spec.1
    rw [selectedV7276Tensor A a l (2*j+1),AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
      del242,AddMonoidHom.comp_apply,h,map_zero,smul_zero,add_zero]
    rfl

def detect277 (A : Mark262) (i j : ℕ) :=
  norm248 (test277 A j) (zig273 false (2*i+2))

theorem selectedV7277Even (A : Mark262) (i j : ℕ) :
    detect277 (delta271 A) i j = 2 * norm248 (test277 A j) (zig273 false (2*i+1)) := by
  rw [detect277,selectedV7277Boundary,selectedV7273Even _ (selectedV7277Invariant A j)]
#print axioms selectedV7277Raw
#print axioms selectedV7277Natural
#print axioms selectedV7277Closed
#print axioms selectedV7277Norm
#print axioms selectedV7277NormClosed
#print axioms selectedV7277Read
#print axioms selectedV7277Hom
#print axioms selectedV7277Period
#print axioms selectedV7277Cycle
#print axioms selectedV7277Invariant
#print axioms selectedV7277Boundary
#print axioms selectedV7277Even
end
end KUOS.Architecture.QiC60KanV7277
