import KUOS.Architecture.DependentOriginationEtaV117

/-! Directed stack generators, localization and costed policy bicategories.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)

open KUOS.Architecture.DependentOriginationEtaV55 (changeLegs interchange)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry compositeCriterion)
open KUOS.Architecture.DependentOriginationEtaV117 (admRestriction admCriterion admLift admExtension stackNerveOf)
open KUOS.Architecture.DependentOriginationEtaV52 (evaluate evaluationSquareAt evaluationSquare evaluationEquivalence repEvaluation)
open KUOS.Architecture.DependentOriginationEtaV53 (extensionUnit)
section Input
variable {I : Type u} [Category.{u} I] {D : Type v} [Bicategory.{u,u} D]
  {E : Type w} [Bicategory.{u,u} E]
  (K : Pseudofunctor (LocallyDiscrete Iᵒᵖ) D) (H : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E) (Q : Pseudofunctor D E)
  (γ : H ⟶ K.comp Q)

def input (X : D) := nativeLegs K Q X ≫ changeLegs H (K.comp Q) γ (Q.obj X)

def inputIso {X Y : D} (f : X ⟶ Y) :
    (nerve K).map f ≫ input K H Q γ Y ≅ input K H Q γ X ≫ (nerve H).map (Q.map f) :=
  (α_ _ _ _).symm ≪≫ whiskerRightIso (nativeSquare K Q X f) (changeLegs _ _ γ (Q.obj Y)) ≪≫
    (α_ _ _ _) ≪≫ whiskerLeftIso (nativeLegs K Q X) (interchange _ _ γ (Q.map f)) ≪≫ (α_ _ _ _).symm

def inputStrong : Pseudofunctor.StrongTrans (nerve K) (Q.comp (nerve H)) where
  app := input K H Q γ
  naturality f := inputIso K H Q γ f
  naturality_naturality {X Y f g} m := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let a := γ.app ⟨op i.as⟩
    change a ◁ Q.map₂ (s ◁ m) ≫ (𝟙 _ ≫ a ◁ (Q.mapComp s g).hom ≫ 𝟙 _ ≫
        (α_ a (Q.map s) (Q.map g)).inv ≫ 𝟙 _) =
      (𝟙 _ ≫ a ◁ (Q.mapComp s f).hom ≫ 𝟙 _ ≫ (α_ a (Q.map s) (Q.map f)).inv ≫ 𝟙 _) ≫
        (a ≫ Q.map s) ◁ Q.map₂ m
    simp only [Category.id_comp, Category.comp_id]
    have z : Q.map₂ (s ◁ m) ≫ (Q.mapComp s g).hom =
        (Q.mapComp s f).hom ≫ Q.map s ◁ Q.map₂ m := Q.toOplax.mapComp_naturality_right s m
    rw [← Category.assoc, ← whiskerLeft_comp, z, whiskerLeft_comp]
    bicategory
  naturality_id X := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let a := γ.app ⟨op i.as⟩
    change (𝟙 _ ≫ a ◁ (Q.mapComp s (𝟙 X)).hom ≫ 𝟙 _ ≫ (α_ a (Q.map s) _).inv ≫ 𝟙 _) ≫
      ((a ≫ Q.map s) ◁ (Q.mapId X).hom ≫ ((ρ_ (a ≫ Q.map s)).hom ≫ 𝟙 _)) =
      a ◁ Q.map₂ ((ρ_ s).hom ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id, Q.map₂_right_unitor]
    bicategory
  naturality_comp {X Y Z} f g := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let a := γ.app ⟨op i.as⟩
    change (𝟙 _ ≫ a ◁ (Q.mapComp s (f ≫ g)).hom ≫ 𝟙 _ ≫ (α_ a (Q.map s) _).inv ≫ 𝟙 _) ≫
      ((a ≫ Q.map s) ◁ (Q.mapComp f g).hom ≫ ((α_ (a ≫ Q.map s) (Q.map f) (Q.map g)).inv ≫ 𝟙 _)) =
      a ◁ Q.map₂ ((α_ s f g).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (𝟙 _ ≫ a ◁ (Q.mapComp (s ≫ f) g).hom ≫ 𝟙 _ ≫ (α_ a _ _).inv ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (𝟙 _ ≫ a ◁ (Q.mapComp s f).hom ≫ 𝟙 _ ≫ (α_ a _ _).inv ≫ 𝟙 _) ▷ Q.map g ≫ 𝟙 _
    simp only [Category.comp_id, Category.id_comp]
    calc
      _ = a ◁ ((Q.mapComp s (f ≫ g)).hom ≫ Q.map s ◁ (Q.mapComp f g).hom) ≫
        a ◁ (α_ (Q.map s) (Q.map f) (Q.map g)).inv ≫
        (α_ a (Q.map s ≫ Q.map f) (Q.map g)).inv ≫ (α_ a (Q.map s) (Q.map f)).inv ▷ Q.map g := by bicategory
      _ = _ := by rw [Q.mapComp_assoc_right_hom]; bicategory

end Input

section Directed
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)

structure Arrows where
  out : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) → StackObjects J
  edge : ∀ A, A ⟶ (out A).val
  test : ∀ A (Z : StackObjects J), (Bicategory.precomp Z.val (edge A)).IsEquivalence

def basisArrows (b : KUOS.Architecture.DependentOriginationEtaV116.Basis J) : Arrows J where
  out := KUOS.Architecture.DependentOriginationEtaV116.chosen b
  edge := KUOS.Architecture.DependentOriginationEtaV116.restrictUnit b
  test A Z := KUOS.Architecture.DependentOriginationEtaV116.homUniversal b A Z.val Z.property

variable (d : Arrows J)

theorem cmp (A : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (Z : StackObjects J) :
    (KUOS.Architecture.DependentOriginationEtaV53.comparison (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) d.out d.edge A Z).IsEquivalence := by
  letI := d.test A Z
  exact ((forgetHom (fun B : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) => B.IsStack J) (d.out A) Z).trans
    (Bicategory.precomp Z.val (d.edge A)).asEquivalence).isEquivalence_functor

def reflectD := leftLift (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) d.out d.edge (cmp J d)
def unitD := liftUnit (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) d.out d.edge (cmp J d)
theorem cocontD : NativeCocont (reflectD J d) :=
  leftCocont _ (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (unitD J d) (cmp J d)

def generators := (diagram Kᵒᵖ).comp (reflectD J d)
theorem weightsD : HasWeights (generators J d) :=
  restrictedHasWeights _ (cocontD J d)

def genUnit : Pseudofunctor.StrongTrans (diagram Kᵒᵖ) (((diagram Kᵒᵖ).comp (reflectD J d)).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) where
  app a := (unitD J d).app ((diagram Kᵒᵖ).obj a)
  naturality p := (unitD J d).naturality ((diagram Kᵒᵖ).map p)
  naturality_naturality m := (unitD J d).naturality_naturality ((diagram Kᵒᵖ).map₂ m)
  naturality_id a := by
    have h := (StrongTransPrecomposition.strongTrans (diagram Kᵒᵖ) (unitD J d)).naturality_id a
    have e : (((diagram Kᵒᵖ).comp (Pseudofunctor.id _)).mapId a).hom =
        ((diagram Kᵒᵖ).mapId a).hom := Category.comp_id _
    erw [e] at h
    rw [TripleComparison.mapId_hom (diagram Kᵒᵖ) (reflectD J d) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) a]
    exact h
  naturality_comp p q := by
    have h := (StrongTransPrecomposition.strongTrans (diagram Kᵒᵖ) (unitD J d)).naturality_comp p q
    have e : (((diagram Kᵒᵖ).comp (Pseudofunctor.id _)).mapComp p q).hom =
        ((diagram Kᵒᵖ).mapComp p q).hom := Category.comp_id _
    erw [e] at h
    rw [TripleComparison.mapComp_hom (diagram Kᵒᵖ) (reflectD J d) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) p q]
    exact h


def inputD : Pseudofunctor.StrongTrans (nerve (generators J d)) (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (nerve (diagram Kᵒᵖ))) :=
  inputStrong (generators J d) (diagram Kᵒᵖ) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (genUnit J d)

def nerveBridge : Bicategory.Equivalence (nerve (generators J d)) (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (nerve (diagram Kᵒᵖ))) :=
  assemble (inputD J d) (fun Z => ⟨promote ((inputD J d).app Z)
    (fun a => cmp J d ((diagram Kᵒᵖ).obj ⟨op a.as⟩) Z),rfl⟩)

def evalStacks : Pseudofunctor.StrongTrans (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (nerve (diagram Kᵒᵖ))) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) where
  app X := evaluate X.val
  naturality {X Z} f := evaluationSquareAt X.val Z.val f.hom
  naturality_naturality {X Z p q} m := (evaluationSquare X.val Z.val).hom.naturality m.hom
  naturality_id X := by
    let N := nerve (diagram Kᵒᵖ)
    have k : (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp
        (nerve (diagram Kᵒᵖ))).mapId X).hom = (N.mapId X.val).hom :=
      (congrArg (fun r => r ≫ (N.mapId X.val).hom) (N.map₂_id _)).trans (Category.id_comp _)
    rw [k]
    exact (KUOS.Architecture.DependentOriginationEtaV54.evaluationStrong K).naturality_id X.val
  naturality_comp p q := by
    let N := nerve (diagram Kᵒᵖ)
    have k : (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp
        (nerve (diagram Kᵒᵖ))).mapComp p q).hom = (N.mapComp p.hom q.hom).hom :=
      (congrArg (fun r => r ≫ (N.mapComp p.hom q.hom).hom) (N.map₂_id _)).trans (Category.id_comp _)
    rw [k]
    exact (KUOS.Architecture.DependentOriginationEtaV54.evaluationStrong K).naturality_comp p.hom q.hom

def nerveInclusion : Bicategory.Equivalence (nerve (generators J d)) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) :=
  chain (nerveBridge J d) (assemble (evalStacks J) (fun Z => ⟨evaluationEquivalence Z.val,rfl⟩))

theorem directedAdm : admissible (generators J d) J :=
  fun Z => stackOfEquivalence J _ _ (atObject (nerveInclusion J d) Z) Z.property


theorem fixedD (A : StackObjects J) : InvertibleArrow (d.edge A.val) :=
  (twoTargets _).mpr ⟨d.test _ A,d.test _ (d.out A.val)⟩

theorem invertedD (A : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) : InvertibleArrow ((reflectD J d).map (d.edge A)) := by
  let L := reflectD J d
  let p := d.edge A
  have t (Z : StackObjects J) : (Bicategory.precomp Z.val (L.map p).hom).IsEquivalence :=
    (transferTest p (L.map p).hom (d.edge A) (d.edge (d.out A).val) Z.val
      ((unitD J d).naturality p).symm (d.test _ Z) (d.test _ Z)).mp (d.test _ Z)
  obtain ⟨z,hz⟩ := (twoTargets (L.map p).hom).mpr ⟨t (L.obj A), t (L.obj (d.out A).val)⟩
  refine ⟨liftEquivalence (fun F : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) => F.IsStack J)
    (X := L.obj A) (Y := L.obj (d.out A).val) z, ?_⟩
  exact congrArg (fun q : ((L.obj A).val ⟶ (L.obj (d.out A).val).val) =>
    (InducedBicategory.mkHom q : L.obj A ⟶ L.obj (d.out A).val)) hz

variable (E : Type w) [Bicategory.{u,u} E]
def inducedUnit (G : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (StackObjects J))
    (t : Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (G.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))) :
    Pseudofunctor.StrongTrans (Pseudofunctor.id (StackObjects J)) (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp G) where
  app A := InducedBicategory.mkHom (t.app A.val)
  naturality f := {
    hom := ⟨(t.naturality f.hom).hom⟩
    inv := ⟨(t.naturality f.hom).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact (t.naturality f.hom).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact (t.naturality f.hom).inv_hom_id }
  naturality_naturality m := by
    apply InducedBicategory.hom₂_ext
    exact t.naturality_naturality m.hom
  naturality_id A := by
    apply InducedBicategory.hom₂_ext
    have h := t.naturality_id A.val
    have e : ((G.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).mapId A.val).hom = ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp G).mapId A).hom.hom := by
      have k : ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp G).mapId A).hom = (G.mapId A.val).hom :=
        (congrArg (fun r => r ≫ (G.mapId A.val).hom) (G.map₂_id _)).trans (Category.id_comp _)
      exact (Category.comp_id (G.mapId A.val).hom.hom).trans (congrArg (fun r => r.hom) k.symm)
    erw [e] at h
    exact h
  naturality_comp f g := by
    apply InducedBicategory.hom₂_ext
    have h := t.naturality_comp f.hom g.hom
    have e : ((G.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).mapComp f.hom g.hom).hom = ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp G).mapComp f g).hom.hom := by
      have k : ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp G).mapComp f g).hom = (G.mapComp f.hom g.hom).hom :=
        (congrArg (fun r => r ≫ (G.mapComp f.hom g.hom).hom) (G.map₂_id _)).trans (Category.id_comp _)
      exact (Category.comp_id (G.mapComp f.hom g.hom).hom.hom).trans (congrArg (fun r => r.hom) k.symm)
    erw [e] at h
    exact h

section RestrictExtension
variable (F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E) (ha : admissible F J) (hw : HasWeights F)
def inducedExtensionUnit (ha : admissible F J) (hw : HasWeights F) :
    Pseudofunctor.StrongTrans (Pseudofunctor.id (StackObjects J)) ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension F hw)).comp (stackNerveOf J F ha)) where
  app A := InducedBicategory.mkHom ((extensionUnit F hw).app A.val)
  naturality f := {
    hom := ⟨((extensionUnit F hw).naturality f.hom).hom⟩
    inv := ⟨((extensionUnit F hw).naturality f.hom).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((extensionUnit F hw).naturality f.hom).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((extensionUnit F hw).naturality f.hom).inv_hom_id }
  naturality_naturality m := by
    apply InducedBicategory.hom₂_ext
    exact (extensionUnit F hw).naturality_naturality m.hom
  naturality_id A := by
    apply InducedBicategory.hom₂_ext
    have h := (extensionUnit F hw).naturality_id A.val
    have e : (((extension F hw).comp (nerve F)).mapId A.val).hom = (((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension F hw)).comp (stackNerveOf J F ha)).mapId A).hom.hom := by
      have k : ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension F hw)).mapId A).hom = ((extension F hw).mapId A.val).hom :=
        (congrArg (fun r => r ≫ ((extension F hw).mapId A.val).hom) ((extension F hw).map₂_id _)).trans (Category.id_comp _)
      exact congrArg (fun r => (nerve F).map₂ r ≫ ((nerve F).mapId ((extension F hw).obj A.val)).hom) k.symm
    erw [e] at h
    exact h
  naturality_comp f g := by
    apply InducedBicategory.hom₂_ext
    have h := (extensionUnit F hw).naturality_comp f.hom g.hom
    have e : (((extension F hw).comp (nerve F)).mapComp f.hom g.hom).hom = (((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension F hw)).comp (stackNerveOf J F ha)).mapComp f g).hom.hom := by
      have k : ((((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension F hw)).mapComp f g).hom = ((extension F hw).mapComp f.hom g.hom).hom :=
        (congrArg (fun r => r ≫ ((extension F hw).mapComp f.hom g.hom).hom) ((extension F hw).map₂_id _)).trans (Category.id_comp _)
      exact congrArg (fun r => (nerve F).map₂ r ≫ ((nerve F).mapComp ((extension F hw).map f.hom) ((extension F hw).map g.hom)).hom) k.symm
    erw [e] at h
    exact h

include ha hw in
theorem restrictedCocont : NativeCocont (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension F hw)) :=
  leftCocont _ (stackNerveOf J F ha) (inducedExtensionUnit J E F ha hw)
    (KUOS.Architecture.DependentOriginationEtaV117.restrictedComparison J F ha hw)
end RestrictExtension

def stackRound : Bicategory.Equivalence (Pseudofunctor.id (StackObjects J)) (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (reflectD J d)) := by
  apply assemble (inducedUnit J (reflectD J d) (unitD J d))
  intro A
  obtain ⟨z,hz⟩ := fixedD J d A
  refine ⟨liftEquivalence (fun F : (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) => F.IsStack J) (X := A) (Y := d.out A.val) z, ?_⟩
  exact congrArg (fun q : (A.val ⟶ (d.out A.val).val) =>
    (InducedBicategory.mkHom q : A ⟶ d.out A.val)) hz

theorem pullLocal (R S : Pseudofunctor (StackObjects J) E) : (probeRestriction (reflectD J d) R S).IsEquivalence := by
  let F := probeRestriction (reflectD J d) R S
  let G := probeRestriction ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) ((reflectD J d).comp R) ((reflectD J d).comp S)
  let H := probeRestriction (reflectD J d) (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp ((reflectD J d).comp R)) (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp ((reflectD J d).comp S))
  letI : (F ⋙ G).IsEquivalence :=
    twiceEquivalence ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (reflectD J d) (stackRound J d).hom R S
      (fun A => mapInverse R _ ⟨atObject (stackRound J d) A, rfl⟩)
      (fun A => mapInverse S _ ⟨atObject (stackRound J d) A, rfl⟩)
  letI : (G ⋙ H).IsEquivalence :=
    twiceEquivalence (reflectD J d) ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (unitD J d) ((reflectD J d).comp R) ((reflectD J d).comp S)
      (fun A => mapInverse R _ (invertedD J d A))
      (fun A => mapInverse S _ (invertedD J d A))
  letI : G.IsEquivalence := middle F G H
  exact Functor.isEquivalence_of_comp_right F G


theorem nerveCriterion (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E) (hc : PresheafCocont P) :
    (∀ A, InvertibleArrow (P.map (d.edge A))) ↔ admissible ((diagram Kᵒᵖ).comp P) J := by
  constructor
  · intro hu y
    let B := generatorNerve P y
    have t : (Bicategory.precomp B (d.edge B)).IsEquivalence :=
      (phiTest P B _ y hc (d.edge B)).mp (precompOfInverse _ (hu B) y)
    obtain ⟨e,_⟩ := (twoTargets (d.edge B)).mpr ⟨t,d.test B (d.out B)⟩
    exact stackOfEquivalence J B _ e (d.out B).property
  · intro h A
    have t (y : E) := (phiTest P A _ y hc (d.edge A)).mpr
      (d.test A ⟨generatorNerve P y,h y⟩)
    exact (twoTargets _).mpr ⟨t _, t _⟩

variable (R S : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)))
variable (Z : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)))

def directedObject : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)) := by
  have h := compCocont _ R.val (cocontD J d) R.property
  exact ⟨(reflectD J d).comp R.val, (nerveCriterion J d E _ h).mp
    (fun A => mapInverse R.val _ (invertedD J d A)), h⟩

def directedHom : (R ⟶ S) ⥤ (directedObject J d E R ⟶ directedObject J d E S) where
  obj f := InducedBicategory.mkHom ((probeRestriction (reflectD J d) R.val S.val).obj f.hom)
  map m := ⟨(probeRestriction (reflectD J d) R.val S.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem directedLocal : (directedHom J d E R S).IsEquivalence := by
  let L := forgetHom (fun R : Pseudofunctor (StackObjects J) E => NativeCocont R) R S
  let N := forgetHom (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) (directedObject J d E R) (directedObject J d E S)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI : (probeRestriction (reflectD J d) R.val S.val).IsEquivalence := pullLocal J d E R.val S.val
  letI : (directedHom J d E R S ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ probeRestriction (reflectD J d) R.val S.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (directedHom J d E R S) N.functor

def directedRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)) where
  obj X := directedObject J d E X
  map {X Y} := (directedHom J d E X Y).obj
  map₂ {X Y} := (directedHom J d E X Y).map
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


def stackGen := (directedRestriction J d E).comp (admRestriction J E)

def rebuild : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) :=
  ⟨((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).comp (extension Z.val Z.property.2), restrictedCocont J E Z.val Z.property.1 Z.property.2⟩

def recoverPull : Bicategory.Equivalence ((directedRestriction J d E).obj (rebuild J E Z))
    (admExtension J E Z) := by
  let P := admExtension J E Z
  let z := throughEquivalence P.val (reflectD J d) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (unitD J d)
    ((nerveCriterion J d E P.val P.property.2).mpr P.property.1)
  apply liftEquivalence (fun Q : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E =>
    admissible ((diagram Kᵒᵖ).comp Q) J ∧ PresheafCocont Q)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := z.inv) (g := z.hom)
    z.counit.symm z.unit.symm

theorem stackCriterionD : LocalAndEssential (stackGen J d E) :=
  ⟨fun R S => by
    let F := directedRestriction J d E
    letI : (F.mapFunctor R S).IsEquivalence := directedLocal J d E R S
    letI := (admCriterion J E).1 (F.obj R) (F.obj S)
    exact (inferInstance : (F.mapFunctor R S ⋙ (admRestriction J E).mapFunctor
      (F.obj R) (F.obj S)).IsEquivalence), fun Z =>
    ⟨rebuild J E Z, ⟨chain (carry (admRestriction J E) (recoverPull J d E Z)) (admLift J E Z)⟩⟩⟩

def stackDWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  whiteheadOfCriterion (stackGen J d E) (stackCriterionD J d E)

theorem stackDForward : (stackDWhitehead J d E).forward =
    stackGen J d E := rfl

def stackDReverse := reversePseudo (stackDWhitehead J d E)
def stackDCoherent := coherent (stackDWhitehead J d E)
def stackDUnit := unitEquivalence (stackDWhitehead J d E)
def stackDCounitEquiv := counitEquivalence (stackDWhitehead J d E)

theorem stackDUniversal :
    LocalAndEssential (stackGen J d E) ∧
    LocalAndEssential (stackDReverse J d E) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (stackGen J d E) (stackDReverse J d E)),
      i.hom = (stackDCoherent J d E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (stackDReverse J d E) (stackGen J d E))
        (Pseudofunctor.id _),
      j.hom = (stackDCoherent J d E).datum.base.counit) ∧
    ForwardSwallowtailPredicate (stackDCoherent J d E).datum
      (stackDCoherent J d E).forwardInterchanger ∧
    ReverseSwallowtailPredicate (stackDCoherent J d E).datum
      (stackDCoherent J d E).reverseInterchanger := by
  let E := stackDWhitehead J d E
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩


theorem walkUniversal : LocalAndEssential (stackGen KUOS.Architecture.DependentOriginationEtaV115.point
    (basisArrows _ KUOS.Architecture.DependentOriginationEtaV116.walk) Cat.{0,0}) :=
  stackCriterionD _ _ _
end Directed

section Raw
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58 (presentationLocal liftComparison)
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))

  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))


def rawDirected : Prop := ∃ P : HigherLocalizationFactorization (W := W) R,
  admissible P.lift J ∧ HasWeights P.lift

variable (X Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val))) (Z : (InducedBicategory _ (fun x : Subtype (rawDirected W J) => x.val)))

def rawObject : (InducedBicategory _ (fun x : Subtype (rawDirected W J) => x.val)) :=
  ⟨restrictHigherLocalizedSystem W X.val, ⟨X.val, 𝟙 _, fun x => show (𝟭 (X.val.obj ⟨op (op (W.Q.obj x))⟩)).IsEquivalence by infer_instance⟩,
    X.property⟩

def rawHom : (X ⟶ Y) ⥤ (rawObject W J X ⟶ rawObject W J Y) where
  obj f := InducedBicategory.mkHom ((higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).obj f.hom)
  map m := ⟨(higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem rawLocal : (rawHom W J X Y).IsEquivalence := by
  let L := forgetHom (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) X Y
  let N := forgetHom (rawDirected W J) (rawObject W J X) (rawObject W J Y)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI := presentationLocal W X.val Y.val
  letI : (rawHom W J X Y ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (rawHom W J X Y) N.functor

def rawRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)) (InducedBicategory _ (fun x : Subtype (rawDirected W J) => x.val)) where
  obj X := rawObject W J X
  map {X Y} := (rawHom W J X Y).obj
  map₂ {X Y} := (rawHom W J X Y).map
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

theorem rawEssential :
    ∃ T : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)), Nonempty (Bicategory.Equivalence ((rawRestriction W J).obj T) Z) := by
  obtain ⟨P, ha, hw⟩ := Z.property
  refine ⟨⟨P.lift, ha, hw⟩, ⟨?_⟩⟩
  apply liftEquivalence (rawDirected W J)
  exact liftComparison W Z.val P

theorem rawCriterion : LocalAndEssential (rawRestriction W J) :=
  ⟨rawLocal W J, rawEssential W J⟩


variable (d : Arrows J)
def stackToRaw := (stackGen J d Cat.{u,u}).comp (rawRestriction W J)
theorem stackToRawCriterion : LocalAndEssential (stackToRaw W J d) :=
  compositeCriterion _ _ (stackCriterionD J d Cat.{u,u}) (rawCriterion W J)
def stackRawWhitehead := whiteheadOfCriterion (stackToRaw W J d) (stackToRawCriterion W J d)
def stackRawCoherent := coherent (stackRawWhitehead W J d)
def stackRawUnit := unitEquivalence (stackRawWhitehead W J d)
def stackRawCounit := counitEquivalence (stackRawWhitehead W J d)
end Raw

section Policy
open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV117
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V W : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}

def fee (e : p ⟶ q) : ℕ := Certificate.extra e
theorem feeExt {e f : p ⟶ q} (h : fee e = fee f) : e = f := certExt h
theorem feeId (a : U ⟶ V) : fee (𝟙 a) = 0 := rfl
theorem feeSeq (e : p ⟶ q) (f : q ⟶ r) : fee (e ≫ f) = fee e + fee f := rfl
def prepend (a : U ⟶ V) {b c : V ⟶ W} (e : b ⟶ c) : a ≫ b ⟶ a ≫ c :=
  pasteCert (allowance a 0) e
