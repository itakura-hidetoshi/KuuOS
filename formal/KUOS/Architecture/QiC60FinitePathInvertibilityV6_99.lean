import KUOS.Architecture.QiC60FinitePathCutRecoveryV6_98

/-! Invertibility on fixed finite paths, including the actual C60 global fibres.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV699
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV698
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

theorem selectedV699Product {D E : Type} [Category.{0} D] [Category.{0} E]
    {X X' : D} {Y Y' : E} (f : X ⟶ X') (g : Y ⟶ Y') :
    IsIso (CategoryTheory.Prod.mkHom (C := D) (D := E) f g) ↔ IsIso f ∧ IsIso g := by
  let t : (X,Y) ⟶ (X',Y') := (f,g)
  constructor
  · intro ht
    letI : IsIso t := ht
    exact ⟨(CategoryTheory.Prod.fst D E).map_isIso t,
      (CategoryTheory.Prod.snd D E).map_isIso t⟩
  · rintro ⟨hf,hg⟩
    exact ⟨⟨(inv f, inv g), _root_.Prod.ext (IsIso.hom_inv_id f) (IsIso.hom_inv_id g),
      _root_.Prod.ext (IsIso.inv_hom_id f) (IsIso.inv_hom_id g)⟩⟩

theorem selectedV699Reflect {D E : Type} [Category.{0} D] [Category.{0} E]
    (J : D ⥤ E) (hJ : J.FullyFaithful) {X Y : D} (f : X ⟶ Y) :
    IsIso (J.map f) ↔ IsIso f := by
  constructor
  · intro h
    let g : Y ⟶ X := hJ.preimage (inv (J.map f))
    have k : J.map g = inv (J.map f) := hJ.map_preimage _
    refine ⟨⟨g, ?_, ?_⟩⟩
    · apply (hJ.homEquiv (X := X) (Y := X)).injective
      change J.map (f ≫ g) = J.map (𝟙 X)
      rw [J.map_comp, k, IsIso.hom_inv_id, J.map_id]
    · apply (hJ.homEquiv (X := Y) (Y := Y)).injective
      change J.map (g ≫ f) = J.map (𝟙 Y)
      rw [J.map_comp, k, IsIso.inv_hom_id, J.map_id]
  · intro h
    exact J.map_isIso f

section Paths
variable {S : Type} [Quiver.{0} S] (H : S → S → Cat.{0,0})
variable {A B C : S}

theorem selectedV699Fibre (p : Quiver.Path A B)
    {x x' : selectedV688Fibre H p} (f : x ⟶ x') :
    IsIso (selectedV689FibreMap H p f) ↔ IsIso f := by
  let G := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) p
  exact selectedV699Reflect G (Functor.FullyFaithful.ofFullyFaithful G) f

theorem selectedV699Cut (p : Quiver.Path A B) (q : Quiver.Path B C)
    {x x' : selectedV688Fibre H p} {y y' : selectedV688Fibre H q}
    (f : x ⟶ x') (g : y ⟶ y') :
    IsIso (selectedV698Cut H p q x x' y y' (f,g)) ↔ IsIso f ∧ IsIso g := by
  let J := selectedV688Join H p q
  let t : (x,y) ⟶ (x',y') := (f,g)
  exact (selectedV699Fibre H (p.comp q) (J.map t)).trans
    ((selectedV699Reflect J (selectedV698Join H p q) t).trans (selectedV699Product f g))

def selectedV699All {A : S} :
    {B : S} → (p : Quiver.Path A B) → {x y : selectedV688Fibre H p} → (x ⟶ y) → Prop
  | _, .nil, _, _, _ => True
  | _, .cons p _, _, _, f => selectedV699All p f.1 ∧ IsIso f.2

theorem selectedV699Factors (p : Quiver.Path A B) (x y : selectedV688Fibre H p)
    (f : x ⟶ y) : IsIso f ↔ selectedV699All H p f := by
  induction p with
  | nil =>
    rcases x with ⟨⟨⟩⟩
    rcases y with ⟨⟨⟩⟩
    let O := (⟨PUnit.unit⟩ : Discrete PUnit)
    have k : f = 𝟙 O := Subsingleton.elim (α := O ⟶ O) _ _
    rw [k]
    exact ⟨fun _ => trivial, fun _ => inferInstanceAs (IsIso (𝟙 O))⟩
  | cons p e ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,g⟩
    exact (selectedV699Product f g).trans (and_congr (ih x y f) Iff.rfl)
end Paths

section Incidence
variable {a b : Fin 9} {F G : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {q : SelectedV623Flag} {W V : SelectedV685Local A B q}

theorem selectedV699Local (u : W ⟶ V) :
    IsIso u ↔ ∀ e : Edge, selectedV685ComponentWeight u e = 0 := by
  constructor
  · intro h e
    exact (selectedV679IsIso_iff_weight_zero _ _ (u.app e)).mp
      ((selectedV685Eval (A := A) (B := B) (q := q) e).map_isIso u)
  · intro h
    letI hi : ∀ e : Edge, IsIso (u.app e) :=
      fun e => (selectedV679IsIso_iff_weight_zero _ _ (u.app e)).mpr (h e)
    let v : V ⟶ W := ⟨fun e => inv (u.app e), by
      intro g
      let L := selectedV685Incoming A G g q
      let R := selectedV685Outgoing F B g q
      change selectedV685Square V g ≫ R.map (inv (u.app g.1)) =
        L.map (inv (u.app g.2.1)) ≫ selectedV685Square W g
      apply (cancel_epi (L.map (u.app g.2.1))).mp
      rw [← Category.assoc, ← Category.assoc, ← L.map_comp,
        IsIso.hom_inv_id, L.map_id, Category.id_comp]
      have k : selectedV685Square W g ≫ R.map (u.app g.1) =
          L.map (u.app g.2.1) ≫ selectedV685Square V g := u.comm g
      rw [← k, Category.assoc, ← R.map_comp, IsIso.hom_inv_id, R.map_id, Category.comp_id]⟩
    exact ⟨⟨v, selectedV685Hom_ext (fun e => IsIso.hom_inv_id (u.app e)),
      selectedV685Hom_ext (fun e => IsIso.inv_hom_id (u.app e))⟩⟩

theorem selectedV699Global {X Y : SelectedV685Global A B} (u : X ⟶ Y) :
    IsIso u ↔ ∀ t e, selectedV685ComponentWeight (u t) e = 0 := by
  constructor
  · intro h t
    apply (selectedV699Local (u t)).mp
    exact ⟨⟨(inv u) t, congrFun (IsIso.hom_inv_id u) t, congrFun (IsIso.inv_hom_id u) t⟩⟩
  · intro h
    letI k : ∀ t, IsIso (u t) := fun t => (selectedV699Local (u t)).mpr (h t)
    exact ⟨⟨fun t => inv (u t), funext (fun t => IsIso.hom_inv_id (u t)),
      funext (fun t => IsIso.inv_hom_id (u t))⟩⟩
end Incidence

variable {a b : Fin 9} {A B C : SelectedV688Vertex a b}

def selectedV699Weight {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y : selectedV688Fibre selectedV688GlobalH p} → (x ⟶ y) → SelectedV623Flag → Edge → Nat
  | _, .nil, _, _, _, _, _ => 0
  | _, .cons p _, _, _, f, t, e =>
    selectedV699Weight p f.1 t e + selectedV685ComponentWeight (f.2 t) e

theorem selectedV699Zero (p : Quiver.Path A B)
    (x y : selectedV688Fibre selectedV688GlobalH p) (f : x ⟶ y) :
    selectedV699All selectedV688GlobalH p f ↔ ∀ t e, selectedV699Weight p f t e = 0 := by
  induction p with
  | nil => exact ⟨fun _ _ _ => rfl, fun _ => trivial⟩
  | cons p d ih =>
    rcases x with ⟨x,u⟩
    rcases y with ⟨y,v⟩
    rcases f with ⟨f,g⟩
    refine (and_congr (ih x y f) (selectedV699Global g)).trans ?_
    constructor
    · rintro ⟨h,k⟩ t e
      exact congrArg₂ Nat.add (h t e) (k t e)
    · intro h
      exact ⟨fun t e => (Nat.eq_zero_of_add_eq_zero (h t e)).1,
        fun t e => (Nat.eq_zero_of_add_eq_zero (h t e)).2⟩

theorem selectedV699Classification (p : Quiver.Path A B)
    {x y : selectedV688Fibre selectedV688GlobalH p} (f : x ⟶ y) :
    IsIso (selectedV689FibreMap selectedV688GlobalH p f) ↔
      ∀ t e, selectedV699Weight p f t e = 0 :=
  (selectedV699Fibre selectedV688GlobalH p f).trans
    ((selectedV699Factors selectedV688GlobalH p x y f).trans (selectedV699Zero p x y f))

theorem selectedV699Add (p : Quiver.Path A B) (q : Quiver.Path B C)
    {x x' : selectedV688Fibre selectedV688GlobalH p}
    (f : x ⟶ x') (y y' : selectedV688Fibre selectedV688GlobalH q) (g : y ⟶ y')
    (t : SelectedV623Flag) (e : Edge) :
    selectedV699Weight (p.comp q)
      ((selectedV688Join selectedV688GlobalH p q).map ((f,g) : (x,y) ⟶ (x',y'))) t e =
        selectedV699Weight p f t e + selectedV699Weight q g t e := by
  induction q with
  | nil => rfl
  | cons q d ih =>
    rcases y with ⟨y,u⟩
    rcases y' with ⟨y',v⟩
    rcases g with ⟨g,k⟩
    exact (congrArg (fun n => n + selectedV685ComponentWeight (k t) e)
      (ih y y' g)).trans (Nat.add_assoc _ _ _)

#print axioms selectedV699Product
#print axioms selectedV699Reflect
#print axioms selectedV699Fibre
#print axioms selectedV699Cut
#print axioms selectedV699All
#print axioms selectedV699Factors
#print axioms selectedV699Local
#print axioms selectedV699Global
#print axioms selectedV699Weight
#print axioms selectedV699Zero
#print axioms selectedV699Classification
#print axioms selectedV699Add
end
end KUOS.Architecture.QiC60SharedEdgeV699
