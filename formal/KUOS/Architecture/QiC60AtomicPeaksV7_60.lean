import KUOS.Architecture.QiC60AtomicRefinementV7_59

/-! Atomic peaks and connectivity obstructions at the distinguished branches and legs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621


section Components
variable {α : Type*} [Preorder α] (S : α → Prop)

/-- A separating predicate, constant on covers and mutual comparisons.
No quotient and no choice of representatives. -/
def selectedV760Cut (x y : α) : Prop :=
  ∃ C : α → Prop, C x ∧ ¬ C y ∧
    ∀ a b, S a → S b → (a ⋖ b ∨ (a ≤ b ∧ b ≤ a)) → (C a ↔ C b)

def selectedV760Region (x y : α) : Prop := S y ∧ selectedV759Path S x y

def selectedV760Peak (x : α) : Prop :=
  ∃ p a b, selectedV760Region S x p ∧ S a ∧ S b ∧ a ⋖ p ∧ b ⋖ p ∧ ¬ selectedV759Join S a b

theorem selectedV760Edge (x a b : α) (ha : selectedV760Region S x a)
    (hb : S b) (e : a ≤ b ∨ b ≤ a) : selectedV760Region S x b :=
  ⟨hb,Relation.ReflTransGen.tail ha.2 ⟨ha.1,hb,e⟩⟩

theorem selectedV760Walk (x y : α) (hx : S x) (hy : S y) (h : selectedV759Join S x y) :
    selectedV759Path S x y := by
  obtain ⟨z,hz,i,j⟩ := h
  have a : selectedV760Region S x x := ⟨hx,Relation.ReflTransGen.refl⟩
  exact (selectedV760Edge S x z y (selectedV760Edge S x x z a hz (.inr i)) hy (.inl j)).2

theorem selectedV760Inside (x y : α) (hx : S x) (path : selectedV759Path S x y) :
    selectedV760Region S x y ∧ selectedV759Path (selectedV760Region S x) x y := by
  unfold selectedV759Path at path
  induction path with
  | refl => exact ⟨⟨hx,Relation.ReflTransGen.refl⟩,Relation.ReflTransGen.refl⟩
  | @tail a b _ edge ih =>
    have hb := selectedV760Edge S x a b ih.1 edge.2.1 edge.2.2
    exact ⟨hb,Relation.ReflTransGen.tail ih.2 ⟨ih.1,hb,edge.2.2⟩⟩

theorem selectedV760Local (x : α) :
    selectedV759Local (selectedV760Region S x) ↔ ¬ selectedV760Peak S x := by
  constructor
  · rintro loc ⟨p,a,b,hp,ha,hb,i,j,n⟩
    obtain ⟨w,hw,u,v⟩ := loc p a b hp
      (selectedV760Edge S x p a hp ha (.inr i.lt.le))
      (selectedV760Edge S x p b hp hb (.inr j.lt.le)) i j
    exact n ⟨w,hw.1,u,v⟩
  · intro no p a b hp ha hb i j
    have h : selectedV759Join S a b := by
      by_contra bad
      exact no ⟨p,a,b,hp,ha.1,hb.1,i,j,bad⟩
    obtain ⟨w,hw,u,v⟩ := h
    exact ⟨w,selectedV760Edge S x a w ha hw (.inr u),u,v⟩

theorem selectedV760Apart (a b : α) (ha : S a) (hb : S b) (bad : ¬ selectedV759Join S a b) :
    ¬ a ≤ b ∧ ¬ b ≤ a :=
  ⟨fun i => bad ⟨a,ha,le_rfl,i⟩,fun j => bad ⟨b,hb,j,le_rfl⟩⟩

variable (up : ∀ a b, S a → a ≤ b → S b) (r : α → Nat)
    (dec : ∀ a b, S a → S b → a < b → r a < r b)
include up dec

theorem selectedV760Separate (x y : α) :
    selectedV760Cut S x y ↔ ¬ selectedV759Path S x y := by
  constructor
  · rintro ⟨C,c,d,h⟩ path
    have along : ∀ a b, Relation.TransGen (fun u v => S u ∧ S v ∧ v ⋖ u) a b → (C a ↔ C b) := by
      intro a b walk
      induction walk with
      | single e => exact (h _ _ e.2.1 e.1 (.inl e.2.2)).symm
      | tail _ e ih => exact ih.trans (h _ _ e.2.1 e.1 (.inl e.2.2)).symm
    have mono (a b : α) (ha : S a) (hb : S b) (l : a ≤ b) : C a ↔ C b := by
      by_cases t : b ≤ a
      · exact h a b ha hb (.inr ⟨l,t⟩)
      exact (along b a (selectedV759Chain S up r dec a b ha (lt_of_le_not_ge l t))).symm
    apply d
    clear d
    unfold selectedV759Path at path
    induction path with
    | refl => exact c
    | @tail a b _ edge ih =>
      obtain ⟨ha,hb,i|i⟩ := edge
      · exact (mono a b ha hb i).mp ih
      · exact (mono b a hb ha i).mpr ih
  · intro n
    refine ⟨selectedV759Path S x,Relation.ReflTransGen.refl,n,?_⟩
    intro a b ha hb e
    have l : a ≤ b := e.elim (fun k => k.lt.le) And.left
    exact ⟨fun p => Relation.ReflTransGen.tail p ⟨ha,hb,.inl l⟩,
      fun p => Relation.ReflTransGen.tail p ⟨hb,ha,.inr l⟩⟩

theorem selectedV760Join (x y : α) (hx : S x) (no : ¬ selectedV760Peak S x)
    (path : selectedV759Path S x y) : selectedV759Join S x y := by
  have closed : ∀ a b, selectedV760Region S x a → a ≤ b → selectedV760Region S x b :=
    fun a b ha l => selectedV760Edge S x a b ha (up a b ha.1 l) (.inl l)
  obtain ⟨w,hw,i,j⟩ := selectedV759Component (selectedV760Region S x) closed r
    (fun a b ha hb => dec a b ha.1 hb.1) ((selectedV760Local S x).mpr no) x y
    ⟨hx,Relation.ReflTransGen.refl⟩ (selectedV760Inside S x y hx path).2
  exact ⟨w,hw.1,i,j⟩

theorem selectedV760Dichotomy (x y : α) (hx : S x) (bad : ¬ selectedV759Join S x y) :
    selectedV760Cut S x y ∨ (selectedV759Path S x y ∧ selectedV760Peak S x) := by
  by_cases p : selectedV759Path S x y
  · right
    refine ⟨p,?_⟩
    by_contra n
    exact bad (selectedV760Join S up r dec x y hx n p)
  exact .inl ((selectedV760Separate S up r dec x y).mpr p)
end Components

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
section Native
variable {s : Site} {X : SelectedV688Space (selectedV700Site s) A B}
local notation "Arr" => SelectedV757Arrow X

def selectedV760Atom (u v : Arr) : Prop :=
  ∃ f, u.hom ≫ f = v.hom ∧ selectedV745Atom f ∧ selectedV758Trace s f

theorem selectedV760Five (u v : Arr) : selectedV760Atom u v ↔ u ⋖ v := by
  constructor
  · rintro ⟨f,h,i,_⟩
    exact (selectedV759Atom u v f h).mpr i
  exact selectedV759Five u v

theorem selectedV760Reverse (u v : Arr) :
    selectedV760Atom u v ↔ OrderDual.toDual v ⋖ OrderDual.toDual u := by
  rw [selectedV760Five]
  constructor
  · intro h
    have t : OrderDual.toDual v < OrderDual.toDual u := h.lt
    by_contra bad
    obtain ⟨w,i,j⟩ := (not_covBy_iff t).mp bad
    exact ((not_covBy_iff h.lt).mpr ⟨OrderDual.ofDual w,j,i⟩) h
  · intro h
    have t : u < v := h.lt
    by_contra bad
    obtain ⟨w,i,j⟩ := (not_covBy_iff t).mp bad
    exact ((not_covBy_iff h.lt).mpr ⟨OrderDual.toDual w,j,i⟩) h

theorem selectedV760DownTrace (S : Arr → Prop) (x : Arr) :
    selectedV760Peak S x ↔ ∃ p u v, selectedV760Region S x p ∧ S u ∧ S v ∧
      selectedV760Atom u p ∧ selectedV760Atom v p ∧ ¬ selectedV759Join S u v := by
  simp only [selectedV760Peak,selectedV760Five]

theorem selectedV760UpTrace (S : Arr → Prop) (x : Arr) :
    selectedV760Peak (selectedV759Dual S) (OrderDual.toDual x) ↔
      ∃ p u v : Arr, selectedV760Region (selectedV759Dual S) (OrderDual.toDual x)
        (OrderDual.toDual p) ∧ S u ∧ S v ∧ selectedV760Atom p u ∧ selectedV760Atom p v ∧
        ¬ ∃ w, S w ∧ u ≤ w ∧ v ≤ w := by
  constructor
  · rintro ⟨p,u,v,h,i,j,c,d,n⟩
    exact ⟨OrderDual.ofDual p,OrderDual.ofDual u,OrderDual.ofDual v,h,i,j,
      (selectedV760Reverse _ _).mpr c,(selectedV760Reverse _ _).mpr d,n⟩
  · rintro ⟨p,u,v,h,i,j,c,d,n⟩
    exact ⟨OrderDual.toDual p,OrderDual.toDual u,OrderDual.toDual v,h,i,j,
      (selectedV760Reverse p u).mp c,(selectedV760Reverse p v).mp d,n⟩

theorem selectedV760MinLeg (S : Arr → Prop) (up : ∀ u v, S u → u ≤ v → S v)
    (x : Arr) (hx : S x) (no : ¬ selectedV760Peak S x) :
    ∃ m, selectedV758Min S m ∧ ∀ y, selectedV759Path S x y → m ≤ y := by
  obtain ⟨m,hm,l,k⟩ := selectedV757Min S x hx
  refine ⟨m,(selectedV758MinIff _ _).mpr ⟨hm,k⟩,?_⟩
  intro y path
  have back : selectedV759Path S x m := Relation.ReflTransGen.single ⟨hx,hm,.inr l⟩
  have forth : selectedV759Path S m x := Relation.ReflTransGen.single ⟨hm,hx,.inl l⟩
  have safe : ¬ selectedV760Peak S m := by
    rintro ⟨p,u,v,h,i,j,c,d,n⟩
    exact no ⟨p,u,v,⟨h.1,Relation.ReflTransGen.trans back h.2⟩,i,j,c,d,n⟩
  obtain ⟨w,hw,i,j⟩ := selectedV760Join S up selectedV757Rank
    (fun a b _ _ => selectedV759Rank a b) m y hm safe (Relation.ReflTransGen.trans forth path)
  exact (k w hw i).trans j
end Native

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV760Anchor (X : E₂) (P : Polygon) :=
  selectedV757Leg D X P (Site.face P) le_rfl

def selectedV760LegCut {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  ∃ s hs, selectedV760Cut (selectedV757Upper D f g P) (selectedV760Anchor D X P)
    (selectedV757Leg D X P s hs)

def selectedV760BranchCut {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  selectedV760Cut (selectedV759Dual (selectedV757Lower D X P))
    (OrderDual.toDual (selectedV757View D f P)) (OrderDual.toDual (selectedV757View D g P))

def selectedV760DownPeak {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  selectedV760Peak (selectedV757Upper D f g P) (selectedV760Anchor D X P)

def selectedV760UpPeak {X Y : E₂} (f : X ⟶ Y) (P : Polygon) : Prop :=
  selectedV760Peak (selectedV759Dual (selectedV757Lower D X P))
    (OrderDual.toDual (selectedV757View D f P))

theorem selectedV760Legs {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV760LegCut D f g P ↔ ∀ s hs, selectedV759Path (selectedV757Upper D f g P)
      (selectedV760Anchor D X P) (selectedV757Leg D X P s hs) := by
  simp only [selectedV760LegCut,not_exists,selectedV760Separate _ (selectedV759Upper D f g P)
    selectedV757Rank (fun a b _ _ => selectedV759Rank a b),not_not]

theorem selectedV760Branches {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV760BranchCut D f g P ↔ ¬ selectedV759Path (selectedV759Dual (selectedV757Lower D X P))
      (OrderDual.toDual (selectedV757View D f P)) (OrderDual.toDual (selectedV757View D g P)) := by
  let S := selectedV757Lower D X P
  let b := selectedV760Anchor D X P
  exact selectedV760Separate (selectedV759Dual S)
    (fun x y => selectedV759Lower D X P (OrderDual.ofDual x) (OrderDual.ofDual y))
    (fun x => selectedV757Rank b - selectedV757Rank (OrderDual.ofDual x))
    (selectedV759Bound S b (fun _ h => h _ le_rfl)) _ _

theorem selectedV760Necessary {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (h : selectedV751Face D f g P) : ¬ selectedV760LegCut D f g P ∧ ¬ selectedV760BranchCut D f g P := by
  obtain ⟨w,hw,k⟩ := (selectedV757Face D f g P).mp h
  constructor
  · apply (selectedV760Legs D f g P).mpr
    intro s hs
    exact selectedV760Walk _ _ _ (selectedV757LegUpper D f g P _ le_rfl)
      (selectedV757LegUpper D f g P s hs) ⟨w,hw,k _ le_rfl,k s hs⟩
  · intro cut
    apply (selectedV760Branches D f g P).mp cut
    exact selectedV760Walk (selectedV759Dual (selectedV757Lower D X P)) _ _
      (selectedV757Branch D f P) (selectedV757Branch D g P) ⟨OrderDual.toDual w,k,hw.1,hw.2⟩

theorem selectedV760Down {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (no : ¬ selectedV760DownPeak D f g P) :
    selectedV751Face D f g P ↔ ¬ selectedV760LegCut D f g P := by
  refine ⟨fun h => (selectedV760Necessary D f g P h).1,fun linked => ?_⟩
  obtain ⟨m,hm,k⟩ := selectedV760MinLeg _ (selectedV759Upper D f g P)
    (selectedV760Anchor D X P) (selectedV757LegUpper D f g P _ le_rfl) no
  exact (selectedV758Face D f g P).mpr ⟨m,hm,fun s hs => k _ ((selectedV760Legs D f g P).mp linked s hs)⟩

theorem selectedV760Up {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (no : ¬ selectedV760UpPeak D f P) :
    selectedV751Face D f g P ↔ ¬ selectedV760BranchCut D f g P := by
  refine ⟨fun h => (selectedV760Necessary D f g P h).2,fun linked => ?_⟩
  let S := selectedV757Lower D X P
  let b := selectedV760Anchor D X P
  have path := not_not.mp (fun h => linked ((selectedV760Branches D f g P).mpr h))
  exact (selectedV757Face D f g P).mpr (by
    obtain ⟨w,hw,i,j⟩ := selectedV760Join (selectedV759Dual S)
      (fun x y => selectedV759Lower D X P (OrderDual.ofDual x) (OrderDual.ofDual y))
      (fun x => selectedV757Rank b - selectedV757Rank (OrderDual.ofDual x))
      (selectedV759Bound S b (fun _ h => h _ le_rfl))
      (OrderDual.toDual (selectedV757View D f P)) (OrderDual.toDual (selectedV757View D g P))
      (selectedV757Branch D f P) no path
    exact ⟨OrderDual.ofDual w,⟨i,j⟩,hw⟩)

def selectedV760Split {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  selectedV760LegCut D f g P ∨ selectedV760BranchCut D f g P

/-- In the connected case, both bad peaks are necessary. The exact missing-leg
test is retained because a bad peak alone need not obstruct a given face. -/
def selectedV760Obstruction {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) : Prop :=
  selectedV760Split D f g P ∨ (¬ selectedV760Split D f g P ∧
    selectedV760DownPeak D f g P ∧ selectedV760UpPeak D f P ∧ selectedV758Failure D f g P)

theorem selectedV760Exact {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ¬ selectedV751Face D f g P ↔ selectedV760Obstruction D f g P := by
  constructor
  · intro n
    by_cases c : selectedV760Split D f g P
    · exact .inl c
    refine .inr ⟨c,?_,?_,(selectedV758Obstruction D f g P).mp n⟩
    · by_contra no
      exact n ((selectedV760Down D f g P no).mpr (fun k => c (.inl k)))
    · by_contra no
      exact n ((selectedV760Up D f g P no).mpr (fun k => c (.inr k)))
  · rintro (c|⟨_,_,_,bad⟩) h
    · have z := selectedV760Necessary D f g P h
      exact c.elim z.1 z.2
    · exact (selectedV758Obstruction D f g P).mpr bad h

theorem selectedV760Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    ¬ selectedV746Lift D f g ↔ ∃ P, selectedV760Obstruction D f g P := by
  rw [selectedV751Descent,not_forall]
  exact exists_congr fun P => selectedV760Exact D f g P

theorem selectedV760Block {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon)
    (bad : selectedV760Obstruction D f g P) (hf : selectedV743Atom A B D f) (hg : selectedV743Atom A B D g) :
    ¬ selectedV746Lift D f g ∧ ¬ (∃ G, Nonempty ((R₂) ⊣ G)) :=
  selectedV758Block D f g P ((selectedV758Obstruction D f g P).mp
    ((selectedV760Exact D f g P).mpr bad)) hf hg

def selectedV760Clear : Prop :=
  ∀ (U V W : E₂) (f : U ⟶ V) (g : U ⟶ W),
    selectedV743Atom A B D f → selectedV743Atom A B D g → ∀ P, ¬ selectedV760Obstruction D f g P

theorem selectedV760Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV760Clear T := by
  constructor
  · intro h T
    obtain ⟨a,b,_⟩ := (selectedV759Adjunction (A := A) (B := B)).mp h T
    exact ⟨a,b,fun _ _ _ f g hf hg P bad => (selectedV760Block T f g P bad hf hg).2 h⟩
  · intro h
    apply (selectedV759Adjunction (A := A) (B := B)).mpr
    intro T
    obtain ⟨a,b,c⟩ := h T
    refine ⟨a,b,?_⟩
    intro U V W f g hf hg _ _ _ P _ _
    apply (selectedV757Exact T f g P).mp
    by_contra n
    exact c U V W f g hf hg P ((selectedV760Exact T f g P).mp n)

#print axioms selectedV760Cut
#print axioms selectedV760Region
#print axioms selectedV760Peak
#print axioms selectedV760Edge
#print axioms selectedV760Walk
#print axioms selectedV760Inside
#print axioms selectedV760Local
#print axioms selectedV760Apart
#print axioms selectedV760Separate
#print axioms selectedV760Join
#print axioms selectedV760Dichotomy
#print axioms selectedV760Atom
#print axioms selectedV760Five
#print axioms selectedV760Reverse
#print axioms selectedV760DownTrace
#print axioms selectedV760UpTrace
#print axioms selectedV760MinLeg
#print axioms selectedV760Anchor
#print axioms selectedV760LegCut
#print axioms selectedV760BranchCut
#print axioms selectedV760DownPeak
#print axioms selectedV760UpPeak
#print axioms selectedV760Legs
#print axioms selectedV760Branches
#print axioms selectedV760Necessary
#print axioms selectedV760Down
#print axioms selectedV760Up
#print axioms selectedV760Split
#print axioms selectedV760Obstruction
#print axioms selectedV760Exact
#print axioms selectedV760Global
#print axioms selectedV760Block
#print axioms selectedV760Clear
#print axioms selectedV760Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV760
