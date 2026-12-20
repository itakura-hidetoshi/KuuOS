import KUOS.Architecture.C60PhaseObservationV5
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: pseudonatural descent in the source stack.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV6
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 128000000
set_option maxRecDepth 32768
noncomputable section

variable {ι : Type} (U : ι → Opens base60) (V : Opens base60)
  (j : ∀ i, U i ⟶ V) (cover : V ≤ iSup U)
  {X Y : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ}

theorem familyThin {Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)}
    {a b : (compatibleFamily Z U).FullSubcategory} (m n : a ⟶ b) : m = n := by
  apply InducedCategory.hom_ext
  funext i
  apply targetThin

theorem familyCellExt {Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)} {C : Cat.{0,0}}
    {F G : C ⟶ Cat.of (compatibleFamily Z U).FullSubcategory} (m n : F ⟶ G) : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  apply familyThin

def componentIso {Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)} {C : Cat.{0,0}}
    {F G : C ⟶ Cat.of (compatibleFamily Z U).FullSubcategory}
    (e : ∀ (a : C) (i : ι), (F.toFunctor.obj a).obj i ≅ (G.toFunctor.obj a).obj i) :
    F ≅ G := by
  apply Cat.Hom.isoMk
  refine NatIso.ofComponents (fun a => ?_) (by intros; apply familyThin)
  apply ObjectProperty.isoMk
  exact CategoryTheory.Pi.isoMk (e a)

theorem pullCompatible (f : X ⟶ Y) (a : (compatibleFamily X.unop U).FullSubcategory) :
    compatibleFamily Y.unop U (fun i => f.unop ≫ a.obj i) := by
  intro i k
  obtain ⟨e⟩ := a.property i k
  exact ⟨(α_ f.unop (a.obj i) (restrictStack (infLELeft (U i) (U k)))) ≪≫
    (Bicategory.precomp (sectionStack (U i ⊓ U k)) f.unop).mapIso e ≪≫
    (α_ f.unop (a.obj k) (restrictStack (infLERight (U i) (U k)))).symm⟩

def pull (f : X ⟶ Y) :
    (compatibleFamily X.unop U).FullSubcategory ⥤ (compatibleFamily Y.unop U).FullSubcategory where
  obj a := ⟨fun i => f.unop ≫ a.obj i, pullCompatible U f a⟩
  map m := ⟨fun i => f.unop ◁ (m.hom i)⟩
  map_id _ := by apply familyThin
  map_comp _ _ := by apply familyThin

def pullCell {f g : X ⟶ Y} (e : f ⟶ g) : pull U f ⟶ pull U g where
  app a := ⟨fun i => ((Bicategory.yoneda₀ (sectionStack (U i))).map₂ e).toNatTrans.app (a.obj i)⟩
  naturality _ _ _ := by apply familyThin

def families : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0} where
  obj Z := Cat.of (compatibleFamily Z.unop U).FullSubcategory
  map f := (pull U f).toCatHom
  map₂ e := (pullCell U e).toCatHom₂
  map₂_id _ := by apply familyCellExt
  map₂_comp _ _ := by apply familyCellExt
  mapId Z := by
    apply componentIso
    intro a i
    exact λ_ (a.obj i)
  mapComp f g := by
    apply componentIso
    intro a i
    exact α_ g.unop f.unop (a.obj i)
  map₂_whisker_left := by intros; apply familyCellExt
  map₂_whisker_right _ _ := by apply familyCellExt
  map₂_associator _ _ _ := by apply familyCellExt
  map₂_left_unitor _ := by apply familyCellExt
  map₂_right_unitor _ := by apply familyCellExt

def comparison : Bicategory.yoneda₀ (sectionStack V) ⟶ families U where
  app Z := (compareFamily Z.unop U V j).toCatHom
  naturality f := by
    apply componentIso
    intro a i
    exact α_ f.unop a (restrictStack (j i))
  naturality_naturality _ := by apply familyCellExt
  naturality_id _ := by apply familyCellExt
  naturality_comp _ _ := by apply familyCellExt

include cover in
theorem comparisonEquivalence (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ) :
    ((comparison U V j).app Z).toFunctor.IsEquivalence :=
  descentFamily Z.unop U V j cover

def represented (h : V ≤ iSup U) :
    Bicategory.Equivalence (Bicategory.yoneda₀ (sectionStack V)) (families U) :=
  promote (comparison U V j) (comparisonEquivalence U V j h)

theorem representedHom (h : V ≤ iSup U) :
    (represented U V j h).hom = comparison U V j :=
  promote_hom (comparison U V j) (comparisonEquivalence U V j h)

theorem representedAt (h : V ≤ iSup U) (Z : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) :
    ((represented U V j h).hom.app (op Z)).toFunctor = compareFamily Z U V j := rfl

end
#print axioms familyThin
#print axioms familyCellExt
#print axioms componentIso
#print axioms pullCompatible
#print axioms pull
#print axioms pullCell
#print axioms families
#print axioms comparison
#print axioms comparisonEquivalence
#print axioms represented
#print axioms representedHom
#print axioms representedAt
end KUOS.Architecture.C60PhaseObservationV6
