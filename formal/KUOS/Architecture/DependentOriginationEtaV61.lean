import KUOS.Architecture.DependentOriginationEtaV60

/-! Realizing arbitrary groupoid topologies by possibly empty identity charts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV61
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
universe u w
variable {L : Type u} [Category.{u} L] (J : GrothendieckTopology L)
  (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f)

/-- Use precisely the live indices of the reflector. -/
def liveAtlas : RefinementAtlas.{u,u,0} L where
  Index x := Live J (.mk (op x))
  chart x _ := x
  toChart _ _ := 𝟙 _

theorem emptyIndex (x : L) :
    (¬ Nonempty ((liveAtlas J).Index x)) ↔ (⊥ : Sieve x) ∈ J x := by
  constructor
  · intro h
    by_contra k
    exact h ⟨⟨k⟩⟩
  · rintro h ⟨i⟩
    exact i.down h

include hi in
theorem liveMatches : matchesAtlas J (liveAtlas J) := by
  rw [matchesIff J hi]
  intro x
  constructor
  · exact fun h => ⟨x, (emptyIndex J x).mpr h, ⟨𝟙 x⟩⟩
  · rintro ⟨y, hy, ⟨f⟩⟩
    letI := hi f
    simpa only [Sieve.pullback_bot] using
      J.pullback_stable (inv f) ((emptyIndex J y).mp hy)

include hi in
theorem sieveTest {x : L} (R : Sieve x) :
    R ∈ J x ↔ R = ⊤ ∨ (⊥ : Sieve x) ∈ J x := by
  by_cases ht : R = ⊤
  · exact iff_of_true (ht.symm ▸ J.top_mem x) (Or.inl ht)
  · have hb : R = ⊥ := by
      apply le_bot_iff.mp
      intro Y g hg
      letI := hi g
      exact (ht ((Sieve.generate_sieve R).symm.trans
        (Sieve.generate_of_contains_isSplitEpi (R := R.arrows) g hg))).elim
    rw [or_iff_right ht, hb]

include hi in
theorem emptyOrder (K : GrothendieckTopology L) :
    J ≤ K ↔ ∀ x : L, (⊥ : Sieve x) ∈ J x → (⊥ : Sieve x) ∈ K x := by
  refine ⟨fun h x hx => h x hx, ?_⟩
  intro h x R hr
  rw [sieveTest K hi]
  exact ((sieveTest J hi R).mp hr).imp_right (h x)

include hi in
theorem oppositeOrder (B D : GrothendieckTopology Lᵒᵖ) :
    B ≤ D ↔ ∀ x : L, (⊥ : Sieve (op x)) ∈ B (op x) →
      (⊥ : Sieve (op x)) ∈ D (op x) := by
  have io : ∀ {X Y : Lᵒᵖ} (g : X ⟶ Y), IsIso g := by
    intro X Y g
    letI := hi g.unop
    exact inferInstanceAs (IsIso g.unop.op)
  rw [emptyOrder B io D]
  exact ⟨fun h x => h (op x), fun h x => h (unop x)⟩

include hi in
theorem matchesGenerated (A : RefinementAtlas.{u,u,w} L) :
    matchesAtlas J A ↔ A.generatedTopology = (liveAtlas J).generatedTopology := by
  constructor
  · intro h
    apply le_antisymm
    · rw [oppositeOrder hi]
      exact fun x hx => (liveMatches J hi x).mp ((h x).mpr hx)
    · rw [oppositeOrder hi]
      exact fun x hx => (h x).mp ((liveMatches J hi x).mpr hx)
  · intro h
    unfold matchesAtlas
    rw [h]
    exact liveMatches J hi

/-- Read the opposite site's empty covers back on L. -/
def readSite (B : GrothendieckTopology Lᵒᵖ) : GrothendieckTopology L where
  sieves x := {R | R = ⊤ ∨ (⊥ : Sieve (op x)) ∈ B (op x)}
  top_mem' _ := Or.inl rfl
  pullback_stable' := by
    intro X Z R g h
    rcases h with rfl | p
    · exact Or.inl Sieve.pullback_top
    · letI := hi g
      exact Or.inr (by simpa only [Sieve.pullback_bot] using
        B.pullback_stable (inv g).op p)
  transitive' := by
    intro X R hr T h
    rcases hr with rfl | p
    · have a := h (Y := X) (f := 𝟙 X) (by trivial)
      rw [Sieve.pullback_id] at a
      exact a
    · exact Or.inr p

theorem readEmpty (B : GrothendieckTopology Lᵒᵖ) (x : L) :
    (⊥ : Sieve x) ∈ readSite hi B x ↔ (⊥ : Sieve (op x)) ∈ B (op x) :=
  ⟨fun h => Or.resolve_left h bot_ne_top, Or.inr⟩

theorem readGenerated : readSite hi (liveAtlas J).generatedTopology = J := by
  apply le_antisymm
  · rw [emptyOrder _ hi]
    exact fun x hx => (liveMatches J hi x).mpr ((readEmpty hi _ x).mp hx)
  · rw [emptyOrder _ hi]
    exact fun x hx => (readEmpty hi _ x).mpr ((liveMatches J hi x).mp hx)

theorem generateRead (B : GrothendieckTopology Lᵒᵖ) :
    (liveAtlas (readSite hi B)).generatedTopology = B := by
  apply le_antisymm
  · rw [oppositeOrder hi]
    exact fun x hx => (readEmpty hi B x).mp ((liveMatches _ hi x).mpr hx)
  · rw [oppositeOrder hi]
    exact fun x hx => (liveMatches _ hi x).mp ((readEmpty hi B x).mpr hx)

def siteOrder : GrothendieckTopology L ≃o GrothendieckTopology Lᵒᵖ where
  toFun K := (liveAtlas K).generatedTopology
  invFun := readSite hi
  left_inv K := readGenerated K hi
  right_inv := generateRead hi
  map_rel_iff' := by
    intro B D
    change (liveAtlas B).generatedTopology ≤ (liveAtlas D).generatedTopology ↔ B ≤ D
    rw [oppositeOrder hi, emptyOrder B hi D]
    exact ⟨fun h x hx => (liveMatches D hi x).mpr (h x ((liveMatches B hi x).mp hx)),
      fun h x hx => (liveMatches D hi x).mp (h x ((liveMatches B hi x).mpr hx))⟩

theorem stackRoundtrip {K : Type u} [Category.{u} K] {M : Type u} [Category.{u} M]
    (D : K ⥤ M) (E : M ⥤ K) (h : D ⋙ E = 𝟭 K)
    (F : Pseudofunctor (LocallyDiscrete K) Cat.{u,u}) :
    D.toPseudofunctor.comp (E.toPseudofunctor.comp F) = F := by
  have liftId : (𝟭 K).toPseudofunctor = Pseudofunctor.id (LocallyDiscrete K) := by
    apply KUOS.Architecture.DependentOriginationEtaV5.discretePseudoEq
    rfl
  rw [← pseudoAssocEq, ordinaryCompEq, h, liftId]
  apply pseudoDataEq
  · rfl
  · apply heq_of_eq
    funext x
    apply Iso.ext
    change F.map₂ (𝟙 (𝟙 x)) ≫ (F.mapId x).hom = _
    rw [F.map₂_id, Category.id_comp]
  · apply heq_of_eq
    funext x y z f g
    apply Iso.ext
    change F.map₂ (𝟙 (f ≫ g)) ≫ (F.mapComp f g).hom = _
    rw [F.map₂_id, Category.id_comp]

/-- The object comparison includes the full pseudofunctor constraints. -/
def stackObjects :
    {F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} // F.IsStack J} ≃
    {G : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} //
      G.IsStack (liveAtlas J).generatedTopology} where
  toFun F := ⟨_, (forwardStack J hi _ (liveMatches J hi) F.val).mpr F.property⟩
  invFun G := ⟨_, (reverseStack J hi _ (liveMatches J hi) G.val).mp G.property⟩
  left_inv F := by
    apply Subtype.ext
    refine stackRoundtrip (reverseFunctor hi).op (undoDoubleOpposite ⋙ reverseFunctor hi) ?_ F.val
    refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
    intro a b f
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    letI := hi f.unop
    exact congrArg (fun k : b.unop ⟶ a.unop => k.op)
      (show inv (inv f.unop) = f.unop from IsIso.inv_inv)
  right_inv G := by
    apply Subtype.ext
    refine stackRoundtrip (undoDoubleOpposite ⋙ reverseFunctor hi) (reverseFunctor hi).op ?_ G.val
    refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
    intro a b f
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    letI := hi f.unop.unop
    exact congrArg (fun k : a.unop.unop ⟶ b.unop.unop => k.op.op)
      (show inv (inv f.unop.unop) = f.unop.unop from IsIso.inv_inv)

open KUOS.Architecture.DependentOriginationEtaV60
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (T : GrothendieckTopology (LocalizedContext W))
  (hL : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

theorem realizedUniversal :
    matchesAtlas T (liveAtlas T) ∧
    readSite hL (liveAtlas T).generatedTopology = T ∧
    LocalAndEssential (siteRes W T hL) ∧ LocalAndEssential (siteReverse W T hL) :=
  ⟨liveMatches T hL, readGenerated T hL, (siteUniversal W T hL).1, (siteUniversal W T hL).2.1⟩

end
#print axioms liveAtlas
#print axioms emptyIndex
#print axioms liveMatches
#print axioms sieveTest
#print axioms emptyOrder
#print axioms oppositeOrder
#print axioms matchesGenerated
#print axioms readSite
#print axioms readEmpty
#print axioms readGenerated
#print axioms generateRead
#print axioms siteOrder
#print axioms stackRoundtrip
#print axioms stackObjects
#print axioms realizedUniversal
end KUOS.Architecture.DependentOriginationEtaV61
