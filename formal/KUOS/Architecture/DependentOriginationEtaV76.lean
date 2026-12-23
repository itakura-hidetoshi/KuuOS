import KUOS.Architecture.DependentOriginationEtaV75
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Finite products up to equivalence and first-order Boolean predicates on localized contexts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV76
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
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

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
universe u w v t
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67

open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71

open KUOS.Architecture.DependentOriginationEtaV72

open KUOS.Architecture.DependentOriginationEtaV73

open KUOS.Architecture.DependentOriginationEtaV74

open KUOS.Architecture.DependentOriginationEtaV75

variable {C D E : Type u} [Category.{u} C] [Category.{u} D] [Category.{u} E]
  (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities]

def terminalClass : MorphismProperty (Discrete (PUnit : Type u)) :=
  MorphismProperty.isomorphisms _

def terminalComparison :
    LocalizedContext (terminalClass.{u}) ≌ Discrete (PUnit : Type u) := by
  letI : (𝟭 (Discrete (PUnit : Type u))).IsLocalization terminalClass :=
    Functor.IsLocalization.for_id terminalClass le_rfl
  exact CategoryTheory.Localization.uniq terminalClass.Q (𝟭 _) terminalClass

def terminalMap (A : Type u) [Category.{u} A] : A ⥤ LocalizedContext (terminalClass.{u}) :=
  (Functor.const A).obj (terminalComparison.inverse.obj (Discrete.mk PUnit.unit))

theorem terminalCells (F G : C ⥤ LocalizedContext (terminalClass.{u})) :
    ∃! _f : F ⟶ G, True := by
  let K := (terminalComparison.congrRight (E := C)).functor
  let a : K.obj F ⟶ K.obj G :=
    { app := fun x => eqToHom (Subsingleton.elim _ _)
      naturality := fun _ _ _ => Subsingleton.elim _ _ }
  refine ⟨K.preimage a, trivial, ?_⟩
  intro b _
  apply K.map_injective
  apply NatTrans.ext
  funext x
  exact Subsingleton.elim _ _

theorem terminalGroupoid {x y : LocalizedContext (terminalClass.{u})} (f : x ⟶ y) :
    IsIso f := by
  let K := terminalComparison.functor
  have e : K.map f = eqToHom (Subsingleton.elim (K.obj x) (K.obj y)) := Subsingleton.elim _ _
  haveI : IsIso (K.map f) := by rw [e]; infer_instance
  exact isIso_of_reflects_iso f K

/-- Bicategorical product: both maps and transformations are retained. -/
def productHom (A : Type u) [Category.{u} A] :
    (A ⥤ LocalizedContext (W.prod V)) ≌
      (A ⥤ LocalizedContext W) × (A ⥤ LocalizedContext V) :=
  (productComparison W V).congrRight.trans
    (CategoryTheory.functorProdFunctorEquiv A _ _).symm

def pairingRecovery (F : E ⥤ LocalizedContext (W.prod V)) :
    F ≅ pairing W V (F ⋙ leftProjection W V) (F ⋙ rightProjection W V) :=
  (productHom W V E).unitIso.app F

def pairingUniqueness (F G : E ⥤ LocalizedContext (W.prod V))
    (l : F ⋙ leftProjection W V ≅ G ⋙ leftProjection W V)
    (r : F ⋙ rightProjection W V ≅ G ⋙ rightProjection W V) : F ≅ G :=
  pairingRecovery W V F ≪≫ (productHom W V E).inverse.mapIso (l.prod r) ≪≫
    (pairingRecovery W V G).symm

def exchange :
    LocalizedContext (W.prod V) ≌ LocalizedContext (V.prod W) :=
  (productComparison W V).trans
    ((CategoryTheory.Prod.braiding _ _).trans (productComparison V W).symm)

def regroup :
    LocalizedContext ((W.prod V).prod U) ≌ LocalizedContext (W.prod (V.prod U)) :=
  (productComparison (W.prod V) U).trans
    (((productComparison W V).prod (CategoryTheory.Equivalence.refl)).trans
      ((CategoryTheory.prod.associativity _ _ _).trans
        (((CategoryTheory.Equivalence.refl).prod (productComparison V U).symm).trans
          (productComparison W (V.prod U)).symm)))

def dropUnit : LocalizedContext (W.prod terminalClass) ≌ LocalizedContext W := by
  letI : (terminalClass.{u}).ContainsIdentities :=
    inferInstanceAs (MorphismProperty.isomorphisms (Discrete (PUnit : Type u))).ContainsIdentities
  exact (productComparison W terminalClass).trans
    (((CategoryTheory.Equivalence.refl).prod terminalComparison).trans (CategoryTheory.prod.rightUnitorEquivalence _))

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

omit [W.ContainsIdentities] [V.ContainsIdentities] in
theorem transportRoundTrip (e : LocalizedContext W ≌ LocalizedContext V)
    (P : SaturatedFamily W hi) :
    pullFamily W V hi hj e.functor (pullFamily V W hj hi e.inverse P) = P := by
  rw [← pullComposition, pullIso W W hi hi _ e.unitIso.symm, pullIdentity]

/-- In particular the associativity, exchange and unit equivalences act
invertibly on predicates, without replacing any underlying paths. -/
def predicateTransport (e : LocalizedContext W ≌ LocalizedContext V) :
    SaturatedFamily V hj ≃o SaturatedFamily W hi where
  toFun := pullFamily W V hi hj e.functor
  invFun := pullFamily V W hj hi e.inverse
  left_inv := transportRoundTrip V W hj hi e.symm
  right_inv := transportRoundTrip W V hi hj e
  map_rel_iff' := by
    intro P Q
    change pullFamily W V hi hj e.functor P ≤ pullFamily W V hi hj e.functor Q ↔ P ≤ Q
    constructor
    · intro h
      have k := (forallAdjunction V W hj hi e.inverse).monotone_l h
      change pullFamily V W hj hi e.symm.functor (pullFamily W V hi hj e.symm.inverse P) ≤
        pullFamily V W hj hi e.symm.functor (pullFamily W V hi hj e.symm.inverse Q) at k
      rwa [transportRoundTrip V W hj hi e.symm P, transportRoundTrip V W hj hi e.symm Q] at k
    · exact fun h => (forallAdjunction W V hi hj e.functor).monotone_l h

/-- (x,y) ↦ ((x,y),y). -/
def repeatLast : LocalizedContext (W.prod V) ⥤ LocalizedContext ((W.prod V).prod V) :=
  pairing (W.prod V) V (𝟭 _) (rightProjection W V)

def lastPair : LocalizedContext ((W.prod V).prod V) ⥤ LocalizedContext (V.prod V) :=
  changeParameter (W.prod V) V V (rightProjection W V)

theorem repeatCoordinates
    (a : CategoryTheory.ConnectedComponents (LocalizedContext (W.prod V))) :
    coordinates (W.prod V) V ((repeatLast W V).mapConnectedComponents a) =
      (a, (rightProjection W V).mapConnectedComponents a) := by
  obtain ⟨x, rfl⟩ := Quotient.exists_rep a
  exact pairingCoordinates (W.prod V) V (𝟭 _) (rightProjection W V) (Quotient.mk _ x)

theorem contextualSupport
    (b : CategoryTheory.ConnectedComponents (LocalizedContext ((W.prod V).prod V))) :
    componentAtom _ (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) b ≤
      equalityFamily (W.prod V) ((W.prod V).prod V) (productGroupoid W V hi hj)
        (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) (repeatLast W V) ↔
    (rightProjection W V).mapConnectedComponents ((coordinates (W.prod V) V b).1) =
      (coordinates (W.prod V) V b).2 := by
  rw [atomBelow, equalityFamily, existsSupport, map_top]
  constructor
  · rintro ⟨a, _, rfl⟩
    rw [repeatCoordinates]
  · intro h
    refine ⟨(coordinates (W.prod V) V b).1, Set.mem_univ _,
      (coordinates (W.prod V) V).injective ?_⟩
    rw [repeatCoordinates]
    exact Prod.ext rfl h

theorem equalityStable :
    equalityFamily (W.prod V) ((W.prod V).prod V) (productGroupoid W V hi hj)
        (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) (repeatLast W V) =
    pullFamily ((W.prod V).prod V) (V.prod V)
      (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)
      (productGroupoid V V hj hj) (lastPair W V)
      (equalityFamily V (V.prod V) hj (productGroupoid V V hj hj) (diagonalContext V)) := by
  apply (liveOrder ((W.prod V).prod V) (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)).injective
  rw [pullSupport]
  ext b
  simp only [Set.mem_preimage]
  rw [← atomBelow, contextualSupport W V hi hj, ← atomBelow, diagonalSupport V hj]
  unfold lastPair changeParameter
  rw [pairingCoordinates, coordinateProjections]
  obtain ⟨x, rfl⟩ := Quotient.exists_rep b
  rfl

/-- Equality in context is ordinary equality pulled back along the last two
coordinates. Its meet with the first projection is left adjoint to repetition. -/
def contextualAdjunction : Prop :=
  GaloisConnection
    (fun P : SaturatedFamily (W.prod V) (productGroupoid W V hi hj) =>
      pullFamily ((W.prod V).prod V) (V.prod V)
        (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)
        (productGroupoid V V hj hj) (lastPair W V)
        (equalityFamily V (V.prod V) hj (productGroupoid V V hj hj) (diagonalContext V)) ⊓
      pullFamily ((W.prod V).prod V) (W.prod V)
        (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)
        (productGroupoid W V hi hj) (leftProjection (W.prod V) V) P)
    (pullFamily (W.prod V) ((W.prod V).prod V) (productGroupoid W V hi hj)
      (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) (repeatLast W V))

theorem contextualLaw : contextualAdjunction W V hi hj := by
  intro P Q
  dsimp only
  rw [← equalityStable W V hi hj, equalityFamily, ← KUOS.Architecture.DependentOriginationEtaV73.frobenius,
    inf_eq_right.mpr le_top,
    ← pullComposition (W.prod V) ((W.prod V).prod V) (W.prod V)
      (productGroupoid W V hi hj) (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)
      (productGroupoid W V hi hj) (repeatLast W V) (leftProjection (W.prod V) V) P,
    pullIso (W.prod V) (W.prod V) (productGroupoid W V hi hj) (productGroupoid W V hi hj)
      (repeatLast W V ⋙ leftProjection (W.prod V) V) (pairingLeft (W.prod V) V (𝟭 _) (rightProjection W V)), pullIdentity]
  exact existsAdjunction (W.prod V) ((W.prod V).prod V) (productGroupoid W V hi hj)
    (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) (repeatLast W V) P Q

/-- The functor categories are kept intact. The predicates form a
contravariant complete Boolean family with projection quantifiers and equality. -/
def firstOrderBoolean : Prop :=
  Nonempty (LocalizedContext U ⥤ LocalizedContext (terminalClass.{u})) ∧
  (∀ F G : LocalizedContext U ⥤ LocalizedContext (terminalClass.{u}), ∃! _f : F ⟶ G, True) ∧
  Nonempty ((LocalizedContext U ⥤ LocalizedContext (W.prod V)) ≌
    (LocalizedContext U ⥤ LocalizedContext W) × (LocalizedContext U ⥤ LocalizedContext V)) ∧
  (∀ F G : LocalizedContext U ⥤ LocalizedContext (W.prod V),
    (F ⋙ leftProjection W V ≅ G ⋙ leftProjection W V) →
    (F ⋙ rightProjection W V ≅ G ⋙ rightProjection W V) → Nonempty (F ≅ G)) ∧
  (∀ P : SaturatedFamily W hi, pullFamily W W hi hi (𝟭 _) P = P) ∧
  (∀ (F : LocalizedContext W ⥤ LocalizedContext V) (P : SaturatedFamily V hj),
    pullFamily W V hi hj F Pᶜ = (pullFamily W V hi hj F P)ᶜ) ∧
  (∀ (F : LocalizedContext W ⥤ LocalizedContext V)
      (G : LocalizedContext V ⥤ LocalizedContext U) (P : SaturatedFamily U hk),
    pullFamily W U hi hk (F ⋙ G) P = pullFamily W V hi hj F (pullFamily V U hj hk G P)) ∧
  GaloisConnection
    (existsFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V))
    (pullFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V)) ∧
  GaloisConnection
    (pullFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V))
    (forallFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V)) ∧
  (∀ L : LocalizedContext W ⥤ LocalizedContext U,
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (changeParameter W V U L) W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (changeParameter W V U L) W U hi hk (leftProjection W V) (leftProjection U V) L) ∧
  contextualAdjunction W V hi hj

theorem localizedDoctrine : firstOrderBoolean W V U hi hj hk :=
  ⟨⟨terminalMap _⟩, terminalCells, ⟨productHom W V _⟩,
   fun F G l r => ⟨pairingUniqueness W V F G l r⟩,
   pullIdentity W hi, pullComplement W V hi hj,
   pullComposition W V U hi hj hk,
   (projectionAdjunctions W V hi hj).1, (projectionAdjunctions W V hi hj).2,
   localizedProjectionBC W V hi hj U hk, contextualLaw W V hi hj⟩

end
#print axioms terminalClass
#print axioms terminalComparison
#print axioms terminalMap
#print axioms terminalCells
#print axioms terminalGroupoid
#print axioms productHom
#print axioms pairingRecovery
#print axioms pairingUniqueness
#print axioms exchange
#print axioms regroup
#print axioms dropUnit
#print axioms transportRoundTrip
#print axioms predicateTransport
#print axioms repeatLast
#print axioms lastPair
#print axioms repeatCoordinates
#print axioms contextualSupport
#print axioms equalityStable
#print axioms contextualAdjunction
#print axioms contextualLaw
#print axioms firstOrderBoolean
#print axioms localizedDoctrine
end KUOS.Architecture.DependentOriginationEtaV76
