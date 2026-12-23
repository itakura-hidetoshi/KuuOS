import KUOS.Architecture.DependentOriginationEtaV74
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Products of localized contexts, projection base change and diagonal equality.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV75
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

variable {C D E : Type u} [Category.{u} C] [Category.{u} D] [Category.{u} E]
  (W : MorphismProperty C) (V : MorphismProperty D)
  [W.ContainsIdentities] [V.ContainsIdentities]

def productComparison :
    LocalizedContext (W.prod V) ≌ (LocalizedContext W × LocalizedContext V) :=
  CategoryTheory.Localization.uniq (W.prod V).Q (W.Q.prod V.Q) (W.prod V)

def productTriangle :
    (W.prod V).Q ⋙ (productComparison W V).functor ≅ W.Q.prod V.Q :=
  CategoryTheory.Localization.compUniqFunctor (W.prod V).Q (W.Q.prod V.Q) (W.prod V)

theorem productGroupoid
    (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
    {x y : LocalizedContext (W.prod V)} (f : x ⟶ y) : IsIso f := by
  let F := (productComparison W V).functor
  haveI : IsIso (F.map f) :=
    (CategoryTheory.isIso_prod_iff (C := LocalizedContext W) (D := LocalizedContext V) (f := F.map f)).mpr
      ⟨hi _, hj _⟩
  exact isIso_of_reflects_iso f F

theorem isoComponents {F G : C ⥤ D} (e : F ≅ G)
    (x : CategoryTheory.ConnectedComponents C) :
    F.mapConnectedComponents x = G.mapConnectedComponents x := by
  obtain ⟨a, rfl⟩ := Quotient.exists_rep x
  exact Quotient.sound (Zigzag.of_hom (e.hom.app a))

def componentTransport (e : C ≌ D) :
    CategoryTheory.ConnectedComponents C ≃ CategoryTheory.ConnectedComponents D where
  toFun := e.functor.mapConnectedComponents
  invFun := e.inverse.mapConnectedComponents
  left_inv x := by
    obtain ⟨a, rfl⟩ := Quotient.exists_rep x
    exact Quotient.sound (Zigzag.of_hom (e.unitIso.inv.app a))
  right_inv y := by
    obtain ⟨b, rfl⟩ := Quotient.exists_rep y
    exact Quotient.sound (Zigzag.of_hom (e.counitIso.hom.app b))

def coordinates :
    CategoryTheory.ConnectedComponents (LocalizedContext (W.prod V)) ≃
    CategoryTheory.ConnectedComponents (LocalizedContext W) ×
      CategoryTheory.ConnectedComponents (LocalizedContext V) :=
  (componentTransport (productComparison W V)).trans
    (Equiv.ofBijective _ (componentProduct (LocalizedContext W) (LocalizedContext V)))

def leftProjection : LocalizedContext (W.prod V) ⥤ LocalizedContext W :=
  (productComparison W V).functor ⋙ CategoryTheory.Prod.fst _ _

def rightProjection : LocalizedContext (W.prod V) ⥤ LocalizedContext V :=
  (productComparison W V).functor ⋙ CategoryTheory.Prod.snd _ _

theorem coordinateProjections
    (x : CategoryTheory.ConnectedComponents (LocalizedContext (W.prod V))) :
    coordinates W V x =
      ((leftProjection W V).mapConnectedComponents x,
       (rightProjection W V).mapConnectedComponents x) := by
  obtain ⟨a, rfl⟩ := Quotient.exists_rep x
  rfl

def pairing (F : E ⥤ LocalizedContext W) (G : E ⥤ LocalizedContext V) :
    E ⥤ LocalizedContext (W.prod V) :=
  (F.prod' G) ⋙ (productComparison W V).inverse

def pairingLeft (F : E ⥤ LocalizedContext W) (G : E ⥤ LocalizedContext V) :
    pairing W V F G ⋙ leftProjection W V ≅ F :=
  (CategoryTheory.Functor.isoWhiskerRight (CategoryTheory.Functor.isoWhiskerLeft (F.prod' G) (productComparison W V).counitIso)
    (CategoryTheory.Prod.fst _ _)) ≪≫ Functor.prod'CompFst F G

def pairingRight (F : E ⥤ LocalizedContext W) (G : E ⥤ LocalizedContext V) :
    pairing W V F G ⋙ rightProjection W V ≅ G :=
  (CategoryTheory.Functor.isoWhiskerRight (CategoryTheory.Functor.isoWhiskerLeft (F.prod' G) (productComparison W V).counitIso)
    (CategoryTheory.Prod.snd _ _)) ≪≫ Functor.prod'CompSnd F G

theorem pairingCoordinates (F : E ⥤ LocalizedContext W) (G : E ⥤ LocalizedContext V)
    (x : CategoryTheory.ConnectedComponents E) :
    coordinates W V ((pairing W V F G).mapConnectedComponents x) =
      (F.mapConnectedComponents x, G.mapConnectedComponents x) := by
  rw [coordinateProjections]
  obtain ⟨a, rfl⟩ := Quotient.exists_rep x
  exact Prod.ext (isoComponents (pairingLeft W V F G) (Quotient.mk _ a))
    (isoComponents (pairingRight W V F G) (Quotient.mk _ a))

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (U : MorphismProperty E) [U.ContainsIdentities]
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (L : LocalizedContext W ⥤ LocalizedContext U)

def changeParameter : LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V) :=
  pairing U V (leftProjection W V ⋙ L) (rightProjection W V)

theorem localizedProjectionBC :
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (changeParameter W V U L) W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (changeParameter W V U L) W U hi hk (leftProjection W V) (leftProjection U V) L := by
  refine projectionBC (W.prod V) (U.prod V) (productGroupoid W V hi hj)
    (productGroupoid U V hk hj) (changeParameter W V U L) W hi U hk
    (leftProjection W V) (leftProjection U V) L (coordinates W V) (coordinates U V)
    (fun a => congrArg Prod.fst (coordinateProjections W V a))
    (fun b => congrArg Prod.fst (coordinateProjections U V b)) ?_
    (pairingLeft U V (leftProjection W V ⋙ L) (rightProjection W V))
  intro a
  exact (congrArg Prod.snd (pairingCoordinates U V (leftProjection W V ⋙ L)
    (rightProjection W V) a)).trans (congrArg Prod.snd (coordinateProjections W V a)).symm

def diagonalContext : LocalizedContext W ⥤ LocalizedContext (W.prod W) :=
  pairing W W (𝟭 _) (𝟭 _)

theorem diagonalSupport (b : CategoryTheory.ConnectedComponents (LocalizedContext (W.prod W))) :
    componentAtom (W.prod W) (productGroupoid W W hi hi) b ≤
      equalityFamily W (W.prod W) hi (productGroupoid W W hi hi) (diagonalContext W) ↔
        (coordinates W W b).1 = (coordinates W W b).2 := by
  refine equalitySupport W (W.prod W) hi (productGroupoid W W hi hi)
    (diagonalContext W) (coordinates W W) ?_ b
  intro a
  obtain ⟨x, rfl⟩ := Quotient.exists_rep a
  exact pairingCoordinates W W (𝟭 _) (𝟭 _) (Quotient.mk _ x)

theorem diagonalLaws (P : SaturatedFamily W hi) :
    let R := equalityFamily W (W.prod W) hi (productGroupoid W W hi hi) (diagonalContext W)
    pullFamily W (W.prod W) hi (productGroupoid W W hi hi) (diagonalContext W) R = ⊤ ∧
    R ⊓ pullFamily (W.prod W) W (productGroupoid W W hi hi) hi (leftProjection W W) P =
      R ⊓ pullFamily (W.prod W) W (productGroupoid W W hi hi) hi (rightProjection W W) P := by
  exact ⟨KUOS.Architecture.DependentOriginationEtaV74.reflexivity W (W.prod W) hi
    (productGroupoid W W hi hi) (diagonalContext W),
    substitution W (W.prod W) hi (productGroupoid W W hi hi) (diagonalContext W) P
      (leftProjection W W) (rightProjection W W)
      (pairingLeft W W (𝟭 _) (𝟭 _)) (pairingRight W W (𝟭 _) (𝟭 _))⟩

theorem projectionAdjunctions :
    GaloisConnection
      (existsFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V))
      (pullFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V)) ∧
    GaloisConnection
      (pullFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V))
      (forallFamily (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V)) :=
  ⟨existsAdjunction (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V),
   forallAdjunction (W.prod V) W (productGroupoid W V hi hj) hi (leftProjection W V)⟩

end
#print axioms productComparison
#print axioms productTriangle
#print axioms productGroupoid
#print axioms isoComponents
#print axioms componentTransport
#print axioms coordinates
#print axioms leftProjection
#print axioms rightProjection
#print axioms coordinateProjections
#print axioms pairing
#print axioms pairingLeft
#print axioms pairingRight
#print axioms pairingCoordinates
#print axioms changeParameter
#print axioms localizedProjectionBC
#print axioms diagonalContext
#print axioms diagonalSupport
#print axioms diagonalLaws
#print axioms projectionAdjunctions
end KUOS.Architecture.DependentOriginationEtaV75
