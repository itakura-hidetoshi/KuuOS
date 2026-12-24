import KUOS.Architecture.QiC60BracketingRigidityV7_99

/-! Fixed-word histories, exact refinements, free external comparisons,
iterated descent and transport of strict globular operations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7100
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV797
open KUOS.Architecture.QiC60SharedEdgeV798
open KUOS.Architecture.QiC60SharedEdgeV799
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section History
variable {a b : Fin 9}
local notation "L₁" => SelectedV799Letter a b
local notation "T₁" => SelectedV799Tree (SelectedV799Letter a b)
local notation "H₁" => selectedV688GlobalH

def selectedV7100Signature (A B : SelectedV688Vertex a b) (X : H₁ A B)
    (q : SelectedV623Flag) (g : SelectedV658Generator) :=
  selectedV799Charge _ _ (selectedV685Square (X q) g)

structure SelectedV7100History (A B : SelectedV688Vertex a b) (xs : List L₁) where
  tree : T₁
  val : H₁ A B
  eval : SelectedV799Eval tree ⟨A,B,val⟩
  word : selectedV799List tree = xs

variable {A B : SelectedV688Vertex a b} {xs : List (SelectedV799Letter a b)}
local notation "C₁" => SelectedV7100History A B xs

instance selectedV7100Cat : Category.{0} (SelectedV7100History A B xs) where
  Hom X Y := X.val ⟶ Y.val
  id X := 𝟙 X.val
  comp f g := f ≫ g
  id_comp f := Category.id_comp f
  comp_id f := Category.comp_id f
  assoc f g h := Category.assoc f g h

theorem selectedV7100Detect {X Y : H₁ A B} (u : X ⟶ Y) :
    selectedV7100Signature A B X = selectedV7100Signature A B Y :=
  funext fun q => funext fun g => selectedV799Invariant (u q) g

theorem selectedV7100Separate {t u : T₁} {X Y : H₁ A B}
    (p : SelectedV799Eval t ⟨A,B,X⟩) (r : SelectedV799Eval u ⟨A,B,Y⟩)
    (h : selectedV799List t = selectedV799List u) (w : selectedV7100Signature A B X = selectedV7100Signature A B Y) : t = u := by
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨g⟩ : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  refine (selectedV799Prefix (selectedV799At q g) t u [] [] (by rw [h]) ?_).1
  rw [selectedV799Decode q g p,selectedV799Decode q g r]
  cases p with
  | tip =>
    cases r with
    | tip =>
      exact congrArg (selectedV799At q g) (List.cons.inj h).1
    | @fork l m _ _ _ _ _ _ _ =>
      have v := congrArg List.length h
      simp only [selectedV799List,List.length_append,List.length_cons,List.length_nil] at v
      have i := selectedV799Long l
      have j := selectedV799Long m
      omega
  | @fork l m _ _ _ x y _ _ =>
    cases r with
    | tip =>
      have v := congrArg List.length h
      simp only [selectedV799List,List.length_append,List.length_cons,List.length_nil] at v
      have i := selectedV799Long l
      have j := selectedV799Long m
      omega
    | @fork _ _ _ _ _ z v _ _ =>
      have k := congrFun (congrFun w q) g
      have m := congrFun (congrFun w q) (selectedV685Reverse g)
      unfold selectedV7100Signature selectedV687GlobalPaste at k m
      rw [selectedV799Root,selectedV799Root] at k m
      have i := (Nat.pair_eq_pair.mp (Nat.succ.inj k)).1
      have j : selectedV799Code ((y q).raw g.1) = selectedV799Code ((v q).raw g.1) :=
        (Nat.pair_eq_pair.mp (Nat.succ.inj m)).2
      simp only [selectedV799At,selectedV687GlobalPaste,selectedV687Paste,selectedV799Code,i,j]


theorem selectedV7100Ext (X Y : C₁) (e : X.tree = Y.tree) : X = Y := by
  rcases X with ⟨t,x,p,h⟩
  rcases Y with ⟨u,y,r,k⟩
  change t = u at e
  subst u
  have w := Option.some.inj ((selectedV799Sound p).symm.trans (selectedV799Sound r))
  have z : x = y := eq_of_heq (Sigma.mk.inj (eq_of_heq (Sigma.mk.inj w).2)).2
  subst y
  rfl

