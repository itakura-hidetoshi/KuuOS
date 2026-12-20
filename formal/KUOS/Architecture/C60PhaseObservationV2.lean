import KUOS.Architecture.C60PhaseObservationV1

/-! Restrictions on C60 observation stacks and joint detection after physical evaluation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV2
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PhaseObservationV1
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationHigherStackCarrierV2_9

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 16000000
set_option maxRecDepth 16384
noncomputable section

variable {U V W : Opens base60}

/-- Underlying discrete functor of the original restriction ring homomorphism. -/
def fibreMap (i : V ⟶ U) :
    Discrete (ringSheaf.obj.obj (op U)) ⥤ Discrete (ringSheaf.obj.obj (op V)) :=
  Discrete.functor (fun x : ringSheaf.obj.obj (op U) =>
    Discrete.mk (ringSheaf.obj.map i.op x))

def restrictSystem (i : V ⟶ U) : sectionSystem U ⟶ sectionSystem V where
  app _ := (fibreMap i).toCatHom
  naturality _ := by apply repCatIso; intro x; rfl
  naturality_naturality _ := by apply repCellExt
  naturality_id _ := by apply repCellExt
  naturality_comp _ _ := by apply repCellExt

def restrictStack (i : V ⟶ U) : sectionStack U ⟶ sectionStack V :=
  completion2MkHom (W := physicalMarks) localizedFaceAtlas
    (X := sectionStack U) (Y := sectionStack V) (restrictSystem i)

/-- Only modifications of these discrete systems are thin. -/
theorem restrictionExt {a b : sectionStack U ⟶ sectionStack V} (m n : a ⟶ b) : m = n := by
  apply InducedBicategory.hom₂_ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro t
  apply repCellExt

def restrictId (U : Opens base60) : restrictStack (𝟙 U) ≅ 𝟙 (sectionStack U) := by
  apply InducedBicategory.isoMk
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => ?_) ?_
  · apply repCatIso
    intro x
    rfl
  · intros
    apply repCellExt

def restrictComp (i : V ⟶ U) (j : W ⟶ V) :
    restrictStack (j ≫ i) ≅ restrictStack i ≫ restrictStack j := by
  apply InducedBicategory.isoMk
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => ?_) ?_
  · apply repCatIso
    intro x
    rfl
  · intros
    apply repCellExt

def openDiagram : Pseudofunctor (LocallyDiscrete (Opens base60)ᵒᵖ)
    (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas) where
  obj t := sectionStack t.as.unop
  map f := restrictStack f.as.unop
  map₂ {a b f g} e := eqToHom (congrArg
    (fun k : a ⟶ b => restrictStack k.as.unop) (LocallyDiscrete.eq_of_hom e))
  map₂_id _ := by apply restrictionExt
  map₂_comp _ _ := by apply restrictionExt
  mapId t := restrictId t.as.unop
  mapComp f g := restrictComp f.as.unop g.as.unop
  map₂_whisker_left := by intros; apply restrictionExt
  map₂_whisker_right _ _ := by apply restrictionExt
  map₂_associator _ _ _ := by apply restrictionExt
  map₂_left_unitor _ := by apply restrictionExt
  map₂_right_unitor _ := by apply restrictionExt

def evaluationSquare (s : Site) (i : V ⟶ U) :
    Bicategory.postcomp (physicalEta.obj ⟨s⟩) (restrictStack i) ⋙
      (sectionEvaluation s V).functor ≅
    (sectionEvaluation s U).functor ⋙ fibreMap i :=
  etaEvaluationPost physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    (sectionStack U) s (Y := sectionStack V) (restrictStack i)

theorem evaluateRestrict (s : Site) (i : V ⟶ U)
    (a : physicalEta.obj ⟨s⟩ ⟶ sectionStack U) :
    ((sectionEvaluation s V).functor.obj (a ≫ restrictStack i)).as =
      ringSheaf.obj.map i.op ((sectionEvaluation s U).functor.obj a).as :=
  Discrete.eq_of_hom ((evaluationSquare s i).hom.app a)

theorem evalDetect (s : Site) (U : Opens base60)
    (a b : physicalEta.obj ⟨s⟩ ⟶ sectionStack U) :
    Nonempty (a ≅ b) ↔
      ((sectionEvaluation s U).functor.obj a).as =
        ((sectionEvaluation s U).functor.obj b).as := by
  let e := sectionEvaluation s U
  constructor
  · rintro ⟨i⟩
    exact Discrete.eq_of_hom (e.functor.map i.hom)
  · intro h
    have k : e.functor.obj a = e.functor.obj b := Discrete.ext h
    exact ⟨e.unitIso.app a ≪≫ e.inverse.mapIso (eqToIso k) ≪≫ (e.unitIso.app b).symm⟩

theorem localTest (s : Site) (i : V ⟶ U)
    (a b : physicalEta.obj ⟨s⟩ ⟶ sectionStack U) :
    Nonempty ((a ≫ restrictStack i) ≅ (b ≫ restrictStack i)) ↔
      ringSheaf.obj.map i.op ((sectionEvaluation s U).functor.obj a).as =
      ringSheaf.obj.map i.op ((sectionEvaluation s U).functor.obj b).as := by
  rw [evalDetect s V, evaluateRestrict, evaluateRestrict]

/-- Any two DO probes are isomorphic exactly when all twelve restrictions are. -/
theorem jointDetection (s : Site) (g : NativeC60FivePhaseGauge)
    (a b : physicalEta.obj ⟨s⟩ ⟶ sectionStack ⊤) :
    Nonempty (a ≅ b) ↔ ∀ v : Vertex,
      let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
      Nonempty ((a ≫ restrictStack i) ≅ (b ≫ restrictStack i)) := by
  let x := ((sectionEvaluation s ⊤).functor.obj a).as
  let y := ((sectionEvaluation s ⊤).functor.obj b).as
  rw [evalDetect s ⊤]
  change x = y ↔ _
  rw [← detect s ⊤ x y, globalTest s g x y]
  apply forall_congr'
  intro v
  let i : support (.face (.pentagon v)) ⟶ ⊤ := homOfLE le_top
  exact (readChart g v).injective.eq_iff.trans (localTest s i a b).symm

end
#print axioms fibreMap
#print axioms restrictSystem
#print axioms restrictStack
#print axioms restrictionExt
#print axioms restrictId
#print axioms restrictComp
#print axioms openDiagram
#print axioms evaluationSquare
#print axioms evaluateRestrict
#print axioms evalDetect
#print axioms localTest
#print axioms jointDetection
end KUOS.Architecture.C60PhaseObservationV2
