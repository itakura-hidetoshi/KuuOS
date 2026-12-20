import KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15

/-! Recovery from the generator restriction by preservation of the nerve cone.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV21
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

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (V : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) Cat.{u,u})
  (X : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)

def restricted := (generators W A h).comp V

def nerveLegs : localizedNerve W A h X ⟶
    legs (underlying W A h) (higherStackObjectVal (W := W) A X) where
  app a := (unwrapStackHom W A (stackPoint W A h a.as.unop.unop) X).functor.toCatHom
  naturality _ := Iso.refl _
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (localizedNerve W A h X).map₂_id,
      (legs (underlying W A h) (higherStackObjectVal (W := W) A X)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as.unop.unop
    let T : stackPoint W A h x ⟶ X := t
    let u : repMap (𝟙 x) ⟶ 𝟙 (rep x) := (stackArrowId W A h x).hom.hom
    let v : repMap (𝟙 x) ⟶ 𝟙 (rep x) := ((underlying W A h).mapId ⟨op a.as⟩).hom
    have e : v = u := repModExt _ _
    change 𝟙 _ ≫ (v ▷ T.hom ≫ (λ_ T.hom).hom) =
      (u ▷ T.hom ≫ (λ_ T.hom).hom) ≫ 𝟙 _ ≫ 𝟙 _
    rw [e, Category.id_comp, Category.comp_id, Category.comp_id]
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as.unop.unop
    let z := c.as.unop.unop
    let p := f.as.unop.unop
    let q := g.as.unop.unop
    let T : stackPoint W A h x ⟶ X := t
    let u : repMap (p ≫ q) ⟶ repMap q ≫ repMap p := (stackArrowComp W A h q p).hom.hom
    let v : repMap (p ≫ q) ⟶ repMap q ≫ repMap p :=
      ((underlying W A h).mapComp (homOp g) (homOp f)).hom
    have e : v = u := repModExt _ _
    change 𝟙 _ ≫ (v ▷ T.hom ≫ (α_ (repMap q) (repMap p) T.hom).hom) =
      (u ▷ T.hom ≫ (α_ (repMap q) (repMap p) T.hom).hom) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫
        ((legs (underlying W A h) (higherStackObjectVal (W := W) A X)).map g).toFunctor.map (𝟙 (repMap p ≫ T.hom)) ≫ 𝟙 _
    simp only [e, Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_id]
    exact (Category.comp_id _).symm

def nerveLegEquivalence : Bicategory.Equivalence (localizedNerve W A h X)
    (legs (underlying W A h) (higherStackObjectVal (W := W) A X)) :=
  promote (nerveLegs W A h X) (fun a =>
    (unwrapStackHom W A (stackPoint W A h a.as.unop.unop) X).isEquivalence_functor)

theorem nerveUniversal : InternalUniversal W A (generators W A h) X (nerveLegs W A h X) := by
  intro T _
  let Y := higherStackObjectVal (W := W) A X
  let D := action (underlying W A h) Y T
  let R := Bicategory.precomp (legs (underlying W A h) T) (nerveLegs W A h X)
  letI : D.IsEquivalence := denseAction W A h Y T
  letI : R.IsEquivalence := (densityPre (nerveLegEquivalence W A h X) _).isEquivalence_functor
  change (D ⋙ R).IsEquivalence
  infer_instance

theorem indexedUnit (i : LocallyDiscrete (LocalizedContext W)ᵒᵖ) :
    ((indexedDiagram W (restricted W A h V)).mapId i).hom =
      (((stackYoneda W A h).comp V).mapId i).hom := by
  rw [indexedDiagram_mapId]
  let x := i.as.unop
  let u : stackArrow W A h (𝟙 x) ⟶ 𝟙 (stackPoint W A h x) :=
    ((generators W A h).mapId ⟨op (op i.as)⟩).hom
  let v : stackArrow W A h (𝟙 x) ⟶ 𝟙 (stackPoint W A h x) :=
    ((stackYoneda W A h).mapId i).hom
  exact congrArg (fun m => V.map₂ m ≫ (V.mapId (stackPoint W A h x)).hom)
    (show u = v from stackPointExt W A h _ _)

theorem indexedPair {i j k : LocallyDiscrete (LocalizedContext W)ᵒᵖ}
    (f : i ⟶ j) (g : j ⟶ k) :
    ((indexedDiagram W (restricted W A h V)).mapComp f g).hom =
      (((stackYoneda W A h).comp V).mapComp f g).hom := by
  rw [indexedDiagram_mapComp]
  let Y := stackYoneda W A h
  let u : Y.map (f ≫ g) ⟶ Y.map f ≫ Y.map g :=
    ((generators W A h).mapComp f.as.op.op.toLoc g.as.op.op.toLoc).hom
  let v := (Y.mapComp f g).hom
  exact congrArg (fun m => V.map₂ m ≫ (V.mapComp (Y.map f) (Y.map g)).hom)
    (show u = v from stackPointExt W A h _ _)

def restrictionBridge : indexedDiagram W (restricted W A h V) ⟶ (stackYoneda W A h).comp V where
  app _ := 𝟙 _
  naturality _ := Iso.refl _
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (indexedDiagram W (restricted W A h V)).map₂_id,
      ((stackYoneda W A h).comp V).map₂_id]
    simp
  naturality_id i := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    change 𝟙 _ ≫ (((stackYoneda W A h).comp V).mapId i).hom.toNatTrans.app y =
      ((indexedDiagram W (restricted W A h V)).mapId i).hom.toNatTrans.app y ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact congrArg (fun m => m.toNatTrans.app y) (indexedUnit W A h V i).symm
  naturality_comp f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    change 𝟙 _ ≫ (((stackYoneda W A h).comp V).mapComp f g).hom.toNatTrans.app y =
      ((indexedDiagram W (restricted W A h V)).mapComp f g).hom.toNatTrans.app y ≫
        𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (V.map ((stackYoneda W A h).map g)).toFunctor.map (𝟙 _) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_id]
    exact (congrArg (fun m => m.toNatTrans.app y) (indexedPair W A h V f g).symm).trans (Category.comp_id _).symm

def generatorComparison :
    (stackYoneda W A h).comp (stackExtension W A (restricted W A h V)) ⟶
      (stackYoneda W A h).comp V :=
  (lanUnit W A h (restricted W A h V)).inv ≫ restrictionBridge W A h V

def triangle :
    coYonedaStrong W A h (restricted W A h V) ≫ generatorComparison W A h V ≅
      restrictionBridge W A h V := by
  let e := lanUnit W A h (restricted W A h V)
  let b := restrictionBridge W A h V
  exact (α_ e.hom e.inv b).symm ≪≫ Bicategory.whiskerRightIso e.unit.symm b ≪≫ (λ_ b)

variable (b : indexedDiagram W (restricted W A h V) ⟶ (stackYoneda W A h).comp V)
  (m : b ≅ restrictionBridge W A h V)

def nerveImage := nerveLegs W A h X ≫ actualLegs W A (generators W A h) V X

def matchAt (m : b ≅ restrictionBridge W A h V) (a : LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) :
    (legCone W A h (restricted W A h V) V b X).app a ≅ (nerveImage W A h V X).app a := by
  let i := LocallyDiscrete.mk a.as.unop
  let d := Cat.Hom.toNatIso (modificationAt m i)
  refine Cat.Hom.isoMk ?_
  refine NatIso.ofComponents (fun p => CategoryTheory.Functor.isoWhiskerRight d (V.map p).toFunctor) ?_
  intro p q s
  apply NatTrans.ext
  funext y
  exact ((V.map₂ s).toNatTrans.naturality (d.hom.app y)).symm

include m in
theorem reverseBridge {i j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (f : i ⟶ j)
    (y : (indexedDiagram W (restricted W A h V)).obj i) :
    (b.naturality f).inv.toNatTrans.app y ≫
        (m.hom.as.app j).toNatTrans.app (((indexedDiagram W (restricted W A h V)).map f).toFunctor.obj y) =
      (V.map ((stackYoneda W A h).map f)).toFunctor.map ((m.hom.as.app i).toNatTrans.app y) := by
  let D := indexedDiagram W (restricted W A h V)
  have k : (b.naturality f).inv ≫ D.map f ◁ m.hom.as.app j =
      m.hom.as.app i ▷ ((stackYoneda W A h).comp V).map f ≫
        ((restrictionBridge W A h V).naturality f).inv := by
    rw [← cancel_epi (b.naturality f).hom, Iso.hom_inv_id_assoc,
      ← Category.assoc, ← m.hom.as.naturality f, Category.assoc, Iso.hom_inv_id, Category.comp_id]
  exact (congrArg (fun t => t.toNatTrans.app y) k).trans (Category.comp_id _)

def matchCone (m : b ≅ restrictionBridge W A h V) : legCone W A h (restricted W A h V) V b X ≅ nerveImage W A h V X := by
  refine Pseudofunctor.StrongTrans.isoMk (matchAt W A h V X b m) ?_
  intro a c f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  apply NatTrans.ext
  funext y
  let Y := stackYoneda W A h
  let D := indexedDiagram W (restricted W A h V)
  let i := LocallyDiscrete.mk c.as.unop
  let j := LocallyDiscrete.mk a.as.unop
  let u := f.as.unop.toLoc
  let g := Y.map u
  let q : Y.obj j ⟶ X := p
  let t : D.obj i := y
  let d := (m.hom.as.app i).toNatTrans.app t
  let k := (m.hom.as.app j).toNatTrans.app ((D.map u).toFunctor.obj t)
  let n := (V.mapComp g q).hom.toNatTrans
  let r := (b.naturality u).inv.toNatTrans.app t
  let z := (b.app i).toFunctor.obj t
  change (V.map (g ≫ q)).toFunctor.map d ≫
      𝟙 _ ≫ (V.map₂ (𝟙 (g ≫ q))).toNatTrans.app t ≫ 𝟙 _ ≫
        (n.app t ≫ (V.map q).toFunctor.map (𝟙 _ ≫ 𝟙 _)) ≫ 𝟙 _ =
    (n.app z ≫ (V.map q).toFunctor.map r) ≫ (V.map q).toFunctor.map k
  have idc : (V.map₂ (𝟙 (g ≫ q))).toNatTrans.app t = 𝟙 _ :=
    congrArg (fun w => w.toNatTrans.app t) (V.map₂_id (g ≫ q))
  simp only [idc, Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_id]
  have e : r ≫ k = (V.map g).toFunctor.map d := reverseBridge W A h V b m u t
  rw [Category.assoc, ← (V.map q).toFunctor.map_comp, e]
  refine Eq.trans (b := (V.map (g ≫ q)).toFunctor.map d ≫ n.app t) ?_ (n.naturality d)
  exact congrArg (fun l => (V.map (g ≫ q)).toFunctor.map d ≫ l)
    ((Category.id_comp (n.app t ≫ 𝟙 _)).trans (Category.comp_id (n.app t)))

def StandardPreservation : Prop :=
  ∀ B : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A,
    (realize (nerveImage W A h V B)).IsEquivalence

theorem standardOfAll (s : PreservesAllInternal W A V) : StandardPreservation W A h V :=
  fun B => s _ (generators W A h) B _ (nerveLegs W A h B) (nerveUniversal W A h B)

theorem standard_iff :
    StandardPreservation W A h V ↔
      PreservesPresentation W A h (restricted W A h V) V (generatorComparison W A h V) := by
  unfold StandardPreservation PreservesPresentation
  apply forall_congr'
  intro B
  let G := restricted W A h V
  let c := coYonedaStrong W A h G ≫ generatorComparison W A h V
  let d := (realizeFunctor (localizedNerve W A h B) G (V.obj B)).mapIso
    (matchCone W A h V B c (triangle W A h V))
  exact (CategoryTheory.Functor.isEquivalence_iff_of_iso d).symm.trans
    (realization_iff _ _ _)

theorem recovery (s : StandardPreservation W A h V) :
    ∃ E : Bicategory.Equivalence (stackExtension W A (restricted W A h V)) V,
      E.hom = extendStrong W A h (restricted W A h V) V (generatorComparison W A h V) :=
  (densityPromotion_iff W A h _ V _).mpr ((standard_iff W A h V).mp s)

theorem recoverOfAll (s : PreservesAllInternal W A V) :
    Nonempty (Bicategory.Equivalence (stackExtension W A (restricted W A h V)) V) := by
  obtain ⟨E, _⟩ := recovery W A h V (standardOfAll W A h V s)
  exact ⟨E⟩

theorem preservation_iff :
    PreservesAllInternal W A V ↔
      StandardPreservation W A h V ∧ AllDensity W A h (restricted W A h V) := by
  constructor
  · intro s
    obtain ⟨E⟩ := recoverOfAll W A h V s
    exact ⟨standardOfAll W A h V s, (densityTransport W A _ V E h).mp s⟩
  · rintro ⟨s, d⟩
    exact presentationTransport W A _ V h _ ((standard_iff W A h V).mp s) d

theorem groupoidRecovery (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) :
    PreservesAllInternal W A V ↔
      Nonempty (Bicategory.Equivalence (stackExtension W A (restricted W A h V)) V) := by
  refine ⟨recoverOfAll W A h V, ?_⟩
  rintro ⟨E⟩
  exact groupoidTransport W A _ V E hi hn

open Kuu.F112.Physical

theorem physicalRecovery
    (R : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0}
      (W := physicalMarks) localizedFaceAtlas) Cat.{0,0}) :
    let d := groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    PreservesAllInternal physicalMarks localizedFaceAtlas R ↔
      Nonempty (Bicategory.Equivalence (stackExtension physicalMarks localizedFaceAtlas
        (restricted physicalMarks localizedFaceAtlas d R)) R) := by
  intro d
  exact groupoidRecovery physicalMarks localizedFaceAtlas d R physicalIso physicalNonempty

end
#print axioms restricted
#print axioms nerveLegs
#print axioms nerveLegEquivalence
#print axioms nerveUniversal
#print axioms indexedUnit
#print axioms indexedPair
#print axioms restrictionBridge
#print axioms generatorComparison
#print axioms triangle
#print axioms nerveImage
#print axioms matchAt
#print axioms reverseBridge
#print axioms matchCone
#print axioms StandardPreservation
#print axioms standardOfAll
#print axioms standard_iff
#print axioms recovery
#print axioms recoverOfAll
#print axioms preservation_iff
#print axioms groupoidRecovery
#print axioms physicalRecovery
end KUOS.Architecture.DependentOriginationEtaV21