theorem selectedV7100Rigid (X Y : C₁) :
    Nonempty (X ⟶ Y) ↔ X = Y := by
  constructor
  · intro h
    exact selectedV7100Ext X Y ((selectedV799Classification X.eval Y.eval
      (X.word.trans Y.word.symm)).mp h)
  · rintro rfl
    exact ⟨𝟙 _⟩

theorem selectedV7100Thin (X Y : C₁) (u v : X ⟶ Y) : u = v := by
  obtain rfl := (selectedV7100Rigid X Y).mp ⟨u⟩
  let J := selectedV688GlobalSingle A B
  let K := selectedV722Comparison A B
  apply (selectedV688SingleHomEquiv H₁ (PUnit.unit : A ⟶ B) X.val X.val).injective
  change J.map u = J.map v
  apply ((selectedV723Full A B).homEquiv (X := J.obj X.val) (Y := J.obj X.val)).injective
  change K.map (J.map u) = K.map (J.map v)
  exact (selectedV723End A B _).trans (selectedV723End A B _).symm

theorem selectedV7100Spans (X Y : C₁) :
    (∃ Z : H₁ A B, Nonempty (X.val ⟶ Z) ∧ Nonempty (Y.val ⟶ Z)) ↔ X = Y := by
  constructor
  · rintro ⟨_,⟨u⟩,⟨v⟩⟩
    exact selectedV7100Ext X Y (selectedV7100Separate X.eval Y.eval (X.word.trans Y.word.symm)
      ((selectedV7100Detect u).trans (selectedV7100Detect v).symm))
  · rintro rfl
    exact ⟨X.val,⟨𝟙 _⟩,⟨𝟙 _⟩⟩

theorem selectedV7100Cones (X Y : C₁) :
    (∃ Z : H₁ A B, Nonempty (Z ⟶ X.val) ∧ Nonempty (Z ⟶ Y.val)) ↔ X = Y := by
  constructor
  · rintro ⟨_,⟨u⟩,⟨v⟩⟩
    exact selectedV7100Ext X Y (selectedV7100Separate X.eval Y.eval (X.word.trans Y.word.symm)
      ((selectedV7100Detect u).symm.trans (selectedV7100Detect v)))
  · rintro rfl
    exact ⟨X.val,⟨𝟙 _⟩,⟨𝟙 _⟩⟩

inductive SelectedV7100Refines : T₁ → T₁ → Prop where
  | tip {x : L₁} {r : T₁} : SelectedV799Eval r x → SelectedV7100Refines (.tip x) r
  | fork {x y u v : T₁} : SelectedV7100Refines x u → SelectedV7100Refines y v →
      SelectedV7100Refines (.fork x y) (.fork u v)

theorem selectedV7100Refl (t : T₁) : SelectedV7100Refines t t := by
  induction t with
  | tip x => exact .tip (.tip x)
  | fork _ _ ih jh => exact .fork ih jh

theorem selectedV7100Substitute {t r : T₁} {x : L₁} (p : SelectedV799Eval t x)
    (h : SelectedV7100Refines t r) : SelectedV799Eval r x := by
  induction p generalizing r with
  | tip => cases h with | tip e => exact e
  | fork _ _ ih jh => cases h with | fork i j => exact .fork (ih i) (jh j)

theorem selectedV7100Trans {t r s : T₁} (p : SelectedV7100Refines t r)
    (h : SelectedV7100Refines r s) : SelectedV7100Refines t s := by
  induction p generalizing s with
  | tip e => exact .tip (selectedV7100Substitute e h)
  | fork _ _ ih jh => cases h with | fork i j => exact .fork (ih i) (jh j)

theorem selectedV7100Common (X Y : C₁) :
    (∃ r, SelectedV7100Refines X.tree r ∧ SelectedV7100Refines Y.tree r) ↔ X = Y := by
  constructor
  · rintro ⟨r,i,j⟩
    have w := Option.some.inj ((selectedV799Sound (selectedV7100Substitute X.eval i)).symm.trans
      (selectedV799Sound (selectedV7100Substitute Y.eval j)))
    have z : X.val = Y.val := eq_of_heq (Sigma.mk.inj (eq_of_heq (Sigma.mk.inj w).2)).2
    have f : X.val ⟶ Y.val := eqToHom z
    exact (selectedV7100Rigid X Y).mp ⟨f⟩
  · rintro rfl
    exact ⟨X.tree,selectedV7100Refl _,selectedV7100Refl _⟩

def selectedV7100Eval (A B : SelectedV688Vertex a b) (xs : List L₁) :
    SelectedV7100History A B xs ⥤ H₁ A B where
  obj X := X.val
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7100Path (A B : SelectedV688Vertex a b) (xs : List L₁) :=
  selectedV7100Eval A B xs ⋙ selectedV688GlobalSingle A B

def selectedV7100Block (A B : SelectedV688Vertex a b) (xs : List L₁) :
    SelectedV7100History A B xs ⥤ (selectedV795Each selectedV795Letters ⟨a⟩ ⟨b⟩).hom
      (selectedV795Single A) (selectedV795Single B) := by
  rw [selectedV795Recover]
  exact selectedV7100Path A B xs ⋙ CategoryTheory.Prod.sectL _ (⟨PUnit.unit⟩ : Discrete PUnit)

theorem selectedV7100Faithful (X Y : C₁) :
    Function.Bijective (fun f : X ⟶ Y => (selectedV7100Path A B xs).map f) :=
  (selectedV688SingleHomEquiv H₁ (PUnit.unit : A ⟶ B) X.val Y.val).bijective

theorem selectedV7100Higher {J : Type} [Category.{0} J] (F G : J ⥤ C₁)
    (u : F ⟶ G) :
    (∀ i, F.obj i = G.obj i) ∧
    ∀ i s, (selectedV706Project A B s).map
      ((Functor.whiskerRight u (selectedV7100Path A B xs)).app i) =
        (selectedV706Project A B s).map ((selectedV688GlobalSingle A B).map (u.app i)) :=
  ⟨fun i => (selectedV7100Rigid _ _).mp ⟨u.app i⟩,fun _ _ => rfl⟩
end History

section External
structure SelectedV7100Node {V : Type} (R : V → V → Type) where
  val : V
variable {V : Type} (R : V → V → Type)
instance selectedV7100Quiver : Quiver.{0} (SelectedV7100Node R) where
  Hom X Y := R X.val Y.val

def selectedV7100Edge {X Y : V} (e : R X Y) :
    (Paths.of (SelectedV7100Node R)).obj ⟨X⟩ ⟶ (Paths.of (SelectedV7100Node R)).obj ⟨Y⟩ :=
  (Paths.of (SelectedV7100Node R)).map (X := ⟨X⟩) (Y := ⟨Y⟩) e

theorem selectedV7100Universal {E : Type} [Category.{0} E]
    (φ : SelectedV7100Node R ⥤q E) :
    ∃! F : Paths (SelectedV7100Node R) ⥤ E,
      Paths.of (SelectedV7100Node R) ⋙q F.toPrefunctor = φ :=
  ⟨Paths.lift φ,Paths.lift_spec φ,fun F h => Paths.lift_unique φ F h⟩

variable {a b : Fin 9} {A B : SelectedV688Vertex a b} {xs : List (SelectedV799Letter a b)}
local notation "C₁" => SelectedV7100History A B xs
variable (E : SelectedV7100History A B xs → SelectedV7100History A B xs → Type)
local notation "N₁" => SelectedV7100Node E

def selectedV7100Include : C₁ ⥤ Paths N₁ where
  obj X := (Paths.of N₁).obj ⟨X⟩
  map {X Y} f := eqToHom (congrArg (fun t => (Paths.of N₁).obj ⟨t⟩)
    ((selectedV7100Rigid X Y).mp ⟨f⟩))
  map_id _ := eqToHom_refl _ _
  map_comp _ _ := by rw [eqToHom_trans]

theorem selectedV7100Realizable :
    (∃ F : Paths N₁ ⥤ selectedV688GlobalH A B,
      ∀ X : C₁, F.obj ((Paths.of N₁).obj ⟨X⟩) = X.val) ↔
      ∀ X Y : C₁, E X Y → X = Y := by
  constructor
  · rintro ⟨F,h⟩ X Y e
    have k := F.map (selectedV7100Edge E e)
    rw [h X,h Y] at k
    exact (selectedV7100Rigid X Y).mp ⟨k⟩
  · intro h
    let φ : N₁ ⥤q selectedV688GlobalH A B :=
      { obj := fun x => x.val.val
        map := fun {x y} e => eqToHom (congrArg (fun t : C₁ => t.val) (h x.val y.val e)) }
    exact ⟨Paths.lift φ,fun _ => rfl⟩

theorem selectedV7100External (X Y : C₁) (h : X ≠ Y) (e : E X Y) :
    Nonempty ((selectedV7100Include E).obj X ⟶ (selectedV7100Include E).obj Y) ∧
    ¬ Nonempty (X.val ⟶ Y.val) :=
  ⟨⟨selectedV7100Edge E e⟩,fun k => h ((selectedV7100Rigid X Y).mp k)⟩
end External

section Descent
structure SelectedV7100Descent (C : Cat.{0,0}) where
  data : C → C → Type
  obs : ∀ {X Y : C}, (X ⟶ Y) → data X Y
  ok : ∀ {X Y : C}, data X Y → Prop
  sound : ∀ {X Y : C} (f : X ⟶ Y), ok (obs f)
  recover : ∀ {X Y : C} (d : data X Y), ok d → ∃! f : X ⟶ Y, obs f = d

variable {C : Cat.{0,0}} (D : SelectedV7100Descent C)

theorem selectedV7100Joint {X Y : C} {u v : X ⟶ Y} (h : D.obs u = D.obs v) : u = v :=
  (D.recover (D.obs v) (D.sound v)).unique h rfl

def selectedV7100Base {a b : Fin 9} (A B : SelectedV688Vertex a b) :
    SelectedV7100Descent (Cat.of (SelectedV688Space selectedV688GlobalH A B)) where
  data := selectedV708Family A B
  obs f s := (selectedV706Project A B s).map f
  ok {X Y} l := selectedV708Compatible A B X Y l
  sound f := selectedV708Necessary A B _ _ f
  recover {X Y} l h := by
    obtain ⟨f,hf,k⟩ := (selectedV708Unique A B X Y l).mp h
    exact ⟨f,funext hf,fun g hg => k g (congrFun hg)⟩

variable (J : Cat.{0,0})

def SelectedV7100Compatible {F G : J ⥤ C}
    (l : ∀ i, D.data (F.obj i) (G.obj i)) : Prop :=
  (∀ i, D.ok (l i)) ∧ ∀ (i j : J) (f : i ⟶ j)
    (u : F.obj i ⟶ G.obj i) (v : F.obj j ⟶ G.obj j),
    D.obs u = l i → D.obs v = l j →
    D.obs (F.map f ≫ v) = D.obs (u ≫ G.map f)

def selectedV7100Step : SelectedV7100Descent (Cat.of (J ⥤ C)) where
  data F G := ∀ i, D.data (F.obj i) (G.obj i)
  obs u i := D.obs (u.app i)
  ok {F G} l := SelectedV7100Compatible D J (F := F) (G := G) l
  sound {F G} u := by
    refine ⟨fun i => D.sound (u.app i),?_⟩
    intro i j f x y hx hy
    have ex : x = u.app i := selectedV7100Joint D hx
    have ey : y = u.app j := selectedV7100Joint D hy
    rw [ex,ey,u.naturality]
  recover {F G} l h := by
    have t := fun i => D.recover (l i) (h.1 i)
    let u := fun i => Classical.choose (t i)
    have hu : ∀ i, D.obs (u i) = l i := fun i => (Classical.choose_spec (t i)).1
    let m : F ⟶ G :=
      { app := u
        naturality := fun i j f => selectedV7100Joint D (h.2 i j f _ _ (hu i) (hu j)) }
    refine ⟨m,funext hu,?_⟩
    intro n hn
    apply NatTrans.ext
    funext i
    exact (Classical.choose_spec (t i)).2 (n.app i) (congrFun hn i)

def selectedV7100Iterate : List Cat.{0,0} → Σ E : Cat.{0,0}, SelectedV7100Descent E
  | [] => ⟨C,D⟩
  | I :: l =>
    let p := selectedV7100Iterate l
    ⟨Cat.of (I ⥤ p.1),selectedV7100Step p.2 I⟩

theorem selectedV7100Iff {X Y : C} (d : D.data X Y) :
    D.ok d ↔ ∃! f : X ⟶ Y, D.obs f = d := by
  refine ⟨D.recover d,?_⟩
  rintro ⟨f,rfl,_⟩
  exact D.sound f

theorem selectedV7100All {a b : Fin 9} (A B : SelectedV688Vertex a b) (l : List Cat.{0,0}) :
    let p := selectedV7100Iterate (selectedV7100Base A B) l
    ∀ (X Y : p.1) (d : p.2.data X Y), p.2.ok d ↔ ∃! f : X ⟶ Y, p.2.obs f = d :=
  fun _ _ d => selectedV7100Iff _ d

theorem selectedV7100Triple {a b : Fin 9} (A B : SelectedV688Vertex a b)
    (I K : Cat.{0,0}) {F G : I ⥤ (J ⥤ (K ⥤ SelectedV688Space selectedV688GlobalH A B))}
    (u v : F ⟶ G) :
    u = v ↔ ∀ i j k s, (selectedV706Project A B s).map (((u.app i).app j).app k) =
      (selectedV706Project A B s).map (((v.app i).app j).app k) := by
  constructor
  · rintro rfl i j k s
    rfl
  · intro h
    apply NatTrans.ext
    funext i
    exact (selectedV798Joint _ _).mpr (h i)
end Descent

section Globular
/-- Single-set convention. Lower cells are represented by their iterated
identities. Off the matching locus the operation returns its first input. -/
structure SelectedV7100Ops (n : Nat) (X : Type) where
  face : Fin n → Bool → X → X
  mul : Fin n → X → X → X

variable {n : Nat} {X : Type}

def SelectedV7100Match (D : SelectedV7100Ops n X) (i : Fin n) (x y : X) :=
  D.face i true x = D.face i false y

structure SelectedV7100Strict (D : SelectedV7100Ops n X) : Prop where
  parallel : ∀ i a b x, D.face i a (D.face i b x) = D.face i b x
  lower : ∀ i j, i < j → ∀ a b x, D.face i a (D.face j b x) = D.face i a x
  upper : ∀ i j, i < j → ∀ a b x, D.face j a (D.face i b x) = D.face i b x
  off : ∀ i x y, ¬ SelectedV7100Match D i x y → D.mul i x y = x
  src : ∀ i x y, SelectedV7100Match D i x y → D.face i false (D.mul i x y) = D.face i false x
  tgt : ∀ i x y, SelectedV7100Match D i x y → D.face i true (D.mul i x y) = D.face i true y
  left : ∀ i x, D.mul i (D.face i false x) x = x
  right : ∀ i x, D.mul i x (D.face i true x) = x
  assoc : ∀ i x y z, SelectedV7100Match D i x y → SelectedV7100Match D i y z →
    D.mul i (D.mul i x y) z = D.mul i x (D.mul i y z)
  boundary : ∀ i j, i < j → ∀ a x y, SelectedV7100Match D i x y →
    D.face j a (D.mul i x y) = D.mul i (D.face j a x) (D.face j a y)
  exchange : ∀ i j, i < j → ∀ x y z w, SelectedV7100Match D i x y →
    SelectedV7100Match D i z w → SelectedV7100Match D j x z → SelectedV7100Match D j y w →
    D.mul j (D.mul i x y) (D.mul i z w) = D.mul i (D.mul j x z) (D.mul j y w)

variable {S : Type} {Y : S → Type}
  (π : ∀ s, X → Y s) (D : ∀ s, SelectedV7100Ops n (Y s))

structure SelectedV7100Preserves (P : SelectedV7100Ops n X) : Prop where
  face : ∀ s i a x, π s (P.face i a x) = (D s).face i a (π s x)
  mul : ∀ s i x y, SelectedV7100Match P i x y →
    π s (P.mul i x y) = (D s).mul i (π s x) (π s y)

def SelectedV7100Closed : Prop :=
  (∀ i a x, ∃ u, ∀ s, π s u = (D s).face i a (π s x)) ∧
  ∀ i x y, (∀ s, SelectedV7100Match (D s) i (π s x) (π s y)) →
    ∃ u, ∀ s, π s u = (D s).mul i (π s x) (π s y)

variable (joint : ∀ x y, (∀ s, π s x = π s y) → x = y)
  (laws : ∀ s, SelectedV7100Strict (D s))
include joint in
theorem selectedV7100MatchIff {P : SelectedV7100Ops n X}
    (h : SelectedV7100Preserves π D P) (i : Fin n) (x y : X) :
    SelectedV7100Match P i x y ↔ ∀ s, SelectedV7100Match (D s) i (π s x) (π s y) := by
  unfold SelectedV7100Match
  constructor
  · intro e s
    rw [← h.face,← h.face,e]
  · intro e
    apply joint
    intro s
    rw [h.face,h.face]
    exact e s

include joint laws in
theorem selectedV7100Reflect {P : SelectedV7100Ops n X}
    (h : SelectedV7100Preserves π D P)
    (off : ∀ i x y, ¬ SelectedV7100Match P i x y → P.mul i x y = x) :
    SelectedV7100Strict P := by
  have loc := fun i x y => (selectedV7100MatchIff π D joint h i x y).mp
  have src (i : Fin n) (x y : X) (k : SelectedV7100Match P i x y) :
      P.face i false (P.mul i x y) = P.face i false x := by
    apply joint
    intro s
    rw [h.face,h.mul s i x y k,h.face]
    exact (laws s).src i _ _ (loc i x y k s)
  have tgt (i : Fin n) (x y : X) (k : SelectedV7100Match P i x y) :
      P.face i true (P.mul i x y) = P.face i true y := by
    apply joint
    intro s
    rw [h.face,h.mul s i x y k,h.face]
    exact (laws s).tgt i _ _ (loc i x y k s)
  have par (i : Fin n) (a b : Bool) (x : X) : P.face i a (P.face i b x) = P.face i b x := by
    apply joint
    intro s
    simp only [h.face]
    exact (laws s).parallel _ _ _ _
  have low (i j : Fin n) (e : i < j) (a b : Bool) (x : X) :
      P.face i a (P.face j b x) = P.face i a x := by
    apply joint
    intro s
    simp only [h.face]
    exact (laws s).lower i j e _ _ _
  have pair (i j : Fin n) (e : i < j) (a : Bool) (x y : X) (k : SelectedV7100Match P i x y) :
      SelectedV7100Match P i (P.face j a x) (P.face j a y) := by
    unfold SelectedV7100Match
    rw [low i j e,low i j e]
    exact k
  have bd (i j : Fin n) (e : i < j) (a : Bool) (x y : X) (k : SelectedV7100Match P i x y) :
      P.face j a (P.mul i x y) = P.mul i (P.face j a x) (P.face j a y) := by
    apply joint
    intro s
    rw [h.face,h.mul s i x y k,h.mul s i _ _ (pair i j e a x y k),h.face,h.face]
    exact (laws s).boundary i j e _ _ _ (loc i x y k s)
  refine ⟨par,low,?_,off,src,tgt,?_,?_,?_,bd,?_⟩
  · intro i j e a b x
    apply joint
    intro s
    simp only [h.face]
    exact (laws s).upper i j e _ _ _
  · intro i x
    apply joint
    intro s
    rw [h.mul s i _ _ (par i true false x),h.face]
    exact (laws s).left _ _
  · intro i x
    apply joint
    intro s
    rw [h.mul s i _ _ (par i false true x).symm,h.face]
    exact (laws s).right _ _
  · intro i x y z k l
    have m : SelectedV7100Match P i (P.mul i x y) z := (tgt i x y k).trans l
    have o : SelectedV7100Match P i x (P.mul i y z) := Eq.trans k (src i y z l).symm
    apply joint
    intro s
    rw [h.mul s i _ _ m,h.mul s i _ _ o,h.mul s i _ _ k,h.mul s i _ _ l]
    exact (laws s).assoc _ _ _ _ (loc i x y k s) (loc i y z l s)
  · intro i j e x y z w k l m o
    have p : SelectedV7100Match P j (P.mul i x y) (P.mul i z w) := by
      unfold SelectedV7100Match at m o ⊢
      rw [bd i j e true x y k,bd i j e false z w l,m,o]
    have q : SelectedV7100Match P i (P.mul j x z) (P.mul j y w) := by
      have a (u v : X) (r : SelectedV7100Match P j u v) (b : Bool) :
          P.face i b (P.mul j u v) = P.face i b u := by
        rw [← low i j e b false (P.mul j u v),src j u v r,low i j e]
      unfold SelectedV7100Match
      rw [a x z m,a y w o]
      exact k
    apply joint
    intro s
    rw [h.mul s j _ _ p,h.mul s i _ _ q,h.mul s i _ _ k,h.mul s i _ _ l,
      h.mul s j _ _ m,h.mul s j _ _ o]
    exact (laws s).exchange i j e _ _ _ _ (loc i x y k s) (loc i z w l s)
      (loc j x z m s) (loc j y w o s)

include joint laws in
theorem selectedV7100Lift :
    (∃! P : SelectedV7100Ops n X, SelectedV7100Strict P ∧ SelectedV7100Preserves π D P) ↔
      SelectedV7100Closed π D := by
  classical
  constructor
  · rintro ⟨P,⟨_,h⟩,_⟩
    exact ⟨fun i a x => ⟨P.face i a x,fun s => h.face s i a x⟩,
      fun i x y k => ⟨P.mul i x y,fun s => h.mul s i x y
        ((selectedV7100MatchIff π D joint h i x y).mpr k)⟩⟩
  · rintro ⟨f,g⟩
    let face := fun i a x => Classical.choose (f i a x)
    have hf := fun i a x => Classical.choose_spec (f i a x)
    let good := fun i x y => ∀ s, SelectedV7100Match (D s) i (π s x) (π s y)
    let P : SelectedV7100Ops n X :=
      ⟨face,fun i x y => if k : good i x y then Classical.choose (g i x y k) else x⟩
    have matchP (i : Fin n) (x y : X) : SelectedV7100Match P i x y ↔ good i x y := by
      change face i true x = face i false y ↔ _
      constructor
      · intro e s
        exact (hf i true x s).symm.trans ((congrArg (π s) e).trans (hf i false y s))
      · intro k
        exact joint _ _ fun s => (hf i true x s).trans ((k s).trans (hf i false y s).symm)
    have hp : SelectedV7100Preserves π D P := by
      refine ⟨fun s i a x => hf i a x s,?_⟩
      intro s i x y k
      have e := (matchP i x y).mp k
      dsimp only [P]
      rw [dif_pos e]
      exact Classical.choose_spec (g i x y e) s
    have ho : ∀ i x y, ¬ SelectedV7100Match P i x y → P.mul i x y = x := by
      intro i x y k
      exact dif_neg (mt (matchP i x y).mpr k)
    refine ⟨P,⟨selectedV7100Reflect π D joint laws hp ho,hp⟩,?_⟩
    rintro Q ⟨l,hq⟩
    have ef : Q.face = P.face := by
      funext i a x
      exact joint _ _ fun s => (hq.face s i a x).trans (hp.face s i a x).symm
    have em : Q.mul = P.mul := by
      funext i x y
      have e := selectedV7100MatchIff π D joint hq i x y
      by_cases k : good i x y
      · exact joint _ _ fun s => (hq.mul s i x y (e.mpr k)).trans
          (hp.mul s i x y ((matchP i x y).mpr k)).symm
      · exact (l.off _ _ _ (mt e.mp k)).trans (ho _ _ _ (mt (matchP i x y).mp k)).symm
    exact congrArg₂ SelectedV7100Ops.mk ef em
end Globular

section Incidence
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
variable {P Q : SelectedV688Space selectedV688GlobalH A B} {n : Nat}
local notation "π₁" => selectedV706Project A B

def selectedV7100Site (P Q : SelectedV688Space selectedV688GlobalH A B) (s : Site) :=
  (π₁ s).obj P ⟶ (π₁ s).obj Q

def selectedV7100Proj (P Q : SelectedV688Space selectedV688GlobalH A B)
    (s : Site) (u : P ⟶ Q) : selectedV7100Site P Q s := (π₁ s).map u

theorem selectedV7100Glue (d : selectedV708Family A B P Q) :
    (∃ u : P ⟶ Q, ∀ s, selectedV7100Proj P Q s u = d s) ↔
      selectedV708Compatible A B P Q d := by
  constructor
  · rintro ⟨u,h⟩
    have k : (fun s => (π₁ s).map u) = d := funext h
    rw [← k]
    exact selectedV708Necessary A B P Q u
  · intro h
    exact ((selectedV708Unique A B P Q d).mp h).exists

theorem selectedV7100IncidenceLift (D : ∀ s, SelectedV7100Ops n (selectedV7100Site P Q s))
    (laws : ∀ s, SelectedV7100Strict (D s)) :
    (∃! R : SelectedV7100Ops n (P ⟶ Q), SelectedV7100Strict R ∧
      SelectedV7100Preserves (selectedV7100Proj P Q) D R) ↔
    (∀ i e (u : P ⟶ Q), selectedV708Compatible A B P Q
      (fun s => (D s).face i e ((π₁ s).map u))) ∧
    ∀ i (u v : P ⟶ Q), (∀ s, SelectedV7100Match (D s) i ((π₁ s).map u) ((π₁ s).map v)) →
      selectedV708Compatible A B P Q (fun s => (D s).mul i ((π₁ s).map u) ((π₁ s).map v)) := by
  have j : ∀ u v : P ⟶ Q, (∀ s, selectedV7100Proj P Q s u = selectedV7100Proj P Q s v) →
      u = v := fun u v => (selectedV796Joint P Q u v).mpr
  rw [selectedV7100Lift (selectedV7100Proj P Q) D j laws]
  constructor
  · rintro ⟨f,g⟩
    exact ⟨fun i e u => (selectedV7100Glue (P := P) (Q := Q) _).mp (f i e u),
      fun i u v h => (selectedV7100Glue (P := P) (Q := Q) _).mp (g i u v h)⟩
  · rintro ⟨f,g⟩
    exact ⟨fun i e u => (selectedV7100Glue (P := P) (Q := Q) _).mpr (f i e u),
      fun i u v h => (selectedV7100Glue (P := P) (Q := Q) _).mpr (g i u v h)⟩

theorem selectedV7100NoCollapse {X : Type} {R : SelectedV7100Ops n X}
    (law : SelectedV7100Strict R) (i : Fin n) (x : X) (F : X → selectedV688GlobalH A A)
    (pres : ∀ u v, SelectedV7100Match R i u v →
      F (R.mul i u v) = selectedV687GlobalPaste (F u) (F v)) : False := by
  let y := R.face i false x
  have h : SelectedV7100Match R i y y :=
    (law.parallel i true false x).trans (law.parallel i false false x).symm
  have e : R.mul i y y = y := by
    have k := law.left i y
    rw [show R.face i false y = y from law.parallel i false false x] at k
    exact k
  have f := pres y y h
  rw [e] at f
  exact (selectedV687GlobalNoLeftUnit (F y) (F y)).1 ⟨eqToHom f.symm⟩
end Incidence

#print axioms selectedV7100Signature
#print axioms SelectedV7100History
#print axioms selectedV7100Cat
#print axioms selectedV7100Detect
#print axioms selectedV7100Separate
#print axioms selectedV7100Ext
#print axioms selectedV7100Rigid
#print axioms selectedV7100Thin
#print axioms selectedV7100Spans
#print axioms selectedV7100Cones
#print axioms SelectedV7100Refines
#print axioms selectedV7100Refl
#print axioms selectedV7100Substitute
#print axioms selectedV7100Trans
#print axioms selectedV7100Common
#print axioms selectedV7100Eval
#print axioms selectedV7100Path
#print axioms selectedV7100Block
#print axioms selectedV7100Faithful
#print axioms selectedV7100Higher
#print axioms SelectedV7100Node
#print axioms selectedV7100Quiver
#print axioms selectedV7100Edge
#print axioms selectedV7100Universal
#print axioms selectedV7100Include
#print axioms selectedV7100Realizable
#print axioms selectedV7100External
#print axioms SelectedV7100Descent
#print axioms selectedV7100Joint
#print axioms selectedV7100Base
#print axioms SelectedV7100Compatible
#print axioms selectedV7100Step
#print axioms selectedV7100Iterate
#print axioms selectedV7100Iff
#print axioms selectedV7100All
#print axioms selectedV7100Triple
#print axioms SelectedV7100Ops
#print axioms SelectedV7100Match
#print axioms SelectedV7100Strict
#print axioms SelectedV7100Preserves
#print axioms SelectedV7100Closed
#print axioms selectedV7100MatchIff
#print axioms selectedV7100Reflect
#print axioms selectedV7100Lift
#print axioms selectedV7100Site
#print axioms selectedV7100Proj
#print axioms selectedV7100Glue
#print axioms selectedV7100IncidenceLift
#print axioms selectedV7100NoCollapse
end
end KUOS.Architecture.QiC60SharedEdgeV7100
