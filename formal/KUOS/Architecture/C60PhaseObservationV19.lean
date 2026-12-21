import KUOS.Architecture.C60PhaseObservationV18
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: obstructions beyond unit repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV19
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

variable {V : Opens base60} {F P : Ambient} (R : InternalRing V F)

def Seven : Prop :=
  ∀ (P : Ambient) (a b c : P ⟶ F),
    Nonempty (sumN R (sumN R a b) c ≅ sumN R a (sumN R b c)) ∧
    Nonempty (sumN R a b ≅ sumN R b a) ∧
    Nonempty (sumN R (R.zeroAt P) a ≅ a) ∧
    Nonempty (sumN R (R.negAt a) a ≅ R.zeroAt P) ∧
    Nonempty (prodN R (prodN R a b) c ≅ prodN R a (prodN R b c)) ∧
    Nonempty (prodN R a b ≅ prodN R b a) ∧
    Nonempty (prodN R a (sumN R b c) ≅ sumN R (prodN R a b) (prodN R a c))

def HasUnit : Prop :=
  ∃ (u : Point ⟶ F) (e : ∀ P : Ambient, P ⟶ F), RepresentsOne u e ∧
    ∀ (P : Ambient) (a : P ⟶ F), Nonempty (prodN R (e P) a ≅ a)

def CanRepair : Prop :=
  ∃ S : InternalRing V F, Acts S ∧
    (∀ (P : Ambient) (a b : P ⟶ F), S.plusAt a b = sumN R a b) ∧
    (∀ (P : Ambient) (a b : P ⟶ F), S.timesAt a b = prodN R a b) ∧
    (∀ (P : Ambient) (a : P ⟶ F), S.negAt a = R.negAt a) ∧
    (∀ P : Ambient, S.zeroAt P = R.zeroAt P)

def restore (laws : Seven R) (u : Point ⟶ F) (e : ∀ P : Ambient, P ⟶ F)
    (rep : RepresentsOne u e)
    (hu : ∀ (P : Ambient) (a : P ⟶ F), Nonempty (prodN R (e P) a ≅ a)) :
    InternalRing V F :=
      { R with
        one := u
        oneAt := e
        plusAt := sumN R
        timesAt := prodN R
        binary := fun _ q => onPairs R q
        nullary := fun P => ⟨(R.nullary P).1, rep P⟩
        laws := by
          intro P a b c
          obtain ⟨aa, ac, az, an, ma, mc, md⟩ := laws P a b c
          exact ⟨aa, ac, az, an, ma, mc, hu P a, md⟩ }

theorem restoreActs (laws : Seven R) (u : Point ⟶ F) (e : ∀ P : Ambient, P ⟶ F)
    (rep : RepresentsOne u e)
    (hu : ∀ (P : Ambient) (a : P ⟶ F), Nonempty (prodN R (e P) a ≅ a)) :
    Acts (restore R laws u e rep hu) := by
  intro P a b c d m n
  let f : (a, b) ⟶ (c, d) := ⟨m, n⟩
  exact ⟨⟨(binaryFunctor R P R.add).map f⟩, ⟨(binaryFunctor R P R.mul).map f⟩,
    negAction R m⟩

theorem criterion : CanRepair R ↔ Seven R ∧ HasUnit R := by
  constructor
  · rintro ⟨S, _, ha, hm, hn, hz⟩
    constructor
    · intro P a b c
      obtain ⟨aa, ac, az, an, ma, mc, _, md⟩ := S.laws P a b c
      simp only [ha, hm, hn, hz] at aa ac az an ma mc md
      exact ⟨aa, ac, az, an, ma, mc, md⟩
    · refine ⟨S.one, S.oneAt, fun P => (S.nullary P).2, ?_⟩
      intro P a
      rw [← hm]
      exact chosenLeft S P a
  · rintro ⟨laws, u, e, rep, hu⟩
    exact ⟨restore R laws u e rep hu, restoreActs R laws u e rep hu,
      fun _ _ _ => rfl, fun _ _ _ => rfl, fun _ _ => rfl, fun _ => rfl⟩

theorem canOfNormal (h : NormalLaws R) : CanRepair R :=
  ⟨normalizeRing R h, normalActs R h, fun _ _ _ => rfl, fun _ _ _ => rfl,
    fun _ _ => rfl, fun _ => rfl⟩

theorem previousRepair (k : Sec) : CanRepair (twistRing k) :=
  ⟨repaired, repairedActs, fun _ a b => (repairedOperations k a b).1,
    fun _ a b => (repairedOperations k a b).2.1,
    fun _ a => (repairedOperations k a a).2.2.1,
    fun P => (repairedOperations k (numC P 0) (numC P 0)).2.2.2⟩

local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas

variable (k : Sec)

def tagAt (i : Fin 2) : Sec := if i = 0 then k else 1

def offsetCoord (i : Fin 2) : square ⊤ ⟶ copied :=
  pack (coord ⊤ i) (scalar ⊤ (square ⊤) (tagAt k i))

theorem packIso (a b : P ⟶ Gbl) : Nonempty (pack a b ≅ (a ≫ embedCopy)) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact Eq.refl (valAt a Z x t y)

theorem coordIso (q : P ⟶ square ⊤) (i : Fin 2) :
    Nonempty ((q ≫ offsetCoord k i) ≅ (q ≫ copyCoord i)) := by
  obtain ⟨e⟩ := packIso (coord ⊤ i) (scalar ⊤ (square ⊤) (tagAt k i))
  exact ⟨⟨q ◁ e.hom, q ◁ e.inv, copyParallel _ _, copyParallel _ _⟩⟩

theorem offsetSquare (P : Ambient) :
    (testSquare ⊤ (offsetCoord k) P).IsEquivalence := by
  let G := testSquare ⊤ copyCoord P
  letI : G.IsEquivalence := copySquare P
  let L := testSquare ⊤ (offsetCoord k) P
  let e (q : P ⟶ square ⊤) : L.obj q ≅ G.obj q :=
    CategoryTheory.Pi.isoMk (fun i => Classical.choice (coordIso k q i))
  letI : L.Faithful := ⟨fun {_ _} {m n} _ => parallel m n⟩
  letI : L.Full := by
    constructor
    intro a b m
    refine ⟨G.preimage ((e a).inv ≫ m ≫ (e b).hom), ?_⟩
    funext i
    apply copyParallel
  letI : L.EssSurj := by
    constructor
    intro a
    exact ⟨G.objPreimage a, ⟨e _ ≪≫ G.objObjPreimageIso a⟩⟩
  change L.IsEquivalence
  exact ⟨inferInstance, inferInstance, inferInstance⟩

def offsetMul : square ⊤ ⟶ copied :=
  timesC (offsetCoord k 0) (offsetCoord k 1)

variable (Z : Probe) (x : P.obj Z) (t : SiteB) (y : (underlyingB Z.unop).obj t)

theorem labels : tagAt k 0 * tagAt k 1 = k :=
  mul_one k

theorem offsetAux (q : P ⟶ square ⊤) (i : Fin 2) :
    valAt (decode (q ≫ offsetCoord k i)) Z x t y = (tagAt k i) :=
  decoded Z x t y (q ≫ offsetCoord k i) (scalar ⊤ P (tagAt k i))
    (fun _ _ => rfl)

theorem bareAux (i : Fin 2) {T : Probe} (z : (square ⊤).obj T)
    (s : SiteB) (w : (underlyingB T.unop).obj s) :
    valAt (decode (offsetCoord k i)) T z s w = (tagAt k i) :=
  decoded T z s w (offsetCoord k i) (scalar ⊤ (square ⊤) (tagAt k i))
    (fun _ _ => rfl)

theorem mulRead (q : P ⟶ square ⊤) :
    valAt (front (q ≫ offsetMul k)) Z x t y =
      valAt (front (q ≫ offsetCoord k 0)) Z x t y *
      valAt (front (q ≫ offsetCoord k 1)) Z x t y + k := by
  let z := (q.app Z).toFunctor.obj x
  have h := visTimes (offsetCoord k 0) (offsetCoord k 1) Z z t y
  simp only [bareAux, labels] at h
  exact h

theorem offsetBinary (q : P ⟶ square ⊤) :
    Nonempty ((q ≫ offsetMul k) ≅ timesC (q ≫ offsetCoord k 0) (q ≫ offsetCoord k 1)) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  refine (mulRead k Z x t y q).trans ?_
  simp only [visTimes, offsetAux, labels]

theorem offsetAdd (q : P ⟶ square ⊤) :
    Nonempty ((q ≫ ((observationObject ⊤).add ≫ embedCopy)) ≅
      plusC (q ≫ offsetCoord k 0) (q ≫ offsetCoord k 1)) := by
  apply (isoTest _ _).mpr
  intro Z x t y
  exact Eq.refl (valAt (front (q ≫ offsetCoord k 0)) Z x t y +
    valAt (front (q ≫ offsetCoord k 1)) Z x t y)

def offsetRing : InternalRing ⊤ copied :=
  { exampleRing with
    proj := offsetCoord k
    universal := offsetSquare k
    mul := offsetMul k
    binary := fun _ q => ⟨offsetAdd k q, offsetBinary k q⟩ }

variable (a b : P ⟶ copied)

theorem offsetSumRead :
    valAt (front (sumN (offsetRing k) a b)) Z x t y =
      valAt (front a) Z x t y + valAt (front b) Z x t y := by
  let q := liftPair (offsetRing k) a b
  have l := (isoTest (q ≫ offsetCoord k 0) a).mp ⟨liftLeft (offsetRing k) a b⟩ Z x t y
  have r := (isoTest (q ≫ offsetCoord k 1) b).mp ⟨liftRight (offsetRing k) a b⟩ Z x t y
  have e := (isoTest (sumN (offsetRing k) a b)
    (plusC (q ≫ offsetCoord k 0) (q ≫ offsetCoord k 1))).mp (offsetAdd k q) Z x t y
  exact e.trans ((visPlus _ _ Z x t y).trans (congrArg₂ (· + ·) l r))

theorem offsetProdRead :
    valAt (front (prodN (offsetRing k) a b)) Z x t y =
      valAt (front a) Z x t y * valAt (front b) Z x t y + k := by
  let q := liftPair (offsetRing k) a b
  have l := (isoTest (q ≫ offsetCoord k 0) a).mp ⟨liftLeft (offsetRing k) a b⟩ Z x t y
  have r := (isoTest (q ≫ offsetCoord k 1) b).mp ⟨liftRight (offsetRing k) a b⟩ Z x t y
  exact (mulRead k Z x t y q).trans (congrArg (fun z : Sec => z + k) (congrArg₂ (· * ·) l r))

theorem plainProd :
    valAt (front (prodN (offsetRing 0) a b)) Z x t y =
      valAt (front a) Z x t y * valAt (front b) Z x t y :=
  (offsetProdRead 0 Z x t y a b).trans (add_zero _)

