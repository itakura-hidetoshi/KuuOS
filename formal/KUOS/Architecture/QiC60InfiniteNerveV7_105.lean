import KUOS.Architecture.QiC60GridDescentV7_104

/-! Unit-sensitive paths and the compatible tower of rectangular nerves.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7105
open KUOS.Architecture.QiC60SharedEdgeV7104
open KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {n : Nat} {X Y : Type}
variable {a b : Fin 9}

section Paths
abbrev SelectedV7105Step (a b : Fin 9) :=
  Σ A : SelectedV688Vertex a b, Σ B : SelectedV688Vertex a b, SelectedV685Global A.steps B.steps

variable {A B C : SelectedV688Vertex a b}
def selectedV7105Trace {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
      selectedV688Fibre selectedV688GlobalH p → List (SelectedV7105Step a b)
  | _,.nil,_ => []
  | _,@Quiver.Path.cons _ _ _ U V p _,x => selectedV7105Trace p x.1 ++ [⟨U,V,x.2⟩]

def selectedV7105Path (x : selectedV7101Global A B) := selectedV7105Trace x.1 x.2

theorem selectedV7105Unit (x : selectedV7101Global A A) :
    selectedV7105Path x = [] ↔ x = selectedV688Unit selectedV688GlobalH A := by
  constructor
  · have aux {T : SelectedV688Vertex a b} (p : Quiver.Path A T)
        (u : selectedV688Fibre selectedV688GlobalH p) (e : selectedV7105Trace p u = []) :
        HEq (⟨p,u⟩ : selectedV7101Global A T) (selectedV688Unit selectedV688GlobalH A) := by
      cases p with
      | nil =>
        change Discrete PUnit at u
        have q : u = ⟨PUnit.unit⟩ := Subsingleton.elim (α := Discrete PUnit) _ _
        subst u
        rfl
      | cons => simp [selectedV7105Trace] at e
    exact fun e => eq_of_heq (aux x.1 x.2 e)
  · rintro rfl
    rfl

theorem selectedV7105Payload (p : Quiver.Path A B) :
    Function.Injective (selectedV7105Trace p) := by
  induction p with
  | nil => exact fun x y _ => Subsingleton.elim (α := Discrete PUnit) x y
  | cons p e ih =>
    intro x y h
    simp only [selectedV7105Trace] at h
    have q := congrArg List.reverse h
    simp only [List.reverse_append,List.reverse_cons,List.reverse_nil,List.cons_append,List.nil_append,
      List.cons.injEq] at q
    have t := congrArg List.reverse q.2
    simp only [List.reverse_reverse] at t
    exact _root_.Prod.ext (ih t) (selectedV7102Inj _ (selectedV7102Inj _ q.1))

theorem selectedV7105Append (x : selectedV7101Global A B) (y : selectedV7101Global B C) :
    selectedV7105Path ((selectedV688Compose selectedV688GlobalH A B C).obj (x,y)) =
      selectedV7105Path x ++ selectedV7105Path y := by
  rcases y with ⟨p,u⟩
  induction p with
  | nil => exact (List.append_nil _).symm
  | cons p e ih =>
    change selectedV7105Path ((selectedV688Compose selectedV688GlobalH A B _).obj (x,⟨p,u.1⟩)) ++
      [_] = selectedV7105Path x ++ (selectedV7105Trace p u.1 ++ [_])
    rw [ih,List.append_assoc]
    rfl

def selectedV7105Root (A : SelectedV688Vertex a b) := SelectedV7102Root.mk a b A A 1
def selectedV7105Idle (A : SelectedV688Vertex a b) : SelectedV7103Cell :=
  ⟨(a,b),selectedV7102One (selectedV7105Root A) [],⟨rfl,rfl⟩⟩

theorem selectedV7105IdleFixed (A : SelectedV688Vertex a b) (c : Bool) :
    selectedV7103Omega.face 1 c (selectedV7105Idle A) = selectedV7105Idle A := rfl

def selectedV7105Encode (x : selectedV7101Global A A) : SelectedV7103Cell := by
  classical
  exact if selectedV7105Path x = [] then selectedV7105Idle A else (selectedV7103Point A A x).cell

theorem selectedV7105EncodeUnit (A : SelectedV688Vertex a b) :
    selectedV7105Encode (selectedV688Unit selectedV688GlobalH A) = selectedV7105Idle A :=
  if_pos rfl

theorem selectedV7105DetectUnit (x : selectedV7101Global A A) :
    selectedV7103Omega.face 1 false (selectedV7105Encode x) = selectedV7105Encode x ↔
      x = selectedV688Unit selectedV688GlobalH A := by
  unfold selectedV7105Encode
  split
  · rename_i p
    exact iff_of_true rfl ((selectedV7105Unit x).mp p)
  · rename_i p
    exact iff_of_false (selectedV7104UnitBarrier A x) (fun e => p ((selectedV7105Unit x).mpr e))

theorem selectedV7105RootIff (A B : SelectedV688Vertex a b) :
    (∃ z, selectedV7103Omega.face 1 false z = selectedV7105Idle A ∧
      selectedV7103Omega.face 1 true z = selectedV7105Idle B) ↔ A = B := by
  constructor
  · rintro ⟨z,p,q⟩
    have r := (selectedV7102Roots 0 false z.word).symm.trans
      (congrArg (fun w : SelectedV7103Cell => w.word.map Sigma.fst) p)
    have s := (selectedV7102Roots 0 true z.word).symm.trans
      (congrArg (fun w : SelectedV7103Cell => w.word.map Sigma.fst) q)
    have e : selectedV7105Root A = selectedV7105Root B := (List.cons.inj (r.symm.trans s)).1
    unfold selectedV7105Root at e
    cases e
    rfl
  · rintro rfl
    exact ⟨selectedV7105Idle A,rfl,rfl⟩

theorem selectedV7105Necessary (A B : SelectedV688Vertex a b)
    (lift : SelectedV7103Block (selectedV795Single A) (selectedV795Single B) → SelectedV7103Cell)
    (s : ∀ u, selectedV7103Omega.face 1 false (lift u) = selectedV7105Idle A)
    (t : ∀ u, selectedV7103Omega.face 1 true (lift u) = selectedV7105Idle B)
    (u : SelectedV7103Block (selectedV795Single A) (selectedV795Single B)) : A = B :=
  (selectedV7105RootIff A B).mp ⟨lift u,s u,t u⟩
end Paths

section Axes
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)

def selectedV7105Pad (b : SelectedV7104Box n) : SelectedV7104Box (n+1) :=
  fun i => if p : i.val < n then b ⟨i.val,p⟩ else selectedV7104Whole

def selectedV7105Drop (b : SelectedV7104Box (n+1)) : SelectedV7104Box n :=
  fun i => b i.castSucc

theorem selectedV7105Update (b : SelectedV7104Box n) (i : Fin n) (s : SelectedV7104Span) :
    selectedV7105Pad (Function.update b i s) = Function.update (selectedV7105Pad b) i.castSucc s := by
  funext j
  cases j using Fin.lastCases with
  | last =>
    have e : Fin.last n ≠ i.castSucc := fun q => (Nat.ne_of_gt i.isLt) (congrArg Fin.val q)
    rw [Function.update_of_ne e]
    simp [selectedV7105Pad]
  | cast j =>
    by_cases e : j = i
    · subst j
      simp [selectedV7105Pad,i.isLt]
    · have q : j.castSucc ≠ i.castSucc := fun w => e (Fin.ext (congrArg (fun r : Fin (n+1) => r.val) w))
      rw [Function.update_of_ne q]
      simp [selectedV7105Pad,j.isLt,e]

def selectedV7105Cut (x : SelectedV7104Grid D (n+1)) : SelectedV7104Grid D n where
  lab b := x.lab (selectedV7105Pad b)
  line b i := by
    simp only [selectedV7105Update]
    exact x.line _ i.castSucc

def selectedV7105Up (x : SelectedV7104Grid D n) : SelectedV7104Grid D (n+1) where
  lab b := selectedV7104Mask D n (b (Fin.last n)) (x.lab (selectedV7105Drop b))
  line b i := by
    cases i using Fin.lastCases with
    | last =>
      have p (s : SelectedV7104Span) :
          selectedV7105Drop (Function.update b (Fin.last n) s) = selectedV7105Drop b := by
        funext j
        have e : j.castSucc ≠ Fin.last n := fun q => (Nat.ne_of_lt j.isLt) (congrArg Fin.val q)
        exact Function.update_of_ne e _ _
      simp only [p,Function.update_self]
      exact selectedV7104Tiny D h n _
    | cast j =>
      have e : Fin.last n ≠ j.castSucc := fun q => (Nat.ne_of_gt j.isLt) (congrArg Fin.val q)
      have p (s : SelectedV7104Span) :
          selectedV7105Drop (Function.update b j.castSucc s) = Function.update (selectedV7105Drop b) j s := by
        funext k
        by_cases a : k = j
        · subst k; simp [selectedV7105Drop]
        · have u : k.castSucc ≠ j.castSucc := fun q => a (Fin.ext (congrArg (fun r : Fin (n+1) => r.val) q))
          simp only [selectedV7105Drop,Function.update_of_ne a,Function.update_of_ne u]
      simp only [p,Function.update_of_ne e]
      exact selectedV7104MaskLine D h n j.val (Nat.ne_of_gt j.isLt) _ (x.line _ j)

theorem selectedV7105Retract (x : SelectedV7104Grid D n) :
    selectedV7105Cut D (selectedV7105Up D h x) = x := by
  apply selectedV7104Ext
  intro b
  have p : selectedV7105Drop (selectedV7105Pad b) = b := by
    funext i
    simp [selectedV7105Drop,selectedV7105Pad,i.isLt]
  have q : selectedV7105Pad b (Fin.last n) = selectedV7104Whole := by simp [selectedV7105Pad]
  change selectedV7104Mask D n (selectedV7105Pad b (Fin.last n))
    (x.lab (selectedV7105Drop (selectedV7105Pad b))) = _
  rw [p,q]
  rfl

theorem selectedV7105Embed : Function.Injective (selectedV7105Up D h (n := n)) :=
  fun x y e => (selectedV7105Retract D h x).symm.trans
    ((congrArg (selectedV7105Cut D) e).trans (selectedV7105Retract D h y))

def selectedV7105Truncate : (d : Nat) → SelectedV7104Grid D (n+d) → SelectedV7104Grid D n
  | 0 => id
  | d+1 => fun x => selectedV7105Truncate d (selectedV7105Cut D x)

def selectedV7105Extend (x : SelectedV7104Grid D n) : (d : Nat) → SelectedV7104Grid D (n+d)
  | 0 => x
  | d+1 => selectedV7105Up D h (selectedV7105Extend x d)

theorem selectedV7105Restore (x : SelectedV7104Grid D n) (d : Nat) :
    selectedV7105Truncate D d (selectedV7105Extend D h x d) = x := by
  induction d with
  | zero => rfl
  | succ d ih =>
    simp only [selectedV7105Extend,selectedV7105Truncate,selectedV7105Retract]
    exact ih

structure SelectedV7105Tower where
  level : ∀ n, SelectedV7104Grid D n
  cut : ∀ n, selectedV7105Cut D (level (n+1)) = level n

theorem selectedV7105TowerExt {x y : SelectedV7105Tower D}
    (p : ∀ n, x.level n = y.level n) : x = y := by
  rcases x with ⟨f,_⟩
  rcases y with ⟨g,_⟩
  have q : f = g := funext p
  subst g
  rfl

def SelectedV7105Infinite (m : Nat → Nat) :=
  {x : SelectedV7105Tower D // ∀ n, selectedV7104Restrict D
    (selectedV7104Clamp (fun i : Fin n => m i.val)) (x.level n) = x.level n}

def selectedV7105Stage (m : Nat → Nat) (x : SelectedV7105Infinite D m) (n : Nat) :
    SelectedV7104Nerve D (fun i : Fin n => m i.val) := ⟨x.val.level n,x.property n⟩

theorem selectedV7105Limit (m : Nat → Nat) (f : ∀ n, SelectedV7104Nerve D (fun i : Fin n => m i.val)) :
    (∀ n, selectedV7105Cut D (f (n+1)).val = (f n).val) ↔
      ∃! x : SelectedV7105Infinite D m, ∀ n, selectedV7105Stage D m x n = f n := by
  constructor
  · intro p
    exact ⟨⟨⟨fun n => (f n).val,p⟩,fun n => (f n).property⟩,fun _ => rfl,
      fun _ q => Subtype.ext (selectedV7105TowerExt D (fun n => congrArg Subtype.val (q n)))⟩
  · rintro ⟨x,p,_⟩ n
    rw [← p,← p]
    exact x.val.cut n

def selectedV7105Zero (x : X) : SelectedV7104Grid D 0 :=
  ⟨fun _ => x,fun _ i => Fin.elim0 i⟩
