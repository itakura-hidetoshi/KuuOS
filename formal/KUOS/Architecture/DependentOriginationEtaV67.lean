import KUOS.Architecture.DependentOriginationEtaV66

/-! Reconstruction from evaluated systems and naturality along functors of groupoid sites.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV67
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

section Profiles
variable {L M N : Type u} [Category.{u} L] [Category.{u} M] [Category.{u} N]

/-- A predicate stable under precomposition specifies the extra covers. -/
def fromProfile (p : L → Prop) (stable : ∀ {x y : L}, (x ⟶ y) → p y → p x) :
    GrothendieckTopology L where
  sieves x := {R | R = ⊤ ∨ p x}
  top_mem' _ := Or.inl rfl
  pullback_stable' := by
    intro X Z R g h
    rcases h with rfl | q
    · exact Or.inl Sieve.pullback_top
    · exact Or.inr (stable g q)
  transitive' := by
    intro X R hr T h
    rcases hr with rfl | q
    · have a := h (Y := X) (f := 𝟙 X) (by trivial)
      rw [Sieve.pullback_id] at a
      exact a
    · exact Or.inr q

theorem profileEmpty (p : L → Prop) (stable : ∀ {x y : L}, (x ⟶ y) → p y → p x)
    (x : L) : (⊥ : Sieve x) ∈ fromProfile p stable x ↔ p x :=
  ⟨fun h => Or.resolve_left h bot_ne_top, Or.inr⟩

/-- Restrict the empty-cover profile. Identity holds on groupoid sites. -/
def alongProfile (F : L ⥤ M) (J : GrothendieckTopology M) : GrothendieckTopology L :=
  fromProfile (fun x => (⊥ : Sieve (F.obj x)) ∈ J (F.obj x)) (by
    intro x y f h
    simpa only [Sieve.pullback_bot] using J.pullback_stable (F.map f) h)

theorem alongEmpty (F : L ⥤ M) (J : GrothendieckTopology M) (x : L) :
    (⊥ : Sieve x) ∈ alongProfile F J x ↔ (⊥ : Sieve (F.obj x)) ∈ J (F.obj x) :=
  profileEmpty (fun t => (⊥ : Sieve (F.obj t)) ∈ J (F.obj t)) (by
    intro a b f h
    simpa only [Sieve.pullback_bot] using J.pullback_stable (F.map f) h) x

variable (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f)

include hi in
theorem profileExt (J K : GrothendieckTopology L)
    (h : ∀ x : L, (⊥ : Sieve x) ∈ J x ↔ (⊥ : Sieve x) ∈ K x) : J = K :=
  le_antisymm ((emptyOrder J hi K).mpr (fun x => (h x).mp))
    ((emptyOrder K hi J).mpr (fun x => (h x).mpr))

include hi in
theorem alongIdentity (J : GrothendieckTopology L) : alongProfile (𝟭 L) J = J :=
  profileExt hi _ _ (alongEmpty (𝟭 L) J)

include hi in
theorem alongComposition (F : L ⥤ M) (G : M ⥤ N) (J : GrothendieckTopology N) :
    alongProfile (F ⋙ G) J = alongProfile F (alongProfile G J) := by
  apply profileExt hi
  intro x
  rw [alongEmpty, alongEmpty, alongEmpty]
  rfl

include hi in
theorem alongIso {F G : L ⥤ M} (e : F ≅ G) (J : GrothendieckTopology M) :
    alongProfile F J = alongProfile G J := by
  apply profileExt hi
  intro x
  rw [alongEmpty, alongEmpty]
  constructor
  · intro h
    simpa only [Sieve.pullback_bot] using J.pullback_stable (e.inv.app x) h
  · intro h
    simpa only [Sieve.pullback_bot] using J.pullback_stable (e.hom.app x) h

end Profiles

section Reconstruction
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J K : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (P T : RawHigherContextualSystem.{u,u,u,u} (Context := C) → Prop)

/-- The input is a family with its evaluations, with no topology parameter. -/
def silentAt (z : LocalizedContext W) : Prop :=
  ∀ (x : C), (W.Q.obj x ⟶ z) → ∀ R, P R → IsEmpty (R.obj ⟨x⟩)

def reconstruct : GrothendieckTopology (LocalizedContext W) :=
  fromProfile (silentAt W P) (fun f h x g => h x (g ≫ f))

theorem reconstructedEmpty (z : LocalizedContext W) :
    (⊥ : Sieve z) ∈ reconstruct W P z ↔ silentAt W P z :=
  profileEmpty (silentAt W P) (fun f h x g => h x (g ≫ f)) z

theorem reconstructionAntitone (h : ∀ R, P R → T R) :
    reconstruct W T ≤ reconstruct W P := by
  intro z S hs
  exact Or.imp_right (fun q x f R r => q x f R (h R r))
    (show S = ⊤ ∨ silentAt W T z from hs)

include hi in
theorem boundaryAdjunction :
    J ≤ reconstruct W P ↔ ∀ R, P R → rawBoundary W J R := by
  rw [emptyOrder J hi]
  constructor
  · intro h R r
    apply (boundaryEmpty W J R).mpr
    intro x hx
    exact (reconstructedEmpty W P _).mp (h _ hx) x (𝟙 _) R r
  · intro h z hz
    apply (reconstructedEmpty W P z).mpr
    intro x f R r
    exact (boundaryEmpty W J R).mp (h R r) x
      (by simpa only [Sieve.pullback_bot] using J.pullback_stable f hz)

include hi in
theorem admissibleAdjunction (hw : ∀ R, P R → weightedLift W R) :
    J ≤ reconstruct W P ↔ ∀ R, P R → rawAdmissible W J R := by
  rw [boundaryAdjunction W J hi P]
  exact ⟨fun h R r => ⟨h R r, hw R r⟩, fun h R r => (h R r).1⟩

theorem evaluatedEmpty (x : C) :
    (∀ R, rawAdmissible W J R → IsEmpty (R.obj ⟨x⟩)) ↔
      (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) := by
  refine ⟨fun h => ?_, fun h R r => (boundaryEmpty W J R).mp r.1 x h⟩
  by_contra k
  exact (h _ ((detectorIff W J x).mpr k)).false (detected W x).some

include hi in
theorem reconstructAdmissible : reconstruct W (rawAdmissible W J) = J := by
  apply le_antisymm
  · apply (boundaryOrder W J _ hi).mpr
    intro x hx
    exact (evaluatedEmpty W J x).mp
      ((reconstructedEmpty W _ _).mp hx x (𝟙 _))
  · exact (boundaryAdjunction W J hi _).mpr (fun _ r => r.1)

include hi in
theorem admissibleOrder :
    (∀ R, rawAdmissible W J R → rawAdmissible W K R) ↔ K ≤ J := by
  have a := admissibleAdjunction W K hi (rawAdmissible W J) (fun _ r => r.2)
  rw [reconstructAdmissible W J hi] at a
  exact a.symm

include hi in
theorem reconstructDetectors :
    reconstruct W (fun R => ∃ x : C, rawAdmissible W J (detector W x) ∧ R = detector W x) = J := by
  apply le_antisymm
  · apply (boundaryOrder W J _ hi).mpr
    intro x hx
    by_contra k
    exact ((reconstructedEmpty W _ _).mp hx x (𝟙 _) (detector W x)
      ⟨x, (detectorIff W J x).mpr k, rfl⟩).false (detected W x).some
  · apply (boundaryAdjunction W J hi _).mpr
    rintro R ⟨x, h, rfl⟩
    exact h.1

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W)) (ma : matchesAtlas J A)

theorem reconstructExtensions :
    reconstruct W (fun R => realizes W J hi R A ma) = J := by
  have e : (fun R => realizes W J hi R A ma) = rawAdmissible W J :=
    funext fun R => propext (realizesIff W J hi R A ma)
  rw [e, reconstructAdmissible W J hi]

theorem reconstructGenerated :
    (liveAtlas (reconstruct W (fun R => realizes W J hi R A ma))).generatedTopology =
      A.generatedTopology := by
  rw [reconstructExtensions W J hi A ma]
  exact ((matchesGenerated J hi A).mp ma).symm

end Reconstruction

section Naturality
variable {C D : Type u} [Category.{u} C] [Category.{u} D]
  (W : MorphismProperty C) (V : MorphismProperty D)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (F : C ⥤ D) (G : LocalizedContext W ⥤ LocalizedContext V)
  (e : W.Q ⋙ G ≅ F ⋙ V.Q)

include hi e in
theorem evaluationCriterion :
    J = alongProfile G K ↔ ∀ x : C,
      (∀ R, rawAdmissible W J R → IsEmpty (R.obj ⟨x⟩)) ↔
      (∀ S, rawAdmissible V K S → IsEmpty (S.obj ⟨F.obj x⟩)) := by
  have step (x : C) : (⊥ : Sieve (W.Q.obj x)) ∈ alongProfile G K (W.Q.obj x) ↔
      (⊥ : Sieve (V.Q.obj (F.obj x))) ∈ K (V.Q.obj (F.obj x)) := by
    rw [alongEmpty]
    constructor
    · intro h
      simpa only [Sieve.pullback_bot] using K.pullback_stable (e.inv.app x) h
    · intro h
      simpa only [Sieve.pullback_bot] using K.pullback_stable (e.hom.app x) h
  simp only [evaluatedEmpty, ← step]
  constructor
  · intro h x
    rw [h]
  · intro h
    exact le_antisymm ((boundaryOrder W _ _ hi).mpr (fun x => (h x).mp))
      ((boundaryOrder W _ _ hi).mpr (fun x => (h x).mpr))

include hi hj e in
theorem reconstructionNatural :
    reconstruct W (rawAdmissible W J) = alongProfile G (reconstruct V (rawAdmissible V K)) ↔
      ∀ x : C, (∀ R, rawAdmissible W J R → IsEmpty (R.obj ⟨x⟩)) ↔
        (∀ S, rawAdmissible V K S → IsEmpty (S.obj ⟨F.obj x⟩)) := by
  rw [reconstructAdmissible W J hi, reconstructAdmissible V K hj]
  exact evaluationCriterion W V J K hi F G e

end Naturality
end
#print axioms fromProfile
#print axioms profileEmpty
#print axioms alongProfile
#print axioms alongEmpty
#print axioms profileExt
#print axioms alongIdentity
#print axioms alongComposition
#print axioms alongIso
#print axioms silentAt
#print axioms reconstruct
#print axioms reconstructedEmpty
#print axioms reconstructionAntitone
#print axioms boundaryAdjunction
#print axioms admissibleAdjunction
#print axioms evaluatedEmpty
#print axioms reconstructAdmissible
#print axioms admissibleOrder
#print axioms reconstructDetectors
#print axioms reconstructExtensions
#print axioms reconstructGenerated
#print axioms evaluationCriterion
#print axioms reconstructionNatural
end KUOS.Architecture.DependentOriginationEtaV67
