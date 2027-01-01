import KUOS.Architecture.DependentOriginationEtaPrimeReadout

/-! Offset rotation tests, incidence boundaries and infinite residual paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeOffset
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

theorem generatedOF (α β : charsR (hullRC v) 11)
    (h₀ : α.val (startRC v) = β.val (startRC v))
    (h₁ : α.val (shiftRC v (startRC v)) = β.val (shiftRC v (startRC v)))
    (h₂ : α.val (shiftRC v (shiftRC v (startRC v))) =
      β.val (shiftRC v (shiftRC v (startRC v)))) :
    ∀ t, α.val t = β.val t := by
  have eq (x : G × G × G) (hx : x ∈ hullRC v) :
      α.val ⟨x,hx⟩ = β.val ⟨x,hx⟩ := by
    unfold hullRC at hx
    induction hx using Subgroup.closure_induction with
    | mem x hx =>
      simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hx
      rcases hx with rfl|rfl|rfl
      · exact h₀
      · exact h₁
      exact h₂
    | one => exact (zeroSV α).trans (zeroSV β).symm
    | mul x y hx hy ih jh =>
      change α.val (⟨x,hx⟩ * ⟨y,hy⟩) = β.val (⟨x,hx⟩ * ⟨y,hy⟩)
      rw [α.property,β.property,ih,jh]
    | inv x hx ih =>
      change α.val ((⟨x,hx⟩ : hullRC v)⁻¹) = β.val ((⟨x,hx⟩ : hullRC v)⁻¹)
      rw [← one_div,diffSV,diffSV,zeroSV,zeroSV,ih]
  exact fun t => eq t.val t.property
#print axioms generatedOF

def restrictOF : charsR (viewBG v).range 11 :=
  ⟨fun t => χ.val t.val,fun _ _ => χ.property _ _⟩
#print axioms restrictOF

def offsetOF (d : ZMod 11) : Prop :=
  ∃ ψ : charsR (viewBG v).range 11,
    valuesRO v ψ = (χ.val v.2.1+d,χ.val v.2.2+d,χ.val v.1+d)
#print axioms offsetOF

theorem correctedOF (k : ZMod 11) :
    offsetOF χ v (-(k*(χ.val v.1+χ.val v.2.1+χ.val v.2.2))) ↔
    ∃ ψ : charsR (viewBG v).range 11, ∀ t : hullRC v,
      readRO v ψ t = χ.val t.val.2.1 -
        k*(χ.val t.val.1+χ.val t.val.2.1+χ.val t.val.2.2) := by
  let a := χ.val v.1
  let b := χ.val v.2.1
  let c := χ.val v.2.2
  let d := -(k*(a+b+c))
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  have e₀ : b+d = b-k*(a+b+c) := (sub_eq_add_neg _ _).symm
  have e₁ : c+d = c-k*(b+c+a) := by unfold d; ring
  have e₂ : a+d = a-k*(c+a+b) := by unfold d; ring
  constructor
  · rintro ⟨ψ,h⟩
    let α : charsR (hullRC v) 11 := ⟨readRO v ψ, fun s t => by
      unfold readRO
      rw [map_mul,ψ.property]⟩
    let δ : charsR (hullRC v) 11 := ⟨fun t => χ.val t.val.1 +
      (χ.val t.val.2.1 + χ.val t.val.2.2),fun s t => by
        change (firstRC χ v).val (s*t) + (tailPS χ v).val (s*t) =
          (firstRC χ v).val s + (tailPS χ v).val s +
          ((firstRC χ v).val t + (tailPS χ v).val t)
        rw [(firstRC χ v).property,(tailPS χ v).property,add_add_add_comm]⟩
    let β := adjustPS (secondPS χ v) δ k
    have r₀ : α.val A = b+d := congrArg Prod.fst h
    have r₁ : α.val B = c+d := congrArg (fun z => z.2.1) h
    have r₂ : α.val C = a+d := congrArg (fun z => z.2.2) h
    have m : α.val A = β.val A := by
      change α.val A = b-k*(a+(b+c))
      rw [← add_assoc,r₀,e₀]
    have n : α.val B = β.val B := by
      change α.val B = c-k*(b+(c+a))
      rw [← add_assoc,r₁,e₁]
    have p : α.val C = β.val C := by
      change α.val C = a-k*(c+(a+b))
      rw [← add_assoc,r₂,e₂]
    refine ⟨ψ,fun t => ?_⟩
    rw [add_assoc]
    exact generatedOF v α β m n p t
  rintro ⟨ψ,h⟩
  exact ⟨ψ,Prod.ext ((h A).trans e₀.symm)
    (Prod.ext ((h B).trans e₁.symm) ((h C).trans e₂.symm))⟩
#print axioms correctedOF

theorem witnessOF :
    ¬ targetPR χ v ↔ ∃ k : ZMod 11,
      offsetOF χ v (-(k*(χ.val v.1+χ.val v.2.1+χ.val v.2.2))) := by
  constructor
  · intro no
    obtain ⟨k,ψ,h⟩ := (criterionPS χ v).mp no
    refine ⟨k,(correctedOF χ v k).mpr ⟨adjustPS ψ (restrictOF χ v) k,?_⟩⟩
    intro t
    change ψ.val (projectedBG v t) - k*χ.val t.val.1 = _
    rw [h t]
    ring
  rintro ⟨k,w⟩ ⟨t,e,r⟩
  obtain ⟨ψ,h⟩ := (correctedOF χ v k).mp w
  have a : χ.val t.val.1 = 0 := congrArg Prod.fst r
  have b : χ.val t.val.2.1 = 1 := congrArg (fun p => p.2.1) r
  have c : χ.val t.val.2.2 = -1 := congrArg (fun p => p.2.2) r
  have u : projectedBG v t = 1 := Subtype.ext e
  have z := h t
  unfold readRO at z
  rw [u,zeroSV,a,b,c,zero_add,add_neg_cancel,mul_zero,sub_zero] at z
  exact (by decide : (0 : ZMod 11) ≠ 1) z
#print axioms witnessOF

theorem flatOF (h : χ.val v.1+χ.val v.2.1+χ.val v.2.2 = 0) :
    ¬ targetPR χ v ↔ offsetOF χ v 0 := by
  rw [witnessOF]
  constructor
  · rintro ⟨k,w⟩
    rwa [h,mul_zero,neg_zero] at w
  intro w
  exact ⟨0,by rw [zero_mul,neg_zero]; exact w⟩
#print axioms flatOF

theorem freeOF (h : χ.val v.1+χ.val v.2.1+χ.val v.2.2 ≠ 0) :
    ¬ targetPR χ v ↔ ∃ d, offsetOF χ v d := by
  rw [witnessOF]
  constructor
  · rintro ⟨k,w⟩
    exact ⟨_,w⟩
  rintro ⟨d,w⟩
  obtain ⟨l,e⟩ := solvePS _ h
  refine ⟨-d*l,?_⟩
  rwa [mul_assoc,e,mul_one,neg_neg]
#print axioms freeOF

theorem uniqueOF (ψ φ : charsR (viewBG v).range 11)
    (h : valuesRO v ψ = valuesRO v φ) : ψ = φ := by
  let lift (p : charsR (viewBG v).range 11) : charsR (hullRC v) 11 :=
    ⟨readRO v p,fun s t => by unfold readRO; rw [map_mul,p.property]⟩
  have eq := generatedOF v (lift ψ) (lift φ) (congrArg Prod.fst h)
    (congrArg (fun z => z.2.1) h) (congrArg (fun z => z.2.2) h)
  apply Subtype.ext
  funextNode a
  obtain ⟨t,rfl⟩ := ontoBG v a
  exact eq t
#print axioms uniqueOF

theorem interpolateOF {d e : ZMod 11} (hd : offsetOF χ v d) (he : offsetOF χ v e)
    (ne : d ≠ e) : ∀ z, offsetOF χ v z := by
  obtain ⟨ψ,h⟩ := hd
  obtain ⟨φ,g⟩ := he
  obtain ⟨l,u⟩ := solvePS (d-e) (sub_ne_zero.mpr ne)
  intro z
  let k := (d-z)*l
  have step (x : ZMod 11) : x+d-k*((x+d)-1*(x+e)) = x+z := calc
    _ = x+d-(d-z)*(l*(d-e)) := by unfold k; ring
    _ = _ := by rw [u]; ring
  let τ := adjustPS ψ (adjustPS ψ φ 1) k
  have eq (t : hullRC v) (x : ZMod 11) (m : readRO v ψ t = x+d)
      (n : readRO v φ t = x+e) : readRO v τ t = x+z := by
    change readRO v ψ t - k*(readRO v ψ t - 1*readRO v φ t) = _
    rw [m,n,step]
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  refine ⟨τ,Prod.ext ?_ (Prod.ext ?_ ?_)⟩
  · exact eq A _ (congrArg Prod.fst h) (congrArg Prod.fst g)
  · exact eq B _ (congrArg (fun p => p.2.1) h) (congrArg (fun p => p.2.1) g)
  exact eq C _ (congrArg (fun p => p.2.2) h) (congrArg (fun p => p.2.2) g)
#print axioms interpolateOF

theorem skewOF (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (flat : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) :
    ¬ skewRP v ↔ offsetOF χ v 0 := by
  rw [← flatRP χ v ab plane flat,flatOF χ v flat]
#print axioms skewOF

theorem relationOF (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (ne : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 ≠ 0) :
    ¬ relationRP v ↔ ∃ d, offsetOF χ v d := by
  rw [← nonflatRP χ v ab plane ne,freeOF χ v ne]
#print axioms relationOF
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def pathOF (S : ∀ y : L, Sieve y) (x : L) : Prop :=
  ∃ p : ℕ → L, p 0 = x ∧ (∀ n, ¬ reachablePC T (p n)) ∧
    ∀ n, ∃ g : p (n+1) ⟶ p n, S (p n) g ∧
      ∀ (z : L) (a : p (n+1) ⟶ z) (b : z ⟶ p n), a ≫ b = g → ¬ localRP T z
#print axioms pathOF

theorem infiniteOF (S : ∀ y : L, Sieve y) (cov : ∀ y, S y ∈ T y) (x : L) :
    ¬ localRP T x ↔ pathOF T S x := by
  constructor
  · intro bad
    let B := {y : L // ¬ localRP T y}
    have step (y : B) : ∃ w : B, ∃ g : w.val ⟶ y.val, S y.val g ∧
        ∀ (z : L) (a : w.val ⟶ z) (b : z ⟶ y.val), a ≫ b = g → ¬ localRP T z := by
      obtain ⟨w,g,hg,h⟩ := persistentRO T y.val y.property (S y.val) (cov y.val)
      exact ⟨⟨w,h w (𝟙 w) g (Category.id_comp g)⟩,g,hg,h⟩
    let nextNode : B → B := fun y => Classical.choose (step y)
    let p : ℕ → B := Nat.rec (motive := fun _ => B) ⟨x,bad⟩ (fun _ y => nextNode y)
    refine ⟨fun n => (p n).val,rfl,?_,fun n => Classical.choose_spec (step (p n))⟩
    intro n h
    exact (p n).property ((exitRP T _).mp ((boundaryPW5 T _).mp (leafPC T _ h)))
  rintro ⟨p,h,_,run⟩
  obtain ⟨g,_,step⟩ := run 0
  rw [← h]
  exact step _ g (𝟙 _) (Category.comp_id g)
#print axioms infiniteOF

theorem stopOF (S : ∀ y : L, Sieve y) (cov : ∀ y, S y ∈ T y) (x : L)
    (hit : ∀ p : ℕ → L, p 0 = x → (∀ n, ∃ g : p (n+1) ⟶ p n, S (p n) g) →
      ∃ n, reachablePC T (p n)) : localRP T x := by
  by_contra bad
  obtain ⟨p,h,no,run⟩ := (infiniteOF T S cov x).mp bad
  obtain ⟨n,r⟩ := hit p h (fun n => by obtain ⟨g,hg,_⟩ := run n; exact ⟨g,hg⟩)
  exact no n r
#print axioms stopOF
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






theorem ruleOF (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    let y := ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop
    ∃ S : ∀ z : K (s+4), Sieve z, (∀ z, S z ∈ J (s+4) z) ∧
      ∀ p : ℕ → K (s+4), p 0 = y → (∀ n, ∃ g : p (n+1) ⟶ p n, S (p n) g) →
        ∃ n, reachablePC (J (s+4)) (p n)) : rulePB hc f i j := by
  apply ruleRP hc f
  intro s lo hi x
  obtain ⟨S,cov,hit⟩ := sites s lo hi x
  exact stopOF _ S cov _ hit
#print axioms ruleOF

theorem actualOF (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    ¬ targetPR χ V ↔ ∃ k : ZMod 11,
      offsetOF χ V (-(k*(χ.val V.1+χ.val V.2.1+χ.val V.2.2))) := by
  intro V
  exact witnessOF χ V
#print axioms actualOF

open KUOS.Architecture.C60PolarDoubleCover
def boundaryOF (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∀ U : Set _, U.Nonempty →
    ∃ a ∈ U, let G := CategoryTheory.Aut (F.toFunctor.obj a)
      separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
      (separateRC G Cover ∧ ∀ z : G, centralCT z → z^2 = 1 → z ≠ 1 →
        (∃ b ∉ U, ∃ g : b ⟶ a, F.toFunctor.map g ≫ z.hom ≠ F.toFunctor.map g) ∨
        (∃ b ∉ U, ∃ g : a ⟶ b, z.hom ≫ F.toFunctor.map g ≠ F.toFunctor.map g))
#print axioms boundaryOF

theorem incidenceOF (x : Obs) (run : boundaryOF hc f x) : incidencesRO hc f x := by
  classical
  intro S seed step a
  by_contra ha
  obtain ⟨y,hy,h⟩ := run {b | b ∉ S} ⟨a,ha⟩
  apply hy
  rcases h with d|⟨cover,test⟩
  · exact seed y d
  apply step y cover
  intro z c sq incoming outgoing
  by_contra ne
  rcases test z c sq ne with ⟨b,hb,g,no⟩|⟨b,hb,g,no⟩
  · exact no (incoming b (Classical.byContradiction hb) g)
  exact no (outgoing b (Classical.byContradiction hb) g)
#print axioms incidenceOF

theorem actionOF (run : ∀ x : Obs, boundaryOF hc f x) : rulePB hc f i j :=
  actionRO hc f (fun x => incidenceOF hc f x (run x))
#print axioms actionOF

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeOffset
