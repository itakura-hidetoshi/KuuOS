import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeInfiniteFiberV6_0

/-!
Qi v6.01 R1 candidate: exact outer-reverse decomposition, invariant
factorization, and a residual infinite fiber at fixed outer depth.
Reuses the actual v5.88 grammar, v5.98 typed raw faithfulness, and
v6.00 C60 atlas and infinite-tower results. The depth here is the
outer reverse prefix of the GENERATING UNIT-FREE CONTEXT, not an
intrinsic invariant of every original 18D proof or either 19D quotient.

The genuine raw extension is conditional on a supplied primitive
unit witness in one fixed exact J,N fiber. No global old18D, cross-fiber,
19D, WORLD or 20D completeness or action authority is asserted.
No existing declaration, public root, import registry or pin changes.
-/

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uSix uTag

namespace KUOS.Architecture.WuxingPentagonUnified
namespace FivefoldP77FiniteRefinement
namespace PentagonAdjoinedSixCell

open KUOS.Architecture.WuxingCyclicPaths
open Kuu.F112.Physical

/-- Remove exactly the consecutive outer reverse prefix. Keep all
internal reverse sites, ordered joins and strict leaves. -/
def selectedV601ReverseCore : SelectedV588UnitFreeTerm → SelectedV588UnitFreeTerm
  | .strict => .strict
  | .reversed t => selectedV601ReverseCore t
  | .joined t u => .joined t u

theorem selectedV601ReverseCore_depth (t : SelectedV588UnitFreeTerm) :
    selectedV600ReverseDepth (selectedV601ReverseCore t) = 0 := by
  induction t with
  | strict => rfl
  | reversed t ih => exact ih
  | joined t u ihT ihU => rfl

theorem selectedV601ReverseCore_ofDepthZero
    (t : SelectedV588UnitFreeTerm) (h : selectedV600ReverseDepth t = 0) :
    selectedV601ReverseCore t = t := by
  cases t with
  | strict => rfl
  | reversed t =>
      change selectedV600ReverseDepth t + 1 = 0 at h
      omega
  | joined t u => rfl

theorem selectedV601ReverseCore_tower (t : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV601ReverseCore (selectedV600ReverseTower t n) =
      selectedV601ReverseCore t := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem selectedV601ReverseCore_reconstruct (t : SelectedV588UnitFreeTerm) :
    selectedV600ReverseTower (selectedV601ReverseCore t)
      (selectedV600ReverseDepth t) = t := by
  induction t with
  | strict => rfl
  | reversed t ih =>
      change SelectedV588UnitFreeTerm.reversed
        (selectedV600ReverseTower (selectedV601ReverseCore t)
          (selectedV600ReverseDepth t)) = .reversed t
      exact congrArg SelectedV588UnitFreeTerm.reversed ih
  | joined t u ihT ihU => rfl

theorem selectedV601ReverseCore_phase (t : SelectedV588UnitFreeTerm) :
    selectedV599C60ContextPhase t =
      selectedV599C60ContextPhase (selectedV601ReverseCore t) := by
  have h := selectedV600ReverseTower_phase
    (selectedV601ReverseCore t) (selectedV600ReverseDepth t)
  rw [selectedV601ReverseCore_reconstruct] at h
  exact h

/-- Exact context decomposition into depth and a depth-zero residual. -/
def selectedV601ReverseNormalForm :
    SelectedV588UnitFreeTerm ≃
      Nat × {t : SelectedV588UnitFreeTerm // selectedV600ReverseDepth t = 0} where
  toFun t := (selectedV600ReverseDepth t,
    ⟨selectedV601ReverseCore t, selectedV601ReverseCore_depth t⟩)
  invFun p := selectedV600ReverseTower p.2.val p.1
  left_inv := selectedV601ReverseCore_reconstruct
  right_inv := by
    rintro ⟨n, ⟨t, ht⟩⟩
    apply Prod.ext
    · change selectedV600ReverseDepth (selectedV600ReverseTower t n) = n
      rw [selectedV600ReverseTower_depth, ht, Nat.zero_add]
    · apply Subtype.ext
      exact (selectedV601ReverseCore_tower t n).trans
        (selectedV601ReverseCore_ofDepthZero t ht)

theorem selectedV601CoreDepth_eq_iff (t u : SelectedV588UnitFreeTerm) :
    t = u ↔
      selectedV600ReverseDepth t = selectedV600ReverseDepth u ∧
      selectedV601ReverseCore t = selectedV601ReverseCore u := by
  constructor
  · rintro rfl
    exact ⟨rfl, rfl⟩
  · rintro ⟨hd, hc⟩
    calc
      t = selectedV600ReverseTower (selectedV601ReverseCore t)
          (selectedV600ReverseDepth t) :=
        (selectedV601ReverseCore_reconstruct t).symm
      _ = selectedV600ReverseTower (selectedV601ReverseCore u)
          (selectedV600ReverseDepth u) := by rw [hc, hd]
      _ = u := selectedV601ReverseCore_reconstruct u

/-- Two contexts have the same residual precisely when adding outer
reversals can make their actual free terms equal. -/
theorem selectedV601Core_eq_iff_commonTower
    (t u : SelectedV588UnitFreeTerm) :
    selectedV601ReverseCore t = selectedV601ReverseCore u ↔
      ∃ m n : Nat, selectedV600ReverseTower t m =
        selectedV600ReverseTower u n := by
  constructor
  · intro hc
    refine ⟨selectedV600ReverseDepth u, selectedV600ReverseDepth t,
      (selectedV601CoreDepth_eq_iff _ _).mpr ⟨?_, ?_⟩⟩
    · rw [selectedV600ReverseTower_depth, selectedV600ReverseTower_depth]
      exact Nat.add_comm _ _
    · simpa only [selectedV601ReverseCore_tower] using hc
  · rintro ⟨m, n, h⟩
    have hc := congrArg selectedV601ReverseCore h
    simpa only [selectedV601ReverseCore_tower] using hc

/-- Universal factorization for receivers invariant under outer reverse.
Uniqueness is on the actual depth-zero residual type. -/
theorem selectedV601OuterInvariant_factors_iff
    {A : Type uTag} (g : SelectedV588UnitFreeTerm → A) :
    (∀ t, g (.reversed t) = g t) ↔
      ∃! f : {t : SelectedV588UnitFreeTerm // selectedV600ReverseDepth t = 0} → A,
        ∀ t, f ⟨selectedV601ReverseCore t, selectedV601ReverseCore_depth t⟩ =
          g t := by
  constructor
  · intro hg
    refine ⟨fun c => g c.val, ?_, ?_⟩
    · intro t
      change g (selectedV601ReverseCore t) = g t
      induction t with
      | strict => rfl
      | reversed t ih => exact ih.trans (hg t).symm
      | joined t u ihT ihU => rfl
    · intro f hf
      funext c
      have h := hf c.val
      have hc : (⟨selectedV601ReverseCore c.val,
        selectedV601ReverseCore_depth c.val⟩ :
          {t : SelectedV588UnitFreeTerm // selectedV600ReverseDepth t = 0}) = c :=
        Subtype.ext (selectedV601ReverseCore_ofDepthZero c.val c.property)
      rw [hc] at h
      exact h
  · rintro ⟨f, hf, _⟩ t
    exact (hf (.reversed t)).symm.trans (hf t)

/-- A depth receiver recovers the index on a KNOWN outer-reverse tower. -/
theorem selectedV601TowerIndex_recovered
    (t : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV600ReverseDepth (selectedV600ReverseTower t n) -
      selectedV600ReverseDepth t = n := by
  rw [selectedV600ReverseTower_depth]
  omega

theorem selectedV601Tower_base_injective (n : Nat) :
    Function.Injective (fun t : SelectedV588UnitFreeTerm =>
      selectedV600ReverseTower t n) := by
  induction n with
  | zero =>
      intro t u h
      exact h
  | succ n ih =>
      intro t u h
      change SelectedV588UnitFreeTerm.reversed
        (selectedV600ReverseTower t n) =
        SelectedV588UnitFreeTerm.reversed (selectedV600ReverseTower u n) at h
      exact ih (SelectedV588UnitFreeTerm.reversed.inj h)

/-- Vary an INTERNAL reverse site, keeping an arbitrary outer depth d. -/
def selectedV601NestedTower (d : Nat) (t u : SelectedV588UnitFreeTerm)
    (n : Nat) : SelectedV588UnitFreeTerm :=
  selectedV600ReverseTower (.joined (selectedV600ReverseTower t n) u) d

theorem selectedV601NestedTower_injective
    (d : Nat) (t u : SelectedV588UnitFreeTerm) :
    Function.Injective (selectedV601NestedTower d t u) := by
  intro m n h
  have hj : SelectedV588UnitFreeTerm.joined (selectedV600ReverseTower t m) u =
      .joined (selectedV600ReverseTower t n) u :=
    selectedV601Tower_base_injective d h
  exact selectedV600ReverseTower_injective t
    (SelectedV588UnitFreeTerm.joined.inj hj).1

theorem selectedV601NestedTower_depth
    (d : Nat) (t u : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV600ReverseDepth (selectedV601NestedTower d t u n) = d := by
  unfold selectedV601NestedTower
  rw [selectedV600ReverseTower_depth]
  exact Nat.zero_add d

theorem selectedV601NestedTower_phase
    (d : Nat) (t u : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV599C60ContextPhase (selectedV601NestedTower d t u n) =
      selectedV599C60ContextPhase t + selectedV599C60ContextPhase u := by
  unfold selectedV601NestedTower
  rw [selectedV600ReverseTower_phase, selectedV600Phase_joined,
    selectedV600ReverseTower_phase]

theorem selectedV601NestedTower_atlas
    (frame : NativeC60FivePhaseGauge) (d : Nat)
    (t u : SelectedV588UnitFreeTerm) (m n : Nat) :
    selectedV600Atlas frame (selectedV601NestedTower d t u m) =
      selectedV600Atlas frame (selectedV601NestedTower d t u n) :=
  (selectedV600Atlas_eq_iff frame _ _).mpr
    ((selectedV601NestedTower_phase d t u m).trans
      (selectedV601NestedTower_phase d t u n).symm)

/-- Even a natural-number OUTER depth plus every C60 chart and an
arbitrary finite auxiliary tag leave an infinite residual fiber. -/
theorem selectedV601NestedFiniteTag_collision
    {A : Type uTag} [Finite A] (tag : SelectedV588UnitFreeTerm → A)
    (d : Nat) (t u : SelectedV588UnitFreeTerm) :
    ∃ m n : Nat, m ≠ n ∧
      selectedV601NestedTower d t u m ≠ selectedV601NestedTower d t u n ∧
      selectedV600ReverseDepth (selectedV601NestedTower d t u m) =
        selectedV600ReverseDepth (selectedV601NestedTower d t u n) ∧
      (∀ frame : NativeC60FivePhaseGauge,
        selectedV600Atlas frame (selectedV601NestedTower d t u m) =
          selectedV600Atlas frame (selectedV601NestedTower d t u n)) ∧
      tag (selectedV601NestedTower d t u m) =
        tag (selectedV601NestedTower d t u n) := by
  obtain ⟨m, n, hmn, htag⟩ := Finite.exists_ne_map_eq_of_infinite
    (fun k : Nat => tag (selectedV601NestedTower d t u k))
  refine ⟨m, n, hmn, ?_, ?_, ?_, htag⟩
  · intro h
    exact hmn (selectedV601NestedTower_injective d t u h)
  · exact (selectedV601NestedTower_depth d t u m).trans
      (selectedV601NestedTower_depth d t u n).symm
  · intro frame
    exact selectedV601NestedTower_atlas frame d t u m n

section GenuineRawFiber

variable {W : Type uSix}
variable (l r : W)
variable {F G : FramedEleven W l r}
variable {P Q : SelectedUnitalCompositionTwelve W l r F G}
variable {C D : SelectedMixedInterchangerThirteen W l r P Q}
variable {V X : SelectedMixedNaturalityFourteen W l r C D}
variable {T U : SelectedContextualFifteen W l r V X}
variable {H K : SelectedContextualSixteen W l r T U}
variable (J N : SelectedContextualSeventeen W l r H K)

def selectedV601RawNestedTower
    (d : Nat) (t u : SelectedV588UnitFreeTerm)
    (M : SelectedLocalEighteen W l r J N) (n : Nat) :
    SelectedLocalEighteen W l r N J :=
  selectedV598ReverseLeftContext l r J N (selectedV601NestedTower d t u n) M

theorem selectedV601RawNestedTower_injective
    (d : Nat) (t u : SelectedV588UnitFreeTerm)
    (M : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M) :
    Function.Injective (selectedV601RawNestedTower l r J N d t u M) := by
  intro m n h
  have hc := (selectedV598ReverseLeft_rawEq_iff l r J N M M hM hM
    (selectedV601NestedTower d t u m) (selectedV601NestedTower d t u n)).mp h
  exact selectedV601NestedTower_injective d t u hc.1

theorem selectedV601RawNestedTower_history
    (d : Nat) (t u : SelectedV588UnitFreeTerm)
    (M : SelectedLocalEighteen W l r J N) (n : Nat) :
    selectedV592OriginalUnitHistory l r
      (selectedV601RawNestedTower l r J N d t u M n) =
      selectedV592OriginalUnitHistory l r M :=
  selectedV598ReverseLeft_history l r J N (selectedV601NestedTower d t u n) M

/-- Actual original raw values in a supplied primitive-unit fiber.
Depth refers only to the generating context; the full typed original
unit history and all gauge charts are preserved. -/
theorem selectedV601RawNestedFiniteTag_collision
    {A : Type uTag} [Finite A]
    (d : Nat) (t u : SelectedV588UnitFreeTerm)
    (M : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M)
    (tag : SelectedLocalEighteen W l r N J → A) :
    ∃ m n : Nat, m ≠ n ∧
      selectedV601RawNestedTower l r J N d t u M m ≠
        selectedV601RawNestedTower l r J N d t u M n ∧
      selectedV600ReverseDepth (selectedV601NestedTower d t u m) =
        selectedV600ReverseDepth (selectedV601NestedTower d t u n) ∧
      (∀ frame : NativeC60FivePhaseGauge,
        selectedV600Atlas frame (selectedV601NestedTower d t u m) =
          selectedV600Atlas frame (selectedV601NestedTower d t u n)) ∧
      selectedV592OriginalUnitHistory l r
        (selectedV601RawNestedTower l r J N d t u M m) =
      selectedV592OriginalUnitHistory l r
        (selectedV601RawNestedTower l r J N d t u M n) ∧
      tag (selectedV601RawNestedTower l r J N d t u M m) =
        tag (selectedV601RawNestedTower l r J N d t u M n) := by
  obtain ⟨m, n, hmn, htag⟩ := Finite.exists_ne_map_eq_of_infinite
    (fun k : Nat => tag (selectedV601RawNestedTower l r J N d t u M k))
  refine ⟨m, n, hmn, ?_, ?_, ?_, ?_, htag⟩
  · intro h
    exact hmn (selectedV601RawNestedTower_injective l r J N d t u M hM h)
  · exact (selectedV601NestedTower_depth d t u m).trans
      (selectedV601NestedTower_depth d t u n).symm
  · intro frame
    exact selectedV601NestedTower_atlas frame d t u m n
  · exact (selectedV601RawNestedTower_history l r J N d t u M m).trans
      (selectedV601RawNestedTower_history l r J N d t u M n).symm

end GenuineRawFiber

#print axioms selectedV601ReverseCore
#print axioms selectedV601ReverseCore_depth
#print axioms selectedV601ReverseCore_ofDepthZero
#print axioms selectedV601ReverseCore_tower
#print axioms selectedV601ReverseCore_reconstruct
#print axioms selectedV601ReverseCore_phase
#print axioms selectedV601ReverseNormalForm
#print axioms selectedV601CoreDepth_eq_iff
#print axioms selectedV601Core_eq_iff_commonTower
#print axioms selectedV601OuterInvariant_factors_iff
#print axioms selectedV601TowerIndex_recovered
#print axioms selectedV601Tower_base_injective
#print axioms selectedV601NestedTower
#print axioms selectedV601NestedTower_injective
#print axioms selectedV601NestedTower_depth
#print axioms selectedV601NestedTower_phase
#print axioms selectedV601NestedTower_atlas
#print axioms selectedV601NestedFiniteTag_collision
#print axioms selectedV601RawNestedTower
#print axioms selectedV601RawNestedTower_injective
#print axioms selectedV601RawNestedTower_history
#print axioms selectedV601RawNestedFiniteTag_collision

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
