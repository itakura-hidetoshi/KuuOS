import KUOS.Architecture.C60PhaseObservationV15
import KUOS.Architecture.DependentOriginationEtaV11
import Mathlib.Tactic.Ring

/-! C60 phase observations: normalization and exact loss of binary information.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV16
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
set_option maxHeartbeats 2400000
set_option maxRecDepth 8192
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

open KUOS.Architecture.C60PhaseObservationV11

open KUOS.Architecture.C60PhaseObservationV12

open KUOS.Architecture.C60PhaseObservationV13

open KUOS.Architecture.C60PhaseObservationV14

open KUOS.Architecture.C60PhaseObservationV15

variable {V : Opens base60} {F P : Ambient} (R : InternalRing V F)

def sumN (a b : P ⟶ F) : P ⟶ F := liftPair R a b ≫ R.add

def prodN (a b : P ⟶ F) : P ⟶ F := liftPair R a b ≫ R.mul

def NormalLaws : Prop :=
  ∀ (P : Ambient) (a b c : P ⟶ F),
    Nonempty (sumN R (sumN R a b) c ≅ sumN R a (sumN R b c)) ∧
    Nonempty (sumN R a b ≅ sumN R b a) ∧
    Nonempty (sumN R (R.zeroAt P) a ≅ a) ∧
    Nonempty (sumN R (R.negAt a) a ≅ R.zeroAt P) ∧
    Nonempty (prodN R (prodN R a b) c ≅ prodN R a (prodN R b c)) ∧
    Nonempty (prodN R a b ≅ prodN R b a) ∧
    Nonempty (prodN R (R.oneAt P) a ≅ a) ∧
    Nonempty (prodN R a (sumN R b c) ≅ sumN R (prodN R a b) (prodN R a c))

theorem onPairs (q : P ⟶ square V) :
    Nonempty ((q ≫ R.add) ≅ sumN R (q ≫ R.proj 0) (q ≫ R.proj 1)) ∧
    Nonempty ((q ≫ R.mul) ≅ prodN R (q ≫ R.proj 0) (q ≫ R.proj 1)) := by
  obtain ⟨⟨u⟩, ⟨v⟩⟩ := R.binary P q
  obtain ⟨⟨x⟩, ⟨y⟩⟩ := representedMatches R q
  exact ⟨⟨u ≪≫ x.symm⟩, ⟨v ≪≫ y.symm⟩⟩

def normalizeRing (h : NormalLaws R) : InternalRing V F :=
  { R with
    plusAt := sumN R
    timesAt := prodN R
    binary := fun _ q => onPairs R q
    laws := h }

theorem normalActs (h : NormalLaws R) : Acts (normalizeRing R h) := by
  intro P a b c d m n
  let k : (a, b) ⟶ (c, d) := ⟨m, n⟩
  exact ⟨⟨(binaryFunctor R P R.add).map k⟩, ⟨(binaryFunctor R P R.mul).map k⟩,
    negAction R m⟩

theorem unchangedIff (h : NormalLaws R) :
    (∀ (P : Ambient) (a b : P ⟶ F),
      Nonempty ((normalizeRing R h).plusAt a b ≅ R.plusAt a b) ∧
      Nonempty ((normalizeRing R h).timesAt a b ≅ R.timesAt a b)) ↔ Acts R :=
  (actsIffMatches R).symm

theorem idempotentRing (h : NormalLaws R) (k : NormalLaws (normalizeRing R h)) :
    normalizeRing (normalizeRing R h) k = normalizeRing R h := rfl

theorem normalOfActs (h : Acts R) : NormalLaws R := by
  intro P a b c
  let A (x y : P ⟶ F) : sumN R x y ≅ R.plusAt x y :=
    Classical.choice (((actsIffMatches R).mp h P x y).1)
  let M (x y : P ⟶ F) : prodN R x y ≅ R.timesAt x y :=
    Classical.choice (((actsIffMatches R).mp h P x y).2)
  let lift {x y u v : P ⟶ F} (p : x ≅ u) (q : y ≅ v) :
      sumN R x y ≅ R.plusAt u v :=
    A x y ≪≫ Classical.choice ((stableOfActs R h P x y u v p q).1)
  let mult {x y u v : P ⟶ F} (p : x ≅ u) (q : y ≅ v) :
      prodN R x y ≅ R.timesAt u v :=
    M x y ≪≫ Classical.choice ((stableOfActs R h P x y u v p q).2)
  obtain ⟨⟨aa⟩, ⟨ac⟩, ⟨az⟩, ⟨an⟩, ⟨ma⟩, ⟨mc⟩, ⟨mo⟩, ⟨md⟩⟩ := R.laws P a b c
  exact ⟨⟨lift (A a b) (Iso.refl c) ≪≫ aa ≪≫ (lift (Iso.refl a) (A b c)).symm⟩,
    ⟨A a b ≪≫ ac ≪≫ (A b a).symm⟩, ⟨A _ a ≪≫ az⟩, ⟨A _ a ≪≫ an⟩,
    ⟨mult (M a b) (Iso.refl c) ≪≫ ma ≪≫ (mult (Iso.refl a) (M b c)).symm⟩,
    ⟨M a b ≪≫ mc ≪≫ (M b a).symm⟩, ⟨M _ a ≪≫ mo⟩,
    ⟨mult (Iso.refl a) (A b c) ≪≫ md ≪≫ (lift (M a b) (M a c)).symm⟩⟩

theorem twice (h : NormalLaws R) :
    normalizeRing (normalizeRing R h) (normalOfActs _ (normalActs R h)) =
      normalizeRing R h := idempotentRing R h _

local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas

variable (a b : P ⟶ copied) (Z : Probe) (x : P.obj Z) (t : SiteB)
  (y : (underlyingB Z.unop).obj t)

theorem readSum :
    valAt (front (sumN exampleRing a b)) Z x t y =
      valAt (front a) Z x t y + valAt (front b) Z x t y := by
  let q := liftPair exampleRing a b
  have l := (isoTest (q ≫ copyCoord 0) a).mp ⟨liftLeft exampleRing a b⟩ Z x t y
  have r := (isoTest (q ≫ copyCoord 1) b).mp ⟨liftRight exampleRing a b⟩ Z x t y
  have e := (isoTest (sumN exampleRing a b)
    (plusC (q ≫ copyCoord 0) (q ≫ copyCoord 1))).mp (binaryAdd q) Z x t y
  exact e.trans ((visPlus _ _ Z x t y).trans (congrArg₂ (· + ·) l r))

theorem readProd :
    valAt (front (prodN exampleRing a b)) Z x t y =
      valAt (front a) Z x t y * valAt (front b) Z x t y := by
  let q := liftPair exampleRing a b
  have l := (isoTest (q ≫ copyCoord 0) a).mp ⟨liftLeft exampleRing a b⟩ Z x t y
  have r := (isoTest (q ≫ copyCoord 1) b).mp ⟨liftRight exampleRing a b⟩ Z x t y
  have e := (isoTest (prodN exampleRing a b)
    (timesC (q ≫ copyCoord 0) (q ≫ copyCoord 1))).mp (binaryMul q) Z x t y
  refine e.trans ?_
  simp only [visTimes, auxCoord, zero_mul, add_zero, l, r]

theorem repairedLaws : NormalLaws exampleRing := by
  intro P a b c
  change
    Nonempty (sumN exampleRing (sumN exampleRing a b) c ≅ sumN exampleRing a (sumN exampleRing b c)) ∧
    Nonempty (sumN exampleRing a b ≅ sumN exampleRing b a) ∧
    Nonempty (sumN exampleRing (numC P 0) a ≅ a) ∧
    Nonempty (sumN exampleRing (negC a) a ≅ numC P 0) ∧
    Nonempty (prodN exampleRing (prodN exampleRing a b) c ≅ prodN exampleRing a (prodN exampleRing b c)) ∧
    Nonempty (prodN exampleRing a b ≅ prodN exampleRing b a) ∧
    Nonempty (prodN exampleRing (numC P 1) a ≅ a) ∧
    Nonempty (prodN exampleRing a (sumN exampleRing b c) ≅ sumN exampleRing (prodN exampleRing a b) (prodN exampleRing a c))
  refine ⟨(isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
    (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
    (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_⟩
  all_goals intro Z x t y
  · simp only [readSum, add_assoc]
  · simp only [readSum]
    apply add_comm
  · simp only [readSum, visNum, zero_add]
  · simp only [readSum, visNeg, visNum, neg_add_cancel]
  · simp only [readProd, mul_assoc]
  · simp only [readProd]
    apply mul_comm
  · simp only [readProd, visNum, one_mul]
  · simp only [readProd, readSum, mul_add]

def repaired : InternalRing ⊤ copied := normalizeRing exampleRing repairedLaws

theorem repairedActs : Acts repaired := normalActs exampleRing repairedLaws

theorem sumPreserved : Nonempty (sumN exampleRing a b ≅ plusC a b) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact (readSum a b Z x t y).trans (visPlus a b Z x t y).symm

theorem prodPreservedIff :
    Nonempty (prodN exampleRing a b ≅ timesC a b) ↔
    ∀ Z x t y, valAt (decode a) Z x t y * valAt (decode b) Z x t y = 0 := by
  rw [isoTest]
  constructor
  · intro h Z x t y
    have k := h Z x t y
    rw [readProd, visTimes] at k
    exact add_left_cancel (k.symm.trans (add_zero _).symm)
  · intro h Z x t y
    rw [readProd, visTimes, h Z x t y, add_zero]

theorem genuineLoss :
    ¬ ∀ (P : Ambient) (a b : P ⟶ copied), Nonempty (repaired.timesAt a b ≅ timesC a b) := by
  intro h
  exact failsActs ((unchangedIff exampleRing repairedLaws).mp
    (fun P a b => ⟨sumPreserved a b, h P a b⟩))

end
#print axioms sumN
#print axioms prodN
#print axioms NormalLaws
#print axioms onPairs
#print axioms normalizeRing
#print axioms normalActs
#print axioms unchangedIff
#print axioms idempotentRing
#print axioms normalOfActs
#print axioms twice
#print axioms readSum
#print axioms readProd
#print axioms repairedLaws
#print axioms repaired
#print axioms repairedActs
#print axioms sumPreserved
#print axioms prodPreservedIff
#print axioms genuineLoss
end KUOS.Architecture.C60PhaseObservationV16
