import KUOS.Architecture.DependentOriginationEtaV76
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Comparison cells for localized products and their action on Boolean predicates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV77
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

open KUOS.Architecture.DependentOriginationEtaV76
open CategoryTheory.Functor (isoWhiskerLeft isoWhiskerRight)

variable {C D E B X Y Z A : Type u} [Category.{u} C] [Category.{u} D]
  [Category.{u} E] [Category.{u} B] [Category.{u} X] [Category.{u} Y]
  [Category.{u} Z] [Category.{u} A]

/-- An actual invertible cell over a chosen comparison, not a quotient of paths. -/
def OverChart (i : C ≌ X) (j : D ≌ Y) (F : C ⥤ D) (f : X ⥤ Y) :=
  F ⋙ j.functor ≅ i.functor ⋙ f

def stationary (i : C ≌ X) : OverChart i i (𝟭 _) (𝟭 _) := Iso.refl _

def chain {i : C ≌ X} {j : D ≌ Y} {k : E ≌ Z}
    {F : C ⥤ D} {G : D ⥤ E} {f : X ⥤ Y} {g : Y ⥤ Z}
    (a : OverChart i j F f) (b : OverChart j k G g) :
    OverChart i k (F ⋙ G) (f ⋙ g) :=
  isoWhiskerLeft F (show G ⋙ k.functor ≅ j.functor ⋙ g from b) ≪≫
    isoWhiskerRight (show F ⋙ j.functor ≅ i.functor ⋙ f from a) g

def normalizedRoute {i : C ≌ X} {j : D ≌ Y} {F : C ⥤ D} {f : X ⥤ Y}
    (a : OverChart i j F f) : F ≅ (i.functor ⋙ f) ⋙ j.inverse :=
  isoWhiskerLeft F j.unitIso ≪≫
    isoWhiskerRight (show F ⋙ j.functor ≅ i.functor ⋙ f from a) j.inverse

def compareRoutes {i : C ≌ X} {j : D ≌ Y} {F G : C ⥤ D} {f : X ⥤ Y}
    (a : OverChart i j F f) (b : OverChart i j G f) : F ≅ G :=
  normalizedRoute a ≪≫ (normalizedRoute b).symm

theorem comparisonTrans {i : C ≌ X} {j : D ≌ Y} {F G H : C ⥤ D} {f : X ⥤ Y}
    (a : OverChart i j F f) (b : OverChart i j G f) (c : OverChart i j H f) :
    compareRoutes a b ≪≫ compareRoutes b c = compareRoutes a c := by
  apply Iso.ext
  simp only [compareRoutes, Iso.trans_hom, Iso.symm_hom, Category.assoc, Iso.inv_hom_id_assoc]

theorem comparisonIdentity {i : C ≌ X} {j : D ≌ Y} {F : C ⥤ D} {f : X ⥤ Y}
    (a : OverChart i j F f) : compareRoutes a a = Iso.refl F := by
  apply Iso.ext
  exact (normalizedRoute a).hom_inv_id

/-- Projection into a product chart cancels its outer inverse by the counit. -/
def cancelChart (e : C ≌ D) (F : X ⥤ D) (G : D ⥤ Y) :
    (F ⋙ e.inverse) ⋙ e.functor ⋙ G ≅ F ⋙ G :=
  isoWhiskerRight (isoWhiskerLeft F e.counitIso) G

variable (W : MorphismProperty C) (V : MorphismProperty D)
  (U : MorphismProperty E) (T : MorphismProperty B)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities] [T.ContainsIdentities]

def node (i : LocalizedContext W ≌ X) (j : LocalizedContext V ≌ Y) :
    LocalizedContext (W.prod V) ≌ X × Y :=
  (productComparison W V).trans (i.prod j)

def parallelMap (F : LocalizedContext W ⥤ LocalizedContext U)
    (G : LocalizedContext V ⥤ LocalizedContext T) :
    LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod T) :=
  (productComparison W V).functor ⋙ F.prod G ⋙ (productComparison U T).inverse

def parallelCell {i : LocalizedContext W ≌ X} {j : LocalizedContext V ≌ Y}
    {k : LocalizedContext U ≌ Z} {l : LocalizedContext T ≌ A}
    {F : LocalizedContext W ⥤ LocalizedContext U}
    {G : LocalizedContext V ⥤ LocalizedContext T} {f : X ⥤ Z} {g : Y ⥤ A}
    (a : OverChart i k F f) (b : OverChart j l G g) :
    OverChart (node W V i j) (node U T k l) (parallelMap W V U T F G) (f.prod g) :=
  cancelChart (productComparison U T) ((productComparison W V).functor ⋙ F.prod G)
    (k.functor.prod l.functor) ≪≫
    isoWhiskerLeft (productComparison W V).functor
      (NatIso.prod (show F ⋙ k.functor ≅ i.functor ⋙ f from a)
        (show G ⋙ l.functor ≅ j.functor ⋙ g from b))

def swapCell (i : LocalizedContext W ≌ X) (j : LocalizedContext V ≌ Y) :
    OverChart (node W V i j) (node V W j i) (exchange W V).functor
      (CategoryTheory.Prod.braiding X Y).functor :=
  cancelChart (productComparison V W)
    ((productComparison W V).functor ⋙ (CategoryTheory.Prod.braiding _ _).functor)
    (j.functor.prod i.functor)

def assocCell (i : LocalizedContext W ≌ X) (j : LocalizedContext V ≌ Y)
    (k : LocalizedContext U ≌ Z) :
    OverChart (node (W.prod V) U (node W V i j) k)
      (node W (V.prod U) i (node V U j k)) (regroup W V U).functor
      (CategoryTheory.prod.associator X Y Z) := by
  let F := (productComparison (W.prod V) U).functor ⋙
    (productComparison W V).functor.prod (𝟭 (LocalizedContext U)) ⋙
      CategoryTheory.prod.associator _ _ _
  let G := i.functor.prod (j.functor.prod k.functor)
  exact cancelChart (productComparison W (V.prod U))
    (F ⋙ (𝟭 (LocalizedContext W)).prod (productComparison V U).inverse)
    (i.functor.prod (node V U j k).functor) ≪≫
    isoWhiskerRight (isoWhiskerLeft F (NatIso.prod (Iso.refl (𝟭 (LocalizedContext W)))
      (productComparison V U).counitIso)) G

@[reducible]
def terminalIds : (terminalClass.{u}).ContainsIdentities :=
  inferInstanceAs (MorphismProperty.isomorphisms (Discrete (PUnit : Type u))).ContainsIdentities

attribute [local instance] terminalIds

def unitCell (i : LocalizedContext W ≌ X) :
    OverChart (node W terminalClass i terminalComparison) i (dropUnit W).functor
      (CategoryTheory.prod.rightUnitor X) := Iso.refl _

def plain (W : MorphismProperty C) : LocalizedContext W ≌ LocalizedContext W :=
  CategoryTheory.Equivalence.refl

/-- Both composites go from (((W,V),U),T) to (W,(V,(U,T))). -/
def pentagonCell :
    (regroup (W.prod V) U T).functor ⋙ (regroup W V (U.prod T)).functor ≅
    parallelMap ((W.prod V).prod U) T (W.prod (V.prod U)) T
      (regroup W V U).functor (𝟭 _) ⋙
    (regroup W (V.prod U) T).functor ⋙
    parallelMap W ((V.prod U).prod T) W (V.prod (U.prod T))
      (𝟭 _) (regroup V U T).functor := by
  let lhs := (chain (assocCell (W.prod V) U T (node W V (plain W) (plain V)) (plain U) (plain T))
      (assocCell W V (U.prod T) (plain W) (plain V) (node U T (plain U) (plain T))))
  let rhs := (chain (parallelCell ((W.prod V).prod U) T (W.prod (V.prod U)) T
        (assocCell W V U (plain W) (plain V) (plain U)) (stationary (plain T)))
      (chain (assocCell W (V.prod U) T (plain W) (node V U (plain V) (plain U)) (plain T))
        (parallelCell W ((V.prod U).prod T) W (V.prod (U.prod T))
          (stationary (plain W)) (assocCell V U T (plain V) (plain U) (plain T)))))
  exact compareRoutes lhs rhs

def triangleCell :
    (regroup W terminalClass V).functor ⋙
      parallelMap W (terminalClass.prod V) W V (𝟭 _)
        ((exchange terminalClass V).functor ⋙ (dropUnit V).functor) ≅
    parallelMap (W.prod terminalClass) V W V (dropUnit W).functor (𝟭 _) :=
  compareRoutes
    (chain (assocCell W terminalClass V (plain W) terminalComparison (plain V))
      (parallelCell W (terminalClass.prod V) W V (stationary (plain W))
        (chain (swapCell terminalClass V terminalComparison (plain V)) (unitCell V (plain V)))))
    (parallelCell (W.prod terminalClass) V W V (unitCell W (plain W)) (stationary (plain V)))

def hexagonCell :
    (regroup W V U).functor ⋙ (exchange W (V.prod U)).functor ⋙ (regroup V U W).functor ≅
    parallelMap (W.prod V) U (V.prod W) U (exchange W V).functor (𝟭 _) ⋙
      (regroup V W U).functor ⋙
      parallelMap V (W.prod U) V (U.prod W) (𝟭 _) (exchange W U).functor := by
  let lhs := (chain (assocCell W V U (plain W) (plain V) (plain U))
      (chain (swapCell W (V.prod U) (plain W) (node V U (plain V) (plain U)))
        (assocCell V U W (plain V) (plain U) (plain W))))
  let rhs := (chain (parallelCell (W.prod V) U (V.prod W) U
        (swapCell W V (plain W) (plain V)) (stationary (plain U)))
      (chain (assocCell V W U (plain V) (plain W) (plain U))
        (parallelCell V (W.prod U) V (U.prod W)
          (stationary (plain V)) (swapCell W U (plain W) (plain U)))))
  exact compareRoutes lhs rhs

def symmetryCell :
    (exchange W V).functor ⋙ (exchange V W).functor ≅ 𝟭 _ :=
  compareRoutes (chain (swapCell W V (plain W) (plain V)) (swapCell V W (plain V) (plain W)))
    (stationary (node W V (plain W) (plain V)))

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

omit [W.ContainsIdentities] [V.ContainsIdentities] in
theorem actionOfCell {F G : LocalizedContext W ⥤ LocalizedContext V} (e : F ≅ G) :
    pullFamily W V hi hj F = pullFamily W V hi hj G ∧
    ∀ P : SaturatedFamily W hi,
      existsFamily W V hi hj F P = existsFamily W V hi hj G P ∧
      forallFamily W V hi hj F P = forallFamily W V hi hj G P :=
  ⟨pullIso W V hi hj F e, fun P => quantifierIso W V hi hj F P e⟩

omit [W.ContainsIdentities] [V.ContainsIdentities] in
theorem quantifiersAlongEquivalence (e : LocalizedContext W ≌ LocalizedContext V)
    (P : SaturatedFamily W hi) :
    existsFamily W V hi hj e.functor P = pullFamily V W hj hi e.inverse P ∧
    forallFamily W V hi hj e.functor P = pullFamily V W hj hi e.inverse P := by
  have a := existsAdjunction W V hi hj e.functor
  have b := forallAdjunction W V hi hj e.functor
  have t := transportRoundTrip W V hi hj e P
  constructor
  · apply le_antisymm
    · exact (a _ _).mpr t.ge
    · have k := (forallAdjunction V W hj hi e.inverse).monotone_l (a.le_u_l P)
      exact k.trans (transportRoundTrip V W hj hi e.symm _).le
  · apply le_antisymm
    · have k := (forallAdjunction V W hj hi e.inverse).monotone_l (b.l_u_le P)
      exact (transportRoundTrip V W hj hi e.symm _).ge.trans k
    · exact (b _ _).mp t.le

/-- Base change is stable under a natural isomorphism of the chosen top arrow. -/
theorem localizedProjectionBC (L : LocalizedContext W ⥤ LocalizedContext U)
    (G : LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (e : G ≅ changeParameter W V U L) :
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      G W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      G W U hi hk (leftProjection W V) (leftProjection U V) L := by
  have r := KUOS.Architecture.DependentOriginationEtaV75.localizedProjectionBC W V hi hj U hk L
  have p := pullIso (W.prod V) (U.prod V) (productGroupoid W V hi hj)
    (productGroupoid U V hk hj) G e
  constructor
  · intro Q
    rw [p]
    exact r.1 Q
  · intro Q
    rw [p]
    exact r.2 Q

def changeTwice (L : LocalizedContext W ⥤ LocalizedContext U) :
    LocalizedContext ((W.prod V).prod V) ⥤ LocalizedContext ((U.prod V).prod V) :=
  changeParameter (W.prod V) V (U.prod V) (changeParameter W V U L)

theorem parameterEquality (L : LocalizedContext W ⥤ LocalizedContext U) :
    pullFamily ((W.prod V).prod V) ((U.prod V).prod V)
      (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)
      (productGroupoid (U.prod V) V (productGroupoid U V hk hj) hj)
      (changeTwice W V U L)
      (equalityFamily (U.prod V) ((U.prod V).prod V) (productGroupoid U V hk hj)
        (productGroupoid (U.prod V) V (productGroupoid U V hk hj) hj) (repeatLast U V)) =
    equalityFamily (W.prod V) ((W.prod V).prod V) (productGroupoid W V hi hj)
      (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) (repeatLast W V) := by
  apply (liveOrder ((W.prod V).prod V)
    (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)).injective
  rw [pullSupport]
  ext b
  simp only [Set.mem_preimage]
  rw [← atomBelow, contextualSupport U V hk hj, ← atomBelow, contextualSupport W V hi hj]
  unfold changeTwice
  unfold changeParameter
  rw [pairingCoordinates, coordinateProjections]
  obtain ⟨x, rfl⟩ := Quotient.exists_rep b
  have h := isoComponents (pairingRight U V (leftProjection W V ⋙ L) (rightProjection W V))
    (Quotient.mk _ ((leftProjection (W.prod V) V).obj x))
  exact iff_of_eq (congrArg (fun z => z =
    (rightProjection (W.prod V) V).mapConnectedComponents (Quotient.mk _ x)) h)

/-- Explicit comparison cells, with separate predicate laws. -/
structure CoherentDoctrine where
  logic : firstOrderBoolean W V U hi hj hk
  diagonal (P : SaturatedFamily W hi) :
    let R := equalityFamily W (W.prod W) hi (productGroupoid W W hi hi) (diagonalContext W)
    pullFamily W (W.prod W) hi (productGroupoid W W hi hi) (diagonalContext W) R = ⊤ ∧
    R ⊓ pullFamily (W.prod W) W (productGroupoid W W hi hi) hi (leftProjection W W) P =
      R ⊓ pullFamily (W.prod W) W (productGroupoid W W hi hi) hi (rightProjection W W) P
  baseChange (L : LocalizedContext W ⥤ LocalizedContext U)
    (G : LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (e : G ≅ changeParameter W V U L) :
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      G W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      G W U hi hk (leftProjection W V) (leftProjection U V) L
  action {F G : LocalizedContext W ⥤ LocalizedContext V} (e : F ≅ G) :
    pullFamily W V hi hj F = pullFamily W V hi hj G ∧
    ∀ P : SaturatedFamily W hi,
      existsFamily W V hi hj F P = existsFamily W V hi hj G P ∧
      forallFamily W V hi hj F P = forallFamily W V hi hj G P
  pentagon :
      (regroup (W.prod V) U T).functor ⋙ (regroup W V (U.prod T)).functor ≅
      parallelMap ((W.prod V).prod U) T (W.prod (V.prod U)) T
        (regroup W V U).functor (𝟭 _) ⋙
      (regroup W (V.prod U) T).functor ⋙
      parallelMap W ((V.prod U).prod T) W (V.prod (U.prod T))
        (𝟭 _) (regroup V U T).functor
  triangle :
      (regroup W terminalClass V).functor ⋙
        parallelMap W (terminalClass.prod V) W V (𝟭 _)
          ((exchange terminalClass V).functor ⋙ (dropUnit V).functor) ≅
      parallelMap (W.prod terminalClass) V W V (dropUnit W).functor (𝟭 _)
  hexagon :
      (regroup W V U).functor ⋙ (exchange W (V.prod U)).functor ⋙ (regroup V U W).functor ≅
      parallelMap (W.prod V) U (V.prod W) U (exchange W V).functor (𝟭 _) ⋙
        (regroup V W U).functor ⋙
        parallelMap V (W.prod U) V (U.prod W) (𝟭 _) (exchange W U).functor
  symmetry :
      (exchange W V).functor ⋙ (exchange V W).functor ≅ 𝟭 _
  parameterEquality (L : LocalizedContext W ⥤ LocalizedContext U) :
      pullFamily ((W.prod V).prod V) ((U.prod V).prod V)
        (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj)
        (productGroupoid (U.prod V) V (productGroupoid U V hk hj) hj)
        (changeTwice W V U L)
        (equalityFamily (U.prod V) ((U.prod V).prod V) (productGroupoid U V hk hj)
          (productGroupoid (U.prod V) V (productGroupoid U V hk hj) hj) (repeatLast U V)) =
      equalityFamily (W.prod V) ((W.prod V).prod V) (productGroupoid W V hi hj)
        (productGroupoid (W.prod V) V (productGroupoid W V hi hj) hj) (repeatLast W V)
  quantifiers : ∀ (e : LocalizedContext W ≌ LocalizedContext V) (P : SaturatedFamily W hi),
    existsFamily W V hi hj e.functor P = pullFamily V W hj hi e.inverse P ∧
    forallFamily W V hi hj e.functor P = pullFamily V W hj hi e.inverse P

def coherentDoctrine : CoherentDoctrine W V U T hi hj hk where
  logic := localizedDoctrine W V U hi hj hk
  diagonal := diagonalLaws W hi
  baseChange := KUOS.Architecture.DependentOriginationEtaV77.localizedProjectionBC W V U hi hj hk
  action := fun e => actionOfCell W V hi hj e
  pentagon := pentagonCell W V U T
  triangle := triangleCell W V
  hexagon := hexagonCell W V U
  symmetry := symmetryCell W V
  parameterEquality := parameterEquality W V U hi hj hk
  quantifiers := quantifiersAlongEquivalence W V hi hj

end
#print axioms OverChart
#print axioms stationary
#print axioms chain
#print axioms normalizedRoute
#print axioms compareRoutes
#print axioms comparisonTrans
#print axioms comparisonIdentity
#print axioms cancelChart
#print axioms node
#print axioms parallelMap
#print axioms parallelCell
#print axioms swapCell
#print axioms assocCell
#print axioms terminalIds
#print axioms unitCell
#print axioms plain
#print axioms pentagonCell
#print axioms triangleCell
#print axioms hexagonCell
#print axioms symmetryCell
#print axioms actionOfCell
#print axioms quantifiersAlongEquivalence
#print axioms localizedProjectionBC
#print axioms changeTwice
#print axioms parameterEquality
#print axioms CoherentDoctrine
#print axioms coherentDoctrine
end KUOS.Architecture.DependentOriginationEtaV77
