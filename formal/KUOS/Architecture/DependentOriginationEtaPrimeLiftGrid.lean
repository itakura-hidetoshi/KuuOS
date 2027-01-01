import KUOS.Architecture.DependentOriginationEtaPrimeFront

/-! Transport of rigid tests, lifting actions and the two-character obstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeLiftGrid
open KUOS.Architecture.DependentOriginationEtaPrimeFront
open KUOS.Architecture.DependentOriginationEtaPrimePatch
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


open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)
section Sites
variable {L : Type u} [Category.{u} L] {T : GrothendieckTopology L}
    {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

def linkLG (T : GrothendieckTopology L) {x y : L} (a : x ⟶ y) : Prop :=
  Mono a ∧ Sieve.generate (Presieve.ofArrows (fun _ : Unit => x) (fun _ => a)) ∈ T y
#print axioms linkLG

theorem mapLG {x y : L} (a : x ⟶ y) (h : linkLG T a) (Y : AdmissibleOnly T Cat.{u,u}) :
    (Y.val.map a.op.op.toLoc).toFunctor.IsEquivalence := by
  letI : Mono a := h.1
  let f := Y.val.map a.op.op.toLoc
  have eq (Z : Cat.{u,u}) : (Bicategory.precomp Z f).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack T := Y.property Z
    exact (monoTest F a).mp (F.isStackFor' _ h.2)
  obtain ⟨r,⟨e⟩⟩ := identityOfPrecomp f (eq _)
  let k := liftEquiv f r e (eq _)
  exact (CategoryTheory.Equivalence.mk f.toFunctor r.toFunctor
    (Cat.Hom.toNatIso k.unit) (Cat.Hom.toNatIso k.counit)).isEquivalence_functor
#print axioms mapLG

def equivLG {x y : L} (a : x ⟶ y) (h : linkLG T a) (Y : AdmissibleOnly T Cat.{u,u}) :
    CategoryTheory.Equivalence (Y.val.obj ⟨op (op x)⟩) (Y.val.obj ⟨op (op y)⟩) := by
  letI := mapLG a h Y
  exact (Y.val.map a.op.op.toLoc).toFunctor.asEquivalence
#print axioms equivLG

variable (d : Change J T Cat.{u,u})

def probesLG (x : L) : Prop :=
  ∀ (Y : AdmissibleOnly T Cat.{u,u}) (y : Y.val.obj ⟨op (op x)⟩),
    ∃ (X : AdmissibleOnly T Cat.{u,u}) (f : X ⟶ Y) (w : X.val.obj ⟨op (op x)⟩),
      rigid196 d X ∧ Nonempty ((f.hom.app ⟨op (op x)⟩).toFunctor.obj w ≅ y)
#print axioms probesLG

theorem chartLG (x : L) (h₀ : chartFT T x) : probesLG d x := by
  intro Y y
  obtain ⟨B,H,p,q,hp,hq,ok⟩ := h₀
  have h := compareBG T p hp Y
  rw [leftIdentityEq] at h
  obtain ⟨e⟩ := h
  obtain ⟨r⟩ := compareBG T q hq Y
  let j : Index L := ⟨op (op x)⟩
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
  refine ⟨X,f,Discrete.mk (𝟙 i),?_,⟨iso.symm⟩⟩
  intro k
  constructor
  intro b c
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext w
  exact (show ∀ (a b : (show Discrete (i ⟶ (H.obj (d.val.obj k)).as) from w) ⟶
      (show Discrete (i ⟶ (H.obj (d.val.obj k)).as) from w)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
#print axioms chartLG

theorem backLG {x y : L} (a : x ⟶ y) (h : linkLG T a)
    (good : probesLG d y) : probesLG d x := by
  intro Y t
  let E := equivLG a h Y
  let g := a.op.op.toLoc
  obtain ⟨X,f,w,rigid,⟨iso⟩⟩ := good Y ((Y.val.map g).toFunctor.obj t)
  let D := equivLG a h X
  let v := D.inverse.obj w
  let u := (f.hom.app ⟨op (op x)⟩).toFunctor.obj v
  let e : E.functor.obj u ≅ E.functor.obj t :=
    ((Cat.Hom.toNatIso (f.hom.naturality g)).app v).symm ≪≫
      (f.hom.app ⟨op (op y)⟩).toFunctor.mapIso (D.counitIso.app w) ≪≫ iso
  exact ⟨X,f,v,rigid,⟨E.unitIso.app u ≪≫ E.inverse.mapIso e ≪≫ (E.unitIso.app t).symm⟩⟩
#print axioms backLG

theorem forthLG {x y : L} (a : x ⟶ y) (h : linkLG T a)
    (good : probesLG d x) : probesLG d y := by
  intro Y t
  let E := equivLG a h Y
  obtain ⟨X,f,w,rigid,⟨iso⟩⟩ := good Y (E.inverse.obj t)
  let g := a.op.op.toLoc
  exact ⟨X,f,(X.val.map g).toFunctor.obj w,rigid,
    ⟨(Cat.Hom.toNatIso (f.hom.naturality g)).app w ≪≫
      E.functor.mapIso iso ≪≫ E.counitIso.app t⟩⟩
#print axioms forthLG

def edgeLG (T : GrothendieckTopology L) (x y : L) : Prop :=
  (∃ a : x ⟶ y, linkLG T a) ∨ ∃ a : y ⟶ x, linkLG T a
#print axioms edgeLG

theorem walkLG (x y : L) (start : chartFT T x)
    (path : Relation.ReflTransGen (edgeLG T) x y) : probesLG d y := by
  induction path with
  | refl => exact chartLG d x start
  | tail _ step ih =>
    rcases step with ⟨a,h⟩|⟨a,h⟩
    · exact forthLG d a h ih
    exact backLG d a h ih
#print axioms walkLG

def coverLG (T : GrothendieckTopology L) (x : L) : Prop :=
  ∃ (I : Type u) (D : I → L) (g : ∀ i, D i ⟶ x),
    Sieve.generate (Presieve.ofArrows D g) ∈ T x ∧
    ∀ i, ∃ z, chartFT T z ∧ Relation.ReflTransGen (edgeLG T) z (D i)
#print axioms coverLG

theorem includeLG (x : L) (h : patchPT T x) : coverLG T x := by
  obtain ⟨I,D,g,cov,k⟩ := h
  exact ⟨I,D,g,cov,fun i => ⟨D i,k i,.refl⟩⟩
#print axioms includeLG

theorem rankLG (run : ∀ x, coverLG T (d.val.obj x).as.unop.unop) : rankRK d := by
  apply basicRK d
  apply point196 d
  intro Y x
  obtain ⟨I,D,g,cov,k⟩ := run x
  refine ⟨I,D,g,cov,?_⟩
  intro i t
  obtain ⟨z,start,path⟩ := k i
  obtain ⟨X,f,w,rigid,⟨iso⟩⟩ := walkLG d z (D i) start path Y t
  let a := (g i).op.op.toLoc
  let s := ((Cat.Hom.toNatIso (f.hom.naturality a)).app w) ≪≫
    (Y.val.map a).toFunctor.mapIso iso
  exact ⟨X,f,(X.val.map a).toFunctor.obj w,rigid,s.inv,s.hom,s.inv_hom_id⟩
#print axioms rankLG

end Sites

section Action
variable {A B : Cat.{u,u}} (F : A ⟶ B) (a : A) {I : Type u} (b : I → A) (g : ∀ i, b i ⟶ a)
local notation "G" => CategoryTheory.Aut (F.toFunctor.obj a)
local notation "M" => (F.toFunctor.obj a ⟶ F.toFunctor.obj a)

def jointlyLG : Prop :=
  ∀ t w : M, (∀ i, F.toFunctor.map (g i) ≫ t = F.toFunctor.map (g i) ≫ w) → t = w
#print axioms jointlyLG

def extendLG : Prop :=
  ∀ u : (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))), ∃ t : M, ∀ i, F.toFunctor.map (g i) ≫ t = (u i).hom ≫ F.toFunctor.map (g i)
#print axioms extendLG

theorem actionLG (joint : jointlyLG F a b g) (ext : extendLG F a b g) :
    ∃! L : (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))) →* G, ∀ u i, F.toFunctor.map (g i) ≫ (L u).hom =
      (u i).hom ≫ F.toFunctor.map (g i) := by
  classical
  unfold extendLG at ext
  choose t ht using ext
  have one : t 1 = 𝟙 _ := by
    apply joint
    intro i
    rw [ht]
    change 𝟙 _ ≫ _ = _
    rw [Category.id_comp,Category.comp_id]
  have mul (u v : (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i)))) : t (u*v) = t v ≫ t u := by
    apply joint
    intro i
    rw [ht,← Category.assoc,ht,Category.assoc,ht]
    change ((v i).hom ≫ (u i).hom) ≫ _ = _
    rw [Category.assoc]
  let lift : (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))) →* G := {
    toFun := fun u => {
      hom := t u
      inv := t u⁻¹
      hom_inv_id := by rw [← mul,inv_mul_cancel,one]
      inv_hom_id := by rw [← mul,mul_inv_cancel,one] }
    map_one' := Iso.ext one
    map_mul' := fun u v => Iso.ext (mul u v) }
  refine ⟨lift,ht,?_⟩
  intro L h
  apply MonoidHom.ext
  intro u
  apply Iso.ext
  apply joint
  exact fun i => (h u i).trans (ht u i).symm
#print axioms actionLG

theorem wordLG (joint : jointlyLG F a b g) (ext : extendLG F a b g)
    (z : CategoryTheory.Aut F)
    (split : ∀ i, ∃ p q : CategoryTheory.Aut (F.toFunctor.obj (b i)),
      evalCU F (b i) z = p*q/(q*p)) : evalCU F a z ∈ wordsBG G := by
  classical
  obtain ⟨L,act,_⟩ := actionLG F a b g joint ext
  choose p q e using split
  let u : (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))) := fun i => evalCU F (b i) z
  have eq : evalCU F a z = L u := by
    apply Iso.ext
    apply joint
    intro i
    exact (z.hom.toNatTrans.naturality (g i)).trans (act u i).symm
  have k : u = p*q/(q*p) := funext e
  rw [eq,k,map_div,map_mul,map_mul]
  exact swapPT _ _
#print axioms wordLG

end Action

section Pair
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def blindLG : Prop :=
  ∃ t : hullRC v, viewBG v t = 1 ∧ χ.val (viewBG v (shiftRC v t)) ≠ 0
#print axioms blindLG

def planeLG (H : Type u) [Group H] : Prop :=
  ∃ α β : charsR H 11, Function.Surjective (fun x => (α.val x,β.val x))
#print axioms planeLG

theorem gridLG {H : Type u} [Group H] (α : charsR H 11) (R : H →* H)
    (bad : ¬ ∀ a, α.val a = 0 → α.val (R a) = 0) :
    Function.Surjective (fun a => (α.val a,α.val (R a))) := by
  push Not at bad
  obtain ⟨z,h,nz⟩ := bad
  have solve : ∀ x y : ZMod 11, x ≠ 0 → ∃ s : ZMod 11, s*x = y := by decide +kernel
  rintro ⟨x,y⟩
  obtain ⟨s,hs⟩ := solve _ x nz
  obtain ⟨t,ht⟩ := solve _ (y - s*α.val (R (R z))) nz
  refine ⟨(R z)^s.val * z^t.val,?_⟩
  simp only [map_mul,map_pow,α.property,powerSV,ZMod.natCast_zmod_val,h,mul_zero,add_zero,hs,ht]
  rw [add_comm (s * α.val (R (R z))),sub_add_cancel]
#print axioms gridLG

theorem dichotomyLG (bad : ¬ ∀ a, (firstRC χ v).val a = 0 →
    (firstRC χ v).val (shiftRC v a) = 0) :
    blindLG χ v ∨ planeLG (viewBG v).range := by
  classical
  by_cases h : blindLG χ v
  · exact Or.inl h
  right
  let P := projectedBG v
  let R := shiftRC v
  let α := firstRC χ v
  have same (a b : hullRC v) (e : P a = P b) : α.val (R a) = α.val (R b) := by
    apply sub_eq_zero.mp
    rw [← diffSV,← map_div]
    by_contra ne
    apply h
    refine ⟨a/b,?_,ne⟩
    rw [map_div,div_eq_one]
    exact congrArg Subtype.val e
  choose s hs using ontoBG v
  have read (a : hullRC v) : α.val (R (s (P a))) = α.val (R a) := same _ _ (hs _)
  let β : charsR (viewBG v).range 11 := ⟨fun x => α.val (R (s x)),by
    intro x y
    have e : P (s (x*y)) = P (s x * s y) := by rw [map_mul]; simp only [P,hs]
    change α.val (R (s (x*y))) = α.val (R (s x)) + α.val (R (s y))
    rw [same _ _ e,map_mul,α.property]⟩
  refine ⟨⟨fun x => χ.val x.val,fun x y => χ.property _ _⟩,β,?_⟩
  intro w
  obtain ⟨a,ha⟩ := gridLG α R bad w
  refine ⟨P a,?_⟩
  change (α.val a,α.val (R (s (P a)))) = w
  rw [read]
  exact ha
#print axioms dichotomyLG

end Pair

section Actual



variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




theorem ruleLG (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ x, coverLG (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  exact rankLG _ (sites s lo hi)
#print axioms ruleLG

local notation "Br" => DependentOriginationEtaV158.Bracket

theorem distributedLG (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
    let V := differencesRC hc f x a b c d u v w
    let t012 : ℕ := 1
    let t123 := (t023 + t012 + 11 - t013) % 11
    let t124 := (t024 + t012 + 11 - t014) % 11
    let t134 := (t034 + t013 + 11 - t014) % 11
    let t234 := (t034 + t023 + 11 - t024) % 11
    let t125 := (t025 + t012 + 11 - t015) % 11
    let t135 := (t035 + t013 + 11 - t015) % 11
    let t235 := (t035 + t023 + 11 - t025) % 11
    let t145 := (t045 + t014 + 11 - t015) % 11
    let t245 := (t045 + t024 + 11 - t025) % 11
    let t345 := (t045 + t034 + 11 - t035) % 11
    let m012 := (1 : ℕ) <<< t012
    let m013 := (1 : ℕ) <<< t013
    let m023 := (1 : ℕ) <<< t023
    let m123 := (1 : ℕ) <<< t123
    let m014 := (1 : ℕ) <<< t014
    let m024 := (1 : ℕ) <<< t024
    let m124 := (1 : ℕ) <<< t124
    let m034 := (1 : ℕ) <<< t034
    let m134 := (1 : ℕ) <<< t134
    let m234 := (1 : ℕ) <<< t234
    let m015 := (1 : ℕ) <<< t015
    let m025 := (1 : ℕ) <<< t025
    let m125 := (1 : ℕ) <<< t125
    let m035 := (1 : ℕ) <<< t035
    let m135 := (1 : ℕ) <<< t135
    let m235 := (1 : ℕ) <<< t235
    let m045 := (1 : ℕ) <<< t045
    let m145 := (1 : ℕ) <<< t145
    let m245 := (1 : ℕ) <<< t245
    let m345 := (1 : ℕ) <<< t345
    digitCU t013 ∧
    digitCU t023 ∧
    digitCU t014 ∧
    digitCU t024 ∧
    digitCU t034 ∧
    digitCU t015 ∧
    digitCU t025 ∧
    digitCU t035 ∧
    digitCU t045 ∧
    ¬ (((570 >>> t123) &&& 1) = 0) ∧
    ¬ (((570 >>> t124) &&& 1) = 0) ∧
    ¬ (((570 >>> t134) &&& 1) = 0) ∧
    ¬ (((570 >>> t234) &&& 1) = 0) ∧
    ¬ (((570 >>> t125) &&& 1) = 0) ∧
    ¬ (((570 >>> t135) &&& 1) = 0) ∧
    ¬ (((570 >>> t235) &&& 1) = 0) ∧
    ¬ (((570 >>> t145) &&& 1) = 0) ∧
    ¬ (((570 >>> t245) &&& 1) = 0) ∧
    ¬ (((570 >>> t345) &&& 1) = 0) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235 ||| m045 ||| m145 ||| m245 ||| m345) ≠ 570) ∧
    ¬ ((m123 ||| m124 ||| m134 ||| m234 ||| m125 ||| m135 ||| m235 ||| m145 ||| m245 ||| m345) = 570) ∧
    ¬ ((m023 ||| m024 ||| m034 ||| m234 ||| m025 ||| m035 ||| m235 ||| m045 ||| m245 ||| m345) = 570) ∧
    ¬ ((m013 ||| m014 ||| m034 ||| m134 ||| m015 ||| m035 ||| m135 ||| m045 ||| m145 ||| m345) = 570) ∧
    ¬ ((m012 ||| m014 ||| m024 ||| m124 ||| m015 ||| m025 ||| m125 ||| m045 ||| m145 ||| m245) = 570) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235) = 570) ∧
    ¬ ((m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234) = 570) →
    χ.val V.1 = (t012 : ZMod 11) - t123 →
    χ.val V.2.1 = (t234 : ZMod 11) - t345 →
    χ.val V.2.2 = (t045 : ZMod 11) - t015 →
    blindLG χ V ∨ planeLG (viewBG V).range := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd
  apply dichotomyLG
  intro stable
  let r := shiftRC V
  let z := startRC V
  exact excludeOG (firstRC χ V) r stable z (r z) (r (r z))
    rfl rfl (Subtype.ext (threeRC V)) t013 t023 t014 t024 t034 t015 t025 t035 t045
    guards ha hb hd
#print axioms distributedLG

def localLG {A B : Cat.{u,u}} (F : A ⟶ B) (a : A) : Prop :=
  ∃ (I : Type u) (b : I → A) (g : ∀ i, b i ⟶ a),
    jointlyLG F a b g ∧ extendLG F a b g ∧
    ∀ i, ∀ z : CategoryTheory.Aut (F.toFunctor.obj (b i)), centralCT z →
      ∃ p q : CategoryTheory.Aut (F.toFunctor.obj (b i)), z = p*q/(q*p)
#print axioms localLG

def inputsLG (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            localLG F (s i))
#print axioms inputsLG

theorem actionRuleLG (run : ∀ x : Obs, inputsLG hc f x) : rulePB hc f i j := by
  apply signRuleBG hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,D,b,g,joint,ext,split⟩
  · exact Or.inl t
  refine Or.inr ⟨t,wordLG _ _ b g joint ext _ ?_⟩
  intro i
  exact split i _ (pointTD hc f x _ (b i))
#print axioms actionRuleLG

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeLiftGrid
