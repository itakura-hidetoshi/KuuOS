import KUOS.Architecture.DependentOriginationEtaV73
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! First-order Boolean logic on component predicates. Realization by localization functors requires compatible product coordinates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV74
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

variable {C D E F : Type u} [Category.{u} C] [Category.{u} D] [Category.{u} E] [Category.{u} F]
  (W : MorphismProperty C) (V : MorphismProperty D)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (G : LocalizedContext W ⥤ LocalizedContext V)
  (P : SaturatedFamily W hi) (Q : SaturatedFamily V hj)


theorem existsIdentity :
    existsFamily W W hi hi (𝟭 _) P = P := by
  apply le_antisymm
  · exact (existsAdjunction W W hi hi (𝟭 _) _ _).mpr (pullIdentity W hi P).ge
  · have h := (existsAdjunction W W hi hi (𝟭 _)).le_u_l P
    rwa [pullIdentity] at h

theorem forallIdentity :
    forallFamily W W hi hi (𝟭 _) P = P := by
  rw [forallDual, existsIdentity, compl_compl]

theorem quantifierIso {G' : LocalizedContext W ⥤ LocalizedContext V} (e : G ≅ G') :
    existsFamily W V hi hj G P = existsFamily W V hi hj G' P ∧
    forallFamily W V hi hj G P = forallFamily W V hi hj G' P := by
  have h := pullIso W V hi hj G e
  constructor
  · apply le_antisymm
    · rw [existsAdjunction W V hi hj G P, h]
      exact (existsAdjunction W V hi hj G').le_u_l P
    · rw [existsAdjunction W V hi hj G' P, ← h]
      exact (existsAdjunction W V hi hj G).le_u_l P
  · apply le_antisymm
    · rw [← forallAdjunction W V hi hj G' _ P, ← h]
      exact (forallAdjunction W V hi hj G).l_u_le P
    · rw [← forallAdjunction W V hi hj G _ P, h]
      exact (forallAdjunction W V hi hj G').l_u_le P

variable (U : MorphismProperty E)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (M : LocalizedContext V ⥤ LocalizedContext U)

theorem existsComposition :
    existsFamily W U hi hk (G ⋙ M) P =
      existsFamily V U hj hk M (existsFamily W V hi hj G P) := by
  have eqv (R : SaturatedFamily U hk) :
      existsFamily W U hi hk (G ⋙ M) P ≤ R ↔
      existsFamily V U hj hk M (existsFamily W V hi hj G P) ≤ R := by
    rw [existsAdjunction W U hi hk (G ⋙ M) P R, pullComposition,
      existsAdjunction V U hj hk M _ R, existsAdjunction W V hi hj G P]
  exact le_antisymm ((eqv _).mpr le_rfl) ((eqv _).mp le_rfl)

theorem forallComposition :
    forallFamily W U hi hk (G ⋙ M) P =
      forallFamily V U hj hk M (forallFamily W V hi hj G P) := by
  rw [forallDual, existsComposition, forallDual V U, forallDual W V, compl_compl]

/-- Products and terminal object in the base of types and functions. -/
theorem finiteProducts {X Y Z : Type u} (f : Z → X) (g : Z → Y) :
    (∃! h : Z → X × Y, (∀ z, (h z).1 = f z) ∧ (∀ z, (h z).2 = g z)) ∧
    (∃! _h : Z → PUnit.{u+1}, True) := by
  constructor
  · refine ⟨fun z => (f z, g z), ⟨fun _ => rfl, fun _ => rfl⟩, ?_⟩
    exact fun h hh => funext fun z => Prod.ext (hh.1 z) (hh.2 z)
  · exact ⟨fun _ => PUnit.unit, trivial, fun _ _ => Subsingleton.elim _ _⟩

/-- The powerset model, including empty domains and parameters. -/
theorem componentDoctrine {X Y Z : Type u} (f : Z → X) (A : Set (X × Y))
    (B : Set X) (R : Set (Z × Y)) :
    (Prod.fst '' A ⊆ B ↔ A ⊆ Prod.fst ⁻¹' B) ∧
    (Prod.fst ⁻¹' B ⊆ A ↔ B ⊆ {x | ∀ y, (x,y) ∈ A}) ∧
    (Prod.fst '' ((fun p : Z × Y => (f p.1,p.2)) ⁻¹' A) = f ⁻¹' (Prod.fst '' A)) ∧
    ({z | ∀ y, (f z,y) ∈ A} = f ⁻¹' {x | ∀ y, (x,y) ∈ A}) ∧
    ((fun y : Y => (y,y)) '' Set.univ = {p : Y × Y | p.1 = p.2}) ∧
    (∀ z a b, (z,a) ∈ R → a = b → (z,b) ∈ R) := by
  refine ⟨Set.image_subset_iff, ?_, ?_, rfl, ?_, ?_⟩
  · constructor
    · intro h x hx y
      exact h (show (x,y) ∈ Prod.fst ⁻¹' B from hx)
    · rintro h ⟨x,y⟩ hx
      exact (show ∀ t, (x,t) ∈ A from h hx) y
  · ext z
    constructor
    · rintro ⟨⟨w,y⟩, h, rfl⟩
      exact ⟨(f w,y), h, rfl⟩
    · rintro ⟨⟨x,y⟩, h, e⟩
      change x = f z at e
      subst x
      exact ⟨(z,y), h, rfl⟩
  · ext ⟨a,b⟩
    constructor
    · rintro ⟨y, _, h⟩
      exact (congrArg Prod.fst h).symm.trans (congrArg Prod.snd h)
    · intro h
      change a = b at h
      subst b
      exact ⟨a, Set.mem_univ _, rfl⟩
  · rintro z a b h rfl
    exact h

variable (T : MorphismProperty F)
  (hl : ∀ {x y : LocalizedContext T} (f : x ⟶ y), IsIso f)
  (H : LocalizedContext W ⥤ LocalizedContext U)
  (K : LocalizedContext V ⥤ LocalizedContext T)
  (L : LocalizedContext U ⥤ LocalizedContext T)

theorem projectionBC {Y : Type u}
    (s : CategoryTheory.ConnectedComponents (LocalizedContext W) ≃ CategoryTheory.ConnectedComponents (LocalizedContext U) × Y)
    (t : CategoryTheory.ConnectedComponents (LocalizedContext V) ≃ CategoryTheory.ConnectedComponents (LocalizedContext T) × Y)
    (hs : ∀ a, (s a).1 = H.mapConnectedComponents a)
    (ht : ∀ b, (t b).1 = K.mapConnectedComponents b)
    (hg : ∀ a, (t (G.mapConnectedComponents a)).2 = (s a).2)
    (e : G ⋙ K ≅ H ⋙ L) :
    existsBC W V hi hj G U T hk hl H K L ∧ forallBC W V hi hj G U T hk hl H K L := by
  apply (beckChevalleyIff W V hi hj G U T hk hl H K L e).mpr
  intro b c h
  obtain ⟨a, ha⟩ := s.surjective (c, (t b).2)
  have hc : H.mapConnectedComponents a = c := (hs a).symm.trans (congrArg Prod.fst ha)
  refine ⟨a, t.injective (Prod.ext ?_ ?_), hc⟩
  · rw [ht, ht, squareCommutes W V G U T H K L e, hc, h]
  · exact (hg a).trans (congrArg Prod.snd ha)

def equalityFamily : SaturatedFamily V hj := existsFamily W V hi hj G ⊤

theorem reflexivity :
    pullFamily W V hi hj G (equalityFamily W V hi hj G) = ⊤ :=
  top_unique ((existsAdjunction W V hi hj G).le_u_l ⊤)

theorem equalitySupport
    (s : CategoryTheory.ConnectedComponents (LocalizedContext V) ≃
      CategoryTheory.ConnectedComponents (LocalizedContext W) × CategoryTheory.ConnectedComponents (LocalizedContext W))
    (d : ∀ a, s (G.mapConnectedComponents a) = (a,a))
    (b : CategoryTheory.ConnectedComponents (LocalizedContext V)) :
    componentAtom V hj b ≤ equalityFamily W V hi hj G ↔ (s b).1 = (s b).2 := by
  rw [← (liveOrder V hj).map_rel_iff']
  change liveOrder V hj (componentAtom V hj b) ⊆ liveOrder V hj (equalityFamily W V hi hj G) ↔ _
  rw [atomSupport, Set.singleton_subset_iff, equalityFamily, existsSupport, map_top]
  constructor
  · rintro ⟨a, _, rfl⟩
    rw [d]
  · intro h
    refine ⟨(s b).1, Set.mem_univ _, s.injective ?_⟩
    rw [d]
    exact Prod.ext rfl h

/-- Substitution with parameters. G inserts the repeated coordinate, J and N
forget one of the two copies, and the parameter context is arbitrary. -/
theorem substitution (J N : LocalizedContext V ⥤ LocalizedContext W)
    (j : G ⋙ J ≅ 𝟭 _) (n : G ⋙ N ≅ 𝟭 _) :
    equalityFamily W V hi hj G ⊓ pullFamily V W hj hi J P =
    equalityFamily W V hi hj G ⊓ pullFamily V W hj hi N P := by
  have diag (D₁ : LocalizedContext V ⥤ LocalizedContext W) (k : G ⋙ D₁ ≅ 𝟭 _) :
      equalityFamily W V hi hj G ⊓ pullFamily V W hj hi D₁ P =
      existsFamily W V hi hj G P := by
    rw [equalityFamily, ← KUOS.Architecture.DependentOriginationEtaV73.frobenius, inf_eq_right.mpr le_top,
      ← pullComposition W V W hi hj hi G D₁ P,
      pullIso W W hi hi (G ⋙ D₁) k, pullIdentity]
  exact (diag J j).trans (diag N n).symm

/-- Actual products of categories, with both projections fixed.
This does not assert that a chosen localization preserves products. -/
theorem componentProduct (A B : Type u) [Category.{u} A] [Category.{u} B] :
    Function.Bijective (fun p : CategoryTheory.ConnectedComponents (A × B) =>
      ((CategoryTheory.Prod.fst A B).mapConnectedComponents p,
       (CategoryTheory.Prod.snd A B).mapConnectedComponents p)) := by
  constructor
  · intro p q h
    obtain ⟨⟨a,b⟩, rfl⟩ := Quotient.exists_rep p
    obtain ⟨⟨c,d⟩, rfl⟩ := Quotient.exists_rep q
    have ha := congrArg Prod.fst h
    have hb := congrArg Prod.snd h
    exact (congrArg (CategoryTheory.Prod.sectL A b).mapConnectedComponents ha).trans
      (congrArg (CategoryTheory.Prod.sectR c B).mapConnectedComponents hb)
  · rintro ⟨p,q⟩
    obtain ⟨a, rfl⟩ := Quotient.exists_rep p
    obtain ⟨b, rfl⟩ := Quotient.exists_rep q
    exact ⟨Quotient.mk (Zigzag.setoid (A × B)) (a,b), rfl⟩

theorem booleanReindex {X Y Z : Type u} (f : X → Y) (g : Y → Z)
    (A B : Set Y) (R : Set Z) :
    (id ⁻¹' A = A) ∧ ((g ∘ f) ⁻¹' R = f ⁻¹' (g ⁻¹' R)) ∧
    (f ⁻¹' (A ∩ B) = (f ⁻¹' A) ∩ (f ⁻¹' B)) ∧
    (f ⁻¹' (A ∪ B) = (f ⁻¹' A) ∪ (f ⁻¹' B)) ∧
    (f ⁻¹' (Aᶜ) = (f ⁻¹' A)ᶜ) ∧
    (f ⁻¹' (Set.univ : Set Y) = Set.univ) ∧
    (f ⁻¹' (∅ : Set Y) = ∅) :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Equality in context is the left adjoint along the repeated variable. -/
theorem contextualEquality {X Y : Type u} (A : Set (X × Y)) (B : Set (X × Y × Y)) :
    ({p : X × Y × Y | (p.1,p.2.1) ∈ A ∧ p.2.1 = p.2.2} ⊆ B) ↔
      A ⊆ (fun p : X × Y => (p.1,p.2,p.2)) ⁻¹' B := by
  constructor
  · rintro h ⟨x,y⟩ hy
    exact h (show (x,y,y) ∈ {p : X × Y × Y | (p.1,p.2.1) ∈ A ∧ p.2.1 = p.2.2} from ⟨hy,rfl⟩)
  · rintro h ⟨x,y,z⟩ ⟨ha,he⟩
    change y = z at he
    subst z
    exact h (show (x,y) ∈ A from ha)

end
#print axioms existsIdentity
#print axioms forallIdentity
#print axioms quantifierIso
#print axioms existsComposition
#print axioms forallComposition
#print axioms finiteProducts
#print axioms componentDoctrine
#print axioms projectionBC
#print axioms equalityFamily
#print axioms reflexivity
#print axioms equalitySupport
#print axioms substitution
#print axioms componentProduct
#print axioms booleanReindex
#print axioms contextualEquality
end KUOS.Architecture.DependentOriginationEtaV74
