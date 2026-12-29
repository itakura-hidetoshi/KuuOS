import KUOS.Architecture.DependentOriginationEtaV211

/-! Joint kernel patterns on shared C60 incidences.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
One joint element supplies all positions. A chart is a choice of readings,
not a postulated globally fixed five-phase indexing. -/
namespace KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV211
open KUOS.Architecture.DependentOriginationEtaV210Parity
open KUOS.Architecture.DependentOriginationEtaV210Cross
open KUOS.Architecture.DependentOriginationEtaV209Comparison
open KUOS.Architecture.C60PoleExchange
open Kuu.F112.Physical
set_option autoImplicit false
set_option maxHeartbeats 8000000
set_option maxRecDepth 16384

section Geometry

theorem shared212 (v : Vertex) (s : Slot) :
    Edge.around ⟨v,s⟩ ∈ polygonBoundaryEdges (.pentagon v) ∧
    Edge.around ⟨v,s⟩ ∈ polygonBoundaryEdges (.hexagon (cornerTriangle v s)) ∧
    ((incidentDart v s,incidentDart v (slotNext s)) ∈
      polygonCyclicDarts (.hexagon (cornerTriangle v s)) ∨
    (incidentDart v (slotNext s),incidentDart v s) ∈
      polygonCyclicDarts (.hexagon (cornerTriangle v s))) := by
  revert s v
  decide
#print axioms shared212

theorem conflict212 (b : Dart → Bool) (v : Vertex) :
    ∃ s : Slot, ∃ p ∈ polygonCyclicDarts (.hexagon (cornerTriangle v s)),
      b p.1 = b p.2 ∧ evenPaint (cornerTriangle v s) p.1 ≠ evenPaint (cornerTriangle v s) p.2 := by
  obtain ⟨s,h⟩ := oddFive b v
  let t := cornerTriangle v s
  have alt : ∀ p ∈ polygonCyclicDarts (.hexagon t), evenPaint t p.1 ≠ evenPaint t p.2 := by
    intro p hp
    have ne := List.all_eq_true.mp (evenSix t).2 p hp
    intro eq
    change (evenPaint t p.1 != evenPaint t p.2) = true at ne
    rw [eq] at ne
    cases k : evenPaint t p.2 <;> simp [k] at ne
  rcases (shared212 v s).2.2 with f|r
  · exact ⟨s,_,f,h,alt _ f⟩
  exact ⟨s,_,r,h.symm,alt _ r⟩
#print axioms conflict212

def local212 (b : Dart → Bool) (v : Vertex) (a : Kuu.F112.Physical.Ring)
    (t : Kuu.F112.Physical.Ring) := b (incidentDart v (ringSlot (a+t)))
#print axioms local212

theorem phase212 (b : Dart → Bool) (v : Vertex) (a c t : Kuu.F112.Physical.Ring) :
    local212 b v a t = local212 b v c (a-c+t) := by
  have e : c + (a-c+t) = a+t := by abel
  unfold local212
  rw [e]
#print axioms phase212

theorem classify212 (b c : Dart → Bool) (v : Vertex) (a : Kuu.F112.Physical.Ring) :
    local212 b v a = local212 c v a ↔ ∀ s, b (incidentDart v s) = c (incidentDart v s) := by
  constructor
  · intro eq s
    have h := congrFun eq (slotIndex s-a)
    have r : ∀ u : Slot, ringSlot (slotIndex u) = u := by decide
    have a₀ : a + (slotIndex s - a) = slotIndex s := by abel
    unfold local212 at h
    rwa [a₀, r] at h
  intro h
  exact funext fun _ => h _
#print axioms classify212

def yin212 (b : Dart → Bool) (d : Dart) := !(b (flipDart d))
#print axioms yin212

theorem reverse212 (b c : Dart → Bool) : yin212 b = yin212 c ↔ b = c := by
  constructor
  · intro h
    exact (poleComplement b).symm.trans ((congrArg yin212 h).trans (poleComplement c))
  exact congrArg yin212
#print axioms reverse212

def cycle212 (a b c d e : Bool) : List (Bool × Bool × Bool × Bool × Bool) :=
  [(a,b,c,d,e),(b,c,d,e,a),(c,d,e,a,b),(d,e,a,b,c),(e,a,b,c,d)]
#print axioms cycle212

def types212 (k : Fin 4) : Bool × Bool × Bool × Bool × Bool :=
  if k = 0 then (false,false,false,false,false)
  else if k = 1 then (true,false,false,false,false)
  else if k = 2 then (true,true,false,false,false)
  else (true,false,true,false,false)
#print axioms types212

def orbit212 (a b c d e : Bool) :=
  cycle212 a b c d e ++ cycle212 (!a) (!b) (!c) (!d) (!e)
#print axioms orbit212

set_option maxHeartbeats 36000000 in
theorem four212 : ∀ a b c d e : Bool, ∃ k : Fin 4, ∀ j : Fin 4,
    types212 j ∈ orbit212 a b c d e ↔ j = k := by
  decide
#print axioms four212

theorem ring212 (b : Dart → Bool) (v : Vertex) (a : Kuu.F112.Physical.Ring) :
    let f := local212 b v a
    ∃ k : Fin 4, ∀ j : Fin 4,
      types212 j ∈ orbit212 (f 0) (f 1) (f 2) (f 3) (f 4) ↔ j = k :=
  four212 _ _ _ _ _
#print axioms ring212

end Geometry

section Kernels
variable {G : Type*} [Group G] {I : Type*} (L : I → Subgroup G)

def attainable212 (b : I → Bool) : Prop :=
  ∃ z : G, ∀ i, b i = false ↔ z ∈ L i
#print axioms attainable212

def separate212 : Prop :=
  ∀ i, ∃ z : G, z ∉ L i ∧ ∀ j, j ≠ i → z ∈ L j
#print axioms separate212

theorem union212 {b c : I → Bool} (hb : attainable212 L b) (hc : attainable212 L c)
    (dis : ∀ i, b i = false ∨ c i = false) :
    attainable212 L (fun i => b i || c i) := by
  obtain ⟨x,hx⟩ := hb
  obtain ⟨y,hy⟩ := hc
  refine ⟨x*y,?_⟩
  intro i
  change (b i || c i) = false ↔ x*y ∈ L i
  rcases dis i with h|h
  · have m := (hx i).mp h
    rw [h,Bool.false_or,hy]
    exact ⟨fun n => (L i).mul_mem m n,fun n => by
      have a := (L i).mul_mem ((L i).inv_mem m) n
      rwa [← mul_assoc,inv_mul_cancel,one_mul] at a⟩
  have m := (hy i).mp h
  rw [h,Bool.or_false,hx]
  exact ⟨fun n => (L i).mul_mem n m,fun n => by
    have a := (L i).mul_mem n ((L i).inv_mem m)
    rwa [mul_assoc,mul_inv_cancel,mul_one] at a⟩
#print axioms union212

theorem free212 [Fintype I] : separate212 L ↔ ∀ b, attainable212 L b := by
  classical
  constructor
  · intro sep b
    have aux (S : Finset I) : attainable212 L (fun i => decide (i ∈ S)) := by
      induction S using Finset.induction_on with
      | empty =>
        refine ⟨1,?_⟩
        intro i
        simp
      | @insert i s hi ih =>
        obtain ⟨z,hz,k⟩ := sep i
        have one : attainable212 L (fun j => decide (j = i)) := by
          refine ⟨z,?_⟩
          intro j
          by_cases e : j = i
          · subst j
            simp [hz]
          simp [e,k j e]
        have d : ∀ j, decide (j = i) = false ∨ decide (j ∈ s) = false := by
          intro j
          by_cases e : j = i <;> simp [e,hi]
        have eq : (fun j => decide (j ∈ insert i s)) =
            (fun j => decide (j = i) || decide (j ∈ s)) := by
          funext j
          simp
        rw [eq]
        exact union212 L one ih d
    have eq : (fun i => decide (i ∈ Finset.univ.filter (fun j => b j = true))) = b := by
      funext i
      simp
    have out := aux (Finset.univ.filter (fun j => b j = true))
    rw [eq] at out
    exact out
  intro full i
  obtain ⟨z,k⟩ := full (fun j => decide (j = i))
  refine ⟨z,fun m => ?_,fun j e => (k j).mp (by simp [e])⟩
  have h := (k i).mpr m
  simp at h
#print axioms free212

def budget212 (k : ℕ) : Prop :=
  ∃ enc : G → Fin k, ∀ x y, enc x = enc y → ∀ i, x ∈ L i ↔ y ∈ L i
#print axioms budget212

def basis212 {n : ℕ} (u : Fin n → I) : Prop :=
  ∀ x y : G, (∀ i, x ∈ L (u i) ↔ y ∈ L (u i)) → ∀ i, x ∈ L i ↔ y ∈ L i
#print axioms basis212

theorem upper212 {n : ℕ} {u : Fin n → I} (h : basis212 L u) :
    budget212 L (2 ^ n) := by
  classical
  have card : Fintype.card (Fin n → Bool) = 2 ^ n := by simp
  rw [← card]
  let e := Fintype.equivFin (Fin n → Bool)
  refine ⟨fun x => e (fun i => decide (x ∈ L (u i))),?_⟩
  intro x y eq
  apply h
  intro i
  have p := congrFun (e.injective eq) i
  simpa using p
#print axioms upper212

theorem lower212 {n k : ℕ} (u : Fin n → I) (h : separate212 (fun i => L (u i)))
    (cap : budget212 L k) : 2 ^ n ≤ k := by
  classical
  obtain ⟨enc,read⟩ := cap
  have full := (free212 (fun i => L (u i))).mp h
  unfold attainable212 at full
  choose f hf using full
  have inj : Function.Injective (fun b => enc (f b)) := by
    intro b c eq
    funext i
    have same := (hf b i).trans ((read _ _ eq (u i)).trans (hf c i).symm)
    cases hb : b i <;> cases hc : c i <;> simp [hb,hc] at same ⊢
  simpa using Fintype.card_le_of_injective _ inj
#print axioms lower212

theorem compare212 {m n : ℕ} (u : Fin m → I) (v : Fin n → I)
    (s : separate212 (fun i => L (u i))) (b : basis212 L v) : m ≤ n := by
  have h := lower212 L u s (upper212 L (u := v) b)
  by_contra no
  have less : (2 : ℕ)^n < 2^m := Nat.pow_lt_pow_right (by decide) (by omega)
  exact less.not_ge h
#print axioms compare212

theorem pair212 (i j : I) :
    (∀ a b : Bool, ∃ z : G, (a = false ↔ z ∈ L i) ∧ (b = false ↔ z ∈ L j)) ↔
      (¬ L i ≤ L j) ∧ (¬ L j ≤ L i) := by
  constructor
  · intro h
    obtain ⟨x,hx,kx⟩ := h false true
    obtain ⟨y,hy,ky⟩ := h true false
    exact ⟨fun le => Bool.noConfusion (kx.mpr (le (hx.mp rfl))),
      fun le => Bool.noConfusion (hy.mpr (le (ky.mp rfl)))⟩
  rintro ⟨a,b⟩
  obtain ⟨x,hx,nx⟩ := Set.not_subset.mp (show ¬ (L i : Set G) ⊆ L j from a)
  obtain ⟨y,hy,ny⟩ := Set.not_subset.mp (show ¬ (L j : Set G) ⊆ L i from b)
  have ni : x*y ∉ L i := by
    intro e
    have h := (L i).mul_mem ((L i).inv_mem hx) e
    rw [← mul_assoc,inv_mul_cancel,one_mul] at h
    exact ny h
  have nj : x*y ∉ L j := by
    intro e
    have h := (L j).mul_mem e ((L j).inv_mem hy)
    rw [mul_assoc,mul_inv_cancel,mul_one] at h
    exact nx h
  intro p q
  cases p <;> cases q
  · exact ⟨1,by simp⟩
  · exact ⟨x,by simp; exact ⟨hx,nx⟩⟩
  · exact ⟨y,by simp; exact ⟨ny,hy⟩⟩
  exact ⟨x*y,by simp [ni,nj]⟩
#print axioms pair212

theorem singleton212 : budget212 L 1 ↔ ∀ i, L i = ⊤ := by
  constructor
  · rintro ⟨enc,h⟩ i
    exact top_unique fun z _ => (h 1 z (Subsingleton.elim _ _) i).mp (L i).one_mem
  intro h
  exact ⟨fun _ => 0,fun _ _ _ i => by rw [h i]; simp⟩
#print axioms singleton212

end Kernels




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



abbrev points212 (x : Obs) :=
  ↥(core176 (((observe (path159 hc f x.root x.le)).app x.extensionObj).hom))
#print axioms points212

def base212 (x : Obs) : points212 hc f x := ⟨x.pointObj,x.residual⟩
#print axioms base212

def kernel212 (x : Obs) (a : points212 hc f x) : Subgroup (joint199 hc f x.le x.root) :=
  ((observeGroup186 hc f x.le x.extensionObj a.val x.root).comp
    (joint199 hc f x.le x.root).subtype).ker
#print axioms kernel212

theorem read212 (x : Obs) (a : points212 hc f x) (z : joint199 hc f x.le x.root) :
    z ∈ kernel212 hc f x a ↔ read208 hc f x.le x.root z x.extensionObj a = 1 :=
  Iff.rfl
#print axioms read212

theorem cross212 (x : Obs) (u : Dart → points212 hc f x)
    (same : ∀ e : OrigEdge, kernel212 hc f x (u (.first e)) = kernel212 hc f x (u (.second e))) :
    budget212 (fun d => kernel212 hc f x (u d)) (2 ^ 30) := by
  classical
  have card : Fintype.card OrigEdge = 30 := by decide
  let e := Fintype.equivFinOfCardEq card
  let v : Fin 30 → Dart := fun i => .first (e.symm i)
  apply upper212 (u := v)
  intro z w h d
  have first (a : OrigEdge) :
      z ∈ kernel212 hc f x (u (.first a)) ↔ w ∈ kernel212 hc f x (u (.first a)) := by
    have eq := h (e a)
    simp only [v,Equiv.symm_apply_apply] at eq
    exact eq
  cases d with
  | first a => exact first a
  | second a =>
    change z ∈ kernel212 hc f x (u (.second a)) ↔ w ∈ kernel212 hc f x (u (.second a))
    rw [← same a]
    exact first a
#print axioms cross212

theorem actualPair212 (x : Obs) (a b : points212 hc f x) :
    (∀ p q : Bool, ∃ z : joint199 hc f x.le x.root,
      (p = false ↔ read208 hc f x.le x.root z x.extensionObj a = 1) ∧
      (q = false ↔ read208 hc f x.le x.root z x.extensionObj b = 1)) ↔
      (¬ kernel212 hc f x a ≤ kernel212 hc f x b) ∧
      (¬ kernel212 hc f x b ≤ kernel212 hc f x a) :=
  pair212 (kernel212 hc f x) a b
#print axioms actualPair212

theorem detected212 (x : Obs) (m : ℕ) (ne : value209 hc f x ^ m ≠ 1) :
    ∃ z : joint199 hc f x.le x.root, z ∉ kernel212 hc f x (base212 hc f x) := by
  obtain ⟨z,_,eq⟩ := recover209 hc f x m ne
  exact ⟨z,fun h => ne (eq.symm.trans ((read212 hc f x _ z).mp h))⟩
#print axioms detected212

theorem cost212 (x : Obs) (m : ℕ) (ne : value209 hc f x ^ m ≠ 1)
    (u : Dart → points212 hc f x) (a : Dart) (ha : u a = base212 hc f x)
    {k : ℕ} (enc : budget212 (fun d => kernel212 hc f x (u d)) k) : 2 ≤ k := by
  obtain ⟨z,nz⟩ := detected212 hc f x m ne
  have sep : separate212 (fun _ : Fin 1 => kernel212 hc f x (u a)) := by
    rw [ha]
    exact fun i => ⟨z,nz,fun j h => (h (Subsingleton.elim _ _)).elim⟩
  exact lower212 (fun d => kernel212 hc f x (u d)) (fun _ : Fin 1 => a) sep enc
#print axioms cost212

theorem repeated212 (x : Obs) :
    budget212 (fun _ : Dart => kernel212 hc f x (base212 hc f x)) 2 := by
  let u : Fin 1 → Dart := fun _ => incidentDart .north .s0
  exact upper212 (fun _ : Dart => kernel212 hc f x (base212 hc f x))
    (u := u) (fun _ _ h _ => h 0)
#print axioms repeated212

theorem minimum212 (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (m : ℕ), 0 < m ∧ value209 hc f x ^ m ≠ 1 ∧
      blocked210 hc f x (value209 hc f x ^ m) ∧
      (∀ y, edge210 hc f x y → value209 hc f y = 1) ∧
      (∀ (u : Dart → points212 hc f x) (a : Dart), u a = base212 hc f x →
        ∀ k, budget212 (fun d => kernel212 hc f x (u d)) k → 2 ≤ k) ∧
      budget212 (fun _ : Dart => kernel212 hc f x (base212 hc f x)) 2 := by
  obtain ⟨x,m,pos,ne,blk,lo,_⟩ := minimal211 hc f bad
  exact ⟨x,m,pos,ne,blk,lo,fun u a ha _ cap => cost212 hc f x m ne u a ha cap,
    repeated212 hc f x⟩
#print axioms minimum212

def descent212 : Prop :=
  ∀ x : Obs, (∀ y, edge210 hc f x y → value209 hc f y = 1) →
    ∃ (u : Dart → points212 hc f x) (a : Dart), u a = base212 hc f x ∧
      budget212 (fun d => kernel212 hc f x (u d)) 1
#print axioms descent212

theorem pent212 : pent188 hc f i j ↔ descent212 (i := i) (j := j) hc f := by
  constructor
  · intro ok x _
    refine ⟨fun _ => base212 hc f x,incidentDart .north .s0,rfl,?_⟩
    apply (singleton212 _).mpr
    intro d
    apply top_unique
    intro z _
    have sub : joint199 hc f x.le x.root ≤ ⊥ :=
      le_of_eq ((allRoots199 hc f).mp ok x.lo x.hi x.le x.root)
    have e : z = 1 := Subtype.ext (sub z.property)
    rw [e]
    exact Subgroup.one_mem _
  intro h
  by_contra bad
  obtain ⟨x,_,_,_,_,lo,lower,_⟩ := minimum212 hc f bad
  obtain ⟨u,a,ha,k⟩ := h x lo
  exact (by decide : ¬ (2 : ℕ) ≤ 1) (lower u a ha 1 k)
#print axioms pent212

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all212 (d : descent212 (i := i) (j := j) hc f)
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
  exact all211 hc f h r ((pent211 hc f).mp ((pent212 hc f).mpr d)) F
#print axioms all212

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV212
