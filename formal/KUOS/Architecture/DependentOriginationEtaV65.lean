import KUOS.Architecture.DependentOriginationEtaV64

/-! Refinement, relative stackification and exact obstructions to transporting cocontinuous extensions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV65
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

section Sub
variable {M : Type u} [Bicategory.{t,v} M] (P Q : M → Prop) (h : ∀ x, P x → Q x)

def includeFull : Pseudofunctor (InducedBicategory _ (fun x : Subtype P => x.val)) (InducedBicategory _ (fun x : Subtype Q => x.val)) where
  obj X := ⟨X.val, h X.val X.property⟩
  map f := InducedBicategory.mkHom f.hom
  map₂ m := ⟨m.hom⟩
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    erw [Category.comp_id]
    all_goals rfl
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    erw [Category.comp_id]
    all_goals rfl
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

theorem includeLocal (X Y : (InducedBicategory _ (fun x : Subtype P => x.val))) :
    ((includeFull P Q h).mapFunctor X Y).IsEquivalence := by
  let A := (includeFull P Q h).mapFunctor X Y
  let B := forgetHom Q ((includeFull P Q h).obj X) ((includeFull P Q h).obj Y)
  letI := B.isEquivalence_functor
  letI : (A ⋙ B.functor).IsEquivalence := (forgetHom P X Y).isEquivalence_functor
  exact Functor.isEquivalence_of_comp_right A B.functor

theorem includeCriterionIff
    (closed : ∀ x y, Bicategory.Equivalence x y → P x → P y) :
    LocalAndEssential (includeFull P Q h) ↔ ∀ x, Q x → P x := by
  constructor
  · intro k x hx
    obtain ⟨Y, ⟨e⟩⟩ := k.2 ⟨x, hx⟩
    exact closed Y.val x (carry (InducedBicategory.forget (F := fun x : Subtype Q => x.val)).toPseudofunctor e) Y.property
  · intro k
    refine ⟨includeLocal P Q h, ?_⟩
    intro Z
    refine ⟨⟨Z.val, k Z.val Z.property⟩, ?_⟩
    exact ⟨Bicategory.Equivalence.mkOfAdjointifyCounit (f := 𝟙 Z) (g := 𝟙 Z)
      (λ_ (𝟙 Z)).symm (λ_ (𝟙 Z))⟩
end Sub

section Sites
variable {L : Type u} [Category.{u} L] (J K : GrothendieckTopology L)
  (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f) (h : J ≤ K)

/- The reflected empty system detects every missing empty cover. -/
include hi in
theorem stackOrderIff :
    J ≤ K ↔ ∀ F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u}, F.IsStack K → F.IsStack J := by
  constructor
  · intro j F k
    exact (groupoidStackTest F J hi).mpr fun x hx =>
      (groupoidStackTest F K hi).mp k x (j x hx)
  · intro k
    rw [emptyOrder J hi K]
    intro x hx
    by_contra n
    let F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} := emptySystem L
    have q := k (reflectSystem K F) (stackResult K F hi)
    obtain ⟨e⟩ := (groupoidStackTest _ J hi).mp q x hx
    let z := e.inverse.obj (Discrete.mk ())
    exact (z ⟨n⟩).as.down.elim

include hi in
theorem stackExtra (F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u}) (hf : F.IsStack J) :
    F.IsStack K ↔ ∀ x : L, (⊥ : Sieve x) ∈ K x → (⊥ : Sieve x) ∉ J x →
      Nonempty (F.obj ⟨op x⟩ ≌ Discrete Unit) := by
  rw [groupoidStackTest F K hi]
  refine ⟨fun k x hx _ => k x hx, ?_⟩
  intro k x hx
  by_cases j : (⊥ : Sieve x) ∈ J x
  · exact (groupoidStackTest F J hi).mp hf x j
  · exact k x hx j

def stackInclusion := includeFull (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack K)
  (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) ((stackOrderIff J K hi).mp h)

def relativeReflector := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflector.{u,u,u,u} K hi)

def relativeHom (X : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val))) (Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack K) => x.val))) :
    ((relativeReflector J K hi).obj X ⟶ Y) ≌ (X ⟶ (stackInclusion J K hi h).obj Y) :=
  (homAdjunction K X.val hi Y).trans
    (forgetHom (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J)
      X ((stackInclusion J K hi h).obj Y)).symm

theorem stackInclusionIff : LocalAndEssential (stackInclusion J K hi h) ↔ J = K := by
  unfold stackInclusion
  rw [includeCriterionIff]
  · rw [← stackOrderIff K J hi]
    exact ⟨fun k => le_antisymm h k, fun e => le_of_eq e.symm⟩
  · intro X Y e hx
    exact stackOfEquivalence K Y X
      (Bicategory.Equivalence.mkOfAdjointifyCounit (f := e.inv) (g := e.hom)
        e.counit.symm e.unit.symm) hx

variable (A : RefinementAtlas.{u,u,w} L) (B : RefinementAtlas.{u,u,v} L)
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)

include hi ma mb in
theorem refinementIff : A.generatedTopology ≤ B.generatedTopology ↔ J ≤ K := by
  rw [(matchesGenerated J hi A).mp ma, (matchesGenerated K hi B).mp mb]
  exact (siteOrder hi).map_rel_iff'

include hi ma mb in
theorem atlasOrderIff : A.generatedTopology ≤ B.generatedTopology ↔
    ∀ F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u}, F.IsStack K → F.IsStack J :=
  (refinementIff J K hi A B ma mb).trans (stackOrderIff J K hi)
end Sites

section Boundary
/-- Testing all targets is equivalent to testing that the source has no objects. -/
theorem emptyHomIff (D : Cat.{u,u}) :
    (∀ Y : Cat.{u,u}, Nonempty ((D ⟶ Y) ≌ Discrete Unit)) ↔ IsEmpty D := by
  constructor
  · intro h
    let Y : Cat.{u,u} := Cat.of (Discrete (ULift.{u} Empty))
    obtain ⟨e⟩ := h Y
    let f : D ⟶ Y := e.inverse.obj (Discrete.mk ())
    exact ⟨fun x => (f.toFunctor.obj x).as.down.elim⟩
  · intro h Y
    let z : D ⟶ Y := (show D ⥤ Y from
      { obj := fun x => (h.false x).elim
        map := fun {x} _ => (h.false x).elim
        map_id := fun x => (h.false x).elim
        map_comp := by intros x; exact (h.false x).elim }).toCatHom
    have uniq {f g : D ⟶ Y} (p q : f ⟶ g) : p = q := by
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext x
      exact (h.false x).elim
    let arr (f g : D ⟶ Y) : f ⟶ g := NatTrans.toCatHom₂
      { app := fun x => (h.false x).elim
        naturality := by intro x; exact (h.false x).elim }
    refine ⟨CategoryTheory.Equivalence.mk ((Functor.const (D ⟶ Y)).obj (Discrete.mk ()))
      ((Functor.const (Discrete Unit)).obj z) ?_ ?_⟩
    · exact NatIso.ofComponents (fun f =>
        { hom := arr f z
          inv := arr z f
          hom_inv_id := uniq _ _
          inv_hom_id := uniq _ _ }) (by intros; apply uniq)
    · exact NatIso.ofComponents (fun _ => Discrete.eqToIso (Subsingleton.elim _ _))
        (by intros; apply Subsingleton.elim)
end Boundary

section Extensions
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J K : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

theorem boundaryEmpty :
    rawBoundary W J R ↔ ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) →
      IsEmpty (R.obj ⟨x⟩) := by
  exact ⟨fun h x hx => (emptyHomIff _).mp (fun Y => h Y x hx),
    fun h Y x hx => (emptyHomIff _).mpr (h x hx) Y⟩

/-- Only covers new to K can destroy admissibility of a J-admissible system. -/
def newBoundary : Prop :=
  ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ K (W.Q.obj x) →
    (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x) → IsEmpty (R.obj ⟨x⟩)

theorem extraIff (r : rawAdmissible W J R) :
    rawAdmissible W K R ↔ newBoundary W J K R := by
  refine ⟨fun s x hx _ => (boundaryEmpty W K R).mp s.1 x hx, fun k => ⟨?_, r.2⟩⟩
  apply (boundaryEmpty W K R).mpr
  intro x hx
  by_cases j : (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x)
  · exact (boundaryEmpty W J R).mp r.1 x j
  · exact k x hx j

theorem weakenRaw (h : J ≤ K) (r : rawAdmissible W K R) : rawAdmissible W J R :=
  ⟨fun Y x hx => r.1 Y x (h _ hx), r.2⟩

def rawInclusion (h : J ≤ K) :=
  includeFull (rawAdmissible W K) (rawAdmissible W J) (fun S => weakenRaw W J K S h)

def allBoundaries : Prop :=
  ∀ S : RawHigherContextualSystem.{u,u,u,u} (Context := C), rawAdmissible W J S → newBoundary W J K S

theorem rawInclusionIff (h : J ≤ K) :
    LocalAndEssential (rawInclusion W J K h) ↔ allBoundaries W J K := by
  unfold rawInclusion
  rw [includeCriterionIff _ _ _ (rawMove W K)]
  exact ⟨fun k S s => (extraIff W J K S s).mp (k S s),
    fun k S s => (extraIff W J K S s).mpr (k S s)⟩

theorem globalObstruction :
    ¬ allBoundaries W J K ↔
      ∃ S : RawHigherContextualSystem.{u,u,u,u} (Context := C), rawAdmissible W J S ∧
        ∃ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ K (W.Q.obj x) ∧
          (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x) ∧ Nonempty (S.obj ⟨x⟩) := by
  classical
  unfold allBoundaries newBoundary
  simp only [not_forall, not_isEmpty_iff]
  constructor
  · rintro ⟨S, s, x, k, j, q⟩
    exact ⟨S, s, x, k, j, q⟩
  · rintro ⟨S, s, x, k, j, q⟩
    exact ⟨S, s, x, k, j, q⟩

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext W))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)

def realizes : Prop :=
  ∃ X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack A.generatedTopology) => x.val)) Cat.{u,u}, NativeCocont X ∧
    Nonempty (Bicategory.Equivalence ((atlasEta W J hi A ma).comp X) R)

theorem realizesIff : realizes W J hi R A ma ↔ rawAdmissible W J R := by
  constructor
  · rintro ⟨X, hX, ⟨e⟩⟩
    exact rawMove W J _ R e ((atlasRes W J hi A ma).obj ⟨X, hX⟩).property
  · intro h
    obtain ⟨X, ⟨e⟩⟩ := (atlasUniversal W J hi A ma).1.2 ⟨R, h⟩
    exact ⟨X.val, X.property, ⟨carry (InducedBicategory.forget (F := fun x : Subtype (rawAdmissible W J) => x.val)).toPseudofunctor e⟩⟩

theorem extensionTransferIff (r : realizes W J hi R A ma) :
    realizes W K hi R B mb ↔ newBoundary W J K R :=
  (realizesIff W K hi R B mb).trans (extraIff W J K R ((realizesIff W J hi R A ma).mp r))

theorem allTransferIff :
    (∀ S : RawHigherContextualSystem.{u,u,u,u} (Context := C), realizes W J hi S A ma → realizes W K hi S B mb) ↔
      allBoundaries W J K := by
  constructor
  · intro k S s
    have r := (realizesIff W J hi S A ma).mpr s
    exact (extensionTransferIff W J K hi S A B ma mb r).mp (k S r)
  · intro k S r
    exact (extensionTransferIff W J K hi S A B ma mb r).mpr
      (k S ((realizesIff W J hi S A ma).mp r))

theorem reverseExtension (h : A.generatedTopology ≤ B.generatedTopology)
    (r : realizes W K hi R B mb) : realizes W J hi R A ma :=
  (realizesIff W J hi R A ma).mpr
    (weakenRaw W J K R ((refinementIff J K hi A B ma mb).mp h)
      ((realizesIff W K hi R B mb).mp r))

variable (h : A.generatedTopology ≤ B.generatedTopology)

def fineRestriction := (atlasRes W K hi B mb).comp
  (rawInclusion W J K ((refinementIff J K hi A B ma mb).mp h))

theorem fineCriterionIff :
    LocalAndEssential (fineRestriction W J K hi A B ma mb h) ↔ allBoundaries W J K := by
  constructor
  · intro k S s
    obtain ⟨X, ⟨e⟩⟩ := k.2 ⟨S, s⟩
    exact (extraIff W J K S s).mp (rawMove W K _ S
      (carry (InducedBicategory.forget (F := fun x : Subtype (rawAdmissible W J) => x.val)).toPseudofunctor e)
      ((atlasRes W K hi B mb).obj X).property)
  · intro k
    exact compositeCriterion _ _ (atlasUniversal W K hi B mb).1
      ((rawInclusionIff W J K ((refinementIff J K hi A B ma mb).mp h)).mpr k)

def fineWhitehead (k : allBoundaries W J K) :=
  whiteheadOfCriterion (fineRestriction W J K hi A B ma mb h)
    ((fineCriterionIff W J K hi A B ma mb h).mpr k)

def fineCoherent (k : allBoundaries W J K) :=
  coherent (fineWhitehead W J K hi A B ma mb h k)

def toCoarse := (fineRestriction W J K hi A B ma mb h).comp (atlasReverse W J hi A ma)

def refinementSquare : Bicategory.Equivalence
    ((toCoarse W J K hi A B ma mb h).comp (atlasRes W J hi A ma))
    (fineRestriction W J K hi A B ma mb h) :=
  comparisonSquare _ _ _ (counitEquivalence
    (presentedWhitehead W J hi A.generatedTopology ((matchesGenerated J hi A).mp ma)))

theorem refinementUniversal :
    LocalAndEssential (toCoarse W J K hi A B ma mb h) ↔ allBoundaries W J K := by
  constructor
  · intro k S s
    have f := compositeCriterion _ _ k (atlasUniversal W J hi A ma).1
    obtain ⟨X, ⟨e⟩⟩ := f.2 ⟨S, s⟩
    let z := atObject (refinementSquare W J K hi A B ma mb h) X
    let back := Bicategory.Equivalence.mkOfAdjointifyCounit
      (f := z.inv) (g := z.hom) z.counit.symm z.unit.symm
    exact (extraIff W J K S s).mp (rawMove W K _ S
      (carry (InducedBicategory.forget (F := fun x : Subtype (rawAdmissible W J) => x.val)).toPseudofunctor (chain back e))
      ((atlasRes W K hi B mb).obj X).property)
  · intro k
    exact compositeCriterion _ _ ((fineCriterionIff W J K hi A B ma mb h).mpr k)
      (atlasUniversal W J hi A ma).2.1

end Extensions

end
#print axioms includeFull
#print axioms includeLocal
#print axioms includeCriterionIff
#print axioms stackOrderIff
#print axioms stackExtra
#print axioms stackInclusion
#print axioms relativeReflector
#print axioms relativeHom
#print axioms stackInclusionIff
#print axioms refinementIff
#print axioms atlasOrderIff
#print axioms emptyHomIff
#print axioms boundaryEmpty
#print axioms newBoundary
#print axioms extraIff
#print axioms weakenRaw
#print axioms rawInclusion
#print axioms allBoundaries
#print axioms rawInclusionIff
#print axioms globalObstruction
#print axioms realizes
#print axioms realizesIff
#print axioms extensionTransferIff
#print axioms allTransferIff
#print axioms reverseExtension
#print axioms fineRestriction
#print axioms fineCriterionIff
#print axioms fineWhitehead
#print axioms fineCoherent
#print axioms toCoarse
#print axioms refinementSquare
#print axioms refinementUniversal
end KUOS.Architecture.DependentOriginationEtaV65
