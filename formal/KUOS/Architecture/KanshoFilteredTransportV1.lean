import KUOS.Architecture.KanshoInductionV3

/-!
Finite filtered recoding of additive observation counters.
Inspired by Monodromy.inj and .surj in openai/math, Family 389,
lean/OAI/NumberTheory/Langlands/Challenges/WeightMonodromy.lean
at a2bbc6fd79ca59f967fa6599169d1e688ca75185.
We use one additive map across nested levels. The original varying powers,
weight theorem and arithmetic hypotheses are not imported or assumed.
Only the observed counters are recoded. Paths and witnesses stay intact.
-/
namespace KUOS.Architecture.KanshoFilteredTransportV1
open KUOS.Architecture.KanshoInductionV3
set_option autoImplicit false

variable {A B X N R : Type} [AddCommGroup A] [AddCommGroup B]
variable (F : ℕ → AddSubgroup A) (G : ℕ → AddSubgroup B) (f : A →+ B)

/-- Reflection on each successive layer detects every kernel element in scope. -/
theorem kernelDescent (base : ∀ a ∈ F 0, a = 0)
    (reflects : ∀ i a, a ∈ F (i+1) → f a ∈ G i → a ∈ F i)
    (n : ℕ) (a : A) (ha : a ∈ F n) (hz : f a = 0) : a = 0 := by
  induction n with
  | zero => exact base a ha
  | succ i ih =>
    exact ih (reflects i a ha (hz.symm ▸ (G i).zero_mem))

/-- No surjectivity or choice of a splitting is required for retention. -/
theorem faithfulAt (base : ∀ a ∈ F 0, a = 0)
    (reflects : ∀ i a, a ∈ F (i+1) → f a ∈ G i → a ∈ F i)
    (n : ℕ) (a b : A) (ha : a ∈ F n) (hb : b ∈ F n)
    (e : f a = f b) : a = b := by
  apply sub_eq_zero.mp
  exact kernelDescent F G f base reflects n (a-b) ((F n).sub_mem ha hb)
    (by rw [map_sub, e, sub_self])

/-- Remove one residual at a time, retaining representatives in the source. -/
theorem liftAt (nested : Monotone F) (base : ∀ b ∈ G 0, b = 0)
    (lift : ∀ i b, b ∈ G (i+1) → ∃ a ∈ F (i+1), b - f a ∈ G i)
    (n : ℕ) (b : B) (hb : b ∈ G n) : ∃ a ∈ F n, f a = b := by
  induction n generalizing b with
  | zero => exact ⟨0, (F 0).zero_mem, (map_zero f).trans (base b hb).symm⟩
  | succ i ih =>
    obtain ⟨a, ha, hr⟩ := lift i b hb
    obtain ⟨c, hc, he⟩ := ih (b - f a) hr
    exact ⟨c+a, (F (i+1)).add_mem (nested (Nat.le_succ i) hc) ha,
      by rw [map_add, he, sub_add_cancel]⟩

theorem uniqueLift (nested : Monotone F) (left : ∀ a ∈ F 0, a = 0)
    (right : ∀ b ∈ G 0, b = 0)
    (reflects : ∀ i a, a ∈ F (i+1) → f a ∈ G i → a ∈ F i)
    (lift : ∀ i b, b ∈ G (i+1) → ∃ a ∈ F (i+1), b - f a ∈ G i)
    (n : ℕ) (b : B) (hb : b ∈ G n) : ∃! a, a ∈ F n ∧ f a = b := by
  obtain ⟨a, ha, he⟩ := liftAt F G f nested right lift n b hb
  exact ⟨a, ⟨ha, he⟩, fun c h => faithfulAt F G f left reflects n c a h.1 ha
    (h.2.trans he.symm)⟩

/-- Transfer all empirical successor and continuation questions on this scope. -/
theorem protectLog (base : ∀ a ∈ F 0, a = 0)
    (reflects : ∀ i a, a ∈ F (i+1) → f a ∈ G i → a ∈ F i)
    (log : X → Set (N × R)) (read : X → A) (n : ℕ) (scope : ∀ x, read x ∈ F n)
    (old : ∀ x y, read x = read y → log x = log y) :
    ∀ q : N × R, ∀ x y, f (read x) = f (read y) → (q ∈ log x ↔ q ∈ log y) := by
  apply (generatedJudgement log (fun x => f (read x))).mp
  intro x y e
  exact old x y (faithfulAt F G f base reflects n _ _ (scope x) (scope y) e)

/-- A nonzero bottom can hide differences even with reflection at every step. -/
theorem blindBottom :
    (∀ _i : ℕ, ∀ a : ℤ, a ∈ (⊤ : AddSubgroup ℤ) →
      (0 : ℤ →+ ℤ) a ∈ (⊥ : AddSubgroup ℤ) → a ∈ (⊤ : AddSubgroup ℤ)) ∧
    ¬ Function.Injective (0 : ℤ →+ ℤ) := by
  exact ⟨fun _ _ h _ => h, fun h => (one_ne_zero : (1 : ℤ) ≠ 0) (h rfl)⟩

#print axioms kernelDescent
#print axioms faithfulAt
#print axioms liftAt
#print axioms uniqueLift
#print axioms protectLog
#print axioms blindBottom
end KUOS.Architecture.KanshoFilteredTransportV1
