import KUOS.Architecture.C60PhaseObservationV11
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: base change and simultaneous refinement.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV12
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

open KUOS.Architecture.C60PhaseObservationV11

variable {V W : Opens base60}

def pullAtlas (i : W ⟶ V) (A : OpenAtlas V) : OpenAtlas W where
  idx := A.idx
  chart k := W ⊓ A.chart k
  incl k := infLELeft W (A.chart k)
  covers := by
    change W ≤ ⨆ k, W ⊓ A.chart k
    rw [← inf_iSup_eq]
    exact le_inf le_rfl ((leOfHom i).trans A.covers)

def pullStep (i : W ⟶ V) {A B : OpenAtlas V} (f : A ⟶ B) :
    pullAtlas i A ⟶ pullAtlas i B :=
  ⟨f.pick, fun k => homOfLE (inf_le_inf_left W (leOfHom (f.inc k)))⟩

def pullCover (i : W ⟶ V) : OpenAtlas V ⥤ OpenAtlas W where
  obj := pullAtlas i
  map f := pullStep i f
  map_id _ := by rfl
  map_comp _ _ := by rfl

structure Covered where
  region : Opens base60
  atlas : OpenAtlas region

structure Change (A B : Covered) where
  base : B.region ⟶ A.region
  pick : B.atlas.idx → A.atlas.idx
  inc : ∀ k, B.atlas.chart k ⟶ A.atlas.chart (pick k)

instance coveredCategory : Category Covered where
  Hom := Change
  id A := ⟨𝟙 A.region, id, fun k => 𝟙 (A.atlas.chart k)⟩
  comp f g := ⟨g.base ≫ f.base, f.pick ∘ g.pick, fun k => g.inc k ≫ f.inc (g.pick k)⟩
  id_comp f := by cases f; rfl
  comp_id f := by cases f; rfl
  assoc _ _ _ := by rfl

variable {A B C : LocallyDiscrete Covered}

def locMap (f : A ⟶ B) : families A.as.atlas.chart ⟶ families B.as.atlas.chart :=
  refinement A.as.atlas.chart B.as.atlas.chart f.as.pick f.as.inc

def comparisonChoice (f g : A ⟶ B) : locMap f ≅ locMap g :=
  choiceIso A.as.atlas.chart B.as.atlas.chart f.as.pick f.as.inc g.as.pick g.as.inc

def locComp (f : A ⟶ B) (g : B ⟶ C) :
    (locMap f ≫ locMap g) ≅ locMap (f ≫ g) :=
  compositeIso A.as.atlas.chart B.as.atlas.chart f.as.pick f.as.inc
    C.as.atlas.chart g.as.pick g.as.inc

def varyingLocal : Pseudofunctor (LocallyDiscrete Covered) (Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) where
  obj A := families A.as.atlas.chart
  map f := locMap f
  map₂ {_ _ f g} _ := (comparisonChoice f g).hom
  map₂_id _ := by apply localParallel
  map₂_comp _ _ := by apply localParallel
  mapId A := identityIso A.as.atlas.chart
  mapComp f g := (locComp f g).symm
  map₂_whisker_left := by intros; apply localParallel
  map₂_whisker_right _ _ := by apply localParallel
  map₂_associator _ _ _ := by apply localParallel
  map₂_left_unitor _ := by apply localParallel
  map₂_right_unitor _ := by apply localParallel

def baseMap (i : W ⟶ V) :
    Bicategory.yoneda₀ (sectionStack V) ⟶ Bicategory.yoneda₀ (sectionStack W) :=
  Bicategory.yoneda.map (restrictStack i)

def varyingGlobal : Pseudofunctor (LocallyDiscrete Covered) (Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) where
  obj A := Bicategory.yoneda₀ (sectionStack A.as.region)
  map f := baseMap f.as.base
  map₂ {a b f g} e := eqToHom (congrArg
    (fun k : a ⟶ b => baseMap k.as.base) (LocallyDiscrete.eq_of_hom e))
  map₂_id _ := by apply globalParallel
  map₂_comp _ _ := by apply globalParallel
  mapId A := by
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
    exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))
  mapComp f g := by
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
    exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))
  map₂_whisker_left := by intros; apply globalParallel
  map₂_whisker_right _ _ := by apply globalParallel
  map₂_associator _ _ _ := by apply globalParallel
  map₂_left_unitor _ := by apply globalParallel
  map₂_right_unitor _ := by apply globalParallel

def fiberEq (A : LocallyDiscrete Covered) :
    Bicategory.Equivalence (varyingGlobal.obj A) (varyingLocal.obj A) :=
  atAtlas (V := A.as.region) ⟨A.as.atlas⟩

def changeSquare (f : A ⟶ B) :
    (varyingGlobal.map f ≫ (fiberEq B).hom) ≅ ((fiberEq A).hom ≫ varyingLocal.map f) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro x k
  exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))

def varyingDescent : varyingGlobal ⟶ varyingLocal where
  app A := (fiberEq A).hom
  naturality f := changeSquare f
  naturality_naturality _ := by apply localParallel
  naturality_id _ := by apply localParallel
  naturality_comp _ _ := by apply localParallel

def varyingAssembly : varyingLocal ⟶ varyingGlobal where
  app A := (fiberEq A).inv
  naturality {A B} f := by
    let a := fiberEq A
    let b := fiberEq B
    let p := varyingLocal.map f
    let q := varyingGlobal.map f
    let t : p ≅ (a.inv ≫ (q ≫ b.hom)) :=
      (λ_ p).symm ≪≫ (Bicategory.postcomp (varyingLocal.obj A) p).mapIso a.counit.symm ≪≫
      (α_ a.inv a.hom p) ≪≫
      (Bicategory.precomp (varyingLocal.obj B) a.inv).mapIso (changeSquare f).symm
    let u : ((q ≫ b.hom) ≫ b.inv) ≅ q :=
      (α_ q b.hom b.inv) ≪≫
      (Bicategory.precomp (varyingGlobal.obj B) q).mapIso b.unit.symm ≪≫ ρ_ q
    exact (Bicategory.postcomp (varyingLocal.obj A) b.inv).mapIso t ≪≫
      (α_ a.inv (q ≫ b.hom) b.inv) ≪≫
      (Bicategory.precomp (varyingGlobal.obj B) a.inv).mapIso u
  naturality_naturality _ := by apply globalParallel
  naturality_id _ := by apply globalParallel
  naturality_comp _ _ := by apply globalParallel

def varyingEquivalence : Bicategory.Equivalence varyingGlobal varyingLocal := by
  let u : 𝟙 varyingGlobal ≅ (varyingDescent ≫ varyingAssembly) :=
    Pseudofunctor.StrongTrans.isoMk (fun A => (fiberEq A).unit) (by intros; apply globalParallel)
  let c : (varyingAssembly ≫ varyingDescent) ≅ 𝟙 varyingLocal :=
    Pseudofunctor.StrongTrans.isoMk (fun A => (fiberEq A).counit) (by intros; apply localParallel)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := varyingDescent) (g := varyingAssembly) u c

variable {F G : (Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0})}
def PreservesAcross (R : InternalRing V F) (S : InternalRing W G) (f : F ⟶ G) : Prop :=
  ∀ (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (a b : P ⟶ F),
    Nonempty ((R.plusAt a b ≫ f) ≅ S.plusAt (a ≫ f) (b ≫ f)) ∧
    Nonempty ((R.timesAt a b ≫ f) ≅ S.timesAt (a ≫ f) (b ≫ f)) ∧
    Nonempty ((R.negAt a ≫ f) ≅ S.negAt (a ≫ f)) ∧
    Nonempty ((R.zeroAt P ≫ f) ≅ S.zeroAt P) ∧
    Nonempty ((R.oneAt P ≫ f) ≅ S.oneAt P)

theorem sameRegion (R : InternalRing V F) (S : InternalRing V G) (f : F ⟶ G) :
    PreservesAcross R S f ↔ Preserves V R S f := Iff.rfl

def baseOp (i : W ⟶ V) {P : (Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0})} (n : Fin 5)
    (a b : P ⟶ Bicategory.yoneda₀ (sectionStack V)) :
    (globalOp V n a b ≫ baseMap i) ≅ globalOp W n (a ≫ baseMap i) (b ≫ baseMap i) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
  apply Cat.Hom.isoMk
  refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
  exact Classical.choice (calcRestrict i n ((a.app Z).toFunctor.obj x) ((b.app Z).toFunctor.obj x))

theorem basePreserves (i : W ⟶ V) :
    PreservesAcross (observationObject V) (observationObject W) (baseMap i) := by
  intro P a b
  refine ⟨⟨baseOp i 0 a b⟩, ⟨baseOp i 1 a b⟩, ⟨baseOp i 2 a a⟩, ?_, ?_⟩
  all_goals
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
    apply Cat.Hom.isoMk
    refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
    exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))

def locRing (A : LocallyDiscrete Covered) : InternalRing A.as.region (varyingLocal.obj A) :=
  chartRing (V := A.as.region) ⟨A.as.atlas⟩

theorem locPreserves (f : A ⟶ B) :
    PreservesAcross (locRing A) (locRing B) (varyingLocal.map f) := by
  intro P a b
  let t := opIso A.as.atlas.chart B.as.atlas.chart f.as.pick f.as.inc (P := P)
  refine ⟨⟨t 0 a b⟩, ⟨t 1 a b⟩, ⟨t 2 a a⟩, ?_, ?_⟩
  all_goals
    constructor
    refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
    apply componentIso
    intro x k
    exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))

def varyingRingEquivalence :
    { e : Bicategory.Equivalence varyingGlobal varyingLocal //
      ∀ (A : LocallyDiscrete Covered), PreservesAcross (observationObject A.as.region) (locRing A) (e.hom.app A) ∧
        PreservesAcross (locRing A) (observationObject A.as.region) (e.inv.app A) } :=
  ⟨varyingEquivalence, fun A =>
    (allRingCovers A.as.region).property ⟨A.as.atlas⟩⟩

def bundle (U : OpenAtlas V) : LocallyDiscrete Covered := ⟨⟨V, U⟩⟩

def along (i : W ⟶ V) (U : OpenAtlas V) : bundle U ⟶ bundle (pullAtlas i U) :=
  ⟨⟨i, id, fun k => infLERight W (U.chart k)⟩⟩

def vertical {U T : OpenAtlas V} (f : U ⟶ T) : bundle U ⟶ bundle T :=
  ⟨⟨𝟙 V, f.pick, f.inc⟩⟩

def mixedIso (i : W ⟶ V) {U T : OpenAtlas V} (f : U ⟶ T) :
    (locMap (vertical f) ≫ locMap (along i T)) ≅
      (locMap (along i U) ≫ locMap (vertical ((pullCover i).map f))) :=
  locComp (vertical f) (along i T) ≪≫
    comparisonChoice (vertical f ≫ along i T) (along i U ≫ vertical ((pullCover i).map f)) ≪≫
    (locComp (along i U) (vertical ((pullCover i).map f))).symm

theorem mixedChoice (i : W ⟶ V) {U T : OpenAtlas V} (f g : U ⟶ T) :
    ((comparisonChoice (vertical f) (vertical g)).hom ▷ locMap (along i T)) ≫
      (mixedIso i g).hom =
    (mixedIso i f).hom ≫ (locMap (along i U) ◁
      (comparisonChoice (vertical ((pullCover i).map f)) (vertical ((pullCover i).map g))).hom) := by
  apply localParallel

theorem pullbackSquare (i : W ⟶ V) (U : OpenAtlas V) :
    let e := varyingRingEquivalence.val
    PreservesAcross (observationObject V) (observationObject W) (baseMap i) ∧
    PreservesAcross (locRing (bundle U)) (locRing (bundle (pullAtlas i U))) (locMap (along i U)) ∧
    Nonempty ((baseMap i ≫ e.hom.app (bundle (pullAtlas i U))) ≅
      (e.hom.app (bundle U) ≫ locMap (along i U))) :=
  ⟨basePreserves i, locPreserves (along i U), ⟨changeSquare (along i U)⟩⟩

end
#print axioms pullAtlas
#print axioms pullStep
#print axioms pullCover
#print axioms Covered
#print axioms Change
#print axioms coveredCategory
#print axioms locMap
#print axioms comparisonChoice
#print axioms locComp
#print axioms varyingLocal
#print axioms baseMap
#print axioms varyingGlobal
#print axioms fiberEq
#print axioms changeSquare
#print axioms varyingDescent
#print axioms varyingAssembly
#print axioms varyingEquivalence
#print axioms PreservesAcross
#print axioms sameRegion
#print axioms baseOp
#print axioms basePreserves
#print axioms locRing
#print axioms locPreserves
#print axioms varyingRingEquivalence
#print axioms bundle
#print axioms along
#print axioms vertical
#print axioms mixedIso
#print axioms mixedChoice
#print axioms pullbackSquare
end KUOS.Architecture.C60PhaseObservationV12
