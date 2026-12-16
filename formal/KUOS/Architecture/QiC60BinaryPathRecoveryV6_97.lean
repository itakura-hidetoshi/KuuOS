import KUOS.Architecture.QiC60PasteObjectObstructionV6_96

/-! Fixed two-edge recovery and directional separation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV697
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV693
open KUOS.Architecture.QiC60SharedEdgeV694
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section Pair
variable {S : Type} [Quiver.{0} S] (H : S → S → Cat.{0,0})
variable {A B C : S} (e : A ⟶ B) (d : B ⟶ C)

def selectedV697Pair (X : H A B) (Y : H B C) :=
  (selectedV688Compose H A B C).obj
    ((selectedV688Single H e).obj X, (selectedV688Single H d).obj Y)

def selectedV697Recovery (X X' : H A B) (Y Y' : H B C) :
    ((X ⟶ X') × (Y ⟶ Y')) ≃
      (selectedV697Pair H e d X Y ⟶ selectedV697Pair H e d X' Y') := by
  let O : Discrete PUnit := ⟨PUnit.unit⟩
  let E : ((X ⟶ X') × (Y ⟶ Y')) ≃
      (((O,X),Y) ⟶ ((O,X'),Y')) :=
    { toFun := fun f => ((𝟙 O, f.1), f.2)
      invFun := fun f => (f.1.2, f.2)
      left_inv := fun _ => rfl
      right_inv := fun _ => _root_.Prod.ext
        (_root_.Prod.ext (Subsingleton.elim _ _) rfl) rfl }
  let G := CategoryTheory.Sigma.incl (C := fun p : Quiver.Path A C =>
    (selectedV688Fibre H p : Type)) (e.toPath.comp d.toPath)
  let hG := Functor.FullyFaithful.ofFullyFaithful G
  exact E.trans hG.homEquiv

theorem selectedV697Horizontal {X X' : H A B} {Y Y' : H B C}
    (u : X ⟶ X') (v : Y ⟶ Y') :
    selectedV697Recovery H e d X X' Y Y' (u,v) =
      selectedV689Horizontal H ((selectedV688Single H e).map u)
        ((selectedV688Single H d).map v) := by
  rfl

theorem selectedV697Injective (X X' : H A B) (Y Y' : H B C) :
    Function.Injective (selectedV697Recovery H e d X X' Y Y') :=
  (selectedV697Recovery H e d X X' Y Y').injective
end Pair

variable {a b : Fin 9} {A B C : SelectedV688Vertex a b}
variable {X X' : SelectedV685Global A.steps B.steps}
variable {Y Y' : SelectedV685Global B.steps C.steps}

abbrev selectedV697Path (U : SelectedV685Global A.steps B.steps)
    (T : SelectedV685Global B.steps C.steps) :=
  selectedV697Pair selectedV688GlobalH (PUnit.unit : A ⟶ B) (PUnit.unit : B ⟶ C) U T

theorem selectedV697Reverse (u : X ⟶ X') (v : Y ⟶ Y')
    (r : selectedV697Path (A := A) (B := B) (C := C) X' Y' ⟶
      selectedV697Path (A := A) (B := B) (C := C) X Y) :
    ∀ q, SelectedV693Comm (u q) (v q) := by
  let z := (selectedV697Recovery selectedV688GlobalH (PUnit.unit : A ⟶ B)
    (PUnit.unit : B ⟶ C) X' X Y' Y).symm r
  have i : X' ⟶ X := z.1
  have j : Y' ⟶ Y := z.2
  intro q
  apply selectedV694Zero
  · intro t
    obtain ⟨g, rfl⟩ := selectedV695Coverage t
    have h := selectedV696Growth (u q) g
    have k := selectedV696Growth (i q) g
    omega
  · intro t
    obtain ⟨g, rfl⟩ := selectedV695Coverage t
    have h := selectedV696Growth (v q) g
    have k := selectedV696Growth (j q) g
    omega

theorem selectedV697Separation (u : X ⟶ X') (v : Y ⟶ Y')
    (q : SelectedV623Flag) (bad : ¬ SelectedV693Comm (u q) (v q)) :
    let P := selectedV697Path (A := A) (B := B) (C := C) X Y
    let R := selectedV697Path (A := A) (B := B) (C := C) X' Y'
    let M := selectedV687GlobalPaste X Y
    let N := selectedV687GlobalPaste X' Y'
    let Q := (selectedV688GlobalSingle A C).obj M
    Nonempty (P ⟶ R) ∧ (¬ Nonempty (R ⟶ P)) ∧
      (¬ Nonempty (M ⟶ N)) ∧ (¬ Nonempty (N ⟶ M)) ∧
      (¬ Nonempty (P ⟶ Q)) ∧ (¬ Nonempty (Q ⟶ P)) := by
  refine ⟨⟨selectedV697Recovery selectedV688GlobalH (PUnit.unit : A ⟶ B)
    (PUnit.unit : B ⟶ C) X X' Y Y' (u,v)⟩, ?_, ?_, ?_,
    selectedV691GlobalPasteBoundary (A := A) (B := B) (C := C) X Y⟩
  · rintro ⟨r⟩
    exact bad (selectedV697Reverse (A := A) (B := B) (C := C) u v r q)
  · rintro ⟨f⟩
    exact (selectedV696Separated (u q) (v q) bad).1 ⟨f q⟩
  · rintro ⟨f⟩
    exact (selectedV696Separated (u q) (v q) bad).2 ⟨f q⟩

theorem selectedV697Witness (D : SelectedV688Vertex a b) :
    ∃ L R T : SelectedV685Global D.steps D.steps,
      Nonempty (selectedV697Path (A := D) (B := D) (C := D) L T ⟶
        selectedV697Path (A := D) (B := D) (C := D) R T) ∧
      (¬ Nonempty (selectedV697Path (A := D) (B := D) (C := D) R T ⟶
        selectedV697Path (A := D) (B := D) (C := D) L T)) ∧
      (¬ Nonempty (selectedV687GlobalPaste L T ⟶ selectedV687GlobalPaste R T)) ∧
      (¬ Nonempty (selectedV687GlobalPaste R T ⟶ selectedV687GlobalPaste L T)) := by
  let T := selectedV685SelfGlobal D.steps
  let L : SelectedV685Global D.steps D.steps := fun p => selectedV695Before (T p)
  let R : SelectedV685Global D.steps D.steps := fun p => selectedV695After (T p)
  let u : L ⟶ R := fun p => selectedV695Move (T p)
  have hq : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨q⟩ := hq
  have h := selectedV697Separation (A := D) (B := D) (C := D) u (𝟙 T) q
    (selectedV695Counterexample (T q) (T q)).1
  exact ⟨L, R, T, h.1, h.2.1, h.2.2.1, h.2.2.2.1⟩

#print axioms selectedV697Pair
#print axioms selectedV697Recovery
#print axioms selectedV697Horizontal
#print axioms selectedV697Injective
#print axioms selectedV697Path
#print axioms selectedV697Reverse
#print axioms selectedV697Separation
#print axioms selectedV697Witness
end
end KUOS.Architecture.QiC60SharedEdgeV697
