import KUOS.Architecture.DependentOriginationEtaPrimeOffsetLine
import Mathlib.Tactic.Ring

/-! Diagonal certificates and internal normalized readers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeDiagonalRead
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
set_option maxHeartbeats 64000000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195

open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)

open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)


section Algebra
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)






theorem rootDR (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0) :
    (∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ)) ↔
    ∃ i j k : ℤ, v.1^i*v.2.1^j*v.2.2^k = 1 ∧ costLW χ v i j k = 0 ∧
      weightLW i j k ≠ 0 := by
  rw [← liftRG v ab]
  constructor
  · rintro ⟨i,j,k,e,r,s,t⟩
    refine ⟨i,j,k,e,?_,?_⟩
    · unfold costLW
      rw [r,s,t,Int.cast_one,one_mul,one_mul,one_mul]
      exact (show χ.val v.2.1+χ.val v.2.2+χ.val v.1 =
        χ.val v.1+χ.val v.2.1+χ.val v.2.2 by ring).trans flat
    unfold weightLW
    rw [r,s,t]
    decide
  rintro ⟨i,j,k,e,q,w⟩
  have p := evaluateAX χ v i j k e
  unfold costLW at q
  have third : (i : ZMod 11)*χ.val v.2.2+j*χ.val v.1+k*χ.val v.2.1 = 0 := by
    calc
      _ = ((i : ZMod 11)+j+k)*(χ.val v.1+χ.val v.2.1+χ.val v.2.2) -
        ((i : ZMod 11)*χ.val v.1+j*χ.val v.2.1+k*χ.val v.2.2) -
        ((i : ZMod 11)*χ.val v.2.1+j*χ.val v.2.2+k*χ.val v.1) := by ring
      _ = 0 := by rw [flat,p,q]; ring
  obtain ⟨r,s,_⟩ := kernelPD _ _ _ _ _ _ ne p q third
  have nz : (k : ZMod 11) ≠ 0 := by
    intro z
    apply w
    unfold weightLW
    rw [r,s,z,zero_add,zero_add]
  obtain ⟨b,h⟩ := solvePS _ nz
  let l : ℤ := b.val
  have cast : (l : ZMod 11) = b := by unfold l; rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  refine ⟨i*l,j*l,k*l,?_,?_,?_,?_⟩
  · rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,e,one_zpow]
  · rw [Int.cast_mul,r,cast,mul_comm,h,Int.cast_one]
  · rw [Int.cast_mul,s,cast,mul_comm,h,Int.cast_one]
  rw [Int.cast_mul,cast,mul_comm,h,Int.cast_one]
#print axioms rootDR

theorem slopeDR (ab : ∀ a b : G, a*b=b*a)
    (run : ∀ i j k : ℤ, v.1^i*v.2.1^j*v.2.2^k = 1 →
      costLW χ v i j k = 0 → weightLW i j k = 0) :
    ∃ t : ZMod 11, ∀ i j k : ℤ, v.1^i*v.2.1^j*v.2.2^k = 1 →
      t*costLW χ v i j k + weightLW i j k = 0 := by
  by_cases all : ∀ i j k : ℤ, v.1^i*v.2.1^j*v.2.2^k = 1 → costLW χ v i j k = 0
  · exact ⟨0,fun i j k e => by rw [zero_mul,zero_add,run i j k e (all i j k e)]⟩
  push Not at all
  obtain ⟨a,b,c,h,nz⟩ := all
  obtain ⟨r,hr⟩ := solvePS _ nz
  refine ⟨-(r*weightLW a b c),?_⟩
  intro i j k e
  let l : ℤ := (-(r*costLW χ v i j k)).val
  have cast : (l : ZMod 11) = -(r*costLW χ v i j k) := by
    unfold l
    rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  have u : wordLW v (a*l) (b*l) (c*l) = 1 := by
    apply Subtype.ext
    rw [realLW,zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,h,one_zpow]
    rfl
  have g : wordLW v (i+a*l) (j+b*l) (k+c*l) = 1 := by
    rw [addLW v ab,u,mul_one]
    exact Subtype.ext e
  have q : costLW χ v (i+a*l) (j+b*l) (k+c*l) = 0 := by
    calc
      _ = costLW χ v i j k - costLW χ v i j k*(r*costLW χ v a b c) := by
        unfold costLW
        push_cast
        rw [cast]
        unfold costLW
        ring
      _ = 0 := by rw [hr,mul_one,sub_self]
  have m := run _ _ _ (congrArg Subtype.val g) q
  calc
    _ = weightLW (i+a*l) (j+b*l) (k+c*l) := by
      unfold weightLW
      push_cast
      rw [cast]
      ring
    _ = 0 := m
#print axioms slopeDR

theorem readerDR (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0)
    (no : ¬ ∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ)) :
    ∃ ψ : charsR (viewBG v).range 11, ψ.val (wordLW v 1 1 1) = 3 := by
  obtain ⟨t,h⟩ := slopeDR χ v ab (by
    intro i j k e q
    by_contra n
    exact no ((rootDR χ v ab ne flat).mpr ⟨i,j,k,e,q,n⟩))
  let α : charsR G 11 := ⟨fun x => t*χ.val x,by
    intro x y
    change t*χ.val (x*y) = t*χ.val x+t*χ.val y
    rw [χ.property,mul_add]⟩
  have law : lawLW α v 1 := by
    intro i j k e
    rw [mul_one]
    have eq : costLW α v i j k = t*costLW χ v i j k := by
      unfold costLW
      dsimp [α]
      ring
    rw [eq,h i j k e]
  obtain ⟨ψ,m⟩ := constructLW α v ab 1 law
  refine ⟨ψ,?_⟩
  have z : ψ.val (wordLW v 1 1 1) =
      (valuesRO v ψ).1 + (valuesRO v ψ).2.1 + (valuesRO v ψ).2.2 := by
    unfold wordLW
    dsimp only
    rw [zpow_one,zpow_one,zpow_one,ψ.property,ψ.property]
    rfl
  rw [z,m]
  dsimp [α]
  calc
    _ = t*(χ.val v.1+χ.val v.2.1+χ.val v.2.2)+3 := by ring
    _ = 3 := by rw [flat,mul_zero,zero_add]
#print axioms readerDR

theorem selectDR (ab : ∀ a b : G, a*b=b*a)
    (ψ : charsR (viewBG v).range 11) (h : ψ.val (wordLW v 1 1 1) = 3)
    (d : ZMod 11) (hd : shiftSL χ v d) :
    let p : ℤ := (χ.val v.2.1-χ.val v.2.2).val
    let q : ℤ := (χ.val v.2.1-χ.val v.1).val
    d = -4 * ψ.val (wordLW v p (q-p) (-q)) := by
  intro p q
  obtain ⟨w,e⟩ := (lineOL χ v ab d).mp hd
  have t := congrArg ψ.val e
  rw [ψ.property,powerSV,powerSV,ZMod.natCast_zmod_val,h,
    show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul] at t
  have solve : ∀ x y : ZMod 11, x+y*3 = 0 → y = -4*x := by decide +kernel
  exact solve _ _ t
#print axioms selectDR

theorem singleDR (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0)
    (no : ¬ ∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ)) :
    let p : ℤ := (χ.val v.2.1-χ.val v.2.2).val
    let q : ℤ := (χ.val v.2.1-χ.val v.1).val
    ∃ ψ : charsR (viewBG v).range 11, ψ.val (wordLW v 1 1 1) = 3 ∧
      (targetPR χ v ↔ shiftSL χ v (-4 * ψ.val (wordLW v p (q-p) (-q)))) := by
  intro p q
  obtain ⟨ψ,h⟩ := readerDR χ v ab ne flat no
  refine ⟨ψ,h,?_⟩
  rw [anyDT χ v ab ne]
  constructor
  · rintro ⟨d,e⟩
    have r : d = -4 * ψ.val (wordLW v p (q-p) (-q)) := selectDR χ v ab ψ h d e
    rwa [r] at e
  exact fun e => ⟨_,e⟩
