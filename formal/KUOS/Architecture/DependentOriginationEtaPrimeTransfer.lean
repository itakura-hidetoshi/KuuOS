import KUOS.Architecture.DependentOriginationEtaV216Prime
import KUOS.Architecture.DependentOriginationEtaV217
/-! Local flag-indexed transfer of prime characters.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No distinguished flag, object identification or new relation is imposed.
Closed hexagonal circulation does not imply the two-step cancellation. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeTransfer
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






section Transfer
variable {B : Type*} [AddCommGroup B]

def markT (v : Vertex) (s : Slot) (b : B) (d : Dart) : B :=
  if d = incidentDart v (turn214 s) then b else 0
#print axioms markT

theorem flagT : ∀ v : Vertex, ∀ s : Slot,
    let d := incidentDart v (turn214 s)
    let a := incidentDart v s
    let e := incidentDart v (turn214 (turn214 s))
    let f := incidentDart v (turn214 (turn214 (turn214 s)))
    a ≠ d ∧ pole214 a ≠ d ∧ pole214 d ≠ d ∧ e ≠ d ∧ pole214 e ≠ d ∧
      f ≠ d ∧ pole214 f ≠ d := by decide
#print axioms flagT

theorem addT (v : Vertex) (s : Slot) (b c : B) (d : Dart) :
    markT v s (b+c) d = markT v s b d + markT v s c d := by
  unfold markT
  split <;> simp
#print axioms addT

theorem signalT (v : Vertex) (s : Slot) (b : B) :
    contrastP (markT v s b) (incidentDart v (turn214 s)) = b ∧
    contrastP (markT v s b) (pole214 (incidentDart v (turn214 s))) = -b ∧
    slopeP (markT v s b) v s = b ∧
    slopeP (markT v s b) v (turn214 s) = -b ∧
    slopeP (markT v s b) v (turn214 (turn214 s)) = 0 := by
  obtain ⟨a,pa,pd,e,pe,f,pf⟩ := flagT v s
  rw [reverseP]
  simp [slopeP,contrastP,markT,a,pa,pd,e,pe,f,pf]
#print axioms signalT

theorem recoverT (v : Vertex) (s : Slot) (b : B) :
    slopeP (markT v s b) v s = b :=
  (signalT v s b).2.2.1
#print axioms recoverT

theorem faithfulT (v : Vertex) (s : Slot) :
    Function.Injective (markT (B := B) v s) := by
  intro a b h
  exact (recoverT v s a).symm.trans
    ((congrArg (fun u => slopeP u v s) h).trans (recoverT v s b))
#print axioms faithfulT

theorem firstT (v : Vertex) (s : Slot) (b : B) :
    Edge.around ⟨v,s⟩ ∈ polygonBoundaryEdges (.pentagon v) ∧
    Edge.around ⟨v,s⟩ ∈ polygonBoundaryEdges (.hexagon (cornerTriangle v s)) ∧
    slopeP (markT v s b) v s + slopeP (markT v s b) v (turn214 s) = 0 := by
  refine ⟨(shared212 v s).1,(shared212 v s).2.1,?_⟩
  rw [recoverT,(signalT v s b).2.2.2.1,add_neg_cancel]
#print axioms firstT

theorem nextT (v : Vertex) (s : Slot) (b : B) :
    Edge.around ⟨v,turn214 s⟩ ∈ polygonBoundaryEdges (.pentagon v) ∧
    Edge.around ⟨v,turn214 s⟩ ∈
      polygonBoundaryEdges (.hexagon (cornerTriangle v (turn214 s))) ∧
    slopeP (markT v s b) v (turn214 s) +
      slopeP (markT v s b) v (turn214 (turn214 s)) = -b := by
  refine ⟨(shared212 v _).1,(shared212 v _).2.1,?_⟩
  rw [(signalT v s b).2.2.2.1,(signalT v s b).2.2.2.2,add_zero]
#print axioms nextT

theorem cancelT (v : Vertex) (s : Slot) (b : B) :
    hexP (markT v s b) v ↔ b = 0 := by
  constructor
  · intro h
    exact (recoverT v s b).symm.trans (eliminateP _ _ h s)
  rintro rfl a pair _ _
  simp [slopeP,contrastP,markT]
#print axioms cancelT

def circulationT (u : Dart → B) (t : Triangle) : B :=
  ((polygonCyclicDarts (.hexagon t)).map
    (fun q => contrastP u q.2 - contrastP u q.1)).sum
#print axioms circulationT

theorem closedT (u : Dart → B) (t : Triangle) : circulationT u t = 0 := by
  have six : ∃ a b c d e f : Dart,
      polygonBoundaryDarts (.hexagon t) = [a,b,c,d,e,f] := by
    cases t <;> exact ⟨_,_,_,_,_,_,rfl⟩
  obtain ⟨a,b,c,d,e,f,h⟩ := six
  unfold circulationT polygonCyclicDarts
  rw [h]
  change [contrastP u b - contrastP u a,contrastP u c - contrastP u b,
    contrastP u d - contrastP u c,contrastP u e - contrastP u d,
    contrastP u f - contrastP u e,contrastP u a - contrastP u f].sum = 0
  simp only [List.sum_cons,List.sum_nil]
  abel
#print axioms closedT

theorem noGoT (v : Vertex) (s : Slot) :
    ∃ u : Dart → ZMod 2, (∀ t : Triangle, circulationT u t = 0) ∧
      slopeP u v s + slopeP u v (turn214 s) = 0 ∧ ¬ hexP u v := by
  exact ⟨markT v s 1,closedT _,(firstT v s _).2.2,
    fun h => one_ne_zero ((cancelT v s _).mp h)⟩
#print axioms noGoT
end Transfer


theorem powerT {A : Type*} [Group A] {p : ℕ} (c : A → ZMod p)
    (add : ∀ a b, c (a*b) = c a + c b) (z : A) (n : ℕ) :
    c (z^n) = (n : ZMod p) * c z := by
  induction n with
  | zero =>
    have e := add 1 1
    rw [one_mul] at e
    rw [pow_zero,Nat.cast_zero,zero_mul]
    exact add_left_cancel (show c 1 + c 1 = c 1 + 0 by rw [add_zero]; exact e.symm)
  | succ n ih =>
    rw [pow_succ,add,ih,Nat.cast_succ,add_mul,one_mul]
#print axioms powerT

theorem surviveT {A : Type*} [Group A] {p : ℕ} (hp : Nat.Prime p)
    (c : A → ZMod p) (add : ∀ a b, c (a*b) = c a + c b)
    (z : A) (nz : c z ≠ 0) {n : ℕ} (avoid : ¬ p ∣ n) : c (z^n) ≠ 0 := by
  letI : Fact p.Prime := ⟨hp⟩
  rw [powerT c add]
  exact mul_ne_zero (fun e => avoid ((ZMod.natCast_eq_zero_iff n p).mp e)) nz
#print axioms surviveT

def externalT (x : Obs) (p : ℕ) (g : joint199 hc f x.le x.root) :=
  {a : points212 hc f x // a ≠ base212 hc f x ∧ ¬ p ∣ orderOf (reader215 hc f x a g)}
#print axioms externalT

def probeT (x : Obs) (p : ℕ) (g : joint199 hc f x.le x.root)
    (a : externalT hc f x p g) := kernel212 hc f x a.val
#print axioms probeT

theorem finiteT (x : Obs) (p : ℕ) (hp : Nat.Prime p) (g : joint199 hc f x.le x.root)
    (s : Finset (externalT hc f x p g)) :
    ∃ n : ℕ, ¬ p ∣ n ∧ ∀ a ∈ s, g ^ n ∈ probeT hc f x p g a := by
  let w := fun a : externalT hc f x p g => orderOf (reader215 hc f x a.val g)
  obtain ⟨n,h,no⟩ := multiple217 p hp w (fun a => a.property.2) s
  exact ⟨n,no,fun a ha => powerMember217 (reader215 hc f x a.val) g n (h a ha)⟩
#print axioms finiteT

theorem compressT (x : Obs) (p : ℕ) (hp : Nat.Prime p) (g : joint199 hc f x.le x.root)
    {k : ℕ} (cap : budget212 (probeT hc f x p g) k) :
    ∃ n : ℕ, ¬ p ∣ n ∧ ∀ a, g ^ n ∈ probeT hc f x p g a := by
  let L := probeT hc f x p g
  let H := ⨅ a, L a
  have cover : ∀ z : joint199 hc f x.le x.root, (∀ a, z ∈ L a) → z ∈ H :=
    fun _ hz => Subgroup.mem_iInf.mpr hz
  obtain ⟨s,d⟩ := compress217 L H cap cover
  obtain ⟨n,no,h⟩ := finiteT hc f x p hp g s
  have hit : g ^ n ∈ H := d _ h
  exact ⟨n,no,fun a => (show H ≤ L a from iInf_le L a) hit⟩
#print axioms compressT

theorem forceT (x : Obs) (p : ℕ) (hp : Nat.Prime p) (g : joint199 hc f x.le x.root)
    (c : joint199 hc f x.le x.root → ZMod p) (add : ∀ a b, c (a*b) = c a + c b)
    (s : Finset (externalT hc f x p g))
    (det : ∀ z, (∀ a ∈ s, z ∈ probeT hc f x p g a) → c z = 0) :
    c g = 0 ∧ ∀ v t, hexP (markT v t (c g)) v := by
  obtain ⟨n,no,h⟩ := finiteT hc f x p hp g s
  have e : c g = 0 := by
    by_contra nz
    exact surviveT hp c add g nz no (det _ h)
  exact ⟨e,fun v t => (cancelT v t _).mpr e⟩
#print axioms forceT

theorem blindT (x : Obs) (p : ℕ) (hp : Nat.Prime p) (g : joint199 hc f x.le x.root)
    (c : joint199 hc f x.le x.root → ZMod p) (add : ∀ a b, c (a*b) = c a + c b)
    (nz : c g ≠ 0) {k : ℕ} (cap : budget212 (probeT hc f x p g) k) :
    ∃ n : ℕ, 0 < n ∧ ¬ p ∣ n ∧ (∀ a, g ^ n ∈ probeT hc f x p g a) ∧
      c (g^n) ≠ 0 ∧ read208 hc f x.le x.root (g^n) ≠ 1 ∧
      ∀ v s, ¬ hexP (markT v s (c (g^n))) v := by
  obtain ⟨n,no,h⟩ := compressT hc f x p hp g cap
  have alive := surviveT hp c add g nz no
  refine ⟨n,Nat.pos_of_ne_zero (fun e => no (e.symm ▸ dvd_zero p)),no,h,alive,?_,
    fun v s e => alive ((cancelT v s _).mp e)⟩
  intro dead
  have e : g^n = 1 := inj208 hc f x.le x.root (dead.trans (map_one _).symm)
  apply alive
  rw [e,← pow_zero g,powerT c add,Nat.cast_zero,zero_mul]
#print axioms blindT

theorem failureT (bad : ¬ pent188 hc f i j) :
    ∃ x : Obs, scan hc f x = x ∧
      ∃ p : ℕ, p.Prime ∧ ∃ c : joint199 hc f x.le x.root → ZMod p,
        (∀ a b, c (a*b) = c a + c b) ∧
        ∃ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
          (m : g ∈ seeds199 hc f x.le x.root),
          let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
          c z ≠ 0 ∧ (∀ v s, slopeP (markT v s (c z)) v s = c z ∧
            ¬ hexP (markT v s (c z)) v) ∧
          ∀ S : Finset (externalT hc f x p z),
            ∃ n : ℕ, ¬ p ∣ n ∧ (∀ a ∈ S, z ^ n ∈ probeT hc f x p z a) ∧ c (z^n) ≠ 0 := by
  obtain ⟨x,fix,p,hp,c,add,g,m,nz⟩ := witnessP hc f bad
  let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
  refine ⟨x,fix,p,hp,c,add,g,m,nz,fun v s =>
    ⟨recoverT v s _,fun h => nz ((cancelT v s _).mp h)⟩,?_⟩
  intro S
  obtain ⟨n,no,h⟩ := finiteT hc f x p hp z S
  exact ⟨n,no,h,surviveT hp c add z nz no⟩
#print axioms failureT

def detectionT : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    ∀ c : joint199 hc f x.le x.root → ZMod p, (∀ a b, c (a*b) = c a + c b) →
    ∀ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ seeds199 hc f x.le x.root),
      let z : joint199 hc f x.le x.root := ⟨g,Subgroup.subset_closure m⟩
      ∃ S : Finset (externalT hc f x p z), ∀ w, (∀ a ∈ S, w ∈ probeT hc f x p z a) → c w = 0
#print axioms detectionT

theorem clearT (d : detectionT (i := i) (j := j) hc f) :
    clearP (i := i) (j := j) hc f := by
  intro x fix p hp c add w
  refine seedTestP (seeds199 hc f x.le x.root) c add ?_ w
  intro g m
  obtain ⟨S,h⟩ := d x fix p hp c add g m
  exact (forceT hc f x p hp ⟨g,Subgroup.subset_closure m⟩ c add S h).1
#print axioms clearT

theorem exactT : detectionT (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  refine ⟨fun d => (pentP hc f).mpr (clearT hc f d),?_⟩
  intro h x fix p hp c add g m
  exact ⟨∅,fun w _ => (pentP hc f).mp h x fix p hp c add w⟩
#print axioms exactT

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allT (d : detectionT (i := i) (j := j) hc f)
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
  exact all213 hc f h r ((pent213 hc f).mp ((exactT hc f).mp d)) F
#print axioms allT

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeTransfer
