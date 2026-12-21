import KUOS.Architecture.C60PhaseObservationV16
import KUOS.Architecture.DependentOriginationEtaV11
import Mathlib.Tactic.Ring

/-! C60 phase observations: a parametric unit obstruction to normalization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV17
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
set_option maxHeartbeats 500000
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

open KUOS.Architecture.C60PhaseObservationV16

local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas

variable {P : Ambient} (k : Sec) (a b c : P ⟶ copied)
  (Z : Probe) (x : P.obj Z) (t : SiteB) (y : (underlyingB Z.unop).obj t)

/-- First coordinate of the product after changing coordinates by (x,u) ↦ (x+ku,u). -/
def twisted (x u y v : Sec) : Sec := (x + k*u)*(y + k*v) + -(k*(u*v))

theorem twistAssoc (x u y v z w : Sec) :
    twisted k (twisted k x u y v) (u*v) z w =
      twisted k x u (twisted k y v z w) (v*w) := by
  unfold twisted
  ring

theorem twistComm (x u y v : Sec) :
    twisted k x u y v = twisted k y v x u := by
  unfold twisted
  ring

theorem twistUnit (x u : Sec) : twisted k (1-k) 1 x u = x := by
  unfold twisted
  ring

theorem twistDist (x u y v z w : Sec) :
    twisted k x u (y+z) (v+w) = twisted k x u y v + twisted k x u z w := by
  unfold twisted
  ring

def shifted (a : P ⟶ copied) : P ⟶ Gbl :=
  obsAdd ⊤ (front a) (obsMul ⊤ (scalar ⊤ P k) (decode a))

def timesT (a b : P ⟶ copied) : P ⟶ copied :=
  let uv := obsMul ⊤ (decode a) (decode b)
  pack (obsAdd ⊤ (obsMul ⊤ (shifted k a) (shifted k b))
    (obsNeg ⊤ (obsMul ⊤ (scalar ⊤ P k) uv))) uv

def unitT (P : Ambient) : P ⟶ copied := pack (scalar ⊤ P (1-k)) (scalar ⊤ P 1)

theorem visT :
    valAt (front (timesT k a b)) Z x t y =
      twisted k (valAt (front a) Z x t y) (valAt (decode a) Z x t y)
        (valAt (front b) Z x t y) (valAt (decode b) Z x t y) := rfl

theorem auxT :
    valAt (decode (timesT k a b)) Z x t y =
      valAt (decode a) Z x t y * valAt (decode b) Z x t y :=
  decoded Z x t y (timesT k a b) (obsMul ⊤ (decode a) (decode b)) (fun _ _ => rfl)

theorem visUnitT : valAt (front (unitT k P)) Z x t y = 1-k := rfl

theorem auxUnitT : valAt (decode (unitT k P)) Z x t y = 1 :=
  decoded Z x t y (unitT k P) (scalar ⊤ P 1) (fun _ _ => rfl)

theorem twistOnAxes (x y : Sec) : x*y = twisted k x 0 y 0 := by
  unfold twisted
  ring

theorem binaryT (q : P ⟶ square ⊤) :
    Nonempty ((q ≫ ((observationObject ⊤).mul ≫ embedCopy)) ≅
      timesT k (q ≫ copyCoord 0) (q ≫ copyCoord 1)) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  let a := q ≫ copyCoord 0
  let b := q ≫ copyCoord 1
  have e := visT k a b Z x t y
  simp only [a, b, auxCoord] at e
  exact (twistOnAxes k (valAt (front a) Z x t y)
    (valAt (front b) Z x t y)).trans e.symm

theorem nullT (P : Ambient) :
    Nonempty ((constant P () ≫ constArrow (1-k)) ≅ unitT k P) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact Eq.refl (1-k)

theorem lawsT :
    Nonempty (plusC (plusC a b) c ≅ plusC a (plusC b c)) ∧
    Nonempty (plusC a b ≅ plusC b a) ∧
    Nonempty (plusC (numC P 0) a ≅ a) ∧
    Nonempty (plusC (negC a) a ≅ numC P 0) ∧
    Nonempty (timesT k (timesT k a b) c ≅ timesT k a (timesT k b c)) ∧
    Nonempty (timesT k a b ≅ timesT k b a) ∧
    Nonempty (timesT k (unitT k P) a ≅ a) ∧
    Nonempty (timesT k a (plusC b c) ≅ plusC (timesT k a b) (timesT k a c)) := by
  obtain ⟨aa, ac, az, an, _⟩ := lawsC a b c
  refine ⟨aa, ac, az, an, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
    (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_⟩
  all_goals intro Z x t y
  · simp only [visT, auxT]
    apply twistAssoc
  · simp only [visT]
    apply twistComm
  · simp only [visT, visUnitT, auxUnitT]
    apply twistUnit
  · simp only [visT, visPlus, auxPlus]
    apply twistDist

def twistRing : InternalRing ⊤ copied :=
  { exampleRing with
    one := constArrow (1-k)
    oneAt := unitT k
    timesAt := timesT k
    binary := fun _ q => ⟨binaryAdd q, binaryT k q⟩
    nullary := fun P => ⟨nullC P 0, nullT k P⟩
    laws := fun _ a b c => lawsT k a b c }

def UnitTest : Prop :=
  ∀ (P : Ambient) (a : P ⟶ copied), Nonempty (prodN exampleRing (unitT k P) a ≅ a)

theorem samePair : liftPair (twistRing k) a b = liftPair exampleRing a b := by
  unfold liftPair
  rfl

theorem sameSum : sumN (twistRing k) a b = sumN exampleRing a b := by
  unfold sumN
  rw [samePair]
  rfl

theorem sameProd : prodN (twistRing k) a b = prodN exampleRing a b := by
  unfold prodN
  rw [samePair]
  rfl

theorem normalIffUnit : NormalLaws (twistRing k) ↔ UnitTest k := by
  simp only [NormalLaws, sameSum, sameProd]
  constructor
  · intro h P a
    exact (h P a a a).2.2.2.2.2.2.1
  · intro h P a b c
    obtain ⟨aa, ac, az, an, ma, mc, _, md⟩ := repairedLaws P a b c
    exact ⟨aa, ac, az, an, ma, mc, h P a, md⟩

theorem scalarUnit (h : (1-k)*1 = (1 : Sec)) : k = 0 := by
  rw [mul_one] at h
  have e : (1 : Sec) = 1 + k := sub_eq_iff_eq_add.mp h
  exact add_left_cancel (e.symm.trans (add_zero (1 : Sec)).symm)

theorem readUnitProd :
    valAt (front (prodN exampleRing (unitT k P) a)) Z x t y =
      (1-k) * valAt (front a) Z x t y :=
  readProd (unitT k P) a Z x t y

theorem unitIffZero : UnitTest k ↔ k = 0 := by
  constructor
  · intro h
    let P := Bicategory.yoneda₀ (carrier Unit)
    let Z : Probe := op (carrier Unit)
    let t : SiteB := ⟨op (op ((⊤ : MorphismProperty Site).Q.obj (.vertex (.first (.northSpoke 0)))))⟩
    have e := (isoTest _ _).mp (h P (numC P 1)) Z (𝟙 (carrier Unit)) t (Discrete.mk ())
    apply scalarUnit k
    exact (readUnitProd k (numC P 1) Z (𝟙 (carrier Unit)) t (Discrete.mk ())).symm.trans e
  · intro hk P a
    apply (isoTest _ _).mpr
    intro Z x t y
    exact (readUnitProd k a Z x t y).trans (by rw [hk, sub_zero, one_mul])

theorem normalIffZero : NormalLaws (twistRing k) ↔ k = 0 :=
  (normalIffUnit k).trans (unitIffZero k)

theorem obstruction (hk : k ≠ 0) : ¬ NormalLaws (twistRing k) :=
  fun h => hk ((normalIffZero k).mp h)

theorem noAction (hk : k ≠ 0) : ¬ Acts (twistRing k) :=
  fun h => obstruction k hk (normalOfActs _ h)

theorem notUniversal : ¬ ∀ (V : Opens base60) (F : Ambient) (R : InternalRing V F),
    NormalLaws R := by
  intro h
  have ne : (1 : Sec) ≠ 0 := by
    intro e
    let d : ↥(⊤ : Opens base60) := ⟨Dart.first (.northSpoke 0), trivial⟩
    have hn : (1 : ZMod 5) ≠ 0 := by decide
    exact hn (congrFun e d)
  exact obstruction 1 ne (h ⊤ copied (twistRing 1))

end
#print axioms twisted
#print axioms twistAssoc
#print axioms twistComm
#print axioms twistUnit
#print axioms twistDist
#print axioms shifted
#print axioms timesT
#print axioms unitT
#print axioms visT
#print axioms auxT
#print axioms visUnitT
#print axioms auxUnitT
#print axioms twistOnAxes
#print axioms binaryT
#print axioms nullT
#print axioms lawsT
#print axioms twistRing
#print axioms UnitTest
#print axioms samePair
#print axioms sameSum
#print axioms sameProd
#print axioms normalIffUnit
#print axioms scalarUnit
#print axioms readUnitProd
#print axioms unitIffZero
#print axioms normalIffZero
#print axioms obstruction
#print axioms noAction
#print axioms notUniversal
end KUOS.Architecture.C60PhaseObservationV17
