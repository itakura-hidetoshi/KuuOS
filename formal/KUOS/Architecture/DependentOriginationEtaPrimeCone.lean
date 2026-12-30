import KUOS.Architecture.DependentOriginationEtaPrimeCompletion
/-! Observation cones, coset compactness and prime obstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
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

def coverN (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) (u : Dart → points212 hc f x) :=
  ∀ a : externalT hc f x p z, ∃ d, ∃ b : externalT hc f x p z,
    u d = b.val ∧ reach213 hc f x b.val a.val
#print axioms coverN

theorem coneN (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x) :
    coverN hc f x p z u ↔
    ∀ S : Set (externalT hc f x p z), S.Nonempty →
      (∀ a ∈ S, ∀ d, u d ≠ a.val) →
      ∃ a ∈ S, ∃ b ∉ S, reach213 hc f x b.val a.val := by
  constructor
  · rintro h S ⟨a,ha⟩ off
    obtain ⟨d,b,e,r⟩ := h a
    exact ⟨a,ha,b,fun hb => off b hb d e,r⟩
  intro escape t
  let S : Set (externalT hc f x p z) := {b | reach213 hc f x b.val t.val}
  by_contra no
  have off : ∀ a ∈ S, ∀ d, u d ≠ a.val := fun a ha d e => no ⟨d,a,e,ha⟩
  obtain ⟨a,ha,b,hb,r⟩ := escape S ⟨t,Relation.ReflTransGen.refl⟩ off
  exact hb (Relation.ReflTransGen.trans r ha)
#print axioms coneN

theorem rankN (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x) (h : coverN hc f x p z u) :
    ∃ rank : externalT hc f x p z → ℕ, (∀ a, rank a ≤ 1) ∧
      ∀ a : externalT hc f x p z, (∃ d, u d = a.val) ∨
        ∃ b, rank b < rank a ∧ reach213 hc f x b.val a.val := by
  classical
  refine ⟨fun a => if ∃ d, u d = a.val then 0 else 1,?_,?_⟩
  · intro a
    change (if ∃ d, u d = a.val then (0 : ℕ) else 1) ≤ 1
    split <;> decide
  intro a
  by_cases hit : ∃ d, u d = a.val
  · exact Or.inl hit
  obtain ⟨d,b,e,r⟩ := h a
  refine Or.inr ⟨b,?_,r⟩
  change (if ∃ d, u d = b.val then (0 : ℕ) else 1) < (if ∃ d, u d = a.val then (0 : ℕ) else 1)
  rw [if_neg hit,if_pos (show ∃ d, u d = b.val from ⟨d,e⟩)]
  decide
#print axioms rankN

theorem boundsN (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x) (h : coverN hc f x p z u) :
    ∃ k, ∀ a, periodD hc f x p z a ≤ k := by
  obtain ⟨r,_,step⟩ := rankN hc f x p z u h
  exact physicalC hc f x p z (descendC hc f x p z u r step)
#print axioms boundsN

theorem greedyN {A D : Type*} [Fintype D] (R : A → A → Prop)
    (start : A) (miss : ∀ u : D → A, ∃ a, ∀ d, ¬ R (u d) a)
    (n : ℕ) (hn : n ≤ Fintype.card D + 1) :
    ∃ f : ℕ → A, ∀ i j : ℕ, i < j → j < n → ¬ R (f i) (f j) := by
  classical
  induction n with
  | zero => exact ⟨fun _ => start,fun _ _ _ hj => (Nat.not_lt_zero _ hj).elim⟩
  | succ n ih =>
    obtain ⟨f,h⟩ := ih (by omega)
    let e := Fintype.equivFin D
    obtain ⟨a,ha⟩ := miss (fun d => f (e d).val)
    refine ⟨fun i => if i = n then a else f i,?_⟩
    intro i j lt bound
    change ¬ R (if i = n then a else f i) (if j = n then a else f j)
    rw [if_neg (show i ≠ n by omega)]
    by_cases q : j = n
    · rw [if_pos q]
      let k : Fin (Fintype.card D) := ⟨i,by omega⟩
      have t : ¬ R (f (e (e.symm k)).val) a := ha (e.symm k)
      rw [e.apply_symm_apply] at t
      exact t
    rw [if_neg q]
    exact h i j lt (by omega)
#print axioms greedyN

theorem packN (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (stop : ∀ a : ℕ → externalT hc f x p z, ∃ i j : ℕ,
      i < j ∧ j ≤ Fintype.card Dart ∧ reach213 hc f x (a i).val (a j).val) :
    ∃ u : Dart → points212 hc f x, coverN hc f x p z u := by
  classical
  by_contra no
  have miss : ∀ u : Dart → points212 hc f x, ¬ coverN hc f x p z u :=
    fun u h => no ⟨u,h⟩
  obtain ⟨start,_⟩ := not_forall.mp (miss (fun _ => base212 hc f x))
  let R := fun a b : externalT hc f x p z => reach213 hc f x a.val b.val
  have fresh : ∀ u : Dart → externalT hc f x p z, ∃ a, ∀ d, ¬ R (u d) a := by
    intro u
    obtain ⟨a,h⟩ := not_forall.mp (miss (fun d => (u d).val))
    exact ⟨a,fun d r => h ⟨d,u d,rfl,r⟩⟩
  obtain ⟨a,h⟩ := greedyN R start fresh (Fintype.card Dart + 1) le_rfl
  obtain ⟨i,j,lt,le,r⟩ := stop a
  exact h i j lt (Nat.lt_succ_of_le le) r
#print axioms packN

theorem epiBlockN (x : Obs) (p : ℕ) (hp : p.Prime)
    (c : charsR (joint199 hc f x.le x.root) p)
    (z : joint199 hc f x.le x.root) (ne : c.val z ≠ 0)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] : p ∣ Nat.card (CategoryTheory.Aut g) := by
  by_contra no
  have eq : z ^ Nat.card (CategoryTheory.Aut g) = 1 :=
    Subtype.ext (orderOf_dvd_iff_pow_eq_one.mp
      (bound199 (path180 hc f x.le x.root) g s z.val))
  exact surviveT hp c.val c.property z ne no ((congrArg c.val eq).trans (unitD c))
#print axioms epiBlockN

theorem identityN (x : Obs) (p k : ℕ)
    (div : Nat.card (CategoryTheory.Aut (𝟙 (prefix158 (source158 hc f) x.s x.t x.le))) ∣ k*p+1)
    (z : joint199 hc f x.le x.root) :
    rootsC hc f x p z ∧ ∀ c : charsR (joint199 hc f x.le x.root) p, c.val z = 0 :=
  epiClearC hc f x p k (𝟙 _) (𝟙 _) div z
#print axioms identityN

def sheetN {G : Type*} [Group G] (p : ℕ) (z : G) : Set G :=
  {w | ∃ a : G, a^p * z = w}
#print axioms sheetN

theorem valueN {G : Type*} [Group G] {p : ℕ} (c : charsR G p) (z w : G)
    (h : w ∈ sheetN p z) : c.val w = c.val z := by
  obtain ⟨a,rfl⟩ := h
  rw [c.property,vanishC c (a^p) ⟨a,rfl⟩,zero_add]
#print axioms valueN

theorem localN (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (S : Finset (externalT hc f x p z)) :
    ∃ w ∈ sheetN p z, ∀ a ∈ S, w ∈ probeT hc f x p z a := by
  obtain ⟨m,h⟩ := buildD hc f x p hp
  obtain ⟨n,hn⟩ := limitD hc f x p z m (h z) S
  refine ⟨z^(m n),?_,(hn n le_rfl).1⟩
  have pos := (h z n).1
  have d : p ∣ m n-1 := by
    apply (ZMod.natCast_eq_zero_iff _ _).mp
    rw [Nat.cast_sub pos,Nat.cast_one,(h z n).2.1,sub_self]
  obtain ⟨k,hk⟩ := d
  refine ⟨z^k,?_⟩
  rw [← pow_mul,← pow_succ,Nat.mul_comm k,← hk,Nat.sub_add_cancel pos]
#print axioms localN

theorem compactN (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    [TopologicalSpace (↥(joint199 hc f x.le x.root))]
    (closed : ∀ a, IsClosed (probeT hc f x p z a : Set (joint199 hc f x.le x.root)))
    (cap : IsCompact (sheetN p z)) :
    ∃ w ∈ sheetN p z, ∀ a, w ∈ probeT hc f x p z a := by
  have hit : ∀ S : Finset (externalT hc f x p z),
      (sheetN p z ∩ ⋂ a ∈ S, (probeT hc f x p z a : Set (joint199 hc f x.le x.root))).Nonempty := by
    intro S
    obtain ⟨w,hw,t⟩ := localN hc f x p hp z S
    exact ⟨w,hw,Set.mem_iInter.mpr fun a => Set.mem_iInter.mpr fun e => t a e⟩
  obtain ⟨w,hw,r⟩ := cap.inter_iInter_nonempty
    (fun a => (probeT hc f x p z a : Set (joint199 hc f x.le x.root))) closed hit
  exact ⟨w,hw,fun a => Set.mem_iInter.mp r a⟩
#print axioms compactN

theorem restoreN (x : Obs) (p : ℕ) (z w : joint199 hc f x.le x.root)
    (h : w ∈ sheetN p z) (root : ∃ v : joint199 hc f x.le x.root, v^p = w) :
    ∃ u : joint199 hc f x.le x.root, u^p = z := by
  obtain ⟨a,e⟩ := h
  obtain ⟨v,hv⟩ := root
  have r : Commute a⁻¹ v :=
    Subtype.ext (commute180 (path180 hc f x.le x.root) v.val (a⁻¹).val)
  refine ⟨a⁻¹*v,?_⟩
  rw [r.mul_pow,inv_pow,hv,← e,inv_mul_cancel_left]
#print axioms restoreN

theorem infiniteRootN (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    [TopologicalSpace (↥(joint199 hc f x.le x.root))]
    (closed : ∀ a, IsClosed (probeT hc f x p z a : Set (joint199 hc f x.le x.root)))
    (cap : IsCompact (sheetN p z)) (root : rootsC hc f x p z) :
    ∃ u : joint199 hc f x.le x.root, u^p = z := by
  obtain ⟨w,h,hit⟩ := compactN hc f x p hp z closed cap
  exact restoreN hc f x p z w h (root w hit)
#print axioms infiniteRootN

theorem finiteFiberN (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    [TopologicalSpace (↥(joint199 hc f x.le x.root))]
    [Finite (↥(joint199 hc f x.le x.root))] (b : ZMod p) :
    IsCompact {w | c.val w = b} :=
  (Set.toFinite _).isCompact
#print axioms finiteFiberN

theorem escapeBlockN (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0)
    (root : rootsC hc f x p z) (u : Dart → points212 hc f x) :
    ∃ S : Set (externalT hc f x p z), S.Nonempty ∧
      (∀ a ∈ S, ∀ d, u d ≠ a.val) ∧
      ∀ a ∈ S, ∀ b : externalT hc f x p z, reach213 hc f x b.val a.val → b ∈ S := by
  have miss : ¬ coverN hc f x p z u :=
    fun h => ne (vanishC c z (seedRootC hc f x p hp z (boundsN hc f x p z u h) root))
  obtain ⟨t,ht⟩ := not_forall.mp miss
  exact ⟨{a | reach213 hc f x a.val t.val},⟨t,Relation.ReflTransGen.refl⟩,
    fun a ha d e => ht ⟨d,a,e,ha⟩,fun _ ha _ r => Relation.ReflTransGen.trans r ha⟩
#print axioms escapeBlockN

theorem finiteScalarN {D : Type*} [Bicategory D] {A B : D} {q : A ⟶ B}
    (h : invertible180 q) [Finite (CategoryTheory.Aut (𝟙 A))] :
    Finite (CategoryTheory.Aut q) := by
  obtain ⟨e,rfl⟩ := h
  exact Finite.of_injective (scalar199 e) (inject180 e)
#print axioms finiteScalarN

theorem realFiberN (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    [TopologicalSpace (↥(joint199 hc f x.le x.root))]
    [Finite (CategoryTheory.Aut (𝟙 (prefix158 (source158 hc f) x.s x.t x.le)))] (b : ZMod p) :
    IsCompact {w | c.val w = b} := by
  letI := finiteScalarN (path180 hc f x.le x.root)
  exact finiteFiberN hc f x p c b
#print axioms realFiberN

def routeN (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) : Prop :=
  (∃ (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le) (s : g ⟶ 𝟙 _),
      Epi s ∧ ¬ p ∣ Nat.card (CategoryTheory.Aut g)) ∨
  (rootsC hc f x p z ∧ ((∃ u, coverN hc f x p z u) ∨
    ∃ _t : TopologicalSpace (↥(joint199 hc f x.le x.root)),
      (∀ a, IsClosed (probeT hc f x p z a : Set (joint199 hc f x.le x.root))) ∧
      IsCompact (sheetN p z)))
#print axioms routeN

theorem clearN (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (r : routeN hc f x p z) (c : charsR (joint199 hc f x.le x.root) p) :
    c.val z = 0 := by
  rcases r with ⟨g,s,ep,no⟩ | ⟨root,alt⟩
  · letI := ep
    by_contra nz
    exact no (epiBlockN hc f x p hp c z nz g s)
  rcases alt with ⟨u,h⟩ | ⟨t,cl,cp⟩
  · exact vanishC c z (seedRootC hc f x p hp z (boundsN hc f x p z u h) root)
  · letI := t
    exact vanishC c z (infiniteRootN hc f x p hp z cl cp root)
#print axioms clearN

def planN : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ seeds199 hc f x.le x.root),
      routeN hc f x p ⟨g,Subgroup.subset_closure m⟩
#print axioms planN

theorem entireN (plan : planN (i := i) (j := j) hc f) :
    clearP (i := i) (j := j) hc f := by
  intro x fix p hp c add w
  refine seedTestP (seeds199 hc f x.le x.root) c add ?_ w
  intro g m
  exact clearN hc f x p hp _ (plan x fix p hp g m) ⟨c,add⟩
#print axioms entireN

theorem pentN (plan : planN (i := i) (j := j) hc f) : pent188 hc f i j :=
  (pentP hc f).mpr (entireN hc f plan)
#print axioms pentN

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allN (d : planN (i := i) (j := j) hc f)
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
  exact allC hc f h r ((exactC hc f).mpr (pentN hc f d)) F
#print axioms allN

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeCone
