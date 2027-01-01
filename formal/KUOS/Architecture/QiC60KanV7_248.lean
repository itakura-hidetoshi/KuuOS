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
  left_distrib := selectedV7248Dist
  right_distrib x y z := by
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

section Support
variable {A B' : Type}
/- A skeleton is closed under deletion and repetition of base vertices.
The transformations below never require reordering those vertices. -/
inductive below248 {T : Type} : List T → List T → Prop
  | same (l) : below248 l l
  | drop (a l) : below248 l (a::l)
  | repeatHead (a l) : below248 (a::a::l) (a::l)
  | keep (a) {l m} : below248 l m → below248 (a::l) (a::m)
  | trans {l m s} : below248 l m → below248 m s → below248 l s

def lower248 (P : List A → Prop) := ∀ {x y}, below248 x y → P y → P x
def inside248 (P : List A → Prop) (f : Test248 A B') :=
  ∀ l, P (l.map Prod.fst) → f l = 0

theorem selectedV7248Empty (l : List A) : below248 [] l := by
  induction l with
  | nil => exact .same _
  | cons a l h => exact .trans h (.drop _ _)

theorem selectedV7248Route (t : List Bool) (a : A) (x : List A) (b : B') (y : List B') :
    below248 ((route248 a x b y t).map Prod.fst) (a::x) := by
  induction t generalizing a x b y with
  | nil => exact .keep _ (selectedV7248Empty x)
  | cons i t ih =>
    cases i
    · rw [route248,List.map_cons]
      exact .trans (.keep _ (ih _ _ _ _)) (.repeatHead _ _)
    rw [route248,List.map_cons]
    cases x with
    | nil => exact .trans (.keep _ (ih a [] b y)) (.repeatHead _ _)
    | cons c x => exact .keep _ (ih c x b y)

theorem selectedV7248Grid (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P f) (x : List A) (y : List B') (a : P x) :
    grid248 x y f = 0 := by
  cases x with
  | nil => rfl
  | cons i x =>
    cases y with
    | nil => rfl
    | cons j y =>
      rw [grid248]
      apply selectedV7247Support; intro t _ _
      exact z _ (h (selectedV7248Route t i x j y) a)

theorem selectedV7248Cut (P : List A → Prop) (h : lower248 P)
    (F : Bi248 A B') (z : ∀ x y, P x → F x y = 0) : inside248 P (cut248 F) := by
  intro l
  induction l generalizing F P with
  | nil => exact fun _ => rfl
  | cons a l ih =>
    intro t
    rw [cut248,z _ _ (h (.keep _ (selectedV7248Empty _)) t),zero_add]
    exact ih (fun x => P (a.1::x)) (fun {_ _} b => h (.keep _ b)) _
      (fun _ _ => z _ _) t

theorem selectedV7248FaceSupport (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P f) : inside248 P (faces248 f) := by
  intro l
  induction l generalizing f P with
  | nil => exact fun _ => rfl
  | cons a l ih =>
    intro t
    rw [faces248,z l (h (.drop _ _) t),ih (fun x => P (a.1::x))
      (fun {_ _} b => h (.keep _ b)) _ (fun x => z (a::x)) t,sub_zero]

theorem selectedV7248PrismSupport (k : ℕ) (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P f) : inside248 P (prism248 round248 k f) := by
  induction k generalizing f P with
  | zero => exact fun _ _ => rfl
  | succ k ih =>
    intro l t
    cases l with
    | nil => rfl
    | cons a l =>
      let Q := fun x => P (a.1::x)
      let g := fun x => f (a::x)
      have r : lower248 Q := fun {_ _} b => h (.keep _ b)
      have u : inside248 Q g := fun x => z (a::x)
      have e : Q ((a::l).map Prod.fst) := h (.repeatHead _ _) t
      have b : inside248 Q (round248 g) :=
        selectedV7248Cut Q r _ (selectedV7248Grid Q r g u)
      change g (a::l) - round248 g (a::l) - faces248 (prism248 round248 k g) (a::l) = 0
      rw [u _ e,b _ e,selectedV7248FaceSupport Q r _ (ih Q r g u) _ e,sub_zero,sub_zero]

theorem selectedV7248Page (k : ℕ) (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P (faces248 f)) (l : List (A × B'))
    (a : l.length = k+1) (b : P (l.map Prod.fst)) :
    f l - round248 f l = faces248 (prism248 round248 (k-1) f) l := by
  rw [← selectedV7248DiagonalHomotopy k f l a,selectedV7248PrismSupport k P h _ z l b,zero_add]
end Support

def variation248 (a : Bool) : List Bool → ℕ
  | [] => 0
  | b::t => (if a = b then 0 else 1) + variation248 b t

theorem selectedV7248Change (x y : List Bool) (h : below248 x y) :
    ∀ a, variation248 a x ≤ variation248 a y := by
  induction h with
  | same l => exact fun _ => le_rfl
  | drop b l =>
    intro a
    cases l with
    | nil => simp [variation248]
    | cons c l =>
      simp only [variation248]
      split_ifs <;> first | omega | grind
  | repeatHead b l => intro a; simp [variation248]
  | keep b _ ih => intro a; simp only [variation248]; exact Nat.add_le_add_left (ih b) _
  | trans _ _ ih j => exact fun a => (ih a).trans (j a)

def skeleton248 (k : ℕ) (l : List Bool) := ∃ a, variation248 a l ≤ k
theorem selectedV7248Skeleton (k : ℕ) : lower248 (skeleton248 k) := by
  intro x y e h
  obtain ⟨a,b⟩ := h
  exact ⟨a,(selectedV7248Change x y e a).trans b⟩

theorem selectedV7248SkeletalPage {T : Type} (p k : ℕ) (f : Test248 Bool T)
    (a : inside248 (skeleton248 (p+1)) (faces248 f))
    (b : inside248 (skeleton248 p) f) :
    ∃ g : Test248 Bool T, inside248 (skeleton248 p) g ∧
      ∀ l : List (Bool × T), l.length = k+1 → skeleton248 (p+1) (l.map Prod.fst) →
        f l - round248 f l = faces248 g l :=
  ⟨_,selectedV7248PrismSupport (k-1) _ (selectedV7248Skeleton _) f b,
    selectedV7248Page k _ (selectedV7248Skeleton (p+1)) f a⟩

section Blocks
open Polynomial
abbrev Block248 (k : ℕ) :=
  (H245 (4*k) × H245 (4*k+2)) × Twist247 (4*k) × Twist247 (4*k+1)
abbrev Digit248 := (ℤ × ZMod 2) × ZMod 2 × ℤ

def cAxis248 : Twist247 1 ≃+ ℤ := by
  let f : ℤ →+ Twist247 1 :=
    ⟨⟨fun m => m • cls247 1 c247,zero_zsmul _⟩,fun a b => add_zsmul _ _ _⟩
  have t (v : Twist247 1) : ∃! k, v = f k := by
    obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 1) v
    obtain ⟨m,h,u⟩ := selectedV7246Generate ⟨W.val,W.property.1⟩
      ((selectedV7247Minus _).mp W.property.2)
    exact ⟨m,(selectedV7247Eq W c247 m).mpr h,
      fun k e => u k ((selectedV7247Eq W c247 k).mp e)⟩
  exact (AddEquiv.ofBijective f ⟨fun x y e => (t (f x)).unique rfl e,
    fun v => let ⟨x,h,_⟩ := t v; ⟨x,h.symm⟩⟩).symm

def block248 : (k : ℕ) → Block248 k ≃+ Digit248
  | 0 => (low245.prodCongr mid245).prodCongr (selectedV7247One.some.prodCongr cAxis248)
  | k+1 => (((step245 (4*k)).symm.prodCongr (step245 (4*k+2)).symm).prodCongr
      ((period247 (4*k)).symm.prodCongr (period247 (4*k+1)).symm)).trans (block248 k)

theorem selectedV7248Shift (k : ℕ) (x : Block248 k) :
    block248 (k+1) ((step245 _ x.1.1,step245 _ x.1.2),(period247 _ x.2.1,period247 _ x.2.2)) =
      block248 k x := by
  rw [block248]
  rw [AddEquiv.trans_apply]
  apply congrArg (block248 k)
  exact Prod.ext (Prod.ext ((step245 (4*k)).symm_apply_apply x.1.1)
    ((step245 (4*k+2)).symm_apply_apply x.1.2))
    (Prod.ext ((period247 (4*k)).symm_apply_apply x.2.1)
      ((period247 (4*k+1)).symm_apply_apply x.2.2))

def digit248 (f : Form248) (k : ℕ) : Digit248 :=
  ((f.scalar.coeff k,f.square.coeff k),f.odd.coeff k,f.even.coeff k)
def decode248 (f : Form248) (k : ℕ) := (block248 k).symm (digit248 f k)

theorem selectedV7248Read (f g : Form248) (k : ℕ) :
    decode248 (f+g) k = decode248 f k + decode248 g k := by
  unfold decode248
  rw [← map_add]
  apply congrArg (block248 k).symm
  exact Prod.ext (Prod.ext (coeff_add _ _ _) (coeff_add _ _ _))
    (Prod.ext (coeff_add _ _ _) (coeff_add _ _ _))

theorem selectedV7248Unique (f g : Form248) (h : ∀ k, decode248 f k = decode248 g k) : f = g := by
  have a (k : ℕ) : digit248 f k = digit248 g k := (block248 k).symm.injective (h k)
  apply vec248.injective
  exact Prod.ext (Polynomial.ext fun i => congrArg (fun z => z.1.1) (a i))
    (Prod.ext (Polynomial.ext fun i => congrArg (fun z => z.2.1) (a i))
      (Prod.ext (Polynomial.ext fun i => congrArg (fun z => z.1.2) (a i))
        (Polynomial.ext fun i => congrArg (fun z => z.2.2) (a i))))

theorem selectedV7248Finite (f : Form248) :
    ∃ s : Finset ℕ, ∀ k, k ∉ s → decode248 f k = 0 := by
  refine ⟨f.scalar.support ∪ f.square.support ∪ f.odd.support ∪ f.even.support,fun k h => ?_⟩
  simp only [Finset.mem_union,not_or] at h
  have a : digit248 f k = 0 := Prod.ext
    (Prod.ext (notMem_support_iff.mp h.1.1.1) (notMem_support_iff.mp h.1.1.2))
    (Prod.ext (notMem_support_iff.mp h.1.2) (notMem_support_iff.mp h.2))
  rw [decode248,a,map_zero]

theorem selectedV7248Encode (x : ∀ k, Block248 k) (s : Finset ℕ)
    (h : ∀ k, k ∉ s → x k = 0) : ∃! f, ∀ k, decode248 f k = x k := by
  let t := fun k => block248 k (x k)
  have z (k : ℕ) (a : k ∉ s) : t k = 0 := by unfold t; rw [h _ a,map_zero]
  have mk {R : Type} [CommRing R] (v : ℕ → R) (b : ∀ i, i ∉ s → v i = 0) :
      ∃ p : Polynomial R, ∀ i, p.coeff i = v i := by
    refine ⟨∑ i ∈ s, Polynomial.monomial i (v i),fun i => ?_⟩
    let L : Polynomial R →+ R := {
      toFun := fun p => p.coeff i
      map_zero' := Polynomial.coeff_zero _
      map_add' := fun _ _ => Polynomial.coeff_add _ _ _ }
    change L (∑ j ∈ s, Polynomial.monomial j (v j)) = _
    rw [map_sum,Finset.sum_eq_single i]
    · change (Polynomial.monomial i (v i)).coeff i = _; simp
    · intro j _ e; change (Polynomial.monomial j (v j)).coeff i = _; simp [Polynomial.coeff_monomial,e]
    intro e; simp [b i e]
  obtain ⟨a,u⟩ := mk (fun k => (t k).1.1) (by intro k e; simp only [z k e]; rfl)
  obtain ⟨b,v⟩ := mk (fun k => (t k).1.2) (by intro k e; simp only [z k e]; rfl)
  obtain ⟨c,w⟩ := mk (fun k => (t k).2.1) (by intro k e; simp only [z k e]; rfl)
  obtain ⟨d',j⟩ := mk (fun k => (t k).2.2) (by intro k e; simp only [z k e]; rfl)
  let f : Form248 := ⟨a,c,b,d'⟩
  have e (k : ℕ) : decode248 f k = x k := by
    have l : digit248 f k = t k := Prod.ext (Prod.ext (u k) (v k)) (Prod.ext (w k) (j k))
    rw [decode248,l]; exact (block248 k).symm_apply_apply _
  exact ⟨f,e,fun g l => selectedV7248Unique g f (fun k => (l k).trans (e k).symm)⟩
end Blocks

section Generation
open Polynomial

def scal248 : P248 →+* Form248 where
  toFun x := ⟨x,0,0,0⟩
  map_one' := rfl
  map_zero' := rfl
  map_add' x y := by
    change Form248.mk (x+y) 0 0 0 = ⟨x+y,0+0,0+0,0+0⟩
    simp
  map_mul' x y := by
    change Form248.mk (x*y) 0 0 0 = times248 ⟨x,0,0,0⟩ ⟨y,0,0,0⟩
    simp [times248]

def word248 (f g h j : P248) :=
  scal248 f + scal248 g * b248 + scal248 h * b248^2 + scal248 j * c248

theorem selectedV7248Word (f g h j : P248) :
    word248 f g h j = ⟨f,mod248 g,mod248 h,j⟩ := by
  rw [word248,selectedV7248Relations.2.1]
  have a (p : P248) : scal248 p * b248 = Form248.mk 0 (mod248 p) 0 0 := by
    change times248 ⟨p,0,0,0⟩ b248 = _
    simp [times248,b248]
  have b (p : P248) : scal248 p * a248 = Form248.mk 0 0 (mod248 p) 0 := by
    change times248 ⟨p,0,0,0⟩ a248 = _
    simp [times248,a248]
  have c (p : P248) : scal248 p * c248 = Form248.mk 0 0 0 p := by
    change times248 ⟨p,0,0,0⟩ c248 = _
    simp [times248,c248]
  rw [a,b,c]
  change Form248.mk (f+0+0+0) (0+mod248 g+0+0) (0+0+mod248 h+0) (0+0+0+j) = _
  simp

theorem selectedV7248Lift : Function.Surjective mod248 := by
  intro p
  induction p using Polynomial.induction_on' with
  | add p q h k =>
    obtain ⟨x,rfl⟩ := h
    obtain ⟨y,rfl⟩ := k
    exact ⟨x+y,map_add _ _ _⟩
  | monomial n a =>
    have t : ∀ i : ZMod 2, i = 0 ∨ i = 1 := by decide
    rcases t a with rfl|rfl
    · exact ⟨0,by simp⟩
    exact ⟨Polynomial.X^n,by rw [← C_mul_X_pow_eq_monomial,map_pow]; simp [mod248]⟩

theorem selectedV7248Normal (x : Form248) : ∃ f g h j, x = word248 f g h j := by
  obtain ⟨g,a⟩ := selectedV7248Lift x.odd
  obtain ⟨h,b⟩ := selectedV7248Lift x.square
  exact ⟨x.scalar,g,h,x.even,by rw [selectedV7248Word,a,b]⟩

theorem selectedV7248Equality (f g h j r s t u : P248) :
    word248 f g h j = word248 r s t u ↔
      f = r ∧ mod248 g = mod248 s ∧ mod248 h = mod248 t ∧ j = u := by
  rw [selectedV7248Word,selectedV7248Word,Form248.mk.injEq]

theorem selectedV7248Generators {R : Type} [CommRing R] (F G : Form248 →+* R)
    (b : F b248 = G b248) (c : F c248 = G c248) (v : F v248 = G v248) : F = G := by
  have e (p : P248) : F (scal248 p) = G (scal248 p) := by
    induction p using Polynomial.induction_on' with
    | add p q hp hq => rw [map_add,map_add,map_add,hp,hq]
    | monomial n m =>
      rw [← C_mul_X_pow_eq_monomial,show C m = (m:P248) from map_intCast C m,
        map_mul,map_pow,map_intCast,show scal248 Polynomial.X = v248 from rfl,
        map_mul,map_mul,map_pow,map_pow,map_intCast,map_intCast,v]
  apply RingHom.ext; intro x
  obtain ⟨f,g,h,j,rfl⟩ := selectedV7248Normal x
  simp only [word248,map_add,map_mul,map_pow,b,c,e]

theorem selectedV7248Period (f : Form248) (k : ℕ) :
    decode248 (f*v248) (k+1) =
      ((step245 _ (decode248 f k).1.1,step245 _ (decode248 f k).1.2),
        period247 _ (decode248 f k).2.1,period247 _ (decode248 f k).2.2) := by
  have a : f*v248 = Form248.mk (f.scalar*Polynomial.X) (f.odd*Polynomial.X)
      (f.square*Polynomial.X) (f.even*Polynomial.X) := by
    change times248 f v248 = _
    simp [times248,v248,mod248,mul_comm]
  apply (block248 (k+1)).injective
  refine Eq.trans ?_ (selectedV7248Shift k (decode248 f k)).symm
  rw [decode248,decode248,AddEquiv.apply_symm_apply,AddEquiv.apply_symm_apply,a]
  simp [digit248,coeff_mul_X]
end Generation

section Reverse
variable {A B' : Type}
def clean248 (F : Bi248 A B') :=
  (∀ l a x y, F (l ++ a::a::x) y = 0) ∧ (∀ l b x y, F x (l ++ b::b::y) = 0)

theorem selectedV7248Clean (F : Bi248 A B') (h : clean248 F) (a : A) :
    clean248 (fun x y => F (a::x) y) :=
  ⟨fun l i x y => h.1 (a::l) i x y,fun l b x y => h.2 l b (a::x) y⟩

theorem selectedV7248Repeat (a : A) (x : List A) (b : B') (y : List B')
    (t : List Bool) (h : 0 < t.count true) :
    ∃ l c r, (route248 a x b y t).map Prod.snd = l ++ c::c::r := by
  induction t generalizing b y with
  | nil => simp at h
  | cons i t ih =>
    cases i with
    | true =>
      cases t <;> simp only [route248,List.map_cons] <;> try exact ⟨[],b,_,rfl⟩
      rename_i j l
      cases j <;> exact ⟨[],b,_,rfl⟩
    | false =>
      obtain ⟨l,c,r,e⟩ := ih (b := y.headD b) (y := y.tail) (by simpa using h)
      exact ⟨b::l,c,r,by rw [route248,List.map_cons,e,List.cons_append]⟩

theorem selectedV7248CutZero (F : Bi248 A B') (h : ∀ x y, F x y = 0) (l : List (A × B')) :
    cut248 F l = 0 := by
  induction l generalizing F with
  | nil => rfl
  | cons z l ih => rw [cut248,h,zero_add]; exact ih _ (fun _ _ => h _ _)

theorem selectedV7248RouteCut (a : A) (x : List A) (b : B') (y : List B')
    (t : List Bool) (F : Bi248 A B') (h : clean248 F)
    (u : t.count true = x.length) (v : t.length = x.length+y.length) :
    cut248 F (route248 a x b y t) =
      if lead246 t = x.length then F (a::x) (b::y) else 0 := by
  induction t generalizing F a b x y with
  | nil =>
    have a' : x = [] := List.length_eq_zero_iff.mp (by simp only [List.length_nil] at v; omega)
    have b' : y = [] := List.length_eq_zero_iff.mp (by simp only [List.length_nil] at v; omega)
    subst x; subst y
    simp [route248,cut248,lead246]
  | cons i t ih =>
    cases i with
    | true =>
      cases x with
      | nil => simp at u
      | cons c x =>
        have j : ∀ (r : List Bool), ∃ w, (route248 c x b y r).map Prod.snd = b::w := by
          intro r; cases r with
          | nil => exact ⟨[],rfl⟩
          | cons i r => cases i <;> exact ⟨_,rfl⟩
        obtain ⟨w,e⟩ := j t
        rw [route248,cut248]
        change F [a] (b::(route248 c x b y t).map Prod.snd) +
          cut248 (fun l r => F (a::l) r) (route248 c x b y t) = _
        rw [e,show F [a] (b::b::w) = 0 from h.2 [] _ _ _,zero_add,
          ih (a := c) (x := x) (b := b) (y := y) (F := fun l r => F (a::l) r) (selectedV7248Clean F h a) (by simpa using u) (by simp at v; omega)]
        simp [lead246]
    | false =>
      cases y with
      | nil =>
        have l := (selectedV7246Count t).2
        simp at u v; omega
      | cons c y =>
        rw [route248,cut248]
        change F [a] (b::(route248 a x c y t).map Prod.snd) +
          cut248 (fun l r => F (a::l) r) (route248 a x c y t) = _
        have z : cut248 (fun l r => F (a::l) r) (route248 a x c y t) = 0 := by
          have j : ∀ (r : List Bool), ∃ w, route248 a x c y r = (a,c)::w := by
            intro r; cases r with
            | nil => exact ⟨[],rfl⟩
            | cons i r => cases i <;> exact ⟨_,rfl⟩
          obtain ⟨w,e⟩ := j t
          rw [e,cut248,selectedV7248CutZero (fun l r => F (a::a::l) r) (fun l r => h.1 [] a l r) w,add_zero]
          exact h.1 [] _ _ _
        rw [z,add_zero]
        cases x with
        | cons d' x =>
          obtain ⟨l,j,r,e⟩ := selectedV7248Repeat a (d'::x) c y t (by simp at u; omega)
          rw [e,show F [a] (b::(l ++ j::j::r)) = 0 from h.2 (b::l) j _ _]
          simp [lead246]
        | nil =>
          have e : t = List.replicate y.length false := by
            simp at u v
            have j : ∀ l : List Bool, l.count true = 0 → l = List.replicate l.length false := by
              intro l
              induction l with
              | nil => intro _; rfl
              | cons i l k =>
                cases i
                · intro e; rw [List.length_cons,List.replicate_succ,← k (by simpa using e)]
                simp
            exact (j t u).trans (by rw [v])
          have r := selectedV7248Row a c y (fun l => F [a] (b::l.map Prod.snd))
          rw [grid248,List.length_nil,shuffle247] at r
          rw [e,r]; simp [lead246,Function.comp_def]

theorem selectedV7248Reverse (F : Bi248 A B') (h : clean248 F)
    (a : A) (x : List A) (b : B') (y : List B') :
    grid248 (a::x) (b::y) (cut248 F) = F (a::x) (b::y) := by
  rw [grid248,selectedV7247Unique]
  · have t := selectedV7246Trial (n := x.length+y.length) x.length (by omega)
    simp only [trial246,Nat.add_sub_cancel_left] at t
    rw [selectedV7248RouteCut _ _ _ _ _ _ h t.2.1 t.1,if_pos t.2.2]
  intro l v u k
  rw [selectedV7248RouteCut _ _ _ _ _ _ h u v,if_neg (by omega)]
end Reverse

section Normalization
variable {T : Type}
/- Apply the successive vertex differences [v_i]-[v_{i-1}]
multilinearly. Faces internal to a difference have augmentation zero. -/
def diff248 (a : T) (f : Fn248 T) : Fn248 T
  | [] => f []
  | b::l => diff248 b (fun x => f (b::x) - f (a::x)) l
def norm248 (f : Fn248 T) : Fn248 T
  | [] => f []
  | a::l => diff248 a (fun x => f (a::x)) l

theorem selectedV7248DiffSub (a : T) (f g : Fn248 T) (l : List T) :
    diff248 a (f-g) l = diff248 a f l - diff248 a g l := by
  induction l generalizing a f g with
  | nil => rfl
  | cons b l ih =>
    rw [diff248,diff248,diff248,← ih]
    apply congrArg (fun k => diff248 b k l)
    funext t; simp only [Pi.sub_apply]; ring

theorem selectedV7248NormSub (f g : Fn248 T) : norm248 (f-g) = norm248 f - norm248 g := by
  funext l; cases l with
  | nil => rfl
  | cons a l => exact selectedV7248DiffSub a (fun x => f (a::x)) (fun x => g (a::x)) l

theorem selectedV7248DiffZero (a : T) (l : List T) : diff248 a 0 l = 0 := by
  have h := selectedV7248DiffSub a 0 0 l
  rw [sub_self,sub_self] at h; exact h

theorem selectedV7248Augment (a b : T) (l : List T) (f : Fn248 T) :
    diff248 a (faces248 f) (b::l) = 0 := by
  induction l generalizing a b f with
  | nil => simp [diff248,faces248]
  | cons c l ih =>
    rw [diff248]
    have e : (fun x => faces248 f (b::x) - faces248 f (a::x)) =
        faces248 ((fun x => f (a::x)) - (fun x => f (b::x))) := by
      rw [selectedV7248Minus]; funext x
      rw [faces248,faces248,Pi.sub_apply]; ring
    rw [e,ih]

theorem selectedV7248DiffFace (a b : T) (l : List T) (f : Fn248 T) :
    faces248 (diff248 a f) (b::l) = diff248 b f l := by
  induction l generalizing a b f with
  | nil => simp [faces248,diff248]
  | cons c l ih =>
    rw [faces248]
    have e : (fun x => diff248 a f (b::x)) = diff248 b (fun x => f (b::x) - f (a::x)) := by
      funext x; rw [diff248]
    rw [e,ih,diff248,show diff248 b f (c::l) = diff248 c (fun x => f (c::x)-f (b::x)) l from rfl,← selectedV7248DiffSub]
    apply congrArg (fun k => diff248 c k l)
    funext x; simp only [Pi.sub_apply]; ring

theorem selectedV7248NormChain (f : Fn248 T) (l : List T) (h : 2 ≤ l.length) :
    norm248 (faces248 f) l = faces248 (norm248 f) l := by
  cases l with
  | nil => simp at h
  | cons a l =>
    cases l with
    | nil => simp at h
    | cons b l =>
      let g := fun x => f (a::x)
      have e : (fun x => norm248 f (a::x)) = diff248 a g := by funext x; rw [norm248]
      have t : (fun x => faces248 f (a::x)) = f - faces248 g := rfl
      rw [norm248,t,selectedV7248DiffSub,selectedV7248Augment,sub_zero,faces248,e,
        selectedV7248DiffFace,norm248,diff248]
      exact selectedV7248DiffSub b (fun x => f (b::x)) g l

theorem selectedV7248Normalize (k : ℕ) (f : Fn248 T) (l : List T) (a : l.length = k+1) :
    prism248 norm248 k (faces248 f) l + faces248 (prism248 norm248 (k-1) f) l =
      f l - norm248 f l :=
  selectedV7248Prism norm248 selectedV7248NormSub (fun _ _ => rfl) selectedV7248NormChain _ _ _ a

theorem selectedV7248Degenerate (f : Fn248 T) (x : List T) (a : T) (y : List T) :
    norm248 f (x ++ a::a::y) = 0 := by
  have e (b : T) (g : Fn248 T) (l : List T) : diff248 b g (l ++ a::a::y) = 0 := by
    induction l generalizing b g with
    | nil =>
      rw [List.nil_append,diff248,diff248]
      simpa only [sub_self] using selectedV7248DiffZero a y
    | cons c l ih => rw [List.cons_append,diff248,ih]
  cases x with
  | nil =>
    rw [List.nil_append,norm248,diff248]
    simpa only [sub_self] using selectedV7248DiffZero a y
  | cons b x => rw [List.cons_append,norm248,e]
end Normalization

section Projection
variable {T : Type}
def reduced248 (f : Fn248 T) := ∀ x a y, f (x ++ a::a::y) = 0
theorem selectedV7248Reduced (f : Fn248 T) (h : reduced248 f) : norm248 f = f := by
  have t (a : T) (g : Fn248 T) (l : List T) (u : reduced248 g) (v : ∀ z, g (a::z) = 0) :
      diff248 a g l = g l := by
    induction l generalizing a g with
    | nil => rfl
    | cons b l ih =>
      have e : (fun x => g (b::x) - g (a::x)) = (fun x => g (b::x)) := by
        funext x; rw [v,sub_zero]
      rw [diff248,e]
      exact ih b _ (fun x i y => u (b::x) i y) (fun z => u [] b z)
  funext l
  cases l with
  | nil => rfl
  | cons a l =>
    rw [norm248]
    exact t a _ l (fun x i y => h (a::x) i y) (fun z => h [] a z)

theorem selectedV7248Idempotent (f : Fn248 T) : norm248 (norm248 f) = norm248 f :=
  selectedV7248Reduced _ (selectedV7248Degenerate f)

theorem selectedV7248Contract (k : ℕ) (f : Fn248 T) (a : norm248 f = 0)
    (l : List T) (h : l.length = k+1) :
    prism248 norm248 k (faces248 f) l + faces248 (prism248 norm248 (k-1) f) l = f l := by
  rw [selectedV7248Normalize k f l h,a,Pi.zero_apply,sub_zero]
end Projection

section Realization
theorem selectedV7248Compact (n : ℕ) : CompactSpace (Rim248 n) := by
  classical
  have c : IsClosed {w : Chord248 n → I | compatible248 w} := by
    have e : {w : Chord248 n → I | compatible248 w} =
        (⋂ i : Chord248 n, {w | w i = 0 ∨ proper248 i}) ∩
        (⋂ i : Chord248 n, ⋂ j : Chord248 n, {w | w i = 0 ∨ w j = 0 ∨ ¬ interlace248 i j}) := by
      ext w; simp only [Set.mem_setOf_eq,Set.mem_inter_iff,Set.mem_iInter,compatible248]
      grind
    rw [e]
    apply IsClosed.inter
    · apply isClosed_iInter; intro i
      by_cases h : proper248 i
      · simp [h]
      simp only [h,or_false]
      exact isClosed_eq (continuous_apply i) continuous_const
    apply isClosed_iInter; intro i
    apply isClosed_iInter; intro j
    by_cases h : interlace248 i j
    · simp only [h,not_true_eq_false,or_false]
      exact (isClosed_eq (continuous_apply i) continuous_const).union
        (isClosed_eq (continuous_apply j) continuous_const)
    simp [h]
  letI : CompactSpace (Metric248 n) := isCompact_iff_compactSpace.mp c.isCompact
  have b : IsClosed {w : Metric248 n | ∃ i, w.val i = 1} := by
    rw [Set.setOf_exists]
    exact isClosed_iUnion_of_finite fun i =>
      isClosed_eq ((continuous_apply i).comp continuous_subtype_val) continuous_const
  exact isCompact_iff_compactSpace.mp b.isCompact

def radialMap248 (n : ℕ) : C(Ball248 n,Metric248 n) := by
  let u : I × Rim248 n → Metric248 n := fun x => radial248 x.1 x.2.val
  have h : ∀ x y, join248 n x y → u x = u y := by
    intro x y e; cases e
    exact (selectedV7248Radial n).2.2 _ _
  exact ⟨Quot.lift u h,continuous_quot_lift h ((selectedV7248Radial n).1.comp
    (continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd)))⟩

theorem selectedV7248Rim (n : ℕ) (h : 2 ≤ n) : Nonempty (Rim248 n) := by
  let j : Chord248 n := (0,⟨2,by omega⟩)
  let w : Chord248 n → I := fun i => if i = j then 1 else 0
  have a (i) (u : w i ≠ 0) : i = j := by by_contra e; exact u (if_neg e)
  refine ⟨⟨⟨w,fun i u => ?_,fun i k u v => ?_⟩,j,by change w j = 1; simp [w]⟩⟩
  · rw [a i u]; change 0 + 1 < (2:ℕ) ∧ ((0:ℕ) ≠ 0 ∨ 2 ≠ n+1); omega
  rw [a i u,a k v]; exact fun e => lt_irrefl _ e.1

theorem selectedV7248Onto (h : 2 ≤ n) : Function.Surjective (radialMap248 n) := by
  intro x
  obtain ⟨i,_,t⟩ := Finset.exists_max_image Finset.univ (fun i => (x.val i : ℝ))
    (Finset.univ_nonempty : (Finset.univ : Finset (Chord248 n)).Nonempty)
  let r := x.val i
  have b (j) : (x.val j : ℝ) ≤ r := t j (Finset.mem_univ _)
  rcases (r.property.1).eq_or_lt with z|z
  · obtain ⟨w⟩ := selectedV7248Rim n h
    refine ⟨ray248 0 w,Subtype.ext ?_⟩
    change (fun j => (0:I) * w.val.val j) = x.val
    funext j; rw [zero_mul]
    exact Subtype.ext (le_antisymm (x.val j).property.1 ((b j).trans z.ge))
  let w : Chord248 n → I := fun j =>
    ⟨(x.val j : ℝ) / r,div_nonneg (x.val j).property.1 z.le,(div_le_one z).mpr (b j)⟩
  have e (j) : r * w j = x.val j := by
    apply Subtype.ext
    change (r : ℝ) * ((x.val j : ℝ) / r) = (x.val j : ℝ)
    field_simp
  have u (j) (a : w j ≠ 0) : x.val j ≠ 0 := by
    intro d'
    apply a; apply Subtype.ext
    change (x.val j : ℝ) / r = 0
    rw [d']; exact zero_div _
  have k : compatible248 w :=
    ⟨fun j a => x.property.1 j (u j a),fun j l a c => x.property.2 j l (u j a) (u l c)⟩
  let y : Rim248 n := ⟨⟨w,k⟩,i,Subtype.ext (div_self z.ne')⟩
  exact ⟨ray248 r y,Subtype.ext (funext e)⟩

theorem selectedV7248Inject (n : ℕ) : Function.Injective (radialMap248 n) := by
  have le (r s : I) (u v : Rim248 n) (h : radial248 r u.val = radial248 s v.val) : r ≤ s := by
    obtain ⟨j,e⟩ := u.property
    have a : r * u.val.val j = s * v.val.val j := congrFun (congrArg Subtype.val h) j
    rw [e,mul_one] at a
    rw [a]
    change (s : ℝ) * (v.val.val j : ℝ) ≤ (s : ℝ)
    exact mul_le_of_le_one_right s.property.1 (v.val.val j).property.2
  intro x y
  induction x using Quot.inductionOn with
  | _ x =>
    induction y using Quot.inductionOn with
    | _ y =>
      obtain ⟨r,u⟩ := x
      obtain ⟨s,v⟩ := y
      intro h
      change radial248 r u.val = radial248 s v.val at h
      obtain rfl := le_antisymm (le r s u v h) (le s r v u h.symm)
      by_cases z : r = 0
      · subst r; exact Quot.sound (join248.apex u v)
      have a : u = v := by
        apply Subtype.ext; apply Subtype.ext; funext i
        have t : r * u.val.val i = r * v.val.val i := congrFun (congrArg Subtype.val h) i
        apply Subtype.ext
        exact mul_left_cancel₀ (show (r : ℝ) ≠ 0 from fun e => z (Subtype.ext e))
          (congrArg (fun y : I => (y : ℝ)) t)
      rw [a]

def realize248 (n : ℕ) (h : 2 ≤ n) : Ball248 n ≃ₜ Metric248 n := by
  letI := selectedV7248Compact n
  let e := Equiv.ofBijective (radialMap248 n) ⟨selectedV7248Inject n,selectedV7248Onto h⟩
  exact Continuous.homeoOfEquivCompactToT2 (f := e) (radialMap248 n).continuous

theorem selectedV7248Metric (h : 2 ≤ n) (f : C(Rim248 n,Fin p → I)) :
    ∃ g : C(Metric248 n,Fin p → I), (∀ w : Rim248 n, g w.val = f w) ∧
      Continuous (fun x : Metric248 n × SSet.toTop.obj K208 => cube243 p (g x.1) x.2) := by
  obtain ⟨u,a,_⟩ := selectedV7248Extend f
  let e := realize248 n h
  let g := u.comp (⟨e.symm,e.symm.continuous⟩ : C(Metric248 n,Ball248 n))
  refine ⟨g,fun w => ?_,(selectedV7243Continuous p).comp
    ((g.continuous.comp continuous_fst).prodMk continuous_snd)⟩
  have t : e (ray248 1 w) = w.val := (selectedV7248Radial n).2.1 _
  change u (e.symm w.val) = _
  rw [← t,e.symm_apply_apply,a]
end Realization

section Presentation
open Polynomial
theorem selectedV7248Even (p : P248) (e : mod248 p = 0) : ∃ q : P248, p = 2*q := by
  have divBy (k : ℕ) : (2:ℤ) ∣ p.coeff k := by
    apply (ZMod.intCast_zmod_eq_zero_iff_dvd (p.coeff k) 2).mp
    have h := congrArg (fun f : Q248 => f.coeff k) e
    simpa [mod248,coeff_map] using h
  choose q a using divBy
  refine ⟨∑ k ∈ p.support, Polynomial.monomial k (q k),?_⟩
  apply Polynomial.ext; intro i
  let L : P248 →+ ℤ := {
    toFun := fun f => f.coeff i
    map_zero' := Polynomial.coeff_zero _
    map_add' := fun _ _ => Polynomial.coeff_add _ _ _ }
  rw [two_mul,coeff_add]
  change p.coeff i = L (∑ k ∈ p.support, Polynomial.monomial k (q k)) +
    L (∑ k ∈ p.support, Polynomial.monomial k (q k))
  rw [map_sum,Finset.sum_eq_single i]
  · have v : L (Polynomial.monomial i (q i)) = q i := by
      change (Polynomial.monomial i (q i)).coeff i = _
      simp
    rw [v,a i,two_mul]
  · intro j _ t
    change (Polynomial.monomial j (q j)).coeff i = _
    simp [coeff_monomial,t]
  intro t
  have z := notMem_support_iff.mp t
  have u : q i = 0 := by have b := a i; omega
  simp [u]

variable {R : Type} [CommRing R]
def value248 (E : P248 →+* R) (b c : R) (f g h j : P248) :=
  E f + E g*b + E h*b^2 + E j*c

theorem selectedV7248Universal (E : P248 →+* R) (b c : R)
    (a : b+b = 0) (s : b^3 = 0) (t : b*c = 0) (w : c^2 = 4*E Polynomial.X) :
    ∃! φ : Form248 →+* R, φ b248 = b ∧ φ c248 = c ∧ φ v248 = E Polynomial.X := by
  have ev (p q : P248) (h : mod248 p = mod248 q) : E p*b = E q*b := by
    obtain ⟨r,j⟩ := selectedV7248Even (p-q) (by rw [map_sub,h,sub_self])
    have g := congrArg E j
    rw [map_sub,map_mul,map_ofNat] at g
    linear_combination b * g + E r * a
  choose f g h j eq using selectedV7248Normal
  let V' : Form248 → R := fun x => value248 E b c (f x) (g x) (h x) (j x)
  have k (p q r u : P248) : V' (word248 p q r u) = value248 E b c p q r u := by
    obtain ⟨i,l,m,n⟩ := (selectedV7248Equality _ _ _ _ _ _ _ _).mp (eq (word248 p q r u)).symm
    unfold V' value248
    rw [i,n,ev _ _ l,pow_two,← mul_assoc (E (h _)),ev _ _ m,mul_assoc]
  have o (p : P248) : V' (scal248 p) = E p := by
    have u := k p 0 0 0
    simpa [word248,value248] using u
  let φ : Form248 →+* R := {
    toFun := V'
    map_one' := by rw [← map_one scal248,o,map_one]
    map_zero' := by rw [← map_zero scal248,o,map_zero]
    map_add' := by
      intro x y
      obtain ⟨p,q,r,u,rfl⟩ := selectedV7248Normal x
      obtain ⟨l,m,n,v,rfl⟩ := selectedV7248Normal y
      have i : word248 p q r u + word248 l m n v = word248 (p+l) (q+m) (r+n) (u+v) := by
        simp only [word248,map_add]; ring
      rw [i,k,k,k]
      simp only [value248,map_add]; ring
    map_mul' := by
      intro x y
      obtain ⟨p,q,r,u,rfl⟩ := selectedV7248Normal x
      obtain ⟨l,m,n,v,rfl⟩ := selectedV7248Normal y
      have i : word248 p q r u * word248 l m n v =
          word248 (p*l + 4*Polynomial.X*u*v) (p*m+q*l) (p*n+q*m+r*l) (p*v+u*l) := by
        rw [selectedV7248Word,selectedV7248Word,selectedV7248Word]
        change times248 ⟨p,mod248 q,mod248 r,u⟩ ⟨l,mod248 m,mod248 n,v⟩ = _
        simp [times248]
      rw [i,k,k,k]
      simp only [value248,map_add,map_mul,map_ofNat]
      linear_combination -(E u*E v)*w - (E q*E n + E r*E m + E r*E n*b)*s -
        (E q*E v + E u*E m + (E r*E v + E u*E n)*b)*t }
  have hb : φ b248 = b := by
    change V' b248 = _
    simpa [word248,value248] using k 0 1 0 0
  have hc : φ c248 = c := by
    change V' c248 = _
    simpa [word248,value248] using k 0 0 0 1
  have hv : φ v248 = E Polynomial.X := o Polynomial.X
  exact ⟨φ,⟨hb,hc,hv⟩,fun ψ e => selectedV7248Generators ψ φ (e.1.trans hb.symm)
    (e.2.1.trans hc.symm) (e.2.2.trans hv.symm)⟩
end Presentation

section Actual
open Polynomial
theorem selectedV7248BClass : (decode248 b248 0).2.1 = cls247 0 b247 := by
  let e := selectedV7247One.some
  have u : cls247 0 b247 ≠ 0 := by
    intro h
    obtain ⟨Q,t⟩ := (selectedV7247Exact _).mp h
    exact selectedV7246NoPrimitive _ ((selectedV7247Minus _).mp Q.property)
      (AddMonoidHom.ext fun x => (t x).symm)
  have a : e (cls247 0 b247) = 1 := by
    have t : ∀ i : ZMod 2, i = 0 ∨ i = 1 := by decide
    exact (t _).resolve_left fun h => u (e.injective (h.trans (map_zero _).symm))
  change e.symm ((1:Q248).coeff 0) = _
  rw [coeff_one_zero,← a,AddEquiv.symm_apply_apply]

theorem selectedV7248CClass : (decode248 c248 0).2.2 = cls247 1 c247 := by
  change cAxis248.symm ((1:P248).coeff 0) = _
  rw [coeff_one_zero]
  change (1:ℤ) • cls247 1 c247 = _
  rw [one_smul]

theorem selectedV7248VClass : (decode248 v248 1).1.1 = class245 4 v245 := by
  change step245 0 (low245.symm ((Polynomial.X : P248).coeff 1)) = _
  rw [coeff_X_one]
  change step245 0 ((1:ℤ) • class245 0 one245) = _
  rw [one_smul]; rfl

theorem selectedV7248BSquare :
    ∃ P : coc244 2, pull246 P = prod242 odd246 odd246 ∧
      class245 2 P = (decode248 (b248^2) 0).1.2 := by
  obtain ⟨P,e,h⟩ := selectedV7246OddSquare
  refine ⟨P,e,?_⟩
  rw [selectedV7248Relations.2.1,h]
  change mid245.symm 1 = mid245.symm ((1:Q248).coeff 0)
  rw [coeff_one_zero]

theorem selectedV7248CSquare :
    ∃ P : coc244 4, pull246 P = prod242 gen246 gen246 ∧
      class245 4 P = (decode248 (c248^2) 1).1.1 := by
  obtain ⟨P,e,h⟩ := selectedV7246Square
  refine ⟨P,e,?_⟩
  rw [selectedV7248Relations.2.2.2.2,h,selectedV7248Read,selectedV7248Read,selectedV7248Read]
  simp only [Prod.fst_add,selectedV7248VClass]
  abel
end Actual

section Kernel
variable {T : Type}
def hom248 (f : Fn248 T) (l : List T) := prism248 norm248 (l.length-1) f l
def null248 (f : Fn248 T) := hom248 f - norm248 (hom248 f)

theorem selectedV7248Global (f : Fn248 T) :
    hom248 (faces248 f) = f - norm248 f - faces248 (hom248 f) := by
  funext l
  cases l with
  | nil => simp [hom248,prism248,norm248,faces248]
  | cons a l =>
    have e := selectedV7248Map id (a::l) (prism248 norm248 (l.length-1) f)
      (hom248 f) (by
        intro x h
        have v : x.length = l.length := by simpa using h
        rw [hom248,v,List.map_id])
    rw [List.map_id] at e
    simp only [Pi.sub_apply,← e]
    exact eq_sub_of_add_eq (selectedV7248Normalize l.length f (a::l) rfl)

theorem selectedV7248Kernel (f : Fn248 T) (h : norm248 f = 0) :
    norm248 (null248 f) = 0 ∧ null248 (faces248 f) + faces248 (null248 f) = f := by
  have a : norm248 (faces248 (hom248 f)) = faces248 (norm248 (hom248 f)) := by
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      cases l with
      | nil => simp [norm248,faces248,diff248]
      | cons b l => exact selectedV7248NormChain _ _ (by simp)
  unfold null248
  rw [selectedV7248NormSub,selectedV7248Idempotent,sub_self,selectedV7248Global,
    h,sub_zero,selectedV7248NormSub,h,a,selectedV7248Minus]
  exact ⟨rfl,by abel⟩
end Kernel

section FilteredNormalization
variable {A B' : Type}
theorem selectedV7248NormSupport (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P f) : inside248 P (norm248 f) := by
  have e (a : A × B') (g : Test248 A B') (l : List (A × B'))
      (Q : List A → Prop) (u : lower248 Q)
      (b : ∀ t : List (A × B'), Q (a.1::t.map Prod.fst) → g t = 0)
      (r : Q (a.1::l.map Prod.fst)) : diff248 a g l = 0 := by
    induction l generalizing a g Q with
    | nil => exact b [] r
    | cons c l ih =>
      rw [diff248]
      refine ih c _ (fun x => Q (a.1::x)) (fun {_ _} k => u (.keep _ k)) ?_ r
      intro t j
      have t' : Q (a.1::c.1::t.map Prod.fst) := j
      have s := u (.keep a.1 (.drop c.1 _)) t'
      rw [b (c::t) t',b (a::t) (u (.repeatHead _ _) s),sub_zero]
  intro l k
  cases l with
  | nil => exact z [] k
  | cons a l => rw [norm248]; exact e a _ l P h (fun t => z (a::t)) k

theorem selectedV7248NormPrism (k : ℕ) (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P f) : inside248 P (prism248 norm248 k f) := by
  induction k generalizing f P with
  | zero => exact fun _ _ => rfl
  | succ k ih =>
    intro l t
    cases l with
    | nil => rfl
    | cons a l =>
      let Q := fun x => P (a.1::x)
      let g := fun x => f (a::x)
      have r : lower248 Q := fun {_ _} b => h (.keep _ b)
      have u : inside248 Q g := fun x => z (a::x)
      have e : Q ((a::l).map Prod.fst) := h (.repeatHead _ _) t
      have b : inside248 Q (norm248 g) :=
        selectedV7248NormSupport Q r g u
      change g (a::l) - norm248 g (a::l) - faces248 (prism248 norm248 k g) (a::l) = 0
      rw [u _ e,b _ e,selectedV7248FaceSupport Q r _ (ih Q r g u) _ e,sub_zero,sub_zero]

theorem selectedV7248NullSupport (P : List A → Prop) (h : lower248 P)
    (f : Test248 A B') (z : inside248 P f) : inside248 P (null248 f) := by
  have w : inside248 P (hom248 f) := fun l t => selectedV7248NormPrism _ P h f z l t
  intro l t
  rw [null248,Pi.sub_apply,w _ t,selectedV7248NormSupport P h _ w _ t,sub_zero]
end FilteredNormalization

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
#print axioms selectedV7248Empty
#print axioms selectedV7248Route
#print axioms selectedV7248Grid
#print axioms selectedV7248Cut
#print axioms selectedV7248FaceSupport
#print axioms selectedV7248PrismSupport
#print axioms selectedV7248Page
#print axioms selectedV7248Change
#print axioms selectedV7248Skeleton
#print axioms selectedV7248SkeletalPage
#print axioms selectedV7248Shift
#print axioms selectedV7248Read
#print axioms selectedV7248Unique
#print axioms selectedV7248Finite
#print axioms selectedV7248Encode
#print axioms selectedV7248Word
#print axioms selectedV7248Lift
#print axioms selectedV7248Normal
#print axioms selectedV7248Equality
#print axioms selectedV7248Generators
#print axioms selectedV7248Period
#print axioms selectedV7248Clean
#print axioms selectedV7248Repeat
#print axioms selectedV7248CutZero
#print axioms selectedV7248RouteCut
#print axioms selectedV7248Reverse
#print axioms selectedV7248DiffSub
#print axioms selectedV7248NormSub
#print axioms selectedV7248DiffZero
#print axioms selectedV7248Augment
#print axioms selectedV7248DiffFace
#print axioms selectedV7248NormChain
#print axioms selectedV7248Normalize
#print axioms selectedV7248Degenerate
#print axioms selectedV7248Reduced
#print axioms selectedV7248Idempotent
#print axioms selectedV7248Contract
#print axioms selectedV7248Compact
#print axioms selectedV7248Rim
#print axioms selectedV7248Onto
#print axioms selectedV7248Inject
#print axioms selectedV7248Metric
#print axioms selectedV7248Even
#print axioms selectedV7248Universal
#print axioms selectedV7248BClass
#print axioms selectedV7248CClass
#print axioms selectedV7248VClass
#print axioms selectedV7248BSquare
#print axioms selectedV7248CSquare
#print axioms selectedV7248Global
#print axioms selectedV7248Kernel
#print axioms selectedV7248NormSupport
#print axioms selectedV7248NormPrism
#print axioms selectedV7248NullSupport
end
end KUOS.Architecture.QiC60KanV7248
