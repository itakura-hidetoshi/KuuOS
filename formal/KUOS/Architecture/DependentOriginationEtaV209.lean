import KUOS.Architecture.DependentOriginationEtaV208

/-! Descent on actual observations and prime obstruction witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV209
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

section Powers
variable {G : Type*} [Group G]

def primitive209 (x : G) : Prop :=
  (∀ n : ℕ, 0 < n → x ^ n ≠ 1) ∨ ∃ p : ℕ, Nat.Prime p ∧ x ^ p = 1
#print axioms primitive209

theorem extract209 (x : G) (h : x ≠ 1) :
    ∃ n : ℕ, 0 < n ∧ x ^ n ≠ 1 ∧ primitive209 (x ^ n) := by
  classical
  by_cases power : ∃ n : ℕ, 0 < n ∧ x ^ n = 1
  · let m := Nat.find power
    have hm : 0 < m ∧ x ^ m = 1 := Nat.find_spec power
    have ne : m ≠ 1 := by
      intro e
      exact h (by simpa only [e,pow_one] using hm.2)
    let p := m.minFac
    have hp : Nat.Prime p := Nat.minFac_prime ne
    have dv : p ∣ m := Nat.minFac_dvd m
    have pos : 0 < m / p := Nat.div_pos (Nat.le_of_dvd hm.1 dv) hp.pos
    have lt : m / p < m := Nat.div_lt_self hm.1 hp.one_lt
    refine ⟨m / p,pos,fun e => (Nat.find_min power lt) ⟨pos,e⟩,Or.inr ⟨p,hp,?_⟩⟩
    rw [← pow_mul,Nat.div_mul_cancel dv,hm.2]
  refine ⟨1,by decide,?_,?_⟩
  · rwa [pow_one]
  rw [pow_one]
  exact Or.inl fun n hn e => power ⟨n,hn,e⟩
#print axioms extract209

theorem simple209 (x : G) :
    x = 1 ↔ ∀ n : ℕ, 0 < n → primitive209 (x ^ n) → x ^ n = 1 := by
  constructor
  · rintro rfl n _ _
    exact one_pow n
  intro t
  by_contra h
  obtain ⟨n,hn,bad,p⟩ := extract209 x h
  exact bad (t n hn p)
#print axioms simple209

theorem adjacent209 (H : Subgroup G) (x : G) (n : ℕ)
    (a : x ^ n ∈ H) (b : x ^ (n+1) ∈ H) : x ∈ H := by
  have h := H.mul_mem (H.inv_mem a) b
  rwa [pow_succ,← mul_assoc,inv_mul_cancel,one_mul] at h
#print axioms adjacent209

theorem feedback209 (x : G) (p : G →* G) (h : p x = x)
    (n : ℕ) (nil : ∀ z, (p^[n]) z = 1) : x = 1 :=
  (Function.iterate_fixed h n).symm.trans (nil x)
#print axioms feedback209
end Powers

section Inference
variable {X : Type*} {G : X → Type*} [∀ x, Group (G x)]
  (v : ∀ x, G x) (R : X → X → Prop)

def images209 (S : Set X) (x : X) : Set (G x) :=
  {z | ∃ y ∈ S, R x y ∧ ∃ f : G y →* G x, f (v y) = z}
#print axioms images209

def rule209 (S : Set X) (x : X) : Prop :=
  ∀ m : ℕ, 0 < m → primitive209 (v x ^ m) →
    ∃ n : ℕ, (v x ^ m) ^ n ∈ Subgroup.closure (images209 v R S x) ∧
      (v x ^ m) ^ (n+1) ∈ Subgroup.closure (images209 v R S x)
#print axioms rule209

theorem sound209 {S : Set X} {x : X} (h : rule209 v R S x)
    (k : ∀ y ∈ S, R x y → v y = 1) : v x = 1 := by
  have le : Subgroup.closure (images209 v R S x) ≤ ⊥ := by
    rw [Subgroup.closure_le]
    rintro _ ⟨y,hy,r,f,rfl⟩
    change f (v y) = 1
    rw [k y hy r,map_one]
  apply (simple209 (v x)).mpr
  intro m hm p
  obtain ⟨n,a,b⟩ := h m hm p
  exact le (adjacent209 _ _ n a b)
#print axioms sound209

theorem unit209 {x : X} (h : v x = 1) (S : Set X) : rule209 v R S x := by
  intro m _ _
  refine ⟨2,?_,?_⟩ <;> simp only [h,one_pow,Subgroup.one_mem]
#print axioms unit209

theorem monotone209 {S T : Set X} (le : S ⊆ T) {x : X} (h : rule209 v R S x) :
    rule209 v R T x := by
  have inc : Subgroup.closure (images209 v R S x) ≤ Subgroup.closure (images209 v R T x) := by
    rw [Subgroup.closure_le]
    rintro z ⟨y,hy,r,f,e⟩
    exact Subgroup.subset_closure ⟨y,le hy,r,f,e⟩
  intro m hm p
  obtain ⟨n,a,b⟩ := h m hm p
  exact ⟨n,inc a,inc b⟩
#print axioms monotone209

def derived209 : Set X :=
  {x | ∀ S : Set X, (∀ y, rule209 v R S y → y ∈ S) → x ∈ S}
#print axioms derived209

theorem close209 {x : X} (h : rule209 v R (derived209 v R) x) :
    x ∈ derived209 v R := by
  intro S hs
  apply hs
  exact monotone209 v R (S := derived209 v R) (T := S) (fun _ hy => hy S hs) h
#print axioms close209

theorem exact209 (x : X) : x ∈ derived209 v R ↔ v x = 1 := by
  constructor
  · intro h
    exact h {y | v y = 1} (fun _ r => sound209 v R r (fun _ hy _ => hy))
  exact fun h => close209 v R (unit209 v R h _)
#print axioms exact209

theorem circular209 (x : X) (r : R x x) : rule209 v R {x} x := by
  have a : v x ∈ Subgroup.closure (images209 v R {x} x) :=
    Subgroup.subset_closure ⟨x,Set.mem_singleton x,r,MonoidHom.id _,rfl⟩
  intro m _ _
  let H := Subgroup.closure (images209 v R {x} x)
  exact ⟨2,H.pow_mem (H.pow_mem a m) 2,H.pow_mem (H.pow_mem a m) 3⟩
#print axioms circular209

def cut209 : Prop :=
  ∀ S : Set X, S.Nonempty → ∃ x ∈ S, rule209 v R Sᶜ x
#print axioms cut209

theorem cuts209 : cut209 v R ↔ ∀ x, v x = 1 := by
  constructor
  · intro h x
    by_contra ne
    obtain ⟨y,hy,k⟩ := h (derived209 v R)ᶜ ⟨x,fun hx => ne ((exact209 v R x).mp hx)⟩
    rw [compl_compl] at k
    exact hy (close209 v R k)
  rintro h S ⟨x,hx⟩
  exact ⟨x,hx,unit209 v R (h x) _⟩
#print axioms cuts209

theorem descent209 (wf : WellFounded (fun y x => R x y))
    (h : ∀ x, rule209 v R Set.univ x) : ∀ x, v x = 1 := by
  intro x
  exact wf.induction x fun y ih => sound209 v R (h y) (fun z _ r => ih z r)
#print axioms descent209
end Inference
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000




structure Sample209 (i j : ℕ) where
  s : ℕ
  t : ℕ
  lo : i ≤ s
  hi : t ≤ j
  le : s ≤ t
  root : Br s t
  seed : CategoryTheory.Aut (path159 hc f root le)
  actual : seed ∈ seeds199 hc f le root
  extensionObj : Extensions (J t) E
  pointObj : Index (K s)
  residual : pointObj ∈ core176 (((observe (path159 hc f root le)).app extensionObj).hom)
#print axioms Sample209

abbrev fiber209 (a : Sample209 hc f i j) :=
  CategoryTheory.Aut (face183 hc f a.le a.extensionObj a.pointObj a.root)
#print axioms fiber209

def value209 (a : Sample209 hc f i j) : fiber209 hc f a :=
  observeGroup186 hc f a.le a.extensionObj a.pointObj a.root a.seed
#print axioms value209

theorem observe209 : pent188 hc f i j ↔ ∀ a : Sample209 hc f i j, value209 hc f a = 1 := by
  constructor
  · intro h a
    have mem : a.seed ∈ joint199 hc f a.le a.root := Subgroup.subset_closure a.actual
    rw [(allRoots199 hc f).mp h a.lo a.hi a.le a.root,Subgroup.mem_bot] at mem
    unfold value209
    rw [mem,map_one]
  intro h
  apply (allRoots199 hc f).mpr
  intro s t lo hi e r
  apply le_bot_iff.mp
  apply (least199 hc f e r ⊥).mpr
  intro u v w x y z b
  change based199 hc f e r x y z b = 1
  apply (separate205 hc f e r _ _).mpr
  intro A a ha
  rw [map_one]
  exact h ⟨s,t,lo,hi,e,r,based199 hc f e r x y z b,⟨u,v,w,x,y,z,b,rfl⟩,A,a,ha⟩
#print axioms observe209

theorem obstruction209 : ¬ pent188 hc f i j ↔
    ∃ (a : Sample209 hc f i j) (n : ℕ), 0 < n ∧ value209 hc f a ^ n ≠ 1 ∧
      primitive209 (value209 hc f a ^ n) := by
  constructor
  · intro bad
    by_contra no
    apply bad
    apply (observe209 hc f).mpr
    intro a
    by_contra ne
    exact no ⟨a,extract209 _ ne⟩
  rintro ⟨a,n,_,ne,_⟩ h
  exact ne (by rw [(observe209 hc f).mp h a,one_pow])
#print axioms obstruction209

