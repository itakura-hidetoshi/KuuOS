import KUOS.Architecture.QiC60KanV7_248
import KUOS.Architecture.QiC60PhaseMemoryV7_127
import Mathlib

/-!
Observable branching and the deadline for retaining a witness.
Inspired by openai/math a2bbc6fd79ca59f967fa6599169d1e688ca75185,
lean/ComparatorChallenges/CauchyHorizonBranching.lean, BranchObservation.
The boundary profile and the post-crossing reading are separate inputs.
We use the punctured-neighbourhood hypothesis only for chosen valid axes.
No gravitational equations or existence of extensions are assumed for C60.
-/
namespace KUOS.Architecture.KanshoBranchV1
open Filter Topology Set
open KUOS.Architecture.QiC60SharedEdgeV7127
set_option autoImplicit false

variable {B J Y S : Type}

/-- Even the whole profile, e.g. every order on every matching axis, can fail. -/
theorem profileObstruction (jet : B → J → Y) {i j : B}
    (hne : i ≠ j) (same : ∀ k, jet i k = jet j k) :
    ¬ ∃ decode : (J → Y) → B, Function.LeftInverse decode jet := by
  rintro ⟨d, hd⟩
  exact hne (hd.injective (funext same))

/-- A common observation time for a finite family. No uniform bound over
an infinite family is inferred from pairwise separation. -/
theorem simultaneous [Finite B] (L : Filter S) (read : B → S → Y)
    (sep : ∀ i j, i ≠ j → ∀ᶠ s in L, read i s ≠ read j s) :
    ∀ᶠ s in L, Function.Injective (fun i => read i s) := by
  have h : ∀ᶠ s in L, ∀ i j, i ≠ j → read i s ≠ read j s := by
    refine eventually_all.mpr fun i => eventually_all.mpr fun j => ?_
    by_cases e : i = j
    · exact Eventually.of_forall fun _ hij => (hij e).elim
    · exact (sep i j e).mono fun _ hne _ => hne
  exact h.mono fun _ hs i j eq => by
    by_contra ne
    exact hs i j ne eq

/-- Punctured separation gives one simultaneous sample in every open
subwindow, without claiming that every sampling time works. -/
theorem windowSample [Finite B] (read : B → ℝ → Y) {T U : ℝ}
    (sep : ∀ i j, i ≠ j → ∀ t ∈ Ioo T U,
      ∀ᶠ s in 𝓝[≠] t, read i s ≠ read j s)
    {a b : ℝ} (ha : T ≤ a) (hab : a < b) (hb : b ≤ U) :
    ∃ s ∈ Ioo a b, Function.Injective (fun i => read i s) := by
  obtain ⟨t, hat, htb⟩ := exists_between hab
  have ht : t ∈ Ioo T U := ⟨ha.trans_lt hat, htb.trans_le hb⟩
  have hw : ∀ᶠ s in 𝓝[≠] t, s ∈ Ioo a b :=
    mem_nhdsWithin_of_mem_nhds (Ioo_mem_nhds hat htb)
  exact (hw.and (simultaneous (𝓝[≠] t) read
    (fun i j h => sep i j h t ht))).exists

/-- An arbitrary family can use the entire restricted record. -/
theorem windowRecord (read : B → ℝ → Y) {T U : ℝ} (lt : T < U)
    (sep : ∀ i j, i ≠ j → ∀ t ∈ Ioo T U,
      ∀ᶠ s in 𝓝[≠] t, read i s ≠ read j s) :
    Function.Injective (fun i => fun s : Ioo T U => read i s.val) := by
  intro i j eq
  by_contra ne
  obtain ⟨t, h₁, h₂⟩ := exists_between lt
  have hw : ∀ᶠ s in 𝓝[≠] t, s ∈ Ioo T U :=
    mem_nhdsWithin_of_mem_nhds (Ioo_mem_nhds h₁ h₂)
  obtain ⟨s, hs, diff⟩ := (hw.and (sep i j ne t ⟨h₁,h₂⟩)).exists
  exact diff (congrFun eq ⟨s,hs⟩)

local notation "P" => SelectedV7127Phase
local notation "stepB" => SelectedV7127Split
local notation "StateB" => Option (ZMod 5)

/-- The two histories are reachable in the original six-state model. -/
theorem reachableCollision :
    ∃ x y : StateB, x = stepB (stepB (some 0) false) true ∧
      y = stepB (stepB (some 0) true) false ∧ x ≠ y ∧ P x = P y := by
  refine ⟨_, _, rfl, rfl, selectedV7127Sharp.2.2.2.2, ?_⟩
  decide

/-- The first common input erases the difference before any later probe. -/
theorem mergedTail {x y : StateB} (h : P x = P y) (i : Bool) (w : List Bool) :
    (i :: w).foldl stepB x = (i :: w).foldl stepB y := by
  have e : stepB x i = stepB y i := by
    unfold SelectedV7127Split
    rw [h]
  exact congrArg (fun z => w.foldl stepB z) e

theorem noDelayedDecoder (i : Bool) :
    ¬ ∃ d : (ZMod 5 × (List Bool → StateB)) → StateB,
      ∀ x, d (P x, fun w => (i :: w).foldl stepB x) = x := by
  obtain ⟨x,y,_,_,ne,h⟩ := reachableCollision
  rintro ⟨d,hd⟩
  apply ne
  exact (hd x).symm.trans ((congrArg d (Prod.ext h
    (funext (mergedTail h i)))).trans (hd y))

/-- Exact criterion for any extra observation, localized to the sole
ambiguous fibre of this model. -/
theorem sensorCriterion (tag : StateB → Y) :
    Function.Injective (fun x => (P x, tag x)) ↔ tag none ≠ tag (some 3) := by
  constructor
  · intro h e
    have bad : (none : StateB) = some 3 := h (Prod.ext rfl e)
    cases bad
  · intro h x y e
    have a : P x = P y := congrArg Prod.fst e
    have b : tag x = tag y := congrArg Prod.snd e
    cases x <;> cases y
    · rfl
    · exact (h (b.trans (congrArg (fun z => tag (some z)) a.symm))).elim
    · exact (h (b.symm.trans (congrArg (fun z => tag (some z)) a))).elim
    · exact congrArg some a

theorem retainOneBit :
    Function.Injective (fun x : StateB => (P x, x.isSome)) :=
  (sensorCriterion Option.isSome).2 (by decide)

#print axioms profileObstruction
#print axioms simultaneous
#print axioms windowSample
#print axioms windowRecord
#print axioms reachableCollision
#print axioms mergedTail
#print axioms noDelayedDecoder
#print axioms sensorCriterion
#print axioms retainOneBit
end KUOS.Architecture.KanshoBranchV1
