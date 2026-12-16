import KUOS.Architecture.QiC60FinitePathInvertibilityV6_99

/-! Face-supported restriction and joint detection on fixed finite paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV700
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
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}

def selectedV700Site (s : Site) (U V : SelectedV688Vertex a b) : Cat.{0,0} :=
  Cat.of (SelectedV685Fibre U.steps V.steps s)

def selectedV700Pair {D E F G : Type} [Category.{0} D] [Category.{0} E]
    [Category.{0} F] [Category.{0} G] (L : D ⥤ E) (R : F ⥤ G) :
    (D × F) ⥤ (E × G) where
  obj x := (L.obj x.1, R.obj x.2)
  map f := (L.map f.1, R.map f.2)
  map_id x := _root_.Prod.ext (L.map_id x.1) (R.map_id x.2)
  map_comp f g := _root_.Prod.ext (L.map_comp f.1 g.1) (R.map_comp f.2 g.2)

def selectedV700Project (s : Site) {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    selectedV688Fibre selectedV688GlobalH p ⥤ selectedV688Fibre (selectedV700Site s) p
  | _, .nil => 𝟭 (Discrete PUnit)
  | _, @Quiver.Path.cons _ _ _ U V p _ =>
    selectedV700Pair (selectedV700Project s p) (selectedV685Project U.steps V.steps s)

def selectedV700Restrict {s t : Site} (h : s ≤ t) {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    selectedV688Fibre (selectedV700Site s) p ⥤ selectedV688Fibre (selectedV700Site t) p
  | _, .nil => 𝟭 (Discrete PUnit)
  | _, @Quiver.Path.cons _ _ _ U V p _ =>
    selectedV700Pair (selectedV700Restrict h p) (selectedV685Restrict U.steps V.steps h)

theorem selectedV700Natural {s t : Site} (h : s ≤ t) (p : Quiver.Path A B) :
    selectedV700Project s p ⋙ selectedV700Restrict h p = selectedV700Project t p := by
  induction p with
  | nil => rfl
  | @cons U V p d ih =>
    exact congrArg (fun L => selectedV700Pair L (selectedV685Project U.steps V.steps t)) ih

theorem selectedV700Compose {s t u : Site} (h : s ≤ t) (k : t ≤ u) (p : Quiver.Path A B) :
    selectedV700Restrict h p ⋙ selectedV700Restrict k p =
      selectedV700Restrict (le_trans h k) p := by
  induction p with
  | nil => rfl
  | @cons U V p d ih =>
    exact congrArg (fun L => selectedV700Pair L
      (selectedV685Restrict U.steps V.steps (le_trans h k))) ih

theorem selectedV700Identity (s : Site) (p : Quiver.Path A B) :
    selectedV700Restrict (le_refl s) p = 𝟭 (selectedV688Fibre (selectedV700Site s) p) := by
  induction p with
  | nil => rfl
  | @cons U V p d ih =>
    exact congrArg (fun L => selectedV700Pair L
      (selectedV685Restrict U.steps V.steps (le_refl s))) ih

def selectedV700Weight (s : Site) {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y : selectedV688Fibre (selectedV700Site s) p} → (x ⟶ y) → SelectedV623Over s → Edge → Nat
  | _, .nil, _, _, _, _, _ => 0
  | _, .cons p _, _, _, f, q, e =>
    selectedV700Weight s p f.1 q e + selectedV685ComponentWeight (f.2 q) e

theorem selectedV700ProjectWeight (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre selectedV688GlobalH p) (f : x ⟶ y)
    (q : SelectedV623Over s) (e : Edge) :
    selectedV700Weight s p ((selectedV700Project s p).map f) q e =
      selectedV699Weight p f q.val e := by
  induction p with
  | nil => rfl
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,g⟩
    exact congrArg (fun n => n + selectedV685ComponentWeight (g q.val) e) (ih x y f)

theorem selectedV700RestrictWeight {s t : Site} (h : s ≤ t) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f : x ⟶ y)
    (q : SelectedV623Over t) (e : Edge) :
    selectedV700Weight t p ((selectedV700Restrict h p).map f) q e =
      selectedV700Weight s p f (selectedV623Include h q) e := by
  induction p with
  | nil => rfl
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,g⟩
    exact congrArg (fun n => n + selectedV685ComponentWeight (g (selectedV623Include h q)) e)
      (ih x y f)

theorem selectedV700Vertical (p : Quiver.Path A B)
    (x y z : selectedV688Fibre selectedV688GlobalH p) (f : x ⟶ y) (g : y ⟶ z)
    (q : SelectedV623Flag) (e : Edge) :
    selectedV699Weight p (f ≫ g) q e =
      selectedV699Weight p f q e + selectedV699Weight p g q e := by
  induction p with
  | nil => rfl
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases z with ⟨z,w⟩
    rcases f with ⟨f,l⟩
    rcases g with ⟨g,r⟩
    have k : selectedV685ComponentWeight (l q ≫ r q) e =
        selectedV685ComponentWeight (l q) e + selectedV685ComponentWeight (r q) e :=
      selectedV677WeightComp _ _ ((l q).app e) ((r q).app e)
    change selectedV699Weight p (f ≫ g) q e + selectedV685ComponentWeight (l q ≫ r q) e =
      selectedV699Weight p f q e + selectedV685ComponentWeight (l q) e +
      (selectedV699Weight p g q e + selectedV685ComponentWeight (r q) e)
    rw [ih x y z f g, k]
    omega

theorem selectedV700Local {s : Site} (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f : x ⟶ y) :
    IsIso f ↔ ∀ q e, selectedV700Weight s p f q e = 0 := by
  induction p with
  | nil =>
    exact (selectedV699Factors (selectedV700Site s) Quiver.Path.nil x y f).trans
      ⟨fun _ _ _ => rfl, fun _ => trivial⟩
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,g⟩
    have k : IsIso g ↔ ∀ (q : SelectedV623Over s) e, selectedV685ComponentWeight (g q) e = 0 := by
      constructor
      · intro h q
        apply (selectedV699Local (g q)).mp
        exact ⟨⟨(inv g) q, congrFun (IsIso.hom_inv_id g) q, congrFun (IsIso.inv_hom_id g) q⟩⟩
      · intro h
        letI j : ∀ q, IsIso (g q) := fun q => (selectedV699Local (g q)).mpr (h q)
        exact ⟨⟨fun q => inv (g q), funext (fun q => IsIso.hom_inv_id (g q)),
          funext (fun q => IsIso.inv_hom_id (g q))⟩⟩
    refine (selectedV699Product f g).trans ((and_congr (ih x y f) k).trans ?_)
    constructor
    · rintro ⟨l,r⟩ q e
      exact congrArg₂ Nat.add (l q e) (r q e)
    · intro h
      exact ⟨fun q e => (Nat.eq_zero_of_add_eq_zero (h q e)).1,
        fun q e => (Nat.eq_zero_of_add_eq_zero (h q e)).2⟩

theorem selectedV700Faces (p : Quiver.Path A B)
    {x y : selectedV688Fibre selectedV688GlobalH p} (f : x ⟶ y) :
    IsIso (selectedV689FibreMap selectedV688GlobalH p f) ↔
      ∀ P : Polygon, IsIso ((selectedV700Project (Site.face P) p).map f) := by
  constructor
  · intro h P
    haveI : IsIso f := (selectedV699Fibre selectedV688GlobalH p f).mp h
    exact (selectedV700Project (Site.face P) p).map_isIso f
  · intro h
    apply (selectedV699Classification p f).mpr
    intro q e
    let s := Site.face (selectedV623Face q)
    let r : SelectedV623Over s := ⟨q, le_rfl⟩
    exact (selectedV700ProjectWeight s p x y f r e).symm.trans
      ((selectedV700Local (s := s) p _ _ _).mp (h (selectedV623Face q)) r e)

theorem selectedV700Faithful (p : Quiver.Path A B)
    (x y : selectedV688Fibre selectedV688GlobalH p) (f g : x ⟶ y)
    (h : ∀ P : Polygon, (selectedV700Project (Site.face P) p).map f =
      (selectedV700Project (Site.face P) p).map g) : f = g := by
  induction p with
  | nil =>
    let X : Discrete PUnit := x
    let Y : Discrete PUnit := y
    exact Subsingleton.elim (α := X ⟶ Y) _ _
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,l⟩
    rcases g with ⟨g,r⟩
    refine _root_.Prod.ext (ih x y f g ?_) ?_
    · intro P
      have k := congrArg _root_.Prod.fst (h P)
      exact k
    · funext q
      have k := congrArg _root_.Prod.snd (h (selectedV623Face q))
      exact congrFun k ⟨q, le_rfl⟩

#print axioms selectedV700Site
#print axioms selectedV700Pair
#print axioms selectedV700Project
#print axioms selectedV700Restrict
#print axioms selectedV700Natural
#print axioms selectedV700Compose
#print axioms selectedV700Identity
#print axioms selectedV700Weight
#print axioms selectedV700ProjectWeight
#print axioms selectedV700RestrictWeight
#print axioms selectedV700Vertical
#print axioms selectedV700Local
#print axioms selectedV700Faces
#print axioms selectedV700Faithful
end
end KUOS.Architecture.QiC60SharedEdgeV700
