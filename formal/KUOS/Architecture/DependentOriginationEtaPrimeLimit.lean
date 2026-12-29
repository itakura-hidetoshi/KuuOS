import KUOS.Architecture.DependentOriginationEtaPrimeResidual
/-! Finite and joint detection, locally realized inverse-limit readings
and exact persistence of signed C60 residuals.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No completion point is promoted to a group element without a realizer. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaV217
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaV211
open KUOS.Architecture.DependentOriginationEtaV210Parity
open KUOS.Architecture.C60PoleExchange
open Kuu.F112.Physical
set_option autoImplicit false
set_option maxHeartbeats 16000000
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


section Compare





variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 16000000





local notation "Obs" => Sample209 hc f i j






section Detection
variable {I A : Type*} [Group A] (L : I → Subgroup A) {p : ℕ} (c : charsR A p)

def jointD : Prop :=
  ∀ z : A, (∀ i, z ∈ L i) → c.val z = 0
#print axioms jointD

def localD (b : ZMod p) : Prop :=
  ∀ S : Finset I, ∃ z : A, (∀ i ∈ S, z ∈ L i) ∧ c.val z = b
#print axioms localD

def globalD (b : ZMod p) : Prop :=
  ∃ z : A, (∀ i, z ∈ L i) ∧ c.val z = b
#print axioms globalD

theorem monotoneD (h : seenR L p c) : jointD L c := by
  obtain ⟨S,d⟩ := h
  exact fun z hz => d z (fun a _ => hz a)
#print axioms monotoneD

theorem unitD : c.val 1 = 0 := by
  have h := powerT c.val c.property 1 0
  rwa [pow_zero,Nat.cast_zero,zero_mul] at h
#print axioms unitD

theorem scaleD (hp : p.Prime) (z : A) (ne : c.val z ≠ 0) (b : ZMod p) :
    ∃ n : ℕ, c.val (z^n) = b := by
  letI : Fact p.Prime := ⟨hp⟩
  refine ⟨(b / c.val z).val,?_⟩
  rw [powerT c.val c.property,ZMod.natCast_zmod_val,div_mul_cancel₀ _ ne]
#print axioms scaleD

theorem fullD (hp : p.Prime) (miss : ¬ seenR L p c) (b : ZMod p) : localD L c b := by
  intro S
  have bad : ¬ ∀ z : A, (∀ a ∈ S, z ∈ L a) → c.val z = 0 :=
    fun h => miss ⟨S,h⟩
  obtain ⟨z,h⟩ := not_forall.mp bad
  have ok : ∀ a ∈ S, z ∈ L a := by
    by_contra no
    exact h (fun e => (no e).elim)
  obtain ⟨n,e⟩ := scaleD c hp z (fun u => h (fun _ => u)) b
  exact ⟨z^n,fun a ha => (L a).pow_mem (ok a ha) n,e⟩
#print axioms fullD

theorem criterionD (hp : p.Prime) :
    (seenR L p c ↔ jointD L c) ↔ ∀ b, localD L c b → globalD L c b := by
  letI : Fact p.Prime := ⟨hp⟩
  constructor
  · intro eq b localHit
    by_cases h : jointD L c
    · obtain ⟨S,det⟩ := eq.mpr h
      obtain ⟨z,hz,e⟩ := localHit S
      exact ⟨1,fun a => (L a).one_mem,(unitD c).trans ((det z hz).symm.trans e)⟩
    unfold jointD at h
    obtain ⟨z,hz⟩ := not_forall.mp h
    have ok : ∀ a, z ∈ L a := by
      by_contra no
      exact hz (fun e => (no e).elim)
    obtain ⟨n,e⟩ := scaleD c hp z (fun u => hz (fun _ => u)) b
    exact ⟨z^n,fun a => (L a).pow_mem (ok a) n,e⟩
  intro complete
  refine ⟨monotoneD L c,?_⟩
  intro joint
  by_contra miss
  obtain ⟨z,hz,e⟩ := complete 1 (fullD L c hp miss 1)
  exact one_ne_zero (e.symm.trans (joint z hz))
#print axioms criterionD

theorem budgetD (k : ℕ) (cap : budget212 L k) : seenR L p c ↔ jointD L c := by
  refine ⟨monotoneD L c,?_⟩
  intro d
  have all : ∀ z : A, (∀ a, z ∈ L a) → z ∈ ⨅ a, L a :=
    fun _ h => Subgroup.mem_iInf.mpr h
  obtain ⟨S,h⟩ := compress217 L _ cap all
  exact ⟨S,fun z hz => d z (Subgroup.mem_iInf.mp (h z hz))⟩
#print axioms budgetD

theorem freshD (d : jointD L c) (S : Finset I) (z : A)
    (hit : ∀ a ∈ S, z ∈ L a) (ne : c.val z ≠ 0) :
    ∃ a, a ∉ S ∧ z ∉ L a := by
  obtain ⟨a,ha⟩ := not_forall.mp (show ¬ ∀ a, z ∈ L a from fun h => ne (d z h))
  exact ⟨a,fun h => ha (hit a h),ha⟩
#print axioms freshD
end Detection

section Example
def moduliD (i : ℕ) : Subgroup (Multiplicative ℤ) where
  carrier := {z | (↑(3*i+1 : ℕ) : ℤ) ∣ z.toAdd}
  one_mem' := dvd_zero _
  mul_mem' := fun ha hb => dvd_add ha hb
  inv_mem' := fun ha => dvd_neg.mpr ha
#print axioms moduliD

def threeD : charsR (Multiplicative ℤ) 3 :=
  ⟨fun a => (a.toAdd : ZMod 3), by
    intro a b
    change ((a.toAdd + b.toAdd : ℤ) : ZMod 3) = _
    rw [Int.cast_add]⟩
#print axioms threeD

theorem counterD : jointD moduliD threeD ∧ ¬ seenR moduliD 3 threeD := by
  constructor
  · intro z hz
    let i := z.toAdd.natAbs
    have dv : (↑(3*i+1 : ℕ) : ℤ) ∣ z.toAdd := hz i
    obtain ⟨k,hk⟩ := dv
    have eq := congrArg Int.natAbs hk
    rw [Int.natAbs_mul,Int.natAbs_natCast] at eq
    have le : 3*i+1 ∣ i := ⟨k.natAbs,eq⟩
    have zero : i = 0 := by
      by_contra ne
      have := Nat.le_of_dvd (Nat.pos_of_ne_zero ne) le
      omega
    have e : z.toAdd = 0 := Int.natAbs_eq_zero.mp zero
    change (z.toAdd : ZMod 3) = 0
    rw [e,Int.cast_zero]
  rintro ⟨S,h⟩
  obtain ⟨n,d,no⟩ := multiple217 3 (by decide) (fun i : ℕ => 3*i+1)
    (by intro i; change ¬ 3 ∣ 3*i+1; rintro ⟨k,e⟩; omega) S
  have e := h (Multiplicative.ofAdd (n : ℤ)) (by
    intro a ha
    change (↑(3*a+1 : ℕ) : ℤ) ∣ (n : ℤ)
    exact_mod_cast d a ha)
  change ((n : ℤ) : ZMod 3) = 0 at e
  rw [Int.cast_natCast] at e
  exact no ((ZMod.natCast_eq_zero_iff n 3).mp e)
#print axioms counterD
end Example

theorem clockD (p : ℕ) (hp : p.Prime) :
    ∃ m : ℕ → ℕ, ∀ n, 0 < m n ∧ (m n : ZMod p) = 1 ∧
      ∀ d : ℕ, d ≤ n → ¬ p ∣ d → d ∣ m n := by
  classical
  letI : Fact p.Prime := ⟨hp⟩
  let w := fun d : ℕ => if p ∣ d then 1 else d
  have free : ∀ d, ¬ p ∣ w d := by
    intro d
    unfold w
    split
    · exact fun h => hp.ne_one (Nat.eq_one_of_dvd_one h)
    exact ‹¬ p ∣ d›
  have step : ∀ n : ℕ, ∃ k : ℕ, 0 < k ∧ (k : ZMod p) = 1 ∧
      ∀ d : ℕ, d ≤ n → ¬ p ∣ d → d ∣ k := by
    intro n
    obtain ⟨q,dv,no⟩ := multiple217 p hp w free (Finset.range (n+1))
    obtain ⟨k,e,h⟩ := normR p q hp no
    refine ⟨k,Nat.pos_of_ne_zero ?_,h,?_⟩
    · intro zero
      rw [zero,Nat.cast_zero] at h
      exact zero_ne_one h
    intro d le nd
    have hit := dv d (Finset.mem_range.mpr (Nat.lt_succ_of_le le))
    rw [show w d = d by exact if_neg nd] at hit
    exact dvd_trans hit e
  choose m hm using step
  exact ⟨m,hm⟩
#print axioms clockD

def periodD (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (a : externalT hc f x p z) : ℕ := orderOf (reader215 hc f x a.val z)
#print axioms periodD

def pathD (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) (m : ℕ → ℕ) : Prop :=
  ∀ n : ℕ, 0 < m n ∧ (m n : ZMod p) = 1 ∧
    (∀ a, periodD hc f x p z a ≤ n → z ^ m n ∈ probeT hc f x p z a) ∧
    ∀ c : charsR (joint199 hc f x.le x.root) p, c.val (z ^ m n) = c.val z
#print axioms pathD

theorem buildD (x : Obs) (p : ℕ) (hp : p.Prime) :
    ∃ m : ℕ → ℕ, ∀ z : joint199 hc f x.le x.root, pathD hc f x p z m := by
  obtain ⟨m,h⟩ := clockD p hp
  refine ⟨m,fun z n => ?_⟩
  obtain ⟨pos,e,dv⟩ := h n
  refine ⟨pos,e,?_,?_⟩
  · intro a le
    exact powerMember217 (reader215 hc f x a.val) z _
      (dv _ le a.property.2)
  intro c
  rw [powerT c.val c.property,e,one_mul]
#print axioms buildD

theorem limitD (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (m : ℕ → ℕ) (h : pathD hc f x p z m) (S : Finset (externalT hc f x p z)) :
    ∃ N : ℕ, ∀ n ≥ N, (∀ a ∈ S, reader215 hc f x a.val (z ^ m n) = 1) ∧
      ∀ c : charsR (joint199 hc f x.le x.root) p, c.val (z ^ m n) = c.val z := by
  classical
  refine ⟨S.sup (periodD hc f x p z),fun n le => ⟨?_,(h n).2.2.2⟩⟩
  intro a ha
  exact (h n).2.2.1 a ((Finset.le_sup (f := periodD hc f x p z) ha).trans le)
#print axioms limitD

theorem outsideD {G : Type*} [Group G] {y : G} (ne : y ≠ 1) : ¬ Recheck y :=
  fun r => ne (recheckUnit r)
#print axioms outsideD

theorem unboundD {I A : Type*} [Group A] (L : I → Subgroup A)
    {p : ℕ} (c : charsR A p) (d : jointD L c) (u : I → ℕ)
    (w : A) (n : ℕ) (early : ∀ a, u a ≤ n → w ∈ L a)
    (ne : c.val w ≠ 0) : ∃ a, n < u a ∧ w ∉ L a := by
  have miss : ¬ ∀ a, w ∈ L a := fun all => ne (d w all)
  obtain ⟨a,no⟩ := not_forall.mp miss
  exact ⟨a,lt_of_not_ge (fun le => no (early a le)),no⟩
#print axioms unboundD

theorem escapeD (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (m : ℕ → ℕ) (h : pathD hc f x p z m)
    (c : charsR (joint199 hc f x.le x.root) p)
    (det : jointD (probeT hc f x p z) c) (ne : c.val z ≠ 0) (n : ℕ) :
    ∃ a, n < periodD hc f x p z a ∧ z ^ m n ∉ probeT hc f x p z a :=
  unboundD (probeT hc f x p z) c det (periodD hc f x p z)
    (z ^ m n) n (h n).2.2.1 (fun e => ne (((h n).2.2.2 c).symm.trans e))
#print axioms escapeD

theorem recheckD {A B : Type*} [Group A] [Group B] (k : A →* B) (w : A)
    (h : w ∉ k.ker) : ¬ Recheck (k w) :=
  outsideD (show k w ≠ 1 from h)
#print axioms recheckD

theorem boundedD (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p)
    (det : jointD (probeT hc f x p z) c)
    (bound : ∃ k, ∀ a, periodD hc f x p z a ≤ k) :
    c.val z = 0 := by
  obtain ⟨m,h⟩ := buildD hc f x p hp
  obtain ⟨k,hk⟩ := bound
  exact (((h z k).2.2.2 c).symm.trans (det _ (fun a => (h z k).2.2.1 a (hk a))))
#print axioms boundedD

theorem stopD (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p)
    (det : jointD (probeT hc f x p z) c)
    (bound : ∃ k, ∀ a, periodD hc f x p z a ≤ k) (v : Vertex) (s a : Slot) :
    residualR (c.val ∘ liftT v s z) v a +
      residualR (c.val ∘ liftT v s z) v (turn214 a) = 0 := by
  rw [realizeT c.val c.property,boundedD hc f x p hp z c det bound]
  simp [residualR,slopeP,contrastP,markT]
#print axioms stopD

theorem persistD (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (m : ℕ → ℕ) (h : pathD hc f x p z m)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0)
    (n : ℕ) (v : Vertex) (s : Slot) :
    residualR (c.val ∘ liftT v s (z ^ m n)) v (turn214 s) = -c.val z ∧
    ¬ ∀ a : Slot, residualR (c.val ∘ liftT v s (z ^ m n)) v a +
      residualR (c.val ∘ liftT v s (z ^ m n)) v (turn214 a) = 0 := by
  rw [realizeT c.val c.property,(h n).2.2.2 c]
  refine ⟨(nextT v s _).2.2,fun alt => ?_⟩
  exact ne ((recoverT v s _).symm.trans (alternateR _ v alt s).2)
#print axioms persistD

theorem splitD (bad : ¬ pent188 hc f i j) :
    ∃ x : Obs, scan hc f x = x ∧
      ∃ p : ℕ, p.Prime ∧ ∃ c : charsR (joint199 hc f x.le x.root) p,
        ∃ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
          (w : g ∈ seeds199 hc f x.le x.root),
          let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure w⟩
          c.val z ≠ 0 ∧ ∃ m : ℕ → ℕ, pathD hc f x p z m ∧
            ((∀ b, globalD (probeT hc f x p z) c b) ∨
              (jointD (probeT hc f x p z) c ∧
               (∀ b, localD (probeT hc f x p z) c b) ∧
               ∀ n : ℕ, ∃ a, n < periodD hc f x p z a ∧
                  z ^ m n ∉ probeT hc f x p z a)) := by
  obtain ⟨x,fix,p,hp,c,g,w,ne,miss,_⟩ := hiddenR hc f bad
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure w⟩
  obtain ⟨m,h⟩ := buildD hc f x p hp
  refine ⟨x,fix,p,hp,c,g,w,ne,m,h z,?_⟩
  have localAll := fullD (probeT hc f x p z) c hp miss
  by_cases d : jointD (probeT hc f x p z) c
  · refine Or.inr ⟨d,localAll,fun n => ?_⟩
    exact escapeD hc f x p z m (h z) c d ne n
  have same : seenR (probeT hc f x p z) p c ↔ jointD (probeT hc f x p z) c :=
    ⟨monotoneD _ _,fun u => (d u).elim⟩
  exact Or.inl (fun b => (criterionD _ c hp).mp same b (localAll b))
#print axioms splitD

def boundsD : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    ∀ c : charsR (joint199 hc f x.le x.root) p,
    ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (w : g ∈ seeds199 hc f x.le x.root),
      let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure w⟩
      jointD (probeT hc f x p z) c ∧ ∃ k, ∀ a, periodD hc f x p z a ≤ k
#print axioms boundsD

theorem propagateD (d : boundsD (i := i) (j := j) hc f) :
    propagationR (i := i) (j := j) hc f := by
  intro x fix p hp c g w
  obtain ⟨det,cap⟩ := d x fix p hp c g w
  exact ⟨.north,.s0,stopD hc f x p hp ⟨g,Subgroup.subset_closure w⟩ c det cap .north .s0⟩
#print axioms propagateD

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allD (d : boundsD (i := i) (j := j) hc f)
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
  exact allR hc f h r (propagateD hc f d) F
#print axioms allD

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeLimit
