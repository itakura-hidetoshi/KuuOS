import KUOS.Architecture.QiC60ParityPullbackV7_121

/-! Integral obstruction test, physical incidence and higher label equations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7122
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open KUOS.Architecture.QiC60SharedEdgeV7119
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

open Simplicial SSet

local notation "P₂" => (ℤ × ℤ)
local notation "E₂" => (Edge → ℤ)
local notation "M₂" => (Edge → P₂)


local notation "par₁" => selectedV7120Parity
local notation "sg₁" => selectedV7120Sign
local notation "cl₃" => selectedV7120Class
local notation "vec₂" => selectedV7120Vector
local notation "act₂" => selectedV7120Act


local notation "δ₂" => selectedV7121Diff
local notation "bd₂" => selectedV7120D
local notation "tr₂" => SelectedV7120Triangle
local notation "tet₂" => SelectedV7120Tetra

section Obstruction
variable {G : Type} [Group G]

def selectedV7122Cup (p : G → Bool) (g h : G) : ℤ :=
  if p g && p h then 1 else 0

theorem selectedV7122Carry (p : G → Bool) (hp : ∀ g h, p (g*h) = xor (p g) (p h))
    (g h i : G) :
    δ₂ p (selectedV7122Cup p) g h i = -2 * cl₃ 1 (p g) (p h) (p i) := by
  unfold selectedV7121Diff selectedV7122Cup
  rw [hp,hp]
  cases p g <;> cases p h <;> cases p i <;> decide

def SelectedV7122Lift (p : G → Bool) : Prop :=
  ∃ c : G → G → ℤ, (∀ g h i, δ₂ p c g h i = 0) ∧
    ∀ g h, (c g h - selectedV7122Cup p g h) % 2 = 0

theorem selectedV7122Linear (p : G → Bool) (b c : G → G → ℤ) (g h i : G) :
    δ₂ p (fun x y => c x y + 2 * b x y) g h i =
      δ₂ p c g h i + 2 * δ₂ p b g h i := by
  unfold selectedV7121Diff selectedV7120Sign
  dsimp only
  split <;> omega

theorem selectedV7122Criterion (p : G → Bool) (hp : ∀ g h, p (g*h) = xor (p g) (p h)) :
    SelectedV7121Exact p 1 ↔ SelectedV7122Lift p := by
  constructor
  · rintro ⟨b,h⟩
    refine ⟨fun x y => selectedV7122Cup p x y + 2 * b x y,?_,?_⟩
    · intro g i j
      rw [selectedV7122Linear,selectedV7122Carry p hp,h]
      omega
    · intro g i
      dsimp only
      omega
  · rintro ⟨c,h,k⟩
    let b := fun x y => (c x y - selectedV7122Cup p x y) / 2
    have t : c = fun x y => selectedV7122Cup p x y + 2 * b x y := by
      funext x y
      have u := k x y
      dsimp only [b]
      omega
    refine ⟨b,?_⟩
    intro g i j
    have u := h g i j
    rw [t,selectedV7122Linear,selectedV7122Carry p hp] at u
    omega

theorem selectedV7122Shift (p : G → Bool) (hp : ∀ g h, p (g*h) = xor (p g) (p h))
    (n m : ℤ) (e : n % 2 = m % 2) (h : SelectedV7121Exact p n) :
    SelectedV7121Exact p m := by
  obtain ⟨b,hb⟩ := h
  obtain ⟨c,hc⟩ := (selectedV7120Exact (m-n)).mpr (by omega)
  refine ⟨fun x y => b x y + c (p x) (p y),?_⟩
  intro g i j
  have t := hb g i j
  have u := congrFun (congrFun (congrFun hc (p g)) (p i)) (p j)
  unfold selectedV7121Diff at t ⊢
  unfold selectedV7120Diff at u
  dsimp only
  rw [hp,hp]
  unfold selectedV7120Sign selectedV7120Class at t u ⊢
  split_ifs at * <;> omega

theorem selectedV7122Classify (p : G → Bool) (hp : ∀ g h, p (g*h) = xor (p g) (p h))
    (n : ℤ) : SelectedV7121Exact p n ↔ n % 2 = 0 ∨ SelectedV7122Lift p := by
  constructor
  · intro h
    by_cases e : n % 2 = 0
    · exact Or.inl e
    exact Or.inr ((selectedV7122Criterion p hp).mp
      (selectedV7122Shift p hp n 1 (by omega) h))
  · rintro (e|h)
    · apply selectedV7122Shift p hp 0 n (by omega)
      exact ⟨fun _ _ => 0,by intros; simp [selectedV7121Diff,selectedV7120Class,selectedV7120Sign]⟩
    · by_cases e : n % 2 = 0
      · apply selectedV7122Shift p hp 0 n (by omega)
        exact ⟨fun _ _ => 0,by intros; simp [selectedV7121Diff,selectedV7120Class,selectedV7120Sign]⟩
      exact selectedV7122Shift p hp 1 n (by omega) ((selectedV7122Criterion p hp).mpr h)

end Obstruction

section Physical
theorem selectedV7122Corner :
    ∀ o : OrigEdge, ∃ s t : Slot,
      cornerTriangle (endpoints o).1 s = (incidentFaces o).1 ∧
      cornerTriangle (endpoints o).1 t = (incidentFaces o).2 := by decide

theorem selectedV7122Touch :
    ∀ v : Vertex, ∃ o : OrigEdge, (endpoints o).1 = v := by decide

theorem selectedV7122Odd (o : OrigEdge) :
    ∃ f g : Edge, faceAt (.cross o) false = faceAt f true ∧
      faceAt f false = faceAt g false ∧ faceAt g true = faceAt (.cross o) true := by
  obtain ⟨s,t,u,v⟩ := selectedV7122Corner o
  exact ⟨.around ⟨(endpoints o).1,s⟩,.around ⟨(endpoints o).1,t⟩,
    congrArg Polygon.hexagon u.symm,rfl,congrArg Polygon.hexagon v⟩

theorem selectedV7122Zero (a : Polygon → ℤ)
    (h : ∀ e, a (faceAt e false) + a (faceAt e true) = 0) :
    ∀ e, a (faceAt e false) = 0 ∧ a (faceAt e true) = 0 := by
  have z (o : OrigEdge) : a (faceAt (.cross o) false) = 0 := by
    obtain ⟨f,g,u,v,w⟩ := selectedV7122Odd o
    have r := h f
    have s := h g
    rw [← u,v] at r
    rw [w] at s
    have t := h (.cross o)
    omega
  intro e
  have k := h e
  suffices a (faceAt e false) = 0 by exact ⟨this,by omega⟩
  cases e with
  | cross o => exact z o
  | around d =>
    obtain ⟨o,u⟩ := selectedV7122Touch d.center
    obtain ⟨s,_,v,_⟩ := selectedV7122Corner o
    have r := h (.around ⟨(endpoints o).1,s⟩)
    change a (.pentagon (endpoints o).1) + a (.hexagon (cornerTriangle (endpoints o).1 s)) = 0 at r
    rw [v,u] at r
    have t : a (.hexagon (incidentFaces o).1) = 0 := z o
    change a (.pentagon d.center) = 0
    omega

theorem selectedV7122Global (w : E₂) :
    (∃ a, selectedV7120Restrict a = fun e => vec₂ (w e)) ↔ w = 0 := by
  constructor
  · rintro ⟨a,k⟩
    have t (e : Edge) : (a (faceAt e false),a (faceAt e true)) = (-w e,w e) :=
      congrFun k e
    have h (e : Edge) : a (faceAt e false) + a (faceAt e true) = 0 := by
      have u := Prod.mk.inj (t e)
      omega
    funext e
    exact (Prod.mk.inj (t e)).2.symm.trans (selectedV7122Zero a h e).2
  · rintro rfl
    refine ⟨fun _ => 0,?_⟩
    funext e
    simp [selectedV7120Restrict,selectedV7120Vector]

theorem selectedV7122Descent (w : E₂) :
    (∀ e i f j, faceAt e i = faceAt f j → w f = sg₁ (xor i j) (w e)) ↔ w = 0 := by
  rw [← selectedV7122Global,selectedV7121Glue]
  simp only [selectedV7121Transport]

end Physical

section Horns

theorem selectedV7122Missing (g h k i j l : ℤ) (a b c d : P₂)
    (t : tet₂ g a b c d) :
    (tr₂ i k l b → tr₂ h k j c → tr₂ g j l d → tr₂ g h i a) ∧
    (tr₂ g h i a → tr₂ h k j c → tr₂ g j l d → tr₂ i k l b) ∧
    (tr₂ g h i a → tr₂ i k l b → tr₂ g j l d → tr₂ h k j c) := by
  have u := congrArg bd₂ t
  change bd₂ (a+b) = bd₂ (act₂ g c+d) at u
  rw [map_add,map_add,(selectedV7120Crossed g c a).1] at u
  unfold SelectedV7120Triangle
  refine ⟨?_,?_,?_⟩ <;> intros <;> omega

theorem selectedV7122First (g h k i j l : ℤ) (b c d : P₂)
    (v : tr₂ i k l b) (w : tr₂ h k j c) (x : tr₂ g j l d) :
    ∃! a, tr₂ g h i a ∧ tet₂ g a b c d := by
  have t : tet₂ g (act₂ g c+d-b) b c d := sub_add_cancel _ _
  refine ⟨_,⟨(selectedV7122Missing g h k i j l _ b c d t).1 v w x,t⟩,?_⟩
  intro a ha
  exact eq_sub_of_add_eq ha.2

theorem selectedV7122Second (g h k i j l : ℤ) (a c d : P₂)
    (u : tr₂ g h i a) (w : tr₂ h k j c) (x : tr₂ g j l d) :
    ∃! b, tr₂ i k l b ∧ tet₂ g a b c d := by
  have t : tet₂ g a (act₂ g c+d-a) c d := by
    unfold SelectedV7120Tetra
    abel
  refine ⟨_,⟨(selectedV7122Missing g h k i j l a _ c d t).2.1 u w x,t⟩,?_⟩
  intro b hb
  exact eq_sub_of_add_eq ((add_comm b a).trans hb.2)

theorem selectedV7122Inv (g : ℤ) (a : P₂) : act₂ (-g) (act₂ g a) = a := by
  rw [← (selectedV7120Action (-g) g a 0).2.1,neg_add_cancel]
  exact (selectedV7120Action 0 0 a 0).1

theorem selectedV7122Third (g h k i j l : ℤ) (a b d : P₂)
    (u : tr₂ g h i a) (v : tr₂ i k l b) (x : tr₂ g j l d) :
    ∃! c, tr₂ h k j c ∧ tet₂ g a b c d := by
  have t : tet₂ g a b (act₂ (-g) (a+b-d)) d := by
    unfold SelectedV7120Tetra
    rw [← (selectedV7120Action g (-g) (a+b-d) 0).2.1,add_neg_cancel,
      (selectedV7120Action 0 0 (a+b-d) 0).1,sub_add_cancel]
  refine ⟨_,⟨(selectedV7122Missing g h k i j l a b _ d t).2.2 u v x,t⟩,?_⟩
  intro c hc
  have e := hc.2
  unfold SelectedV7120Tetra at e
  rw [e,add_sub_cancel_right,selectedV7122Inv]

def selectedV7122Error (g : ℤ) (a b c d : P₂) : P₂ :=
  a+b-(act₂ g c+d)

local notation "err₂" => selectedV7122Error

theorem selectedV7122FiveFaces (g h i : ℤ) (a b c d e f j l m n : P₂)
    (u : tr₂ g h i a) :
    act₂ g (err₂ h c m n f) - err₂ i b l n e + err₂ g d l m j -
      err₂ g a e f j + err₂ g a b c d = 0 := by
  have r : act₂ (g+h) n = act₂ i n := by
    unfold SelectedV7120Triangle at u
    rw [u,(selectedV7120Action i (bd₂ a) n 0).2.1,(selectedV7120Crossed i a n).2]
    have t : a+n-a = n := by abel
    rw [t]
  have sub (x y : P₂) : act₂ g (x-y) = act₂ g x - act₂ g y := by
    apply eq_sub_of_add_eq
    rw [← (selectedV7120Action g 0 (x-y) y).2.2,sub_add_cancel]
  unfold selectedV7122Error
  rw [sub,(selectedV7120Action g 0 c m).2.2,
    (selectedV7120Action g 0 (act₂ h n) f).2.2,
    ← (selectedV7120Action g h n 0).2.1,r]
  abel

theorem selectedV7122FourHorn (g h i : ℤ) (a b c d e f j l m n : P₂)
    (u : tr₂ g h i a) :
    let A := tet₂ h c m n f
    let B := tet₂ i b l n e
    let C := tet₂ g d l m j
    let D := tet₂ g a e f j
    let E := tet₂ g a b c d
    (B → C → D → E → A) ∧ (A → C → D → E → B) ∧ (A → B → D → E → C) ∧
    (A → B → C → E → D) ∧ (A → B → C → D → E) := by
  have t := selectedV7122FiveFaces g h i a b c d e f j l m n u
  have z (x : ℤ) (p q r s : P₂) : tet₂ x p q r s ↔ err₂ x p q r s = 0 :=
    sub_eq_zero.symm
  have az (x : P₂) : act₂ g x = 0 ↔ x = 0 := by
    unfold selectedV7120Act
    split
    · rfl
    · constructor
      · intro k
        exact congrArg Prod.swap k
      · rintro rfl
        rfl
  dsimp only
  simp only [z]
  refine ⟨?_,?_,?_,?_,?_⟩
  · intro v w x y
    rw [v,w,x,y] at t
    simpa only [sub_zero,add_zero,az] using t
  all_goals
    intro v w x y
    rw [(az _).mpr v,w,x,y] at t
    simpa using t

theorem selectedV7122High {n : ℕ} (hn : 5 ≤ n) (m a b c d : Fin (n+1)) :
    ∃ i : Fin (n+1), i ≠ m ∧ i ≠ a ∧ i ≠ b ∧ i ≠ c ∧ i ≠ d := by
  let s : Finset (Fin (n+1)) := {m,a,b,c,d}
  have k : s.card ≤ 5 := by
    unfold s
    exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ
      (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ
      (le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ
      (le_trans (Finset.card_insert_le _ _) (by simp)))))))
  have t : s ≠ Finset.univ := by
    intro e
    rw [e,Finset.card_univ,Fintype.card_fin] at k
    omega
  by_contra h
  apply t
  ext i
  simp only [Finset.mem_univ,iff_true]
  by_contra u
  exact h ⟨i,by simpa [s] using u⟩


/-- For dimension at least five, compatible labels on the given faces
determine a unique simplex. A face is indexed by its omitted vertex. -/
theorem selectedV7122HighFill {n : ℕ} (hn : 5 ≤ n) (m : Fin (n+1))
    (g : Fin (n+1) → Fin (n+1) → ℤ)
    (a : Fin (n+1) → Fin (n+1) → Fin (n+1) → P₂)
    (faces : ∀ r, r ≠ m → ∀ i j k l, r ≠ i → r ≠ j → r ≠ k → r ≠ l →
      (j ≤ i → g i j = 0) ∧
      (j ≤ i ∨ k ≤ j → a i j k = 0) ∧
      (i ≤ j → j ≤ k → tr₂ (g i j) (g j k) (g i k) (a i j k)) ∧
      (i ≤ j → j ≤ k → k ≤ l →
        tet₂ (g i j) (a i j k) (a i k l) (a j k l) (a i j l))) :
    ∃! q : SelectedV7120Data (Fin (n+1)), q.val = (g,a) := by
  have v (i j k l : Fin (n+1)) :
      (j ≤ i → g i j = 0) ∧
      (j ≤ i ∨ k ≤ j → a i j k = 0) ∧
      (i ≤ j → j ≤ k → tr₂ (g i j) (g j k) (g i k) (a i j k)) ∧
      (i ≤ j → j ≤ k → k ≤ l →
        tet₂ (g i j) (a i j k) (a i k l) (a j k l) (a i j l)) := by
    obtain ⟨r,b,c,d,e,f⟩ := selectedV7122High hn m i j k l
    exact faces r b i j k l c d e f
  exact ⟨⟨(g,a),fun i j => (v i j j j).1,fun i j k => (v i j k k).2.1,
    fun i j k => (v i j k k).2.2.1,fun i j k l => (v i j k l).2.2.2⟩,
    rfl,fun _ h => Subtype.ext h⟩

end Horns

section Comparison

def selectedV7122Kernel : selectedV7120D.ker ≃+ ℤ where
  toFun a := a.val.2
  invFun n := ⟨vec₂ n,(selectedV7120Kernel _).mpr rfl⟩
  left_inv a := Subtype.ext ((selectedV7120Kernel _).mp a.property).symm
  right_inv _ := rfl
  map_add' _ _ := rfl

theorem selectedV7122PathTest {X : Type} (r : ℤ → X) (sur : Function.Surjective r)
    (cmp : ∀ g h, r g = r h ↔ ∃ a, tr₂ g 0 h a) :
    Function.Bijective (fun b => r (selectedV7120Section b)) := by
  have t (g h : ℤ) := (cmp g h).trans (selectedV7120Paths g h)
  constructor
  · intro b c k
    have u := (t _ _).mp k
    rwa [(selectedV7120SectionLaw b b).1,(selectedV7120SectionLaw c c).1] at u
  · intro x
    obtain ⟨g,rfl⟩ := sur x
    exact ⟨par₁ g,(t _ _).mpr (selectedV7120SectionLaw _ false).1⟩

