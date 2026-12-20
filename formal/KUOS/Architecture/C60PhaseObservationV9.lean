import KUOS.Architecture.C60PhaseObservationV8
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: internal ring presentations and descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV9
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 128000000
set_option maxRecDepth 32768
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

variable {ι : Type} (U : ι → Opens base60) (V : Opens base60)
  (j : ∀ i, U i ⟶ V) (h : V ≤ iSup U)

def square (V : Opens base60) :=
  Bicategory.yoneda₀ (carrier (Fin 2 → ↥(ringSheaf.obj.obj (op V))))

def coord (i : Fin 2) : square V ⟶ Bicategory.yoneda₀ (sectionStack V) :=
  projection (↥(ringSheaf.obj.obj (op V))) i

def testSquare {F : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}} (p : Fin 2 → (square V ⟶ F)) (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) :
    (P ⟶ square V) ⥤ (Fin 2 → (P ⟶ F)) :=
  CategoryTheory.Functor.pi' (C := fun _ : Fin 2 => P ⟶ F)
    (fun i => Bicategory.postcomp P (p i))

/-- A cartesian ring presentation in the locally thin observation targets.
The chosen powers are tested against every input, including modifications. -/
structure InternalRing (V : Opens base60) (F : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) where
  proj : Fin 2 → (square V ⟶ F)
  universal : ∀ P, (testSquare V proj P).IsEquivalence
  terminalIso : ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a : P ⟶ Bicategory.yoneda₀ (carrier Unit)),
    Nonempty (a ≅ constant P ())
  terminalThin : ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a b : P ⟶ Bicategory.yoneda₀ (carrier Unit))
    (m n : a ⟶ b), m = n
  uniqueCell : ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a b : P ⟶ F) (m n : a ⟶ b), m = n
  add : square V ⟶ F
  mul : square V ⟶ F
  neg : F ⟶ F
  zero : Bicategory.yoneda₀ (carrier Unit) ⟶ F
  one : Bicategory.yoneda₀ (carrier Unit) ⟶ F
  plusAt : ∀ {P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}, (P ⟶ F) → (P ⟶ F) → (P ⟶ F)
  timesAt : ∀ {P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}, (P ⟶ F) → (P ⟶ F) → (P ⟶ F)
  negAt : ∀ {P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}, (P ⟶ F) → (P ⟶ F)
  zeroAt : ∀ P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}, P ⟶ F
  oneAt : ∀ P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}, P ⟶ F
  binary : ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (q : P ⟶ square V),
    Nonempty ((q ≫ add) ≅ plusAt (q ≫ proj 0) (q ≫ proj 1)) ∧
    Nonempty ((q ≫ mul) ≅ timesAt (q ≫ proj 0) (q ≫ proj 1))
  unary : ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a : P ⟶ F), Nonempty ((a ≫ neg) ≅ negAt a)
  nullary : ∀ P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0},
    Nonempty ((constant P () ≫ zero) ≅ zeroAt P) ∧ Nonempty ((constant P () ≫ one) ≅ oneAt P)
  laws : ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a b c : P ⟶ F),
    Nonempty (plusAt (plusAt a b) c ≅ plusAt a (plusAt b c)) ∧
    Nonempty (plusAt a b ≅ plusAt b a) ∧
    Nonempty (plusAt (zeroAt P) a ≅ a) ∧
    Nonempty (plusAt (negAt a) a ≅ zeroAt P) ∧
    Nonempty (timesAt (timesAt a b) c ≅ timesAt a (timesAt b c)) ∧
    Nonempty (timesAt a b ≅ timesAt b a) ∧
    Nonempty (timesAt (oneAt P) a ≅ a) ∧
    Nonempty (timesAt a (plusAt b c) ≅ plusAt (timesAt a b) (timesAt a c))

def localCoord (i : Fin 2) : square V ⟶ families U :=
  coord V i ≫ (represented U V j h).hom

include h in
theorem localSquare (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) :
    (testSquare V (localCoord U V j h) P).IsEquivalence := by
  let E := represented U V j h
  let T := (densityPost P E).symm
  let G := testSquare V (coord V) P
  letI : G.IsEquivalence := powers P (Fin 2) (↥(ringSheaf.obj.obj (op V)))
  let L := testSquare V (localCoord U V j h) P
  letI : L.Faithful := ⟨fun {_ _} {m n} _ => parallel m n⟩
  letI : L.Full := by
    constructor
    intro a b m
    have k : G.obj a ⟶ G.obj b := fun i =>
      T.functor.preimage ((α_ a (coord V i) E.hom).hom ≫ m i ≫ (α_ b (coord V i) E.hom).inv)
    refine ⟨G.preimage k, ?_⟩
    funext i
    apply localParallel
  letI : L.EssSurj := by
    constructor
    intro a
    let b := G.objPreimage (fun i => T.inverse.obj (a i))
    let e := G.objObjPreimageIso (fun i => T.inverse.obj (a i))
    refine ⟨b, ⟨?_⟩⟩
    apply CategoryTheory.Pi.isoMk
    intro i
    have ei : G.obj b i ≅ T.inverse.obj (a i) :=
      ⟨e.hom i, e.inv i, parallel _ _, parallel _ _⟩
    exact (α_ b (coord V i) E.hom).symm ≪≫ T.functor.mapIso ei ≪≫ T.counitIso.app (a i)
  change L.IsEquivalence
  exact ⟨inferInstance, inferInstance, inferInstance⟩

def observationObject : InternalRing V (Bicategory.yoneda₀ (sectionStack V)) where
  proj := coord V
  universal := fun P => powers P (Fin 2) (↥(ringSheaf.obj.obj (op V)))
  terminalIso _ a := terminalSource a
  terminalThin _ _ _ m n := parallel m n
  uniqueCell _ _ _ m n := globalParallel V m n
  add := obsAdd V (coord V 0) (coord V 1)
  mul := obsMul V (coord V 0) (coord V 1)
  neg := obsNeg V (𝟙 _)
  zero := scalar V (Bicategory.yoneda₀ (carrier Unit)) 0
  one := scalar V (Bicategory.yoneda₀ (carrier Unit)) 1
  plusAt := obsAdd V
  timesAt := obsMul V
  negAt := obsNeg V
  zeroAt P := scalar V P 0
  oneAt P := scalar V P 1
  binary P q := by
    constructor
    all_goals
      constructor
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
      apply Cat.Hom.isoMk
      refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
      exact Iso.refl _
  unary P a := by
    all_goals
      constructor
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
      apply Cat.Hom.isoMk
      refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
      exact Iso.refl _
  nullary P := by
    constructor
    all_goals
      constructor
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
      apply Cat.Hom.isoMk
      refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
      exact Iso.refl _
  laws _ a b c := obsRing V a b c

def descentObject (j : ∀ i, U i ⟶ V) (h : V ≤ iSup U) : InternalRing V (families U) where
  proj := localCoord U V j h
  universal := localSquare U V j h
  terminalIso _ a := terminalSource a
  terminalThin _ _ _ m n := parallel m n
  uniqueCell _ _ _ m n := localParallel U m n
  add := descAdd U (localCoord U V j h 0) (localCoord U V j h 1)
  mul := descMul U (localCoord U V j h 0) (localCoord U V j h 1)
  neg := descNeg U (𝟙 _)
  zero := scalarFamily U V j h (Bicategory.yoneda₀ (carrier Unit)) 0
  one := scalarFamily U V j h (Bicategory.yoneda₀ (carrier Unit)) 1
  plusAt := descAdd U
  timesAt := descMul U
  negAt := descNeg U
  zeroAt P := scalarFamily U V j h P 0
  oneAt P := scalarFamily U V j h P 1
  binary P q := by
    constructor
    all_goals
      constructor
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
      apply componentIso
      intro x i
      exact Iso.refl _
  unary P a := by
    all_goals
      constructor
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
      apply componentIso
      intro x i
      exact Iso.refl _
  nullary P := by
    constructor
    all_goals
      constructor
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
      apply componentIso
      intro x i
      exact Iso.refl _
  laws _ a b c := descRing U V j h a b c

variable {F G : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}

/-- Preservation of the five operations on all generalized inputs. -/
def Preserves (R : InternalRing V F) (S : InternalRing V G) (f : F ⟶ G) : Prop :=
  ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a b : P ⟶ F),
    Nonempty ((R.plusAt a b ≫ f) ≅ S.plusAt (a ≫ f) (b ≫ f)) ∧
    Nonempty ((R.timesAt a b ≫ f) ≅ S.timesAt (a ≫ f) (b ≫ f)) ∧
    Nonempty ((R.negAt a ≫ f) ≅ S.negAt (a ≫ f)) ∧
    Nonempty ((R.zeroAt P ≫ f) ≅ S.zeroAt P) ∧
    Nonempty ((R.oneAt P ≫ f) ≅ S.oneAt P)

include h in
theorem descentPreserves :
    Preserves V (observationObject V) (descentObject U V j h) (represented U V j h).hom ∧
    Preserves V (descentObject U V j h) (observationObject V) (represented U V j h).inv := by
  constructor
  · intro P a b
    exact ⟨⟨forward U V j h 0 a b⟩, ⟨forward U V j h 1 a b⟩, ⟨forward U V j h 2 a a⟩,
      ⟨Iso.refl _⟩, ⟨Iso.refl _⟩⟩
  · intro P a b
    exact ⟨⟨backwardOp U V j h 0 a b⟩, ⟨backwardOp U V j h 1 a b⟩,
      ⟨backwardOp U V j h 2 a a⟩, ⟨scalarReturn U V j h P 0⟩, ⟨scalarReturn U V j h P 1⟩⟩

def ringDescent (h : V ≤ iSup U) :
    { e : Bicategory.Equivalence (Bicategory.yoneda₀ (sectionStack V)) (families U) //
      Preserves V (observationObject V) (descentObject U V j h) e.hom ∧
      Preserves V (descentObject U V j h) (observationObject V) e.inv } :=
  ⟨represented U V j h, descentPreserves U V j h⟩

include h in
theorem internalSquares :
    let R := observationObject V
    let S := descentObject U V j h
    let e := (ringDescent U V j h).val
    (∀ i, R.proj i ≫ e.hom = S.proj i) ∧
    Nonempty ((R.add ≫ e.hom) ≅ S.add) ∧ Nonempty ((R.mul ≫ e.hom) ≅ S.mul) ∧
    Nonempty ((R.neg ≫ e.hom) ≅ (e.hom ≫ S.neg)) ∧
    (R.zero ≫ e.hom = S.zero) ∧ (R.one ≫ e.hom = S.one) := by
  refine ⟨fun _ => rfl, ⟨forward U V j h 0 (coord V 0) (coord V 1)⟩,
    ⟨forward U V j h 1 (coord V 0) (coord V 1)⟩, ?_, rfl, rfl⟩
  constructor
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro x i
  exact Classical.choice (calcRestrict (j i) 2 x x)

end
#print axioms square
#print axioms coord
#print axioms testSquare
#print axioms InternalRing
#print axioms localCoord
#print axioms localSquare
#print axioms observationObject
#print axioms descentObject
#print axioms Preserves
#print axioms descentPreserves
#print axioms ringDescent
#print axioms internalSquares
end KUOS.Architecture.C60PhaseObservationV9
