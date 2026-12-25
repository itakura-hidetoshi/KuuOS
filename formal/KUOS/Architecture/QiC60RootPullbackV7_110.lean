import KUOS.Architecture.QiC60IntrinsicRecoveryV7_109

/-! Synchronisation over the full root list. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV7108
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
set_option maxHeartbeats 5000000
noncomputable section




local notation "D₉" => selectedV7103Omega
local notation "Z₉" => SelectedV7103Cell
variable {a b : Fin 9}


local notation "W₁" => SelectedV7109Total
local notation "B₁" => selectedV7109Ops
local notation "J₁" => SelectedV7103Pair × List SelectedV7102Root

def selectedV7110Native (x : Z₉) : J₁ := (x.ends,selectedV7109Roots x)
def selectedV7110Frame (u : W₁) : J₁ :=
  ((u.left.base.idx,u.right.base.idx),selectedV7106Roots u.src)

theorem selectedV7110Higher (i : Nat) (c : Bool) (u : W₁) :
    selectedV7110Frame ((B₁).face (i+1) c u) = selectedV7110Frame u := by
  cases i with
  | zero =>
    cases c
    · rfl
    · exact _root_.Prod.ext rfl (selectedV7109Lock u).2.symm
  | succ i => rfl

structure SelectedV7110Cell where
  frame : W₁
  five : Z₉
  sync : selectedV7110Frame frame = selectedV7110Native five

local notation "T₁" => SelectedV7110Cell

theorem selectedV7110Joint {x y : T₁} (p : x.frame = y.frame) (q : x.five = y.five) : x = y := by
  cases x
  cases y
  cases p
  cases q
  rfl

def selectedV7110Face (i : Nat) (c : Bool) (x : T₁) : T₁ := by
  refine ⟨(B₁).face i c x.frame,(D₉).face i c x.five,?_⟩
  cases i with
  | zero =>
    have p := congrArg _root_.Prod.fst x.sync
    have l := congrArg _root_.Prod.fst p
    have r := congrArg _root_.Prod.snd p
    cases c
    · exact _root_.Prod.ext (_root_.Prod.ext l l) rfl
    · exact _root_.Prod.ext (_root_.Prod.ext r r) rfl
  | succ i =>
    exact (selectedV7110Higher i c x.frame).trans
      (x.sync.trans (_root_.Prod.ext rfl (selectedV7109Stable i c x.five).symm))

def selectedV7110Append (x y : J₁) : J₁ := ((x.1.1,y.1.2),x.2 ++ y.2)

theorem selectedV7110Outer (x y : W₁) (h : selectedV7109Match 0 x y) :
    selectedV7110Frame ((B₁).mul 0 x y) =
      selectedV7110Append (selectedV7110Frame x) (selectedV7110Frame y) := by
  obtain ⟨P,Q,f,g,u⟩ := x
  obtain ⟨R,S,r,s,v⟩ := y
  have e : Q = R := (selectedV7109OuterIff _ _).mp h
  subst R
  rw [selectedV7109OuterOp]
  exact _root_.Prod.ext rfl (selectedV7106Join f r)

theorem selectedV7110Closed (i : Nat) (x y : T₁)
    (p : selectedV7109Match i x.frame y.frame)
    (q : selectedV7103Face i true x.five = selectedV7103Face i false y.five) :
    selectedV7110Frame ((B₁).mul i x.frame y.frame) =
      selectedV7110Native ((D₉).mul i x.five y.five) := by
  rw [selectedV7103On i _ _ q]
  cases i with
  | zero =>
    rw [selectedV7110Outer _ _ p,x.sync,y.sync]
    refine _root_.Prod.ext rfl ?_
    change x.five.word.map Sigma.fst ++ y.five.word.map Sigma.fst = (x.five.word ++ y.five.word).map Sigma.fst
    rw [List.map_append]
  | succ i =>
    have e : (B₁).face (i+1) false ((B₁).mul (i+1) x.frame y.frame) = (B₁).face (i+1) false x.frame := (selectedV7109Ends (i+1) x.frame y.frame p).1
    rw [← selectedV7110Higher i false ((B₁).mul (i+1) x.frame y.frame),e,
      selectedV7110Higher,x.sync]
    exact _root_.Prod.ext rfl (selectedV7102Aligned i _ _ (congrArg SelectedV7103Cell.word q)).1.symm

def selectedV7110Ops : SelectedV7102Ops T₁ := by
  classical
  exact ⟨selectedV7110Face,fun i x y =>
    if p : selectedV7110Face i true x = selectedV7110Face i false y then
      ⟨(B₁).mul i x.frame y.frame,(D₉).mul i x.five y.five,
        selectedV7110Closed i x y (congrArg SelectedV7110Cell.frame p)
          (congrArg SelectedV7110Cell.five p)⟩ else x⟩

theorem selectedV7110Left :
    SelectedV7102Map selectedV7110Ops B₁ SelectedV7110Cell.frame := by
  refine ⟨fun _ _ _ => rfl,?_⟩
  intro i x y h
  change selectedV7110Face i true x = selectedV7110Face i false y at h
  simp only [selectedV7110Ops,dif_pos h]

theorem selectedV7110Right :
    SelectedV7102Map selectedV7110Ops D₉ SelectedV7110Cell.five := by
  refine ⟨fun _ _ _ => rfl,?_⟩
  intro i x y h
  change selectedV7110Face i true x = selectedV7110Face i false y at h
  simp only [selectedV7110Ops,dif_pos h]

def SelectedV7110Coord : Bool → Type
  | false => W₁
  | true => Z₉

def selectedV7110Proj : ∀ b, T₁ → SelectedV7110Coord b
  | false => SelectedV7110Cell.frame
  | true => SelectedV7110Cell.five

def selectedV7110Factor : ∀ b, SelectedV7102Ops (SelectedV7110Coord b)
  | false => B₁
  | true => D₉

theorem selectedV7110Strict : SelectedV7102Strict selectedV7110Ops := by
  constructor
  · intro m
    have h : ∀ s, SelectedV7102Map selectedV7110Ops (selectedV7110Factor s) (selectedV7110Proj s)
      | false => selectedV7110Left
      | true => selectedV7110Right
    apply selectedV7100Reflect selectedV7110Proj (fun s => selectedV7102Part (selectedV7110Factor s) m)
      (fun _ _ k => selectedV7110Joint (k false) (k true))
    · intro s
      cases s
      · exact selectedV7109Strict.laws m
      · exact selectedV7103Global.laws m
    · exact ⟨fun s i => (h s).face i.val,fun s i => (h s).mul i.val⟩
    · intro i x y k
      exact dif_neg (show ¬ selectedV7110Face i.val true x = selectedV7110Face i.val false y from k)
  · intro x
    obtain ⟨m,p⟩ := selectedV7109Strict.finite x.frame
    obtain ⟨n,q⟩ := selectedV7103Global.finite x.five
    exact ⟨max m n,fun i h c => selectedV7110Joint (p i (by omega) c) (q i (by omega) c)⟩

theorem selectedV7110Pullback {X : Type} (D : SelectedV7102Ops X)
    (f : X → W₁) (g : X → Z₉) (p : SelectedV7102Map D B₁ f) (q : SelectedV7102Map D D₉ g)
    (h : ∀ x, selectedV7110Frame (f x) = selectedV7110Native (g x)) :
    ∃! k : X → T₁, SelectedV7102Map D selectedV7110Ops k ∧
      (∀ x, (k x).frame = f x) ∧ ∀ x, (k x).five = g x := by
  let k : X → T₁ := fun x => ⟨f x,g x,h x⟩
  have a (i : Nat) (c : Bool) (x : X) :
      k (D.face i c x) = selectedV7110Ops.face i c (k x) :=
    selectedV7110Joint (p.face i c x) (q.face i c x)
  refine ⟨k,⟨⟨a,?_⟩,fun _ => rfl,fun _ => rfl⟩,?_⟩
  · intro i x y e
    have t := (a i true x).symm.trans ((congrArg k e).trans (a i false y))
    exact selectedV7110Joint ((p.mul i x y e).trans (selectedV7110Left.mul i _ _ t).symm)
      ((q.mul i x y e).trans (selectedV7110Right.mul i _ _ t).symm)
  · intro l r
    funext x
    exact selectedV7110Joint (r.2.1 x) (r.2.2 x)

section Five
variable (A B : SelectedV688Vertex a b) (d : Nat)
local notation "G₁" => selectedV7101Global A B

def selectedV7110Anchor (ρ : SelectedV7106Frame) : SelectedV7106Frame :=
  Function.update ρ (a,b) (fun _ => (A,B,d))

def selectedV7110Path (ρ : SelectedV7106Frame) :=
  selectedV7109Path ((selectedV7106Functor (selectedV7110Anchor A B d ρ)).map (selectedV795Single A))

def selectedV7110Cell (ρ : SelectedV7106Frame) (u : SelectedV7101Arrow G₁) : T₁ := by
  refine ⟨selectedV7110Path A B d ρ,selectedV7109Cell A B d u,?_⟩
  refine _root_.Prod.ext rfl ?_
  change [selectedV7106Anchor (selectedV7110Anchor A B d ρ) ⟨(a,b),A⟩] =
    [SelectedV7102Root.mk a b A B d]
  simp [selectedV7106Anchor,selectedV7110Anchor]

theorem selectedV7110Fixed (ρ : SelectedV7106Frame) (c : Bool) :
    (B₁).face (d+1) c (selectedV7110Path A B d ρ) = selectedV7110Path A B d ρ := by
  cases d with
  | zero => cases c <;> rfl
  | succ k => exact (selectedV7109Globular 1 (k+2) (by omega) c false (selectedV7110Path A B (k+1) ρ)).2

theorem selectedV7110Boundary (ρ : SelectedV7106Frame) {u v : G₁} (f : u ⟶ v) (c : Bool) :
    selectedV7110Ops.face (d+1) c (selectedV7110Cell A B d ρ ⟨u,v,f⟩) =
      selectedV7110Cell A B d ρ (selectedV7101Id G₁ (if c then v else u)) :=
  selectedV7110Joint (selectedV7110Fixed A B d ρ c) (selectedV7109Face A B d f c)

theorem selectedV7110Nonunit (ρ : SelectedV7106Frame) {u v : G₁} (f : u ⟶ v) :
    selectedV7110Ops.face (d+1) false (selectedV7110Cell A B d ρ ⟨u,v,f⟩) =
      selectedV7110Cell A B d ρ ⟨u,v,f⟩ ↔
    selectedV7101Id G₁ u = (⟨u,v,f⟩ : SelectedV7101Arrow G₁) := by
  exact ⟨fun h => (selectedV7109Nonunit A B d f).mp (congrArg SelectedV7110Cell.five h),
    fun h => (selectedV7110Boundary A B d ρ f false).trans (congrArg (selectedV7110Cell A B d ρ) h)⟩

def SelectedV7110Slice (ρ : SelectedV7106Frame) (u v : G₁) :=
  {x : T₁ // x.frame = selectedV7110Path A B d ρ ∧
    selectedV7110Ops.face (d+1) false x = selectedV7110Cell A B d ρ (selectedV7101Id G₁ u) ∧
    selectedV7110Ops.face (d+1) true x = selectedV7110Cell A B d ρ (selectedV7101Id G₁ v)}

def selectedV7110Decode (ρ : SelectedV7106Frame) (u v : G₁) :
    SelectedV7110Slice A B d ρ u v ≃
      SelectedV7103Hom (selectedV7109Point A B d u) (selectedV7109Point A B d v) := by
  let F : SelectedV7110Slice A B d ρ u v →
      SelectedV7103Hom (selectedV7109Point A B d u) (selectedV7109Point A B d v) :=
    fun z => ⟨z.val.five,congrArg SelectedV7110Cell.five z.property.2.1,
      congrArg SelectedV7110Cell.five z.property.2.2⟩
  refine Equiv.ofBijective F ⟨?_,?_⟩
  · intro x y p
    exact Subtype.ext (selectedV7110Joint (x.property.1.trans y.property.1.symm) (congrArg Subtype.val p))
  · intro y
    obtain ⟨f,rfl⟩ := (selectedV7109Full A B d u v).2 y
    exact ⟨⟨selectedV7110Cell A B d ρ ⟨u,v,f⟩,rfl,selectedV7110Boundary A B d ρ f false,
      selectedV7110Boundary A B d ρ f true⟩,rfl⟩

theorem selectedV7110Five (ρ : SelectedV7106Frame) (U V : SelectedV685Global A.steps B.steps) :
    Nonempty ((U ⟶ V) ≃ SelectedV7110Slice A B d ρ
      ((selectedV688GlobalSingle A B).obj U) ((selectedV688GlobalSingle A B).obj V)) := by
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) U V
  let F := selectedV688GlobalSingle A B
  exact ⟨(e.trans (Equiv.ofBijective _ (selectedV7109Full A B d (F.obj U) (F.obj V)))).trans
    (selectedV7110Decode A B d ρ _ _).symm⟩
end Five

section Fibre
open Simplicial SSet MonoidalCategory
attribute [local instance] selectedV7109Group
variable {C : Type} [Category.{0} C] {x y : C}
local notation "V₁" => selectedV7109Value
local notation "M₁" => SelectedV7109Fibre
local notation "N₁" => selectedV7109Mapping
local notation "S₁" => selectedV7107Space

theorem selectedV7110Thin {u v : M₁ x y} (p q : u ⟶ v) : p = q :=
  selectedV7109Unique p q

theorem selectedV7110Ext {n : Nat} {u v : ComposableArrows (M₁ x y) n}
    (e : ∀ i, u.obj i = v.obj i) : u = v := by
  refine CategoryTheory.Functor.ext e ?_
  intros
  exact selectedV7110Thin _ _

theorem selectedV7110Const {n : Nat} (u : ComposableArrows (M₁ x y) n)
    (i : Fin (n+1)) : V₁ (u.obj 0) = V₁ (u.obj i) :=
  selectedV7109Equal (u.map (homOfLE (Fin.zero_le i)))

def selectedV7110Read (x y : C) : N₁ x y ⟶ S₁ (x ⟶ y) where
  app _ := TypeCat.ofHom (fun u => V₁ (u.obj 0))
  naturality _ _ f := by
    apply ConcreteCategory.hom_ext
    intro u
    exact (selectedV7110Const u (f.unop.toOrderHom 0)).symm

def selectedV7110Write (x y : C) : S₁ (x ⟶ y) ⟶ N₁ x y where
  app _ := TypeCat.ofHom (fun f => (Functor.const _).obj (selectedV7109Section f))
  naturality _ _ _ := rfl

theorem selectedV7110Retract (x y : C) :
    selectedV7110Write x y ≫ selectedV7110Read x y = 𝟙 _ := by
  apply SSet.hom_ext
  intro n
  apply ConcreteCategory.hom_ext
  intro f
  exact selectedV7109ValueSection f

def selectedV7110At (u : M₁ x y) (j : Fin 2) :=
  if j = 0 then selectedV7109Section (V₁ u) else u

theorem selectedV7110AtValue (u : M₁ x y) (j : Fin 2) :
    V₁ (selectedV7110At u j) = V₁ u := by
  unfold selectedV7110At
  split
  · exact selectedV7109ValueSection _
  · rfl

def selectedV7110Line {n : Nat} (u : ComposableArrows (M₁ x y) n)
    (t : Fin (n+1) → Fin 2) : ComposableArrows (M₁ x y) n where
  obj i := selectedV7110At (u.obj i) (t i)
  map {i j} f := selectedV7109Lift ((selectedV7110AtValue (u.obj i) (t i)).trans
    ((selectedV7109Equal (u.map f)).trans (selectedV7110AtValue (u.obj j) (t j)).symm))
  map_id _ := selectedV7110Thin _ _
  map_comp _ _ := selectedV7110Thin _ _

def selectedV7110Cylinder (x y : C) : N₁ x y ⊗ Δ[1] ⟶ N₁ x y where
  app _ := TypeCat.ofHom (fun u => selectedV7110Line u.1 (SSet.stdSimplex.objEquiv u.2).toOrderHom)
  naturality _ _ _ := by
    apply ConcreteCategory.hom_ext
    intro u
    exact selectedV7110Ext (fun _ => rfl)

def selectedV7110Contract (x y : C) :
    SSet.Homotopy (selectedV7110Read x y ≫ selectedV7110Write x y) (𝟙 (N₁ x y)) where
  h := selectedV7110Cylinder x y
  h₀ := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro u
    refine selectedV7110Ext ?_
    intro i
    exact congrArg selectedV7109Section (selectedV7110Const u i).symm
  h₁ := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro u
    exact selectedV7110Ext (fun _ => rfl)
  rel := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro u
    exact False.elim u.1.2

def selectedV7110Discrete {X Y : Type} (f : X → Y) : S₁ X ⟶ S₁ Y where
  app _ := TypeCat.ofHom f
  naturality _ _ _ := rfl

theorem selectedV7110Mapping {X : Type} (x y : C) (e : X ≃ (x ⟶ y)) :
    ∃ f : S₁ X ⟶ N₁ x y, ∃ g : N₁ x y ⟶ S₁ X,
      f ≫ g = 𝟙 _ ∧ Nonempty (SSet.Homotopy (g ≫ f) (𝟙 _)) := by
  refine ⟨selectedV7110Discrete e ≫ selectedV7110Write x y,
    selectedV7110Read x y ≫ selectedV7110Discrete e.symm,?_,?_⟩
  · rw [Category.assoc,← Category.assoc (selectedV7110Write x y),selectedV7110Retract,Category.id_comp]
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro z
    exact e.symm_apply_apply z
  · have p : selectedV7110Discrete e.symm ≫ selectedV7110Discrete e = 𝟙 _ := by
      apply SSet.hom_ext
      intro n
      apply ConcreteCategory.hom_ext
      intro z
      exact e.apply_symm_apply z
    rw [Category.assoc,← Category.assoc (selectedV7110Discrete e.symm),p,Category.id_comp]
    exact ⟨selectedV7110Contract x y⟩

theorem selectedV7110RezkFive (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps) (d : Nat) :
    ∃ p q : SelectedV7103Object (d+1), ∃ f : S₁ (U ⟶ V) ⟶ N₁ p q,
      ∃ g : N₁ p q ⟶ S₁ (U ⟶ V), f ≫ g = 𝟙 _ ∧ Nonempty (SSet.Homotopy (g ≫ f) (𝟙 _)) := by
  obtain ⟨p,q,⟨e⟩⟩ := selectedV7109Five A B d U V
  exact ⟨p,q,selectedV7110Mapping p q (e.trans (selectedV7105Decode _ p q))⟩
end Fibre

section Globular
open Simplicial
local notation "O₁" => SelectedV7103Object

theorem selectedV7110ObjectExt {i : Nat} {x y : O₁ i} (e : x.cell = y.cell) : x = y := by
  cases x
  cases y
  cases e
  rfl

def selectedV7110Low (i : Nat) (c : Bool) (x : Z₉) : O₁ i :=
  ⟨(D₉).face i c x,(selectedV7103Global.laws (i+1)).parallel (Fin.last i) false c x⟩

theorem selectedV7110Parallel {i j : Nat} (h : i < j) (c : Bool) {x y : O₁ j} (f : x ⟶ y) :
    selectedV7110Low i c x.cell = selectedV7110Low i c y.cell := by
  refine selectedV7110ObjectExt ?_
  change (D₉).face i c x.cell = (D₉).face i c y.cell
  refine (congrArg ((D₉).face i c) f.property.1.symm).trans (Eq.trans ?_ (congrArg ((D₉).face i c) f.property.2))
  exact (selectedV7105Globular D₉ selectedV7103Global i j h c false f.val).1.trans
    (selectedV7105Globular D₉ selectedV7103Global i j h c true f.val).1.symm

def selectedV7110Drop {i j : Nat} (h : i < j) (c : Bool) : O₁ j ⥤ O₁ i where
  obj x := selectedV7110Low i c x.cell
  map f := eqToHom (selectedV7110Parallel h c f)
  map_id _ := rfl
  map_comp _ _ := by simp

theorem selectedV7110Globe {i j k : Nat} (h : i < j) (l : j < k) (c d : Bool) :
    selectedV7110Drop l d ⋙ selectedV7110Drop h c = selectedV7110Drop (Nat.lt_trans h l) c := by
  refine CategoryTheory.Functor.ext (fun x => selectedV7110ObjectExt
    (selectedV7105Globular D₉ selectedV7103Global i j h c d x.cell).1) ?_
  intros
  simp [selectedV7110Drop]

def selectedV7110RezkMap {C D : Type} [Category.{0} C] [Category.{0} D] (F : C ⥤ D) :
    selectedV7109Rezk C ⟶ selectedV7109Rezk D where
  app n := CategoryTheory.nerveMap
    (F.mapComposableArrows n.unop.len).core
  naturality _ _ _ := rfl

theorem selectedV7110RezkGlobe {i j k : Nat} (h : i < j) (l : j < k) (c d : Bool) :
    selectedV7110RezkMap (selectedV7110Drop l d) ≫ selectedV7110RezkMap (selectedV7110Drop h c) =
      selectedV7110RezkMap (selectedV7110Drop (Nat.lt_trans h l) c) := by
  rw [← selectedV7110Globe h l c d]
  rfl

theorem selectedV7110RezkUnit {i : Nat} (F : ComposableArrows (O₁ i) 1) [IsIso F.hom] :
    Nonempty (ComposableArrows.mk₁ (𝟙 F.left) ≅ F) ∧
      ∀ G : ComposableArrows (O₁ i) 1, IsIso G.hom →
        Function.Bijective (fun e : F ≅ G => e.app 0) :=
  ⟨selectedV7109Essential F,fun G _ => selectedV7109Source F G⟩
end Globular

section Natural
open Simplicial SSet MonoidalCategory
variable {X Y U V : Type}
local notation "S₁" => selectedV7108Space

theorem selectedV7110Label {f g : S₁ X ⟶ S₁ Y} (p : SSet.mapπ₀ f = SSet.mapπ₀ g)
    (n : SimplexCategoryᵒᵖ) (z : (S₁ X).obj n) : (f.app n z).1 = (g.app n z).1 := by
  let t : n ⟶ Opposite.op ⦋0⦌ := (SimplexCategory.const ⦋0⦌ n.unop 0).op
  let w := (S₁ X).map t z
  have a (u : S₁ X ⟶ S₁ Y) : (u.app _ w).1 = (u.app n z).1 :=
    congrArg _root_.Prod.fst (ConcreteCategory.congr_hom (u.naturality t) z)
  rw [← a f,← a g]
  apply (selectedV7107Components Y).injective
  exact congrArg (SSet.mapπ₀ (selectedV7108Out Y))
    (congrFun p (SSet.π₀.mk (X := S₁ X) w))

def selectedV7110Blend (f g : S₁ X ⟶ S₁ Y) : S₁ X ⊗ Δ[1] ⟶ S₁ Y where
  app n := TypeCat.ofHom (fun z => ((f.app n z.1).1,fun k =>
    if (SSet.stdSimplex.objEquiv z.2).toOrderHom k = 0 then (f.app n z.1).2 k else (g.app n z.1).2 k))
  naturality n m t := by
    apply ConcreteCategory.hom_ext
    intro z
    have e (u : S₁ X ⟶ S₁ Y) : u.app m ((S₁ X).map t z.1) = (S₁ Y).map t (u.app n z.1) :=
      ConcreteCategory.congr_hom (u.naturality t) z.1
    have ef := congrArg _root_.Prod.fst (e f)
    refine _root_.Prod.ext ef ?_
    funext k
    change (if (SSet.stdSimplex.objEquiv z.2).toOrderHom (t.unop.toOrderHom k) = 0 then
      (f.app m ((S₁ X).map t z.1)).2 k else (g.app m ((S₁ X).map t z.1)).2 k) = _
    rw [e f,e g]
    rfl

def selectedV7110Homotopy {f g : S₁ X ⟶ S₁ Y} (p : SSet.mapπ₀ f = SSet.mapπ₀ g) :
    SSet.Homotopy f g where
  h := selectedV7110Blend f g
  h₀ := rfl
  h₁ := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro z
    exact _root_.Prod.ext (selectedV7110Label p n z) rfl
  rel := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro z
    exact False.elim z.1.2

theorem selectedV7110Square (a : X → U) (b : Y → V)
    {f g : S₁ X ⟶ S₁ Y} {r s : S₁ U ⟶ S₁ V}
    (p : selectedV7108Map a ≫ r = f ≫ selectedV7108Map b)
    (q : selectedV7108Map a ≫ s = g ≫ selectedV7108Map b) :
    (selectedV7108Map a ▷ Δ[1]) ≫ selectedV7110Blend r s =
      selectedV7110Blend f g ≫ selectedV7108Map b := by
  have h : (selectedV7108Map a ▷ Δ[1]) ≫ selectedV7110Blend r s =
      selectedV7110Blend (selectedV7108Map a ≫ r) (selectedV7108Map a ≫ s) := rfl
  rw [h,p,q]
  rfl

variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D) (E : SelectedV7102Ops Y)

structure SelectedV7110Coherent (F G : SelectedV7109Natural D E) where
  H : ∀ n, SSet.Homotopy (F.app n) (G.app n)
  order : ∀ n (a : SelectedV7104Order n),
    (selectedV7108Map (selectedV7104Restrict D a) ▷ Δ[1]) ≫ (H n).h =
      (H n).h ≫ selectedV7108Map (selectedV7104Restrict E a)
  cut : ∀ n, (selectedV7108Map (selectedV7105Cut D (n := n)) ▷ Δ[1]) ≫ (H n).h =
      (H (n+1)).h ≫ selectedV7108Map (selectedV7105Cut E (n := n))

theorem selectedV7110Coherent (F G : SelectedV7109Natural D E) :
    Nonempty (SelectedV7110Coherent D E F G) ↔
    ∀ n, SSet.mapπ₀ (F.app n) = SSet.mapπ₀ (G.app n) := by
  constructor
  · rintro ⟨u⟩ n
    funext c
    obtain ⟨x,rfl⟩ := SSet.π₀.mk_surjective c
    obtain ⟨e⟩ := selectedV7108Path (u.H n) x
    exact SSet.π₀.sound e
  · intro p
    exact ⟨⟨fun n => selectedV7110Homotopy (p n),
      fun n a => selectedV7110Square _ _ (F.order n a) (G.order n a),
      fun n => selectedV7110Square _ _ (F.cut n).symm (G.cut n).symm⟩⟩

include h in
theorem selectedV7110Universal (F : SelectedV7109Natural D E) :
    ∃! f : {f : X → Y // SelectedV7102Map D E f},
      Nonempty (SelectedV7110Coherent D E F
        (selectedV7109Promote D E (selectedV7105Act D E f.val f.property))) := by
  obtain ⟨f,p,q⟩ := selectedV7109UniversalMap D h E F
  exact ⟨f,(selectedV7110Coherent D E _ _).mpr p,
    fun g r => q g ((selectedV7110Coherent D E _ _).mp r)⟩
end Natural

section Comparison
open Simplicial SSet MonoidalCategory ComposableArrows
attribute [local instance] selectedV7109Group
variable {C : Type} [Category.{0} C] {x y : C}
local notation "N₁" => selectedV7109Mapping
local notation "S₁" => selectedV7107Space

-- Lift a prescribed pair of endpoint isomorphisms through evaluation.
theorem selectedV7110IsoLift (F : ComposableArrows C 1) (a : x ≅ F.left) (b : y ≅ F.right) :
    ∃! f : x ⟶ y, ∃ e : mk₁ f ≅ F, app' e.hom 0 = a.hom ∧ app' e.hom 1 = b.hom := by
  let u : SelectedV7109Fibre x y := ⟨F,a,b⟩
  obtain ⟨e,⟨p,q⟩,_⟩ := selectedV7109Restore u
  refine ⟨selectedV7109Value u,⟨e,p.trans (Category.id_comp a.hom),q.trans (Category.id_comp b.hom)⟩,?_⟩
  rintro f ⟨t,r,s⟩
  have h : SelectedV7109Over (selectedV7109Section f) u t :=
    ⟨r.trans (Category.id_comp a.hom).symm,s.trans (Category.id_comp b.hom).symm⟩
  exact (selectedV7109ValueSection f).symm.trans
    (selectedV7109Equal (u := selectedV7109Section f) (v := u) ⟨t,h⟩)

theorem selectedV7110Inverse (u : SelectedV7109Fibre x y) :
    IsIso (selectedV7109Value u) ↔ IsIso u.arrow.hom := by
  constructor
  · intro h
    have e : u.arrow.hom = u.source.inv ≫ selectedV7109Value u ≫ u.target.hom := by
      simp only [selectedV7109Value,Category.assoc,Iso.inv_hom_id_assoc,Iso.inv_hom_id,Category.comp_id]
    rw [e]
    infer_instance
  · intro h
    unfold selectedV7109Value
    infer_instance

theorem selectedV7110Empty (x y : C) (n : SimplexCategoryᵒᵖ) :
    IsEmpty ((N₁ x y).obj n) ↔ IsEmpty (x ⟶ y) := by
  exact ⟨fun p => ⟨fun f => p.false ((selectedV7110Write x y).app n f)⟩,
    fun p => ⟨fun u => p.false ((selectedV7110Read x y).app n u)⟩⟩

theorem selectedV7110Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y : SelectedV7103Object (d+1), ∀ n : SimplexCategoryᵒᵖ,
      Nonempty ((N₁ x y).obj n) ∧ IsEmpty ((N₁ y x).obj n) := by
  obtain ⟨x,y,⟨f⟩,p⟩ := selectedV7103Directed A d
  exact ⟨x,y,fun n => ⟨⟨(selectedV7110Write x y).app n f⟩,
    (selectedV7110Empty y x n).mpr ⟨fun g => p ⟨g⟩⟩⟩⟩

theorem selectedV7110NoFill (A : SelectedV688Vertex a b) :
    ∃ x y : SelectedV7103Object 2, ∀ n : SimplexCategoryᵒᵖ,
      IsEmpty ((N₁ x y).obj n) ∧ IsEmpty ((N₁ y x).obj n) := by
  obtain ⟨x,y,p,q⟩ := selectedV7105NoFill A
  exact ⟨x,y,fun n => ⟨(selectedV7110Empty x y n).mpr
    ⟨fun g => p ⟨(selectedV7105Decode 2 x y).symm g⟩⟩,
    (selectedV7110Empty y x n).mpr ⟨fun g => q ⟨(selectedV7105Decode 2 y x).symm g⟩⟩⟩⟩

variable {K L : SSet.{0}}

def selectedV7110Family (f : K ⟶ N₁ x y) (g : N₁ x y ⟶ L) :
    K ⊗ Δ[1] ⟶ L :=
  (f ▷ Δ[1]) ≫ selectedV7110Cylinder x y ≫ g

theorem selectedV7110FamilyNatural {U V : SSet.{0}}
    (a : U ⟶ K) (f : K ⟶ N₁ x y) (g : N₁ x y ⟶ L) (b : L ⟶ V) :
    (a ▷ Δ[1]) ≫ selectedV7110Family f g ≫ b = selectedV7110Family (a ≫ f) (g ≫ b) := rfl

def selectedV7110FamilyHomotopy (f : K ⟶ N₁ x y) (g : N₁ x y ⟶ L) :
    SSet.Homotopy (f ≫ selectedV7110Read x y ≫ selectedV7110Write x y ≫ g) (f ≫ g) where
  h := selectedV7110Family f g
  h₀ := by
    change f ≫ (SSet.ι₀ ≫ selectedV7110Cylinder x y) ≫ g = _
    have e : SSet.ι₀ ≫ selectedV7110Cylinder x y = selectedV7110Read x y ≫ selectedV7110Write x y :=
      (selectedV7110Contract x y).h₀
    rw [e,Category.assoc]
    rfl
  h₁ := by
    change f ≫ (SSet.ι₁ ≫ selectedV7110Cylinder x y) ≫ g = _
    have e : SSet.ι₁ ≫ selectedV7110Cylinder x y = 𝟙 _ := (selectedV7110Contract x y).h₁
    rw [e,Category.id_comp]
    rfl
  rel := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro z
    exact False.elim z.1.2

theorem selectedV7110Extension (x y : C) (u : S₁ (x ⟶ y) ⟶ L) :
    ∃ v : N₁ x y ⟶ L, selectedV7110Write x y ≫ v = u ∧
      ∀ w : N₁ x y ⟶ L, selectedV7110Write x y ≫ w = u →
        ∀ (K : SSet.{0}) (f : K ⟶ N₁ x y), Nonempty (SSet.Homotopy (f ≫ v) (f ≫ w)) := by
  refine ⟨selectedV7110Read x y ≫ u,?_,?_⟩
  · rw [← Category.assoc,selectedV7110Retract,Category.id_comp]
  · rintro w rfl K f
    exact ⟨selectedV7110FamilyHomotopy f w⟩
end Comparison

#print axioms selectedV7110Native
#print axioms selectedV7110Frame
#print axioms selectedV7110Higher
#print axioms SelectedV7110Cell
#print axioms selectedV7110Joint
#print axioms selectedV7110Face
#print axioms selectedV7110Append
#print axioms selectedV7110Outer
#print axioms selectedV7110Closed
#print axioms selectedV7110Ops
#print axioms selectedV7110Left
#print axioms selectedV7110Right
#print axioms SelectedV7110Coord
#print axioms selectedV7110Proj
#print axioms selectedV7110Factor
#print axioms selectedV7110Strict
#print axioms selectedV7110Pullback
#print axioms selectedV7110Anchor
#print axioms selectedV7110Path
#print axioms selectedV7110Cell
#print axioms selectedV7110Fixed
#print axioms selectedV7110Boundary
#print axioms selectedV7110Nonunit
#print axioms SelectedV7110Slice
#print axioms selectedV7110Decode
#print axioms selectedV7110Five
#print axioms selectedV7110Thin
#print axioms selectedV7110Ext
#print axioms selectedV7110Const
#print axioms selectedV7110Read
#print axioms selectedV7110Write
#print axioms selectedV7110Retract
#print axioms selectedV7110At
#print axioms selectedV7110AtValue
#print axioms selectedV7110Line
#print axioms selectedV7110Cylinder
#print axioms selectedV7110Contract
#print axioms selectedV7110Discrete
#print axioms selectedV7110Mapping
#print axioms selectedV7110RezkFive
#print axioms selectedV7110ObjectExt
#print axioms selectedV7110Low
#print axioms selectedV7110Parallel
#print axioms selectedV7110Drop
#print axioms selectedV7110Globe
#print axioms selectedV7110RezkMap
#print axioms selectedV7110RezkGlobe
#print axioms selectedV7110RezkUnit
#print axioms selectedV7110Label
#print axioms selectedV7110Blend
#print axioms selectedV7110Homotopy
#print axioms selectedV7110Square
#print axioms SelectedV7110Coherent
#print axioms selectedV7110Coherent
#print axioms selectedV7110Universal
#print axioms selectedV7110IsoLift
#print axioms selectedV7110Inverse
#print axioms selectedV7110Empty
#print axioms selectedV7110Directed
#print axioms selectedV7110NoFill
#print axioms selectedV7110Family
#print axioms selectedV7110FamilyNatural
#print axioms selectedV7110FamilyHomotopy
#print axioms selectedV7110Extension
end
end KUOS.Architecture.QiC60SharedEdgeV7110
