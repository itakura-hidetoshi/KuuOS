import KUOS.Architecture.DependentOriginationEtaV206

/-! Comparison by common refinement over cofiltered bases.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV207
open KUOS.Architecture.DependentOriginationEtaV206
open KUOS.Architecture.DependentOriginationEtaV205
open KUOS.Architecture.DependentOriginationEtaV204
open KUOS.Architecture.DependentOriginationEtaV203
open KUOS.Architecture.DependentOriginationEtaV202
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV200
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






open Pseudofunctor.LocallyDiscreteOpToCat
section Descent
variable {C : Type u} [SmallCategory C] [IsCofiltered C]
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u}) [F.IsStack (dense197 C)]
  {x y z t v w r : C}
abbrev restrictFunctor207 {a b : C} (f : a ⟶ b) := (F.map f.op.toLoc).toFunctor
#print axioms restrictFunctor207
local notation "R" => restrictFunctor207 F

theorem pair207 (a : v ⟶ x) (b : v ⟶ t) (c : w ⟶ x) (d : w ⟶ t) :
    ∃ (u : C) (g : u ⟶ v) (h : u ⟶ w), g ≫ a = h ≫ c ∧ g ≫ b = h ≫ d := by
  obtain ⟨s,i,j,e⟩ := refine197 a c
  obtain ⟨q,k,p⟩ := IsCofilteredOrEmpty.cone_maps (i ≫ b) (j ≫ d)
  exact ⟨q,k ≫ i,k ≫ j,by simp only [Category.assoc,e],by simpa only [Category.assoc] using p⟩
#print axioms pair207

def comp207 (g : w ⟶ v) (a : v ⟶ x) (p : w ⟶ x) (h : g ≫ a = p) (M : F.obj ⟨op x⟩) :
    (R p).obj M ≅ (R g).obj ((R a).obj M) :=
  (Cat.Hom.toNatIso (F.mapComp' a.op.toLoc g.op.toLoc p.op.toLoc (by rw [← h]; rfl))).app M
#print axioms comp207

variable {M : F.obj ⟨op x⟩} {N : F.obj ⟨op t⟩}
  {a : v ⟶ x} {b : v ⟶ t} {c : w ⟶ x} {d : w ⟶ t}

theorem reflect207 (g : r ⟶ v) (p : r ⟶ x) (q : r ⟶ t)
    (ha : g ≫ a = p) (hb : g ≫ b = q)
    (m n : (R a).obj M ⟶ (R b).obj N)
    (e : Pseudofunctor.LocallyDiscreteOpToCat.pullHom m g p q ha hb = Pseudofunctor.LocallyDiscreteOpToCat.pullHom n g p q ha hb) : m = n := by
  letI := faithful200 F g
  apply (R g).map_injective
  rw [map_eq_pullHom m g p q ha hb,map_eq_pullHom n g p q ha hb,e]
#print axioms reflect207

theorem move207 (g : r ⟶ v) (p : r ⟶ x) (q : r ⟶ t)
    (ha : g ≫ a = p) (hb : g ≫ b = q)
    (e : (R p).obj M ≅ (R q).obj N) :
    ∃ m : (R a).obj M ≅ (R b).obj N, Pseudofunctor.LocallyDiscreteOpToCat.pullHom m.hom g p q ha hb = e.hom := by
  letI := equivalence200 F g
  let A := comp207 F g a p ha M
  let B := comp207 F g b q hb N
  refine ⟨(R g).preimageIso (A.symm ≪≫ e ≪≫ B),?_⟩
  change A.hom ≫ (R g).map ((R g).preimage (A.inv ≫ e.hom ≫ B.hom)) ≫ B.inv = e.hom
  rw [Functor.map_preimage]
  simp only [Category.assoc,Iso.hom_inv_id_assoc,Iso.hom_inv_id,Category.comp_id]
#print axioms move207

omit [F.IsStack (dense197 C)] [IsCofiltered C] in
theorem carry207 (g : r ⟶ v) (p : r ⟶ x) (q : r ⟶ t)
    (ha : g ≫ a = p) (hb : g ≫ b = q)
    (e : (R a).obj M ≅ (R b).obj N) :
    ∃ m : (R p).obj M ≅ (R q).obj N, m.hom = Pseudofunctor.LocallyDiscreteOpToCat.pullHom e.hom g p q ha hb :=
  ⟨comp207 F g a p ha M ≪≫ (R g).mapIso e ≪≫ (comp207 F g b q hb N).symm,rfl⟩
#print axioms carry207

theorem transport207 (e : (R a).obj M ≅ (R b).obj N) (c : w ⟶ x) (d : w ⟶ t) :
    ∃ m : (R c).obj M ≅ (R d).obj N, ∀ {s : C} (g : s ⟶ v) (h : s ⟶ w)
      (p : s ⟶ x) (q : s ⟶ t) (ga : g ≫ a = p) (gb : g ≫ b = q)
      (hc : h ≫ c = p) (hd : h ≫ d = q),
      Pseudofunctor.LocallyDiscreteOpToCat.pullHom e.hom g p q ga gb = Pseudofunctor.LocallyDiscreteOpToCat.pullHom m.hom h p q hc hd := by
  obtain ⟨u,i,j,ea,eb⟩ := pair207 a b c d
  obtain ⟨z,hz⟩ := carry207 F i _ _ rfl rfl e
  obtain ⟨m,hm⟩ := move207 F j _ _ ea.symm eb.symm z
  refine ⟨m,?_⟩
  intro s g h p q ga gb hc hd
  obtain ⟨k,l,n,eg,eh⟩ := pair207 g h i j
  have ha : n ≫ i ≫ a = l ≫ p := by rw [← Category.assoc,← eg,Category.assoc,ga]
  have hb : n ≫ i ≫ b = l ≫ q := by rw [← Category.assoc,← eg,Category.assoc,gb]
  have E₀ := congrArg (fun z => Pseudofunctor.LocallyDiscreteOpToCat.pullHom z n (l ≫ p) (l ≫ q) ha hb) (hz.symm.trans hm.symm)
  dsimp only at E₀
  rw [pullHom_pullHom,pullHom_pullHom] at E₀
  apply reflect207 F l (l ≫ p) (l ≫ q) rfl rfl
  rw [pullHom_pullHom,pullHom_pullHom]
  have changeLeg {y : C} {f : y ⟶ x} {f' : y ⟶ t} (z : (R f).obj M ⟶ (R f').obj N)
      (s₁ s₂ : k ⟶ y) (a₁ : s₁ ≫ f = l ≫ p) (b₁ : s₁ ≫ f' = l ≫ q)
      (a₂ : s₂ ≫ f = l ≫ p) (b₂ : s₂ ≫ f' = l ≫ q) (hs : s₁ = s₂) :
      Pseudofunctor.LocallyDiscreteOpToCat.pullHom z s₁ _ _ a₁ b₁ = Pseudofunctor.LocallyDiscreteOpToCat.pullHom z s₂ _ _ a₂ b₂ := by cases hs; rfl
  exact (changeLeg e.hom (l ≫ g) (n ≫ i) (by rw [Category.assoc,ga]) (by rw [Category.assoc,gb])
    (by rw [← eg,Category.assoc,ga]) (by rw [← eg,Category.assoc,gb]) eg).trans
    (E₀.trans (changeLeg m.hom (n ≫ j) (l ≫ h) (by rw [← eh,Category.assoc,hc])
      (by rw [← eh,Category.assoc,hd]) (by rw [Category.assoc,hc])
      (by rw [Category.assoc,hd]) eh.symm))
#print axioms transport207


def compatible207 (M : F.obj ⟨op x⟩) (N : F.obj ⟨op t⟩)
    (L : ∀ {v : C} (a : v ⟶ x) (b : v ⟶ t), (R a).obj M ≅ (R b).obj N) : Prop :=
  ∀ {v w : C} (a : v ⟶ x) (b : v ⟶ t) (g : w ⟶ v) (p : w ⟶ x) (q : w ⟶ t)
    (ha : g ≫ a = p) (hb : g ≫ b = q),
    Pseudofunctor.LocallyDiscreteOpToCat.pullHom (L a b).hom g p q ha hb = (L p q).hom
#print axioms compatible207

theorem coherent207 (e : (R a).obj M ≅ (R b).obj N) :
    ∃ L, compatible207 F M N L := by
  let L := fun {s : C} (i : s ⟶ x) (j : s ⟶ t) => (transport207 F e i j).choose
  refine ⟨@L,?_⟩
  intro s u i j g p q ha hb
  obtain ⟨k,l,n,ea,eb⟩ := pair207 a b p q
  apply reflect207 F n (n ≫ p) (n ≫ q) rfl rfl
  rw [pullHom_pullHom]
  have ei : (n ≫ g) ≫ i = n ≫ p := by rw [Category.assoc,ha]
  have ej : (n ≫ g) ≫ j = n ≫ q := by rw [Category.assoc,hb]
  exact ((transport207 F e i j).choose_spec l (n ≫ g) _ _ ea eb ei ej).symm.trans
    ((transport207 F e p q).choose_spec l n _ _ ea eb rfl rfl)
#print axioms coherent207

omit [F.IsStack (dense197 C)] [IsCofiltered C] in
theorem cocycle207 (a : v ⟶ x) (f : x ⟶ y) (g : y ⟶ z)
    (p : v ⟶ y) (q : x ⟶ z) (r : v ⟶ z) (ha : a ≫ f = p) (hf : f ≫ g = q)
    (he : a ≫ q = r) (M : F.obj ⟨op z⟩) :
    (comp207 F a q r he M).hom ≫ (R a).map (comp207 F f g q hf M).hom =
    (comp207 F p g r (by rw [← ha,Category.assoc,hf,he]) M).hom ≫
      (comp207 F a f p ha ((R g).obj M)).hom := by
  have k := congrArg (fun m => m.toNatTrans.app M)
    (F.mapComp'₀₂₃_hom_comp_mapComp'_hom_whiskerRight g.op.toLoc f.op.toLoc a.op.toLoc
      q.op.toLoc p.op.toLoc r.op.toLoc (by rw [← hf]; rfl)
      (by rw [← ha]; rfl) (by rw [← he]; rfl))
  simpa [comp207] using k
#print axioms cocycle207

abbrev label207 (M : F.obj ⟨op x⟩) (N : F.obj ⟨op t⟩) :=
  ∀ {v : C} (a : v ⟶ x) (b : v ⟶ t), (restrictFunctor207 F a).obj M ≅ (restrictFunctor207 F b).obj N
#print axioms label207

variable {P : F.obj ⟨op y⟩}

omit [F.IsStack (dense197 C)] [IsCofiltered C] in
theorem shift207 {H : label207 F P N} (f : x ⟶ y) (hh : compatible207 F P N @H) :
    compatible207 F ((R f).obj P) N
      (fun a b => (comp207 F a f (a ≫ f) rfl P).symm ≪≫ H (a ≫ f) b) := by
  intro s u i j g p q ha hb
  let A := comp207 F g i p ha ((R f).obj P)
  let B := comp207 F g j q hb N
  let I := comp207 F i f (i ≫ f) rfl P
  let J := comp207 F p f (p ≫ f) rfl P
  have e : g ≫ i ≫ f = p ≫ f := by rw [← Category.assoc,ha]
  let D := comp207 F g (i ≫ f) (p ≫ f) e P
  have w : D.hom ≫ (R g).map I.hom = J.hom ≫ A.hom := cocycle207 F g i f p _ _ ha rfl e P
  have k : D.hom ≫ (R g).map (H (i ≫ f) j).hom ≫ B.inv = (H (p ≫ f) q).hom :=
    hh (i ≫ f) j g (p ≫ f) q e hb
  change A.hom ≫ (R g).map (I.inv ≫ (H (i ≫ f) j).hom) ≫ B.inv =
    J.inv ≫ (H (p ≫ f) q).hom
  apply (cancel_epi J.hom).mp
  rw [Iso.hom_inv_id_assoc,← Category.assoc,← w,Category.assoc,← Functor.map_comp_assoc,
    Iso.hom_inv_id_assoc,k]
#print axioms shift207


theorem match207 {Q : F.obj ⟨op x⟩}
    {L : label207 F M N} {K : label207 F Q N}
    (hl : compatible207 F M N @L) (hk : compatible207 F Q N @K) :
    ∃ m : Q ≅ M, ∀ {v : C} (a : v ⟶ x) (b : v ⟶ t),
      (R a).map m.hom ≫ (L a b).hom = (K a b).hom := by
  obtain ⟨s,i,j,_⟩ := IsCofilteredOrEmpty.cone_objs x t
  letI := equivalence200 F i
  let m := (R i).preimageIso (K i j ≪≫ (L i j).symm)
  have base : (R i).map m.hom ≫ (L i j).hom = (K i j).hom := by
    change (R i).map ((R i).preimage ((K i j).hom ≫ (L i j).inv)) ≫ _ = _
    rw [Functor.map_preimage,Category.assoc,Iso.inv_hom_id,Category.comp_id]
  have test {v w : C} (a : v ⟶ x) (b : v ⟶ t) (g : w ⟶ v)
      (p : w ⟶ x) (q : w ⟶ t) (ha : g ≫ a = p) (hb : g ≫ b = q) :
      (R a).map m.hom ≫ (L a b).hom = (K a b).hom ↔
        (R p).map m.hom ≫ (L p q).hom = (K p q).hom := by
    let A := comp207 F g a p ha M
    let D := comp207 F g a p ha Q
    let B := comp207 F g b q hb N
    have nat : (R p).map m.hom ≫ A.hom = D.hom ≫ (R g).map ((R a).map m.hom) :=
      (Cat.Hom.toNatIso (F.mapComp' a.op.toLoc g.op.toLoc p.op.toLoc
        (by rw [← ha]; rfl))).hom.naturality m.hom
    have e₁ : A.hom ≫ (R g).map (L a b).hom ≫ B.inv = (L p q).hom := hl a b g p q ha hb
    have e₂ : D.hom ≫ (R g).map (K a b).hom ≫ B.inv = (K p q).hom := hk a b g p q ha hb
    rw [← e₁,← e₂,← Category.assoc,nat,Category.assoc,cancel_epi D.hom,
      ← Category.assoc,cancel_mono B.inv,← Functor.map_comp]
    letI := faithful200 F g
    exact (R g).map_injective.eq_iff.symm
  refine ⟨m,?_⟩
  intro v a b
  obtain ⟨w,g,h,ea,eb⟩ := pair207 i j a b
  exact (test a b h _ _ ea.symm eb.symm).mpr ((test i j g _ _ rfl rfl).mp base)
#print axioms match207

theorem arrow207 {L : label207 F M N} {H : label207 F P N}
    (f : x ⟶ y) (hl : compatible207 F M N @L) (hh : compatible207 F P N @H) :
    ∃ m : (R f).obj P ≅ M, ∀ {v : C} (a : v ⟶ x) (b : v ⟶ t) (p : v ⟶ y)
      (ha : a ≫ f = p), (comp207 F a f p ha P).hom ≫ (R a).map m.hom ≫ (L a b).hom =
        (H p b).hom := by
  obtain ⟨m,hm⟩ := match207 F hl (shift207 F f hh)
  refine ⟨m,?_⟩
  intro v a b p ha
  subst p
  rw [hm a b]
  exact Iso.hom_inv_id_assoc _ _
#print axioms arrow207


variable {O : F.obj ⟨op z⟩}

theorem unity207 {L : label207 F M N} (hl : compatible207 F M N @L) :
    (arrow207 F (𝟙 x) hl hl).choose.hom =
    (F.mapId ⟨op x⟩).hom.toNatTrans.app M := by
  obtain ⟨s,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs x t
  letI := faithful200 F a
  apply (R a).map_injective
  apply (cancel_mono (L a b).hom).mp
  apply (cancel_epi (comp207 F a (𝟙 x) a (Category.comp_id _) M).hom).mp
  rw [(arrow207 F (𝟙 x) hl hl).choose_spec a b a (Category.comp_id _)]
  change _ = (F.mapComp' (𝟙 _) a.op.toLoc a.op.toLoc (Category.id_comp _)).hom.toNatTrans.app M ≫
    (F.map a.op.toLoc).toFunctor.map ((F.mapId _).hom.toNatTrans.app M) ≫ _
  rw [F.mapComp'_id_comp_hom]
  simp
  let I := (Cat.Hom.toNatIso (F.mapId ⟨op x⟩)).app M
  change (L a b).hom = (R a).map I.inv ≫ (R a).map I.hom ≫ (L a b).hom
  rw [← Functor.map_comp_assoc,Iso.inv_hom_id,Functor.map_id,Category.id_comp]
#print axioms unity207

theorem compose207 {L : label207 F M N} {H : label207 F P N} {J₀ : label207 F O N}
    (f : x ⟶ y) (g : y ⟶ z)
    (hl : compatible207 F M N @L) (hh : compatible207 F P N @H) (hj : compatible207 F O N @J₀) :
    (arrow207 F (f ≫ g) hl hj).choose.hom =
    (F.mapComp g.op.toLoc f.op.toLoc).hom.toNatTrans.app O ≫
      (R f).map (arrow207 F g hh hj).choose.hom ≫ (arrow207 F f hl hh).choose.hom := by
  obtain ⟨s,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs x t
  letI := faithful200 F a
  let m := (arrow207 F g hh hj).choose.hom
  let n := (arrow207 F f hl hh).choose.hom
  let p := a ≫ f
  let r := a ≫ f ≫ g
  let D := comp207 F a (f ≫ g) r rfl O
  let A := comp207 F a f p rfl P
  let B := comp207 F a f p rfl ((R g).obj O)
  let E := comp207 F p g r (Category.assoc _ _ _) O
  let G := comp207 F f g (f ≫ g) rfl O
  have co : D.hom ≫ (R a).map G.hom = E.hom ≫ B.hom :=
    cocycle207 F a f g p _ r rfl rfl rfl O
  have nat : (R p).map m ≫ A.hom = B.hom ≫ (R a).map ((R f).map m) :=
    (Cat.Hom.toNatIso (F.mapComp' f.op.toLoc a.op.toLoc p.op.toLoc rfl)).hom.naturality m
  have h₁ : A.hom ≫ (R a).map n ≫ (L a b).hom = (H p b).hom :=
    (arrow207 F f hl hh).choose_spec a b p rfl
  have h₂ : E.hom ≫ (R p).map m ≫ (H p b).hom = (J₀ r b).hom :=
    (arrow207 F g hh hj).choose_spec p b r (Category.assoc _ _ _)
  have eq : (F.mapComp g.op.toLoc f.op.toLoc).hom.toNatTrans.app O = G.hom := by
    dsimp only [G,comp207]
    erw [F.mapComp'_eq_mapComp g.op.toLoc f.op.toLoc]
    rfl
  rw [eq]
  apply (R a).map_injective
  apply (cancel_mono (L a b).hom).mp
  apply (cancel_epi D.hom).mp
  refine ((arrow207 F (f ≫ g) hl hj).choose_spec a b r rfl).trans ?_
  change (J₀ r b).hom = D.hom ≫ (R a).map (G.hom ≫ (R f).map m ≫ n) ≫ (L a b).hom
  rw [Functor.map_comp,Functor.map_comp,Category.assoc,← Category.assoc,co]
  simp only [Category.assoc]
  rw [← Category.assoc B.hom,← nat,Category.assoc,h₁,h₂]
#print axioms compose207
end Descent


section Constant
variable {C : Type u} [SmallCategory C] [IsCofiltered C]
  {E : Type w} [Bicategory.{u,u} E]
  (Y : AdmissibleOnly (dense197 C) E) (t : C)

abbrev family207 := targetLegs Y.val (Y.val.obj ⟨op (op t)⟩)
#print axioms family207

instance stack207 : (family207 Y t).IsStack (dense197 C) := Y.property _
#print axioms stack207

theorem labels207 (x : C) :
    ∃ L, compatible207 (family207 Y t) (x := x) (t := t)
      (leg202 Y x t).choose.hom (𝟙 (Y.val.obj ⟨op (op t)⟩)) L := by
  obtain ⟨v,a,b,⟨e⟩⟩ := (leg202 Y x t).choose_spec
  exact coherent207 (family207 Y t) (a := a) (b := b)
    (M := (leg202 Y x t).choose.hom) (N := 𝟙 (Y.val.obj ⟨op (op t)⟩)) (e ≪≫ (ρ_ _).symm)
#print axioms labels207
end Constant

section CatComparison
variable {C : Type u} [SmallCategory C] [IsCofiltered C]
  (W₀ : AdmissibleOnly (dense197 C) Cat.{u,u}) (t : C)

def cone207 :
    W₀.val ⟶ fixed197 C (W₀.val.obj ⟨op (op t)⟩) where
  app X := (leg202 W₀ X.as.unop.unop t).choose.hom
  naturality {X Z} g :=
    (arrow207 (family207 W₀ t) g.as.unop.unop (labels207 W₀ t X.as.unop.unop).choose_spec
      (labels207 W₀ t Z.as.unop.unop).choose_spec).choose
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
    have e := congrArg (fun m => m.toNatTrans.app x)
      (unity207 (family207 W₀ t) (labels207 W₀ t X.as.unop.unop).choose_spec)
    simpa [fixed197,fixedDiagram,family207,targetLegs,targetProbes] using e
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (compose207 (family207 W₀ t) f.as.unop.unop g.as.unop.unop
        (labels207 W₀ t X.as.unop.unop).choose_spec (labels207 W₀ t Y.as.unop.unop).choose_spec
        (labels207 W₀ t Z.as.unop.unop).choose_spec)
    simpa [fixed197,fixedDiagram,family207,targetLegs,targetProbes] using e
#print axioms cone207

theorem constant207 :
    Nonempty (Bicategory.Equivalence W₀.val (fixed197 C (W₀.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (cone207 W₀ t) ?_⟩
  intro X
  let p := (leg202 W₀ X.as.unop.unop t).choose
  let q := CategoryTheory.Equivalence.mk p.hom.toFunctor p.inv.toFunctor
    (Cat.Hom.toNatIso p.unit) (Cat.Hom.toNatIso p.counit)
  exact q.isEquivalence_functor

#print axioms constant207

variable {K : Type u} [SmallCategory K] {J : GrothendieckTopology K}

theorem detect207 (d : Change J (dense197 C) Cat.{u,u}) :
    detect194 d := by
  let z := Classical.choice (IsCofiltered.nonempty : Nonempty C)
  exact observe196 d (split206 d (fun _ => admitted206 _) (fun Y => ⟨z,constant207 Y z⟩))
#print axioms detect207
end CatComparison



section Transfer
variable {E : Type w} [Bicategory.{u,u} E] {A B : E}

/-- Local realization of the marked category. Only the indicated hom categories
are needed. Essential surjectivity is used just for the canonical section. -/
def marked207 (A : E) : Prop :=
  ∃ (D : Cat.{u,u}) (T : (A ⟶ A) ⥤ (Cat.of (Mark205 D) ⟶ Cat.of (Mark205 D))),
    T.Faithful ∧ Nonempty (T.obj (𝟙 A) ≅ 𝟙 _)
#print axioms marked207

theorem rigid207 (h : marked207 A) : Subsingleton (𝟙 A ⟶ 𝟙 A) := by
  obtain ⟨D,T,ht,⟨e⟩⟩ := h
  letI := ht
  constructor
  intro a b
  apply T.map_injective
  apply (cancel_epi e.inv).mp
  apply (cancel_mono e.hom).mp
  exact (rigid205 D).elim _ _
#print axioms rigid207

def projection207 (p : A ⟶ B) : Prop :=
  ∃ (D : Cat.{u,u}) (T : (B ⟶ B) ⥤ (D ⟶ D))
    (L : (B ⟶ A) ⥤ (D ⟶ Cat.of (Mark205 D))),
    T.Full ∧ T.Faithful ∧ Nonempty (T.obj (𝟙 B) ≅ 𝟙 D) ∧
    (∀ s, Nonempty (T.obj (s ≫ p) ≅ L.obj s ≫ (projection205 D).toCatHom)) ∧
    ∃ s, Nonempty (L.obj s ≅ (section205 D).toCatHom)
#print axioms projection207

theorem lift207 {p : A ⟶ B} (h : projection207 p) :
    ∃ s, Nonempty (s ≫ p ≅ 𝟙 B) := by
  obtain ⟨D,T,L,hf,hi,⟨u⟩,c,s,⟨v⟩⟩ := h
  letI := hf
  letI := hi
  obtain ⟨k⟩ := c s
  exact ⟨s,⟨T.preimageIso (k ≪≫ whiskerRightIso v (projection205 D).toCatHom ≪≫
    retraction205 D ≪≫ u.symm)⟩⟩
#print axioms lift207

variable {C K : Type u} [SmallCategory C] [SmallCategory K] [IsCofiltered C]
  {J : GrothendieckTopology K}

def charts207 (d : Change J (dense197 C) E) : Prop :=
  ∀ Y : AdmissibleOnly (dense197 C) E, ∃ (X : AdmissibleOnly (dense197 C) E)
    (p : X ⟶ Y) (t : C), (∀ j, marked207 (X.val.obj (d.val.obj j))) ∧
    projection207 (p.hom.app ⟨op (op t)⟩)
#print axioms charts207

theorem realize207 (d : Change J (dense197 C) E) (h : charts207 d) : detect194 d := by
  apply observe196 d
  apply cover200 d
  intro Y
  obtain ⟨X,p,t,m,k⟩ := h Y
  obtain ⟨s,hs⟩ := lift207 k
  exact ⟨t,X,p,s,fun j => rigid207 (m j),hs⟩
#print axioms realize207

variable {S : ℕ → Type u} [∀ n, SmallCategory (S n)] [∀ n, IsCofiltered (S n)]
  (f : ∀ n, Change (dense197 (S n)) (dense197 (S (n+1))) E) {i j : ℕ}

theorem realizedEnds207 (h : ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+4 ≤ t → ∀ e : s ≤ t,
    charts207 (prefix158 (site158 f) s t e)) : ends206 f i j := by
  intro s t lo hi len e
  exact realize207 _ (h lo hi len e)
#print axioms realizedEnds207
end Transfer

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000


theorem interval207 (e : i ≤ j) (r : Br i j) (g : k ≤ l) (q : Br k l)
    {P : Type*} [Group P] (p : CategoryTheory.Aut (path159 hc f r e) →* P)
    (a : joint199 hc f g q →* P) (inj : Function.Injective a)
    (hits : ∀ {s t u : ℕ} (x : Br i s) (y : Br s t) (z : Br t u) (v : Br u j),
      ∃ w, a w = p (based199 hc f e r x y z v)) :
    ∃! m : joint199 hc f e r →* joint199 hc f g q,
      (∀ z, a (m z) = p z.val) ∧ (∀ z : joint199 hc f e r, p z.val ≠ 1 → m z ≠ 1) := by
  let b := p.comp (joint199 hc f e r).subtype
  have lift : ∀ z, ∃ y, a y = b z := fun z => (range205 hc f e r p g q a).mpr hits z.property
  have h := preserve204 b a inj lift
  refine ⟨restriction204 b a inj lift,⟨h,?_⟩,?_⟩
  · intro z hz eq
    apply hz
    exact (h z).symm.trans ((congrArg a eq).trans (map_one a))
  intro m hm
  apply MonoidHom.ext
  intro z
  exact inj ((hm.1 z).trans (h z).symm)
#print axioms interval207
end Compare

section Applications
variable {K : ℕ → Type u} [∀ n, SmallCategory (K n)]
  [∀ n, IsCofiltered (K n)]
  (hc : SmallCocomplete.{u} Cat.{u,u})
  (f : ∀ n, Change (dense197 (K n)) (dense197 (K (n+1))) Cat.{u,u})
  {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true


theorem ends207 :
    ends206 f i j := by
  intro s t lo hi long e
  exact detect207 _
#print axioms ends207

theorem pent207 :
    pent188 hc f i j :=
  pent206 hc f (ends207 f)
#print axioms pent207

theorem fifth207 (e : i ≤ i+4) (r : Br i (i+4)) :
    generator201 hc f e r = 1 ∧ generator201 hc f e r ^ 5 = 1 :=
  fifth206 hc f e r (detect207 _)
#print axioms fifth207
variable (h : i ≤ j) (r : Br i j)
include r in
theorem all207
    (F : Pseudofunctor (Index (K i)) Cat.{u,u}) :
    LocalAndEssential (restriction (dense197 (K i)) Cat.{u,u}) ∧
    LocalAndEssential (inverseRestriction (dense197 (K i)) Cat.{u,u} (supply (dense197 (K i)) Cat.{u,u} hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (dense197 (K i)) Cat.{u,u} hc).datum
      (completeComparison (dense197 (K i)) Cat.{u,u} hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (dense197 (K i)) Cat.{u,u} hc).datum
      (completeComparison (dense197 (K i)) Cat.{u,u} hc).reverseInterchanger ∧
    (admissible F (dense197 (K i)) ↔ ∃ A : Extensions (dense197 (K i)) Cat.{u,u}, Nonempty (Bicategory.Equivalence
      ((generators (dense197 (K i)) (constructed (dense197 (K i)))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) :=
  universal206 hc f h r (ends207 f) F
#print axioms all207
end Applications
end
end KUOS.Architecture.DependentOriginationEtaV207
