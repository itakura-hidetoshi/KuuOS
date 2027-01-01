import KUOS.Architecture.DependentOriginationEtaPrimeTriad

/-! Descent on sites, movement of marks and central orders on joint probes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeDescentSites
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

section Sites
open KUOS.Architecture.DependentOriginationEtaV116 (monoTest)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV14
variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def principalDS : Prop :=
  ∀ x : L, ∀ S : Sieve x, S ∈ T x → ∃ (y : L) (g : y ⟶ x),
    S = Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => g))
#print axioms principalDS

def pointDS (x : L) : Prop := ∀ S : Sieve x, S ∈ T x → S = ⊤
#print axioms pointDS

theorem factorDS (x : L) (hx : pointDS T x) {y z : L} (g : y ⟶ z)
    (cov : Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => g)) ∈ T z)
    (a : x ⟶ z) : ∃ b : x ⟶ y, b ≫ g = a := by
  have top := hx _ (T.pullback_stable a cov)
  have h := Sieve.id_mem_iff_eq_top.mpr top
  change Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => g)) (𝟙 x ≫ a) at h
  rw [Category.id_comp] at h
  obtain ⟨_,b,_,⟨i⟩,eq⟩ := h
  exact ⟨b,eq⟩
#print axioms factorDS

/-- The Yoneda chart at an irreducible point works on all principal mono covers. -/
theorem representedDS (pr : principalDS T)
    (mono : ∀ {y z : L} (g : y ⟶ z), Mono g) (x : L) (hx : pointDS T x) :
    admissible (rep (op (op x))) T := by
  classical
  intro Z
  apply Pseudofunctor.IsStack.of_isStackFor
  intro z S h
  obtain ⟨y,g,rfl⟩ := pr z S h
  letI : Mono g := mono g
  apply (monoTest _ g).mpr
  let i := op (op x)
  let back (a : i ⟶ op (op z)) : i ⟶ op (op y) :=
    (Classical.choose (factorDS T x hx g h a.unop.unop)).op.op
  have right (a : i ⟶ op (op z)) : back a ≫ g.op.op = a :=
    congrArg (fun t : x ⟶ z => t.op.op) (Classical.choose_spec (factorDS T x hx g h a.unop.unop))
  have left (a : i ⟶ op (op y)) : back (a ≫ g.op.op) = a := by
    have e : (back (a ≫ g.op.op)).unop.unop ≫ g = a.unop.unop ≫ g :=
      congrArg (fun t => t.unop.unop) (right (a ≫ g.op.op))
    exact congrArg (fun t : x ⟶ y => t.op.op) ((cancel_mono g).mp e)
  let F := (rep i).map g.op.op.toLoc
  let V : (rep i).obj ⟨op (op z)⟩ ⟶ (rep i).obj ⟨op (op y)⟩ :=
    (Discrete.functor (fun a => Discrete.mk (back a))).toCatHom
  let e := Bicategory.Equivalence.mkOfAdjointifyCounit (f := F) (g := V)
    (repCatIso (fun a => congrArg Discrete.mk (left a).symm))
    (repCatIso (fun a => congrArg Discrete.mk (right a)))
  exact (densityPre e Z).isEquivalence_functor
#print axioms representedDS

/-- Count predecessor objects, without choosing representatives of isomorphism classes. -/
theorem measureDS [Finite L] (thin : ∀ a b : L, Subsingleton (a ⟶ b)) :
    ∃ m : L → ℕ, ∀ x : L, ∀ S : Sieve x, S ≠ ⊤ →
      ∀ {y : L} (g : y ⟶ x), S g → m y < m x := by
  classical
  letI := Fintype.ofFinite L
  let predSet (x : L) := Finset.univ.filter (fun z : L => Nonempty (z ⟶ x))
  refine ⟨fun x => (predSet x).card,?_⟩
  intro x S bad y g hg
  apply Finset.card_lt_card
  constructor
  · intro z hz
    obtain ⟨a⟩ := (Finset.mem_filter.mp hz).2
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,⟨a ≫ g⟩⟩
  intro le
  have h : x ∈ predSet x := Finset.mem_filter.mpr ⟨Finset.mem_univ _,⟨𝟙 x⟩⟩
  obtain ⟨a⟩ := (Finset.mem_filter.mp (le h)).2
  apply bad
  apply Sieve.id_mem_iff_eq_top.mp
  rw [(thin x x).elim (𝟙 x) (a ≫ g)]
  exact S.downward_closed hg a
#print axioms measureDS

theorem descentDS [Finite L] (thin : ∀ a b : L, Subsingleton (a ⟶ b))
    (pr : principalDS T) : ∀ x : L, coveredTD T x := by
  obtain ⟨m,lt⟩ := measureDS (L := L) thin
  have mono : ∀ {y z : L} (g : y ⟶ z), Mono g := by
    intro y z g
    exact ⟨by intros; exact (thin _ _).elim _ _⟩
  intro x
  refine buildTD T (fun y z => m y < m z) ?_ x ((measure m).wf.apply x)
  intro z bad
  have miss : ¬ pointDS T z := fun h => bad (representedDS T pr mono z h)
  unfold pointDS at miss
  push Not at miss
  obtain ⟨S,cov,ne⟩ := miss
  exact ⟨S,cov,lt z S ne⟩
#print axioms descentDS

variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
theorem rankDS [Finite L] (thin : ∀ a b : L, Subsingleton (a ⟶ b))
    (pr : principalDS T) (d : Change J T Cat.{u,u}) : rankRK d :=
  rankCU d (Or.inl ((canonicalTD d).mpr (fun _ => descentDS T thin pr _)))
#print axioms rankDS

/-- Finitely many representatives suffice. Parallel arrows and automorphisms are retained. -/
def skeletonDS (L : Type u) [Category.{u} L] : Prop :=
  ∃ (I : Type u) (_ : Finite I) (s : I → L), ∀ x : L, ∃ i, Nonempty (s i ≅ x)
#print axioms skeletonDS

theorem finiteEndDS (fin : ∀ x : L, Finite (x ⟶ x))
    (mono : ∀ {y z : L} (g : y ⟶ z), Mono g) (x : L) (g : x ⟶ x) :
    ∃ f : x ⟶ x, f ≫ g = 𝟙 x := by
  letI := fin x
  letI := mono g
  have inj : Function.Injective (fun f : x ⟶ x => f ≫ g) :=
    fun _ _ eq => (cancel_mono g).mp eq
  exact Finite.surjective_of_injective inj (𝟙 x)
#print axioms finiteEndDS

theorem skeletonMeasureDS (sk : skeletonDS L)
    (split : ∀ (x : L) (g : x ⟶ x), ∃ f : x ⟶ x, f ≫ g = 𝟙 x) :
    ∃ m : L → ℕ, ∀ x : L, ∀ S : Sieve x, S ≠ ⊤ →
      ∀ {y : L} (g : y ⟶ x), S g → m y < m x := by
  classical
  obtain ⟨I,fin,s,cover⟩ := sk
  letI : Finite I := fin
  letI := Fintype.ofFinite I
  let P (x : L) := Finset.univ.filter (fun i : I => Nonempty (s i ⟶ x))
  refine ⟨fun x => (P x).card,?_⟩
  intro x S bad y g hg
  apply Finset.card_lt_card
  constructor
  · intro i hi
    obtain ⟨a⟩ := (Finset.mem_filter.mp hi).2
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,⟨a ≫ g⟩⟩
  intro le
  obtain ⟨i,⟨e⟩⟩ := cover x
  have hi : i ∈ P x := Finset.mem_filter.mpr ⟨Finset.mem_univ _,⟨e.hom⟩⟩
  obtain ⟨a⟩ := (Finset.mem_filter.mp (le hi)).2
  obtain ⟨b,hb⟩ := split x ((e.inv ≫ a) ≫ g)
  apply bad
  apply Sieve.id_mem_iff_eq_top.mp
  rw [← hb]
  exact S.downward_closed (S.downward_closed hg (e.inv ≫ a)) b
#print axioms skeletonMeasureDS

theorem skeletonRankDS (sk : skeletonDS L) (fin : ∀ x : L, Finite (x ⟶ x))
    (mono : ∀ {y z : L} (g : y ⟶ z), Mono g)
    (pr : principalDS T) (d : Change J T Cat.{u,u}) : rankRK d := by
  obtain ⟨m,lt⟩ := skeletonMeasureDS sk (finiteEndDS fin mono)
  apply rankTD
  refine ⟨fun y z => m y < m z,?_,fun x => (measure m).wf.apply _⟩
  intro z bad
  have miss : ¬ pointDS T z := fun h => bad (representedDS T pr mono z h)
  unfold pointDS at miss
  push Not at miss
  obtain ⟨S,cov,ne⟩ := miss
  exact ⟨S,cov,lt z S ne⟩
#print axioms skeletonRankDS

end Sites

section Probes
variable {A B : Cat.{u,u}} (F : A ⟶ B) {I : Type u} (s : I → A)

/-- A set can be enlarged at a point tested jointly by incoming and outgoing arrows. -/
def stepDS (S : Set A) (a : A) : Prop :=
  ∀ t : F.toFunctor.obj a ⟶ F.toFunctor.obj a,
    (∀ b ∈ S, ∀ g : b ⟶ a, F.toFunctor.map g ≫ t = F.toFunctor.map g) →
    (∀ b ∈ S, ∀ g : a ⟶ b, t ≫ F.toFunctor.map g = F.toFunctor.map g) → t = 𝟙 _
#print axioms stepDS

def spansDS : Prop :=
  ∀ S : Set A, (∀ i, s i ∈ S) → (∀ a, stepDS F S a → a ∈ S) → ∀ a, a ∈ S
#print axioms spansDS

theorem epiDS (S : Set A) {a b : A} (hb : b ∈ S) (g : b ⟶ a)
    [Epi (F.toFunctor.map g)] : stepDS F S a := by
  intro t incoming _
  exact (cancel_epi (F.toFunctor.map g)).mp ((incoming b hb g).trans (Category.comp_id _).symm)
#print axioms epiDS

theorem monoDS (S : Set A) {a b : A} (hb : b ∈ S) (g : a ⟶ b)
    [Mono (F.toFunctor.map g)] : stepDS F S a := by
  intro t _ outgoing
  exact (cancel_mono (F.toFunctor.map g)).mp ((outgoing b hb g).trans (Category.id_comp _).symm)
#print axioms monoDS

theorem detectDS (run : spansDS F s) (z : CategoryTheory.Aut F)
    (seen : ∀ i, evalCU F (s i) z = 1) : z = 1 := by
  let w := z.hom.toNatTrans
  let S : Set A := {a | w.app a = 𝟙 _}
  have base : ∀ i, s i ∈ S := fun i => congrArg Iso.hom (seen i)
  have close : ∀ a, stepDS F S a → a ∈ S := by
    intro a test
    apply test (w.app a)
    · intro b hb g
      change w.app b = 𝟙 _ at hb
      exact (w.naturality g).trans ((congrArg (fun t => t ≫ F.toFunctor.map g) hb).trans
        (Category.id_comp _))
    intro b hb g
    change w.app b = 𝟙 _ at hb
    exact (w.naturality g).symm.trans ((congrArg (fun t => F.toFunctor.map g ≫ t) hb).trans
      (Category.comp_id _))
  apply Iso.ext
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  exact run S base close a
#print axioms detectDS

theorem jointDS (run : spansDS F s) (x y : CategoryTheory.Aut F)
    (seen : ∀ i, evalCU F (s i) x = evalCU F (s i) y) : x = y := by
  apply div_eq_one.mp
  apply detectDS F s run
  intro i
  rw [map_div]
  exact div_eq_one.mpr (seen i)
#print axioms jointDS

/-- Only the selected points need finite periods, with no prescribed bound. -/
theorem finiteDS [Finite I] (run : spansDS F s) (z : CategoryTheory.Aut F)
    (nz : ∀ i, orderOf (evalCU F (s i) z) ≠ 0) : orderOf z ≠ 0 := by
  intro inf
  rcases infiniteFY (fun i => evalCU F (s i)) (jointDS F s run) z inf with ⟨i,h⟩|unb
  · exact nz i h
  obtain ⟨m,hm⟩ := (Set.finite_range (fun i => orderOf (evalCU F (s i) z))).bddAbove
  obtain ⟨i,hi⟩ := unb m
  exact (not_lt_of_ge (hm (Set.mem_range_self i))) hi
#print axioms finiteDS

/-- Exact prime powers localize even on infinite spanning families. -/
theorem localDS (run : spansDS F s) (z : CategoryTheory.Aut F)
    (p k : ℕ) (hp : Nat.Prime p) (nz : orderOf z ≠ 0) (d : p^(k+1) ∣ orderOf z)
    (cent : ∀ i, centralCT (evalCU F (s i) z)) :
    ∃ i, ∃ y : CategoryTheory.Aut (F.toFunctor.obj (s i)), centralCT y ∧ orderOf y = p^(k+1) := by
  obtain ⟨i,t⟩ := powerFY (fun i => evalCU F (s i)) (jointDS F s run) z p k hp nz d
  have up := (periodFY (fun i => evalCU F (s i)) (jointDS F s run) z _).mp (dvd_refl _) i
  refine ⟨i,?_⟩
  rcases extractCT _ (cent i) _ t with zero|hit
  · rw [zero,zero_dvd_iff] at up
    exact (nz up).elim
  exact hit
#print axioms localDS
theorem repsDS (sk : skeletonDS A) : ∃ (D : Type u) (_ : Finite D) (r : D → A), spansDS F r := by
  obtain ⟨D,fin,r,cov⟩ := sk
  refine ⟨D,fin,r,?_⟩
  intro S hs close a
  obtain ⟨i,⟨e⟩⟩ := cov a
  exact close a (epiDS F S (hs i) e.hom)
#print axioms repsDS

theorem repsFiniteDS (sk : skeletonDS A) (z : CategoryTheory.Aut F)
    (nz : ∀ a, orderOf (evalCU F a z) ≠ 0) : orderOf z ≠ 0 := by
  obtain ⟨D,fin,r,h⟩ := repsDS F sk
  letI := fin
  exact finiteDS F r h z (fun i => nz _)
#print axioms repsFiniteDS

end Probes

section Rotation
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Obs" => Sample209 hc f i j
local notation "Joint" => joint199
set_option backward.isDefEq.respectTransparency true

theorem converseDS (a b c : ZMod 11) :
    (∃ r : ZMod 11, r*a = b ∧ r*b = c ∧ r*c = a) ↔ a = b ∧ b = c := by
  constructor
  · rintro ⟨r,u,v,w⟩
    exact cycleTD a b c r u v w
  rintro ⟨rfl,rfl⟩
  exact ⟨1,one_mul _,one_mul _,one_mul _⟩
#print axioms converseDS

/-- Read the common multiplier from a transported group element before taking differences. -/
theorem readDS (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (kill : ∀ z ∈ (baseH hc f x).ker, χ.val z = 0)
    {n : ℕ} {t a c : Joint hc f x.le x.root} (h : slipTD hc f x n t a c) :
    χ.val c = (n : ZMod 11)*χ.val a + χ.val t := by
  have power : ∀ k : ℕ, χ.val (a^k) = (k : ZMod 11)*χ.val a := by
    intro k
    induction k with
    | zero =>
      rw [pow_zero,Nat.cast_zero,zero_mul]
      exact vanishC χ 1 ⟨1,by rw [one_pow]⟩
    | succ k ih => rw [pow_succ,χ.property,ih,Nat.cast_succ,add_mul,one_mul]
  obtain ⟨w,e⟩ := h
  have eq := labelsF (baseH hc f x) χ kill _ _ e
  rw [χ.property (a^n*t) (w^11),vanishC χ (w^11) ⟨w,rfl⟩,add_zero,χ.property,power] at eq
  exact eq
#print axioms readDS

theorem multiplierDS (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (kill : ∀ z ∈ (baseH hc f x).ker, χ.val z = 0)
    {n : ℕ} {t a b c d : Joint hc f x.le x.root}
    (u : slipTD hc f x n t a c) (v : slipTD hc f x n t b d) :
    (n : ZMod 11)*(χ.val a-χ.val b) = χ.val c-χ.val d := by
  rw [readDS hc f x χ kill u,readDS hc f x χ kill v,mul_sub,add_sub_add_right_eq_sub]
#print axioms multiplierDS

theorem triadDS (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (kill : ∀ z ∈ (baseH hc f x).ker, χ.val z = 0)
    {n : ℕ} {t a b c d e g : Joint hc f x.le x.root}
    (u : slipTD hc f x n t a c) (v : slipTD hc f x n t b d)
    (w : slipTD hc f x n t c e) (r : slipTD hc f x n t d g)
    (s : slipTD hc f x n t e a) (l : slipTD hc f x n t g b) :
    χ.val a-χ.val b = χ.val c-χ.val d ∧ χ.val c-χ.val d = χ.val e-χ.val g :=
  cycleTD _ _ _ (n : ZMod 11) (multiplierDS hc f x χ kill u v)
    (multiplierDS hc f x χ kill w r) (multiplierDS hc f x χ kill s l)
#print axioms triadDS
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

theorem ruleDS
    (sites : ∀ s, i ≤ s → s+4 ≤ j →
      Finite (K (s+4)) ∧ (∀ a b : K (s+4), Subsingleton (a ⟶ b)) ∧ principalDS (J (s+4))) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  obtain ⟨fin,thin,pr⟩ := sites s lo hi
  letI := fin
  exact rankDS _ thin pr _
#print axioms ruleDS

theorem skeletonRuleDS
    (sites : ∀ s, i ≤ s → s+4 ≤ j →
      skeletonDS (K (s+4)) ∧ (∀ a : K (s+4), Finite (a ⟶ a)) ∧
      (∀ {a b : K (s+4)} (g : a ⟶ b), Mono g) ∧ principalDS (J (s+4))) :
    rulePB hc f i j := by
  apply ruleRK hc f
  intro s lo hi
  obtain ⟨sk,fin,mono,pr⟩ := sites s lo hi
  exact skeletonRankDS _ sk fin mono pr _
#print axioms skeletonRuleDS

theorem actualDS (x : Obs) (len : x.s+4 ≤ x.t) [Finite (K x.t)]
    (thin : ∀ a b : K x.t, Subsingleton (a ⟶ b)) (pr : principalDS (J x.t))
    (χ : charsR (Joint hc f x.le x.root) 11) (a b c d e g : Joint hc f x.le x.root) :
    ∃ r : ZMod 11, r*(χ.val a-χ.val b) = χ.val c-χ.val d ∧
      r*(χ.val c-χ.val d) = χ.val e-χ.val g ∧ r*(χ.val e-χ.val g) = χ.val a-χ.val b := by
  have ht : ∀ y : Joint hc f x.le x.root, y = 1 :=
    quietTD hc f x len (rankDS _ thin pr _)
  refine ⟨1,?_⟩
  rw [ht a,ht b,ht c,ht d,ht e,ht g]
  simp
#print axioms actualDS

def testsDS (x : Obs) (p : ℕ) : Prop :=
  let F := Face x.le x.extensionObj x.pointObj x.root
  ∃ (I : Type u) (s : I → _), spansDS F s ∧
    (p = 2 → Finite I ∧ ∀ i, ∀ z : CategoryTheory.Aut (F.toFunctor.obj (s i)),
      centralCT z → orderOf z ≠ 0) ∧
    ((∀ i, ∀ z : CategoryTheory.Aut (F.toFunctor.obj (s i)), centralCT z → orderOf z ≠ p) ∨
      (p = 11 ∧ ¬ visiblePL hc f x 11 ∧
       ∀ i, ∀ z : CategoryTheory.Aut (F.toFunctor.obj (s i)), centralCT z → orderOf z ≠ 121))
#print axioms testsDS

theorem obstructionDS (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) (req : requestH hc f x p) :
    ¬ testsDS hc f x p := by
  rintro ⟨I,s,span,two,small⟩
  let z := value209 hc f x
  have cent := fun i => pointTD hc f x z (s i)
  have nz : orderOf z ≠ 0 := by
    by_cases eq : p = 2
    · obtain ⟨fin,period⟩ := two eq
      letI := fin
      exact finiteDS _ s span z (fun i => period i _ (cent i))
    exact finiteCU hc f x p req (fun e => (eq e).elim)
  rcases small with free|⟨rfl,no,free⟩
  · obtain ⟨i,y,c,t⟩ := localDS _ s span z p 0 h.2.1 nz
      (dvd_trans (dvd_of_eq (pow_one p)) (pointF hc f x p χ h).1) cent
    exact free i y c (t.trans (pow_one p))
  obtain ⟨i,y,c,t⟩ := localDS _ s span z 11 1 h.2.1 nz
    (squareCH hc f x 11 χ h no) cent
  exact free i y c t
#print axioms obstructionDS

theorem probeRuleDS (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x →
    requestH hc f x p → testsDS hc f x p) : rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,χ,h,req,_⟩ := forkCH hc f bad
  exact obstructionDS hc f x p χ h req (run x p h.1 req)
#print axioms probeRuleDS

end Actual
end
end KUOS.Architecture.DependentOriginationEtaPrimeDescentSites
