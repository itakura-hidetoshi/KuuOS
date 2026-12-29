import KUOS.Architecture.MandalaInclusionV1
import KUOS.Architecture.TwoTruthsReobservationV5

/-! Finite witness repair in the observational core. No deployment authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.KanshoBlindV1
open KUOS.Architecture.MandalaInclusionV1
set_option autoImplicit false

section
variable {X I Y : Type} (read : I → X → Y) (x y : X)

theorem blindNoGo (same : ∀ i, read i x = read i y)
    {Z : Type} (post : (I → Y) → Z) :
    post (fun i => read i x) = post (fun i => read i y) :=
  congrArg post (funext same)

theorem blindDynamics :
    ¬ ∃ f : Fin 5 × Fin 64 → Fin 5 × Fin 64, ∀ n, f (readPair n) = readPair (n/2) := by
  rintro ⟨f, h⟩
  exact halfObstruction.2 ((h 2).symm.trans ((congrArg f halfObstruction.1).trans (h 322)))

theorem blindNovel (old : Set I) (same : ∀ i ∈ old, read i x = read i y)
    (i : I) (diff : read i x ≠ read i y) : i ∉ old :=
  fun hi => diff (same i hi)

-- Generalize a path token by a projection. Reject collisions on the other side.
theorem blindRule {W P : Type} (project : W → P) (left right : Set W)
    (w : W) (present : w ∈ left) (safe : ∀ v ∈ right, project v ≠ project w) :
    project w ∈ project '' left ∧ project w ∉ project '' right := by
  refine ⟨⟨w, present, rfl⟩, ?_⟩
  rintro ⟨v, hv, e⟩
  exact safe v hv e

theorem blindCollision {W P : Type} (project : W → P) (right : Set W)
    (w : W) : project w ∉ project '' right ↔ ∀ v ∈ right, project v ≠ project w := by
  constructor
  · exact fun h v hv e => h ⟨v, hv, e⟩
  · rintro h ⟨v, hv, e⟩
    exact h v hv e
end

section
variable {D : Type} (step : Finset D → Finset D)
    (keep : ∀ s, step s ⊆ s)
    (gain : ∀ s : Finset D, s ≠ ∅ → ∃ d ∈ s, d ∉ step s)
include keep gain

theorem blindRank (s : Finset D) (h : s ≠ ∅) : (step s).card < s.card := by
  obtain ⟨d, hd, miss⟩ := gain s h
  exact Finset.card_lt_card ⟨keep s, fun sub => miss (sub hd)⟩

theorem blindBound (s : Finset D) : ∃ k ≤ s.card, step^[k] s = ∅ := by
  exact boundedHit step {∅} Finset.card (blindRank step keep gain) s.card s le_rfl

theorem blindInclusion : NoTrap step {∅} ∧ Covered step {∅} := by
  have r : Ranked step {∅} := ⟨Finset.card, blindRank step keep gain⟩
  exact ⟨(inclusionIff step {∅}).2.1.mpr r, (rankIff step {∅}).mp r⟩
end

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


theorem blindRetry (x y : Subject) (valid : Bool) :
    retryPair (recover W A hi hn c (present W A hi hn c x))
      (recover W A hi hn c (present W A hi hn c y)) valid true ≠ true := by
  rw [etaRetry x y W A hi hn c valid true]
  exact retryOnce x y valid
end
#print axioms blindNoGo
#print axioms blindDynamics
#print axioms blindNovel
#print axioms blindRule
#print axioms blindCollision
#print axioms blindRank
#print axioms blindBound
#print axioms blindInclusion
#print axioms blindRetry
end KUOS.Architecture.KanshoBlindV1
