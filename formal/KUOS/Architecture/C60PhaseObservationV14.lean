import KUOS.Architecture.C60PhaseObservationV13
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: exact criterion for the action on generalized maps.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV14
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

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

open KUOS.Architecture.C60PhaseObservationV11

open KUOS.Architecture.C60PhaseObservationV12

open KUOS.Architecture.C60PhaseObservationV13

variable {V : Opens base60} {F : Ambient} (R : InternalRing V F)
  {P : Ambient} {a b c d : P ⟶ F}

/-- The unary representation already applies to every input. -/
theorem negAction (m : a ⟶ c) : Nonempty (R.negAt a ⟶ R.negAt c) := by
  obtain ⟨x⟩ := R.unary P a
  obtain ⟨y⟩ := R.unary P c
  exact ⟨x.inv ≫ (m ▷ R.neg) ≫ y.hom⟩

def liftPair (R : InternalRing V F) (a b : P ⟶ F) : P ⟶ square V := by
  let G := testSquare V R.proj P
  letI : G.IsEquivalence := R.universal P
  exact G.objPreimage (fun i => if i = 0 then a else b)

def liftCoord (a b : P ⟶ F) (i : Fin 2) :
    (liftPair R a b ≫ R.proj i) ≅ (if i = 0 then a else b) := by
  let G := testSquare V R.proj P
  letI : G.IsEquivalence := R.universal P
  let e := G.objObjPreimageIso (fun k => if k = 0 then a else b)
  exact ⟨e.hom i, e.inv i, R.uniqueCell P _ _ _ _, R.uniqueCell P _ _ _ _⟩

def liftLeft (a b : P ⟶ F) : (liftPair R a b ≫ R.proj 0) ≅ a := liftCoord R a b 0

def liftRight (a b : P ⟶ F) : (liftPair R a b ≫ R.proj 1) ≅ b := liftCoord R a b 1

def liftMap (m : a ⟶ c) (n : b ⟶ d) : liftPair R a b ⟶ liftPair R c d := by
  let G := testSquare V R.proj P
  letI : G.IsEquivalence := R.universal P
  apply G.preimage
  intro i
  refine (liftCoord R a b i).hom ≫ ?_ ≫ (liftCoord R c d i).inv
  by_cases hi : i = 0
  · simpa only [if_pos hi] using m
  · simpa only [if_neg hi] using n

def pairFunctor (P : Ambient) : ((P ⟶ F) × (P ⟶ F)) ⥤ (P ⟶ square V) where
  obj x := liftPair R x.1 x.2
  map f := liftMap R f.1 f.2
  map_id _ := by apply parallel
  map_comp _ _ := by apply parallel

def binaryFunctor (P : Ambient) (opn : square V ⟶ F) :
    ((P ⟶ F) × (P ⟶ F)) ⥤ (P ⟶ F) :=
  pairFunctor R P ⋙ Bicategory.postcomp P opn

def Matches (a b : P ⟶ F) : Prop :=
  Nonempty ((liftPair R a b ≫ R.add) ≅ R.plusAt a b) ∧
  Nonempty ((liftPair R a b ≫ R.mul) ≅ R.timesAt a b)

def Stable (R : InternalRing V F) : Prop :=
  ∀ (P : Ambient) (a b c d : P ⟶ F), (a ≅ c) → (b ≅ d) →
    Nonempty (R.plusAt a b ≅ R.plusAt c d) ∧ Nonempty (R.timesAt a b ≅ R.timesAt c d)

theorem stableOfActs (h : Acts R) : Stable R := by
  intro P a b c d p q
  obtain ⟨x, y, _⟩ := inputIso (⟨V, F, R, h⟩ : Presentation) p q
  exact ⟨x, y⟩

theorem matchesOfStable (h : Stable R) (a b : P ⟶ F) : Matches R a b := by
  obtain ⟨⟨u⟩, ⟨v⟩⟩ := R.binary P (liftPair R a b)
  obtain ⟨⟨x⟩, ⟨y⟩⟩ := h P _ _ _ _ (liftLeft R a b) (liftRight R a b)
  exact ⟨⟨u ≪≫ x⟩, ⟨v ≪≫ y⟩⟩

theorem actsOfMatches (h : ∀ (P : Ambient) (a b : P ⟶ F), Matches R a b) : Acts R := by
  intro P a b c d m n
  obtain ⟨⟨u⟩, ⟨v⟩⟩ := h P a b
  obtain ⟨⟨x⟩, ⟨y⟩⟩ := h P c d
  let k : (a, b) ⟶ (c, d) := ⟨m, n⟩
  exact ⟨⟨u.inv ≫ (binaryFunctor R P R.add).map k ≫ x.hom⟩,
    ⟨v.inv ≫ (binaryFunctor R P R.mul).map k ≫ y.hom⟩, negAction R m⟩

theorem actsIffMatches : Acts R ↔ ∀ (P : Ambient) (a b : P ⟶ F), Matches R a b :=
  ⟨fun h _ a b => matchesOfStable R (stableOfActs R h) a b, actsOfMatches R⟩

theorem actsIffStable : Acts R ↔ Stable R :=
  ⟨stableOfActs R, fun h => actsOfMatches R (fun _ a b => matchesOfStable R h a b)⟩

theorem representedMatches (q : P ⟶ square V) : Matches R (q ≫ R.proj 0) (q ≫ R.proj 1) := by
  let a := q ≫ R.proj 0
  let b := q ≫ R.proj 1
  let G := testSquare V R.proj P
  letI : G.IsEquivalence := R.universal P
  have z : G.obj (liftPair R a b) ≅ G.obj q := by
    apply CategoryTheory.Pi.isoMk
    intro i
    by_cases h : i = 0
    · subst i
      exact liftLeft R a b
    · have h1 : i = 1 := by omega
      subst i
      exact liftRight R a b
  let e : liftPair R a b ≅ q :=
    ⟨G.preimage z.hom, G.preimage z.inv, parallel _ _, parallel _ _⟩
  obtain ⟨⟨x⟩, ⟨y⟩⟩ := R.binary P q
  exact ⟨⟨(Bicategory.postcomp P R.add).mapIso e ≪≫ x⟩,
    ⟨(Bicategory.postcomp P R.mul).mapIso e ≪≫ y⟩⟩

theorem actsOfExactPairs (h : ∀ (P : Ambient) (a b : P ⟶ F),
    ∃ q : P ⟶ square V, q ≫ R.proj 0 = a ∧ q ≫ R.proj 1 = b) : Acts R := by
  apply actsOfMatches
  intro P a b
  obtain ⟨q, rfl, rfl⟩ := h P a b
  exact representedMatches R q

theorem obstructionIff : ¬ Acts R ↔ ∃ (P : Ambient) (a b : P ⟶ F),
    (¬ Matches R a b) ∧ ¬ ∃ q : P ⟶ square V, q ≫ R.proj 0 = a ∧ q ≫ R.proj 1 = b := by
  constructor
  · intro h
    have e := mt (actsIffMatches R).mpr h
    obtain ⟨P, e⟩ := not_forall.mp e
    obtain ⟨a, e⟩ := not_forall.mp e
    obtain ⟨b, e⟩ := not_forall.mp e
    refine ⟨P, a, b, e, ?_⟩
    rintro ⟨q, rfl, rfl⟩
    exact e (representedMatches R q)
  · rintro ⟨P, a, b, e, _⟩ h
    exact e ((actsIffMatches R).mp h P a b)

theorem coveredMatches (A : LocallyDiscrete Covered) (P : Ambient)
    (a b : P ⟶ varyingGlobal.obj A) (c d : P ⟶ varyingLocal.obj A) :
    Matches (observationObject A.as.region) a b ∧ Matches (locRing A) c d :=
  ⟨(actsIffMatches _).mp (globalActs A.as.region) P a b,
    (actsIffMatches _).mp (localActs A) P c d⟩

end
#print axioms negAction
#print axioms liftPair
#print axioms liftCoord
#print axioms liftLeft
#print axioms liftRight
#print axioms liftMap
#print axioms pairFunctor
#print axioms binaryFunctor
#print axioms Matches
#print axioms Stable
#print axioms stableOfActs
#print axioms matchesOfStable
#print axioms actsOfMatches
#print axioms actsIffMatches
#print axioms actsIffStable
#print axioms representedMatches
#print axioms actsOfExactPairs
#print axioms obstructionIff
#print axioms coveredMatches
end KUOS.Architecture.C60PhaseObservationV14
