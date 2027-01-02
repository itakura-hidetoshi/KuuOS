import KUOS.Architecture.QiC60KanV7_275

/-! Mixed shuffle obstruction in the finite residual complex.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7276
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

def probe276 (A : Mark262) (s : Sim231 U n) : Test248 Bool (Index249 n)
  | [] => 0
  | a::l => A l.length
      (pack242 s (fun i : Index249 l.length => (read249 a (a::l) i.val).2))
      (cell262 _ (fun i => (read249 a (a::l) i).1)) (fun _ => false)

theorem selectedV7276Probe (A : Mark262) (s : Sim231 U n) (r : ℕ)
    (v : ℕ → Bool × Index249 n) :
    probe276 A s (trace249 (r+1) v) =
    A r (pack242 s (fun i : Index249 r => (v i.val).2)) (cell262 _ (fun i => (v i).1))
      (fun _ => false) := by
  have d (l : List (Bool × Index249 n)) (e : l.length = r+1)
      (p : ∀ i, i < r+1 → read249 (l.headD (false,0)) l i = v i) :
      probe276 A s l = A r (pack242 s (fun i : Index249 r => (v i.val).2))
        (cell262 _ (fun i => (v i).1)) (fun _ => false) := by
    cases l with
    | nil => simp at e
    | cons a l =>
      have h : l.length = r := Nat.succ.inj e
      subst r
      have q (i) (hi : i < l.length+1) : read249 a (a::l) i = v i := p i hi
      have z : cell262 l.length (fun i => (read249 a (a::l) i).1) =
          cell262 l.length (fun i => (v i).1) := by
        apply ContinuousMap.ext
        intro y
        apply Subtype.ext
        change baseMap251 _ _ y = baseMap251 _ _ y
        unfold baseMap251
        rw [selectedV7251TraceEq (l.length+1) (fun i => (read249 a (a::l) i).1)
          (fun i => (v i).1) (fun i hi => congrArg Prod.fst (q i hi))]
      have w : (fun i : Index249 l.length => (read249 a (a::l) i.val).2) =
          (fun i : Index249 l.length => (v i.val).2) := funext fun i =>
        congrArg Prod.snd (q _ i.isLt)
      rw [probe276,w,z]
  exact d _ (selectedV7250Trace _ _) (selectedV7249Read _ _ _)

theorem selectedV7276Restrict (A : Mark262) (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 (Prod.map id θ) 1 (probe276 A (pack242 s θ)) (probe276 A s) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    rw [← show trace249 (l.length+1) v = a::l from selectedV7251List a (a::l),
      selectedV7250MapTrace,selectedV7276Probe,selectedV7276Probe]
    have e : pack242 (pack242 s θ) (fun i : Index249 l.length => (v i.val).2) =
        pack242 s (fun i : Index249 l.length => θ (v i.val).2) := by
      apply ContinuousMap.ext
      intro y
      change s (M₀ θ (M₀ (fun i : Index249 l.length => (v i.val).2) y)) = _
      rw [_root_.stdSimplex.map_comp_apply]
      rfl
    rw [e]
    rfl

theorem selectedV7276Flip (A : Mark262) (s : Sim231 U n) :
    intertwine249 (Prod.map Bool.not id) 1 (probe276 A s) (probe276 A s) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    rw [← show trace249 (l.length+1) v = a::l from selectedV7251List a (a::l),
      selectedV7250MapTrace,selectedV7276Probe,selectedV7276Probe]
    have e : cell262 l.length (fun i => !(v i).1) = cell262 l.length (fun i => (v i).1) :=
      ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck _ (fun i => (v i).1) _)
    change A _ _ (cell262 l.length (fun i => !(v i).1)) _ = _
    rw [e]
    rfl

theorem selectedV7276Diff (A : Mark262) (s : Sim231 U n) :
    probe276 (delta271 A) s = faces248 (probe276 A s) := by
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    let v := read249 a (a::b::l)
    rw [← show trace249 (l.length+2) v = a::b::l from selectedV7251List a (a::b::l),
      selectedV7276Probe,selectedV7249Alt]
    unfold delta271 diff262
    apply selectedV7242Eq
    intro i hi
    rw [selectedV7276Probe,selectedV7263Face (fun j => (v j).1) i hi]
    have e : pack242 (pack242 s (fun j : Index249 (l.length+1) => (v j.val).2))
        (skip263 l.length i) =
        pack242 s (fun j : Index249 l.length => (v (skip242 i j.val)).2) := by
      apply ContinuousMap.ext
      intro y
      change s (M₀ (fun j : Index249 (l.length+1) => (v j.val).2)
        (M₀ (skip263 l.length i) y)) = _
      rw [_root_.stdSimplex.map_comp_apply]
      have k : (fun j : Index249 (l.length+1) => (v j.val).2) ∘ skip263 l.length i =
          (fun j : Index249 l.length => (v (skip242 i j.val)).2) := by
        funext j
        rw [Function.comp_apply,selectedV7263Skip]
      rw [k]
      rfl
    exact congrArg (fun w => A l.length w (cell262 _ ((fun j => (v j).1) ∘ skip242 i))
      (fun _ => false)) e

def pair276 (A : Mark262) (x : List Bool) (r : ℕ) : Co242 r :=
  extend231 (X := U) fun s => grid248 x (trace249 (r+1) (ix242 r)) (probe276 A s)

theorem selectedV7276Trace (f : Mark262) (x : List Bool) (s : Sim231 U n)
    (r : ℕ) (v : ℕ → Index249 n) :
    win242 (pair276 f x r) s v = grid248 x (trace249 (r+1) v) (probe276 f s) := by
  let θ : Index249 r → Index249 n := fun j => v j.val
  have e := selectedV7249Grid id θ 1 _ _ (selectedV7276Restrict f s θ) x
    (trace249 (r+1) (ix242 r))
  have a : trace249 (r+1) (θ ∘ ix242 r) = trace249 (r+1) v := by
    apply selectedV7251TraceEq
    intro i h
    simp [θ,ix242,min_eq_left (by omega : i ≤ r)]
  rw [List.map_id,selectedV7250MapTrace,a,one_mul] at e
  rw [win242,pair276,selectedV7231Basis]
  exact e.symm

theorem selectedV7276Eval (f : Mark262) (x : List Bool) (s : Sim231 U n)
    (y : List (Index249 n)) (a : y.length = m+1) :
    local249 (pair276 f x m) s y = grid248 x y (probe276 f s) := by
  have t : trace249 (m+1) (read249 0 y) = y := by rw [← a,selectedV7251List]
  unfold local249
  rw [selectedV7276Trace,t]

theorem selectedV7276Tensor (f : Mark262) (a : Bool) (x : List Bool) (r : ℕ) :
    pair276 (delta271 f) (a::x) (r+1) =
      horizontal259 (a::x) (fun l => pair276 f l (r+1)) +
      sign259 (a::x) • del242 (pair276 f (a::x) r) := by
  apply selectedV7231Ext
  intro s
  let y := trace249 (r+2) (ix242 (r+1))
  have u : y.length = r+2 := selectedV7250Trace _ _
  have e := selectedV7259Vertical s y u (fun l => grid248 (a::x) l (probe276 f s))
    (pair276 f (a::x) r) (fun z h => (selectedV7276Eval f _ s z h).symm)
  unfold local249 at e
  have j : win242 (del242 (pair276 f (a::x) r)) s (read249 0 y) =
      del242 (pair276 f (a::x) r) (B s) := by
    rw [← selectedV7242Id]
    exact selectedV7242Win _ _ fun i h => selectedV7249Read _ _ _ i (by omega)
  rw [j] at e
  have t : grid248 (a::x) y (faces248 (probe276 f s)) =
      faces248 (fun l => grid248 l y (probe276 f s)) (a::x) +
      (-1:ℤ)^x.length * faces248 (fun l => grid248 (a::x) l (probe276 f s)) y := by
    exact selectedV7248Boundary _ _ _ _ _ (.inr rfl)
  rw [e] at t
  rw [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
  change pair276 _ _ _ (B s) = faces248 (fun l => pair276 f l (r+1) (B s)) (a::x) + _
  simp only [pair276,selectedV7231Basis,selectedV7276Diff]
  exact t


def cycle276 := B (tile238 1).val - B (tile238 0).val

theorem selectedV7276Cycle : boundary236 U 1 cycle276 = 0 := by
  unfold cycle276
  rw [selectedV7242D2,map_sub,dTwo231,selectedV7231Basis,selectedV7231Basis]
  have u (k : ℤ) (i : Fin 3) : face231 (tile238 k).val i = ContinuousMap.const _ O :=
    (tile238 k).property i
  simp only [u,sub_self]

def check276 (A : Mark262) (x : List Bool) := pair276 A x 2 cycle276

theorem selectedV7276Invariant (A : Mark262) : invariant273 (check276 A) := by
  intro l
  have e : pair276 A (l.map Bool.not) 2 = pair276 A l 2 := by
    apply selectedV7231Ext
    intro s
    have h := selectedV7249Grid Bool.not id 1 _ _ (selectedV7276Flip A s) l
      (trace249 3 (ix242 2))
    rw [List.map_id,one_mul] at h
    rw [pair276,pair276,selectedV7231Basis,selectedV7231Basis]
    exact h
  unfold check276
  rw [e]

theorem selectedV7276Boundary (A : Mark262) (a : Bool) (l : List Bool) :
    check276 (delta271 A) (a::l) = faces248 (check276 A) (a::l) := by
  unfold check276
  rw [selectedV7276Tensor A a l 1,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
    del242,AddMonoidHom.comp_apply,selectedV7276Cycle,map_zero,smul_zero,add_zero]
  rfl

def detect276 (A : Mark262) := check276 A [false,true,false] + check276 A [false,false,false]

theorem selectedV7276Even (A : Mark262) : detect276 (delta271 A) = 2 * check276 A [false,true] := by
  have e : check276 A [true,false] = check276 A [false,true] :=
    selectedV7276Invariant A [false,true]
  rw [detect276,selectedV7276Boundary,selectedV7276Boundary]
  simp only [faces248,e]
  ring
#print axioms selectedV7276Probe
#print axioms selectedV7276Restrict
#print axioms selectedV7276Flip
#print axioms selectedV7276Diff
#print axioms selectedV7276Trace
#print axioms selectedV7276Eval
#print axioms selectedV7276Tensor
#print axioms selectedV7276Cycle
#print axioms selectedV7276Invariant
#print axioms selectedV7276Boundary
#print axioms selectedV7276Even
end
end KUOS.Architecture.QiC60KanV7276
