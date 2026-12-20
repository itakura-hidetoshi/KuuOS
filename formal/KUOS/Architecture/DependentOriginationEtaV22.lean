import KUOS.Architecture.DependentOriginationEtaV21
open KUOS.Architecture.DependentOriginationEtaV21
open KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15

/-! Local equivalences and essential image of restriction along eta.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV13
open KUOS.Architecture.DependentOriginationEtaV12
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV10
open KUOS.DependentOriginationPointwiseInverseNaturalityV4_81
open KUOS.DependentOriginationPointwiseInverseCoherenceV4_82
open KUOS.Architecture.DependentOriginationEtaV9
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV5

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV7
open KUOS.Architecture.DependentOriginationEtaV8
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 12000000
noncomputable section

open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationExactUniversalTargetNaturalityV4_55

universe u w
section Probe
universe a₁ a₂ a₃ b₁ b₂ b₃
variable {D : Type a₁} [Bicategory.{a₃,a₂} D]
  {B : Type b₁} [Bicategory.{b₃,b₂} B]
  (K : Pseudofunctor D B)
  {U V : Pseudofunctor B Cat.{u,u}} (T : Pseudofunctor B Cat.{u,u})
  (E : Bicategory.Equivalence U V)

def restrictedEquivalence : Bicategory.Equivalence (K.comp U) (K.comp V) :=
  promote ((probeRestriction K U V).obj E.hom) fun i => componentEquivalence E (K.obj i)

def restrictionSquare :
    probeRestriction K V T ⋙ Bicategory.precomp (K.comp T) ((probeRestriction K U V).obj E.hom) ≅
      Bicategory.precomp T E.hom ⋙ probeRestriction K U T := by
  refine NatIso.ofComponents (fun _ => Iso.refl _) ?_
  intro f g m
  exact (Category.comp_id _).trans (Category.id_comp _).symm

include E in
theorem transportRestriction (h : (probeRestriction K U T).IsEquivalence) :
    (probeRestriction K V T).IsEquivalence := by
  let R := probeRestriction K V T
  let P := Bicategory.precomp (K.comp T) ((probeRestriction K U V).obj E.hom)
  letI : P.IsEquivalence := (densityPre (restrictedEquivalence K E) (K.comp T)).isEquivalence_functor
  letI : (Bicategory.precomp T E.hom).IsEquivalence := (densityPre E T).isEquivalence_functor
  letI := h
  letI : (R ⋙ P).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso (restrictionSquare K T E)).mpr (by infer_instance)
  exact CategoryTheory.Functor.isEquivalence_of_comp_right R P

end Probe

section FullPart
universe v t
variable {D : Type u} [Bicategory.{t,v} D] (P : D → Prop)


def forgetHom (X Y : InducedBicategory D (fun x : Subtype P => x.val)) :
    CategoryTheory.Equivalence (X ⟶ Y) (X.val ⟶ Y.val) := by
  let F : (X ⟶ Y) ⥤ (X.val ⟶ Y.val) :=
    { obj := fun f => f.hom
      map := fun m => m.hom
      map_id := fun _ => rfl
      map_comp := fun _ _ => rfl }
  let ff : F.FullyFaithful :=
    { preimage := fun m => ⟨m⟩
      map_preimage := fun _ => rfl
      preimage_map := fun _ => rfl }
  letI : F.Full := ff.full
  letI : F.Faithful := ff.faithful
  letI : F.EssSurj := ⟨fun f => ⟨InducedBicategory.mkHom f, ⟨Iso.refl _⟩⟩⟩
  letI : F.IsEquivalence := {}
  exact F.asEquivalence

def liftEquivalence {X Y : InducedBicategory D (fun x : Subtype P => x.val)} (E : Bicategory.Equivalence X.val Y.val) :
    Bicategory.Equivalence X Y := by
  let f : X ⟶ Y := InducedBicategory.mkHom E.hom
  let g : Y ⟶ X := InducedBicategory.mkHom E.inv
  let i : 𝟙 X ≅ f ≫ g :=
    { hom := ⟨E.unit.hom⟩
      inv := ⟨E.unit.inv⟩
      hom_inv_id := by apply InducedBicategory.hom₂_ext; exact E.unit.hom_inv_id
      inv_hom_id := by apply InducedBicategory.hom₂_ext; exact E.unit.inv_hom_id }
  let j : g ≫ f ≅ 𝟙 Y :=
    { hom := ⟨E.counit.hom⟩
      inv := ⟨E.counit.inv⟩
      hom_inv_id := by apply InducedBicategory.hom₂_ext; exact E.counit.hom_inv_id
      inv_hom_id := by apply InducedBicategory.hom₂_ext; exact E.counit.inv_hom_id }
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := f) (g := g) i j

end FullPart

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (V T : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) Cat.{u,u})
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

theorem generatorLocal (s : StandardPreservation W A h V) :
    (probeRestriction (stackYoneda W A h) V T).IsEquivalence := by
  obtain ⟨E, _⟩ := recovery W A h V s
  exact transportRestriction _ T E (stackRestrictionIsEquivalence W A h _ T)

theorem etaLocal (s : PreservesAllInternal W A V) :
    (probeRestriction (eta W A hi hn) V T).IsEquivalence := by
  obtain ⟨E⟩ := recoverOfAll W A (groupoidDescent W A hi hn) V s
  exact transportRestriction _ T E (etaRestrictionIsEquivalence W A _ T hi hn)

include hn in
theorem liftPreserves (P : HigherLocalizationFactorization (W := W) R) :
    PreservesAllInternal W A (liftedExtension W A hi R P) := by
  let G := (undoDoubleOpposite ⋙ (reverseFunctor hi).op).toPseudofunctor.comp P.lift
  let U := stackExtension W A G
  exact groupoidTransport W A G U (promote (𝟙 U) (fun i => show (𝟭 (U.obj i)).IsEquivalence by infer_instance)) hi hn

def CocontinuousExtension : Prop :=
  ∃ U : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) Cat.{u,u},
    PreservesAllInternal W A U ∧ Nonempty (Bicategory.Equivalence ((eta W A hi hn).comp U) R)

theorem essentialImage :
    CocontinuousExtension W A hi hn R ↔ HasHigherLocalizationFactorization (W := W) R := by
  constructor
  · rintro ⟨U, _, ⟨e⟩⟩
    exact ⟨higherLocalizationFactorizationOfPointwiseEquivalenceComparison
      (W := W) (unrestrictEta W A hi hn U) ⟨e.hom, fun x => componentEquivalence e ⟨x⟩⟩⟩
  · rintro ⟨P⟩
    let e := coherentWeightedRecovery W A hi hn R P
    exact ⟨_, liftPreserves W A hi hn R P,
      ⟨Bicategory.Equivalence.mkOfAdjointifyCounit (f := e.forward.comparison)
        (g := e.backward.comparison) e.unit e.counit⟩⟩

theorem extensionFlat (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    CocontinuousExtension W A hi hn R ↔ GeneratedHolonomyTrivial W R D :=
  (essentialImage W A hi hn R).trans (factorizationIffFlat W R D)

def etaOnObjects (X : (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val))) : (InducedBicategory _ (fun x : Subtype (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) => HasHigherLocalizationFactorization (W := W) R) => x.val)) :=
  ⟨(eta W A hi hn).comp X.val, ⟨unrestrictEta W A hi hn X.val⟩⟩

variable (X Y : (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val)))

def etaHom : (X ⟶ Y) ⥤ (etaOnObjects W A hi hn X ⟶ etaOnObjects W A hi hn Y) where
  obj f := InducedBicategory.mkHom ((probeRestriction (eta W A hi hn) X.val Y.val).obj f.hom)
  map m := ⟨(probeRestriction (eta W A hi hn) X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem etaHomEquivalence : (etaHom W A hi hn X Y).IsEquivalence := by
  let LE := forgetHom (PreservesAllInternal W A) X Y
  let L := LE.functor
  let M := probeRestriction (eta W A hi hn) X.val Y.val
  let NE := forgetHom (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) => HasHigherLocalizationFactorization (W := W) R) (etaOnObjects W A hi hn X) (etaOnObjects W A hi hn Y)
  let N := NE.functor
  letI : L.IsEquivalence := LE.isEquivalence_functor
  letI : M.IsEquivalence := etaLocal W A X.val Y.val hi hn X.property
  letI : N.IsEquivalence := NE.isEquivalence_functor
  letI : (etaHom W A hi hn X Y ⋙ N).IsEquivalence :=
    (show (L ⋙ M).IsEquivalence by infer_instance)
  exact CategoryTheory.Functor.isEquivalence_of_comp_right _ N

def etaRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val)) (InducedBicategory _ (fun x : Subtype (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) => HasHigherLocalizationFactorization (W := W) R) => x.val)) where
  obj X := etaOnObjects W A hi hn X
  map {X Y} := (etaHom W A hi hn X Y).obj
  map₂ {X Y} := (etaHom W A hi hn X Y).map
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

theorem etaEssential (Z : (InducedBicategory _ (fun x : Subtype (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) => HasHigherLocalizationFactorization (W := W) R) => x.val))) :
    ∃ B : (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val)), Nonempty (Bicategory.Equivalence ((etaRestriction W A hi hn).obj B) Z) := by
  obtain ⟨U, s, ⟨e⟩⟩ := (essentialImage W A hi hn Z.val).mpr Z.property
  refine ⟨⟨U, s⟩, ⟨?_⟩⟩
  exact liftEquivalence (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) => HasHigherLocalizationFactorization (W := W) R) e

section Criterion
universe a b c d e f
def LocalAndEssential {L : Type a} [Bicategory.{c,b} L]
    {M : Type d} [Bicategory.{f,e} M] (F : Pseudofunctor L M) : Prop :=
  (∀ X Y : L, (F.mapFunctor X Y).IsEquivalence) ∧
  ∀ Z : M, ∃ X : L, Nonempty (Bicategory.Equivalence (F.obj X) Z)
end Criterion

theorem etaCriterion : LocalAndEssential (etaRestriction W A hi hn) :=
  ⟨fun X Y => etaHomEquivalence W A hi hn X Y, etaEssential W A hi hn⟩

open Kuu.F112.Physical
theorem physicalCriterion :
    LocalAndEssential (etaRestriction physicalMarks localizedFaceAtlas physicalIso physicalNonempty) :=
  etaCriterion physicalMarks localizedFaceAtlas physicalIso physicalNonempty

theorem physicalImage (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) :
    CocontinuousExtension physicalMarks localizedFaceAtlas physicalIso physicalNonempty S ↔
      physicalCondition S D :=
  (essentialImage physicalMarks localizedFaceAtlas physicalIso physicalNonempty S).trans
    (physicalKernelCriterion S D)

end
#print axioms restrictedEquivalence
#print axioms restrictionSquare
#print axioms transportRestriction
#print axioms forgetHom
#print axioms liftEquivalence
#print axioms generatorLocal
#print axioms etaLocal
#print axioms liftPreserves
#print axioms CocontinuousExtension
#print axioms essentialImage
#print axioms extensionFlat
#print axioms etaOnObjects
#print axioms etaHom
#print axioms etaHomEquivalence
#print axioms etaRestriction
#print axioms etaEssential
#print axioms LocalAndEssential
#print axioms etaCriterion
#print axioms physicalCriterion
#print axioms physicalImage
end KUOS.Architecture.DependentOriginationEtaV22
