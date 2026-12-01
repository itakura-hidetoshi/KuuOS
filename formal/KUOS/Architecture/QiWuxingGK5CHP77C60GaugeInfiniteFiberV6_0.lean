import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99
import Mathlib.Data.Fintype.Pigeonhole

/-!
Qi v6.00 R1 — candidate, NOT Lean-certified.
Base: 3f000e991228b20dece1049bbeec5876e807440b.
The chosen v5.99 phase observer has an exact atlas kernel and an
infinite reverse tower in every attained phase. No finite-valued extra
label recovers the original one-unit left-reversed raw fragment, even
when its full original unit history is retained. This is not a theorem
about arbitrary physical experiments or about cross-fiber descent.
No change to existing declarations, pins, or public roots.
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

/-- Observe every original pentagon using the same v5.99 phase map. -/
def selectedV600Atlas
    (frame : NativeC60FivePhaseGauge)
    (t : SelectedV588UnitFreeTerm) : Vertex → Slot × Dart × Edge :=
  fun v => (selectedV599C60PhysicalSlot frame v t,
    selectedV599C60PhysicalDart frame v t,
    selectedV599C60PhysicalSide frame v t)

theorem selectedV600Slot_eq_iff
    (frame : NativeC60FivePhaseGauge) (v : Vertex)
    (t u : SelectedV588UnitFreeTerm) :
    selectedV599C60PhysicalSlot frame v t =
      selectedV599C60PhysicalSlot frame v u ↔
      selectedV599C60ContextPhase t = selectedV599C60ContextPhase u := by
  constructor
  · intro h
    exact nativeC60GaugeSlot_injective frame v h
  · intro h
    exact congrArg (nativeC60GaugeSlot frame v) h

/-- All charts together have precisely the same kernel as one phase. -/
theorem selectedV600Atlas_eq_iff
    (frame : NativeC60FivePhaseGauge) (t u : SelectedV588UnitFreeTerm) :
    selectedV600Atlas frame t = selectedV600Atlas frame u ↔
      selectedV599C60ContextPhase t = selectedV599C60ContextPhase u := by
  constructor
  · intro h
    have hs := congrArg (fun f : Vertex → Slot × Dart × Edge => (f .north).1) h
    exact (selectedV600Slot_eq_iff frame .north t u).mp hs
  · intro h
    funext v
    simp only [selectedV600Atlas, selectedV599C60PhysicalSlot,
      selectedV599C60PhysicalDart, selectedV599C60PhysicalSide, h]

theorem selectedV600Phase_reverse (t : SelectedV588UnitFreeTerm) :
    selectedV599C60ContextPhase (.reversed t) =
      selectedV599C60ContextPhase t := rfl

theorem selectedV600Phase_joined (t u : SelectedV588UnitFreeTerm) :
    selectedV599C60ContextPhase (.joined t u) =
      selectedV599C60ContextPhase t + selectedV599C60ContextPhase u := by
  change ((selectedV594InnerStrictCount (selectedV588UnitFreeBracket t) +
    selectedV594InnerStrictCount (selectedV588UnitFreeBracket u) : Nat) : FivePhase) =
    _
  exact Nat.cast_add _ _

theorem selectedV600GaugeShift_comp
    (frame delta eps : NativeC60FivePhaseGauge) :
    selectedV599C60GaugeShift (selectedV599C60GaugeShift frame delta) eps =
      selectedV599C60GaugeShift frame (fun v => delta v + eps v) := by
  funext v
  change (frame v + delta v) + eps v = frame v + (delta v + eps v)
  exact add_assoc _ _ _

theorem selectedV600Rephase_comp
    (delta eps : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) :
    selectedV599C60Rephase eps v (selectedV599C60Rephase delta v p) =
      selectedV599C60Rephase (fun x => delta x + eps x) v p := by
  change (p - delta v) - eps v = p - (delta v + eps v)
  abel

/-- Length of the consecutive outer raw-reverse prefix. -/
def selectedV600ReverseDepth : SelectedV588UnitFreeTerm → Nat
  | .strict => 0
  | .reversed t => selectedV600ReverseDepth t + 1
  | .joined _ _ => 0

/-- A tower on ANY supplied context, not only on the strict leaf. -/
def selectedV600ReverseTower (t : SelectedV588UnitFreeTerm) :
    Nat → SelectedV588UnitFreeTerm
  | 0 => t
  | n + 1 => .reversed (selectedV600ReverseTower t n)

theorem selectedV600ReverseTower_depth (t : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV600ReverseDepth (selectedV600ReverseTower t n) =
      selectedV600ReverseDepth t + n := by
  induction n with
  | zero => simp [selectedV600ReverseTower]
  | succ n ih =>
      change selectedV600ReverseDepth (selectedV600ReverseTower t n) + 1 =
        selectedV600ReverseDepth t + (n + 1)
      rw [ih, Nat.add_assoc]

theorem selectedV600ReverseTower_injective (t : SelectedV588UnitFreeTerm) :
    Function.Injective (selectedV600ReverseTower t) := by
  intro m n h
  have hd := congrArg selectedV600ReverseDepth h
  rw [selectedV600ReverseTower_depth, selectedV600ReverseTower_depth] at hd
  exact Nat.add_left_cancel hd

theorem selectedV600ReverseTower_phase (t : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV599C60ContextPhase (selectedV600ReverseTower t n) =
      selectedV599C60ContextPhase t := by
  induction n with
  | zero => rfl
  | succ n ih =>
      change selectedV599C60ContextPhase (.reversed (selectedV600ReverseTower t n)) = _
      exact (selectedV600Phase_reverse _).trans ih

theorem selectedV600ReverseTower_atlas
    (frame : NativeC60FivePhaseGauge) (t : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV600Atlas frame (selectedV600ReverseTower t n) =
      selectedV600Atlas frame t :=
  (selectedV600Atlas_eq_iff frame _ _).mpr (selectedV600ReverseTower_phase t n)

/-- Even an arbitrary finite label cannot separate this infinite fiber. -/
theorem selectedV600FiniteTag_collision
    {A : Type uTag} [Finite A] (tag : SelectedV588UnitFreeTerm → A)
    (t : SelectedV588UnitFreeTerm) :
    ∃ m n : Nat, m ≠ n ∧
      selectedV600ReverseTower t m ≠ selectedV600ReverseTower t n ∧
      (∀ frame : NativeC60FivePhaseGauge,
        selectedV600Atlas frame (selectedV600ReverseTower t m) =
          selectedV600Atlas frame (selectedV600ReverseTower t n)) ∧
      tag (selectedV600ReverseTower t m) = tag (selectedV600ReverseTower t n) := by
  obtain ⟨m, n, hmn, htag⟩ := Finite.exists_ne_map_eq_of_infinite
    (fun k : Nat => tag (selectedV600ReverseTower t k))
  refine ⟨m, n, hmn, ?_, ?_, htag⟩
  · intro h
    exact hmn (selectedV600ReverseTower_injective t h)
  · intro frame
    exact (selectedV600ReverseTower_atlas frame t m).trans
      (selectedV600ReverseTower_atlas frame t n).symm

section GenuineOriginalRawFiber

variable {W : Type uSix}
variable (l r : W)
variable {F G : FramedEleven W l r}
variable {P Q : SelectedUnitalCompositionTwelve W l r F G}
variable {C D : SelectedMixedInterchangerThirteen W l r P Q}
variable {V X : SelectedMixedNaturalityFourteen W l r C D}
variable {T U : SelectedContextualFifteen W l r V X}
variable {H K : SelectedContextualSixteen W l r T U}
variable (J N : SelectedContextualSeventeen W l r H K)

/-- Use an actual original primitive unit witness; no inhabitance is assumed. -/
def selectedV600RawTower
    (t : SelectedV588UnitFreeTerm) (M : SelectedLocalEighteen W l r J N)
    (n : Nat) : SelectedLocalEighteen W l r N J :=
  selectedV598ReverseLeftContext l r J N (selectedV600ReverseTower t n) M

theorem selectedV600RawTower_injective
    (t : SelectedV588UnitFreeTerm) (M : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M) :
    Function.Injective (selectedV600RawTower l r J N t M) := by
  intro m n h
  have ht := (selectedV598ReverseLeft_rawEq_iff l r J N M M hM hM
    (selectedV600ReverseTower t m) (selectedV600ReverseTower t n)).mp h
  exact selectedV600ReverseTower_injective t ht.1

theorem selectedV600RawTower_history
    (t : SelectedV588UnitFreeTerm) (M : SelectedLocalEighteen W l r J N)
    (n : Nat) :
    selectedV592OriginalUnitHistory l r (selectedV600RawTower l r J N t M n) =
      selectedV592OriginalUnitHistory l r M :=
  selectedV598ReverseLeft_history l r J N (selectedV600ReverseTower t n) M

/-- Strictly stronger than a single collision: every supplied context
and primitive witness has an infinite raw fiber with fixed full history.
Any finite auxiliary tag on the genuine original raw type fails. -/
theorem selectedV600RawFiniteTag_collision
    {A : Type uTag} [Finite A]
    (t : SelectedV588UnitFreeTerm) (M : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M)
    (tag : SelectedLocalEighteen W l r N J → A) :
    ∃ m n : Nat, m ≠ n ∧
      selectedV600RawTower l r J N t M m ≠ selectedV600RawTower l r J N t M n ∧
      (∀ frame : NativeC60FivePhaseGauge,
        selectedV600Atlas frame (selectedV600ReverseTower t m) =
          selectedV600Atlas frame (selectedV600ReverseTower t n)) ∧
      selectedV592OriginalUnitHistory l r (selectedV600RawTower l r J N t M m) =
        selectedV592OriginalUnitHistory l r (selectedV600RawTower l r J N t M n) ∧
      tag (selectedV600RawTower l r J N t M m) =
        tag (selectedV600RawTower l r J N t M n) := by
  obtain ⟨m, n, hmn, htag⟩ := Finite.exists_ne_map_eq_of_infinite
    (fun k : Nat => tag (selectedV600RawTower l r J N t M k))
  refine ⟨m, n, hmn, ?_, ?_, ?_, htag⟩
  · intro h
    exact hmn (selectedV600RawTower_injective l r J N t M hM h)
  · intro frame
    exact (selectedV600ReverseTower_atlas frame t m).trans
      (selectedV600ReverseTower_atlas frame t n).symm
  · exact (selectedV600RawTower_history l r J N t M m).trans
      (selectedV600RawTower_history l r J N t M n).symm

end GenuineOriginalRawFiber

#print axioms selectedV600Atlas
#print axioms selectedV600Slot_eq_iff
#print axioms selectedV600Atlas_eq_iff
#print axioms selectedV600Phase_reverse
#print axioms selectedV600Phase_joined
#print axioms selectedV600GaugeShift_comp
#print axioms selectedV600Rephase_comp
#print axioms selectedV600ReverseDepth
#print axioms selectedV600ReverseTower
#print axioms selectedV600ReverseTower_depth
#print axioms selectedV600ReverseTower_injective
#print axioms selectedV600ReverseTower_phase
#print axioms selectedV600ReverseTower_atlas
#print axioms selectedV600FiniteTag_collision
#print axioms selectedV600RawTower
#print axioms selectedV600RawTower_injective
#print axioms selectedV600RawTower_history
#print axioms selectedV600RawFiniteTag_collision

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
