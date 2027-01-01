import KUOS.Architecture.QiC60KanV7_258

/-! Filtered excision for the labelled bar complex and descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7259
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


local notation "B" => basis231 (X := U)
local notation "d" => boundary236 U
variable {m p q : ℕ} {k : ℤ}
section Tensor

def fibre259 (f : charts250 k) (x : List Bool) (r : ℕ) : Co242 r :=
  extend231 (X := U) fun s => grid248 x (trace249 (r+1) (ix242 r)) (f.val r s)

theorem selectedV7259Trace (f : charts250 k) (x : List Bool) (s : Sim231 U n)
    (r : ℕ) (v : ℕ → Index249 n) :
    win242 (fibre259 f x r) s v = grid248 x (trace249 (r+1) v) (f.val n s) := by
  let θ : Index249 r → Index249 n := fun j => v j.val
  have e := selectedV7249Grid id θ 1 _ _ (f.property.1 (.restrict s θ)) x
    (trace249 (r+1) (ix242 r))
  have a : trace249 (r+1) (θ ∘ ix242 r) = trace249 (r+1) v := by
    apply selectedV7251TraceEq
    intro i h
    simp [θ,ix242,min_eq_left (by omega : i ≤ r)]
  rw [List.map_id,selectedV7250MapTrace,a,one_mul] at e
  rw [win242,fibre259,selectedV7231Basis]
  exact e.symm

theorem selectedV7259Eval (f : charts250 k) (x : List Bool) (s : Sim231 U n)
    (y : List (Index249 n)) (a : y.length = m+1) :
    local249 (fibre259 f x m) s y = grid248 x y (f.val n s) := by
  have t : trace249 (m+1) (read249 0 y) = y := by rw [← a,selectedV7251List]
  unfold local249
  rw [selectedV7259Trace,t]

theorem selectedV7259Vertical (s : Sim231 U n) (y : List (Index249 n))
    (a : y.length = m+2) (G : List (Index249 n) → ℤ) (F : Co242 m)
    (e : ∀ z : List (Index249 n), z.length = m+1 → G z = local249 F s z) :
    faces248 G y = local249 (del242 F) s y := by
  have b : faces248 (local249 F s) y = faces248 G y := by
    have t := selectedV7248Map id y (local249 F s) G (by
      intro z h
      rw [List.map_id,e z (by omega)])
    rwa [List.map_id] at t
  have t := selectedV7249Differential F s (read249 0 y)
  rw [← a,selectedV7251List] at t
  exact b.symm.trans t

def horizontal259 (x : List Bool) (F : List Bool → Co242 m) : Co242 m where
  toFun c := faces248 (fun t => F t c) x
  map_zero' := by
    have h (l : List Bool) : faces248 (fun _ : List Bool => (0:ℤ)) l = 0 := by
      induction l with
      | nil => rfl
      | cons b l ih => rw [faces248,ih,sub_zero]
    simp only [map_zero]
    exact h x
  map_add' a b := by
    simpa only [one_mul] using selectedV7248Faces x (fun t => F t (a+b))
      (fun t => F t a) (fun t => F t b) 1 (by intro t _; rw [map_add,one_mul])

def sign259 (x : List Bool) := (-1:ℤ)^(x.length-1)
theorem selectedV7259Tensor (f : charts250 k) (a : Bool) (x : List Bool) (r : ℕ) :
    fibre259 ((tower250 k).delta f) (a::x) (r+1) =
      horizontal259 (a::x) (fun l => fibre259 f l (r+1)) +
      sign259 (a::x) • del242 (fibre259 f (a::x) r) := by
  apply selectedV7231Ext
  intro s
  let y := trace249 (r+2) (ix242 (r+1))
  have u : y.length = r+2 := selectedV7250Trace _ _
  have e := selectedV7259Vertical s y u (fun l => grid248 (a::x) l (f.val _ s))
    (fibre259 f (a::x) r) (fun z h => (selectedV7259Eval f _ s z h).symm)
  unfold local249 at e
  have j : win242 (del242 (fibre259 f (a::x) r)) s (read249 0 y) =
      del242 (fibre259 f (a::x) r) (B s) := by
    rw [← selectedV7242Id]
    exact selectedV7242Win _ _ fun i h => selectedV7249Read _ _ _ i (by omega)
  rw [j] at e
  have t : grid248 (a::x) y (faces248 (f.val _ s)) =
      faces248 (fun l => grid248 l y (f.val _ s)) (a::x) +
      (-1:ℤ)^x.length * faces248 (fun l => grid248 (a::x) l (f.val _ s)) y := by
    exact selectedV7248Boundary _ _ _ _ _ (.inr (f.property.2 _ _))
  rw [e] at t
  rw [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
  change fibre259 _ _ _ (B s) = faces248 (fun l => fibre259 f l (r+1) (B s)) (a::x) + _
  simp only [fibre259,selectedV7231Basis]
  exact t

theorem selectedV7259Deck (f : charts250 k) (x : List Bool) (z : C233 n) :
    fibre259 f (x.map Bool.not) n (swap233 n z) = k * fibre259 f x n z := by
  have h : turn243 (fibre259 f (x.map Bool.not) n) = k • fibre259 f x n := by
    apply selectedV7231Ext
    intro s
    have t := selectedV7249Grid Bool.not id k _ _ (f.property.1 (.deck s)) x
      (trace249 (n+1) (ix242 n))
    rw [List.map_id] at t
    simp only [turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis,fibre259,
      AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
    exact t
  simpa only [turn243,AddMonoidHom.comp_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,
    Int.cast_id] using DFunLike.congr_fun h z

theorem selectedV7259Empty (f : charts250 k) (n : ℕ) : fibre259 f [] n = 0 := by
  apply selectedV7231Ext
  intro s
  rw [fibre259,selectedV7231Basis]
  rfl

theorem selectedV7259Level (f : charts250 k) {i : ℤ} (h : f ∈ (tower250 k).level i)
    (r : ℕ) (u : (r:ℤ) < i) (x : List Bool) (a : skeleton248 r x) (m : ℕ) :
    fibre259 f x m = 0 := by
  apply selectedV7231Ext
  intro s
  rw [fibre259,selectedV7231Basis]
  exact selectedV7248Grid _ (selectedV7248Skeleton r) _ (h m s r u) _ _ a
end Tensor

#print axioms selectedV7259Trace
#print axioms selectedV7259Eval
#print axioms selectedV7259Vertical
#print axioms selectedV7259Tensor
#print axioms selectedV7259Deck
#print axioms selectedV7259Empty
#print axioms selectedV7259Level
end
end KUOS.Architecture.QiC60KanV7259