theorem plainLaws : NormalLaws (offsetRing 0) := by
  intro P a b c
  change
    Nonempty (sumN (offsetRing 0) (sumN (offsetRing 0) a b) c ≅ sumN (offsetRing 0) a (sumN (offsetRing 0) b c)) ∧
    Nonempty (sumN (offsetRing 0) a b ≅ sumN (offsetRing 0) b a) ∧
    Nonempty (sumN (offsetRing 0) (numC P 0) a ≅ a) ∧
    Nonempty (sumN (offsetRing 0) (negC a) a ≅ numC P 0) ∧
    Nonempty (prodN (offsetRing 0) (prodN (offsetRing 0) a b) c ≅ prodN (offsetRing 0) a (prodN (offsetRing 0) b c)) ∧
    Nonempty (prodN (offsetRing 0) a b ≅ prodN (offsetRing 0) b a) ∧
    Nonempty (prodN (offsetRing 0) (numC P 1) a ≅ a) ∧
    Nonempty (prodN (offsetRing 0) a (sumN (offsetRing 0) b c) ≅ sumN (offsetRing 0) (prodN (offsetRing 0) a b) (prodN (offsetRing 0) a c))
  refine ⟨(isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
    (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_,
    (isoTest _ _).mpr ?_, (isoTest _ _).mpr ?_⟩
  all_goals intro Z x t y
  · simp only [offsetSumRead, add_assoc]
  · simp only [offsetSumRead]
    apply add_comm
  · simp only [offsetSumRead, visNum, zero_add]
  · simp only [offsetSumRead, visNeg, visNum, neg_add_cancel]
  · simp only [plainProd, mul_assoc]
  · simp only [plainProd]
    apply mul_comm
  · simp only [plainProd, visNum, one_mul]
  · simp only [plainProd, offsetSumRead, mul_add]

def AssocTest : Prop :=
  ∀ (P : Ambient) (a b c : P ⟶ copied),
    Nonempty (prodN (offsetRing k) (prodN (offsetRing k) a b) c ≅
      prodN (offsetRing k) a (prodN (offsetRing k) b c))

def DistTest : Prop :=
  ∀ (P : Ambient) (a b c : P ⟶ copied),
    Nonempty (prodN (offsetRing k) a (sumN (offsetRing k) b c) ≅
      sumN (offsetRing k) (prodN (offsetRing k) a b) (prodN (offsetRing k) a c))

theorem cancelDouble (h : k + k = k) : k = 0 :=
  add_left_cancel (h.trans (add_zero k).symm)

theorem assocIff : AssocTest k ↔ k = 0 := by
  constructor
  · intro h
    let P := Bicategory.yoneda₀ (carrier Unit)
    let Z : Probe := op (carrier Unit)
    let t : SiteB := ⟨op (op ((⊤ : MorphismProperty Site).Q.obj (.vertex (.first (.northSpoke 0)))))⟩
    have e := (isoTest _ _).mp (h P (numC P 0) (numC P 0) (numC P 1))
      Z (𝟙 (carrier Unit)) t (Discrete.mk ())
    simp only [offsetProdRead, visNum, zero_mul, zero_add, mul_one] at e
    exact cancelDouble k e
  · rintro rfl P a b c
    exact (plainLaws P a b c).2.2.2.2.1

theorem distIff : DistTest k ↔ k = 0 := by
  constructor
  · intro h
    let P := Bicategory.yoneda₀ (carrier Unit)
    let Z : Probe := op (carrier Unit)
    let t : SiteB := ⟨op (op ((⊤ : MorphismProperty Site).Q.obj (.vertex (.first (.northSpoke 0)))))⟩
    have e := (isoTest _ _).mp (h P (numC P 0) (numC P 0) (numC P 0))
      Z (𝟙 (carrier Unit)) t (Discrete.mk ())
    simp only [offsetProdRead, offsetSumRead, visNum, zero_mul, zero_add] at e
    exact cancelDouble k e.symm
  · rintro rfl P a b c
    exact (plainLaws P a b c).2.2.2.2.2.2.2

theorem repairIff : CanRepair (offsetRing k) ↔ k = 0 := by
  constructor
  · intro h
    have hs := ((criterion _).mp h).1
    exact (assocIff k).mp (fun P a b c => (hs P a b c).2.2.2.2.1)
  · rintro rfl
    exact canOfNormal _ plainLaws

theorem beyondUnit : ∃ R : InternalRing ⊤ copied, ¬ CanRepair R := by
  refine ⟨offsetRing 1, fun h => ?_⟩
  let d : ↥(⊤ : Opens base60) := ⟨Dart.first (.northSpoke 0), trivial⟩
  have hn : (1 : ZMod 5) ≠ 0 := by decide
  exact hn (congrFun ((repairIff 1).mp h) d)

end
#print axioms Seven
#print axioms HasUnit
#print axioms CanRepair
#print axioms restore
#print axioms restoreActs
#print axioms criterion
#print axioms canOfNormal
#print axioms previousRepair
#print axioms tagAt
#print axioms offsetCoord
#print axioms packIso
#print axioms coordIso
#print axioms offsetSquare
#print axioms offsetMul
#print axioms labels
#print axioms offsetAux
#print axioms bareAux
#print axioms mulRead
#print axioms offsetBinary
#print axioms offsetAdd
#print axioms offsetRing
#print axioms offsetSumRead
#print axioms offsetProdRead
#print axioms plainProd
#print axioms plainLaws
#print axioms AssocTest
#print axioms DistTest
#print axioms cancelDouble
#print axioms assocIff
#print axioms distIff
#print axioms repairIff
#print axioms beyondUnit
end KUOS.Architecture.C60PhaseObservationV19
