import KUOS.Architecture.KanshoBlindV1

/-! Conservative growth of a grammar of observation operators.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoLanguageV2
open KUOS.Architecture.KanshoBlindV1
open KUOS.Architecture.MandalaInclusionV1
set_option autoImplicit false

section
variable {O X : Type}

-- A production wraps a subexpression. Interpretation does not depend on the registry.
theorem langDerive (G H : Set O) (inc : G ⊆ H) (p : List O)
    (ok : ∀ a ∈ p, a ∈ G) : ∀ a ∈ p, a ∈ H :=
  fun a ha => inc (ok a ha)

theorem langBirth (G : Set O) (a : O) (fresh : a ∉ G) (p : List O)
    (ok : ∀ b ∈ p, b ∈ G) :
    (∀ b ∈ a :: p, b ∈ insert a G) ∧ ¬ (∀ b ∈ a :: p, b ∈ G) := by
  constructor
  · intro b hb
    rcases List.mem_cons.mp hb with rfl | h
    · exact Set.mem_insert _ _
    · exact Set.mem_insert_of_mem _ (ok b h)
  · exact fun h => fresh (h a (List.mem_cons_self ..))

theorem langConservative (old new : O → (X → Bool) → X → Bool)
    (p : List O) (base : X → Bool) (agree : ∀ a ∈ p, old a = new a) :
    p.foldr old base = p.foldr new base := by
  induction p with
  | nil => rfl
  | cons a p ih =>
    have h : old a = new a := agree a (List.mem_cons_self ..)
    have t := ih (fun b hb => agree b (List.mem_cons_of_mem a hb))
    rw [List.foldr_cons, List.foldr_cons, h, t]

theorem langRetain (bank grown : Set O) (inc : bank ⊆ grown)
    (read : O → X → Bool) (x y : X)
    (hit : ∃ a ∈ bank, read a x ≠ read a y) :
    ∃ a ∈ grown, read a x ≠ read a y := by
  obtain ⟨a, ha, d⟩ := hit
  exact ⟨a, inc ha, d⟩

theorem langHistory (banks : ℕ → Set O) (grow : ∀ i, banks i ⊆ banks (i+1))
    {i j : ℕ} (h : i ≤ j) (read : O → X → Bool) (x y : X)
    (hit : ∃ a ∈ banks i, read a x ≠ read a y) :
    ∃ a ∈ banks j, read a x ≠ read a y :=
  langRetain _ _ (monotone_nat_of_le_succ grow h) read x y hit

theorem langCapacity [DecidableEq O] (bank : Finset O) (a : O)
    (fresh : a ∉ bank) : bank.card < (insert a bank).card := by
  rw [Finset.card_insert_of_notMem fresh]
  exact Nat.lt_succ_self _

theorem langWitness (read : O → X → Bool) (x y : X) (old : Set O)
    (same : ∀ i ∈ old, read i x = read i y) (count : X → ℕ)
    (more : count x < count y) (a : O)
    (spec : ∀ z, read a z = decide (count x + 1 ≤ count z)) :
    a ∉ old ∧ read a x ≠ read a y := by
  have d : read a x ≠ read a y := by
    have h : count x + 1 ≤ count y := more
    rw [spec x, spec y, decide_eq_true h]
    exact fun e => (Nat.not_succ_le_self _) (of_decide_eq_true e)
  exact ⟨blindNovel read x y old same a d, d⟩

theorem langNoGo (read : O → X → Bool) (x y : X)
    (same : ∀ a, read a x = read a y) (f : (O → Bool) → Bool) :
    f (fun a => read a x) = f (fun a => read a y) :=
  blindNoGo read x y same f
end

-- No single existential membership test on arbitrary Boolean sets can express
-- the presence of both symbols. This does not exclude combinations of tests.
theorem langBeyond :
    ¬ ∃ p : Bool → Prop, ∀ s : Set Bool, (∃ b ∈ s, p b) ↔ true ∈ s ∧ false ∈ s := by
  rintro ⟨p, h⟩
  obtain ⟨b, _, hb⟩ := (h Set.univ).mpr ⟨Set.mem_univ _, Set.mem_univ _⟩
  have hs := (h {b}).mp ⟨b, Set.mem_singleton _, hb⟩
  exact Bool.noConfusion ((Set.mem_singleton_iff.mp hs.1).trans
    (Set.mem_singleton_iff.mp hs.2).symm)

theorem langProgress {D : Type} (step : Finset D → Finset D)
    (keep : ∀ s, step s ⊆ s)
    (gain : ∀ s : Finset D, s ≠ ∅ → ∃ d ∈ s, d ∉ step s)
    (s : Finset D) :
    NoTrap step {∅} ∧ ∃ k ≤ s.card, step^[k] s = ∅ :=
  ⟨(blindInclusion step keep gain).1, blindBound step keep gain s⟩

#print axioms langDerive
#print axioms langBirth
#print axioms langConservative
#print axioms langRetain
#print axioms langHistory
#print axioms langCapacity
#print axioms langWitness
#print axioms langNoGo
#print axioms langBeyond
#print axioms langProgress
end KUOS.Architecture.KanshoLanguageV2
