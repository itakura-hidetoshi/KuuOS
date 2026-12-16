import KUOS.Architecture.QiC60FinitePathGluingV7_01

/-! Strict object descent and face coordinates on fixed finite paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV702
open CategoryTheory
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
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

def selectedV702Family (p : Quiver.Path A B) :=
  ∀ s : Site, (selectedV688Fibre (selectedV700Site s) p : Type)

def selectedV702Faces (p : Quiver.Path A B) :=
  ∀ P : Polygon, (selectedV688Fibre (selectedV700Site (Site.face P)) p : Type)

def selectedV702Compatible (p : Quiver.Path A B) (l : selectedV702Family p) : Prop :=
  ∀ (s t : Site) (h : s ≤ t), (selectedV700Restrict h p).obj (l s) = l t

theorem selectedV702Necessary (p : Quiver.Path A B) (x : selectedV688Fibre selectedV688GlobalH p) :
    selectedV702Compatible p (fun s => (selectedV700Project s p).obj x) :=
  fun _ t h => congrArg (fun F : selectedV688Fibre selectedV688GlobalH p ⥤
    selectedV688Fibre (selectedV700Site t) p => F.obj x) (selectedV700Natural h p)

def selectedV702Glue {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) → selectedV702Faces p →
    (selectedV688Fibre selectedV688GlobalH p : Type)
  | _, .nil, _ => (⟨PUnit.unit⟩ : Discrete PUnit)
  | _, .cons p _, l =>
    (selectedV702Glue p (fun P => (l P).1), fun q => (l (selectedV623Face q)).2 ⟨q, le_rfl⟩)

theorem selectedV702Left (p : Quiver.Path A B) (x : selectedV688Fibre selectedV688GlobalH p) :
    selectedV702Glue p (fun P => (selectedV700Project (Site.face P) p).obj x) = x := by
  induction p with
  | nil => exact Subsingleton.elim (α := Discrete PUnit) _ _
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    exact _root_.Prod.ext (ih x) rfl

theorem selectedV702Right (p : Quiver.Path A B) (l : selectedV702Faces p) (P : Polygon) :
    (selectedV700Project (Site.face P) p).obj (selectedV702Glue p l) = l P := by
  induction p with
  | nil => exact Subsingleton.elim (α := Discrete PUnit) _ _
  | cons p d ih =>
    refine _root_.Prod.ext (ih (fun Q => (l Q).1)) ?_
    funext q
    rcases q with ⟨q,h⟩
    change P = selectedV623Face q at h
    subst P
    rfl

def selectedV702FaceEquiv (p : Quiver.Path A B) :
    (selectedV688Fibre selectedV688GlobalH p : Type) ≃ selectedV702Faces p where
  toFun x P := (selectedV700Project (Site.face P) p).obj x
  invFun := selectedV702Glue p
  left_inv := selectedV702Left p
  right_inv l := funext (selectedV702Right p l)

theorem selectedV702Recover (p : Quiver.Path A B) (l : selectedV702Family p)
    (hl : selectedV702Compatible p l) (s : Site) :
    (selectedV700Project s p).obj (selectedV702Glue p (fun P => l (Site.face P))) = l s := by
  induction p with
  | nil => exact Subsingleton.elim (α := Discrete PUnit) _ _
  | cons p d ih =>
    have hk : selectedV702Compatible p (fun t => (l t).1) :=
      fun i j h => congrArg _root_.Prod.fst (hl i j h)
    refine _root_.Prod.ext (ih _ hk) ?_
    funext q
    have r := congrArg _root_.Prod.snd (hl s (Site.face (selectedV623Face q.val)) q.property)
    exact (congrFun r ⟨q.val, le_rfl⟩).symm

theorem selectedV702Unique (p : Quiver.Path A B) (l : selectedV702Family p) :
    selectedV702Compatible p l ↔ ∃! x : selectedV688Fibre selectedV688GlobalH p,
      ∀ s, (selectedV700Project s p).obj x = l s := by
  constructor
  · intro h
    refine ⟨selectedV702Glue p (fun P => l (Site.face P)), selectedV702Recover p l h, ?_⟩
    intro x hx
    apply (selectedV702FaceEquiv p).injective
    funext P
    exact (hx (Site.face P)).trans (selectedV702Recover p l h (Site.face P)).symm
  · rintro ⟨x,hx,_⟩
    have e : (fun s => (selectedV700Project s p).obj x) = l := funext hx
    exact e ▸ selectedV702Necessary p x

def selectedV702Equiv (p : Quiver.Path A B) :
    (selectedV688Fibre selectedV688GlobalH p : Type) ≃
      {l : selectedV702Family p // selectedV702Compatible p l} where
  toFun x := ⟨fun s => (selectedV700Project s p).obj x, selectedV702Necessary p x⟩
  invFun l := selectedV702Glue p (fun P => l.val (Site.face P))
  left_inv := selectedV702Left p
  right_inv l := Subtype.ext (funext (selectedV702Recover p l.val l.property))

def selectedV702Extend (p : Quiver.Path A B) :
    selectedV702Faces p ≃ {l : selectedV702Family p // selectedV702Compatible p l} :=
  (selectedV702FaceEquiv p).symm.trans (selectedV702Equiv p)

theorem selectedV702ExtendFace (p : Quiver.Path A B) (l : selectedV702Faces p) (P : Polygon) :
    (selectedV702Extend p l).val (Site.face P) = l P :=
  selectedV702Right p l P

#print axioms selectedV702Family
#print axioms selectedV702Faces
#print axioms selectedV702Compatible
#print axioms selectedV702Necessary
#print axioms selectedV702Glue
#print axioms selectedV702Left
#print axioms selectedV702Right
#print axioms selectedV702FaceEquiv
#print axioms selectedV702Recover
#print axioms selectedV702Unique
#print axioms selectedV702Equiv
#print axioms selectedV702Extend
#print axioms selectedV702ExtendFace
end
end KUOS.Architecture.QiC60SharedEdgeV702