theorem selectedV7122SphereTest {X : Type} (r : ℤ → X)
    (sur : Function.Surjective r)
    (cmp : ∀ a b, r a = r b → ∃ q : SelectedV7120Data (Fin 4),
      q.val.1 0 1 = 0 ∧ q.val.2 0 1 2 = vec₂ a ∧ q.val.2 0 2 3 = 0 ∧
      q.val.2 1 2 3 = vec₂ b ∧ q.val.2 0 1 3 = 0) : Function.Bijective r := by
  refine ⟨?_,sur⟩
  intro a b h
  obtain ⟨q,u,v,w,x,y⟩ := cmp a b h
  exact selectedV7120SphereRigidity q a b u v w x y

variable {G H : Type} [Group G] [Group H]

theorem selectedV7122Pull (f : G →* H) (p : H → Bool) (n : ℤ)
    (h : SelectedV7121Exact p n) : SelectedV7121Exact (p ∘ f) n := by
  obtain ⟨b,hb⟩ := h
  refine ⟨fun x y => b (f x) (f y),?_⟩
  intro g i j
  simpa only [selectedV7121Diff,Function.comp_apply,map_mul] using hb (f g) (f i) (f j)

theorem selectedV7122Retract (f : G →* H) (s : H →* G) (t : ∀ y, f (s y) = y)
    (p : H → Bool) (n : ℤ) :
    SelectedV7121Exact (p ∘ f) n ↔ SelectedV7121Exact p n := by
  refine ⟨fun h => ?_,selectedV7122Pull f p n⟩
  have u : (p ∘ f) ∘ s = p := by funext y; simp [t]
  have k := selectedV7122Pull s _ n h
  rwa [u] at k


local notation "R₃" => selectedV7109Rezk
local notation "B₃" => selectedV7120Bare

theorem selectedV7122RezkTest (K : SSet.{0}) {A : Type} [Category.{0} A]
    {W : SimplexCategoryᵒᵖ ⥤ SSet.{0}} (i : B₃ K ⟶ W)
    (h : SelectedV7118Tests i) (c : SelectedV7119Complete W)
    (t : W ⟶ R₃ A) :
    ∃! u : R₃ (hoFunctor.obj K) ⟶ R₃ A,
      selectedV7120Unit K ≫ u = i ≫ t := by
  obtain ⟨e,k,_⟩ := selectedV7120Reflection K i h c
  refine ⟨e.hom ≫ t,by dsimp only; rw [← Category.assoc,k],?_⟩
  intro b hb
  apply (selectedV7120Tests K A).1
  change selectedV7120Unit K ≫ b = selectedV7120Unit K ≫ e.hom ≫ t
  rw [hb,← Category.assoc,k]

theorem selectedV7122Recover (K : SSet.{0}) {A : Type} [Category.{0} A]
    {W : SimplexCategoryᵒᵖ ⥤ SSet.{0}} (i : B₃ K ⟶ W)
    (h : SelectedV7118Tests i) (t u : W ⟶ R₃ A)
    (z : i ≫ t = i ≫ u) : t = u := (h A).1 z

end Comparison

#print axioms selectedV7122Cup
#print axioms selectedV7122Carry
#print axioms SelectedV7122Lift
#print axioms selectedV7122Linear
#print axioms selectedV7122Criterion
#print axioms selectedV7122Shift
#print axioms selectedV7122Classify
#print axioms selectedV7122Corner
#print axioms selectedV7122Touch
#print axioms selectedV7122Odd
#print axioms selectedV7122Zero
#print axioms selectedV7122Global
#print axioms selectedV7122Descent
#print axioms selectedV7122Missing
#print axioms selectedV7122First
#print axioms selectedV7122Second
#print axioms selectedV7122Inv
#print axioms selectedV7122Third
#print axioms selectedV7122Error
#print axioms selectedV7122FiveFaces
#print axioms selectedV7122FourHorn
#print axioms selectedV7122High
#print axioms selectedV7122HighFill
#print axioms selectedV7122Kernel
#print axioms selectedV7122PathTest
#print axioms selectedV7122SphereTest
#print axioms selectedV7122Pull
#print axioms selectedV7122Retract
#print axioms selectedV7122RezkTest
#print axioms selectedV7122Recover
end
end KUOS.Architecture.QiC60SharedEdgeV7122
