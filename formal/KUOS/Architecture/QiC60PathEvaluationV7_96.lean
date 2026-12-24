import KUOS.Architecture.QiC60StrictStringsV7_95

/-! Outer receiver evaluation and inner nonempty path evaluation.
No identification of paths with their composites. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV796
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV795
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
variable {a b c : Fin 9}

def selectedV796Pair (A : SelectedV688Vertex a b) (B : SelectedV688Vertex b c) :
    SelectedV688Vertex a c :=
  ⟨selectedV666Receiver A.receiver B.receiver,selectedV671StepsOf _⟩

def selectedV796Fold (xs : List SelectedV795Letter) :
    ∀ {i j : Fin 9}, selectedV795Chain i j xs → SelectedV688Vertex i j := by
  induction xs with
  | nil =>
    intro i j h
    change i = j at h
    subst j
    exact selectedV722Vertex i
  | cons x xs ih =>
    intro i j h
    change i = x.1.1 ∧ selectedV795Chain x.1.2 j xs at h
    cases xs with
    | nil =>
      exact cast (congrArg₂ SelectedV688Vertex h.1.symm (show x.1.2 = j from h.2)) x.2
    | cons y ys =>
      exact cast (congrArg (fun k => SelectedV688Vertex k j) h.1.symm)
        (selectedV796Pair x.2 (ih h.2))

def selectedV796Outer {P Q : SelectedV795Point} (f : P ⟶ Q) :
    SelectedV688Vertex P.idx Q.idx := selectedV796Fold f.val f.property

theorem selectedV796Letter (A : SelectedV688Vertex a b) :
    selectedV796Outer (selectedV795Single A) = A := rfl

theorem selectedV796Binary (A : SelectedV688Vertex a b) (B : SelectedV688Vertex b c) :
    selectedV796Outer (selectedV795Single A ≫ selectedV795Single B) =
      selectedV796Pair A B := rfl

variable {A B C : SelectedV688Vertex a b}
local notation "H₁" => selectedV688GlobalH
local notation "P₁" => SelectedV688Space selectedV688GlobalH
local notation "D₁" => selectedV688Fibre selectedV688GlobalH

/-- Fixed left association with a mandatory last factor. -/
def selectedV796Eval {S : SelectedV688Vertex a b} :
    {T : SelectedV688Vertex a b} → (p : Quiver.Path S T) → (U : SelectedV688Vertex a b) →
    (D₁ p × H₁ T U) → H₁ S U
  | _, .nil, _, X => X.2
  | _, @Quiver.Path.cons _ _ _ _ T p _, _, X =>
    selectedV687GlobalPaste (selectedV796Eval p T X.1) X.2

theorem selectedV796Paste (e : A ⟶ B) (X : H₁ A B) (Y : H₁ B C) :
    selectedV796Eval e.toPath C ((⟨PUnit.unit⟩,X),Y) = selectedV687GlobalPaste X Y := rfl

def selectedV796Path (p : Quiver.Path A B) (C : SelectedV688Vertex a b)
    (X : D₁ p × H₁ B C) : P₁ A C := ⟨p.cons PUnit.unit,X⟩

def selectedV796Image (p : Quiver.Path A B) (C : SelectedV688Vertex a b)
    (X : D₁ p × H₁ B C) : P₁ A C :=
  (selectedV688GlobalSingle A C).obj (selectedV796Eval p C X)

theorem selectedV796Criterion (p : Quiver.Path A B) (C : SelectedV688Vertex a b)
    (X : D₁ p × H₁ B C) :
    let U := selectedV796Path p C X
    let V := selectedV796Image p C X
    (Nonempty (U ⟶ V) ∨ Nonempty (V ⟶ U)) ↔ p.length = 0 := by
  dsimp only
  constructor
  · intro h
    have e : (selectedV796Path p C X).1 = (selectedV796Image p C X).1 := by
      rcases h with ⟨⟨f⟩⟩ | ⟨⟨f⟩⟩
      · exact selectedV688ShapeHom H₁ f
      · exact (selectedV688ShapeHom H₁ f).symm
    have k := congrArg Quiver.Path.length e
    change p.length + 1 = 1 at k
    omega
  · intro h
    cases p with
    | nil =>
      obtain ⟨x,y⟩ := X
      have e : x = (⟨PUnit.unit⟩ : Discrete PUnit) := Subsingleton.elim (α := Discrete PUnit) _ _
      subst x
      exact Or.inl ⟨𝟙 _⟩
    | cons p e =>
      change p.length + 1 = 0 at h
      omega

