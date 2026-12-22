import KUOS.Architecture.DependentOriginationEtaV42

/-! Unit detection and pseudonatural factorization through stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV43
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
variable {B : Type l} [Bicategory.{n,m} B] (P : Pseudofunctor B E)

theorem mapInverse {X Y : B} (f : X ⟶ Y) (h : InvertibleArrow f) :
    InvertibleArrow (P.map f) := by
  obtain ⟨e, rfl⟩ := h
  let i := (P.mapId X).symm ≪≫ P.map₂Iso e.unit ≪≫ P.mapComp e.hom e.inv
  let j := (P.mapComp e.inv e.hom).symm ≪≫ P.map₂Iso e.counit ≪≫ P.mapId Y
  exact ⟨Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := P.map e.hom) (g := P.map e.inv) i j, rfl⟩

theorem localAdjunction {X Y : E} (f : X ⟶ Y) (h : InvertibleArrow f) :
    ∃ g : Y ⟶ X, ∃ D : Bicategory.Adjunction f g, IsIso D.unit ∧ IsIso D.counit := by
  obtain ⟨e, rfl⟩ := h
  refine ⟨e.inv, nativeAdjunctionOfEquivalence e, ?_, ?_⟩
  · change IsIso e.unit.hom
    infer_instance
  · change IsIso e.counit.hom
    infer_instance

variable {P} {Q : Pseudofunctor B E}

def assemble (t : Pseudofunctor.StrongTrans P Q) (h : ∀ A, InvertibleArrow (t.app A)) :
    Bicategory.Equivalence P Q := by
  choose r D hd using fun A => localAdjunction (t.app A) (h A)
  letI : ∀ A, IsIso (D A).unit := fun A => (hd A).1
  letI : ∀ A, IsIso (D A).counit := fun A => (hd A).2
  exact mateEquivalence t r D

theorem assembleHom (t : Pseudofunctor.StrongTrans P Q) (h : ∀ A, InvertibleArrow (t.app A)) :
    (assemble t h).hom = t := rfl

def atObject (e : Bicategory.Equivalence P Q) (A : B) :
    Bicategory.Equivalence (P.obj A) (Q.obj A) := by
  let i : 𝟙 (P.obj A) ≅ e.hom.app A ≫ e.inv.app A :=
    { hom := e.unit.hom.as.app A
      inv := e.unit.inv.as.app A
      hom_inv_id := congrArg (fun t => (Pseudofunctor.StrongTrans.Hom.as t).app A) e.unit.hom_inv_id
      inv_hom_id := congrArg (fun t => (Pseudofunctor.StrongTrans.Hom.as t).app A) e.unit.inv_hom_id }
  let j : e.inv.app A ≫ e.hom.app A ≅ 𝟙 (Q.obj A) :=
    { hom := e.counit.hom.as.app A
      inv := e.counit.inv.as.app A
      hom_inv_id := congrArg (fun t => (Pseudofunctor.StrongTrans.Hom.as t).app A) e.counit.hom_inv_id
      inv_hom_id := congrArg (fun t => (Pseudofunctor.StrongTrans.Hom.as t).app A) e.counit.inv_hom_id }
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := e.hom.app A) (g := e.inv.app A) i j

theorem transportInverse (e : Bicategory.Equivalence P Q) {X Y : B} (p : X ⟶ Y)
    (h : InvertibleArrow (Q.map p)) : InvertibleArrow (P.map p) := by
  have t (Z : E) := (transferTest (P.map p) (Q.map p) (e.hom.app X) (e.hom.app Y) Z
    (e.hom.naturality p).symm
    (precompOfInverse _ ⟨atObject e X, rfl⟩ Z)
    (precompOfInverse _ ⟨atObject e Y, rfl⟩ Z)).mpr (precompOfInverse _ h Z)
  exact (twoTargets _).mpr ⟨t _, t _⟩

variable (P)
def unitComparison (T : Pseudofunctor B B) (η : Pseudofunctor.StrongTrans (Pseudofunctor.id B) T) :
    Pseudofunctor.StrongTrans P (T.comp P) where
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
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp P η p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id B) P).mapComp p q).hom =
        (P.mapComp p q).hom := by
      change P.map₂ (𝟙 (p ≫ q)) ≫ (P.mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

end General

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E)

def InvertsReflection : Prop :=
  ∀ {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}} (p : A ⟶ B),
    InvertibleArrow ((stackMonad J hi).data.T.map p) → InvertibleArrow (P.map p)

def InvertsUnits : Prop :=
  ∀ A, InvertibleArrow (P.map ((stackMonad J hi).data.η.app A))

def reflectedComparison :=
  unitComparison P (stackMonad J hi).data.T (stackMonad J hi).data.η

def reflectedEquivalence (h : InvertsUnits J hi P) :
    Bicategory.Equivalence P ((stackMonad J hi).data.T.comp P) :=
  assemble (reflectedComparison J hi P) h

theorem comparisonHom (h : InvertsUnits J hi P) :
    (reflectedEquivalence J hi P h).hom = reflectedComparison J hi P := rfl

theorem unitCriterion : InvertsReflection J hi P ↔ InvertsUnits J hi P := by
  constructor
  · intro h A
    exact h _ (unitInverted J hi A)
  · intro h A B p hp
    exact transportInverse (reflectedEquivalence J hi P h) p
      (mapInverse P _ hp)

theorem reflectionCriterion :
    InvertsReflection J hi P ↔
      Nonempty (Bicategory.Equivalence P ((stackMonad J hi).data.T.comp P)) := by
  constructor
  · intro h
    exact ⟨reflectedEquivalence J hi P ((unitCriterion J hi P).mp h)⟩
  · rintro ⟨e⟩ A B p hp
    exact transportInverse e p (mapInverse P _ hp)

theorem factorCriterion :
    InvertsUnits J hi P ↔ ∃ Q : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E,
      Nonempty (Bicategory.Equivalence P ((stackMonad J hi).data.T.comp Q)) := by
  constructor
  · intro h
    exact ⟨P, ⟨reflectedEquivalence J hi P h⟩⟩
  · rintro ⟨Q, ⟨e⟩⟩
    apply (unitCriterion J hi P).mp
    intro A B p hp
    exact transportInverse e p (mapInverse Q _ hp)

theorem unitObstruction :
    ¬ InvertsReflection J hi P ↔ ∃ A,
      ¬ InvertibleArrow (P.map ((stackMonad J hi).data.η.app A)) := by
  rw [unitCriterion, InvertsUnits, not_forall]

end
#print axioms mapInverse
#print axioms localAdjunction
#print axioms assemble
#print axioms assembleHom
#print axioms atObject
#print axioms transportInverse
#print axioms unitComparison
#print axioms InvertsReflection
#print axioms InvertsUnits
#print axioms reflectedComparison
#print axioms reflectedEquivalence
#print axioms comparisonHom
#print axioms unitCriterion
#print axioms reflectionCriterion
#print axioms factorCriterion
#print axioms unitObstruction
end KUOS.Architecture.DependentOriginationEtaV43
