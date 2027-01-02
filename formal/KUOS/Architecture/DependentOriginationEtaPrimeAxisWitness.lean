import KUOS.Architecture.DependentOriginationEtaPrimeBasisCut

/-! A single test for the second reading, and the obstruction after rotation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeAxisWitness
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

variable (χ ψ : charsR G 11)

def witnessAW : hullRC v :=
  (shiftRC v (startRC v))^(χ.val v.1).val / (startRC v)^(χ.val v.2.1).val
#print axioms witnessAW

theorem readAW :
    ψ.val (viewBG v (witnessAW v χ)) = detBC v χ ψ := by
  change ψ.val (v.2.1^(χ.val v.1).val / v.1^(χ.val v.2.1).val) = _
  rw [diffSV,powerSV,powerSV,ZMod.natCast_zmod_val,ZMod.natCast_zmod_val]
  rfl
#print axioms readAW

theorem turnAW (flat : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0)
    (live : ¬ (χ.val v.1 = 0 ∧ χ.val v.2.1 = 0)) :
    viewBG v (shiftRC v (witnessAW v χ)) ≠ 1 := by
  intro h
  have e := congrArg χ.val h
  change χ.val (v.2.2^(χ.val v.1).val / v.2.1^(χ.val v.2.1).val) = χ.val 1 at e
  rw [diffSV,powerSV,powerSV,ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,zeroSV] at e
  have c : χ.val v.2.2 = -(χ.val v.1 + χ.val v.2.1) :=
    add_left_cancel (flat.trans (add_neg_cancel _).symm)
  rw [c] at e
  have norm : ∀ a b : ZMod 11, a * (-(a+b)) - b*b = 0 → a = 0 ∧ b = 0 := by
    decide +kernel
  exact live (norm _ _ e)
#print axioms turnAW

theorem obstructAW (flat : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0)
    (live : ¬ (χ.val v.1 = 0 ∧ χ.val v.2.1 = 0))
    (hit : viewBG v (witnessAW v χ) = 1) : ¬ Function.Injective (viewBG v) := by
  intro inj
  exact turnAW v χ flat live ((testBG v).mpr inj _ hit)
#print axioms obstructAW

variable (F : Set (charsR G 11))

def separateAW : Prop :=
  ∀ t : hullRC v, (∀ β ∈ F, β.val (viewBG v t) = 0) → viewBG v t = 1
#print axioms separateAW

theorem secondAW (sep : separateAW v F) :
    (∃ β ∈ F, detBC v χ β ≠ 0) ↔ viewBG v (witnessAW v χ) ≠ 1 := by
  constructor
  · rintro ⟨β,_,nz⟩ h
    exact nz ((readAW v χ β).symm.trans ((congrArg β.val h).trans (zeroSV β)))
  intro h
  by_contra miss
  apply h
  apply sep
  intro β hb
  rw [readAW]
  exact Classical.byContradiction fun ne => miss ⟨β,hb,ne⟩
#print axioms secondAW

theorem productAW (sep : separateAW v F)
    (flat : ∀ β ∈ F, β.val v.1 + β.val v.2.1 + β.val v.2.2 = 0) :
    v.1^(11 : ℕ) = 1 ∧ v.2.1^(11 : ℕ) = 1 ∧ v.1*v.2.1*v.2.2 = 1 := by
  let a := startRC v
  let b := shiftRC v a
  have exp : ∀ t : hullRC v, viewBG v t ^ (11 : ℕ) = 1 := by
    intro t
    rw [← map_pow]
    apply sep
    intro β _
    rw [map_pow,powerSV,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul]
  refine ⟨exp a,exp b,?_⟩
  apply sep (a*b*shiftRC v b)
  intro β hb
  change β.val (v.1*v.2.1*v.2.2) = 0
  rw [β.property,β.property]
  exact flat β hb
#print axioms productAW

theorem exactAW (ab : ∀ a b : G, a*b=b*a) (sep : separateAW v F)
    (flat : ∀ β ∈ F, β.val v.1 + β.val v.2.1 + β.val v.2.2 = 0)
    (mem : χ ∈ F) (live : ¬ (χ.val v.1 = 0 ∧ χ.val v.2.1 = 0)) :
    (∃! R : (viewBG v).range →* (viewBG v).range,
      ∀ t, R (projectedBG v t) = projectedBG v (shiftRC v t)) ↔
    viewBG v (witnessAW v χ) ≠ 1 := by
  constructor
  · intro h e
    exact obstructAW v χ (flat χ mem) live e ((exactBG v).mp h)
  intro h
  obtain ⟨β,_,nz⟩ := (secondAW v χ F sep).mpr h
  obtain ⟨x,y,z⟩ := productAW v F sep flat
  exact (descendBC v χ β ab nz x y z).2
#print axioms exactAW

theorem marksAW (ab : ∀ a b : G, a*b=b*a) (p q d e h i : G)
    (eq : v = (p/q,d/e,h/i)) (sep : separateAW v F)
    (flat : ∀ β ∈ F, β.val v.1 + β.val v.2.1 + β.val v.2.2 = 0) :
    p^(11 : ℕ) = q^11 ∧ d^(11 : ℕ) = e^11 ∧ p*d*h = q*e*i := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  obtain ⟨x,y,z⟩ := productAW v F sep flat
  subst v
  change (p/q)^(11 : ℕ) = 1 at x
  change (d/e)^(11 : ℕ) = 1 at y
  change (p/q)*(d/e)*(h/i) = 1 at z
  rw [div_pow,div_eq_one] at x y
  rw [div_mul_div_comm,div_mul_div_comm,div_eq_one] at z
  exact ⟨x,y,z⟩
#print axioms marksAW
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def coneAW (y : L) : Set L := {z | ¬ reachablePC T z ∧ Nonempty (z ⟶ y)}
#print axioms coneAW

theorem wfAW (fin : ∀ y, (coneAW T y).Finite) : WellFounded (downBC T) := by
  classical
  let r := fun y => (fin y).toFinset.card
  have lt : ∀ a b, downBC T a b → r a < r b := by
    rintro a b ⟨_,bad,⟨g⟩,no⟩
    apply Finset.card_lt_card
    constructor
    · intro z hz
      obtain ⟨h,⟨f⟩⟩ := (fin a).mem_toFinset.mp hz
      exact (fin b).mem_toFinset.mpr ⟨h,⟨f ≫ g⟩⟩
    intro sub
    have hb := sub ((fin b).mem_toFinset.mpr (show b ∈ coneAW T b from ⟨bad,⟨𝟙 b⟩⟩))
    exact no ((fin a).mem_toFinset.mp hb).2
  exact Subrelation.wf (fun {a b} h => lt a b h) (measure r).wf
#print axioms wfAW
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




theorem cutsAW (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (F : Set (charsR (Joint hc f x.le x.root) 11)) :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let P := markSX hc f x a b (.fork c d) Z
    let Q := markSX hc f x a (.fork b c) d Z
    let D := markSX hc f x A d (.fork u v) w
    let E := markSX hc f x A (.fork d u) v w
    let H := markSX hc f x (.fork a b) B v w
    let I := markSX hc f x a b B (.fork v w)
    separateAW V F →
    (∀ β ∈ F, β.val V.1 + β.val V.2.1 + β.val V.2.2 = 0) →
    P^(11 : ℕ) = Q^11 ∧ D^(11 : ℕ) = E^11 ∧ P*D*H = Q*E*I := by
  intro V A Z B P Q D E H I sep flat
  obtain ⟨p₁,p₂,p₃⟩ := cutsTD hc f x low a b c d u v w
  have eq : V = (P/Q,D/E,H/I) := Prod.ext p₁ (Prod.ext p₂ p₃)
  exact marksAW V F (commH hc f x) P Q D E H I eq sep flat
#print axioms cutsAW

theorem boundaryAW (x : Obs) (paths :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∃ R : _ → _ → Prop, WellFounded R ∧ ∀ a,
      separateRC (CategoryTheory.Aut (F.toFunctor.obj a))
        KUOS.Architecture.C60PoleExchange.D5 ∨
      ∃ b, R b a ∧ ((∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨
        (∃ g : a ⟶ b, Mono (F.toFunctor.map g)))) :
    value209 hc f x = 1 := by
  obtain ⟨R,wf,step⟩ := paths
  apply jointRE hc f x
  intro F U hu
  obtain ⟨a,ha,minimal⟩ := wf.has_min U hu
  refine ⟨a,ha,?_⟩
  intro z center incoming outgoing
  rcases step a with s|⟨b,lt,edge⟩
  · exact singleRC s z center
  have nb : b ∉ U := fun hb => minimal b hb lt
  apply Iso.ext
  rcases edge with ⟨g,hg⟩|⟨g,hg⟩
  · exact (cancel_epi (F.toFunctor.map g)).mp ((incoming b nb g).trans (Category.comp_id _).symm)
  exact (cancel_mono (F.toFunctor.map g)).mp ((outgoing b nb g).trans (Category.id_comp _).symm)
#print axioms boundaryAW

theorem ruleAW (sites : ∀ s, i ≤ s → s+4 ≤ j →
    let T := J (s+4)
    (∀ y, (coneAW T y).Finite) ∧ ∀ y, ¬ reachablePC T y → ∃ S : Sieve y, S ∈ T y ∧
      ∀ w (g : w ⟶ y), S g → Nonempty (y ⟶ w) →
        ∃ z, ∃ a : w ⟶ z, ∃ b : z ⟶ y, a ≫ b = g ∧ reachablePC T z) :
    rulePB hc f i j := by
  apply ruleBC hc f
  intro s lo hi
  exact ⟨wfAW _ (sites s lo hi).1,(sites s lo hi).2⟩
#print axioms ruleAW
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeAxisWitness
