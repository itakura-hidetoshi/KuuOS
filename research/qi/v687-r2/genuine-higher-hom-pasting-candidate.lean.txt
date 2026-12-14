import KUOS.Architecture.QiC60GenuineHigherIncidenceDescentV6_85

/-!
Genuine receiver-to-receiver pasting in the fixed v6.85 witness category.
The proposed component bifunctor needs an explicit compatibility condition.
A preserved physical two-cycle proves an unconditional obstruction to units
for this PARTICULAR paste, not to every possible composition law.
No new replacement relation, axioms, or identification of raw witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV687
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
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

variable {a b : Fin 9}
variable {F G H : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {C : SelectedV671Steps H} {q : SelectedV623Flag}

/-- Paste the two actual square witnesses, using precisely the
existing v6.71 vertical composition constructors. -/
def selectedV687Paste (W : SelectedV685Local A B q)
    (V : SelectedV685Local B C q) : SelectedV685Local A C q where
  raw e := .trans (W.raw e) (V.raw e)
  squares g :=
    .trans (.symm (.vAssoc (A.step g q) (W.raw g.2.1) (V.raw g.2.1)))
      (.trans (.vcomp (W.squares g) (.refl (V.raw g.2.1)))
        (.trans (.vAssoc (W.raw g.1) (B.step g q) (V.raw g.2.1))
          (.trans (.vcomp (.refl (W.raw g.1)) (V.squares g))
            (.symm (.vAssoc (W.raw g.1) (V.raw g.1) (C.step g q))))))

theorem selectedV687PasteRaw (W : SelectedV685Local A B q)
    (V : SelectedV685Local B C q) (e : Edge) :
    (selectedV687Paste W V).raw e = .trans (W.raw e) (V.raw e) := rfl

/-- This is an exact witness cost, not an asserted equality of arrows. -/
theorem selectedV687PasteSquareWeight (W : SelectedV685Local A B q)
    (V : SelectedV685Local B C q) (g : SelectedV658Generator) :
    selectedV685SquareWeight (selectedV687Paste W V) g =
      selectedV685SquareWeight W g + selectedV685SquareWeight V g + 3 := by
  simp only [selectedV685SquareWeight, selectedV687Paste, selectedV676Weight]
  omega

/-- A genuine physical two-cycle retains both oriented generator witnesses. -/
def selectedV687Cycle (W : SelectedV685Local A B q)
    (g : SelectedV658Generator) : Nat :=
  selectedV685SquareWeight W g +
    selectedV685SquareWeight W (selectedV685Reverse g)

theorem selectedV687CycleHom {W V : SelectedV685Local A B q}
    (u : W ⟶ V) (g : SelectedV658Generator) :
    selectedV687Cycle W g = selectedV687Cycle V g := by
  have h := selectedV685Balance u g
  have k := selectedV685Balance u (selectedV685Reverse g)
  change selectedV685SquareWeight W (selectedV685Reverse g) +
      selectedV685ComponentWeight u g.2.1 =
    selectedV685ComponentWeight u g.1 +
      selectedV685SquareWeight V (selectedV685Reverse g) at k
  unfold selectedV687Cycle
  omega

theorem selectedV687CyclePaste (W : SelectedV685Local A B q)
    (V : SelectedV685Local B C q) (g : SelectedV658Generator) :
    selectedV687Cycle (selectedV687Paste W V) g =
      selectedV687Cycle W g + selectedV687Cycle V g + 6 := by
  unfold selectedV687Cycle
  rw [selectedV687PasteSquareWeight, selectedV687PasteSquareWeight]
  omega

/-- No choice of left unit object works for the fixed raw paste, even
if one asks only for a morphism rather than an invertible unitor. -/
theorem selectedV687NoLeftUnitHom (I : SelectedV685Local A A q)
    (W : SelectedV685Local A B q) (g : SelectedV658Generator) :
    (¬ Nonempty (selectedV687Paste I W ⟶ W)) ∧
      (¬ Nonempty (W ⟶ selectedV687Paste I W)) := by
  have p := selectedV687CyclePaste I W g
  constructor
  · rintro ⟨u⟩
    have h := selectedV687CycleHom u g
    omega
  · rintro ⟨u⟩
    have h := selectedV687CycleHom u g
    omega

/-- The obstruction is symmetric in the choice of unit side. -/
theorem selectedV687NoRightUnitHom (W : SelectedV685Local A B q)
    (I : SelectedV685Local B B q) (g : SelectedV658Generator) :
    (¬ Nonempty (selectedV687Paste W I ⟶ W)) ∧
      (¬ Nonempty (W ⟶ selectedV687Paste W I)) := by
  have p := selectedV687CyclePaste W I g
  constructor
  · rintro ⟨u⟩
    have h := selectedV687CycleHom u g
    omega
  · rintro ⟨u⟩
    have h := selectedV687CycleHom u g
    omega

/-- The pointwise map is the actual retained v6.76 bifunctor. -/
def selectedV687Component {W W' : SelectedV685Local A B q}
    {V V' : SelectedV685Local B C q} (u : W ⟶ W') (v : V ⟶ V')
    (e : Edge) :
    selectedV685Object (selectedV687Paste W V) e ⟶
      selectedV685Object (selectedV687Paste W' V') e :=
  (selectedV676Bifunctor
    (F.obj (selectedV664Project.obj e) q).term
    (G.obj (selectedV664Project.obj e) q).term
    (H.obj (selectedV664Project.obj e) q).term).map
      (⟨u.app e, v.app e⟩ :
        (selectedV685Object W e, selectedV685Object V e) ⟶
          (selectedV685Object W' e, selectedV685Object V' e))

/-- The precise additional square compatibility obligation. It is not
asserted and not installed as a new axiom or quotient relation. -/
def SelectedV687PasteCompatible (A : SelectedV671Steps F)
    (B : SelectedV671Steps G) (C : SelectedV671Steps H)
    (q : SelectedV623Flag) : Prop :=
  ∀ {W W' : SelectedV685Local A B q} {V V' : SelectedV685Local B C q}
    (u : W ⟶ W') (v : V ⟶ V') (g : SelectedV658Generator),
    selectedV685Square (selectedV687Paste W V) g ≫
        (selectedV685Outgoing F C g q).map (selectedV687Component u v g.1) =
      (selectedV685Incoming A H g q).map (selectedV687Component u v g.2.1) ≫
        selectedV685Square (selectedV687Paste W' V') g

/-- Conditional lift: once compatibility is supplied, the existing
bifunctor gives the category laws, with no further quotient relations. -/
def selectedV687Compose (h : SelectedV687PasteCompatible A B C q) :
    (SelectedV685Local A B q × SelectedV685Local B C q) ⥤
      SelectedV685Local A C q where
  obj X := selectedV687Paste X.1 X.2
  map u := ⟨selectedV687Component u.1 u.2, h u.1 u.2⟩
  map_id X := by
    apply selectedV685Hom_ext
    intro e
    exact (selectedV676Bifunctor
      (F.obj (selectedV664Project.obj e) q).term
      (G.obj (selectedV664Project.obj e) q).term
      (H.obj (selectedV664Project.obj e) q).term).map_id
        (selectedV685Object X.1 e, selectedV685Object X.2 e)
  map_comp {X Y Z} u v := by
    apply selectedV685Hom_ext
    intro e
    exact (selectedV676Bifunctor
      (F.obj (selectedV664Project.obj e) q).term
      (G.obj (selectedV664Project.obj e) q).term
      (H.obj (selectedV664Project.obj e) q).term).map_comp
        (⟨u.1.app e, u.2.app e⟩ :
          (selectedV685Object X.1 e, selectedV685Object X.2 e) ⟶
            (selectedV685Object Y.1 e, selectedV685Object Y.2 e))
        (⟨v.1.app e, v.2.app e⟩ :
          (selectedV685Object Y.1 e, selectedV685Object Y.2 e) ⟶
            (selectedV685Object Z.1 e, selectedV685Object Z.2 e))

/-- Globally paste each actual flag, not a lower comparison lift. -/
def selectedV687GlobalPaste (X : SelectedV685Global A B)
    (Y : SelectedV685Global B C) : SelectedV685Global A C :=
  fun q => selectedV687Paste (X q) (Y q)

theorem selectedV687GlobalNoLeftUnit (I : SelectedV685Global A A)
    (X : SelectedV685Global A B) :
    (¬ Nonempty (selectedV687GlobalPaste I X ⟶ X)) ∧
      (¬ Nonempty (X ⟶ selectedV687GlobalPaste I X)) := by
  have hq : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  have hg : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  rcases hq with ⟨q⟩
  rcases hg with ⟨g⟩
  constructor
  · rintro ⟨u⟩
    exact (selectedV687NoLeftUnitHom (I q) (X q) g).1 ⟨u q⟩
  · rintro ⟨u⟩
    exact (selectedV687NoLeftUnitHom (I q) (X q) g).2 ⟨u q⟩

theorem selectedV687GlobalNoRightUnit (X : SelectedV685Global A B)
    (I : SelectedV685Global B B) :
    (¬ Nonempty (selectedV687GlobalPaste X I ⟶ X)) ∧
      (¬ Nonempty (X ⟶ selectedV687GlobalPaste X I)) := by
  have hq : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  have hg : Nonempty SelectedV658Generator :=
    Fintype.card_pos_iff.mp (by rw [selectedV658GeneratorCount]; decide)
  rcases hq with ⟨q⟩
  rcases hg with ⟨g⟩
  constructor
  · rintro ⟨u⟩
    exact (selectedV687NoRightUnitHom (X q) (I q) g).1 ⟨u q⟩
  · rintro ⟨u⟩
    exact (selectedV687NoRightUnitHom (X q) (I q) g).2 ⟨u q⟩

#print axioms selectedV687Paste
#print axioms selectedV687PasteRaw
#print axioms selectedV687PasteSquareWeight
#print axioms selectedV687Cycle
#print axioms selectedV687CycleHom
#print axioms selectedV687CyclePaste
#print axioms selectedV687NoLeftUnitHom
#print axioms selectedV687NoRightUnitHom
#print axioms selectedV687Component
#print axioms SelectedV687PasteCompatible
#print axioms selectedV687Compose
#print axioms selectedV687GlobalPaste
#print axioms selectedV687GlobalNoLeftUnit
#print axioms selectedV687GlobalNoRightUnit

end
end KUOS.Architecture.QiC60SharedEdgeV687
