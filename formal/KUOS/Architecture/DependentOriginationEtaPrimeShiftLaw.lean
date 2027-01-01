import KUOS.Architecture.DependentOriginationEtaPrimeAxis
import Mathlib.Tactic.Ring

/-! Shifted integral relations, projective census, dense refinements and odd stabilizers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeShiftLaw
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

-- Base 512, slopes 0..10 then vertical, nonflat first. Zero vectors overflow both blocks.
def censusSL (t013 t023 : ℕ) : ℕ :=
  let t012 : ℕ := 1
  let t123 := (t023 + t012 + 11 - t013) % 11
  if ((570 >>> t123) &&& 1) = 0 then 0 else
  sumEnds (fun t014 =>
    sumEnds (fun t024 =>
      let t124 := (t024 + t012 + 11 - t014) % 11
      if ((570 >>> t124) &&& 1) = 0 then 0 else
      sumEnds (fun t034 =>
        let t134 := (t034 + t013 + 11 - t014) % 11
        if ((570 >>> t134) &&& 1) = 0 then 0 else
        let t234 := (t034 + t023 + 11 - t024) % 11
        if ((570 >>> t234) &&& 1) = 0 then 0 else
        sumEnds (fun t015 =>
          sumEnds (fun t025 =>
            let t125 := (t025 + t012 + 11 - t015) % 11
            if ((570 >>> t125) &&& 1) = 0 then 0 else
            sumEnds (fun t035 =>
              let t135 := (t035 + t013 + 11 - t015) % 11
              if ((570 >>> t135) &&& 1) = 0 then 0 else
              let t235 := (t035 + t023 + 11 - t025) % 11
              if ((570 >>> t235) &&& 1) = 0 then 0 else
              sumEnds (fun t045 =>
                let t145 := (t045 + t014 + 11 - t015) % 11
                if ((570 >>> t145) &&& 1) = 0 then 0 else
                let t245 := (t045 + t024 + 11 - t025) % 11
                if ((570 >>> t245) &&& 1) = 0 then 0 else
                let t345 := (t045 + t034 + 11 - t035) % 11
                if ((570 >>> t345) &&& 1) = 0 then 0 else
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
                if (m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235 ||| m045 ||| m145 ||| m245 ||| m345) ≠ 570 then 0 else
                if (m123 ||| m124 ||| m134 ||| m234 ||| m125 ||| m135 ||| m235 ||| m145 ||| m245 ||| m345) = 570 then 0 else
                if (m023 ||| m024 ||| m034 ||| m234 ||| m025 ||| m035 ||| m235 ||| m045 ||| m245 ||| m345) = 570 then 0 else
                if (m013 ||| m014 ||| m034 ||| m134 ||| m015 ||| m035 ||| m135 ||| m045 ||| m145 ||| m345) = 570 then 0 else
                if (m012 ||| m014 ||| m024 ||| m124 ||| m015 ||| m025 ||| m125 ||| m045 ||| m145 ||| m245) = 570 then 0 else
                if (m012 ||| m013 ||| m023 ||| m123 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235) = 570 then 0 else
                if (m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234) = 570 then 0 else
                let a := (t012+11-t123)%11
                let b := (t234+11-t345)%11
                let c := (t045+11-t015)%11
                let x := (b+11-c)%11
                let y := (c+11-a)%11
                let idx := if x = 0 then (if y = 0 then 24 else 11) else (y*x^9)%11
                let slot := if (a+b+c)%11 = 0 then idx+12 else idx
                (1 : ℕ) <<< (9*slot))))))))
#print axioms censusSL

theorem histogramSL : sumEnds (fun a => sumEnds (censusSL a)) =
    26 * 512^0 +
    26 * 512^1 +
    22 * 512^2 +
    22 * 512^3 +
    22 * 512^4 +
    26 * 512^5 +
    22 * 512^6 +
    22 * 512^7 +
    22 * 512^8 +
    26 * 512^9 +
    26 * 512^10 +
    26 * 512^11 +
    0 * 512^12 +
    8 * 512^13 +
    2 * 512^14 +
    2 * 512^15 +
    2 * 512^16 +
    8 * 512^17 +
    2 * 512^18 +
    2 * 512^19 +
    2 * 512^20 +
    8 * 512^21 +
    0 * 512^22 +
    0 * 512^23 := by
  decide +kernel
#print axioms histogramSL

theorem indexSL : ∀ x y : ZMod 11, x ≠ 0 →
    x * (((y.val * x.val^9) % 11 : ℕ) : ZMod 11) = y := by
  decide +kernel
#print axioms indexSL

section Algebra
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def shiftSL (d : ZMod 11) : Prop :=
  ∃ i j k : ℤ, v.1^i * v.2.1^j * v.2.2^k = 1 ∧
    (i : ZMod 11) = χ.val v.2.1-χ.val v.2.2+d ∧
    (j : ZMod 11) = χ.val v.2.2-χ.val v.1+d ∧
    (k : ZMod 11) = χ.val v.1-χ.val v.2.1+d
#print axioms shiftSL

theorem centerSL (a b c i j k : ZMod 11) (u : i*a+j*b+k*c = 0)
    (q : i*b+j*c+k*a ≠ 0) (w : a+b+c = 0 ∨ i+j+k = 0) :
    ∃ t d : ZMod 11, (a+b+c = 0 ∨ d = 0) ∧
      i*t = b-c+d ∧ j*t = c-a+d ∧ k*t = a-b+d := by
  let m := 4*(i+j+k)
  have z : m*(a+b+c) = 0 := by
    rcases w with h|h
    · rw [h,mul_zero]
    · unfold m
      rw [h,mul_zero,zero_mul]
  have s : (i-m)+(j-m)+(k-m) = 0 := calc
    _ = (i+j+k)-(3*4)*(i+j+k) := by unfold m; ring
    _ = 0 := by rw [show (3 : ZMod 11)*4 = 1 by decide,one_mul,sub_self]
  have e : (i-m)*a+(j-m)*b+(k-m)*c = 0 := calc
    _ = i*a+j*b+k*c-m*(a+b+c) := by ring
    _ = 0 := by rw [u,z,sub_zero]
  have nz : ¬ (i-m = 0 ∧ j-m = 0) := by
    rintro ⟨r,p⟩
    rw [r,p,zero_add,zero_add] at s
    apply q
    rw [sub_eq_zero.mp r,sub_eq_zero.mp p,sub_eq_zero.mp s]
    exact (show m*b+m*c+m*a = m*(a+b+c) by ring).trans z
  obtain ⟨t,r,p,l⟩ := directionAX a b c _ _ _ nz s e
  rw [sub_mul] at r p l
  refine ⟨t,m*t,?_,sub_eq_iff_eq_add.mp r,sub_eq_iff_eq_add.mp p,sub_eq_iff_eq_add.mp l⟩
  rcases w with h|h
  · exact Or.inl h
  right
  unfold m
  rw [h,mul_zero,zero_mul]
#print axioms centerSL

theorem exactSL (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0)) :
    targetPR χ v ↔ ∃ d : ZMod 11,
      (χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0 ∨ d = 0) ∧ shiftSL χ v d := by
  rw [obstructionLW χ v ab]
  constructor
  · letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
    rintro ⟨i,j,k,e,q,w⟩
    obtain ⟨t,d,h,r,p,b⟩ := centerSL _ _ _ i j k (evaluateAX χ v i j k e) q w
    let l := (t.val : ℤ)
    have cast : (l : ZMod 11) = t := by unfold l; rw [Int.cast_natCast,ZMod.natCast_zmod_val]
    refine ⟨d,h,i*l,j*l,k*l,?_,by rw [Int.cast_mul,cast,r],
      by rw [Int.cast_mul,cast,p],by rw [Int.cast_mul,cast,b]⟩
    rw [zpow_mul,zpow_mul,zpow_mul,← mul_zpow,← mul_zpow,e,one_zpow]
  rintro ⟨d,h,i,j,k,e,r,p,b⟩
  refine ⟨i,j,k,e,?_,?_⟩
  · have z : d*(χ.val v.1+χ.val v.2.1+χ.val v.2.2) = 0 := by
      rcases h with m|m
      · rw [m,mul_zero]
      · rw [m,zero_mul]
    unfold costLW
    rw [r,p,b]
    intro bad
    apply normAX _ _ _ ne
    calc
      _ = (χ.val v.2.1-χ.val v.2.2+d)*χ.val v.2.1 +
        (χ.val v.2.2-χ.val v.1+d)*χ.val v.2.2 +
        (χ.val v.1-χ.val v.2.1+d)*χ.val v.1 -
        d*(χ.val v.1+χ.val v.2.1+χ.val v.2.2) := by ring
      _ = 0 := by rw [bad,z,sub_zero]
  rcases h with m|m
  · exact Or.inl m
  right
  unfold weightLW
  rw [r,p,b,m]
  ring
#print axioms exactSL

def detSL (ψ : charsR G 11) : ZMod 11 :=
  (χ.val v.2.1-χ.val v.2.2)*ψ.val v.1 + (χ.val v.2.2-χ.val v.1)*ψ.val v.2.1 +
    (χ.val v.1-χ.val v.2.1)*ψ.val v.2.2
#print axioms detSL

theorem testSL (ψ : charsR G 11) (d : ZMod 11) (h : shiftSL χ v d) :
    detSL χ v ψ + d*(ψ.val v.1+ψ.val v.2.1+ψ.val v.2.2) = 0 := by
  obtain ⟨i,j,k,e,r,p,b⟩ := h
  have z := evaluateAX ψ v i j k e
  rw [r,p,b] at z
  unfold detSL
  calc
    _ = (χ.val v.2.1-χ.val v.2.2+d)*ψ.val v.1 +
      (χ.val v.2.2-χ.val v.1+d)*ψ.val v.2.1 +
      (χ.val v.1-χ.val v.2.1+d)*ψ.val v.2.2 := by ring
    _ = 0 := z
#print axioms testSL

theorem uniqueSL (ψ : charsR G 11) (s : ψ.val v.1+ψ.val v.2.1+ψ.val v.2.2 ≠ 0)
    (d e : ZMod 11) (h : shiftSL χ v d) (k : shiftSL χ v e) : d = e := by
  have cancel : ∀ a b c : ZMod 11, c ≠ 0 → a*c = b*c → a = b := by decide +kernel
  exact cancel d e _ s (add_left_cancel ((testSL χ v ψ d h).trans (testSL χ v ψ e k).symm))
#print axioms uniqueSL

theorem excludeSL (ab : ∀ a b : G, a*b=b*a)
    (ne : ¬ (χ.val v.1-χ.val v.2.1 = 0 ∧ χ.val v.2.1-χ.val v.2.2 = 0))
    (ψ : charsR G 11) (s : ψ.val v.1+ψ.val v.2.1+ψ.val v.2.2 = 0)
    (sep : detSL χ v ψ ≠ 0) : ¬ targetPR χ v := by
  intro h
  obtain ⟨d,_,k⟩ := (exactSL χ v ab ne).mp h
  have z := testSL χ v ψ d k
  rw [s,mul_zero,add_zero] at z
  exact sep z
#print axioms excludeSL
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def refineSL (x : L) : Prop :=
  (∀ S : Sieve x, (∀ (y : L) (g : y ⟶ x), ∃ (w : L) (p : w ⟶ y), S (p ≫ g)) → S ∈ T x) ∧
  ∀ (y : L) (_ : y ⟶ x), ∃ (w : L) (_ : w ⟶ y), reachablePC T w
#print axioms refineSL

theorem denseSL (x : L) (h : refineSL T x) : localRP T x := by
  let S : Sieve x := {
    arrows := fun {w} g => ∃ (z : L) (a : w ⟶ z) (b : z ⟶ x), a ≫ b = g ∧ reachablePC T z
    downward_closed := by
      rintro w v g ⟨z,a,b,e,k⟩ c
      exact ⟨z,c ≫ a,b,by rw [Category.assoc,e],k⟩ }
  apply (sieveAX T x).mpr
  refine ⟨S,h.1 S ?_,fun _ _ k => k⟩
  intro y g
  obtain ⟨w,p,r⟩ := h.2 y g
  exact ⟨w,p,w,𝟙 w,p ≫ g,Category.id_comp _,r⟩
#print axioms denseSL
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

theorem ruleSL (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    let y := ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop
    refineSL (J (s+4)) y) : rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  exact denseSL _ _ (sites s lo hi x)
#print axioms ruleSL

theorem recutSL (x : Obs) (low : shorterPB hc f x.s x.t)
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
    (targetPR χ V ↔ ∃ t : ZMod 11,
      (χ.val V.1+χ.val V.2.1+χ.val V.2.2 = 0 ∨ t = 0) ∧ shiftSL χ (L,M,N) t) := by
  intro V A Z B L M N ne
  obtain ⟨r,s,t⟩ := cutsTD hc f x low a b c d u v w
  have e : V = (L,M,N) := Prod.ext r (Prod.ext s t)
  rw [← e]
  exact exactSL χ V (commH hc f x) ne
#print axioms recutSL

open KUOS.Architecture.C60PolarDoubleCover

def oddSL (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∀ U : Set _, U.Nonempty →
    ∃ a ∈ U, let G := CategoryTheory.Aut (F.toFunctor.obj a)
      separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
      (separateRC G Cover ∧ ∀ z : G, centralCT z →
        (∀ b ∉ U, ∀ g : b ⟶ a, F.toFunctor.map g ≫ z.hom = F.toFunctor.map g) →
        (∀ b ∉ U, ∀ g : a ⟶ b, z.hom ≫ F.toFunctor.map g = F.toFunctor.map g) →
        ∃ n : ℕ, z^(2*n+1) = 1)
#print axioms oddSL

theorem boundarySL (x : Obs) (run : oddSL hc f x) : boundaryOF hc f x := by
  intro U hu
  obtain ⟨a,ha,h⟩ := run U hu
  refine ⟨a,ha,?_⟩
  rcases h with d|⟨c,test⟩
  · exact Or.inl d
  refine Or.inr ⟨c,?_⟩
  intro z central sqr nz
  by_contra bad
  obtain ⟨n,e⟩ := test z central
    (fun b hb g => Classical.byContradiction fun no => bad (Or.inl ⟨b,hb,g,no⟩))
    (fun b hb g => Classical.byContradiction fun no => bad (Or.inr ⟨b,hb,g,no⟩))
  rw [pow_succ,pow_mul,sqr,one_pow,one_mul] at e
  exact nz e
#print axioms boundarySL

theorem naturalSL (x : Obs) (run : oddSL hc f x) : value209 hc f x = 1 :=
  naturalAX hc f x (supportTestAX hc f x (boundarySL hc f x run))
#print axioms naturalSL
end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeShiftLaw
