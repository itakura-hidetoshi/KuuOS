import KUOS.Architecture.C60PhaseObservationV19
import Mathlib.Tactic.Ring
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: recovery and local correction of the multiplication defect.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV20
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
set_option maxHeartbeats 1800000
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

open KUOS.Architecture.C60PhaseObservationV17

open KUOS.Architecture.C60PhaseObservationV18

open KUOS.Architecture.C60PhaseObservationV19
open KUOS.Architecture.WuxingCyclicPaths KUOS.Architecture.WuxingPentagonUnified

local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas

variable {P : Ambient} (k d : Sec) (a b c : P ⟶ copied)
  (Z : Probe) (x : P.obj Z) (t : SiteB) (y : (underlyingB Z.unop).obj t)

def difference (a b : P ⟶ copied) : P ⟶ copied := plusC a (negC b)

theorem readDifference :
    valAt (front (difference a b)) Z x t y =
      valAt (front a) Z x t y - valAt (front b) Z x t y := by
  simp only [difference, visPlus, visNeg, sub_eq_add_neg]

def assocDefect (a b c : P ⟶ copied) : P ⟶ copied :=
  let m := fun u v : P ⟶ copied => prodN (offsetRing k) u v
  difference (m (m a b) c) (m a (m b c))

def distDefect (a b c : P ⟶ copied) : P ⟶ copied :=
  let m := fun u v : P ⟶ copied => prodN (offsetRing k) u v
  let s := fun u v : P ⟶ copied => sumN (offsetRing k) u v
  difference (s (m a b) (m a c)) (m a (s b c))

theorem assocScalar (r s u : Sec) :
    ((r*s+k)*u+k) - (r*(s*u+k)+k) = k*(u-r) := by ring

theorem distScalar (r s u : Sec) :
    (r*s+k + (r*u+k)) - (r*(s+u)+k) = k := by ring

theorem readAssoc :
    valAt (front (assocDefect k a b c)) Z x t y =
      k * (valAt (front c) Z x t y - valAt (front a) Z x t y) := by
  simp only [assocDefect, readDifference, offsetProdRead]
  apply assocScalar

theorem readDist :
    valAt (front (distDefect k a b c)) Z x t y = k := by
  simp only [distDefect, readDifference, offsetSumRead, offsetProdRead]
  apply distScalar

theorem recoverAssoc :
    Nonempty (assocDefect k (numC P 0) b (numC P 1) ≅ numC P k) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  simp only [readAssoc, visNum, sub_zero, mul_one]

theorem recoverDist :
    Nonempty (distDefect k a b c ≅ numC P k) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact readDist k a b c Z x t y

def corrected (a b : P ⟶ copied) : P ⟶ copied :=
  difference (prodN (offsetRing k) a b) (numC P d)

theorem readCorrection :
    valAt (front (corrected k d a b)) Z x t y =
      valAt (front a) Z x t y * valAt (front b) Z x t y + (k-d) := by
  simp only [corrected, readDifference, offsetProdRead, visNum, add_sub_assoc]

theorem residual :
    Nonempty (corrected k d a b ≅ prodN (offsetRing (k-d)) a b) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact (readCorrection k d a b Z x t y).trans (offsetProdRead (k-d) Z x t y a b).symm

theorem correctedIso : Nonempty (corrected k k a b ≅ repaired.timesAt a b) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  refine (readCorrection k k a b Z x t y).trans ?_
  rw [sub_self, add_zero]
  exact (readProd a b Z x t y).symm

theorem intrinsicCorrection :
    Nonempty (difference (prodN (offsetRing k) a b) (distDefect k a b c) ≅
      repaired.timesAt a b) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  simp only [readDifference, offsetProdRead, readDist, add_sub_cancel_right]
  exact (readProd a b Z x t y).symm

def Restores : Prop :=
  ∀ (P : Ambient) (a b : P ⟶ copied), Nonempty (corrected k d a b ≅ repaired.timesAt a b)

theorem restoresIff : Restores k d ↔ d = k := by
  constructor
  · intro h
    let P := Bicategory.yoneda₀ (carrier Unit)
    let Z : Probe := op (carrier Unit)
    let t : SiteB := ⟨op (op ((⊤ : MorphismProperty Site).Q.obj (.vertex (.first (.northSpoke 0)))))⟩
    let a := numC P 0
    have e := (isoTest _ _).mp (h P a a) Z (𝟙 (carrier Unit)) t (Discrete.mk ())
    have q := (readCorrection k d a a Z (𝟙 (carrier Unit)) t (Discrete.mk ())).symm.trans
      (e.trans (readProd a a Z (𝟙 (carrier Unit)) t (Discrete.mk ())))
    exact (sub_eq_zero.mp (add_left_cancel (q.trans (add_zero _).symm))).symm
  · rintro rfl
    exact fun _ a b => correctedIso _ a b

theorem uniqueCorrection : ∃! d : Sec, Restores k d :=
  ⟨k, (restoresIff k k).mpr rfl, fun d => (restoresIff k d).mp⟩

theorem residualBoundary :
    (AssocTest (k-d) ↔ Restores k d) ∧ (DistTest (k-d) ↔ Restores k d) ∧
      (CanRepair (offsetRing (k-d)) ↔ Restores k d) := by
  rw [assocIff, distIff, repairIff, restoresIff, sub_eq_zero]
  exact ⟨eq_comm, eq_comm, eq_comm⟩

theorem chartDetection (s : Site) (g : NativeC60FivePhaseGauge) :
    Restores k d ↔ ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      readChart g v (observations.map i.op d) = readChart g v (observations.map i.op k) :=
  (restoresIff k d).trans ((detect s ⊤ d k).symm.trans (globalTest s g d k))

theorem probeDetection (s : Site) (g : NativeC60FivePhaseGauge) :
    Restores k d ↔ ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      Nonempty (((sectionEvaluation s ⊤).inverse.obj ⟨d⟩ ≫ restrictStack i) ≅
        ((sectionEvaluation s ⊤).inverse.obj ⟨k⟩ ≫ restrictStack i)) :=
  (restoresIff k d).trans ((detect s ⊤ d k).symm.trans (jointDetection s g _ _))

variable {U V : Opens base60}

def localProduct (V : Opens base60) (r s a b : ringSheaf.obj.obj (op V)) :
    ringSheaf.obj.obj (op V) := (a*b+r)-s

theorem restrictCorrection (i : U ⟶ V) (r s a b : ringSheaf.obj.obj (op V)) :
    ringSheaf.obj.map i.op (localProduct V r s a b) =
      localProduct U (ringSheaf.obj.map i.op r) (ringSheaf.obj.map i.op s)
        (ringSheaf.obj.map i.op a) (ringSheaf.obj.map i.op b) := rfl

theorem observedRestriction (i : U ⟶ ⊤) :
    ringSheaf.obj.map i.op (valAt (front (corrected k d a b)) Z x t y) =
      localProduct U (ringSheaf.obj.map i.op k) (ringSheaf.obj.map i.op d)
        (ringSheaf.obj.map i.op (valAt (front a) Z x t y))
        (ringSheaf.obj.map i.op (valAt (front b) Z x t y)) := by
  simp only [corrected, readDifference, offsetProdRead, visNum]
  exact restrictCorrection i k d _ _

variable {ι : Type} (W : ι → Opens base60) (j : ∀ i, W i ⟶ ⊤) (cover : ⊤ ≤ iSup W)

include cover in
theorem coverTest :
    Restores k d ↔ ∀ i, ringSheaf.obj.map (j i).op d = ringSheaf.obj.map (j i).op k := by
  rw [restoresIff]
  exact ⟨fun h i => congrArg (fun z : Sec => ringSheaf.obj.map (j i).op z) h,
    fun h => ringSheaf.eq_of_locally_eq' W ⊤ j cover d k h⟩

include cover in
theorem glueCorrections (f : ∀ i, ringSheaf.obj.obj (op (W i)))
    (hf : TopCat.Presheaf.IsCompatible ringSheaf.obj W f) :
    ∃! d : Sec, ∀ i, ringSheaf.obj.map (j i).op d = f i :=
  ringSheaf.existsUnique_gluing' W ⊤ j cover f hf

include cover in
theorem glueMeasured :
    ∃! d : Sec, ∀ i, ringSheaf.obj.map (j i).op d =
      ringSheaf.obj.map (j i).op (valAt (front (distDefect k a b c)) Z x t y) := by
  rw [readDist]
  exact ⟨k, fun _ => rfl,
    fun d h => (restoresIff k d).mp ((coverTest k d W j cover).mpr h)⟩

end
#print axioms difference
#print axioms readDifference
#print axioms assocDefect
#print axioms distDefect
#print axioms assocScalar
#print axioms distScalar
#print axioms readAssoc
#print axioms readDist
#print axioms recoverAssoc
#print axioms recoverDist
#print axioms corrected
#print axioms readCorrection
#print axioms residual
#print axioms correctedIso
#print axioms intrinsicCorrection
#print axioms Restores
#print axioms restoresIff
#print axioms uniqueCorrection
#print axioms residualBoundary
#print axioms chartDetection
#print axioms probeDetection
#print axioms localProduct
#print axioms restrictCorrection
#print axioms observedRestriction
#print axioms coverTest
#print axioms glueCorrections
#print axioms glueMeasured
end KUOS.Architecture.C60PhaseObservationV20
