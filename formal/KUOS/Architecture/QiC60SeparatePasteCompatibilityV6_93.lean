import KUOS.Architecture.QiC60GenuineHigherCompositionComparisonV6_92

/-! Separate tests for the original square equation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV693
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV692
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b : Fin 9}
variable {F G H : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {C : SelectedV671Steps H} {q : SelectedV623Flag}

variable {W W' : SelectedV685Local A B q} {V V' : SelectedV685Local B C q}

def SelectedV693Comm (u : W ⟶ W') (v : V ⟶ V') : Prop :=
  ∀ g : SelectedV658Generator,
    selectedV685Square (selectedV687Paste W V) g ≫
        (selectedV685Outgoing F C g q).map (selectedV687Component u v g.1) =
      (selectedV685Incoming A H g q).map (selectedV687Component u v g.2.1) ≫
        selectedV685Square (selectedV687Paste W' V') g

theorem selectedV693Factor {D E K : Type} [Category.{0} D] [Category.{0} E]
    [Category.{0} K] (M : (D × E) ⥤ K)
    {x y : D} {s t : E} (u : x ⟶ y) (v : s ⟶ t) :
    M.map ((u, v) : (x, s) ⟶ (y, t)) =
      M.map ((u, 𝟙 s) : (x, s) ⟶ (y, s)) ≫
      M.map ((𝟙 y, v) : (y, s) ⟶ (y, t)) := by
  rw [← M.map_comp]
  apply congrArg M.map
  exact Prod.ext (Category.comp_id u).symm (Category.id_comp v).symm

theorem selectedV693Component (u : W ⟶ W') (v : V ⟶ V') (e : Edge) :
    selectedV687Component u v e =
      selectedV687Component u (𝟙 V) e ≫ selectedV687Component (𝟙 W') v e :=
  selectedV693Factor (selectedV676Bifunctor
    (F.obj (selectedV664Project.obj e) q).term
    (G.obj (selectedV664Project.obj e) q).term
    (H.obj (selectedV664Project.obj e) q).term) (u.app e) (v.app e)

theorem selectedV693Joint (u : W ⟶ W') (v : V ⟶ V')
    (l : SelectedV693Comm u (𝟙 V)) (r : SelectedV693Comm (𝟙 W') v) :
    SelectedV693Comm u v := by
  let f : SelectedV685Hom (selectedV687Paste W V) (selectedV687Paste W' V) :=
    ⟨selectedV687Component u (𝟙 V), l⟩
  let k : SelectedV685Hom (selectedV687Paste W' V) (selectedV687Paste W' V') :=
    ⟨selectedV687Component (𝟙 W') v, r⟩
  intro g
  rw [selectedV693Component u v g.1, selectedV693Component u v g.2.1]
  exact (selectedV685Comp f k).comm g

def SelectedV693Separate (A : SelectedV671Steps F) (B : SelectedV671Steps G)
    (C : SelectedV671Steps H) (q : SelectedV623Flag) : Prop :=
  (∀ {X X' : SelectedV685Local A B q} (u : X ⟶ X') (Y : SelectedV685Local B C q),
    SelectedV693Comm u (𝟙 Y)) ∧
  (∀ (X : SelectedV685Local A B q) {Y Y' : SelectedV685Local B C q} (v : Y ⟶ Y'),
    SelectedV693Comm (𝟙 X) v)

theorem selectedV693Local :
    SelectedV687PasteCompatible A B C q ↔ SelectedV693Separate A B C q := by
  constructor
  · intro h
    exact ⟨fun u Y => h u (𝟙 Y), fun X {Y Y'} v => h (𝟙 X) v⟩
  · intro h X X' Y Y' u v
    exact selectedV693Joint u v (h.1 u Y) (h.2 X' v)

theorem selectedV693Global :
    SelectedV692Compatible a b ↔
      ∀ (X Y Z : SelectedV688Vertex a b) (p : SelectedV623Flag),
        SelectedV693Separate X.steps Y.steps Z.steps p := by
  exact ⟨fun h X Y Z p => selectedV693Local.mp (h X Y Z p),
    fun h X Y Z p => selectedV693Local.mpr (h X Y Z p)⟩

theorem selectedV693Failure (u : W ⟶ W') (v : V ⟶ V')
    (h : ¬ SelectedV693Comm u v) :
    (¬ SelectedV693Comm u (𝟙 V)) ∨ (¬ SelectedV693Comm (𝟙 W') v) := by
  by_cases l : SelectedV693Comm u (𝟙 V)
  · exact Or.inr fun r => h (selectedV693Joint u v l r)
  · exact Or.inl l

#print axioms SelectedV693Comm
#print axioms selectedV693Factor
#print axioms selectedV693Component
#print axioms selectedV693Joint
#print axioms SelectedV693Separate
#print axioms selectedV693Local
#print axioms selectedV693Global
#print axioms selectedV693Failure
end
end KUOS.Architecture.QiC60SharedEdgeV693
