import KUOS.Architecture.DependentOriginationEtaPrimeCycle

/-! Common refinements, descending cyclic shifts and signed commutators.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeBridge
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

section Bridges
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)
local notation "Endo" => Pseudofunctor (Index L) (Index L)

def legBG {A B : Endo} (p : A ⟶ B) : Prop :=
  ∀ i, let g := (p.app i).as.unop.unop
       Mono g ∧ Sieve.generate (Presieve.ofArrows (fun _ : Unit => (A.obj i).as.unop.unop)
         (fun _ => g)) ∈ T (B.obj i).as.unop.unop
#print axioms legBG

def invertBG (H : Endo) : Prop :=
  ∀ z : L, ∀ S : Sieve z, S ∈ T z →
    ∃ (y : L) (g : y ⟶ z), S = Sieve.generate (Presieve.ofArrows (fun _ : Unit => y)
      (fun _ => g)) ∧ Mono g ∧ IsIso (H.map g.op.op.toLoc).as
#print axioms invertBG

def bridgeBG : Prop :=
  ∃ (B H : Endo) (p : B ⟶ Pseudofunctor.id _) (q : B ⟶ H),
    legBG T p ∧ legBG T q ∧ invertBG T H
#print axioms bridgeBG

theorem chartBG (H : Endo) (h : invertBG T H) (i : (Lᵒᵖ)ᵒᵖ) :
    admissible (H.comp (rep i)) T := by
  intro Z
  apply Pseudofunctor.IsStack.of_isStackFor
  intro z S cov
  obtain ⟨y,g,rfl,mono,iso⟩ := h z S cov
  letI := mono
  letI := iso
  apply (monoTest _ g).mpr
  let p := (H.map g.op.op.toLoc).as
  let F := (H.comp (rep i)).map g.op.op.toLoc
  let V := (rep i).map (inv p).toLoc
  let e := Bicategory.Equivalence.mkOfAdjointifyCounit (f := F) (g := V)
    (repCatIso (fun a => congrArg Discrete.mk (show a = (a ≫ p) ≫ inv p by simp)))
    (repCatIso (fun a => congrArg Discrete.mk (show (a ≫ inv p) ≫ p = a by simp)))
  exact (densityPre e Z).isEquivalence_functor
#print axioms chartBG

theorem compareBG {A B : Endo} (p : A ⟶ B) (h : legBG T p)
    (Y : AdmissibleOnly T Cat.{u,u}) :
    Nonempty (Bicategory.Equivalence (A.comp Y.val) (B.comp Y.val)) := by
  refine ⟨promote (StrongTransPostcomposition.strongTrans Y.val p) ?_⟩
  intro i
  let a := (p.app i).as.unop.unop
  letI : Mono a := (h i).1
  let f := Y.val.map (p.app i)
  have eq (Z : Cat.{u,u}) : (Bicategory.precomp Z f).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack T := Y.property Z
    exact (monoTest F a).mp (F.isStackFor' _ (h i).2)
  obtain ⟨r,⟨e⟩⟩ := identityOfPrecomp f (eq _)
  let k := liftEquiv f r e (eq _)
  exact (CategoryTheory.Equivalence.mk f.toFunctor r.toFunctor
    (Cat.Hom.toNatIso k.unit) (Cat.Hom.toNatIso k.counit)).isEquivalence_functor
#print axioms compareBG

variable {T} {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem retractBG (d : Change J T Cat.{u,u}) (run : bridgeBG T) : retract196 d := by
  obtain ⟨B,H,p,q,hp,hq,ok⟩ := run
  intro Y x
  let a := (d.val.obj x).as.unop.unop
  refine ⟨PUnit.{u+1},fun _ => a,fun _ => 𝟙 a,?_,?_⟩
  · have top : Sieve.generate (Presieve.ofArrows (fun _ : PUnit.{u+1} => a) (fun _ => 𝟙 a)) = ⊤ :=
      Sieve.id_mem_iff_eq_top.mp (Sieve.le_generate _ _ _ (Presieve.ofArrows.mk PUnit.unit))
    rw [top]
    exact T.top_mem _
  intro _ y
  have h := compareBG T p hp Y
  rw [leftIdentityEq] at h
  obtain ⟨e⟩ := h
  obtain ⟨r⟩ := compareBG T q hq Y
  let j := d.val.obj x
  let t := (Y.val.map (𝟙 a).op.op.toLoc).toFunctor.obj y
  let m := (e.inv.app j).toFunctor.obj t
  let z := (r.hom.app j).toFunctor.obj m
  let i := (H.obj j).as
  let X : AdmissibleOnly T Cat.{u,u} := ⟨H.comp (rep i),chartBG T H ok i⟩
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
  refine ⟨X,f,Discrete.mk (𝟙 i),?_,iso.hom,iso.inv,iso.hom_inv_id⟩
  intro k
  constructor
  intro b c
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext w
  exact (show ∀ (a b : (show Discrete (i ⟶ (H.obj (d.val.obj k)).as) from w) ⟶
      (show Discrete (i ⟶ (H.obj (d.val.obj k)).as) from w)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
#print axioms retractBG

theorem rankBG (d : Change J T Cat.{u,u}) (run : bridgeBG T) : rankRK d :=
  basicRK d (point196 d (retractBG d run))
#print axioms rankBG
end Bridges

section Integers

def denseBG : GrothendieckTopology ℤ where
  sieves x := {S | ∃ y, ∃ f : y ⟶ x, S f}
  top_mem' x := ⟨x,𝟙 _,trivial⟩
  pullback_stable' x y S f h := by
    obtain ⟨z,g,hg⟩ := h
    let a : min y z ⟶ y := homOfLE (min_le_left y z)
    let b : min y z ⟶ z := homOfLE (min_le_right y z)
    refine ⟨min y z,a,?_⟩
    change S (a ≫ f)
    rw [Subsingleton.elim (a ≫ f) (b ≫ g)]
    exact S.downward_closed hg b
  transitive' x S h R k := by
    obtain ⟨z,g,hg⟩ := h
    obtain ⟨y,f,hf⟩ := @k z g hg
    exact ⟨y,f ≫ g,hf⟩
#print axioms denseBG

theorem principalBG : principalDS denseBG := by
  classical
  intro x S h
  let P := fun n : ℕ => ∃ f : x - (n : ℤ) ⟶ x, S f
  have hit (z : ℤ) (g : z ⟶ x) (hg : S g) : P (x-z).toNat := by
    have le : z ≤ x := leOfHom g
    unfold P
    rw [Int.toNat_of_nonneg (sub_nonneg.mpr le),sub_sub_cancel]
    exact ⟨g,hg⟩
  obtain ⟨w,k,hk⟩ := h
  have ex : ∃ n, P n := ⟨_,hit w k hk⟩
  obtain ⟨f,hf⟩ := Nat.find_spec ex
  refine ⟨x - (Nat.find ex : ℤ),f,le_antisymm ?_ ?_⟩
  · intro z g hg
    have le : Nat.find ex ≤ (x-z).toNat := Nat.find_min' ex (hit z g hg)
    have zx : z ≤ x := leOfHom g
    let a : z ⟶ x - (Nat.find ex : ℤ) := homOfLE (by omega)
    rw [Subsingleton.elim g (a ≫ f)]
    exact (Sieve.generate _).downward_closed
      (Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())) a
  · rw [Sieve.generate_le_iff]
    rintro z g ⟨i⟩
    exact hf
#print axioms principalBG

def endBG (d : ℤ → ℤ) (h : Monotone d) : Pseudofunctor (Index ℤ) (Index ℤ) where
  obj x := ⟨op (op (d x.as.unop.unop))⟩
  map g := (homOfLE (h (leOfHom g.as.unop.unop))).op.op.toLoc
  map₂ _ := eqToHom (Discrete.ext (Subsingleton.elim _ _))
  map₂_id _ := Subsingleton.elim _ _
  map₂_comp _ _ := Subsingleton.elim _ _
  mapId _ := eqToIso (Discrete.ext (Subsingleton.elim _ _))
  mapComp _ _ := eqToIso (Discrete.ext (Subsingleton.elim _ _))
  map₂_whisker_left := by intros; exact Subsingleton.elim _ _
  map₂_whisker_right := by intros; exact Subsingleton.elim _ _
  map₂_associator := by intros; exact Subsingleton.elim _ _
  map₂_left_unitor := by intros; exact Subsingleton.elim _ _
  map₂_right_unitor := by intros; exact Subsingleton.elim _ _
#print axioms endBG

def linkBG (A B : Pseudofunctor (Index ℤ) (Index ℤ))
    (h : ∀ x, (A.obj x).as.unop.unop ≤ (B.obj x).as.unop.unop) : A ⟶ B where
  app x := (homOfLE (h x)).op.op.toLoc
  naturality _ := eqToIso (Discrete.ext (Subsingleton.elim _ _))
  naturality_naturality := by intros; exact Subsingleton.elim _ _
  naturality_id := by intros; exact Subsingleton.elim _ _
  naturality_comp := by intros; exact Subsingleton.elim _ _
#print axioms linkBG

theorem integerBG : bridgeBG denseBG := by
  let B := endBG (fun x => min x 0) (fun _ _ h => min_le_min h le_rfl)
  let H := endBG (fun _ => 0) (fun _ _ _ => le_rfl)
  have all {A D : Pseudofunctor (Index ℤ) (Index ℤ)} (p : A ⟶ D) : legBG denseBG p := by
    intro i
    exact ⟨⟨by intros; exact Subsingleton.elim _ _⟩,_,(p.app i).as.unop.unop,
      Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩
  refine ⟨B,H,linkBG B (Pseudofunctor.id _) (fun x => min_le_left x.as.unop.unop 0),
    linkBG B H (fun x => min_le_right x.as.unop.unop 0),all _,all _,?_⟩
  intro z S h
  obtain ⟨y,g,eq⟩ := principalBG z S h
  refine ⟨y,g,eq,⟨by intros; exact Subsingleton.elim _ _⟩,?_⟩
  change IsIso (show op (op (0 : ℤ)) ⟶ op (op (0 : ℤ)) from (H.map g.op.op.toLoc).as)
  rw [Subsingleton.elim (H.map g.op.op.toLoc).as (𝟙 (op (op (0 : ℤ))))]
  infer_instance
#print axioms integerBG

theorem noApexBG : ¬ coneRC denseBG := by
  rintro ⟨_,t,l,_⟩
  have h : t + 1 ≤ t := leOfHom (l (t+1))
  omega
#print axioms noApexBG

theorem infiniteBG : ¬ WellFounded (properOG ℤ) := by
  intro wf
  have bad (x : ℤ) (h : Acc (properOG ℤ) x) : False := by
    induction h with
    | intro x _ ih =>
      apply ih (x-1)
      refine ⟨homOfLE (by omega),?_⟩
      rintro ⟨g,_⟩
      have le : x ≤ x-1 := leOfHom g
      omega
  exact bad 0 (wf.apply 0)
#print axioms infiniteBG
end Integers

section Projection
variable {G : Type*} [Group G] (v : G × G × G)

def viewBG : hullRC v →* G where
  toFun a := a.val.1
  map_one' := rfl
  map_mul' _ _ := rfl
#print axioms viewBG

theorem cubeBG (a : hullRC v) : shiftRC v (shiftRC v (shiftRC v a)) = a :=
  Subtype.ext (threeRC a.val)
#print axioms cubeBG

theorem testBG :
    (∀ a : hullRC v, viewBG v a = 1 → viewBG v (shiftRC v a) = 1) ↔
    Function.Injective (viewBG v) := by
  constructor
  · intro h a b eq
    have step : ∀ x y : hullRC v, viewBG v x = viewBG v y →
        viewBG v (shiftRC v x) = viewBG v (shiftRC v y) := by
      intro x y e
      have t := h (x/y) (by rw [map_div,div_eq_one]; exact e)
      rwa [map_div,map_div,div_eq_one] at t
    exact Subtype.ext (Prod.ext eq (Prod.ext (step a b eq) (step _ _ (step a b eq))))
  · intro h a e
    have t : a = 1 := h (e.trans (map_one _).symm)
    rw [t,map_one,map_one]
#print axioms testBG

def projectedBG : hullRC v →* (viewBG v).range := (viewBG v).rangeRestrict
#print axioms projectedBG

theorem ontoBG : Function.Surjective (projectedBG v) := by
  rintro ⟨a,b,rfl⟩
  exact ⟨b,rfl⟩
#print axioms ontoBG

def equivBG (inj : Function.Injective (viewBG v)) : hullRC v ≃* (viewBG v).range :=
  MulEquiv.ofBijective (projectedBG v)
    ⟨fun _ _ e => inj (congrArg Subtype.val e),ontoBG v⟩
#print axioms equivBG

def rotateBG (inj : Function.Injective (viewBG v)) :
    (viewBG v).range →* (viewBG v).range :=
  (projectedBG v).comp ((shiftRC v).comp (equivBG v inj).symm.toMonoidHom)
#print axioms rotateBG

theorem intertwineBG (inj : Function.Injective (viewBG v)) (a : hullRC v) :
    rotateBG v inj (projectedBG v a) = projectedBG v (shiftRC v a) := by
  change projectedBG v (shiftRC v ((equivBG v inj).symm (equivBG v inj a))) = _
  rw [MulEquiv.symm_apply_apply]
#print axioms intertwineBG

theorem exactBG :
    (∃! R : (viewBG v).range →* (viewBG v).range,
      ∀ a, R (projectedBG v a) = projectedBG v (shiftRC v a)) ↔
      Function.Injective (viewBG v) := by
  constructor
  · rintro ⟨R,h,_⟩
    apply (testBG v).mp
    intro a e
    have k : projectedBG v a = 1 := Subtype.ext e
    have t := h a
    rw [k,map_one] at t
    exact congrArg Subtype.val t.symm
  intro inj
  refine ⟨rotateBG v inj,intertwineBG v inj,?_⟩
  intro R h
  apply MonoidHom.ext
  intro a
  obtain ⟨b,rfl⟩ := ontoBG v a
  exact (h b).trans (intertwineBG v inj b).symm
#print axioms exactBG

theorem periodBG (inj : Function.Injective (viewBG v)) (a : (viewBG v).range) :
    rotateBG v inj (rotateBG v inj (rotateBG v inj a)) = a := by
  obtain ⟨b,rfl⟩ := ontoBG v a
  rw [intertwineBG,intertwineBG,intertwineBG,cubeBG]
#print axioms periodBG

theorem extensionBG (R : G →* G) (h : ∀ a, R (viewBG v a) = viewBG v (shiftRC v a)) :
    Function.Injective (viewBG v) := by
  apply (testBG v).mp
  intro a e
  rw [← h,e,map_one]
#print axioms extensionBG

theorem obstructionBG (g : G) (ne : g ≠ 1) :
    ¬ Function.Injective (viewBG (1,g,1)) := by
  intro inj
  exact ne ((testBG (1,g,1)).mpr inj (startRC _) rfl)
#print axioms obstructionBG
theorem realizeBG (onto : Function.Surjective (viewBG v)) (inj : Function.Injective (viewBG v)) :
    ∃ R : G →* G, (∀ a, R (R (R a)) = a) ∧
      R v.1 = v.2.1 ∧ R v.2.1 = v.2.2 ∧ R v.2.2 = v.1 := by
  let e := MulEquiv.ofBijective (viewBG v) ⟨inj,onto⟩
  let R := (viewBG v).comp ((shiftRC v).comp e.symm.toMonoidHom)
  have eq (a : hullRC v) : R (viewBG v a) = viewBG v (shiftRC v a) := by
    change viewBG v (shiftRC v (e.symm (e a))) = _
    rw [MulEquiv.symm_apply_apply]
  let t := startRC v
  refine ⟨R,?_,eq t,eq (shiftRC v t),eq (shiftRC v (shiftRC v t))⟩
  intro a
  obtain ⟨b,rfl⟩ := onto a
  rw [eq,eq,eq,cubeBG]

#print axioms realizeBG

theorem generatorBG (R : G →* G)
    (a : R v.1 = v.2.1) (b : R v.2.1 = v.2.2) (c : R v.2.2 = v.1) :
    Function.Injective (viewBG v) := by
  let S : Subgroup (G × G × G) := {
    carrier := {t | R t.1 = t.2.1}
    one_mem' := map_one R
    mul_mem' := by
      intro x y hx hy
      exact (map_mul R x.1 y.1).trans (congrArg₂ (· * ·) hx hy)
    inv_mem' := by
      intro x hx
      exact (map_inv R x.1).trans (congrArg Inv.inv hx) }
  have le : hullRC v ≤ S := by
    unfold hullRC
    apply (Subgroup.closure_le _).mpr
    intro t h
    simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
    rcases h with h|h|h
    · rw [h]; exact a
    · rw [h]; exact b
    · rw [h]; exact c
  exact extensionBG v R (fun t => le t.property)
#print axioms generatorBG

end Projection

section Signs
open KUOS.Architecture.C60PolarDoubleCover KUOS.Architecture.C60PoleExchange
variable {G : Type*} [Group G]

def wordsBG (G : Type*) [Group G] : Subgroup G :=
  Subgroup.closure {z | ∃ a b : G, z = a*b*a⁻¹*b⁻¹}
#print axioms wordsBG

def rotationsBG : Subgroup Cover where
  carrier := {z | z.neg = false ∧ z.base.b = false}
  one_mem' := by decide +kernel
  mul_mem' := by
    change ∀ {a b : Cover}, (a.neg = false ∧ a.base.b = false) →
      (b.neg = false ∧ b.base.b = false) → (a*b).neg = false ∧ (a*b).base.b = false
    decide +kernel
  inv_mem' := by
    change ∀ {a : Cover}, (a.neg = false ∧ a.base.b = false) →
      (a⁻¹).neg = false ∧ (a⁻¹).base.b = false
    decide +kernel
#print axioms rotationsBG

theorem imageBG (q : G →* Cover) : wordsBG G ≤ rotationsBG.comap q := by
  unfold wordsBG
  apply (Subgroup.closure_le _).mpr
  rintro _ ⟨a,b,rfl⟩
  change q (a*b*a⁻¹*b⁻¹) ∈ rotationsBG
  rw [map_mul,map_mul,map_mul,map_inv,map_inv]
  have all : ∀ x y : Cover, (x*y*x⁻¹*y⁻¹).neg = false ∧
      (x*y*x⁻¹*y⁻¹).base.b = false := by decide +kernel
  exact all _ _
#print axioms imageBG

theorem signedBG (sep : separateRC G Cover) (z : G)
    (cent : centralCT z) (word : z ∈ wordsBG G) : z = 1 := by
  apply sep
  intro q sur
  have c := ontoRC q sur z cent
  have h : (q z).neg = false ∧ (q z).base.b = false := imageBG q word
  have test : ∀ a : Cover, a.neg = false → a.base.b = false →
      a*turn = turn*a → a = 1 := by decide +kernel
  exact test _ h.1 h.2 (c turn)
#print axioms signedBG

theorem retainedBG : KUOS.Architecture.C60PolarDoubleCover.central ∉ wordsBG Cover := by
  intro h
  have t : KUOS.Architecture.C60PolarDoubleCover.central.neg = false ∧
      KUOS.Architecture.C60PolarDoubleCover.central.base.b = false :=
    imageBG (MonoidHom.id Cover) h
  exact (by decide : true ≠ false) t.1
#print axioms retainedBG
end Signs

section Actual
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true



theorem ruleBG (sites : ∀ s, i ≤ s → s+4 ≤ j →
    bridgeBG (J (s+4)) ∨ coneRC (J (s+4)) ∨ WellFounded (properOG (K (s+4)))) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  rcases sites s lo hi with h|h|h
  · exact rankBG _ h
  · exact rankRC _ h
  · exact wfRankOG _ h _
#print axioms ruleBG

def testSignBG (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            evalCU F (s i) (value209 hc f x) ∈ wordsBG G)
#print axioms testSignBG

theorem signRuleBG (run : ∀ x : Obs, testSignBG hc f x) : rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  intro x
  obtain ⟨I,s,span,sep⟩ := run x
  apply detectDS _ s span
  intro k
  rcases sep k with h|⟨h,t⟩
  · exact singleRC h _ (pointTD hc f x _ (s k))
  exact signedBG h _ (pointTD hc f x _ (s k)) t
#print axioms signRuleBG

theorem integerRuleBG (hc₀ : SmallCocomplete.{0} Cat.{0,0})
    (f₀ : ∀ _ : ℕ, Change denseBG denseBG Cat.{0,0}) (a b : ℕ) :
    rulePB (J := fun _ => denseBG) hc₀ f₀ a b :=
  ruleBG (J := fun _ => denseBG) hc₀ f₀ (fun _ _ _ => Or.inl integerBG)
#print axioms integerRuleBG

local notation "Br" => DependentOriginationEtaV158.Bracket
theorem orbitBG (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (r : Br n o) (s : Br o p) (t : Br p x.t) :
    let V := differencesRC hc f x a b c d r s t
    Function.Surjective (viewBG V) →
    ((∃ R : Joint hc f x.le x.root →* Joint hc f x.le x.root,
      (∀ y, R (R (R y)) = y) ∧ R V.1 = V.2.1 ∧ R V.2.1 = V.2.2 ∧ R V.2.2 = V.1) ↔
      ∀ y : hullRC V, viewBG V y = 1 → viewBG V (shiftRC V y) = 1) := by
  intro V onto
  rw [testBG]
  constructor
  · rintro ⟨R,_,u,v,w⟩
    exact generatorBG V R u v w
  exact realizeBG V onto
#print axioms orbitBG
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeBridge