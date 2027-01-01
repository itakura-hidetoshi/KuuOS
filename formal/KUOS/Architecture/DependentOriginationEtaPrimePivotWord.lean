import KUOS.Architecture.DependentOriginationEtaPrimeSlope

/-! A single rotation word, the sign obstruction and sieve boundaries.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimePivotWord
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

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)




def exitPW5 (x : L) : Prop :=
  ∀ U : Set L, x ∈ U → (∀ z, z ∈ U → ¬ reachablePC T z) →
    ∃ y ∈ U, ∃ S : Sieve y, S ∈ T y ∧ ∀ (w : L) (g : w ⟶ y), S g →
      ∃ (z : L) (a : w ⟶ z) (b : z ⟶ y), a ≫ b = g ∧ z ∉ U
#print axioms exitPW5

theorem boundaryPW5 (x : L) : coverLG T x ↔ exitPW5 T x := by
  constructor
  · intro h U hx bad
    let S : Sieve x := {
      arrows := fun {w} g => ∃ (z : L) (a : w ⟶ z) (b : z ⟶ x), a ≫ b = g ∧ z ∉ U
      downward_closed := by
        rintro w v g ⟨z,a,b,e,k⟩ c
        exact ⟨z,c ≫ a,b,by rw [Category.assoc,e],k⟩ }
    refine ⟨x,hx,S,?_,fun _ _ h => h⟩
    apply T.superset_covering _ ((sievePC T x).mp h)
    rw [Sieve.generate_le_iff]
    intro z b r
    exact ⟨z,𝟙 z,b,Category.id_comp b,fun hz => bad z hz r⟩
  intro h
  classical
  by_contra no
  obtain ⟨y,hy,S,cov,step⟩ := h {z | ¬ coverLG T z} no
    (fun z hz r => hz (leafPC T z r))
  obtain ⟨w,g,hg,k⟩ := (residualPC T y hy).2 S cov
  obtain ⟨z,a,b,e,outside⟩ := step w g hg
  exact outside (k z a b e)
#print axioms boundaryPW5

theorem rankPW5 {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
    (d : Change J T Cat.{u,u}) (run : ∀ x, exitPW5 T (d.val.obj x).as.unop.unop) :
    rankRK d := rankLG d (fun x => (boundaryPW5 T _).mpr (run x))
#print axioms rankPW5
end Sites

section Signs
open KUOS.Architecture.C60PolarDoubleCover
variable {H : Type u} [Group H]

theorem signPW5 (z : Cover) (c : centralCT z) : z = 1 ↔ z.neg = false := by
  have check : ∀ g : Cover, g * step = step * g → g * turn = turn * g →
      (g = 1 ↔ g.neg = false) := by decide +kernel
  exact check z (c step) (c turn)
#print axioms signPW5

theorem readPW5 (sep : separateRC H Cover) (z : H) (c : centralCT z) :
    z = 1 ↔ ∀ q : H →* Cover, Function.Surjective q → (q z).neg = false := by
  constructor
  · intro h q _
    rw [h,map_one]
    rfl
  intro h
  exact sep z (fun q s => (signPW5 _ (ontoRC q s z c)).mpr (h q s))
#print axioms readPW5

theorem commPW5 (sep : separateRC H Cover) (z : H) (c : centralCT z)
    (p q : H) (h : z = p*q/(q*p)) : z = 1 := by
  have check : ∀ a b : Cover, (a*b/(b*a)).neg = false := by decide +kernel
  apply (readPW5 sep z c).mpr
  intro f _
  rw [h,map_div,map_mul,map_mul]
  exact check _ _
#print axioms commPW5

theorem tenthPW5 (sep : separateRC H Cover) (g : H) : centralCT (g^10) := by
  have check : ∀ a b : Cover, a^10 * b = b * a^10 := by decide +kernel
  intro b
  apply div_eq_one.mp
  apply sep
  intro q _
  rw [map_div,map_mul,map_mul,map_pow]
  exact div_eq_one.mpr (check _ _)
#print axioms tenthPW5

theorem impossiblePW5 (sep : separateRC H Cover) (roots : rootsPS H)
    (q : H →* Cover) (onto : Function.Surjective q) : False := by
  obtain ⟨g,h⟩ := onto turn
  have c := tenthPW5 sep g
  obtain ⟨a,b,e⟩ := centralPS sep roots _ c
  have k := congrArg q (commPW5 sep _ c a b e)
  rw [map_pow,h,map_one] at k
  exact (by decide +kernel : turn^10 ≠ 1) k
#print axioms impossiblePW5

theorem trivialPW5 (sep : separateRC H Cover) : rootsPS H ↔ ∀ g : H, g = 1 := by
  constructor
  · intro r g
    exact sep g (fun q onto => (impossiblePW5 sep r q onto).elim)
  intro h z _ ne _
  exact (ne (h z)).elim
#print axioms trivialPW5
end Signs

section Word
variable {G : Type u} [Group G] (χ : charsR G 11) (v : G × G × G)

def pivotPW5 : hullRC v :=
  let d := startRC v / shiftRC v (startRC v)
  let x := χ.val v.1 - χ.val v.2.1
  let y := χ.val v.2.1 - χ.val v.2.2
  d ^ y.val / (shiftRC v d) ^ x.val
#print axioms pivotPW5

theorem normPW5 : ∀ x y : ZMod 11, ¬ (x = 0 ∧ y = 0) →
    y*y - x * (-(x+y)) ≠ 0 ∧ y * (-(x+y)) - x*x = -(y*y - x * (-(x+y))) := by
  decide +kernel
#print axioms normPW5

theorem readingsPW5 (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    ∃ b : ZMod 11, b ≠ 0 ∧ readingsRC χ v (pivotPW5 χ v) = (0,b,-b) := by
  let x := χ.val v.1 - χ.val v.2.1
  let y := χ.val v.2.1 - χ.val v.2.2
  have ne : ¬ (x = 0 ∧ y = 0) := by
    rintro ⟨h,k⟩
    have p : χ.val v.1 = χ.val v.2.1 := sub_eq_zero.mp h
    have q : χ.val v.2.1 = χ.val v.2.2 := sub_eq_zero.mp k
    obtain ⟨t,e⟩ := plane 0 1
    have r := rotatePR χ χ v p q (p.trans q).symm t
    have m : χ.val (viewBG v t) = 0 := congrArg Prod.fst e
    have n : χ.val t.val.2.1 = 1 := congrArg (fun a => a.2.1) e
    rw [m,n] at r
    exact (by decide : (0 : ZMod 11) ≠ 1) r
  obtain ⟨nz,last⟩ := normPW5 x y ne
  let d := startRC v / shiftRC v (startRC v)
  let R := shiftRC v
  let α := firstRC χ v
  have h₀ : α.val d = x := diffSV α _ _
  have h₁ : α.val (R d) = y := by
    unfold d
    rw [map_div,diffSV]
    rfl
  have h₂ : α.val (R (R d)) = -(x+y) := by
    unfold d x y
    rw [map_div,map_div,diffSV,sub_add_sub_cancel,neg_sub]
    rfl
  refine ⟨_,nz,Prod.ext ?_ (Prod.ext ?_ ?_)⟩
  · change α.val (d^y.val / (R d)^x.val) = 0
    rw [diffSV,powerSV,powerSV,ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,h₀,h₁,mul_comm,sub_self]
  · change α.val (R (d^y.val / (R d)^x.val)) = _
    rw [map_div,map_pow,map_pow,diffSV,powerSV,powerSV,ZMod.natCast_zmod_val,
      ZMod.natCast_zmod_val,h₁,h₂]
  change α.val (R (R (d^y.val / (R d)^x.val))) = _
  have three : R (R (R d)) = d := cubeBG v d
  rw [map_div,map_div,map_pow,map_pow,map_pow,map_pow,diffSV,powerSV,powerSV,
    ZMod.natCast_zmod_val,ZMod.natCast_zmod_val,three,h₂,h₀,last]
#print axioms readingsPW5

def silentPW5 : Prop :=
  ∃ s, viewBG v s = viewBG v (pivotPW5 χ v) ∧
    (secondPS χ v).val s = 0 ∧ (tailPS χ v).val s = 0
#print axioms silentPW5

theorem exactPW5 (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    targetPR χ v ↔ silentPW5 χ v := by
  obtain ⟨b,ne,r⟩ := readingsPW5 χ v plane
  let t := pivotPW5 χ v
  let β := secondPS χ v
  let δ := tailPS χ v
  have a : β.val t = b := congrArg (fun p => p.2.1) r
  have d : δ.val t = 0 :=
    (congrArg (fun p : ZMod 11 × ZMod 11 × ZMod 11 => p.2.1 + p.2.2) r).trans (add_neg_cancel b)
  constructor
  · rintro ⟨w,e,h⟩
    have m : β.val w = 1 := congrArg (fun p => p.2.1) h
    have n : δ.val w = 0 :=
      (congrArg (fun p : ZMod 11 × ZMod 11 × ZMod 11 => p.2.1 + p.2.2) h).trans (add_neg_cancel 1)
    refine ⟨t / w^b.val,?_,?_,?_⟩
    · rw [map_div,map_pow,e,one_pow,div_one]
    · change β.val (t / w^b.val) = 0
      rw [diffSV,powerSV,ZMod.natCast_zmod_val,m,mul_one,a,sub_self]
    change δ.val (t / w^b.val) = 0
    rw [diffSV,powerSV,n,mul_zero,d,sub_zero]
  rintro ⟨s,e,m,n⟩
  by_contra no
  have p : viewBG v (t / s) = 1 := by rw [map_div,div_eq_one.mpr e.symm]
  have z : δ.val (t / s) = 0 := by rw [diffSV,d,n,sub_zero]
  have k : β.val (t / s) = 0 := normalizePS χ v no _ p z
  rw [diffSV,a,m,sub_zero] at k
  exact ne k
#print axioms exactPW5

theorem transportPW5 (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y))) :
    ¬ silentPW5 χ v ↔ ∃ k : ZMod 11, ∃ ψ : charsR (viewBG v).range 11,
      compatiblePS χ v k ψ := by
  rw [← exactPW5 χ v plane,criterionPS]
#print axioms transportPW5

theorem rootPW5 (plane : ∀ x y : ZMod 11, ∃ t, readingsRC χ v t = (x,y,-(x+y)))
    (s : hullRC v) (h : viewBG v (pivotPW5 χ v) = viewBG v s ^ 11) : targetPR χ v := by
  apply (exactPW5 χ v plane).mpr
  have zero (β : charsR (hullRC v) 11) : β.val (s^11) = 0 := by
    rw [powerSV,show ((11 : ℕ) : ZMod 11) = 0 by decide,zero_mul]
  exact ⟨s^11,(map_pow _ _ _).trans h.symm,zero _,zero _⟩
#print axioms rootPW5
end Word

section Actual



variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true






theorem rulePW5 (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ x, exitPW5 (J (s+4))
      ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  exact rankPW5 _ _ (sites s lo hi)
#print axioms rulePW5

local notation "Br" => DependentOriginationEtaV158.Bracket

theorem distributedPW5 (x : Obs)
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
    (targetPR χ V ↔ silentPW5 χ V) ∧
    (¬ silentPW5 χ V ↔ ∃ k : ZMod 11, ∃ ψ : charsR (viewBG V).range 11,
      compatiblePS χ V k ψ) ∧
    (∀ s, viewBG V (pivotPW5 χ V) = viewBG V s ^ 11 → targetPR χ V) := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd
  obtain ⟨plane,_⟩ := distributedPC hc f x a b c d u v w χ
    t013 t023 t014 t024 t034 t015 t025 t035 t045 guards ha hb hd
  exact ⟨exactPW5 χ V plane,transportPW5 χ V plane,rootPW5 χ V plane⟩
#print axioms distributedPW5

def testsPW5 (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            ∀ q : G →* KUOS.Architecture.C60PolarDoubleCover.Cover, Function.Surjective q →
              (q (evalCU F (s i) (value209 hc f x))).neg = false)
#print axioms testsPW5

theorem actionPW5 (run : ∀ x : Obs, testsPW5 hc f x) : rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  intro x
  obtain ⟨I,s,span,h⟩ := run x
  apply detectDS _ s span
  intro a
  rcases h a with d|⟨d,r⟩
  · exact singleRC d _ (pointTD hc f x _ (s a))
  exact (readPW5 d _ (pointTD hc f x _ (s a))).mpr r
#print axioms actionPW5

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimePivotWord
