import KUOS.Architecture.DependentOriginationEtaV115

/-! Reflection at an initial chart, its exact boundary and policy refinement.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV116
open CategoryTheory Opposite CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4 (isStackBot)
open KUOS.Architecture.DependentOriginationEtaV31 (cancelPair)
open KUOS.Architecture.DependentOriginationEtaV32 (inclusion)
open KUOS.Architecture.DependentOriginationEtaV53 (leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV115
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
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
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
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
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
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67
open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71
open KUOS.Architecture.DependentOriginationEtaV72
open KUOS.Architecture.DependentOriginationEtaV73
open KUOS.Architecture.DependentOriginationEtaV74
open KUOS.Architecture.DependentOriginationEtaV75
open KUOS.Architecture.DependentOriginationEtaV76
open KUOS.Architecture.DependentOriginationEtaV78
open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57
open KUOS.Architecture.DependentOriginationEtaV86
open KUOS.Architecture.DependentOriginationEtaV87
open KUOS.Architecture.DependentOriginationEtaV88
open KUOS.Architecture.DependentOriginationEtaV89
open KUOS.Architecture.DependentOriginationEtaV90
open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79
open KUOS.Architecture.DependentOriginationEtaV92
open KUOS.Architecture.DependentOriginationEtaV93
open KUOS.Architecture.DependentOriginationEtaV94
open KUOS.Architecture.DependentOriginationEtaV95
open KUOS.Architecture.DependentOriginationEtaV96
open KUOS.Architecture.DependentOriginationEtaV97
open KUOS.Architecture.DependentOriginationEtaV98
open KUOS.Architecture.DependentOriginationEtaV99
open KUOS.Architecture.DependentOriginationEtaV100
open KUOS.Architecture.DependentOriginationEtaV101
open KUOS.Architecture.DependentOriginationEtaV80
open KUOS.Architecture.DependentOriginationEtaV102
open KUOS.Architecture.DependentOriginationEtaV103
open KUOS.Architecture.DependentOriginationEtaV104
open KUOS.Architecture.DependentOriginationEtaV105
open KUOS.Architecture.DependentOriginationEtaV106
open KUOS.Architecture.DependentOriginationEtaV107
open KUOS.Architecture.DependentOriginationEtaV108
open KUOS.Architecture.DependentOriginationEtaV109
open KUOS.Architecture.DependentOriginationEtaV110
open KUOS.Architecture.DependentOriginationEtaV111
open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence)
open KUOS.Architecture.DependentOriginationEtaV113
open KUOS.Architecture.DependentOriginationEtaV29
open KUOS.Architecture.DependentOriginationEtaV52 (repMap)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
universe u w v t l

section Chart
variable {C : Type u} [Category.{u} C]
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) {o x : C} (f : o ⟶ x)

def atChart : F.DescentData (X := fun _ : Unit => o) (fun _ => f) ⥤ F.obj ⟨op o⟩ where
  obj D := D.obj ()
  map m := m.hom ()
  map_id _ := rfl
  map_comp _ _ := rfl

theorem chartFaithful : (atChart F f).Faithful where
  map_injective {D E m n} h := by
    apply Pseudofunctor.DescentData.hom_ext
    rintro ⟨⟩
    exact h

variable [Mono f]
theorem chartFull : (atChart F f).Full where
  map_surjective {D E} m := by
    refine ⟨{ hom := fun _ => m, comm := ?_ },rfl⟩
    rintro y q ⟨⟩ ⟨⟩ a b ha hb
    have e := (cancel_mono f).mp (ha.trans hb.symm)
    subst b
    rw [D.hom_self q (i := ()) a ha,E.hom_self q (i := ()) a ha,
      Category.comp_id,Category.id_comp]

def singleDatum (M : F.obj ⟨op o⟩) :
    F.DescentData (X := fun _ : Unit => o) (fun _ => f) where
  obj _ := M
  hom y q _ _ a b ha hb := eqToHom (by
    have e : a = b := (cancel_mono f).mp (ha.trans hb.symm)
    subst b
    rfl)
  pullHom_hom z y g q q' h _ _ a b ha hb ga gb ea eb := by
    have e : a = b := (cancel_mono f).mp (ha.trans hb.symm)
    subst b
    subst ga
    subst gb
    simp [Pseudofunctor.LocallyDiscreteOpToCat.pullHom, ← Cat.Hom₂.comp_app]
  hom_self := by intros; rfl
  hom_comp := by intros; simp

theorem chartEquivalence : (atChart F f).IsEquivalence where
  full := chartFull F f
  faithful := chartFaithful F f
  essSurj := ⟨fun M => ⟨singleDatum F f M,⟨Iso.refl _⟩⟩⟩

theorem monoTest :
    F.IsStackFor (Sieve.generate (Presieve.ofArrows (fun _ : Unit => o) (fun _ => f))).arrows ↔
      (F.map f.op.toLoc).toFunctor.IsEquivalence := by
  rw [F.IsStackFor_generate_iff,F.isStackFor_ofArrows_iff]
  let D := F.toDescentData (X := fun _ : Unit => o) (fun _ => f)
  letI := chartEquivalence F f
  change D.IsEquivalence ↔ (D ⋙ atChart F f).IsEquivalence
  constructor
  · intro h
    infer_instance
  · intro h
    exact cancelDescentPostcomp D (atChart F f)
end Chart

section Base
variable {C : Type u} [Category.{u} C]
structure Basis (J : GrothendieckTopology C) where
  root : C
  leg (x : C) : root ⟶ x
  unique (x : C) (a : root ⟶ x) : a = leg x
  mono (x : C) : Mono (leg x)
  covers (x : C) : Sieve.generate (Presieve.ofArrows (fun _ : Unit => root)
    (fun _ => leg x)) ∈ J x
  exhaust (x : C) (S : Sieve x) : S ∈ J x → S = ⊤ ∨
    S = Sieve.generate (Presieve.ofArrows (fun _ : Unit => root) (fun _ => leg x))

variable {J : GrothendieckTopology C} (b : Basis J)
  (F G : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})

include b in
theorem stackTest : F.IsStack J ↔ ∀ x, (F.map (b.leg x).op.toLoc).toFunctor.IsEquivalence := by
  constructor
  · intro h x
    letI := b.mono x
    exact (monoTest F (b.leg x)).mp (F.isStackFor' _ (b.covers x))
  · intro h
    apply Pseudofunctor.IsStack.of_isStackFor
    intro x S k
    rcases b.exhaust x S k with rfl|rfl
    · letI := isStackBot F
      exact F.isStackFor' (⊤ : Sieve x) ((⊥ : GrothendieckTopology C).top_mem x)
    · letI := b.mono x
      exact (monoTest F (b.leg x)).mpr (h x)

def fixedDiagram (A : Cat.{u,u}) : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} where
  obj _ := A
  map _ := 𝟙 A
  map₂ _ := 𝟙 _
  map₂_id _ := rfl
  map₂_comp _ _ := (Category.id_comp _).symm
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_whisker_left := by intros; simp
  map₂_whisker_right := by intros; simp
  map₂_associator := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp
  map₂_left_unitor := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp
  map₂_right_unitor := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp

abbrev flat := fixedDiagram (C := C) (F.obj ⟨op b.root⟩)

theorem flatStack : (flat b F).IsStack J := by
  apply (stackTest b _).mpr
  intro x
  change (𝟭 (F.obj ⟨op b.root⟩)).IsEquivalence
  infer_instance

abbrev legAt (X : LocallyDiscrete Cᵒᵖ) : X ⟶ LocallyDiscrete.mk (op b.root) :=
  (b.leg X.as.unop).op.toLoc

theorem legComp {X Y : LocallyDiscrete Cᵒᵖ} (f : X ⟶ Y) :
    f ≫ legAt b Y = legAt b X :=
  congrArg (fun a : b.root ⟶ X.as.unop => a.op.toLoc)
    (b.unique _ (b.leg Y.as.unop ≫ f.as.unop))

def restrictUnit : F ⟶ flat b F where
  app X := F.map (legAt b X)
  naturality {X Y} f := (F.mapComp' f (legAt b Y) (legAt b X) (legComp b f)).symm
  naturality_naturality {X Y f g} m := by
    have e := LocallyDiscrete.eq_of_hom m
    subst g
    have k : m = 𝟙 f := Subsingleton.elim _ _
    subst m
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (F.mapComp' (𝟙 X) (legAt b X) (legAt b X) (Category.id_comp _)).inv.toNatTrans.app x ≫ 𝟙 _ =
      (F.map (legAt b X)).toFunctor.map ((F.mapId X).hom.toNatTrans.app x) ≫ 𝟙 _ ≫ 𝟙 _
    rw [F.mapComp'_id_comp_inv]
    simp
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (F.mapComp'₀₂₃_inv f g (legAt b Z) (f ≫ g) (legAt b Y) (legAt b X)
        rfl (legComp b g) (legComp b (f ≫ g)))
    rw [F.mapComp'_eq_mapComp] at e
    simpa [flat,fixedDiagram] using e

def repeatAt (p : F ⟶ G) : flat b F ⟶ flat b G where
  app _ := p.app ⟨op b.root⟩
  naturality _ := Iso.refl _
  naturality_naturality := by intros; simp [fixedDiagram]
  naturality_id := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
  naturality_comp := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]

def repeatHom : (F ⟶ G) ⥤ (flat b F ⟶ flat b G) where
  obj := repeatAt b F G
  map m := { as := {
    app := fun _ => m.as.app ⟨op b.root⟩
    naturality := by
      intro X Y f
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext x
      change (m.as.app ⟨op b.root⟩).toNatTrans.app x ≫ 𝟙 _ =
        𝟙 _ ≫ (m.as.app ⟨op b.root⟩).toNatTrans.app x
      rw [Category.id_comp,Category.comp_id] } }
  map_id _ := by apply Pseudofunctor.StrongTrans.homCategory.ext; intro X; rfl
  map_comp _ _ := by apply Pseudofunctor.StrongTrans.homCategory.ext; intro X; rfl

def unitSquareAt (p : F ⟶ G) : restrictUnit b F ≫ repeatAt b F G p ≅ p ≫ restrictUnit b G := by
  refine Pseudofunctor.StrongTrans.isoMk (fun X => p.naturality (legAt b X)) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let k := f.as.unop
  let a := b.leg Y.as.unop
  let d := b.leg X.as.unop
  have h : a ≫ k = d := b.unique _ _
  let A := (p.app ⟨op b.root⟩).toFunctor
  let B := (G.map a.op.toLoc).toFunctor
  let r := (F.map k.op.toLoc).toFunctor.obj x
  let s := (p.app X).toFunctor.obj x
  let i := (Cat.Hom.toNatIso (F.mapComp' k.op.toLoc a.op.toLoc d.op.toLoc (legComp b f))).app x
  let j := (Cat.Hom.toNatIso (G.mapComp' k.op.toLoc a.op.toLoc d.op.toLoc (legComp b f))).app s
  have e : (rho p d x).hom ≫ j.hom =
      A.map i.hom ≫ (rho p a r).hom ≫ B.map (rho p k x).hom := rho_comp p k a d h x
  change (rho p a r).hom ≫ (𝟙 _ ≫ B.map (rho p k x).hom ≫ 𝟙 _ ≫ j.inv ≫ 𝟙 _) =
    (𝟙 _ ≫ A.map i.inv ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ (rho p d x).hom
  simp only [Category.id_comp,Category.comp_id]
  apply (cancel_mono j.hom).mp
  simp only [Category.assoc,Iso.inv_hom_id,Category.comp_id,e,← Functor.map_comp_assoc]
  erw [A.map_id ((F.map k.op.toLoc ≫ F.map a.op.toLoc).toFunctor.obj x)]
  rw [Category.id_comp]

def compareUnit : repeatHom b F G ⋙ Bicategory.precomp (flat b G) (restrictUnit b F) ≅
    Bicategory.postcomp F (restrictUnit b G) := by
  refine NatIso.ofComponents (unitSquareAt b F G) ?_
  intro p q m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact m.as.naturality (legAt b X)

def rootIso : (restrictUnit b F).app ⟨op b.root⟩ ≅ 𝟙 _ := by
  change F.map (b.leg b.root).op.toLoc ≅ 𝟙 _
  rw [← b.unique b.root (𝟙 _)]
  exact F.mapId _

def secondSquare (p : flat b F ⟶ G) :
    repeatAt b F G (restrictUnit b F ≫ p) ≅
      restrictUnit b (flat b F) ≫ repeatAt b (flat b F) G p := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun _ => Bicategory.whiskerRightIso (rootIso b F) (p.app ⟨op b.root⟩)) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let A := (p.app ⟨op b.root⟩).toFunctor
  let m := A.map ((rootIso b F).hom.toNatTrans.app x)
  change m ≫ (𝟙 _ ≫ A.map (((restrictUnit b (flat b F)).naturality f).hom.toNatTrans.app x) ≫
    𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ m
  have e : ((restrictUnit b (flat b F)).naturality f).hom.toNatTrans.app x = 𝟙 x := by
    change ((flat b F).mapComp' f (legAt b Y) (legAt b X) (legComp b f)).inv.toNatTrans.app x = 𝟙 x
    have aux : ∀ (q : X ⟶ LocallyDiscrete.mk (op b.root)) (h : f ≫ legAt b Y = q),
        ((flat b F).mapComp' f (legAt b Y) q h).inv.toNatTrans.app x = 𝟙 x := by
      intro q h
      subst q
      rw [Pseudofunctor.mapComp'_eq_mapComp]
      rfl
    exact aux _ (legComp b f)
  rw [e]
  erw [A.map_id x]
  simp only [Category.id_comp,Category.comp_id]
  exact Category.comp_id m

def compareTwice : Bicategory.precomp G (restrictUnit b F) ⋙ repeatHom b F G ≅
    Bicategory.postcomp (flat b F) (restrictUnit b G) := by
  refine Iso.trans ?_ (compareUnit b (flat b F) G)
  refine NatIso.ofComponents (secondSquare b F G) ?_
  intro p q m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  exact ((m.as.app ⟨op b.root⟩).toNatTrans.naturality
    ((rootIso b F).hom.toNatTrans.app x)).symm

theorem postUnit (h : G.IsStack J) : (Bicategory.postcomp F (restrictUnit b G)).IsEquivalence := by
  let e := promote (restrictUnit b G) (fun X => (stackTest b G).mp h X.as.unop)
  let E := CategoryTheory.Equivalence.mk (Bicategory.postcomp F e.inv)
    (Bicategory.postcomp F e.hom)
    ((Bicategory.rightUnitorNatIso F _).symm ≪≫
      (Bicategory.postcomposing F _ _).mapIso e.counit.symm ≪≫
      (Bicategory.associatorNatIsoLeft F e.inv e.hom).symm)
    (Bicategory.associatorNatIsoLeft F e.hom e.inv ≪≫
      (Bicategory.postcomposing F _ _).mapIso e.unit.symm ≪≫
      Bicategory.rightUnitorNatIso F _)
  exact E.isEquivalence_inverse


theorem homUniversal (h : G.IsStack J) : (Bicategory.precomp G (restrictUnit b F)).IsEquivalence := by
  letI := postUnit b F G h
  letI := postUnit b (flat b F) G h
  letI : (Bicategory.precomp G (restrictUnit b F) ⋙ repeatHom b F G).IsEquivalence :=
    Functor.isEquivalence_of_iso (compareTwice b F G).symm
  letI : (repeatHom b F G ⋙ Bicategory.precomp (flat b G) (restrictUnit b F)).IsEquivalence :=
    Functor.isEquivalence_of_iso (compareUnit b F G).symm
  exact cancelPair (Bicategory.precomp G (restrictUnit b F)) (repeatHom b F G)
    (Bicategory.precomp (flat b G) (restrictUnit b F))

abbrev StackObjects (T : GrothendieckTopology C) := InducedBicategory _ (fun x : Subtype
  (fun A : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} => A.IsStack T) => x.val)

def chosen (b : Basis J) (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) : StackObjects J := ⟨flat b F,flatStack b F⟩

def universalHom (Z : StackObjects J) : (chosen b F ⟶ Z) ≌ (F ⟶ (inclusion J).obj Z) := by
  letI := homUniversal b F Z.val Z.property
  exact (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} => A.IsStack J)
    (chosen b F) Z).trans (Bicategory.precomp Z.val (restrictUnit b F)).asEquivalence

theorem comparisonEquiv (Z : StackObjects J) :
    (KUOS.Architecture.DependentOriginationEtaV53.comparison (inclusion J) (chosen b)
      (restrictUnit b) F Z).IsEquivalence :=
  (universalHom b F Z).isEquivalence_functor

def reflector := leftLift (inclusion J) (chosen b) (restrictUnit b) (comparisonEquiv b)
def globalUnit := liftUnit (inclusion J) (chosen b) (restrictUnit b) (comparisonEquiv b)

theorem preserves : NativeCocont (reflector b) :=
  leftCocont (reflector b) (inclusion J) (globalUnit b) (comparisonEquiv b)

/-- On any site it suffices to construct objectwise universal arrows.
No coherence of choices has to be supplied by the site. -/
theorem assembleSite (T : GrothendieckTopology C)
    (O : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} → StackObjects T)
    (d : ∀ A, A ⟶ (inclusion T).obj (O A))
    (h : ∀ A (Z : StackObjects T), (Bicategory.precomp Z.val (d A)).IsEquivalence) :
    ∃ L : Pseudofunctor (Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) (StackObjects T),
      NativeCocont L ∧ L.obj = O ∧ Nonempty (Pseudofunctor.StrongTrans
        (Pseudofunctor.id _) (L.comp (inclusion T))) := by
  have k : ∀ A Z, (KUOS.Architecture.DependentOriginationEtaV53.comparison
      (inclusion T) O d A Z).IsEquivalence := by
    intro A Z
    letI := h A Z
    exact ((forgetHom (fun B : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u} =>
      B.IsStack T) (O A) Z).trans (Bicategory.precomp Z.val (d A)).asEquivalence).isEquivalence_functor
  let L := leftLift (inclusion T) O d k
  let η := liftUnit (inclusion T) O d k
  exact ⟨L,leftCocont L (inclusion T) η k,rfl,⟨η⟩⟩
end Base

section Walk
def low (x : Bool) : false ⟶ x := homOfLE (by cases x <;> decide)

theorem lowCover (x : Bool) :
    Sieve.generate (Presieve.ofArrows (fun _ : Unit => false) (fun _ => low x)) ∈
      KUOS.Architecture.DependentOriginationEtaV115.point x := by
  intro f
  rw [Subsingleton.elim f (low x)]
  exact Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())

def walk : Basis KUOS.Architecture.DependentOriginationEtaV115.point where
  root := false
  leg := low
  unique _ _ := Subsingleton.elim _ _
  mono _ := by constructor; intros; exact Subsingleton.elim _ _
  covers := lowCover
  exhaust x S h := by
    by_cases e : S = ⊤
    · exact Or.inl e
    right
    apply le_antisymm
    · intro y f k
      cases y
      · exact lowCover x f
      · cases x
        · exact False.elim ((by decide : ¬ true ≤ false) (leOfHom f))
        · rw [Subsingleton.elim f (𝟙 true)] at k
          exact False.elim (e (Sieve.id_mem_iff_eq_top.mp k))
    · rw [Sieve.generate_le_iff]
      rintro y f ⟨i⟩
      exact h _

theorem walkValue (F : Pseudofunctor (LocallyDiscrete Boolᵒᵖ) Cat.{0,0}) (x : Bool) :
    ((reflector walk).obj F).val.obj ⟨op x⟩ = F.obj ⟨op false⟩ := rfl

theorem walkRepair : (flat walk (testSystem false)).IsStack
    KUOS.Architecture.DependentOriginationEtaV115.point ∧
    ¬ (testSystem false).IsStack KUOS.Architecture.DependentOriginationEtaV115.point :=
  ⟨flatStack walk _,failedReflection⟩

def upper : GrothendieckTopology Bool where
  sieves x := {S | ∀ f : true ⟶ x, S f}
  top_mem' _ _ := trivial
  pullback_stable' _ _ _ f h g := h (g ≫ f)
  transitive' _ _ h R k f := by
    have a := @k true f (h f) (𝟙 true)
    change R (𝟙 true ≫ f) at a
    rwa [Category.id_comp] at a

open KUOS.Architecture.DependentOriginationEtaV31 (Live reflectSystem)
abbrev twins := reflectSystem upper (fixedDiagram (Cat.of (Discrete Bool)))
def twin (z : Bool) : twins.obj ⟨op true⟩ := fun _ => Discrete.mk z

theorem localUnique : Subsingleton (twins.obj ⟨op false⟩) := by
  constructor
  intro a c
  funext i
  exact False.elim (i.down (fun f => False.elim ((by decide : ¬ true ≤ false) (leOfHom f))))

theorem twinSurj : (twins.map (low true).op.toLoc).toFunctor.EssSurj := by
  constructor
  intro y
  exact ⟨twin false,⟨eqToIso (localUnique.elim _ y)⟩⟩

theorem twinNotFull : ¬ (twins.map (low true).op.toLoc).toFunctor.Full := by
  intro h
  let G := (twins.map (low true).op.toLoc).toFunctor
  letI : G.Full := h
  let m := G.preimage (eqToHom (localUnique.elim (G.obj (twin false)) (G.obj (twin true))))
  let i : Live upper ⟨op true⟩ := ⟨fun k => k (𝟙 true)⟩
  have e : false = true := Discrete.eq_of_hom (m i)
  exact Bool.noConfusion e

theorem twinSeparation :
    let D := twins.toDescentData (X := fun _ : Unit => false) (fun _ => low true)
    D.EssSurj ∧ ¬ D.Full := by
  let D := twins.toDescentData (X := fun _ : Unit => false) (fun _ => low true)
  let V := atChart twins (low true)
  letI : Mono (low true) := walk.mono true
  letI : V.IsEquivalence := chartEquivalence twins (low true)
  letI : (D ⋙ V).EssSurj := twinSurj
  refine ⟨Functor.essSurj_of_comp_fully_faithful D V,?_⟩
  intro h
  letI : D.Full := h
  exact twinNotFull (inferInstance : (D ⋙ V).Full)
end Walk

section Policy
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V W : Port.{u,w,v,t,l} step g}

def Refines (p q : U ⟶ V) : Prop := ∀ a post S,
  passes step post (p.val a) S → passes step post (q.val a) S

theorem reflCell (p : U ⟶ V) : Refines p p := fun _ _ _ h => h

theorem vertical {p q r : U ⟶ V} (h : Refines p q) (k : Refines q r) :
    Refines p r := fun a P S e => k a P S (h a P S e)

theorem horizontal {p q : U ⟶ V} {r s : V ⟶ W} (h : Refines p q) (k : Refines r s) :
    Refines (p ≫ r) (q ≫ s) := by
  intro a P S e
  apply (passesGraft step (q.val a) s.val P S).mpr
  apply h
  exact passesMono step (p.val a) (fun z => passes step P (r.val z))
    (fun z => passes step P (s.val z)) S (fun z T => k z P T)
    ((passesGraft step (p.val a) r.val P S).mp e)

theorem interchange {p q r : U ⟶ V} {s t' z : V ⟶ W}
    (h : Refines p q) (k : Refines q r) (m : Refines s t') (n : Refines t' z) :
    horizontal (vertical h k) (vertical m n) = vertical (horizontal h m) (horizontal k n) :=
  Subsingleton.elim _ _

/- Both queries are safe on every input. Only the first can return true. -/
def trial (q _a r b : Bool) := (r = false ∨ q = false) ∧ b = r

def gate : Port.{0,0,0,0,0} (R := fun _ => Bool) trial (fun _ => ()) where
  Out := Unit
  valid _ _ := True
  safe _ _ _ bad := bad.2 ⟨Plan.done (),by rw [accepts]; intros; rfl⟩

def askOnce (q : Bool) : gate ⟶ gate := by
  refine ⟨fun _ => Plan.ask q (fun _ => Plan.done ()),?_⟩
  intro a S _
  rw [passes]
  exact ⟨fun _ _ => ⟨false,false,Or.inl rfl,rfl⟩,fun _ _ => by rw [passes]; trivial⟩

theorem strictCell : Refines (askOnce false) (askOnce true) ∧
    ¬ Refines (askOnce true) (askOnce false) := by
  constructor
  · intro a P S h
    change passes trial P (Plan.ask false (fun _ => Plan.done ())) S at h
    change passes trial P (Plan.ask true (fun _ => Plan.done ())) S
    rw [passes] at h ⊢
    refine ⟨fun _ _ => ⟨false,false,Or.inl rfl,rfl⟩,?_⟩
    rintro r ⟨y,x,k,d,e⟩
    have u : r = false := d.elim id (fun a => False.elim (Bool.noConfusion a))
    subst u
    have eq : afterRead trial S true false = afterRead trial S false false := by
      funext z
      apply propext
      constructor
      · rintro ⟨v,w,_,j⟩
        exact ⟨v,w,Or.inl rfl,j⟩
      · rintro ⟨v,w,_,j⟩
        exact ⟨v,w,Or.inl rfl,j⟩
    rw [eq]
    exact h.2 false ⟨y,x,k,Or.inl rfl,e⟩
  · intro h
    let P := fun (_ : Unit) (S : Bool → Prop) => ¬ S true
    have k := h () P (fun _ => True)
    change passes trial P (Plan.ask true (fun _ => Plan.done ())) _ →
      passes trial P (Plan.ask false (fun _ => Plan.done ())) _ at k
    rw [passes,passes] at k
    have a : ∀ r, (∃ y, afterRead trial (fun _ => True) true r y) →
        passes trial P (Plan.done ()) (afterRead trial (fun _ => True) true r) := by
      intro r _
      rw [passes]
      rintro ⟨x,_,d,e⟩
      exact d.elim (fun j => Bool.noConfusion (e.trans j)) Bool.noConfusion
    have z := (k ⟨fun _ _ => ⟨false,false,Or.inl rfl,rfl⟩,a⟩).2 true
      ⟨true,false,trivial,Or.inr rfl,rfl⟩
    rw [passes] at z
    exact z ⟨false,trivial,Or.inr rfl,rfl⟩
end Policy
end
#print axioms atChart
#print axioms chartFaithful
#print axioms chartFull
#print axioms singleDatum
#print axioms chartEquivalence
#print axioms monoTest
#print axioms Basis
#print axioms stackTest
#print axioms fixedDiagram
#print axioms flat
#print axioms flatStack
#print axioms legAt
#print axioms legComp
#print axioms restrictUnit
#print axioms repeatAt
#print axioms repeatHom
#print axioms unitSquareAt
#print axioms compareUnit
#print axioms rootIso
#print axioms secondSquare
#print axioms compareTwice
#print axioms postUnit
#print axioms homUniversal
#print axioms StackObjects
#print axioms chosen
#print axioms universalHom
#print axioms comparisonEquiv
#print axioms reflector
#print axioms globalUnit
#print axioms preserves
#print axioms assembleSite
#print axioms low
#print axioms lowCover
#print axioms walk
#print axioms walkValue
#print axioms walkRepair
#print axioms upper
#print axioms twins
#print axioms twin
#print axioms localUnique
#print axioms twinSurj
#print axioms twinNotFull
#print axioms twinSeparation
#print axioms Refines
#print axioms reflCell
#print axioms vertical
#print axioms horizontal
#print axioms interchange
#print axioms trial
#print axioms gate
#print axioms askOnce
#print axioms strictCell
end KUOS.Architecture.DependentOriginationEtaV116
