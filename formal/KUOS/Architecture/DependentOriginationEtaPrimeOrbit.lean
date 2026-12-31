import KUOS.Architecture.DependentOriginationEtaPrimeFamily

/-! Rotation orbits, finite detection and local prime obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeOrbit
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

section Tables
/-- Equality of observed labels survives the two-place shift. -/
def shiftOR (a b c d e f : ℕ) : Bool :=
    (a != b || c == d) &&
    (a != c || c == e) &&
    (a != d || c == f) &&
    (a != e || c == a) &&
    (a != f || c == b) &&
    (b != c || d == e) &&
    (b != d || d == f) &&
    (b != e || d == a) &&
    (b != f || d == b) &&
    (c != d || e == f) &&
    (c != e || e == a) &&
    (c != f || e == b) &&
    (d != e || f == a) &&
    (d != f || f == b) &&
    (e != f || a == b)
#print axioms shiftOR

/-- Packed counts of all, first balance, both balances, and shift-compatible cases. -/
def binOR (a b c d e f : ℕ) : ℕ :=
  let left := (a+b)%11 == (d+e)%11
  let right := (b+c)%11 == (e+f)%11
  1 + (if left then 1000 else 0) + (if left && right then 1000000 else 0) +
    (if shiftOR a b c d e f then 1000000000 else 0)
#print axioms binOR

def branchOR (t013 t023 : ℕ) : ℕ :=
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
                binOR t012 t123 t234 t345 t045 t015)))))))
#print axioms branchOR

def censusOR : ℕ := sumEnds (fun b => sumEnds (branchOR b))
#print axioms censusOR

set_option maxHeartbeats 60000000 in
theorem countOR : censusOR = 324 + 32 * 1000 := by
  decide +kernel
#print axioms countOR

end Tables

section Orbit
theorem cubeOR (r : ZMod 11) (h : r^3 = 1) : r = 1 := by
  have all : ∀ t : ZMod 11, t^3 = 1 → t = 1 := by decide +kernel
  exact all r h
#print axioms cubeOR

/-- The two-step rotation acts on oriented differences as (x,z,-y) ↦ (z,-y,x). -/
theorem orbitOR (x y z r : ZMod 11)
    (a : r*x = z) (b : r*z = -y) (c : r*(-y) = x) :
    x = -y ∧ -y = z := by
  by_cases e : x = 0
  · rw [e,mul_zero] at a
    rw [← a,mul_zero] at b
    exact ⟨e.trans b,b.symm.trans a⟩
  have t : r^3*x = x := by rw [pow_succ,pow_two,mul_assoc,a,mul_assoc,b,c]
  have one := cubeOR r (mul_right_cancel₀ e (t.trans (one_mul x).symm))
  rw [one,one_mul] at a b
  exact ⟨a.trans b,b.symm⟩
#print axioms orbitOR

theorem normOR (x y z : ZMod 11) :
    x^2 + y^2 + z^2 + x*y + y*z - z*x = 0 ↔ x = -y ∧ -y = z := by
  have aux : ∀ a b : ZMod 11, a^2 + a*b + b^2 = 0 ↔ a = 0 ∧ b = 0 := by
    decide +kernel
  rw [show x^2 + y^2 + z^2 + x*y + y*z - z*x =
    (x+y)^2 + (x+y)*(z-x) + (z-x)^2 by ring,aux,add_eq_zero_iff_eq_neg,sub_eq_zero]
  exact ⟨fun ⟨a,b⟩ => ⟨a,a.symm.trans b.symm⟩,fun ⟨a,b⟩ => ⟨a,(a.trans b).symm⟩⟩
#print axioms normOR

/-- An explicit six-vertex boundary with all tetrahedral laws but no alternation. -/
def edgeOR (i j : Fin 6) : ZMod 11 :=
  if i = 0 then 0 else
  if i = 1 then (if j = 5 then 4 else 1) else
  if i = 2 ∧ j = 4 then 3 else if i = 3 ∧ j = 4 then 5 else 1
#print axioms edgeOR

def triOR (i j k : Fin 6) := edgeOR i j + edgeOR j k - edgeOR i k
#print axioms triOR

theorem faceOR (i j k l : Fin 6) :
    triOR j k l + triOR i j l = triOR i k l + triOR i j k := by
  unfold triOR
  ring
#print axioms faceOR

theorem obstructionOR :
    triOR 0 1 2 - triOR 3 4 5 ≠ -(triOR 1 2 3 - triOR 0 4 5) ∧
    triOR 0 1 2 = triOR 1 2 3 ∧ triOR 2 3 4 ≠ triOR 3 4 5 := by
  decide +kernel
#print axioms obstructionOR
end Orbit

section Local
variable {G B : Type*} [Group G] [Group B] {I : Type*} {H : I → Type*}
  [∀ i, Group (H i)]

/-- Only powers of a single element have to be detected in the observed quotient. -/
theorem localOR [Finite I] (φ : ∀ i, G →* H i) (q : G →* B) (z : G)
    (detect : ∀ n : ℕ, (∀ i, (φ i z)^n = 1) → (q z)^n = 1)
    (p k : ℕ) (hp : Nat.Prime p) (d : p^(k+1) ∣ orderOf (q z)) :
    ∃ i, p^(k+1) ∣ orderOf (φ i z) := by
  classical
  let y : ∀ i, H i := fun i => φ i z
  let ev : ∀ i, (∀ j, H j) →* H i := fun i =>
    { toFun := fun a => a i
      map_one' := rfl
      map_mul' := fun _ _ => rfl }
  have sep : ∀ a b, (∀ i, ev i a = ev i b) → a = b := fun _ _ h => funext h
  have dv : orderOf (q z) ∣ orderOf y := by
    apply orderOf_dvd_iff_pow_eq_one.mpr
    apply detect
    intro i
    exact orderOf_dvd_iff_pow_eq_one.mp ((periodFY ev sep y _).mp (dvd_refl _) i)
  by_cases e : orderOf y = 0
  · rcases infiniteFY ev sep y e with ⟨i,h⟩|unbounded
    · refine ⟨i,?_⟩
      change p^(k+1) ∣ orderOf (ev i y)
      rw [h]
      exact dvd_zero _
    obtain ⟨m,hm⟩ := (Set.finite_range (fun i => orderOf (ev i y))).bddAbove
    obtain ⟨i,hi⟩ := unbounded m
    exact False.elim ((not_lt_of_ge (hm (Set.mem_range_self i))) hi)
  exact powerFY ev sep y p k hp e (dvd_trans d dv)
#print axioms localOR

theorem centralOR [Finite I] (φ : ∀ i, G →* H i) (q : G →* B) (z : G)
    (detect : ∀ n : ℕ, (∀ i, (φ i z)^n = 1) → (q z)^n = 1)
    (cent : ∀ i, centralCT (φ i z)) (d : 121 ∣ orderOf (q z)) :
    ∃ i, orderOf (φ i z) = 0 ∨ ∃ y : H i, centralCT y ∧ orderOf y = 121 := by
  obtain ⟨i,h⟩ := localOR φ q z detect 11 1 (by decide) d
  exact ⟨i,extractCT _ (cent i) 121 h⟩
#print axioms centralOR
end Local

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

local notation "Obj" => AdmissibleOnly T E

/-- A well-founded family of sources. Arrows and faults may both be infinite. -/
def sourcesOR (d : Change J T E) : Prop :=
  ∃ R : Obj → Obj → Prop, WellFounded R ∧
    ∀ Y, Set.Finite {X | R X Y} ∧ Y ∈ stepST d {X | R X Y}
#print axioms sourcesOR

theorem rankOR (d : Change J T E) (run : sourcesOR d) : rankRK d := by
  classical
  obtain ⟨R,w,test⟩ := run
  apply (rankST d).mpr
  intro Y
  induction Y using w.induction with
  | h Y ih =>
    let S := {X | R X Y}
    letI : Finite S := (test Y).1.to_subtype
    have reach : ∀ X : S, ∃ n, X.val ∈ stageST d n := fun X => ih _ X.property
    choose depth hit using reach
    obtain ⟨N,bound⟩ := (Set.finite_range depth).bddAbove
    refine ⟨N+1,?_⟩
    rw [stageST]
    have inc : S ⊆ stageST d N := by
      intro X hx
      let v : S := ⟨X,hx⟩
      have le : depth v ≤ N := bound (Set.mem_range_self v)
      exact growsST d le (hit v)
    exact monoST d inc (test Y).2
#print axioms rankOR

/-- A finite subfamily can be selected from every sufficient source set. -/
def compactOR (d : Change J T E) : Prop :=
  ∀ (S : Set Obj) (Y : Obj), Y ∈ stepST d S →
    ∃ U : Set Obj, U.Finite ∧ U ⊆ S ∧ Y ∈ stepST d U
#print axioms compactOR

theorem finiteOR (d : Change J T E) (fin : ∀ Y, Finite (faultsFY d Y)) :
    compactOR d := by
  classical
  intro S Y hy
  letI : Finite (faultsFY d Y) := fin Y
  have hit : ∀ a : faultsFY d Y, ∃ (X : Obj) (f : X ⟶ Y),
      X ∈ S ∧ f.hom.app (d.val.obj a.1) ◁ a.2.val.hom ≠ 𝟙 _ := by
    intro a
    by_contra miss
    apply a.2.property
    apply hy a.1 _ a.2.val.inv a.2.val.hom_inv_id a.2.val.inv_hom_id
    intro X f hx
    by_contra ne
    exact miss ⟨X,f,hx,ne⟩
  choose src leg ok using hit
  refine ⟨Set.range src,Set.finite_range src,?_,?_⟩
  · rintro _ ⟨a,rfl⟩
    exact (ok a).1
  intro x b c l r seen
  by_contra ne
  let z : CategoryTheory.Aut (𝟙 (Y.val.obj (d.val.obj x))) := ⟨b,c,l,r⟩
  let a : faultsFY d Y := ⟨x,z,ne⟩
  exact (ok a).2 (seen _ (leg a) (Set.mem_range_self a))
#print axioms finiteOR

theorem compactRankOR (d : Change J T E) (fin : compactOR d) :
    rankRK d ↔ completeST d := by
  classical
  refine ⟨finiteST d,?_⟩
  intro full
  apply (rankST d).mpr
  apply full {Y | ∃ n, Y ∈ stageST d n}
  intro Y hy
  obtain ⟨U,small,inc,test⟩ := fin _ Y hy
  letI : Finite U := small.to_subtype
  have hit : ∀ X : U, ∃ n, X.val ∈ stageST d n := fun X => inc X.property
  choose depth ok using hit
  obtain ⟨N,bound⟩ := (Set.finite_range depth).bddAbove
  refine ⟨N+1,?_⟩
  rw [stageST]
  refine monoST d ?_ test
  intro X hx
  let v : U := ⟨X,hx⟩
  have le : depth v ≤ N := bound (Set.mem_range_self v)
  exact growsST d le (ok v)
#print axioms compactRankOR

end Sites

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

theorem balanceOR (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    let A := DependentOriginationEtaV158.Bracket.fork (.fork b c) d
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let L := markSX hc f x a b c (.fork d Z)
    let R := markSX hc f x (.fork a A) u v w
    let M := markSX hc f x (.fork a b) c d Z
    let N := markSX hc f x a (.fork A u) v w
    L/R = N/M ↔
      markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z * (M/N) =
      markSX hc f x a A u (.fork v w) / markSX hc f x a A (.fork u v) w * (N/M) := by
  intro A Z L R M N
  have h := faceCH hc f x low a A u v w
  rw [commH hc f x] at h
  rw [exchangeCH (commH hc f x)]
  have l := differenceEnds (commH hc f x) (faceCH hc f x low a b c d Z)
  have r := differenceEnds (commH hc f x) h.symm
  rw [← l,← r]
  change L/N = R/M ↔ L/M * (M/N) = R/N * (N/M)
  rw [div_mul_div_cancel,div_mul_div_cancel]
#print axioms balanceOR

def windowsOR (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+4 ≤ j → sourcesOR (prefix158 (site158 f) s (s+4) (by omega))
#print axioms windowsOR

theorem extendOR (run : windowsOR f i j) : windowsRK f i j :=
  fun s lo hi => rankOR _ (run s lo hi)
#print axioms extendOR

theorem ruleOR (run : windowsOR f i j) : rulePB hc f i j :=
  ruleRK hc f (extendOR f run)
#print axioms ruleOR

theorem shortOR (len : j < i+4) : rulePB hc f i j := by
  apply ruleOR hc f
  intro s lo hi
  omega
#print axioms shortOR

variable {I : Type} [Finite I]

theorem elevenOR (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (focus : focusF hc f x 11 χ) (no : ¬ visiblePL hc f x 11)
    {g : I → (Src x.s x.t x.le ⟶ Src x.s x.t x.le)}
    {s : ∀ t, g t ⟶ 𝟙 _} (h : coverFY g s) :
    ∃ t, (∃ y : CategoryTheory.Aut (g t), centralCT y ∧ orderOf y = 0) ∨
      ∃ y : CategoryTheory.Aut (g t), centralCT y ∧ orderOf y = 121 := by
  obtain ⟨φ,c,sep⟩ := sampleFY hc f x h
  let z := seed216 hc f x
  have det : ∀ n : ℕ, (∀ t, (φ t z)^n = 1) → (baseH hc f x z)^n = 1 := by
    intro n kill
    have e : z^n = 1 := by
      apply sep
      intro t
      rw [map_pow,map_one,kill]
    rw [← map_pow,e,map_one]
  obtain ⟨t,r⟩ := centralOR φ (baseH hc f x) z det (fun t => c t z)
    (squareCH hc f x 11 χ focus no)
  refine ⟨t,?_⟩
  exact r.imp_left (fun e => ⟨_,c t z,e⟩)
#print axioms elevenOR

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeOrbit
