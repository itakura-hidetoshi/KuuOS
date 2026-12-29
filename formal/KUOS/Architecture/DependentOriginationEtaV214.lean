import KUOS.Architecture.DependentOriginationEtaV213

/-! Finite gcd certificates from jointly detecting readings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
An ambient permutation descends only under stability of the joint image.
Upstream periods with reflexive reach are computed exactly. -/
namespace KUOS.Architecture.DependentOriginationEtaV214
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


section Certificates

def generated214 (S : ℕ → Prop) (n : ℕ) : Prop :=
  ∀ P : ℕ → Prop, (∀ k, S k → P k) →
    (∀ a b, P a → P b → P (Nat.gcd a b)) → P n
#print axioms generated214

theorem leaf214 {S : ℕ → Prop} {n : ℕ} (h : S n) : generated214 S n :=
  fun _ leaf _ => leaf n h
#print axioms leaf214

theorem join214 {S : ℕ → Prop} {a b : ℕ} (h : generated214 S a) (k : generated214 S b) :
    generated214 S (Nat.gcd a b) :=
  fun P leaf join => join a b (h P leaf join) (k P leaf join)
#print axioms join214

theorem common214 (S : ℕ → Prop) :
    generated214 S 1 ↔ ∀ p : ℕ, Nat.Prime p → ∃ n, S n ∧ ¬ p ∣ n := by
  classical
  constructor
  · intro h p hp
    by_contra no
    have d : p ∣ 1 := h (fun n => p ∣ n)
      (fun n hn => by by_contra e; exact no ⟨n,hn,e⟩)
      (fun _ _ a b => Nat.dvd_gcd a b)
    exact hp.ne_one (Nat.eq_one_of_dvd_one d)
  intro avoid
  obtain ⟨k,hk,ne⟩ := avoid 2 Nat.prime_two
  have pos : 0 < k := Nat.pos_of_ne_zero (fun e => ne (e.symm ▸ dvd_zero 2))
  have ex : ∃ n, 0 < n ∧ generated214 S n := ⟨k,pos,leaf214 hk⟩
  let m := Nat.find ex
  have hm : 0 < m ∧ generated214 S m := Nat.find_spec ex
  have eq : m = 1 := by
    by_contra bad
    obtain ⟨n,hn,no⟩ := avoid m.minFac (Nat.minFac_prime bad)
    have d : Nat.gcd m n ∣ m := Nat.gcd_dvd_left _ _
    have lo : 0 < Nat.gcd m n := by
      by_contra! hz
      have z := Nat.eq_zero_of_le_zero hz
      rw [z,zero_dvd_iff] at d
      exact hm.1.ne' d
    have le : m ≤ Nat.gcd m n := Nat.find_min' ex ⟨lo,join214 hm.2 (leaf214 hn)⟩
    have same := le_antisymm le (Nat.le_of_dvd hm.1 d)
    have mn : m ∣ n := dvd_trans (dvd_of_eq same) (Nat.gcd_dvd_right m n)
    exact no (dvd_trans (Nat.minFac_dvd m) mn)
  rw [← eq]
  exact hm.2
#print axioms common214

theorem divides214 {S : ℕ → Prop} {d n : ℕ} (h : generated214 S n)
    (bound : ∀ m, S m → d ∣ m) : d ∣ n :=
  h (fun m => d ∣ m) bound (fun _ _ a b => Nat.dvd_gcd a b)
#print axioms divides214

end Certificates

section Actions
variable {I G H : Type*} [Group G] [Group H]

def shift214 (r : I ≃ I) : (I → G) ≃* (I → G) where
  toFun z i := z (r.symm i)
  invFun z i := z (r i)
  left_inv z := by funext i; exact congrArg z (r.symm_apply_apply i)
  right_inv z := by funext i; exact congrArg z (r.apply_symm_apply i)
  map_mul' _ _ := rfl
#print axioms shift214

theorem outer214 (r : I ≃ I) (a : I) (moved : r a ≠ a) (g : G) (ne : g ≠ 1) :
    ¬ ∃ w : I → G, ∀ z, shift214 r z = w * z * w⁻¹ := by
  classical
  rintro ⟨w,h⟩
  let z := fun i => if i = a then g else (1 : G)
  have e := congrFun (h z) (r a)
  change z (r.symm (r a)) = w (r a) * z (r a) * (w (r a))⁻¹ at e
  simp only [z,Equiv.symm_apply_apply,if_pos rfl,if_neg moved,mul_one,mul_inv_cancel] at e
  exact ne e
#print axioms outer214

def pole214 : Dart ≃ Dart := ⟨flipDart,flipDart,dartTwice,dartTwice⟩
#print axioms pole214

def turn214 : Slot ≃ Slot where
  toFun := slotNext
  invFun s := slotNext (slotNext (slotNext (slotNext s)))
  left_inv := by decide
  right_inv := by decide
#print axioms turn214

theorem actions214 (g : G) (ne : g ≠ 1) :
    (¬ ∃ w : Dart → G, ∀ z, shift214 pole214 z = w * z * w⁻¹) ∧
    (¬ ∃ w : Slot → G, ∀ z, shift214 turn214 z = w * z * w⁻¹) :=
  ⟨outer214 pole214 (incidentDart .north .s0) (by decide) g ne,
    outer214 turn214 .s0 (by decide) g ne⟩
#print axioms actions214

theorem descend214 (r : G →* H) (inj : Function.Injective r) (t : H ≃* H)
    (stable : ∀ z, ∃ w, r w = t (r z)) (back : ∀ z, ∃ w, r w = t.symm (r z)) :
    ∃! p : G ≃* G, ∀ z, r (p z) = t (r z) := by
  choose f hf using stable
  choose k hk using back
  let p : G ≃* G := {
    toFun := f
    invFun := k
    left_inv := fun z => inj (by rw [hk,hf,t.symm_apply_apply])
    right_inv := fun z => inj (by rw [hf,hk,t.apply_symm_apply])
    map_mul' := fun x y => inj (by rw [hf,map_mul,map_mul,map_mul,hf,hf]) }
  refine ⟨p,hf,?_⟩
  intro q hq
  exact MulEquiv.ext fun z => inj ((hq z).trans (hf z).symm)
#print axioms descend214

end Actions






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



section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

theorem retract214 {x y : X} (f : y ⟶ x) (s : x ⟶ y) (e : s ≫ f ≅ 𝟙 x) :
    link176 p y x := by
  let u : F.map s ≫ F.map f ≅ 𝟙 (F.obj x) :=
    (F.mapComp s f).symm ≪≫ F.map₂Iso e ≪≫ F.mapId x
  left
  refine ⟨f,?_⟩
  intro m n eq
  change F.map f ◁ m = F.map f ◁ n at eq
  have same : (F.map s ≫ F.map f) ◁ m = (F.map s ≫ F.map f) ◁ n := by
    rw [Bicategory.comp_whiskerLeft,Bicategory.comp_whiskerLeft,eq]
  apply (Bicategory.whiskerLeft_iff m n).mp
  apply (cancel_epi (u.hom ▷ p.app x)).mp
  rw [← Bicategory.whisker_exchange,← Bicategory.whisker_exchange,same]
#print axioms retract214

end Propagation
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





theorem route214 (x : Obs) (a b : points212 hc f x)
    (r : a.val ⟶ b.val) (s : b.val ⟶ a.val) (e : s ≫ r ≅ 𝟙 b.val) :
    reach213 hc f x a b :=
  Relation.ReflTransGen.single (retract214 _ r s e)
#print axioms route214

theorem action214 (x : Obs) (t : Values208 hc f x.le x.root ≃* Values208 hc f x.le x.root)
    (stable : ∀ z, ∃ w, read208 hc f x.le x.root w = t (read208 hc f x.le x.root z))
    (back : ∀ z, ∃ w, read208 hc f x.le x.root w = t.symm (read208 hc f x.le x.root z)) :
    ∃! p : joint199 hc f x.le x.root ≃* joint199 hc f x.le x.root,
      ∀ z, read208 hc f x.le x.root (p z) = t (read208 hc f x.le x.root z) :=
  descend214 _ (inj208 hc f x.le x.root) t stable back
#print axioms action214

theorem lift214 (x : Obs) (u : Dart → points212 hc f x) (r : Dart → Dart)
    (t : Values208 hc f x.le x.root ≃* Values208 hc f x.le x.root)
    (stable : ∀ z, ∃ w, read208 hc f x.le x.root w = t (read208 hc f x.le x.root z))
    (back : ∀ z, ∃ w, read208 hc f x.le x.root w = t.symm (read208 hc f x.le x.root z))
    (matchAt : ∀ y d, (t y x.extensionObj (u (r d)) = 1 ↔ y x.extensionObj (u d) = 1)) :
    ∃ p : joint199 hc f x.le x.root ≃* joint199 hc f x.le x.root,
      lifts213 (fun d => kernel212 hc f x (u d)) r p.toMonoidHom := by
  obtain ⟨p,h,_⟩ := action214 hc f x t stable back
  refine ⟨p,?_⟩
  intro z d
  change p z ∈ kernel212 hc f x (u (r d)) ↔ z ∈ kernel212 hc f x (u d)
  rw [read212,read212,h]
  exact matchAt _ d
#print axioms lift214

theorem exact214 (x : Obs) (z : joint199 hc f x.le x.root) (n : ℕ) :
    localPeriods213 hc f x z n ↔
      orderOf (read208 hc f x.le x.root z x.extensionObj (base212 hc f x)) ∣ n := by
  rw [orderOf_dvd_iff_pow_eq_one]
  constructor
  · rintro ⟨a,h,e⟩
    exact period213 hc f x h z n e
  exact fun e => ⟨base212 hc f x,Relation.ReflTransGen.refl,e⟩
#print axioms exact214

def size214 (x : Obs) (a : points212 hc f x) : ℕ :=
  Nat.card (CategoryTheory.Aut (face183 hc f x.le x.extensionObj a.val x.root))
#print axioms size214

def detects214 (x : Obs) (S : Set (points212 hc f x)) : Prop :=
  ∀ z : joint199 hc f x.le x.root, (∀ a ∈ S, z ∈ kernel212 hc f x a) →
    z ∈ kernel212 hc f x (base212 hc f x)
#print axioms detects214

def test214 (x : Obs) (n : ℕ) : Prop :=
  spectrum hc f x n ∨ ∃ S : Set (points212 hc f x), S.Nonempty ∧
    detects214 hc f x S ∧ ∀ a ∈ S, size214 hc f x a ∣ n
#print axioms test214

theorem single214 (x : Obs) (a : points212 hc f x) (h : reach213 hc f x a (base212 hc f x)) :
    test214 hc f x (size214 hc f x a) := by
  refine Or.inr ⟨{a},⟨a,rfl⟩,fun _ k => include213 hc f x h (k a rfl),?_⟩
  intro b e
  change b = a at e
  subst b
  exact dvd_refl _
#print axioms single214

theorem pair214 (x : Obs) (a b : points212 hc f x)
    (h : kernel212 hc f x a ⊓ kernel212 hc f x b ≤ kernel212 hc f x (base212 hc f x)) :
    test214 hc f x (Nat.lcm (size214 hc f x a) (size214 hc f x b)) := by
  refine Or.inr ⟨{a,b},⟨a,Or.inl rfl⟩,?_,?_⟩
  · intro z k
    exact h ⟨k a (Or.inl rfl),k b (Or.inr rfl)⟩
  intro c hc₀
  rcases hc₀ with e|e
  · change c = a at e
    rw [e]
    exact Nat.dvd_lcm_left _ _
  change c = b at e
  rw [e]
  exact Nat.dvd_lcm_right _ _
#print axioms pair214

theorem kill214 (x : Obs) {n : ℕ} (h : test214 hc f x n) :
    value209 hc f x ^ n = 1 := by
  rcases h with spec|⟨S,_,detect,bounds⟩
  · exact readPeriod hc f x spec
  let w : joint199 hc f x.le x.root := ⟨x.seed,Subgroup.subset_closure x.actual⟩
  have hit : w ^ n ∈ kernel212 hc f x (base212 hc f x) := by
    apply detect
    intro a ha
    let k := (observeGroup186 hc f x.le x.extensionObj a.val x.root).comp
      (joint199 hc f x.le x.root).subtype
    change k (w ^ n) = 1
    rw [map_pow]
    exact orderOf_dvd_iff_pow_eq_one.mp
      (dvd_trans (orderOf_dvd_of_pow_eq_one pow_card_eq_one') (bounds a ha))
  have h₀ := (read212 hc f x _ _).mp hit
  have hw : read208 hc f x.le x.root (w ^ n) x.extensionObj (base212 hc f x) =
      value209 hc f x ^ n := by
    change observeGroup186 hc f x.le x.extensionObj x.pointObj x.root (x.seed ^ n) = _
    exact map_pow _ _ _
  exact hw.symm.trans h₀
#print axioms kill214

theorem order214 (x : Obs) {n : ℕ} (h : generated214 (test214 hc f x) n) :
    orderOf (value209 hc f x) ∣ n :=
  divides214 h (fun _ e => orderOf_dvd_of_pow_eq_one (kill214 hc f x e))
#print axioms order214

theorem finite214 (x : Obs) (a : points212 hc f x)
    (h : reach213 hc f x a (base212 hc f x))
    [Finite (CategoryTheory.Aut (face183 hc f x.le x.extensionObj a.val x.root))] :
    ∀ m : ℕ, ¬ ∀ n : ℕ, 0 < n → (value209 hc f x ^ m) ^ n ≠ 1 := by
  intro m inf
  have pos : 0 < size214 hc f x a := Nat.card_pos
  apply inf _ pos
  rw [← pow_mul,Nat.mul_comm,pow_mul,kill214 hc f x (single214 hc f x a h),one_pow]
#print axioms finite214

theorem coprime214 (x : Obs) {n m : ℕ} (a : test214 hc f x n) (b : test214 hc f x m)
    (co : Nat.Coprime n m) : value209 hc f x = 1 := by
  have h := order214 hc f x (join214 (leaf214 a) (leaf214 b))
  rw [co.gcd_eq_one] at h
  have e := orderOf_dvd_iff_pow_eq_one.mp h
  rwa [pow_one] at e
#print axioms coprime214

theorem fixed214 (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ), scan hc f x = x ∧ 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      ((∀ n, generated214 (test214 hc f x) n → n = 0) ∨
        ∃ p : ℕ, Nat.Prime p ∧ (value209 hc f x ^ m) ^ p = 1 ∧
          ∀ n, generated214 (test214 hc f x) n → p ∣ n) := by
  obtain ⟨x,m,_,fix,pos,ne,_,blk,_⟩ := residual213 hc f bad
  refine ⟨x,m,fix,pos,ne,blk,?_⟩
  have kill (n : ℕ) (h : generated214 (test214 hc f x) n) :
      (value209 hc f x ^ m) ^ n = 1 := by
    rw [← pow_mul,Nat.mul_comm,pow_mul,orderOf_dvd_iff_pow_eq_one.mp (order214 hc f x h),one_pow]
  rcases blk with ⟨inf,_⟩|⟨p,hp,e,_⟩
  · left
    intro n h
    by_contra no
    exact inf n (Nat.pos_of_ne_zero no) (kill n h)
  right
  refine ⟨p,hp,e,?_⟩
  intro n h
  by_contra no
  exact prime210 _ ne hp e n no (kill n h)
#print axioms fixed214

def certificate214 : Prop :=
  ∀ x : Obs, scan hc f x = x →
    generated214 (test214 hc f x) 1 ∨ Recheck (value209 hc f x)
#print axioms certificate214

theorem primes214 (x : Obs) {n : ℕ} (h : test214 hc f x n) :
    generated214 (test214 hc f x) 1 ↔
      ∀ p : ℕ, Nat.Prime p → p ∣ n → ∃ k, test214 hc f x k ∧ ¬ p ∣ k := by
  rw [common214]
  constructor
  · exact fun all p hp _ => all p hp
  intro check p hp
  by_cases d : p ∣ n
  · exact check p hp d
  exact ⟨n,h,d⟩
#print axioms primes214

theorem three214 (x : Obs) (u : test214 hc f x 6) (v : test214 hc f x 10)
    (w : test214 hc f x 15) : value209 hc f x = 1 := by
  have one : generated214 (test214 hc f x) 1 := by
    have h := join214 (join214 (leaf214 u) (leaf214 v)) (leaf214 w)
    rwa [show Nat.gcd (Nat.gcd 6 10) 15 = 1 by decide] at h
  have e := orderOf_dvd_iff_pow_eq_one.mp (order214 hc f x one)
  rwa [pow_one] at e
#print axioms three214

theorem finiteCheck214
    (data : ∀ x : Obs, scan hc f x = x →
      ∃ n, 0 < n ∧ test214 hc f x n ∧
        ∀ p : ℕ, p ≤ n → Nat.Prime p → p ∣ n → ∃ k, test214 hc f x k ∧ ¬ p ∣ k) :
    certificate214 (i := i) (j := j) hc f := by
  intro x fixed
  obtain ⟨n,pos,h,check⟩ := data x fixed
  left
  exact (primes214 hc f x h).mpr (fun p hp d => check p (Nat.le_of_dvd pos d) hp d)
#print axioms finiteCheck214

theorem finiteObstruction214 (bad : ¬ pent188 hc f i j)
    (positive : ∀ x : Obs, scan hc f x = x → ∃ n, 0 < n ∧ test214 hc f x n) :
    ∃ (x : Obs) (m p n : ℕ), scan hc f x = x ∧ 0 < m ∧
      value209 hc f x ^ m ≠ 1 ∧ Nat.Prime p ∧ (value209 hc f x ^ m) ^ p = 1 ∧
      0 < n ∧ test214 hc f x n ∧ p ≤ n ∧ ∀ k, test214 hc f x k → p ∣ k := by
  obtain ⟨x,m,fix,pos,ne,_,alt⟩ := fixed214 hc f bad
  obtain ⟨n,hn,h⟩ := positive x fix
  rcases alt with zero|⟨p,hp,kills,common⟩
  · exact (hn.ne' (zero n (leaf214 h))).elim
  exact ⟨x,m,p,n,fix,pos,ne,hp,kills,hn,h,Nat.le_of_dvd hn (common n (leaf214 h)),
    fun k hk => common k (leaf214 hk)⟩
#print axioms finiteObstruction214

theorem pent214 (d : certificate214 (i := i) (j := j) hc f) : pent188 hc f i j := by
  by_contra bad
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  apply ne
  rcases d x fix with h|h
  · have e := orderOf_dvd_iff_pow_eq_one.mp (order214 hc f x h)
    rwa [pow_one] at e
  exact recheckUnit h
#print axioms pent214

theorem ranked214 (d : certificate214 (i := i) (j := j) hc f) :
    NoTrap (scan (i := i) (j := j) hc f) (clearSet hc f) ∧
    Ranked (scan (i := i) (j := j) hc f) (clearSet hc f) := by
  have ok : pent188 hc f i j := pent214 hc f d
  exact ⟨(trapIffPent hc f).mpr ok,(rankIffPent hc f).mpr ok⟩
#print axioms ranked214

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all214 (d : certificate214 (i := i) (j := j) hc f)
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
  exact all213 hc f h r ((pent213 hc f).mp (pent214 hc f d)) F
#print axioms all214

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV214