def appendCell (e : p ⟶ q) (a : V ⟶ W) : p ≫ a ⟶ q ≫ a :=
  pasteCert e (allowance a 0)
theorem feePre (a : U ⟶ V) {b c : V ⟶ W} (e : b ⟶ c) : fee (prepend a e) = fee e :=
  Nat.zero_add _
theorem feePost (e : p ⟶ q) (a : V ⟶ W) : fee (appendCell e a) = fee e :=
  Nat.add_zero _
def rebracket (h : p = q) : p ≅ q := eqToIso h
theorem feeHom (h : p = q) : fee (rebracket h).hom = 0 := by subst q; rfl
theorem feeInv (h : p = q) : fee (rebracket h).inv = 0 := by subst q; rfl

attribute [local simp] feePre feePost feeId feeSeq feeHom feeInv
scoped instance policyBicategory (step : ∀ q, X → R q → X → Prop) (g : X → D) :
    Bicategory (Port.{u,w,v,t,l} step g) where
  toCategoryStruct := inferInstance
  homCategory := fun _ _ => inferInstance
  whiskerLeft := fun f => prepend f
  whiskerRight := fun e a => appendCell e a
  associator f g h := rebracket (Category.assoc f g h)
  leftUnitor f := rebracket (Category.id_comp f)
  rightUnitor f := rebracket (Category.comp_id f)
  whiskerLeft_id := by
    intros
    apply feeExt
    simp
  whiskerLeft_comp := by
    intros
    apply feeExt
    simp
  id_whiskerLeft := by
    intros
    apply feeExt
    simp
  comp_whiskerLeft := by
    intros
    apply feeExt
    simp
  id_whiskerRight := by
    intros
    apply feeExt
    simp
  comp_whiskerRight := by
    intros
    apply feeExt
    simp
  whiskerRight_id := by
    intros
    apply feeExt
    simp
  whiskerRight_comp := by
    intros
    apply feeExt
    simp
  whisker_assoc := by
    intros
    apply feeExt
    simp
  whisker_exchange := by
    intros
    apply feeExt
    simp [Nat.add_comm]
  pentagon := by
    intros
    apply feeExt
    simp
  triangle := by
    intros
    apply feeExt
    simp
end Policy
end
#print axioms input
#print axioms inputIso
#print axioms inputStrong
#print axioms Arrows
#print axioms basisArrows
#print axioms cmp
#print axioms reflectD
#print axioms unitD
#print axioms cocontD
#print axioms generators
#print axioms weightsD
#print axioms genUnit
#print axioms inputD
#print axioms nerveBridge
#print axioms evalStacks
#print axioms nerveInclusion
#print axioms directedAdm
#print axioms fixedD
#print axioms invertedD
#print axioms inducedUnit
#print axioms inducedExtensionUnit
#print axioms restrictedCocont
#print axioms stackRound
#print axioms pullLocal
#print axioms nerveCriterion
#print axioms directedObject
#print axioms directedHom
#print axioms directedLocal
#print axioms directedRestriction
#print axioms stackGen
#print axioms rebuild
#print axioms recoverPull
#print axioms stackCriterionD
#print axioms stackDWhitehead
#print axioms stackDForward
#print axioms stackDReverse
#print axioms stackDCoherent
#print axioms stackDUnit
#print axioms stackDCounitEquiv
#print axioms stackDUniversal
#print axioms walkUniversal
#print axioms rawDirected
#print axioms rawObject
#print axioms rawHom
#print axioms rawLocal
#print axioms rawRestriction
#print axioms rawEssential
#print axioms rawCriterion
#print axioms stackToRaw
#print axioms stackToRawCriterion
#print axioms stackRawWhitehead
#print axioms stackRawCoherent
#print axioms stackRawUnit
#print axioms stackRawCounit
#print axioms fee
#print axioms feeExt
#print axioms feeId
#print axioms feeSeq
#print axioms prepend
#print axioms appendCell
#print axioms feePre
#print axioms feePost
#print axioms rebracket
#print axioms feeHom
#print axioms feeInv
#print axioms policyBicategory
end KUOS.Architecture.DependentOriginationEtaV118
