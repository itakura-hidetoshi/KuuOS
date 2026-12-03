import KUOS.Architecture.QiC60SharedEdgeK5V6_12

/-!
Qi v6.13 R2: a common typed three/four-cell syntax over the actual nine
global F54 routes, simultaneously realized on the two physical faces.
All nine directed generators are the genuine reoriented native seams,
not graph equalities. The independent pentagonator remains a constructor
of the extended presentation. Raw higher witnesses are retained;
Peiffer-image equality does not assert equality of four-cell proofs.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV613
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV610
open KUOS.Architecture.QiC60SharedEdgeV611
open KUOS.Architecture.QiC60SharedEdgeV612
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

/-- Each generator has its actual directed global route endpoints. -/
inductive SelectedV613Face : Fin 9 → Fin 9 → Type where
  | pentagon7 : SelectedV613Face 0 3
  | square0 : SelectedV613Face 3 2
  | pentagon5 : SelectedV613Face 2 4
  | pentagon8 : SelectedV613Face 4 8
  | square1 : SelectedV613Face 8 7
  | pentagon3 : SelectedV613Face 7 6
  | pentagon6 : SelectedV613Face 6 5
  | square2 : SelectedV613Face 5 1
  | pentagon4 : SelectedV613Face 1 0

abbrev selectedV613LocalThree (e : Edge) (i j : Bool) (a b : Fin 9) :=
  NativeF55StructuralComparison (faceAt e j)
    (selectedV612Route e i j a) (selectedV612Route e i j b)

def selectedV613FaceRealize (e : Edge) (i j : Bool)
    {a b : Fin 9} (w : SelectedV613Face a b) :
    selectedV613LocalThree e i j a b := by
  cases w with
  | pentagon7 =>
    exact (nativeK5FirstExtendedTypedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | square0 =>
    exact (nativeK5NaturalitySquare0ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | pentagon5 =>
    exact (nativeK5Pentagon5ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | pentagon8 =>
    exact (nativeK5Pentagon8ExtendedContextFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | square1 =>
    exact (nativeK5NaturalitySquare1ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | pentagon3 =>
    exact (nativeK5Pentagon3ExtendedContextFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | pentagon6 =>
    exact (nativeK5Pentagon6ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | square2 =>
    exact (nativeK5NaturalitySquare2ForwardExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))
  | pentagon4 =>
    exact (nativeK5Pentagon4ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4))

def selectedV613FaceWord {a b : Fin 9} (w : SelectedV613Face a b) :
    NativeF55P94CWord :=
  match w with
  | .pentagon7 => -nativeK5PNPentagon
  | .square0 => nativeK5PNNaturality
  | .pentagon5 => -nativeK5PNPentagon
  | .pentagon8 => -nativeK5PNPentagon
  | .square1 => nativeK5PNNaturality
  | .pentagon3 => nativeK5PNPentagon
  | .pentagon6 => nativeK5PNPentagon
  | .square2 => -(-nativeK5PNNaturality)
  | .pentagon4 => nativeK5PNPentagon

theorem selectedV613FaceRealize_word (e : Edge) (i j : Bool)
    {a b : Fin 9} (w : SelectedV613Face a b) :
    (selectedV613FaceRealize e i j w).p94cGroupWord =
      selectedV613FaceWord w := by
  cases w with
  | pentagon7 =>
    change (nativeK5FirstExtendedTypedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = -nativeK5PNPentagon
    exact (nativeK5FirstExtendedTypedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = -nativeK5PNPentagon from rfl)
  | square0 =>
    change (nativeK5NaturalitySquare0ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = nativeK5PNNaturality
    exact (nativeK5NaturalitySquare0ExtendedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = nativeK5PNNaturality from rfl)
  | pentagon5 =>
    change (nativeK5Pentagon5ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = -nativeK5PNPentagon
    exact (nativeK5Pentagon5ExtendedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = -nativeK5PNPentagon from rfl)
  | pentagon8 =>
    change (nativeK5Pentagon8ExtendedContextFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = -nativeK5PNPentagon
    exact (nativeK5Pentagon8ExtendedContextFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = -nativeK5PNPentagon from rfl)
  | square1 =>
    change (nativeK5NaturalitySquare1ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = nativeK5PNNaturality
    exact (nativeK5NaturalitySquare1ExtendedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = nativeK5PNNaturality from rfl)
  | pentagon3 =>
    change (nativeK5Pentagon3ExtendedContextFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = nativeK5PNPentagon
    exact (nativeK5Pentagon3ExtendedContextFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = nativeK5PNPentagon from rfl)
  | pentagon6 =>
    change (nativeK5Pentagon6ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = nativeK5PNPentagon
    exact (nativeK5Pentagon6ExtendedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = nativeK5PNPentagon from rfl)
  | square2 =>
    change (nativeK5NaturalitySquare2ForwardExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = -(-nativeK5PNNaturality)
    exact (nativeK5NaturalitySquare2ForwardExtendedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = -(-nativeK5PNNaturality) from rfl)
  | pentagon4 =>
    change (nativeK5Pentagon4ExtendedFace
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).p94cGroupWord = nativeK5PNPentagon
    exact (nativeK5Pentagon4ExtendedFace_word
      (selectedV612Stage e i j 0)
      (selectedV612Stage e i j 1)
      (selectedV612Stage e i j 2)
      (selectedV612Stage e i j 3)
      (selectedV612Stage e i j 4)).trans (show _ = nativeK5PNPentagon from rfl)

/-- Free typed 3-cell expressions retain association and inverse history. -/
inductive SelectedV613Three : Fin 9 → Fin 9 → Type where
  | ident (a : Fin 9) : SelectedV613Three a a
  | face {a b : Fin 9} : SelectedV613Face a b → SelectedV613Three a b
  | reverse {a b : Fin 9} : SelectedV613Three a b → SelectedV613Three b a
  | trans {a b c : Fin 9} :
      SelectedV613Three a b → SelectedV613Three b c → SelectedV613Three a c

def selectedV613Realize (e : Edge) (i j : Bool) {a b : Fin 9}
    (w : SelectedV613Three a b) : selectedV613LocalThree e i j a b := by
  induction w with
  | ident a => exact .structural (.refl (selectedV612Route e i j a))
  | face f => exact selectedV613FaceRealize e i j f
  | reverse _ ih => exact ih.reverse
  | trans _ _ ih₁ ih₂ => exact .trans ih₁ ih₂

def selectedV613Word {a b : Fin 9} (w : SelectedV613Three a b) :
    NativeF55P94CWord := by
  induction w with
  | ident _ => exact 0
  | face f => exact selectedV613FaceWord f
  | reverse _ ih => exact -ih
  | trans _ _ ih₁ ih₂ => exact ih₁ + ih₂

theorem selectedV613Realize_word (e : Edge) (i j : Bool)
    {a b : Fin 9} (w : SelectedV613Three a b) :
    (selectedV613Realize e i j w).p94cGroupWord = selectedV613Word w := by
  induction w with
  | ident _ => rfl
  | face f => exact selectedV613FaceRealize_word e i j f
  | reverse f ih =>
    change (selectedV613Realize e i j f).reverse.p94cGroupWord =
      -selectedV613Word f
    rw [NativeF55StructuralComparison.reverse_word, ih]
  | trans f g ih₁ ih₂ =>
    change (selectedV613Realize e i j f).p94cGroupWord +
      (selectedV613Realize e i j g).p94cGroupWord =
      selectedV613Word f + selectedV613Word g
    rw [ih₁, ih₂]

theorem selectedV613BothWords (e : Edge) (i : Bool)
    {a b : Fin 9} (w : SelectedV613Three a b) :
    (selectedV613Realize e i false w).p94cGroupWord =
      (selectedV613Realize e i true w).p94cGroupWord :=
  (selectedV613Realize_word e i false w).trans
    (selectedV613Realize_word e i true w).symm

def selectedV613Cycle : SelectedV613Three 0 0 :=
  (.trans (.trans (.trans (.trans (.trans (.trans (.trans (.trans (.face .pentagon7) (.face .square0)) (.face .pentagon5)) (.face .pentagon8)) (.face .square1)) (.face .pentagon3)) (.face .pentagon6)) (.face .square2)) (.face .pentagon4))

theorem selectedV613Cycle_realize (e : Edge) (i j : Bool) :
    selectedV613Realize e i j selectedV613Cycle = selectedV612Cycle e i j := by
  rfl

theorem selectedV613Cycle_word :
    selectedV613Word selectedV613Cycle = nativeK5UniversalReorientedWord := rfl

theorem selectedV613Cycle_N (e : Edge) (i j : Bool) :
    nativeK5NaturalityCount (selectedV613Word selectedV613Cycle) = 3 := by
  calc
    _ = nativeK5NaturalityCount (selectedV613Realize e i j selectedV613Cycle).p94cGroupWord :=
      congrArg nativeK5NaturalityCount (selectedV613Realize_word e i j selectedV613Cycle).symm
    _ = 3 := by simpa only [selectedV613Cycle_realize] using selectedV612N e i j

/-- Common four-cell witnesses, never arbitrary word equalities. -/
inductive SelectedV613Four : {a b : Fin 9} →
    SelectedV613Three a b → SelectedV613Three a b → Type where
  | pentagonator : SelectedV613Four selectedV613Cycle (.ident 0)
  | ident {a b : Fin 9} (f : SelectedV613Three a b) : SelectedV613Four f f
  | reverse {a b : Fin 9} {f g : SelectedV613Three a b} :
      SelectedV613Four f g → SelectedV613Four g f
  | trans {a b : Fin 9} {f g h : SelectedV613Three a b} :
      SelectedV613Four f g → SelectedV613Four g h → SelectedV613Four f h
  | precompose {a b c : Fin 9} (prior : SelectedV613Three a b)
      {f g : SelectedV613Three b c} :
      SelectedV613Four f g → SelectedV613Four (.trans prior f) (.trans prior g)
  | postcompose {a b c : Fin 9} {f g : SelectedV613Three a b} :
      SelectedV613Four f g → (suffix : SelectedV613Three b c) →
        SelectedV613Four (.trans f suffix) (.trans g suffix)

def selectedV613RealizeFour (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j f) (selectedV613Realize e i j g) := by
  induction w with
  | pentagonator =>
    rw [selectedV613Cycle_realize]
    exact selectedV612Pentagonator e i j
  | ident f => exact .refl (selectedV613Realize e i j f)
  | reverse _ ih => exact .symm ih
  | trans _ _ ih₁ ih₂ => exact .trans ih₁ ih₂
  | precompose prior _ ih => exact .precompose (selectedV613Realize e i j prior) ih
  | postcompose _ suffix ih => exact .postcompose ih (selectedV613Realize e i j suffix)

def selectedV613BothWitnesses (e : Edge) (i : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    (j : Bool) → NativeK5StructuralFourCell (faceAt e j)
      (selectedV613Realize e i j f) (selectedV613Realize e i j g) :=
  fun j => selectedV613RealizeFour e i j w

theorem selectedV613BothRelators (e : Edge) (i : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    (selectedV613RealizeFour e i false w).toUniversalPeifferRelator =
      (selectedV613RealizeFour e i true w).toUniversalPeifferRelator := by
  apply Subtype.ext
  change (selectedV613Realize e i false f).p94cGroupWord -
    (selectedV613Realize e i false g).p94cGroupWord =
    (selectedV613Realize e i true f).p94cGroupWord -
    (selectedV613Realize e i true g).p94cGroupWord
  simp only [selectedV613Realize_word]

def selectedV613HorizontalTarget
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    SelectedV613Four (.trans f h) (.trans g k) :=
  .trans (.postcompose alpha h) (.precompose g beta)

def selectedV613HorizontalSource
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    SelectedV613Four (.trans f h) (.trans g k) :=
  .trans (.precompose f beta) (.postcompose alpha k)

theorem selectedV613HorizontalTarget_realize (e : Edge) (i j : Bool)
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV613RealizeFour e i j (selectedV613HorizontalTarget alpha beta) =
      (selectedV613RealizeFour e i j alpha).horizontalViaTarget
        (selectedV613RealizeFour e i j beta) := rfl

theorem selectedV613HorizontalSource_realize (e : Edge) (i j : Bool)
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV613RealizeFour e i j (selectedV613HorizontalSource alpha beta) =
      (selectedV613RealizeFour e i j alpha).horizontalViaSource
        (selectedV613RealizeFour e i j beta) := rfl

theorem selectedV613HorizontalPeiffer (e : Edge) (i j : Bool)
    {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    (selectedV613RealizeFour e i j
      (selectedV613HorizontalTarget alpha beta)).toUniversalPeifferRelator =
    (selectedV613RealizeFour e i j
      (selectedV613HorizontalSource alpha beta)).toUniversalPeifferRelator := by
  simpa only [selectedV613HorizontalTarget_realize, selectedV613HorizontalSource_realize] using
    NativeK5StructuralFourCell.horizontalPeifferCoherence
      (selectedV613RealizeFour e i j alpha) (selectedV613RealizeFour e i j beta)

theorem selectedV613ModThree (e : Edge) (i j : Bool)
    {a b : Fin 9} {f g : SelectedV613Three a b} (w : SelectedV613Four f g) :
    nativeK5NaturalityCountModThree (selectedV613Word f) =
      nativeK5NaturalityCountModThree (selectedV613Word g) := by
  simpa only [selectedV613Realize_word] using
    (selectedV613RealizeFour e i j w).modThree_sound

theorem selectedV613NoNOne (e : Edge) (i j : Bool)
    (f : SelectedV613Three 0 0)
    (hf : nativeK5NaturalityCount (selectedV613Word f) = 1) :
    ¬ Nonempty (SelectedV613Four f (.ident 0)) := by
  rintro ⟨w⟩
  have h := selectedV613ModThree e i j w
  change nativeK5NaturalityCountModThree (selectedV613Word f) =
    nativeK5NaturalityCountModThree 0 at h
  rw [nativeK5NaturalityCountModThree_apply, hf, map_zero] at h
  exact (by decide : (1 : ZMod 3) ≠ 0) h

/-- Genuine witness setoid, not equality of numerical observations. -/
def selectedV613Setoid (a b : Fin 9) : Setoid (SelectedV613Three a b) where
  r := fun f g => Nonempty (SelectedV613Four f g)
  iseqv := ⟨
    (fun f => ⟨.ident f⟩),
    (fun h => h.elim (fun w => ⟨.reverse w⟩)),
    (fun h k => h.elim (fun w => k.elim (fun v => ⟨.trans w v⟩)))⟩

def selectedV613LocalSetoid (e : Edge) (i j : Bool) (a b : Fin 9) :
    Setoid (selectedV613LocalThree e i j a b) :=
  NativeK5StructuralFourCell.setoid
    (r := selectedV612Route e i j a) (s := selectedV612Route e i j b)

def selectedV613ClassMap (e : Edge) (i j : Bool) (a b : Fin 9) :
    Quotient (selectedV613Setoid a b) →
      Quotient (selectedV613LocalSetoid e i j a b) :=
  Quotient.lift
    (fun f => Quotient.mk (selectedV613LocalSetoid e i j a b)
      (selectedV613Realize e i j f))
    (by
      intro f g h
      rcases h with ⟨w⟩
      exact Quotient.sound ⟨selectedV613RealizeFour e i j w⟩)

def selectedV613BothClasses (e : Edge) (i : Bool) (a b : Fin 9)
    (c : Quotient (selectedV613Setoid a b)) :
    (j : Bool) → Quotient (selectedV613LocalSetoid e i j a b) :=
  fun j => selectedV613ClassMap e i j a b c

theorem selectedV613Cycle_class :
    Quotient.mk (selectedV613Setoid 0 0) selectedV613Cycle =
      Quotient.mk (selectedV613Setoid 0 0) (.ident 0) :=
  Quotient.sound ⟨SelectedV613Four.pentagonator⟩

theorem selectedV613BothCycle_classes (e : Edge) (i : Bool) :
    selectedV613BothClasses e i 0 0
      (Quotient.mk (selectedV613Setoid 0 0) selectedV613Cycle) =
    selectedV613BothClasses e i 0 0
      (Quotient.mk (selectedV613Setoid 0 0) (.ident 0)) :=
  congrArg (selectedV613BothClasses e i 0 0) selectedV613Cycle_class

#print axioms SelectedV613Face
#print axioms selectedV613LocalThree
#print axioms selectedV613FaceRealize
#print axioms selectedV613FaceWord
#print axioms selectedV613FaceRealize_word
#print axioms SelectedV613Three
#print axioms selectedV613Realize
#print axioms selectedV613Word
#print axioms selectedV613Realize_word
#print axioms selectedV613BothWords
#print axioms selectedV613Cycle
#print axioms selectedV613Cycle_realize
#print axioms selectedV613Cycle_word
#print axioms selectedV613Cycle_N
#print axioms SelectedV613Four
#print axioms selectedV613RealizeFour
#print axioms selectedV613BothWitnesses
#print axioms selectedV613BothRelators
#print axioms selectedV613HorizontalTarget
#print axioms selectedV613HorizontalSource
#print axioms selectedV613HorizontalTarget_realize
#print axioms selectedV613HorizontalSource_realize
#print axioms selectedV613HorizontalPeiffer
#print axioms selectedV613ModThree
#print axioms selectedV613NoNOne
#print axioms selectedV613Setoid
#print axioms selectedV613LocalSetoid
#print axioms selectedV613ClassMap
#print axioms selectedV613BothClasses
#print axioms selectedV613Cycle_class
#print axioms selectedV613BothCycle_classes

end
end KUOS.Architecture.QiC60SharedEdgeV613
