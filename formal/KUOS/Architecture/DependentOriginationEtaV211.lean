import KUOS.Architecture.DependentOriginationEtaV210Parity

/-! Finite comparison on C60 products of actual joint powers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent inputs are indexed families of powers. No claim that the
dynamics realize every family or that cross-edge data suffice. -/
namespace KUOS.Architecture.DependentOriginationEtaV211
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
section Groups
variable {G : Type*} [Group G] {q : ℕ}

def distinct211 (z : G) (q k : ℕ) : Prop :=
  ∀ n : ℕ, 0 < n → n < q → z ^ (k*n) ≠ 1
#print axioms distinct211

theorem digits211 {z : G} {k : ℕ} (h : distinct211 z q k) :
    Function.Injective (fun a : Fin q => z ^ (k*a.val)) := by
  have sep (a b : Fin q) (lt : a.val < b.val) (e : z ^ (k*a.val) = z ^ (k*b.val)) :
      False := by
    apply h (b.val-a.val) (by omega) (by omega)
    suffices z ^ (k*a.val) * z ^ (k*(b.val-a.val)) = z ^ (k*a.val) * 1 from mul_left_cancel this
    rw [← pow_add,← Nat.mul_add,Nat.add_sub_of_le lt.le,mul_one,e]
  intro a b e
  rcases lt_trichotomy a.val b.val with l|l|l
  · exact (sep a b l e).elim
  · exact Fin.ext l
  exact (sep b a l e.symm).elim
#print axioms digits211

theorem odd211 (z : G) (ne : z ≠ 1) (hp : Nat.Prime q) (h : z ^ q = 1)
    (odd : q ≠ 2) : distinct211 z q 2 := by
  intro n pos lt
  apply prime210 z ne hp h
  intro d
  rcases hp.dvd_mul.mp d with a|b
  · have le := Nat.le_of_dvd (by decide : 0 < 2) a
    have lo := hp.two_le
    omega
  exact lt.not_ge (Nat.le_of_dvd pos b)
#print axioms odd211

theorem infinite211 (z : G) (h : ∀ n : ℕ, 0 < n → z ^ n ≠ 1) (r : ℕ) :
    distinct211 z r 2 :=
  fun n hn _ => h _ (Nat.mul_pos (by decide) hn)
#print axioms infinite211

def word211 (z : G) (b : Dart → Fin q) (d : Dart) := z ^ (b d).val
#print axioms word211

theorem square211 (z : G) (u v : Slot → ℕ)
    (h : ∀ s, z ^ (u s + u (slotNext s)) = z ^ (v s + v (slotNext s))) :
    z ^ (2*u .s0) = z ^ (2*v .s0) := by
  let a := fun w : Slot → ℕ => (w .s0 + w .s1) + (w .s2 + w .s3) + (w .s4 + w .s0)
  let b := fun w : Slot → ℕ => (w .s1 + w .s2) + (w .s3 + w .s4)
  have join {i j k l : ℕ} (e : z ^ i = z ^ j) (f : z ^ k = z ^ l) :
      z ^ (i+k) = z ^ (j+l) := by rw [pow_add,pow_add z j,e,f]
  have ha : z ^ a u = z ^ a v := join (join (h .s0) (h .s2)) (h .s4)
  have hb : z ^ b u = z ^ b v := join (h .s1) (h .s3)
  have split (w : Slot → ℕ) : a w = 2*w .s0 + b w := by unfold a b; omega
  rw [split u,split v,pow_add,pow_add z (2*v .s0),hb] at ha
  exact mul_right_cancel ha
#print axioms square211

theorem recover211 {z : G} (d : distinct211 z q 2) :
    Function.Injective (fun b : Dart → Fin q => products (word211 z b)) := by
  intro b c eq
  let w := fun (t : Dart → Fin q) (s : Slot) => (t (incidentDart .north s)).val
  have h : ∀ s, z ^ (w b s + w b (slotNext s)) = z ^ (w c s + w c (slotNext s)) := by
    intro s
    rw [pow_add,pow_add]
    exact congrFun eq (.around ⟨.north,s⟩)
  let a := incidentDart .north .s0
  have e : b a = c a := digits211 d (square211 z (w b) (w c) h)
  have all : word211 z b = word211 z c :=
    anchored (u := word211 z b) (v := word211 z c) eq a (by unfold word211; rw [e])
  funext i
  apply digits211 d
  change z ^ (2*(b i).val) = z ^ (2*(c i).val)
  rw [Nat.mul_comm,pow_mul,Nat.mul_comm 2,pow_mul]
  exact congrArg (fun y : G => y ^ 2) (congrFun all i)
#print axioms recover211

theorem anchor211 {z : G} (d : distinct211 z q 1) (a : Dart) :
    Function.Injective (fun b : Dart → Fin q => (products (word211 z b),word211 z b a)) := by
  intro b c h
  have e := anchored (u := word211 z b) (v := word211 z c) (congrArg Prod.fst h) a (congrArg Prod.snd h)
  funext i
  apply digits211 d
  change z ^ (1*(b i).val) = z ^ (1*(c i).val)
  rw [one_mul,one_mul]
  exact congrFun e i
#print axioms anchor211

def view211 (z : G) (a : Dart) (b : Dart → Fin q) :=
  (products (word211 z b), if q = 2 then word211 z b a else 1)
#print axioms view211

def scale211 (z : G) (q : ℕ) : Prop :=
  (Nat.Prime q ∧ z ^ q = 1) ∨ (∀ n : ℕ, 0 < n → z ^ n ≠ 1)
#print axioms scale211

theorem inject211 {z : G} (ne : z ≠ 1) (h : scale211 z q) (a : Dart) :
    Function.Injective (view211 (q := q) z a) := by
  by_cases two : q = 2
  · have d : distinct211 z q 1 := by
      intro n hn lt
      have eq : n = 1 := by omega
      rw [eq,one_mul,pow_one]
      exact ne
    intro b c eq
    apply anchor211 d a
    unfold view211 at eq
    rw [if_pos two,if_pos two] at eq
    exact eq
  have d : distinct211 z q 2 := by
    rcases h with ⟨p,k⟩|inf
    · exact odd211 z ne p k two
    exact infinite211 z inf q
  intro b c eq
  apply recover211 d
  exact congrArg Prod.fst eq
#print axioms inject211

def fits211 (z : G) (q s k : ℕ) (a : Dart) : Prop :=
  ∃ code : (Fin s → Dart → Fin q) → Fin k, ∀ b c, code b = code c →
    ∀ t, view211 z a (b t) = view211 z a (c t)
#print axioms fits211

theorem count211 (q s : ℕ) :
    Fintype.card (Fin s → Dart → Fin q) = (q ^ 60) ^ s := by
  classical
  rw [Fintype.card_fun,Fintype.card_fun,vertex_card,Fintype.card_fin,Fintype.card_fin]
#print axioms count211

theorem lower211 {z : G} (ne : z ≠ 1) (h : scale211 z q) {a : Dart} {s k : ℕ}
    (fit : fits211 z q s k a) : (q ^ 60) ^ s ≤ k := by
  classical
  obtain ⟨code,ok⟩ := fit
  have inj : Function.Injective code := by
    intro b c eq
    exact funext fun t => inject211 ne h a (ok b c eq t)
  have le := Fintype.card_le_of_injective code inj
  rwa [count211,Fintype.card_fin] at le
#print axioms lower211

theorem upper211 (z : G) (q s : ℕ) (a : Dart) : fits211 z q s ((q ^ 60) ^ s) a := by
  classical
  rw [← count211]
  let e := Fintype.equivFin (Fin s → Dart → Fin q)
  exact ⟨e,fun b c eq t => by rw [e.injective eq]⟩
#print axioms upper211

theorem infiniteWindow211 (z : G) (h : ∀ n : ℕ, 0 < n → z ^ n ≠ 1)
    (k : ℕ) (a : Dart) : ¬ fits211 z (k+2) 1 k a := by
  intro fit
  have ne := h 1 (by decide)
  rw [pow_one] at ne
  have le := lower211 ne (Or.inr h) fit
  rw [pow_one] at le
  have lo : k+2 ≤ (k+2)^60 := by
    calc
      k+2 = (k+2)^1 := (pow_one _).symm
      _ ≤ _ := Nat.pow_le_pow_right (by omega) (by decide)
  omega
#print axioms infiniteWindow211

def trial211 (z : G) (q : ℕ) (a : Dart) : Test where
  active _ := z ≠ 1
  allowed s k := fits211 z q s k a
  gain s k := (q ^ 60) ^ s - k
#print axioms trial211

theorem cap211 {z : G} (h : scale211 z q) (a : Dart) : Capped (trial211 z q a) := by
  refine ⟨0,0,?_⟩
  intro s _ ne k fit
  change (q ^ 60) ^ s - k ≤ 0
  exact (Nat.sub_eq_zero_of_le (lower211 (z := z) ne h fit)).le
#print axioms cap211

theorem builds211 {z : G} (h : scale211 z q) (hq : 2 ≤ q) (a : Dart) :
    Builds (trial211 z q a) ↔ z = 1 := by
  constructor
  · intro build
    by_contra ne
    exact incompatible _ (fun N => ⟨N,le_rfl,ne⟩) (cap211 h a) build
  rintro rfl R
  refine ⟨R,?_⟩
  intro s hs
  refine ⟨1,?_,?_⟩
  · change fits211 (1 : G) q s 1 a
    refine ⟨fun _ => 0,?_⟩
    intro b c _ t
    have same : word211 (1 : G) (b t) = word211 (1 : G) (c t) := by
      funext i
      exact (one_pow _).trans (one_pow _).symm
    unfold view211
    rw [same]
  change R ≤ (q ^ 60) ^ s - 1
  have lo : 2 ≤ q ^ 60 := by
    calc
      2 ≤ q := hq
      _ = q ^ 1 := (pow_one q).symm
      _ ≤ _ := Nat.pow_le_pow_right (by omega) (by decide)
  have grow (n : ℕ) : n < 2 ^ n := by
    induction n with
    | zero => decide
    | succ n ih => rw [pow_succ]; omega
  have lt := lt_of_lt_of_le (grow s) (Nat.pow_le_pow_left lo s)
  omega
#print axioms builds211

end Groups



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

set_option maxHeartbeats 2400000





local notation "Obs" => Sample209 hc f i j



theorem lift211 (x : Obs) (m : ℕ) (ne : value209 hc f x ^ m ≠ 1) :
    ∃ z : joint199 hc f x.le x.root, z ≠ 1 ∧
      ∀ (q : ℕ) (b : Dart → Fin q) (d : Dart),
        read208 hc f x.le x.root (word211 z b d) x.extensionObj ⟨x.pointObj,x.residual⟩ =
          word211 (value209 hc f x ^ m) b d := by
  obtain ⟨z,nz,eq⟩ := recover209 hc f x m ne
  refine ⟨z,nz,?_⟩
  intro q b d
  unfold word211
  let k := observeGroup186 hc f x.le x.extensionObj x.pointObj x.root
  change k (z.val ^ (b d).val) = _
  rw [map_pow]
  exact congrArg (fun y : fiber209 hc f x => y ^ (b d).val) eq
#print axioms lift211

theorem minimal211 (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ), 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      (∀ y, edge210 hc f x y → value209 hc f y = 1) ∧
      ∀ q, scale211 (value209 hc f x ^ m) q → ∀ s a,
        fits211 (value209 hc f x ^ m) q s ((q ^ 60) ^ s) a ∧
        ∀ k, fits211 (value209 hc f x ^ m) q s k a → (q ^ 60) ^ s ≤ k := by
  obtain ⟨x,m,pos,ne,blk,lo⟩ := minimum210 hc f bad
  exact ⟨x,m,pos,ne,blk,lo,fun q h s a => ⟨upper211 _ q s a,fun _ fit => lower211 ne h fit⟩⟩
#print axioms minimal211

def savings211 : Prop :=
  ∀ (x : Obs) (m : ℕ), 0 < m → primitive209 (value209 hc f x ^ m) →
    ∃ (q : ℕ) (a : Dart), 2 ≤ q ∧ scale211 (value209 hc f x ^ m) q ∧
      Builds (trial211 (value209 hc f x ^ m) q a)
#print axioms savings211

theorem pent211 : pent188 hc f i j ↔ savings211 (i := i) (j := j) hc f := by
  constructor
  · intro ok x m _ _
    have eq : value209 hc f x ^ m = 1 := by rw [(observe209 hc f).mp ok x,one_pow]
    have h : scale211 (value209 hc f x ^ m) 2 :=
      Or.inl ⟨Nat.prime_two,by rw [eq,one_pow]⟩
    exact ⟨2,incidentDart .north .s0,le_rfl,h,(builds211 h le_rfl _).mpr eq⟩
  intro h
  apply pentCompare hc f (fun _ => True)
  · exact fun _ no => (no trivial).elim
  intro x _ m pos pr
  obtain ⟨q,a,_,sc,build⟩ := h x m pos pr
  exact ⟨trial211 _ q a,fun ne N => ⟨N,le_rfl,ne⟩,cap211 sc a,build⟩
#print axioms pent211

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all211 (d : savings211 (i := i) (j := j) hc f)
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
  exact allCross hc f h r ((pentCross hc f).mp ((pent211 hc f).mpr d)) F
#print axioms all211

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV211
