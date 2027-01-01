import KUOS.Architecture.DependentOriginationEtaPrimeDiagonal

/-! Relations on consecutive rotation differences, joint incidence and local traps.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeRelationPair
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

theorem scalarRP (x y i j : ZMod 11) (nz : ¬ (i = 0 ∧ j = 0))
    (e : i*x = j*y) : ∃ k : ZMod 11, i*k = y ∧ j*k = x := by
  by_cases z : i = 0
  · obtain ⟨l,h⟩ := solvePS j (fun r => nz ⟨z,r⟩)
    refine ⟨l*x,?_,?_⟩
    · calc
        _ = l*(i*x) := by ring
        _ = y := by rw [e,← mul_assoc,h,one_mul]
    rw [← mul_assoc,mul_comm j,h,one_mul]
  obtain ⟨l,h⟩ := solvePS i z
  refine ⟨l*y,?_,?_⟩
  · rw [← mul_assoc,mul_comm i,h,one_mul]
  calc
    _ = l*(j*y) := by ring
    _ = x := by rw [← e,← mul_assoc,h,one_mul]
#print axioms scalarRP

theorem liftRP {H : Type u} [Group H] (A : H) (i k r : ℕ)
    (e : (i : ZMod 11) * k = r) :
    ∃ B : H, A^r = B^11 * (A^i)^k := by
  have eq : (((r : ℤ) - ↑(i*k) : ℤ) : ZMod 11) = 0 := by
    rw [Int.cast_sub,Int.cast_natCast,Int.cast_natCast,Nat.cast_mul,e,sub_self]
  obtain ⟨l,hl⟩ := (ZMod.intCast_zmod_eq_zero_iff_dvd _ 11).mp eq
  refine ⟨A^l,?_⟩
  have h : A ^ ((r : ℤ) - ↑(i*k)) = A ^ (((11 : ℕ) : ℤ) * l) :=
    congrArg (fun n : ℤ => A^n) hl
  rw [zpow_sub,zpow_natCast,zpow_natCast,pow_mul,mul_comm ((11 : ℕ) : ℤ),
    zpow_mul,zpow_natCast] at h
  rw [← div_eq_mul_inv] at h
  exact div_eq_iff_eq_mul.mp h
#print axioms liftRP

theorem combineRP {H : Type u} [CommGroup H] (A B T : H) (i j k r s : ℕ)
    (e : A^i / B^j = T^11)
    (m : (i : ZMod 11)*k = r) (n : (j : ZMod 11)*k = s) :
    ∃ t : H, A^r / B^s = t^11 := by
  obtain ⟨a,ha⟩ := liftRP A i k r m
  obtain ⟨b,hb⟩ := liftRP B j k s n
  refine ⟨a/b * T^k,?_⟩
  have eq : (A^i)^k / (B^j)^k = (T^k)^11 := by
    rw [← div_pow,e,← pow_mul,← pow_mul,mul_comm 11 k]
  rw [ha,hb,mul_div_mul_comm,eq,mul_pow,div_pow]
#print axioms combineRP

variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def diffRP : hullRC v := startRC v / shiftRC v (startRC v)
#print axioms diffRP

def relationRP : Prop :=
  ∃ (i j : ℕ) (t : hullRC v), ¬ ((i : ZMod 11) = 0 ∧ (j : ZMod 11) = 0) ∧
    viewBG v (diffRP v)^i / viewBG v (shiftRC v (diffRP v))^j = viewBG v t ^ 11
#print axioms relationRP

theorem rootRP (ab : ∀ a b : G, a*b=b*a) (rel : relationRP v) :
    ∃ t, viewBG v (pivotPW5 χ v) = viewBG v t ^ 11 := by
  letI : CommGroup G := { (inferInstance : Group G) with mul_comm := ab }
  obtain ⟨i,j,t,nz,e⟩ := rel
  let D := diffRP v
  let E := shiftRC v D
  let x := χ.val v.1 - χ.val v.2.1
  let y := χ.val v.2.1 - χ.val v.2.2
  have u : χ.val (viewBG v D) = x := diffSV χ v.1 v.2.1
  have w : χ.val (viewBG v E) = y := by
    unfold E D diffRP
    rw [map_div,map_div,diffSV]
    rfl
  change viewBG v D ^ i / viewBG v E ^ j = viewBG v t ^ 11 at e
  have h := congrArg χ.val e
  rw [diffSV,powerSV,powerSV,powerSV,u,w,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul] at h
  obtain ⟨k,m,n⟩ := scalarRP x y i j nz (sub_eq_zero.mp h)
  have eq : projectedBG v D ^ i / projectedBG v E ^ j = projectedBG v t ^ 11 :=
    Subtype.ext e
  obtain ⟨s,hs⟩ := combineRP (projectedBG v D) (projectedBG v E) (projectedBG v t) i j k.val y.val x.val eq
    (by rw [ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,m])
    (by rw [ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,n])
  obtain ⟨p,hp⟩ := s.property
  refine ⟨p,?_⟩
  change viewBG v (D^y.val / E^x.val) = _
  rw [map_div,map_pow,map_pow,hp]
  exact congrArg Subtype.val hs
#print axioms rootRP

theorem exactRP (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    (∃ t, viewBG v (pivotPW5 χ v) = viewBG v t ^ 11) ↔ relationRP v := by
  refine ⟨?_,rootRP χ v ab⟩
  rintro ⟨t,e⟩
  let x := χ.val v.1 - χ.val v.2.1
  let y := χ.val v.2.1 - χ.val v.2.2
  refine ⟨y.val,x.val,t,?_,?_⟩
  · rw [ZMod.natCast_zmod_val,ZMod.natCast_zmod_val]
    rintro ⟨u,w⟩
    have p := sub_eq_zero.mp w
    have q := sub_eq_zero.mp u
    obtain ⟨s,r⟩ := plane 0 1
    have h := rotatePR χ χ v p q (p.trans q).symm s
    have m : χ.val (viewBG v s) = 0 := congrArg Prod.fst r
    have n : χ.val s.val.2.1 = 1 := congrArg (fun z => z.2.1) r
    rw [m,n] at h
    exact (by decide : (0 : ZMod 11) ≠ 1) h
  rw [← map_pow,← map_pow,← map_div]
  exact e
#print axioms exactRP

theorem nonflatRP (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (ne : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 ≠ 0) :
    targetPR χ v ↔ relationRP v :=
  (nonflatPD χ v ab plane ne).trans (exactRP χ v ab plane)
#print axioms nonflatRP

def skewRP : Prop :=
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  ∃ i j k : ℤ, viewBG v (A^i * B^j * C^k) = 1 ∧
    ¬ ((i : ZMod 11) = k ∧ (j : ZMod 11) = k)
#print axioms skewRP

theorem flatRP (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (flat : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) :
    targetPR χ v ↔ skewRP v := by
  let A := startRC v
  let B := shiftRC v A
  let C := shiftRC v B
  let a := χ.val v.1
  let b := χ.val v.2.1
  let c := χ.val v.2.2
  have read (β : charsR (hullRC v) 11) (i j k : ℤ) :
      β.val (A^i * B^j * C^k) = (i : ZMod 11)*β.val A + j*β.val B + k*β.val C := by
    rw [β.property,β.property,intPD,intPD,intPD]
  constructor
  · rintro ⟨t,e,r⟩
    obtain ⟨i,j,k,h⟩ := normalPD v ab t
    change t = A^i * B^j * C^k at h
    refine ⟨i,j,k,by change viewBG v (A^i * B^j * C^k) = 1; rw [← h,e],?_⟩
    rintro ⟨u,w⟩
    have m : (secondPS χ v).val t = 1 := congrArg (fun z => z.2.1) r
    rw [h,read,u,w,← mul_add,← mul_add] at m
    change (k : ZMod 11)*(b+c+a) = 1 at m
    change a+b+c = 0 at flat
    rw [add_comm _ a,← add_assoc,flat,mul_zero] at m
    exact (by decide : (0 : ZMod 11) ≠ 1) m
  rintro ⟨i,j,k,e,nz⟩
  let t := A^i * B^j * C^k
  have ne : ¬ (a-b = 0 ∧ b-c = 0) := by
    rintro ⟨u,w⟩
    have p := sub_eq_zero.mp u
    have q := sub_eq_zero.mp w
    obtain ⟨s,r⟩ := plane 0 1
    have h := rotatePR χ χ v p q (p.trans q).symm s
    have m : χ.val (viewBG v s) = 0 := congrArg Prod.fst r
    have n : χ.val s.val.2.1 = 1 := congrArg (fun z => z.2.1) r
    rw [m,n] at h
    exact (by decide : (0 : ZMod 11) ≠ 1) h
  by_contra no
  have h₀ : χ.val t.val.1 = 0 := (congrArg χ.val e).trans (zeroSV χ)
  have d := flatPC χ v flat t
  rw [h₀,zero_add] at d
  have h₁ := normalizePS χ v no t e d
  have h₂ : χ.val t.val.2.2 = 0 := by
    change χ.val t.val.2.1 = 0 at h₁
    rwa [h₁,zero_add] at d
  let γ : charsR (hullRC v) 11 := ⟨fun s => χ.val s.val.2.2,fun _ _ => χ.property _ _⟩
  obtain ⟨p,q,_⟩ := kernelPD a b c i j k ne
    ((read (firstRC χ v) i j k).symm.trans h₀)
    ((read (secondPS χ v) i j k).symm.trans h₁)
    ((read γ i j k).symm.trans h₂)
  exact nz ⟨p,q⟩
#print axioms flatRP

theorem diagonalRP (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (flat : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0) :
    skewRP v ↔ ∃ (t : hullRC v) (d : ℤ),
      viewBG v (pivotPW5 χ v) = viewBG v t ^ 11 * viewBG v (diagPD v) ^ d := by
  rw [← flatRP χ v ab plane flat,exactPW5 χ v plane,classifyPD χ v ab plane]
  constructor
  · rintro ⟨t,d,_,e⟩
    exact ⟨t,d,e⟩
  rintro ⟨t,d,e⟩
  exact ⟨t,d,Or.inr flat,e⟩
#print axioms diagonalRP

theorem splitRP (ab : ∀ a b : G, a*b=b*a)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    targetPR χ v ↔ if χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0 then skewRP v
      else relationRP v := by
  split
  · exact flatRP χ v ab plane ‹_›
  exact nonflatRP χ v ab plane ‹_›
#print axioms splitRP

theorem transferRP (ab : ∀ a b : G, a*b=b*a) (ψ : charsR G 11)
    (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (other : ∀ x y : ZMod 11, ∃ t, readingsRC ψ v t = (x,y,-(x+y)))
    (same : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0 ↔
      ψ.val v.1 + ψ.val v.2.1 + ψ.val v.2.2 = 0) :
    silentPW5 χ v ↔ silentPW5 ψ v := by
  rw [← exactPW5 χ v plane,← exactPW5 ψ v other,splitRP χ v ab plane,splitRP ψ v ab other]
  by_cases h : χ.val v.1 + χ.val v.2.1 + χ.val v.2.2 = 0
  · rw [if_pos h,if_pos (same.mp h)]
  rw [if_neg h,if_neg (mt same.mpr h)]
#print axioms transferRP
end Algebra

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

theorem restrictRP (x : L) (U : Set L) (stay : persistsFT T U) :
    persistsFT T {y | y ∈ U ∧ Nonempty (y ⟶ x)} := by
  rintro y ⟨hy,⟨p⟩⟩
  refine ⟨(stay y hy).1,?_⟩
  intro S cov
  obtain ⟨w,g,hg,h⟩ := (stay y hy).2 S cov
  exact ⟨w,g,hg,fun z a b e => ⟨h z a b e,⟨b ≫ p⟩⟩⟩
#print axioms restrictRP

def localRP (x : L) : Prop :=
  ∀ U : Set L, x ∈ U → (∀ y ∈ U, Nonempty (y ⟶ x)) → persistsFT T U →
    ∃ z ∈ U, reachablePC T z
#print axioms localRP

theorem exitRP (x : L) : exitPW5 T x ↔ localRP T x := by
  constructor
  · intro e U hx _ stay
    by_contra no
    refine (trapPD T x).mpr ?_ e
    exact ⟨U,hx,fun z hz h => no ⟨z,hz,h⟩,stay⟩
  intro run
  apply escapePD T x
  intro U hx stay
  obtain ⟨z,hz,r⟩ := run {y | y ∈ U ∧ Nonempty (y ⟶ x)}
    ⟨hx,⟨𝟙 x⟩⟩ (fun _ h => h.2) (restrictRP T x U stay)
  exact ⟨z,hz.1,r⟩
#print axioms exitRP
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






theorem ruleRP (sites : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    localRP (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply rulePW5 hc f
  intro s lo hi x
  exact (exitRP _ _).mpr (sites s lo hi x)
#print axioms ruleRP

theorem actualRP (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) :
    let V := differencesRC hc f x a b c d u v w
    (∀ r s : ZMod 11, ∃ t, readingsRC χ V t = (r,s,-(r+s))) →
    (targetPR χ V ↔ if χ.val V.1 + χ.val V.2.1 + χ.val V.2.2 = 0 then skewRP V
      else relationRP V) := by
  intro V plane
  exact splitRP χ V (commH hc f x) plane
#print axioms actualRP

theorem pathRP (x : Obs) (low : shorterPB hc f x.s x.t)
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
    ∀ i j : ℕ, ¬ ((i : ZMod 11) = 0 ∧ (j : ZMod 11) = 0) →
      (L/M)^i = (M/N)^j → ∃ t, viewBG V (pivotPW5 χ V) = viewBG V t ^ 11 := by
  intro V A Z B L M N i j nz h
  obtain ⟨r,s,t⟩ := cutsTD hc f x low a b c d u v w
  have e : V.1 = L := r
  have f₁ : V.2.1 = M := s
  have f₂ : V.2.2 = N := t
  apply rootRP χ V (commH hc f x)
  refine ⟨i,j,1,nz,?_⟩
  rw [map_one,one_pow]
  apply div_eq_one.mpr
  change (V.1 / V.2.1)^i = (V.2.1 / V.2.2)^j
  rw [e,f₁,f₂,h]
#print axioms pathRP

open KUOS.Architecture.C60PolarDoubleCover

def fanRP (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
           (separateRC G Cover ∧ ∀ z : G, centralCT z → z^2 = 1 →
             (∀ b, separateRC (CategoryTheory.Aut (F.toFunctor.obj b)) KUOS.Architecture.C60PoleExchange.D5 →
               ∀ g : b ⟶ s i, F.toFunctor.map g ≫ z.hom = F.toFunctor.map g) → z = 1)
#print axioms fanRP

theorem naturalRP (x : Obs) (run : fanRP hc f x) : testsPW5 hc f x := by
  let F := Face x.le x.extensionObj x.pointObj x.root
  let z := value209 hc f x
  let w := z.hom.toNatTrans
  obtain ⟨I,s,span,h⟩ := run
  refine ⟨I,s,span,?_⟩
  intro i
  rcases h i with d|⟨cover,test⟩
  · exact Or.inl d
  refine Or.inr ⟨cover,?_⟩
  have c := pointTD hc f x z (s i)
  apply (readPW5 cover _ c).mp
  apply test _ c (doubleRC cover _ c)
  intro b sep g
  have hb : w.app b = 𝟙 _ :=
    congrArg Iso.hom (singleRC sep _ (pointTD hc f x z b))
  exact (w.naturality g).trans ((congrArg (fun t => t ≫ F.toFunctor.map g) hb).trans
    (Category.id_comp _))
#print axioms naturalRP

theorem actionRP (run : ∀ x : Obs, fanRP hc f x) : rulePB hc f i j :=
  actionPW5 hc f (fun x => naturalRP hc f x (run x))
#print axioms actionRP

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeRelationPair
