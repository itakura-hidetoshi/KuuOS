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
    cases c
    · exact _root_.Prod.ext (_root_.Prod.ext (congrArg _root_.Prod.fst p) (congrArg _root_.Prod.fst p)) rfl
    · exact _root_.Prod.ext (_root_.Prod.ext (congrArg _root_.Prod.snd p) (congrArg _root_.Prod.snd p)) rfl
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
end
end KUOS.Architecture.QiC60SharedEdgeV7110
