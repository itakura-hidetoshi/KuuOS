import KUOS.Architecture.DependentOriginationEtaPrimePatch

/-! Persistent site obstructions, finite permutation lists and small rotation images.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeFront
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

section Sites
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)
local notation "Endo" => Pseudofunctor (Index L) (Index L)

def chartFT (y : L) : Prop :=
  ∃ (B H : Endo) (p : B ⟶ Pseudofunctor.id _) (q : B ⟶ H),
    legBG T p ∧ legBG T q ∧ admissible (H.comp (rep (H.obj ⟨op (op y)⟩).as)) T
#print axioms chartFT

theorem pointFT (y : L) (h : pointDS T y) : chartFT T y := by
  let E : Endo := Pseudofunctor.id _
  have idLeg : legBG T (𝟙 E) := by
    intro i
    let x := i.as.unop.unop
    change Mono (𝟙 x) ∧ Sieve.generate (Presieve.ofArrows (fun _ : Unit => x)
      (fun _ => 𝟙 x)) ∈ T x
    refine ⟨inferInstance,?_⟩
    have eq : Sieve.generate (Presieve.ofArrows (fun _ : Unit => x) (fun _ => 𝟙 x)) = ⊤ :=
      Sieve.id_mem_iff_eq_top.mp (Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ()))
    rw [eq]
    exact T.top_mem _
  refine ⟨E,E,𝟙 E,𝟙 E,idLeg,idLeg,?_⟩
  change admissible ((Pseudofunctor.id (Index L)).comp (rep (op (op y)))) T
  rw [leftIdentityEq]
  exact pointSV T (objectsOG T) y h
#print axioms pointFT

def legsFT (x : L) : Presieve x := fun {y} _ => chartFT T y
#print axioms legsFT

theorem coverFT (x : L) : patchPT T x ↔ Sieve.generate (legsFT T x) ∈ T x := by
  constructor
  · rintro ⟨I,D,g,cov,h⟩
    apply T.superset_covering _ cov
    rw [Sieve.generate_le_iff]
    rintro y a ⟨i⟩
    exact Sieve.le_generate _ _ _ (h i)
  intro h
  let I := Σ y : L, {g : y ⟶ x // legsFT T x g}
  refine ⟨I,fun i => i.1,fun i => i.2.val,?_,fun i => i.2.property⟩
  apply T.superset_covering _ h
  rw [Sieve.generate_le_iff]
  intro y g hg
  exact Sieve.le_generate _ _ _ (Presieve.ofArrows.mk (show I from ⟨y,g,hg⟩))
#print axioms coverFT

theorem glueFT (x : L) (S : Sieve x) (cov : S ∈ T x)
    (h : ∀ {y} (g : y ⟶ x), S g → patchPT T y) : patchPT T x := by
  apply (coverFT T x).mpr
  refine @T.transitive' x S cov (Sieve.generate (legsFT T x)) ?_
  intro y g hg
  apply T.superset_covering _ ((coverFT T y).mp (h g hg))
  rw [Sieve.generate_le_iff]
  intro z a ha
  change Sieve.generate (legsFT T x) (a ≫ g)
  exact Sieve.le_generate _ _ _ ha
#print axioms glueFT

def persistsFT (U : Set L) : Prop :=
  ∀ x ∈ U, ¬ chartFT T x ∧ ∀ S : Sieve x, S ∈ T x →
    ∃ (y : L) (g : y ⟶ x), S g ∧ ∀ (z : L) (b : y ⟶ z) (c : z ⟶ x), b ≫ c = g → z ∈ U
#print axioms persistsFT

theorem residualFT : persistsFT T {x | ¬ patchPT T x} := by
  intro x hx
  constructor
  · intro h
    apply hx
    apply (coverFT T x).mpr
    have eq : Sieve.generate (legsFT T x) = ⊤ := by
      apply Sieve.id_mem_iff_eq_top.mp
      apply Sieve.le_generate
      exact h
    rw [eq]
    exact T.top_mem _
  intro S cov
  by_contra no
  apply hx
  apply (coverFT T x).mpr
  refine @T.transitive' x S cov (Sieve.generate (legsFT T x)) ?_
  intro y g hg
  by_contra miss
  apply no
  refine ⟨y,g,hg,?_⟩
  intro z b c eq ok
  apply miss
  rw [← eq]
  apply T.superset_covering _ (T.pullback_stable b ((coverFT T z).mp ok))
  intro w a ha
  have le : Sieve.generate (legsFT T z) ≤ (Sieve.generate (legsFT T x)).pullback c := by
    rw [Sieve.generate_le_iff]
    intro t d hd
    change Sieve.generate (legsFT T x) (d ≫ c)
    exact Sieve.le_generate _ _ _ hd
  change Sieve.generate (legsFT T x) (a ≫ b ≫ c)
  rw [← Category.assoc]
  exact le (a ≫ b) ha
#print axioms residualFT

def escapesFT (x : L) : Prop := ∀ U : Set L, persistsFT T U → x ∉ U
#print axioms escapesFT

theorem automaticFT (x : L) (h : escapesFT T x) : patchPT T x := by
  by_contra miss
  exact h _ (residualFT T) miss
#print axioms automaticFT

theorem exactFT (x : L) : patchPT T x ↔ escapesFT T x := by
  refine ⟨?_,automaticFT T x⟩
  intro h U u hx
  obtain ⟨y,g,hg,locked⟩ := (u _ hx).2 _ ((coverFT T x).mp h)
  let S : Sieve x := {
    arrows := fun {w} a => ∃ (z : L) (b : w ⟶ z) (c : z ⟶ x), b ≫ c = a ∧ chartFT T z
    downward_closed := by
      intro w t a ha d
      obtain ⟨z,b,c,rfl,k⟩ := ha
      exact ⟨z,d ≫ b,c,Category.assoc _ _ _,k⟩ }
  have le : Sieve.generate (legsFT T x) ≤ S := by
    rw [Sieve.generate_le_iff]
    intro w a ha
    exact ⟨w,𝟙 w,a,Category.id_comp _,ha⟩
  obtain ⟨z,b,c,e,k⟩ := le g hg
  exact (u _ (locked z b c e)).1 k
#print axioms exactFT

theorem infiniteFT {U : Set L} (h : persistsFT T U) (x : L) (hx : x ∈ U) :
    ∃ a : ℕ → L, a 0 = x ∧ ∀ n, a n ∈ U ∧ properOG L (a (n+1)) (a n) := by
  classical
  have step (z : U) : ∃ y : U, properOG L y.val z.val := by
    have miss : ¬ pointDS T z.val := fun q => (h _ z.property).1 (pointFT T _ q)
    unfold pointDS at miss
    push Not at miss
    obtain ⟨S,cov,ne⟩ := miss
    obtain ⟨y,g,hg,hy⟩ := (h _ z.property).2 S cov
    refine ⟨⟨y,hy y (𝟙 y) g (Category.id_comp g)⟩,g,?_⟩
    rintro ⟨b,e⟩
    apply ne
    apply Sieve.id_mem_iff_eq_top.mp
    rw [← e]
    exact S.downward_closed hg b
  let a : ℕ → U := Nat.rec ⟨x,hx⟩ (fun _ z => Classical.choose (step z))
  exact ⟨fun n => (a n).val,rfl,fun n => ⟨(a n).property,Classical.choose_spec (step (a n))⟩⟩
#print axioms infiniteFT

theorem pathFT (x : L)
    (hit : ∀ a : ℕ → L, a 0 = x → (∀ n, properOG L (a (n+1)) (a n)) →
      ∃ n, chartFT T (a n)) : escapesFT T x := by
  intro U h hx
  obtain ⟨a,e,k⟩ := infiniteFT T h x hx
  obtain ⟨n,p⟩ := hit a e (fun n => (k n).2)
  exact (h _ (k n).1).1 p
#print axioms pathFT

variable {T} {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem rankFT (d : Change J T Cat.{u,u})
    (h : ∀ x, escapesFT T (d.val.obj x).as.unop.unop) : rankRK d :=
  rankPT d (fun x => automaticFT T _ (h x))
#print axioms rankFT

end Sites

section Lists
variable {G : Type*} [Group G]

theorem commonFT {U : Type*} [Finite U] (l r : U → List G)
    (h : ∀ u, (l u).Perm (r u)) :
    ∃ w : List G, w.prod = 1 ∧ ∀ u, ∃ v, w.Perm v ∧
      w.prod / v.prod = (l u).prod / (r u).prod := by
  classical
  letI := Fintype.ofFinite U
  suffices aux : ∀ S : Finset U, ∃ w : List G, w.prod = 1 ∧ ∀ u ∈ S, ∃ v,
      w.Perm v ∧ w.prod / v.prod = (l u).prod / (r u).prod by
    obtain ⟨w,e,k⟩ := aux Finset.univ
    exact ⟨w,e,fun u => k u (Finset.mem_univ _)⟩
  intro S
  induction S using Finset.induction_on with
  | empty => exact ⟨[],rfl,by simp⟩
  | @insert a S _ ih =>
    obtain ⟨w,e,k⟩ := ih
    let b := l a ++ [(l a).prod⁻¹]
    have eb : b.prod = 1 := by simp [b]
    refine ⟨b ++ w,by rw [List.prod_append,eb,e,one_mul],?_⟩
    intro u hu
    rcases Finset.mem_insert.mp hu with eq|mem
    · subst u
      refine ⟨(r a ++ [(l a).prod⁻¹]) ++ w,((h a).append_right _).append_right _,?_⟩
      simp [b,e,div_eq_mul_inv,mul_inv_rev]
    obtain ⟨v,p,q⟩ := k u mem
    refine ⟨b ++ v,p.append_left _,?_⟩
    rw [List.prod_append,eb,one_mul,List.prod_append,eb,one_mul,q]
#print axioms commonFT

end Lists

section Inputs
variable {A B : Cat.{u,u}} (F : A ⟶ B) (a : A)

def swapsFT : Prop :=
  ∃ (I : Type u) (b : I → A) (g : ∀ i, b i ⟶ a),
    Finite (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))) ∧
    (∀ t w : CategoryTheory.Aut (F.toFunctor.obj a),
      (∀ i, F.toFunctor.map (g i) ≫ t.hom = F.toFunctor.map (g i) ≫ w.hom) → t = w) ∧
    ∀ u : ∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i)),
      ∃ p q : CategoryTheory.Aut (F.toFunctor.obj a), ∀ i,
        F.toFunctor.map (g i) ≫ (p*q/(q*p)).hom = (u i).hom ≫ F.toFunctor.map (g i)
#print axioms swapsFT

theorem liftFT {I : Type u} (b : I → A) (g : ∀ i, b i ⟶ a)
    (fin : Finite (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))))
    (joint : ∀ t w : CategoryTheory.Aut (F.toFunctor.obj a),
      (∀ i, F.toFunctor.map (g i) ≫ t.hom = F.toFunctor.map (g i) ≫ w.hom) → t = w)
    (split : ∀ i, ∀ z : CategoryTheory.Aut (F.toFunctor.obj (b i)),
      ∃ p q : CategoryTheory.Aut (F.toFunctor.obj (b i)), z = p*q/(q*p))
    (lift : (∀ i, CategoryTheory.Aut (F.toFunctor.obj (b i))) →*
      CategoryTheory.Aut (F.toFunctor.obj a))
    (act : ∀ u, ∀ i, F.toFunctor.map (g i) ≫ (lift u).hom =
      (u i).hom ≫ F.toFunctor.map (g i)) : swapsFT F a := by
  classical
  refine ⟨I,b,g,fin,joint,?_⟩
  intro u
  choose p q eq using fun i => split i (u i)
  have e : u = p*q/(q*p) := funext eq
  refine ⟨lift p,lift q,?_⟩
  intro i
  have k : lift u = lift p * lift q / (lift q * lift p) := by
    rw [e,map_div,map_mul,map_mul]
  rw [← k]
  exact act u i
#print axioms liftFT

theorem listFT (h : swapsFT F a) : incomingPT F a := by
  classical
  obtain ⟨I,b,g,fin,joint,k⟩ := h
  letI := fin
  choose p q eq using k
  obtain ⟨w,_,move⟩ := commonFT (fun u => [p u,q u]) (fun u => [q u,p u])
    (fun _ => List.Perm.swap _ _ [])
  refine ⟨I,b,g,w,joint,?_⟩
  intro u
  obtain ⟨v,j,e⟩ := move u
  simp only [List.prod_cons,List.prod_nil,mul_one] at e
  refine ⟨v,j,?_⟩
  intro i
  rw [e]
  exact eq u i
#print axioms listFT

theorem wordFT (h : swapsFT F a) (z : CategoryTheory.Aut F) :
    evalCU F a z ∈ wordsBG (CategoryTheory.Aut (F.toFunctor.obj a)) :=
  incomingWordPT F a (listFT F a h) z
#print axioms wordFT

end Inputs

section Orbit
variable {G : Type u} [Group G] (v : G × G × G)

theorem stableFT (χ : charsR G 11) (inj : Function.Injective (viewBG v))
    [Finite (viewBG v).range] (small : Nat.card (viewBG v).range < 121) :
    ∀ a, (firstRC χ v).val a = 0 → (firstRC χ v).val (shiftRC v a) = 0 := by
  apply gridOG _ _ (projectedBG v) small
  · intro a b h
    rw [inj (show viewBG v a = viewBG v b from congrArg Subtype.val h)]
  intro a b h
  exact congrArg χ.val (show viewBG v a = viewBG v b from congrArg Subtype.val h)
#print axioms stableFT

theorem powersFT (y : G) (n : ℕ) (a : y^n ∈ spanPT v) (b : y^(n+1) ∈ spanPT v) :
    y ∈ spanPT v := by
  have h := (spanPT v).mul_mem ((spanPT v).inv_mem a) b
  rwa [pow_succ,inv_mul_cancel_left] at h
#print axioms powersFT

end Orbit

section Actual


variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
local notation "Face" => face183 hc f
set_option backward.isDefEq.respectTransparency true




theorem ruleFT (sites : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ x, escapesFT (J (s+4)) ((prefix158 (site158 f) s (s+4) (by omega)).val.obj x).as.unop.unop) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  exact rankFT _ (sites s lo hi)
#print axioms ruleFT

local notation "Br" => DependentOriginationEtaV158.Bracket

theorem generateFT (x : Obs)
    (V : Joint hc f x.le x.root × Joint hc f x.le x.root × Joint hc f x.le x.root)
    (step : ∀ {p q r : ℕ} (a : Br x.s p) (b : Br p q) (c : Br q r) (d : Br r x.t),
      ∃ n : ℕ, (markSX hc f x a b c d)^n ∈ spanPT V ∧
        (markSX hc f x a b c d)^(n+1) ∈ spanPT V) :
    Function.Surjective (viewBG V) := by
  apply (seedsPT hc f x V).mpr
  intro p q r a b c d
  obtain ⟨n,h,k⟩ := step a b c d
  exact powersFT V _ n h k
#print axioms generateFT

theorem distributedFT (x : Obs)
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
    ∀ [Finite (viewBG V).range], Nat.card (viewBG V).range < 121 →
      ¬ Function.Injective (viewBG V) := by
  intro V t012 t123 t124 t134 t234 t125 t135 t235 t145 t245 t345 m012 m013 m023 m123 m014 m024 m124 m034 m134 m234 m015 m025 m125 m035 m135 m235 m045 m145 m245 m345 guards ha hb hd fin small inj
  let r := shiftRC V
  let z := startRC V
  exact excludeOG (firstRC χ V) r (stableFT V χ inj small) z (r z) (r (r z))
    rfl rfl (Subtype.ext (threeRC V)) t013 t023 t014 t024 t034 t015 t025 t035 t045
    guards ha hb hd
#print axioms distributedFT

def inputsFT (x : Obs) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    ∀ i, let G := CategoryTheory.Aut (F.toFunctor.obj (s i))
         separateRC G KUOS.Architecture.C60PoleExchange.D5 ∨
          (separateRC G KUOS.Architecture.C60PolarDoubleCover.Cover ∧
            swapsFT F (s i))
#print axioms inputsFT

theorem inputRuleFT (run : ∀ x : Obs, inputsFT hc f x) : rulePB hc f i j := by
  apply arrowsRulePT hc f
  intro x
  obtain ⟨I,s,h,k⟩ := run x
  refine ⟨I,s,h,?_⟩
  intro a
  rcases k a with t|⟨t,u⟩
  · exact Or.inl t
  exact Or.inr ⟨t,listFT _ _ u⟩
#print axioms inputRuleFT

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeFront
