import KUOS.Architecture.DependentOriginationEtaV5
import KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61

/-!
# Density and detection of modifications for the DO unit
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

The density comparison is evaluated on the actual stack Hom categories.
A separate argument tests arbitrary modifications of transformations out of
a weighted extension. No bijection onto all stack objects is assumed.
-/
namespace KUOS.Architecture.DependentOriginationEtaV6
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

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section NativeRestriction
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61.StrongTransPrecomposition
universe uSrc vSrc wSrc uMid vMid wMid uDst vDst wDst
variable {B : Type uSrc} [Bicategory.{wSrc,vSrc} B]
  {D : Type uMid} [Bicategory.{wMid,vMid} D]
  {T : Type uDst} [Bicategory.{wDst,vDst} T]
  (K : Pseudofunctor B D)

/-- Same v5.61 operations as EtaV2.higherRestriction. Keep the general
functor available independently of the physical path imports in EtaV2. -/
def probeRestriction (F G : Pseudofunctor D T) :
    (F ⟶ G) ⥤ (K.comp F ⟶ K.comp G) where
  obj α := strongTrans K α
  map m := ⟨modification K m.as⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def modificationAt {F G : Pseudofunctor D T} {α β : F ⟶ G} (i : α ≅ β) (a : D) :
    α.app a ≅ β.app a where
  hom := i.hom.as.app a
  inv := i.inv.as.app a
  hom_inv_id := congrArg (fun t : α ⟶ α => t.as.app a) i.hom_inv_id
  inv_hom_id := congrArg (fun t : β ⟶ β => t.as.app a) i.inv_hom_id

end NativeRestriction

section DensityTransport
universe uDt vDt wDt
variable {B : Type uDt} [Bicategory.{wDt,vDt} B] {a b : B}

/-- Precomposition by an adjoint equivalence and its chosen inverse. -/
def densityPre (e : Bicategory.Equivalence a b) (z : B) :
    CategoryTheory.Equivalence (b ⟶ z) (a ⟶ z) :=
  CategoryTheory.Equivalence.mk (Bicategory.precomp z e.hom) (Bicategory.precomp z e.inv)
    ((Bicategory.leftUnitorNatIso b z).symm ≪≫
      (Bicategory.precomposing b b z).mapIso e.counit.symm ≪≫
      Bicategory.associatorNatIsoRight e.inv e.hom z)
    ((Bicategory.associatorNatIsoRight e.hom e.inv z).symm ≪≫
      (Bicategory.precomposing a a z).mapIso e.unit.symm ≪≫
      Bicategory.leftUnitorNatIso a z)

/-- Postcomposition by an adjoint equivalence, in the orientation of evaluation. -/
def densityPost (z : B) (e : Bicategory.Equivalence a b) :
    CategoryTheory.Equivalence (z ⟶ b) (z ⟶ a) :=
  CategoryTheory.Equivalence.mk (Bicategory.postcomp z e.inv) (Bicategory.postcomp z e.hom)
    ((Bicategory.rightUnitorNatIso z b).symm ≪≫
      (Bicategory.postcomposing z b b).mapIso e.counit.symm ≪≫
      (Bicategory.associatorNatIsoLeft z e.inv e.hom).symm)
    (Bicategory.associatorNatIsoLeft z e.hom e.inv ≪≫
      (Bicategory.postcomposing z a a).mapIso e.unit.symm ≪≫
      Bicategory.rightUnitorNatIso z a)

end DensityTransport

section StackDensity
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV4

universe uDen vDen wDen
variable {C : Type uDen} [Category.{vDen} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uDen,max uDen vDen,wDen} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (X Z : DependentOriginationCompletion2.{uDen,vDen,wDen,max uDen vDen,max uDen vDen}
    (W := W) A)

/-- Forget the stack proofs on the adjoint equivalence of v4. -/
def densityEvaluation :
    Bicategory.Equivalence (localizedNerve W A h X) (higherStackObjectVal (W := W) A X) := by
  let e := stackNerveEquivalence W A h X
  let N := stackNerve W A h X
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := nerveEvaluation W A h X)
    (g := e.inv.hom)
    ((unwrapStackHom W A N N).functor.mapIso e.unit)
    ((unwrapStackHom W A X X).functor.mapIso e.counit)

/-- The actual nerve action is postcomposition on every representable probe. -/
def densityAction : (X ⟶ Z) ⥤ (localizedNerve W A h X ⟶ localizedNerve W A h Z) :=
  Bicategory.postcomposing₂ X Z ⋙
    probeRestriction (localizedIndex W A h) (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Z)

/-- Evaluation intertwines postcomposition with the underlying stack morphism.
The modification law is exactly the mixed square of the v4 evaluation. -/
def densitySquareAt (f : X ⟶ Z) :
    (densityAction W A h X Z).obj f ≫ nerveEvaluation W A h Z ≅
      nerveEvaluation W A h X ≫ f.hom := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun a => Iso.refl ((nerveEvaluation W A h X).app a ≫ f.hom.app a)) ?_
  intro a b g
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  let x := a.as.unop.unop
  let p := g.as.unop.unop
  let T : stackPoint W A h x ⟶ X := t
  let U := higherStackObjectVal (W := W) A X
  let V := higherStackObjectVal (W := W) A Z
  change 𝟙 _ ≫ 𝟙 _ ≫
    (f.hom.app b).toFunctor.map ((repEvaluationPre U p).hom.app T.hom) ≫ 𝟙 _ ≫
    (f.hom.naturality g).hom.toNatTrans.app ((repEvaluation x U).obj T.hom) ≫ 𝟙 _ =
      (𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (repEvaluationPre V p).hom.app (T.hom ≫ f.hom) ≫ 𝟙 _) ≫
        (V.map g).toFunctor.map (𝟙 ((f.hom.app a).toFunctor.obj ((repEvaluation x U).obj T.hom)))
  simp only [Category.id_comp, Category.comp_id]
  let z := (f.hom.app a).toFunctor.obj ((repEvaluation x U).obj T.hom)
  let k := (repEvaluationPre V p).hom.app (T.hom ≫ f.hom)
  refine (repEvaluation_interchange U p T.hom f.hom).symm.trans ?_
  exact (Category.comp_id k).symm.trans
    (congrArg (fun v => k ≫ v) ((V.map g).toFunctor.map_id z).symm)

/-- The mixed square is natural in all modifications. -/
def densitySquare :
    densityAction W A h X Z ⋙ Bicategory.postcomp (localizedNerve W A h X)
      (nerveEvaluation W A h Z) ≅
    (unwrapStackHom W A X Z).functor ⋙ Bicategory.precomp (higherStackObjectVal (W := W) A Z)
      (nerveEvaluation W A h X) := by
  refine NatIso.ofComponents (densitySquareAt W A h X Z) ?_
  intro f g m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  let k := (m.hom.as.app a).toNatTrans.app ((stackEvaluation W A h a.as.unop.unop X).functor.obj t)
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- Density with the nerve as weight and the identity cone. -/
theorem densityAction_isEquivalence : (densityAction W A h X Z).IsEquivalence := by
  let P := Bicategory.postcomp (localizedNerve W A h X) (nerveEvaluation W A h Z)
  let Q := Bicategory.precomp (higherStackObjectVal (W := W) A Z) (nerveEvaluation W A h X)
  letI : P.IsEquivalence :=
    (densityPost (localizedNerve W A h X) (densityEvaluation W A h Z)).isEquivalence_inverse
  letI : Q.IsEquivalence :=
    (densityPre (densityEvaluation W A h X) (higherStackObjectVal (W := W) A Z)).isEquivalence_functor
  letI : ((unwrapStackHom W A X Z).functor ⋙ Q).IsEquivalence := by infer_instance
  letI : (densityAction W A h X Z ⋙ P).IsEquivalence :=
    Functor.isEquivalence_of_iso (densitySquare W A h X Z).symm
  exact Functor.isEquivalence_of_comp_right _ P

/-- The specified density cone d_X has components in the actual categories
of arrows out of the stack points. -/
def densityCone : higherStackObjectVal (W := W) A X ⟶ localizedNerve W A h X :=
  (densityEvaluation W A h X).inv

def densityRestriction :
    (X ⟶ Z) ⥤ (higherStackObjectVal (W := W) A X ⟶ localizedNerve W A h Z) :=
  densityAction W A h X Z ⋙ Bicategory.precomp (localizedNerve W A h Z) (densityCone W A h X)

/-- The chosen cone exhibits X as the weighted bicolimit of the stack points.
The equivalence is given by restriction along that cone. -/
def densityEquivalence :
    CategoryTheory.Equivalence (X ⟶ Z)
      (higherStackObjectVal (W := W) A X ⟶ localizedNerve W A h Z) := by
  letI := densityAction_isEquivalence W A h X Z
  exact (densityAction W A h X Z).asEquivalence.trans
    (densityPre (densityEvaluation W A h X) (localizedNerve W A h Z)).symm

theorem densityEquivalence_functor :
    (densityEquivalence W A h X Z).functor = densityRestriction W A h X Z := rfl

/-- Evaluating a leg of this very cone recovers the original fibre object. -/
def densityCounitAt (z : LocalizedContext W)
    (x : (higherStackObjectVal (W := W) A X).obj ⟨op (op z)⟩) :
    (stackEvaluation W A h z X).functor.obj
      (((densityCone W A h X).app ⟨op (op z)⟩).toFunctor.obj x) ≅ x := by
  let i := (densityEvaluation W A h X).counit
  let a := LocallyDiscrete.mk (op (op z))
  exact (Cat.Hom.toNatIso (modificationAt i a)).app x

theorem densityLiftUnique {f g : X ⟶ Z}
    (m : (densityRestriction W A h X Z).obj f ⟶ (densityRestriction W A h X Z).obj g) :
    ∃! n : f ⟶ g, (densityRestriction W A h X Z).map n = m := by
  let R := densityRestriction W A h X Z
  letI : R.IsEquivalence := (densityEquivalence W A h X Z).isEquivalence_functor
  refine ⟨R.preimage m, R.map_preimage m, ?_⟩
  intro n hn
  exact R.map_injective (hn.trans (R.map_preimage m).symm)

end StackDensity

section Detection
universe uB vB wB uD vD wD uT
variable {B : Type uB} [Bicategory.{wB,vB} B]
  {D : Type uD} [Bicategory.{wD,vD} D]
  (K : Pseudofunctor B D) (U V : Pseudofunctor D Cat.{uT,uT})

/-- Each object of each value is reached, up to isomorphism, by a leg
coming from the test objects. Neither K nor an individual leg need be onto. -/
def LegsCover : Prop :=
  ∀ (X : D) (x : U.obj X), ∃ (b : B) (p : K.obj b ⟶ X) (y : U.obj (K.obj b)),
    Nonempty ((U.map p).toFunctor.obj y ≅ x)

variable {U V}

/-- Joint detection on one value, for arbitrary (also noninvertible) cells. -/
theorem legExt (h : LegsCover K U) {X : D} {T : Cat.{uT,uT}}
    {F H : U.obj X ⟶ T} (m n : F ⟶ H)
    (e : ∀ (b : B) (p : K.obj b ⟶ X), U.map p ◁ m = U.map p ◁ n) :
    m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  obtain ⟨b, p, y, ⟨i⟩⟩ := h X x
  have eq : m.toNatTrans.app ((U.map p).toFunctor.obj y) =
      n.toNatTrans.app ((U.map p).toFunctor.obj y) :=
    congrArg (fun v : U.map p ≫ F ⟶ U.map p ≫ H => v.toNatTrans.app y) (e b p)
  apply (cancel_epi (F.toFunctor.map i.hom)).mp
  rw [m.toNatTrans.naturality, n.toNatTrans.naturality, eq]

/-- The restriction functor of v2 is faithful without its object-bijection
hypothesis, provided that the source pseudofunctor has covering legs. -/
theorem restrictionFaithful (h : LegsCover K U) (V : Pseudofunctor D Cat.{uT,uT}) :
    (probeRestriction K U V).Faithful where
  map_injective {α β} {m n} e := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply legExt K h (X := X)
    intro b p
    have he : m.as.app (K.obj b) = n.as.app (K.obj b) :=
      congrArg (fun t : (probeRestriction K U V).obj α ⟶
        (probeRestriction K U V).obj β => t.as.app b) e
    rw [← cancel_mono (β.naturality p).hom, m.as.naturality p, n.as.naturality p, he]

/-- Isomorphisms are tested by the same legs. -/
theorem legIsIso (h : LegsCover K U) {X : D} {T : Cat.{uT,uT}}
    {F H : U.obj X ⟶ T} (m : F ⟶ H)
    (e : ∀ (b : B) (p : K.obj b ⟶ X), IsIso (U.map p ◁ m)) :
    IsIso m := by
  have hi (x : U.obj X) : IsIso (m.toNatTrans.app x) := by
    obtain ⟨b, p, y, ⟨i⟩⟩ := h X x
    letI := e b p
    let j := (Cat.Hom.toNatIso (asIso (U.map p ◁ m))).app y
    have eq : m.toNatTrans.app x =
        (F.toFunctor.mapIso i).inv ≫ j.hom ≫ (H.toFunctor.mapIso i).hom := by
      apply (cancel_epi (F.toFunctor.mapIso i).hom).mp
      rw [Iso.hom_inv_id_assoc]
      exact m.toNatTrans.naturality i.hom
    rw [eq]
    infer_instance
  let j : F ≅ H := Cat.Hom.isoMk (NatIso.ofComponents
    (fun x => @asIso _ _ _ _ (m.toNatTrans.app x) (hi x))
    (fun f => m.toNatTrans.naturality f))
  change IsIso j.hom
  infer_instance

theorem restrictionReflectsIso (h : LegsCover K U) {α β : U ⟶ V} (m : α ⟶ β)
    (e : IsIso ((probeRestriction K U V).map m)) : IsIso m := by
  letI : IsIso ((probeRestriction K U V).map m) := e
  let r := asIso ((probeRestriction K U V).map m)
  have hi (X : D) : IsIso (m.as.app X) := by
    apply legIsIso K h (X := X)
    intro b p
    let i : α.app (K.obj b) ≅ β.app (K.obj b) := modificationAt r b
    have eq : U.map p ◁ m.as.app X =
        (α.naturality p).hom ≫ (i.hom ▷ V.map p) ≫ (β.naturality p).inv := by
      rw [← Category.assoc, ← show U.map p ◁ m.as.app X ≫ (β.naturality p).hom =
        (α.naturality p).hom ≫ i.hom ▷ V.map p from m.as.naturality p,
        Category.assoc, Iso.hom_inv_id, Category.comp_id]
    rw [eq]
    exact ( (α.naturality p) ≪≫ whiskerRightIso i (V.map p) ≪≫ (β.naturality p).symm ).isIso_hom
  let i : α ≅ β := Pseudofunctor.StrongTrans.isoMk
    (fun X => @asIso _ _ _ _ (m.as.app X) (hi X)) (fun f => m.as.naturality f)
  change IsIso i.hom
  infer_instance

end Detection

section RepresentableProbes
universe uPr wPr
variable {C : Type uPr} [Category.{uPr} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uPr,uPr,wPr} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uPr,uPr})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uPr,uPr,wPr,uPr,uPr} (W := W) A)
    Cat.{uPr,uPr})

/-- Use the identity fibre of the actual co-Yoneda inclusion. The counit
of stack evaluation supplies the needed isomorphism, not a definitional equality. -/
theorem tensorPointLift
    (X : DependentOriginationCompletion2.{uPr,uPr,wPr,uPr,uPr} (W := W) A)
    (t : (stackExtension W A G).obj X) :
    ∃ (z : LocalizedContext W) (p : stackPoint W A h z ⟶ X) (y : G.obj ⟨op (op (op z))⟩),
      Nonempty (((stackExtension W A G).map p).toFunctor.obj
        ((repInclusion z G).obj y) ≅ t) := by
  let F := higherStackObjectVal (W := W) A X
  let s : Point F G := t
  let z := s.a.as.unop.unop
  let p := ((densityCone W A h X).app s.a).toFunctor.obj s.x
  refine ⟨z, p, s.y, ⟨?_⟩⟩
  exact ((coneFibre F G s.a).mapIso (densityCounitAt W A h X z s.x)).app s.y

theorem stackLegsCover : LegsCover (stackYoneda W A h) (stackExtension W A G) := by
  intro X t
  obtain ⟨z, p, y, i⟩ := tensorPointLift W A h G X t
  exact ⟨⟨op z⟩, p, (repInclusion z G).obj y, i⟩

theorem stackRestrictionFaithful :
    (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).Faithful :=
  restrictionFaithful _ (stackLegsCover W A h G) V

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

theorem etaLegsCover : LegsCover (eta W A hi hn) (stackExtension W A G) := by
  intro X t
  obtain ⟨z, p, y, i⟩ := tensorPointLift W A (groupoidDescent W A hi hn) G X t
  let c : C := (Localization.Construction.objEquiv W).symm z
  have hc : W.Q.obj c = z := by
    simpa [c] using (Localization.Construction.objEquiv W).apply_symm_apply z
  refine ⟨⟨c⟩, ?_⟩
  change ∃ (q : stackPoint W A (groupoidDescent W A hi hn) (W.Q.obj c) ⟶ X)
    (u : (stackExtension W A G).obj (stackPoint W A (groupoidDescent W A hi hn) (W.Q.obj c))),
    Nonempty (((stackExtension W A G).map q).toFunctor.obj u ≅ t)
  rw [hc]
  exact ⟨p, (repInclusion z G).obj y, i⟩

theorem etaRestrictionFaithful :
    (probeRestriction (eta W A hi hn) (stackExtension W A G) V).Faithful :=
  restrictionFaithful _ (etaLegsCover W A G hi hn) V

theorem etaModificationIsoIff {α β : stackExtension W A G ⟶ V} (m : α ⟶ β) :
    IsIso ((probeRestriction (eta W A hi hn) (stackExtension W A G) V).map m) ↔ IsIso m :=
  ⟨restrictionReflectsIso _ (etaLegsCover W A G hi hn) m, fun h => by letI := h; infer_instance⟩

end RepresentableProbes

section PhysicalDetection
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)
  (V : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks)
    localizedFaceAtlas) Cat.{0,0})

theorem physicalRestrictionFaithful :
    (probeRestriction physicalEta (physicalExtension S D k) V).Faithful :=
  etaRestrictionFaithful physicalMarks localizedFaceAtlas
    ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift) V physicalIso physicalNonempty

theorem physicalModificationIsoIff {α β : physicalExtension S D k ⟶ V} (m : α ⟶ β) :
    IsIso ((probeRestriction physicalEta (physicalExtension S D k) V).map m) ↔ IsIso m :=
  etaModificationIsoIff physicalMarks localizedFaceAtlas
    ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift) V physicalIso physicalNonempty m

end PhysicalDetection

end
#print axioms probeRestriction
#print axioms modificationAt
#print axioms densityPre
#print axioms densityPost
#print axioms densityEvaluation
#print axioms densityAction
#print axioms densitySquareAt
#print axioms densitySquare
#print axioms densityAction_isEquivalence
#print axioms densityCone
#print axioms densityRestriction
#print axioms densityEquivalence
#print axioms densityEquivalence_functor
#print axioms densityCounitAt
#print axioms densityLiftUnique
#print axioms LegsCover
#print axioms legExt
#print axioms restrictionFaithful
#print axioms legIsIso
#print axioms restrictionReflectsIso
#print axioms tensorPointLift
#print axioms stackLegsCover
#print axioms stackRestrictionFaithful
#print axioms etaLegsCover
#print axioms etaRestrictionFaithful
#print axioms etaModificationIsoIff
#print axioms physicalRestrictionFaithful
#print axioms physicalModificationIsoIff
end KUOS.Architecture.DependentOriginationEtaV6
