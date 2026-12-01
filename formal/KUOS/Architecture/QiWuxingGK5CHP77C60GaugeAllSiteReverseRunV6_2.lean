import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1

/-!
Qi v6.02 R1 candidate: all-site reverse-run normal form.
Each strict leaf and each ordered binary join carries a natural-number
reverse-prefix label. This is a lossless encoding of the actual v5.88
unit-free generating grammar, not a quotient of arbitrary original proofs.
The C60 observer factors through the unlabelled nonassociative skeleton,
but even the skeleton, total number of reverses and root depth together
fail to determine the ordered reverse-run labels.

The typed raw extension uses v5.98's original reversed left-context
family and v5.97's primitive unit payload theorem in one fixed J,N fiber.
No arbitrary raw 18D reconstruction, global old/new 19D identification,
cross-fiber gluing, WORLD/20D or action authority is asserted.
All existing declarations, public roots and pins are unchanged.
-/

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uSix

namespace KUOS.Architecture.WuxingPentagonUnified
namespace FivefoldP77FiniteRefinement
namespace PentagonAdjoinedSixCell

open KUOS.Architecture.WuxingCyclicPaths
open Kuu.F112.Physical

/-- Ordered binary skeleton with an unbounded reverse-run label
at every site, including leaves. No associativity or involutivity
relation is imposed. -/
inductive SelectedV602RunTree : Type where
  | leaf : Nat → SelectedV602RunTree
  | joined : Nat → SelectedV602RunTree → SelectedV602RunTree →
      SelectedV602RunTree

def selectedV602RaiseRoot (n : Nat) : SelectedV602RunTree → SelectedV602RunTree
  | .leaf d => .leaf (d + n)
  | .joined d a b => .joined (d + n) a b

def selectedV602Encode : SelectedV588UnitFreeTerm → SelectedV602RunTree
  | .strict => .leaf 0
  | .reversed t => selectedV602RaiseRoot 1 (selectedV602Encode t)
  | .joined t u => .joined 0 (selectedV602Encode t) (selectedV602Encode u)

def selectedV602Decode : SelectedV602RunTree → SelectedV588UnitFreeTerm
  | .leaf n => selectedV600ReverseTower .strict n
  | .joined n a b =>
      selectedV600ReverseTower (.joined (selectedV602Decode a)
        (selectedV602Decode b)) n

theorem selectedV602RaiseRoot_zero (a : SelectedV602RunTree) :
    selectedV602RaiseRoot 0 a = a := by
  cases a <;> rfl

theorem selectedV602RaiseRoot_comp (m n : Nat) (a : SelectedV602RunTree) :
    selectedV602RaiseRoot n (selectedV602RaiseRoot m a) =
      selectedV602RaiseRoot (m + n) a := by
  cases a <;> simp only [selectedV602RaiseRoot, Nat.add_assoc]

theorem selectedV602Decode_raiseOne (a : SelectedV602RunTree) :
    selectedV602Decode (selectedV602RaiseRoot 1 a) =
      .reversed (selectedV602Decode a) := by
  cases a <;> rfl

theorem selectedV602Encode_tower (t : SelectedV588UnitFreeTerm) (n : Nat) :
    selectedV602Encode (selectedV600ReverseTower t n) =
      selectedV602RaiseRoot n (selectedV602Encode t) := by
  induction n with
  | zero => exact (selectedV602RaiseRoot_zero _).symm
  | succ n ih =>
      change selectedV602RaiseRoot 1
        (selectedV602Encode (selectedV600ReverseTower t n)) = _
      rw [ih]
      exact selectedV602RaiseRoot_comp n 1 _

theorem selectedV602Decode_encode (t : SelectedV588UnitFreeTerm) :
    selectedV602Decode (selectedV602Encode t) = t := by
  induction t with
  | strict => rfl
  | reversed t ih =>
      change selectedV602Decode (selectedV602RaiseRoot 1
        (selectedV602Encode t)) = .reversed t
      rw [selectedV602Decode_raiseOne, ih]
  | joined t u ihT ihU =>
      change SelectedV588UnitFreeTerm.joined
        (selectedV602Decode (selectedV602Encode t))
        (selectedV602Decode (selectedV602Encode u)) = .joined t u
      rw [ihT, ihU]

theorem selectedV602Encode_decode (a : SelectedV602RunTree) :
    selectedV602Encode (selectedV602Decode a) = a := by
  induction a with
  | leaf n =>
      change selectedV602Encode (selectedV600ReverseTower .strict n) = _
      rw [selectedV602Encode_tower]
      change SelectedV602RunTree.leaf (0 + n) = .leaf n
      rw [Nat.zero_add]
  | joined n a b ihA ihB =>
      change selectedV602Encode (selectedV600ReverseTower
        (.joined (selectedV602Decode a) (selectedV602Decode b)) n) = _
      rw [selectedV602Encode_tower]
      change SelectedV602RunTree.joined (0 + n)
        (selectedV602Encode (selectedV602Decode a))
        (selectedV602Encode (selectedV602Decode b)) = .joined n a b
      rw [Nat.zero_add, ihA, ihB]

def selectedV602RunNormalForm : SelectedV588UnitFreeTerm ≃ SelectedV602RunTree where
  toFun := selectedV602Encode
  invFun := selectedV602Decode
  left_inv := selectedV602Decode_encode
  right_inv := selectedV602Encode_decode

theorem selectedV602Encode_injective : Function.Injective selectedV602Encode := by
  intro t u h
  have hd := congrArg selectedV602Decode h
  simpa only [selectedV602Decode_encode] using hd

def selectedV602RootLabel : SelectedV602RunTree → Nat
  | .leaf n => n
  | .joined n _ _ => n

theorem selectedV602RootLabel_raise (n : Nat) (a : SelectedV602RunTree) :
    selectedV602RootLabel (selectedV602RaiseRoot n a) =
      selectedV602RootLabel a + n := by
  cases a <;> rfl

theorem selectedV602RootLabel_encode (t : SelectedV588UnitFreeTerm) :
    selectedV602RootLabel (selectedV602Encode t) =
      selectedV600ReverseDepth t := by
  induction t with
  | strict => rfl
  | reversed t ih =>
      change selectedV602RootLabel
        (selectedV602RaiseRoot 1 (selectedV602Encode t)) =
        selectedV600ReverseDepth t + 1
      rw [selectedV602RootLabel_raise, ih]
  | joined t u ihT ihU => rfl

/-- Use the existing v5.77 ordered strict-chain shape TYPE as the
codomain, but define a new observer on the v5.88 generating grammar.
This is not the v5.77 maximal-branch observer. -/
def selectedV602Skeleton : SelectedV588UnitFreeTerm → SelectedStrictOnlyChainTree
  | .strict => .leaf
  | .reversed t => selectedV602Skeleton t
  | .joined t u => .joined (selectedV602Skeleton t) (selectedV602Skeleton u)

def selectedV602ForgetLabels : SelectedV602RunTree → SelectedStrictOnlyChainTree
  | .leaf _ => .leaf
  | .joined _ a b =>
      .joined (selectedV602ForgetLabels a) (selectedV602ForgetLabels b)

theorem selectedV602Forget_raise (n : Nat) (a : SelectedV602RunTree) :
    selectedV602ForgetLabels (selectedV602RaiseRoot n a) =
      selectedV602ForgetLabels a := by
  cases a <;> rfl

theorem selectedV602Forget_encode (t : SelectedV588UnitFreeTerm) :
    selectedV602ForgetLabels (selectedV602Encode t) = selectedV602Skeleton t := by
  induction t with
  | strict => rfl
  | reversed t ih =>
      change selectedV602ForgetLabels
        (selectedV602RaiseRoot 1 (selectedV602Encode t)) = selectedV602Skeleton t
      rw [selectedV602Forget_raise, ih]
  | joined t u ihT ihU =>
      change SelectedStrictOnlyChainTree.joined
        (selectedV602ForgetLabels (selectedV602Encode t))
        (selectedV602ForgetLabels (selectedV602Encode u)) = _
      rw [ihT, ihU] <;> rfl

def selectedV602SkeletonPhase : SelectedStrictOnlyChainTree → FivePhase
  | .leaf => 1
  | .joined a b => selectedV602SkeletonPhase a + selectedV602SkeletonPhase b

theorem selectedV602Phase_factorsSkeleton (t : SelectedV588UnitFreeTerm) :
    selectedV599C60ContextPhase t =
      selectedV602SkeletonPhase (selectedV602Skeleton t) := by
  induction t with
  | strict => rfl
  | reversed t ih =>
      rw [selectedV600Phase_reverse]
      exact ih
  | joined t u ihT ihU =>
      rw [selectedV600Phase_joined, ihT, ihU] <;> rfl

theorem selectedV602SameSkeleton_sameAtlas
    (frame : NativeC60FivePhaseGauge) (t u : SelectedV588UnitFreeTerm)
    (h : selectedV602Skeleton t = selectedV602Skeleton u) :
    selectedV600Atlas frame t = selectedV600Atlas frame u := by
  apply (selectedV600Atlas_eq_iff frame t u).mpr
  rw [selectedV602Phase_factorsSkeleton, selectedV602Phase_factorsSkeleton, h]

def selectedV602ReverseCount : SelectedV588UnitFreeTerm → Nat
  | .strict => 0
  | .reversed t => selectedV602ReverseCount t + 1
  | .joined t u => selectedV602ReverseCount t + selectedV602ReverseCount u

def selectedV602RunWeight : SelectedV602RunTree → Nat
  | .leaf n => n
  | .joined n a b => n + selectedV602RunWeight a + selectedV602RunWeight b

theorem selectedV602RunWeight_raise (n : Nat) (a : SelectedV602RunTree) :
    selectedV602RunWeight (selectedV602RaiseRoot n a) =
      selectedV602RunWeight a + n := by
  cases a with
  | leaf d => rfl
  | joined d a b =>
      change d + n + selectedV602RunWeight a + selectedV602RunWeight b =
        d + selectedV602RunWeight a + selectedV602RunWeight b + n
      omega

theorem selectedV602RunWeight_encode (t : SelectedV588UnitFreeTerm) :
    selectedV602RunWeight (selectedV602Encode t) = selectedV602ReverseCount t := by
  induction t with
  | strict => rfl
  | reversed t ih =>
      change selectedV602RunWeight
        (selectedV602RaiseRoot 1 (selectedV602Encode t)) =
        selectedV602ReverseCount t + 1
      rw [selectedV602RunWeight_raise, ih]
  | joined t u ihT ihU =>
      change 0 + selectedV602RunWeight (selectedV602Encode t) +
        selectedV602RunWeight (selectedV602Encode u) =
          selectedV602ReverseCount t + selectedV602ReverseCount u
      rw [Nat.zero_add, ihT, ihU]

def selectedV602LeftRun (n : Nat) : SelectedV588UnitFreeTerm :=
  .joined (selectedV600ReverseTower .strict n) .strict

def selectedV602RightRun (n : Nat) : SelectedV588UnitFreeTerm :=
  .joined .strict (selectedV600ReverseTower .strict n)

theorem selectedV602Swap_labels (n : Nat) :
    selectedV602Encode (selectedV602LeftRun n) = .joined 0 (.leaf n) (.leaf 0) ∧
    selectedV602Encode (selectedV602RightRun n) = .joined 0 (.leaf 0) (.leaf n) := by
  have h : selectedV602Encode (selectedV600ReverseTower .strict n) =
      SelectedV602RunTree.leaf n := by
    rw [selectedV602Encode_tower]
    change SelectedV602RunTree.leaf (0 + n) = .leaf n
    rw [Nat.zero_add]
  constructor
  · change SelectedV602RunTree.joined 0
      (selectedV602Encode (selectedV600ReverseTower .strict n)) (.leaf 0) = _
    rw [h]
  · change SelectedV602RunTree.joined 0 (.leaf 0)
      (selectedV602Encode (selectedV600ReverseTower .strict n)) = _
    rw [h]

theorem selectedV602Swap_distinct (n : Nat) (hn : n ≠ 0) :
    selectedV602LeftRun n ≠ selectedV602RightRun n := by
  intro h
  change SelectedV588UnitFreeTerm.joined (selectedV600ReverseTower .strict n) .strict =
    .joined .strict (selectedV600ReverseTower .strict n) at h
  have hj := SelectedV588UnitFreeTerm.joined.inj h
  have hd := congrArg selectedV600ReverseDepth hj.1
  rw [selectedV600ReverseTower_depth] at hd
  change 0 + n = 0 at hd
  exact hn ((Nat.zero_add n).symm.trans hd)

/-- Total reversal budget, full binary skeleton and outer depth do
not recover even the left/right placement of a single nonzero run. -/
theorem selectedV602Swap_observations (n : Nat) :
    selectedV602Skeleton (selectedV602LeftRun n) =
      selectedV602Skeleton (selectedV602RightRun n) ∧
    selectedV602ReverseCount (selectedV602LeftRun n) =
      selectedV602ReverseCount (selectedV602RightRun n) ∧
    selectedV600ReverseDepth (selectedV602LeftRun n) =
      selectedV600ReverseDepth (selectedV602RightRun n) ∧
    (∀ frame : NativeC60FivePhaseGauge,
      selectedV600Atlas frame (selectedV602LeftRun n) =
        selectedV600Atlas frame (selectedV602RightRun n)) := by
  have hL := (selectedV602Swap_labels n).1
  have hR := (selectedV602Swap_labels n).2
  have hs : selectedV602Skeleton (selectedV602LeftRun n) =
      selectedV602Skeleton (selectedV602RightRun n) := by
    rw [← selectedV602Forget_encode, ← selectedV602Forget_encode, hL, hR] <;> rfl
  refine ⟨hs, ?_, rfl, ?_⟩
  · rw [← selectedV602RunWeight_encode, ← selectedV602RunWeight_encode, hL, hR]
    change 0 + n + 0 = 0 + 0 + n
    omega
  · intro frame
    exact selectedV602SameSkeleton_sameAtlas frame _ _ hs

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

/-- Lossless all-site labels plus actual typed unit history are
exactly sufficient on the selected original left-reversed fragment. -/
theorem selectedV602Raw_runHistory_eq_iff
    (M L : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M)
    (hL : selectedV597OriginalPrimitiveUnit l r L)
    (t u : SelectedV588UnitFreeTerm) :
    selectedV598ReverseLeftContext l r J N t M =
      selectedV598ReverseLeftContext l r J N u L ↔
    selectedV602Encode t = selectedV602Encode u ∧
      selectedV592OriginalUnitHistory l r
        (selectedV598ReverseLeftContext l r J N t M) =
      selectedV592OriginalUnitHistory l r
        (selectedV598ReverseLeftContext l r J N u L) := by
  rw [selectedV598ReverseLeft_history, selectedV598ReverseLeft_history]
  constructor
  · intro he
    obtain ⟨ht, hm⟩ :=
      (selectedV598ReverseLeft_rawEq_iff l r J N M L hM hL t u).mp he
    exact ⟨congrArg selectedV602Encode ht,
      congrArg (selectedV592OriginalUnitHistory l r) hm⟩
  · rintro ⟨ht, hh⟩
    exact (selectedV598ReverseLeft_rawEq_iff l r J N M L hM hL t u).mpr
      ⟨selectedV602Encode_injective ht,
        (selectedV597Primitive_historyEq_iff_rawEq l r J N M L hM hL).mp hh⟩

theorem selectedV602Raw_swap_obstruction
    (M : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M)
    (n : Nat) (hn : n ≠ 0) :
    selectedV598ReverseLeftContext l r J N (selectedV602LeftRun n) M ≠
      selectedV598ReverseLeftContext l r J N (selectedV602RightRun n) M ∧
    selectedV602Skeleton (selectedV602LeftRun n) =
      selectedV602Skeleton (selectedV602RightRun n) ∧
    selectedV602ReverseCount (selectedV602LeftRun n) =
      selectedV602ReverseCount (selectedV602RightRun n) ∧
    selectedV600ReverseDepth (selectedV602LeftRun n) =
      selectedV600ReverseDepth (selectedV602RightRun n) ∧
    (∀ frame : NativeC60FivePhaseGauge,
      selectedV600Atlas frame (selectedV602LeftRun n) =
        selectedV600Atlas frame (selectedV602RightRun n)) ∧
    selectedV592OriginalUnitHistory l r
      (selectedV598ReverseLeftContext l r J N (selectedV602LeftRun n) M) =
    selectedV592OriginalUnitHistory l r
      (selectedV598ReverseLeftContext l r J N (selectedV602RightRun n) M) := by
  obtain ⟨hs, hw, hd, ha⟩ := selectedV602Swap_observations n
  refine ⟨?_, hs, hw, hd, ha, ?_⟩
  · intro he
    exact selectedV602Swap_distinct n hn
      ((selectedV598ReverseLeft_rawEq_iff l r J N M M hM hM _ _).mp he).1
  · rw [selectedV598ReverseLeft_history, selectedV598ReverseLeft_history]

end GenuineRawFiber

#print axioms SelectedV602RunTree
#print axioms selectedV602RaiseRoot
#print axioms selectedV602Encode
#print axioms selectedV602Decode
#print axioms selectedV602RaiseRoot_zero
#print axioms selectedV602RaiseRoot_comp
#print axioms selectedV602Decode_raiseOne
#print axioms selectedV602Encode_tower
#print axioms selectedV602Decode_encode
#print axioms selectedV602Encode_decode
#print axioms selectedV602RunNormalForm
#print axioms selectedV602Encode_injective
#print axioms selectedV602RootLabel
#print axioms selectedV602RootLabel_raise
#print axioms selectedV602RootLabel_encode
#print axioms selectedV602Skeleton
#print axioms selectedV602ForgetLabels
#print axioms selectedV602Forget_raise
#print axioms selectedV602Forget_encode
#print axioms selectedV602SkeletonPhase
#print axioms selectedV602Phase_factorsSkeleton
#print axioms selectedV602SameSkeleton_sameAtlas
#print axioms selectedV602ReverseCount
#print axioms selectedV602RunWeight
#print axioms selectedV602RunWeight_raise
#print axioms selectedV602RunWeight_encode
#print axioms selectedV602LeftRun
#print axioms selectedV602RightRun
#print axioms selectedV602Swap_labels
#print axioms selectedV602Swap_distinct
#print axioms selectedV602Swap_observations
#print axioms selectedV602Raw_runHistory_eq_iff
#print axioms selectedV602Raw_swap_obstruction

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
