import KUOS.Architecture.DependentOriginationEtaPrimeReturn

/-! Character descent on the actual image. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeSlope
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

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)



def stagePS (D : L → L → Prop) (x : L) : Prop :=
  reachablePC T x ∨ ∃ S : Sieve x, S ∈ T x ∧
    ∀ (y : L) (g : y ⟶ x), S g → ∃ (z : L) (b : y ⟶ z) (c : z ⟶ x),
      b ≫ c = g ∧ (reachablePC T z ∨ D z x)
#print axioms stagePS

theorem middlePS (D : L → L → Prop) (run : ∀ x, stagePS T D x)
    (x : L) (a : Acc D x) : coverLG T x := by
  induction a with
  | intro x _ ih =>
    rcases run x with h|⟨S,cov,k⟩
    · exact leafPC T x h
    by_contra no
    obtain ⟨y,g,hg,hy⟩ := (residualPC T x no).2 S cov
    obtain ⟨z,b,c,e,r⟩ := k y g hg
    apply hy z b c e
    rcases r with h|h
    · exact leafPC T z h
    exact ih z h
#print axioms middlePS

theorem rankPS {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
    (d : Change J T Cat.{u,u}) (D : L → L → Prop) (run : ∀ x, stagePS T D x)
    (a : ∀ x, Acc D (d.val.obj x).as.unop.unop) : rankRK d :=
  rankLG d (fun x => middlePS T D run _ (a x))
#print axioms rankPS
end Sites

section Groups
variable {H B : Type u} [Group H] [Group B]

theorem squarePS (p q : H) (h : q*p = p⁻¹*q) : p^2 = p*q/(q*p) := by
  have m : p^2 * (q*p) = p*q := by
    rw [h,pow_two,← mul_assoc,mul_assoc p p p⁻¹,mul_inv_cancel,mul_one]
  rw [div_eq_mul_inv,← m,mul_assoc,mul_inv_cancel,mul_one]
#print axioms squarePS

def rootsPS (H : Type u) [Group H] : Prop :=
  ∀ z : H, centralCT z → z ≠ 1 → z^2 = 1 → ∃ p q : H, z = p^2 ∧ q*p = p⁻¹*q
#print axioms rootsPS

theorem centralPS (sep : separateRC H KUOS.Architecture.C60PolarDoubleCover.Cover)
    (k : rootsPS H) (z : H) (c : centralCT z) : ∃ p q : H, z = p*q/(q*p) := by
  by_cases h : z = 1
  · exact ⟨1,1,by rw [h,one_mul,div_one]⟩
  obtain ⟨p,q,e,m⟩ := k z c h (doubleRC sep z c)
  exact ⟨p,q,e.trans (squarePS p q m)⟩
#print axioms centralPS

theorem solvePS (a : ZMod 11) (h : a ≠ 0) : ∃ b : ZMod 11, b*a = 1 := by
  have s : ∀ x : ZMod 11, x ≠ 0 → ∃ y : ZMod 11, y*x = 1 := by decide +kernel
  exact s a h
#print axioms solvePS

variable (q : H →* B) (β δ : charsR H 11)

theorem slopePS (h : ∀ t, q t = 1 → δ.val t = 0 → β.val t = 0) :
    ∃ k : ZMod 11, ∀ t, q t = 1 → β.val t = k * δ.val t := by
  by_cases all : ∀ t, q t = 1 → δ.val t = 0
  · exact ⟨0,fun t e => (h t e (all t e)).trans (zero_mul _).symm⟩
  push Not at all
  obtain ⟨a,e,ne⟩ := all
  obtain ⟨b,hb⟩ := solvePS _ ne
  let u := a ^ b.val
  have qu : q u = 1 := by unfold u; rw [map_pow,e,one_pow]
  have du : δ.val u = 1 := by unfold u; rw [powerSV,ZMod.natCast_zmod_val,hb]
  refine ⟨β.val u,?_⟩
  intro t ht
  have m := h (t / u ^ (δ.val t).val)
    (by rw [map_div,map_pow,ht,qu,one_pow,div_one])
    (by rw [diffSV,powerSV,ZMod.natCast_zmod_val,du,mul_one,sub_self])
  rw [diffSV,powerSV,ZMod.natCast_zmod_val,sub_eq_zero,mul_comm] at m
  exact m
#print axioms slopePS

def adjustPS (k : ZMod 11) : charsR H 11 :=
  ⟨fun t => β.val t - k * δ.val t, fun a b => by
    dsimp only
    rw [β.property,δ.property,mul_add,add_sub_add_comm]⟩
#print axioms adjustPS

theorem descendPS (h : ∀ t, q t = 1 → β.val t = 0) :
    ∃ ψ : charsR q.range 11, ∀ t, ψ.val (q.rangeRestrict t) = β.val t := by
  have hit (x : q.range) : ∃ t, q t = x.val := x.property
  let r := fun x => Classical.choose (hit x)
  have hr (x : q.range) : q (r x) = x.val := Classical.choose_spec (hit x)
  have same (a b : H) (e : q a = q b) : β.val a = β.val b := by
    have k := h (a / b) (by rw [map_div,div_eq_one.mpr e])
    rwa [diffSV,sub_eq_zero] at k
  refine ⟨⟨fun x => β.val (r x),?_⟩,?_⟩
  · intro x y
    exact (same (r (x*y)) (r x * r y) (by rw [hr,map_mul,hr,hr]; rfl)).trans (β.property _ _)
  intro t
  exact same (r (q.rangeRestrict t)) t (hr _)
#print axioms descendPS
end Groups

section Rotation
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def secondPS : charsR (hullRC v) 11 :=
  ⟨fun t => χ.val t.val.2.1,fun _ _ => χ.property _ _⟩
#print axioms secondPS

def tailPS : charsR (hullRC v) 11 :=
  ⟨fun t => χ.val t.val.2.1 + χ.val t.val.2.2,fun a b => by
    change χ.val (a.val.2.1 * b.val.2.1) + χ.val (a.val.2.2 * b.val.2.2) = _
    rw [χ.property,χ.property,add_add_add_comm]⟩
#print axioms tailPS

theorem normalizePS (no : ¬ targetPR χ v) (t : hullRC v) (e : viewBG v t = 1)
    (d : (tailPS χ v).val t = 0) : (secondPS χ v).val t = 0 := by
  by_contra ne
  obtain ⟨k,h⟩ := solvePS _ ne
  let w := t ^ k.val
  have ew : viewBG v w = 1 := by unfold w; rw [map_pow,e,one_pow]
  have a : χ.val w.val.1 = 0 := (congrArg χ.val ew).trans (KUOS.Architecture.DependentOriginationEtaPrimeReturn.unitPR χ)
  have b : (secondPS χ v).val w = 1 := by
    unfold w
    rw [powerSV,ZMod.natCast_zmod_val,h]
  have c : (tailPS χ v).val w = 0 := by
    unfold w
    rw [powerSV,ZMod.natCast_zmod_val,d,mul_zero]
  change χ.val w.val.2.1 = 1 at b
  change χ.val w.val.2.1 + χ.val w.val.2.2 = 0 at c
  rw [b] at c
  have z : χ.val w.val.2.2 = -1 := by
    refine add_left_cancel (show (1 : ZMod 11) + χ.val w.val.2.2 = 1 + -1 from ?_)
    rw [c,add_neg_cancel]
  exact no ⟨w,ew,Prod.ext a (Prod.ext b z)⟩
#print axioms normalizePS

def compatiblePS (k : ZMod 11) (ψ : charsR (viewBG v).range 11) : Prop :=
  ∀ t, ψ.val (projectedBG v t) =
    χ.val t.val.2.1 - k * (χ.val t.val.2.1 + χ.val t.val.2.2)
#print axioms compatiblePS

theorem criterionPS : ¬ targetPR χ v ↔
    ∃ k : ZMod 11, ∃ ψ : charsR (viewBG v).range 11, compatiblePS χ v k ψ := by
  constructor
  · intro no
    obtain ⟨k,h⟩ := slopePS (viewBG v) (secondPS χ v) (tailPS χ v) (normalizePS χ v no)
    obtain ⟨ψ,r⟩ := descendPS (viewBG v) (adjustPS (secondPS χ v) (tailPS χ v) k)
      (fun t e => sub_eq_zero.mpr (h t e))
    exact ⟨k,ψ,r⟩
  rintro ⟨k,ψ,h⟩ ⟨w,e,r⟩
  have b : χ.val w.val.2.1 = 1 := congrArg (fun a => a.2.1) r
  have c : χ.val w.val.2.2 = -1 := congrArg (fun a => a.2.2) r
  have p : projectedBG v w = 1 := Subtype.ext e
  have z := h w
  rw [p,KUOS.Architecture.DependentOriginationEtaPrimeReturn.unitPR,b,c,add_neg_cancel,mul_zero,sub_zero] at z
  exact (by decide : (0 : ZMod 11) ≠ 1) z
#print axioms criterionPS

theorem pairPS (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (k : ZMod 11) (ψ : charsR (viewBG v).range 11) (h : compatiblePS χ v k ψ) :
    ∀ x y : ZMod 11, ∃ a : (viewBG v).range, χ.val a.val = x ∧ ψ.val a = y := by
  intro x y
  let b := y + k * (-x)
  obtain ⟨t,r⟩ := plane x b
  have e : χ.val t.val.2.1 = b := congrArg (fun a => a.2.1) r
  have f : χ.val t.val.2.2 = -(x+b) := congrArg (fun a => a.2.2) r
  refine ⟨projectedBG v t,congrArg Prod.fst r,?_⟩
  have m : b + -(x+b) = -x := by
    rw [add_comm x b,neg_add,← add_assoc,add_neg_cancel,zero_add]
  rw [h t,e,f,m]
  exact add_sub_cancel_right _ _
#print axioms pairPS

theorem gridPS (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (no : ¬ targetPR χ v) :
    ∃ k : ZMod 11, ∃ ψ : charsR (viewBG v).range 11, compatiblePS χ v k ψ ∧
      ∀ x y : ZMod 11, ∃ a : (viewBG v).range, χ.val a.val = x ∧ ψ.val a = y := by
  obtain ⟨k,ψ,h⟩ := (criterionPS χ v).mp no
  exact ⟨k,ψ,h,pairPS χ v plane k ψ h⟩
#print axioms gridPS

theorem quotientPS (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (no : ¬ targetPR χ v) :
    ∃ a : ZMod 11 × ZMod 11 → (viewBG v).range,
      ∀ i j, (∃ s : (viewBG v).range, a i / a j = s^11) → i = j := by
  classical
  obtain ⟨_,ψ,_,hit⟩ := gridPS χ v plane no
  let a := fun i : ZMod 11 × ZMod 11 => Classical.choose (hit i.1 i.2)
  have ha (i : ZMod 11 × ZMod 11) : χ.val (a i).val = i.1 ∧ ψ.val (a i) = i.2 :=
    Classical.choose_spec (hit i.1 i.2)
  refine ⟨a,?_⟩
  rintro i j ⟨s,e⟩
  have same (β : charsR (viewBG v).range 11) : β.val (a i) = β.val (a j) := by
    have r := congrArg β.val e
    rwa [diffSV,powerSV,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul,sub_eq_zero] at r
  let α : charsR (viewBG v).range 11 := ⟨fun t => χ.val t.val,fun _ _ => χ.property _ _⟩
  exact Prod.ext ((ha i).1.symm.trans ((same α).trans (ha j).1))
    ((ha i).2.symm.trans ((same ψ).trans (ha j).2))
#print axioms quotientPS
end Rotation
section Actual



variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true





theorem rulePS (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∃ D : K (s+4) → K (s+4) → Prop, (∀ z, stagePS (J (s+4)) D z) ∧
    ∀ x, Acc D
      ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  obtain ⟨D,run,h⟩ := sites s lo hi
  exact rankPS _ _ D run h
#print axioms rulePS

local notation "Br" => DependentOriginationEtaV158.Bracket

theorem distributedPS (x : Obs)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t)
    (χ : charsR (Joint hc f x.le x.root) 11)
    (t013 t023 t014 t024 t034 t015 t025 t035 t045 : ℕ) :
    let V := differencesRC hc f x a b c d u v w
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
    χ.val V.1 = (t012 : ZMod 11) - t123 →
    χ.val V.2.1 = (t234 : ZMod 11) - t345 →
    χ.val V.2.2 = (t045 : ZMod 11) - t015 →
    ¬ targetPR χ V →
    ∃ a : ZMod 11 × ZMod 11 → (viewBG V).range,
      ∀ i j, (∃ s : (viewBG V).range, a i / a j = s^11) → i = j := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd
  obtain ⟨plane,_⟩ := distributedPC hc f x a b c d u v w χ
    t013 t023 t014 t024 t034 t015 t025 t035 t045 guards ha hb hd
  exact quotientPS χ V plane
#print axioms distributedPS

def inputsPS (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            rootsPS G)
#print axioms inputsPS

theorem actionPS (run : ∀ x : Obs, inputsPS hc f x) : rulePB hc f i j := by
  apply KUOS.Architecture.DependentOriginationEtaPrimeReturn.actionPR hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,r⟩
  · exact Or.inl t
  exact Or.inr ⟨t,centralPS t r⟩
#print axioms actionPS

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeSlope
