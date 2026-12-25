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
      split_ifs <;> first | rfl | contradiction
  · intro i x
    funext k c
    cases c <;> simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction | omega
  · intro i x
    funext k c
    cases c <;> simp only [selectedV7108Raw,selectedV7108Face,selectedV7108Mul] <;>
      split_ifs <;> first | rfl | contradiction | omega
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

theorem selectedV7108On (i : Nat) (x y : Z₈) (h : D₈.face i true x = D₈.face i false y) :
    (D₈.mul i x y).val = selectedV7108Mul i x.val y.val := by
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
    ∃ z, SelectedV7108Top i z ∧ D₈.face i false z = D₈.face i false x ∧
      D₈.face i true z = D₈.face i true y := by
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
    (q : SelectedV7108Top i y) (a : D₈.face i true x = D₈.face i false y)
    (b : D₈.face i true y = D₈.face i false x) :
    ∃ r, SelectedV7108Top (i+1) r ∧ D₈.face (i+1) false r = D₈.mul i x y ∧
      D₈.face (i+1) true r = D₈.face i false x := by
  have e := selectedV7108On i x y a
  have t : y.val i true = x.val i false := by
    have v : selectedV7108Face i true y.val = selectedV7108Face i false x.val :=
      congrArg SelectedV7108Cell.val b
    simpa [selectedV7108Face] using congrFun (congrFun v i) true
  have low : ∀ k < i+1, ∀ c, (D₈.mul i x y).val k c = (D₈.face i false x).val k c := by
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
    change selectedV7108Face (i+1) false (D₈.mul i x y).val l c = _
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
  have a : D₈.face j true z = D₈.face j false flip := by
    apply selectedV7108Ext
    funext k b
    change selectedV7108Face j true z.val k b = selectedV7108Face j false flip.val k b
    by_cases e : k = j <;> simp [selectedV7108Face,flip,e]
  have b : D₈.face j true flip = D₈.face j false z := by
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
  have aux (y : Z₈) (a : D₈.face j true z = D₈.face j false y)
      (e : (D₈.mul j z y).val (j+1) false = (D₈.face j false z).val (j+1) false) :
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
end
end KUOS.Architecture.QiC60SharedEdgeV7108
