import KUOS.Architecture.DependentOriginationEtaPrimeTransfer
/-! Fixed and moving C60 residuals. A minimum external family for the
finitely detectable part of the character space, without a pattern budget.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeResidual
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






section Lift
variable {A : Type*} [Group A]

/-- A group-valued family before choosing any character. -/
def liftT (v : Vertex) (s : Slot) (g : A) (d : Dart) : A :=
  if d = incidentDart v (turn214 s) then g else 1
#print axioms liftT

theorem naturalT {H : Type*} [Group H] (k : A →* H)
    (v : Vertex) (s : Slot) (g : A) (d : Dart) :
    k (liftT v s g d) = liftT v s (k g) d := by
  unfold liftT
  split <;> simp
#print axioms naturalT

theorem realizeT {p : ℕ} (c : A → ZMod p) (add : ∀ a b, c (a*b) = c a + c b)
    (v : Vertex) (s : Slot) (g : A) :
    c ∘ liftT v s g = markT v s (c g) := by
  have unit := powerT c add g 0
  rw [pow_zero,Nat.cast_zero,zero_mul] at unit
  funext d
  simp only [Function.comp_apply,liftT,markT]
  split
  · rfl
  exact unit
#print axioms realizeT

theorem intrinsicT {p : ℕ} (c : A → ZMod p) (add : ∀ a b, c (a*b) = c a + c b)
    (v : Vertex) (s : Slot) (g : A) :
    slopeP (c ∘ liftT v s g) v s = c g ∧
    (hexP (c ∘ liftT v s g) v ↔ c g = 0) := by
  rw [realizeT c add]
  exact ⟨recoverT v s _,cancelT v s _⟩
#print axioms intrinsicT
end Lift

theorem invariantR {B : Type*} [AddCommGroup B] (u : Dart → B) (v : Vertex)
    (inv : ∀ a, contrastP u (incidentDart v (turn214 a)) =
      contrastP u (incidentDart v a)) (s : Slot) : slopeP u v s = 0 := by
  unfold slopeP
  rw [inv,sub_self]
#print axioms invariantR

section Cycle
variable {B : Type*} [AddCommGroup B]

def residualR (u : Dart → B) (v : Vertex) (s : Slot) : B :=
  slopeP u v s + slopeP u v (turn214 s)
#print axioms residualR

theorem fifthR (s : Slot) :
    turn214 (turn214 (turn214 (turn214 (turn214 s)))) = s := by
  revert s
  decide
#print axioms fifthR

theorem reconstructR (u : Dart → B) (v : Vertex) (s : Slot) :
    slopeP u v s = -(residualR u v (turn214 s) +
      residualR u v (turn214 (turn214 (turn214 s)))) :=
  twoCornersP u v s
#print axioms reconstructR

theorem fixedR (v : Vertex) (s : Slot) (b : B) :
    let r := residualR (markT v s b) v
    r s = 0 ∧ r (turn214 s) = -b ∧ r (turn214 (turn214 s)) = 0 ∧
    r (turn214 (turn214 (turn214 s))) = 0 ∧
    r (turn214 (turn214 (turn214 (turn214 s)))) = b := by
  have last : ∀ w : Vertex, ∀ a : Slot,
      let d := incidentDart w (turn214 a)
      let t := incidentDart w (turn214 (turn214 (turn214 (turn214 a))))
      t ≠ d ∧ pole214 t ≠ d := by decide
  obtain ⟨a,pa,pd,e,pe,f,pf⟩ := flagT v s
  obtain ⟨t,pt⟩ := last v s
  refine ⟨(firstT v s b).2.2,(nextT v s b).2.2,?_⟩
  simp [residualR,slopeP,contrastP,markT,fifthR,a,pa,pd,e,pe,f,pf,t,pt]
#print axioms fixedR

theorem movingR (v : Vertex) (s : Slot) (b : B) :
    (∀ t, residualR (markT v t b) v (turn214 t) = -b) ∧
    markT v (turn214 (turn214 (turn214 (turn214 (turn214 s))))) b = markT v s b := by
  exact ⟨fun t => (nextT v t b).2.2,by rw [fifthR]⟩
#print axioms movingR

theorem zeroSumR (u : Dart → B) (v : Vertex) (s : Slot) :
    let r := residualR u v
    r s + (r (turn214 s) + r (turn214 (turn214 s))) +
      (r (turn214 (turn214 (turn214 s))) +
        r (turn214 (turn214 (turn214 (turn214 s))))) = 0 := by
  dsimp only
  calc
    _ = (slopeP u v s + slopeP u v (turn214 s) +
          slopeP u v (turn214 (turn214 s)) +
          slopeP u v (turn214 (turn214 (turn214 s))) +
          slopeP u v (turn214 (turn214 (turn214 (turn214 s))))) +
        (slopeP u v s + slopeP u v (turn214 s) +
          slopeP u v (turn214 (turn214 s)) +
          slopeP u v (turn214 (turn214 (turn214 s))) +
          slopeP u v (turn214 (turn214 (turn214 (turn214 s))))) := by
      unfold residualR
      rw [fifthR]
      abel
    _ = 0 := by rw [cycleP,add_zero]
#print axioms zeroSumR

theorem alternateR (u : Dart → B) (v : Vertex)
    (h : ∀ s, residualR u v s + residualR u v (turn214 s) = 0) (s : Slot) :
    residualR u v s = 0 ∧ slopeP u v s = 0 := by
  have kill : ∀ a, residualR u v a = 0 := by
    intro a
    have e := zeroSumR u v a
    dsimp only at e
    rw [h (turn214 a), h (turn214 (turn214 (turn214 a))), add_zero,add_zero] at e
    exact e
  exact ⟨kill s,by rw [reconstructR,kill,kill,add_zero,neg_zero]⟩
#print axioms alternateR
end Cycle


section Bank
variable {A I : Type*} [Group A]

def charsR (A : Type*) [Group A] (p : ℕ) :=
  {c : A → ZMod p // ∀ a b, c (a*b) = c a + c b}
#print axioms charsR

theorem finiteCharsR (S : Set A) (fin : S.Finite) (p : ℕ) (hp : Nat.Prime p) :
    Finite (charsR (Subgroup.closure S) p) := by
  letI : Fact p.Prime := ⟨hp⟩
  letI : Finite S := fin.to_subtype
  let read : charsR (Subgroup.closure S) p → (S → ZMod p) :=
    fun c a => c.val ⟨a.val,Subgroup.subset_closure a.property⟩
  apply Finite.of_injective read
  intro c d eq
  apply Subtype.ext
  funext z
  apply sub_eq_zero.mp
  refine seedTestP S (fun a => c.val a - d.val a) ?_ ?_ z
  · intro a b
    change c.val (a*b) - d.val (a*b) = (c.val a - d.val a) + (c.val b - d.val b)
    rw [c.property,d.property]
    abel
  intro a ha
  exact sub_eq_zero.mpr (congrFun eq ⟨a,ha⟩)
#print axioms finiteCharsR

variable (L : I → Subgroup A) (p : ℕ)

def seenR (c : charsR A p) : Prop :=
  ∃ S : Finset I, ∀ z : A, (∀ a ∈ S, z ∈ L a) → c.val z = 0
#print axioms seenR

def bankR : Subgroup A where
  carrier := {z | ∀ c : charsR A p, seenR L p c → c.val z = 0}
  one_mem' := by
    intro c _
    have e := powerT c.val c.property 1 0
    rw [pow_zero,Nat.cast_zero,zero_mul] at e
    exact e
  mul_mem' := by
    intro a b ha hb c h
    rw [c.property,ha c h,hb c h,add_zero]
  inv_mem' := by
    intro a ha c h
    have e := c.property a a⁻¹
    have unit := powerT c.val c.property a 0
    rw [pow_zero,Nat.cast_zero,zero_mul] at unit
    rw [mul_inv_cancel,unit,ha c h,zero_add] at e
    exact e.symm
#print axioms bankR

theorem minimumR (fin : Finite (charsR A p)) :
    ∃ S : Finset I, minimum217 L (bankR L p) S := by
  classical
  let D := {c : charsR A p // seenR L p c}
  letI : Finite (charsR A p) := fin
  letI : Fintype D := Fintype.ofFinite D
  have ex : ∀ c : D, ∃ S : Finset I, ∀ z : A, (∀ a ∈ S, z ∈ L a) → c.val.val z = 0 :=
    fun c => c.property
  choose pick works using ex
  let S := Finset.univ.biUnion pick
  have ok : covers217 L (bankR L p) S := by
    intro z hz c hc
    apply works ⟨c,hc⟩ z
    intro a ha
    exact hz a (Finset.mem_biUnion.mpr ⟨⟨c,hc⟩,Finset.mem_univ _,ha⟩)
  have good : ∃ n : ℕ, ∃ t : Finset I, covers217 L (bankR L p) t ∧ t.card = n :=
    ⟨_,S,ok,rfl⟩
  obtain ⟨t,ht,eq⟩ := Nat.find_spec good
  exact ⟨t,ht,fun u hu => eq.le.trans (Nat.find_min' good ⟨u,hu,rfl⟩)⟩
#print axioms minimumR

theorem sameR {S : Finset I} (d : minimum217 L (bankR L p) S) (c : charsR A p) :
    seenR L p c ↔ ∀ z : A, (∀ a ∈ S, z ∈ L a) → c.val z = 0 :=
  ⟨fun h z hz => d.1 z hz c h,fun h => ⟨S,h⟩⟩
#print axioms sameR

theorem essentialR {S : Finset I} (d : minimum217 L (bankR L p) S) (a : I) (ha : a ∈ S) :
    ∃ (z : A) (c : charsR A p), seenR L p c ∧ c.val z ≠ 0 ∧ z ∉ L a ∧
      ∀ b ∈ S, b ≠ a → z ∈ L b := by
  obtain ⟨z,ne,nz,rest⟩ := private217 L (bankR L p) d a ha
  change ¬ ∀ c : charsR A p, seenR L p c → c.val z = 0 at ne
  obtain ⟨c,h⟩ := not_forall.mp ne
  have hit : seenR L p c := by
    by_contra miss
    exact h (fun e => (miss e).elim)
  exact ⟨z,c,hit,fun e => h (fun _ => e),nz,rest⟩
#print axioms essentialR
end Bank

theorem normR (p n : ℕ) (hp : Nat.Prime p) (avoid : ¬ p ∣ n) :
    ∃ m : ℕ, n ∣ m ∧ (m : ZMod p) = 1 := by
  letI : Fact p.Prime := ⟨hp⟩
  have ne : (n : ZMod p) ≠ 0 := fun e => avoid ((ZMod.natCast_eq_zero_iff n p).mp e)
  refine ⟨n * ((n : ZMod p)⁻¹).val,dvd_mul_right _ _,?_⟩
  rw [Nat.cast_mul,ZMod.natCast_zmod_val,mul_inv_cancel₀ ne]
#print axioms normR

theorem familyR (x : Obs) (p : ℕ) (hp : Nat.Prime p) (z : joint199 hc f x.le x.root) :
    ∃ S : Finset (externalT hc f x p z),
      minimum217 (probeT hc f x p z) (bankR (probeT hc f x p z) p) S :=
  minimumR (probeT hc f x p z) p (finiteCharsR (seeds199 hc f x.le x.root) (finiteSeeds216 hc f x) p hp)
#print axioms familyR

theorem preserveR (x : Obs) (p : ℕ) (hp : Nat.Prime p) (z : joint199 hc f x.le x.root)
    (S : Finset (externalT hc f x p z)) :
    ∃ m : ℕ, 0 < m ∧ (m : ZMod p) = 1 ∧ (∀ a ∈ S, z^m ∈ probeT hc f x p z a) ∧
      ∀ c : charsR (joint199 hc f x.le x.root) p, c.val (z^m) = c.val z := by
  letI : Fact p.Prime := ⟨hp⟩
  obtain ⟨n,no,kill⟩ := finiteT hc f x p hp z S
  obtain ⟨m,dv,e⟩ := normR p n hp no
  refine ⟨m,Nat.pos_of_ne_zero ?_,e,?_,?_⟩
  · intro hm
    rw [hm,Nat.cast_zero] at e
    exact zero_ne_one e
  · intro a ha
    obtain ⟨k,hk⟩ := dv
    rw [hk,pow_mul]
    exact (probeT hc f x p z a).pow_mem (kill a ha) k
  intro c
  rw [powerT c.val c.property,e,one_mul]
#print axioms preserveR

theorem bankMemberR (x : Obs) (p : ℕ) (hp : Nat.Prime p) (z : joint199 hc f x.le x.root) :
    z ∈ bankR (probeT hc f x p z) p := by
  intro c h
  obtain ⟨S,det⟩ := h
  obtain ⟨m,_,_,kill,eq⟩ := preserveR hc f x p hp z S
  exact (eq c).symm.trans (det _ kill)
#print axioms bankMemberR

theorem hiddenR (bad : ¬ pent188 hc f i j) :
    ∃ x : Obs, scan hc f x = x ∧
      ∃ p : ℕ, p.Prime ∧ ∃ c : charsR (joint199 hc f x.le x.root) p,
        ∃ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
          (m : g ∈ seeds199 hc f x.le x.root),
          let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
          c.val z ≠ 0 ∧ ¬ seenR (probeT hc f x p z) p c ∧
          ∀ v s, residualR (c.val ∘ liftT v s z) v (turn214 s) = -c.val z ∧
            ¬ hexP (c.val ∘ liftT v s z) v := by
  obtain ⟨x,fix,p,hp,c,add,g,m,nz⟩ := witnessP hc f bad
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
  refine ⟨x,fix,p,hp,⟨c,add⟩,g,m,nz,?_,?_⟩
  · exact fun h => nz (bankMemberR hc f x p hp z ⟨c,add⟩ h)
  intro v s
  change residualR (c ∘ liftT v s z) v (turn214 s) = -c z ∧ ¬ hexP (c ∘ liftT v s z) v
  rw [realizeT c add]
  exact ⟨(nextT v s _).2.2,fun h => nz ((cancelT v s _).mp h)⟩
#print axioms hiddenR

def propagationR : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    ∀ c : charsR (joint199 hc f x.le x.root) p,
    ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ seeds199 hc f x.le x.root),
      let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
      ∃ (v : Vertex) (s : Slot), ∀ a : Slot,
        residualR (c.val ∘ liftT v s z) v a +
          residualR (c.val ∘ liftT v s z) v (turn214 a) = 0
#print axioms propagationR

theorem exactR : propagationR (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  constructor
  · intro h
    by_contra bad
    obtain ⟨x,fix,p,hp,c,g,m,nz,_⟩ := hiddenR hc f bad
    obtain ⟨v,s,alt⟩ := h x fix p hp c g m
    let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
    exact nz ((intrinsicT c.val c.property v s z).1.symm.trans
      (alternateR _ v alt s).2)
  intro h x fix p hp c g m
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
  have e : c.val z = 0 := (pentP hc f).mp h x fix p hp c.val c.property z
  refine ⟨.north,.s0,?_⟩
  intro a
  rw [realizeT c.val c.property,e]
  simp [residualR,slopeP,contrastP,markT]
#print axioms exactR

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allR (d : propagationR (i := i) (j := j) hc f)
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
  exact all213 hc f h r ((pent213 hc f).mp ((exactR hc f).mp d)) F
#print axioms allR

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeResidual
