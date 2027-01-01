import KUOS.Architecture.DependentOriginationEtaPrimeBridge

/-! Local charts, rotation probes and permutation witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimePatch
open KUOS.Architecture.DependentOriginationEtaPrimeBridge
open KUOS.Architecture.DependentOriginationEtaPrimeCycle
open KUOS.Architecture.DependentOriginationEtaPrimeObjects
open KUOS.Architecture.DependentOriginationEtaPrimeSieve
open KUOS.Architecture.DependentOriginationEtaPrimeDescentSites
open KUOS.Architecture.DependentOriginationEtaPrimeTriad
open KUOS.Architecture.DependentOriginationEtaPrimeCut
open KUOS.Architecture.DependentOriginationEtaPrimeOrbit
open KUOS.Architecture.DependentOriginationEtaPrimeFamily
open KUOS.Architecture.DependentOriginationEtaPrimeCenter
open KUOS.Architecture.DependentOriginationEtaPrimeSpan
open KUOS.Architecture.DependentOriginationEtaPrimeChord
open KUOS.Architecture.DependentOriginationEtaPrimeFiber
open KUOS.Architecture.DependentOriginationEtaPrimeDuplex
open KUOS.Architecture.DependentOriginationEtaPrimeStage
open KUOS.Architecture.DependentOriginationEtaPrimeRank
open KUOS.Architecture.DependentOriginationEtaPrimeSuffix
open KUOS.Architecture.DependentOriginationEtaV141 (AdmissibleOnly)
open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV190 (identity190 defect190)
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

open KUOS.Architecture.DependentOriginationEtaPrimeMiddle
open KUOS.Architecture.DependentOriginationEtaV194 (detect194 kill194 site194 empty194)
open KUOS.Architecture.DependentOriginationEtaV190 (exact190)
open KUOS.Architecture.DependentOriginationEtaPrimeAnchor
open KUOS.Architecture.DependentOriginationEtaPrimeEnds
open KUOS.Architecture.DependentOriginationEtaPrimeSix
open KUOS.Architecture.DependentOriginationEtaPrimeTower
open KUOS.Architecture.DependentOriginationEtaPrimeLift
open KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeTorsion
open KUOS.Architecture.DependentOriginationEtaPrimeBoundary
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaPrimeWeight
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV183 (frame183 chain183)
open KUOS.Architecture.DependentOriginationEtaV189 (squares189)
open KUOS.Architecture.DependentOriginationEtaPrimeOverlap
open KUOS.Architecture.DependentOriginationEtaPrimeIncidence
open KUOS.Architecture.DependentOriginationEtaPrimeRelay
open KUOS.Architecture.DependentOriginationEtaPrimeDescent
open KUOS.Architecture.DependentOriginationEtaPrimeNorm
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible)
open KUOS.Architecture.DependentOriginationEtaV118 (generators)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions restriction inverseRestriction)
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV143
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146 (observe)
open KUOS.Architecture.DependentOriginationEtaV158
open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV165
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV183 (face183)
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeFocus

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

open KUOS.Architecture.DependentOriginationEtaV115 (compareCover glue)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV14
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 64000000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195


open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)

section LocalCharts
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)
local notation "Endo" => Pseudofunctor (Index L) (Index L)

def patchPT (a : L) : Prop :=
  ∃ (I : Type u) (D : I → L) (g : ∀ k, D k ⟶ a),
    Sieve.generate (Presieve.ofArrows D g) ∈ T a ∧
    ∀ k, ∃ (B H : Endo) (p : B ⟶ Pseudofunctor.id _) (q : B ⟶ H),
      legBG T p ∧ legBG T q ∧ admissible (H.comp (rep (H.obj ⟨op (op (D k))⟩).as)) T
#print axioms patchPT

theorem localPT (run : bridgeBG T) (a : L) : patchPT T a := by
  obtain ⟨B,H,p,q,hp,hq,ok⟩ := run
  refine ⟨PUnit.{u+1},fun _ => a,fun _ => 𝟙 a,?_,fun _ =>
    ⟨B,H,p,q,hp,hq,chartBG T H ok _⟩⟩
  have top : Sieve.generate (Presieve.ofArrows (fun _ : PUnit.{u+1} => a) (fun _ => 𝟙 a)) = ⊤ :=
    Sieve.id_mem_iff_eq_top.mp (Sieve.le_generate _ _ _ (Presieve.ofArrows.mk PUnit.unit))
  rw [top]
  exact T.top_mem _
#print axioms localPT

variable {T} {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem retractPT (d : Change J T Cat.{u,u})
    (run : ∀ x, patchPT T (d.val.obj x).as.unop.unop) : retract196 d := by
  intro Y x
  obtain ⟨I,D,g,cov,charts⟩ := run x
  refine ⟨I,D,g,cov,?_⟩
  intro l y
  obtain ⟨B,H,p,q,hp,hq,ok⟩ := charts l
  have h := compareBG T p hp Y
  rw [leftIdentityEq] at h
  obtain ⟨e⟩ := h
  obtain ⟨r⟩ := compareBG T q hq Y
  let j : Index L := ⟨op (op (D l))⟩
  let t := y
  let m := (e.inv.app j).toFunctor.obj t
  let z := (r.hom.app j).toFunctor.obj m
  let i := (H.obj j).as
  let X : AdmissibleOnly T Cat.{u,u} := ⟨H.comp (rep i),ok⟩
  let f : X ⟶ Y := InducedBicategory.mkHom
    (StrongTransPrecomposition.strongTrans H (repElement i Y.val z) ≫ r.inv ≫ e.hom)
  let u : e.inv.app j ≫ e.hom.app j ≅ 𝟙 (Y.val.obj j) :=
    ⟨e.counit.hom.as.app j,e.counit.inv.as.app j,congrArg (fun n => n.as.app j) e.counit.hom_inv_id,
      congrArg (fun n => n.as.app j) e.counit.inv_hom_id⟩
  let v : 𝟙 ((B.comp Y.val).obj j) ≅ r.hom.app j ≫ r.inv.app j :=
    ⟨r.unit.hom.as.app j,r.unit.inv.as.app j,congrArg (fun n => n.as.app j) r.unit.hom_inv_id,
      congrArg (fun n => n.as.app j) r.unit.inv_hom_id⟩
  let iso := ((Cat.Hom.toNatIso u).app t).symm ≪≫
      (e.hom.app j).toFunctor.mapIso ((Cat.Hom.toNatIso v).app m) ≪≫
      (e.hom.app j).toFunctor.mapIso ((r.inv.app j).toFunctor.mapIso
        (((Cat.Hom.toNatIso (Y.val.mapId (H.obj j))).app z).symm))
  let a := (g l).op.op.toLoc
  let w := Discrete.mk (𝟙 i)
  let s := ((Cat.Hom.toNatIso (f.hom.naturality a)).app w) ≪≫
    (Y.val.map a).toFunctor.mapIso iso.symm
  refine ⟨X,f,(X.val.map a).toFunctor.obj w,?_,s.inv,s.hom,s.inv_hom_id⟩
  intro k
  constructor
  intro b c
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext w
  exact (show ∀ (a b : (show Discrete (i ⟶ (H.obj (d.val.obj k)).as) from w) ⟶
      (show Discrete (i ⟶ (H.obj (d.val.obj k)).as) from w)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
#print axioms retractPT

theorem rankPT (d : Change J T Cat.{u,u})
    (run : ∀ x, patchPT T (d.val.obj x).as.unop.unop) : rankRK d :=
  basicRK d (point196 d (retractPT d run))
#print axioms rankPT

end LocalCharts

section Groups
variable {G : Type*} [Group G] (v : G × G × G)

def spanPT : Subgroup G := Subgroup.closure {v.1,v.2.1,v.2.2}
#print axioms spanPT

theorem imagePT : (viewBG v).range = spanPT v := by
  apply le_antisymm
  · let S := spanPT v
    have a : v.1 ∈ S := Subgroup.subset_closure (Or.inl rfl)
    have b : v.2.1 ∈ S := Subgroup.subset_closure (Or.inr (Or.inl rfl))
    have c : v.2.2 ∈ S := Subgroup.subset_closure (Or.inr (Or.inr rfl))
    have le : hullRC v ≤ S.prod (S.prod S) := by
      unfold hullRC
      apply (Subgroup.closure_le _).mpr
      intro t h
      simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
      rcases h with h|h|h
      · rw [h]; exact ⟨a,b,c⟩
      · rw [h]; exact ⟨b,c,a⟩
      · rw [h]; exact ⟨c,a,b⟩
    rintro _ ⟨t,rfl⟩
    exact (le t.property).1
  unfold spanPT
  apply (Subgroup.closure_le _).mpr
  intro t h
  simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
  rcases h with h|h|h
  · exact ⟨startRC v,h.symm⟩
  · exact ⟨shiftRC v (startRC v),h.symm⟩
  · exact ⟨shiftRC v (shiftRC v (startRC v)),h.symm⟩
#print axioms imagePT

theorem probesPT {I D : Type*} [Group D] (φ : I → G →* D)
    (sep : ∀ g, (∀ i, φ i g = 1) → g = 1)
    (step : ∀ i, ∃ j, φ j v.1 = φ i v.2.1 ∧ φ j v.2.1 = φ i v.2.2 ∧
      φ j v.2.2 = φ i v.1) : Function.Injective (viewBG v) := by
  apply (testBG v).mp
  intro y hy
  apply sep
  intro i
  obtain ⟨j,a,b,c⟩ := step i
  let S : Subgroup (G × G × G) := {
    carrier := {t | φ j t.1 = φ i t.2.1}
    one_mem' := (map_one _).trans (map_one _).symm
    mul_mem' := by
      intro x z hx hz
      exact (map_mul (φ j) x.1 z.1).trans ((congrArg₂ (· * ·) hx hz).trans
        (map_mul (φ i) x.2.1 z.2.1).symm)
    inv_mem' := by
      intro x hx
      exact (map_inv (φ j) x.1).trans ((congrArg Inv.inv hx).trans (map_inv (φ i) x.2.1).symm) }
  have le : hullRC v ≤ S := by
    unfold hullRC
    apply (Subgroup.closure_le _).mpr
    intro t h
    simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
    rcases h with h|h|h
    · rw [h]; exact a
    · rw [h]; exact b
    · rw [h]; exact c
  have eq : φ j (viewBG v y) = φ i (viewBG v (shiftRC v y)) := le y.property
  rw [← eq,hy,map_one]
#print axioms probesPT

theorem swapPT (a b : G) : a*b/(b*a) ∈ wordsBG G := by
  apply Subgroup.subset_closure
  exact ⟨a,b,by rw [div_eq_mul_inv,mul_inv_rev,← mul_assoc]⟩
#print axioms swapPT

theorem permPT {l r : List G} (h : l.Perm r) : l.prod/r.prod ∈ wordsBG G := by
  induction h with
  | nil => simp
  | cons a h ih =>
    rename_i l r
    simp only [List.prod_cons]
    have e : a*l.prod/(a*r.prod) = (a*(l.prod/r.prod)/((l.prod/r.prod)*a)) * (l.prod/r.prod) := by
      simp [div_eq_mul_inv,mul_inv_rev,mul_assoc]
    rw [e]
    exact (wordsBG G).mul_mem (swapPT _ _) ih
  | swap a b l =>
    simp only [List.prod_cons,← mul_assoc,mul_div_mul_right_eq_div]
    exact swapPT _ _
  | trans h k ih ik =>
    have m := (wordsBG G).mul_mem ih ik
    rwa [div_mul_div_cancel] at m
#print axioms permPT

end Groups


section Incoming
variable {A B : Cat.{u,u}} (F : A ⟶ B) (a : A)

/-- One list chosen before the source automorphisms. No selected pentagon occurs here. -/
def incomingPT : Prop :=
  ∃ (I : Type u) (b : I → A) (g : ∀ i, b i ⟶ a)
    (l : List (CategoryTheory.Aut (F.toFunctor.obj a))),
    (∀ t w : CategoryTheory.Aut (F.toFunctor.obj a),
      (∀ i, F.toFunctor.map (g i) ≫ t.hom = F.toFunctor.map (g i) ≫ w.hom) → t = w) ∧
    ∀ u : ∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i)),
      ∃ r, l.Perm r ∧ ∀ i, F.toFunctor.map (g i) ≫ (l.prod / r.prod).hom =
        (u i).hom ≫ F.toFunctor.map (g i)
#print axioms incomingPT

theorem incomingTracePT (run : incomingPT F a) (z : CategoryTheory.Aut F) :
    ∃ l r : List (CategoryTheory.Aut (F.toFunctor.obj a)),
      l.Perm r ∧ evalCU F a z = l.prod / r.prod := by
  obtain ⟨I,b,g,l,joint,move⟩ := run
  obtain ⟨r,p,e⟩ := move (fun i => evalCU F (b i) z)
  refine ⟨l,r,p,joint _ _ ?_⟩
  intro i
  exact (z.hom.toNatTrans.naturality (g i)).trans (e i).symm
#print axioms incomingTracePT

theorem incomingWordPT (run : incomingPT F a) (z : CategoryTheory.Aut F) :
    evalCU F a z ∈ wordsBG (CategoryTheory.Aut (F.toFunctor.obj a)) := by
  obtain ⟨l,r,p,e⟩ := incomingTracePT F a run z
  rw [e]
  exact permPT p
#print axioms incomingWordPT

end Incoming

section Actual

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




theorem rulePT (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ x, patchPT (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  exact rankPT _ (sites s lo hi)
#print axioms rulePT

local notation "Br" => DependentOriginationEtaV158.Bracket

theorem seedsPT (x : Obs)
    (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root) :
    Function.Surjective (viewBG V) ↔
    ∀ {p q r : ℕ} (a : Br x.s p) (b : Br p q) (c : Br q r) (d : Br r x.t),
      markSX hc f x a b c d ∈ spanPT V := by
  constructor
  · intro onto p q r a b c d
    rw [← imagePT]
    exact onto _
  intro h y
  let A := joint199 hc f x.le x.root
  have le : A ≤ (spanPT V).map A.subtype := by
    apply (least199 hc f x.le x.root _).mpr
    intro p q r a b c d
    exact ⟨markSX hc f x a b c d,h a b c d,rfl⟩
  obtain ⟨z,hz,e⟩ := le y.property
  have eq : z = y := Subtype.ext e
  rw [eq,← imagePT] at hz
  exact hz
#print axioms seedsPT

theorem actualPT (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (r : Br n o) (s : Br o p) (t : Br p x.t) :
    let V := differencesRC hc f x a b c d r s t
    ∀ {I D : Type u} [Group D] (φ : I → Joint hc f x.le x.root →* D),
    (∀ g, (∀ i, φ i g = 1) → g = 1) →
    (∀ i, ∃ j, φ j V.1 = φ i V.2.1 ∧ φ j V.2.1 = φ i V.2.2 ∧ φ j V.2.2 = φ i V.1) →
    (∀ {p q r : ℕ} (a : Br x.s p) (b : Br p q) (c : Br q r) (d : Br r x.t),
      markSX hc f x a b c d ∈ spanPT V) →
    ∃ R : Joint hc f x.le x.root →* Joint hc f x.le x.root,
      (∀ y, R (R (R y)) = y) ∧ R V.1 = V.2.1 ∧ R V.2.1 = V.2.2 ∧ R V.2.2 = V.1 := by
  intro V I D inst φ sep step gen
  exact realizeBG V ((seedsPT hc f x V).mpr gen) (probesPT V φ sep step)
#print axioms actualPT

def tracesPT (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            ∃ l r : List G, l.Perm r ∧ evalCU F (s i) (value209 hc f x) = l.prod/r.prod)
#print axioms tracesPT

theorem traceRulePT (run : ∀ x : Obs, tracesPT hc f x) : rulePB hc f i j := by
  apply signRuleBG hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,l,r,p,e⟩
  · exact Or.inl t
  refine Or.inr ⟨t,?_⟩
  rw [e]
  exact permPT p
#print axioms traceRulePT

def arrowsPT (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            incomingPT F (s i))
#print axioms arrowsPT

theorem arrowsRulePT (run : ∀ x : Obs, arrowsPT hc f x) : rulePB hc f i j := by
  apply traceRulePT hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,u⟩
  · exact Or.inl t
  exact Or.inr ⟨t,incomingTracePT _ _ u (value209 hc f x)⟩
#print axioms arrowsRulePT

theorem bijectivePT (x : Obs) (len : x.s+4 ≤ x.t)
    (sites : ∀ a, patchPT (J x.t) a)
    (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root) :
    Function.Bijective (viewBG V) := by
  have h (z : Joint hc f x.le x.root) : z = 1 :=
    quietTD hc f x len (rankPT _ (fun _ => sites _)) z
  constructor
  · exact generatorBG V (MonoidHom.id _) ((h V.1).trans (h V.2.1).symm)
      ((h V.2.1).trans (h V.2.2).symm) ((h V.2.2).trans (h V.1).symm)
  intro z
  exact ⟨1,(map_one (viewBG V)).trans (h z).symm⟩
#print axioms bijectivePT

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimePatch
