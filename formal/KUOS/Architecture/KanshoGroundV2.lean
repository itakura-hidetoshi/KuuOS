import KUOS.Architecture.KanshoGroundV1

/-! Fixed-rule withdrawal and cost-preserving replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoGroundV2
open KUOS.Architecture.KanshoGroundV1
open KUOS.Architecture.MandalaInclusionV1
set_option autoImplicit false
variable {P : Type} (r : P → Set P → Prop) (old fresh a : Set P)

-- a contains the deletions and is forward closed through every rule body.
def Cone : Prop :=
  (∀ p ∈ old, p ∉ fresh → p ∈ a) ∧
  ∀ q t, r q t → ∀ p ∈ t, p ∈ a → q ∈ a

def Patch : Set P :=
  Ground (fun q t => q ∈ a ∧ r q t) (fresh ∪ (Ground r old \ a))

theorem outside (h : Cone r old fresh a) :
    Ground r old \ a ⊆ Ground r fresh := by
  classical
  intro p hp
  have aux : Stable r (Ground r fresh ∪ a) := by
    intro q t ht sub
    by_cases e : q ∈ a
    · exact Or.inr e
    left
    apply closed r fresh q t ht
    intro x hx
    exact (sub hx).resolve_right (fun ha => e (h.2 q t ht x hx ha))
  have inc : old ⊆ Ground r fresh ∪ a := by
    intro x hx
    by_cases e : x ∈ fresh
    · exact Or.inl (seed r fresh e)
    · exact Or.inr (h.1 x hx e)
  exact (hp.1 _ inc aux).resolve_right hp.2

theorem patchExact (del : fresh ⊆ old) (h : Cone r old fresh a) :
    Patch r old fresh a = Ground r fresh := by
  classical
  let s := fresh ∪ (Ground r old \ a)
  let u : P → Set P → Prop := fun q t => q ∈ a ∧ r q t
  have sub : Ground u s ⊆ Ground r fresh := by
    intro p d
    exact d _ (Set.union_subset (seed r fresh) (outside r old fresh a h))
      (fun q t e => closed r fresh q t e.2)
  refine Set.Subset.antisymm sub ?_
  intro p d
  apply d (Ground u s) (fun _ hx => seed u s (Or.inl hx))
  intro q t ht ok
  by_cases e : q ∈ a
  · exact closed u s q t ⟨e,ht⟩ ok
  · have prev : q ∈ Ground r old :=
      closed r old q t ht (fun _ hx => grow r fresh del (sub (ok hx)))
    exact seed u s (Or.inr ⟨prev,e⟩)

-- Any frontier cut may be expanded, so long as every replacement is grounded.
theorem splice (t : Set P) (q : P) (d : q ∈ Ground r t)
    (cut : t ⊆ Ground r fresh) : q ∈ Ground r fresh :=
  d _ cut (closed r fresh)

theorem mustTouch (t : Set P) (q : P) (d : q ∈ Ground r t)
    (miss : q ∉ Ground r fresh) : ∃ x ∈ t, x ∉ Ground r fresh := by
  classical
  by_contra bad
  apply miss
  apply splice r fresh t q d
  intro x hx
  exact Classical.byContradiction fun e => bad ⟨x,hx,e⟩

theorem removedCause (q : P) (d : q ∈ Ground r old)
    (miss : q ∉ Ground r fresh) : ∃ x ∈ old, x ∉ fresh := by
  obtain ⟨x,hx,m⟩ := mustTouch r fresh old q d miss
  exact ⟨x,hx,fun e => m (seed r fresh e)⟩

-- A cost is attached to a verified success, not a proposal. Retain all paths.
def Wins (w : P → ℕ → Prop) (p : P) (b : ℕ) : Prop :=
  ∃ k ≤ b, w p k

theorem allBudgets (u v : P → ℕ → Prop) :
    (∀ p b, Wins u p b → Wins v p b) ↔
      ∀ p k, u p k → ∃ j ≤ k, v p j := by
  constructor
  · exact fun h p k hk => h p k ⟨k,le_rfl,hk⟩
  · rintro h p b ⟨k,hk,e⟩
    obtain ⟨j,hj,g⟩ := h p k e
    exact ⟨j,le_trans hj hk,g⟩

theorem paidReplay (u v : P → ℕ → Prop) (fee : ℕ)
    (h : ∀ p k, u p k → ∃ j, fee + j ≤ k ∧ v p j) (p : P) (b : ℕ)
    (d : Wins u p b) : ∃ j, fee + j ≤ b ∧ v p j := by
  obtain ⟨k,hk,e⟩ := d
  obtain ⟨j,hj,g⟩ := h p k e
  exact ⟨j,le_trans hj hk,g⟩

theorem noSlack (fee k : ℕ) (pos : 0 < fee) : ¬ fee + k ≤ k := by omega

-- A prefix is safe to replace if it costs no more and retains every fact.
variable (step : P → Set P → Set P)
def run : List P → Set P → Set P
  | [], s => s
  | x :: xs, s => run xs (step x s)

theorem suffixMono (mono : ∀ x, Monotone (step x)) (xs : List P)
    {s t : Set P} (h : s ⊆ t) : run step xs s ⊆ run step xs t := by
  induction xs generalizing s t with
  | nil => exact h
  | cons x xs ih => exact ih (mono x h)

theorem replacePrefix (mono : ∀ x, Monotone (step x))
    (s t : Set P) (h : s ⊆ t) (xs : List P) (fee preCost postCost budget : ℕ)
    (charged : fee + postCost ≤ preCost) (fits : preCost + xs.length ≤ budget) :
    fee + postCost + xs.length ≤ budget ∧ run step xs s ⊆ run step xs t :=
  ⟨by omega, suffixMono step mono xs h⟩

theorem exactObservation {k : Nat} (F : (Fin k → Bool) → List Bool)
    (D : Finset (Fin k)) (h : KUOS.Architecture.TwoTruthsReobservationV12.required F ⊆ D)
    (x y : Fin k → Bool) (diff : F x ≠ F y) :
    ∃ i ∈ D, x i ≠ y i := by
  classical
  by_contra bad
  exact diff (slice F D h x y (fun i hi => Classical.byContradiction
    (fun e => bad ⟨i,hi,e⟩)))

theorem generateFeature {X : Type} (f : X → ℕ) (x y : X) (h : f x < f y) :
    ∃ b : ℕ, decide (b ≤ f x) ≠ decide (b ≤ f y) := by
  refine ⟨f x + 1, ?_⟩
  rw [decide_eq_true (show f x + 1 ≤ f y from h)]
  exact fun e => Nat.not_succ_le_self _ (of_decide_eq_true e)

theorem localFrame (a b : Fin 5 ≃ Fin 5) (p : Fin 5) (w : Fin 64) :
    ∃! n : ℕ, n < 320 ∧ n % 5 = (b (a.symm p)).val ∧ n % 64 = w.val :=
  uniquePair _ _

theorem aliasNoGo :
    ¬ ∃ f : Fin 5 × Fin 64 → Fin 5 × Fin 64,
      ∀ n : ℕ, f (readPair n) = readPair (n/2) := by
  rintro ⟨f,h⟩
  exact halfObstruction.2 ((h 2).symm.trans
    ((congrArg f halfObstruction.1).trans (h 322)))

#print axioms outside
#print axioms patchExact
#print axioms splice
#print axioms mustTouch
#print axioms removedCause
#print axioms allBudgets
#print axioms paidReplay
#print axioms noSlack
#print axioms suffixMono
#print axioms replacePrefix
#print axioms exactObservation
#print axioms generateFeature
#print axioms localFrame
#print axioms aliasNoGo
end KUOS.Architecture.KanshoGroundV2
