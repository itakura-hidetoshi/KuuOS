import KUOS.Architecture.DependentOriginationEtaPrimeResidualGap

/-! Transport across residual observations and nonuniform local periods.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeLocalTurn
open KUOS.Architecture.DependentOriginationEtaPrimeResidualGap
open KUOS.Architecture.DependentOriginationEtaV217
open KUOS.Architecture.DependentOriginationEtaPrimeResidualPatch
open KUOS.Architecture.DependentOriginationEtaPrimeHiddenFace
open KUOS.Architecture.DependentOriginationEtaPrimeAxisWitness
open KUOS.Architecture.DependentOriginationEtaPrimeBasisCut
open KUOS.Architecture.DependentOriginationEtaPrimePathCycle
open KUOS.Architecture.DependentOriginationEtaPrimePeriodBox
open KUOS.Architecture.DependentOriginationEtaPrimeRootCover
open KUOS.Architecture.DependentOriginationEtaPrimeTranslate
open KUOS.Architecture.DependentOriginationEtaPrimeShortScan
open KUOS.Architecture.DependentOriginationEtaPrimeRelationEval
open KUOS.Architecture.DependentOriginationEtaPrimeDiagonalRead
open KUOS.Architecture.DependentOriginationEtaPrimeOffsetLine
open KUOS.Architecture.DependentOriginationEtaPrimeResidueGrid
open KUOS.Architecture.DependentOriginationEtaPrimePlane
open KUOS.Architecture.DependentOriginationEtaPrimeCrossPower
open KUOS.Architecture.DependentOriginationEtaPrimeDualTest
open KUOS.Architecture.DependentOriginationEtaPrimeShiftLaw
open KUOS.Architecture.DependentOriginationEtaPrimeAxis
open KUOS.Architecture.DependentOriginationEtaPrimeLaw
open KUOS.Architecture.DependentOriginationEtaPrimeOffset
open KUOS.Architecture.DependentOriginationEtaPrimeReadout
open KUOS.Architecture.DependentOriginationEtaPrimeRelationPair
open KUOS.Architecture.DependentOriginationEtaPrimeDiagonal
open KUOS.Architecture.DependentOriginationEtaPrimePivotWord
open KUOS.Architecture.DependentOriginationEtaPrimeSlope
open KUOS.Architecture.DependentOriginationEtaPrimeReturn
open KUOS.Architecture.DependentOriginationEtaPrimeFibre
open KUOS.Architecture.DependentOriginationEtaPrimeCube
open KUOS.Architecture.DependentOriginationEtaPrimeLiftGrid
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
set_option maxHeartbeats 2400000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195

open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)

open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)




section Algebra
variable {G : Type u} [Group G] (v : G × G × G)
  {I : Type*} {B : I → Type w} [∀ i, Group (B i)] (q : ∀ i, G →* B i)

def separatesLT : Prop := ∀ g : G, (∀ i, q i g = 1) → g = 1
#print axioms separatesLT

def transfersLT : Prop :=
  ∀ i, ∃ j, ∃ F : G →* B i, (∀ g, q j g = 1 → F g = 1) ∧
    F v.1 = q i v.2.1 ∧ F v.2.1 = q i v.2.2 ∧ F v.2.2 = q i v.1
#print axioms transfersLT

theorem extendLT {D : Type*} [Group D] (F Q : G →* D)
    (a : F v.1 = Q v.2.1) (b : F v.2.1 = Q v.2.2) (c : F v.2.2 = Q v.1)
    (t : hullRC v) : F (viewBG v t) = Q (viewBG v (shiftRC v t)) := by
  let S : Subgroup (G × G × G) := {
    carrier := {z | F z.1 = Q z.2.1}
    one_mem' := (map_one F).trans (map_one Q).symm
    mul_mem' := by
      intro x y hx hy
      exact (map_mul F x.1 y.1).trans
        ((congrArg₂ (· * ·) hx hy).trans (map_mul Q x.2.1 y.2.1).symm)
    inv_mem' := by
      intro x hx
      exact (map_inv F x.1).trans ((congrArg Inv.inv hx).trans (map_inv Q x.2.1).symm) }
  have le : hullRC v ≤ S := by
    unfold hullRC
    apply (Subgroup.closure_le _).mpr
    intro z h
    simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
    rcases h with h|h|h
    · rw [h]; exact a
    · rw [h]; exact b
    · rw [h]; exact c
  exact le t.property
#print axioms extendLT

theorem relayLT (run : transfersLT v q) (i : I) :
    ∃ j, ∀ t : hullRC v, q j (viewBG v t) = 1 →
      q i (viewBG v (shiftRC v t)) = 1 := by
  obtain ⟨j,F,h,a,b,c⟩ := run i
  exact ⟨j,fun t e => (extendLT v F (q i) a b c t).symm.trans (h _ e)⟩
#print axioms relayLT

theorem kernelLT (sep : separatesLT q) (run : transfersLT v q)
    (t : hullRC v) (h : viewBG v t = 1) : viewBG v (shiftRC v t) = 1 := by
  apply sep
  intro i
  obtain ⟨j,k⟩ := relayLT v q run i
  exact k t (by rw [h,map_one])
#print axioms kernelLT

theorem descendLT (sep : separatesLT q) (run : transfersLT v q) :
    ∃! R : (viewBG v).range →* (viewBG v).range,
      ∀ t, R (projectedBG v t) = projectedBG v (shiftRC v t) :=
  (exactBG v).mpr ((testBG v).mp (kernelLT v q sep run))
#print axioms descendLT

theorem blockLT (ab : ∀ a b : G, a*b=b*a) (sep : separatesLT q) (run : transfersLT v q)
    (χ : charsR G 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b))) :
    ¬ targetPR χ v := by
  obtain ⟨R,h,_⟩ := descendLT v q sep run
  have ne := distinctRO χ v plane
  exact (dualDT χ v ab ne).mpr (rotateDT χ v ne R h)
#print axioms blockLT

def powersLT (r : I → ℕ) : Prop :=
  ∀ i, (q i v.1)^(r i) = q i v.2.1 ∧ (q i v.2.1)^(r i) = q i v.2.2 ∧
    (q i v.2.2)^(r i) = q i v.1
#print axioms powersLT

theorem scalarLT (ab : ∀ a b : G, a*b=b*a) (r : I → ℕ) (h : powersLT v q r) :
    transfersLT v q := by
  intro i
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  let F : G →* B i := {
    toFun := fun g => q i (g ^ r i)
    map_one' := by rw [one_pow,map_one]
    map_mul' := by intro a b; rw [mul_pow,map_mul] }
  have e (g : G) : F g = (q i g)^(r i) := map_pow (q i) g (r i)
  refine ⟨i,F,?_,(e _).trans (h i).1,(e _).trans (h i).2.1,(e _).trans (h i).2.2⟩
  intro g hg
  rw [e,hg,one_pow]
#print axioms scalarLT

theorem periodsLT (r : I → ℕ) (hr : ∀ i, 1 < r i) (h : powersLT v q r) (i : I) :
    let d := r i * r i * r i - 1
    0 < d ∧ (q i v.1)^d = 1 ∧ (q i v.2.1)^d = 1 ∧ (q i v.2.2)^d = 1 := by
  obtain ⟨a,b,c⟩ := h i
  obtain ⟨p,e⟩ := loopPCY _ _ _ _ (hr i) a b c
  exact ⟨p,e,(loopPCY _ _ _ _ (hr i) b c a).2,(loopPCY _ _ _ _ (hr i) c a b).2⟩
#print axioms periodsLT

theorem liftLT (sep : separatesLT q) (d : I → ℕ) (N : ℕ) (dv : ∀ i, d i ∣ N)
    (g : G) (h : ∀ i, (q i g)^(d i) = 1) : g^N = 1 := by
  apply sep
  intro i
  obtain ⟨k,e⟩ := dv i
  rw [map_pow,e,pow_mul,h,one_pow]
#print axioms liftLT

theorem boxLT (sep : separatesLT q) (r : I → ℕ) (hr : ∀ i, 1 < r i)
    (h : powersLT v q r) (N : ℕ) (pos : 0 < N) (dv : ∀ i, r i*r i*r i-1 ∣ N) :
    periodsBox v N N N := by
  have per := periodsLT v q r hr h
  have liftP : ∀ g : (viewBG v).range, (∀ i, (q i g.val)^(r i*r i*r i-1) = 1) →
      (g^(11 : ℕ))^N = 1 := by
    intro g hg
    have t : g^N = 1 := Subtype.ext (liftLT q sep _ N dv g.val hg)
    rw [← pow_mul,Nat.mul_comm,pow_mul,t,one_pow]
  let a := startRC v
  let b := shiftRC v a
  exact ⟨pos,pos,pos,liftP (projectedBG v a) (fun i => (per i).2.1),
    liftP (projectedBG v b) (fun i => (per i).2.2.1),
    liftP (projectedBG v (shiftRC v b)) (fun i => (per i).2.2.2)⟩
#print axioms boxLT

theorem boundedLT (ab : ∀ a b : G, a*b=b*a) (sep : separatesLT q)
    (r : I → ℕ) (hr : ∀ i, 1 < r i) (h : powersLT v q r)
    (M : ℕ) (cap : ∀ i, r i ≤ M) :
    ∃ N : ℕ, 0 < N ∧ ∀ x : (viewBG v).range, seenRCV v (rootsBox v N N N) x := by
  refine ⟨(M*M*M).factorial,Nat.factorial_pos _,?_⟩
  apply coverBox v ab
  apply boxLT v q sep r hr h _ (Nat.factorial_pos _)
  intro i
  apply Nat.dvd_factorial (periodsLT v q r hr h i).1
  exact Nat.le_trans (Nat.sub_le _ _) (Nat.mul_le_mul (Nat.mul_le_mul (cap i) (cap i)) (cap i))
#print axioms boundedLT
theorem freeLT (n : ℕ) : ¬ 11 ∣ n*n+n+1 := by
  intro h
  have e := (ZMod.natCast_eq_zero_iff (n*n+n+1) 11).mpr h
  rw [Nat.cast_add,Nat.cast_add,Nat.cast_mul,Nat.cast_one] at e
  exact (by decide +kernel : ∀ a : ZMod 11, a*a+a+1 ≠ 0) _ e
#print axioms freeLT

theorem normLT {D : Type*} [Group D] (x y z : D) (n : ℕ)
    (a : x^n = y) (b : y^n = z) (c : z^n = x) :
    (x/y)^(n*n+n+1) = 1 := by
  have co : Commute x y := by rw [← a]; exact (Commute.refl x).pow_right n
  rw [div_eq_mul_inv,co.inv_right.mul_pow,inv_pow,← div_eq_mul_inv,div_eq_one]
  have e : x^(n*n+n+1) = z*y*x := by rw [pow_add,pow_add,pow_one,pow_mul,a,b]
  have f : y^(n*n+n+1) = x*z*y := by rw [pow_add,pow_add,pow_one,pow_mul,b,c]
  have cz : Commute x z := by rw [← b]; exact co.pow_right n
  rw [e,f,mul_assoc,co.eq.symm,← mul_assoc,cz.eq.symm]
#print axioms normLT

theorem finiteLT (r : I → ℕ) (h : powersLT v q r)
    (χ : charsR G 11) (seen : seenR (fun i => (q i).ker) 11 χ) :
    χ.val v.1 = χ.val v.2.1 ∧ χ.val v.2.1 = χ.val v.2.2 := by
  obtain ⟨S,test⟩ := seen
  obtain ⟨n,dv,ok⟩ := multiple217 11 (by decide) (fun i => r i*r i+r i+1)
    (fun i => freeLT (r i)) S
  have nz : (n : ZMod 11) ≠ 0 := fun e => ok ((ZMod.natCast_eq_zero_iff n 11).mp e)
  have kill : ∀ a b : G, (∀ i, (q i a/q i b)^(r i*r i+r i+1) = 1) →
      χ.val a = χ.val b := by
    intro a b per
    have e := test ((a/b)^n) (by
      intro i hi
      change q i ((a/b)^n) = 1
      obtain ⟨k,t⟩ := dv i hi
      rw [map_pow,map_div,t,pow_mul,per,one_pow])
    rw [powerSV,diffSV] at e
    exact sub_eq_zero.mp ((by decide +kernel : ∀ a b : ZMod 11, a ≠ 0 → a*b = 0 → b = 0) _ _ nz e)
  constructor
  · apply kill
    intro i
    obtain ⟨a,b,c⟩ := h i
    exact normLT _ _ _ _ a b c
  apply kill
  intro i
  obtain ⟨a,b,c⟩ := h i
  exact normLT _ _ _ _ b c a
#print axioms finiteLT

theorem invisibleLT (r : I → ℕ) (h : powersLT v q r)
    (χ : charsR G 11) (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b))) :
    localD (fun i => (q i).ker) χ 1 := by
  refine fullD _ χ (by decide) ?_ 1
  intro seen
  obtain ⟨a,b⟩ := finiteLT v q r h χ seen
  exact distinctRO χ v plane ⟨sub_eq_zero.mpr a,sub_eq_zero.mpr b⟩
#print axioms invisibleLT

theorem noPlaneLT (sep : separatesLT q) (r : I → ℕ) (h : powersLT v q r)
    (M : ℕ) (cap : ∀ i, r i ≤ M) (χ : charsR G 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ v t = (a,b,-(a+b))) : False := by
  obtain ⟨n,dv,ok⟩ := multiple217 11 (by decide) (fun j : ℕ => j*j+j+1)
    freeLT (Finset.range (M+1))
  have nz : (n : ZMod 11) ≠ 0 := fun e => ok ((ZMod.natCast_eq_zero_iff n 11).mp e)
  have kill : ∀ a b : G, (∀ i, (q i a/q i b)^(r i*r i+r i+1) = 1) →
      χ.val a - χ.val b = 0 := by
    intro a b per
    have pow : (a/b)^n = 1 := by
      apply sep
      intro i
      obtain ⟨k,t⟩ := dv (r i) (Finset.mem_range.mpr (Nat.lt_succ_of_le (cap i)))
      rw [map_pow,map_div,t,pow_mul,per,one_pow]
    have e := (congrArg χ.val pow).trans (zeroSV χ)
    rw [powerSV,diffSV] at e
    exact (by decide +kernel : ∀ a b : ZMod 11, a ≠ 0 → a*b = 0 → b = 0) _ _ nz e
  apply distinctRO χ v plane
  constructor
  · apply kill
    intro i
    obtain ⟨a,b,c⟩ := h i
    exact normLT _ _ _ _ a b c
  apply kill
  intro i
  obtain ⟨a,b,c⟩ := h i
  exact normLT _ _ _ _ b c a
#print axioms noPlaneLT

end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def marksLT (x : L) : Prop :=
  ∃ P : Finset L, ∀ y : L, Nonempty (y ⟶ x) → ¬ reachablePC T y →
    ∃ S : Sieve y, S ∈ T y ∧ ∀ (w : L) (g : w ⟶ y), S g →
      ∃ (z : L) (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g ∧
        (reachablePC T z ∨ ∃ t ∈ P, Nonempty (t ⟶ y) ∧ ¬ Nonempty (t ⟶ z))
#print axioms marksLT

theorem rankLT (x : L) (h : marksLT T x) : dropLW T x := by
  classical
  obtain ⟨P,run⟩ := h
  let A := fun y : L => P.filter (fun t => Nonempty (t ⟶ y))
  refine ⟨fun y => (A y).card,?_⟩
  intro y hy miss
  obtain ⟨S,cov,step⟩ := run y hy miss
  refine ⟨S,cov,?_⟩
  intro w g hg
  obtain ⟨z,a,b,e,k⟩ := step w g hg
  refine ⟨z,a,b,e,?_⟩
  rcases k with doneZ|⟨t,ht,yes,no⟩
  · exact Or.inl doneZ
  right
  apply Finset.card_lt_card
  constructor
  · intro u hu
    obtain ⟨mem,⟨p⟩⟩ := Finset.mem_filter.mp hu
    exact Finset.mem_filter.mpr ⟨mem,⟨p ≫ b⟩⟩
  intro sub
  exact no (Finset.mem_filter.mp (sub (show t ∈ A y from Finset.mem_filter.mpr ⟨ht,yes⟩))).2
#print axioms rankLT
end Sites


section Actual








variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Br" => DependentOriginationEtaV158.Bracket
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




def observeLT (x : Obs) (s : indexRPT hc f x) :=
  (observeGroup186 hc f x.le s.1 s.2.val x.root).comp
    (joint199 hc f x.le x.root).subtype
#print axioms observeLT

def movesLT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root) : Prop :=
  transfersLT V (observeLT hc f x)
#print axioms movesLT

def scalarsLT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root) (r : indexRPT hc f x → ℕ) : Prop :=
  powersLT V (observeLT hc f x) r
#print axioms scalarsLT

def jointlyLT (x : Obs) : Prop := separatesLT (observeLT hc f x)
#print axioms jointlyLT

theorem faithfulLT (x : Obs) : jointlyLT hc f x := by
  unfold jointlyLT
  intro g hg
  apply inj208 hc f x.le x.root
  rw [map_one]
  funext a b
  exact hg ⟨a,b⟩
#print axioms faithfulLT

theorem actualLT (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    let V := differencesRC hc f x a b c d u v w
    movesLT hc f x V →
    (∀ t : hullRC V, viewBG V t = 1 → viewBG V (shiftRC V t) = 1) ∧
    (∃! R : (viewBG V).range →* (viewBG V).range,
      ∀ t, R (projectedBG V t) = projectedBG V (shiftRC V t)) := by
  intro V run
  exact ⟨kernelLT V (observeLT hc f x) (faithfulLT hc f x) run,descendLT V (observeLT hc f x) (faithfulLT hc f x) run⟩
#print axioms actualLT

theorem conflictLT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (run : movesLT hc f x V)
    (k : ℕ) (cap : budget212 (probesRGP hc f x V) k) :
    ¬ readyRGP hc f x V χ :=
  fun h => blockLT V (observeLT hc f x) (commH hc f x) (faithfulLT hc f x) run χ plane
    ((budgetRGP hc f x V χ plane k cap).mpr h)
#print axioms conflictLT

theorem coverLT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (r : indexRPT hc f x → ℕ) (hr : ∀ s, 1 < r s)
    (h : scalarsLT hc f x V r)
    (M : ℕ) (cap : ∀ s, r s ≤ M) :
    ∃ N : ℕ, 0 < N ∧ ∀ z : (viewBG V).range, seenRCV V (rootsBox V N N N) z :=
  boundedLT V (observeLT hc f x) (commH hc f x) (faithfulLT hc f x) r hr h M cap
#print axioms coverLT
theorem ruleLT (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    marksLT (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleLW hc f
  intro s lo hi x
  exact rankLT _ _ (sites s lo hi x)
#print axioms ruleLT

def binaryLT (x : Obs) : Prop :=
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∃ R : _ → _ → Prop, WellFounded R ∧ ∀ a,
      separateRC (CategoryTheory.Aut (F.toFunctor.obj a))
        KUOS.Architecture.C60PoleExchange.D5 ∨
      ∃ b c, R b a ∧ R c a ∧ ∃ (g : b ⟶ a) (h : c ⟶ a),
        ∀ (p : F.toFunctor.obj b ⟶ F.toFunctor.obj a)
          (q : F.toFunctor.obj c ⟶ F.toFunctor.obj a),
          ∃! u : F.toFunctor.obj a ⟶ F.toFunctor.obj a,
            F.toFunctor.map g ≫ u = p ∧ F.toFunctor.map h ≫ u = q
#print axioms binaryLT

theorem boundaryLT (x : Obs) (paths : binaryLT hc f x) :
    value209 hc f x = 1 := by
  unfold binaryLT at paths
  obtain ⟨R,wf,step⟩ := paths
  apply jointRE hc f x
  intro F U hu
  obtain ⟨a,ha,minimal⟩ := wf.has_min U hu
  refine ⟨a,ha,?_⟩
  intro z center incoming _
  rcases step a with seed|⟨b,c,lb,lc,g,h,univ⟩
  · exact singleRC seed z center
  have nb : b ∉ U := fun hb => minimal b hb lb
  have nc : c ∉ U := fun hc' => minimal c hc' lc
  apply Iso.ext
  exact (univ (F.toFunctor.map g) (F.toFunctor.map h)).unique
    ⟨incoming b nb g,incoming c nc h⟩ ⟨Category.comp_id _,Category.comp_id _⟩
#print axioms boundaryLT

theorem unboundedLT (x : Obs) (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (plane : ∀ a b : ZMod 11, ∃ t, readingsRC χ V t = (a,b,-(a+b)))
    (r : indexRPT hc f x → ℕ) (h : scalarsLT hc f x V r) (M : ℕ) :
    ∃ s, M < r s := by
  by_contra no
  exact noPlaneLT V (observeLT hc f x) (faithfulLT hc f x) r h M
    (fun s => le_of_not_gt (fun e => no ⟨s,e⟩)) χ plane
#print axioms unboundedLT

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeLocalTurn
