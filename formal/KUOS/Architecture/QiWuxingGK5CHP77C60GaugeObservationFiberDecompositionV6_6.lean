import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeResidualFiberCardinalityV6_5
import Mathlib.Logic.Equiv.Sum
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Finset.Card

/-!
Qi v6.06 R1: observation-induced residual fiber decomposition.
Partition the entire finite coordinate fiber by a new observation at a
missing site, keeping the same skeleton and budget. The observed value
is an index, not a preference or probability. No cross-skeleton or raw
18D recovery assertion, and no action authority.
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

section Labels

variable {A : Type uSite} [DecidableEq A]

def selectedV606Label (g : A → Nat) (x : A) (k : Nat) : A → Nat :=
  fun y => if y = x then k else g y

theorem selectedV606Label_self (g : A → Nat) (x : A) (k : Nat) :
    selectedV606Label g x k x = k := by
  simp [selectedV606Label]

theorem selectedV606Label_other (g : A → Nat) (x y : A) (k : Nat)
    (hne : y ≠ x) : selectedV606Label g x k y = g y := by
  simp [selectedV606Label, hne]

theorem selectedV606ObservedSum_insert (O : Finset A) (g : A → Nat)
    (x : A) (hx : x ∉ O) (k : Nat) :
    selectedV604ObservedSum (insert x O) (selectedV606Label g x k) =
      selectedV604ObservedSum O g + k := by
  have hs : (∑ y ∈ O, selectedV606Label g x k y) =
      selectedV604ObservedSum O g := by
    apply Finset.sum_congr rfl
    intro y hy
    exact selectedV606Label_other g x y k (by
      intro he
      subst y
      exact hx hy)
  change (∑ y ∈ insert x O, selectedV606Label g x k y) = _
  rw [Finset.sum_insert hx, selectedV606Label_self, hs, Nat.add_comm]

end Labels

section FiniteCoordinates

variable {A : Type uSite} [Fintype A] [DecidableEq A]

theorem selectedV606Missing_insert (O : Finset A) (x : A) :
    selectedV604Missing (insert x O) = (selectedV604Missing O).erase x := by
  ext y
  simp only [selectedV604MemMissing_iff, Finset.mem_insert, Finset.mem_erase, not_or]

theorem selectedV606Missing_card (O : Finset A) (x : A) (hx : x ∉ O) :
    (selectedV604Missing (insert x O)).card =
      (selectedV604Missing O).card - 1 := by
  rw [selectedV606Missing_insert,
    Finset.card_erase_of_mem ((selectedV604MemMissing_iff O x).mpr hx)]

def selectedV606Branch (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (k : Nat) :=
  selectedV605Fiber (insert x O) (selectedV606Label g x k) N

theorem selectedV606Observed_le (O : Finset A) (g : A → Nat) (N : Nat)
    (f : selectedV605Fiber O g N) :
    selectedV604ObservedSum O g ≤ N :=
  ((selectedV604Exists_iff O g N).mp ⟨f.val, f.property⟩).1

theorem selectedV606Value_le (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (f : selectedV605Fiber O g N) :
    f.val x ≤ N - selectedV604ObservedSum O g := by
  have hs := selectedV604Sum_split O g f.val f.property.1
  have ht : (∑ y : A, f.val y) = N := f.property.2
  rw [ht] at hs
  have hb : f.val x ≤ ∑ y ∈ selectedV604Missing O, f.val y :=
    Finset.single_le_sum (fun y _ => Nat.zero_le (f.val y))
      ((selectedV604MemMissing_iff O x).mpr hx)
  omega

def selectedV606Observe (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (f : selectedV605Fiber O g N) :
    Fin (N - selectedV604ObservedSum O g + 1) :=
  ⟨f.val x, Nat.lt_succ_of_le (selectedV606Value_le O g N x hx f)⟩

theorem selectedV606Branch_old (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (k : Nat) (q : selectedV606Branch O g N x k)
    (y : A) (hy : y ∈ O) : q.val y = g y := by
  have hne : y ≠ x := by
    intro he
    subst y
    exact hx hy
  exact (q.property.1 y (Finset.mem_insert_of_mem hy)).trans
    (selectedV606Label_other g x y k hne)

theorem selectedV606Branch_new (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (k : Nat) (q : selectedV606Branch O g N x k) :
    q.val x = k :=
  (q.property.1 x (Finset.mem_insert_self x O)).trans
    (selectedV606Label_self g x k)

def selectedV606Forget (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (k : Nat) (q : selectedV606Branch O g N x k) :
    selectedV605Fiber O g N :=
  ⟨q.val, selectedV606Branch_old O g N x hx k q, q.property.2⟩

theorem selectedV606Forget_injective (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (k : Nat) :
    Function.Injective (selectedV606Forget O g N x hx k) := by
  intro f q h
  apply Subtype.ext
  have hv := congrArg (fun z : selectedV605Fiber O g N => z.val) h
  change f.val = q.val at hv
  exact hv

theorem selectedV606Forget_disjoint (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (j k : Nat)
    (p : selectedV606Branch O g N x j) (q : selectedV606Branch O g N x k)
    (h : selectedV606Forget O g N x hx j p =
      selectedV606Forget O g N x hx k q) : j = k := by
  have hv := congrArg (fun z : selectedV605Fiber O g N => z.val x) h
  change p.val x = q.val x at hv
  exact (selectedV606Branch_new O g N x j p).symm.trans
    (hv.trans (selectedV606Branch_new O g N x k q))

def selectedV606BranchEquiv (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (k : Fin (N - selectedV604ObservedSum O g + 1)) :
    {f : selectedV605Fiber O g N // selectedV606Observe O g N x hx f = k} ≃
      selectedV606Branch O g N x k.val where
  toFun f := by
    refine ⟨f.val.val, ?_, f.val.property.2⟩
    intro y hy
    rcases Finset.mem_insert.mp hy with he | hm
    · subst y
      have hk := congrArg
        (fun j : Fin (N - selectedV604ObservedSum O g + 1) => j.val) f.property
      change f.val.val x = k.val at hk
      exact hk.trans (selectedV606Label_self g x k.val).symm
    · have hne : y ≠ x := by
        intro he
        subst y
        exact hx hm
      exact (f.val.property.1 y hm).trans
        (selectedV606Label_other g x y k.val hne).symm
  invFun q := by
    refine ⟨selectedV606Forget O g N x hx k.val q, ?_⟩
    apply Fin.ext
    change q.val x = k.val
    exact selectedV606Branch_new O g N x k.val q
  left_inv := by
    intro f
    apply Subtype.ext
    apply Subtype.ext
    rfl
  right_inv := by
    intro q
    apply Subtype.ext
    rfl

def selectedV606Decompose (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) :
    selectedV605Fiber O g N ≃
      (Σ k : Fin (N - selectedV604ObservedSum O g + 1),
        selectedV606Branch O g N x k.val) :=
  (Equiv.sigmaFiberEquiv (selectedV606Observe O g N x hx)).symm.trans
    (Equiv.sigmaCongrRight (selectedV606BranchEquiv O g N x hx))

theorem selectedV606Partition_card (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) :
    Nat.card (selectedV605Fiber O g N) =
      ∑ k : Fin (N - selectedV604ObservedSum O g + 1),
        Nat.card (selectedV606Branch O g N x k.val) := by
  letI : ∀ k : Fin (N - selectedV604ObservedSum O g + 1),
      Fintype (selectedV606Branch O g N x k.val) :=
    fun k => selectedV605FiberFintype (insert x O) (selectedV606Label g x k.val) N
  calc
    _ = Nat.card (Σ k : Fin (N - selectedV604ObservedSum O g + 1),
        selectedV606Branch O g N x k.val) :=
      Nat.card_congr (selectedV606Decompose O g N x hx)
    _ = Fintype.card (Σ k : Fin (N - selectedV604ObservedSum O g + 1),
        selectedV606Branch O g N x k.val) := Nat.card_eq_fintype_card
    _ = ∑ k : Fin (N - selectedV604ObservedSum O g + 1),
        Fintype.card (selectedV606Branch O g N x k.val) := Fintype.card_sigma
    _ = _ := Finset.sum_congr rfl (fun _ _ => Nat.card_eq_fintype_card.symm)

theorem selectedV606Branch_card (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (hle : selectedV604ObservedSum O g ≤ N)
    (k : Fin (N - selectedV604ObservedSum O g + 1)) :
    Nat.card (selectedV606Branch O g N x k.val) =
      Nat.multichoose ((selectedV604Missing O).card - 1)
        (N - selectedV604ObservedSum O g - k.val) := by
  have hk : k.val ≤ N - selectedV604ObservedSum O g :=
    Nat.le_of_lt_succ k.isLt
  have hb : selectedV604ObservedSum (insert x O) (selectedV606Label g x k.val) ≤ N := by
    rw [selectedV606ObservedSum_insert O g x hx]
    omega
  unfold selectedV606Branch
  rw [selectedV605Fiber_card_feasibleBudget _ _ _ hb,
    selectedV606Missing_card O x hx, selectedV606ObservedSum_insert O g x hx]
  have he : N - (selectedV604ObservedSum O g + k.val) =
      N - selectedV604ObservedSum O g - k.val := by omega
  rw [he]

theorem selectedV606Multichoose_partition (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (hle : selectedV604ObservedSum O g ≤ N) :
    Nat.multichoose (selectedV604Missing O).card (N - selectedV604ObservedSum O g) =
      ∑ k : Fin (N - selectedV604ObservedSum O g + 1),
        Nat.multichoose ((selectedV604Missing O).card - 1)
          (N - selectedV604ObservedSum O g - k.val) := by
  rw [← selectedV605Fiber_card_feasibleBudget O g N hle,
    selectedV606Partition_card O g N x hx]
  exact Finset.sum_congr rfl
    (fun k _ => selectedV606Branch_card O g N x hx hle k)

theorem selectedV606Branch_card_le (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (k : Nat) :
    Nat.card (selectedV606Branch O g N x k) ≤ Nat.card (selectedV605Fiber O g N) := by
  letI := selectedV605Fiber_finite O g N
  exact Nat.card_le_card_of_injective _ (selectedV606Forget_injective O g N x hx k)

theorem selectedV606Branch_outside_impossible (O : Finset A) (g : A → Nat) (N : Nat)
    (x : A) (hx : x ∉ O) (k : Nat)
    (hk : N - selectedV604ObservedSum O g < k) :
    IsEmpty (selectedV606Branch O g N x k) := by
  refine ⟨fun q => ?_⟩
  have h := selectedV606Value_le O g N x hx (selectedV606Forget O g N x hx k q)
  change q.val x ≤ N - selectedV604ObservedSum O g at h
  rw [selectedV606Branch_new O g N x k q] at h
  omega

end FiniteCoordinates

#print axioms selectedV606Label
#print axioms selectedV606Label_self
#print axioms selectedV606Label_other
#print axioms selectedV606ObservedSum_insert
#print axioms selectedV606Missing_insert
#print axioms selectedV606Missing_card
#print axioms selectedV606Branch
#print axioms selectedV606Observed_le
#print axioms selectedV606Value_le
#print axioms selectedV606Observe
#print axioms selectedV606Branch_old
#print axioms selectedV606Branch_new
#print axioms selectedV606Forget
#print axioms selectedV606Forget_injective
#print axioms selectedV606Forget_disjoint
#print axioms selectedV606BranchEquiv
#print axioms selectedV606Decompose
#print axioms selectedV606Partition_card
#print axioms selectedV606Branch_card
#print axioms selectedV606Multichoose_partition
#print axioms selectedV606Branch_card_le
#print axioms selectedV606Branch_outside_impossible

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
