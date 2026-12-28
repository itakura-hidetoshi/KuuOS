import KUOS.Architecture.DependentOriginationEtaV199

/-! Cofiltered descent, intrinsic probe criteria and root holonomy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV200
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV198
open KUOS.Architecture.DependentOriginationEtaV197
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
open KUOS.Architecture.DependentOriginationEtaV25 (forwardModification reverseModification)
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
set_option maxHeartbeats 2300000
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

open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV127 (allStackWeights)
open KUOS.Architecture.DependentOriginationEtaV66 (catWeights)

open KUOS.Architecture.DependentOriginationEtaV5 (pseudoAssocEq)
open KUOS.Architecture.DependentOriginationEtaV59 (comparisonSquare)
open KUOS.Architecture.DependentOriginationEtaV65 (includeFull includeLocal includeCriterionIff)
open KUOS.Architecture.DependentOriginationEtaV114 (intermediateDescent)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions AdmissibleOnly restriction
  recoverContext extendContext presentation inverseRestriction universalCriterion
  restrictionLocal rawAdmissible)

open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV59 (precomposeEquivalence rightIdentity)
open KUOS.Architecture.DependentOriginationEtaV62 (leftIdentityEq)
open KUOS.Architecture.DependentOriginationEtaV63 (restrictedPull restrictedComp restrictedId)

open KUOS.Architecture.DependentOriginationEtaV143

open KUOS.Architecture.DependentOriginationEtaV144 (liftedIso liftedMap)
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146

open KUOS.Architecture.DependentOriginationEtaV147
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV25 (actualUnit actualCounit forwardUnit forwardCounit reverseCounit)

open KUOS.Architecture.DependentOriginationEtaV150

open KUOS.Architecture.DependentOriginationEtaV151Frames

open KUOS.Architecture.DependentOriginationEtaV152

open KUOS.Architecture.DependentOriginationEtaV153

open KUOS.Architecture.DependentOriginationEtaV154

open KUOS.Architecture.DependentOriginationEtaV155

open KUOS.Architecture.DependentOriginationEtaV156
open KUOS.Architecture.DependentOriginationEtaV157

open KUOS.Architecture.DependentOriginationEtaV158

open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675


open KUOS.Architecture.DependentOriginationEtaV161


open KUOS.Architecture.DependentOriginationEtaV162

open KUOS.Architecture.DependentOriginationEtaV163

open KUOS.Architecture.DependentOriginationEtaV164

open KUOS.Architecture.DependentOriginationEtaV165

open KUOS.Architecture.DependentOriginationEtaV166

open KUOS.Architecture.DependentOriginationEtaV167

open KUOS.Architecture.DependentOriginationEtaV168

open KUOS.Architecture.DependentOriginationEtaV168Supplement

open KUOS.Architecture.DependentOriginationEtaV169

open KUOS.Architecture.DependentOriginationEtaV170

open KUOS.Architecture.DependentOriginationEtaV171

open KUOS.Architecture.DependentOriginationEtaV172

open KUOS.Architecture.DependentOriginationEtaV173
open KUOS.Architecture.DependentOriginationEtaV174
open KUOS.Architecture.DependentOriginationEtaV175
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV178
open KUOS.Architecture.DependentOriginationEtaV179
open KUOS.Architecture.DependentOriginationEtaV180
set_option maxHeartbeats 2300000


open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV182
open KUOS.Architecture.DependentOriginationEtaV183

open KUOS.Architecture.DependentOriginationEtaV184
open KUOS.Architecture.DependentOriginationEtaV185
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaV187
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV189

open KUOS.Architecture.DependentOriginationEtaV190
open KUOS.Architecture.DependentOriginationEtaV191


open KUOS.Architecture.DependentOriginationEtaV192

open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV65 (emptyHomIff)
set_option maxHeartbeats 3600000
open KUOS.Architecture.DependentOriginationEtaV194
open KUOS.Architecture.DependentOriginationEtaV116 (Basis stackTest walk)
open KUOS.Architecture.DependentOriginationEtaV115 (point)
open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV195
open KUOS.Architecture.DependentOriginationEtaV196
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
set_option maxHeartbeats 16000000

section Local
variable {C : Type u} [Category.{u} C] [IsCofiltered C]
  {E : Type w} [Bicategory.{u,u} E] {K : Type u} [Category.{u} K]
  {J : GrothendieckTopology K}



open KUOS.Architecture.DependentOriginationEtaV116 (atChart chartFaithful)
open Pseudofunctor.LocallyDiscreteOpToCat
variable (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsStack (dense197 C)] {x y z : C}

theorem descent200 (f : y ⟶ x) :
    (F.toDescentData (X := fun _ : Unit => y) (fun _ => f)).IsEquivalence := by
  have h := F.isStackFor' _ (show Sieve.generate (Presieve.ofArrows (fun _ : Unit => y)
    (fun _ => f)) ∈ dense197 C x from ⟨y,f,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩)
  rw [F.IsStackFor_generate_iff,F.isStackFor_ofArrows_iff] at h
  exact h
#print axioms descent200

theorem faithful200 (f : y ⟶ x) : (F.map f.op.toLoc).toFunctor.Faithful := by
  letI := descent200 F f
  letI := chartFaithful F f
  change (F.toDescentData (X := fun _ : Unit => y) (fun _ => f) ⋙ atChart F f).Faithful
  infer_instance
#print axioms faithful200

theorem chart200 (f : y ⟶ x) : (atChart F f).Full := by
  constructor
  intro D B m
  refine ⟨{ hom := fun _ => m, comm := ?_ },rfl⟩
  rintro v q ⟨⟩ ⟨⟩ a b ha hb
  obtain ⟨w,g,h⟩ := IsCofilteredOrEmpty.cone_maps a b
  letI := faithful200 F g
  have aux (T : F.DescentData (X := fun _ : Unit => y) (fun _ => f)) :
      (F.map g.op.toLoc).toFunctor.map (T.hom q (i₁ := ()) (i₂ := ()) a b ha hb) =
        (F.mapComp' a.op.toLoc g.op.toLoc (g ≫ a).op.toLoc rfl).inv.toNatTrans.app (T.obj ()) ≫
        (F.mapComp' b.op.toLoc g.op.toLoc (g ≫ a).op.toLoc (by rw [h]; rfl)).hom.toNatTrans.app (T.obj ()) := by
    rw [map_eq_pullHom _ g (g ≫ a) (g ≫ a) rfl h.symm,
      T.pullHom_hom g q (g ≫ q) rfl a b ha hb _ _ rfl h.symm,
      T.hom_self _ _ (by rw [Category.assoc,ha]),Category.id_comp]
  apply (F.map g.op.toLoc).toFunctor.map_injective
  rw [Functor.map_comp,Functor.map_comp,aux B,aux D]
  let i := (F.mapComp' a.op.toLoc g.op.toLoc (g ≫ a).op.toLoc rfl).inv.toNatTrans
  let j := (F.mapComp' b.op.toLoc g.op.toLoc (g ≫ a).op.toLoc (by rw [h]; rfl)).hom.toNatTrans
  refine Eq.trans ?_ (Category.assoc _ _ _).symm
  exact (Category.assoc _ _ _).symm.trans
    ((congrArg (fun t => t ≫ j.app (B.obj ())) (i.naturality m)).trans
      ((Category.assoc _ _ _).trans (congrArg (fun t => i.app (D.obj ()) ≫ t) (j.naturality m))))
#print axioms chart200

theorem full200 (f : y ⟶ x) : (F.map f.op.toLoc).toFunctor.Full := by
  letI := descent200 F f
  letI := chart200 F f
  change (F.toDescentData (X := fun _ : Unit => y) (fun _ => f) ⋙ atChart F f).Full
  infer_instance
#print axioms full200

variable (M : F.obj ⟨op x⟩) {a b : y ⟶ x}

theorem reflect200 (g : z ⟶ y) (p : z ⟶ x) (ha : g ≫ a = p) (hb : g ≫ b = p)
    (s t : (F.map a.op.toLoc).toFunctor.obj M ⟶ (F.map b.op.toLoc).toFunctor.obj M)
    (eq : pullHom s g p p ha hb = pullHom t g p p ha hb) : s = t := by
  letI := faithful200 F g
  apply (F.map g.op.toLoc).toFunctor.map_injective
  rw [map_eq_pullHom s g p p ha hb,map_eq_pullHom t g p p ha hb,eq]
#print axioms reflect200

theorem exists200 (a b : y ⟶ x) :
    ∃ s : (F.map a.op.toLoc).toFunctor.obj M ⟶ (F.map b.op.toLoc).toFunctor.obj M,
      ∀ (w : C) (g : w ⟶ y) (p : w ⟶ x) (ha : g ≫ a = p) (hb : g ≫ b = p),
        pullHom s g p p ha hb = 𝟙 _ := by
  obtain ⟨v,k,e⟩ := IsCofilteredOrEmpty.cone_maps a b
  letI := full200 F k
  let i := (F.mapComp' a.op.toLoc k.op.toLoc (k ≫ a).op.toLoc rfl).inv.toNatTrans.app M
  let j := (F.mapComp' b.op.toLoc k.op.toLoc (k ≫ a).op.toLoc (by rw [e]; rfl)).hom.toNatTrans.app M
  let s := (F.map k.op.toLoc).toFunctor.preimage (i ≫ j)
  have first : pullHom s k (k ≫ a) (k ≫ a) rfl e.symm = 𝟙 _ := by
    let A := (Cat.Hom.toNatIso (F.mapComp' a.op.toLoc k.op.toLoc (k ≫ a).op.toLoc rfl)).app M
    let B := (Cat.Hom.toNatIso (F.mapComp' b.op.toLoc k.op.toLoc (k ≫ a).op.toLoc (by rw [e]; rfl))).app M
    change A.hom ≫ (F.map k.op.toLoc).toFunctor.map
      ((F.map k.op.toLoc).toFunctor.preimage (A.inv ≫ B.hom)) ≫ B.inv = 𝟙 _
    rw [Functor.map_preimage,Category.assoc,Iso.hom_inv_id_assoc,Iso.hom_inv_id]
  refine ⟨s,?_⟩
  intro w g p ha hb
  obtain ⟨t,l,r,h⟩ := refine197 g k
  have he : r ≫ (k ≫ a) = l ≫ p := by rw [← Category.assoc,← h,Category.assoc,ha]
  apply reflect200 F M l (l ≫ p) rfl rfl
  have eq := congrArg (fun u => pullHom u r (l ≫ p) (l ≫ p) he he) first
  dsimp only at eq
  rw [pullHom_pullHom] at eq
  rw [pullHom_pullHom]
  have changeLeg (u v : t ⟶ y) (hu : u ≫ a = l ≫ p) (hu' : u ≫ b = l ≫ p)
      (hv : v ≫ a = l ≫ p) (hv' : v ≫ b = l ≫ p) (e₀ : u = v) :
      pullHom s u (l ≫ p) (l ≫ p) hu hu' = pullHom s v (l ≫ p) (l ≫ p) hv hv' := by
    subst v
    rfl
  refine (changeLeg _ _ (by rw [Category.assoc,ha]) (by rw [Category.assoc,hb])
    (by rw [← h,Category.assoc,ha]) (by rw [← h,Category.assoc,hb]) h).trans (eq.trans ?_)
  simp [Pseudofunctor.LocallyDiscreteOpToCat.pullHom,← Cat.Hom₂.comp_app]
#print axioms exists200

def glue200 (a b : y ⟶ x) := (exists200 F M a b).choose
#print axioms glue200

theorem equal200 (g : z ⟶ y) (p : z ⟶ x) (ha : g ≫ a = p) (hb : g ≫ b = p) :
    pullHom (glue200 F M a b) g p p ha hb = 𝟙 _ :=
  (exists200 F M a b).choose_spec z g p ha hb
#print axioms equal200

def datum200 (f : x ⟶ z) : F.DescentData (X := fun _ : Unit => x) (fun _ => f) where
  obj _ := M
  hom _ _ _ _ a b _ _ := glue200 F M a b
  pullHom_hom w v g q q' h i j a b ha hb ga gb ea eb := by
    obtain ⟨t,k,e⟩ := IsCofilteredOrEmpty.cone_maps ga gb
    apply reflect200 F M k (k ≫ ga) rfl e.symm
    rw [pullHom_pullHom,equal200,equal200]
  hom_self v q i a ha := by
    apply reflect200 F M (𝟙 v) a (Category.id_comp _) (Category.id_comp _)
    rw [equal200,pullHom_id]
  hom_comp v q i j k a b c ha hb hc := by
    obtain ⟨t,g,h⟩ := IsCofilteredOrEmpty.cone_maps a b
    obtain ⟨w,l,e⟩ := IsCofilteredOrEmpty.cone_maps (g ≫ b) (g ≫ c)
    let r := l ≫ g
    let p := l ≫ g ≫ b
    have ea : r ≫ a = p := by simp only [r,p,Category.assoc,h]
    have eb : r ≫ b = p := Category.assoc _ _ _
    have ec : r ≫ c = p := (Category.assoc _ _ _).trans e.symm
    apply reflect200 F M r p ea ec
    rw [equal200]
    have u := equal200 F M r p ea eb
    have v₀ := equal200 F M r p eb ec
    refine Eq.trans ?_ (show pullHom (glue200 F M a b) r p p ea eb ≫ pullHom (glue200 F M b c) r p p eb ec = 𝟙 _ from by rw [u,v₀,Category.id_comp])
    let A := (Cat.Hom.toNatIso (F.mapComp' a.op.toLoc r.op.toLoc p.op.toLoc (by rw [← ea]; rfl))).app M
    let B := (Cat.Hom.toNatIso (F.mapComp' b.op.toLoc r.op.toLoc p.op.toLoc (by rw [← eb]; rfl))).app M
    let C₀ := (Cat.Hom.toNatIso (F.mapComp' c.op.toLoc r.op.toLoc p.op.toLoc (by rw [← ec]; rfl))).app M
    let U := (F.map r.op.toLoc).toFunctor
    change A.hom ≫ U.map (glue200 F M a b ≫ glue200 F M b c) ≫ C₀.inv =
      (A.hom ≫ U.map (glue200 F M a b) ≫ B.inv) ≫ B.hom ≫ U.map (glue200 F M b c) ≫ C₀.inv
    simp only [Functor.map_comp,Category.assoc,Iso.inv_hom_id_assoc]
#print axioms datum200

theorem equivalence200 (f : y ⟶ x) : (F.map f.op.toLoc).toFunctor.IsEquivalence := by
  letI := descent200 F f
  letI : (atChart F f).IsEquivalence :=
    { full := chart200 F f
      faithful := chartFaithful F f
      essSurj := ⟨fun N => ⟨datum200 F N f,⟨Iso.refl _⟩⟩⟩ }
  change (F.toDescentData (X := fun _ : Unit => y) (fun _ => f) ⋙ atChart F f).IsEquivalence
  infer_instance
#print axioms equivalence200
theorem back200 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E) {z w : C} (g : w ⟶ z)
    (h : split197 d Y z) : split197 d Y w := by
  obtain ⟨X,f,s,r,⟨e⟩⟩ := h
  let a := g.op.op.toLoc
  let U := X.val.map a
  let V := Y.val.map a
  have test (W : AdmissibleOnly (dense197 C) E) (Z : E) :
      (Bicategory.precomp Z (W.val.map a)).IsEquivalence := by
    let F := targetLegs W.val Z
    letI : F.IsStack (dense197 C) := W.property Z
    exact equivalence200 F g
  obtain ⟨u,⟨eu⟩⟩ := identityOfPrecomp U (test X _)
  obtain ⟨v,⟨ev⟩⟩ := identityOfPrecomp V (test Y _)
  let t := V ≫ s ≫ u
  let m := returnIso U u eu (test X _)
  let b := f.hom.app ⟨op (op w)⟩
  let c := f.hom.app ⟨op (op z)⟩
  have k : t ≫ U ≅ V ≫ s :=
    (α_ _ _ _) ≪≫ whiskerLeftIso V ((α_ _ _ _) ≪≫ whiskerLeftIso s m ≪≫ (ρ_ s))
  have l : (t ≫ b) ≫ V ≅ V :=
    (α_ _ _ _) ≪≫ whiskerLeftIso t (f.hom.naturality a).symm ≪≫
    (α_ _ _ _).symm ≪≫ whiskerRightIso k c ≪≫ (α_ _ _ _) ≪≫ whiskerLeftIso V e ≪≫ (ρ_ V)
  refine ⟨X,f,t,r,⟨?_⟩⟩
  exact (ρ_ (t ≫ b)).symm ≪≫ whiskerLeftIso (t ≫ b) ev.symm ≪≫
    (α_ _ _ _).symm ≪≫ whiskerRightIso l v ≪≫ ev
#print axioms back200
theorem cover200 (p : Change J (dense197 C) E)
    (h : ∀ Y : AdmissibleOnly (dense197 C) E, ∃ z, split197 p Y z) : obs196 p := by
  apply (sieve197 p).mpr
  intro Y x
  obtain ⟨z,hz⟩ := h Y
  obtain ⟨w,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs z (p.val.obj x).as.unop.unop
  exact ⟨w,b,forward197 p Y x b (back200 p Y a hz)⟩
#print axioms cover200

theorem witness200 (p : Change J (dense197 C) E)
    (Y : AdmissibleOnly (dense197 C) E) (z : C)
    (r : rigid196 p Y) : split197 p Y z :=
  ⟨Y,𝟙 Y,𝟙 _,r,⟨λ_ _⟩⟩
#print axioms witness200

theorem denseProbe200 (p : Change J (dense197 C) E)
    (h : ∀ Y : AdmissibleOnly (dense197 C) E, ∃ z, split197 p Y z) : coherent196 p :=
  (criterion196 p).mpr (pull194 p (observe196 p (cover200 p h)))
#print axioms denseProbe200
end Local

section Groups
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A : D}

def small200 (A : D) (n : ℕ) : Prop :=
  ∃ (g : A ⟶ A) (s : g ⟶ 𝟙 A), Epi s ∧ Nat.card (CategoryTheory.Aut g) ∣ n
#print axioms small200

theorem intrinsic200 (h : probe181 A) (n : ℕ) : small200 A n := by
  letI : Subsingleton (CategoryTheory.Aut (𝟙 A)) := rigid181 h
  letI : Unique (CategoryTheory.Aut (𝟙 A)) := uniqueOfSubsingleton 1
  exact ⟨𝟙 A,𝟙 _,inferInstance,by simp⟩
#print axioms intrinsic200

theorem exponent200 {n : ℕ} (h : small200 A n) (z : CategoryTheory.Aut (𝟙 A)) :
    z ^ n = 1 := by
  obtain ⟨g,s,hs,d⟩ := h
  exact orderOf_dvd_iff_pow_eq_one.mp (dvd_trans (count192 g s z) d)
#print axioms exponent200

theorem pair200 : small200 A 2 ∧ small200 A 3 ↔ probe181 A := by
  constructor
  · rintro ⟨h,k⟩
    exact probe193 (fun z => powers191 z 2 (exponent200 h z) (exponent200 k z))
  intro h
  exact ⟨intrinsic200 h 2,intrinsic200 h 3⟩
#print axioms pair200

theorem noGo200 (z : CategoryTheory.Aut (𝟙 A)) (bad : z ≠ 1) :
    ¬ small200 A 2 ∨ ¬ small200 A 3 := by
  by_cases h : small200 A 2
  · exact Or.inr (fun k => bad ((rigid181 (pair200.mp ⟨h,k⟩)).elim _ _))
  exact Or.inl h
#print axioms noGo200
end Groups

section Pointwise
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E] (d : Change J T E)

theorem pointwise200
    (h : ∀ (Y : AdmissibleOnly T E) (x : Index K), probe181 (Y.val.obj (d.val.obj x))) :
    coherent196 d := by
  apply (criterion196 d).mpr
  apply probe193
  intro z
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Y
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  let a : CategoryTheory.Aut (𝟙 (Y.val.obj (d.val.obj x))) :=
    ⟨(z.hom.as.app Y).hom.as.app x,(z.inv.as.app Y).hom.as.app x,
      congrArg (fun m => (m.as.app Y).hom.as.app x) z.hom_inv_id,
      congrArg (fun m => (m.as.app Y).hom.as.app x) z.inv_hom_id⟩
  exact congrArg Iso.hom ((rigid181 (h Y x)).elim a (Iso.refl _))
#print axioms pointwise200
end Pointwise

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true




theorem span200 (e : i ≤ j) (r : Br i j) :
    joint199 hc f e r = holonomy186 hc f e r ↔
      ∀ (x y : Br i j) (s : Spin161 x y), defect165 hc f e r s ∈ joint199 hc f e r := by
  rw [← span186 hc f e r]
  exact ⟨fun h => h.ge,fun h => le_antisymm (inside199 hc f e r) h⟩
#print axioms span200

theorem probes200 (e : i ≤ j) (r : Br i j)
    (ok : coherent196 (prefix158 (site158 f) i j e)) :
    small200 (prefix158 (source158 hc f) i j e) 2 ∧
    small200 (prefix158 (source158 hc f) i j e) 3 :=
  pair200.mpr (criterion193.mp (source197 hc f e r ok))
#print axioms probes200

theorem trivial200 (e : i ≤ j) (r : Br i j)
    (h : small200 (prefix158 (source158 hc f) i j e) 2 ∧
      small200 (prefix158 (source158 hc f) i j e) 3) :
    joint199 hc f e r = ⊥ ∧ holonomy186 hc f e r = ⊥ := by
  have zero : holonomy186 hc f e r = ⊥ := by
    apply le_bot_iff.mp
    intro z _
    exact Subgroup.mem_bot.mpr (scalar192 (path180 hc f e r) (pair200.mp h) z)
  exact ⟨le_bot_iff.mp ((inside199 hc f e r).trans zero.le),zero⟩
#print axioms trivial200

theorem short200 (h : j < i + 4) : pent188 hc f i j := by
  apply (pent190 hc f).mpr
  intro a b c d e lo hi p q v w
  have h₁ := span158 p
  have h₂ := span158 q
  have h₃ := span158 v
  have h₄ := span158 w
  omega
#print axioms short200

theorem shortJoint200 (e : i ≤ j) (r : Br i j) (h : j < i + 4) :
    joint199 hc f e r = ⊥ ∧ holonomy186 hc f e r = ⊥ := by
  have p : pent188 hc f i j := short200 hc f h
  exact ⟨(allRoots199 hc f).mp p le_rfl le_rfl e r,
    (group190 hc f).mp ((pent190 hc f).mp p) le_rfl le_rfl e r⟩
#print axioms shortJoint200

def long200 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s + 4 ≤ t → ∀ (e : s ≤ t) (r : Br s t),
    joint199 hc f e r = ⊥
#print axioms long200

theorem pent200 : pent188 hc f i j ↔ long200 hc f i j := by
  constructor
  · intro h s t lo hi _ e r
    exact (allRoots199 hc f).mp h lo hi e r
  intro h
  apply (allRoots199 hc f).mpr
  intro s t lo hi e r
  rcases lt_or_ge t (s + 4) with small | big
  · exact (shortJoint200 hc f e r small).1
  exact h lo hi big e r
#print axioms pent200

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal200 (ok : long200 hc f i j)
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact universal190 hc f h r ((pent190 hc f).mp ((pent200 hc f).mpr ok)) F
#print axioms universal200

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV200
