import KUOS.Architecture.DependentOriginationEtaPrimeCut

/-! Three differences, automatic covering families and central point obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeTriad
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

section Cuts
def equalTD (a b c d e f : ℕ) : Bool :=
  decide ((a : ZMod 11) - b = (c : ZMod 11) - d ∧ (c : ZMod 11) - d = (e : ZMod 11) - f)
#print axioms equalTD

theorem cycleTD (x y z r : ZMod 11) (u : r*x = y) (v : r*y = z)
    (w : r*z = x) : x = y ∧ y = z := by
  have h := orbitOR x (-z) y r u (by rw [neg_neg]; exact v) (by rw [neg_neg]; exact w)
  rw [neg_neg] at h
  exact ⟨h.1.trans h.2,h.2.symm⟩
#print axioms cycleTD

theorem forceTD (a b c d e f : ℕ) (r : ZMod 11)
    (u : r*((a : ZMod 11)-b) = (c : ZMod 11)-d)
    (v : r*((c : ZMod 11)-d) = (e : ZMod 11)-f)
    (w : r*((e : ZMod 11)-f) = (a : ZMod 11)-b) :
    equalTD a b c d e f = true :=
  decide_eq_true (cycleTD _ _ _ r u v w)
#print axioms forceTD

def branchTD (t013 t023 : ℕ) : ℕ :=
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
                if equalTD t012 t123 t234 t345 t045 t015 then 1 else 0)))))))
#print axioms branchTD

set_option maxHeartbeats 80000000 in
theorem zeroTD : sumEnds (fun a => sumEnds (branchTD a)) = 0 := by
  decide +kernel
#print axioms zeroTD

/-- Unpack the kernel computation at arbitrary normalized coordinates.
Each guard is retained; no assumption that all diagrams are distributed. -/
theorem excludeTD (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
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
    ¬ (equalTD t012 t123 t234 t345 t045 t015 = true) := by
  intro t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345
  rintro ⟨u0,u1,u2,u3,u4,u5,u6,u7,u8,u9,u10,u11,u12,u13,u14,u15,u16,u17,u18,u19,u20,u21,u22,u23,u24,u25⟩ yes
  have h0 := zeroTD
  have h1 := pickCU h0 u0
  have h2 := pickCU h1 u1
  have h3 := passCU h2 u9
  have h4 := pickCU h3 u2
  have h5 := pickCU h4 u3
  have h6 := passCU h5 u10
  have h7 := pickCU h6 u4
  have h8 := passCU h7 u11
  have h9 := passCU h8 u12
  have h10 := pickCU h9 u5
  have h11 := pickCU h10 u6
  have h12 := passCU h11 u13
  have h13 := pickCU h12 u7
  have h14 := passCU h13 u14
  have h15 := passCU h14 u15
  have h16 := pickCU h15 u8
  have h17 := passCU h16 u16
  have h18 := passCU h17 u17
  have h19 := passCU h18 u18
  have h20 := passCU h19 u19
  have h21 := passCU h20 u20
  have h22 := passCU h21 u21
  have h23 := passCU h22 u22
  have h24 := passCU h23 u23
  have h25 := passCU h24 u24
  have h26 := passCU h25 u25
  have last : (if equalTD t012 t123 t234 t345 t045 t015 then 1 else 0 : ℕ) = 0 := h26
  rw [if_pos yes] at last
  exact one_ne_zero last
#print axioms excludeTD
end Cuts

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Src" => prefix158 (source158 hc f)

/-- The paired exterior ratio is exactly the ratio on the two transverse cuts. -/
theorem pairTD (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m n) (z : Br n x.t) :
    markSX hc f x a b c (.fork d z) / markSX hc f x (.fork a b) c d z =
      markSX hc f x a b (.fork c d) z / markSX hc f x a (.fork b c) d z :=
  differenceEnds (commH hc f x) (faceCH hc f x low a b c d z)
#print axioms pairTD

theorem cutsTD (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    let A := DependentOriginationEtaV158.Bracket.fork (.fork a b) c
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let B := DependentOriginationEtaV158.Bracket.fork (.fork c d) u
    (markSX hc f x a b c (.fork d Z) / markSX hc f x (.fork a b) c d Z =
       markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z) ∧
    (markSX hc f x A d u (.fork v w) / markSX hc f x (.fork A d) u v w =
       markSX hc f x A d (.fork u v) w / markSX hc f x A (.fork d u) v w) ∧
    (markSX hc f x a (.fork b B) v w / markSX hc f x a b (.fork B v) w =
       markSX hc f x (.fork a b) B v w / markSX hc f x a b B (.fork v w)) := by
  intro A Z B
  refine ⟨pairTD hc f x low a b c d Z,pairTD hc f x low A d u v w,?_⟩
  have t := congrArg (fun g : Joint hc f x.le x.root => g⁻¹) (pairTD hc f x low a b B v w).symm
  simpa only [inv_div] using t
#print axioms cutsTD

/-- Shared transport factor and local eleventh-power corrections.
No character is selected in this condition. -/
def slipTD (x : Obs) (n : ℕ) (t a c : Joint hc f x.le x.root) : Prop :=
  ∃ w : Joint hc f x.le x.root, baseH hc f x c = baseH hc f x (a^n*t*w^11)
#print axioms slipTD

theorem cancelTD {G : Type*} [Group G] (ab : ∀ a b : G, a*b = b*a)
    (a b t u v : G) (n : ℕ) :
    (a^n*t*u^11)/(b^n*t*v^11) = (a/b)^n*(u/v)^11 := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  rw [mul_div_mul_comm,mul_div_mul_right_eq_div,div_pow,div_pow]
#print axioms cancelTD

theorem linkTD (x : Obs) {n : ℕ} {t a b c d : Joint hc f x.le x.root}
    (l : slipTD hc f x n t a c) (r : slipTD hc f x n t b d) :
    linkCU hc f x a b c d := by
  obtain ⟨u,hu⟩ := l
  obtain ⟨v,hv⟩ := r
  refine ⟨n,u/v,?_⟩
  rw [map_div,hu,hv,← map_div,cancelTD (commH hc f x)]
#print axioms linkTD

theorem twelveTD (x : Obs) (n : ℕ) (t a b c d e g : Joint hc f x.le x.root)
    (h0 : slipTD hc f x n t a c)
    (h1 : slipTD hc f x n t b d)
    (h2 : slipTD hc f x n t c e)
    (h3 : slipTD hc f x n t d g)
    (h4 : slipTD hc f x n t e a)
    (h5 : slipTD hc f x n t g b) :
    linkCU hc f x a b c d ∧
    linkCU hc f x a c c e ∧
    linkCU hc f x b c d e ∧
    linkCU hc f x b d d g ∧
    linkCU hc f x c d e g ∧
    linkCU hc f x c e e a ∧
    linkCU hc f x d e g a ∧
    linkCU hc f x d g g b ∧
    linkCU hc f x e g a b ∧
    linkCU hc f x e a a c ∧
    linkCU hc f x g a b c ∧
    linkCU hc f x g b b d :=
  ⟨linkTD hc f x h0 h1,
   linkTD hc f x h0 h2,
   linkTD hc f x h1 h2,
   linkTD hc f x h1 h3,
   linkTD hc f x h2 h3,
   linkTD hc f x h2 h4,
   linkTD hc f x h3 h4,
   linkTD hc f x h3 h5,
   linkTD hc f x h4 h5,
   linkTD hc f x h4 h0,
   linkTD hc f x h5 h0,
   linkTD hc f x h5 h1⟩
#print axioms twelveTD


/-- It suffices to have rank on just the terminal four changes of this sample. -/
theorem suffixTD {a b : ℕ} (len : a+4 ≤ b)
    (ok : rankRK (prefix158 (site158 f) (b-4) b (by omega))) :
    rankRK (prefix158 (site158 f) a b (by omega)) := by
  obtain ⟨s,rfl⟩ : ∃ s, b = s+4 := ⟨b-4,by omega⟩
  obtain ⟨p⟩ := (generated158 s (s+4)).mpr (by omega)
  have eq := extend158 (site158 f) p (show a ≤ s by omega)
  rw [normal158] at eq
  rw [← eq]
  have castRank : ∀ (t : ℕ) (h : t ≤ s+4), t = s →
      rankRK (prefix158 (site158 f) t (s+4) h) →
      rankRK (prefix158 (site158 f) s (s+4) (by omega)) := by
    intro t h e
    subst t
    exact id
  obtain ⟨r,test⟩ := castRank _ _ (Nat.add_sub_cancel s 4) ok
  exact ⟨r,fun Y x => test Y ((prefix158 (site158 f) a s (by omega)).val.obj x)⟩
#print axioms suffixTD

theorem quietTD (x : Obs) (len : x.s+4 ≤ x.t)
    (ok : rankRK (prefix158 (site158 f) (x.t-4) x.t (by omega)))
    (z : Joint hc f x.le x.root) : z = 1 := by
  have le : Joint hc f x.le x.root ≤ ⊥ := by
    apply (least199 hc f x.le x.root _).mpr
    intro k l m a b c d
    apply Subgroup.mem_bot.mpr
    exact congrArg Subtype.val (directST hc f x (finiteST _ (suffixTD f len ok)) a b c d)
  exact Subtype.ext (Subgroup.mem_bot.mp (le z.property))
#print axioms quietTD

theorem directTD (x : Obs) (len : x.s+4 ≤ x.t)
    (ok : rankRK (prefix158 (site158 f) (x.t-4) x.t (by omega)))
    (a b c d e g : Joint hc f x.le x.root) :
    linkCU hc f x a b c d ∧
    linkCU hc f x a c c e ∧
    linkCU hc f x b c d e ∧
    linkCU hc f x b d d g ∧
    linkCU hc f x c d e g ∧
    linkCU hc f x c e e a ∧
    linkCU hc f x d e g a ∧
    linkCU hc f x d g g b ∧
    linkCU hc f x e g a b ∧
    linkCU hc f x e a a c ∧
    linkCU hc f x g a b c ∧
    linkCU hc f x g b b d := by
  have h : ∀ y z : Joint hc f x.le x.root, slipTD hc f x 1 1 y z := by
    intro y z
    refine ⟨1,?_⟩
    rw [quietTD hc f x len ok y,quietTD hc f x len ok z,one_pow,one_pow,one_mul,one_mul]
  exact twelveTD hc f x 1 1 a b c d e g (h _ _) (h _ _) (h _ _) (h _ _) (h _ _) (h _ _)
#print axioms directTD

end Compare

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} (T : GrothendieckTopology L)

def generatorsTD (x : L) : Presieve x :=
  fun {y} _ => admissible (rep (op (op y))) T
#print axioms generatorsTD

def coveredTD (x : L) : Prop := Sieve.generate (generatorsTD T x) ∈ T x
#print axioms coveredTD

theorem leafTD (x : L) (ok : admissible (rep (op (op x))) T) : coveredTD T x := by
  have eq : Sieve.generate (generatorsTD T x) = ⊤ := by
    apply Sieve.id_mem_iff_eq_top.mp
    apply Sieve.le_generate
    exact ok
  unfold coveredTD
  rw [eq]
  exact T.top_mem _
#print axioms leafTD

theorem glueTD (x : L) (S : Sieve x) (cov : S ∈ T x)
    (step : ∀ {y : L} (g : y ⟶ x), S g → coveredTD T y) : coveredTD T x := by
  refine @T.transitive' x S cov (Sieve.generate (generatorsTD T x)) ?_
  intro y g hg
  apply T.superset_covering _ (show Sieve.generate (generatorsTD T y) ∈ T y from step g hg)
  rw [Sieve.generate_le_iff]
  intro z a ha
  change Sieve.generate (generatorsTD T x) (a ≫ g)
  exact Sieve.le_generate _ _ _ ha
#print axioms glueTD

/-- A failed canonical cover persists down some leg of every covering sieve. -/
theorem blindTD (x : L) (bad : ¬ coveredTD T x) (S : Sieve x) (cov : S ∈ T x) :
    ∃ (y : L) (g : y ⟶ x), S g ∧ ¬ coveredTD T y := by
  by_contra no
  apply bad
  apply glueTD T x S cov
  intro y g h
  by_contra miss
  exact no ⟨y,g,h,miss⟩
#print axioms blindTD

/-- Only the part accessible from an image point is needed. -/
theorem buildTD (R : L → L → Prop)
    (step : ∀ x : L, ¬ admissible (rep (op (op x))) T →
      ∃ S : Sieve x, S ∈ T x ∧ ∀ {y : L} (g : y ⟶ x), S g → R y x)
    (x : L) (acc : Acc R x) : coveredTD T x := by
  induction acc with
  | intro x _ ih =>
    by_cases h : admissible (rep (op (op x))) T
    · exact leafTD T x h
    obtain ⟨S,cov,lt⟩ := step x h
    exact glueTD T x S cov (fun {y} g m => ih y (lt g m))
#print axioms buildTD

variable {T}
theorem canonicalTD (d : Change J T Cat.{u,u}) :
    chartsCU d ↔ ∀ x : Index K, coveredTD T (d.val.obj x).as.unop.unop := by
  constructor
  · intro run x
    obtain ⟨I,D,g,cov,ok⟩ := run x
    unfold coveredTD
    apply T.superset_covering _ cov
    rw [Sieve.generate_le_iff]
    rintro y a ⟨i⟩
    exact Sieve.le_generate _ _ _ (ok i)
  intro h x
  let a := (d.val.obj x).as.unop.unop
  let I := Σ y : L, {g : y ⟶ a // generatorsTD T a g}
  refine ⟨I,fun i => i.1,fun i => i.2.val,?_,fun i => i.2.property⟩
  apply T.superset_covering _ (show Sieve.generate (generatorsTD T a) ∈ T a from h x)
  rw [Sieve.generate_le_iff]
  intro y g hg
  exact Sieve.le_generate _ _ _ (Presieve.ofArrows.mk (show I from ⟨y,g,hg⟩))
#print axioms canonicalTD

def autoTD (d : Change J T Cat.{u,u}) : Prop :=
  ∃ R : L → L → Prop,
    (∀ x : L, ¬ admissible (rep (op (op x))) T →
      ∃ S : Sieve x, S ∈ T x ∧ ∀ {y : L} (g : y ⟶ x), S g → R y x) ∧
    ∀ x : Index K, Acc R (d.val.obj x).as.unop.unop
#print axioms autoTD

theorem rankTD (d : Change J T Cat.{u,u}) (h : autoTD d) : rankRK d := by
  obtain ⟨R,step,acc⟩ := h
  exact rankCU d (Or.inl ((canonicalTD d).mpr (fun x => buildTD T R step _ (acc x))))
#print axioms rankTD

theorem ruleTD {C : ℕ → Type u} [∀ n, Category.{u} (C n)]
    {U : ∀ n, GrothendieckTopology (C n)}
    (hc : SmallCocomplete.{u} Cat.{u,u})
    (f : ∀ n, Change (U n) (U (n+1)) Cat.{u,u}) {i j : ℕ}
    (run : ∀ s, i ≤ s → s+4 ≤ j → autoTD (prefix158 (site158 f) s (s+4) (by omega))) :
    rulePB hc f i j :=
  ruleRK hc f (fun s lo hi => rankTD _ (run s lo hi))
#print axioms ruleTD
theorem chartsTD (d : Change J T Cat.{u,u}) (h : autoTD d) : chartsCU d := by
  obtain ⟨R,step,acc⟩ := h
  exact (canonicalTD d).mpr (fun x => buildTD T R step _ (acc x))
#print axioms chartsTD
end Sites

section Dense
open KUOS.Architecture.DependentOriginationEtaV196 (Chain196 dense196 missing196 chain196 point196)

theorem noCoverTD (x : Chain196) : ¬ coveredTD dense196 x := by
  intro h
  have le : Sieve.generate (generatorsTD dense196 x) ≤ ⊥ := by
    rw [Sieve.generate_le_iff]
    intro z a hz
    exact (missing196 z hz).elim
  obtain ⟨z,g,hg⟩ := h
  exact @le z g hg
#print axioms noCoverTD

theorem separateTD (d : Change dense196 dense196 Cat.{0,0}) :
    ¬ chartsCU d ∧ rankRK d := by
  refine ⟨?_,basicRK d (point196 d (chain196 d))⟩
  intro h
  let x : Index Chain196 := ⟨op (op (op (0 : ℕ)))⟩
  exact noCoverTD _ ((canonicalTD d).mp h x)
#print axioms separateTD

theorem denseRuleTD (hc : SmallCocomplete.{0} Cat.{0,0}) (f : ∀ _ : ℕ, Change dense196 dense196 Cat.{0,0}) (i j : ℕ) :
    rulePB (J := fun _ => dense196) hc f i j :=
  ruleRK (J := fun _ => dense196) hc f
    (fun _ _ _ => (separateTD _).2)
#print axioms denseRuleTD
end Dense


section Fibres
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  {F G : Pseudofunctor D (Extensions J E)}
set_option backward.isDefEq.respectTransparency true

def compositeTD (p : F ⟶ G) (q : G ⟶ F) (e : p ≫ q ≅ 𝟙 F) (A : D) (b : Index K) :
    ((observe p).app A).hom.app b ≫ ((observe q).app A).hom.app b ≅
      𝟙 (value181 F A b) := by
  let R := restriction J E
  let v : p.app A ≫ q.app A ≅ 𝟙 (F.obj A) :=
    ⟨e.hom.as.app A,e.inv.as.app A,congrArg (fun m => m.as.app A) e.hom_inv_id,
      congrArg (fun m => m.as.app A) e.inv_hom_id⟩
  let k := (R.mapComp (p.app A) (q.app A)).symm ≪≫
    (R.mapFunctor _ _).mapIso v ≪≫ R.mapId (F.obj A)
  exact ⟨k.hom.hom.as.app b,k.inv.hom.as.app b,
    congrArg (fun m => m.hom.as.app b) k.hom_inv_id,
    congrArg (fun m => m.hom.as.app b) k.inv_hom_id⟩
#print axioms compositeTD

end Fibres

section Groups
variable {A B : Cat.{u,u}} (F : A ⟶ B) (G : B ⟶ A)

theorem fullTD (l : F ≫ G ≅ 𝟙 A) (r : G ≫ F ≅ 𝟙 B)
    (a : A) (t : F.toFunctor.obj a ⟶ F.toFunctor.obj a) :
    ∃ s : a ⟶ a, F.toFunctor.map s = t := by
  let P := F.toFunctor
  let Q := G.toFunctor
  let unitIsoTD : 𝟭 A ≅ P ⋙ Q := Cat.Hom.toNatIso l.symm
  let counitIsoTD : Q ⋙ P ≅ 𝟭 B := Cat.Hom.toNatIso r
  let s := (unitIsoTD.hom.app a ≫ Q.map t) ≫ unitIsoTD.inv.app a
  have eq : Q.map (P.map s) = Q.map t := by
    apply (cancel_epi (unitIsoTD.hom.app a)).mp
    have h : s ≫ unitIsoTD.hom.app a = unitIsoTD.hom.app a ≫ Q.map (P.map s) := unitIsoTD.hom.naturality s
    let z := unitIsoTD.app a
    let m := z.hom ≫ Q.map t
    have cancel : (m ≫ z.inv) ≫ z.hom = m :=
      (Category.assoc m z.inv z.hom).trans
        ((congrArg (fun v => m ≫ v) z.inv_hom_id).trans (Category.comp_id m))
    exact h.symm.trans cancel
  refine ⟨s,?_⟩
  have u : P.map (Q.map (P.map s)) ≫ counitIsoTD.hom.app (P.obj a) =
      counitIsoTD.hom.app (P.obj a) ≫ P.map s := counitIsoTD.hom.naturality (P.map s)
  have v : P.map (Q.map t) ≫ counitIsoTD.hom.app (P.obj a) = counitIsoTD.hom.app (P.obj a) ≫ t :=
    counitIsoTD.hom.naturality t
  have mid := congrArg (fun g : Q.obj (P.obj a) ⟶ Q.obj (P.obj a) =>
    P.map g ≫ counitIsoTD.hom.app (P.obj a)) eq
  exact (cancel_epi (counitIsoTD.hom.app (P.obj a))).mp (u.symm.trans (mid.trans v))
#print axioms fullTD

theorem centralTD (l : F ≫ G ≅ 𝟙 A) (r : G ≫ F ≅ 𝟙 B)
    (z : CategoryTheory.Aut F) (a : A) : centralCT (evalCU F a z) := by
  intro t
  apply Iso.ext
  change t.hom ≫ z.hom.toNatTrans.app a = z.hom.toNatTrans.app a ≫ t.hom
  obtain ⟨s,e⟩ := fullTD F G l r a t.hom
  rw [← e]
  exact z.hom.toNatTrans.naturality s
#print axioms centralTD

end Groups

section Actual
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true

theorem pointTD (x : Obs) (z : fiber209 hc f x) :
    ∀ a, centralCT (evalCU _ a z) := by
  let p := path159 hc f x.root x.le
  obtain ⟨q,⟨r⟩,⟨l⟩⟩ := inverse190 p (path180 hc f x.le x.root)
  exact centralTD _ _ (compositeTD p q l x.extensionObj x.pointObj)
    (compositeTD q p r x.extensionObj x.pointObj) z
#print axioms pointTD

def avoidTD (x : Obs) (n : ℕ) : Prop :=
  ∀ a, ∀ z : CategoryTheory.Aut ((Face x.le x.extensionObj x.pointObj x.root).toFunctor.obj a),
    centralCT z → orderOf z ≠ n
#print axioms avoidTD

theorem elevenTD (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) (req : requestH hc f x 11) (small : avoidTD hc f x 121) :
    visiblePL hc f x 11 := by
  by_contra no
  obtain ⟨a,e⟩ := elevenCU hc f x χ h req no
  exact small a _ (pointTD hc f x _ a) e
#print axioms elevenTD

theorem sieveTD (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x → requestH hc f x p →
    (p = 2 → finiteImageH hc f x) ∧
    (avoidTD hc f x p ∨ (p = 11 ∧ ¬ visiblePL hc f x 11 ∧ avoidTD hc f x 121))) :
    rulePB hc f i j := by
  apply pointRuleCU hc f
  intro x p fixed req
  obtain ⟨fin,small⟩ := run x p fixed req
  refine ⟨fin,?_⟩
  rcases small with free|⟨e,no,free⟩
  · exact Or.inl (fun a => free a _ (pointTD hc f x _ a))
  exact Or.inr ⟨e,no,fun a => free a _ (pointTD hc f x _ a)⟩
#print axioms sieveTD

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeTriad
