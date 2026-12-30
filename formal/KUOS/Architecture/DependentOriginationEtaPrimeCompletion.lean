import KUOS.Architecture.DependentOriginationEtaPrimeLimit
import Mathlib.Topology.Compactness.Compact
/-! Inverse limit of the finite observation images, compact realization and
cofinal C60 tests. Actual group elements are retained. No identification of
distinct cells, global phase choice or unconditional compactness is used.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeCompletion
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






section Windows
variable {A I : Type*} [Group A] {H : I → Type*} [∀ i, Group (H i)]
  (r : ∀ i, A →* H i)

def limitC : Subgroup (∀ i, H i) where
  carrier := {u | ∀ S : Finset I, ∃ z : A, ∀ i ∈ S, r i z = u i}
  one_mem' := fun _ => ⟨1,fun i _ => map_one (r i)⟩
  mul_mem' := by
    intro u v hu hv S
    obtain ⟨x,hx⟩ := hu S
    obtain ⟨y,hy⟩ := hv S
    refine ⟨x*y,fun i hi => ?_⟩
    exact (map_mul (r i) x y).trans (congrArg₂ (· * ·) (hx i hi) (hy i hi))
  inv_mem' := by
    intro u hu S
    obtain ⟨x,hx⟩ := hu S
    refine ⟨x⁻¹,fun i hi => ?_⟩
    exact (map_inv (r i) x).trans (congrArg Inv.inv (hx i hi))
#print axioms limitC

def compareC : A →* limitC r where
  toFun z := ⟨fun i => r i z,fun _ => ⟨z,fun _ _ => rfl⟩⟩
  map_one' := Subtype.ext (funext fun i => map_one (r i))
  map_mul' x y := Subtype.ext (funext fun i => map_mul (r i) x y)
#print axioms compareC

theorem kernelC (z : A) : z ∈ (compareC r).ker ↔ ∀ i, z ∈ (r i).ker := by
  constructor
  · intro h i
    exact congrArg (fun u : limitC r => u.val i) (show compareC r z = 1 from h)
  intro h
  exact (show compareC r z = 1 from Subtype.ext (funext fun i => h i))
#print axioms kernelC

theorem glueC (w : Finset I → ∀ i, H i)
    (loc : ∀ S : Finset I, ∃ z : A, ∀ i ∈ S, r i z = w S i)
    (res : ∀ S T : Finset I, S ⊆ T → ∀ i ∈ S, w T i = w S i) :
    ∃! u : limitC r, ∀ S : Finset I, ∀ i ∈ S, u.val i = w S i := by
  classical
  let v := fun i : I => w {i} i
  have matchV : ∀ S : Finset I, ∀ i ∈ S, v i = w S i := by
    intro S i hi
    exact (res {i} S (Finset.singleton_subset_iff.mpr hi) i (Finset.mem_singleton_self i)).symm
  have hv : v ∈ limitC r := by
    intro S
    obtain ⟨z,hz⟩ := loc S
    exact ⟨z,fun i hi => (hz i hi).trans (matchV S i hi).symm⟩
  refine ⟨⟨v,hv⟩,matchV,?_⟩
  intro u hu
  exact Subtype.ext (funext fun i => hu {i} i (Finset.mem_singleton_self i))
#print axioms glueC

theorem ontoC [TopologicalSpace A] [CompactSpace A]
    (closed : ∀ i, ∀ y : H i, IsClosed {z : A | r i z = y}) :
    Function.Surjective (compareC r) := by
  intro u
  let F := fun i => {z : A | r i z = u.val i}
  have h : ∀ S : Finset I, ((Set.univ : Set A) ∩ ⋂ i ∈ S, F i).Nonempty := by
    intro S
    obtain ⟨z,hz⟩ := u.property S
    exact ⟨z,Set.mem_univ _,Set.mem_iInter.mpr fun i =>
      Set.mem_iInter.mpr fun hi => hz i hi⟩
  obtain ⟨z,_,hz⟩ := isCompact_univ.inter_iInter_nonempty F (fun i => closed i _) h
  exact ⟨z,Subtype.ext (funext fun i => Set.mem_iInter.mp hz i)⟩
#print axioms ontoC
end Windows

section Fibers
variable {I A : Type*} [Group A] (L : I → Subgroup A) {p : ℕ} (c : charsR A p)

theorem compactC [TopologicalSpace A] (closed : ∀ i, IsClosed (L i : Set A))
    (b : ZMod p) (compact : IsCompact {z : A | c.val z = b})
    (h : localD L c b) : globalD L c b := by
  have hit : ∀ S : Finset I, ({z : A | c.val z = b} ∩ ⋂ i ∈ S, (L i : Set A)).Nonempty := by
    intro S
    obtain ⟨z,hz,e⟩ := h S
    exact ⟨z,e,Set.mem_iInter.mpr fun i => Set.mem_iInter.mpr fun hi => hz i hi⟩
  obtain ⟨z,e,hz⟩ := compact.inter_iInter_nonempty (fun i => (L i : Set A)) closed hit
  exact ⟨z,fun i => Set.mem_iInter.mp hz i,e⟩
#print axioms compactC

theorem oneFiberC (hp : p.Prime) :
    (seenR L p c ↔ jointD L c) ↔ (localD L c 1 → globalD L c 1) := by
  letI : Fact p.Prime := ⟨hp⟩
  refine ⟨fun eq => (criterionD L c hp).mp eq 1,fun h => ⟨monotoneD L c,?_⟩⟩
  intro joint
  by_contra miss
  obtain ⟨z,hz,e⟩ := h (fullD L c hp miss 1)
  exact one_ne_zero (e.symm.trans (joint z hz))
#print axioms oneFiberC

theorem compactDetectC [TopologicalSpace A] (hp : p.Prime)
    (closed : ∀ i, IsClosed (L i : Set A))
    (compact : IsCompact {z : A | c.val z = 1}) :
    seenR L p c ↔ jointD L c :=
  (oneFiberC L c hp).mpr (compactC L c closed 1 compact)
#print axioms compactDetectC
end Fibers

theorem gapC : localD moduliD threeD 1 ∧ ¬ globalD moduliD threeD 1 := by
  refine ⟨fullD moduliD threeD (by decide) counterD.2 1,?_⟩
  rintro ⟨z,hz,e⟩
  exact one_ne_zero (e.symm.trans (counterD.1 z hz))
#print axioms gapC

theorem exampleC (i n : ℕ) :
    (Multiplicative.ofAdd (1 : ℤ)) ^ n ∈ moduliD i ↔ 3*i+1 ∣ n := by
  have eq : ((Multiplicative.ofAdd (1 : ℤ)) ^ n).toAdd = (n : ℤ) := by
    induction n with
    | zero => rw [pow_zero,Nat.cast_zero]; rfl
    | succ n ih =>
      rw [pow_succ,Nat.cast_succ]
      exact congrArg (fun t : ℤ => t + 1) ih
  change (↑(3*i+1 : ℕ) : ℤ) ∣ ((Multiplicative.ofAdd (1 : ℤ)) ^ n).toAdd ↔ _
  rw [eq]
  exact_mod_cast (Iff.rfl : 3*i+1 ∣ n ↔ 3*i+1 ∣ n)
#print axioms exampleC

theorem unboundedC (n : ℕ) :
    ∃ i : ℕ, n < 3*i+1 ∧ ¬ 3 ∣ 3*i+1 ∧
      ∀ k : ℕ, 0 < k → k ≤ n → (Multiplicative.ofAdd (1 : ℤ)) ^ k ∉ moduliD i := by
  refine ⟨n,by omega,?_,?_⟩
  · rintro ⟨k,h⟩
    omega
  intro k pos le mem
  have := Nat.le_of_dvd pos ((exampleC n k).mp mem)
  omega
#print axioms unboundedC

theorem actualC (x : Obs) (p : ℕ) (z w : joint199 hc f x.le x.root) :
    w ∈ (⨅ a, probeT hc f x p z a) ↔
    ∀ a : externalT hc f x p z, reader215 hc f x a.val w = 1 :=
  Subgroup.mem_iInf
#print axioms actualC

theorem orderC {G B : Type*} [Group G] [Group B] (k : G →* B) (g : G) (n : ℕ) :
    k (g^n) = 1 ↔ orderOf (k g) ∣ n := by
  rw [map_pow,orderOf_dvd_iff_pow_eq_one]
#print axioms orderC

theorem dvdC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (a : externalT hc f x p z) (n : ℕ) :
    z^n ∈ probeT hc f x p z a ↔ periodD hc f x p z a ∣ n :=
  orderC (reader215 hc f x a.val) z n
#print axioms dvdC

theorem stopC (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root) :
    (∃ k, ∀ a, periodD hc f x p z a ≤ k) ↔
    ∃ n : ℕ, 0 < n ∧ (n : ZMod p) = 1 ∧ ∀ a, z^n ∈ probeT hc f x p z a := by
  constructor
  · rintro ⟨k,cap⟩
    obtain ⟨m,h⟩ := buildD hc f x p hp
    exact ⟨m k,(h z k).1,(h z k).2.1,fun a => (h z k).2.2.1 a (cap a)⟩
  rintro ⟨n,pos,_,all⟩
  exact ⟨n,fun a => Nat.le_of_dvd pos ((dvdC hc f x p z a n).mp (all a))⟩
#print axioms stopC

theorem torsionC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (fin : IsOfFinOrder z) :
    ∃ k, ∀ a, periodD hc f x p z a ≤ k := by
  obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp fin
  refine ⟨n,fun a => Nat.le_of_dvd pos ((dvdC hc f x p z a n).mp ?_)⟩
  rw [e]
  exact (probeT hc f x p z a).one_mem
#print axioms torsionC

def cofinalC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) : Prop :=
  ∃ u : Dart → points212 hc f x, ∀ a : externalT hc f x p z,
    ∃ d : Dart, ∃ b : externalT hc f x p z,
      u d = b.val ∧ reach213 hc f x b.val a.val
#print axioms cofinalC

theorem descendC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x) (rank : externalT hc f x p z → ℕ)
    (step : ∀ a : externalT hc f x p z, (∃ d, u d = a.val) ∨
      ∃ b, rank b < rank a ∧ reach213 hc f x b.val a.val) :
    cofinalC hc f x p z := by
  refine ⟨u,?_⟩
  intro a
  induction a using (measure rank).wf.induction with
  | h a ih =>
    rcases step a with ⟨d,e⟩ | ⟨b,lt,r⟩
    · exact ⟨d,a,e,Relation.ReflTransGen.refl⟩
    obtain ⟨d,c,e,t⟩ := ih b lt
    exact ⟨d,c,e,Relation.ReflTransGen.trans t r⟩
#print axioms descendC

theorem escapeC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x)
    (escape : ∀ S : Set (externalT hc f x p z), S.Nonempty →
      (∀ a ∈ S, ∀ d, u d ≠ a.val) →
      ∃ a ∈ S, ∃ b ∉ S, reach213 hc f x b.val a.val) :
    cofinalC hc f x p z := by
  classical
  let S : Set (externalT hc f x p z) := {a | ¬ ∃ d, ∃ b : externalT hc f x p z,
    u d = b.val ∧ reach213 hc f x b.val a.val}
  refine ⟨u,?_⟩
  intro t
  by_contra h
  have off : ∀ a ∈ S, ∀ d, u d ≠ a.val := by
    intro a ha d e
    exact ha ⟨d,a,e,Relation.ReflTransGen.refl⟩
  obtain ⟨a,ha,b,hb,r⟩ := escape S ⟨t,h⟩ off
  have hit : ∃ d, ∃ c : externalT hc f x p z,
      u d = c.val ∧ reach213 hc f x c.val b.val := by
    by_contra no
    exact hb no
  obtain ⟨d,c,e,q⟩ := hit
  exact ha ⟨d,c,e,Relation.ReflTransGen.trans q r⟩
#print axioms escapeC

theorem physicalC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (h : cofinalC hc f x p z) :
    ∃ k, ∀ a, periodD hc f x p z a ≤ k := by
  classical
  obtain ⟨u,hu⟩ := h
  let weight := fun a : points212 hc f x => orderOf (reader215 hc f x a z)
  let w := fun d : Dart => weight (u d)
  refine ⟨Finset.univ.sup w,?_⟩
  intro a
  obtain ⟨d,b,eq,route⟩ := hu a
  have nd : ¬ p ∣ periodD hc f x p z b := b.property.2
  have pos : 0 < periodD hc f x p z b :=
    Nat.pos_of_ne_zero (fun e => nd (e.symm ▸ dvd_zero p))
  have mem : z^(periodD hc f x p z b) ∈ probeT hc f x p z b :=
    (dvdC hc f x p z b _).mpr (dvd_refl _)
  have sub : probeT hc f x p z b ≤ probeT hc f x p z a := include213 hc f x route
  have le := Nat.le_of_dvd pos ((dvdC hc f x p z a _).mp (sub mem))
  have wd : w d = periodD hc f x p z b := congrArg weight eq
  exact le.trans (wd.ge.trans (Finset.le_sup (f := w) (Finset.mem_univ d)))
#print axioms physicalC

theorem streamC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) :
    (¬ ∃ k, ∀ a, periodD hc f x p z a ≤ k) ↔
      ∃ u : ℕ → externalT hc f x p z, ∀ n, n < periodD hc f x p z (u n) := by
  constructor
  · intro unbounded
    have choosePoint : ∀ n : ℕ, ∃ a, n < periodD hc f x p z a := by
      intro n
      obtain ⟨a,h⟩ := not_forall.mp (show ¬ ∀ a, periodD hc f x p z a ≤ n from
        fun e => unbounded ⟨n,e⟩)
      exact ⟨a,lt_of_not_ge h⟩
    choose u hu using choosePoint
    exact ⟨u,hu⟩
  rintro ⟨u,h⟩ ⟨k,cap⟩
  exact (Nat.not_lt_of_ge (cap (u k))) (h k)
#print axioms streamC

theorem transferC {A B : Type*} [Group A] [Group B] (k : A →* B)
    (inj : Function.Injective k) {p : ℕ} (c : charsR A p) (z : A)
    (ne : c.val z ≠ 0) (n : ℕ) (e : (n : ZMod p) = 1) :
    c.val (z^n) = c.val z ∧ k (z^n) ≠ 1 := by
  have same : c.val (z^n) = c.val z := by rw [powerT c.val c.property,e,one_mul]
  refine ⟨same,fun bad => ?_⟩
  have trivial : z^n = 1 := inj (bad.trans (map_one k).symm)
  exact ne (same.symm.trans ((congrArg c.val trivial).trans (unitD c)))
#print axioms transferC

theorem trapC (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0)
    (bd : ∃ k, ∀ a, periodD hc f x p z a ≤ k) :
    ∃ n : ℕ, 0 < n ∧ (∀ a, z^n ∈ probeT hc f x p z a) ∧
      c.val (z^n) = c.val z ∧ read208 hc f x.le x.root (z^n) ≠ 1 := by
  obtain ⟨n,pos,e,hit⟩ := (stopC hc f x p hp z).mp bd
  exact ⟨n,pos,hit,transferC (read208 hc f x.le x.root) (inj208 hc f x.le x.root) c z ne n e⟩
#print axioms trapC

def rootsC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) : Prop :=
  ∀ w : joint199 hc f x.le x.root, (∀ a, w ∈ probeT hc f x p z a) →
    ∃ v : joint199 hc f x.le x.root, v^p = w
#print axioms rootsC

theorem cycleRootC {A : Type*} [Group A] (p k : ℕ) (w : A)
    (h : w^(k*p+1) = 1) : ∃ v : A, v^p = w := by
  refine ⟨(w^k)⁻¹,?_⟩
  rw [inv_pow,← pow_mul]
  rw [pow_succ] at h
  exact (show (w^(k*p))⁻¹ = w from by
    calc
      _ = (w^(k*p))⁻¹ * (w^(k*p) * w) := by rw [h,mul_one]
      _ = w := inv_mul_cancel_left _ _)
#print axioms cycleRootC

theorem returnC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (cycle : ∀ w : joint199 hc f x.le x.root, (∀ a, w ∈ probeT hc f x p z a) →
      ∃ k : ℕ, read208 hc f x.le x.root w ^ (k*p+1) = 1) :
    rootsC hc f x p z := by
  intro w hit
  obtain ⟨k,h⟩ := cycle w hit
  apply cycleRootC p k w
  apply inj208 hc f x.le x.root
  rw [map_pow,map_one,h]
#print axioms returnC

theorem vanishC {A : Type*} [Group A] {p : ℕ} (c : charsR A p)
    (w : A) (h : ∃ v : A, v^p = w) : c.val w = 0 := by
  obtain ⟨v,rfl⟩ := h
  rw [powerT c.val c.property,(ZMod.natCast_eq_zero_iff p p).mpr (dvd_refl _),zero_mul]
#print axioms vanishC

theorem detectC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (root : rootsC hc f x p z) (c : charsR (joint199 hc f x.le x.root) p) :
    jointD (probeT hc f x p z) c := by
  intro w hit
  exact vanishC c w (root w hit)
#print axioms detectC

theorem epiRootC (x : Obs) (p k : ℕ)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] (div : Nat.card (CategoryTheory.Aut g) ∣ k*p+1)
    (w : joint199 hc f x.le x.root) : ∃ v : joint199 hc f x.le x.root, v^p = w := by
  apply cycleRootC p k w
  apply Subtype.ext
  exact orderOf_dvd_iff_pow_eq_one.mp
    (dvd_trans (bound199 (path180 hc f x.le x.root) g s w.val) div)
#print axioms epiRootC

theorem epiClearC (x : Obs) (p k : ℕ)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] (div : Nat.card (CategoryTheory.Aut g) ∣ k*p+1)
    (z : joint199 hc f x.le x.root) :
    rootsC hc f x p z ∧ ∀ c : charsR (joint199 hc f x.le x.root) p, c.val z = 0 :=
  ⟨fun w _ => epiRootC hc f x p k g s div w,
    fun c => vanishC c z (epiRootC hc f x p k g s div z)⟩
#print axioms epiClearC

theorem pullRootC {A : Type*} [Group A] (p k : ℕ) (z v : A)
    (ab : ∀ a b : A, a*b = b*a) (e : v^p = z^(k*p+1)) :
    ∃ u : A, u^p = z := by
  have c : Commute ((z^k)⁻¹) v := ab _ _
  refine ⟨(z^k)⁻¹*v,?_⟩
  rw [c.mul_pow,inv_pow,← pow_mul,e,pow_succ,inv_mul_cancel_left]
#print axioms pullRootC

theorem seedRootC (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (bd : ∃ k, ∀ a, periodD hc f x p z a ≤ k)
    (roots : rootsC hc f x p z) : ∃ v : joint199 hc f x.le x.root, v^p = z := by
  obtain ⟨n,pos,eq,hit⟩ := (stopC hc f x p hp z).mp bd
  obtain ⟨v,hv⟩ := roots _ hit
  have d : p ∣ n-1 := by
    apply (ZMod.natCast_eq_zero_iff _ _).mp
    rw [Nat.cast_sub pos,Nat.cast_one,eq,sub_self]
  obtain ⟨k,hk⟩ := d
  have en : n = k*p+1 := by rw [Nat.mul_comm k,← hk,Nat.sub_add_cancel pos]
  rw [en] at hv
  exact pullRootC p k z v
    (fun a b => Subtype.ext (commute180 (path180 hc f x.le x.root) b.val a.val)) hv
#print axioms seedRootC

theorem fullClearC (x : Obs) (p : ℕ) (hp : p.Prime)
    (cond : ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ seeds199 hc f x.le x.root),
      let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
      rootsC hc f x p z ∧ (∃ k, ∀ a, periodD hc f x p z a ≤ k))
    (c : charsR (joint199 hc f x.le x.root) p) (w : joint199 hc f x.le x.root) :
    c.val w = 0 := by
  refine seedTestP (seeds199 hc f x.le x.root) c.val c.property ?_ w
  intro g m
  obtain ⟨r,b⟩ := cond g m
  exact vanishC c _ (seedRootC hc f x p hp ⟨g,Subgroup.subset_closure m⟩ b r)
#print axioms fullClearC

theorem obstructionC (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0)
    (root : rootsC hc f x p z) :
    ¬ IsOfFinOrder z ∧ ¬ cofinalC hc f x p z ∧
      ∃ u : ℕ → externalT hc f x p z, ∀ n, n < periodD hc f x p z (u n) := by
  have unbounded : ¬ ∃ k, ∀ a, periodD hc f x p z a ≤ k :=
    fun cap => ne (boundedD hc f x p hp z c (detectC hc f x p z root c) cap)
  exact ⟨fun fin => unbounded (torsionC hc f x p z fin),
    fun h => unbounded (physicalC hc f x p z h),(streamC hc f x p z).mp unbounded⟩
#print axioms obstructionC


theorem kernelTowerC {A I : Type*} [Group A] {H : I → Type*} [∀ i, Group (H i)]
    (r : ∀ i, A →* H i) (w : Finset I → A)
    (loc : ∀ S, ∀ a ∈ S, w S ∈ (r a).ker)
    (res : ∀ S T, S ⊆ T → w T = w S) :
    ∃! y : (compareC r).ker, ∀ S, y.val = w S := by
  have eq : ∀ S, w ∅ = w S := fun S => (res ∅ S (Finset.empty_subset S)).symm
  have mem := (kernelC r (w ∅)).mpr (by
    intro a
    rw [eq {a}]
    exact loc {a} a (Finset.mem_singleton_self a))
  exact ⟨⟨w ∅,mem⟩,eq,fun _ h => Subtype.ext (h ∅)⟩
#print axioms kernelTowerC

theorem retryC {A B I : Type*} [Group A] [Group B]
    {H : I → Type*} [∀ i, Group (H i)] (r : ∀ i, A →* H i)
    (k : A →* B) (inj : Function.Injective k) (w : A) (ne : w ≠ 1)
    (d : I → ℕ) (n : ℕ) (hit : ∀ i, d i ≤ n → w ∈ (r i).ker) :
    ((∀ i, w ∈ (r i).ker) ∧ ¬ Recheck (k w)) ∨
    ∃ i, n < d i ∧ ¬ Recheck (r i w) := by
  by_cases all : ∀ i, w ∈ (r i).ker
  · exact Or.inl ⟨all,outsideD (fun e => ne (inj (e.trans (map_one k).symm)))⟩
  obtain ⟨a,ha⟩ := not_forall.mp all
  exact Or.inr ⟨a,lt_of_not_ge (fun le => ha (hit a le)),recheckD (r a) w ha⟩
#print axioms retryC

theorem alternateC (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (m : ℕ → ℕ) (h : pathD hc f x p z m)
    (c : charsR (joint199 hc f x.le x.root) p)
    (v : Vertex) (s : Slot) (n : ℕ) :
    (∀ a : Slot, residualR (c.val ∘ liftT v s (z ^ m n)) v a +
      residualR (c.val ∘ liftT v s (z ^ m n)) v (turn214 a) = 0) ↔ c.val z = 0 := by
  constructor
  · intro alt
    by_contra ne
    exact (persistD hc f x p z m h c ne n v s).2 alt
  intro e a
  rw [realizeT c.val c.property,(h n).2.2.2 c,e]
  simp [residualR,slopeP,contrastP,markT]
#print axioms alternateC

theorem compactKillC (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p)
    [TopologicalSpace (↥(joint199 hc f x.le x.root))]
    (closed : ∀ a, IsClosed (probeT hc f x p z a : Set (joint199 hc f x.le x.root)))
    (compact : IsCompact {w : joint199 hc f x.le x.root | c.val w = 1})
    (root : rootsC hc f x p z) : c.val z = 0 := by
  have d := detectC hc f x p z root c
  have hit := (compactDetectC (probeT hc f x p z) c hp closed compact).mpr d
  exact bankMemberR hc f x p hp z c hit
#print axioms compactKillC

def sufficientC : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (w : g ∈ seeds199 hc f x.le x.root),
      let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure w⟩
      rootsC hc f x p z ∧ (IsOfFinOrder z ∨ cofinalC hc f x p z)
#print axioms sufficientC

theorem boundsC (h : sufficientC (i := i) (j := j) hc f) :
    boundsD (i := i) (j := j) hc f := by
  intro x fix p hp c g w
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure w⟩
  obtain ⟨root,alt⟩ := h x fix p hp g w
  exact ⟨detectC hc f x p z root c,alt.elim (torsionC hc f x p z) (physicalC hc f x p z)⟩
#print axioms boundsC

theorem exactC : sufficientC (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  constructor
  · exact fun h => (exactR hc f).mp (propagateD hc f (boundsC hc f h))
  intro h x _ p _ g w
  have sub : joint199 hc f x.le x.root ≤ ⊥ :=
    le_of_eq ((allRoots199 hc f).mp h x.lo x.hi x.le x.root)
  have unit : ∀ y : joint199 hc f x.le x.root, y = 1 :=
    fun y => Subtype.ext (Subgroup.mem_bot.mp (sub y.property))
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure w⟩
  refine ⟨fun y _ => ⟨1,(one_pow p).trans (unit y).symm⟩,Or.inl ?_⟩
  exact isOfFinOrder_iff_pow_eq_one.mpr ⟨1,Nat.one_pos,(pow_one z).trans (unit z)⟩
#print axioms exactC

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allC (d : sufficientC (i := i) (j := j) hc f)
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
  exact allD hc f h r (boundsC hc f d) F
#print axioms allC

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeCompletion
