import KUOS.Architecture.DependentOriginationEtaV77
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Change of charts, pasting and residual automorphisms of comparison cells.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV78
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


open KUOS.Architecture.DependentOriginationEtaV77

section Abstract
variable {P Q R S M N K : C}

def through (a : P ≅ M) (b : Q ≅ M) : P ≅ Q := a ≪≫ b.symm

def transition (a : P ≅ M) (a' : P ≅ N) : M ≅ N := a.symm ≪≫ a'

theorem transitionCocycle (a : P ≅ M) (a' : P ≅ N) (a'' : P ≅ K) :
    transition a a' ≪≫ transition a' a'' = transition a a'' := by
  apply Iso.ext
  simp [transition, Category.assoc]

theorem transportIff (a : P ≅ M) (a' : P ≅ N) (t : M ≅ N) :
    a ≪≫ t = a' ↔ t = transition a a' := by
  constructor
  · rintro rfl
    apply Iso.ext
    simp [transition, Category.assoc]
  · rintro rfl
    apply Iso.ext
    simp [transition, Category.assoc]

theorem throughIff (a : P ≅ M) (b : Q ≅ M) (a' : P ≅ N) (b' : Q ≅ N) :
    through a b = through a' b' ↔ transition a a' = transition b b' := by
  constructor
  · intro h
    have k := congrArg (fun e : P ≅ Q => a.symm ≪≫ e ≪≫ b') h
    apply Iso.ext
    have l := congrArg Iso.hom k.symm
    simpa [through, transition, Category.assoc] using l
  · intro h
    have k := congrArg (fun t : M ≅ N => a ≪≫ t ≪≫ b'.symm) h
    apply Iso.ext
    have l := congrArg Iso.hom k.symm
    simpa [through, transition, Category.assoc] using l

/-- The comparison of two parallel cells has a residual automorphism at the source. -/
def residual (p q : P ≅ Q) : P ≅ P := p ≪≫ q.symm

theorem residualIff (p q : P ≅ Q) :
    residual p q = Iso.refl P ↔ p = q := by
  constructor
  · intro h
    have k := congrArg (fun e : P ≅ P => e ≪≫ q) h
    apply Iso.ext
    simpa [residual, Category.assoc] using congrArg Iso.hom k
  · rintro rfl
    apply Iso.ext
    exact p.hom_inv_id

def residualEquiv (q : P ≅ Q) : (P ≅ Q) ≃ (P ≅ P) where
  toFun p := residual p q
  invFun d := d ≪≫ q
  left_inv p := by
    apply Iso.ext
    simp [residual, Category.assoc]
  right_inv d := by
    apply Iso.ext
    simp [residual, Category.assoc]

theorem residualPasting (p p' : P ≅ Q) (q q' : Q ≅ R) :
    residual (p ≪≫ q) (p' ≪≫ q') =
      (p ≪≫ residual q q' ≪≫ p.symm) ≪≫ residual p p' := by
  apply Iso.ext
  simp [residual, Category.assoc]

theorem residualCoordinates (a : P ≅ M) (b : Q ≅ M) (a' : P ≅ N) (b' : Q ≅ N) :
    residual (through a b) (through a' b') =
      a ≪≫ transition b b' ≪≫ (transition a a').symm ≪≫ a.symm := by
  apply Iso.ext
  simp [residual, through, transition, Category.assoc]

variable {ι : Type w} {F : ι → C} (a : ∀ k, F k ≅ M) (b : ∀ k, F k ≅ N)

theorem commonTransitionIff (k₀ : ι) :
    (∀ k l, through (a k) (a l) = through (b k) (b l)) ↔
    ∃! t : M ≅ N, ∀ k, a k ≪≫ t = b k := by
  constructor
  · intro h
    refine ⟨transition (a k₀) (b k₀), ?_, ?_⟩
    · intro k
      exact (transportIff _ _ _).mpr ((throughIff _ _ _ _).mp (h k₀ k))
    · intro t ht
      exact (transportIff _ _ _).mp (ht k₀)
  · rintro ⟨t, ht, _⟩ k l
    exact (throughIff _ _ _ _).mpr (((transportIff _ _ _).mp (ht k)).symm.trans
      ((transportIff _ _ _).mp (ht l)))

theorem anchorTest (k₀ : ι) :
    (∀ k l, through (a k) (a l) = through (b k) (b l)) ↔
    ∀ k, through (a k₀) (a k) = through (b k₀) (b k) := by
  refine ⟨fun h => h k₀, ?_⟩
  intro h k l
  exact (throughIff _ _ _ _).mpr (((throughIff _ _ _ _).mp (h k)).symm.trans
    ((throughIff _ _ _ _).mp (h l)))

theorem emptyTransitionIff [IsEmpty ι] :
    (∃! t : M ≅ N, ∀ k, a k ≪≫ t = b k) ↔ ∃! _t : M ≅ N, True := by
  constructor
  · rintro ⟨t, _, ht⟩
    exact ⟨t, trivial, fun s _ => ht s (fun k => isEmptyElim k)⟩
  · rintro ⟨t, _, ht⟩
    exact ⟨t, fun k => isEmptyElim k, fun s _ => ht s trivial⟩
end Abstract

section Charts
variable {i : C ≌ X} {j : D ≌ Y} {i' : C ≌ Z} {j' : D ≌ A}
  {f : X ⥤ Y} {g : Z ⥤ A} {F G H J : C ⥤ D}
  (a : OverChart i j F f) (b : OverChart i j G f)
  (a' : OverChart i' j' F g) (b' : OverChart i' j' G g)

def chartTransition (a : OverChart i j F f) (a' : OverChart i' j' F g) :
    ((i.functor ⋙ f) ⋙ j.inverse) ≅ ((i'.functor ⋙ g) ⋙ j'.inverse) :=
  transition (normalizedRoute a) (normalizedRoute a')

theorem chartIndependence :
    compareRoutes a b = compareRoutes a' b' ↔
      chartTransition a a' = chartTransition b b' :=
  throughIff (normalizedRoute a) (normalizedRoute b) (normalizedRoute a') (normalizedRoute b')

theorem chartObstruction :
    residual (compareRoutes a b) (compareRoutes a' b') = Iso.refl F ↔
      chartTransition a a' = chartTransition b b' :=
  (residualIff _ _).trans (chartIndependence a b a' b')

theorem mixedPasting (c' : OverChart i' j' H g) :
    compareRoutes a b ≪≫ compareRoutes b' c' = compareRoutes a' c' ↔
      chartTransition a a' = chartTransition b b' := by
  rw [← chartIndependence a b a' b', ← comparisonTrans a' b' c']
  constructor
  · intro h
    have k := congrArg (fun p : F ≅ H => p ≪≫ (compareRoutes b' c').symm) h
    apply Iso.ext
    simpa [Category.assoc] using congrArg Iso.hom k
  · intro h
    rw [h]

theorem fourRoutes (c : OverChart i j H f) (d : OverChart i j J f) :
    (compareRoutes a b ≪≫ compareRoutes b c) ≪≫ compareRoutes c d =
      compareRoutes a b ≪≫ (compareRoutes b c ≪≫ compareRoutes c d) ∧
    compareRoutes a b ≪≫ (compareRoutes b c ≪≫ compareRoutes c d) = compareRoutes a d ∧
    compareRoutes a b ≪≫ compareRoutes b a = Iso.refl F := by
  simp only [comparisonTrans, comparisonIdentity, and_self]

variable {ι : Type w} {L : ι → C ⥤ D}

theorem chartFamilyIff (k₀ : ι) (x : ∀ k, OverChart i j (L k) f)
    (y : ∀ k, OverChart i' j' (L k) g) :
    (∀ k l, compareRoutes (x k) (x l) = compareRoutes (y k) (y l)) ↔
    ∃! t : ((i.functor ⋙ f) ⋙ j.inverse) ≅ ((i'.functor ⋙ g) ⋙ j'.inverse),
      ∀ k, normalizedRoute (x k) ≪≫ t = normalizedRoute (y k) :=
  commonTransitionIff (F := L) (fun k => normalizedRoute (x k))
    (fun k => normalizedRoute (y k)) k₀

end Charts

variable (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities]
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

/- Predicate agreement does not constrain the residual: every source
automorphism occurs over the same action on all three predicate operations. -/
omit [W.ContainsIdentities] [V.ContainsIdentities] in
theorem invisibleResidual {F G : LocalizedContext W ⥤ LocalizedContext V} (e : F ≅ G)
    (d : F ≅ F) :
    ∃! p : F ≅ G, residual p e = d ∧
      pullFamily W V hi hj F = pullFamily W V hi hj G ∧
      ∀ P : SaturatedFamily W hi,
        existsFamily W V hi hj F P = existsFamily W V hi hj G P ∧
        forallFamily W V hi hj F P = forallFamily W V hi hj G P := by
  let r := residualEquiv e
  exact ⟨r.symm d, ⟨r.apply_symm_apply d, actionOfCell W V hi hj (r.symm d)⟩,
    fun p h => r.injective (h.1.trans (r.apply_symm_apply d).symm)⟩

theorem localizedProjectionBC (L : LocalizedContext W ⥤ LocalizedContext U)
    (G : LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (e : G ≅ changeParameter W V U L) (d : G ≅ G) :
    (∃! p : G ≅ changeParameter W V U L, residual p e = d) ∧
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      G W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      G W U hi hk (leftProjection W V) (leftProjection U V) L := by
  let r := residualEquiv e
  exact ⟨⟨r.symm d, r.apply_symm_apply d,
    fun p h => r.injective (h.trans (r.apply_symm_apply d).symm)⟩,
    (coherentDoctrine W V U W hi hj hk).baseChange L G (r.symm d)⟩

end
#print axioms through
#print axioms transition
#print axioms transitionCocycle
#print axioms transportIff
#print axioms throughIff
#print axioms residual
#print axioms residualIff
#print axioms residualEquiv
#print axioms residualPasting
#print axioms residualCoordinates
#print axioms commonTransitionIff
#print axioms anchorTest
#print axioms emptyTransitionIff
#print axioms chartTransition
#print axioms chartIndependence
#print axioms chartObstruction
#print axioms mixedPasting
#print axioms fourRoutes
#print axioms chartFamilyIff
#print axioms invisibleResidual
#print axioms localizedProjectionBC
end KUOS.Architecture.DependentOriginationEtaV78
