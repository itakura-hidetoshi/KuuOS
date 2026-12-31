import KUOS.Architecture.DependentOriginationEtaPrimeSpan

/-! Central witnesses for epi sources, including infinite automorphism groups.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeCenter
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
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B : D} {p : A ⟶ B}

def centralCT {G : Type*} [Group G] (z : G) : Prop :=
  ∀ w : G, z * w = w * z
#print axioms centralCT

def actionCT (g : A ⟶ A) : CategoryTheory.Aut (𝟙 A) →* CategoryTheory.Aut g :=
  (move192 (ρ_ g).symm).comp (pre192 g (𝟙 A))
#print axioms actionCT

theorem injectCT (g : A ⟶ A) (m : g ⟶ 𝟙 A) [Epi m] :
    Function.Injective (actionCT g) := by
  intro x y eq
  change act181 x g = act181 y g at eq
  have h := actNatural181 x m
  have k := actNatural181 y m
  rw [actId181,eq] at h
  rw [actId181] at k
  exact Iso.ext ((cancel_epi m).mp (h.trans k.symm))
#print axioms injectCT

theorem commuteCT (g : A ⟶ A) (z : CategoryTheory.Aut (𝟙 A)) :
    centralCT (actionCT g z) := by
  intro w
  apply Iso.ext
  exact actNatural181 z w.hom
#print axioms commuteCT

theorem embedCT (hp : invertible180 p) (g : A ⟶ A) (m : g ⟶ 𝟙 A) [Epi m] :
    ∃ φ : CategoryTheory.Aut p →* CategoryTheory.Aut g,
      Function.Injective φ ∧ ∀ z, centralCT (φ z) := by
  obtain ⟨e,rfl⟩ := hp
  exact ⟨(actionCT g).comp (scalar199 e),(injectCT g m).comp (inject180 e),
    fun z => commuteCT g (scalar199 e z)⟩
#print axioms embedCT

theorem orderCT {G H : Type*} [Group G] [Group H] (φ : G →* H)
    (inj : Function.Injective φ) (z : G) : orderOf (φ z) = orderOf z := by
  apply Nat.dvd_antisymm
  · exact orderOf_dvd_iff_pow_eq_one.mpr ((period192 φ inj z _).mp (dvd_refl _))
  exact (period192 φ inj z _).mpr (pow_orderOf_eq_one _)
#print axioms orderCT

theorem centralPowerCT {G : Type*} [Group G] (z : G) (h : centralCT z) (k : ℕ) :
    centralCT (z^k) := by
  intro y
  induction k with
  | zero => simp
  | succ k ih =>
    rw [pow_succ,mul_assoc,h y,← mul_assoc,ih,mul_assoc]
#print axioms centralPowerCT

theorem extractCT {G : Type*} [Group G] (z : G) (h : centralCT z) (n : ℕ)
    (d : n ∣ orderOf z) :
    orderOf z = 0 ∨ ∃ y : G, centralCT y ∧ orderOf y = n := by
  by_cases zero : orderOf z = 0
  · exact Or.inl zero
  exact Or.inr ⟨_,centralPowerCT z h (orderOf z / n),orderOf_pow_orderOf_div zero d⟩
#print axioms extractCT

theorem reflectCT {G H L : Type*} [Group G] [Group H] [Group L]
    (φ : G →* H) (ψ : G →* L) (iφ : Function.Injective φ) (iψ : Function.Injective ψ)
    {a b : G} {n m : ℕ} (co : Nat.Coprime n m)
    (left : (φ (a/b))^n = 1) (right : (ψ (a/b))^m = 1) : a = b := by
  have d := Nat.dvd_gcd ((period192 φ iφ (a/b) n).mpr left)
    ((period192 ψ iψ (a/b) m).mpr right)
  rw [co.gcd_eq_one] at d
  exact div_eq_one.mp (orderOf_eq_one_iff.mp (Nat.eq_one_of_dvd_one d))
#print axioms reflectCT

end Groups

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

theorem sampleCT (x : Obs) (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] :
    ∃ φ : Joint hc f x.le x.root →* CategoryTheory.Aut g,
      Function.Injective φ ∧ ∀ z, centralCT (φ z) := by
  obtain ⟨φ,inj,central⟩ := embedCT (path180 hc f x.le x.root) g s
  exact ⟨φ.comp (Joint hc f x.le x.root).subtype,
    fun _ _ eq => Subtype.ext (inj eq),fun z => central z.val⟩
#print axioms sampleCT

theorem readCT (x : Obs) (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] :
    ∃ z : CategoryTheory.Aut g, centralCT z ∧
      orderOf (value209 hc f x) ∣ orderOf z := by
  obtain ⟨φ,inj,central⟩ := sampleCT hc f x g s
  let a := seed216 hc f x
  refine ⟨φ a,central a,?_⟩
  rw [orderCT φ inj]
  change orderOf (baseH hc f x a) ∣ orderOf a
  exact orderOf_dvd_iff_pow_eq_one.mpr (by rw [← map_pow,pow_orderOf_eq_one,map_one])
#print axioms readCT

def spectrumCT {G : Type*} [Group G] (n : ℕ) : Prop :=
  ∃ z : G, centralCT z ∧ (orderOf z = 0 ∨ orderOf z = n)
#print axioms spectrumCT

theorem witnessCT (x : Obs) (n : ℕ) (d : n ∣ orderOf (value209 hc f x))
    (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le) (s : g ⟶ 𝟙 _) [Epi s] :
    spectrumCT (G := CategoryTheory.Aut g) n := by
  obtain ⟨z,h,t⟩ := readCT hc f x g s
  rcases extractCT z h n (dvd_trans d t) with inf|⟨y,hy,eq⟩
  · exact ⟨z,h,Or.inl inf⟩
  exact ⟨y,hy,Or.inr eq⟩
#print axioms witnessCT

theorem squareCT (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) (no : ¬ visiblePL hc f x p)
    (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le) (s : g ⟶ 𝟙 _) [Epi s] :
    spectrumCT (G := CategoryTheory.Aut g) (p*p) :=
  witnessCT hc f x _ (squareCH hc f x p χ h no) g s
#print axioms squareCT

theorem infiniteCT (x : Obs) (inf : orderOf (value209 hc f x) = 0)
    (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le) (s : g ⟶ 𝟙 _) [Epi s] :
    ∃ z : CategoryTheory.Aut g, centralCT z ∧ orderOf z = 0 := by
  obtain ⟨z,h,t⟩ := readCT hc f x g s
  rw [inf,zero_dvd_iff] at t
  exact ⟨z,h,t⟩
#print axioms infiniteCT

def omitCT (x : Obs) (n : ℕ) : Prop :=
  ∃ (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le) (s : g ⟶ 𝟙 _),
    Epi s ∧ ¬ spectrumCT (G := CategoryTheory.Aut g) n
#print axioms omitCT

theorem failureCT (bad : ¬ rulePB hc f i j) :
    ∃ (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p),
      focusF hc f x p χ ∧ requestH hc f x p ∧ ¬ omitCT hc f x p ∧
      (visiblePL hc f x p ∨ ¬ omitCT hc f x (p*p)) := by
  obtain ⟨x,p,c,h,r,t⟩ := forkCH hc f bad
  refine ⟨x,p,c,h,r,?_,?_⟩
  · rintro ⟨g,s,epi,no⟩
    letI := epi
    exact no (witnessCT hc f x p (pointF hc f x p c h).1 g s)
  rcases t with vis|d
  · exact Or.inl vis
  right
  rintro ⟨g,s,epi,no⟩
  letI := epi
  exact no (witnessCT hc f x _ d g s)
#print axioms failureCT

theorem ruleCT (run : ∀ (x : Obs) (p : ℕ), scan hc f x = x → requestH hc f x p →
    omitCT hc f x p ∨ (omitCT hc f x (p*p) ∧ ¬ visiblePL hc f x p)) :
    rulePB hc f i j := by
  by_contra bad
  obtain ⟨x,p,c,h,r,no,t⟩ := failureCT hc f bad
  obtain ⟨small,miss⟩ := (run x p h.1 r).resolve_left no
  exact t.elim miss (fun stop => stop small)
#print axioms ruleCT

theorem centerlessCT
    (run : ∀ x : Obs, ∃ (g : Src x.s x.t x.le ⟶ Src x.s x.t x.le) (s : g ⟶ 𝟙 _),
      Epi s ∧ ∀ z : CategoryTheory.Aut g, centralCT z → z = 1) :
    rulePB hc f i j := by
  apply (exactPP hc f).mpr
  apply (observe209 hc f).mpr
  intro x
  obtain ⟨g,s,epi,clear⟩ := run x
  letI := epi
  obtain ⟨z,h,d⟩ := readCT hc f x g s
  rw [clear z h,orderOf_one] at d
  exact orderOf_eq_one_iff.mp (Nat.eq_one_of_dvd_one d)
#print axioms centerlessCT

theorem compareCT (x : Obs)
    (g k : Src x.s x.t x.le ⟶ Src x.s x.t x.le)
    (s : g ⟶ 𝟙 _) (t : k ⟶ 𝟙 _) [Epi s] [Epi t] :
    ∃ (φ : Joint hc f x.le x.root →* CategoryTheory.Aut g)
      (ψ : Joint hc f x.le x.root →* CategoryTheory.Aut k),
      (∀ z, centralCT (φ z) ∧ centralCT (ψ z)) ∧
      ∀ (a b : Joint hc f x.le x.root) (n m : ℕ), Nat.Coprime n m →
        (φ (a/b))^n = 1 → (ψ (a/b))^m = 1 → a = b := by
  obtain ⟨φ,hφ,cφ⟩ := sampleCT hc f x g s
  obtain ⟨ψ,hψ,cψ⟩ := sampleCT hc f x k t
  exact ⟨φ,ψ,fun z => ⟨cφ z,cψ z⟩,fun _ _ _ _ co a b => reflectCT φ ψ hφ hψ co a b⟩
#print axioms compareCT

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeCenter
