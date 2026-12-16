import KUOS.Architecture.QiC60FinitePathIncidenceV7_00

/-! Effective gluing of morphisms on fixed finite paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV701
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
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

def selectedV701Transport {D E : Type} [Category.{0} D] [Category.{0} E]
    {L M : D ⥤ E} (h : L = M) (x y : D) (f : L.obj x ⟶ L.obj y) :
    M.obj x ⟶ M.obj y := h ▸ f

theorem selectedV701Map {D E : Type} [Category.{0} D] [Category.{0} E]
    {L M : D ⥤ E} (h : L = M) (x y : D) (f : x ⟶ y) :
    selectedV701Transport h x y (L.map f) = M.map f := by
  cases h
  rfl

theorem selectedV701Pair {D E F G : Type} [Category.{0} D] [Category.{0} E]
    [Category.{0} F] [Category.{0} G] {L M : D ⥤ E} (h : L = M) (R : F ⥤ G)
    (x y : D) (u v : F) (f : L.obj x ⟶ L.obj y) (g : R.obj u ⟶ R.obj v) :
    selectedV701Transport (congrArg (fun K => selectedV700Pair K R) h) (x,u) (y,v)
      (f,g) = (selectedV701Transport h x y f,g) := by
  cases h
  rfl

def selectedV701Family (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p) :=
  ∀ s : Site, (selectedV700Project s p).obj x ⟶ (selectedV700Project s p).obj y

def selectedV701Compatible (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p)
    (l : selectedV701Family p x y) : Prop :=
  ∀ (s t : Site) (h : s ≤ t), selectedV701Transport (selectedV700Natural h p) x y
    ((selectedV700Restrict h p).map (l s)) = l t

theorem selectedV701Necessary (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p)
    (f : x ⟶ y) :
    selectedV701Compatible p x y (fun s => (selectedV700Project s p).map f) :=
  fun _ _ h => selectedV701Map (selectedV700Natural h p) x y f

def selectedV701Glue {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    (x y : selectedV688Fibre selectedV688GlobalH p) → selectedV701Family p x y → (x ⟶ y)
  | _, .nil, x, y, _ => eqToHom (Subsingleton.elim (α := Discrete PUnit) x y)
  | _, .cons p _, x, y, l =>
    (selectedV701Glue p x.1 y.1 (fun s => (l s).1),
      fun q => (l (Site.face (selectedV623Face q))).2 ⟨q, le_rfl⟩)

theorem selectedV701Recover (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p)
    (l : selectedV701Family p x y) (hl : selectedV701Compatible p x y l) (s : Site) :
    (selectedV700Project s p).map (selectedV701Glue p x y l) = l s := by
  induction p with
  | nil =>
    let X : Discrete PUnit := x
    let Y : Discrete PUnit := y
    exact Subsingleton.elim (α := X ⟶ Y) _ _
  | @cons U V p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    let k : selectedV701Family p x y := fun t => (l t).1
    have splitAt (i j : Site) (h : i ≤ j) :
        (selectedV701Transport (selectedV700Natural h p) x y
          ((selectedV700Restrict h p).map (k i)),
         (selectedV685Restrict U.steps V.steps h).map (l i).2) = l j := by
      exact (selectedV701Pair (selectedV700Natural h p) (selectedV685Project U.steps V.steps j)
        x y u v ((selectedV700Restrict h p).map (k i))
        ((selectedV685Restrict U.steps V.steps h).map (l i).2)).symm.trans (hl i j h)
    have hk : selectedV701Compatible p x y k :=
      fun i j h => congrArg _root_.Prod.fst (splitAt i j h)
    refine _root_.Prod.ext (ih x y k hk) ?_
    funext q
    have r := congrArg _root_.Prod.snd (splitAt s (Site.face (selectedV623Face q.val)) q.property)
    exact (congrFun r ⟨q.val, le_rfl⟩).symm

theorem selectedV701Unique (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p)
    (l : selectedV701Family p x y) :
    selectedV701Compatible p x y l ↔ ∃! f : x ⟶ y, ∀ s, (selectedV700Project s p).map f = l s := by
  constructor
  · intro h
    refine ⟨selectedV701Glue p x y l, selectedV701Recover p x y l h, ?_⟩
    intro f hf
    exact selectedV700Faithful p x y f _ (fun P =>
      (hf (Site.face P)).trans (selectedV701Recover p x y l h (Site.face P)).symm)
  · rintro ⟨f,hf,_⟩
    have e : (fun s => (selectedV700Project s p).map f) = l := funext hf
    exact e ▸ selectedV701Necessary p x y f

def selectedV701Equiv (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p) :
    (x ⟶ y) ≃ {l : selectedV701Family p x y // selectedV701Compatible p x y l} where
  toFun f := ⟨fun s => (selectedV700Project s p).map f, selectedV701Necessary p x y f⟩
  invFun l := selectedV701Glue p x y l.val
  left_inv f := selectedV700Faithful p x y _ f (fun P =>
    selectedV701Recover p x y _ (selectedV701Necessary p x y f) (Site.face P))
  right_inv l := Subtype.ext (funext (selectedV701Recover p x y l.val l.property))

theorem selectedV701Weight (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p)
    (l : selectedV701Family p x y) (hl : selectedV701Compatible p x y l)
    (s : Site) (q : SelectedV623Over s) (e : Edge) :
    selectedV699Weight p (selectedV701Glue p x y l) q.val e = selectedV700Weight s p (l s) q e :=
  (selectedV700ProjectWeight s p x y _ q e).symm.trans
    (congrArg (fun f => selectedV700Weight s p f q e) (selectedV701Recover p x y l hl s))

theorem selectedV701Iso (p : Quiver.Path A B) (x y : selectedV688Fibre selectedV688GlobalH p)
    (l : selectedV701Family p x y) (hl : selectedV701Compatible p x y l) :
    IsIso (selectedV701Glue p x y l) ↔ ∀ s, IsIso (l s) := by
  constructor
  · intro h s
    rw [← selectedV701Recover p x y l hl s]
    exact (selectedV700Project s p).map_isIso _
  · intro h
    apply (selectedV699Fibre selectedV688GlobalH p _).mp
    apply (selectedV700Faces p _).mpr
    intro P
    rw [selectedV701Recover p x y l hl]
    exact h _

#print axioms selectedV701Transport
#print axioms selectedV701Map
#print axioms selectedV701Pair
#print axioms selectedV701Family
#print axioms selectedV701Compatible
#print axioms selectedV701Necessary
#print axioms selectedV701Glue
#print axioms selectedV701Recover
#print axioms selectedV701Unique
#print axioms selectedV701Equiv
#print axioms selectedV701Weight
#print axioms selectedV701Iso
end
end KUOS.Architecture.QiC60SharedEdgeV701
