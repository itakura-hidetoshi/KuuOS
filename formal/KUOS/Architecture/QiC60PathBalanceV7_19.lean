import KUOS.Architecture.QiC60PathIsoWeightV7_18

/-! Parallel weights and general comparison arrows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}



theorem selectedV719Edge {F G : SelectedV665Receiver a b}
    {J : SelectedV671Steps F} {K : SelectedV671Steps G} {q : SelectedV623Flag}
    {W X : SelectedV685Local J K q} (f g : W ⟶ X) (e : Edge) :
    selectedV685ComponentWeight f e = selectedV685ComponentWeight g e := by
  obtain ⟨d, rfl⟩ := selectedV695Coverage e
  exact Nat.add_left_cancel ((selectedV696Growth f d).trans (selectedV696Growth g d).symm)

theorem selectedV719Fibre {A B : SelectedV688Vertex a b} (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f g : x ⟶ y)
    (q : SelectedV623Over s) (e : Edge) :
    selectedV700Weight s p f q e = selectedV700Weight s p g q e := by
  induction p with
  | nil => rfl
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,i⟩
    rcases g with ⟨g,j⟩
    exact congrArg₂ Nat.add (ih x y f g) (selectedV719Edge (i q) (j q) e)

variable (A B : SelectedV688Vertex a b)

theorem selectedV719Parallel (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f g : X ⟶ Y) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s f q e = selectedV718Weight A B s g q e := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f g
  cases f with
  | mk f =>
    cases g with
    | mk g => exact selectedV719Fibre s p _ _ f g q e

theorem selectedV719Faithful (s : Site) (X Y : SelectedV688Space (selectedV700Site s) A B) :
    Function.Injective (fun f : X ⟶ Y => selectedV718Weight A B s f) ↔ Subsingleton (X ⟶ Y) := by
  constructor
  · intro h
    exact ⟨fun f g => h (funext fun q => funext fun e => selectedV719Parallel A B s f g q e)⟩
  · intro h f g _
    exact h.elim f g

theorem selectedV719Restrict {s t : Site} (h : s ≤ t)
    {X Y : SelectedV688Space (selectedV700Site s) A B} (f : X ⟶ Y)
    (q : SelectedV623Over t) (e : Edge) :
    selectedV718Weight A B t ((selectedV706Restrict A B h).map f) q e =
      selectedV718Weight A B s f (selectedV623Include h q) e := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f => exact selectedV700RestrictWeight h p _ _ f q e

def selectedV719Data (X : selectedV707Family A B) :=
  ∀ (s t : Site) (h : s ≤ t), (selectedV706Restrict A B h).obj (X s) ⟶ X t

def selectedV719Compatible {X Y : selectedV707Family A B}
    (d : selectedV719Data A B X) (c : selectedV719Data A B Y)
    (f : selectedV711Family A B X Y) : Prop :=
  ∀ (s t : Site) (h : s ≤ t),
    (selectedV706Restrict A B h).map (f s) ≫ c s t h = d s t h ≫ f t

theorem selectedV719Specialize {X Y : selectedV707Family A B}
    (d : selectedV710Data A B X) (c : selectedV710Data A B Y)
    (f : selectedV711Family A B X Y) :
    selectedV719Compatible A B (X := X) (Y := Y)
      (fun s t h => (d s t h).hom) (fun s t h => (c s t h).hom) f ↔
    selectedV711Compatible A B d c f := Iff.rfl

variable {s t : Site} (h : s ≤ t)
    {X Y : SelectedV688Space (selectedV700Site s) A B}
    {U V : SelectedV688Space (selectedV700Site t) A B}
    (f : X ⟶ Y) (g : U ⟶ V)
    (α : (selectedV706Restrict A B h).obj X ⟶ U)
    (β : (selectedV706Restrict A B h).obj Y ⟶ V)
    (q : SelectedV623Over t) (e : Edge)

theorem selectedV719Balance :
    selectedV718Weight A B s f (selectedV623Include h q) e + selectedV718Weight A B t β q e = selectedV718Weight A B t α q e + selectedV718Weight A B t g q e := by
  have k := selectedV719Parallel A B t ((selectedV706Restrict A B h).map f ≫ β) (α ≫ g) q e
  rw [selectedV718Vertical, selectedV718Vertical, selectedV719Restrict] at k
  exact k

theorem selectedV719Reject (bad : selectedV718Weight A B s f (selectedV623Include h q) e + selectedV718Weight A B t β q e ≠ selectedV718Weight A B t α q e + selectedV718Weight A B t g q e) :
    (selectedV706Restrict A B h).map f ≫ β ≠ α ≫ g :=
  (bad (selectedV719Balance A B h f g α β q e)).elim

theorem selectedV719Order :
    (selectedV718Weight A B s f (selectedV623Include h q) e = selectedV718Weight A B t g q e ↔ selectedV718Weight A B t α q e = selectedV718Weight A B t β q e) ∧
    (selectedV718Weight A B s f (selectedV623Include h q) e < selectedV718Weight A B t g q e ↔ selectedV718Weight A B t α q e < selectedV718Weight A B t β q e) ∧
    (selectedV718Weight A B t g q e < selectedV718Weight A B s f (selectedV623Include h q) e ↔ selectedV718Weight A B t β q e < selectedV718Weight A B t α q e) := by
  have k := selectedV719Balance A B h f g α β q e
  omega

theorem selectedV719Left (ha : IsIso α) :
    selectedV718Weight A B t g q e = selectedV718Weight A B s f (selectedV623Include h q) e + selectedV718Weight A B t β q e := by
  have k := selectedV719Balance A B h f g α β q e
  rw [(selectedV718Classification A B t α).mp ha q e, Nat.zero_add] at k
  exact k.symm

theorem selectedV719Right (hb : IsIso β) :
    selectedV718Weight A B s f (selectedV623Include h q) e = selectedV718Weight A B t α q e + selectedV718Weight A B t g q e := by
  have k := selectedV719Balance A B h f g α β q e
  rw [(selectedV718Classification A B t β).mp hb q e, Nat.add_zero] at k
  exact k

theorem selectedV719Both (ha : IsIso α) (hb : IsIso β) :
    selectedV718Weight A B s f (selectedV623Include h q) e = selectedV718Weight A B t g q e :=
  (selectedV719Order A B h f g α β q e).1.mpr
    (((selectedV718Classification A B t α).mp ha q e).trans
      ((selectedV718Classification A B t β).mp hb q e).symm)

theorem selectedV719ZeroSquare
    (zero : ∀ r i, selectedV718Weight A B s f (selectedV623Include h r) i +
      selectedV718Weight A B t β r i = 0) :
    (selectedV706Restrict A B h).map f ≫ β = α ≫ g := by
  apply selectedV710Thin t
  · apply (selectedV718Classification A B t _).mpr
    intro r i
    rw [selectedV718Vertical, selectedV719Restrict]
    exact zero r i
  · apply (selectedV718Classification A B t _).mpr
    intro r i
    rw [selectedV718Vertical, ← selectedV719Balance A B h f g α β r i]
    exact zero r i

#print axioms selectedV719Edge
#print axioms selectedV719Fibre
#print axioms selectedV719Parallel
#print axioms selectedV719Faithful
#print axioms selectedV719Restrict
#print axioms selectedV719Data
#print axioms selectedV719Compatible
#print axioms selectedV719Specialize
#print axioms selectedV719Balance
#print axioms selectedV719Reject
#print axioms selectedV719Order
#print axioms selectedV719Left
#print axioms selectedV719Right
#print axioms selectedV719Both
#print axioms selectedV719ZeroSquare
end
end KUOS.Architecture.QiC60SharedEdgeV719
