import KUOS.Architecture.C60PhaseObservationV10
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: coherent descent over all small covers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV11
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

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

structure OpenAtlas (V : Opens base60) where
  idx : Type
  chart : idx → Opens base60
  incl : ∀ i, chart i ⟶ V
  covers : V ≤ iSup chart

variable {V : Opens base60}

structure Step (A B : OpenAtlas V) where
  pick : B.idx → A.idx
  inc : ∀ k, B.chart k ⟶ A.chart (pick k)

instance atlasCategory (V : Opens base60) : Category (OpenAtlas V) where
  Hom := Step
  id A := ⟨id, fun i => 𝟙 (A.chart i)⟩
  comp f g := ⟨f.pick ∘ g.pick, fun k => g.inc k ≫ f.inc (g.pick k)⟩
  id_comp f := by cases f; rfl
  comp_id f := by cases f; rfl
  assoc _ _ _ := by rfl

variable {A B C : LocallyDiscrete (OpenAtlas V)}

def transportFamily (f : A ⟶ B) : families A.as.chart ⟶ families B.as.chart :=
  refinement A.as.chart B.as.chart f.as.pick f.as.inc

def changePick (f g : A ⟶ B) : transportFamily f ≅ transportFamily g :=
  choiceIso A.as.chart B.as.chart f.as.pick f.as.inc g.as.pick g.as.inc

def transportComp (f : A ⟶ B) (g : B ⟶ C) :
    (transportFamily f ≫ transportFamily g) ≅ transportFamily (f ≫ g) :=
  compositeIso A.as.chart B.as.chart f.as.pick f.as.inc C.as.chart g.as.pick g.as.inc

def descentDiagram (V : Opens base60) :
    Pseudofunctor (LocallyDiscrete (OpenAtlas V)) (Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) where
  obj A := families A.as.chart
  map f := transportFamily f
  map₂ {_ _ f g} _ := (changePick f g).hom
  map₂_id _ := by apply localParallel
  map₂_comp _ _ := by apply localParallel
  mapId A := identityIso A.as.chart
  mapComp f g := (transportComp f g).symm
  map₂_whisker_left := by intros; apply localParallel
  map₂_whisker_right _ _ := by apply localParallel
  map₂_associator _ _ _ := by apply localParallel
  map₂_left_unitor _ := by apply localParallel
  map₂_right_unitor _ := by apply localParallel

def globalDiagram (V : Opens base60) :
    Pseudofunctor (LocallyDiscrete (OpenAtlas V)) (Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) where
  obj _ := Bicategory.yoneda₀ (sectionStack V)
  map _ := 𝟙 _
  map₂ _ := 𝟙 _
  map₂_id _ := by apply globalParallel
  map₂_comp _ _ := by apply globalParallel
  mapId _ := Iso.refl _
  mapComp _ _ := (λ_ (𝟙 (Bicategory.yoneda₀ (sectionStack V)))).symm
  map₂_whisker_left := by intros; apply globalParallel
  map₂_whisker_right _ _ := by apply globalParallel
  map₂_associator _ _ _ := by apply globalParallel
  map₂_left_unitor _ := by apply globalParallel
  map₂_right_unitor _ := by apply globalParallel

def atAtlas (A : LocallyDiscrete (OpenAtlas V)) :
    Bicategory.Equivalence (Bicategory.yoneda₀ (sectionStack V)) (families A.as.chart) :=
  (ringDescent A.as.chart V A.as.incl A.as.covers).val

def descend (V : Opens base60) : globalDiagram V ⟶ descentDiagram V where
  app A := (atAtlas A).hom
  naturality {A B} f :=
    (λ_ (atAtlas B).hom) ≪≫
      (triangleIso A.as.chart B.as.chart f.as.pick f.as.inc V A.as.incl A.as.covers
        B.as.incl B.as.covers).symm
  naturality_naturality _ := by apply localParallel
  naturality_id _ := by apply localParallel
  naturality_comp _ _ := by apply localParallel

def assemble (V : Opens base60) : descentDiagram V ⟶ globalDiagram V where
  app A := (atAtlas A).inv
  naturality {A B} f := by
    let a := (atAtlas A).inv
    let b := atAtlas B
    exact (Bicategory.postcomp (families A.as.chart) b.inv).mapIso
      (viaGlobal A.as.chart B.as.chart f.as.pick f.as.inc V A.as.incl A.as.covers
        B.as.incl B.as.covers) ≪≫
      (α_ a b.hom b.inv) ≪≫
      (Bicategory.precomp (Bicategory.yoneda₀ (sectionStack V)) a).mapIso b.unit.symm
  naturality_naturality _ := by apply globalParallel
  naturality_id _ := by apply globalParallel
  naturality_comp _ _ := by apply globalParallel

def allCovers (V : Opens base60) :
    Bicategory.Equivalence (globalDiagram V) (descentDiagram V) := by
  let u : 𝟙 (globalDiagram V) ≅ (descend V ≫ assemble V) :=
    Pseudofunctor.StrongTrans.isoMk (fun A => (atAtlas A).unit)
      (by intros; apply globalParallel)
  let c : (assemble V ≫ descend V) ≅ 𝟙 (descentDiagram V) :=
    Pseudofunctor.StrongTrans.isoMk (fun A => (atAtlas A).counit)
      (by intros; apply localParallel)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := descend V) (g := assemble V) u c

theorem pickCocycle (f g k : A ⟶ B) :
    (changePick f g).hom ≫ (changePick g k).hom = (changePick f k).hom := by
  apply localParallel

theorem pickHorizontal (f f' : A ⟶ B) (g g' : B ⟶ C) :
    ((changePick f f').hom ▷ transportFamily g) ≫
      (transportFamily f' ◁ (changePick g g').hom) ≫ (transportComp f' g').hom =
    (transportComp f g).hom ≫ (changePick (f ≫ g) (f' ≫ g')).hom := by
  apply localParallel

theorem pickDescent (f g : A ⟶ B) :
    ((descend V).naturality f).hom ≫ ((descend V).app A ◁ (changePick f g).hom) =
      ((descend V).naturality g).hom := by
  apply localParallel

def chartRing (A : LocallyDiscrete (OpenAtlas V)) :
    InternalRing V ((descentDiagram V).obj A) :=
  descentObject A.as.chart V A.as.incl A.as.covers

theorem allMaps (f : A ⟶ B) :
    ∃ e : Bicategory.Equivalence ((descentDiagram V).obj A) ((descentDiagram V).obj B),
      e.hom = (descentDiagram V).map f ∧
      Preserves V (chartRing A) (chartRing B) e.hom ∧
      Preserves V (chartRing B) (chartRing A) e.inv := by
  let p := ringRefinement A.as.chart B.as.chart f.as.pick f.as.inc V A.as.incl
    A.as.covers B.as.incl B.as.covers
  exact ⟨p.val, p.property⟩

def allRingCovers (V : Opens base60) :
    { e : Bicategory.Equivalence (globalDiagram V) (descentDiagram V) //
      ∀ A, Preserves V (observationObject V) (chartRing A) (e.hom.app A) ∧
        Preserves V (chartRing A) (observationObject V) (e.inv.app A) } :=
  ⟨allCovers V, fun A => descentPreserves A.as.chart V A.as.incl A.as.covers⟩

theorem allRingTransport (f : A ⟶ B) :
    Preserves V (chartRing A) (chartRing B) ((descentDiagram V).map f) ∧
    Nonempty ((((allRingCovers V).val.hom.app A) ≫ (descentDiagram V).map f) ≅
      (allRingCovers V).val.hom.app B) := by
  obtain ⟨e, he, hp, _⟩ := allMaps f
  exact ⟨he ▸ hp, ⟨triangleIso A.as.chart B.as.chart f.as.pick f.as.inc V
    A.as.incl A.as.covers B.as.incl B.as.covers⟩⟩

end
#print axioms OpenAtlas
#print axioms Step
#print axioms atlasCategory
#print axioms transportFamily
#print axioms changePick
#print axioms transportComp
#print axioms descentDiagram
#print axioms globalDiagram
#print axioms atAtlas
#print axioms descend
#print axioms assemble
#print axioms allCovers
#print axioms pickCocycle
#print axioms pickHorizontal
#print axioms pickDescent
#print axioms chartRing
#print axioms allMaps
#print axioms allRingCovers
#print axioms allRingTransport
end KUOS.Architecture.C60PhaseObservationV11
