import KUOS.Architecture.QiC60FramedExtensionV7_107

/-! Finite-support directed towers, framed products and space-valued observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7108
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV7106
open KUOS.Architecture.QiC60SharedEdgeV7105

open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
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



abbrev SelectedV7108Array := Nat → Bool → Nat

def selectedV7108Face (i : Nat) (a : Bool) (x : SelectedV7108Array) : SelectedV7108Array :=
  fun k b => if k < i then x k b else if k = i then x k a else 0

def selectedV7108Mul (i : Nat) (x y : SelectedV7108Array) : SelectedV7108Array :=
  fun k b => if k < i then x k b else if k = i then (if b then y k true else x k false)
    else x k b + y k b

def selectedV7108Raw (n : Nat) : SelectedV7100Ops n SelectedV7108Array :=
  ⟨fun i => selectedV7108Face i.val,fun i => selectedV7108Mul i.val⟩

theorem selectedV7108Lower {i : Nat} {x y : SelectedV7108Array}
    (h : selectedV7108Face i true x = selectedV7108Face i false y)
    (k : Nat) (b : Bool) (p : k < i) : x k b = y k b := by
  simpa only [selectedV7108Face,if_pos p] using congrFun (congrFun h k) b

theorem selectedV7108Laws (n : Nat) : SelectedV7101Laws (selectedV7108Raw n) := by
  constructor
  · intro i a b x
    funext k c
    simp only [selectedV7108Raw,selectedV7108Face]
    split_ifs <;> rfl
  · intro i j e a b x
    change i.val < j.val at e
    funext k c
    simp only [selectedV7108Raw,selectedV7108Face]
    split_ifs <;> first | rfl | omega
  · intro i j e a b x
    change i.val < j.val at e
    funext k c
    simp only [selectedV7108Raw,selectedV7108Face]
    split_ifs <;> first | rfl | omega
  · intro i x y _
    funext k c
    simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul]
    split_ifs <;> first | rfl | contradiction
  · intro i x y h
    funext k c
    by_cases p : k < i.val
    · simpa only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul,if_pos p] using
        selectedV7108Lower (i := i.val) (x := x) (y := y) h k c p
    · simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul,if_neg p]
      split_ifs <;> rfl
  · intro i x
    funext k c
    cases c <;> simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction | omega
  · intro i x
    funext k c
    cases c <;> simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction
  · intro i x y z _ _
    funext k c
    cases c <;> simp only [selectedV7108Raw,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction | omega
  · intro i j e a x y _
    change i.val < j.val at e
    funext k c
    cases a <;> cases c <;> simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction | omega
  · intro i j e x y z w _ _ _ _
    change i.val < j.val at e
    funext k c
    cases c <;> simp only [selectedV7108Raw,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction | omega

structure SelectedV7108Cell where
  val : SelectedV7108Array
  gap : ∀ k b, val (k+1) b = 0 → val k false = val k true
  finite : ∃ n, ∀ k ≥ n, ∀ b, val k b = 0

local notation "Z₈" => SelectedV7108Cell

theorem selectedV7108Ext {x y : Z₈} (h : x.val = y.val) : x = y := by
  cases x
  cases y
  cases h
  rfl

def selectedV7108Cut (i : Nat) (a : Bool) (x : Z₈) : Z₈ where
  val := selectedV7108Face i a x.val
  gap := by
    intro k b h
    by_cases e : k < i
    · simp only [selectedV7108Face,if_pos e]
      simp only [selectedV7108Face] at h
      split_ifs at h
      · exact x.gap k b h
      · exact x.gap k a h
      · omega
    · simp only [selectedV7108Face,if_neg e]
  finite := ⟨i+1,fun k p b => by simp [selectedV7108Face,show ¬ k < i by omega,show k ≠ i by omega]⟩

def selectedV7108Join (i : Nat) (x y : Z₈)
    (p : selectedV7108Cut i true x = selectedV7108Cut i false y) : Z₈ where
  val := selectedV7108Mul i x.val y.val
  gap := by
    intro k b h
    have q : selectedV7108Face i true x.val = selectedV7108Face i false y.val :=
      congrArg SelectedV7108Cell.val p
    rcases lt_trichotomy k i with e|e|e
    · simp only [selectedV7108Mul,if_pos e]
      by_cases l : k+1 < i
      · exact x.gap k b (by simpa only [selectedV7108Mul,if_pos l] using h)
      · have m : k+1 = i := by omega
        subst i
        cases b
        · exact x.gap k false (by simpa [selectedV7108Mul] using h)
        · rw [selectedV7108Lower q k false e,selectedV7108Lower q k true e]
          exact y.gap k true (by simpa [selectedV7108Mul] using h)
    · subst i
      have t : x.val k true = y.val k false := by
        simpa [selectedV7108Face] using congrFun (congrFun q k) true
      simp [selectedV7108Mul] at h ⊢
      exact (x.gap k b h.1).trans (t.trans (y.gap k b h.2))
    · have u : k+1 ≠ i := by omega
      simp [selectedV7108Mul,not_lt.mpr e.le,e.ne',show ¬ k+1 < i by omega,u] at h ⊢
      rw [x.gap k b h.1,y.gap k b h.2]
  finite := by
    obtain ⟨m,u⟩ := x.finite
    obtain ⟨n,v⟩ := y.finite
    refine ⟨m+n+i+1,fun k p b => ?_⟩
    simp [selectedV7108Mul,show ¬ k < i by omega,show k ≠ i by omega,
      u k (by omega) b,v k (by omega) b]

def selectedV7108Omega : SelectedV7102Ops Z₈ := by
  classical
  exact ⟨selectedV7108Cut,fun i x y =>
    if h : selectedV7108Cut i true x = selectedV7108Cut i false y then selectedV7108Join i x y h else x⟩

local notation "D₈" => selectedV7108Omega

theorem selectedV7108On (i : Nat) (x y : Z₈) (h : (D₈).face i true x = (D₈).face i false y) :
    ((D₈).mul i x y).val = selectedV7108Mul i x.val y.val := by
  unfold selectedV7108Omega
  dsimp only
  rw [dif_pos (show selectedV7108Cut i true x = selectedV7108Cut i false y from h)]
  rfl

theorem selectedV7108Strict : SelectedV7102Strict D₈ := by
  constructor
  · intro n
    apply selectedV7100Reflect (Y := fun _ : Unit => SelectedV7108Array)
      (fun _ => SelectedV7108Cell.val) (fun _ => selectedV7101Norm (selectedV7108Raw n))
      (fun _ _ h => selectedV7108Ext (h ())) (fun _ => selectedV7101Normalize _ (selectedV7108Laws n))
    · refine ⟨fun _ _ _ _ => rfl,?_⟩
      intro _ i x y h
      exact (selectedV7108On i.val x y h).trans
        (selectedV7101On (selectedV7108Raw n) i x.val y.val (congrArg SelectedV7108Cell.val h)).symm
    · intro i x y h
      exact dif_neg (show ¬ selectedV7108Cut i.val true x = selectedV7108Cut i.val false y from h)
  · intro x
    obtain ⟨n,p⟩ := x.finite
    refine ⟨n,fun i e a => selectedV7108Ext ?_⟩
    funext k b
    change selectedV7108Face i a x.val k b = x.val k b
    by_cases q : k < i
    · simp [selectedV7108Face,q]
    · simp [selectedV7108Face,q,p k (by omega)]

def SelectedV7108Top (i : Nat) (x : Z₈) :=
  (∀ b, x.val (i+1) b = 1) ∧ ∀ k > i+1, ∀ b, x.val k b = 0

def selectedV7108Zero : Z₈ := ⟨fun _ _ => 0,fun _ _ _ => rfl,0,fun _ _ _ => rfl⟩

-- Parallel i-boundaries have a directed bridge of strictly positive cost.
theorem selectedV7108Bridge (i : Nat) (x y : Z₈)
    (h : ∀ k < i, ∀ b, x.val k b = y.val k b) :
    ∃ z, SelectedV7108Top i z ∧ (D₈).face i false z = (D₈).face i false x ∧
      (D₈).face i true z = (D₈).face i true y := by
  let f : SelectedV7108Array := fun k b =>
    if k < i then x.val k b else if k = i then (if b then y.val k true else x.val k false)
    else if k = i+1 then 1 else 0
  have gap : ∀ k b, f (k+1) b = 0 → f k false = f k true := by
    intro k b q
    by_cases e : k < i
    · simp only [f,if_pos e]
      by_cases l : k+1 < i
      · exact x.gap k b (by simpa only [f,if_pos l] using q)
      · have eq : k+1 = i := by omega
        cases b
        · exact x.gap k false (by simpa [f,eq] using q)
        · rw [h k e false,h k e true]
          exact y.gap k true (by simpa [f,eq] using q)
    · by_cases r : k = i
      · subst k
        simp [f] at q
      · simp only [f,if_neg e,if_neg r]
  let z : Z₈ := ⟨f,gap,i+2,fun k p b => by
    simp [f,show ¬ k < i by omega,show k ≠ i by omega,show k ≠ i+1 by omega]⟩
  refine ⟨z,⟨fun b => ?_,fun k p b => ?_⟩,selectedV7108Ext ?_,selectedV7108Ext ?_⟩
  · simp [z,f]
  · simp [z,f,show ¬ k < i by omega,show k ≠ i by omega,p.ne']
  · funext k b
    change selectedV7108Face i false f k b = selectedV7108Face i false x.val k b
    by_cases p : k < i <;> simp [selectedV7108Face,f,p]
  · funext k b
    change selectedV7108Face i true f k b = selectedV7108Face i true y.val k b
    by_cases p : k < i
    · simpa [selectedV7108Face,f,p] using h k p b
    · simp [selectedV7108Face,f,p]

theorem selectedV7108Return (i : Nat) (x y : Z₈) (p : SelectedV7108Top i x)
    (q : SelectedV7108Top i y) (a : (D₈).face i true x = (D₈).face i false y)
    (b : (D₈).face i true y = (D₈).face i false x) :
    ∃ r, SelectedV7108Top (i+1) r ∧ (D₈).face (i+1) false r = (D₈).mul i x y ∧
      (D₈).face (i+1) true r = (D₈).face i false x := by
  have e := selectedV7108On i x y a
  have t : y.val i true = x.val i false := by
    have v : selectedV7108Face i true y.val = selectedV7108Face i false x.val :=
      congrArg SelectedV7108Cell.val b
    simpa [selectedV7108Face] using congrFun (congrFun v i) true
  have low : ∀ k < i+1, ∀ c, ((D₈).mul i x y).val k c = ((D₈).face i false x).val k c := by
    intro k l c
    rw [e]
    change _ = selectedV7108Face i false x.val k c
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ l) with u|u
    · simp [selectedV7108Mul,selectedV7108Face,u]
    · subst k
      simp [selectedV7108Mul,selectedV7108Face,t]
  obtain ⟨r,h,j,k⟩ := selectedV7108Bridge (i+1) _ _ low
  refine ⟨r,h,j.trans (selectedV7108Ext ?_),k.trans (selectedV7108Ext ?_)⟩
  · funext l c
    change selectedV7108Face (i+1) false ((D₈).mul i x y).val l c = _
    rw [e]
    rcases lt_trichotomy l (i+1) with u|u|u
    · simp [selectedV7108Face,u]
    · subst l
      simp [selectedV7108Face,selectedV7108Mul,p.1,q.1]
    · simp [selectedV7108Face,selectedV7108Mul,u.ne',not_lt.mpr u.le,
        show ¬ l < i by omega,show l ≠ i by omega,p.2 l u,q.2 l u]
  · funext l c
    change selectedV7108Face (i+1) true (selectedV7108Face i false x.val) l c =
      selectedV7108Face i false x.val l c
    simp only [selectedV7108Face]
    split_ifs <;> first | rfl | omega

theorem selectedV7108Coinduct (i : Nat) (x : Z₈) (p : SelectedV7108Top i x) :
    SelectedV7107Greatest D₈ i x := by
  refine ⟨SelectedV7108Top,?_,p⟩
  intro j z h
  let flip : Z₈ := ⟨fun k b => z.val k (if k = j then !b else b),by
    intro k b e
    have v := z.gap k (if k+1 = j then !b else b) e
    by_cases g : k = j
    · simpa only [if_pos g,Bool.not_false,Bool.not_true] using v.symm
    · simpa only [if_neg g] using v,
    by obtain ⟨n,u⟩ := z.finite; exact ⟨n,fun k l b => u k l _⟩⟩
  have q : SelectedV7108Top j flip :=
    ⟨fun _ => h.1 _,fun k u _ => h.2 k u _⟩
  have a : (D₈).face j true z = (D₈).face j false flip := by
    apply selectedV7108Ext
    funext k b
    change selectedV7108Face j true z.val k b = selectedV7108Face j false flip.val k b
    by_cases e : k = j <;> simp [selectedV7108Face,flip,e]
  have b : (D₈).face j true flip = (D₈).face j false z := by
    apply selectedV7108Ext
    funext k c
    change selectedV7108Face j true flip.val k c = selectedV7108Face j false z.val k c
    by_cases e : k = j <;> simp [selectedV7108Face,flip,e]
  obtain ⟨r,u,c,d⟩ := selectedV7108Return j z flip h q a b
  obtain ⟨s,v,e,f⟩ := selectedV7108Return j flip z q h b a
  exact Or.inr ⟨flip,r,s,a,b,c,d,e,f.trans a.symm,u,v⟩

theorem selectedV7108LeastZero (i : Nat) (x : Z₈) (p : SelectedV7107Least D₈ i x) :
    x.val (i+1) false = 0 := by
  apply p (fun j y => y.val (j+1) false = 0)
  intro j z h
  have aux (y : Z₈) (a : (D₈).face j true z = (D₈).face j false y)
      (e : ((D₈).mul j z y).val (j+1) false = ((D₈).face j false z).val (j+1) false) :
      z.val (j+1) false = 0 := by
    rw [selectedV7108On j z y a] at e
    change _ = selectedV7108Face j false z.val (j+1) false at e
    simp [selectedV7108Mul,selectedV7108Face] at e
    exact e.1
  rcases h with ⟨y,a,_,e,_⟩|⟨y,r,s,a,_,c,d,_,_,u,_⟩
  · exact aux y a (congrArg (fun w => w.val (j+1) false) e)
  · apply aux y a
    rw [← c,← d]
    change selectedV7108Face (j+1) false r.val (j+1) false =
      selectedV7108Face (j+1) true r.val (j+1) false
    simpa [selectedV7108Face] using r.gap (j+1) false u

theorem selectedV7108Separation (i : Nat) :
    ∃ x, SelectedV7107Greatest D₈ i x ∧ ¬ SelectedV7107Least D₈ i x := by
  obtain ⟨x,p,_,_⟩ := selectedV7108Bridge i selectedV7108Zero selectedV7108Zero (fun _ _ _ => rfl)
  exact ⟨x,selectedV7108Coinduct i x p,fun h =>
    Nat.one_ne_zero ((p.1 false).symm.trans (selectedV7108LeastZero i x h))⟩

section Extension
variable {C E H : Cat.{0,0}}

def SelectedV7108Reduced (z : Z₈) := ∀ k ≤ 1, ∀ b, z.val k b = 0

structure SelectedV7108Extension (C : Cat.{0,0}) where
  base : SelectedV7101Arrow C
  high : Z₈
  low : SelectedV7108Reduced high

local notation "T₈" => SelectedV7108Extension

theorem selectedV7108Joint {x y : T₈ C} (p : x.base = y.base) (q : x.high = y.high) :
    x = y := by
  cases x
  cases y
  cases p
  cases q
  rfl

def selectedV7108Boundary (i : Nat) (c : Bool) (x : T₈ C) : T₈ C where
  base := (selectedV7107Lift C).face i c x.base
  high := (D₈).face i c x.high
  low := by
    intro k h b
    change selectedV7108Face i c x.high.val k b = 0
    simp [selectedV7108Face,x.low k h]

def selectedV7108Product (C : Cat.{0,0}) : SelectedV7102Ops (T₈ C) := by
  classical
  refine ⟨selectedV7108Boundary,fun i x y =>
    if h : selectedV7108Boundary i true x = selectedV7108Boundary i false y then
      ⟨(selectedV7107Lift C).mul i x.base y.base,(D₈).mul i x.high y.high,?_⟩ else x⟩
  intro k e b
  rw [selectedV7108On i _ _ (congrArg SelectedV7108Extension.high h)]
  simp [selectedV7108Mul,x.low k e,y.low k e]

theorem selectedV7108BaseMap (C : Cat.{0,0}) :
    SelectedV7102Map (selectedV7108Product C) (selectedV7107Lift C) SelectedV7108Extension.base := by
  refine ⟨fun _ _ _ => rfl,?_⟩
  intro i x y h
  change selectedV7108Boundary i true x = selectedV7108Boundary i false y at h
  simp only [selectedV7108Product,dif_pos h]

theorem selectedV7108HighMap (C : Cat.{0,0}) :
    SelectedV7102Map (selectedV7108Product C) D₈ SelectedV7108Extension.high := by
  refine ⟨fun _ _ _ => rfl,?_⟩
  intro i x y h
  change selectedV7108Boundary i true x = selectedV7108Boundary i false y at h
  simp only [selectedV7108Product,dif_pos h]

def SelectedV7108Coord (C : Cat.{0,0}) : Bool → Type
  | false => SelectedV7101Arrow C
  | true => Z₈

def selectedV7108Proj (C : Cat.{0,0}) : ∀ b, T₈ C → SelectedV7108Coord C b
  | false => SelectedV7108Extension.base
  | true => SelectedV7108Extension.high

def selectedV7108Factor (C : Cat.{0,0}) : ∀ b, SelectedV7102Ops (SelectedV7108Coord C b)
  | false => selectedV7107Lift C
  | true => D₈

theorem selectedV7108ProductStrict (C : Cat.{0,0}) :
    SelectedV7102Strict (selectedV7108Product C) := by
  constructor
  · intro m
    have h : ∀ s, SelectedV7102Map (selectedV7108Product C) (selectedV7108Factor C s)
        (selectedV7108Proj C s)
      | false => selectedV7108BaseMap C
      | true => selectedV7108HighMap C
    apply selectedV7100Reflect (selectedV7108Proj C) (fun s => selectedV7102Part (selectedV7108Factor C s) m)
      (fun _ _ k => selectedV7108Joint (k false) (k true))
    · intro s
      cases s
      · exact (selectedV7107Strict C).laws m
      · exact selectedV7108Strict.laws m
    · exact ⟨fun s i => (h s).face i.val,fun s i => (h s).mul i.val⟩
    · intro i x y k
      exact dif_neg (show ¬ selectedV7108Boundary i.val true x = selectedV7108Boundary i.val false y from k)
  · intro x
    obtain ⟨m,h⟩ := selectedV7108Strict.finite x.high
    refine ⟨m+1,?_⟩
    rintro (_|i) e c
    · omega
    · exact selectedV7108Joint (selectedV7107Tail i c x.base x.base).1 (h (i+1) (by omega) c)

def selectedV7108Embed (x : SelectedV7101Arrow C) : T₈ C :=
  ⟨x,selectedV7108Zero,fun _ _ _ => rfl⟩

theorem selectedV7108Truncate (C : Cat.{0,0}) :
    Function.Bijective (fun x : SelectedV7102Stage (selectedV7108Product C) 1 => x.val.base) := by
  have e (x : SelectedV7102Stage (selectedV7108Product C) 1) : x.val.high = selectedV7108Zero := by
    have h : (D₈).face 1 false x.val.high = x.val.high := congrArg SelectedV7108Extension.high x.property
    rw [← h]
    apply selectedV7108Ext
    funext k b
    change selectedV7108Face 1 false x.val.high.val k b = 0
    by_cases p : k ≤ 1
    · simp [selectedV7108Face,x.val.low k p]
    · simp [selectedV7108Face,show ¬ k < 1 by omega,show k ≠ 1 by omega]
  refine ⟨fun x y h => Subtype.ext (selectedV7108Joint h ((e x).trans (e y).symm)),?_⟩
  intro x
  refine ⟨⟨selectedV7108Embed x,selectedV7108Joint (selectedV7107Tail 0 false x x).1
    (selectedV7108Ext ?_)⟩,rfl⟩
  funext k b
  change selectedV7108Face 1 false selectedV7108Zero.val k b = 0
  simp [selectedV7108Face,selectedV7108Zero]

theorem selectedV7108Higher (x : SelectedV7101Arrow C) (i : Nat) (h : 1 ≤ i) :
    ∃ z : T₈ C, z.base = x ∧ (selectedV7108Product C).face i false z ≠ z ∧
      SelectedV7107Greatest D₈ i z.high ∧ ¬ SelectedV7107Least D₈ i z.high := by
  obtain ⟨z,p,e,tgt⟩ := selectedV7108Bridge i selectedV7108Zero selectedV7108Zero (fun _ _ _ => rfl)
  have low : SelectedV7108Reduced z := by
    intro k l b
    have u : selectedV7108Face i false z.val k b =
        selectedV7108Face i false selectedV7108Zero.val k b :=
      congrArg (fun w => w.val k b) e
    by_cases v : k < i
    · simpa [selectedV7108Face,v,selectedV7108Zero] using u
    · have t : k = i := by omega
      subst k
      have a : z.val i false = 0 := by simpa [selectedV7108Face,selectedV7108Zero] using u
      cases b
      · exact a
      · have r : selectedV7108Face i true z.val i true =
            selectedV7108Face i true selectedV7108Zero.val i true :=
          congrArg (fun w => w.val i true) tgt
        simpa [selectedV7108Face,selectedV7108Zero] using r
  refine ⟨⟨x,z,low⟩,rfl,?_,selectedV7108Coinduct i z p,fun k =>
    Nat.one_ne_zero ((p.1 false).symm.trans (selectedV7108LeastZero i z k))⟩
  intro r
  have v : selectedV7108Face i false z.val (i+1) false = z.val (i+1) false :=
    congrArg (fun w => w.high.val (i+1) false) r
  simp [selectedV7108Face,p.1] at v

variable {P Q : SelectedV7106Point}
theorem selectedV7108Framed (f g : P ⟶ Q) :
    SelectedV7102Strict (selectedV7108Product (selectedV7107Block f g)) ∧
    ∀ _z : T₈ (selectedV7107Block f g), selectedV7106Roots f = selectedV7106Roots g :=
  ⟨selectedV7108ProductStrict _,fun z => selectedV7107Roots f g z.base⟩
end Extension

section Rigidity
def SelectedV7108Rigid (C : Type) [Category.{0} C] :=
  ∀ (x : C) (f g : x ⟶ x), f ≫ g = 𝟙 x → g ≫ f = 𝟙 x → f = 𝟙 x

theorem selectedV7108Prod {C E : Type} [Category.{0} C] [Category.{0} E]
    (p : SelectedV7108Rigid C) (q : SelectedV7108Rigid E) : SelectedV7108Rigid (C × E) := by
  intro x f g a b
  exact _root_.Prod.ext (p x.1 f.1 g.1 (congrArg _root_.Prod.fst a) (congrArg _root_.Prod.fst b))
    (q x.2 f.2 g.2 (congrArg _root_.Prod.snd a) (congrArg _root_.Prod.snd b))

theorem selectedV7108Sigma {I : Type} (C : I → Type) [∀ i, Category.{0} (C i)]
    (h : ∀ i, SelectedV7108Rigid (C i)) : SelectedV7108Rigid (Σ i, C i) := by
  rintro ⟨i,x⟩ f g a b
  let F := CategoryTheory.Sigma.incl (C := C) i
  change F.obj x ⟶ F.obj x at f g
  have d (u v : F.obj x ⟶ F.obj x) (k : u ≫ v = 𝟙 (F.obj x)) :
      F.preimage u ≫ F.preimage v = 𝟙 x := by
    apply F.map_injective
    rw [F.map_comp,F.map_preimage,F.map_preimage,F.map_id,k]
  have e := h i x (F.preimage f) (F.preimage g) (d f g a) (d g f b)
  exact (F.map_preimage f).symm.trans ((congrArg F.map e).trans (F.map_id x))

variable {a b : Fin 9} {F G : SelectedV665Receiver a b}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {q : SelectedV623Flag}

theorem selectedV7108Local {W V : SelectedV685Local A B q} (f : W ⟶ V) :
    IsIso f ↔ ∀ e, selectedV685ComponentWeight f e = 0 := by
  constructor
  · intro p e
    apply (selectedV679IsIso_iff_weight_zero _ _ (f.app e)).mp
    exact (selectedV685Eval (A := A) (B := B) (q := q) e).map_isIso f
  · intro p
    have h (e : Edge) : IsIso (f.app e) :=
      (selectedV679IsIso_iff_weight_zero _ _ (f.app e)).mpr (p e)
    letI := h
    let g : SelectedV685Hom V W :=
      { app := fun e => inv (f.app e)
        comm := by
          intro t
          let L := selectedV685Incoming A G t q
          let R := selectedV685Outgoing F B t q
          apply (cancel_epi (L.map (f.app t.2.1))).mp
          have c : selectedV685Square W t ≫ R.map (f.app t.1) =
              L.map (f.app t.2.1) ≫ selectedV685Square V t := f.comm t
          change L.map _ ≫ selectedV685Square V t ≫ R.map (inv (f.app t.1)) =
            L.map _ ≫ L.map (inv (f.app t.2.1)) ≫ selectedV685Square W t
          rw [← Category.assoc,← c,Category.assoc,← R.map_comp,IsIso.hom_inv_id,R.map_id,
            Category.comp_id,← Category.assoc,← L.map_comp,IsIso.hom_inv_id,L.map_id,Category.id_comp] }
    refine ⟨⟨g,?_,?_⟩⟩
    · exact selectedV685Hom_ext (fun e => IsIso.hom_inv_id (f.app e))
    · exact selectedV685Hom_ext (fun e => IsIso.inv_hom_id (f.app e))

theorem selectedV7108Global (U V : SelectedV688Vertex a b) :
    SelectedV7108Rigid (SelectedV685Global U.steps V.steps) := by
  intro x f g h k
  funext i
  have t : IsIso (f i) := ⟨⟨g i,congrFun h i,congrFun k i⟩⟩
  apply selectedV685Hom_ext
  intro e
  obtain ⟨p,r⟩ := KUOS.Architecture.QiC60SharedEdgeV678.selectedV678ZeroWeightEqToHom
    _ _ ((f i).app e) ((selectedV7108Local (f i)).mp t e)
  exact r.trans (show eqToHom p = 𝟙 _ from eqToHom_refl _)

theorem selectedV7108Fibre {U V : SelectedV688Vertex a b} (p : Quiver.Path U V) :
    SelectedV7108Rigid (selectedV688Fibre selectedV688GlobalH p) := by
  induction p with
  | nil => exact fun _ _ _ _ _ => Subsingleton.elim _ _
  | cons _ _ ih => exact selectedV7108Prod ih (selectedV7108Global _ _)

theorem selectedV7108Letter (x y : SelectedV795Letter) :
    SelectedV7108Rigid (selectedV795Letters.hom x y) := by
  obtain ⟨i,x⟩ := x
  obtain ⟨j,y⟩ := y
  by_cases p : i = j
  · subst j
    change SelectedV7108Rigid (selectedV795Block (selectedV795Dec i i) x y)
    rw [selectedV795Self]
    exact selectedV7108Sigma (fun r : Quiver.Path x y => (selectedV688Fibre selectedV688GlobalH r : Type))
      (fun r => selectedV7108Fibre r)
  · intro z
    exact False.elim (selectedV795Mismatch (x := x) (y := y) p z)

theorem selectedV7108Words (x y : List SelectedV795Letter) :
    SelectedV7108Rigid (selectedV795Hom selectedV795Letters x y) := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => exact fun _ _ _ _ _ => Subsingleton.elim _ _
    | cons => exact fun z => nomatch z.as
  | cons x xs ih =>
    cases y with
    | nil => exact fun z => nomatch z.as
    | cons y ys => exact selectedV7108Prod (selectedV7108Letter x y) (ih ys)

variable {P Q : SelectedV7106Point} {f g : P ⟶ Q}
theorem selectedV7108Block (x : selectedV7107Block f g) (u : x ⟶ x) :
    IsIso u ↔ u = 𝟙 x := by
  constructor
  · intro p
    exact selectedV7108Words f.moving.val g.moving.val x u (inv u)
      (IsIso.hom_inv_id u) (IsIso.inv_hom_id u)
  · rintro rfl
    infer_instance

theorem selectedV7108Unique {x y : selectedV7107Block f g} (u v : x ⟶ y)
    [IsIso u] [IsIso v] : u = v := by
  have p := (selectedV7108Block (f := f) (g := g) x (u ≫ inv v)).mp (by infer_instance)
  exact (cancel_mono (inv v)).mp (p.trans (IsIso.hom_inv_id v).symm)
end Rigidity

section Spaces
open Simplicial
variable {X Y : Type}

-- The second coordinate is the nerve of the indiscrete groupoid on Bool.
def selectedV7108Space (X : Type) : SSet.{0} where
  obj n := X × (Fin (n.unop.len+1) → Bool)
  map f := TypeCat.ofHom (fun u => (u.1,fun i => u.2 (f.unop.toOrderHom i)))
  map_id _ := rfl
  map_comp _ _ := rfl

local notation "S₈" => selectedV7108Space

def selectedV7108Map (f : X → Y) : S₈ X ⟶ S₈ Y where
  app _ := TypeCat.ofHom (fun u => (f u.1,u.2))
  naturality _ _ _ := rfl

def selectedV7108In (X : Type) : selectedV7107Space X ⟶ S₈ X where
  app _ := TypeCat.ofHom (fun x => (x,fun _ => false))
  naturality _ _ _ := rfl

def selectedV7108Out (X : Type) : S₈ X ⟶ selectedV7107Space X where
  app _ := TypeCat.ofHom (fun x => x.1)
  naturality _ _ _ := rfl

theorem selectedV7108Retract (X : Type) :
    selectedV7108In X ≫ selectedV7108Out X = 𝟙 _ := rfl

theorem selectedV7108Edge (x : X) (v w : Fin 1 → Bool) :
    Nonempty ((S₈ X).Edge (x,v) (x,w)) := by
  refine ⟨SSet.Edge.mk (X := S₈ X) (x,fun i => if i.val = 0 then v 0 else w 0) ?_ ?_⟩
  · apply _root_.Prod.ext rfl
    funext i
    have p : i = (0 : Fin 1) := Subsingleton.elim _ _
    subst i
    rfl
  · apply _root_.Prod.ext rfl
    funext i
    have p : i = (0 : Fin 1) := Subsingleton.elim _ _
    subst i
    rfl

theorem selectedV7108NonDiscrete (x : X) :
    ∃ u v : (S₈ X) _⦋0⦌, u ≠ v ∧ Nonempty ((S₈ X).Edge u v) := by
  refine ⟨(x,fun _ => false),(x,fun _ => true),?_,selectedV7108Edge x _ _⟩
  intro h
  exact Bool.false_ne_true (congrArg (fun p : X × (Fin 1 → Bool) => p.2 0) h)

theorem selectedV7108Pi (X : Type) :
    Function.Bijective (SSet.mapπ₀ (selectedV7108In X)) := by
  have p : Function.LeftInverse (SSet.mapπ₀ (selectedV7108Out X))
      (SSet.mapπ₀ (selectedV7108In X)) := by
    intro c
    obtain ⟨x,rfl⟩ := SSet.π₀.mk_surjective c
    rfl
  refine ⟨p.injective,?_⟩
  intro c
  obtain ⟨⟨x,v⟩,rfl⟩ := SSet.π₀.mk_surjective c
  obtain ⟨e⟩ := selectedV7108Edge x (fun _ => false) v
  exact ⟨SSet.π₀.mk (X := selectedV7107Space X) x,SSet.π₀.sound e⟩

def selectedV7108Nerve (D : SelectedV7102Ops X) := S₈ (SelectedV7105Tower D)

def selectedV7108Pull (D : SelectedV7102Ops X) (f : SelectedV7105Order) :
    selectedV7108Nerve D ⟶ selectedV7108Nerve D :=
  selectedV7108Map (selectedV7105Pull D f)

theorem selectedV7108Functorial (D : SelectedV7102Ops X) (f g : SelectedV7105Order) :
    selectedV7108Pull D f ≫ selectedV7108Pull D g =
      selectedV7108Pull D (selectedV7105Compose f g) := by
  apply SSet.hom_ext
  intro n
  ext x : 1
  exact _root_.Prod.ext (selectedV7105Functorial D f g x.1) rfl

theorem selectedV7108Identity (D : SelectedV7102Ops X) :
    selectedV7108Pull D ⟨fun _ => id,fun _ => monotone_id,0,fun _ _ _ => rfl⟩ =
      𝟙 (selectedV7108Nerve D) := by
  apply SSet.hom_ext
  intro n
  ext x : 1
  exact _root_.Prod.ext (selectedV7105Identity D x.1) rfl

theorem selectedV7108Natural (D : SelectedV7102Ops X) (f : SelectedV7105Order) :
    selectedV7108In _ ≫ selectedV7108Pull D f = selectedV7107Pull D f ≫ selectedV7108In _ ∧
    selectedV7108Pull D f ≫ selectedV7108Out _ = selectedV7108Out _ ≫ selectedV7107Pull D f :=
  ⟨rfl,rfl⟩

-- A mapping-space inverse up to vertex paths suffices. No choice of component
-- representative is postulated and the comparison need not be injective on vertices.
theorem selectedV7108Comparison {U V : SSet.{0}} (F : U ⟶ V) (G : V ⟶ U)
    (p : ∀ x : U _⦋0⦌, Nonempty (U.Edge (G.app _ (F.app _ x)) x))
    (q : ∀ y : V _⦋0⦌, Nonempty (V.Edge (F.app _ (G.app _ y)) y)) :
    Function.Bijective (SSet.mapπ₀ F) := by
  have l : Function.LeftInverse (SSet.mapπ₀ G) (SSet.mapπ₀ F) := by
    intro c
    obtain ⟨x,rfl⟩ := SSet.π₀.mk_surjective c
    exact SSet.π₀.sound (Classical.choice (p x))
  have r : Function.RightInverse (SSet.mapπ₀ G) (SSet.mapπ₀ F) := by
    intro c
    obtain ⟨y,rfl⟩ := SSet.π₀.mk_surjective c
    exact SSet.π₀.sound (Classical.choice (q y))
  exact ⟨l.injective,r.surjective⟩

variable {a b : Fin 9}
theorem selectedV7108Five (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ SSet.π₀ (S₈ (SelectedV7105Tile 2 x y))) :=
  selectedV7107ComponentsFive (fun i x y => S₈ (SelectedV7105Tile i x y))
    (fun _ _ _ => selectedV7108In _) (fun _ _ _ => selectedV7108Pi _) A B U V

theorem selectedV7108Reflect (A : SelectedV688Vertex a b) (d : Nat) :
    (∃ x y, (¬ Nonempty ((S₈ (SelectedV7105Tile 2 x y)) _⦋0⦌)) ∧
      ¬ Nonempty ((S₈ (SelectedV7105Tile 2 y x)) _⦋0⦌)) ∧
    ∃ x y, Nonempty ((S₈ (SelectedV7105Tile (d+1) x y)) _⦋0⦌) ∧
      ¬ Nonempty ((S₈ (SelectedV7105Tile (d+1) y x)) _⦋0⦌) :=
  selectedV7107Reflect (fun i x y => S₈ (SelectedV7105Tile i x y))
    (fun _ _ _ => selectedV7108In _) (fun _ _ _ => (selectedV7108Pi _).2) A d
end Spaces

#print axioms SelectedV7108Array
#print axioms selectedV7108Face
#print axioms selectedV7108Mul
#print axioms selectedV7108Raw
#print axioms selectedV7108Lower
#print axioms selectedV7108Laws
#print axioms SelectedV7108Cell
#print axioms selectedV7108Ext
#print axioms selectedV7108Cut
#print axioms selectedV7108Join
#print axioms selectedV7108Omega
#print axioms selectedV7108On
#print axioms selectedV7108Strict
#print axioms SelectedV7108Top
#print axioms selectedV7108Zero
#print axioms selectedV7108Bridge
#print axioms selectedV7108Return
#print axioms selectedV7108Coinduct
#print axioms selectedV7108LeastZero
#print axioms selectedV7108Separation
#print axioms SelectedV7108Reduced
#print axioms SelectedV7108Extension
#print axioms selectedV7108Joint
#print axioms selectedV7108Boundary
#print axioms selectedV7108Product
#print axioms selectedV7108BaseMap
#print axioms selectedV7108HighMap
#print axioms SelectedV7108Coord
#print axioms selectedV7108Proj
#print axioms selectedV7108Factor
#print axioms selectedV7108ProductStrict
#print axioms selectedV7108Embed
#print axioms selectedV7108Truncate
#print axioms selectedV7108Higher
#print axioms selectedV7108Framed
#print axioms SelectedV7108Rigid
#print axioms selectedV7108Prod
#print axioms selectedV7108Sigma
#print axioms selectedV7108Local
#print axioms selectedV7108Global
#print axioms selectedV7108Fibre
#print axioms selectedV7108Letter
#print axioms selectedV7108Words
#print axioms selectedV7108Block
#print axioms selectedV7108Unique
#print axioms selectedV7108Space
#print axioms selectedV7108Map
#print axioms selectedV7108In
#print axioms selectedV7108Out
#print axioms selectedV7108Retract
#print axioms selectedV7108Edge
#print axioms selectedV7108NonDiscrete
#print axioms selectedV7108Pi
#print axioms selectedV7108Nerve
#print axioms selectedV7108Pull
#print axioms selectedV7108Functorial
#print axioms selectedV7108Identity
#print axioms selectedV7108Natural
#print axioms selectedV7108Comparison
#print axioms selectedV7108Five
#print axioms selectedV7108Reflect
end
end KUOS.Architecture.QiC60SharedEdgeV7108