theorem selectedV7105PadWhole (n : Nat) :
    selectedV7105Pad (fun _ : Fin n => selectedV7104Whole) = fun _ => selectedV7104Whole := by
  funext i
  simp [selectedV7105Pad]

theorem selectedV7105Evaluate (x : SelectedV7105Tower D) (n : Nat) :
    (x.level n).lab (fun _ => selectedV7104Whole) = (x.level 0).lab (fun _ => selectedV7104Whole) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have e := congrArg (fun z => z.lab (fun _ => selectedV7104Whole)) (x.cut n)
    change (x.level (n+1)).lab (selectedV7105Pad (fun _ => selectedV7104Whole)) = _ at e
    rw [selectedV7105PadWhole] at e
    exact e.trans ih
end Axes

section Cubes
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)

def selectedV7105CubeCut (z : SelectedV7104Cube D (n+1)) : SelectedV7104Cube D n :=
  ⟨selectedV7105Cut D z.val,by
    apply selectedV7104Ext
    intro b
    have e : selectedV7105Pad (selectedV7104BoxMap (selectedV7104Clamp (fun _ => 1)) b) =
        selectedV7104BoxMap (selectedV7104Clamp (fun _ => 1)) (selectedV7105Pad b) := by
      funext i
      by_cases p : i.val < n
      · simp [selectedV7105Pad,selectedV7104BoxMap,selectedV7104Clamp,p]
      · simp [selectedV7105Pad,selectedV7104BoxMap,selectedV7104Clamp,p,selectedV7104Whole]
    exact (congrArg z.val.lab e).trans (congrArg (fun t => t.lab (selectedV7105Pad b)) z.property)⟩

def selectedV7105Cubes (x : X) : SelectedV7105Infinite D (fun _ => 1) := by
  let f := fun n => (selectedV7104Equiv D h n).symm x
  have cut (n : Nat) : selectedV7105CubeCut D (f (n+1)) = f n := by
    apply selectedV7104Detect
    change (f (n+1)).val.lab (selectedV7105Pad (fun _ => selectedV7104Whole)) = _
    rw [selectedV7105PadWhole]
    exact ((selectedV7104Equiv D h (n+1)).apply_symm_apply x).trans
      ((selectedV7104Equiv D h n).apply_symm_apply x).symm
  exact ⟨⟨fun n => (f n).val,fun n => congrArg Subtype.val (cut n)⟩,fun n => (f n).property⟩

def selectedV7105Read (x : SelectedV7105Infinite D (fun _ => 1)) :=
  (x.val.level 0).lab (fun _ => selectedV7104Whole)

def selectedV7105Equiv : SelectedV7105Infinite D (fun _ => 1) ≃ X where
  toFun := selectedV7105Read D
  invFun := selectedV7105Cubes D h
  right_inv x := (selectedV7104Equiv D h 0).apply_symm_apply x
  left_inv x := by
    apply Subtype.ext
    apply selectedV7105TowerExt
    intro n
    have p : (selectedV7104Equiv D h n).symm (selectedV7105Read D x) =
        selectedV7105Stage D (fun _ => 1) x n :=
      (selectedV7104Equiv D h n).symm_apply_eq.mpr (selectedV7105Evaluate D x.val n).symm
    exact congrArg Subtype.val p
end Cubes

section Maps
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D) (E : SelectedV7102Ops Y)

structure SelectedV7105Natural where
  app : ∀ n, SelectedV7104Grid D n → SelectedV7104Grid E n
  order : ∀ n (f : SelectedV7104Order n) x,
    app n (selectedV7104Restrict D f x) = selectedV7104Restrict E f (app n x)
  cut : ∀ n x, selectedV7105Cut E (app (n+1) x) = app n (selectedV7105Cut D x)

def selectedV7105Act (F : X → Y) (p : SelectedV7102Map D E F) : SelectedV7105Natural D E where
  app _ z := {
    lab := fun b => F (z.lab b)
    line := by
      intro b i
      have l := z.line b i
      constructor
      · intro a d q
        exact (p.face i.val false _).symm.trans (congrArg F (l.src a d q))
      · intro a d q
        exact (p.face i.val true _).symm.trans (congrArg F (l.tgt a d q))
      · intro a d c q r
        exact (p.mul i.val _ _ ((l.tgt a d q).trans (l.src d c r).symm)).symm.trans
          (congrArg F (l.comp a d c q r)) }
  order _ _ _ := rfl
  cut _ _ := rfl

def selectedV7105Underlying (T : SelectedV7105Natural D E) (x : X) :=
  (T.app 0 (selectedV7105Zero D x)).lab (fun _ => selectedV7104Whole)

theorem selectedV7105Whole (T : SelectedV7105Natural D E) (z : SelectedV7104Grid D n) :
    (T.app n z).lab (fun _ => selectedV7104Whole) =
      selectedV7105Underlying D E T (z.lab (fun _ => selectedV7104Whole)) := by
  induction n with
  | zero =>
    have q : z = selectedV7105Zero D (z.lab (fun _ => selectedV7104Whole)) := by
      apply selectedV7104Ext
      intro b
      exact congrArg z.lab (funext (fun i => Fin.elim0 i))
    exact congrArg (fun u => (T.app 0 u).lab (fun _ => selectedV7104Whole)) q
  | succ n ih =>
    have e := (congrArg (fun u => u.lab (fun _ => selectedV7104Whole)) (T.cut n z)).trans
      (ih (selectedV7105Cut D z))
    unfold selectedV7105Cut at e
    simp only [selectedV7105PadWhole] at e
    exact e

def selectedV7105Pick (b : SelectedV7104Box n) : SelectedV7104Order n where
  act i t := if t = 0 then (b i).lo else (b i).hi
  mono i := by
    intro s t p
    dsimp only
    split_ifs <;> first | exact le_rfl | exact (b i).valid | omega

theorem selectedV7105Pointwise (T : SelectedV7105Natural D E) (z : SelectedV7104Grid D n)
    (b : SelectedV7104Box n) : (T.app n z).lab b = selectedV7105Underlying D E T (z.lab b) := by
  have q : selectedV7104BoxMap (selectedV7105Pick b) (fun _ => selectedV7104Whole) = b := rfl
  have e := selectedV7105Whole D E T (selectedV7104Restrict D (selectedV7105Pick b) z)
  rw [T.order] at e
  change (T.app n z).lab (selectedV7104BoxMap (selectedV7105Pick b) (fun _ => selectedV7104Whole)) =
    selectedV7105Underlying D E T (z.lab (selectedV7104BoxMap (selectedV7105Pick b)
      (fun _ => selectedV7104Whole))) at e
  rw [q] at e
  exact e

