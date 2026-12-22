import KUOS.Architecture.DependentOriginationEtaV46

/-! Weighted bicolimits in the full bicategory of stacks on a groupoid site.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV47
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV5
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV44

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u
variable {I K : Type u} [Category.{u} I] [Category.{u} K]
  (J : GrothendieckTopology K)
  (hi : ∀ {A B : K} (g : A ⟶ B), IsIso g)
  (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))
  (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
  (X : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (c : P ⟶ legs F X)

def reflectedCone : P ⟶ legs F (reflectSystem J X) :=
  c ≫ (action F X (reflectSystem J X)).obj (diagonal J X)

def reflectedSquareAt (Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    Bicategory.precomp Y (diagonal J X) ⋙ internalComparison F X c Y ≅
      internalComparison F (reflectSystem J X) (reflectedCone J F P X c) Y := by
  let d := (action F X (reflectSystem J X)).obj (diagonal J X)
  let i := CategoryTheory.Functor.isoWhiskerRight
    (actionComposition F (reflectSystem J X) Y (diagonal J X)) (Bicategory.precomp (legs F Y) c)
  let j := CategoryTheory.Functor.isoWhiskerLeft (action F (reflectSystem J X) Y)
    (Bicategory.associatorNatIsoRight c d (legs F Y)).symm
  exact i ≪≫ j

theorem reflectedTest (Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})
    (hc : (internalComparison F X c Y).IsEquivalence) :
    (internalComparison F (reflectSystem J X) (reflectedCone J F P X c) Y).IsEquivalence ↔
      (Bicategory.precomp Y (diagonal J X)).IsEquivalence := by
  let A := Bicategory.precomp Y (diagonal J X)
  let B := internalComparison F X c Y
  letI : B.IsEquivalence := hc
  rw [← CategoryTheory.Functor.isEquivalence_iff_of_iso (reflectedSquareAt J F P X c Y)]
  constructor
  · intro h
    letI : (A ⋙ B).IsEquivalence := h
    exact Functor.isEquivalence_of_comp_right A B
  · intro h
    letI : A.IsEquivalence := h
    exact (inferInstance : (A ⋙ B).IsEquivalence)

def StackUniversal : Prop :=
  ∀ Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}, Y.IsStack J → (internalComparison F X c Y).IsEquivalence

theorem reflectedUniversal (hc : ∀ Y, (internalComparison F X c Y).IsEquivalence) :
    StackUniversal J F P (reflectSystem J X) (reflectedCone J F P X c) :=
  fun Y h => (reflectedTest J F P X c Y (hc Y)).mpr
    (KUOS.Architecture.DependentOriginationEtaV31.universal J X Y h)

theorem reconstructionTest :
    StackUniversal J F P X c ↔ StackTest J (reconstruct F P X c) := by
  constructor
  · intro h Y hy
    exact (comparisonTest F P X c Y).mp (h Y hy)
  · intro h Y hy
    exact (comparisonTest F P X c Y).mpr (h Y hy)

theorem reflectedCriterion :
    StackUniversal J F P X c ↔
      InvertibleArrow ((reflector.{u,u,u,u} J hi).map (reconstruct F P X c)) :=
  (reconstructionTest J F P X c).trans (reflectorTest J hi _).symm

include hi in
theorem twoStackTest :
    StackUniversal J F P X c ↔
      (internalComparison F X c (reflectSystem J (vertex F P))).IsEquivalence ∧
      (internalComparison F X c (reflectSystem J X)).IsEquivalence := by
  rw [reconstructionTest, ← pairIffStacks J hi, comparisonTest, comparisonTest]
  rfl

def stackColimit : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val) :=
  (reflector.{u,u,u,u} J hi).obj (vertex F P)

def stackLegs : P ⟶ legs F (reflectSystem J (vertex F P)) :=
  reflectedCone J F P (vertex F P) (assembledCone F P)

theorem stackLegsUniversal :
    StackUniversal J F P (reflectSystem J (vertex F P)) (stackLegs J F P) :=
  reflectedUniversal J F P _ _ (assembledUniversal F P)

variable (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val))

def stackComparison :
    (stackColimit J hi F P ⟶ T) ⥤ (P ⟶ legs F T.val) :=
  (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) (stackColimit J hi F P) T).functor ⋙
    internalComparison F (reflectSystem J (vertex F P)) (stackLegs J F P) T.val

theorem stackComparisonEquivalence :
    (stackComparison J hi F P T).IsEquivalence := by
  let N := forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) (stackColimit J hi F P) T
  let M := internalComparison F (reflectSystem J (vertex F P)) (stackLegs J F P) T.val
  letI : M.IsEquivalence := stackLegsUniversal J F P T.val T.property
  letI : N.functor.IsEquivalence := N.isEquivalence_functor
  exact (inferInstance : (N.functor ⋙ M).IsEquivalence)

def weightedHom :
    (stackColimit J hi F P ⟶ T) ≌ (P ⟶ legs F T.val) := by
  letI := stackComparisonEquivalence J hi F P T
  exact (stackComparison J hi F P T).asEquivalence

theorem weightedForward : (weightedHom J hi F P T).functor = stackComparison J hi F P T := rfl

variable (D : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)))

include hi in
theorem stackDiagram :
    ∃ (B : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val))
      (a : P ⟶ legs (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) B.val),
      StackUniversal J (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P B.val a :=
  ⟨stackColimit J hi (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P, stackLegs J (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P,
    stackLegsUniversal J (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P⟩

variable (G : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) Cat.{u,u})

theorem tensorPreservation :
    (realize (stackLegs J F P ≫ imageLegs F G (reflectSystem J (vertex F P)))).IsEquivalence ↔
      ∀ Z : Cat.{u,u}, (Bicategory.precomp (homDiagram G Z) (diagonal J (vertex F P))).IsEquivalence := by
  rw [KUOS.Architecture.DependentOriginationEtaV14.comparison_iff]
  exact forall_congr' fun Z =>
    reflectedTest J F P _ _ (homDiagram G Z) (assembledUniversal F P _)

theorem tensorOfStackTests (hc : StackUniversal J F P X c)
    (hd : ∀ Z : Cat.{u,u}, (homDiagram G Z).IsStack J) :
    (realize (c ≫ imageLegs F G X)).IsEquivalence :=
  (KUOS.Architecture.DependentOriginationEtaV14.comparison_iff F G X c).mpr
    (fun Z => hc _ (hd Z))

include hi in
theorem allUnitTests :
    (∀ Z : Cat.{u,u}, (homDiagram G Z).IsStack J) ↔
      ∀ Z : Cat.{u,u}, ∀ A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u},
        (Bicategory.precomp (homDiagram G Z) (diagonal J A)).IsEquivalence :=
  forall_congr' fun Z => stackIffUniversal J hi (homDiagram G Z)

end
#print axioms reflectedCone
#print axioms reflectedSquareAt
#print axioms reflectedTest
#print axioms StackUniversal
#print axioms reflectedUniversal
#print axioms reconstructionTest
#print axioms reflectedCriterion
#print axioms twoStackTest
#print axioms stackColimit
#print axioms stackLegs
#print axioms stackLegsUniversal
#print axioms stackComparison
#print axioms stackComparisonEquivalence
#print axioms weightedHom
#print axioms weightedForward
#print axioms stackDiagram
#print axioms tensorPreservation
#print axioms tensorOfStackTests
#print axioms allUnitTests
end KUOS.Architecture.DependentOriginationEtaV47
