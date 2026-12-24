import KUOS.Architecture.DependentOriginationEtaV109
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Composition of observation words, path dependence and memory.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV110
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
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 2000000
noncomputable section
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
universe u w v t
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67

open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71

open KUOS.Architecture.DependentOriginationEtaV72

open KUOS.Architecture.DependentOriginationEtaV73

open KUOS.Architecture.DependentOriginationEtaV74

open KUOS.Architecture.DependentOriginationEtaV75

open KUOS.Architecture.DependentOriginationEtaV76
open CategoryTheory.Functor (isoWhiskerLeft isoWhiskerRight)

open KUOS.Architecture.DependentOriginationEtaV78

open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

open KUOS.Architecture.DependentOriginationEtaV86

open KUOS.Architecture.DependentOriginationEtaV87

open KUOS.Architecture.DependentOriginationEtaV88

open KUOS.Architecture.DependentOriginationEtaV89

open KUOS.Architecture.DependentOriginationEtaV90

open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79

open KUOS.Architecture.DependentOriginationEtaV92

open KUOS.Architecture.DependentOriginationEtaV93

open KUOS.Architecture.DependentOriginationEtaV94

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

open KUOS.Architecture.DependentOriginationEtaV95

open KUOS.Architecture.DependentOriginationEtaV96

open KUOS.Architecture.DependentOriginationEtaV97
open KUOS.Architecture.DependentOriginationEtaV98
open KUOS.Architecture.DependentOriginationEtaV99
open KUOS.Architecture.DependentOriginationEtaV100
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)



open KUOS.Architecture.DependentOriginationEtaV101
open KUOS.Architecture.DependentOriginationEtaV80

open KUOS.Architecture.DependentOriginationEtaV102

open KUOS.Architecture.DependentOriginationEtaV103
open scoped Classical

open KUOS.Architecture.DependentOriginationEtaV104

open KUOS.Architecture.DependentOriginationEtaV105
universe l m

open KUOS.Architecture.DependentOriginationEtaV106
open KUOS.Architecture.DependentOriginationEtaV107

open KUOS.Architecture.DependentOriginationEtaV108
open KUOS.Architecture.DependentOriginationEtaV109

section Words
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)

/-- A fixed word of actions followed by a test on the remaining candidates.
Only feasible replies branch. Every input must have an allowed reply at each action. -/
def guarantee : List Q → ((X → Prop) → Prop) → (X → Prop) → Prop
  | [], P, S => P S
  | q :: qs, P, S => enabled step S q ∧ ∀ r, (∃ b, afterRead step S q r b) →
      guarantee qs P (afterRead step S q r)

def endpoint : List Q → (X → Prop) → (X → Prop) → Prop
  | [], S, T => S = T
  | q :: qs, S, T => ∃ r, (∃ b, afterRead step S q r b) ∧ endpoint qs (afterRead step S q r) T

def executable (qs : List Q) := guarantee step qs (fun _ => True)
def safeWord (qs : List Q) := guarantee step qs (fun T => ¬ lostSet step g T)

theorem concatenate (xs ys : List Q) (P : (X → Prop) → Prop) (S : X → Prop) :
    guarantee step (xs ++ ys) P S ↔ guarantee step xs (guarantee step ys P) S := by
  induction xs generalizing S with
  | nil => simp only [List.nil_append,guarantee]
  | cons q xs ih => simp only [List.cons_append,guarantee,ih]

theorem endpointAppend (xs ys : List Q) (S T : X → Prop) :
    endpoint step (xs ++ ys) S T ↔ ∃ U, endpoint step xs S U ∧ endpoint step ys U T := by
  induction xs generalizing S with
  | nil => simp [endpoint]
  | cons q xs ih =>
    simp only [List.cons_append,endpoint,ih]
    constructor
    · rintro ⟨r,e,U,h,k⟩
      exact ⟨U,⟨r,e,h⟩,k⟩
    · rintro ⟨U,⟨r,e,h⟩,k⟩
      exact ⟨r,e,U,h,k⟩

theorem endpointTest (xs : List Q) (P : (X → Prop) → Prop) (S : X → Prop) :
    guarantee step xs P S ↔ executable step xs S ∧ ∀ T, endpoint step xs S T → P T := by
  unfold executable
  induction xs generalizing S with
  | nil => simp [guarantee,endpoint]
  | cons q xs ih =>
    rw [guarantee,guarantee]
    constructor
    · rintro ⟨en,k⟩
      refine ⟨⟨en,fun r e => ((ih _).mp (k r e)).1⟩,?_⟩
      intro T h
      rw [endpoint] at h
      obtain ⟨r,e,b⟩ := h
      exact ((ih _).mp (k r e)).2 T b
    · rintro ⟨⟨en,k⟩,h⟩
      refine ⟨en,fun r e => (ih _).mpr ⟨k r e,?_⟩⟩
      exact fun T b => h T (by rw [endpoint]; exact ⟨r,e,b⟩)

/-- Equivalence of all continuation tests, without identifying words or histories. -/
def interchangeable (xs ys : List Q) (S : X → Prop) :=
  ∀ P, guarantee step xs P S ↔ guarantee step ys P S

theorem exchangeIff (xs ys : List Q) (S : X → Prop) :
    interchangeable step xs ys S ↔
    (executable step xs S ↔ executable step ys S) ∧
    (executable step xs S → ∀ T, endpoint step xs S T ↔ endpoint step ys S T) := by
  constructor
  · intro h
    have a : executable step xs S ↔ executable step ys S := h (fun _ => True)
    refine ⟨a,fun e T => ?_⟩
    have x := (endpointTest step xs (endpoint step xs S) S).mpr ⟨e,fun _ k => k⟩
    have y := (endpointTest step ys (endpoint step ys S) S).mpr ⟨a.mp e,fun _ k => k⟩
    exact ⟨((endpointTest step xs _ S).mp ((h _).mpr y)).2 T,
      ((endpointTest step ys _ S).mp ((h _).mp x)).2 T⟩
  · rintro ⟨a,h⟩ P
    rw [endpointTest,endpointTest]
    exact ⟨fun ⟨e,k⟩ => ⟨a.mp e,fun T b => k T ((h e T).mpr b)⟩,
      fun ⟨e,k⟩ => ⟨a.mpr e,fun T b => k T ((h (a.mpr e) T).mp b)⟩⟩

theorem exchangeInContext (pre xs ys tail : List Q) (S : X → Prop)
    (localEq : ∀ T, endpoint step pre S T → interchangeable step xs ys T) :
    interchangeable step (pre ++ (xs ++ tail)) (pre ++ (ys ++ tail)) S := by
  intro P
  rw [concatenate,concatenate step pre (ys ++ tail),endpointTest,
    endpointTest step pre (guarantee step (ys ++ tail) P) S]
  constructor
  · rintro ⟨e,k⟩
    refine ⟨e,fun T b => (concatenate step ys tail P T).mpr ?_⟩
    exact (localEq T b _).mp ((concatenate step xs tail P T).mp (k T b))
  · rintro ⟨e,k⟩
    refine ⟨e,fun T b => (concatenate step xs tail P T).mpr ?_⟩
    exact (localEq T b _).mpr ((concatenate step ys tail P T).mp (k T b))

/-- The prescribed prefix constrains only actually reachable nodes. -/
def follows : List Q → Plan R D → (X → Prop) → Prop
  | [], _, _ => True
  | _ :: _, .done _, _ => False
  | q :: qs, .ask p k, S => q = p ∧ ∀ r, (∃ b, afterRead step S p r b) →
      follows qs (k r) (afterRead step S p r)

theorem continuationIff (xs : List Q) (S : X → Prop) (live : ∃ a, S a) :
    safeWord step g xs S ↔ ∃ p, follows step xs p S ∧ accepts step g p S := by
  unfold safeWord
  induction xs generalizing S with
  | nil =>
    rw [guarantee]
    constructor
    · intro h
      have s : ∃ p, accepts step g p S := Classical.byContradiction fun k => h ⟨live,k⟩
      exact ⟨s.choose,by simp [follows],s.choose_spec⟩
    · rintro ⟨p,_,k⟩ h
      exact h.2 ⟨p,k⟩
  | cons q xs ih =>
    rw [guarantee]
    constructor
    · rintro ⟨en,h⟩
      obtain ⟨a,_⟩ := live
      have c : ∀ r, ∃ p, (∃ b, afterRead step S q r b) →
          follows step xs p (afterRead step S q r) ∧ accepts step g p (afterRead step S q r) := by
        intro r
        by_cases e : ∃ b, afterRead step S q r b
        · obtain ⟨p,k⟩ := (ih _ e).mp (h r e)
          exact ⟨p,fun _ => k⟩
        · exact ⟨.done (g a),fun v₁ => (e v₁).elim⟩
      choose k hk using c
      refine ⟨.ask q k,?_,?_⟩
      · rw [follows]
        exact ⟨rfl,fun r e => (hk r e).1⟩
      · rw [accepts]
        exact ⟨en,fun r e => (hk r e).2⟩
    · rintro ⟨p,f,h⟩
      cases p with
      | done d => simp [follows] at f
      | ask u₁ k =>
        rw [follows] at f
        obtain ⟨rfl,b⟩ := f
        rw [accepts] at h
        exact ⟨h.1,fun r e => (ih _ e).mpr ⟨k r,b r e,h.2 r e⟩⟩

theorem singletonIff (q : Q) (S : X → Prop) (live : ∃ a, S a) :
    safeWord step g [q] S ↔ canStart step g S q := by
  rw [startIff step g S live q]
  simp only [safeWord,guarantee]
  exact ⟨fun h => ⟨h.1,fun r l₁ => h.2 r l₁.1 l₁⟩,fun h => ⟨h.1,fun r _ => h.2 r⟩⟩

theorem safePrefix (xs ys : List Q) (S : X → Prop)
    (h : safeWord step g (xs ++ ys) S) : safeWord step g xs S := by
  unfold safeWord at h ⊢
  rw [concatenate,endpointTest] at h
  rw [endpointTest]
  refine ⟨h.1,?_⟩
  intro T e l₁
  obtain ⟨p,_,a⟩ := (continuationIff step g ys T l₁.1).mp (h.2 T e)
  exact l₁.2 ⟨p,a⟩

theorem firstLoss (xs : List Q) (S : X → Prop) (ok : ¬ lostSet step g S)
    (bad : ¬ safeWord step g xs S) :
    ∃! n, n < xs.length ∧ safeWord step g (xs.take n) S ∧
      ¬ safeWord step g (xs.take (n+1)) S := by
  let P := fun n => ¬ safeWord step g (xs.take n) S
  have e : ∃ n, P n := ⟨xs.length,by simpa only [P,List.take_length] using bad⟩
  have nz : Nat.find e ≠ 0 := by
    intro eq
    have h := Nat.find_spec e
    rw [eq] at h
    exact h (by simpa only [safeWord,List.take_zero,guarantee] using ok)
  have bound := Nat.find_min' e (show P xs.length by simpa only [P,List.take_length] using bad)
  have mono : ∀ i j : ℕ, i ≤ j → safeWord step g (xs.take j) S → safeWord step g (xs.take i) S := by
    intro i j le h
    have k := safePrefix step g ((xs.take j).take i) ((xs.take j).drop i) S
      (by rw [List.take_append_drop]; exact h)
    rw [List.take_take,min_eq_left le] at k
    exact k
  generalize hN : Nat.find e = m at nz bound
  cases m with
  | zero => exact (nz rfl).elim
  | succ n =>
    have fail : P (n+1) := hN ▸ Nat.find_spec e
    have prior : safeWord step g (xs.take n) S := by
      by_contra k
      have le := Nat.find_min' e (show P n from k)
      rw [hN] at le
      exact Nat.not_succ_le_self n le
    refine ⟨n,⟨bound,prior,fail⟩,?_⟩
    rintro j ⟨_,u₁,v₁⟩
    exact Nat.le_antisymm
      (Nat.le_of_not_gt fun lt => fail (mono _ _ lt u₁))
      (Nat.le_of_not_gt fun lt => v₁ (mono _ _ lt prior))

theorem firstCause (xs : List Q) (q : Q) (S : X → Prop)
    (prior : safeWord step g xs S) :
    ¬ safeWord step g (xs ++ [q]) S ↔
      ∃ T, endpoint step xs S T ∧ (∃ a, T a) ∧
        ((∃ a, T a ∧ ∀ r b, ¬ step q a r b) ∨
          ∃ r, lostSet step g (afterRead step T q r)) := by
  unfold safeWord at prior ⊢
  rw [endpointTest] at prior
  rw [concatenate,endpointTest]
  constructor
  · intro fail
    by_contra no
    apply fail
    refine ⟨prior.1,?_⟩
    intro T h
    by_cases live : ∃ a, T a
    · apply (singletonIff step g q T live).mpr
      by_contra k
      exact no ⟨T,h,live,(startFailure step g T live q).mp k⟩
    · rw [guarantee]
      refine ⟨fun a ha => (live ⟨a,ha⟩).elim,?_⟩
      rintro r ⟨b,a,ha,_⟩
      exact (live ⟨a,ha⟩).elim
  · rintro ⟨T,h,live,k⟩ s
    exact (startFailure step g T live q).mpr k ((singletonIff step g q T live).mp (s.2 T h))

theorem safeChoice (xs : List Q) (S : X → Prop) :
    safeWord step g xs S ↔ executable step xs S ∧
      ∀ T, endpoint step xs S T → ¬ lostSet step g T :=
  endpointTest step xs _ S
end Words

section Histories
variable {X : Type u} {Q : Type w} {R : Q → Type v}
  (step : ∀ q, X → R q → X → Prop)

/-- Keep the ordered query/response history as evidence. -/
def residual (S : X → Prop) (h : List (Sigma R)) :=
  h.foldl (fun T e => afterRead step T e.1 e.2) S

theorem residualAppend (S : X → Prop) (h k : List (Sigma R)) :
    residual step S (h ++ k) = residual step (residual step S h) k := by
  unfold residual
  rw [List.foldl_append]

theorem liveHistory (S : X → Prop) (h : List (Sigma R)) (e : ∃ a, residual step S h a) :
    (∃ a, S a) ∧ endpoint step (h.map Sigma.fst) S (residual step S h) := by
  induction h generalizing S with
  | nil => exact ⟨e,by rw [List.map_nil,endpoint]; rfl⟩
  | cons x h ih =>
    obtain ⟨live,k⟩ := ih (afterRead step S x.1 x.2) e
    refine ⟨?_,?_⟩
    · obtain ⟨_,a,ha,_⟩ := live
      exact ⟨a,ha⟩
    rw [List.map_cons,endpoint]
    exact ⟨x.2,live,k⟩

theorem historyIff (S T : X → Prop) (live : ∃ a, S a) (xs : List Q) :
    endpoint step xs S T ↔
      (∃ a, T a) ∧ ∃ h : List (Sigma R), h.map Sigma.fst = xs ∧ residual step S h = T := by
  constructor
  · induction xs generalizing S with
    | nil =>
      rw [endpoint]
      rintro rfl
      exact ⟨live,[],rfl,rfl⟩
    | cons q xs ih =>
      rw [endpoint]
      rintro ⟨r,e,k⟩
      obtain ⟨l₁,h,u₁,v₁⟩ := ih _ e k
      exact ⟨l₁,⟨q,r⟩ :: h,by rw [List.map_cons,u₁],v₁⟩
  · rintro ⟨e,h,rfl,rfl⟩
    exact (liveHistory step S h e).2

variable {D : Type t} (g : X → D)

theorem historyCollision (S : X → Prop) (live : ∃ a, S a) (xs : List Q)
    (q : Q) (decode : R q → X) (snap : snapshot step q decode) :
    safeWord (tracked step) (fun x => g x.1) xs (initial S) ↔
      executable (tracked step) xs (initial S) ∧
      ∀ h : List (Sigma R), h.map Sigma.fst = xs →
        ¬ conflict g (residual (tracked step) (initial S) h) := by
  rw [safeChoice]
  obtain ⟨a,ha⟩ := live
  have e : ∃ b, initial S b := ⟨(a,a),ha,rfl⟩
  constructor
  · rintro ⟨en,k⟩
    refine ⟨en,?_⟩
    intro h eq c
    have lost := conflictLost step g _ c
    exact k _ ((historyIff _ _ _ e xs).mpr ⟨lost.1,h,eq,rfl⟩) lost
  · rintro ⟨en,k⟩
    refine ⟨en,?_⟩
    intro T ht l₁
    obtain ⟨_,h,u₁,v₁⟩ := (historyIff _ _ _ e xs).mp ht
    apply k h u₁
    rw [v₁]
    exact (snapshotIff step g q decode snap _ l₁.1).mp l₁
end Histories

section MachineWords
variable {X : Type u} {M : Type l} (erase : X → X) (write : X)

theorem knownTail (xs : List Bool) (S : X × X → Prop) (d : X)
    (known : ∀ a, S a → a.1 = d) :
    safeWord (machine erase write) Prod.fst xs S := by
  unfold safeWord
  induction xs generalizing S with
  | nil =>
    rw [guarantee]
    exact fun l₁ => l₁.2 ⟨.done d,by rw [accepts]; exact known⟩
  | cons q xs ih =>
    rw [guarantee]
    refine ⟨totalDevice _ _ _ _,?_⟩
    intro r _
    apply ih
    rintro b ⟨a,ha,eq,_⟩
    exact eq.symm.trans (known a ha)

theorem readSafe (xs : List Bool) (S : X → Prop) :
    safeWord (machine erase write) Prod.fst (false :: xs) (initial S) := by
  unfold safeWord
  rw [guarantee]
  refine ⟨totalDevice _ _ _ _,?_⟩
  intro r _
  apply knownTail erase write xs _ r
  rintro b ⟨a,ha,eq,k⟩
  have ar : r = a.2 := k.1
  exact eq.symm.trans (ha.2.trans ar.symm)

theorem eraseTailIff (xs : List Bool) (S : X → Prop) :
    safeWord (machine erase write) Prod.fst (true :: xs) (initial S) ↔
      canStart (machine erase write) Prod.fst (initial S) true := by
  constructor
  · intro safe
    by_cases e : ∃ a, S a
    · obtain ⟨a,ha⟩ := e
      exact (singletonIff _ _ _ _ ⟨(a,a),ha,rfl⟩).mp (safePrefix _ _ [true] xs _ safe)
    · exact (eraseFirstIff _ _ _).mpr fun a _ ha _ _ => (e ⟨a,ha⟩).elim
  · intro h
    have sep := (eraseFirstIff _ _ _).mp h
    unfold safeWord
    rw [guarantee]
    refine ⟨totalDevice _ _ _ _,?_⟩
    rintro r ⟨b,a,ha,_,k⟩
    have ar : r = erase a.2 := k.1
    apply knownTail erase write xs _ a.1
    rintro y ⟨x,hx,eq,p⟩
    have xr : r = erase x.2 := p.1
    rw [← eq]
    apply sep _ _ hx.1 ha.1
    rw [hx.2,ha.2,← xr,← ar]

def memorySafe (xs : List Bool) (c : X → M) :=
  ∀ z, safeWord (machine erase write) Prod.fst xs (initial (fun a => c a = z))

theorem savedTail (xs : List Bool) (c : X → M) :
    memorySafe erase write (true :: xs) c ↔ protectedBy erase write c :=
  forall_congr' fun _ => eraseTailIff erase write xs _

theorem memoryTest (xs : List Bool) (c : X → M) :
    memorySafe erase write (true :: xs) c ↔
      ∀ a b, erase a = erase b → c a = c b → a = b := by
  rw [savedTail,protectionIff]

theorem uniformExchange (xs : List Bool) (c : X → M) :
    (memorySafe erase write (false :: true :: xs) c ↔
      memorySafe erase write (true :: false :: xs) c) ↔
    ∀ a b, erase a = erase b → c a = c b → a = b := by
  have h : memorySafe erase write (false :: true :: xs) c := fun _ => readSafe _ _ _ _
  exact ⟨fun k => (memoryTest _ _ _ _).mp (k.mp h),
    fun k => ⟨fun _ => (memoryTest _ _ _ _).mpr k,fun _ => h⟩⟩
end MachineWords

section TraceWords
variable {M : Type l}

theorem traceSwapIff (A B : List TopW) (write : Signal W J) (xs : List Bool) :
    (safeWord (machine (forgetExtra W J hi A B) write) Prod.fst
        (false :: true :: xs) (initial (fun _ => True)) ↔
      safeWord (machine (forgetExtra W J hi A B) write) Prod.fst
        (true :: false :: xs) (initial (fun _ => True))) ↔
    Subsingleton (Increment W J A B) := by
  rw [eraseTailIff,blindIff W J hi A B write]
  exact ⟨fun h => h.mp (readSafe _ _ _ _),fun h => ⟨fun _ => h,fun _ => readSafe _ _ _ _⟩⟩

theorem orderWitness (A B : List TopW) (write : Signal W J) (xs : List Bool)
    (loss : ¬ Subsingleton (Increment W J A B)) :
    ¬ interchangeable (machine (forgetExtra W J hi A B) write)
      (false :: true :: xs) (true :: false :: xs) (initial (fun _ => True)) := by
  intro h
  exact loss ((traceSwapIff W J hi A B write xs).mp (h _))

theorem traceMemoryIff (A B : List TopW) (write : Signal W J) (xs : List Bool)
    (c : Signal W J → M) :
    memorySafe (forgetExtra W J hi A B) write (true :: xs) c ↔
      ∀ (y : Retained W J (A ++ B)) (o : Lost W J A) (z z' : Increment W J A B),
        c ((staged W J hi A B).symm (y,o,z)) = c ((staged W J hi A B).symm (y,o,z')) → z = z' := by
  rw [savedTail,traceSeparation]

theorem allWordsCapacity (A B : List TopW) (write : Signal W J) :
    (∃ c : Retained W J A → M, ∀ xs : List Bool,
      memorySafe (forgetExtra W J hi A B) write xs (fun a => c (keepPart W J hi A a))) ↔
    Nonempty (Increment W J A B ↪ M) := by
  rw [← protectiveCapacity W J hi A B write]
  constructor
  · rintro ⟨c,h⟩
    exact ⟨c,(savedTail _ _ [] _).mp (h [true])⟩
  · rintro ⟨c,h⟩
    refine ⟨c,?_⟩
    intro xs
    cases xs with
    | nil =>
      intro z
      exact safePrefix _ _ [] [false] _ (readSafe _ _ _ _)
    | cons q xs =>
      cases q with
      | false => exact fun _ => readSafe _ _ _ _
      | true => exact (savedTail _ _ _ _).mpr h
end TraceWords
end
#print axioms guarantee
#print axioms endpoint
#print axioms executable
#print axioms safeWord
#print axioms concatenate
#print axioms endpointAppend
#print axioms endpointTest
#print axioms interchangeable
#print axioms exchangeIff
#print axioms exchangeInContext
#print axioms follows
#print axioms continuationIff
#print axioms singletonIff
#print axioms safePrefix
#print axioms firstLoss
#print axioms firstCause
#print axioms safeChoice
#print axioms residual
#print axioms residualAppend
#print axioms liveHistory
#print axioms historyIff
#print axioms historyCollision
#print axioms knownTail
#print axioms readSafe
#print axioms eraseTailIff
#print axioms memorySafe
#print axioms savedTail
#print axioms memoryTest
#print axioms uniformExchange
#print axioms traceSwapIff
#print axioms orderWitness
#print axioms traceMemoryIff
#print axioms allWordsCapacity
end KUOS.Architecture.DependentOriginationEtaV110