#print axioms singleDR

theorem allDR (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (root : ∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ)) :
    targetPR χ v ↔ shiftSL χ v 0 := by
  rw [anyDT χ v ab ne]
  constructor
  · rintro ⟨d,e⟩
    have comm (x y : (viewBG v).range) : x*y = y*x := Subtype.ext (ab x.val y.val)
    exact (lineOL χ v ab 0).mpr (moveOL comm _ _ d 0 ((lineOL χ v ab d).mp e) root)
  exact fun e => ⟨0,e⟩
#print axioms allDR
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem rankDR (x : L) (S : ∀ y, Sieve y) (cov : ∀ y, S y ∈ T y)
    (rank : L → ℕ)
    (drop : ∀ y w (g : w ⟶ y), S y g → ¬ reachablePC T y →
      (∀ z (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g → ¬ reachablePC T z) →
      rank w < rank y) : localRP T x := by
  classical
  by_contra bad
  obtain ⟨f,_,h⟩ := (persistOL T x).mp bad S cov
  have ex : ∃ m : ℕ, ∃ n : ℕ, rank (f n) = m := ⟨_,0,rfl⟩
  obtain ⟨n,e⟩ := Nat.find_spec ex
  obtain ⟨g,hg,k⟩ := (h n).2
  have l := drop _ _ g hg (h n).1 k
  rw [e] at l
  exact Nat.find_min ex l ⟨n+1,rfl⟩
#print axioms rankDR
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




theorem cutDR (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    χ.val V.1+χ.val V.2.1+χ.val V.2.2 = 0 →
    ((∃ z : (viewBG V).range, wordLW V 1 1 1 = z^(11 : ℕ)) ↔
      ∃ r s t : ℤ, V.1^r*V.2.1^s*V.2.2^t = 1 ∧ costLW χ V r s t = 0 ∧
        weightLW r s t ≠ 0) := by
  intro V ne flat
  exact rootDR χ V (commH hc f x) ne flat
#print axioms cutDR

theorem directDR (x : Obs) (run :
    let F := Face x.le x.extensionObj x.pointObj x.root
    let R := fun b a =>
      ((∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨ (∃ g : a ⟶ b, Mono (F.toFunctor.map g)))
    ∀ a, ∃ b, (∀ z : CategoryTheory.Aut (F.toFunctor.obj b), centralCT z → z = 1) ∧ Relation.ReflTransGen R b a) :
    value209 hc f x = 1 := by
  let F := Face x.le x.extensionObj x.pointObj x.root
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  change w.app a = 𝟙 _
  obtain ⟨b,seed,path⟩ := run a
  induction path with
  | refl => exact congrArg Iso.hom (seed _ (pointTD hc f x z b))
  | @tail c d _ edge ih =>
    rcases edge with ⟨g,ep⟩|⟨g,mo⟩
    · apply (cancel_epi (F.toFunctor.map g)).mp
      rw [w.naturality g,ih,Category.id_comp,Category.comp_id]
    · apply (cancel_mono (F.toFunctor.map g)).mp
      rw [← w.naturality g,ih,Category.id_comp,Category.comp_id]
#print axioms directDR

theorem ruleDR (run : ∀ x : Obs,
    let F := Face x.le x.extensionObj x.pointObj x.root
    let R := fun b a =>
      ((∃ g : b ⟶ a, Epi (F.toFunctor.map g)) ∨ (∃ g : a ⟶ b, Mono (F.toFunctor.map g)))
    ∀ a, ∃ b, (∀ z : CategoryTheory.Aut (F.toFunctor.obj b), centralCT z → z = 1) ∧ Relation.ReflTransGen R b a) :
    rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  exact fun x => directDR hc f x (run x)
#print axioms ruleDR
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeDiagonalRead
