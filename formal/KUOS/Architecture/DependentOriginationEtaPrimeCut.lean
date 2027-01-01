import KUOS.Architecture.DependentOriginationEtaPrimeOrbit

/-! Local collision tests, image covers and evaluation of finite-order obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeCut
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
/-- Only cyclic distances one and two occur here. -/
def nearCU (a b c d e f : ℕ) : Bool :=
  (a != b || c == d) &&
  (a != c || c == e) &&
  (b != c || d == e) &&
  (b != d || d == f) &&
  (c != d || e == f) &&
  (c != e || e == a) &&
  (d != e || f == a) &&
  (d != f || f == b) &&
  (e != f || a == b) &&
  (e != a || a == c) &&
  (f != a || b == c) &&
  (f != b || b == d)
#print axioms nearCU

def rejectCU (a b c d e f : ℕ) : Bool :=
  nearCU a b c d e f ||
    ((a+b)%11 == (d+e)%11 && (b+c)%11 == (e+f)%11)
#print axioms rejectCU

def digitCU (v : ℕ) : Prop := v = 1 ∨ v = 3 ∨ v = 4 ∨ v = 5 ∨ v = 9
#print axioms digitCU

theorem pickCU {F : ℕ → ℕ} {v : ℕ} (h : sumEnds F = 0) (d : digitCU v) :
    F v = 0 := by
  unfold sumEnds at h
  rcases d with rfl|rfl|rfl|rfl|rfl <;> omega
#print axioms pickCU

theorem passCU {P : Prop} [Decidable P] {n : ℕ} (h : (if P then 0 else n) = 0)
    (ok : ¬ P) : n = 0 := by
  rw [if_neg ok] at h
  exact h
#print axioms passCU

def branchCU (t013 t023 : ℕ) : ℕ :=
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
                if rejectCU t012 t123 t234 t345 t045 t015 then 1 else 0)))))))
#print axioms branchCU

set_option maxHeartbeats 80000000 in
theorem zeroCU : sumEnds (fun a => sumEnds (branchCU a)) = 0 := by
  decide +kernel
#print axioms zeroCU

/-- Unpack the kernel computation at arbitrary normalized coordinates.
Each guard is retained; no assumption that all diagrams are distributed. -/
theorem excludeCU (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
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
    ¬ (rejectCU t012 t123 t234 t345 t045 t015 = true) := by
  intro t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345
  rintro ⟨u0,u1,u2,u3,u4,u5,u6,u7,u8,u9,u10,u11,u12,u13,u14,u15,u16,u17,u18,u19,u20,u21,u22,u23,u24,u25⟩ yes
  have h0 := zeroCU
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
  have last : (if rejectCU t012 t123 t234 t345 t045 t015 then 1 else 0 : ℕ) = 0 := h26
  rw [if_pos yes] at last
  exact one_ne_zero last
#print axioms excludeCU
end Cuts

section Sites
open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV195 (local195 charts195)
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}

/-- Only the actual image points of the composite require charts. -/
def chartsCU (d : Change J T Cat.{u,u}) : Prop :=
  ∀ x : Index K, ∃ (I : Type u) (D : I → L) (g : ∀ i, D i ⟶ (d.val.obj x).as.unop.unop),
    Sieve.generate (Presieve.ofArrows D g) ∈ T (d.val.obj x).as.unop.unop ∧
    ∀ i, admissible (rep (op (op (D i)))) T
#print axioms chartsCU

theorem restrictCU (d : Change J T Cat.{u,u}) (h : charts195 T) : chartsCU d :=
  fun x => h (d.val.obj x).as.unop.unop
#print axioms restrictCU

theorem imageCU (d : Change J T Cat.{u,u}) (h : chartsCU d) : detect194 d := by
  intro Y x b test
  obtain ⟨I,D,g,cov,ok⟩ := h x
  apply local195 Y (d.val.obj x) g cov b
  intro m
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let i := op (op (D m))
  let X : AdmissibleOnly T Cat.{u,u} := ⟨rep i,ok m⟩
  have rigid : ∀ j : Index K, Subsingleton (𝟙 (X.val.obj (d.val.obj j)) ⟶ 𝟙 (X.val.obj (d.val.obj j))) := by
    intro j
    constructor
    intro a c
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext k
    exact (show ∀ (a b : (show Discrete (i ⟶ (d.val.obj j).as) from k) ⟶
      (show Discrete (i ⟶ (d.val.obj j).as) from k)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
  let f : X ⟶ Y := InducedBicategory.mkHom (repElement i Y.val y)
  exact congrArg (fun t => t.toNatTrans.app (Discrete.mk (g m).op.op)) (test X f rigid)
#print axioms imageCU

theorem rankCU (d : Change J T Cat.{u,u}) (h : chartsCU d ∨ legsOR d) : rankRK d :=
  basicRK d (h.elim (imageCU d) (detectOR d))
#print axioms rankCU

theorem ruleCU {C : ℕ → Type u} [∀ n, Category.{u} (C n)]
    {U : ∀ n, GrothendieckTopology (C n)}
    (hc : SmallCocomplete.{u} Cat.{u,u})
    (f : ∀ n, Change (U n) (U (n+1)) Cat.{u,u}) {i j : ℕ}
    (run : ∀ s, i ≤ s → s+4 ≤ j →
      let d := prefix158 (site158 f) s (s+4) (by omega)
      chartsCU d ∨ legsOR d ∨ sourcesOR d) : rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  rcases run s lo hi with h|h|h
  · exact rankCU _ (Or.inl h)
  · exact rankCU _ (Or.inr h)
  exact rankOR _ h
#print axioms ruleCU
end Sites

section Evaluation
variable {A B : Cat.{u,u}} (F : A ⟶ B)

/-- Evaluation at a single object, without assuming the family is finite. -/
def evalCU (a : A) : CategoryTheory.Aut F →* CategoryTheory.Aut (F.toFunctor.obj a) where
  toFun z :=
    { hom := z.hom.toNatTrans.app a
      inv := z.inv.toNatTrans.app a
      hom_inv_id := congrArg (fun m => m.toNatTrans.app a) z.hom_inv_id
      inv_hom_id := congrArg (fun m => m.toNatTrans.app a) z.inv_hom_id }
  map_one' := by apply Iso.ext; rfl
  map_mul' := by intro g h; apply Iso.ext; rfl
#print axioms evalCU

theorem jointCU (g h : CategoryTheory.Aut F)
    (test : ∀ a, evalCU F a g = evalCU F a h) : g = h := by
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  exact congrArg Iso.hom (test a)
#print axioms jointCU

theorem exactCU (z : CategoryTheory.Aut F) (p k : ℕ) (hp : Nat.Prime p)
    (h : orderOf z = p^(k+1)) : ∃ a : A, orderOf (evalCU F a z) = p^(k+1) := by
  have nz : orderOf z ≠ 0 := by rw [h]; exact (pow_pos hp.pos (k+1)).ne'
  obtain ⟨a,d⟩ := powerFY (evalCU F) (jointCU F) z p k hp nz (dvd_of_eq h.symm)
  have up := (periodFY (evalCU F) (jointCU F) z _).mp (dvd_refl _) a
  rw [h] at up
  exact ⟨a,Nat.dvd_antisymm up d⟩
#print axioms exactCU

end Evaluation

section Actual
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
set_option backward.isDefEq.respectTransparency true

theorem elevenCU (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) (req : requestH hc f x 11) (no : ¬ visiblePL hc f x 11) :
    ∃ a, orderOf (evalCU _ a (value209 hc f x ^ (orderOf (value209 hc f x) / 121))) = 121 :=
  exactCU _ _ 11 1 (by decide) (orderCH hc f x χ h req no)
#print axioms elevenCU

theorem finiteCU (x : Obs) (p : ℕ) (req : requestH hc f x p)
    (two : p = 2 → finiteImageH hc f x) : orderOf (value209 hc f x) ≠ 0 := by
  have fin : finiteImageH hc f x := by
    rcases req.2 with l|r
    · exact l.1.1
    exact two r.1
  obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp (finiteValueH hc f x fin)
  exact fun zero => orderOf_eq_zero_iff'.mp zero n pos e
#print axioms finiteCU

theorem pointCU (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) (req : requestH hc f x p)
    (two : p = 2 → finiteImageH hc f x) :
    ∃ a, orderOf (evalCU _ a (value209 hc f x ^ (orderOf (value209 hc f x) / p))) = p := by
  have e := orderOf_pow_orderOf_div (finiteCU hc f x p req two) (pointF hc f x p χ h).1
  obtain ⟨a,ha⟩ := exactCU _ (value209 hc f x ^ (orderOf (value209 hc f x) / p))
    p 0 h.2.1 (e.trans (pow_one p).symm)
  exact ⟨a,ha.trans (pow_one p)⟩
#print axioms pointCU

/-- The exceptional prime is forced by requestH, not by a global finiteness premise. -/
theorem infiniteCU (x : Obs) (p : ℕ) (req : requestH hc f x p)
    (inf : orderOf (value209 hc f x) = 0) :
    p = 2 ∧ ((∃ a, orderOf (evalCU _ a (value209 hc f x)) = 0) ∨
      ∀ k : ℕ, ∃ a, k < orderOf (evalCU _ a (value209 hc f x))) := by
  refine ⟨?_,infiniteFY (evalCU _) (jointCU _) (value209 hc f x) inf⟩
  by_contra ne
  exact finiteCU hc f x p req (fun e => False.elim (ne e)) inf
#print axioms infiniteCU

theorem pointRuleCU (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x → requestH hc f x p →
    (p = 2 → finiteImageH hc f x) ∧
    ((∀ a, orderOf (evalCU _ a (value209 hc f x ^ (orderOf (value209 hc f x) / p))) ≠ p) ∨
     (p = 11 ∧ ¬ visiblePL hc f x 11 ∧
      ∀ a, orderOf (evalCU _ a (value209 hc f x ^ (orderOf (value209 hc f x) / 121))) ≠ 121))) :
    rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,χ,h,r,_⟩ := forkCH hc f bad
  obtain ⟨two,test⟩ := run x p h.1 r
  rcases test with small|⟨rfl,no,small⟩
  · obtain ⟨a,ha⟩ := pointCU hc f x p χ h r two
    exact small a ha
  obtain ⟨a,ha⟩ := elevenCU hc f x χ h r no
  exact small a ha
#print axioms pointRuleCU
end Actual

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

/-- Replacing a comparison by any other based loop cannot change a mark. -/
theorem loopCU (x : Obs) (z : Joint hc f x.le x.root)
    (u : CategoryTheory.Aut (path159 hc f x.root x.le)) :
    move192 u z.val = z.val := by
  have t := independent199 u (Iso.refl _) (fun a b => commute180 (path180 hc f x.le x.root) b a) z.val
  refine t.trans ?_
  apply Iso.ext
  change 𝟙 _ ≫ z.val.hom ≫ 𝟙 _ = _
  simp
#print axioms loopCU

/-- A local comparison modulo an eleventh power, before choosing a character. -/
def linkCU (x : Obs) (a b c d : Joint hc f x.le x.root) : Prop :=
  ∃ (n : ℕ) (w : Joint hc f x.le x.root),
    baseH hc f x (c/d) = baseH hc f x ((a/b)^n * w^11)
#print axioms linkCU

/-- The two routes to the common comparison bracket may be chosen independently.
Changing only the routes can never manufacture the missing relation. -/
theorem routeCU (x : Obs) (r : Br x.s x.t)
    (u v : path159 hc f r x.le ≅ path159 hc f x.root x.le)
    (a b c d w : Joint hc f x.le x.root) (n : ℕ) :
    move192 u (c/d).val = move192 v ((a/b)^n * w^11).val ↔
      c/d = (a/b)^n * w^11 := by
  rw [independent199 u v (fun g h => commute180 (path180 hc f x.le x.root) h g)
    (c/d).val,(mono192 v).eq_iff]
  exact ⟨fun e => Subtype.ext e,fun e => congrArg Subtype.val e⟩
#print axioms routeCU

theorem fromRouteCU (x : Obs) (r : Br x.s x.t)
    (u v : path159 hc f r x.le ≅ path159 hc f x.root x.le)
    (a b c d w : Joint hc f x.le x.root) (n : ℕ)
    (eq : move192 u (c/d).val = move192 v ((a/b)^n * w^11).val) :
    linkCU hc f x a b c d :=
  ⟨n,w,congrArg (baseH hc f x) ((routeCU hc f x r u v a b c d w n).mp eq)⟩
#print axioms fromRouteCU

theorem shiftCU (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (focus : focusF hc f x 11 χ) {a b c d : Joint hc f x.le x.root}
    (link : linkCU hc f x a b c d) (old : χ.val a = χ.val b) :
    χ.val c = χ.val d := by
  obtain ⟨n,w,e⟩ := link
  have sub := χ.property (a/b) b
  rw [div_mul_cancel,old] at sub
  have zero : χ.val (a/b) = 0 :=
    add_right_cancel (sub.symm.trans (zero_add _).symm)
  have van : ∀ k : ℕ, χ.val ((a/b)^k) = 0 := by
    intro k
    induction k with
    | zero =>
      rw [pow_zero]
      exact vanishC χ 1 ⟨1,by rw [one_pow]⟩
    | succ k ih => rw [pow_succ,χ.property,ih,zero,add_zero]
  have eq := labelsF (baseH hc f x) χ focus.2.2.1 _ _ e
  rw [χ.property ((a/b)^n) (w^11),van,vanishC χ (w^11) ⟨w,rfl⟩,add_zero] at eq
  have fin := χ.property (c/d) d
  rwa [div_mul_cancel,eq,zero_add] at fin
#print axioms shiftCU

theorem nearProofCU (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (focus : focusF hc f x 11 χ) (code : ZMod 11 → ℕ) (inj : Function.Injective code)
    (a b c d e f₀ : Joint hc f x.le x.root)
    (h0 : linkCU hc f x a b c d)
    (h1 : linkCU hc f x a c c e)
    (h2 : linkCU hc f x b c d e)
    (h3 : linkCU hc f x b d d f₀)
    (h4 : linkCU hc f x c d e f₀)
    (h5 : linkCU hc f x c e e a)
    (h6 : linkCU hc f x d e f₀ a)
    (h7 : linkCU hc f x d f₀ f₀ b)
    (h8 : linkCU hc f x e f₀ a b)
    (h9 : linkCU hc f x e a a c)
    (h10 : linkCU hc f x f₀ a b c)
    (h11 : linkCU hc f x f₀ b b d) :
    nearCU (code (χ.val a)) (code (χ.val b)) (code (χ.val c)) (code (χ.val d)) (code (χ.val e)) (code (χ.val f₀)) = true := by
  have pair {r s t u : Joint hc f x.le x.root} (h : linkCU hc f x r s t u) :
      (code (χ.val r) != code (χ.val s) || code (χ.val t) == code (χ.val u)) = true := by
    by_cases eq : code (χ.val r) = code (χ.val s)
    · simp [shiftCU hc f x χ focus h (inj eq)]
    simp [eq]
  simp only [nearCU,Bool.true_and,pair h0,pair h1,pair h2,pair h3,pair h4,pair h5,pair h6,pair h7,pair h8,pair h9,pair h10,pair h11]
#print axioms nearProofCU

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeCut
