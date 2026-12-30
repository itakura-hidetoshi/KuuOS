import KUOS.Architecture.DependentOriginationEtaPrimeWindow
/-! Mutual reach, observable periods and the limits of finite detection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeCone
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

theorem assignS {X : Type*} (R : X → X → Prop)
    (trans : ∀ a b c, R a b → R b c → R a c)
    (cap : ∀ a : Fin 61 → X, ∃ i j, i < j ∧ R (a i) (a j) ∧ R (a j) (a i)) :
    ∃ tag : X → Dart, ∀ a b, tag a = tag b → R a b := by
  classical
  by_cases hit : Nonempty X
  · obtain ⟨start⟩ := hit
    have cover : ∃ u : Dart → X, ∀ a, ∃ d, R (u d) a ∧ R a (u d) := by
      by_contra no
      have miss : ∀ u : Dart → X, ∃ a, ∀ d, ¬ (R (u d) a ∧ R a (u d)) := by
        intro u
        obtain ⟨a,h⟩ := not_forall.mp (fun t => no ⟨u,t⟩)
        exact ⟨a,fun d r => h ⟨d,r⟩⟩
      obtain ⟨f,h⟩ := greedyN (fun a b => R a b ∧ R b a) start miss 61
        (by have v : Fintype.card Dart = 60 := vertex_card; omega)
      obtain ⟨i,j,lt,r,s⟩ := cap (fun i => f i.val)
      exact h i.val j.val lt j.isLt ⟨r,s⟩
    obtain ⟨u,h⟩ := cover
    choose tag t using h
    refine ⟨tag,?_⟩
    intro a b e
    have r := (t a).2
    rw [e] at r
    exact trans a _ b r (t b).1
  let e : X → Dart := fun a => (hit ⟨a⟩).elim
  exact ⟨e,fun a => (hit ⟨a⟩).elim⟩
#print axioms assignS

theorem dartsS (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (cap : ∀ a : Fin 61 → externalT hc f x p z, ∃ i j, i < j ∧
      reach213 hc f x (a i).val (a j).val ∧ reach213 hc f x (a j).val (a i).val) :
    cofinalC hc f x p z := by
  obtain ⟨tag,t⟩ := assignS
    (fun a b : externalT hc f x p z => reach213 hc f x a.val b.val)
    (fun _ _ _ r s => Relation.ReflTransGen.trans r s) cap
  exact incidenceW hc f x p z tag t
#print axioms dartsS

theorem partialS {X : Type*} (R : X → X → Prop) (B : X → Prop) :
    ∃ d : X → Option ℕ, (∀ y, d y = none ↔ ¬ ∃ n, stageW R B n y) ∧
      (∀ x y, R x y → d y = none → d x = none) ∧
      ∀ y n, d y = some (n+1) → ∃ x, R x y ∧ d x = some n := by
  classical
  obtain ⟨q,t⟩ := rankW R B
  let d := fun y => if ∃ n, stageW R B n y then some (q y) else none
  have no (y) : d y = none ↔ ¬ ∃ n, stageW R B n y := by
    by_cases h : ∃ n, stageW R B n y <;> simp [d,h]
  refine ⟨d,no,?_,?_⟩
  · intro x y r e
    apply (no x).mpr
    rintro ⟨n,h⟩
    exact (no y).mp e ⟨n+1,x,h,r⟩
  intro y n e
  by_cases h : ∃ k, stageW R B k y
  · have eq : q y = n+1 := Option.some.inj ((show d y = some (q y) from if_pos h).symm.trans e)
    obtain ⟨x,r,m,k⟩ := (t y h).2 (fun b => by have := (t y h).1.mpr b; omega)
    have l : q x = n := by omega
    exact ⟨x,r,by simp [d,m,l]⟩
  exact ((show d y ≠ none from by rw [e]; simp) ((no y).mpr h)).elim
#print axioms partialS

theorem pairS {D : Type*} [Bicategory D] (A : D) :
    (∃ (g h : A ⟶ A) (s : g ⟶ 𝟙 A) (t : h ⟶ 𝟙 A), Epi s ∧ Epi t ∧
      Nat.gcd (Nat.card (CategoryTheory.Aut g)) (Nat.card (CategoryTheory.Aut h)) = 1) ↔
      Subsingleton (CategoryTheory.Aut (𝟙 A)) := by
  constructor
  · rintro ⟨g,h,s,t,es,et,co⟩
    letI := es
    letI := et
    have unit (z : CategoryTheory.Aut (𝟙 A)) : z = 1 := by
      have d := Nat.dvd_gcd (count192 g s z) (count192 h t z)
      rw [co] at d
      have k := orderOf_dvd_iff_pow_eq_one.mp d
      rwa [pow_one] at k
    exact ⟨fun a b => (unit a).trans (unit b).symm⟩
  intro h
  letI := h
  refine ⟨𝟙 A,𝟙 A,𝟙 _,𝟙 _,inferInstance,inferInstance,?_⟩
  exact (congrArg₂ Nat.gcd (Nat.card_unique (α := CategoryTheory.Aut (𝟙 A))) (Nat.card_unique (α := CategoryTheory.Aut (𝟙 A)))).trans (by decide)
#print axioms pairS

section Opens
variable {A I : Type*} [Group A] (L : I → Subgroup A)

theorem unitOpenS (U : Set A) (op : @IsOpen A (topologyW L) U) (one : (1 : A) ∈ U) :
    U = Set.univ :=
  Set.eq_univ_of_forall fun a => op 1 one a (fun i _ => (L i).one_mem)
#print axioms unitOpenS

theorem singletonS (closed : ∀ a : A, @IsClosed A (topologyW L) ({a} : Set A)) :
    Subsingleton A := by
  have e (a : A) : a = 1 := by
    by_contra ne
    have h := unitOpenS L ({a} : Set A)ᶜ (closed a).isOpen_compl
      (show (1 : A) ≠ a from Ne.symm ne)
    have bad : a ∈ ({a} : Set A)ᶜ := by rw [h]; exact Set.mem_univ _
    exact bad rfl
  exact ⟨fun a b => (e a).trans (e b).symm⟩
#print axioms singletonS

theorem translateS (stable : ∀ a : A, ∀ U : Set A, @IsOpen A (topologyW L) U →
    @IsOpen A (topologyW L) ((fun b => a*b) ⁻¹' U)) (i : I) : L i = ⊤ := by
  apply top_unique
  intro a _
  by_contra ne
  have h := stable a (L i : Set A)ᶜ (closedW L i).isOpen_compl
  have one : (1 : A) ∈ (fun b => a*b) ⁻¹' (L i : Set A)ᶜ := by
    change a*1 ∉ L i
    rwa [mul_one]
  have eq := unitOpenS L _ h one
  have bad : a⁻¹ ∈ (fun b => a*b) ⁻¹' (L i : Set A)ᶜ := by rw [eq]; exact Set.mem_univ _
  change a*a⁻¹ ∉ L i at bad
  rw [mul_inv_cancel] at bad
  exact bad (L i).one_mem
#print axioms translateS
end Opens

theorem agreeS {G B : Type*} [Group G] [Group B] (q : G →* B) (y w : G) :
    y⁻¹*w ∈ q.ker ↔ q w = q y := by
  change q (y⁻¹*w) = 1 ↔ _
  rw [map_mul,map_inv,inv_mul_eq_one,eq_comm]
#print axioms agreeS

theorem shiftS (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    {B : Type*} [Group B] (q : joint199 hc f x.le x.root →* B)
    (kill : ∀ a, q (a^p) = 1) (S : Finset (externalT hc f x p z))
    (y : joint199 hc f x.le x.root) :
    ∃ w, (∀ a ∈ S, y⁻¹*w ∈ probeT hc f x p z a) ∧
      q w = q y * q z := by
  obtain ⟨b,⟨v,e⟩,hit⟩ := localN hc f x p hp z S
  refine ⟨y*b,?_,?_⟩
  · intro a ha
    rw [inv_mul_cancel_left]
    exact hit a ha
  rw [map_mul,← e,map_mul,kill,one_mul]
#print axioms shiftS

theorem clashS (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (no : ¬ ∃ v : joint199 hc f x.le x.root, v^p = z) :
    ∃ H : Subgroup (joint199 hc f x.le x.root), ∃ _n : H.Normal,
      Finite (↥(joint199 hc f x.le x.root) ⧸ H) ∧
      ∀ S : Finset (externalT hc f x p z), ∀ y : joint199 hc f x.le x.root,
      ∃ w, (∀ a ∈ S, y⁻¹*w ∈ probeT hc f x p z a) ∧
        QuotientGroup.mk' H w ≠ QuotientGroup.mk' H y := by
  obtain ⟨H,n,fin,h⟩ := quotientW hc f x p hp
  letI := n
  refine ⟨H,n,fin,?_⟩
  intro S y
  obtain ⟨w,r,e⟩ := shiftS hc f x p hp z (QuotientGroup.mk' H)
    (fun a => (h _).mpr ⟨a,rfl⟩) S y
  refine ⟨w,r,?_⟩
  intro same
  exact no ((h z).mp (mul_left_cancel (e.symm.trans (same.trans (mul_one _).symm))))
#print axioms clashS

theorem necessaryS {G I : Type*} [Group G] {H : I → Type*} [∀ i, Group (H i)]
    (r : ∀ i, G →* H i) (p : ℕ) (hp : p.Prime) (z : G)
    (c : charsR G p) (ne : c.val z ≠ 0)
    (S : Finset I) (detect : ∀ w, (∀ i ∈ S, r i w = 1) → c.val w = 0) :
    ∃ i ∈ S, p ∣ orderOf (r i z) := by
  classical
  by_contra no
  let d := fun i => if i ∈ S then orderOf (r i z) else 1
  have free : ∀ i, ¬ p ∣ d i := by
    intro i
    by_cases m : i ∈ S
    · rw [show d i = orderOf (r i z) from if_pos m]
      exact fun dvd => no ⟨i,m,dvd⟩
    rw [show d i = 1 from if_neg m]
    exact fun dvd => hp.ne_one (Nat.eq_one_of_dvd_one dvd)
  obtain ⟨n,h,avoid⟩ := multiple217 p hp d free S
  apply surviveT hp c.val c.property z ne avoid
  apply detect
  intro i hi
  apply powerMember217
  have t := h i hi
  rwa [show d i = orderOf (r i z) from if_pos hi] at t
#print axioms necessaryS

abbrev SitesS (x : Obs) (a : Extensions (J x.t) E) :=
  ↥(core176 (((observe (path159 hc f x.root x.le)).app a).hom))
#print axioms SitesS

def componentS (x : Obs) (a : Extensions (J x.t) E) (b : SitesS hc f x a) :
    joint199 hc f x.le x.root →* CategoryTheory.Aut (face183 hc f x.le a b.val x.root) :=
  (observeGroup186 hc f x.le a b.val x.root).comp (joint199 hc f x.le x.root).subtype
#print axioms componentS

theorem internalS (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0) (n : ℕ) :
    ∃ a, ∃ b : SitesS hc f x a, let d := orderOf (componentS hc f x a b z); p ∣ d ∨ n < d := by
  obtain ⟨m,h⟩ := clockD p hp
  by_contra no
  apply (transferC (read208 hc f x.le x.root) (inj208 hc f x.le x.root) c z ne (m n) (h n).2.1).2
  funext a b
  exact powerMember217 (componentS hc f x a b) z (m n)
    ((h n).2.2 _ (le_of_not_gt fun r => no ⟨a,b,Or.inr r⟩)
      (fun d => no ⟨a,b,Or.inl d⟩))
#print axioms internalS

theorem signalS (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0) :
    (∃ a, ∃ b : SitesS hc f x a, p ∣ orderOf (componentS hc f x a b z)) ∨
    ∀ n : ℕ, ∃ a, ∃ b : SitesS hc f x a, n < orderOf (componentS hc f x a b z) := by
  by_cases h : ∃ a, ∃ b : SitesS hc f x a, p ∣ orderOf (componentS hc f x a b z)
  · exact Or.inl h
  refine Or.inr ?_
  intro n
  obtain ⟨a,b,r⟩ := internalS hc f x p hp z c ne n
  exact ⟨a,b,Or.resolve_left r (fun d => h ⟨a,b,d⟩)⟩
#print axioms signalS

theorem isolateS {G B : Type*} [Group G] [Group B] (q : G →* B) (z : G) (p : ℕ)
    (hp : p.Prime) (pos : 0 < orderOf z)
    (r : p ∣ orderOf (q z) ∨ orderOf z < orderOf (q z)) :
    ∃ k : ℕ, 0 < k ∧ p ∣ orderOf (q z) ∧ orderOf (q (z^k)) = p := by
  have dvd : orderOf (q z) ∣ orderOf z :=
    orderOf_dvd_iff_pow_eq_one.mpr (by rw [← map_pow,pow_orderOf_eq_one,map_one])
  have d : p ∣ orderOf (q z) := Or.resolve_right r (not_lt.mpr (Nat.le_of_dvd pos dvd))
  obtain ⟨k,e⟩ := d
  have good : 0 < orderOf (q z) := Nat.pos_of_ne_zero (by
    intro zero
    rw [zero] at dvd
    obtain ⟨j,hj⟩ := dvd
    rw [zero_mul] at hj
    exact (Nat.ne_of_gt pos) hj)
  have kp : 0 < k := Nat.pos_of_ne_zero (fun h => by rw [h,mul_zero] at e; omega)
  refine ⟨k,kp,⟨k,e⟩,?_⟩
  rw [map_pow]
  have kill : (q z ^ k)^p = 1 := by
    rw [← pow_mul,Nat.mul_comm,← e,pow_orderOf_eq_one]
  rcases (Nat.dvd_prime hp).mp (orderOf_dvd_iff_pow_eq_one.mpr kill) with one|eq
  · have low := pow_orderOf_eq_one (q z ^ k)
    rw [one,pow_one] at low
    have le := Nat.le_of_dvd kp (orderOf_dvd_iff_pow_eq_one.mpr low)
    rw [e] at le
    exact (not_lt.mpr le (by simpa only [one_mul] using Nat.mul_lt_mul_of_pos_right hp.one_lt kp)).elim
  exact eq
#print axioms isolateS

theorem primeS (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root)
    (c : charsR (joint199 hc f x.le x.root) p) (ne : c.val z ≠ 0)
    (fin : IsOfFinOrder z) :
    ∃ k : ℕ, 0 < k ∧ ∃ a, ∃ b : SitesS hc f x a,
      p ∣ orderOf (componentS hc f x a b z) ∧
      orderOf (componentS hc f x a b (z^k)) = p := by
  have pos : 0 < orderOf z := orderOf_pos_iff.mpr fin
  obtain ⟨a,b,r⟩ := internalS hc f x p hp z c ne (orderOf z)
  let q := componentS hc f x a b
  obtain ⟨k,kp,d,e⟩ := isolateS q z p hp pos r
  exact ⟨k,kp,a,b,d,e⟩
#print axioms primeS

def absentS : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ seeds199 hc f x.le x.root),
      let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
      ∃ n : ℕ, ∀ a, ∀ b : SitesS hc f x a,
        ¬ p ∣ orderOf (componentS hc f x a b z) ∧ orderOf (componentS hc f x a b z) ≤ n
#print axioms absentS

theorem exactS : absentS (i := i) (j := j) hc f ↔ finiteW (i := i) (j := j) hc f := by
  constructor
  · intro h
    apply (criterionW hc f).mpr
    apply (exactW hc f).mpr
    by_contra bad
    obtain ⟨x,fix,p,hp,c,g,m,nz,_⟩ := hiddenR hc f bad
    obtain ⟨n,t⟩ := h x fix p hp g m
    obtain ⟨a,b,r⟩ := internalS hc f x p hp ⟨g,Subgroup.subset_closure m⟩ c nz n
    exact Or.elim r (t a b).1 (not_lt.mpr (t a b).2)
  intro h x _ p hp g m
  have sub : joint199 hc f x.le x.root ≤ ⊥ :=
    le_of_eq ((allRoots199 hc f).mp (pentN hc f ((criterionW hc f).mp h)) x.lo x.hi x.le x.root)
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
  have e : z = 1 := Subtype.ext (Subgroup.mem_bot.mp (sub z.property))
  refine ⟨1,?_⟩
  intro a b
  change ¬ p ∣ orderOf (componentS hc f x a b z) ∧ orderOf (componentS hc f x a b z) ≤ 1
  rw [e,map_one,orderOf_one]
  exact ⟨fun d => hp.ne_one (Nat.eq_one_of_dvd_one d),le_rfl⟩
#print axioms exactS

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allS (d : absentS (i := i) (j := j) hc f)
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
  exact allW hc f h r ((exactS hc f).mp d) F
#print axioms allS

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeSignal
