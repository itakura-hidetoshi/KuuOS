import KUOS.Architecture.DependentOriginationEtaPrimeDiagonalRead
import Mathlib.Tactic.Ring

/-! Finite relation evaluation and joint propagation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeRelationEval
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
set_option maxHeartbeats 64000000

open KUOS.Architecture.DependentOriginationEtaV196 (retract196 point196)
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
open KUOS.Architecture.DependentOriginationEtaV195

open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)

open KUOS.Architecture.DependentOriginationEtaV196 (rigid196)


section Algebra
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)







def computeRE (a b c i Q : ZMod 11) : Option (ZMod 11) :=
  if Q = 0 then none else some (i * (((b-c)*b+(c-a)*c+(a-b)*a)*Q^9) - (b-c))
#print axioms computeRE

def readRE (Q W q w : ZMod 11) : Option (ZMod 11) :=
  if Q = 0 then none else some (w - W*Q^9*q)
#print axioms readRE

theorem inverseRE : ∀ Q : ZMod 11, Q ≠ 0 → Q*Q^9 = 1 := by decide +kernel
#print axioms inverseRE

theorem formulaRE (a b c i j k t d : ZMod 11) (flat : a+b+c = 0)
    (nz : i*b+j*c+k*a ≠ 0)
    (r : i*t = b-c+d) (s : j*t = c-a+d) (u : k*t = a-b+d) :
    computeRE a b c i (i*b+j*c+k*a) = some d := by
  have h : t*(i*b+j*c+k*a) = (b-c)*b+(c-a)*c+(a-b)*a := by
    calc
      _ = (i*t)*b+(j*t)*c+(k*t)*a := by ring
      _ = (b-c)*b+(c-a)*c+(a-b)*a+d*(a+b+c) := by rw [r,s,u]; ring
      _ = _ := by rw [flat,mul_zero,add_zero]
  unfold computeRE
  rw [if_neg nz,← h,mul_assoc t,inverseRE _ nz,mul_one,r,add_comm (b-c),add_sub_cancel_right]
#print axioms formulaRE

theorem computeSpecRE (ab : ∀ a b : G, a*b=b*a)
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0)
    (i j k : ℤ) (e : v.1^i*v.2.1^j*v.2.2^k = 1) (nz : costLW χ v i j k ≠ 0) :
    ∃ d, computeRE (χ.val v.1) (χ.val v.2.1) (χ.val v.2.2) i (costLW χ v i j k) =
      some d ∧ shiftSL χ v d := by
  obtain ⟨t,d,_,r,s,u⟩ := centerSL _ _ _ i j k (evaluateAX χ v i j k e) nz (Or.inl flat)
  let l : ℤ := t.val
  have cast : (l : ZMod 11) = t := by unfold l; rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  refine ⟨d,formulaRE _ _ _ _ _ _ _ _ flat nz r s u,i*l,j*l,k*l,?_,
    by rw [Int.cast_mul,cast,r],by rw [Int.cast_mul,cast,s],by rw [Int.cast_mul,cast,u]⟩
  rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,e,one_zpow]
#print axioms computeSpecRE

theorem readSpecRE (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0)
    (no : ¬ ∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ))
    (i j k : ℤ) (e : v.1^i*v.2.1^j*v.2.2^k = 1) (nz : costLW χ v i j k ≠ 0) :
    ∃ ψ : charsR (viewBG v).range 11, ψ.val (wordLW v 1 1 1) = 3 ∧
      ∀ l m n : ℤ, readRE (costLW χ v i j k) (weightLW i j k)
        (costLW χ v l m n) (weightLW l m n) = some (ψ.val (wordLW v l m n)) := by
  obtain ⟨t,h⟩ := slopeDR χ v ab (by
    intro l m n g q
    by_contra bad
    exact no ((rootDR χ v ab ne flat).mpr ⟨l,m,n,g,q,bad⟩))
  have slope : t = -(weightLW i j k * (costLW χ v i j k)^9) := by
    have z := h i j k e
    calc
      _ = t*(costLW χ v i j k*(costLW χ v i j k)^9) := by rw [inverseRE _ nz,mul_one]
      _ = (t*costLW χ v i j k+weightLW i j k)*(costLW χ v i j k)^9 -
        weightLW i j k*(costLW χ v i j k)^9 := by ring
      _ = _ := by rw [z,zero_mul,zero_sub]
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
  refine ⟨ψ,?_,?_⟩
  · have z : ψ.val (wordLW v 1 1 1) =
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
  intro l m' n
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  have a : ψ.val (projectedBG v A) = t*χ.val v.2.1+1 := congrArg Prod.fst m
  have b : ψ.val (projectedBG v B) = t*χ.val v.2.2+1 := congrArg (fun p => p.2.1) m
  have c : ψ.val (projectedBG v C) = t*χ.val v.1+1 := congrArg (fun p => p.2.2) m
  unfold readRE
  rw [if_neg nz]
  congr 1
  change _ = ψ.val (projectedBG v A ^ l * projectedBG v B ^ m' * projectedBG v C ^ n)
  rw [ψ.property,ψ.property,intPD,intPD,intPD,a,b,c,slope]
  unfold costLW weightLW
  ring
#print axioms readSpecRE

theorem pairRootRE (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (flat : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0)
    (i j k l m n : ℤ) (e : v.1^i*v.2.1^j*v.2.2^k = 1)
    (g : v.1^l*v.2.1^m*v.2.2^n = 1)
    (sep : costLW χ v i j k * weightLW l m n ≠ costLW χ v l m n * weightLW i j k) :
    ∃ z : (viewBG v).range, wordLW v 1 1 1 = z^(11 : ℕ) := by
  by_contra no
  obtain ⟨t,h⟩ := slopeDR χ v ab (by
    intro a b c r q
    by_contra bad
    exact no ((rootDR χ v ab ne flat).mpr ⟨a,b,c,r,q,bad⟩))
  apply sep
  apply sub_eq_zero.mp
  calc
    _ = costLW χ v i j k * (t*costLW χ v l m n + weightLW l m n) -
      costLW χ v l m n * (t*costLW χ v i j k + weightLW i j k) := by ring
    _ = 0 := by rw [h i j k e,h l m n g]; ring
#print axioms pairRootRE
end Algebra

theorem finiteRankRE {B : Type*} [Fintype B] (R : B → B → Prop)
    (acyclic : ∀ a b, R a b → ¬ Relation.ReflTransGen R b a) :
    ∃ rank : B → ℕ, ∀ a b, R a b → rank a < rank b := by
  classical
  let below := fun b => Finset.univ.filter (fun a => Relation.ReflTransGen R a b)
  refine ⟨fun b => (below b).card,?_⟩
  intro a b e
  apply Finset.card_lt_card
  constructor
  · intro z hz
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,(Finset.mem_filter.mp hz).2.tail e⟩
  intro sub
  have hb : b ∈ below b := Finset.mem_filter.mpr ⟨Finset.mem_univ _,.refl⟩
  exact acyclic a b e (Finset.mem_filter.mp (sub hb)).2
#print axioms finiteRankRE

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem localRE (x : L) (S : ∀ y, Sieve y) (cov : ∀ y, S y ∈ T y)
    {B : Type*} [Fintype B] (label : L → B) (R : B → B → Prop)
    (acyclic : ∀ a b, R a b → ¬ Relation.ReflTransGen R b a)
    (step : ∀ y w (g : w ⟶ y), S y g → ¬ reachablePC T y →
      (∀ z (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g → ¬ reachablePC T z) →
      R (label w) (label y)) : localRP T x := by
  obtain ⟨r,h⟩ := finiteRankRE R acyclic
  exact rankDR T x S cov (fun y => r (label y))
    (fun y w g hg ny miss => h _ _ (step y w g hg ny miss))
#print axioms localRE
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




theorem cutRE (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    χ.val V.1+χ.val V.2.1+χ.val V.2.2 = 0 →
    ∀ r s t : ℤ, V.1^r*V.2.1^s*V.2.2^t = 1 → costLW χ V r s t ≠ 0 →
    ∃ d, computeRE (χ.val V.1) (χ.val V.2.1) (χ.val V.2.2) r (costLW χ V r s t) =
      some d ∧ shiftSL χ V d ∧ targetPR χ V := by
  intro V ne flat r s t e nz
  obtain ⟨d,h,g⟩ := computeSpecRE χ V (commH hc f x) flat r s t e nz
  exact ⟨d,h,g,(anyDT χ V (commH hc f x) ne).mpr ⟨d,g⟩⟩
#print axioms cutRE

theorem jointRE (x : Obs) (run :
    let F := Face x.le x.extensionObj x.pointObj x.root
    ∀ U : Set _, U.Nonempty → ∃ a ∈ U, ∀ z : CategoryTheory.Aut (F.toFunctor.obj a),
      centralCT z →
      (∀ b ∉ U, ∀ g : b ⟶ a, F.toFunctor.map g ≫ z.hom = F.toFunctor.map g) →
      (∀ b ∉ U, ∀ g : a ⟶ b, z.hom ≫ F.toFunctor.map g = F.toFunctor.map g) → z = 1) :
    value209 hc f x = 1 := by
  classical
  let F := Face x.le x.extensionObj x.pointObj x.root
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  let U := {a | evalCU F a z ≠ 1}
  have empty : ¬ U.Nonempty := by
    intro hu
    obtain ⟨a,ha,test⟩ := run U hu
    apply ha
    apply test _ (pointTD hc f x z a)
    · intro b hb g
      have e : w.app b = 𝟙 _ :=
        congrArg Iso.hom (show evalCU F b z = 1 from Classical.byContradiction hb)
      exact (w.naturality g).trans ((congrArg (fun t => t ≫ F.toFunctor.map g) e).trans
        (Category.id_comp _))
    intro b hb g
    have e : w.app b = 𝟙 _ :=
      congrArg Iso.hom (show evalCU F b z = 1 from Classical.byContradiction hb)
    exact (w.naturality g).symm.trans ((congrArg (fun t => F.toFunctor.map g ≫ t) e).trans
      (Category.comp_id _))
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  have e : evalCU F a z = 1 := by
    by_contra bad
    exact empty ⟨a,bad⟩
  exact congrArg Iso.hom e
#print axioms jointRE
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeRelationEval
