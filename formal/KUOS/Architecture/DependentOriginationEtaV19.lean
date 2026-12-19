import KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15

/-! Reduction of arbitrary internal preservation to all Yoneda presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV19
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
section Transport
universe v t
variable {D : Type u} [Bicategory.{t,v} D] {P X Y : D}

def reverseAdjunction (e : Bicategory.Equivalence X Y) : Bicategory.Equivalence Y X :=
  Bicategory.Equivalence.mkOfAdjointifyCounit (f := e.inv) (g := e.hom) e.counit.symm e.unit.symm

theorem preTest (r : P ⟶ X) (e : Bicategory.Equivalence X Y) (Z : D) :
    (Bicategory.precomp Z (r ≫ e.hom)).IsEquivalence ↔
      (Bicategory.precomp Z r).IsEquivalence := by
  letI : (Bicategory.precomp Z e.hom).IsEquivalence := (densityPre e Z).isEquivalence_functor
  have t : (Bicategory.precomp Z (r ≫ e.hom)).IsEquivalence ↔
      (Bicategory.precomp Z e.hom ⋙ Bicategory.precomp Z r).IsEquivalence :=
    CategoryTheory.Functor.isEquivalence_iff_of_iso (Bicategory.associatorNatIsoRight r e.hom Z)
  constructor
  · intro h
    letI := t.mp h
    exact CategoryTheory.Functor.isEquivalence_of_comp_left (Bicategory.precomp Z e.hom) (Bicategory.precomp Z r)
  · intro h
    letI := h
    exact t.mpr (by infer_instance)
end Transport

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{u,u})


def generators : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) :=
  (undoDoubleOpposite (L := (LocalizedContext W)ᵒᵖ)).toPseudofunctor.comp (stackYoneda W A h)

def underlying := (generators W A h).comp (completion2Forget (W := W) A).toPseudofunctor

variable (X Z : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u})

def evaluate : legs (underlying W A h) X ⟶ X where
  app a := (repEvaluation a.as.unop.unop X).toCatHom
  naturality f := Cat.Hom.isoMk (repEvaluationPre X f.as.unop.unop)
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (legs (underlying W A h) X).map₂_id,
      X.map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as.unop.unop
    let T : rep x ⟶ X := t
    let Y := X
    let u : repMap (𝟙 x) ⟶ 𝟙 (rep x) := ((underlying W A h).mapId ⟨op (op (op x))⟩).hom
    change (repEvaluationPre Y (𝟙 x)).hom.app T ≫
      (Y.mapId ⟨op (op x)⟩).hom.toNatTrans.app ((repEvaluation x Y).obj T) =
      ((repEvaluation x Y).map (u ▷ T) ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id]
    exact repEvaluationPre_id Y T u
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := a.as.unop.unop
    let z := c.as.unop.unop
    let p := f.as.unop.unop
    let q := g.as.unop.unop
    let T : rep x ⟶ X := t
    let Y := X
    let u : repMap (p ≫ q) ⟶ repMap q ≫ repMap p :=
      ((underlying W A h).mapComp q.op.op.op.toLoc p.op.op.op.toLoc).hom
    change (repEvaluationPre Y (p ≫ q)).hom.app T ≫
      (Y.mapComp p.op.op.toLoc q.op.op.toLoc).hom.toNatTrans.app
        ((repEvaluation x Y).obj T) =
      ((repEvaluation z Y).map (u ▷ T) ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (repEvaluationPre Y q).hom.app (repMap p ≫ T) ≫ 𝟙 _ ≫
        (Y.map q.op.op.toLoc).toFunctor.map ((repEvaluationPre Y p).hom.app T) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact repEvaluationPre_comp Y p q T u

def evaluationEquivalence : Bicategory.Equivalence (legs (underlying W A h) X) X :=
  promote (evaluate W A h X) (fun a => (repEquivalence a.as.unop.unop X).isEquivalence_functor)

def evaluationSquareAt (f : X ⟶ Z) :
    (action (underlying W A h) X Z).obj f ≫ evaluate W A h Z ≅
      evaluate W A h X ≫ f := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun a => Iso.refl ((evaluate W A h X).app a ≫ f.app a)) ?_
  intro a b g
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  let x := a.as.unop.unop
  let p := g.as.unop.unop
  let T : rep x ⟶ X := t
  let U := X
  let V := Z
  change 𝟙 _ ≫ 𝟙 _ ≫
    (f.app b).toFunctor.map ((repEvaluationPre U p).hom.app T) ≫ 𝟙 _ ≫
    (f.naturality g).hom.toNatTrans.app ((repEvaluation x U).obj T) ≫ 𝟙 _ =
      (𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (repEvaluationPre V p).hom.app (T ≫ f) ≫ 𝟙 _) ≫
        (V.map g).toFunctor.map (𝟙 ((f.app a).toFunctor.obj ((repEvaluation x U).obj T)))
  simp only [Category.id_comp, Category.comp_id]
  let z := (f.app a).toFunctor.obj ((repEvaluation x U).obj T)
  let k := (repEvaluationPre V p).hom.app (T ≫ f)
  refine (repEvaluation_interchange U p T f).symm.trans ?_
  exact (Category.comp_id k).symm.trans
    (congrArg (fun v => k ≫ v) ((V.map g).toFunctor.map_id z).symm)

/-- The mixed square is natural in all modifications. -/
def evaluationSquare :
    action (underlying W A h) X Z ⋙ Bicategory.postcomp (legs (underlying W A h) X)
      (evaluate W A h Z) ≅
    Bicategory.precomp Z
      (evaluate W A h X) := by
  refine NatIso.ofComponents (evaluationSquareAt W A h X Z) ?_
  intro f g m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  let k := (m.as.app a).toNatTrans.app ((repEvaluation a.as.unop.unop X).obj t)
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

theorem denseAction : (action (underlying W A h) X Z).IsEquivalence := by
  let D := action (underlying W A h) X Z
  let R := Bicategory.postcomp (legs (underlying W A h) X) (evaluate W A h Z)
  letI : R.IsEquivalence :=
    (densityPost (legs (underlying W A h) X) (evaluationEquivalence W A h Z)).isEquivalence_inverse
  letI : (D ⋙ R).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso (evaluationSquare W A h X Z)).mpr
      (densityPre (evaluationEquivalence W A h X) Z).isEquivalence_functor
  exact CategoryTheory.Functor.isEquivalence_of_comp_right D R

theorem denseTest {P : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u}} (r : P ⟶ X) :
    (internalComparison (underlying W A h) X (r ≫ (evaluationEquivalence W A h X).inv) Z).IsEquivalence ↔
      (Bicategory.precomp Z r).IsEquivalence := by
  let D := action (underlying W A h) X Z
  let e := reverseAdjunction (evaluationEquivalence W A h X)
  let a := r ≫ e.hom
  let R := Bicategory.precomp (legs (underlying W A h) Z) a
  letI : D.IsEquivalence := denseAction W A h X Z
  change (D ⋙ R).IsEquivalence ↔ _
  constructor
  · intro hD
    letI := hD
    exact (preTest r e Z).mp (transportTest a (evaluationEquivalence W A h Z)
      (CategoryTheory.Functor.isEquivalence_of_comp_left D R))
  · intro hr
    letI : R.IsEquivalence := transportTest a (reverseAdjunction (evaluationEquivalence W A h Z))
      ((preTest r e Z).mpr hr)
    infer_instance

def LocalTests : Prop :=
  ∀ (B : (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)) (P : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u}) (r : P ⟶ higherStackObjectVal (W := W) A B),
    (∀ T : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u}, T.IsStack A.generatedTopology → (Bicategory.precomp T r).IsEquivalence) →
    ∀ D : Cat.{u,u}, (Bicategory.precomp (homDiagram G D) r).IsEquivalence

def AllDensity : Prop :=
  ∀ (B : (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)) (P : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u}) (a : P ⟶ localizedNerve W A h B),
    PresentsStack W A h B a → (realize (a ≫ lanCone W A h G B)).IsEquivalence

def AllInternal : Prop :=
  ∀ (I : Type u) [Category.{u} I] (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
    (B : (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)) (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
    (a : P ⟶ legs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
      (higherStackObjectVal (W := W) A B)),
    InternalUniversal W A J B a →
    (realize (a ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
      G (higherStackObjectVal (W := W) A B))).IsEquivalence

theorem densityLocal_iff : AllDensity W A h G ↔ LocalTests W A G := by
  constructor
  · intro hd B P r hr D
    let e := reverseAdjunction (densityEvaluation W A h B)
    have ha : PresentsStack W A h B (r ≫ e.hom) :=
      (presentsStack_iff W A h B (r ≫ e.hom)).mpr fun Y =>
        (preTest r e _).mpr (hr _ (localizedNerve_isStack W A h Y))
    exact (preTest r e (homDiagram G D)).mp
      ((changeRealization_iff (r ≫ e.hom) G _ (lanRealizationIsEquivalence W A h G B)).mp
        (hd B P _ ha) D)
  · intro hl B P a ha
    let e := densityEvaluation W A h B
    apply (changeRealization_iff a G _ (lanRealizationIsEquivalence W A h G B)).mpr
    intro D
    apply (preTest a e (homDiagram G D)).mp
    refine hl B P (a ≫ e.hom) ?_ D
    intro T ht
    let Y : (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) := ⟨T, ht⟩
    exact (preTest a e T).mpr (transportTest a (densityEvaluation W A h Y)
      ((presentsStack_iff W A h B a).mp ha Y))

theorem allOfLocal (hl : LocalTests W A G) : AllInternal W A G := by
  intro I inst J B P a ha
  let F := J.comp (completion2Forget (W := W) A).toPseudofunctor
  let Y := higherStackObjectVal (W := W) A B
  apply (KUOS.Architecture.DependentOriginationEtaV14.comparison_iff F G Y a).mpr
  intro D
  exact (comparisonTest F P Y a (homDiagram G D)).mpr
    (hl B (vertex F P) (reconstruct F P Y a)
      (fun T ht => (comparisonTest F P Y a T).mp (ha T ht)) D)

include h in
theorem localOfAll (hu : AllInternal W A G) : LocalTests W A G := by
  intro B P r hr D
  let Y := higherStackObjectVal (W := W) A B
  let a := r ≫ (evaluationEquivalence W A h Y).inv
  have ha : InternalUniversal W A (generators W A h) B a :=
    fun T ht => (denseTest W A h Y T r).mpr (hr T ht)
  exact (denseTest W A h Y (homDiagram G D) r).mp
    ((KUOS.Architecture.DependentOriginationEtaV14.comparison_iff (underlying W A h) G Y a).mp
      (hu _ (generators W A h) B P a ha) D)

theorem allInternal_iff_density : AllInternal W A G ↔ AllDensity W A h G :=
  Iff.trans ⟨localOfAll W A h G, allOfLocal W A G⟩ (densityLocal_iff W A h G).symm

theorem allOfTestsDescend (hd : ∀ D : Cat.{u,u}, (homDiagram G D).IsStack A.generatedTopology) :
    AllInternal W A G :=
  allOfLocal W A G fun _ _ _ hr D => hr _ (hd D)

theorem groupoidAll (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) : AllInternal W A G :=
  allOfTestsDescend W A G fun D => isStackOfGroupoid A hi hn (homDiagram G D)

open Kuu.F112.Physical
theorem physicalAll (H : PhysicalDiagram) : AllInternal physicalMarks localizedFaceAtlas H :=
  groupoidAll physicalMarks localizedFaceAtlas H physicalIso physicalNonempty

end
#print axioms reverseAdjunction
#print axioms preTest
#print axioms generators
#print axioms underlying
#print axioms evaluate
#print axioms evaluationEquivalence
#print axioms evaluationSquareAt
#print axioms evaluationSquare
#print axioms denseAction
#print axioms denseTest
#print axioms LocalTests
#print axioms AllDensity
#print axioms AllInternal
#print axioms densityLocal_iff
#print axioms allOfLocal
#print axioms localOfAll
#print axioms allInternal_iff_density
#print axioms allOfTestsDescend
#print axioms groupoidAll
#print axioms physicalAll
end KUOS.Architecture.DependentOriginationEtaV19