theorem recover209 (a : Sample209 hc f i j) (n : ℕ) (ne : value209 hc f a ^ n ≠ 1) :
    ∃ z : joint199 hc f a.le a.root, z ≠ 1 ∧
      read208 hc f a.le a.root z a.extensionObj ⟨a.pointObj,a.residual⟩ = value209 hc f a ^ n := by
  let b : joint199 hc f a.le a.root := ⟨a.seed,Subgroup.subset_closure a.actual⟩
  have eq : read208 hc f a.le a.root (b ^ n) a.extensionObj ⟨a.pointObj,a.residual⟩ =
      value209 hc f a ^ n := by
    change observeGroup186 hc f a.le a.extensionObj a.pointObj a.root (a.seed ^ n) = _
    exact map_pow _ _ _
  refine ⟨b ^ n,?_,eq⟩
  intro e
  apply ne
  rw [← eq,e,map_one]
  rfl
#print axioms recover209


theorem jointWitness209 : ¬ pent188 hc f i j ↔
    ∃ (s t : ℕ) (_ : i ≤ s) (_ : t ≤ j) (e : s ≤ t) (q : Br s t)
      (z : joint199 hc f e q), primitive209 z ∧ read208 hc f e q z ≠ 1 := by
  constructor
  · intro bad
    obtain ⟨a,n,_,ne,_⟩ := (obstruction209 hc f).mp bad
    obtain ⟨b,hb,_⟩ := recover209 hc f a n ne
    obtain ⟨m,_,hm,p⟩ := extract209 b hb
    refine ⟨a.s,a.t,a.lo,a.hi,a.le,a.root,b ^ m,p,?_⟩
    intro eq
    exact hm (inj208 hc f a.le a.root (eq.trans (map_one _).symm))
  rintro ⟨s,t,lo,hi,e,q,z,_,ne⟩ h
  have sub : joint199 hc f e q ≤ ⊥ := le_of_eq ((allRoots199 hc f).mp h lo hi e q)
  have hz : z = 1 := Subtype.ext (sub z.property)
  exact ne (by rw [hz,map_one])
#print axioms jointWitness209

theorem readFeedback209
    (h : ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (q : Br s t),
      ∃ (p : Values208 hc f e q →* Values208 hc f e q) (n : ℕ),
        (∀ z : joint199 hc f e q, primitive209 z →
          p (read208 hc f e q z) = read208 hc f e q z) ∧ ∀ z, (p^[n]) z = 1) :
    pent188 hc f i j := by
  by_contra bad
  obtain ⟨s,t,lo,hi,e,q,z,hz,ne⟩ := (jointWitness209 hc f).mp bad
  obtain ⟨p,n,fix,nil⟩ := h lo hi e q
  exact ne (feedback209 _ p (fix z hz) n nil)
#print axioms readFeedback209

variable (R : Sample209 hc f i j → Sample209 hc f i j → Prop)

theorem pent209 : pent188 hc f i j ↔ cut209 (value209 hc f) R :=
  (observe209 hc f).trans (cuts209 _ R).symm
#print axioms pent209

theorem induct209 (wf : WellFounded (fun y x => R x y))
    (h : ∀ x, rule209 (value209 hc f) R Set.univ x) : pent188 hc f i j :=
  (observe209 hc f).mpr (descent209 _ R wf h)
#print axioms induct209

theorem feedbackPent209
    (h : ∀ x : Sample209 hc f i j, ∃ (p : fiber209 hc f x →* fiber209 hc f x) (n : ℕ),
      p (value209 hc f x) = value209 hc f x ∧ ∀ z, (p^[n]) z = 1) :
    pent188 hc f i j := by
  apply (observe209 hc f).mpr
  intro x
  obtain ⟨p,n,fix,nil⟩ := h x
  exact feedback209 _ p fix n nil
#print axioms feedbackPent209

theorem residual209 (bad : ¬ pent188 hc f i j) :
    ∃ S : Set (Sample209 hc f i j), S.Nonempty ∧
      (∀ x ∈ S, ¬ rule209 (value209 hc f) R Sᶜ x) ∧
      ∀ x ∈ S, ∃ n : ℕ, 0 < n ∧ value209 hc f x ^ n ≠ 1 ∧ primitive209 (value209 hc f x ^ n) := by
  obtain ⟨a,n,_,ne,_⟩ := (obstruction209 hc f).mp bad
  refine ⟨(derived209 (value209 hc f) R)ᶜ,⟨a,?_⟩,?_,?_⟩
  · intro h
    exact ne (by rw [(exact209 _ R a).mp h,one_pow])
  · rw [compl_compl]
    exact fun _ hx r => hx (close209 _ R r)
  intro x hx
  exact extract209 _ (fun e => hx ((exact209 _ R x).mpr e))
#print axioms residual209

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all209 (d : cut209 (value209 hc f) R)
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
  obtain ⟨b,c⟩ := (pent208 hc f).mp ((pent209 hc f R).mpr d)
  exact all208 hc f h r b c F
#print axioms all209
end Compare
end
end KUOS.Architecture.DependentOriginationEtaV209
