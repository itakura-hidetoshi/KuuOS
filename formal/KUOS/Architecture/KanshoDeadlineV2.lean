import KUOS.Architecture.KanshoBranchV1
import KUOS.Architecture.KanshoLanguageV2

/-! Pre-merge witness synthesis. Local readings are supplied by a context.
The next state and the previously recorded view are available to the decoder.
No claim of observability beyond the supplied feature language. -/
namespace KUOS.Architecture.KanshoDeadlineV2
open KUOS.Architecture.KanshoBranchV1
open KUOS.Architecture.KanshoLanguageV2
open KUOS.Architecture.KanshoBlindV1
open KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.QiC60SharedEdgeV7127
open Filter Topology Set
set_option autoImplicit false
set_option maxHeartbeats 2000000

variable {X I V N R : Type}

/-- Separating exactly the at-risk pairs suffices for unique target readings.
The target can be coarser than state identity. -/
theorem deadlineIff (view : X → V) (next : X → N) (goal : X → R)
    (read : I → X → Bool) (bank : Set I) :
    (∀ x y, view x = view y → next x = next y → goal x ≠ goal y →
      ∃ i ∈ bank, read i x ≠ read i y) ↔
    (∀ x y, view x = view y → next x = next y →
      (∀ i ∈ bank, read i x = read i y) → goal x = goal y) := by
  constructor
  · intro h x y a b c
    by_contra ne
    obtain ⟨i, hi, d⟩ := h x y a b ne
    exact d (c i hi)
  · intro h x y a b ne
    by_contra! bad
    exact ne (h x y a b bad)

/-- Construct the first cut above the smaller reading, preserving old tests. -/
theorem generateCut (f : I → X → ℕ) (old : Set (I × ℕ)) (x y : X)
    (same : ∀ p ∈ old, decide (p.2 ≤ f p.1 x) = decide (p.2 ≤ f p.1 y))
    (i : I) (more : f i x < f i y) :
    (i, f i x + 1) ∉ old ∧
    decide (f i x + 1 ≤ f i x) ≠ decide (f i x + 1 ≤ f i y) :=
  langWitness (fun (p : I × ℕ) z => decide (p.2 ≤ f p.1 z)) x y old same
    (f i) more (i, f i x + 1) (fun _ => rfl)

theorem cutComplete (f : I → X → ℕ) (x y : X) :
    (∃ i, f i x ≠ f i y) ↔
    ∃ i k, decide (k ≤ f i x) ≠ decide (k ≤ f i y) := by
  constructor
  · rintro ⟨i,h⟩
    rcases lt_or_gt_of_ne h with a | a
    · exact ⟨i, _, (generateCut f ∅ x y (by simp) i a).2⟩
    · exact ⟨i, _, (generateCut f ∅ y x (by simp) i a).2.symm⟩
  · rintro ⟨i,k,d⟩
    exact ⟨i, fun h => d (by rw [h])⟩

theorem conservativeUpdate (read : I → X → Bool) (old : Set I) (i : I)
    (x y : X) (hit : ∃ j ∈ old, read j x ≠ read j y) :
    ∃ j ∈ insert i old, read j x ≠ read j y :=
  langRetain old _ (Set.subset_insert i old) read x y hit

/-- Any selector scoring at least one unresolved pair works, including
maximum coverage. Its stopping bound counts pairs, not hidden states. -/
theorem synthesisBound {D : Type} (left right : D → X) (read : I → X → Bool)
    (pick : Finset D → I)
    (gain : ∀ s : Finset D, s ≠ ∅ →
      ∃ p ∈ s, read (pick s) (left p) ≠ read (pick s) (right p))
    (s : Finset D) :
    let drop := fun t : Finset D =>
      t.filter (fun p => read (pick t) (left p) = read (pick t) (right p))
    NoTrap drop {∅} ∧ ∃ k ≤ s.card, drop^[k] s = ∅ := by
  let drop := fun t : Finset D => t.filter (fun p => read (pick t) (left p) = read (pick t) (right p))
  refine langProgress drop ?_ ?_ s
  · intro t
    exact Finset.filter_subset _ _
  · intro t ht
    obtain ⟨p,hp,h⟩ := gain t ht
    exact ⟨p,hp,fun e => h (Finset.mem_filter.mp e).2⟩

/-- An uncovered pair survives every postprocessor, including learned ones. -/
theorem hiddenNoGo (read : I → X → Bool) (x y : X)
    (same : ∀ i, read i x = read i y) (ne : x ≠ y) :
    (∀ b : (I → Bool) → Bool, b (fun i => read i x) = b (fun i => read i y)) ∧
    ¬ ∃ d : (I → Bool) → X, Function.LeftInverse d (fun z i => read i z) :=
  ⟨langNoGo read x y same, profileObstruction (fun z i => read i z) ne same⟩

/-- A genuine observation window allows deferral before its upper endpoint. -/
theorem safeWindow [Finite X] (read : X → ℝ → R) {T U : ℝ} (lt : T < U)
    (sep : ∀ i j, i ≠ j → ∀ t ∈ Ioo T U,
      ∀ᶠ s in 𝓝[≠] t, read i s ≠ read j s) :
    Function.Injective (fun i => fun s : Ioo T U => read i s.val) ∧
    ∀ a b : ℝ, T ≤ a → a < b → b ≤ U →
      ∃ s ∈ Ioo a b, Function.Injective (fun i => read i s) :=
  ⟨windowRecord read lt sep, fun _ _ ha hab hb => windowSample read sep ha hab hb⟩

local notation "St" => Option (ZMod 5)
local notation "phaseD" => SelectedV7127Phase
local notation "advanceD" => SelectedV7127Split

theorem c60Deadline (i : Bool) :
    (∃ x y : St, x ≠ y ∧ phaseD x = phaseD y ∧
      ∀ w : List Bool, (i :: w).foldl advanceD x = (i :: w).foldl advanceD y) ∧
    (¬ ∃ d : (ZMod 5 × (List Bool → St)) → St,
      ∀ x, d (phaseD x, fun w => (i :: w).foldl advanceD x) = x) ∧
    Function.Injective (fun x : St => (phaseD x, x.isSome)) := by
  obtain ⟨x,y,_,_,ne,h⟩ := reachableCollision
  exact ⟨⟨x,y,ne,h,mergedTail h i⟩,noDelayedDecoder i,retainOneBit⟩

/-- The generator works with an arbitrary local counter, in either orientation. -/
theorem c60Synthesize (count : St → ℕ) (h : count none ≠ count (some 3)) :
    ∃ k : ℕ, Function.Injective (fun x : St => (phaseD x, decide (k ≤ count x))) := by
  obtain ⟨_,k,d⟩ := (cutComplete (fun _ : Unit => count) none (some 3)).mp ⟨(),h⟩
  exact ⟨k, (sensorCriterion (fun x => decide (k ≤ count x))).2 d⟩

open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.Architecture.TwoTruthsReobservationV2
open KUOS.Architecture.TwoTruthsReobservationV3


open KUOS.Architecture.TwoTruthsReobservationV4
open KUOS.Architecture.TwoTruthsReobservationV5
noncomputable section
universe u v w
variable {C : Type u} [Category.{v} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,max u v,w} (LocalizedContext W))
  (hi : ∀ {p q : LocalizedContext W} (f : p ⟶ q), IsIso f)
  (hn : ∀ p, Nonempty (A.Index p)) (c : C)


theorem retryTransport (x y : Subject) (valid spent : Bool) :
    let u := recover W A hi hn c (present W A hi hn c x)
    let v := recover W A hi hn c (present W A hi hn c y)
    retryPair u v valid spent = retryPair x y valid spent ∧
    retryPair u v valid true ≠ true :=
  ⟨etaRetry x y W A hi hn c valid spent, blindRetry W A hi hn c x y valid⟩
end

#print axioms deadlineIff
#print axioms generateCut
#print axioms cutComplete
#print axioms conservativeUpdate
#print axioms synthesisBound
#print axioms hiddenNoGo
#print axioms safeWindow
#print axioms c60Deadline
#print axioms c60Synthesize
#print axioms retryTransport
end KUOS.Architecture.KanshoDeadlineV2