theorem selectedV796Maximal (S : P₁ A B → Prop) :
    (∀ U, S U → ∃ Z : H₁ A B, Nonempty (U ⟶ (selectedV688GlobalSingle A B).obj Z) ∨
      Nonempty ((selectedV688GlobalSingle A B).obj Z ⟶ U)) ↔
      ∀ U, S U → U.1.length = 1 := by
  constructor
  · intro h U u
    obtain ⟨Z,k⟩ := h U u
    rcases k with ⟨⟨f⟩⟩ | ⟨⟨f⟩⟩
    · exact congrArg Quiver.Path.length (selectedV688ShapeHom H₁ f)
    · exact congrArg Quiver.Path.length (selectedV688ShapeHom H₁ f).symm
  · rintro h ⟨p,x⟩ u
    have k : p.length = 1 := h _ u
    cases p with
    | nil => exact False.elim (Nat.zero_ne_one k)
    | cons p e =>
      refine ⟨selectedV796Eval p _ x,?_⟩
      have he : e = PUnit.unit := Subsingleton.elim (α := PUnit) _ _
      subst e
      change p.length + 1 = 1 at k
      exact (selectedV796Criterion p _ x).mpr (by omega)

theorem selectedV796NoTotal (A : SelectedV688Vertex a b)
    (F : (D₁ (Quiver.Path.cons (Quiver.Path.nil : Quiver.Path A A) PUnit.unit : Quiver.Path A A) × H₁ A A) ⥤ H₁ A A) :
    ¬ ∀ X, Nonempty (F.obj X ≅ selectedV796Eval (Quiver.Path.cons (Quiver.Path.nil : Quiver.Path A A) PUnit.unit : Quiver.Path A A) A X) := by
  intro h
  let Z : Discrete PUnit := ⟨PUnit.unit⟩
  let J : (H₁ A A × H₁ A A) ⥤ (D₁ (Quiver.Path.cons (Quiver.Path.nil : Quiver.Path A A) PUnit.unit : Quiver.Path A A) × H₁ A A) :=
    { obj := fun X => ((Z,X.1),X.2)
      map := fun f => ((𝟙 Z,f.1),f.2)
      map_id := fun _ => rfl
      map_comp := fun _ _ => _root_.Prod.ext (_root_.Prod.ext (Category.id_comp _).symm rfl) rfl }
  exact selectedV696GlobalNoFunctor A.steps (J ⋙ F) (fun X Y => h ((Z,X),Y))

section Graph
variable {D E : Type} [Category.{0} D] [Category.{0} E] (L : D → E)

/-- Retain both arrows. A source arrow need not determine its evaluated arrow. -/
structure SelectedV796Graph {D E : Type} (L : D → E) where
  val : D

instance selectedV796Category : Category.{0} (SelectedV796Graph L) where
  Hom X Y := (X.val ⟶ Y.val) × (L X.val ⟶ L Y.val)
  id _ := (𝟙 _,𝟙 _)
  comp f g := (f.1 ≫ g.1,f.2 ≫ g.2)
  id_comp f := _root_.Prod.ext (Category.id_comp f.1) (Category.id_comp f.2)
  comp_id f := _root_.Prod.ext (Category.comp_id f.1) (Category.comp_id f.2)
  assoc f g h := _root_.Prod.ext (Category.assoc f.1 g.1 h.1) (Category.assoc f.2 g.2 h.2)

def selectedV796Source : SelectedV796Graph L ⥤ D where
  obj X := X.val
  map f := f.1
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV796Target : SelectedV796Graph L ⥤ E where
  obj X := L X.val
  map f := f.2
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV796Liftable (X Y : SelectedV796Graph L) (f : X.val ⟶ Y.val) :
    (∃ g : X ⟶ Y, (selectedV796Source L).map g = f) ↔ Nonempty (L X.val ⟶ L Y.val) :=
  ⟨fun ⟨g,_⟩ => ⟨g.2⟩,fun ⟨g⟩ => ⟨(f,g),rfl⟩⟩

variable {J : Type} [Category.{0} J]

def selectedV796Lift (F : J ⥤ D) (G : J ⥤ E) (e : ∀ j, G.obj j = L (F.obj j)) :
    J ⥤ SelectedV796Graph L where
  obj j := ⟨F.obj j⟩
  map {i j} f := (F.map f,eqToHom (e i).symm ≫ G.map f ≫ eqToHom (e j))
  map_id j := by
    refine _root_.Prod.ext (F.map_id j) ?_
    change eqToHom (e j).symm ≫ G.map (𝟙 j) ≫ eqToHom (e j) = 𝟙 _
    simp
  map_comp {i j k} f g := by
    refine _root_.Prod.ext (F.map_comp f g) ?_
    change eqToHom (e i).symm ≫ G.map (f ≫ g) ≫ eqToHom (e k) =
      (eqToHom (e i).symm ≫ G.map f ≫ eqToHom (e j)) ≫
      (eqToHom (e j).symm ≫ G.map g ≫ eqToHom (e k))
    simp [Category.assoc]

theorem selectedV796Projects (F : J ⥤ D) (G : J ⥤ E) (e : ∀ j, G.obj j = L (F.obj j)) :
    selectedV796Lift L F G e ⋙ selectedV796Source L = F := rfl

def selectedV796Transform {F G : J ⥤ SelectedV796Graph L} (α : F ⟶ G) :
    F ⋙ selectedV796Target L ⟶ G ⋙ selectedV796Target L :=
  Functor.whiskerRight α (selectedV796Target L)

theorem selectedV796Vertical {F G K : J ⥤ SelectedV796Graph L} (α : F ⟶ G) (β : G ⟶ K) :
    selectedV796Transform L (α ≫ β) = selectedV796Transform L α ≫ selectedV796Transform L β := by
  apply NatTrans.ext
  funext j
  rfl

theorem selectedV796Square {F G : J ⥤ SelectedV796Graph L} (α : F ⟶ G) {i j : J} (f : i ⟶ j) :
    (F.map f).2 ≫ (α.app j).2 = (α.app i).2 ≫ (G.map f).2 :=
  (selectedV796Transform L α).naturality f

def selectedV796Constant {X Y : SelectedV796Graph L} (f : X ⟶ Y) :
    (Functor.const (Discrete PUnit.{1})).obj X ⟶ (Functor.const (Discrete PUnit.{1})).obj Y :=
  (Functor.const (Discrete PUnit.{1})).map f

theorem selectedV796Directed {X Y : SelectedV796Graph L} (f : X ⟶ Y)
    (h : ¬ Nonempty (L Y.val ⟶ L X.val)) :
    ¬ IsIso (selectedV796Transform L (selectedV796Constant L f)) := by
  intro hi
  exact h ⟨(inv (selectedV796Transform L (selectedV796Constant L f))).app ⟨PUnit.unit⟩⟩
end Graph

def selectedV796External (p : Quiver.Path A B) (C : SelectedV688Vertex a b) :=
  selectedV796Target (selectedV796Eval p C)

theorem selectedV796Witness (A : SelectedV688Vertex a b) :
    let L := selectedV796Eval (Quiver.Path.nil : Quiver.Path A A) A
    ∃ (X Y : SelectedV796Graph L) (f : X ⟶ Y),
      ¬ IsIso (selectedV796Transform L (selectedV796Constant L f)) := by
  let L := selectedV796Eval (Quiver.Path.nil : Quiver.Path A A) A
  let O : Discrete PUnit := ⟨PUnit.unit⟩
  let T := selectedV685SelfGlobal A.steps
  let U : SelectedV685Global A.steps A.steps := fun t => selectedV695Before (T t)
  let V : SelectedV685Global A.steps A.steps := fun t => selectedV695After (T t)
  let f : U ⟶ V := fun t => selectedV695Move (T t)
  let X : SelectedV796Graph L := ⟨(O,U)⟩
  let Y : SelectedV796Graph L := ⟨(O,V)⟩
  let u : X ⟶ Y := ((𝟙 O,f),f)
  refine ⟨X,Y,u,selectedV796Directed L u ?_⟩
  change ¬ Nonempty (V ⟶ U)
  rintro ⟨g⟩
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨k⟩ : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  let J := selectedV688GlobalSingle A A
  let K := selectedV722Comparison A A
  have rigid : ∀ {U : SelectedV685Global A.steps A.steps} (u : U ⟶ U), u = 𝟙 U := by
    intro U u
    apply (selectedV688SingleHomEquiv selectedV688GlobalH (PUnit.unit : A ⟶ A) U U).injective
    change J.map u = J.map (𝟙 U)
    apply ((selectedV723Full A A).homEquiv (X := J.obj U) (Y := J.obj U)).injective
    change K.map (J.map u) = K.map (J.map (𝟙 U))
    exact (selectedV723End A A _).trans (selectedV723End A A _).symm
  have hi : IsIso f := ⟨⟨g,rigid _,rigid _⟩⟩
  exact Nat.one_ne_zero ((selectedV695MoveWeight (T q) k.1).symm.trans
    ((selectedV699Global f).mp hi q k.1))


theorem selectedV796Descent (p : Quiver.Path A B) (C : SelectedV688Vertex a b)
    (X Y : D₁ p × H₁ B C)
    (l : selectedV708Family A C (selectedV796Image p C X) (selectedV796Image p C Y)) :
    selectedV708Compatible A C _ _ l ↔
      ∃! g : selectedV796Eval p C X ⟶ selectedV796Eval p C Y,
        ∀ s, (selectedV706Project A C s).map ((selectedV688GlobalSingle A C).map g) = l s := by
  let e := selectedV688SingleHomEquiv H₁ (PUnit.unit : A ⟶ C)
    (selectedV796Eval p C X) (selectedV796Eval p C Y)
  constructor
  · intro h
    obtain ⟨f,hf,huniq⟩ := (selectedV708Unique A C _ _ l).mp h
    refine ⟨e.symm f,?_,?_⟩
    · intro s
      change (selectedV706Project A C s).map (e (e.symm f)) = l s
      rw [e.apply_symm_apply]
      exact hf s
    · intro g hg
      exact e.injective ((huniq (e g) hg).trans (e.apply_symm_apply f).symm)
  · rintro ⟨g,hg,_⟩
    have he : l = fun s => (selectedV706Project A C s).map (e g) := funext (fun s => (hg s).symm)
    rw [he]
    exact selectedV708Necessary A C _ _ (e g)

theorem selectedV796Joint (X Y : P₁ A B) (f g : X ⟶ Y) :
    f = g ↔ ∀ s, (selectedV706Project A B s).map f = (selectedV706Project A B s).map g := by
  constructor
  · rintro rfl s
    rfl
  · intro h
    exact (selectedV708Equiv A B X Y).injective (Subtype.ext (funext h))

theorem selectedV796Natural {J : Type} [Category.{0} J] (F G : J ⥤ P₁ A B)
    (u : ∀ i, F.obj i ⟶ G.obj i) :
    (∃! α : F ⟶ G, ∀ i, α.app i = u i) ↔
    ∀ (i j : J) (f : i ⟶ j) s, (selectedV706Project A B s).map (F.map f ≫ u j) =
      (selectedV706Project A B s).map (u i ≫ G.map f) := by
  constructor
  · rintro ⟨α,h,_⟩ i j f s
    rw [← h i,← h j,α.naturality f]
  · intro h
    let α : F ⟶ G := { app := u, naturality := fun i j f => (selectedV796Joint _ _ _ _).mpr (h i j f) }
    exact ⟨α,fun _ => rfl,fun β hb => NatTrans.ext (funext hb)⟩

#print axioms selectedV796Pair
#print axioms selectedV796Fold
#print axioms selectedV796Outer
#print axioms selectedV796Letter
#print axioms selectedV796Binary
#print axioms selectedV796Eval
#print axioms selectedV796Paste
#print axioms selectedV796Path
#print axioms selectedV796Image
#print axioms selectedV796Criterion
#print axioms selectedV796Maximal
#print axioms selectedV796NoTotal
#print axioms SelectedV796Graph
#print axioms selectedV796Category
#print axioms selectedV796Source
#print axioms selectedV796Target
#print axioms selectedV796Liftable
#print axioms selectedV796Lift
#print axioms selectedV796Projects
#print axioms selectedV796Transform
#print axioms selectedV796Vertical
#print axioms selectedV796Square
#print axioms selectedV796Constant
#print axioms selectedV796Directed
#print axioms selectedV796External
#print axioms selectedV796Witness
#print axioms selectedV796Descent
#print axioms selectedV796Joint
#print axioms selectedV796Natural
end
end KUOS.Architecture.QiC60SharedEdgeV796
