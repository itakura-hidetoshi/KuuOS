import KUOS.Architecture.C60PhaseObservationV9
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: restriction along cover refinements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV10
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


variable {ι κ τ : Type} (U : ι → Opens base60) (W : κ → Opens base60)
  (r : κ → ι) (d : ∀ k, W k ⟶ U (r k))
  {X : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)} {P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}}

theorem overlap (a : (compatibleFamily X U).FullSubcategory)
    (i l : ι) {T : Opens base60} (p : T ⟶ U i) (q : T ⟶ U l) :
    Nonempty ((a.obj i ≫ restrictStack p) ≅ (a.obj l ≫ restrictStack q)) := by
  let m : T ⟶ U i ⊓ U l := homOfLE (le_inf (leOfHom p) (leOfHom q))
  obtain ⟨e⟩ := a.property i l
  let b := (Bicategory.postcomp X (restrictStack m)).mapIso e
  exact (sectionTest _ _).mpr ((sectionTest _ _).mp ⟨b⟩)

theorem refinedCompatible (a : (compatibleFamily X U).FullSubcategory) :
    compatibleFamily X W (fun k => a.obj (r k) ≫ restrictStack (d k)) := by
  intro k l
  exact (sectionTest _ _).mpr ((sectionTest _ _).mp (overlap U a (r k) (r l)
    (infLELeft (W k) (W l) ≫ d k) (infLERight (W k) (W l) ≫ d l)))

def refineApp (X : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) :
    (compatibleFamily X U).FullSubcategory ⥤ (compatibleFamily X W).FullSubcategory where
  obj a := ⟨fun k => a.obj (r k) ≫ restrictStack (d k), refinedCompatible U W r d a⟩
  map m := ⟨fun k => m.hom (r k) ▷ restrictStack (d k)⟩
  map_id _ := by apply familyThin
  map_comp _ _ := by apply familyThin

def refinement : families U ⟶ families W where
  app Z := (refineApp U W r d Z.unop).toCatHom
  naturality f := by
    apply componentIso
    intro a k
    exact α_ f.unop (a.obj (r k)) (restrictStack (d k))
  naturality_naturality _ := by apply familyCellExt
  naturality_id _ := by apply familyCellExt
  naturality_comp _ _ := by apply familyCellExt

def identityIso : refinement U U id (fun i => 𝟙 (U i)) ≅ 𝟙 (families U) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro a i
  exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))

def compositeIso (T : τ → Opens base60) (s : τ → κ) (e : ∀ l, T l ⟶ W (s l)) :
    (refinement U W r d ≫ refinement W T s e) ≅
      refinement U T (r ∘ s) (fun l => e l ≫ d (s l)) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro a l
  exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))

def choiceIso (s : κ → ι) (e : ∀ k, W k ⟶ U (s k)) :
    refinement U W r d ≅ refinement U W s e := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro a k
  exact Classical.choice (overlap U a (r k) (s k) (d k) (e k))

def opIso (n : Fin 5) (A B : P ⟶ families U) :
    (localOp U n A B ≫ refinement U W r d) ≅
      localOp W n (A ≫ refinement U W r d) (B ≫ refinement U W r d) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro x k
  exact Classical.choice (calcRestrict (d k) n (((A.app Z).toFunctor.obj x).obj (r k))
    (((B.app Z).toFunctor.obj x).obj (r k)))

variable (V : Opens base60) (j : ∀ i, U i ⟶ V) (h : V ≤ iSup U)
  (l : ∀ k, W k ⟶ V) (g : V ≤ iSup W)

def triangleIso :
    ((represented U V j h).hom ≫ refinement U W r d) ≅ (represented W V l g).hom := by
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro a k
  exact Classical.choice ((sectionTest _ _).mpr (fun _ _ => rfl))

def viaGlobal :
    refinement U W r d ≅ ((represented U V j h).inv ≫ (represented W V l g).hom) := by
  let E := represented U V j h
  let f := refinement U W r d
  exact (λ_ f).symm ≪≫ (Bicategory.postcomp (families U) f).mapIso E.counit.symm ≪≫
    (α_ E.inv E.hom f) ≪≫
    (Bicategory.precomp (families W) E.inv).mapIso (triangleIso U W r d V j h l g)

def returnIso :
    ((represented W V l g).hom ≫ ((represented W V l g).inv ≫ (represented U V j h).hom)) ≅
      (represented U V j h).hom := by
  let F := represented W V l g
  let a := (represented U V j h).hom
  exact (α_ F.hom F.inv a).symm ≪≫
    (Bicategory.postcomp (Bicategory.yoneda₀ (sectionStack V)) a).mapIso F.unit.symm ≪≫ λ_ a

def refinementEquivalence : Bicategory.Equivalence (families U) (families W) := by
  let E := represented U V j h
  let F := represented W V l g
  let f := refinement U W r d
  let b := F.inv ≫ E.hom
  let u : (f ≫ b) ≅ 𝟙 (families U) :=
    (Bicategory.postcomp (families U) b).mapIso (viaGlobal U W r d V j h l g) ≪≫
    (α_ E.inv F.hom b) ≪≫
    (Bicategory.precomp (families U) E.inv).mapIso (returnIso U W V j h l g) ≪≫ E.counit
  let c : (b ≫ f) ≅ 𝟙 (families W) :=
    (α_ F.inv E.hom f) ≪≫
    (Bicategory.precomp (families W) F.inv).mapIso (triangleIso U W r d V j h l g) ≪≫ F.counit
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := f) (g := b) u.symm c

def reverseOpIso (n : Fin 5) (A B : P ⟶ families W) :
    (localOp W n A B ≫ ((represented W V l g).inv ≫ (represented U V j h).hom)) ≅
    localOp U n (A ≫ ((represented W V l g).inv ≫ (represented U V j h).hom))
      (B ≫ ((represented W V l g).inv ≫ (represented U V j h).hom)) := by
  let a := (represented W V l g).inv
  let b := (represented U V j h).hom
  refine (α_ (localOp W n A B) a b).symm ≪≫
    (Bicategory.postcomp P b).mapIso (backwardOp W V l g n A B) ≪≫
    forward U V j h n (A ≫ a) (B ≫ a) ≪≫ ?_
  refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
  apply componentIso
  intro x i
  exact Iso.refl _

def reverseScalar (P : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}) (t : ↥(ringSheaf.obj.obj (op V))) :
    (scalarFamily W V l g P t ≫ ((represented W V l g).inv ≫ (represented U V j h).hom)) ≅
      scalarFamily U V j h P t :=
  (α_ (scalarFamily W V l g P t) (represented W V l g).inv (represented U V j h).hom).symm ≪≫
    (Bicategory.postcomp P (represented U V j h).hom).mapIso (scalarReturn W V l g P t)

theorem refinementPreserves :
    Preserves V (descentObject U V j h) (descentObject W V l g) (refinement U W r d) ∧
    Preserves V (descentObject W V l g) (descentObject U V j h)
      (refinementEquivalence U W r d V j h l g).inv := by
  constructor
  · intro P a b
    have sc (t : ↥(ringSheaf.obj.obj (op V))) :
        (scalarFamily U V j h P t ≫ refinement U W r d) ≅ scalarFamily W V l g P t :=
      (α_ (scalar V P t) (represented U V j h).hom (refinement U W r d)) ≪≫
        (Bicategory.precomp (families W) (scalar V P t)).mapIso (triangleIso U W r d V j h l g)
    exact ⟨⟨opIso U W r d 0 a b⟩, ⟨opIso U W r d 1 a b⟩, ⟨opIso U W r d 2 a a⟩,
      ⟨sc 0⟩, ⟨sc 1⟩⟩
  · intro P a b
    exact ⟨⟨reverseOpIso U W V j h l g 0 a b⟩, ⟨reverseOpIso U W V j h l g 1 a b⟩,
      ⟨reverseOpIso U W V j h l g 2 a a⟩, ⟨reverseScalar U W V j h l g P 0⟩,
      ⟨reverseScalar U W V j h l g P 1⟩⟩

def ringRefinement :
    { e : Bicategory.Equivalence (families U) (families W) //
      e.hom = refinement U W r d ∧
      Preserves V (descentObject U V j h) (descentObject W V l g) e.hom ∧
      Preserves V (descentObject W V l g) (descentObject U V j h) e.inv } :=
  ⟨refinementEquivalence U W r d V j h l g, rfl, refinementPreserves U W r d V j h l g⟩

theorem choiceTriangle (s : κ → ι) (e : ∀ k, W k ⟶ U (s k)) :
    (Bicategory.precomp (families W) (ringDescent U V j h).val.hom).map
      (choiceIso U W r d s e).hom ≫ (triangleIso U W s e V j h l g).hom =
      (triangleIso U W r d V j h l g).hom := by
  apply localParallel

end
#print axioms overlap
#print axioms refinedCompatible
#print axioms refineApp
#print axioms refinement
#print axioms identityIso
#print axioms compositeIso
#print axioms choiceIso
#print axioms opIso
#print axioms triangleIso
#print axioms viaGlobal
#print axioms returnIso
#print axioms refinementEquivalence
#print axioms reverseOpIso
#print axioms reverseScalar
#print axioms refinementPreserves
#print axioms ringRefinement
#print axioms choiceTriangle
end KUOS.Architecture.C60PhaseObservationV10
