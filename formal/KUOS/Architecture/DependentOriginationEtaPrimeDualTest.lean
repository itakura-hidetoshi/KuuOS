import KUOS.Architecture.DependentOriginationEtaPrimeShiftLaw
import Mathlib.Tactic.Ring

/-! Internal dual certificates and local refinements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeDualTest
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

def testDT (ψ : charsR (viewBG v).range 11) : Prop :=
  let p := valuesRO v ψ
  p.1+p.2.1+p.2.2 = 0 ∧
    (χ.val v.2.1-χ.val v.2.2)*p.1+(χ.val v.2.2-χ.val v.1)*p.2.1+
      (χ.val v.1-χ.val v.2.1)*p.2.2 ≠ 0
#print axioms testDT

theorem centerDT (a b c k : ZMod 11) (ne : ¬ (a-b = 0 ∧ b-c = 0)) :
    let d := -(k*(a+b+c))
    let t := 1-3*k
    let x := b+d-t*a
    let y := c+d-t*b
    let z := a+d-t*c
    x+y+z = 0 ∧ (b-c)*x+(c-a)*y+(a-b)*z ≠ 0 := by
  dsimp only
  constructor
  · ring
  intro bad
  apply normAX a b c ne
  calc
    _ = (b-c)*(b+ -(k*(a+b+c))-(1-3*k)*a) +
      (c-a)*(c+ -(k*(a+b+c))-(1-3*k)*b) +
      (a-b)*(a+ -(k*(a+b+c))-(1-3*k)*c) := by ring
    _ = 0 := bad
#print axioms centerDT

theorem buildDT (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (k : ZMod 11) (ok : offsetOF χ v (-(k*(χ.val v.1+χ.val v.2.1+χ.val v.2.2)))) :
    ∃ ψ : charsR (viewBG v).range 11, testDT χ v ψ := by
  obtain ⟨ψ,h⟩ := ok
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  let d := -(k*(χ.val v.1+χ.val v.2.1+χ.val v.2.2))
  have a : ψ.val (projectedBG v A) = χ.val v.2.1+d := congrArg Prod.fst h
  have b : ψ.val (projectedBG v B) = χ.val v.2.2+d := congrArg (fun p => p.2.1) h
  have c : ψ.val (projectedBG v C) = χ.val v.1+d := congrArg (fun p => p.2.2) h
  let t := 1-3*k
  let τ := adjustPS ψ (restrictOF χ v) t
  have r : valuesRO v τ =
      (χ.val v.2.1+d-t*χ.val v.1,χ.val v.2.2+d-t*χ.val v.2.1,χ.val v.1+d-t*χ.val v.2.2) :=
    Prod.ext (congrArg (fun z => z-t*χ.val v.1) a)
      (Prod.ext (congrArg (fun z => z-t*χ.val v.2.1) b) (congrArg (fun z => z-t*χ.val v.2.2) c))
  refine ⟨τ,?_⟩
  unfold testDT
  rw [r]
  exact centerDT _ _ _ k ne
#print axioms buildDT

theorem blockDT (ψ : charsR (viewBG v).range 11) (h : testDT χ v ψ) (d : ZMod 11) :
    ¬ shiftSL χ v d := by
  rintro ⟨i,j,k,e,m,n,l⟩
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  have r : wordLW v i j k = 1 := Subtype.ext e
  have z : ψ.val (projectedBG v A ^ i * projectedBG v B ^ j * projectedBG v C ^ k) = 0 :=
    (congrArg ψ.val r).trans (zeroSV ψ)
  rw [ψ.property,ψ.property,intPD,intPD,intPD,m,n,l] at z
  let p := valuesRO v ψ
  apply h.2
  calc
    _ = (χ.val v.2.1-χ.val v.2.2+d)*p.1+(χ.val v.2.2-χ.val v.1+d)*p.2.1+
      (χ.val v.1-χ.val v.2.1+d)*p.2.2 - d*(p.1+p.2.1+p.2.2) := by unfold p; ring
    _ = 0 := by
      have s : p.1+p.2.1+p.2.2 = 0 := h.1
      rw [s,mul_zero,sub_zero]
      exact z
#print axioms blockDT

theorem dualDT (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0)) :
    (¬ targetPR χ v) ↔ ∃ ψ : charsR (viewBG v).range 11, testDT χ v ψ := by
  constructor
  · intro no
    obtain ⟨k,h⟩ := (witnessOF χ v).mp no
    exact buildDT χ v ne k h
  rintro ⟨ψ,h⟩ yes
  obtain ⟨d,_,e⟩ := (exactSL χ v ab ne).mp yes
  exact blockDT χ v ψ h d e
#print axioms dualDT

theorem rotateDT (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (ρ : (viewBG v).range →* (viewBG v).range)
    (rot : ∀ t : hullRC v, ρ (projectedBG v t) = projectedBG v (shiftRC v t)) :
    ∃ ψ : charsR (viewBG v).range 11, testDT χ v ψ := by
  let ψ : charsR (viewBG v).range 11 := ⟨fun a => χ.val (ρ a).val,by
    intro a b
    change χ.val (ρ (a*b)).val = χ.val (ρ a).val + χ.val (ρ b).val
    rw [map_mul]
    exact χ.property _ _⟩
  apply buildDT χ v ne 0
  rw [zero_mul,neg_zero]
  refine ⟨ψ,?_⟩
  have h (t : hullRC v) : readRO v ψ t = χ.val t.val.2.1 := by
    change χ.val (ρ (projectedBG v t)).val = _
    rw [rot]
    rfl
  unfold valuesRO
  dsimp only
  rw [h,h,h,add_zero,add_zero,add_zero]
  rfl
#print axioms rotateDT

theorem anyDT (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0)) :
    targetPR χ v ↔ ∃ d, shiftSL χ v d := by
  constructor
  · intro h
    obtain ⟨d,_,w⟩ := (exactSL χ v ab ne).mp h
    exact ⟨d,w⟩
  rintro ⟨d,w⟩
  by_contra no
  obtain ⟨ψ,h⟩ := (dualDT χ v ab ne).mp no
  exact blockDT χ v ψ h d w
#print axioms anyDT

theorem forceDT (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (s : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0) (d : ZMod 11)
    (w : shiftSL χ v d) : d = 0 := by
  obtain ⟨t,h,k⟩ := (exactSL χ v ab ne).mp ((anyDT χ v ab ne).mpr ⟨d,w⟩)
  exact (uniqueSL χ v χ s d t w k).trans (h.resolve_left s)
#print axioms forceDT
theorem pairDT (ab : ∀ a b : G, a*b=b*a)
    (i j k l m n : ℤ)
    (e : v.1^i*v.2.1^j*v.2.2^k = 1) (f : v.1^l*v.2.1^m*v.2.2^n = 1)
    (sep : costLW χ v i j k * weightLW l m n ≠ costLW χ v l m n * weightLW i j k) :
    liftAX χ v := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  let r := l+m+n
  let s := -(i+j+k)
  have step (a b c t : ℤ) (h : v.1^a*v.2.1^b*v.2.2^c = 1) :
      wordLW v (a*t) (b*t) (c*t) = 1 := by
    apply Subtype.ext
    change v.1^(a*t)*v.2.1^(b*t)*v.2.2^(c*t) = 1
    rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,h,one_zpow]
  have w : wordLW v (i*r+l*s) (j*r+m*s) (k*r+n*s) = 1 := by
    rw [addLW v ab,step i j k r e,step l m n s f,one_mul]
  apply normalizeAX χ v ab
  refine ⟨i*r+l*s,j*r+m*s,k*r+n*s,congrArg Subtype.val w,?_,?_⟩
  · unfold weightLW r s
    push_cast
    ring
  rintro ⟨p,q⟩
  have z : ((k*r+n*s : ℤ) : ZMod 11) = 0 := by
    have t : ((i*r+l*s : ℤ) : ZMod 11) + ((j*r+m*s : ℤ) : ZMod 11) +
        ((k*r+n*s : ℤ) : ZMod 11) = 0 := by
      unfold r s
      push_cast
      ring
    rwa [p,q,zero_add,zero_add] at t
  apply sep
  apply sub_eq_zero.mp
  calc
    _ = ((i*r+l*s : ℤ) : ZMod 11)*χ.val v.2.1 +
      ((j*r+m*s : ℤ) : ZMod 11)*χ.val v.2.2 +
      ((k*r+n*s : ℤ) : ZMod 11)*χ.val v.1 := by
        unfold costLW weightLW r s
        push_cast
        ring
    _ = 0 := by rw [p,q,z,zero_mul,zero_mul,zero_mul,add_zero,add_zero]
#print axioms pairDT
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def denseDT (x : L) : Prop :=
  (∀ S : Sieve x, (∀ (y : L) (g : y ⟶ x), ∃ (w : L) (p : w ⟶ y), S (p ≫ g)) → S ∈ T x) ∧
  ∀ (y : L) (_ : y ⟶ x), (⊥ : Sieve y) ∈ T y ∨
    ∃ (w : L) (_ : w ⟶ y), reachablePC T w
#print axioms denseDT

theorem localDT (x : L) (h : denseDT T x) : localRP T x := by
  let S : Sieve x := Sieve.generate (legsPC T x)
  let D : Sieve x := {
    arrows := fun {y} g => S.pullback g ∈ T y
    downward_closed := by
      intro y w g hg p
      apply T.superset_covering _ (T.pullback_stable p hg)
      intro t b hb
      change S (b ≫ p ≫ g)
      rw [← Category.assoc]
      exact hb }
  have cov : D ∈ T x := by
    apply h.1
    intro y g
    rcases h.2 y g with empty|⟨w,p,r⟩
    · exact ⟨y,𝟙 y,T.superset_covering bot_le empty⟩
    refine ⟨w,p,?_⟩
    have m : S (p ≫ g) := Sieve.le_generate _ _ _ r
    apply T.superset_covering _ (T.top_mem w)
    intro u a _
    exact S.downward_closed m a
  apply (exitRP T x).mp
  apply (boundaryPW5 T x).mp
  apply (sievePC T x).mpr
  exact @T.transitive' x D cov S (fun _ _ hg => hg)
#print axioms localDT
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

theorem ruleDT (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    let y := ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop
    denseDT (J (s+4)) y) : rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  exact localDT _ _ (sites s lo hi x)
#print axioms ruleDT

theorem recutDT (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    let L := markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z
    let M := markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w
    let N := markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w)
    ¬ (χ.val V.1-χ.val V.2.1 = 0 ∧ χ.val V.2.1-χ.val V.2.2 = 0) →
    ((¬ ∃ t, shiftSL χ (L,M,N) t) ↔ ∃ ψ : charsR (viewBG V).range 11, testDT χ V ψ) := by
  intro V A Z B L M N ne
  obtain ⟨r,s,t⟩ := cutsTD hc f x low a b c d u v w
  have e : V = (L,M,N) := Prod.ext r (Prod.ext s t)
  rw [← e,← anyDT χ V (commH hc f x) ne]
  exact dualDT χ V (commH hc f x) ne
#print axioms recutDT

open KUOS.Architecture.C60PolarDoubleCover

def cancelDT (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∀ U : Set _, U.Nonempty →
    ∃ a ∈ U, let G := CategoryTheory.Aut (F.toFunctor.obj a)
      separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
      (separateRC G Cover ∧ ∀ p q : F.toFunctor.obj a ⟶ F.toFunctor.obj a,
        (∀ b ∉ U, ∀ g : b ⟶ a, F.toFunctor.map g ≫ p = F.toFunctor.map g ≫ q) →
        (∀ b ∉ U, ∀ g : a ⟶ b, p ≫ F.toFunctor.map g = q ≫ F.toFunctor.map g) → p = q)
#print axioms cancelDT

theorem oddDT (x : Obs) (run : cancelDT hc f x) : oddSL hc f x := by
  intro U hu
  obtain ⟨a,ha,h⟩ := run U hu
  refine ⟨a,ha,?_⟩
  rcases h with d|⟨c,test⟩
  · exact Or.inl d
  refine Or.inr ⟨c,?_⟩
  intro z _ incoming outgoing
  have e : z.hom = 𝟙 _ := test _ _
    (fun b hb g => (incoming b hb g).trans (Category.comp_id _).symm)
    (fun b hb g => (outgoing b hb g).trans (Category.id_comp _).symm)
  refine ⟨0,?_⟩
  rw [Nat.mul_zero,Nat.zero_add,pow_one]
  exact Iso.ext e
#print axioms oddDT

theorem naturalDT (x : Obs) (run : cancelDT hc f x) : value209 hc f x = 1 :=
  naturalSL hc f x (oddDT hc f x run)
#print axioms naturalDT
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeDualTest
