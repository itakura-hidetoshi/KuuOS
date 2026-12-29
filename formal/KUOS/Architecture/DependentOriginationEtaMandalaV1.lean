import KUOS.Architecture.DependentOriginationEtaV211
import KUOS.Architecture.MandalaInclusionV1

/-! Orbit diagnosis for actual pentagon observations.
The descent locates a terminal obstruction. It does not contract a nonunit
automorphism to a unit. The exponent test is independent of the chosen orbit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.DependentOriginationEtaV211
open KUOS.Architecture.TwoTruthsReobservationV1
open KUOS.Architecture.DependentOriginationEtaV210Parity
open KUOS.Architecture.DependentOriginationEtaV210Cross
open KUOS.Architecture.DependentOriginationEtaV209Comparison
open KUOS.Architecture.DependentOriginationEtaV209Binary
open KUOS.Architecture.DependentOriginationEtaV210
open KUOS.Architecture.DependentOriginationEtaV209
open Kuu.F112.Physical
set_option autoImplicit false
set_option maxHeartbeats 3600000
set_option maxRecDepth 16384

open KUOS.Architecture.DependentOriginationEtaV210

open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV207
open KUOS.Architecture.DependentOriginationEtaV206
open KUOS.Architecture.DependentOriginationEtaV205
open KUOS.Architecture.DependentOriginationEtaV204
open KUOS.Architecture.DependentOriginationEtaV203
open KUOS.Architecture.DependentOriginationEtaV202
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV200
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV198
open KUOS.Architecture.DependentOriginationEtaV197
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 2300000
noncomputable section
universe u w v t l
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
set_option maxHeartbeats 2300000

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
set_option maxHeartbeats 3600000
open KUOS.Architecture.DependentOriginationEtaV194
open KUOS.Architecture.DependentOriginationEtaV116 (Basis stackTest walk)
open KUOS.Architecture.DependentOriginationEtaV115 (point)
open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV195
open KUOS.Architecture.DependentOriginationEtaV196
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
set_option maxHeartbeats 16000000

section Exponents
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B : D}

/-- The entire probe automorphism group can be infinite. -/
def ProbePeriod (B : D) (n : ℕ) : Prop :=
  ∃ (g : B ⟶ B) (m : g ⟶ 𝟙 B), Epi m ∧ ∀ z : CategoryTheory.Aut g, z ^ n = 1
#print axioms ProbePeriod

theorem cardPeriod (g : B ⟶ B) (m : g ⟶ 𝟙 B) [Epi m] :
    ProbePeriod B (Nat.card (CategoryTheory.Aut g)) :=
  ⟨g,m,inferInstance,fun _ => pow_card_eq_one'⟩
#print axioms cardPeriod

theorem killScalar {n : ℕ} (h : ProbePeriod B n) (z : CategoryTheory.Aut (𝟙 B)) :
    z ^ n = 1 := by
  obtain ⟨g,m,epi,k⟩ := h
  let f := (move192 (ρ_ g).symm).comp (pre192 g (𝟙 B))
  have inj : Function.Injective f := by
    intro x y eq
    change act181 x g = act181 y g at eq
    have a₁ := actNatural181 x m
    have a₂ := actNatural181 y m
    rw [actId181,eq] at a₁
    rw [actId181] at a₂
    exact Iso.ext ((cancel_epi m).mp (a₁.trans a₂.symm))
  exact orderOf_dvd_iff_pow_eq_one.mp ((period192 f inj z n).mpr (k _))
#print axioms killScalar

theorem killPath {p : A ⟶ B} (hp : invertible180 p) {n : ℕ}
    (h : ProbePeriod B n) (z : CategoryTheory.Aut p) : z ^ n = 1 := by
  obtain ⟨e,rfl⟩ := hp
  let k := (move192 e.counit.symm).comp (pre192 e.inv e.hom)
  have hi : Function.Injective k :=
    (mono192 e.counit.symm).comp (faithful192 e.inv ⟨flip193 e,rfl⟩ e.hom)
  exact orderOf_dvd_iff_pow_eq_one.mp ((period192 k hi z n).mpr (killScalar h _))
#print axioms killPath
end Exponents

section Checks
variable {G : Type*} [Group G]

/-- Distinct proposed readings, actual edge equality and a retained fresh test. -/
def Recheck (z : G) : Prop :=
  ∃ (b c : Dart → Bool) (a : Dart) (old fresh : Fin (0+2) → Option String) (label : String),
    b ≠ c ∧ products (dartWord z b) = products (dartWord z c) ∧
    fresh 0 = some (tagBit (b a)) ∧ fresh 1 = some (tagBit (c a)) ∧
    gate (n := 0) old fresh label id label = true
#print axioms Recheck

theorem recheckUnit {z : G} (h : Recheck z) : z = 1 := by
  obtain ⟨b,c,a,old,fresh,label,d,p,u,v,k⟩ := h
  have eq := reobserve z b c a p old fresh label u v k
  by_contra ne
  apply d
  funext i
  have inj : Function.Injective (letter z) := by
    intro x y e
    cases x <;> cases y
    · rfl
    · exact (ne e.symm).elim
    · exact (ne e).elim
    · rfl
  exact inj (congrFun eq i)
#print axioms recheckUnit
end Checks

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000

local notation "Obs" => Sample209 hc f i j

set_option maxHeartbeats 8000000

def clearSet : Set Obs := {x | value209 hc f x = 1}
#print axioms clearSet

def smaller (x : Obs) : Prop :=
  ∃ y, edge210 hc f x y ∧ value209 hc f y ≠ 1
#print axioms smaller

/-- Choice of a strict subinterval is local, with no claim of canonicity. -/
def scan (x : Obs) : Obs := by
  classical
  exact if h : smaller hc f x then Classical.choose h else x
#print axioms scan

def settled : Set Obs := {x | ¬ smaller hc f x}
#print axioms settled

def fuel (x : Obs) : ℕ := x.t - x.s - 4
#print axioms fuel

theorem progress (x : Obs) (h : smaller hc f x) :
    edge210 hc f x (scan hc f x) ∧ value209 hc f (scan hc f x) ≠ 1 := by
  classical
  unfold scan
  rw [dif_pos h]
  exact Classical.choose_spec h
#print axioms progress

theorem stopIff (x : Obs) : scan hc f x = x ↔ x ∈ settled hc f := by
  constructor
  · intro eq h
    have lt := (progress hc f x h).1.2.2
    rw [eq] at lt
    exact (Nat.lt_irrefl _ lt)
  intro h
  classical
  unfold scan
  exact dif_neg h
#print axioms stopIff

theorem decrease (x : Obs) (h : x ∉ settled hc f) :
    fuel hc f (scan hc f x) < fuel hc f x := by
  have lt := (progress hc f x (Classical.byContradiction h)).1.2.2
  have lo := span210 hc f (scan hc f x)
  unfold fuel
  omega
#print axioms decrease

theorem searchBound (x : Obs) :
    ∃ k ≤ j - i - 4, (scan hc f)^[k] x ∈ settled hc f := by
  apply boundedHit (scan hc f) (settled hc f) (fuel hc f) (decrease hc f)
  have lo := x.lo
  have hi := x.hi
  unfold fuel
  omega
#print axioms searchBound

theorem searchNoTrap :
    NoTrap (scan (i := i) (j := j) hc f) (settled hc f) :=
  (inclusionIff _ _).2.1.mpr ⟨fuel hc f,decrease hc f⟩
#print axioms searchNoTrap

theorem badStep (x : Obs) (ne : value209 hc f x ≠ 1) :
    value209 hc f (scan hc f x) ≠ 1 := by
  by_cases h : smaller hc f x
  · exact (progress hc f x h).2
  rw [(stopIff hc f x).mpr h]
  exact ne
#print axioms badStep

theorem terminal (x : Obs) (ne : value209 hc f x ≠ 1) :
    ∃ k ≤ j - i - 4, scan hc f ((scan hc f)^[k] x) = (scan hc f)^[k] x ∧
      value209 hc f ((scan hc f)^[k] x) ≠ 1 := by
  obtain ⟨k,hk,hit⟩ := searchBound hc f x
  refine ⟨k,hk,(stopIff hc f _).mpr hit,?_⟩
  clear hit hk
  induction k with
  | zero => exact ne
  | succ k ih =>
    rw [Function.iterate_succ_apply']
    exact badStep hc f _ ih
#print axioms terminal

theorem trapIffPent :
    NoTrap (scan (i := i) (j := j) hc f) (clearSet hc f) ↔ pent188 hc f i j := by
  constructor
  · intro no
    apply (observe209 hc f).mpr
    intro x
    by_contra ne
    exact no ⟨{y | value209 hc f y ≠ 1},⟨x,ne⟩,fun _ h => h,fun y h => badStep hc f y h⟩
  intro ok
  rintro ⟨_,⟨x,hx⟩,outside,_⟩
  exact outside x hx ((observe209 hc f).mp ok x)
#print axioms trapIffPent

theorem rankIffPent :
    Ranked (scan (i := i) (j := j) hc f) (clearSet hc f) ↔ pent188 hc f i j :=
  (inclusionIff _ _).2.1.symm.trans (trapIffPent hc f)
#print axioms rankIffPent

theorem readPeriod (x : Obs) {n : ℕ}
    (h : ProbePeriod (trSite hc (prefix158 (site158 f) x.s x.t x.le)) n) :
    value209 hc f x ^ n = 1 := by
  unfold value209
  rw [← map_pow,killPath (path180 hc f x.le x.root) h x.seed,map_one]
#print axioms readPeriod

def spectrum (x : Obs) (n : ℕ) : Prop :=
  ProbePeriod (trSite hc (prefix158 (site158 f) x.s x.t x.le)) n
#print axioms spectrum

/-- Every nontrivial primitive power at a fixed observation faces all
four tests at once, on the same observation and in the same fibre. -/
theorem fixedTests (x : Obs) (fix : scan hc f x = x) (m : ℕ)
    (ne : value209 hc f x ^ m ≠ 1) :
    let z := value209 hc f x ^ m
    (∀ n, spectrum hc f x n → z ^ n = 1) ∧
    (∀ n : ℕ, z ^ n ≠ 1 → ¬ down210 hc f x (z ^ n)) ∧
    ¬ Recheck z ∧ ¬ CrossReads z ∧
    ∀ q, scale211 z q → ∀ s k a, fits211 z q s k a → (q ^ 60) ^ s ≤ k := by
  refine ⟨?_,?_,fun h => ne (recheckUnit h),pairNoGo _ ne,?_⟩
  · intro n h
    rw [← pow_mul,Nat.mul_comm,pow_mul,readPeriod hc f x h,one_pow]
  · intro n nz d
    exact (stopIff hc f x).mp fix (lower210 hc f x _ nz d)
  · intro q h s k a fit
    exact lower211 ne h fit
#print axioms fixedTests

/-- A common prime divisor of every probe period, or no positive
probe period at all. The witness is a power of the original reading. -/
theorem fixedSpectrum (x : Obs) (fix : scan hc f x = x) (ne : value209 hc f x ≠ 1) :
    ∃ m : ℕ, 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      ((∀ n, spectrum hc f x n → n = 0) ∨
        ∃ p : ℕ, Nat.Prime p ∧ (value209 hc f x ^ m) ^ p = 1 ∧
          ∀ n, spectrum hc f x n → p ∣ n) := by
  obtain ⟨m,pos,nz,pr⟩ := extract209 _ ne
  obtain ⟨kills,down,_⟩ := fixedTests hc f x fix m nz
  refine ⟨m,pos,nz,?_⟩
  rcases pr with inf | ⟨p,hp,h⟩
  · refine ⟨Or.inl ⟨inf,fun k hk => down k (inf k hk)⟩,Or.inl ?_⟩
    intro n hn
    by_contra no
    exact inf n (Nat.pos_of_ne_zero no) (kills n hn)
  refine ⟨Or.inr ⟨p,hp,h,fun n a => down n (prime210 _ nz hp h n a)⟩,
    Or.inr ⟨p,hp,h,?_⟩⟩
  intro n hn
  by_contra no
  exact prime210 _ nz hp h n no (kills n hn)
#print axioms fixedSpectrum

theorem badFixed (bad : ¬ pent188 hc f i j) :
    ∃ x : Obs, scan hc f x = x ∧ value209 hc f x ≠ 1 := by
  obtain ⟨x,_,_,ne,_⟩ := minimum210 hc f bad
  have nz : value209 hc f x ≠ 1 := by
    intro e
    exact ne (by rw [e,one_pow])
  obtain ⟨k,_,fix,b⟩ := terminal hc f x nz
  exact ⟨_,fix,b⟩
#print axioms badFixed

/-- Only fixed samples need tests. The probe can depend on the prime.
No finite cardinality, coprime pair, or global phase is required. -/
def Escape : Prop :=
  ∀ x : Obs, scan hc f x = x →
    (∀ p : ℕ, Nat.Prime p → ∃ n, spectrum hc f x n ∧ ¬ p ∣ n) ∨
    (∀ m : ℕ, 0 < m → blocked210 hc f x (value209 hc f x ^ m) →
      Recheck (value209 hc f x ^ m) ∨
      ∃ q s k a, scale211 (value209 hc f x ^ m) q ∧
        fits211 (value209 hc f x ^ m) q s k a ∧ k < (q ^ 60) ^ s)
#print axioms Escape

theorem escapeNoTrap (d : Escape (i := i) (j := j) hc f) :
    NoTrap (scan (i := i) (j := j) hc f) (clearSet hc f) := by
  apply (trapIffPent hc f).mpr
  by_contra bad
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  obtain ⟨m,pos,nz,blocked,lim⟩ := fixedSpectrum hc f x fix ne
  rcases d x fix with primes | tests
  · rcases lim with zero | ⟨p,hp,_,all⟩
    · obtain ⟨n,hn,no⟩ := primes 2 Nat.prime_two
      exact no ((zero n hn).symm ▸ dvd_zero 2)
    obtain ⟨n,hn,no⟩ := primes p hp
    exact no (all n hn)
  obtain ⟨_,_,reject,_,lower⟩ := fixedTests hc f x fix m nz
  rcases tests m pos blocked with re | ⟨q,s,k,a,sc,fit,lt⟩
  · exact reject re
  exact lt.not_ge (lower q sc s k a fit)
#print axioms escapeNoTrap

theorem escapeRank (d : Escape (i := i) (j := j) hc f) :
    Ranked (scan (i := i) (j := j) hc f) (clearSet hc f) :=
  (inclusionIff _ _).2.1.mp (escapeNoTrap hc f d)
#print axioms escapeRank

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allOrbit (d : Escape (i := i) (j := j) hc f)
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact all211 hc f h r ((pent211 hc f).mp ((trapIffPent hc f).mp (escapeNoTrap hc f d))) F
#print axioms allOrbit

end Compare

section Dense

variable {S₀ : ℕ → Type u} [∀ n, SmallCategory (S₀ n)] [∀ n, IsCofiltered (S₀ n)]
  (g : ∀ n, Change (dense197 (S₀ n)) (dense197 (S₀ (n+1))) Cat.{u,u})

theorem denseOrbit (i j : ℕ) :
    NoTrap (scan (i := i) (j := j) catComplete g) (clearSet catComplete g) ∧
    Ranked (scan (i := i) (j := j) catComplete g) (clearSet catComplete g) := by
  have ok : pent188 catComplete g i j := by
    apply (pentCross catComplete g).mpr
    exact catReturn g i j
  exact ⟨(trapIffPent catComplete g).mpr ok,(rankIffPent catComplete g).mpr ok⟩
#print axioms denseOrbit
end Dense
end
end KUOS.Architecture.DependentOriginationEtaMandalaV1
