import KUOS.Architecture.DependentOriginationEtaV43

/-! Factorization through the bicategory of stacks and recovery of factors.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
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
universe u v a b w x y l m n
variable {E : Type w} [Bicategory.{x,y} E]

section General
universe d e f
variable {B : Type l} [Bicategory.{n,m} B] {C : Type d} [Bicategory.{f,e} C]
variable (P : Pseudofunctor B E)

def throughComparison (L : Pseudofunctor B C) (I : Pseudofunctor C B) (η : Pseudofunctor.StrongTrans (Pseudofunctor.id B) (L.comp I)) :
    Pseudofunctor.StrongTrans P (L.comp (I.comp P)) where
  app A := P.map (η.app A)
  naturality p := StrongTransPostcomposition.naturalityIso P η p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality P η m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id P η A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id B) P).mapId A).hom =
        (P.mapId A).hom := by
      change P.map₂ (𝟙 (𝟙 A)) ≫ (P.mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t, TripleComparison.mapId_hom L I P A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp P η p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id B) P).mapComp p q).hom =
        (P.mapComp p q).hom := by
      change P.map₂ (𝟙 (p ≫ q)) ≫ (P.mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t, TripleComparison.mapComp_hom L I P p q] at h
    exact h

def throughEquivalence (L : Pseudofunctor B C) (I : Pseudofunctor C B)
    (η : Pseudofunctor.StrongTrans (Pseudofunctor.id B) (L.comp I))
    (h : ∀ A, InvertibleArrow (P.map (η.app A))) :
    Bicategory.Equivalence P (L.comp (I.comp P)) :=
  assemble (throughComparison P L I η) h

def restrictEquivalence (I : Pseudofunctor C B) {Q : Pseudofunctor B E}
    (z : Bicategory.Equivalence P Q) :
    Bicategory.Equivalence (I.comp P) (I.comp Q) :=
  assemble (StrongTransPrecomposition.strongTrans I z.hom)
    (fun A => ⟨atObject z (I.obj A), rfl⟩)

def across {X Y Z : B} (r : Bicategory.Equivalence X Z)
    (s : Bicategory.Equivalence Y Z) : Bicategory.Equivalence X Y := by
  let j : Bicategory.Equivalence Z Y :=
    Bicategory.Equivalence.mkOfAdjointifyCounit (f := s.inv) (g := s.hom)
      s.counit.symm s.unit.symm
  have t (W : B) : (Bicategory.precomp W (r.hom ≫ s.inv)).IsEquivalence := by
    letI : (Bicategory.precomp W r.hom).IsEquivalence := precompOfInverse _ ⟨r, rfl⟩ W
    letI : (Bicategory.precomp W s.inv).IsEquivalence := precompOfInverse _ ⟨j, rfl⟩ W
    let a : Bicategory.precomp W (r.hom ≫ s.inv) ≅
        Bicategory.precomp W s.inv ⋙ Bicategory.precomp W r.hom :=
      Bicategory.associatorNatIsoRight r.hom s.inv W
    exact Functor.isEquivalence_of_iso a.symm
  exact Classical.choose ((twoTargets (r.hom ≫ s.inv)).mpr ⟨t X, t Y⟩)

end General

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E)

def FactorsThroughStacks : Prop :=
  ∃ R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E,
    Nonempty (Bicategory.Equivalence P ((reflector.{u,v,a,b} J hi).comp R))

def canonicalFactor (h : InvertsUnits J hi P) :
    Bicategory.Equivalence P ((reflector.{u,v,a,b} J hi).comp ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp P)) :=
  throughEquivalence P (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (unitInto J hi) h

theorem canonicalApp (h : InvertsUnits J hi P) (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (canonicalFactor J hi P h).hom.app A = P.map ((unitInto J hi).app A) := rfl

theorem liftedArrow {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}} (p : A ⟶ B)
    (h : InvertibleArrow ((stackMonad J hi).data.T.map p)) :
    InvertibleArrow ((reflector.{u,v,a,b} J hi).map p) := by
  obtain ⟨z, hz⟩ := h
  refine ⟨liftEquivalence (fun F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => F.IsStack J)
    (X := (reflector.{u,v,a,b} J hi).obj A) (Y := (reflector.{u,v,a,b} J hi).obj B) z, ?_⟩
  exact congrArg (fun q : (reflectSystem J A ⟶ reflectSystem J B) =>
    (InducedBicategory.mkHom q : (reflector.{u,v,a,b} J hi).obj A ⟶ (reflector.{u,v,a,b} J hi).obj B)) hz

theorem reflectorTest {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}} (p : A ⟶ B) :
    InvertibleArrow ((reflector.{u,v,a,b} J hi).map p) ↔ StackTest J p := by
  rw [← invertedIffStacks J hi p]
  exact ⟨fun h => mapInverse (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) _ h, liftedArrow J hi p⟩

theorem factorIffReflection : FactorsThroughStacks J hi P ↔ InvertsReflection J hi P := by
  constructor
  · rintro ⟨R, ⟨z⟩⟩ A B p hp
    exact transportInverse z p (mapInverse R _ (liftedArrow J hi p hp))
  · intro h
    exact ⟨(KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp P, ⟨canonicalFactor J hi P ((unitCriterion J hi P).mp h)⟩⟩

theorem factorIffUnits : FactorsThroughStacks J hi P ↔ InvertsUnits J hi P :=
  (factorIffReflection J hi P).trans (unitCriterion J hi P)

theorem factorObstruction :
    ¬ FactorsThroughStacks J hi P ↔ ∃ A,
      ¬ InvertibleArrow (P.map ((stackMonad J hi).data.η.app A)) :=
  (not_congr (factorIffReflection J hi P)).trans (unitObstruction J hi P)

variable (R S : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E)

def recovery : Bicategory.Equivalence R ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp ((reflector.{u,v,a,b} J hi).comp R)) :=
  throughEquivalence R (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) (stackEquivalence J hi).hom
    (fun A => mapInverse R _ ⟨atObject (stackEquivalence J hi) A, rfl⟩)

def identifyFactor (z : Bicategory.Equivalence P ((reflector.{u,v,a,b} J hi).comp R)) :
    Bicategory.Equivalence R ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp P) := by
  let r := restrictEquivalence P (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) z
  exact across (recovery J hi R) r

def compareFactors (z : Bicategory.Equivalence P ((reflector.{u,v,a,b} J hi).comp R))
    (w : Bicategory.Equivalence P ((reflector.{u,v,a,b} J hi).comp S)) :
    Bicategory.Equivalence R S :=
  across (identifyFactor J hi P R z) (identifyFactor J hi P S w)

end
#print axioms throughComparison
#print axioms throughEquivalence
#print axioms restrictEquivalence
#print axioms across
#print axioms FactorsThroughStacks
#print axioms canonicalFactor
#print axioms canonicalApp
#print axioms liftedArrow
#print axioms reflectorTest
#print axioms factorIffReflection
#print axioms factorIffUnits
#print axioms factorObstruction
#print axioms recovery
#print axioms identifyFactor
#print axioms compareFactors
end KUOS.Architecture.DependentOriginationEtaV44
