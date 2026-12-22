import KUOS.Architecture.DependentOriginationEtaV41

/-! Two-target detection of arrows inverted by stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u v a b w x y
section Detection
variable {B : Type w} [Bicategory.{x,y} B] {X Y U V : B}

def InvertibleArrow (f : X ⟶ Y) : Prop :=
  ∃ e : Bicategory.Equivalence X Y, e.hom = f

theorem precompOfInverse (f : X ⟶ Y) (h : InvertibleArrow f) (Z : B) :
    (Bicategory.precomp Z f).IsEquivalence := by
  obtain ⟨e, rfl⟩ := h
  exact (densityPre e Z).isEquivalence_functor

theorem twoTargets (f : X ⟶ Y) :
    InvertibleArrow f ↔ (Bicategory.precomp X f).IsEquivalence ∧
      (Bicategory.precomp Y f).IsEquivalence := by
  constructor
  · intro h
    exact ⟨precompOfInverse f h X, precompOfInverse f h Y⟩
  · rintro ⟨hx, hy⟩
    obtain ⟨r, ⟨d⟩⟩ := identityOfPrecomp f hx
    exact ⟨liftEquiv f r d hy, liftForward f r d hy⟩

variable (p : X ⟶ Y) (q : U ⟶ V) (i : X ⟶ U) (j : Y ⟶ V)
  (Z : B)

def comparison (s : i ≫ q ≅ p ≫ j) :
    Bicategory.precomp Z q ⋙ Bicategory.precomp Z i ≅
      Bicategory.precomp Z j ⋙ Bicategory.precomp Z p :=
  (Bicategory.associatorNatIsoRight i q Z).symm ≪≫
    (Bicategory.precomposing X V Z).mapIso s ≪≫
    Bicategory.associatorNatIsoRight p j Z

theorem transferTest (s : i ≫ q ≅ p ≫ j)
    (hi : (Bicategory.precomp Z i).IsEquivalence)
    (hj : (Bicategory.precomp Z j).IsEquivalence) :
    (Bicategory.precomp Z p).IsEquivalence ↔
      (Bicategory.precomp Z q).IsEquivalence := by
  letI := hi
  letI := hj
  let e := comparison p q i j Z s
  constructor
  · intro h
    letI := h
    letI : (Bicategory.precomp Z q ⋙ Bicategory.precomp Z i).IsEquivalence :=
      Functor.isEquivalence_of_iso e.symm
    exact Functor.isEquivalence_of_comp_right (Bicategory.precomp Z q) (Bicategory.precomp Z i)
  · intro h
    letI := h
    letI : (Bicategory.precomp Z j ⋙ Bicategory.precomp Z p).IsEquivalence :=
      Functor.isEquivalence_of_iso e
    exact Functor.isEquivalence_of_comp_left (Bicategory.precomp Z j) (Bicategory.precomp Z p)

end Detection

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable {F G : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}} (p : F ⟶ G)

def StackTest : Prop :=
  ∀ H : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}, H.IsStack J →
    (Bicategory.precomp H p).IsEquivalence

def PairTest : Prop :=
  (Bicategory.precomp ((stackMonad J hi).data.T.obj F) p).IsEquivalence ∧
  (Bicategory.precomp ((stackMonad J hi).data.T.obj G) p).IsEquivalence

theorem testAtStack (H : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) (h : H.IsStack J) :
    (Bicategory.precomp H p).IsEquivalence ↔
      (Bicategory.precomp H ((stackMonad J hi).data.T.map p)).IsEquivalence := by
  have t := (stackIffFixed J hi H).mp h
  exact transferTest p ((stackMonad J hi).data.T.map p)
    ((stackMonad J hi).data.η.app F) ((stackMonad J hi).data.η.app G) H
    (diagonalSquare J F G p) (fixedPrecomp J hi F H t) (fixedPrecomp J hi G H t)

theorem invertedIffPair :
    InvertibleArrow ((stackMonad J hi).data.T.map p) ↔ PairTest J hi p := by
  rw [twoTargets]
  exact and_congr (testAtStack J hi p _ (stackResult J F hi)).symm
    (testAtStack J hi p _ (stackResult J G hi)).symm

theorem invertedIffStacks :
    InvertibleArrow ((stackMonad J hi).data.T.map p) ↔ StackTest J p := by
  constructor
  · intro e H h
    exact (testAtStack J hi p H h).mpr (precompOfInverse _ e H)
  · intro h
    exact (invertedIffPair J hi p).mpr
      ⟨h _ (stackResult J F hi), h _ (stackResult J G hi)⟩

theorem pairIffStacks : PairTest J hi p ↔ StackTest J p :=
  (invertedIffPair J hi p).symm.trans (invertedIffStacks J hi p)

theorem pairObstruction :
    ¬ StackTest J p ↔
      ¬ (Bicategory.precomp ((stackMonad J hi).data.T.obj F) p).IsEquivalence ∨
      ¬ (Bicategory.precomp ((stackMonad J hi).data.T.obj G) p).IsEquivalence := by
  rw [← pairIffStacks J hi p, PairTest, not_and_or]

theorem unitTest (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    StackTest J ((stackMonad J hi).data.η.app A) :=
  fun H h => fixedPrecomp J hi A H ((stackIffFixed J hi H).mp h)

theorem unitInverted (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    InvertibleArrow ((stackMonad J hi).data.T.map ((stackMonad J hi).data.η.app A)) :=
  (invertedIffStacks J hi _).mpr (unitTest J hi A)

end
#print axioms InvertibleArrow
#print axioms precompOfInverse
#print axioms twoTargets
#print axioms comparison
#print axioms transferTest
#print axioms StackTest
#print axioms PairTest
#print axioms testAtStack
#print axioms invertedIffPair
#print axioms invertedIffStacks
#print axioms pairIffStacks
#print axioms pairObstruction
#print axioms unitTest
#print axioms unitInverted
end KUOS.Architecture.DependentOriginationEtaV42
