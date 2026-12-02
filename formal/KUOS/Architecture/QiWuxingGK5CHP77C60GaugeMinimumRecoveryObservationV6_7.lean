import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6

/-!
Qi v6.07 R1: exact minimum recovery observation boundary.
Close the finite-coordinate investigation using the existing typed
completion and fiber theorems. This is a worst-case fixed-set result,
with explicit zero-transcript obstructions, not a universal adaptive
policy, probability law, or a C60 higher-cell construction.
-/

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uSite

namespace KUOS.Architecture.WuxingPentagonUnified
namespace FivefoldP77FiniteRefinement
namespace PentagonAdjoinedSixCell

open scoped BigOperators

variable {A : Type uSite} [Fintype A] [DecidableEq A]

def selectedV607Recovers (O P : Finset A) (g : A → Nat) (N : Nat) : Prop :=
  ∀ f q : A → Nat, selectedV604Completion O g N f →
    selectedV604Completion O g N q →
    (∀ y ∈ P, f y = q y) → f = q

theorem selectedV607Missing_balance (O P : Finset A) (hOP : O ⊆ P) :
    (selectedV604Missing O).card =
      (selectedV604Missing P).card + (P \ O).card := by
  have ho := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ O)
  have hp := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ P)
  have hd := Finset.card_sdiff_add_card_eq_card hOP
  change (selectedV604Missing O).card + O.card = Fintype.card A at ho
  change (selectedV604Missing P).card + P.card = Fintype.card A at hp
  omega

theorem selectedV607ZeroTranscript_obstruction (O P : Finset A) (g : A → Nat)
    (N : Nat) (hOP : O ⊆ P) (hlt : selectedV604ObservedSum O g < N)
    (a b : A) (ha : a ∉ P) (hb : b ∉ P) (hne : a ≠ b) :
    ∃ f q : A → Nat, selectedV604Completion O g N f ∧
      selectedV604Completion O g N q ∧
      (∀ y ∈ P, f y = q y) ∧
      (∀ y ∈ P \ O, f y = 0 ∧ q y = 0) ∧ f ≠ q := by
  have hao : a ∉ O := fun h => ha (hOP h)
  have hbo : b ∉ O := fun h => hb (hOP h)
  let B := N - selectedV604ObservedSum O g
  let f := selectedV604Fill O g (selectedV604Deposit a B)
  let q := selectedV604Fill O g (selectedV604Deposit b B)
  refine ⟨f, q,
    selectedV604Deposit_completion O g N (Nat.le_of_lt hlt) a hao,
    selectedV604Deposit_completion O g N (Nat.le_of_lt hlt) b hbo, ?_, ?_, ?_⟩
  · intro y hy
    have hya : y ≠ a := fun h => ha (h ▸ hy)
    have hyb : y ≠ b := fun h => hb (h ▸ hy)
    by_cases hyo : y ∈ O
    · simp [f, q, selectedV604Fill, hyo]
    · simp [f, q, selectedV604Fill, selectedV604Deposit, hyo, hya, hyb]
  · intro y hy
    have hp := (Finset.mem_sdiff.mp hy).1
    have hyo := (Finset.mem_sdiff.mp hy).2
    have hya : y ≠ a := fun h => ha (h ▸ hp)
    have hyb : y ≠ b := fun h => hb (h ▸ hp)
    simp [f, q, selectedV604Fill, selectedV604Deposit, hyo, hya, hyb]
  · intro he
    have hv : f a = q a := congrFun he a
    have hB : B = 0 := by
      simpa [f, q, selectedV604Fill, selectedV604Deposit, hao, hne] using hv
    change N - selectedV604ObservedSum O g = 0 at hB
    omega

theorem selectedV607Recovers_iff (O P : Finset A) (g : A → Nat) (N : Nat)
    (hOP : O ⊆ P) (hle : selectedV604ObservedSum O g ≤ N) :
    selectedV607Recovers O P g N ↔
      N = selectedV604ObservedSum O g ∨ (selectedV604Missing P).card ≤ 1 := by
  constructor
  · intro hr
    by_cases hz : N = selectedV604ObservedSum O g
    · exact Or.inl hz
    · right
      by_contra hn
      have hc : 1 < (selectedV604Missing P).card := by omega
      obtain ⟨a, ha, b, hb, hne⟩ := Finset.one_lt_card.mp hc
      obtain ⟨f, q, hf, hq, hp, _, hne'⟩ :=
        selectedV607ZeroTranscript_obstruction O P g N hOP
          (by omega) a b ((selectedV604MemMissing_iff P a).mp ha)
          ((selectedV604MemMissing_iff P b).mp hb) hne
      exact hne' (hr f q hf hq hp)
  · intro hr f q hf hq hp
    rcases hr with hz | hc
    · exact selectedV604Completion_eq_zero O g N hz f q hf hq
    · have hs : ∀ a b : A, a ∉ P → b ∉ P → a = b := by
        intro a b ha hb
        exact (Finset.card_le_one.mp hc) a ((selectedV604MemMissing_iff P a).mpr ha)
          b ((selectedV604MemMissing_iff P b).mpr hb)
      have hf' : selectedV604Completion P f N f := ⟨fun _ _ => rfl, hf.2⟩
      have hq' : selectedV604Completion P f N q :=
        ⟨fun y hy => (hp y hy).symm, hq.2⟩
      exact selectedV604Completion_eq_singleMissing P f N hs f q hf' hq'

theorem selectedV607Stop_iff (O : Finset A) (g : A → Nat) (N : Nat)
    (f : selectedV605Fiber O g N) :
    (∃! q : A → Nat, selectedV604Completion O g N q) ↔
      N = selectedV604ObservedSum O g ∨ (selectedV604Missing O).card ≤ 1 := by
  rw [selectedV604ExistsUnique_iff]
  have he := (selectedV604Exists_iff O g N).mp ⟨f.val, f.property⟩
  constructor
  · intro h
    rcases h.2.2 with hz | hs
    · exact Or.inl hz
    · right
      apply Finset.card_le_one.mpr
      intro a ha b hb
      exact hs a b ((selectedV604MemMissing_iff O a).mp ha)
        ((selectedV604MemMissing_iff O b).mp hb)
  · intro h
    refine ⟨he.1, he.2, ?_⟩
    rcases h with hz | hc
    · exact Or.inl hz
    · right
      intro a b ha hb
      exact (Finset.card_le_one.mp hc) a ((selectedV604MemMissing_iff O a).mpr ha)
        b ((selectedV604MemMissing_iff O b).mpr hb)

def selectedV607Minimum (O : Finset A) (g : A → Nat) (N : Nat) : Nat :=
  if N = selectedV604ObservedSum O g then 0 else (selectedV604Missing O).card - 1

theorem selectedV607Minimum_lower (O P : Finset A) (g : A → Nat) (N : Nat)
    (hOP : O ⊆ P) (hle : selectedV604ObservedSum O g ≤ N)
    (hr : selectedV607Recovers O P g N) :
    selectedV607Minimum O g N ≤ (P \ O).card := by
  unfold selectedV607Minimum
  rcases (selectedV607Recovers_iff O P g N hOP hle).mp hr with hz | hc
  · simp [hz]
  · by_cases hz : N = selectedV604ObservedSum O g
    · simp [hz]
    · rw [if_neg hz]
      have hb := selectedV607Missing_balance O P hOP
      omega

theorem selectedV607Missing_erase_univ (a : A) :
    selectedV604Missing (Finset.univ.erase a) = {a} := by
  ext y
  simp [selectedV604Missing, Finset.mem_erase]

theorem selectedV607Minimum_attained (O : Finset A) (g : A → Nat) (N : Nat)
    (f : selectedV605Fiber O g N) :
    ∃ P : Finset A, O ⊆ P ∧ selectedV607Recovers O P g N ∧
      (P \ O).card = selectedV607Minimum O g N := by
  have he := (selectedV604Exists_iff O g N).mp ⟨f.val, f.property⟩
  by_cases hz : N = selectedV604ObservedSum O g
  · have hOO : O ⊆ O := by
      intro y hy
      exact hy
    refine ⟨O, hOO, ?_, ?_⟩
    · exact (selectedV607Recovers_iff O O g N hOO he.1).mpr (Or.inl hz)
    · simp [selectedV607Minimum, hz]
  · obtain ⟨a, ha⟩ := he.2.resolve_left hz
    let P : Finset A := Finset.univ.erase a
    have hOP : O ⊆ P := by
      intro y hy
      exact Finset.mem_erase.mpr ⟨fun h => ha (h ▸ hy), Finset.mem_univ y⟩
    have hm : (selectedV604Missing P).card = 1 := by
      change (selectedV604Missing (Finset.univ.erase a)).card = 1
      rw [selectedV607Missing_erase_univ]
      simp
    refine ⟨P, hOP, (selectedV607Recovers_iff O P g N hOP he.1).mpr (Or.inr (by omega)), ?_⟩
    have hb := selectedV607Missing_balance O P hOP
    unfold selectedV607Minimum
    rw [if_neg hz]
    omega

theorem selectedV607Minimum_exact (O : Finset A) (g : A → Nat) (N : Nat)
    (f : selectedV605Fiber O g N) (r : Nat) :
    (∃ P : Finset A, O ⊆ P ∧ selectedV607Recovers O P g N ∧ (P \ O).card ≤ r) ↔
      selectedV607Minimum O g N ≤ r := by
  constructor
  · rintro ⟨P, hOP, hr, hc⟩
    exact (selectedV607Minimum_lower O P g N hOP
      (selectedV606Observed_le O g N f) hr).trans hc
  · intro h
    obtain ⟨P, hOP, hr, hc⟩ := selectedV607Minimum_attained O g N f
    refine ⟨P, hOP, hr, ?_⟩
    rw [hc]
    exact h

#print axioms selectedV607Recovers
#print axioms selectedV607Missing_balance
#print axioms selectedV607ZeroTranscript_obstruction
#print axioms selectedV607Recovers_iff
#print axioms selectedV607Stop_iff
#print axioms selectedV607Minimum
#print axioms selectedV607Minimum_lower
#print axioms selectedV607Missing_erase_univ
#print axioms selectedV607Minimum_attained
#print axioms selectedV607Minimum_exact

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