include h in
theorem selectedV7105Recover (T : SelectedV7105Natural D E) :
    SelectedV7102Map D E (selectedV7105Underlying D E T) := by
  apply (selectedV7104Reconstruction D h E _).mp
  intro n z
  exact ⟨⟨T.app n z.val,(T.order n _ z.val).symm.trans (congrArg (T.app n) z.property)⟩,
    selectedV7105Pointwise D E T z.val⟩

def selectedV7105FullyFaithful :
    {F : X → Y // SelectedV7102Map D E F} ≃ SelectedV7105Natural D E where
  toFun F := selectedV7105Act D E F.val F.property
  invFun T := ⟨selectedV7105Underlying D E T,selectedV7105Recover D h E T⟩
  left_inv _ := rfl
  right_inv T := by
    have extn (U V : SelectedV7105Natural D E) (p : U.app = V.app) : U = V := by
      rcases U with ⟨u,_,_⟩
      rcases V with ⟨v,_,_⟩
      change u = v at p
      subst v
      rfl
    apply extn
    funext n z
    exact selectedV7104Ext E (fun b => (selectedV7105Pointwise D E T z b).symm)

def selectedV7105InfiniteMap (T : SelectedV7105Natural D E) (m : Nat → Nat)
    (x : SelectedV7105Infinite D m) : SelectedV7105Infinite E m :=
  ⟨⟨fun n => T.app n (x.val.level n),fun n =>
    (T.cut n _).trans (congrArg (T.app n) (x.val.cut n))⟩,fun n =>
    (T.order n _ _).symm.trans (congrArg (T.app n) (x.property n))⟩
end Maps

section Recognition
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable (A : ∀ n, (SelectedV7104Box n → X) → Prop)

def SelectedV7105Test (i : Nat) (f : SelectedV7104Span → X) :=
  ∃ z, A (i+1) z ∧ ∀ s, z (Function.update (fun _ => selectedV7104Whole) (Fin.last i) s) = f s

def SelectedV7105Local :=
  ∀ n (z : SelectedV7104Box n → X), A n z ↔
    ∀ b (i : Fin n), SelectedV7105Test A i.val (fun s => z (Function.update b i s))

def SelectedV7105Presents :=
  ∀ n (z : SelectedV7104Box n → X), A n z ↔ ∃ u : SelectedV7104Grid D n, u.lab = z

include h in
theorem selectedV7105Image : SelectedV7105Presents D A ↔ SelectedV7105Local A ∧
    ∀ i f, SelectedV7105Test A i f ↔ SelectedV7104Line D i f := by
  constructor
  · intro p
    have q (i : Nat) (f : SelectedV7104Span → X) :
        SelectedV7105Test A i f ↔ SelectedV7104Line D i f := by
      constructor
      · rintro ⟨z,w,r⟩
        obtain ⟨u,rfl⟩ := (p _ z).mp w
        rw [← funext r]
        exact u.line _ (Fin.last i)
      · intro l
        obtain ⟨u,r⟩ := selectedV7104Axis D h (Fin.last i) f l
        exact ⟨u.lab,(p _ _).mpr ⟨u,rfl⟩,r⟩
    refine ⟨?_,q⟩
    intro n z
    rw [p]
    constructor
    · rintro ⟨u,rfl⟩ b i
      exact (q _ _).mpr (u.line b i)
    · intro w
      exact ⟨⟨z,fun b i => (q _ _).mp (w b i)⟩,rfl⟩
  · rintro ⟨p,q⟩ n z
    rw [p]
    constructor
    · intro w
      exact ⟨⟨z,fun b i => (q _ _).mp (w b i)⟩,rfl⟩
    · rintro ⟨u,rfl⟩ b i
      exact (q _ _).mpr (u.line b i)

include h in
theorem selectedV7105Globular (i j : Nat) (e : i < j) (a b : Bool) (x : X) :
    D.face i a (D.face j b x) = D.face i a x ∧
    D.face j b (D.face i a x) = D.face i a x :=
  ⟨(h.laws (j+1)).lower ⟨i,Nat.lt_succ_of_lt e⟩ (Fin.last j) e a b x,
    (h.laws (j+1)).upper ⟨i,Nat.lt_succ_of_lt e⟩ (Fin.last j) e b a x⟩

def SelectedV7105Iso (i : Nat) (x : X) :=
  ∃ y, SelectedV7104Match D i x y ∧ SelectedV7104Match D i y x ∧
    D.mul i x y = D.face i false x ∧ D.mul i y x = D.face i true x

include h in
theorem selectedV7105FixedIso (i : Nat) (x : SelectedV7102Stage D i) :
    SelectedV7105Iso D i x.val := by
  have f := x.property
  have g : D.face i true x.val = x.val :=
    (congrArg (D.face i true) f.symm).trans (((h.laws (i+1)).parallel (Fin.last i) true false _).trans f)
  have u : D.mul i x.val x.val = x.val :=
    (congrArg (D.mul i x.val) g.symm).trans ((h.laws (i+1)).right (Fin.last i) _)
  exact ⟨x.val,g.trans f.symm,g.trans f.symm,u.trans f.symm,u.trans g.symm⟩

def selectedV7105Degenerate (i : Nat) (x : SelectedV7102Stage D i) :
    {z // SelectedV7105Iso D i z} := ⟨x.val,selectedV7105FixedIso D h i x⟩

theorem selectedV7105Complete (i : Nat) :
    Function.Bijective (selectedV7105Degenerate D h i) ↔
      ∀ x, SelectedV7105Iso D i x → D.face i false x = x := by
  constructor
  · intro p x w
    obtain ⟨z,e⟩ := p.2 ⟨x,w⟩
    have q : z.val = x := congrArg Subtype.val e
    exact (congrArg (D.face i false) q.symm).trans (z.property.trans q)
  · intro p
    exact ⟨fun _ _ e => Subtype.ext (congrArg (fun z : {x // SelectedV7105Iso D i x} => z.val) e),
      fun z => ⟨⟨z.val,p z.val z.property⟩,Subtype.ext rfl⟩⟩

theorem selectedV7105BaseComplete :
    Function.Bijective (selectedV7105Degenerate selectedV7103Omega selectedV7103Global 0) := by
  apply (selectedV7105Complete _ _ _).mpr
  rintro x ⟨y,k,l,u,_⟩
  have w : x.word ++ y.word = [] :=
    (selectedV7102Append selectedV7102Local x.word y.word).symm.trans
      ((selectedV7103Words.mul 0 x y k).symm.trans (congrArg SelectedV7103Cell.word u))
  have e : x.word = [] := (List.append_eq_nil_iff.mp w).1
  have q := x.chain
  rw [e] at q
  have p : x.ends.1 = x.ends.2 := q
  exact selectedV7103Ext (_root_.Prod.ext rfl p) e.symm
end Recognition

section InfiniteSegal
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
def selectedV7105At (j : Nat) (b : SelectedV7104Box n) :=
  if p : j < n then b ⟨j,p⟩ else selectedV7104Whole

theorem selectedV7105AtPad (j : Nat) (b : SelectedV7104Box n) :
    selectedV7105At j (selectedV7105Pad b) = selectedV7105At j b := by
  by_cases p : j < n+1
  · simp only [selectedV7105At,dif_pos p,selectedV7105Pad]
  · simp [selectedV7105At,p,show ¬ j < n by omega]

def SelectedV7105Pieces (j k : Nat) (x y z : SelectedV7104Grid D n) :=
  (∀ b : SelectedV7104Box n, (selectedV7105At j b).hi ≤ k → z.lab b = x.lab b) ∧
  (∀ b : SelectedV7104Box n, k ≤ (selectedV7105At j b).lo → z.lab b = y.lab b)

theorem selectedV7105PiecesFin (j k : Nat) (x y z : SelectedV7104Grid D n) (p : j < n) :
    SelectedV7105Pieces D j k x y z ↔
    (∀ b : SelectedV7104Box n, (b ⟨j,p⟩).hi ≤ k → z.lab b = x.lab b) ∧
    (∀ b : SelectedV7104Box n, k ≤ (b ⟨j,p⟩).lo → z.lab b = y.lab b) := by
  simp only [SelectedV7105Pieces,selectedV7105At,dif_pos p]

variable {m : Nat → Nat} (j k : Nat) (x y : SelectedV7105Infinite D m)
def SelectedV7105Seam :=
  ∀ n (p : j < n), SelectedV7104Agree D (x.val.level n) (y.val.level n) ⟨j,p⟩ k

include h in
theorem selectedV7105FiniteGlue (e : SelectedV7105Seam D j k x y) (u : k ≤ m j) (n : Nat) :
    ∃! z : SelectedV7104Nerve D (fun i : Fin n => m i.val),
      SelectedV7105Pieces D j k (x.val.level n) (y.val.level n) z.val := by
  by_cases p : j < n
  · simp only [selectedV7105PiecesFin D j k _ _ _ p]
    exact (selectedV7104FiniteIff D h (selectedV7105Stage D m x n)
      (selectedV7105Stage D m y n) ⟨j,p⟩ k u).mp (e n p)
  · cases k with
    | zero =>
      refine ⟨selectedV7105Stage D m y n,⟨?_,fun _ _ => rfl⟩,fun z q => ?_⟩
      · intro b w
        simp [selectedV7105At,p,selectedV7104Whole] at w
      · exact Subtype.ext (selectedV7104Ext D (fun b => q.2 b (Nat.zero_le _)))
    | succ k =>
      refine ⟨selectedV7105Stage D m x n,⟨fun _ _ => rfl,?_⟩,fun z q => ?_⟩
      · intro b w
        simp [selectedV7105At,p,selectedV7104Whole] at w
      · exact Subtype.ext (selectedV7104Ext D (fun b => q.1 b (by simp [selectedV7105At,p,selectedV7104Whole])))

include h in
theorem selectedV7105Segal (u : k ≤ m j) :
    SelectedV7105Seam D j k x y ↔ ∃! z : SelectedV7105Infinite D m,
      ∀ n, SelectedV7105Pieces D j k (x.val.level n) (y.val.level n) (z.val.level n) := by
  constructor
  · intro e
    have g := selectedV7105FiniteGlue D h j k x y e u
    choose f p using fun n => (g n).exists
    have c (n : Nat) : selectedV7105Cut D (f (n+1)).val = (f n).val := by
      have v : SelectedV7105Pieces D j k (x.val.level n) (y.val.level n)
          (selectedV7105Cut D (f (n+1)).val) := by
        rw [← x.val.cut n,← y.val.cut n]
        exact ⟨fun b t => (p (n+1)).1 (selectedV7105Pad b) (by rwa [selectedV7105AtPad]),
          fun b t => (p (n+1)).2 (selectedV7105Pad b) (by rwa [selectedV7105AtPad])⟩
      by_cases a : j < n
      · have q := (selectedV7104SegalIff D h _ _).mp (e n a)
        exact q.unique ((selectedV7105PiecesFin D j k _ _ _ a).mp v)
          ((selectedV7105PiecesFin D j k _ _ _ a).mp (p n))
      · apply selectedV7104Ext
        intro b
        by_cases t : (selectedV7105At j b).hi ≤ k
        · exact (v.1 b t).trans ((p n).1 b t).symm
        · have w : k ≤ (selectedV7105At j b).lo := by
            simp [selectedV7105At,a,selectedV7104Whole] at t ⊢
            omega
          exact (v.2 b w).trans ((p n).2 b w).symm
    refine ⟨⟨⟨fun n => (f n).val,c⟩,fun n => (f n).property⟩,p,?_⟩
    intro z r
    exact Subtype.ext (selectedV7105TowerExt D (fun n => congrArg Subtype.val
      ((g n).unique (show SelectedV7105Pieces D j k _ _ (selectedV7105Stage D m z n).val from r n) (p n))))
  · rintro ⟨z,q,_⟩ n a b
    have v := (selectedV7105PiecesFin D j k _ _ _ a).mp (q n)
    exact (v.1 (Function.update b ⟨j,a⟩ ⟨k,k,le_rfl⟩) (by simp)).symm.trans
      (v.2 (Function.update b ⟨j,a⟩ ⟨k,k,le_rfl⟩) (by simp))
end InfiniteSegal

section Evidence
abbrev SelectedV7105Tile (i : Nat) (x y : SelectedV7103Object i) :=
  {z : SelectedV7105Infinite selectedV7103Omega (fun _ => 1) //
    selectedV7103Omega.face i false (selectedV7105Read selectedV7103Omega z) = x.cell ∧
    selectedV7103Omega.face i true (selectedV7105Read selectedV7103Omega z) = y.cell}

def selectedV7105Decode (i : Nat) (x y : SelectedV7103Object i) :
    SelectedV7105Tile i x y ≃ SelectedV7103Hom x y :=
  let E := selectedV7105Equiv selectedV7103Omega selectedV7103Global
  { toFun := fun z => ⟨E z.val,z.property⟩
    invFun := fun z => ⟨E.symm z.val,by
      change selectedV7103Omega.face i false (E (E.symm z.val)) = _ ∧
        selectedV7103Omega.face i true (E (E.symm z.val)) = _
      rw [E.apply_symm_apply]
      exact z.property⟩
    left_inv := fun z => Subtype.ext (E.symm_apply_apply z.val)
    right_inv := fun z => Subtype.ext (E.apply_symm_apply z.val) }

theorem selectedV7105Five (A B : SelectedV688Vertex a b) (U V : SelectedV685Global A.steps B.steps)
    : ∃ x y, Nonempty ((U ⟶ V) ≃ SelectedV7105Tile 2 x y) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7103OmegaFive A B U V
  exact ⟨x,y,⟨(e.trans (selectedV7103Recover (SelectedV7103Direction 2) x y).symm).trans
    (selectedV7105Decode 2 x y).symm⟩⟩

theorem selectedV7105NoFill (A : SelectedV688Vertex a b) :
    ∃ x y, (¬ Nonempty (SelectedV7105Tile 2 x y)) ∧
      (¬ Nonempty (SelectedV7105Tile 2 y x)) := by
  obtain ⟨x,y,p,q⟩ := selectedV7103OmegaNoFill A
  exact ⟨x,y,fun ⟨z⟩ => p ⟨selectedV7103Recover (SelectedV7103Direction 2) x y
    (selectedV7105Decode _ x y z)⟩,fun ⟨z⟩ => q ⟨selectedV7103Recover (SelectedV7103Direction 2) y x
    (selectedV7105Decode _ y x z)⟩⟩

theorem selectedV7105Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y, Nonempty (SelectedV7105Tile (d+1) x y) ∧
      ¬ Nonempty (SelectedV7105Tile (d+1) y x) := by
  obtain ⟨x,y,⟨f⟩,k⟩ := selectedV7103Directed A d
  exact ⟨x,y,⟨(selectedV7105Decode _ x y).symm f⟩,fun ⟨z⟩ => k ⟨selectedV7105Decode _ y x z⟩⟩
end Evidence
section Tail
variable (D : SelectedV7102Ops X)

theorem selectedV7105TailExt (x y : SelectedV7105Tower D) (N : Nat)
    (e : ∀ n, N ≤ n → x.level n = y.level n) : x = y := by
  apply selectedV7105TowerExt
  intro n
  have aux (d : Nat) (p : N ≤ n+d) : x.level n = y.level n := by
    induction d generalizing n with
    | zero => exact e n p
    | succ d ih =>
      exact (x.cut n).symm.trans
        ((congrArg (selectedV7105Cut D) (ih (n+1) (by omega))).trans (y.cut n))
  exact aux N (by omega)

theorem selectedV7105Tail (N : Nat) (f : ∀ n, SelectedV7104Grid D n)
    (p : ∀ n, N ≤ n → selectedV7105Cut D (f (n+1)) = f n) :
    ∃! x : SelectedV7105Tower D, ∀ n, N ≤ n → x.level n = f n := by
  induction N generalizing f with
  | zero =>
    exact ⟨⟨f,fun n => p n (Nat.zero_le n)⟩,fun _ _ => rfl,
      fun x h => selectedV7105TowerExt D (fun n => h n (Nat.zero_le _))⟩
  | succ N ih =>
    let g := fun n => if n = N then selectedV7105Cut D (f (n+1)) else f n
    have w (n : Nat) (e : N ≤ n) : selectedV7105Cut D (g (n+1)) = g n := by
      have a : n+1 ≠ N := by omega
      by_cases q : n = N
      · simp only [g,if_neg a,if_pos q]
      · simp only [g,if_neg a,if_neg q]
        exact p n (by omega)
    obtain ⟨x,r,_⟩ := ih g w
    have t (n : Nat) (a : N+1 ≤ n) : x.level n = f n := by
      have b : n ≠ N := by omega
      simpa only [g,if_neg b] using r n (by omega)
    exact ⟨x,t,fun y s => selectedV7105TailExt D y x (N+1) (fun n a => (s n a).trans (t n a).symm)⟩

structure SelectedV7105Order where
  act : Nat → Nat → Nat
  mono : ∀ i, Monotone (act i)
  bound : Nat
  tail : ∀ i, bound ≤ i → ∀ a, act i a = a

def selectedV7105Prefix (f : SelectedV7105Order) (n : Nat) : SelectedV7104Order n :=
  ⟨fun i => f.act i.val,fun i => f.mono i.val⟩

theorem selectedV7105Reindex (f : SelectedV7105Order) (x : SelectedV7105Tower D) :
    ∃! y : SelectedV7105Tower D, ∀ n, f.bound ≤ n →
      y.level n = selectedV7104Restrict D (selectedV7105Prefix f n) (x.level n) := by
  apply selectedV7105Tail
  intro n p
  apply selectedV7104Ext
  intro b
  have e : selectedV7104BoxMap (selectedV7105Prefix f (n+1)) (selectedV7105Pad b) =
      selectedV7105Pad (selectedV7104BoxMap (selectedV7105Prefix f n) b) := by
    funext i
    by_cases h : i.val < n
    · simp [selectedV7104BoxMap,selectedV7105Prefix,selectedV7105Pad,h]
    · have q := f.tail i.val (by omega)
      simp [selectedV7104BoxMap,selectedV7105Prefix,selectedV7105Pad,h,q]
  exact (congrArg (x.level (n+1)).lab e).trans
    (congrArg (fun z => z.lab (selectedV7104BoxMap (selectedV7105Prefix f n) b)) (x.cut n))

def selectedV7105Pull (f : SelectedV7105Order) (x : SelectedV7105Tower D) :=
  (selectedV7105Reindex D f x).exists.choose

theorem selectedV7105PullEq (f : SelectedV7105Order) (x : SelectedV7105Tower D)
    (n : Nat) (p : f.bound ≤ n) :
    (selectedV7105Pull D f x).level n =
      selectedV7104Restrict D (selectedV7105Prefix f n) (x.level n) :=
  (selectedV7105Reindex D f x).exists.choose_spec n p

def selectedV7105Compose (f g : SelectedV7105Order) : SelectedV7105Order :=
  ⟨fun i => f.act i ∘ g.act i,fun i => (f.mono i).comp (g.mono i),max f.bound g.bound,
    fun i p a => (f.tail i (le_trans (le_max_left _ _) p) _).trans
      (g.tail i (le_trans (le_max_right _ _) p) a)⟩

theorem selectedV7105Functorial (f g : SelectedV7105Order) (x : SelectedV7105Tower D) :
    selectedV7105Pull D g (selectedV7105Pull D f x) = selectedV7105Pull D (selectedV7105Compose f g) x := by
  apply selectedV7105TailExt D _ _ (max f.bound g.bound)
  intro n p
  rw [selectedV7105PullEq D g _ n ((le_max_right _ _).trans p),
    selectedV7105PullEq D f _ n ((le_max_left _ _).trans p),
    selectedV7105PullEq D (selectedV7105Compose f g) x n p]
  rfl

theorem selectedV7105Identity (x : SelectedV7105Tower D) :
    selectedV7105Pull D ⟨fun _ => id,fun _ => monotone_id,0,fun _ _ _ => rfl⟩ x = x := by
  apply selectedV7105TowerExt
  intro n
  exact selectedV7105PullEq D _ x n (Nat.zero_le _)
end Tail

section GlobalWords
variable {P Q R : SelectedV795Point}
def selectedV7105Letter (u : SelectedV795Letter) : Σ r, SelectedV7102Fiber r :=
  ⟨selectedV7105Root u.2,[]⟩

theorem selectedV7105Unpack (w : List SelectedV795Letter) :
    ((w.map selectedV7105Letter).map Sigma.fst).map selectedV7104Forget = w := by
  induction w with
  | nil => rfl
  | cons u w ih =>
    change u :: ((w.map selectedV7105Letter).map Sigma.fst).map selectedV7104Forget = u :: w
    rw [ih]

def selectedV7105Word (f : P ⟶ Q) : SelectedV7103Cell :=
  ⟨(P.idx,Q.idx),f.val.map selectedV7105Letter,by
    have e := selectedV7105Unpack f.val
    rw [List.map_map] at e
    exact (congrArg (selectedV795Chain P.idx Q.idx) e).symm.mp f.property⟩

theorem selectedV7105WordFixed (f : P ⟶ Q) (c : Bool) :
    selectedV7103Omega.face 1 c (selectedV7105Word f) = selectedV7105Word f := by
  apply selectedV7103Ext
  · rfl
  change List.map ((selectedV7102Sum selectedV7102Local).face 0 c)
    (f.val.map selectedV7105Letter) = f.val.map selectedV7105Letter
  rw [List.map_map]
  rfl

theorem selectedV7105WordComp (f : P ⟶ Q) (g : Q ⟶ R) :
    selectedV7103Omega.mul 0 (selectedV7105Word f) (selectedV7105Word g) =
      selectedV7105Word (f ≫ g) := by
  rw [selectedV7103On 0 (selectedV7105Word f) (selectedV7105Word g) rfl]
  apply selectedV7103Ext
  · rfl
  change (selectedV7102Horizontal selectedV7102Local).mul 0 (f.val.map selectedV7105Letter) (g.val.map selectedV7105Letter) = (f.val ++ g.val).map selectedV7105Letter
  rw [selectedV7102Append,List.map_append]

theorem selectedV7105WordUnit (P : SelectedV795Point) :
    selectedV7105Word (𝟙 P) = selectedV7103Id P.idx := rfl

theorem selectedV7105AllRoots (f g : P ⟶ Q) :
    (∃ z, selectedV7103Omega.face 1 false z = selectedV7105Word f ∧
      selectedV7103Omega.face 1 true z = selectedV7105Word g) ↔ f = g := by
  constructor
  · rintro ⟨z,p,q⟩
    have r := (selectedV7102Roots 0 false z.word).symm.trans
      (congrArg (fun w : SelectedV7103Cell => w.word.map Sigma.fst) p)
    have s := (selectedV7102Roots 0 true z.word).symm.trans
      (congrArg (fun w : SelectedV7103Cell => w.word.map Sigma.fst) q)
    exact Subtype.ext ((selectedV7105Unpack f.val).symm.trans
      ((congrArg (List.map selectedV7104Forget) (r.symm.trans s)).trans (selectedV7105Unpack g.val)))
  · rintro rfl
    exact ⟨selectedV7105Word f,selectedV7105WordFixed f false,selectedV7105WordFixed f true⟩

theorem selectedV7105BoundaryLift (P Q : SelectedV795Point) :
    (∃ F : ∀ f g : P ⟶ Q, SelectedV7103Block f g → SelectedV7103Cell,
      ∀ f g u, selectedV7103Omega.face 1 false (F f g u) = selectedV7105Word f ∧
        selectedV7103Omega.face 1 true (F f g u) = selectedV7105Word g) ↔
    ∀ f g : P ⟶ Q, Nonempty (SelectedV7103Block f g) → f = g := by
  constructor
  · rintro ⟨F,p⟩ f g ⟨u⟩
    exact (selectedV7105AllRoots f g).mp ⟨F f g u,p f g u⟩
  · intro e
    refine ⟨fun f _ _ => selectedV7105Word f,fun f g u => ⟨selectedV7105WordFixed f false,?_⟩⟩
    exact (selectedV7105WordFixed f true).trans (congrArg selectedV7105Word (e f g ⟨u⟩))
end GlobalWords

section Degree
variable (D : SelectedV7102Ops X) (m : Nat → Nat)
def selectedV7105Cap (n : Nat) := selectedV7104Clamp (fun i : Fin n => m i.val)

theorem selectedV7105Down (x : SelectedV7104Grid D (n+1))
    (p : selectedV7104Restrict D (selectedV7105Cap m (n+1)) x = x) :
    selectedV7104Restrict D (selectedV7105Cap m n) (selectedV7105Cut D x) = selectedV7105Cut D x := by
  have w (b : SelectedV7104Box (n+1)) :
      x.lab (selectedV7104BoxMap (selectedV7105Cap m (n+1)) b) = x.lab b :=
    congrArg (fun z => z.lab b) p
  apply selectedV7104Ext
  intro b
  change x.lab (selectedV7105Pad (selectedV7104BoxMap (selectedV7105Cap m n) b)) =
    x.lab (selectedV7105Pad b)
  refine (w _).symm.trans ((congrArg x.lab ?_).trans (w _))
  funext i
  by_cases e : i.val < n
  · simp [selectedV7105Pad,selectedV7104BoxMap,selectedV7105Cap,selectedV7104Clamp,e]
  · simp [selectedV7105Pad,selectedV7104BoxMap,e]

def selectedV7105Regrade (l : Nat → Nat) (f : SelectedV7105Order)
    (p : ∀ i a, min (f.act i (min a (l i))) (m i) = min (f.act i a) (m i))
    (x : SelectedV7105Infinite D m) : SelectedV7105Infinite D l := by
  let y := selectedV7105Pull D f x.val
  have aux (n d : Nat) (e : f.bound ≤ n+d) :
      selectedV7104Restrict D (selectedV7105Cap l n) (y.level n) = y.level n := by
    induction d generalizing n with
    | zero =>
      unfold y
      rw [selectedV7105PullEq D f x.val n e]
      exact (selectedV7104Pull D (l := fun i : Fin n => l i.val) (m := fun i => m i.val)
        (selectedV7105Prefix f n) (fun i => p i.val) (selectedV7105Stage D m x n)).property
    | succ d ih =>
      rw [← y.cut n]
      exact selectedV7105Down D l _ (ih (n+1) (by omega))
  exact ⟨y,fun n => aux n f.bound (by omega)⟩

theorem selectedV7105Naturality (E : SelectedV7102Ops Y) (T : SelectedV7105Natural D E)
    (l : Nat → Nat) (f : SelectedV7105Order)
    (p : ∀ i a, min (f.act i (min a (l i))) (m i) = min (f.act i a) (m i))
    (x : SelectedV7105Infinite D m) :
    selectedV7105InfiniteMap D E T l (selectedV7105Regrade D m l f p x) =
      selectedV7105Regrade E m l f p (selectedV7105InfiniteMap D E T m x) := by
  apply Subtype.ext
  apply selectedV7105TailExt E _ _ f.bound
  intro n q
  change T.app n ((selectedV7105Pull D f x.val).level n) =
    (selectedV7105Pull E f (selectedV7105InfiniteMap D E T m x).val).level n
  rw [selectedV7105PullEq D f _ n q,selectedV7105PullEq E f _ n q]
  exact T.order _ _ _
end Degree

theorem selectedV7105EncodeFaithful (A : SelectedV688Vertex a b) :
    Function.Injective (selectedV7105Encode (A := A)) := by
  intro x y p
  have q : selectedV7105Path x = [] ↔ selectedV7105Path y = [] := by
    rw [selectedV7105Unit,selectedV7105Unit,← selectedV7105DetectUnit,← selectedV7105DetectUnit,p]
  by_cases u : selectedV7105Path x = []
  · exact ((selectedV7105Unit x).mp u).trans ((selectedV7105Unit y).mp (q.mp u)).symm
  have v := mt q.mpr u
  simp only [selectedV7105Encode,if_neg u,if_neg v] at p
  have r : [selectedV7101Id (selectedV7101Global A A) x] = [selectedV7101Id (selectedV7101Global A A) y] :=
    selectedV7102Inj (Z := SelectedV7102Fiber) (selectedV7105Root A)
      (List.cons.inj (congrArg SelectedV7103Cell.word p)).1
  exact congrArg SelectedV7101Arrow.src (List.cons.inj r).1

#print axioms SelectedV7105Step
#print axioms selectedV7105Trace
#print axioms selectedV7105Path
#print axioms selectedV7105Unit
#print axioms selectedV7105Payload
#print axioms selectedV7105Append
#print axioms selectedV7105Root
#print axioms selectedV7105Idle
#print axioms selectedV7105IdleFixed
#print axioms selectedV7105Encode
#print axioms selectedV7105EncodeUnit
#print axioms selectedV7105DetectUnit
#print axioms selectedV7105RootIff
#print axioms selectedV7105Necessary
#print axioms selectedV7105Pad
#print axioms selectedV7105Drop
#print axioms selectedV7105Update
#print axioms selectedV7105Cut
#print axioms selectedV7105Up
#print axioms selectedV7105Retract
#print axioms selectedV7105Embed
#print axioms selectedV7105Truncate
#print axioms selectedV7105Extend
#print axioms selectedV7105Restore
#print axioms SelectedV7105Tower
#print axioms selectedV7105TowerExt
#print axioms SelectedV7105Infinite
#print axioms selectedV7105Stage
#print axioms selectedV7105Limit
#print axioms selectedV7105Zero
#print axioms selectedV7105PadWhole
#print axioms selectedV7105Evaluate
#print axioms selectedV7105CubeCut
#print axioms selectedV7105Cubes
#print axioms selectedV7105Read
#print axioms selectedV7105Equiv
#print axioms SelectedV7105Natural
#print axioms selectedV7105Act
#print axioms selectedV7105Underlying
#print axioms selectedV7105Whole
#print axioms selectedV7105Pick
#print axioms selectedV7105Pointwise
#print axioms selectedV7105Recover
#print axioms selectedV7105FullyFaithful
#print axioms selectedV7105InfiniteMap
#print axioms SelectedV7105Test
#print axioms SelectedV7105Local
#print axioms SelectedV7105Presents
#print axioms selectedV7105Image
#print axioms selectedV7105Globular
#print axioms SelectedV7105Iso
#print axioms selectedV7105FixedIso
#print axioms selectedV7105Degenerate
#print axioms selectedV7105Complete
#print axioms selectedV7105BaseComplete
#print axioms selectedV7105At
#print axioms selectedV7105AtPad
#print axioms SelectedV7105Pieces
#print axioms selectedV7105PiecesFin
#print axioms SelectedV7105Seam
#print axioms selectedV7105FiniteGlue
#print axioms selectedV7105Segal
#print axioms SelectedV7105Tile
#print axioms selectedV7105Decode
#print axioms selectedV7105Five
#print axioms selectedV7105NoFill
#print axioms selectedV7105Directed
#print axioms selectedV7105TailExt
#print axioms selectedV7105Tail
#print axioms SelectedV7105Order
#print axioms selectedV7105Prefix
#print axioms selectedV7105Reindex
#print axioms selectedV7105Pull
#print axioms selectedV7105PullEq
#print axioms selectedV7105Compose
#print axioms selectedV7105Functorial
#print axioms selectedV7105Identity
#print axioms selectedV7105Letter
#print axioms selectedV7105Unpack
#print axioms selectedV7105Word
#print axioms selectedV7105WordFixed
#print axioms selectedV7105WordComp
#print axioms selectedV7105WordUnit
#print axioms selectedV7105AllRoots
#print axioms selectedV7105BoundaryLift
#print axioms selectedV7105Cap
#print axioms selectedV7105Down
#print axioms selectedV7105Regrade
#print axioms selectedV7105Naturality
#print axioms selectedV7105EncodeFaithful
end
end KUOS.Architecture.QiC60SharedEdgeV7105
