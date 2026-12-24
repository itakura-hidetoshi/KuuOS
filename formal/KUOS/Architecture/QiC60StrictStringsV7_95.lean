import KUOS.Architecture.QiC60GlobalMixedV7_94

/-! Typed strings of receivers. The outer product is concatenation. The inner
product is v6.91 composition at each position. No identification with raw paste.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV795
open CategoryTheory
open scoped CategoryTheory.Prod
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV723
open Kuu.F112.Physical
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

abbrev selectedV795Void : Cat.{0,0} := Cat.of (Discrete Empty)
abbrev selectedV795One : Cat.{0,0} := Cat.of (Discrete PUnit)

def selectedV795Absurd {D E : Type} [Category.{0} D] [Category.{0} E]
    (h : D → False) : D ⥤ E where
  obj x := False.elim (h x)
  map {x _} _ := False.elim (h x)
  map_id x := False.elim (h x)
  map_comp {x _ _} _ _ := False.elim (h x)

theorem selectedV795Empty {D E : Type} [Category.{0} D] [Category.{0} E]
    {F G : D ⥤ E} (h : D → False) : F = G := by
  apply CategoryTheory.Functor.hext
  · intro x
    exact False.elim (h x)
  · intro x y f
    exact False.elim (h x)

theorem selectedV795Pair {D E F : Type} [Category.{0} D] [Category.{0} E] [Category.{0} F]
    {u v : D ⥤ (E × F)}
    (p : u ⋙ CategoryTheory.Prod.fst _ _ = v ⋙ CategoryTheory.Prod.fst _ _)
    (q : u ⋙ CategoryTheory.Prod.snd _ _ = v ⋙ CategoryTheory.Prod.snd _ _) : u = v :=
  congrArg₂ selectedV690Pair p q

theorem selectedV795Tail {D E : Type} [Category.{0} D] [Category.{0} E]
    {F G : Cat.{0,0}} (h : F = G) (u : D ⥤ (E × F)) (v : D ⥤ (E × G))
    (p : u ⋙ CategoryTheory.Prod.fst _ _ = v ⋙ CategoryTheory.Prod.fst _ _)
    (q : HEq (u ⋙ CategoryTheory.Prod.snd _ _) (v ⋙ CategoryTheory.Prod.snd _ _)) : HEq u v := by
  subst G
  exact heq_of_eq (selectedV795Pair p (eq_of_heq q))

theorem selectedV795Pre {D E : Type} [Category.{0} D] [Category.{0} E]
    {F G : Cat.{0,0}} (h : F = G) (p : D ⥤ E) {u : E ⥤ F} {v : E ⥤ G}
    (w : HEq u v) : HEq (p ⋙ u) (p ⋙ v) := by
  subst G
  exact heq_of_eq (congrArg (fun t => p ⋙ t) (eq_of_heq w))

section Words
variable {W : Type} (S : SelectedV691Strict W)
local notation "Ø₁" => selectedV795Void
local notation "𝟙₁" => selectedV795One

def selectedV795Hom : List W → List W → Cat.{0,0}
  | [], [] => 𝟙₁
  | [], _ :: _ => Ø₁
  | _ :: _, [] => Ø₁
  | x :: xs, y :: ys => Cat.of (S.hom x y × selectedV795Hom xs ys)

local notation "H₁" => selectedV795Hom S

def selectedV795Id : (x : List W) → H₁ x x
  | [] => ⟨PUnit.unit⟩
  | a :: x => (S.unit a, selectedV795Id x)

def selectedV795V : (x y z : List W) → (H₁ x y × H₁ y z) ⥤ H₁ x z
  | [], [], [] => CategoryTheory.Prod.fst _ _
  | [], [], _ :: _ => selectedV795Absurd (fun t => nomatch t.2.as)
  | [], _ :: _, _ => selectedV795Absurd (fun t => nomatch t.1.as)
  | _ :: _, [], _ => selectedV795Absurd (fun t => nomatch t.1.as)
  | _ :: _, _ :: _, [] => selectedV795Absurd (fun t => nomatch t.2.as)
  | a :: x, b :: y, c :: z =>
    selectedV690Pair
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
        (CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.fst _ _) ⋙ S.comp a b c)
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
        (CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.snd _ _) ⋙ selectedV795V x y z)

local notation "V₁" => selectedV795V S
local notation "I₁" => selectedV795Id S

theorem selectedV795OneEq {D : Type} [Category.{0} D] (u v : D ⥤ Discrete PUnit) :
    u = v := by
  refine CategoryTheory.Functor.ext (fun x => Subsingleton.elim (u.obj x) (v.obj x)) ?_
  intro x y f
  exact Subsingleton.elim (α := u.obj x ⟶ u.obj y) _ _

theorem selectedV795Left (x y : List W) :
    CategoryTheory.Prod.sectR (I₁ x) (H₁ x y) ⋙ V₁ x x y = 𝟭 (H₁ x y) := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => exact selectedV795OneEq _ _
    | cons => exact selectedV795Empty (fun t => nomatch t.as)
  | cons a x ih =>
    cases y with
    | nil => exact selectedV795Empty (fun t => nomatch t.as)
    | cons b y =>
      apply selectedV795Pair
      · exact congrArg (fun F => CategoryTheory.Prod.fst (S.hom a b) (H₁ x y) ⋙ F)
          (S.leftUnit a b)
      · exact congrArg (fun F => CategoryTheory.Prod.snd (S.hom a b) (H₁ x y) ⋙ F) (ih y)

theorem selectedV795Right (x y : List W) :
    CategoryTheory.Prod.sectL (H₁ x y) (I₁ y) ⋙ V₁ x y y = 𝟭 (H₁ x y) := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => exact selectedV795OneEq _ _
    | cons => exact selectedV795Empty (fun t => nomatch t.as)
  | cons a x ih =>
    cases y with
    | nil => exact selectedV795Empty (fun t => nomatch t.as)
    | cons b y =>
      apply selectedV795Pair
      · exact congrArg (fun F => CategoryTheory.Prod.fst (S.hom a b) (H₁ x y) ⋙ F)
          (S.rightUnit a b)
      · exact congrArg (fun F => CategoryTheory.Prod.snd (S.hom a b) (H₁ x y) ⋙ F) (ih y)


theorem selectedV795Assoc (x y z w : List W) :
    selectedV690Pair (CategoryTheory.Prod.fst (H₁ x y × H₁ y z) (H₁ z w) ⋙ V₁ x y z)
      (CategoryTheory.Prod.snd _ (H₁ z w)) ⋙ V₁ x z w =
    selectedV690Pair
      (CategoryTheory.Prod.fst (H₁ x y × H₁ y z) (H₁ z w) ⋙ CategoryTheory.Prod.fst _ _)
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
        (CategoryTheory.Prod.snd _ _) ⋙ V₁ y z w) ⋙ V₁ x y w := by
  induction x generalizing y z w <;> cases y <;> cases z <;> cases w
  · exact selectedV795OneEq _ _
  · exact selectedV795Empty (fun t => nomatch t.2.as)
  · exact selectedV795Empty (fun t => nomatch t.1.2.as)
  · exact selectedV795Empty (fun t => nomatch t.1.2.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.2.as)
  · exact selectedV795Empty (fun t => nomatch t.1.2.as)
  · exact selectedV795Empty (fun t => nomatch t.2.as)
  · rename_i a x ih b y c z d w
    let U := (S.hom a b × H₁ x y)
    let V := (S.hom b c × H₁ y z)
    let L := (S.hom c d × H₁ z w)
    let p := CategoryTheory.Prod.fst (U × V) L
    let q := CategoryTheory.Prod.snd (U × V) L
    apply selectedV795Pair
    · exact congrArg (fun F => selectedV690Pair
        (selectedV690Pair (p ⋙ CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
          (p ⋙ CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.fst _ _))
        (q ⋙ CategoryTheory.Prod.fst _ _) ⋙ F) (S.assoc a b c d)
    · exact congrArg (fun F => selectedV690Pair
        (selectedV690Pair (p ⋙ CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
          (p ⋙ CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.snd _ _))
        (q ⋙ CategoryTheory.Prod.snd _ _) ⋙ F) (ih y z w)

def selectedV795Local : SelectedV691Strict (List W) where
  hom := H₁
  unit := I₁
  comp := V₁
  leftUnit := selectedV795Left S
  rightUnit := selectedV795Right S
  assoc := selectedV795Assoc S

def selectedV795Join : (x y z w : List W) → (H₁ x y × H₁ z w) ⥤ H₁ (x ++ z) (y ++ w)
  | [], [], _, _ => CategoryTheory.Prod.snd _ _
  | [], _ :: _, _, _ => selectedV795Absurd (fun t => nomatch t.1.as)
  | _ :: _, [], _, _ => selectedV795Absurd (fun t => nomatch t.1.as)
  | _ :: x, _ :: y, z, w =>
    selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
        (CategoryTheory.Prod.snd _ _) ⋙ selectedV795Join x y z w)

local notation "J₁" => selectedV795Join S

theorem selectedV795JoinId (x y : List W) :
    (J₁ x x y y).obj (I₁ x,I₁ y) = I₁ (x ++ y) := by
  induction x with
  | nil => rfl
  | cons a x ih => exact _root_.Prod.ext rfl ih

theorem selectedV795JoinRight (x y : List W) :
    HEq (CategoryTheory.Prod.sectL (H₁ x y) (I₁ []) ⋙ J₁ x y [] []) (𝟭 (H₁ x y)) := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil => exact heq_of_eq (selectedV795OneEq _ _)
    | cons => exact heq_of_eq (selectedV795Empty (fun t => nomatch t.as))
  | cons a x ih =>
    cases y with
    | nil => exact heq_of_eq (selectedV795Empty (fun t => nomatch t.as))
    | cons b y =>
      have e : H₁ (x ++ []) (y ++ []) = H₁ x y := by rw [List.append_nil,List.append_nil]
      exact selectedV795Tail (E := S.hom a b) e _ _ rfl
        (selectedV795Pre e (CategoryTheory.Prod.snd (S.hom a b) (H₁ x y)) (ih y))

theorem selectedV795VoidHEq {D : Type} [Category.{0} D] {F G : Cat.{0,0}}
    {u : D ⥤ F} {v : D ⥤ G} (h : F = G) (k : D → False) : HEq u v := by
  subst G
  exact heq_of_eq (selectedV795Empty k)

theorem selectedV795JoinAssoc (x x' y y' z z' : List W) :
    HEq (selectedV690Pair (CategoryTheory.Prod.fst (H₁ x x' × H₁ y y') (H₁ z z') ⋙ J₁ x x' y y')
      (CategoryTheory.Prod.snd _ (H₁ z z')) ⋙ J₁ (x ++ y) (x' ++ y') z z')
    (selectedV690Pair
      (CategoryTheory.Prod.fst (H₁ x x' × H₁ y y') (H₁ z z') ⋙ CategoryTheory.Prod.fst _ _)
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
        (CategoryTheory.Prod.snd _ _) ⋙ J₁ y y' z z') ⋙ J₁ x x' (y ++ z) (y' ++ z')) := by
  induction x generalizing x' with
  | nil =>
    cases x' with
    | nil => rfl
    | cons =>
      apply selectedV795VoidHEq (h := by rw [List.append_assoc,List.append_assoc])
      exact fun t => nomatch t.1.1.as
  | cons a x ih =>
    cases x' with
    | nil =>
      apply selectedV795VoidHEq (h := by rw [List.append_assoc,List.append_assoc])
      exact fun t => nomatch t.1.1.as
    | cons b x' =>
      have e : H₁ ((x ++ y) ++ z) ((x' ++ y') ++ z') =
          H₁ (x ++ (y ++ z)) (x' ++ (y' ++ z')) := by rw [List.append_assoc,List.append_assoc]
      let p := CategoryTheory.Prod.fst (H₁ (a::x) (b::x') × H₁ y y') (H₁ z z')
      let q := CategoryTheory.Prod.snd (H₁ (a::x) (b::x') × H₁ y y') (H₁ z z')
      let u := selectedV690Pair (selectedV690Pair
        (p ⋙ CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd (S.hom a b) (H₁ x x'))
        (p ⋙ CategoryTheory.Prod.snd _ _)) q
      exact selectedV795Tail (E := S.hom a b) e _ _ rfl (selectedV795Pre e u (ih x'))


theorem selectedV795Exchange (x x' x'' y y' y'' : List W) :
    (selectedV690Pair (CategoryTheory.Prod.fst (H₁ x x' × H₁ y y') (H₁ x' x'' × H₁ y' y'') ⋙ J₁ x x' y y')
      (CategoryTheory.Prod.snd _ _ ⋙ J₁ x' x'' y' y'') ⋙ V₁ (x ++ y) (x' ++ y') (x'' ++ y'')) =
    (selectedV690Pair
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
        (CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.fst _ _) ⋙ V₁ x x' x'')
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
        (CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.snd _ _) ⋙ V₁ y y' y'') ⋙ J₁ x x'' y y'') := by
  induction x generalizing x' x'' <;> cases x' <;> cases x''
  · rfl
  · exact selectedV795Empty (fun t => nomatch t.2.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.1.1.as)
  · exact selectedV795Empty (fun t => nomatch t.2.1.as)
  · rename_i a x ih b x' c x''
    let p := CategoryTheory.Prod.fst ((S.hom a b × H₁ x x') × H₁ y y')
      ((S.hom b c × H₁ x' x'') × H₁ y' y'')
    let q := CategoryTheory.Prod.snd ((S.hom a b × H₁ x x') × H₁ y y')
      ((S.hom b c × H₁ x' x'') × H₁ y' y'')
    apply selectedV795Pair
    · rfl
    · exact congrArg (fun F => selectedV690Pair
        (selectedV690Pair (p ⋙ CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
          (p ⋙ CategoryTheory.Prod.snd _ _))
        (selectedV690Pair (q ⋙ CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
          (q ⋙ CategoryTheory.Prod.snd _ _)) ⋙ F) (ih x' x'')
end Words

/- All nine endpoints, with explicit composability evidence for the string. -/
structure SelectedV795Point where
  idx : Fin 9

abbrev SelectedV795Tag := Fin 9 × Fin 9
abbrev SelectedV795At (i : SelectedV795Tag) := SelectedV688Vertex i.1 i.2
abbrev SelectedV795Letter := Σ i : SelectedV795Tag, SelectedV795At i

def selectedV795Chain : Fin 9 → Fin 9 → List SelectedV795Letter → Prop
  | a,b,[] => a = b
  | a,b,x :: xs => a = x.1.1 ∧ selectedV795Chain x.1.2 b xs

theorem selectedV795Append {x y : List SelectedV795Letter} {a b c : Fin 9}
    (f : selectedV795Chain a b x) (g : selectedV795Chain b c y) :
    selectedV795Chain a c (x ++ y) := by
  induction x generalizing a with
  | nil =>
    change a = b at f
    subst a
    exact g
  | cons u x ih => exact ⟨f.1,ih f.2⟩

instance selectedV795Category : Category.{0} SelectedV795Point where
  Hom A B := {x : List SelectedV795Letter // selectedV795Chain A.idx B.idx x}
  id _ := ⟨[],rfl⟩
  comp f g := ⟨f.val ++ g.val,selectedV795Append f.property g.property⟩
  id_comp _ := Subtype.ext rfl
  comp_id f := Subtype.ext (List.append_nil f.val)
  assoc f g h := Subtype.ext (List.append_assoc f.val g.val h.val)

variable (S : SelectedV691Strict SelectedV795Letter)

def selectedV795Each (P Q : SelectedV795Point) : SelectedV691Strict (P ⟶ Q) where
  hom f g := selectedV795Hom S f.val g.val
  unit f := selectedV795Id S f.val
  comp f g h := selectedV795V S f.val g.val h.val
  leftUnit f g := selectedV795Left S f.val g.val
  rightUnit f g := selectedV795Right S f.val g.val
  assoc f g h i := selectedV795Assoc S f.val g.val h.val i.val

def selectedV795Outer {P Q R : SelectedV795Point} (f f' : P ⟶ Q) (g g' : Q ⟶ R) :
    ((selectedV795Each S P Q).hom f f' × (selectedV795Each S Q R).hom g g') ⥤
      (selectedV795Each S P R).hom (f ≫ g) (f' ≫ g') :=
  selectedV795Join S f.val f'.val g.val g'.val

theorem selectedV795Strict :
    selectedV794Laws (selectedV795Each S) (@selectedV795Outer S) selectedV794Exact := by
  refine ⟨?_,?_,?_,?_,?_⟩
  · intro P Q R f g
    exact selectedV795JoinId S f.val g.val
  · intro P Q f f'
    exact HEq.rfl
  · intro P Q f f'
    exact selectedV795JoinRight S f.val f'.val
  · intro P Q R U f f' g g' h h'
    exact selectedV795JoinAssoc S f.val f'.val g.val g'.val h.val h'.val
  · intro P Q R f f' f'' g g' g''
    exact heq_of_eq (selectedV795Exchange S f.val f'.val f''.val g.val g'.val g''.val)


section Blocks
local notation "At₁" => SelectedV795At
local notation "Tag₁" => SelectedV795Tag

def selectedV795Dec (i j : Tag₁) : Decidable (i = j) := inferInstance

theorem selectedV795Self (i : Tag₁) : selectedV795Dec i i = isTrue rfl :=
  Subsingleton.elim _ _

def selectedV795Block {i j : Tag₁} (d : Decidable (i = j))
    (x : At₁ i) (y : At₁ j) : Cat.{0,0} := by
  cases d with
  | isFalse => exact selectedV795Void
  | isTrue h =>
    subst j
    exact (selectedV691Global i.1 i.2).hom x y

def selectedV795BlockId {i : Tag₁} (d : Decidable (i = i)) (x : At₁ i) :
    selectedV795Block d x x := by
  cases d with
  | isTrue => exact (selectedV691Global i.1 i.2).unit x
  | isFalse h => exact False.elim (h rfl)

def selectedV795BlockComp {i j k : Tag₁} (d : Decidable (i = j))
    (e : Decidable (j = k)) (r : Decidable (i = k)) (x : At₁ i) (y : At₁ j) (z : At₁ k) :
    (selectedV795Block d x y × selectedV795Block e y z) ⥤ selectedV795Block r x z := by
  cases d with
  | isFalse => exact selectedV795Absurd (fun t => nomatch t.1.as)
  | isTrue h =>
    subst j
    cases e with
    | isFalse => exact selectedV795Absurd (fun t => nomatch t.2.as)
    | isTrue h =>
      subst k
      cases r with
      | isFalse bad => exact False.elim (bad rfl)
      | isTrue => exact (selectedV691Global i.1 i.2).comp x y z

def selectedV795B (x y : SelectedV795Letter) :=
  selectedV795Block (selectedV795Dec x.1 y.1) x.2 y.2

def selectedV795BI (x : SelectedV795Letter) : selectedV795B x x :=
  selectedV795BlockId (selectedV795Dec x.1 x.1) x.2

def selectedV795BV (x y z : SelectedV795Letter) :
    (selectedV795B x y × selectedV795B y z) ⥤ selectedV795B x z :=
  selectedV795BlockComp (selectedV795Dec x.1 y.1) (selectedV795Dec y.1 z.1)
    (selectedV795Dec x.1 z.1) x.2 y.2 z.2

theorem selectedV795Mismatch {i j : Tag₁} {x : At₁ i} {y : At₁ j}
    (h : i ≠ j) (u : selectedV795B ⟨i,x⟩ ⟨j,y⟩) : False := by
  change selectedV795Block (selectedV795Dec i j) x y at u
  rw [show selectedV795Dec i j = isFalse h from Subsingleton.elim _ _] at u
  exact nomatch u.as

def selectedV795Diagonal (i : Tag₁) (d : Decidable (i = i)) : SelectedV691Strict (At₁ i) where
  hom := selectedV795Block d
  unit := selectedV795BlockId d
  comp := selectedV795BlockComp d d d
  leftUnit := by
    cases d with
    | isFalse h => exact False.elim (h rfl)
    | isTrue => exact (selectedV691Global i.1 i.2).leftUnit
  rightUnit := by
    cases d with
    | isFalse h => exact False.elim (h rfl)
    | isTrue => exact (selectedV691Global i.1 i.2).rightUnit
  assoc := by
    cases d with
    | isFalse h => exact False.elim (h rfl)
    | isTrue => exact (selectedV691Global i.1 i.2).assoc

def selectedV795Letters : SelectedV691Strict SelectedV795Letter where
  hom := selectedV795B
  unit := selectedV795BI
  comp := selectedV795BV
  leftUnit := by
    rintro ⟨i,x⟩ ⟨j,y⟩
    by_cases h : i = j
    · subst j
      exact (selectedV795Diagonal i (selectedV795Dec i i)).leftUnit x y
    · exact selectedV795Empty (fun u => selectedV795Mismatch (x := x) (y := y) h u)
  rightUnit := by
    rintro ⟨i,x⟩ ⟨j,y⟩
    by_cases h : i = j
    · subst j
      exact (selectedV795Diagonal i (selectedV795Dec i i)).rightUnit x y
    · exact selectedV795Empty (fun u => selectedV795Mismatch (x := x) (y := y) h u)
  assoc := by
    rintro ⟨i,x⟩ ⟨j,y⟩ ⟨k,z⟩ ⟨l,w⟩
    by_cases h : i = j
    · subst j
      by_cases h : i = k
      · subst k
        by_cases h : i = l
        · subst l
          exact (selectedV795Diagonal i (selectedV795Dec i i)).assoc x y z w
        · exact selectedV795Empty (fun u => selectedV795Mismatch (x := z) (y := w) h u.2)
      · exact selectedV795Empty (fun u => selectedV795Mismatch (x := y) (y := z) h u.1.2)
    · exact selectedV795Empty (fun u => selectedV795Mismatch (x := x) (y := y) h u.1.1)

theorem selectedV795BlockEq {i : Tag₁} (x y : At₁ i) :
    selectedV795Letters.hom ⟨i,x⟩ ⟨i,y⟩ = (selectedV691Global i.1 i.2).hom x y := by
  change selectedV795Block (selectedV795Dec i i) x y = _
  rw [selectedV795Self]
  rfl
end Blocks

theorem selectedV795Global :
    selectedV794Laws (selectedV795Each selectedV795Letters) (@selectedV795Outer selectedV795Letters)
      selectedV794Exact ∧
    selectedV794Laws (selectedV795Each selectedV795Letters) (@selectedV795Outer selectedV795Letters)
      selectedV794Pointwise :=
  ⟨selectedV795Strict selectedV795Letters,
    (selectedV794StrictIff _ _).mp (selectedV795Strict selectedV795Letters)⟩

variable {a b : Fin 9}

def selectedV795Single (A : SelectedV688Vertex a b) :
    (⟨a⟩ : SelectedV795Point) ⟶ (⟨b⟩ : SelectedV795Point) :=
  ⟨[⟨(a,b),A⟩],⟨rfl,rfl⟩⟩

theorem selectedV795Recover (A B : SelectedV688Vertex a b) :
    (selectedV795Each selectedV795Letters ⟨a⟩ ⟨b⟩).hom (selectedV795Single A) (selectedV795Single B) =
      Cat.of ((selectedV691Global a b).hom A B × Discrete PUnit) :=
  congrArg (fun D : Cat.{0,0} => Cat.of (D × Discrete PUnit))
    (selectedV795BlockEq (i := (a,b)) A B)


section Boundaries
variable {W : Type} (T : SelectedV691Strict W)
local notation "H₂" => selectedV795Hom T
local notation "J₂" => selectedV795Join T

theorem selectedV795Fill (x y z w : List W)
    (u u' : H₂ x y) (v v' : H₂ z w) :
    Nonempty ((J₂ x y z w).obj (u,v) ⟶ (J₂ x y z w).obj (u',v')) ↔
    Nonempty (u ⟶ u') ∧ Nonempty (v ⟶ v') := by
  constructor
  · induction x generalizing y with
    | nil =>
      cases y with
      | nil => exact fun h => ⟨⟨eqToHom (Subsingleton.elim (α := Discrete PUnit) u u')⟩,h⟩
      | cons => exact nomatch u.as
    | cons a x ih =>
      cases y with
      | nil => exact nomatch u.as
      | cons b y =>
        rintro ⟨f⟩
        obtain ⟨⟨i⟩,j⟩ := ih y u.2 u'.2 ⟨f.2⟩
        exact ⟨⟨(f.1,i)⟩,j⟩
  · rintro ⟨⟨i⟩,⟨j⟩⟩
    exact ⟨(J₂ x y z w).map (i ×ₘ j)⟩

theorem selectedV795Reflect (x y z w : List W)
    {u u' : H₂ x y} {v v' : H₂ z w} (f : u ⟶ u') (g : v ⟶ v') :
    IsIso ((J₂ x y z w).map (f ×ₘ g)) ↔ IsIso f ∧ IsIso g := by
  induction x generalizing y with
  | nil =>
    cases y with
    | nil =>
      haveI : IsIso f := by
        have e : f = eqToHom (Subsingleton.elim (α := Discrete PUnit) u u') :=
          Subsingleton.elim (α := (show Discrete PUnit from u) ⟶ (show Discrete PUnit from u')) _ _
        rw [e]
        infer_instance
      exact ⟨fun h => ⟨inferInstance,h⟩,fun h => h.2⟩
    | cons => exact nomatch u.as
  | cons a x ih =>
    cases y with
    | nil => exact nomatch u.as
    | cons b y =>
      exact (selectedV699Product f.1 ((J₂ x y z w).map (f.2 ×ₘ g))).trans
        ((and_congr Iff.rfl (ih y f.2)).trans
          (and_assoc.symm.trans (and_congr (selectedV699Product f.1 f.2).symm Iff.rfl)))
end Boundaries

theorem selectedV795Five (A B : SelectedV688Vertex a b) (X Y : SelectedV685Global A.steps B.steps) :
    ∃ (U V : (selectedV795Each selectedV795Letters ⟨a⟩ ⟨b⟩).hom
      (selectedV795Single A) (selectedV795Single B)), Nonempty ((X ⟶ Y) ≃ (U ⟶ V)) := by
  rw [selectedV795Recover]
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) X Y
  let O : Discrete PUnit := ⟨PUnit.unit⟩
  refine ⟨((selectedV688GlobalSingle A B).obj X,O),((selectedV688GlobalSingle A B).obj Y,O),
    ⟨e.trans ?_⟩⟩
  exact { toFun := fun f => (f,𝟙 O)
          invFun := fun f => f.1
          left_inv := fun _ => rfl
          right_inv := fun _ => _root_.Prod.ext rfl (Subsingleton.elim (α := O ⟶ O) _ _) }

theorem selectedV795NoFill (A : SelectedV688Vertex a b) :
    ∃ U V : (selectedV795Each selectedV795Letters ⟨a⟩ ⟨b⟩).hom
      (selectedV795Single A) (selectedV795Single A),
      (¬ Nonempty (U ⟶ V)) ∧ (¬ Nonempty (V ⟶ U)) := by
  rw [selectedV795Recover]
  obtain ⟨X,Y,_,h,k⟩ := selectedV685SelfGlobalObstruction A.steps
  let O : Discrete PUnit := ⟨PUnit.unit⟩
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := A) X Y
  obtain ⟨d⟩ := selectedV691GlobalRecovery (A := A) (B := A) Y X
  exact ⟨((selectedV688GlobalSingle A A).obj X,O),((selectedV688GlobalSingle A A).obj Y,O),
    fun ⟨f⟩ => h ⟨e.symm f.1⟩,fun ⟨f⟩ => k ⟨d.symm f.1⟩⟩

theorem selectedV795Directed (A : SelectedV688Vertex a b) :
    ∃ (U V : (selectedV795Each selectedV795Letters ⟨a⟩ ⟨b⟩).hom
      (selectedV795Single A) (selectedV795Single A)), Nonempty (U ⟶ V) ∧ ¬ Nonempty (V ⟶ U) := by
  rw [selectedV795Recover]
  let X := selectedV685SelfGlobal A.steps
  let L : SelectedV685Global A.steps A.steps := fun t => selectedV695Before (X t)
  let R : SelectedV685Global A.steps A.steps := fun t => selectedV695After (X t)
  let f : L ⟶ R := fun t => selectedV695Move (X t)
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := A) L R
  obtain ⟨d⟩ := selectedV691GlobalRecovery (A := A) (B := A) R L
  let O : Discrete PUnit := ⟨PUnit.unit⟩
  refine ⟨((selectedV688GlobalSingle A A).obj L,O),((selectedV688GlobalSingle A A).obj R,O),
    ⟨(e f,𝟙 O)⟩,?_⟩
  rintro ⟨g⟩
  have hq : Nonempty SelectedV623Flag := Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨q⟩ := hq
  have hg : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  obtain ⟨k⟩ := hg
  let J := selectedV688GlobalSingle A A
  let K := selectedV722Comparison A A
  have rigid : ∀ {U : SelectedV685Global A.steps A.steps} (u : U ⟶ U), u = 𝟙 U := by
    intro U u
    apply (selectedV688SingleHomEquiv selectedV688GlobalH (PUnit.unit : A ⟶ A) U U).injective
    change J.map u = J.map (𝟙 U)
    apply ((selectedV723Full A A).homEquiv (X := J.obj U) (Y := J.obj U)).injective
    change K.map (J.map u) = K.map (J.map (𝟙 U))
    exact (selectedV723End A A _).trans (selectedV723End A A _).symm
  have hi : IsIso f := ⟨⟨d.symm g.1,rigid _,rigid _⟩⟩
  exact Nat.one_ne_zero ((selectedV695MoveWeight (X q) k.1).symm.trans
    ((selectedV699Global f).mp hi q k.1))

#print axioms selectedV795Void
#print axioms selectedV795One
#print axioms selectedV795Absurd
#print axioms selectedV795Empty
#print axioms selectedV795Pair
#print axioms selectedV795Tail
#print axioms selectedV795Pre
#print axioms selectedV795Hom
#print axioms selectedV795Id
#print axioms selectedV795V
#print axioms selectedV795OneEq
#print axioms selectedV795Left
#print axioms selectedV795Right
#print axioms selectedV795Assoc
#print axioms selectedV795Local
#print axioms selectedV795Join
#print axioms selectedV795JoinId
#print axioms selectedV795JoinRight
#print axioms selectedV795VoidHEq
#print axioms selectedV795JoinAssoc
#print axioms selectedV795Exchange
#print axioms SelectedV795Point
#print axioms SelectedV795Tag
#print axioms SelectedV795At
#print axioms SelectedV795Letter
#print axioms selectedV795Chain
#print axioms selectedV795Append
#print axioms selectedV795Category
#print axioms selectedV795Each
#print axioms selectedV795Outer
#print axioms selectedV795Strict
#print axioms selectedV795Dec
#print axioms selectedV795Self
#print axioms selectedV795Block
#print axioms selectedV795BlockId
#print axioms selectedV795BlockComp
#print axioms selectedV795B
#print axioms selectedV795BI
#print axioms selectedV795BV
#print axioms selectedV795Mismatch
#print axioms selectedV795Diagonal
#print axioms selectedV795Letters
#print axioms selectedV795BlockEq
#print axioms selectedV795Global
#print axioms selectedV795Single
#print axioms selectedV795Recover
#print axioms selectedV795Fill
#print axioms selectedV795Reflect
#print axioms selectedV795Five
#print axioms selectedV795NoFill
#print axioms selectedV795Directed
end
end KUOS.Architecture.QiC60SharedEdgeV795
