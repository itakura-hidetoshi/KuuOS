import KUOS.Architecture.DependentOriginationEtaV209

/-! Minimal incidence obstructions and two-stage feedback.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV210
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


section Groups
variable {G : Type*} [Group G]

theorem prime210 (x : G) (ne : x ≠ 1) {p : ℕ} (hp : Nat.Prime p) (kill : x ^ p = 1)
    (n : ℕ) (hn : ¬ p ∣ n) : x ^ n ≠ 1 := by
  have d := orderOf_dvd_of_pow_eq_one kill
  rcases (Nat.dvd_prime hp).mp d with one | eq
  · have h := pow_orderOf_eq_one x
    rw [one,pow_one] at h
    exact (ne h).elim
  intro h
  exact hn (eq ▸ orderOf_dvd_of_pow_eq_one h)
#print axioms prime210

theorem infinite210 (x : G) (h : ∀ n : ℕ, 0 < n → x ^ n ≠ 1)
    (m : ℕ) (hm : 0 < m) : ∀ n : ℕ, 0 < n → (x ^ m) ^ n ≠ 1 := by
  intro n hn
  rw [← pow_mul]
  exact h _ (Nat.mul_pos hm hn)
#print axioms infinite210

def return210 (a b c : G →* G) := a.comp (b.comp c)
#print axioms return210

theorem nil210 (a b c : G →* G) (disjoint : ∀ x, c (a x) = 1) (z : G) :
    ((return210 a b c)^[2]) z = 1 := by
  change a (b (c (a (b (c z))))) = 1
  rw [disjoint,map_one,map_one]
#print axioms nil210

end Groups
section Compare


variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000





local notation "Obs" => Sample209 hc f i j

def edge210 (x y : Obs) : Prop :=
  x.s ≤ y.s ∧ y.t ≤ x.t ∧ y.t - y.s < x.t - x.s
#print axioms edge210

theorem wf210 : WellFounded (fun y x : Obs => edge210 hc f x y) :=
  Subrelation.wf (fun h => h.2.2)
    (measure (fun x : Obs => x.t - x.s)).wf
#print axioms wf210

theorem span210 (x : Obs) : x.s + 4 ≤ x.t := by
  obtain ⟨_,_,_,a,b,c,d,_⟩ := x.actual
  have ha := DependentOriginationEtaV158.span158 a
  have hb := DependentOriginationEtaV158.span158 b
  have hc₀ := DependentOriginationEtaV158.span158 c
  have hd := DependentOriginationEtaV158.span158 d
  omega
#print axioms span210

theorem bottom210 (x : Obs) (e : x.t = x.s + 4) : ∀ y, ¬ edge210 hc f x y := by
  intro y h
  have a := span210 hc f y
  have b := h.2.2
  omega
#print axioms bottom210

theorem transport210 (x : Obs) (q : Br x.s x.t) :
    ∃ z ∈ seeds199 hc f x.le q,
      ((observeGroup186 hc f x.le x.extensionObj x.pointObj x.root).comp
        (move192 (route165 hc f x.le x.root q))) z = value209 hc f x := by
  obtain ⟨a,b,c,r,s,t,u,eq⟩ := x.actual
  refine ⟨based199 hc f x.le q r s t u,⟨a,b,c,r,s,t,u,rfl⟩,?_⟩
  rw [MonoidHom.comp_apply,rebase199,eq]
  rfl
#print axioms transport210

def down210 (x : Obs) (z : fiber209 hc f x) : Prop :=
  ∃ (l m : ℕ) (_ : x.s ≤ l) (_ : m ≤ x.t) (_ : m - l < x.t - x.s)
    (e : l ≤ m) (q : Br l m) (k : joint199 hc f e q →* fiber209 hc f x)
    (w : joint199 hc f e q), k w = z
#print axioms down210

theorem lower210 (x : Obs) (z : fiber209 hc f x) (ne : z ≠ 1)
    (d : down210 hc f x z) : ∃ y : Obs, edge210 hc f x y ∧ value209 hc f y ≠ 1 := by
  obtain ⟨l,m,ll,mm,lt,e,q,k,w,eq⟩ := d
  have bad : ¬ pent188 hc f l m := by
    intro ok
    have sub : joint199 hc f e q ≤ ⊥ :=
      le_of_eq ((allRoots199 hc f).mp ok le_rfl le_rfl e q)
    have hw : w = 1 := Subtype.ext (sub w.property)
    exact ne (eq.symm.trans ((congrArg k hw).trans (map_one k)))
  obtain ⟨a,n,_,ha,_⟩ := (obstruction209 hc f).mp bad
  let y : Obs := ⟨a.s,a.t,x.lo.trans (ll.trans a.lo),a.hi.trans (mm.trans x.hi),
    a.le,a.root,a.seed,a.actual,a.extensionObj,a.pointObj,a.residual⟩
  refine ⟨y,⟨ll.trans a.lo,a.hi.trans mm,?_⟩,?_⟩
  · change a.t - a.s < x.t - x.s
    have h := a.lo
    have g := a.hi
    omega
  intro h
  change value209 hc f a = 1 at h
  exact ha (by rw [h,one_pow])
#print axioms lower210

def blocked210 (x : Obs) (z : fiber209 hc f x) : Prop :=
  ((∀ n : ℕ, 0 < n → z ^ n ≠ 1) ∧ ∀ n : ℕ, 0 < n → ¬ down210 hc f x (z ^ n)) ∨
  ∃ p : ℕ, Nat.Prime p ∧ z ^ p = 1 ∧ ∀ n : ℕ, ¬ p ∣ n → ¬ down210 hc f x (z ^ n)
#print axioms blocked210

theorem minimum210 (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ), 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      ∀ y, edge210 hc f x y → value209 hc f y = 1 := by
  obtain ⟨S,⟨a,ha⟩,_,w⟩ := residual209 hc f (edge210 hc f) bad
  obtain ⟨n,_,ne,_⟩ := w a ha
  let T : Set Obs := {x | value209 hc f x ≠ 1}
  have ht : T.Nonempty := ⟨a,fun e => ne (by rw [e,one_pow])⟩
  obtain ⟨x,hx,small⟩ := (wf210 hc f).has_min T ht
  have ok : ∀ y, edge210 hc f x y → value209 hc f y = 1 := by
    intro y h
    by_contra no
    exact small y no h
  have stop : ∀ z : fiber209 hc f x, z ≠ 1 → ¬ down210 hc f x z := by
    intro z nz d
    obtain ⟨y,h,b⟩ := lower210 hc f x z nz d
    exact b (ok y h)
  obtain ⟨m,hm,nz,pr⟩ := extract209 (value209 hc f x) hx
  refine ⟨x,m,hm,nz,?_,ok⟩
  rcases pr with inf | ⟨p,hp,h⟩
  · exact Or.inl ⟨inf,fun k hk => stop _ (inf k hk)⟩
  exact Or.inr ⟨p,hp,h,fun k hk => stop _ (prime210 _ nz hp h k hk)⟩
#print axioms minimum210


def test210 : Prop :=
  ∀ (x : Obs) (m : ℕ), 0 < m → value209 hc f x ^ m ≠ 1 →
    ¬ blocked210 hc f x (value209 hc f x ^ m)
#print axioms test210

theorem pent210 : pent188 hc f i j ↔ test210 (i := i) (j := j) hc f := by
  constructor
  · intro h x m _ ne
    exact (ne (by rw [(observe209 hc f).mp h x,one_pow])).elim
  intro h
  by_contra bad
  obtain ⟨x,m,hm,ne,b,_⟩ := minimum210 hc f bad
  exact h x m hm ne b
#print axioms pent210

theorem downPow210 (x : Obs) (z : fiber209 hc f x) (d : down210 hc f x z) (m : ℕ) :
    down210 hc f x (z ^ m) := by
  obtain ⟨l,r,ll,rr,lt,e,q,k,w,eq⟩ := d
  exact ⟨l,r,ll,rr,lt,e,q,k,w ^ m,by rw [map_pow,eq]⟩
#print axioms downPow210

theorem single210
    (inf : ∀ x : Obs, (∀ n : ℕ, 0 < n → value209 hc f x ^ n ≠ 1) →
      ∃ n : ℕ, 0 < n ∧ down210 hc f x (value209 hc f x ^ n))
    (fin : ∀ (x : Obs) (p : ℕ), Nat.Prime p →
      (∃ m : ℕ, 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧ (value209 hc f x ^ m) ^ p = 1) →
      ∃ n : ℕ, ¬ p ∣ n ∧ down210 hc f x (value209 hc f x ^ n)) :
    pent188 hc f i j := by
  apply (pent210 hc f).mpr
  intro x m hm ne b
  have lift (n : ℕ) (d : down210 hc f x (value209 hc f x ^ n)) :
      down210 hc f x ((value209 hc f x ^ m) ^ n) := by
    rw [← pow_mul,Nat.mul_comm,pow_mul]
    exact downPow210 hc f x _ d m
  rcases b with ⟨h,stop⟩ | ⟨p,hp,h,stop⟩
  · have hi : ∀ n : ℕ, 0 < n → value209 hc f x ^ n ≠ 1 := by
      intro n hn e
      apply h n hn
      rw [← pow_mul,Nat.mul_comm,pow_mul,e,one_pow]
    obtain ⟨n,hn,d⟩ := inf x hi
    exact stop n hn (lift n d)
  obtain ⟨n,hn,d⟩ := fin x p hp ⟨m,hm,ne,h⟩
  exact stop n hn (lift n d)
#print axioms single210

theorem short210 (h : j < i + 4) : pent188 hc f i j := by
  apply (observe209 hc f).mpr
  intro x
  have lo := x.lo
  have hi := x.hi
  have span := span210 hc f x
  omega
#print axioms short210

theorem liftInfinite210 (x : Obs) (m : ℕ)
    (h : ∀ n : ℕ, 0 < n → (value209 hc f x ^ m) ^ n ≠ 1) :
    ∃ z : joint199 hc f x.le x.root,
      read208 hc f x.le x.root z x.extensionObj ⟨x.pointObj,x.residual⟩ = value209 hc f x ^ m ∧
      ∀ n : ℕ, 0 < n → z ^ n ≠ 1 := by
  have ne := h 1 (by decide)
  rw [pow_one] at ne
  obtain ⟨z,_,eq⟩ := recover209 hc f x m ne
  refine ⟨z,eq,?_⟩
  intro n hn e
  apply h n hn
  let k := observeGroup186 hc f x.le x.extensionObj x.pointObj x.root
  rw [← eq]
  change (k z.val) ^ n = 1
  rw [← map_pow]
  change k (z ^ n).val = 1
  rw [e]
  exact map_one k
#print axioms liftInfinite210

def mask210 (e : i ≤ j) (q : Br i j) (P : Extensions (J j) E → Index (K i) → Prop) :
    Values208 hc f e q →* Values208 hc f e q := by
  classical
  exact {
    toFun := fun z a x => if P a x.val then z a x else 1
    map_one' := by
      funext a x
      by_cases h : P a x.val <;> simp [h]
    map_mul' := by
      intro y z
      funext a x
      change (if P a x.val then y a x * z a x else 1) =
        (if P a x.val then y a x else 1) * (if P a x.val then z a x else 1)
      by_cases h : P a x.val
      · rw [if_pos h,if_pos h,if_pos h]
      · rw [if_neg h,if_neg h,if_neg h]
        exact (one_mul (1 : CategoryTheory.Aut (face183 hc f e a x.val q))).symm }
#print axioms mask210

theorem masks210 (e : i ≤ j) (q : Br i j) (P : Extensions (J j) E → Index (K i) → Prop)
    (z : Values208 hc f e q) :
    mask210 hc f e q (fun a x => ¬ P a x) (mask210 hc f e q P z) = 1 := by
  classical
  funext a x
  by_cases h : P a x.val <;> simp [mask210,h]
#print axioms masks210

theorem maskedPent210
    (d : ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (q : Br s t),
      ∃ (P : Extensions (J t) E → Index (K s) → Prop)
        (b : Values208 hc f e q →* Values208 hc f e q),
        ∀ z : joint199 hc f e q, z.val ∈ seeds199 hc f e q →
          mask210 hc f e q P (b (mask210 hc f e q (fun a x => ¬ P a x)
            (read208 hc f e q z))) = read208 hc f e q z) :
    pent188 hc f i j := by
  apply (observe209 hc f).mpr
  intro x
  obtain ⟨P,b,fix⟩ := d x.lo x.hi x.le x.root
  let z : joint199 hc f x.le x.root := ⟨x.seed,Subgroup.subset_closure x.actual⟩
  let a := mask210 hc f x.le x.root P
  let c := mask210 hc f x.le x.root (fun A u => ¬ P A u)
  have hz := feedback209 (read208 hc f x.le x.root z) (return210 a b c)
    (fix z x.actual) 2 (nil210 a b c (masks210 hc f x.le x.root P))
  change read208 hc f x.le x.root z x.extensionObj ⟨x.pointObj,x.residual⟩ = 1
  rw [hz]
  rfl
#print axioms maskedPent210

theorem closure210 (d : test210 (i := i) (j := j) hc f) (x : Obs) :
    x ∈ derived209 (value209 hc f) (edge210 hc f) :=
  (exact209 _ _ x).mpr ((observe209 hc f).mp ((pent210 hc f).mpr d) x)
#print axioms closure210

theorem feedback210
    (data : ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (q : Br s t),
      ∃ a b c : Values208 hc f e q →* Values208 hc f e q,
        (∀ x, c (a x) = 1) ∧ ∀ z : joint199 hc f e q, primitive209 z →
          a (b (c (read208 hc f e q z))) = read208 hc f e q z) :
    pent188 hc f i j := by
  apply readFeedback209 hc f
  intro s t lo hi e q
  obtain ⟨a,b,c,d,h⟩ := data lo hi e q
  exact ⟨return210 a b c,2,h,nil210 a b c d⟩
#print axioms feedback210

theorem noGo210 (bad : ¬ pent188 hc f i j) :
    ∃ (s t : ℕ) (_ : i ≤ s) (_ : t ≤ j) (e : s ≤ t) (q : Br s t)
      (z : joint199 hc f e q), primitive209 z ∧
      ∀ a b c : Values208 hc f e q →* Values208 hc f e q,
        (∀ x, c (a x) = 1) → return210 a b c (read208 hc f e q z) ≠ read208 hc f e q z := by
  obtain ⟨s,t,lo,hi,e,q,z,h,ne⟩ := (jointWitness209 hc f).mp bad
  exact ⟨s,t,lo,hi,e,q,z,h,fun a b c d fix =>
    ne (feedback209 _ _ fix 2 (nil210 a b c d))⟩
#print axioms noGo210

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all210 (d : test210 (i := i) (j := j) hc f)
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
  apply all209 hc f (edge210 hc f) h r _ F
  apply (cuts209 _ _).mpr
  exact fun x => (exact209 _ (edge210 hc f) x).mp (closure210 hc f d x)
#print axioms all210

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV210
