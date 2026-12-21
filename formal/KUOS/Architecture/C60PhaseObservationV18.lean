import KUOS.Architecture.C60PhaseObservationV17
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: unit repair and uniqueness for normalized multiplication.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV18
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

open KUOS.Architecture.C60PhaseObservationV17

variable {V : Opens base60} {F P : Ambient} (R : InternalRing V F)

def LeftUnit (u : P ⟶ F) : Prop :=
  ∀ a : P ⟶ F, Nonempty (R.timesAt u a ≅ a)

theorem chosenLeft (P : Ambient) : LeftUnit R (R.oneAt P) :=
  fun a => (R.laws P a a a).2.2.2.2.2.2.1

theorem unitComparison {u v : P ⟶ F} (hu : LeftUnit R u) (hv : LeftUnit R v) :
    Nonempty (u ≅ v) := by
  obtain ⟨x⟩ := hv u
  obtain ⟨y⟩ := (R.laws P v u u).2.2.2.2.2.1
  obtain ⟨z⟩ := hu v
  exact ⟨x.symm ≪≫ y ≪≫ z⟩

theorem uniqueComparison {u v : P ⟶ F} (hu : LeftUnit R u) (hv : LeftUnit R v) :
    ∃ e : u ≅ v, ∀ f : u ≅ v, f = e := by
  obtain ⟨e⟩ := unitComparison R hu hv
  exact ⟨e, fun f => Iso.ext (R.uniqueCell P u v f.hom e.hom)⟩

theorem leftIff (h : Acts R) (u : P ⟶ F) :
    LeftUnit R u ↔ Nonempty (u ≅ R.oneAt P) := by
  refine ⟨fun hu => unitComparison R hu (chosenLeft R P), ?_⟩
  rintro ⟨e⟩ a
  obtain ⟨m⟩ := (stableOfActs R h P _ _ _ _ e (Iso.refl a)).2
  obtain ⟨n⟩ := chosenLeft R P a
  exact ⟨m ≪≫ n⟩

abbrev Point : Ambient := Bicategory.yoneda₀ (carrier Unit)

def RepresentsOne (u : Point ⟶ F) (e : ∀ P : Ambient, P ⟶ F) : Prop :=
  ∀ P : Ambient, Nonempty ((constant P () ≫ u) ≅ e P)

include R in
theorem atPoint {u : Point ⟶ F} {e : ∀ P : Ambient, P ⟶ F}
    (rep : RepresentsOne u e) : Nonempty (u ≅ e Point) := by
  obtain ⟨t⟩ := R.terminalIso Point (𝟙 Point)
  obtain ⟨p⟩ := rep Point
  exact ⟨(λ_ u).symm ≪≫ (Bicategory.postcomp Point u).mapIso t ≪≫ p⟩

theorem arrowIff (h : Acts R) {u : Point ⟶ F} {e : ∀ P : Ambient, P ⟶ F}
    (rep : RepresentsOne u e) :
    (∀ P : Ambient, LeftUnit R (e P)) ↔ Nonempty (u ≅ R.one) := by
  constructor
  · intro hu
    obtain ⟨x⟩ := atPoint R rep
    obtain ⟨y⟩ := unitComparison R (hu Point) (chosenLeft R Point)
    obtain ⟨z⟩ := atPoint R (u := R.one) (e := R.oneAt) (fun P => (R.nullary P).2)
    exact ⟨x ≪≫ y ≪≫ z.symm⟩
  · rintro ⟨p⟩ P
    obtain ⟨x⟩ := rep P
    obtain ⟨y⟩ := (R.nullary P).2
    let z : (constant P () ≫ u) ≅ (constant P () ≫ R.one) :=
      ⟨constant P () ◁ p.hom, constant P () ◁ p.inv,
        R.uniqueCell P _ _ _ _, R.uniqueCell P _ _ _ _⟩
    exact (leftIff R h _).mpr ⟨x.symm ≪≫ z ≪≫ y⟩

def replaceOne (u : Point ⟶ F) (e : ∀ P : Ambient, P ⟶ F)
    (rep : RepresentsOne u e) (hu : ∀ P : Ambient, LeftUnit R (e P)) : InternalRing V F :=
  { R with
    one := u
    oneAt := e
    nullary := fun P => ⟨(R.nullary P).1, rep P⟩
    laws := by
      intro P a b c
      obtain ⟨aa, ac, az, an, ma, mc, _, md⟩ := R.laws P a b c
      exact ⟨aa, ac, az, an, ma, mc, hu P a, md⟩ }

theorem replaceActs (h : Acts R) (u : Point ⟶ F) (e : ∀ P : Ambient, P ⟶ F)
    (rep : RepresentsOne u e) (hu : ∀ P : Ambient, LeftUnit R (e P)) :
    Acts (replaceOne R u e rep hu) := h

variable (k : Sec)

def FitsProduct (u : P ⟶ copied) : Prop :=
  ∀ a : P ⟶ copied, Nonempty (prodN (twistRing k) u a ≅ a)

theorem fitsLeft (u : P ⟶ copied) : FitsProduct k u ↔ LeftUnit repaired u := by
  simp only [FitsProduct, sameProd]
  exact Iff.rfl

theorem fitsIff (u : P ⟶ copied) :
    FitsProduct k u ↔ Nonempty (u ≅ numC P 1) :=
  (fitsLeft k u).trans (leftIff repaired repairedActs u)

theorem repairUnique {u v : P ⟶ copied} (hu : FitsProduct k u) (hv : FitsProduct k v) :
    ∃ e : u ≅ v, ∀ f : u ≅ v, f = e :=
  uniqueComparison repaired ((fitsLeft k u).mp hu) ((fitsLeft k v).mp hv)

theorem repairable (P : Ambient) : FitsProduct k (numC P 1) :=
  (fitsLeft k _).mpr (chosenLeft repaired P)

theorem oldFitsIff : (∀ P : Ambient, FitsProduct k (unitT k P)) ↔ k = 0 := by
  simp only [FitsProduct, sameProd]
  exact unitIffZero k

theorem oldValuesIff :
    (∀ P : Ambient, Nonempty (unitT k P ≅ numC P 1)) ↔ k = 0 := by
  simp only [← fitsIff k]
  exact oldFitsIff k

theorem oldArrowIff : Nonempty ((twistRing k).one ≅ repaired.one) ↔ k = 0 := by
  have rep : RepresentsOne (twistRing k).one (unitT k) := fun P => nullT k P
  rw [← arrowIff repaired repairedActs rep]
  simp only [← fitsLeft k]
  exact oldFitsIff k

def repairWith (u : Point ⟶ copied) (e : ∀ P : Ambient, P ⟶ copied)
    (rep : RepresentsOne u e) (hu : ∀ P : Ambient, FitsProduct k (e P)) :
    InternalRing ⊤ copied :=
  replaceOne repaired u e rep (fun P => (fitsLeft k _).mp (hu P))

theorem repairWithActs (u : Point ⟶ copied) (e : ∀ P : Ambient, P ⟶ copied)
    (rep : RepresentsOne u e) (hu : ∀ P : Ambient, FitsProduct k (e P)) :
    Acts (repairWith k u e rep hu) :=
  replaceActs repaired repairedActs u e rep (fun P => (fitsLeft k _).mp (hu P))

theorem repairArrowUnique (u : Point ⟶ copied) (e : ∀ P : Ambient, P ⟶ copied)
    (rep : RepresentsOne u e) (hu : ∀ P : Ambient, FitsProduct k (e P)) :
    ∃ p : u ≅ repaired.one, ∀ q : u ≅ repaired.one, q = p := by
  obtain ⟨p⟩ := (arrowIff repaired repairedActs rep).mp (fun P => (fitsLeft k _).mp (hu P))
  exact ⟨p, fun q => Iso.ext (copyParallel q.hom p.hom)⟩

theorem repairedOperations (a b : P ⟶ copied) :
    repaired.plusAt a b = sumN (twistRing k) a b ∧
    repaired.timesAt a b = prodN (twistRing k) a b ∧
    repaired.negAt a = (twistRing k).negAt a ∧
    repaired.zeroAt P = (twistRing k).zeroAt P :=
  ⟨(sameSum k a b).symm, (sameProd k a b).symm, rfl, rfl⟩

theorem repairBoundary :
    Acts repaired ∧ NormalLaws repaired ∧
      (Nonempty ((twistRing k).one ≅ repaired.one) ↔ NormalLaws (twistRing k)) :=
  ⟨repairedActs, normalOfActs repaired repairedActs, (oldArrowIff k).trans (normalIffZero k).symm⟩

end
#print axioms LeftUnit
#print axioms chosenLeft
#print axioms unitComparison
#print axioms uniqueComparison
#print axioms leftIff
#print axioms Point
#print axioms RepresentsOne
#print axioms atPoint
#print axioms arrowIff
#print axioms replaceOne
#print axioms replaceActs
#print axioms FitsProduct
#print axioms fitsLeft
#print axioms fitsIff
#print axioms repairUnique
#print axioms repairable
#print axioms oldFitsIff
#print axioms oldValuesIff
#print axioms oldArrowIff
#print axioms repairWith
#print axioms repairWithActs
#print axioms repairArrowUnique
#print axioms repairedOperations
#print axioms repairBoundary
end KUOS.Architecture.C60PhaseObservationV18
