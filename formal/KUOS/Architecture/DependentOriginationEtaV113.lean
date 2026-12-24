import KUOS.Architecture.DependentOriginationEtaV112
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Directed localisation and eta restriction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV113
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

open KUOS.Architecture.DependentOriginationEtaV78

open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

open KUOS.Architecture.DependentOriginationEtaV86

open KUOS.Architecture.DependentOriginationEtaV87

open KUOS.Architecture.DependentOriginationEtaV88

open KUOS.Architecture.DependentOriginationEtaV89

open KUOS.Architecture.DependentOriginationEtaV90

open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79

open KUOS.Architecture.DependentOriginationEtaV92

open KUOS.Architecture.DependentOriginationEtaV93

open KUOS.Architecture.DependentOriginationEtaV94

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

open KUOS.Architecture.DependentOriginationEtaV95

open KUOS.Architecture.DependentOriginationEtaV96

open KUOS.Architecture.DependentOriginationEtaV97
open KUOS.Architecture.DependentOriginationEtaV98
open KUOS.Architecture.DependentOriginationEtaV99
open KUOS.Architecture.DependentOriginationEtaV100
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)



open KUOS.Architecture.DependentOriginationEtaV101
open KUOS.Architecture.DependentOriginationEtaV80

open KUOS.Architecture.DependentOriginationEtaV102

open KUOS.Architecture.DependentOriginationEtaV103
open scoped Classical

open KUOS.Architecture.DependentOriginationEtaV104

open KUOS.Architecture.DependentOriginationEtaV105
universe l m

open KUOS.Architecture.DependentOriginationEtaV106
open KUOS.Architecture.DependentOriginationEtaV107

open KUOS.Architecture.DependentOriginationEtaV108
open KUOS.Architecture.DependentOriginationEtaV109

open KUOS.Architecture.DependentOriginationEtaV110

open KUOS.Architecture.DependentOriginationEtaV111

open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence)
section Directed
variable (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

/-- Retain descent for all covering sieves and the actual weighted lift. -/
def directedAdmissible : Prop :=
  ∃ P : HigherLocalizationFactorization (W := W) R,
    admissible P.lift J ∧ HasWeights P.lift

include hi in
theorem groupoidReduction : directedAdmissible W J R ↔ rawAdmissible W J R :=
  (rawImageIff W J hi R).symm

theorem weightedRealization (h : directedAdmissible W J R) :
    ∃ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u},
      admissible F J ∧ Nonempty (Bicategory.Equivalence (restrictHigherLocalizedSystem W F) R) ∧
      ∃ P : Pseudofunctor (Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u}) Cat.{u,u},
        PresheafCocont P ∧ Nonempty (Bicategory.Equivalence F ((diagram (LocalizedContext W)ᵒᵖ).comp P)) := by
  obtain ⟨L,ha,hw⟩ := h
  exact ⟨L.lift,ha,⟨liftComparison W R L⟩,extension L.lift hw,
    extensionPreserves L.lift hw,⟨yonedaRecovery L.lift hw⟩⟩

def directedEtaHom (P T : Pseudofunctor (Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u}) Cat.{u,u})
    (hc : PresheafCocont P) :
    (P ⟶ T) ≌ (restrictHigherLocalizedSystem W ((diagram (LocalizedContext W)ᵒᵖ).comp P) ⟶
      restrictHigherLocalizedSystem W ((diagram (LocalizedContext W)ᵒᵖ).comp T)) := by
  let F := (diagram (LocalizedContext W)ᵒᵖ).comp P
  let G := (diagram (LocalizedContext W)ᵒᵖ).comp T
  letI := presentationLocal W F G
  exact (explicitEquivalence P T hc).trans
    (higherLocalizedRestrictionHomFunctor (W := W) F G).asEquivalence

variable (X Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val))) (Z : (InducedBicategory _ (fun x : Subtype (directedAdmissible W J) => x.val)))

def directedObject : (InducedBicategory _ (fun x : Subtype (directedAdmissible W J) => x.val)) :=
  ⟨restrictHigherLocalizedSystem W X.val, ⟨X.val, 𝟙 _, fun x => show (𝟭 (X.val.obj ⟨op (op (W.Q.obj x))⟩)).IsEquivalence by infer_instance⟩,
    X.property.1, X.property.2⟩

def directedHom : (X ⟶ Y) ⥤ (directedObject W J X ⟶ directedObject W J Y) where
  obj f := InducedBicategory.mkHom ((higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).obj f.hom)
  map m := ⟨(higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem directedLocal : (directedHom W J X Y).IsEquivalence := by
  let L := forgetHom (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) X Y
  let N := forgetHom (directedAdmissible W J) (directedObject W J X) (directedObject W J Y)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI := presentationLocal W X.val Y.val
  letI : (directedHom W J X Y ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (directedHom W J X Y) N.functor

def directedRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)) (InducedBicategory _ (fun x : Subtype (directedAdmissible W J) => x.val)) where
  obj X := directedObject W J X
  map {X Y} := (directedHom W J X Y).obj
  map₂ {X Y} := (directedHom W J X Y).map
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl

theorem directedEssential :
    ∃ T : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)), Nonempty (Bicategory.Equivalence ((directedRestriction W J).obj T) Z) := by
  obtain ⟨P, ha, hw⟩ := Z.property
  refine ⟨⟨P.lift, ha, hw⟩, ⟨?_⟩⟩
  apply liftEquivalence (directedAdmissible W J)
  exact liftComparison W Z.val P

theorem directedCriterion : LocalAndEssential (directedRestriction W J) :=
  ⟨directedLocal W J, directedEssential W J⟩

def directedWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)) (InducedBicategory _ (fun x : Subtype (directedAdmissible W J) => x.val)) :=
  whiteheadOfCriterion (directedRestriction W J) (directedCriterion W J)

theorem directedForward : (directedWhitehead W J).forward =
    directedRestriction W J := rfl

def directedReverse := reversePseudo (directedWhitehead W J)
def directedCoherent := coherent (directedWhitehead W J)
def directedUnit := unitEquivalence (directedWhitehead W J)
def directedCounitEquiv := counitEquivalence (directedWhitehead W J)

theorem directedUniversal :
    LocalAndEssential (directedRestriction W J) ∧
    LocalAndEssential (directedReverse W J) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (directedRestriction W J) (directedReverse W J)),
      i.hom = (directedCoherent W J).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (directedReverse W J) (directedRestriction W J))
        (Pseudofunctor.id _),
      j.hom = (directedCoherent W J).datum.base.counit) ∧
    ForwardSwallowtailPredicate (directedCoherent W J).datum
      (directedCoherent W J).forwardInterchanger ∧
    ReverseSwallowtailPredicate (directedCoherent W J).datum
      (directedCoherent W J).reverseInterchanger := by
  let E := directedWhitehead W J
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩


end Directed

section Separation
variable {D : Type w} [Category.{v} D] (F : C ⥤ D)

theorem mappedIso (h : W.IsInvertedBy F) {x y : C} (f : x ⟶ y)
    (hf : localizedMarks W f) : IsIso (F.map f) := by
  letI : IsIso (W.Q.map f) := hf
  have k : IsIso ((W.Q ⋙ Localization.Construction.lift F h).map f) := by
    change IsIso ((Localization.Construction.lift F h).map (W.Q.map f))
    infer_instance
  rw [Localization.Construction.fac] at k
  exact k

theorem uniqueDescent :
    W.IsInvertedBy F ↔ ∃! L : LocalizedContext W ⥤ D, W.Q ⋙ L = F := by
  constructor
  · intro h
    refine ⟨Localization.Construction.lift F h, Localization.Construction.fac F h, ?_⟩
    intro L e
    apply Localization.Construction.uniq (W := W)
    exact e.trans (Localization.Construction.fac F h).symm
  · rintro ⟨L,rfl,_⟩ x y f hf
    letI : IsIso (W.Q.map f) := marksIncluded W f hf
    change IsIso (L.map (W.Q.map f))
    infer_instance

theorem reflectsIff :
    (∀ ⦃x y : C⦄ (f : x ⟶ y), IsIso (W.Q.map f) → IsIso f) ↔
    (∀ ⦃x y : C⦄ (f : x ⟶ y), W f → IsIso f) := by
  constructor
  · exact fun h _ _ f hf => h f (marksIncluded W f hf)
  · intro h x y f hf
    exact mappedIso W (𝟭 C) (fun _ _ a ha => h a ha) f hf

def protects (A : MorphismProperty C) : Prop :=
  ∀ ⦃x y : C⦄ (f : x ⟶ y), A f → ¬ localizedMarks W f

theorem protectionIff (A : MorphismProperty C) :
    protects W A ↔ ∀ ⦃x y : C⦄ (f : x ⟶ y), A f →
      ¬ ((detector W x).map f.toLoc).toFunctor.IsEquivalence ∨
      ¬ ((detector W y).map f.toLoc).toFunctor.IsEquivalence := by
  unfold protects
  simp only [KUOS.Architecture.DependentOriginationEtaV84.endpointTest W, not_and_or]

theorem protectionPullback (V A : MorphismProperty C) (h : W ≤ localizedMarks V)
    (p : protects V A) : protects W A :=
  fun _ _ f hf k => p f hf ((saturationOrder W V).mpr h f k)
end Separation

section Actions
variable {X Q D : Type u} {R : Q → Type u}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)
  (V : MorphismProperty (Region step (recoverable step g)))
  (J₁ : GrothendieckTopology (LocalizedContext V))

def recorder : Region step (recoverable step g) ⥤ Region step (recoverable step g) where
  obj _ := robustRegion step g
  map f := wordEnd step g (wordOf step f)
  map_id _ := rfl
  map_comp _ _ := rfl

def silentMarks : Prop :=
  ∀ ⦃A B : Region step (recoverable step g)⦄ (f : A ⟶ B), V f → wordOf step f = []

theorem records (h : silentMarks step g V) : V.IsInvertedBy (recorder step g) := by
  intro A B f hf
  change IsIso (wordEnd step g (wordOf step f))
  rw [h f hf]
  change IsIso (𝟙 (robustRegion step g))
  infer_instance

theorem actionProtectionIff :
    protects V (fun _ _ f => wordOf step f ≠ []) ↔ silentMarks step g V := by
  constructor
  · intro p A B f hf
    exact Classical.byContradiction fun n => p f n (marksIncluded V f hf)
  · intro h A B f n k
    let a := (recorder step g).map f
    letI : IsIso a := mappedIso V _ (records step g V h) f k
    exact n (noInverseWord step a (inv a) (IsIso.hom_inv_id a)).1

theorem orderSurvives (h : silentMarks step g V) (q p : Q) (diff : q ≠ p) :
    V.Q.map (wordEnd step g [q]) ≫ V.Q.map (wordEnd step g [p]) ≠
    V.Q.map (wordEnd step g [p]) ≫ V.Q.map (wordEnd step g [q]) := by
  obtain ⟨L,e,_⟩ := (uniqueDescent V _).mp (records step g V h)
  intro eq
  rw [← V.Q.map_comp, ← V.Q.map_comp] at eq
  have k : (V.Q ⋙ L).map (wordEnd step g [q] ≫ wordEnd step g [p]) =
      (V.Q ⋙ L).map (wordEnd step g [p] ≫ wordEnd step g [q]) := congrArg L.map eq
  rw [e] at k
  exact noncommutingEnds step g q p diff k

theorem directedActionEta (h : silentMarks step g V) (q : Q)
    (U : MorphismProperty (Port.{u,u,u,u,0} step g)) :
    ¬ IsIso (V.Q.map (wordEnd step g [q])) ∧
    LocalAndEssential (directedRestriction V J₁) ∧
    (V.IsInvertedBy (wordPolicy step g ⋙ U.Q) ↔
      ∃! L : LocalizedContext V ⥤ U.Localization, V.Q ⋙ L = wordPolicy step g ⋙ U.Q) := by
  refine ⟨(actionProtectionIff step g V).mpr h (wordEnd step g [q]) ?_,
    directedCriterion V J₁, uniqueDescent V _⟩
  change [q] ≠ []
  simp
end Actions
end
#print axioms directedAdmissible
#print axioms groupoidReduction
#print axioms weightedRealization
#print axioms directedEtaHom
#print axioms directedObject
#print axioms directedHom
#print axioms directedLocal
#print axioms directedRestriction
#print axioms directedEssential
#print axioms directedCriterion
#print axioms directedWhitehead
#print axioms directedForward
#print axioms directedReverse
#print axioms directedCoherent
#print axioms directedUnit
#print axioms directedCounitEquiv
#print axioms directedUniversal
#print axioms mappedIso
#print axioms uniqueDescent
#print axioms reflectsIff
#print axioms protects
#print axioms protectionIff
#print axioms protectionPullback
#print axioms recorder
#print axioms silentMarks
#print axioms records
#print axioms actionProtectionIff
#print axioms orderSurvives
#print axioms directedActionEta
end KUOS.Architecture.DependentOriginationEtaV113
