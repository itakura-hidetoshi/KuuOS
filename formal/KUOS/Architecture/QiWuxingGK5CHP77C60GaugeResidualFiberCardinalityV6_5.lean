import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeBudgetDescentV6_4
import Mathlib.Data.Finsupp.Multiset
import Mathlib.Data.Sym.Card
import Mathlib.Data.Finite.Card

/-!
Qi v6.05 R2: exact residual fiber cardinality.
Work over one finite coordinate set, coherent observed labels, and exact
natural-number budget. Reuse mathlib's checked Sym.equivNatSumOfFintype.
Do not confuse zero residual budget with an inconsistent observed budget.
No claim of cross-skeleton, general raw, or action authority.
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

def selectedV605Fiber {A : Type uSite} [Fintype A] [DecidableEq A]
    (O : Finset A) (g : A → Nat) (N : Nat) :=
  {f : A → Nat // selectedV604Completion O g N f}

section FiniteCoordinates

variable {A : Type uSite} [Fintype A] [DecidableEq A]

def selectedV605Residual (O : Finset A) (B : Nat) :=
  {v : (↥(selectedV604Missing O)) → Nat // (∑ x, v x) = B}

theorem selectedV605Missing_sum (O : Finset A) (f : A → Nat) :
    (∑ x ∈ selectedV604Missing O, f x) =
      ∑ x : ↥(selectedV604Missing O), f x.val := by
  exact Finset.sum_subtype (p := fun x => x ∈ selectedV604Missing O)
    (selectedV604Missing O) (fun _ => Iff.rfl) f

def selectedV605Extend (O : Finset A) (g : A → Nat)
    (v : (↥(selectedV604Missing O)) → Nat) : A → Nat :=
  fun x => if hx : x ∈ O then g x
    else v ⟨x, (selectedV604MemMissing_iff O x).mpr hx⟩

theorem selectedV605Extend_observed (O : Finset A) (g : A → Nat)
    (v : (↥(selectedV604Missing O)) → Nat) (x : A) (hx : x ∈ O) :
    selectedV605Extend O g v x = g x := by
  simp [selectedV605Extend, hx]

theorem selectedV605Extend_missing (O : Finset A) (g : A → Nat)
    (v : (↥(selectedV604Missing O)) → Nat) (x : ↥(selectedV604Missing O)) :
    selectedV605Extend O g v x.val = v x := by
  have hx := (selectedV604MemMissing_iff O x.val).mp x.property
  simp [selectedV605Extend, hx]

theorem selectedV605Extend_sum (O : Finset A) (g : A → Nat)
    (v : (↥(selectedV604Missing O)) → Nat) :
    (∑ x, selectedV605Extend O g v x) =
      selectedV604ObservedSum O g + ∑ x, v x := by
  rw [selectedV604Sum_split O g _ (selectedV605Extend_observed O g v),
    selectedV605Missing_sum]
  exact congrArg (fun n => selectedV604ObservedSum O g + n)
    (Finset.sum_congr rfl (fun x _ => selectedV605Extend_missing O g v x))

def selectedV605Restrict (O : Finset A) (g : A → Nat) (N : Nat)
    (f : selectedV605Fiber O g N) :
    selectedV605Residual O (N - selectedV604ObservedSum O g) := by
  refine ⟨fun x => f.val x.val, ?_⟩
  have hs := selectedV604Sum_split O g f.val f.property.1
  have ht : (∑ x : A, f.val x) = N := f.property.2
  rw [selectedV605Missing_sum] at hs
  rw [ht] at hs
  change (∑ x : ↥(selectedV604Missing O), f.val x.val) =
    N - selectedV604ObservedSum O g
  omega

def selectedV605Restore (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N)
    (v : selectedV605Residual O (N - selectedV604ObservedSum O g)) :
    selectedV605Fiber O g N := by
  refine ⟨selectedV605Extend O g v.val, selectedV605Extend_observed O g v.val, ?_⟩
  rw [selectedV605Extend_sum, v.property]
  omega

theorem selectedV605Restore_restrict (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N) (f : selectedV605Fiber O g N) :
    selectedV605Restore O g N hle (selectedV605Restrict O g N f) = f := by
  apply Subtype.ext
  funext x
  by_cases hx : x ∈ O
  · exact (selectedV605Extend_observed O g _ x hx).trans (f.property.1 x hx).symm
  · let y : ↥(selectedV604Missing O) :=
      ⟨x, (selectedV604MemMissing_iff O x).mpr hx⟩
    exact selectedV605Extend_missing O g (selectedV605Restrict O g N f).val y

theorem selectedV605Restrict_restore (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N)
    (v : selectedV605Residual O (N - selectedV604ObservedSum O g)) :
    selectedV605Restrict O g N (selectedV605Restore O g N hle v) = v := by
  apply Subtype.ext
  funext x
  exact selectedV605Extend_missing O g v.val x

def selectedV605ResidualEquiv (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N) :
    selectedV605Fiber O g N ≃ selectedV605Residual O (N - selectedV604ObservedSum O g) where
  toFun := selectedV605Restrict O g N
  invFun := selectedV605Restore O g N hle
  left_inv := selectedV605Restore_restrict O g N hle
  right_inv := selectedV605Restrict_restore O g N hle

def selectedV605FiberSymEquiv (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N) :
    selectedV605Fiber O g N ≃
      Sym (↥(selectedV604Missing O)) (N - selectedV604ObservedSum O g) :=
  (selectedV605ResidualEquiv O g N hle).trans
    (Sym.equivNatSumOfFintype (↥(selectedV604Missing O))
      (N - selectedV604ObservedSum O g)).symm

theorem selectedV605OverBudget_impossible (O : Finset A) (g : A → Nat) (N : Nat)
    (hlt : N < selectedV604ObservedSum O g) :
    IsEmpty (selectedV605Fiber O g N) := by
  refine ⟨fun f => ?_⟩
  exact (Nat.not_le_of_lt hlt)
    ((selectedV604Exists_iff O g N).mp ⟨f.val, f.property⟩).1

@[implicit_reducible]
def selectedV605FiberFintype (O : Finset A) (g : A → Nat) (N : Nat) :
    Fintype (selectedV605Fiber O g N) := by
  by_cases hle : selectedV604ObservedSum O g ≤ N
  · exact Fintype.ofEquiv
      (Sym (↥(selectedV604Missing O)) (N - selectedV604ObservedSum O g))
      (selectedV605FiberSymEquiv O g N hle).symm
  · letI : IsEmpty (selectedV605Fiber O g N) :=
      selectedV605OverBudget_impossible O g N (Nat.lt_of_not_ge hle)
    exact Fintype.ofIsEmpty

theorem selectedV605Fiber_finite (O : Finset A) (g : A → Nat) (N : Nat) :
    Finite (selectedV605Fiber O g N) := by
  letI := selectedV605FiberFintype O g N
  infer_instance

theorem selectedV605Fiber_card_feasibleBudget (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N) :
    Nat.card (selectedV605Fiber O g N) =
      Nat.multichoose (selectedV604Missing O).card (N - selectedV604ObservedSum O g) := by
  calc
    Nat.card (selectedV605Fiber O g N) =
        Nat.card (Sym (↥(selectedV604Missing O)) (N - selectedV604ObservedSum O g)) :=
      Nat.card_congr (selectedV605FiberSymEquiv O g N hle)
    _ = _ := by
      rw [Nat.card_eq_fintype_card, Sym.card_sym_eq_multichoose, Fintype.card_coe]

theorem selectedV605Fiber_card_overBudget (O : Finset A) (g : A → Nat) (N : Nat)
    (hlt : N < selectedV604ObservedSum O g) :
    Nat.card (selectedV605Fiber O g N) = 0 := by
  letI := selectedV605OverBudget_impossible O g N hlt
  exact Nat.card_of_isEmpty

theorem selectedV605Fiber_card_exact (O : Finset A) (g : A → Nat) (N : Nat) :
    Nat.card (selectedV605Fiber O g N) =
      if selectedV604ObservedSum O g ≤ N then
        Nat.multichoose (selectedV604Missing O).card (N - selectedV604ObservedSum O g)
      else 0 := by
  by_cases hle : selectedV604ObservedSum O g ≤ N
  · rw [if_pos hle]
    exact selectedV605Fiber_card_feasibleBudget O g N hle
  · rw [if_neg hle]
    exact selectedV605Fiber_card_overBudget O g N (Nat.lt_of_not_ge hle)

theorem selectedV605Fiber_card_choose (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N) :
    Nat.card (selectedV605Fiber O g N) =
      Nat.choose ((selectedV604Missing O).card + (N - selectedV604ObservedSum O g) - 1)
        (N - selectedV604ObservedSum O g) := by
  rw [selectedV605Fiber_card_feasibleBudget O g N hle, Nat.multichoose_eq]

theorem selectedV605Fiber_card_zeroResidual (O : Finset A) (g : A → Nat) (N : Nat)
    (hN : N = selectedV604ObservedSum O g) :
    Nat.card (selectedV605Fiber O g N) = 1 := by
  rw [selectedV605Fiber_card_feasibleBudget O g N (by omega), hN, Nat.sub_self,
    Nat.multichoose_zero_right]

def selectedV605Refine (O P : Finset A) (g : A → Nat) (N : Nat)
    (hOP : O ⊆ P) (f : selectedV605Fiber P g N) :
    selectedV605Fiber O g N :=
  ⟨f.val, fun x hx => f.property.1 x (hOP hx), f.property.2⟩

theorem selectedV605Refine_injective (O P : Finset A) (g : A → Nat) (N : Nat)
    (hOP : O ⊆ P) :
    Function.Injective (selectedV605Refine O P g N hOP) := by
  intro f q h
  apply Subtype.ext
  have hv := congrArg
    (fun z : selectedV605Fiber O g N => z.val) h
  change f.val = q.val at hv
  exact hv

theorem selectedV605Refine_card_le (O P : Finset A) (g : A → Nat) (N : Nat)
    (hOP : O ⊆ P) :
    Nat.card (selectedV605Fiber P g N) ≤ Nat.card (selectedV605Fiber O g N) := by
  letI := selectedV605Fiber_finite O g N
  exact Nat.card_le_card_of_injective _ (selectedV605Refine_injective O P g N hOP)

end FiniteCoordinates

#print axioms selectedV605Fiber
#print axioms selectedV605Residual
#print axioms selectedV605Missing_sum
#print axioms selectedV605Extend
#print axioms selectedV605Extend_observed
#print axioms selectedV605Extend_missing
#print axioms selectedV605Extend_sum
#print axioms selectedV605Restrict
#print axioms selectedV605Restore
#print axioms selectedV605Restore_restrict
#print axioms selectedV605Restrict_restore
#print axioms selectedV605ResidualEquiv
#print axioms selectedV605FiberSymEquiv
#print axioms selectedV605OverBudget_impossible
#print axioms selectedV605FiberFintype
#print axioms selectedV605Fiber_finite
#print axioms selectedV605Fiber_card_feasibleBudget
#print axioms selectedV605Fiber_card_overBudget
#print axioms selectedV605Fiber_card_exact
#print axioms selectedV605Fiber_card_choose
#print axioms selectedV605Fiber_card_zeroResidual
#print axioms selectedV605Refine
#print axioms selectedV605Refine_injective
#print axioms selectedV605Refine_card_le

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
