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

theorem selectedV7248Cons {T : Type} (f : List T → ℤ) (a : T) (l : List T) :
    faces248 f (a::l) = f l - faces248 (fun t => f (a::t)) l := rfl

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
  | zero => simp [shuffle247]
  | succ p ih =>
    induction q generalizing f g with
    | zero => simp [shuffle247]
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
    cases p <;> simp [shuffle247]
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
    | cons e y => rw [grid248,grid248,grid248,List.length_cons,List.length_cons,shuffle247]; rfl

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
      rw [selectedV7248Col,selectedV7248Cons (fun l => grid248 (a::c::x) l f) b [],show ∀ g : List B' → ℤ, faces248 g [] = 0 from fun _ => rfl]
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
      have s := j (b := e) (a := a) (f := g) (Or.inl (by simp))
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
          exact selectedV7248Step _ _ _ _ _ (by simp))
      rw [selectedV7248Step _ _ _ _ _ (by simp),selectedV7248Cone,selectedV7248Cone]
      change grid248 (c::x) (b::e::y) f - grid248 (c::x) (b::e::y) (faces248 g) +
        (-1:ℤ)^(c::x).length * (grid248 (a::c::x) (e::y) f -
        grid248 (a::c::x) (e::y) (faces248 g)) = _
      rw [r,s,selectedV7248Cons (fun l => grid248 l (b::e::y) f) a (c::x),
        selectedV7248Cons (fun l => grid248 (a::c::x) l f) b (e::y),u,v,
        selectedV7248Cons (fun l => grid248 l (e::y) g) a (c::x),
        selectedV7248Cons (fun l => grid248 (c::x) l g) b (e::y),
        List.length_cons,pow_succ]
      ring
end Paths

section Diagonal
variable {A B' : Type}
abbrev Bi248 (A B' : Type) := List A → List B' → ℤ
def cut248 (F : Bi248 A B') : Test248 A B'
  | [] => 0
  | z::l => F [z.1] (z.2::l.map Prod.snd) + cut248 (fun x y => F (z.1::x) y) l

def tensor248 (F : Bi248 A B') (x : List A) (y : List B') :=
  faces248 (fun l => F l y) x + (-1:ℤ)^(x.length-1) * faces248 (F x) y

theorem selectedV7248Cuts (F G H : Bi248 A B') (l : List (A × B'))
    (e : ∀ a x b y, F (a::x) (b::y) = G (a::x) (b::y) - H (a::x) (b::y)) :
    cut248 F l = cut248 G l - cut248 H l := by
  induction l generalizing F G H with
  | nil => simp [cut248]
  | cons z l ih =>
    rw [cut248,cut248,cut248,e,ih _ (fun x y => G (z.1::x) y)
      (fun x y => H (z.1::x) y) (fun _ _ _ _ => e _ _ _ _)]
    ring

theorem selectedV7248CutChain (F : Bi248 A B') (empty : ∀ x, F x [] = 0) (z : A × B') (l : List (A × B')) :
    cut248 (tensor248 F) (z::l) =
      faces248 (cut248 F) (z::l) + F [] (z.2::l.map Prod.snd) := by
  induction l generalizing z F with
  | nil => simp [cut248,tensor248,faces248,empty]
  | cons w l ih =>
    let G : Bi248 A B' := fun x y => F (z.1::x) y
    let H : List (A × B') → ℤ := fun t => F [z.1] (z.2::t.map Prod.snd)
    have u : cut248 (fun x y => tensor248 F (z.1::x) y) (w::l) =
        cut248 F (w::l) - cut248 (tensor248 G) (w::l) := by
      apply selectedV7248Cuts; intro a x b y
      unfold tensor248 G
      rw [selectedV7248Cons (fun t => F t (b::y)) z.1 (a::x)]
      simp only [List.length_cons,Nat.add_sub_cancel,pow_succ]
      ring
    have v := selectedV7248Faces (w::l) (fun t => cut248 F (z::t)) H (cut248 G) 1
      (fun t _ => by rw [one_mul]; rfl)
    rw [one_mul] at v
    have j := selectedV7248Map Prod.snd (w::l) (fun t => F [z.1] (z.2::t)) H
      (fun _ _ => rfl)
    rw [cut248,u,ih G (fun _ => empty _) w,selectedV7248Cons (cut248 F) z _,v]
    unfold tensor248
    rw [selectedV7248Cons _ z.1 [],selectedV7248Cons (F [z.1]) z.2 _,j]
    simp only [show ∀ g : List A → ℤ, faces248 g [] = 0 from fun _ => rfl,List.length_singleton,Nat.sub_self,
      pow_zero,List.map_cons,G]
    ring

def round248 (f : Test248 A B') := cut248 (fun x y => grid248 x y f)

theorem selectedV7248CutEq (F G : Bi248 A B') (l : List (A × B'))
    (h : ∀ a (x : List A) b (y : List B'), x.length + y.length + 1 = l.length →
      F (a::x) (b::y) = G (a::x) (b::y)) :
    cut248 F l = cut248 G l := by
  induction l generalizing F G with
  | nil => rfl
  | cons z l ih =>
    rw [cut248,cut248,h _ _ _ _ (by simp),ih _ (fun x y => G (z.1::x) y)]
    intro a x b y e
    apply h; simp only [List.length_cons]; omega

theorem selectedV7248Round (f : Test248 A B') (l : List (A × B')) (h : 2 ≤ l.length) :
    round248 (faces248 f) l = faces248 (round248 f) l := by
  let F : Bi248 A B' := fun x y => grid248 x y f
  have b : round248 (faces248 f) l = cut248 (tensor248 F) l := by
    apply selectedV7248CutEq; intro a x c y e
    exact selectedV7248Boundary a x c y f (.inl (by omega))
  rw [b]
  cases l with
  | nil => rfl
  | cons z l =>
    rw [selectedV7248CutChain F (by intro x; cases x <;> rfl),show F [] (z.2::l.map Prod.snd) = 0 from rfl,add_zero]
    rfl

theorem selectedV7248Linear (f g : Test248 A B') :
    round248 (f-g) = round248 f - round248 g := by
  funext l
  apply selectedV7248Cuts (fun x y => grid248 x y (f-g)) (fun x y => grid248 x y f)
    (fun x y => grid248 x y g)
  intro a x b y
  rw [grid248,grid248,grid248,← selectedV7248Sub]; rfl
end Diagonal

section Homotopy
variable {T : Type}
abbrev Fn248 (T : Type) := List T → ℤ

theorem selectedV7248Minus (f g : Fn248 T) :
    faces248 (f-g) = faces248 f - faces248 g := by
  funext l
  have e := selectedV7248Faces l (f-g) f g (-1) (fun t _ => by simp [sub_eq_add_neg])
  rw [e,neg_one_mul,← sub_eq_add_neg]; rfl

theorem selectedV7248D2 (f : Fn248 T) : faces248 (faces248 f) = 0 := by
  funext l
  induction l generalizing f with
  | nil => rfl
  | cons a l ih =>
    have e : (fun t => faces248 f (a::t)) = f - faces248 (fun t => f (a::t)) := rfl
    rw [faces248,e,selectedV7248Minus,Pi.sub_apply]
    change faces248 f l - (faces248 f l - faces248 (faces248 (fun t => f (a::t))) l) = 0
    rw [ih,Pi.zero_apply,sub_zero,sub_self]

def prism248 (P : Fn248 T → Fn248 T) : ℕ → Fn248 T → Fn248 T
  | 0,_,_ => 0
  | _+1,_,[] => 0
  | k+1,f,a::l =>
    let g := fun t => f (a::t)
    g (a::l) - P g (a::l) - faces248 (prism248 P k g) (a::l)

theorem selectedV7248PrismSub (P : Fn248 T → Fn248 T)
    (add : ∀ f g, P (f-g) = P f - P g) (k : ℕ) (f g : Fn248 T) :
    prism248 P k (f-g) = prism248 P k f - prism248 P k g := by
  induction k generalizing f g with
  | zero => simp [prism248]; rfl
  | succ k ih =>
    funext l
    cases l with
    | nil => simp [prism248]
    | cons a l =>
      let u := fun t => f (a::t)
      let v := fun t => g (a::t)
      change (u-v) (a::l) - P (u-v) (a::l) - faces248 (prism248 P k (u-v)) (a::l) =
        (u (a::l) - P u (a::l) - faces248 (prism248 P k u) (a::l)) -
        (v (a::l) - P v (a::l) - faces248 (prism248 P k v) (a::l))
      rw [add,ih,selectedV7248Minus]
      simp only [Pi.sub_apply]; ring

theorem selectedV7248Prism (P : Fn248 T → Fn248 T)
    (add : ∀ f g, P (f-g) = P f - P g)
    (point : ∀ f a, P f [a] = f [a])
    (chain : ∀ f (l : List T), 2 ≤ l.length → P (faces248 f) l = faces248 (P f) l)
    (k : ℕ) (f : Fn248 T) (l : List T) (h : l.length = k+1) :
    prism248 P k (faces248 f) l + faces248 (prism248 P (k-1) f) l = f l - P f l := by
  induction k generalizing f l with
  | zero =>
    obtain ⟨a,rfl⟩ := List.length_eq_one_iff.mp h
    simp [prism248,faces248,point]
  | succ k ih =>
    cases l with
    | nil => simp at h
    | cons a l =>
      let g := fun t => f (a::t)
      let z := a::l
      have j : 2 ≤ z.length := by unfold z; omega
      have e : faces248 (prism248 P k (faces248 g)) z =
          faces248 g z - faces248 (P g) z := by
        have w : faces248 (prism248 P k (faces248 g)) z =
            faces248 (g - P g - faces248 (prism248 P (k-1) g)) z := by
          have t := selectedV7248Map id z (g - P g - faces248 (prism248 P (k-1) g))
            (prism248 P k (faces248 g)) (by
              intro u hu
              rw [List.map_id]
              change u.length+1 = (a::l).length at hu
              exact eq_sub_of_add_eq (ih g u (by omega)))
          rw [List.map_id] at t; exact t.symm
        rw [w,selectedV7248Minus,selectedV7248D2,sub_zero,selectedV7248Minus]; rfl
      change (f - faces248 g) z - P (f - faces248 g) z -
        faces248 (prism248 P k (f - faces248 g)) z + faces248 (prism248 P k f) z = f z - P f z
      rw [add,selectedV7248PrismSub _ add,selectedV7248Minus]
      simp only [Pi.sub_apply,chain g z j,e]
      ring

theorem selectedV7248DiagonalHomotopy {A B' : Type} (k : ℕ) (f : Test248 A B')
    (l : List (A × B')) (h : l.length = k+1) :
    prism248 round248 k (faces248 f) l + faces248 (prism248 round248 (k-1) f) l =
      f l - round248 f l :=
  selectedV7248Prism round248 selectedV7248Linear (fun g a => by
    rw [round248,cut248,cut248,add_zero,selectedV7248Row]; rfl) selectedV7248Round k f l h
end Homotopy

section Mixed
open Polynomial
abbrev P248 := Polynomial ℤ
abbrev Q248 := Polynomial (ZMod 2)
def mod248 : P248 →+* Q248 := Polynomial.mapRingHom (Int.castRingHom (ZMod 2))

/- Coordinates 1,b,b²,c over the period variable. -/
structure Form248 where
  scalar : P248
  odd : Q248
  square : Q248
  even : P248

def vec248 : Form248 ≃ P248 × Q248 × Q248 × P248 where
  toFun x := (x.scalar,x.odd,x.square,x.even)
  invFun x := ⟨x.1,x.2.1,x.2.2.1,x.2.2.2⟩
  left_inv _ := rfl
  right_inv _ := rfl
instance : AddCommGroup Form248 := vec248.addCommGroup
def times248 (x y : Form248) : Form248 :=
  ⟨x.scalar*y.scalar + 4*Polynomial.X*x.even*y.even,
    mod248 x.scalar*y.odd + x.odd*mod248 y.scalar,
    mod248 x.scalar*y.square + x.odd*y.odd + x.square*mod248 y.scalar,
    x.scalar*y.even + x.even*y.scalar⟩

theorem selectedV7248Four : (4 : Q248) = 0 := by
  have e : (4 : ZMod 2) = 0 := by decide
  exact (map_ofNat (Polynomial.C : ZMod 2 →+* Q248) 4).symm.trans
    ((congrArg Polynomial.C e).trans (map_zero _))

theorem selectedV7248Assoc (x y z : Form248) :
    times248 (times248 x y) z = times248 x (times248 y z) := by
  unfold times248
  congr 1 <;> try simp only [map_add,map_mul,map_ofNat,selectedV7248Four]
  all_goals ring

theorem selectedV7248Comm (x y : Form248) : times248 x y = times248 y x := by
  unfold times248; congr 1 <;> ring

theorem selectedV7248Dist (x y z : Form248) :
    times248 x (y+z) = times248 x y + times248 x z := by
  change times248 x ⟨y.scalar+z.scalar,y.odd+z.odd,y.square+z.square,y.even+z.even⟩ =
    ⟨(times248 x y).scalar + (times248 x z).scalar,
      (times248 x y).odd + (times248 x z).odd,
      (times248 x y).square + (times248 x z).square,
      (times248 x y).even + (times248 x z).even⟩
  unfold times248; congr 1 <;> try simp only [map_add]
  all_goals ring

def unit248 : Form248 := ⟨1,0,0,0⟩
theorem selectedV7248Unit (x : Form248) : times248 unit248 x = x := by
  simp [unit248,times248]

theorem selectedV7248Zero (x : Form248) : times248 0 x = 0 := by
  change times248 ⟨0,0,0,0⟩ x = ⟨0,0,0,0⟩
  simp [times248]

instance : CommRing Form248 where
  one := unit248
  mul := times248
  mul_assoc := selectedV7248Assoc
  mul_comm := selectedV7248Comm
  mul_add := selectedV7248Dist
  add_mul x y z := by
    change times248 (x+y) z = times248 x z + times248 y z
    rw [selectedV7248Comm,selectedV7248Dist,selectedV7248Comm z x,selectedV7248Comm z y]
  one_mul := selectedV7248Unit
  mul_one x := (selectedV7248Comm _ _).trans (selectedV7248Unit x)
  zero_mul := selectedV7248Zero
  mul_zero x := (selectedV7248Comm _ _).trans (selectedV7248Zero x)

def b248 : Form248 := ⟨0,1,0,0⟩
def c248 : Form248 := ⟨0,0,0,1⟩
def v248 : Form248 := ⟨Polynomial.X,0,0,0⟩
def a248 : Form248 := ⟨0,0,1,0⟩

theorem selectedV7248Relations :
    b248+b248 = 0 ∧ b248^2 = a248 ∧ b248^3 = 0 ∧ b248*c248 = 0 ∧
    c248^2 = v248 + v248 + v248 + v248 := by
  have t : (1:Q248)+1 = 0 := by
    have e : (1:ZMod 2)+1 = 0 := by decide
    simpa using congrArg (Polynomial.C : ZMod 2 →+* Q248) e
  have s : b248^2 = a248 := by
    rw [sq]; change times248 b248 b248 = _
    simp [b248,a248,times248]
  refine ⟨?_,s,?_,?_,?_⟩
  · change Form248.mk (0+0) (1+1) (0+0) (0+0) = ⟨0,0,0,0⟩
    rw [t]; simp
  · rw [pow_succ,s]
    change times248 a248 b248 = ⟨0,0,0,0⟩
    simp [a248,b248,times248]
  · change times248 b248 c248 = ⟨0,0,0,0⟩
    simp [b248,c248,times248]
  rw [sq]
  change times248 c248 c248 = ⟨Polynomial.X+Polynomial.X+Polynomial.X+Polynomial.X,
    0+0+0+0,0+0+0+0,0+0+0+0⟩
  simp [c248,times248]; ring
end Mixed

section Polytope
/- Coordinates are lengths of internal edges dual to diagonals.
Only noncrossing diagonals may have positive length. -/
abbrev Chord248 (n : ℕ) := Fin (n+2) × Fin (n+2)
def proper248 (u : Chord248 n) :=
  u.1.val + 1 < u.2.val ∧ (u.1.val ≠ 0 ∨ u.2.val ≠ n+1)
def interlace248 (u v : Chord248 n) :=
  u.1 < v.1 ∧ v.1 < u.2 ∧ u.2 < v.2
def compatible248 (w : Chord248 n → I) :=
  (∀ i, w i ≠ 0 → proper248 i) ∧
    ∀ i j, w i ≠ 0 → w j ≠ 0 → ¬ interlace248 i j
abbrev Metric248 (n : ℕ) := {w : Chord248 n → I // compatible248 w}
abbrev Rim248 (n : ℕ) := {w : Metric248 n // ∃ i, w.val i = 1}

def radial248 (r : I) (w : Metric248 n) : Metric248 n :=
  ⟨fun i => r * w.val i,by
    have h (i) (a : r * w.val i ≠ 0) : w.val i ≠ 0 := fun b => a (by rw [b,mul_zero])
    exact ⟨fun i a => w.property.1 i (h i a),
      fun i j a b => w.property.2 i j (h i a) (h j b)⟩⟩

theorem selectedV7248Radial (n : ℕ) :
    Continuous (fun y : I × Metric248 n => radial248 y.1 y.2) ∧
    (∀ x : Metric248 n, radial248 1 x = x) ∧
    (∀ x z : Metric248 n, radial248 0 x = radial248 0 z) := by
  refine ⟨?_,fun x => ?_,fun x z => ?_⟩
  · exact (continuous_pi fun i => continuous_fst.mul
      ((continuous_apply i).comp (continuous_subtype_val.comp continuous_snd))).subtype_mk _
  · apply Subtype.ext; funext i; exact one_mul _
  apply Subtype.ext; funext i; exact (zero_mul _).trans (zero_mul _).symm

theorem selectedV7248FacesCompatible (w : Metric248 n) (i j : Chord248 n)
    (a : w.val i = 1) (b : w.val j = 1) :
    proper248 i ∧ proper248 j ∧ ¬interlace248 i j ∧ ¬interlace248 j i := by
  have h : w.val i ≠ 0 := by rw [a]; exact one_ne_zero
  have k : w.val j ≠ 0 := by rw [b]; exact one_ne_zero
  exact ⟨w.property.1 _ h,w.property.1 _ k,w.property.2 _ _ h k,w.property.2 _ _ k h⟩

/- The cone is parametrized by a boundary tree and its radial scale.
A common origin is identified only for scale zero. -/
inductive join248 (n : ℕ) : I × Rim248 n → I × Rim248 n → Prop
  | apex (u v : Rim248 n) : join248 n (0,u) (0,v)
abbrev Ball248 (n : ℕ) := Quot (join248 n)
def ray248 (r : I) (u : Rim248 n) : Ball248 n := Quot.mk _ (r,u)

theorem selectedV7248Extend (f : C(Rim248 n,Fin p → I)) :
    ∃ g : C(Ball248 n,Fin p → I), (∀ w, g (ray248 1 w) = f w) ∧
      Continuous (fun x : Ball248 n × SSet.toTop.obj K208 => cube243 p (g x.1) x.2) := by
  let u : I × Rim248 n → Fin p → I := fun y i => y.1 * f y.2 i
  have a : Continuous u := continuous_pi fun i =>
    continuous_fst.mul ((continuous_apply i).comp (f.continuous.comp continuous_snd))
  have h : ∀ x y, join248 n x y → u x = u y := by
    intro x y j; cases j; funext i; simp [u]
  let g : C(Ball248 n,Fin p → I) := ⟨Quot.lift u h,continuous_quot_lift h a⟩
  refine ⟨g,fun w => ?_,(selectedV7243Continuous p).comp
    ((g.continuous.comp continuous_fst).prodMk continuous_snd)⟩
  change u (1,w) = _
  funext i; simp [u]
end Polytope

#print axioms selectedV7248Cons
#print axioms selectedV7248Faces
#print axioms selectedV7248Map
#print axioms selectedV7248Sub
#print axioms selectedV7248Row
#print axioms selectedV7248Col
#print axioms selectedV7248Step
#print axioms selectedV7248Cone
#print axioms selectedV7248Boundary
#print axioms selectedV7248Cuts
#print axioms selectedV7248CutChain
#print axioms selectedV7248CutEq
#print axioms selectedV7248Round
#print axioms selectedV7248Linear
#print axioms selectedV7248Minus
#print axioms selectedV7248D2
#print axioms selectedV7248PrismSub
#print axioms selectedV7248Prism
#print axioms selectedV7248DiagonalHomotopy
#print axioms selectedV7248Four
#print axioms selectedV7248Assoc
#print axioms selectedV7248Comm
#print axioms selectedV7248Dist
#print axioms selectedV7248Unit
#print axioms selectedV7248Zero
#print axioms selectedV7248Relations
#print axioms selectedV7248Radial
#print axioms selectedV7248FacesCompatible
#print axioms selectedV7248Extend
end
end KUOS.Architecture.QiC60KanV7248
