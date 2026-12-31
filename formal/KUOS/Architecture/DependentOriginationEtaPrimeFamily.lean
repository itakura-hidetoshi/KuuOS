import KUOS.Architecture.DependentOriginationEtaPrimeCenter

/-! Jointly epic tests and scalar obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeFamily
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

section Groups
universe a b c r
variable {D : Type a} [Bicategory.{c,b} D] {A B : D} {p : A ⟶ B} {I : Type r}

def coverFY (g : I → (A ⟶ A)) (s : ∀ i, g i ⟶ 𝟙 A) : Prop :=
  ∀ a b : 𝟙 A ⟶ 𝟙 A, (∀ i, s i ≫ a = s i ≫ b) → a = b
#print axioms coverFY

theorem jointFY {g : I → (A ⟶ A)} {s : ∀ i, g i ⟶ 𝟙 A} (h : coverFY g s)
    (x y : CategoryTheory.Aut (𝟙 A)) (eq : ∀ i, actionCT (g i) x = actionCT (g i) y) :
    x = y := by
  apply Iso.ext
  apply h
  intro i
  have l := actNatural181 x (s i)
  have k := actNatural181 y (s i)
  have e : act181 x (g i) = act181 y (g i) := eq i
  rw [actId181,e] at l
  rw [actId181] at k
  exact l.trans k.symm
#print axioms jointFY

theorem rigidFY (A : D) :
    (∃ (g : A ⟶ A) (s : g ⟶ 𝟙 A), Epi s ∧
      ∀ z : CategoryTheory.Aut g, centralCT z → z = 1) ↔ probe181 A := by
  constructor
  · rintro ⟨g,s,epi,clear⟩
    letI := epi
    apply probe193
    intro z
    apply injectCT g s
    rw [map_one]
    exact clear _ (commuteCT g z)
  intro test
  exact ⟨𝟙 A,𝟙 _,inferInstance,fun z _ => (rigid181 test).elim z (1 : CategoryTheory.Aut (𝟙 A))⟩
#print axioms rigidFY

theorem blockedFY (g : diagram193 ⟶ diagram193) (s : g ⟶ 𝟙 _) [Epi s] :
    ∃ z : CategoryTheory.Aut g, centralCT z ∧ z ≠ 1 := by
  by_contra h
  apply nonrigid193
  apply (rigidFY _).mp
  exact ⟨g,s,inferInstance,fun z c => by
    by_contra ne
    exact h ⟨z,c,ne⟩⟩
#print axioms blockedFY

theorem spectrumFY (A : D) (n : ℕ) :
    spectrumCT (G := CategoryTheory.Aut (𝟙 A)) n ↔
    ∀ (g : A ⟶ A) (s : g ⟶ 𝟙 A), Epi s → spectrumCT (G := CategoryTheory.Aut g) n := by
  constructor
  · rintro ⟨z,_,t⟩ g s epi
    letI := epi
    refine ⟨_,commuteCT g z,?_⟩
    rw [orderCT _ (injectCT g s)]
    exact t
  exact fun h => h (𝟙 A) (𝟙 _) inferInstance
#print axioms spectrumFY

theorem transportFY (hp : invertible180 p) {g : I → (A ⟶ A)}
    {s : ∀ i, g i ⟶ 𝟙 A} (h : coverFY g s) :
    ∃ φ : ∀ i, CategoryTheory.Aut p →* CategoryTheory.Aut (g i),
      (∀ i z, centralCT (φ i z)) ∧
      ∀ x y, (∀ i, φ i x = φ i y) → x = y := by
  obtain ⟨e,rfl⟩ := hp
  exact ⟨fun i => (actionCT (g i)).comp (scalar199 e),
    fun i z => commuteCT (g i) (scalar199 e z),
    fun _ _ eq => inject180 e (jointFY h _ _ eq)⟩
#print axioms transportFY

variable {G : Type*} [Group G] {H : I → Type*} [∀ i, Group (H i)]
    (φ : ∀ i, G →* H i) (sep : ∀ x y, (∀ i, φ i x = φ i y) → x = y)

include sep in
theorem periodFY (z : G) (n : ℕ) :
    orderOf z ∣ n ↔ ∀ i, orderOf (φ i z) ∣ n := by
  constructor
  · intro d i
    apply orderOf_dvd_iff_pow_eq_one.mpr
    rw [← map_pow,orderOf_dvd_iff_pow_eq_one.mp d,map_one]
  intro h
  apply orderOf_dvd_iff_pow_eq_one.mpr
  apply sep
  intro i
  rw [map_pow,map_one]
  exact orderOf_dvd_iff_pow_eq_one.mp (h i)
#print axioms periodFY

include sep in
theorem infiniteFY (z : G) (inf : orderOf z = 0) :
    (∃ i, orderOf (φ i z) = 0) ∨ ∀ k : ℕ, ∃ i, k < orderOf (φ i z) := by
  by_contra h
  push Not at h
  obtain ⟨nz,k,bd⟩ := h
  have d := (periodFY φ sep z k.factorial).mpr
    (fun i => Nat.dvd_factorial (Nat.pos_of_ne_zero (nz i)) (bd i))
  rw [inf,zero_dvd_iff] at d
  exact (Nat.factorial_pos k).ne' d
#print axioms infiniteFY

include sep in
theorem powerFY (z : G) (p k : ℕ) (hp : Nat.Prime p)
    (finite : orderOf z ≠ 0) (d : p^(k+1) ∣ orderOf z) :
    ∃ i, p^(k+1) ∣ orderOf (φ i z) := by
  let y := z ^ (orderOf z / p^(k+1))
  have e : orderOf y = p^(k+1) := orderOf_pow_orderOf_div finite d
  by_contra h
  have small : orderOf y ∣ p^k := by
    apply (periodFY φ sep y _).mpr
    intro i
    have t := (periodFY φ sep y _).mp (dvd_refl _) i
    rw [e] at t
    obtain ⟨j,le,eq⟩ := (Nat.dvd_prime_pow hp).mp t
    have lt : j < k+1 := by
      by_contra! ge
      have same : j = k+1 := Nat.le_antisymm le ge
      apply h
      refine ⟨i,?_⟩
      rw [← same,← eq]
      apply orderOf_dvd_iff_pow_eq_one.mpr
      unfold y
      rw [map_pow,← pow_mul,Nat.mul_comm,pow_mul,pow_orderOf_eq_one,one_pow]
    rw [eq]
    exact pow_dvd_pow p (Nat.le_of_lt_succ lt)
  rw [e] at small
  exact (not_lt_of_ge (Nat.le_of_dvd (pow_pos hp.pos k) small))
    (pow_lt_pow_right₀ hp.one_lt (Nat.lt_succ_self k))
#print axioms powerFY

include sep in
theorem compareFY (x y : G) (h : ∀ i, ∃ n m : ℕ, Nat.Coprime n m ∧
    (φ i (x/y))^n = 1 ∧ (φ i (x/y))^m = 1) : x = y := by
  apply div_eq_one.mp
  apply sep
  intro i
  obtain ⟨n,m,co,l,r⟩ := h i
  rw [map_one]
  have d := Nat.dvd_gcd (orderOf_dvd_iff_pow_eq_one.mpr l)
    (orderOf_dvd_iff_pow_eq_one.mpr r)
  rw [co.gcd_eq_one] at d
  exact orderOf_eq_one_iff.mp (Nat.eq_one_of_dvd_one d)
#print axioms compareFY

end Groups

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

local notation "Obj" => AdmissibleOnly T E

def faultsFY (d : Change J T E) (Y : Obj) :=
  Σ x : Index K, {z : CategoryTheory.Aut (𝟙 (Y.val.obj (d.val.obj x))) // z.hom ≠ 𝟙 _}
#print axioms faultsFY

theorem rankFY (d : Change J T E) (fin : ∀ Y, Finite (faultsFY d Y)) :
    rankRK d ↔ completeST d := by
  classical
  refine ⟨finiteST d,?_⟩
  intro full
  apply (rankST d).mpr
  apply full {Y | ∃ n, Y ∈ stageST d n}
  intro Y hy
  letI : Finite (faultsFY d Y) := fin Y
  have hit : ∀ a : faultsFY d Y, ∃ n : ℕ, ∃ (X : Obj) (f : X ⟶ Y),
      X ∈ stageST d n ∧ f.hom.app (d.val.obj a.1) ◁ a.2.val.hom ≠ 𝟙 _ := by
    intro a
    by_contra miss
    apply a.2.property
    apply hy a.1 _ a.2.val.inv a.2.val.hom_inv_id a.2.val.inv_hom_id
    intro X f hx
    obtain ⟨n,hn⟩ := hx
    by_contra ne
    exact miss ⟨n,X,f,hn,ne⟩
  choose depth proof using hit
  obtain ⟨N,bound⟩ := (Set.finite_range depth).bddAbove
  refine ⟨N+1,?_⟩
  rw [stageST]
  intro x b c l r seen
  by_contra ne
  let z : CategoryTheory.Aut (𝟙 (Y.val.obj (d.val.obj x))) := ⟨b,c,l,r⟩
  let a : faultsFY d Y := ⟨x,z,ne⟩
  obtain ⟨X,f,hx,neq⟩ := proof a
  have le : depth a ≤ N := bound (Set.mem_range_self a)
  exact neq (seen X f (growsST d le hx))
#print axioms rankFY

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

theorem omitFY (x : Obs) (n : ℕ) :
    omitCT hc f x n ↔ ¬ spectrumCT (G := CategoryTheory.Aut (𝟙 (Src x.s x.t x.le))) n := by
  constructor
  · rintro ⟨g,s,epi,no⟩ h
    exact no ((spectrumFY _ _).mp h g s epi)
  exact fun h => ⟨𝟙 _,𝟙 _,inferInstance,h⟩
#print axioms omitFY

variable {I : Type}

theorem sampleFY (x : Obs) {g : I → (Src x.s x.t x.le ⟶ Src x.s x.t x.le)}
    {s : ∀ t, g t ⟶ 𝟙 _} (h : coverFY g s) :
    ∃ φ : ∀ t, Joint hc f x.le x.root →* CategoryTheory.Aut (g t),
      (∀ t z, centralCT (φ t z)) ∧
      ∀ a b, (∀ t, φ t a = φ t b) → a = b := by
  obtain ⟨φ,c,sep⟩ := transportFY (path180 hc f x.le x.root) h
  exact ⟨fun t => (φ t).comp (Joint hc f x.le x.root).subtype,
    fun t z => c t z.val,fun _ _ eq => Subtype.ext (sep _ _ eq)⟩
#print axioms sampleFY

theorem chordFY (x : Obs) (low : shorterPB hc f x.s x.t)
    {g : I → (Src x.s x.t x.le ⟶ Src x.s x.t x.le)}
    {s : ∀ t, g t ⟶ 𝟙 _} (h : coverFY g s)
    {k l m n o p : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (u : Br n o) (v : Br o p) (w : Br p x.t) :
    let A := DependentOriginationEtaV158.Bracket.fork (.fork b c) d
    let Z := DependentOriginationEtaV158.Bracket.fork u (.fork v w)
    let L := markSX hc f x a b c (.fork d Z)
    let R := markSX hc f x (.fork a A) u v w
    let M := markSX hc f x (.fork a b) c d Z
    let N := markSX hc f x a (.fork A u) v w
    ∃ φ : ∀ t, Joint hc f x.le x.root →* CategoryTheory.Aut (g t),
      (∀ t z, centralCT (φ t z)) ∧ ((∀ t, ∃ r q : ℕ, Nat.Coprime r q ∧
        (φ t ((L/R)/(M/N)))^r = 1 ∧ (φ t ((L/R)/(M/N)))^q = 1) →
      markSX hc f x a b (.fork c d) Z / markSX hc f x a (.fork b c) d Z =
      markSX hc f x a A u (.fork v w) / markSX hc f x a A (.fork u v) w) := by
  intro A Z L R M N
  obtain ⟨φ,cent,sep⟩ := sampleFY hc f x h
  exact ⟨φ,cent,fun run => (chordCH hc f x low a b c d u v w).mp
    (compareFY φ sep (L/R) (M/N) run)⟩
#print axioms chordFY

def testFY (x : Obs) (n : ℕ) : Prop :=
  ∃ (T : Type) (g : T → (Src x.s x.t x.le ⟶ Src x.s x.t x.le))
    (s : ∀ t, g t ⟶ 𝟙 _), coverFY g s ∧
    ∀ φ : ∀ t, Joint hc f x.le x.root →* CategoryTheory.Aut (g t),
      (∀ t z, centralCT (φ t z)) → (∀ a b, (∀ t, φ t a = φ t b) → a = b) →
      ∃ m : ℕ, ¬ n ∣ m ∧ ∀ t, (φ t (seed216 hc f x))^m = 1
#print axioms testFY

theorem seedFY (x : Obs) (n : ℕ) :
    testFY hc f x n ↔ ¬ n ∣ orderOf (seed216 hc f x) := by
  constructor
  · rintro ⟨T,g,s,h,run⟩ bad
    obtain ⟨φ,c,sep⟩ := sampleFY hc f x h
    obtain ⟨m,free,kill⟩ := run φ c sep
    exact free (dvd_trans bad ((periodFY φ sep (seed216 hc f x) m).mpr
      (fun t => orderOf_dvd_iff_pow_eq_one.mpr (kill t))))
  intro free
  refine ⟨Unit,fun _ => 𝟙 _,fun _ => 𝟙 _,?_,?_⟩
  · intro a b eq
    simpa using eq ()
  intro φ _ _
  refine ⟨_,free,?_⟩
  intro t
  rw [← map_pow,pow_orderOf_eq_one,map_one]
#print axioms seedFY

theorem excludeFY (x : Obs) (n : ℕ) (run : testFY hc f x n) :
    ¬ n ∣ orderOf (value209 hc f x) := by
  intro bad
  apply (seedFY hc f x n).mp run
  apply dvd_trans bad
  change orderOf (baseH hc f x (seed216 hc f x)) ∣ orderOf (seed216 hc f x)
  exact orderOf_dvd_iff_pow_eq_one.mpr (by rw [← map_pow,pow_orderOf_eq_one,map_one])
#print axioms excludeFY

theorem windowsFY (fin : ∀ s, i ≤ s → s+4 ≤ j →
    ∀ Y, Finite (faultsFY (prefix158 (site158 f) s (s+4) (by omega)) Y)) :
    windowsRK f i j ↔ windowsST f i j := by
  constructor
  · exact fun run s lo hi => (rankFY _ (fin s lo hi)).mp (run s lo hi)
  exact fun run s lo hi => (rankFY _ (fin s lo hi)).mpr (run s lo hi)
#print axioms windowsFY

theorem elevenFY (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (focus : focusF hc f x 11 χ) (no : ¬ visiblePL hc f x 11)
    {g : I → (Src x.s x.t x.le ⟶ Src x.s x.t x.le)}
    {s : ∀ t, g t ⟶ 𝟙 _} (h : coverFY g s) :
    ∃ z : ∀ t, CategoryTheory.Aut (g t), (∀ t, centralCT (z t)) ∧
      ((∃ t, 121 ∣ orderOf (z t)) ∨ ∀ k : ℕ, ∃ t, k < orderOf (z t)) := by
  obtain ⟨φ,c,sep⟩ := sampleFY hc f x h
  let a := seed216 hc f x
  refine ⟨fun t => φ t a,fun t => c t a,?_⟩
  by_cases inf : orderOf a = 0
  · rcases infiniteFY φ sep a inf with ⟨t,e⟩|ub
    · exact Or.inl ⟨t,by rw [e]; exact dvd_zero _⟩
    exact Or.inr ub
  left
  apply powerFY φ sep a 11 1 (by decide) inf
  apply dvd_trans (squareCH hc f x 11 χ focus no)
  change orderOf (baseH hc f x a) ∣ orderOf a
  exact orderOf_dvd_iff_pow_eq_one.mpr (by rw [← map_pow,pow_orderOf_eq_one,map_one])
#print axioms elevenFY

theorem ruleFY (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x → requestH hc f x p →
    testFY hc f x p ∨ (testFY hc f x (p*p) ∧ ¬ visiblePL hc f x p)) :
    rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,c,h,r,t⟩ := forkCH hc f bad
  rcases run x p h.1 r with small|⟨square,no⟩
  · exact excludeFY hc f x p small (pointF hc f x p c h).1
  exact excludeFY hc f x _ square (t.resolve_left no)
#print axioms ruleFY

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeFamily
