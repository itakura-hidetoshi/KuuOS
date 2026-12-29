import KUOS.Architecture.DependentOriginationEtaV209

/-!
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

One-sided tests for actual DO observations. Proof patterns only:
* leanprover-community/riemann-hypothesis cd181234705059a5719c24808d66945e79a23cab
  src/New/Main.lean (New.zeros_on_line)
* openai/math 0364b3e06d1c3b91010358658966a9ae79491f15
  lean/OAI/NumberTheory/ExtendedRiemannHypothesis/Comparison/CriticalLine.lean
  (critical_line_of_comparison)
No analytic result is an input. The choice of test and the estimates remain obligations.
-/
namespace KUOS.Architecture.DependentOriginationEtaV209Comparison
open KUOS.Architecture.DependentOriginationEtaV209
set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 2400000
universe u w

/-- A test can have different admissible experiments at different stages. -/
structure Test where
  active : ℕ → Prop
  allowed : ℕ → ℕ → Prop
  gain : ℕ → ℕ → ℕ
#print axioms Test

def Recurs (T : Test) : Prop := ∀ N, ∃ s ≥ N, T.active s
#print axioms Recurs

def Capped (T : Test) : Prop :=
  ∃ B N : ℕ, ∀ s ≥ N, T.active s → ∀ e, T.allowed s e → T.gain s e ≤ B
#print axioms Capped

def Builds (T : Test) : Prop :=
  ∀ R : ℕ, ∃ N : ℕ, ∀ s ≥ N, ∃ e, T.allowed s e ∧ R ≤ T.gain s e
#print axioms Builds

theorem stops (T : Test) (cap : Capped T) (build : Builds T) :
    ∃ N, ∀ s ≥ N, ¬ T.active s := by
  obtain ⟨B,M,h⟩ := cap
  obtain ⟨N,k⟩ := build (B+1)
  refine ⟨max M N, fun s hs a => ?_⟩
  obtain ⟨e,he,lo⟩ := k s (le_trans (le_max_right M N) hs)
  exact (Nat.not_succ_le_self B) (le_trans lo (h s (le_trans (le_max_left M N) hs) a e he))
#print axioms stops

theorem incompatible (T : Test) (often : Recurs T) (cap : Capped T) (build : Builds T) :
    False := by
  obtain ⟨N,h⟩ := stops T cap build
  obtain ⟨s,hs,a⟩ := often N
  exact h s hs a
#print axioms incompatible

/-- Separate cofinal subsequences do not suffice, even with all experiments allowed. -/
theorem separateStages :
    ∃ T : Test, Recurs T ∧ Capped T ∧
      (∀ R N : ℕ, ∃ s ≥ N, ∃ e, T.allowed s e ∧ R ≤ T.gain s e) ∧ ¬ Builds T := by
  let T : Test := ⟨fun s => s % 2 = 0, fun _ _ => True,
    fun s _ => if s % 2 = 0 then 0 else s⟩
  have a : Recurs T := by
    intro N
    refine ⟨2*N, by omega, ?_⟩
    change 2*N % 2 = 0
    omega
  have c : Capped T := by
    refine ⟨0,0,?_⟩
    intro s _ hs e _
    change s % 2 = 0 at hs
    change (if s % 2 = 0 then 0 else s) ≤ 0
    rw [if_pos hs]
  refine ⟨T,a,c,?_,incompatible T a c⟩
  intro R N
  let s := 2*(N+R)+1
  have odd : s % 2 ≠ 0 := by unfold s; omega
  refine ⟨s,by unfold s; omega,0,trivial,?_⟩
  change R ≤ if s % 2 = 0 then 0 else s
  rw [if_neg odd]
  unfold s
  omega
#print axioms separateStages

section Reflection
variable {X : Type*} {G : X → Type*} [∀ x, Group (G x)] (v : ∀ x, G x)

/-- Only the selected side needs tests. No inverse to a transport is required. -/
theorem oneSide (side : X → Prop)
    (move : ∀ x, ¬ side x → ∃ y, side y ∧ ∃ p : G x →* G y,
      Function.Injective p ∧ p (v x) = v y) :
    (∀ x, v x = 1) ↔ ∀ x, side x → v x = 1 := by
  refine ⟨fun h x _ => h x, ?_⟩
  intro h x
  by_cases a : side x
  · exact h x a
  obtain ⟨y,b,p,inj,e⟩ := move x a
  exact inj (e.trans ((h y b).trans (map_one p).symm))
#print axioms oneSide

theorem compareSide (side : X → Prop)
    (move : ∀ x, ¬ side x → ∃ y, side y ∧ ∃ p : G x →* G y,
      Function.Injective p ∧ p (v x) = v y)
    (tests : ∀ x, side x → ∀ n : ℕ, 0 < n → primitive209 (v x ^ n) →
      ∃ T : Test, (v x ^ n ≠ 1 → Recurs T) ∧ Capped T ∧ Builds T) :
    ∀ x, v x = 1 := by
  apply (oneSide v side move).mpr
  intro x hx
  apply (simple209 (v x)).mpr
  intro n hn hp
  obtain ⟨T,a,c,b⟩ := tests x hx n hn hp
  by_contra ne
  exact incompatible T (a ne) c b
#print axioms compareSide
end Reflection

open CategoryTheory
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV188
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
set_option backward.isDefEq.respectTransparency true

theorem pentCompare (side : Sample209 hc f i j → Prop)
    (move : ∀ x, ¬ side x → ∃ y, side y ∧ ∃ p : fiber209 hc f x →* fiber209 hc f y,
      Function.Injective p ∧ p (value209 hc f x) = value209 hc f y)
    (tests : ∀ x, side x → ∀ n : ℕ, 0 < n → primitive209 (value209 hc f x ^ n) →
      ∃ T : Test, (value209 hc f x ^ n ≠ 1 → Recurs T) ∧ Capped T ∧ Builds T) :
    pent188 hc f i j :=
  (observe209 hc f).mpr (compareSide (value209 hc f) side move tests)
#print axioms pentCompare

end KUOS.Architecture.DependentOriginationEtaV209Comparison
