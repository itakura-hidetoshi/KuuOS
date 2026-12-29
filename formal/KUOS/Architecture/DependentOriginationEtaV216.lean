import KUOS.Architecture.DependentOriginationEtaV215
import Mathlib.GroupTheory.FiniteAbelian.Basic
/-! Finitely generated observation images and wordwise detection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV216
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






theorem brackets216 (n : ℕ) : ∀ a b : ℕ, b - a ≤ n → Finite (Br a b) := by
  induction n with
  | zero =>
    intro a b bound
    haveI : IsEmpty (Br a b) := ⟨fun v => by have := span158 v; omega⟩
    infer_instance
  | succ n ih =>
    intro a b bound
    let D := {k : Fin (b+1) // a < k.val ∧ k.val < b}
    letI leftF : ∀ k : D, Finite (Br a k.val.val) :=
      fun k => ih _ _ (by have := k.property; omega)
    letI rightF : ∀ k : D, Finite (Br k.val.val b) :=
      fun k => ih _ _ (by have := k.property; omega)
    let T := { _u : Unit // b = a + 1 }
    let make : T ⊕ (Σ k : D, Br a k.val.val × Br k.val.val b) → Br a b
      | .inl e => Eq.mp (congrArg (Br a) e.property.symm) (Bracket.tip a)
      | .inr ⟨_,p,q⟩ => .fork p q
    apply Finite.of_surjective make
    intro v
    cases v with
    | tip => exact ⟨.inl ⟨(),rfl⟩,rfl⟩
    | fork p q =>
      have hk := span158 q
      exact ⟨.inr ⟨⟨⟨_,Nat.lt_succ_of_lt hk⟩,span158 p,hk⟩,p,q⟩,rfl⟩
#print axioms brackets216

theorem finiteSeeds216 (x : Obs) : (seeds199 hc f x.le x.root).Finite := by
  letI allBr : ∀ a b : ℕ, Finite (Br a b) := fun a b => brackets216 (b-a) a b le_rfl
  let D := Fin (x.t+1)
  let words := Σ a : D, Σ b : D, Σ c : D, Br x.s a.val × Br a.val b.val × Br b.val c.val × Br c.val x.t
  let word : words → CategoryTheory.Aut (path159 hc f x.root x.le)
    | ⟨_,_,_,p,q,v,w⟩ => based199 hc f x.le x.root p q v w
  apply (Set.finite_range word).subset
  rintro _ ⟨a,b,c,p,q,v,w,rfl⟩
  have h₁ := span158 q
  have h₂ := span158 v
  have h₃ := span158 w
  exact ⟨⟨⟨a,by omega⟩,⟨b,by omega⟩,⟨c,by omega⟩,p,q,v,w⟩,rfl⟩
#print axioms finiteSeeds216

theorem fg216 (x : Obs) : Group.FG (joint199 hc f x.le x.root) := by
  letI : Finite (seeds199 hc f x.le x.root) := (finiteSeeds216 hc f x).to_subtype
  exact Group.closure_finite_fg (seeds199 hc f x.le x.root)
#print axioms fg216

theorem rangeFinite216 {A B : Type*} [Group A] [Group B] [Group.FG A]
    (k : A →* B) (ab : ∀ a b : A, a * b = b * a)
    (tor : ∀ z : A, IsOfFinOrder (k z)) : Finite k.range := by
  letI comm : CommGroup k.range :=
    { (inferInstance : Group k.range) with
      mul_comm := by
        intro a b
        obtain ⟨u,rfl⟩ := k.rangeRestrict_surjective a
        obtain ⟨v,rfl⟩ := k.rangeRestrict_surjective b
        rw [← map_mul,← map_mul,ab u v] }
  letI : Group.FG k.range := Group.fg_range k
  apply CommGroup.finite_of_fg_torsion k.range
  intro y
  obtain ⟨z,rfl⟩ := k.rangeRestrict_surjective y
  obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp (tor z)
  exact isOfFinOrder_iff_pow_eq_one.mpr ⟨n,pos,Subtype.ext e⟩
#print axioms rangeFinite216

theorem torsion216 {A B : Type*} [Group A] [Group B] (k : A →* B)
    (ab : ∀ a b : A, Commute a b) (S : Set A) (h : ∀ z ∈ S, IsOfFinOrder (k z)) :
    ∀ z ∈ Subgroup.closure S, IsOfFinOrder (k z) := by
  let H : Subgroup A :=
    { carrier := {z | IsOfFinOrder (k z)}
      one_mem' := by
        change IsOfFinOrder (k 1)
        rw [map_one]
        exact isOfFinOrder_iff_pow_eq_one.mpr ⟨1,Nat.one_pos,pow_one _⟩
      mul_mem' := by
        intro a b ha hb
        change IsOfFinOrder (k (a*b))
        rw [map_mul]
        exact ((ab a b).map k).isOfFinOrder_mul ha hb
      inv_mem' := by
        intro a ha
        change IsOfFinOrder (k a) at ha
        change IsOfFinOrder (k a⁻¹)
        rw [map_inv]
        exact ha.inv }
  have sub : Subgroup.closure S ≤ H := by
    rw [Subgroup.closure_le]
    exact fun {_} hz => h _ hz
  exact fun _ hz => sub hz
#print axioms torsion216

theorem finiteIff216 (x : Obs) (a : points212 hc f x) :
    Finite (reader215 hc f x a).range ↔
      ∀ z ∈ seeds199 hc f x.le x.root,
        IsOfFinOrder (observeGroup186 hc f x.le x.extensionObj a.val x.root z) := by
  let k := reader215 hc f x a
  constructor
  · intro fin z hz
    letI : Finite k.range := fin
    let w : joint199 hc f x.le x.root := ⟨z,Subgroup.subset_closure hz⟩
    obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp
      (isOfFinOrder_of_finite (k.rangeRestrict w))
    exact isOfFinOrder_iff_pow_eq_one.mpr ⟨n,pos,congrArg (fun y : k.range => y.val) e⟩
  intro h
  letI := fg216 hc f x
  apply rangeFinite216 k
  · intro b c
    exact Subtype.ext (commute180 (path180 hc f x.le x.root) c.val b.val)
  intro z
  exact torsion216 (observeGroup186 hc f x.le x.extensionObj a.val x.root)
    (fun b c => commute180 (path180 hc f x.le x.root) c b) _ h z.val z.property
#print axioms finiteIff216

theorem bounded216 (x : Obs) (a : points212 hc f x) :
    Finite (reader215 hc f x a).range ↔
      ∃ n : ℕ, 0 < n ∧ ∀ z : joint199 hc f x.le x.root, z ^ n ∈ kernel212 hc f x a := by
  let k := reader215 hc f x a
  constructor
  · intro fin
    letI : Finite k.range := fin
    refine ⟨Nat.card k.range,Nat.card_pos,?_⟩
    intro z
    change k (z ^ Nat.card k.range) = 1
    rw [map_pow]
    exact congrArg (fun y : k.range => y.val)
      (show (k.rangeRestrict z) ^ Nat.card k.range = 1 from pow_card_eq_one')
  rintro ⟨n,pos,b⟩
  apply (finiteIff216 hc f x a).mpr
  intro z hz
  let w : joint199 hc f x.le x.root := ⟨z,Subgroup.subset_closure hz⟩
  have e : k (w ^ n) = 1 := b w
  rw [map_pow] at e
  exact isOfFinOrder_iff_pow_eq_one.mpr ⟨n,pos,e⟩
#print axioms bounded216

theorem infinite216 (x : Obs) (a : points212 hc f x)
    (no : ¬ Finite (reader215 hc f x a).range) :
    (∃ z ∈ seeds199 hc f x.le x.root,
      ∀ n : ℕ, 0 < n → observeGroup186 hc f x.le x.extensionObj a.val x.root z ^ n ≠ 1) ∧
    (∀ n : ℕ, 0 < n → ∃ z : joint199 hc f x.le x.root, z ^ n ∉ kernel212 hc f x a) := by
  constructor
  · by_contra none
    apply no
    apply (finiteIff216 hc f x a).mpr
    intro z hz
    by_contra bad
    exact none ⟨z,hz,fun n pos e => bad (isOfFinOrder_iff_pow_eq_one.mpr ⟨n,pos,e⟩)⟩
  intro n pos
  by_contra none
  apply no
  apply (bounded216 hc f x a).mpr
  refine ⟨n,pos,?_⟩
  intro z
  by_contra bad
  exact none ⟨z,bad⟩
#print axioms infinite216

def seed216 (x : Obs) : joint199 hc f x.le x.root :=
  ⟨x.seed,Subgroup.subset_closure x.actual⟩
#print axioms seed216

def local216 (x : Obs) (n : ℕ) : Set (points212 hc f x) :=
  {a | seed216 hc f x ^ n ∈ kernel212 hc f x a}
#print axioms local216

theorem localSound216 (x : Obs) (n : ℕ)
    (d : detects214 hc f x (local216 hc f x n)) :
    value209 hc f x ^ n = 1 := by
  have e := d (seed216 hc f x ^ n) (fun _ h => h)
  change observeGroup186 hc f x.le x.extensionObj x.pointObj x.root (x.seed ^ n) = 1 at e
  rw [map_pow] at e
  exact e
#print axioms localSound216

theorem singleWord216 (x : Obs) (a : points212 hc f x)
    (route : reach213 hc f x a (base212 hc f x))
    (finiteWord : IsOfFinOrder (reader215 hc f x a (seed216 hc f x))) :
    ∃ n, 0 < n ∧ value209 hc f x ^ n = 1 := by
  obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp finiteWord
  refine ⟨n,pos,localSound216 hc f x n ?_⟩
  intro z hz
  apply include213 hc f x route
  apply hz a
  change reader215 hc f x a (seed216 hc f x ^ n) = 1
  rw [map_pow,e]
#print axioms singleWord216

theorem triple216 (x : Obs) (a b c : points212 hc f x)
    (d : kernel212 hc f x a ⊓ kernel212 hc f x b ⊓ kernel212 hc f x c ≤
      kernel212 hc f x (base212 hc f x)) :
    detects214 hc f x {a,b,c} := by
  intro z h
  exact d ⟨⟨h a (by simp),h b (by simp)⟩,h c (by simp)⟩
#print axioms triple216

theorem family216 (x : Obs) (S : Set (points212 hc f x)) (d : detects214 hc f x S)
    (n : ℕ) (h : ∀ a ∈ S, orderOf (reader215 hc f x a (seed216 hc f x)) ∣ n) :
    value209 hc f x ^ n = 1 := by
  apply localSound216
  intro z hz
  apply d
  intro a ha
  apply hz a
  change reader215 hc f x a (seed216 hc f x ^ n) = 1
  rw [map_pow]
  exact orderOf_dvd_iff_pow_eq_one.mp (h a ha)
#print axioms family216

theorem blind216 (x : Obs) (n : ℕ) (ne : value209 hc f x ^ n ≠ 1) :
    ∃ z : joint199 hc f x.le x.root,
      (∀ a ∈ local216 hc f x n, z ∈ kernel212 hc f x a) ∧
      z ∉ kernel212 hc f x (base212 hc f x) ∧
      ¬ Recheck (reader215 hc f x (base212 hc f x) z) := by
  let z := seed216 hc f x ^ n
  have nz : reader215 hc f x (base212 hc f x) z ≠ 1 := by
    intro h
    change observeGroup186 hc f x.le x.extensionObj x.pointObj x.root (x.seed ^ n) = 1 at h
    rw [map_pow] at h
    exact ne h
  exact ⟨z,fun _ e => e,nz,fun r => nz (recheckUnit r)⟩
#print axioms blind216

theorem refine216 (x : Obs) (S : Set (points212 hc f x)) (d : detects214 hc f x S)
    (T : Set (points212 hc f x))
    (follow : ∀ a ∈ S, ∃ b ∈ T, reach213 hc f x b a) : detects214 hc f x T := by
  intro z hz
  apply d
  intro a ha
  obtain ⟨b,hb,route⟩ := follow a ha
  exact include213 hc f x route (hz b hb)
#print axioms refine216

def tests216 (x : Obs) (n : ℕ) : Prop :=
  imageTest215 hc f x n ∨ ∃ S : Set (points212 hc f x),
    S.Nonempty ∧ detects214 hc f x S ∧
    ∀ a ∈ S, orderOf (reader215 hc f x a (seed216 hc f x)) ∣ n
#print axioms tests216

theorem sound216 (x : Obs) {n : ℕ} (h : tests216 hc f x n) :
    value209 hc f x ^ n = 1 := by
  rcases h with h|⟨S,_,d,b⟩
  · exact imageSound215 hc f x h
  exact family216 hc f x S d n b
#print axioms sound216

def pass216 : Prop :=
  ∀ x : Obs, scan hc f x = x →
    ∀ p : ℕ, Nat.Prime p → ∃ n, tests216 hc f x n ∧ ¬ p ∣ n
#print axioms pass216

theorem pent216 (pass : pass216 (i := i) (j := j) hc f) : pent188 hc f i j := by
  by_contra bad
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  have d : orderOf (value209 hc f x) ∣ 1 :=
    divides214 ((common214 _).mpr (pass x fix))
      (fun _ h => orderOf_dvd_of_pow_eq_one (sound216 hc f x h))
  have e := orderOf_dvd_iff_pow_eq_one.mp d
  rw [pow_one] at e
  exact ne e
#print axioms pent216

theorem forward216 {A B : Type*} [Group A] [Group B] (S : Set A)
    (k : Subgroup.closure S →* B) (t : B ≃* B)
    (pieces : ∀ (a : A) (ha : a ∈ S), ∃ b c : Subgroup.closure S,
      k b = t (k ⟨a,Subgroup.subset_closure ha⟩) ^ 2 ∧
      k c = t (k ⟨a,Subgroup.subset_closure ha⟩) ^ 3) :
    ∀ z, ∃ w, k w = t (k z) := by
  let H := k.range.comap (t.toMonoidHom.comp k)
  have sub : Subgroup.closure S ≤ H.map (Subgroup.closure S).subtype := by
    rw [Subgroup.closure_le]
    intro a ha
    obtain ⟨b,c,hb,hc'⟩ := pieces a ha
    exact ⟨⟨a,Subgroup.subset_closure ha⟩,⟨_,glue208 k hb hc'⟩,rfl⟩
  intro z
  obtain ⟨w,hw,e⟩ := sub z.property
  have eq : w = z := Subtype.ext e
  subst w
  exact hw
#print axioms forward216

theorem physical216 {B Y : Type*} (j₀ : B → Dart → Slot → Y)
    (inj : Function.Injective j₀) (t : B → B)
    (turn : (∀ y d s, j₀ (t y) d s = j₀ y (pole214 d) s) ∨
      (∀ y d s, j₀ (t y) d s = j₀ y d (turn214 s))) :
    ∀ y, t (t y) = y ∨ t (t (t (t (t y)))) = y := by
  intro y
  rcases turn with h|h
  · left
    apply inj
    funext d s
    have e : pole214 (pole214 d) = d := dartTwice d
    rw [h,h,e]
  right
  apply inj
  funext d s
  have e : ∀ a : Slot, turn214 (turn214 (turn214 (turn214 (turn214 a)))) = a := by decide
  rw [h,h,h,h,h,e]
#print axioms physical216

theorem symmetry216 (x : Obs)
    (t : Values208 hc f x.le x.root ≃* Values208 hc f x.le x.root)
    {Y : Type*} (view : Values208 hc f x.le x.root → Dart → Slot → Y → Prop)
    (inj : Function.Injective view)
    (turn : (∀ y d s, view (t y) d s = view y (pole214 d) s) ∨
      (∀ y d s, view (t y) d s = view y d (turn214 s)))
    (pieces : ∀ (a : CategoryTheory.Aut (path159 hc f x.root x.le))
      (ha : a ∈ seeds199 hc f x.le x.root), ∃ b c : joint199 hc f x.le x.root,
      read208 hc f x.le x.root b =
        t (read208 hc f x.le x.root ⟨a,Subgroup.subset_closure ha⟩) ^ 2 ∧
      read208 hc f x.le x.root c =
        t (read208 hc f x.le x.root ⟨a,Subgroup.subset_closure ha⟩) ^ 3) :
    ∃! p : joint199 hc f x.le x.root ≃* joint199 hc f x.le x.root,
      ∀ z, read208 hc f x.le x.root (p z) = t (read208 hc f x.le x.root z) := by
  exact cyclic215 hc f x t
    (forward216 (seeds199 hc f x.le x.root) (read208 hc f x.le x.root) t pieces)
    (physical216 view inj t turn)
#print axioms symmetry216

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all216 (d : pass216 (i := i) (j := j) hc f)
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
  exact all213 hc f h r ((pent213 hc f).mp (pent216 hc f d)) F
#print axioms all216

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV216
