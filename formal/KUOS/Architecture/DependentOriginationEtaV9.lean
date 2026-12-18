import KUOS.Architecture.DependentOriginationEtaV8
import KUOS.Architecture.DependentOriginationEtaV7

/-!
# Global and pointwise left pseudo-Kan extension along stack Yoneda

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.DependentOriginationEtaV9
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
set_option maxHeartbeats 128000000
noncomputable section

section Cone
universe u
variable {L : Type u} [Category.{u} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u})
  {B : Cat.{u,u}} (T : X ⟶ homDiagram G B) (Z : Cat.{u,u})

/-- The actual comparison on functors and natural transformations. -/
def coneComparison : (B ⥤ Z) ⥤ (X ⟶ homDiagram G Z) where
  obj F := T ≫ postDiagram G F
  map m := T ◁ postCell G m
  map_id _ := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    rfl
  map_comp _ _ := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    rfl

def compareRealization :
    (CategoryTheory.Functor.whiskeringLeft (tensor X G) B Z).obj (realize T) ⋙
      restrictFunctor X G Z ≅ coneComparison X G T Z := by
  refine NatIso.ofComponents (fun F =>
    (restrictPost X G F).app (realize T) ≪≫
      Bicategory.whiskerRightIso (weightCounitAt X G B T) (postDiagram G F)) ?_
  intro F H m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let t := ((T.app a).toFunctor.obj x).obj y
  change m.app t ≫ 𝟙 _ ≫ H.map (𝟙 t) = (𝟙 _ ≫ F.map (𝟙 t)) ≫ m.app t
  simp only [CategoryTheory.Functor.map_id, Category.id_comp, Category.comp_id]

theorem comparisonOfRealization (e : (realize T).IsEquivalence) :
    (coneComparison X G T Z).IsEquivalence := by
  letI := e
  let j := ((realize T).asEquivalence.congrLeft (E := Z)).symm.trans
    (weightEquivalence X G Z)
  exact (CategoryTheory.Functor.isEquivalence_iff_of_iso
    (compareRealization X G T Z)).mp (show j.functor.IsEquivalence by infer_instance)

end Cone

section Kan
universe uLC wLC
variable {C : Type uLC} [Category.{uLC} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uLC,uLC,wLC} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uLC,uLC})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A) Cat.{uLC,uLC})
  (X : (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A))

/-- The unit is a coherent equivalence on the localized indexing category. -/
def lanUnit : Bicategory.Equivalence (indexedDiagram W G) ((stackYoneda W A h).comp (stackExtension W A G)) := by
  let e : HigherPointwiseEquivalenceComparison (Context := (LocalizedContext W)ᵒᵖ)
      (indexedDiagram W G) ((stackYoneda W A h).comp (stackExtension W A G)) :=
    ⟨(coYonedaStrong W A h G), fun t => coYonedaStrong_isEquivalence W A h G ⟨t⟩⟩
  let i := pointwiseComparisonToCoherentEquivalence e
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := (coYonedaStrong W A h G))
    (g := i.backward.comparison) i.unit i.counit

def globalLan : CategoryTheory.Equivalence ((stackExtension W A G) ⟶ V)
    (indexedDiagram W G ⟶ (stackYoneda W A h).comp V) :=
  (stackRestrictionEquivalence W A h G V).trans
    (densityPre (lanUnit W A h G) ((stackYoneda W A h).comp V))

theorem globalLan_functor : (globalLan W A h G V).functor =
    probeRestriction (stackYoneda W A h) (stackExtension W A G) V ⋙ Bicategory.precomp ((stackYoneda W A h).comp V) (coYonedaStrong W A h G) := rfl

def lanCone : (localizedNerve W A h X) ⟶ homDiagram G ((stackExtension W A G).obj X) :=
  legCone W A h G (stackExtension W A G) (coYonedaStrong W A h G) X

/-- The very cone induced by the global unit realizes to nerve evaluation. -/
def lanRealization : realize (lanCone W A h G X) ≅ (stackExtensionAtNerve W A G h X).functor := by
  let H := realize (lanCone W A h G X)
  let J := (stackExtensionAtNerve W A G h X).functor
  let m : H ⟶ J := by
    refine tensorNatural (localizedNerve W A h X) G (T := (stackExtension W A G).obj X) H J
      (fun a p y => 𝟙 (H.obj (pt (localizedNerve W A h X) G a p y))) ?_ ?_ ?_
    · intro a p q s y
      exact (Category.comp_id _).trans (Category.id_comp _).symm
    · intro a p y z k
      exact (Category.comp_id _).trans (Category.id_comp _).symm
    · intro a b f p y
      let u := f.as.unop.unop
      let g := stackArrow W A h u
      let t := ((coYonedaStrong W A h G).app ⟨b.as.unop⟩).toFunctor.obj y
      change (((stackExtension W A G).mapComp g p).hom.toNatTrans.app t ≫
        (tensorLeftMap G p.hom).map ((repInclusionPre G u).hom.app y)) ≫ 𝟙 _ =
        𝟙 _ ≫ (tensorLeftMap G (nerveEvaluation W A h X)).map
          (crossLeg (localizedNerve W A h X) G u.op.op.toLoc p y)
      rw [Category.comp_id, Category.id_comp, extensionCompAt W A G g p t,
        Category.id_comp, nerveCross W A h G X u p y]
  refine NatIso.ofComponents (fun t => Iso.refl (H.obj t)) ?_
  intro a b k
  exact m.naturality k

theorem lanRealizationIsEquivalence : (realize (lanCone W A h G X)).IsEquivalence :=
  (CategoryTheory.Functor.isEquivalence_iff_of_iso (lanRealization W A h G X)).mpr
    (by infer_instance)

variable (Z : Cat.{uLC,uLC})

def pointwiseLan : CategoryTheory.Equivalence ((stackExtension W A G).obj X ⥤ Z) ((localizedNerve W A h X) ⟶ homDiagram G Z) := by
  letI := comparisonOfRealization (localizedNerve W A h X) G (lanCone W A h G X) Z (lanRealizationIsEquivalence W A h G X)
  exact (coneComparison (localizedNerve W A h X) G (lanCone W A h G X) Z).asEquivalence

theorem pointwiseLan_obj (F : (stackExtension W A G).obj X ⥤ Z) :
    (pointwiseLan W A h G X Z).functor.obj F = (lanCone W A h G X) ≫ postDiagram G F := rfl

theorem pointwiseLan_map {F H : (stackExtension W A G).obj X ⥤ Z} (m : F ⟶ H) :
    (pointwiseLan W A h G X Z).functor.map m = (lanCone W A h G X) ◁ postCell G m := rfl

end Kan

section PhysicalUniversality
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalLanRealization
    (X : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas) :
    (realize (lanCone physicalMarks localizedFaceAtlas
      (groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty)
      ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
        (physicalLift S D k).lift) X)).IsEquivalence :=
  lanRealizationIsEquivalence _ _ _ _ X

end PhysicalUniversality
end
#print axioms coneComparison
#print axioms compareRealization
#print axioms comparisonOfRealization
#print axioms lanUnit
#print axioms globalLan
#print axioms globalLan_functor
#print axioms lanCone
#print axioms lanRealization
#print axioms lanRealizationIsEquivalence
#print axioms pointwiseLan
#print axioms pointwiseLan_obj
#print axioms pointwiseLan_map
#print axioms physicalLanRealization
end KUOS.Architecture.DependentOriginationEtaV9
