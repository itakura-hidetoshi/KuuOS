import KUOS.Architecture.DependentOriginationEtaV214
/-! Canonical detecting families, image periods and finite symmetry.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV215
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
set_option maxHeartbeats 6000000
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

set_option maxHeartbeats 6000000





local notation "Obs" => Sample209 hc f i j





def pool215 (x : Obs) (n : ℕ) : Set (points212 hc f x) :=
  {a | size214 hc f x a ∣ n}
#print axioms pool215

theorem normalize215 (x : Obs) (n : ℕ) :
    test214 hc f x n ↔ spectrum hc f x n ∨
      (pool215 hc f x n).Nonempty ∧ detects214 hc f x (pool215 hc f x n) := by
  constructor
  · rintro (h|⟨S,⟨a,ha⟩,d,b⟩)
    · exact Or.inl h
    exact Or.inr ⟨⟨a,b a ha⟩,fun z hz => d z (fun c e => hz c (b c e))⟩
  rintro (h|⟨ne,d⟩)
  · exact Or.inl h
  exact Or.inr ⟨_,ne,d,fun _ e => e⟩
#print axioms normalize215

theorem generatedPool215 (x : Obs) :
    detects214 hc f x (pool215 hc f x (size214 hc f x (base212 hc f x))) :=
  fun _ h => h _ (dvd_refl _)
#print axioms generatedPool215

theorem failure215 (x : Obs) (n : ℕ) (ne : (pool215 hc f x n).Nonempty)
    (miss : ¬ test214 hc f x n) :
    ∃ z : joint199 hc f x.le x.root, z ∉ kernel212 hc f x (base212 hc f x) ∧
      ∀ a ∈ pool215 hc f x n, z ∈ kernel212 hc f x a := by
  by_contra no
  apply miss
  apply (normalize215 hc f x n).mpr
  refine Or.inr ⟨ne,?_⟩
  intro z hz
  by_contra e
  exact no ⟨z,e,hz⟩
#print axioms failure215

theorem positive215 (x : Obs) (a : points212 hc f x)
    (h : reach213 hc f x a (base212 hc f x))
    [Finite (CategoryTheory.Aut (face183 hc f x.le x.extensionObj a.val x.root))] :
    (∃ n, 0 < n ∧ test214 hc f x n) ∧
      ∀ m : ℕ, ¬ ∀ n : ℕ, 0 < n → (value209 hc f x ^ m) ^ n ≠ 1 :=
  ⟨⟨size214 hc f x a,Nat.card_pos,single214 hc f x a h⟩,finite214 hc f x a h⟩
#print axioms positive215

def imageTest215 (x : Obs) (n : ℕ) : Prop :=
  test214 hc f x n ∨ ∃ S : Set (points212 hc f x), S.Nonempty ∧
    detects214 hc f x S ∧ ∀ a ∈ S, ∀ z : joint199 hc f x.le x.root,
      z ^ n ∈ kernel212 hc f x a
#print axioms imageTest215

theorem imageSound215 (x : Obs) {n : ℕ} (h : imageTest215 hc f x n) :
    value209 hc f x ^ n = 1 := by
  rcases h with h|⟨S,_,d,b⟩
  · exact kill214 hc f x h
  let w : joint199 hc f x.le x.root := ⟨x.seed,Subgroup.subset_closure x.actual⟩
  have hit := d (w ^ n) (fun a ha => b a ha w)
  have h₀ := (read212 hc f x _ _).mp hit
  change observeGroup186 hc f x.le x.extensionObj x.pointObj x.root (x.seed ^ n) = 1 at h₀
  rw [map_pow] at h₀
  exact h₀
#print axioms imageSound215

def reader215 (x : Obs) (a : points212 hc f x) :=
  (observeGroup186 hc f x.le x.extensionObj a.val x.root).comp
    (joint199 hc f x.le x.root).subtype
#print axioms reader215

theorem imagePeriod215 (x : Obs) (a : points212 hc f x)
    (h : reach213 hc f x a (base212 hc f x))
    [Finite (reader215 hc f x a).range] :
    ∃ n, 0 < n ∧ imageTest215 hc f x n := by
  let k := reader215 hc f x a
  refine ⟨Nat.card k.range,Nat.card_pos,Or.inr
    ⟨{a},⟨a,rfl⟩,fun _ e => include213 hc f x h (e a rfl),?_⟩⟩
  intro b hb z
  change b = a at hb
  subst b
  change k (z ^ Nat.card k.range) = 1
  rw [map_pow]
  exact congrArg (fun y : k.range => y.val)
    (show (k.rangeRestrict z) ^ Nat.card k.range = 1 from pow_card_eq_one')
#print axioms imagePeriod215

theorem imageClear215 (x : Obs)
    (avoid : ∀ p : ℕ, Nat.Prime p → ∃ n, imageTest215 hc f x n ∧ ¬ p ∣ n) :
    value209 hc f x = 1 := by
  have d : orderOf (value209 hc f x) ∣ 1 :=
    divides214 ((common214 _).mpr avoid)
      (fun _ h => orderOf_dvd_of_pow_eq_one (imageSound215 hc f x h))
  have e := orderOf_dvd_iff_pow_eq_one.mp d
  rwa [pow_one] at e
#print axioms imageClear215

theorem imagePent215 (h : ∀ x : Obs, scan hc f x = x →
    ∀ p : ℕ, Nat.Prime p → ∃ n, imageTest215 hc f x n ∧ ¬ p ∣ n) :
    pent188 hc f i j := by
  by_contra bad
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  exact ne (imageClear215 hc f x (h x fix))
#print axioms imagePent215

def pairs215 : Prop :=
  ∀ x : Obs, scan hc f x = x → ∃ n, 0 < n ∧ test214 hc f x n ∧
    ∀ p : ℕ, p ≤ n → Nat.Prime p → p ∣ n →
      ∃ a b : points212 hc f x,
        kernel212 hc f x a ⊓ kernel212 hc f x b ≤ kernel212 hc f x (base212 hc f x) ∧
        ¬ p ∣ size214 hc f x a ∧ ¬ p ∣ size214 hc f x b
#print axioms pairs215

theorem avoid215 (x : Obs) {p : ℕ} (hp : Nat.Prime p) (a b : points212 hc f x)
    (d : kernel212 hc f x a ⊓ kernel212 hc f x b ≤ kernel212 hc f x (base212 hc f x))
    (u : ¬ p ∣ size214 hc f x a) (v : ¬ p ∣ size214 hc f x b) :
    ∃ k, test214 hc f x k ∧ ¬ p ∣ k := by
  refine ⟨_,pair214 hc f x a b d,fun e => ?_⟩
  have m : p ∣ size214 hc f x a * size214 hc f x b :=
    dvd_trans e (Nat.lcm_dvd (dvd_mul_right _ _) (dvd_mul_left _ _))
  exact (hp.dvd_mul.mp m).elim u v
#print axioms avoid215

theorem cert215 (d : pairs215 (i := i) (j := j) hc f) :
    certificate214 (i := i) (j := j) hc f := by
  apply finiteCheck214
  intro x fix
  obtain ⟨n,pos,h,k⟩ := d x fix
  refine ⟨n,pos,h,?_⟩
  intro p le hp div
  obtain ⟨a,b,e,u,v⟩ := k p le hp div
  exact avoid215 hc f x hp a b e u v
#print axioms cert215

theorem obstruction215 (bad : ¬ pent188 hc f i j)
    (positive : ∀ x : Obs, scan hc f x = x → ∃ n, 0 < n ∧ test214 hc f x n) :
    ∃ (x : Obs) (p n : ℕ), scan hc f x = x ∧ Nat.Prime p ∧ p ≤ n ∧
      ¬ generated214 (test214 hc f x) 1 ∧
      ∀ a b : points212 hc f x, ¬ p ∣ size214 hc f x a → ¬ p ∣ size214 hc f x b →
        ∃ z : joint199 hc f x.le x.root, z ∈ kernel212 hc f x a ∧
          z ∈ kernel212 hc f x b ∧ z ∉ kernel212 hc f x (base212 hc f x) := by
  obtain ⟨x,_,p,n,fix,_,_,hp,_,_,h,le,c⟩ := finiteObstruction214 hc f bad positive
  refine ⟨x,p,n,fix,hp,le,?_,?_⟩
  · intro gen
    obtain ⟨k,hk,no⟩ := (primes214 hc f x h).mp gen p hp (c n h)
    exact no (c k hk)
  intro a b u v
  by_contra no
  have e : kernel212 hc f x a ⊓ kernel212 hc f x b ≤ kernel212 hc f x (base212 hc f x) := by
    intro z hz
    by_contra ne
    exact no ⟨z,hz.1,hz.2,ne⟩
  obtain ⟨k,hk,miss⟩ := avoid215 hc f x hp a b e u v
  exact miss (c k hk)
#print axioms obstruction215

theorem reverse215 {A : Type*} {B : Type*} [Group B] (r : A → B) (t : B ≃* B)
    (forward : ∀ z, ∃ w, r w = t (r z))
    (cycle : ∀ y, t (t y) = y ∨ t (t (t (t (t y)))) = y) :
    ∀ z, ∃ w, r w = t.symm (r z) := by
  intro z
  obtain ⟨a,ha⟩ := forward z
  rcases cycle (r z) with e|e
  · refine ⟨a,t.injective ?_⟩
    rw [ha,e,t.apply_symm_apply]
  obtain ⟨b,hb⟩ := forward a
  obtain ⟨c,hc'⟩ := forward b
  obtain ⟨d,hd⟩ := forward c
  refine ⟨d,t.injective ?_⟩
  rw [hd,hc',hb,ha,e,t.apply_symm_apply]
#print axioms reverse215

theorem cyclic215 (x : Obs) (t : Values208 hc f x.le x.root ≃* Values208 hc f x.le x.root)
    (forward : ∀ z, ∃ w, read208 hc f x.le x.root w = t (read208 hc f x.le x.root z))
    (cycle : ∀ y, t (t y) = y ∨ t (t (t (t (t y)))) = y) :
    ∃! p : joint199 hc f x.le x.root ≃* joint199 hc f x.le x.root,
      ∀ z, read208 hc f x.le x.root (p z) = t (read208 hc f x.le x.root z) := by
  exact action214 hc f x t forward
    (reverse215 (read208 hc f x.le x.root) t forward cycle)
#print axioms cyclic215

theorem ranked215 (d : pairs215 (i := i) (j := j) hc f) :
    NoTrap (scan (i := i) (j := j) hc f) (clearSet hc f) ∧
    Ranked (scan (i := i) (j := j) hc f) (clearSet hc f) :=
  ranked214 hc f (cert215 hc f d)
#print axioms ranked215

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all215 (d : pairs215 (i := i) (j := j) hc f)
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
  exact all214 hc f h r (cert215 hc f d) F
#print axioms all215

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV215
