import KUOS.Architecture.DependentOriginationEtaPrimeRelationPair
import Mathlib.Tactic.Ring

/-! Three-generator character tests, joint incidence and covers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeReadout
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
theorem affineRO (a b c p q r : ZMod 11) (nz : ¬ (a-b = 0 ∧ b-c = 0)) :
    (b-c)*(p-q) - (a-b)*(q-r) = 0 ↔
    ∃ k d : ZMod 11, p = a*k+d ∧ q = b*k+d ∧ r = c*k+d := by
  constructor
  · intro h
    obtain ⟨k,u,w⟩ := scalarRP (q-r) (p-q) (a-b) (b-c) nz (sub_eq_zero.mp h).symm
    refine ⟨k,q-b*k,?_,?_,?_⟩
    · calc
        p = (p-q)+q := by ring
        _ = _ := by rw [← u]; ring
    · ring
    calc
      r = q-(q-r) := by ring
      _ = _ := by rw [← w]; ring
  rintro ⟨k,d,h,l,m⟩
  rw [h,l,m]
  ring
#print axioms affineRO

theorem linearRO (a b c p q r : ZMod 11) (nz : ¬ (a-b = 0 ∧ b-c = 0))
    (s : a+b+c = 0) (t : p+q+r = 0) :
    (b-c)*(p-q) - (a-b)*(q-r) = 0 ↔
    ∃ k : ZMod 11, p = a*k ∧ q = b*k ∧ r = c*k := by
  rw [affineRO a b c p q r nz]
  constructor
  · rintro ⟨k,d,h,l,m⟩
    have e : 3*d = 0 := calc
      _ = (p+q+r)-(a+b+c)*k := by rw [h,l,m]; ring
      _ = 0 := by rw [s,t,zero_mul,sub_zero]
    have z := (zeroPD _ _ e).resolve_left (by decide)
    rw [z,add_zero] at h l m
    exact ⟨k,h,l,m⟩
  rintro ⟨k,h,l,m⟩
  exact ⟨k,0,by rw [add_zero,h],by rw [add_zero,l],by rw [add_zero,m]⟩
#print axioms linearRO

variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def readRO (ψ : charsR (viewBG v).range 11) (t : hullRC v) : ZMod 11 :=
  ψ.val (projectedBG v t)
#print axioms readRO

def valuesRO (ψ : charsR (viewBG v).range 11) : ZMod 11 × ZMod 11 × ZMod 11 :=
  let A := startRC v
  let R := shiftRC v
  (readRO v ψ A, readRO v ψ (R A), readRO v ψ (R (R A)))
#print axioms valuesRO

theorem evalRO (ψ : charsR (viewBG v).range 11) :
    let p := valuesRO v ψ
    readRO v ψ (pivotPW5 χ v) =
      (χ.val v.2.1 - χ.val v.2.2)*(p.1-p.2.1) -
      (χ.val v.1 - χ.val v.2.1)*(p.2.1-p.2.2) ∧
    readRO v ψ (diagPD v) = p.1+p.2.1+p.2.2 := by
  intro p
  constructor
  · unfold readRO pivotPW5
    dsimp only
    rw [map_div,map_pow,map_pow,map_div,map_div,map_div,diffSV,powerSV,powerSV,
      ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,diffSV,diffSV]
    rfl
  unfold readRO diagPD
  rw [map_mul,map_mul,ψ.property,ψ.property]
  rfl
#print axioms evalRO

theorem testRO (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    targetPR χ v ↔ ∀ ψ : charsR (viewBG v).range 11,
      let p := valuesRO v ψ
      (χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0 → p.1+p.2.1+p.2.2 = 0) →
      (χ.val v.2.1 - χ.val v.2.2)*(p.1-p.2.1) -
        (χ.val v.1 - χ.val v.2.1)*(p.2.1-p.2.2) = 0 := by
  rw [exactPW5 χ v plane]
  constructor
  · intro h ψ p kill
    by_contra nz
    obtain ⟨m,n⟩ := evalRO χ v ψ
    exact (separatePD χ v ab plane).mpr
      ⟨ψ,fun e => nz (m.symm.trans e),fun z => n.trans (kill z)⟩ h
  intro run
  by_contra no
  obtain ⟨ψ,nz,kill⟩ := (separatePD χ v ab plane).mp no
  obtain ⟨m,n⟩ := evalRO χ v ψ
  exact nz (m.trans (run ψ (fun z => n.symm.trans (kill z))))
#print axioms testRO

theorem distinctRO (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    ¬ (χ.val v.1 - χ.val v.2.1 = 0 ∧ χ.val v.2.1 - χ.val v.2.2 = 0) := by
  rintro ⟨u,w⟩
  have p := sub_eq_zero.mp u
  have q := sub_eq_zero.mp w
  obtain ⟨s,r⟩ := plane 0 1
  have h := rotatePR χ χ v p q (p.trans q).symm s
  have m : χ.val (viewBG v s) = 0 := congrArg Prod.fst r
  have n : χ.val s.val.2.1 = 1 := congrArg (fun z => z.2.1) r
  rw [m,n] at h
  exact (by decide : (0 : ZMod 11) ≠ 1) h
#print axioms distinctRO

theorem relationRO (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (ne : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 ≠ 0) :
    relationRP v ↔ ∀ ψ : charsR (viewBG v).range 11,
      let p := valuesRO v ψ
      ∃ k d : ZMod 11, p.1 = χ.val v.1*k+d ∧ p.2.1 = χ.val v.2.1*k+d ∧
        p.2.2 = χ.val v.2.2*k+d := by
  rw [← nonflatRP χ v ab plane ne,testRO χ v ab plane]
  constructor
  · intro h ψ
    exact (affineRO _ _ _ _ _ _ (distinctRO χ v plane)).mp (h ψ (fun z => (ne z).elim))
  intro h ψ _ _
  exact (affineRO _ _ _ _ _ _ (distinctRO χ v plane)).mpr (h ψ)
#print axioms relationRO

theorem skewRO (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (flat : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) :
    skewRP v ↔ ∀ ψ : charsR (viewBG v).range 11,
      let p := valuesRO v ψ
      p.1+p.2.1+p.2.2 = 0 → ∃ k : ZMod 11,
        p.1 = χ.val v.1*k ∧ p.2.1 = χ.val v.2.1*k ∧ p.2.2 = χ.val v.2.2*k := by
  rw [← flatRP χ v ab plane flat,testRO χ v ab plane]
  constructor
  · intro h ψ p z
    exact (linearRO _ _ _ _ _ _ (distinctRO χ v plane) flat z).mp (h ψ (fun _ => z))
  intro h ψ p z
  exact (linearRO _ _ _ _ _ _ (distinctRO χ v plane) flat (z flat)).mpr (h ψ (z flat))
#print axioms skewRO

theorem rotatedRO (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (ψ : charsR (viewBG v).range 11)
    (h : valuesRO v ψ = (χ.val v.2.1,χ.val v.2.2,χ.val v.1)) :
    ¬ targetPR χ v := by
  intro ok
  have e := (testRO χ v ab plane).mp ok ψ
  dsimp only at e
  rw [h] at e
  have k := e (fun z => by
    change χ.val v.2.1 + χ.val v.2.2 + χ.val v.1 = 0
    rw [add_comm _ (χ.val v.1),← add_assoc,z])
  have n := (normPW5 _ _ (distinctRO χ v plane)).1
  rw [sub_add_sub_cancel,neg_sub] at n
  exact n k
#print axioms rotatedRO

end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem glueRO (x : L) (S : Sieve x) (cov : S ∈ T x)
    (run : ∀ (y : L) (g : y ⟶ x), S g → localRP T y) : localRP T x := by
  intro U hx _ stay
  obtain ⟨y,g,hg,inside⟩ := (stay x hx).2 S cov
  have hy := inside y (𝟙 y) g (Category.id_comp g)
  obtain ⟨z,hz,r⟩ := run y g hg {z | z ∈ U ∧ Nonempty (z ⟶ y)}
    ⟨hy,⟨𝟙 y⟩⟩ (fun _ h => h.2) (restrictRP T y U stay)
  exact ⟨z,hz.1,r⟩
#print axioms glueRO

def stepRO (x : L) : Prop :=
  ∃ S : Sieve x, S ∈ T x ∧ ∀ (y : L) (g : y ⟶ x), S g →
    ∃ (z : L) (a : y ⟶ z) (b : z ⟶ x), a ≫ b = g ∧ localRP T z
#print axioms stepRO

theorem middleRO (x : L) : stepRO T x ↔ localRP T x := by
  constructor
  · rintro ⟨S,cov,run⟩ U hx _ stay
    obtain ⟨y,g,hg,inside⟩ := (stay x hx).2 S cov
    obtain ⟨z,a,b,e,ok⟩ := run y g hg
    obtain ⟨w,hw,r⟩ := ok {t | t ∈ U ∧ Nonempty (t ⟶ z)}
      ⟨inside z a b e,⟨𝟙 z⟩⟩ (fun _ h => h.2) (restrictRP T z U stay)
    exact ⟨w,hw.1,r⟩
  intro h
  exact ⟨⊤,T.top_mem x,fun _ g _ => ⟨x,g,𝟙 x,Category.comp_id g,h⟩⟩
#print axioms middleRO

theorem persistentRO (x : L) (bad : ¬ localRP T x) (S : Sieve x) (cov : S ∈ T x) :
    ∃ (y : L) (g : y ⟶ x), S g ∧ ∀ (z : L) (a : y ⟶ z) (b : z ⟶ x),
      a ≫ b = g → ¬ localRP T z := by
  by_contra no
  apply bad
  apply (middleRO T x).mp
  refine ⟨S,cov,?_⟩
  intro y g hg
  by_contra none
  exact no ⟨y,g,hg,fun z a b e ok => none ⟨z,a,b,e,ok⟩⟩
#print axioms persistentRO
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






theorem ruleRO (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    stepRO (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  exact (middleRO _ _).mp (sites s lo hi x)
#print axioms ruleRO

theorem actualRO (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    (∀ r s : ZMod 11, ∃ t, readingsRC χ V t = (r,s,-(r+s))) →
    ∀ ψ : charsR (viewBG V).range 11,
      valuesRO V ψ = (χ.val V.2.1,χ.val V.2.2,χ.val V.1) → ¬ targetPR χ V := by
  intro V plane
  exact rotatedRO χ V (commH hc f x) plane
#print axioms actualRO

open KUOS.Architecture.C60PolarDoubleCover

def incidencesRO (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∀ S : Set _, (∀ a, separateRC (CategoryTheory.Aut (F.toFunctor.obj a))
    KUOS.Architecture.C60PoleExchange.D5 → a ∈ S) →
    (∀ a, let G := CategoryTheory.Aut (F.toFunctor.obj a)
          separateRC G Cover →
          (∀ z : G, centralCT z → z^2 = 1 →
            (∀ b ∈ S, ∀ g : b ⟶ a, F.toFunctor.map g ≫ z.hom = F.toFunctor.map g) →
            (∀ b ∈ S, ∀ g : a ⟶ b, z.hom ≫ F.toFunctor.map g = F.toFunctor.map g) →
            z = 1) → a ∈ S) → ∀ a, a ∈ S
#print axioms incidencesRO

theorem naturalRO (x : Obs) (run : incidencesRO hc f x) : value209 hc f x = 1 := by
  let F := Face x.le x.extensionObj x.pointObj x.root
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  let S : Set _ := {a | evalCU F a z = 1}
  have all : ∀ a, a ∈ S := by
    apply run S
    · intro a sep
      exact singleRC sep _ (pointTD hc f x z a)
    intro a G sep test
    have c := pointTD hc f x z a
    apply test _ c (doubleRC sep _ c)
    · intro b hb g
      have e : w.app b = 𝟙 _ := congrArg Iso.hom (show evalCU F b z = 1 from hb)
      exact (w.naturality g).trans ((congrArg (fun t => t ≫ F.toFunctor.map g) e).trans
        (Category.id_comp _))
    intro b hb g
    have e : w.app b = 𝟙 _ := congrArg Iso.hom (show evalCU F b z = 1 from hb)
    exact (w.naturality g).symm.trans ((congrArg (fun t => F.toFunctor.map g ≫ t) e).trans
      (Category.comp_id _))
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  exact congrArg Iso.hom (show evalCU F a z = 1 from all a)
#print axioms naturalRO

theorem actionRO (run : ∀ x : Obs, incidencesRO hc f x) : rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  exact fun x => naturalRO hc f x (run x)
#print axioms actionRO

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeReadout
