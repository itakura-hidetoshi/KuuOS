import KUOS.Architecture.QiC60InfiniteNerveV7_105

/-! Variable boundaries, invertible cells and recognition from labelled grids.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7106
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

variable {n : Nat} {X Y : Type}
variable {a b : Fin 9}

-- Each frame is a parameter. All original moving boundaries remain in the word.
abbrev SelectedV7106Frame :=
  ∀ t : SelectedV795Tag, Nonempty (SelectedV795At t) → SelectedV795At t × SelectedV795At t × Nat

theorem selectedV7106Available : Nonempty SelectedV7106Frame :=
  ⟨fun _ p => (Classical.choice p,Classical.choice p,1)⟩

def selectedV7106Anchor (ρ : SelectedV7106Frame) (u : SelectedV795Letter) : SelectedV7102Root :=
  let v := ρ u.1 ⟨u.2⟩
  ⟨u.1.1,u.1.2,v.1,v.2.1,v.2.2⟩

theorem selectedV7106Lock (ρ : SelectedV7106Frame) (x y : List SelectedV795Letter)
    (u : selectedV795Hom selectedV795Letters x y) :
    x.map (selectedV7106Anchor ρ) = y.map (selectedV7106Anchor ρ) := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => rfl
    | cons => exact nomatch u.as
  | cons x xs ih =>
    cases y with
    | nil => exact nomatch u.as
    | cons y ys =>
      obtain ⟨i,x⟩ := x
      obtain ⟨j,y⟩ := y
      have e : i = j := by
        by_contra h
        exact selectedV795Mismatch (x := x) (y := y) h u.1
      subst j
      exact congrArg (List.cons (selectedV7106Anchor ρ ⟨i,x⟩)) (ih ys u.2)

structure SelectedV7106Point where
  frame : SelectedV7106Frame
  base : SelectedV795Point

structure SelectedV7106Path (P Q : SelectedV7106Point) where
  same : P.frame = Q.frame
  moving : P.base ⟶ Q.base

theorem selectedV7106PathExt {P Q : SelectedV7106Point} {f g : SelectedV7106Path P Q}
    (e : f.moving = g.moving) : f = g := by
  rcases f with ⟨_,f⟩
  rcases g with ⟨_,g⟩
  change f = g at e
  subst g
  rfl

instance selectedV7106Category : Category.{0} SelectedV7106Point where
  Hom := SelectedV7106Path
  id P := ⟨rfl,𝟙 P.base⟩
  comp f g := ⟨f.same.trans g.same,f.moving ≫ g.moving⟩
  id_comp f := selectedV7106PathExt (Category.id_comp f.moving)
  comp_id f := selectedV7106PathExt (Category.comp_id f.moving)
  assoc f g h := selectedV7106PathExt (Category.assoc f.moving g.moving h.moving)

def selectedV7106Each (P Q : SelectedV7106Point) : SelectedV691Strict (P ⟶ Q) where
  hom f g := SelectedV7103Block f.moving g.moving
  unit f := (selectedV795Each selectedV795Letters P.base Q.base).unit f.moving
  comp f g h := (selectedV795Each selectedV795Letters P.base Q.base).comp f.moving g.moving h.moving
  leftUnit f g := (selectedV795Each selectedV795Letters P.base Q.base).leftUnit f.moving g.moving
  rightUnit f g := (selectedV795Each selectedV795Letters P.base Q.base).rightUnit f.moving g.moving
  assoc f g h i := (selectedV795Each selectedV795Letters P.base Q.base).assoc f.moving g.moving h.moving i.moving

def selectedV7106Outer {P Q R : SelectedV7106Point} (f f' : P ⟶ Q) (g g' : Q ⟶ R) :
    ((selectedV7106Each P Q).hom f f' × (selectedV7106Each Q R).hom g g') ⥤
      (selectedV7106Each P R).hom (f ≫ g) (f' ≫ g') :=
  selectedV795Outer selectedV795Letters f.moving f'.moving g.moving g'.moving

theorem selectedV7106Strict :
    selectedV794Laws selectedV7106Each (@selectedV7106Outer) selectedV794Exact := by
  obtain ⟨a,b,c,d,e⟩ := selectedV795Global.1
  exact ⟨fun _ _ _ f g => a _ _ _ f.moving g.moving,
    fun _ _ f g => b _ _ f.moving g.moving,fun _ _ f g => c _ _ f.moving g.moving,
    fun _ _ _ _ f g u v w z => d _ _ _ _ f.moving g.moving u.moving v.moving w.moving z.moving,
    fun _ _ _ f g h u v w => e _ _ _ f.moving g.moving h.moving u.moving v.moving w.moving⟩

section Root
variable {P Q R : SelectedV7106Point}
def selectedV7106Roots (f : P ⟶ Q) := f.moving.val.map (selectedV7106Anchor P.frame)

theorem selectedV7106Same (f g : P ⟶ Q) (u : (selectedV7106Each P Q).hom f g) :
    selectedV7106Roots f = selectedV7106Roots g :=
  selectedV7106Lock P.frame f.moving.val g.moving.val u

theorem selectedV7106Join (f : P ⟶ Q) (g : Q ⟶ R) :
    selectedV7106Roots (f ≫ g) = selectedV7106Roots f ++ selectedV7106Roots g := by
  change (f.moving.val ++ g.moving.val).map (selectedV7106Anchor P.frame) =
    f.moving.val.map (selectedV7106Anchor P.frame) ++ g.moving.val.map (selectedV7106Anchor Q.frame)
  rw [List.map_append,f.same]
end Root

section Embedding
variable (ρ : SelectedV7106Frame) {P Q R : SelectedV795Point}
def selectedV7106Functor : SelectedV795Point ⥤ SelectedV7106Point where
  obj A := ⟨ρ,A⟩
  map f := ⟨rfl,f⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV7106Faithful (P Q : SelectedV795Point) :
    Function.Bijective (fun f : P ⟶ Q => (selectedV7106Functor ρ).map f) :=
  ⟨fun _ _ h => congrArg SelectedV7106Path.moving h,fun g => ⟨g.moving,rfl⟩⟩

local notation "J₆" => selectedV7106Functor ρ
def selectedV7106Local (f g : P ⟶ Q) :
    SelectedV7103Block f g ⥤
      (selectedV7106Each ((J₆).obj P) ((J₆).obj Q)).hom ((J₆).map f) ((J₆).map g) :=
  𝟭 _

theorem selectedV7106LocalExact (f g : P ⟶ Q) :
    Function.Bijective (selectedV7106Local ρ f g).obj ∧
    ∀ u v : SelectedV7103Block f g, Function.Bijective
      (fun z : u ⟶ v => (selectedV7106Local ρ f g).map z) :=
  ⟨Function.bijective_id,fun _ _ => Function.bijective_id⟩

theorem selectedV7106Unit (f : P ⟶ Q) :
    (selectedV7106Local ρ f f).obj ((selectedV795Each selectedV795Letters P Q).unit f) =
      (selectedV7106Each ((J₆).obj P) ((J₆).obj Q)).unit ((J₆).map f) := rfl

theorem selectedV7106Vertical (f g h : P ⟶ Q) :
    (selectedV795Each selectedV795Letters P Q).comp f g h ⋙ selectedV7106Local ρ f h =
    selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ selectedV7106Local ρ f g)
      (CategoryTheory.Prod.snd _ _ ⋙ selectedV7106Local ρ g h) ⋙
      (selectedV7106Each ((J₆).obj P) ((J₆).obj Q)).comp ((J₆).map f) ((J₆).map g) ((J₆).map h) := rfl

theorem selectedV7106Horizontal (f g : P ⟶ Q) (u v : Q ⟶ R) :
    selectedV795Outer selectedV795Letters f g u v ⋙ selectedV7106Local ρ (f ≫ u) (g ≫ v) =
    selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ selectedV7106Local ρ f g)
      (CategoryTheory.Prod.snd _ _ ⋙ selectedV7106Local ρ u v) ⋙
      selectedV7106Outer ((J₆).map f) ((J₆).map g) ((J₆).map u) ((J₆).map v) := rfl
end Embedding


def SelectedV7106Inv (f : Bool → X → X) (m : X → X → X) (x : X) :=
  ∃ y, f true x = f false y ∧ f true y = f false x ∧
    m x y = f false x ∧ m y x = f true x

theorem selectedV7106Normalize (f : Bool → X → X) (m u : X → X → X)
    (h : ∀ x y, f true x = f false y → m x y = u x y) (x : X) :
    SelectedV7106Inv f m x ↔ SelectedV7106Inv f u x := by
  constructor
  · rintro ⟨y,p,q,r,s⟩
    exact ⟨y,p,q,(h x y p).symm.trans r,(h y x q).symm.trans s⟩
  · rintro ⟨y,p,q,r,s⟩
    exact ⟨y,p,q,(h x y p).trans r,(h y x q).trans s⟩

theorem selectedV7106List (f : Bool → X → X) (m : X → X → X) (l : List X) :
    SelectedV7106Inv (fun b => List.map (f b)) (List.zipWith m) l ↔
      ∀ x ∈ l, SelectedV7106Inv f m x := by
  induction l with
  | nil => exact ⟨fun _ _ h => (nomatch h),fun _ => ⟨[],rfl,rfl,rfl,rfl⟩⟩
  | cons x xs ih =>
    constructor
    · rintro ⟨y,p,q,r,s⟩
      cases y with
      | nil => contradiction
      | cons y ys =>
        obtain ⟨a,b⟩ := List.cons.inj p
        obtain ⟨c,d⟩ := List.cons.inj q
        obtain ⟨e,g⟩ := List.cons.inj r
        obtain ⟨j,k⟩ := List.cons.inj s
        intro z w
        rcases List.mem_cons.mp w with rfl | v
        · exact ⟨y,a,c,e,j⟩
        · exact ih.mp ⟨ys,b,d,g,k⟩ z v
    · intro h
      obtain ⟨y,a,c,e,j⟩ := h x List.mem_cons_self
      obtain ⟨ys,b,d,g,k⟩ := ih.mpr (fun z v => h z (List.mem_cons_of_mem _ v))
      exact ⟨y::ys,congrArg₂ List.cons a b,congrArg₂ List.cons c d,
        congrArg₂ List.cons e g,congrArg₂ List.cons j k⟩

theorem selectedV7106Arrow (C : Cat.{0,0}) (x : SelectedV7101Arrow C) :
    SelectedV7106Inv ((selectedV7101Base C).face 0) selectedV7101Comp x ↔ IsIso x.hom := by
  obtain ⟨a,b,f⟩ := x
  change _ ↔ IsIso f
  constructor
  · rintro ⟨⟨c,d,g⟩,p,q,r,s⟩
    have u : b = c := congrArg SelectedV7101Arrow.src p
    have v : d = a := congrArg SelectedV7101Arrow.src q
    subst c
    subst d
    rw [selectedV7101CompEq] at r s
    exact ⟨⟨g,eq_of_heq (SelectedV7101Arrow.mk.inj r).2.2,
      eq_of_heq (SelectedV7101Arrow.mk.inj s).2.2⟩⟩
  · intro h
    letI := h
    refine ⟨⟨b,a,inv f⟩,rfl,rfl,?_,?_⟩
    · rw [selectedV7101CompEq,IsIso.hom_inv_id]
      rfl
    · rw [selectedV7101CompEq,IsIso.inv_hom_id]
      rfl

def SelectedV7106Shape (C : Cat.{0,0}) : (d : Nat) → Fin (d+1) → SelectedV7101Cell C d → Prop
  | 0,_,x => IsIso (x : SelectedV7101Arrow C).hom
  | d+1,i,x => Fin.cases (motive := fun _ => Prop) (x = ([] : List (SelectedV7101Cell C d)))
      (fun j => ∀ u : SelectedV7101Cell C d, List.Mem u x → SelectedV7106Shape C d j u) i

theorem selectedV7106Raw (C : Cat.{0,0}) (d : Nat) (i : Fin (d+1)) (x : SelectedV7101Cell C d) :
    SelectedV7106Inv ((selectedV7101Raw C d).face i) ((selectedV7101Raw C d).mul i) x ↔
      SelectedV7106Shape C d i x := by
  induction d with
  | zero =>
    have e : i = 0 := by omega
    subst i
    exact selectedV7106Arrow C x
  | succ d ih =>
    cases i using Fin.cases with
    | zero =>
      change SelectedV7106Inv (X := List (SelectedV7101Cell C d)) (fun _ _ => []) (fun a b => a ++ b) x ↔ x = ([] : List (SelectedV7101Cell C d))
      constructor
      · rintro ⟨y,_,_,p,_⟩
        exact (List.append_eq_nil_iff.mp p).1
      · rintro rfl
        exact ⟨[],rfl,rfl,rfl,rfl⟩
    | succ j =>
      exact (selectedV7106List ((selectedV7101Raw C d).face j) ((selectedV7101Raw C d).mul j) x).trans
        (forall_congr' fun z => forall_congr' fun _ => ih j z)

def SelectedV7106Criterion (r : SelectedV7102Root) (i : Nat) (x : SelectedV7102Fiber r) :=
  ∀ p : i < r.depth + 1, SelectedV7106Shape (selectedV7101Global r.left r.right) r.depth ⟨i,p⟩ x

theorem selectedV7106Fiber (r : SelectedV7102Root) (i : Nat) (x : SelectedV7102Fiber r) :
    SelectedV7105Iso (selectedV7102Local r) i x ↔ SelectedV7106Criterion r i x := by
  let C := selectedV7101Global r.left r.right
  let D := selectedV7101Raw C r.depth
  by_cases p : i < r.depth+1
  · let j : Fin (r.depth+1) := ⟨i,p⟩
    change SelectedV7106Inv ((selectedV7102Pad (selectedV7101Norm D)).face i)
      ((selectedV7102Pad (selectedV7101Norm D)).mul i) x ↔ _
    simp only [selectedV7102Pad,dif_pos p]
    exact (selectedV7106Normalize (D.face j) _ (D.mul j) (selectedV7101On D j) x).trans
      ((selectedV7106Raw C r.depth j x).trans ⟨fun h _ => h,fun h => h p⟩)
  · refine ⟨fun _ q => False.elim (p q),fun _ => ?_⟩
    unfold SelectedV7105Iso SelectedV7104Match
    refine ⟨x,?_⟩
    simp only [selectedV7102Local,selectedV7102Pad,dif_neg p,eq_self,and_self]

theorem selectedV7106Sum (i : Nat) (z : Σ r, SelectedV7102Fiber r) :
    SelectedV7105Iso (selectedV7102Sum selectedV7102Local) i z ↔
      SelectedV7106Criterion z.1 i z.2 := by
  obtain ⟨r,x⟩ := z
  refine Iff.trans ?_ (selectedV7106Fiber r i x)
  constructor
  · rintro ⟨⟨s,y⟩,a,b,c,d⟩
    have e : r = s := congrArg Sigma.fst a
    subst s
    rw [selectedV7102Same] at c d
    exact ⟨y,selectedV7102Inj r a,selectedV7102Inj r b,selectedV7102Inj r c,selectedV7102Inj r d⟩
  · rintro ⟨y,a,b,c,d⟩
    let f : SelectedV7102Fiber r → Σ r, SelectedV7102Fiber r := Sigma.mk r
    refine ⟨⟨r,y⟩,congrArg f a,congrArg f b,?_,?_⟩
    · rw [selectedV7102Same]
      exact congrArg f c
    · rw [selectedV7102Same]
      exact congrArg f d

theorem selectedV7106Word (i : Nat) (x : SelectedV7102Word) :
    SelectedV7105Iso selectedV7102Omega (i+1) x ↔ ∀ z ∈ x, SelectedV7106Criterion z.1 i z.2 := by
  let D := selectedV7102Sum selectedV7102Local
  refine (selectedV7106Normalize (selectedV7102Omega.face (i+1)) (selectedV7102Omega.mul (i+1))
    (List.zipWith (D.mul i)) (fun _ _ p => if_pos p) x).trans ?_
  exact (selectedV7106List (D.face i) (D.mul i) x).trans
    (forall_congr' fun z => forall_congr' fun _ => selectedV7106Sum i z)

theorem selectedV7106Iso (i : Nat) (x : SelectedV7103Cell) :
    SelectedV7105Iso selectedV7103Omega (i+1) x ↔
      ∀ z ∈ x.word, SelectedV7106Criterion z.1 i z.2 := by
  refine Iff.trans ?_ (selectedV7106Word i x.word)
  constructor
  · rintro ⟨y,p,q,u,v⟩
    exact ⟨y.word,congrArg SelectedV7103Cell.word p,congrArg SelectedV7103Cell.word q,
      (selectedV7103Words.mul _ x y p).symm.trans (congrArg SelectedV7103Cell.word u),
      (selectedV7103Words.mul _ y x q).symm.trans (congrArg SelectedV7103Cell.word v)⟩
  · rintro ⟨y,p,q,u,v⟩
    have e := (selectedV7102Roots i false y).symm.trans
      ((congrArg (List.map Sigma.fst) (Eq.symm p)).trans (selectedV7102Roots i true x.word))
    let w : SelectedV7103Cell := ⟨x.ends,y,selectedV7103Chain e x.chain⟩
    have a : selectedV7103Face (i+1) true x = selectedV7103Face (i+1) false w :=
      selectedV7103Ext rfl p
    have b : selectedV7103Face (i+1) true w = selectedV7103Face (i+1) false x :=
      selectedV7103Ext rfl q
    refine ⟨w,a,b,?_,?_⟩
    · rw [selectedV7103On _ _ _ a]
      exact selectedV7103Ext rfl u
    · rw [selectedV7103On _ _ _ b]
      exact selectedV7103Ext rfl v

theorem selectedV7106Complete (i : Nat) :
    Function.Bijective (selectedV7105Degenerate selectedV7103Omega selectedV7103Global (i+1)) ↔
    ∀ x : SelectedV7103Cell, (∀ z ∈ x.word, SelectedV7106Criterion z.1 i z.2) →
      selectedV7103Face (i+1) false x = x := by
  rw [selectedV7105Complete]
  exact forall_congr' fun x => imp_congr (selectedV7106Iso i x) Iff.rfl

section Recognition
variable (A : ∀ n, (SelectedV7104Box n → X) → Prop)

def selectedV7106Pick (x : X) (p : X → Prop) : X := by
  classical
  exact if h : ∃ z, p z then Classical.choose h else x

def SelectedV7106Edge (i : Nat) (c : Bool) (x y : X) :=
  ∃ f, SelectedV7105Test A i f ∧ f selectedV7104Whole = x ∧
    f (if c then ⟨1,1,le_rfl⟩ else ⟨0,0,le_rfl⟩) = y

def SelectedV7106Triangle (i : Nat) (x y z : X) :=
  ∃ f, SelectedV7105Test A i f ∧ f selectedV7104Whole = x ∧
    f ⟨1,2,by decide⟩ = y ∧ f ⟨0,2,by decide⟩ = z

def selectedV7106ReadOps : SelectedV7102Ops X where
  face i c x := selectedV7106Pick x (SelectedV7106Edge A i c x)
  mul i x y := selectedV7106Pick x (SelectedV7106Triangle A i x y)

variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D) (p : SelectedV7105Presents D A)
include h p in
theorem selectedV7106EdgeIff (i : Nat) (c : Bool) (x y : X) :
    SelectedV7106Edge A i c x y ↔ D.face i c x = y := by
  have t := ((selectedV7105Image D h A).mp p).2 i
  constructor
  · rintro ⟨f,w,rfl,rfl⟩
    cases c
    · exact ((t f).mp w).src 0 1 (by decide)
    · exact ((t f).mp w).tgt 0 1 (by decide)
  · rintro rfl
    refine ⟨_,(t _).mpr (selectedV7104Tiny D h i x),rfl,?_⟩
    cases c <;> rfl

include h p in
theorem selectedV7106TriangleIff (i : Nat) (x y z : X) :
    SelectedV7106Triangle A i x y z ↔ SelectedV7104Match D i x y ∧ D.mul i x y = z := by
  have t := ((selectedV7105Image D h A).mp p).2 i
  constructor
  · rintro ⟨f,w,rfl,rfl,rfl⟩
    have l := (t f).mp w
    exact ⟨(l.tgt 0 1 (by decide)).trans (l.src 1 2 (by decide)).symm,
      l.comp 0 1 2 (by decide) (by decide)⟩
  · rintro ⟨k,rfl⟩
    exact ⟨_,(t _).mpr (selectedV7104TwoLine D h i x y k),rfl,rfl,rfl⟩

include h p in
theorem selectedV7106Recover : selectedV7106ReadOps A = D := by
  have a : (selectedV7106ReadOps A).face = D.face := by
    funext i c x
    have e : ∃ y, SelectedV7106Edge A i c x y :=
      ⟨_,(selectedV7106EdgeIff A D h p i c x _).mpr rfl⟩
    change selectedV7106Pick _ _ = _
    rw [selectedV7106Pick,dif_pos e]
    exact ((selectedV7106EdgeIff A D h p i c x _).mp (Classical.choose_spec e)).symm
  have b : (selectedV7106ReadOps A).mul = D.mul := by
    funext i x y
    change selectedV7106Pick x (SelectedV7106Triangle A i x y) = _
    by_cases k : SelectedV7104Match D i x y
    · have e : ∃ z, SelectedV7106Triangle A i x y z :=
        ⟨_,(selectedV7106TriangleIff A D h p i x y _).mpr ⟨k,rfl⟩⟩
      rw [selectedV7106Pick,dif_pos e]
      exact ((selectedV7106TriangleIff A D h p i x y _).mp (Classical.choose_spec e)).2.symm
    · have e : ¬ ∃ z, SelectedV7106Triangle A i x y z :=
        fun ⟨z,w⟩ => k ((selectedV7106TriangleIff A D h p i x y z).mp w).1
      rw [selectedV7106Pick,dif_neg e]
      exact ((h.laws (i+1)).off (Fin.last i) x y k).symm
  exact congrArg₂ SelectedV7102Ops.mk a b

def SelectedV7106Recognized :=
  SelectedV7102Strict (selectedV7106ReadOps A) ∧ SelectedV7105Local A ∧
    ∀ i f, SelectedV7105Test A i f ↔ SelectedV7104Line (selectedV7106ReadOps A) i f

theorem selectedV7106Image :
    (∃! E : SelectedV7102Ops X, SelectedV7102Strict E ∧ SelectedV7105Presents E A) ↔
      SelectedV7106Recognized A := by
  constructor
  · rintro ⟨E,⟨u,v⟩,_⟩
    unfold SelectedV7106Recognized
    rw [selectedV7106Recover A E u v]
    exact ⟨u,(selectedV7105Image E u A).mp v⟩
  · rintro ⟨u,v⟩
    exact ⟨_,⟨u,(selectedV7105Image _ u A).mpr v⟩,
      fun E w => (selectedV7106Recover A E w.1 w.2).symm⟩

theorem selectedV7106Globular (u : SelectedV7106Recognized A) (i j : Nat) (e : i < j)
    (c d : Bool) (x y z : X) (v : SelectedV7106Edge A i c x y) (w : SelectedV7106Edge A j d x z) :
    SelectedV7106Edge A i c z y ∧ SelectedV7106Edge A j d y y := by
  have t := selectedV7106EdgeIff A _ u.1 ((selectedV7105Image _ u.1 A).mpr u.2)
  rw [t] at v w
  subst y
  subst z
  rw [t,t]
  exact selectedV7105Globular _ u.1 i j e c d x
end Recognition

section Transfer
variable (T : ∀ i, SelectedV7103Object i → SelectedV7103Object i → Type)
variable (η : ∀ i x y, SelectedV7105Tile i x y → T i x y)

def SelectedV7106Exact :=
  ∀ i x y, Function.Bijective (η i x y)

theorem selectedV7106Retract :
    SelectedV7106Exact T η ↔ ∃ decode : ∀ i x y, T i x y → SelectedV7105Tile i x y,
      (∀ i x y, Function.LeftInverse (decode i x y) (η i x y)) ∧
      (∀ i x y, Function.RightInverse (decode i x y) (η i x y)) := by
  constructor
  · intro k
    let E := fun i x y => Equiv.ofBijective (η i x y) (k i x y)
    exact ⟨fun i x y => (E i x y).symm,fun i x y => (E i x y).left_inv,
      fun i x y => (E i x y).right_inv⟩
  · rintro ⟨f,p,q⟩ i x y
    exact ⟨(p i x y).injective,(q i x y).surjective⟩

theorem selectedV7106Five (k : SelectedV7106Exact T η)
    (A B : SelectedV688Vertex a b) (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ T 2 x y) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7105Five A B U V
  exact ⟨x,y,⟨e.trans (Equiv.ofBijective _ (k 2 x y))⟩⟩

theorem selectedV7106NoFill (k : ∀ i x y, T i x y → Nonempty (SelectedV7105Tile i x y))
    (A : SelectedV688Vertex a b) :
    ∃ x y, (¬ Nonempty (T 2 x y)) ∧ ¬ Nonempty (T 2 y x) := by
  obtain ⟨x,y,p,q⟩ := selectedV7105NoFill A
  exact ⟨x,y,fun ⟨f⟩ => p (k _ _ _ f),fun ⟨f⟩ => q (k _ _ _ f)⟩

include η in
theorem selectedV7106Directed (k : ∀ i x y, T i x y → Nonempty (SelectedV7105Tile i x y))
    (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y, Nonempty (T (d+1) x y) ∧ ¬ Nonempty (T (d+1) y x) := by
  obtain ⟨x,y,⟨f⟩,q⟩ := selectedV7105Directed A d
  exact ⟨x,y,⟨η _ _ _ f⟩,fun ⟨g⟩ => q (k _ _ _ g)⟩
end Transfer

section Completion
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable (E : SelectedV7102Ops Y) (k : SelectedV7102Strict E)
variable (T : SelectedV7105Natural D E)
include h in
theorem selectedV7106MapIso (i : Nat) (x : X) (v : SelectedV7105Iso D i x) :
    SelectedV7105Iso E i (selectedV7105Underlying D E T x) := by
  let F := selectedV7105Underlying D E T
  have p := selectedV7105Recover D h E T
  obtain ⟨y,a,b,u,w⟩ := v
  exact ⟨F y,(p.face i true x).symm.trans ((congrArg F a).trans (p.face i false y)),
    (p.face i true y).symm.trans ((congrArg F b).trans (p.face i false x)),
    (p.mul i x y a).symm.trans ((congrArg F u).trans (p.face i false x)),
    (p.mul i y x b).symm.trans ((congrArg F w).trans (p.face i true x))⟩

include h in
theorem selectedV7106Obstruction (i : Nat) (c : Function.Bijective (selectedV7105Degenerate E k i))
    (inj : Function.Injective (selectedV7105Underlying D E T)) :
    Function.Bijective (selectedV7105Degenerate D h i) := by
  apply (selectedV7105Complete D h i).mpr
  intro x v
  apply inj
  exact ((selectedV7105Recover D h E T).face i false x).trans
    ((selectedV7105Complete E k i).mp c _ (selectedV7106MapIso D h E T i x v))

include h in
theorem selectedV7106Inverse (b : Function.Bijective (selectedV7105Underlying D E T)) :
    ∃ U : SelectedV7105Natural E D,
      Function.LeftInverse (selectedV7105Underlying E D U) (selectedV7105Underlying D E T) ∧
      Function.RightInverse (selectedV7105Underlying E D U) (selectedV7105Underlying D E T) := by
  let F := Equiv.ofBijective _ b
  have p := selectedV7105Recover D h E T
  have a (i : Nat) (c : Bool) (y : Y) : F.symm (E.face i c y) = D.face i c (F.symm y) := by
    apply F.injective
    rw [F.apply_symm_apply]
    exact ((p.face i c (F.symm y)).trans (congrArg (E.face i c) (F.apply_symm_apply y))).symm
  have q : SelectedV7102Map E D F.symm := by
    refine ⟨a,?_⟩
    intro i x y e
    have w := (a i true x).symm.trans ((congrArg F.symm e).trans (a i false y))
    apply F.injective
    rw [F.apply_symm_apply]
    exact ((p.mul i _ _ w).trans
      (congrArg₂ (E.mul i) (F.apply_symm_apply x) (F.apply_symm_apply y))).symm
  exact ⟨selectedV7105Act E D F.symm q,F.left_inv,F.right_inv⟩
end Completion

#print axioms SelectedV7106Frame
#print axioms selectedV7106Available
#print axioms selectedV7106Anchor
#print axioms selectedV7106Lock
#print axioms SelectedV7106Point
#print axioms SelectedV7106Path
#print axioms selectedV7106PathExt
#print axioms selectedV7106Category
#print axioms selectedV7106Each
#print axioms selectedV7106Outer
#print axioms selectedV7106Strict
#print axioms selectedV7106Roots
#print axioms selectedV7106Same
#print axioms selectedV7106Join
#print axioms selectedV7106Functor
#print axioms selectedV7106Faithful
#print axioms selectedV7106Local
#print axioms selectedV7106LocalExact
#print axioms selectedV7106Unit
#print axioms selectedV7106Vertical
#print axioms selectedV7106Horizontal
#print axioms SelectedV7106Inv
#print axioms selectedV7106Normalize
#print axioms selectedV7106List
#print axioms selectedV7106Arrow
#print axioms SelectedV7106Shape
#print axioms selectedV7106Raw
#print axioms SelectedV7106Criterion
#print axioms selectedV7106Fiber
#print axioms selectedV7106Sum
#print axioms selectedV7106Word
#print axioms selectedV7106Iso
#print axioms selectedV7106Complete
#print axioms selectedV7106Pick
#print axioms SelectedV7106Edge
#print axioms SelectedV7106Triangle
#print axioms selectedV7106ReadOps
#print axioms selectedV7106EdgeIff
#print axioms selectedV7106TriangleIff
#print axioms selectedV7106Recover
#print axioms SelectedV7106Recognized
#print axioms selectedV7106Image
#print axioms selectedV7106Globular
#print axioms SelectedV7106Exact
#print axioms selectedV7106Retract
#print axioms selectedV7106Five
#print axioms selectedV7106NoFill
#print axioms selectedV7106Directed
#print axioms selectedV7106MapIso
#print axioms selectedV7106Obstruction
#print axioms selectedV7106Inverse
end
end KUOS.Architecture.QiC60SharedEdgeV7106
