import KUOS.Architecture.DependentOriginationEtaV210
import KUOS.Architecture.DependentOriginationEtaV209Binary

/-!
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Binary powers in actual joint groups, indexed by the physical C60 darts.
The 30 cross edges see at most three products each. This observation alone
does not recover the ordered endpoints. The feedback equation is explicit.
-/
namespace KUOS.Architecture.DependentOriginationEtaV210Cross
open KUOS.Architecture.DependentOriginationEtaV210
open KUOS.Architecture.DependentOriginationEtaV209Binary
open Kuu.F112.Physical
set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 2400000
set_option maxRecDepth 8192

section Product
variable {G : Type*} [Group G]

def dartWord (z : G) (b : Dart → Bool) : Dart → G := fun d => letter z (b d)
#print axioms dartWord

def products (v : Dart → G) (e : Edge) : G :=
  v (edgeEndpoints e).1 * v (edgeEndpoints e).2
#print axioms products

def pairs (v : Dart → G) (e : OrigEdge) : G := products v (.cross e)
#print axioms pairs

def digits (b : Dart → Bool) (e : OrigEdge) : Fin 3 :=
  match b (.first e), b (.second e) with
  | false,false => 0
  | true,true => 2
  | _,_ => 1
#print axioms digits

def CrossReads (z : G) : Prop :=
  ∃ dec : (OrigEdge → G) → Dart → G, ∀ b, dec (pairs (dartWord z b)) = dartWord z b
#print axioms CrossReads

def CrossFeedback (z : G) : Prop :=
  ∃ (a b c : (Dart → G) →* (Dart → G)) (dec : (OrigEdge → G) → Dart → G),
    (∀ v, c (a v) = 1) ∧ ∀ u, dartWord z u =
      dec (pairs (dartWord z u)) * return210 a b c (dartWord z u)
#print axioms CrossFeedback

theorem factorPairs (z : G) (b : Dart → Bool) :
    (fun e => z ^ (digits b e).val) = pairs (dartWord z b) := by
  funext e
  change z ^ (digits b e).val = letter z (b (.first e)) * letter z (b (.second e))
  unfold digits
  cases b (.first e) <;> cases b (.second e)
  · change z ^ (0 : ℕ) = 1 * 1
    rw [pow_zero,one_mul]
  · change z ^ (1 : ℕ) = 1 * z
    rw [pow_one,one_mul]
  · change z ^ (1 : ℕ) = z * 1
    rw [pow_one,mul_one]
  · exact pow_two z
#print axioms factorPairs

theorem pairBudget : Fintype.card (OrigEdge → Fin 3) = 3 ^ 30 := by
  have h : Fintype.card OrigEdge = 30 := by decide
  simp [h]
#print axioms pairBudget

theorem pairCode (z : G) (h : CrossReads z) : Codes z 60 (3 ^ 30) := by
  classical
  obtain ⟨dec,ok⟩ := h
  rw [← vertex_card,← pairBudget]
  let D := Fintype.equivFin Dart
  let A := Fintype.equivFin (OrigEdge → Fin 3)
  refine ⟨fun b => A (digits (b ∘ D)),
    fun k i => dec (fun e => z ^ (A.symm k e).val) (D.symm i), ?_⟩
  intro b i
  change dec (fun e => z ^ (A.symm (A (digits (b ∘ D))) e).val) (D.symm i) = _
  simp only [Equiv.symm_apply_apply]
  rw [factorPairs,ok]
  simp only [dartWord,Function.comp_apply,Equiv.apply_symm_apply]
#print axioms pairCode

theorem pairNoGo (z : G) (ne : z ≠ 1) : ¬ CrossReads z := by
  intro h
  exact (by decide : (3 : ℕ)^30 < 2^60).not_ge (stateLower ne (pairCode z h))
#print axioms pairNoGo

theorem fullCode (z : G) : Codes z 60 (2 ^ 60) := by
  classical
  have h : Fintype.card (Fin 60 → Bool) = 2 ^ 60 := by simp
  rw [← h]
  let A := Fintype.equivFin (Fin 60 → Bool)
  refine ⟨A,fun k i => letter z (A.symm k i),?_⟩
  intro b i
  exact congrArg (fun w : Fin 60 → Bool => letter z (w i)) (A.symm_apply_apply b)
#print axioms fullCode

theorem eraseFeedback (z : G) (h : CrossFeedback z) : CrossReads z := by
  obtain ⟨a,b,c,dec,dis,rule⟩ := h
  let r := return210 a b c
  refine ⟨fun t => dec t * r (dec t),?_⟩
  intro u
  let v := dartWord z u
  let p := dec (pairs v)
  have eq : v = p * r v := rule u
  have nil : r (r v) = 1 := nil210 a b c dis v
  have step : r v = r p := by
    calc
      r v = r (p * r v) := congrArg r eq
      _ = r p := by rw [map_mul,nil,mul_one]
  change p * r p = v
  exact (congrArg (fun y => p * y) step.symm).trans eq.symm
#print axioms eraseFeedback

theorem feedbackUnit (z : G) : CrossFeedback z ↔ z = 1 := by
  constructor
  · intro h
    by_contra ne
    exact pairNoGo z ne (eraseFeedback z h)
  rintro rfl
  refine ⟨1,1,1,fun _ => 1,fun _ => rfl,?_⟩
  intro u
  have eq : dartWord (1 : G) u = 1 := by
    funext d
    simp [dartWord,letter]
  rw [eq,map_one,one_mul]
#print axioms feedbackUnit

/-- Even all ninety edge products miss the uniform involution. -/
theorem allEdgeLoss (z : G) (ne : z ≠ 1) (sq : z ^ 2 = 1) :
    products (dartWord z (fun _ => true)) = products (dartWord z (fun _ => false)) ∧
    dartWord z (fun _ => true) ≠ dartWord z (fun _ => false) := by
  constructor
  · funext e
    change z * z = 1 * 1
    rw [← pow_two,sq,one_mul]
  intro eq
  exact ne (congrFun eq (.first (.northSpoke 0)))
#print axioms allEdgeLoss
end Product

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
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000





local notation "Obs" => Sample209 hc f i j


theorem realized (x : Obs) (m : ℕ) (ne : value209 hc f x ^ m ≠ 1) :
    ∃ z : joint199 hc f x.le x.root, z ≠ 1 ∧
      ∀ b : Dart → Bool, ∀ d : Dart,
        read208 hc f x.le x.root (dartWord z b d) x.extensionObj ⟨x.pointObj,x.residual⟩ =
          dartWord (value209 hc f x ^ m) b d := by
  obtain ⟨z,nz,hz⟩ := recover209 hc f x m ne
  refine ⟨z,nz,?_⟩
  intro b d
  unfold dartWord letter
  cases b d
  · change read208 hc f x.le x.root 1 x.extensionObj ⟨x.pointObj,x.residual⟩ = 1
    rw [map_one]
    rfl
  exact hz
#print axioms realized

theorem minimalLoss (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ), 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      (∀ y, edge210 hc f x y → value209 hc f y = 1) ∧
      (∃ z : joint199 hc f x.le x.root, z ≠ 1 ∧
        ∀ b : Dart → Bool, ∀ d : Dart,
          read208 hc f x.le x.root (dartWord z b d) x.extensionObj ⟨x.pointObj,x.residual⟩ =
            dartWord (value209 hc f x ^ m) b d) ∧
      Codes (value209 hc f x ^ m) 60 (2 ^ 60) ∧
      (∀ k, Codes (value209 hc f x ^ m) 60 k → 2 ^ 60 ≤ k) ∧
      ¬ CrossReads (value209 hc f x ^ m) ∧ ¬ CrossFeedback (value209 hc f x ^ m) := by
  obtain ⟨x,m,pos,ne,blk,lo⟩ := minimum210 hc f bad
  exact ⟨x,m,pos,ne,blk,lo,realized hc f x m ne,fullCode _,fun _ => stateLower ne,
    pairNoGo _ ne,fun h => ne ((feedbackUnit _).mp h)⟩
#print axioms minimalLoss

def LocalReturn : Prop :=
  ∀ x : Obs, (∀ y, edge210 hc f x y → value209 hc f y = 1) →
    ∀ m : ℕ, 0 < m → blocked210 hc f x (value209 hc f x ^ m) →
      CrossFeedback (value209 hc f x ^ m)
#print axioms LocalReturn

theorem pentCross : pent188 hc f i j ↔ LocalReturn (i := i) (j := j) hc f := by
  constructor
  · intro h x _ m _ _
    exact (feedbackUnit _).mpr (by rw [(observe209 hc f).mp h x,one_pow])
  intro h
  by_contra bad
  obtain ⟨x,m,pos,_,blk,lo,_,_,_,_,no⟩ := minimalLoss hc f bad
  exact no (h x lo m pos blk)
#print axioms pentCross

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allCross (d : LocalReturn (i := i) (j := j) hc f)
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
  exact all210 hc f h r ((pent210 hc f).mp ((pentCross hc f).mpr d)) F
#print axioms allCross
end Compare
end
end KUOS.Architecture.DependentOriginationEtaV210Cross
