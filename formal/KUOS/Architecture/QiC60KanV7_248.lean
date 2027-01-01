import KUOS.Architecture.QiC60KanV7_247

/-! Shuffle boundaries and filtered contractions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d" => boundary236 U
local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ




section Paths
variable {A B' : Type}
def faces248 {T : Type} (f : List T → ℤ) : List T → ℤ
  | [] => 0
  | a::x => f x - faces248 (fun l => f (a::l)) x

theorem selectedV7248Faces {T : Type} (x : List T) (f g h : List T → ℤ) (s : ℤ)
    (e : ∀ z : List T, z.length+1 = x.length → f z = g z + s * h z) :
    faces248 f x = faces248 g x + s * faces248 h x := by
  induction x generalizing f g h with
  | nil => simp [faces248]
  | cons a x ih =>
    rw [faces248,faces248,faces248,e x rfl,
      ih _ (fun z => g (a::z)) (fun z => h (a::z)) (fun z u => e _ (by simp [u]))]
    ring

theorem selectedV7248Map {T S : Type} (r : T → S) (x : List T) (f : List S → ℤ)
    (g : List T → ℤ) (h : ∀ l : List T, l.length+1 = x.length → g l = f (l.map r)) :
    faces248 f (x.map r) = faces248 g x := by
  induction x generalizing f g with
  | nil => rfl
  | cons a x ih =>
    rw [List.map_cons,faces248,faces248,h x rfl,ih _ (fun z => g (a::z))]
    intro l e
    rw [h (a::l) (by simp [e]),List.map_cons]

theorem selectedV7248Sub (p q : ℕ) (f g : List Bool → ℤ) :
    shuffle247 p q (fun l => f l - g l) = shuffle247 p q f - shuffle247 p q g := by
  induction p generalizing q f g with
  | zero => rfl
  | succ p ih =>
    induction q generalizing f g with
    | zero => rfl
    | succ q j =>
      rw [shuffle247,shuffle247,shuffle247,
        ih _ (fun l => f (true::l)) (fun l => g (true::l)),
        j (fun l => f (false::l)) (fun l => g (false::l))]
      ring

def route248 (a : A) (x : List A) (b : B') (y : List B') : List Bool → List (A × B')
  | [] => [(a,b)]
  | true::l => (a,b)::route248 (x.headD a) x.tail b y l
  | false::l => (a,b)::route248 a x (y.headD b) y.tail l

abbrev Test248 (A B' : Type) := List (A × B') → ℤ
def grid248 : List A → List B' → Test248 A B' → ℤ
  | a::x,b::y,f => shuffle247 x.length y.length fun l => f (route248 a x b y l)
  | _,_,_ => 0

theorem selectedV7248Row (a : A) (b : B') (y : List B') (f : Test248 A B') :
    grid248 [a] (b::y) f = f ((b::y).map fun t => (a,t)) := by
  have e : route248 a [] b y (List.replicate y.length false) = (b::y).map fun t => (a,t) := by
    induction y generalizing b with
    | nil => rfl
    | cons c y ih =>
      rw [List.length_cons,List.replicate_succ,route248,List.map_cons,← ih c]; rfl
  rw [grid248,List.length_nil,shuffle247,e]

theorem selectedV7248Col (a : A) (x : List A) (b : B') (f : Test248 A B') :
    grid248 (a::x) [b] f = f ((a::x).map fun t => (t,b)) := by
  have e : route248 a x b [] (List.replicate x.length true) = (a::x).map fun t => (t,b) := by
    induction x generalizing a with
    | nil => rfl
    | cons c x ih =>
      rw [List.length_cons,List.replicate_succ,route248,List.map_cons,← ih c]; rfl
  have k (p : ℕ) (g : List Bool → ℤ) : shuffle247 p 0 g = g (List.replicate p true) := by
    cases p <;> rfl
  rw [grid248,List.length_nil,k,e]

theorem selectedV7248Step (a : A) (x : List A) (b : B') (y : List B') (f : Test248 A B')
    (h : 0 < x.length + y.length) :
    grid248 (a::x) (b::y) f = grid248 x (b::y) (fun l => f ((a,b)::l)) +
      (-1:ℤ)^x.length * grid248 (a::x) y (fun l => f ((a,b)::l)) := by
  cases x with
  | nil =>
    cases y with
    | nil => simp at h
    | cons c y => rw [selectedV7248Row,selectedV7248Row,List.map_cons]; simp [grid248]
  | cons c x =>
    cases y with
    | nil =>
      rw [selectedV7248Col,selectedV7248Col,List.map_cons]
      simp [grid248]
    | cons e y => rfl

theorem selectedV7248Cone (x : List A) (y : List B') (a : A × B') (f : Test248 A B') :
    grid248 x y (fun l => faces248 f (a::l)) =
      grid248 x y f - grid248 x y (faces248 (fun l => f (a::l))) := by
  cases x with
  | nil => simp [grid248]
  | cons u x =>
    cases y with
    | nil => simp [grid248]
    | cons v y =>
      rw [grid248,grid248,grid248,← selectedV7248Sub]
      rfl

theorem selectedV7248Boundary (a : A) (x : List A) (b : B') (y : List B') (f : Test248 A B')
    (h : 0 < x.length + y.length ∨ f [] = 0) :
    grid248 (a::x) (b::y) (faces248 f) =
      faces248 (fun l => grid248 l (b::y) f) (a::x) +
      (-1:ℤ)^x.length * faces248 (fun l => grid248 (a::x) l f) (b::y) := by
  induction x generalizing a y b f with
  | nil =>
    rw [selectedV7248Row,faces248,faces248,List.length_nil,pow_zero,one_mul]
    have e : grid248 ([] : List A) (b::y) f = 0 := rfl
    rw [e,sub_zero,zero_add]
    apply selectedV7248Map
    intro l u
    cases l with
    | nil =>
      simp only [List.length_nil,List.length_cons] at u h
      exact (h.resolve_left (by omega)).symm
    | cons j l => exact selectedV7248Row _ _ _ _
  | cons c x ih =>
    induction y generalizing b a f with
    | nil =>
      rw [selectedV7248Col,faces248 (fun l => grid248 _ l _) [b],faces248]
      have e : grid248 (a::c::x) ([] : List B') f = 0 := rfl
      rw [e,sub_zero,mul_zero,add_zero]
      apply selectedV7248Map
      intro l u
      cases l with
      | nil => simp at u
      | cons j l => exact selectedV7248Col _ _ _ _
    | cons e y j =>
      let g : Test248 A B' := fun l => f ((a,b)::l)
      have r := ih (a := c) (y := e::y) (b := b) (f := g) (Or.inl (by simp))
      have s := j (b := e) (a := a) (f := g) (Or.inl (by simp; omega))
      have u := selectedV7248Faces (c::x)
        (fun l => grid248 (a::l) (b::e::y) f)
        (fun l => grid248 l (b::e::y) g)
        (fun l => grid248 (a::l) (e::y) g) ((-1:ℤ)^x.length) (by
          intro l hl
          have t : l.length = x.length := by simpa using hl
          rw [← t]; exact selectedV7248Step _ _ _ _ _ (by simp))
      have v := selectedV7248Faces (e::y)
        (fun l => grid248 (a::c::x) (b::l) f)
        (fun l => grid248 (c::x) (b::l) g)
        (fun l => grid248 (a::c::x) l g) ((-1:ℤ)^(c::x).length) (by
          intro l _
          exact selectedV7248Step _ _ _ _ _ (by simp; omega))
      rw [selectedV7248Step _ _ _ _ _ (by simp; omega),selectedV7248Cone,selectedV7248Cone]
      change grid248 (c::x) (b::e::y) f - grid248 (c::x) (b::e::y) (faces248 g) +
        (-1:ℤ)^(c::x).length * (grid248 (a::c::x) (e::y) f -
        grid248 (a::c::x) (e::y) (faces248 g)) = _
      rw [r,s,faces248 (fun l => grid248 l (b::e::y) f) (a::c::x),
        faces248 (fun l => grid248 (a::c::x) l f) (b::e::y),u,v,
        faces248 (fun l => grid248 l (e::y) g) (a::c::x),
        faces248 (fun l => grid248 (c::x) l g) (b::e::y),
        List.length_cons,pow_succ]
      ring
end Paths

#print axioms selectedV7248Faces
#print axioms selectedV7248Map
#print axioms selectedV7248Sub
#print axioms selectedV7248Row
#print axioms selectedV7248Col
#print axioms selectedV7248Step
#print axioms selectedV7248Cone
#print axioms selectedV7248Boundary
end
end KUOS.Architecture.QiC60KanV7248
