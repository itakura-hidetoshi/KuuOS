import KUOS.Architecture.DependentOriginationEtaV65

/-! Cat tensors, separating representables and recovery of the generated topology.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV66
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
open KUOS.Architecture.DependentOriginationEtaV5
section Weights
variable {I : Type u} [Category.{u} I]
  (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) Cat.{u,u})
  (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})

def packageHom (X Y : Cat.{u,u}) : CategoryTheory.Equivalence (X ⥤ Y) (X ⟶ Y) where
  functor := { obj := fun f => f.toCatHom
               map := fun m => m.toCatHom₂
               map_id := by intros; rfl
               map_comp := by intros; rfl }
  inverse := { obj := fun f => f.toFunctor
               map := fun m => m.toNatTrans
               map_id := by intros; rfl
               map_comp := by intros; rfl }
  unitIso := Iso.refl _
  counitIso := Iso.refl _
  functor_unitIso_comp := by intros; simp

def packageLegs (Y : Cat.{u,u}) : homDiagram F Y ⟶ targetLegs F Y where
  app a := (packageHom (F.obj ⟨op a.as⟩) Y).functor.toCatHom
  naturality _ := Iso.refl _
  naturality_naturality {a b f g} e := by
    obtain rfl := LocallyDiscrete.eq_of_hom e
    rw [show e = 𝟙 f from Subsingleton.elim _ _, (homDiagram F Y).map₂_id,
      (targetLegs F Y).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let k := (F.mapId ⟨op a.as⟩).hom.toNatTrans.app y
    change 𝟙 _ ≫ (T.map k ≫ 𝟙 _) = T.map k ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let k := (F.mapComp (homOp g) (homOp f)).hom.toNatTrans.app y
    change 𝟙 _ ≫ (T.map k ≫ 𝟙 _) = T.map k ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]

def packagedCone := universalCone P F ≫ packageLegs F (tensor P F)

def packagedComparison (Y : Cat.{u,u}) :
    coneTest F P (tensor P F) (packagedCone F P) Y ≅
      (packageHom (tensor P F) Y).inverse ⋙ restrictFunctor P F Y ⋙
        Bicategory.postcomp P (packageLegs F Y) := by
  refine NatIso.ofComponents (fun T => ?_) ?_
  · refine Pseudofunctor.StrongTrans.isoMk (fun _ => Iso.refl _) ?_
    intro a b f
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    dsimp [coneTest, packagedCone, targetAction, packageLegs, packageHom, restrictFunctor,
      postDiagram, probeRestriction]
    simp
    exact (Category.comp_id _).symm
  · intro T U m
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let z := (((universalCone P F).app a).toFunctor.obj p).obj y
    change m.toNatTrans.app z ≫ 𝟙 _ = 𝟙 _ ≫ m.toNatTrans.app z
    simp only [Category.comp_id, Category.id_comp]

theorem catWeights : HasWeights F := by
  intro A
  refine ⟨tensor A F, packagedCone F A, ?_⟩
  intro Y
  apply (CategoryTheory.Functor.isEquivalence_iff_of_iso (packagedComparison F A Y)).mpr
  let e := promote (packageLegs F Y)
    (fun a => (packageHom (F.obj ⟨op a.as⟩) Y).isEquivalence_functor)
  exact (((packageHom (tensor A F) Y).symm.trans (weightEquivalence A F Y)).trans
    (densityPost A e).symm).isEquivalence_functor
end Weights

section Separation
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J K : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

def detector (x : C) : RawHigherContextualSystem.{u,u,u,u} (Context := C) :=
  restrictHigherLocalizedSystem W (KUOS.Architecture.DependentOriginationEtaV4.rep (W.Q.obj x))

theorem detected (x : C) : Nonempty ((detector W x).obj ⟨x⟩) :=
  ⟨Discrete.mk (𝟙 (W.Q.obj x))⟩

theorem detectorLift (x : C) : weightedLift W (detector W x) := by
  let F := KUOS.Architecture.DependentOriginationEtaV4.rep (W.Q.obj x)
  exact ⟨⟨F, 𝟙 _, fun y => show (𝟭 (F.obj ⟨op (op (W.Q.obj y))⟩)).IsEquivalence by
    infer_instance⟩, catWeights F⟩

theorem detectorIff (x : C) :
    rawAdmissible W J (detector W x) ↔ (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x) := by
  constructor
  · intro r hx
    exact ((boundaryEmpty W J _).mp r.1 x hx).false (detected W x).some
  · intro hx
    refine ⟨(boundaryEmpty W J _).mpr ?_, detectorLift W x⟩
    intro y hy
    change IsEmpty (Discrete (W.Q.obj x ⟶ W.Q.obj y))
    exact ⟨fun f => hx (by simpa only [Sieve.pullback_bot] using J.pullback_stable f.as hy)⟩

include hi in
theorem boundaryOrder : K ≤ J ↔
    ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ K (W.Q.obj x) →
      (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) := by
  refine ⟨fun h x hx => h _ hx, fun h => (emptyOrder K hi J).mpr ?_⟩
  intro z
  obtain ⟨x, hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
  have e : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
  subst z
  exact h x

include hi in
theorem separation (h : ¬ K ≤ J) :
    ∃ x : C, rawAdmissible W J (detector W x) ∧
      (⊥ : Sieve (W.Q.obj x)) ∈ K (W.Q.obj x) ∧
      (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x) ∧ Nonempty ((detector W x).obj ⟨x⟩) := by
  classical
  rw [boundaryOrder W J K hi] at h
  simp only [not_forall] at h
  obtain ⟨x, k, j⟩ := h
  exact ⟨x, (detectorIff W J x).mpr j, k, j, detected W x⟩

include hi in
theorem transferOrder : allBoundaries W J K ↔ K ≤ J := by
  constructor
  · intro t
    by_contra h
    obtain ⟨x, r, k, j, p⟩ := separation W J K hi h
    exact (globalObstruction W J K).mpr ⟨detector W x, r, x, k, j, p⟩ t
  · intro h S _ x k j
    exact (j (h _ k)).elim

include hi in
theorem strictSeparation (h : J < K) :
    ∃ S : RawHigherContextualSystem.{u,u,u,u} (Context := C), rawAdmissible W J S ∧
      ∃ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ K (W.Q.obj x) ∧
        (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x) ∧ Nonempty (S.obj ⟨x⟩) :=
  (globalObstruction W J K).mp (fun t => h.not_ge ((transferOrder W J K hi).mp t))

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext W))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)
  (h : A.generatedTopology ≤ B.generatedTopology)

theorem recoverTopology :
    LocalAndEssential (toCoarse W J K hi A B ma mb h) ↔ J = K := by
  rw [refinementUniversal, transferOrder W J K hi]
  exact ⟨fun k => le_antisymm ((refinementIff J K hi A B ma mb).mp h) k,
    fun e => e.ge⟩

end Separation
end
#print axioms packageHom
#print axioms packageLegs
#print axioms packagedCone
#print axioms packagedComparison
#print axioms catWeights
#print axioms detector
#print axioms detected
#print axioms detectorLift
#print axioms detectorIff
#print axioms boundaryOrder
#print axioms separation
#print axioms transferOrder
#print axioms strictSeparation
#print axioms recoverTopology
end KUOS.Architecture.DependentOriginationEtaV66
