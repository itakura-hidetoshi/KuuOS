import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
Qi v6.04 R1: exact finite-site budget-constrained descent.
Candidate, not a certification receipt. Retain the v6.03 skeleton and
coordinate type. A finite observed set carries one coherent label
assignment; arbitrary cover compatibility is a separate obligation.
All claims concern natural-number coordinates of a fixed skeleton.
No assertion of arbitrary raw 18D/19D/20D recovery or action authority.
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

@[implicit_reducible]
def selectedV604SiteFintype : (s : SelectedStrictOnlyChainTree) →
    Fintype (selectedV603Sites s)
  | .leaf => inferInstanceAs (Fintype Unit)
  | .joined a b =>
      letI : Fintype (selectedV603Sites a) := selectedV604SiteFintype a
      letI : Fintype (selectedV603Sites b) := selectedV604SiteFintype b
      inferInstanceAs (Fintype (Option (Sum (selectedV603Sites a) (selectedV603Sites b))))

def selectedV604Card (s : SelectedStrictOnlyChainTree) : Nat :=
  @Fintype.card (selectedV603Sites s) (selectedV604SiteFintype s)

theorem selectedV604Card_siteCount (s : SelectedStrictOnlyChainTree) :
    selectedV604Card s = selectedV603SiteCount s := by
  induction s with
  | leaf =>
      change Fintype.card Unit = 1
      simp
  | joined a b ihA ihB =>
      letI : Fintype (selectedV603Sites a) := selectedV604SiteFintype a
      letI : Fintype (selectedV603Sites b) := selectedV604SiteFintype b
      change Fintype.card (Option (Sum (selectedV603Sites a) (selectedV603Sites b))) =
        1 + selectedV603SiteCount a + selectedV603SiteCount b
      rw [Fintype.card_option, Fintype.card_sum]
      change selectedV604Card a + selectedV604Card b + 1 =
        1 + selectedV603SiteCount a + selectedV603SiteCount b
      omega

theorem selectedV604Card_leafCount (s : SelectedStrictOnlyChainTree) :
    selectedV604Card s + 1 = 2 * selectedV603LeafCount s := by
  rw [selectedV604Card_siteCount, selectedV603SiteCount_leafCount]

def selectedV604Sum (s : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites s → Nat) : Nat :=
  letI := selectedV604SiteFintype s
  ∑ x, f x

theorem selectedV604Sum_budget (s : SelectedStrictOnlyChainTree) :
    ∀ f : selectedV603Sites s → Nat,
      selectedV604Sum s f = selectedV603Budget s f := by
  induction s with
  | leaf =>
      intro f
      change (∑ x : Unit, f x) = f ()
      simp
  | joined a b ihA ihB =>
      intro f
      letI : Fintype (selectedV603Sites a) := selectedV604SiteFintype a
      letI : Fintype (selectedV603Sites b) := selectedV604SiteFintype b
      change (∑ x : Option (Sum (selectedV603Sites a) (selectedV603Sites b)), f x) =
        f none + selectedV603Budget a (fun j => f (some (.inl j))) +
          selectedV603Budget b (fun j => f (some (.inr j)))
      rw [Fintype.sum_option, Fintype.sum_sum_type]
      change f none + (selectedV604Sum a (fun j => f (some (.inl j))) +
        selectedV604Sum b (fun j => f (some (.inr j)))) = _
      rw [ihA, ihB]
      omega

section FiniteCoordinates

variable {A : Type uSite} [Fintype A] [DecidableEq A]

def selectedV604Missing (O : Finset A) : Finset A :=
  Finset.univ \ O

theorem selectedV604MemMissing_iff (O : Finset A) (x : A) :
    x ∈ selectedV604Missing O ↔ x ∉ O := by
  simp [selectedV604Missing]

def selectedV604ObservedSum (O : Finset A) (g : A → Nat) : Nat :=
  ∑ x ∈ O, g x

def selectedV604Completion (O : Finset A) (g : A → Nat)
    (N : Nat) (f : A → Nat) : Prop :=
  (∀ x ∈ O, f x = g x) ∧ (∑ x, f x) = N

theorem selectedV604Sum_split (O : Finset A) (g f : A → Nat)
    (h : ∀ x ∈ O, f x = g x) :
    (∑ x, f x) = selectedV604ObservedSum O g +
      ∑ x ∈ selectedV604Missing O, f x := by
  have hs : (∑ x ∈ selectedV604Missing O, f x) +
      (∑ x ∈ O, f x) = ∑ x, f x :=
    Finset.sum_sdiff (f := f) (Finset.subset_univ O)
  have ho : (∑ x ∈ O, f x) = selectedV604ObservedSum O g :=
    Finset.sum_congr rfl h
  rw [ho] at hs
  omega

def selectedV604Fill (O : Finset A) (g v : A → Nat) : A → Nat :=
  fun x => if x ∈ O then g x else v x

omit [Fintype A] in
theorem selectedV604Fill_observed {A : Type uSite} [Fintype A] [DecidableEq A]
    (O : Finset A) (g v : A → Nat) :
    ∀ x ∈ O, selectedV604Fill O g v x = g x := by
  intro x hx
  simp [selectedV604Fill, hx]

theorem selectedV604Fill_missing (O : Finset A) (g v : A → Nat)
    (x : A) (hx : x ∈ selectedV604Missing O) :
    selectedV604Fill O g v x = v x := by
  have hn := (selectedV604MemMissing_iff O x).mp hx
  simp [selectedV604Fill, hn]

theorem selectedV604Fill_sum (O : Finset A) (g v : A → Nat) :
    (∑ x, selectedV604Fill O g v x) =
      selectedV604ObservedSum O g + ∑ x ∈ selectedV604Missing O, v x := by
  rw [selectedV604Sum_split O g _ (selectedV604Fill_observed O g v)]
  exact congrArg (fun n => selectedV604ObservedSum O g + n)
    (Finset.sum_congr rfl (fun x hx => selectedV604Fill_missing O g v x hx))

def selectedV604Deposit (a : A) (B : Nat) : A → Nat :=
  fun x => if x = a then B else 0

theorem selectedV604Deposit_sum (O : Finset A) (a : A) (B : Nat)
    (ha : a ∉ O) :
    (∑ x ∈ selectedV604Missing O, selectedV604Deposit a B x) = B := by
  calc
    _ = selectedV604Deposit a B a :=
      Finset.sum_eq_single_of_mem a ((selectedV604MemMissing_iff O a).mpr ha)
        (fun b _ hne => by simp [selectedV604Deposit, hne])
    _ = B := by simp [selectedV604Deposit]

theorem selectedV604Zero_completion (O : Finset A) (g : A → Nat) (N : Nat)
    (hN : N = selectedV604ObservedSum O g) :
    selectedV604Completion O g N (selectedV604Fill O g (fun _ => 0)) := by
  refine ⟨selectedV604Fill_observed O g _, ?_⟩
  rw [selectedV604Fill_sum]
  simp [hN]

theorem selectedV604Deposit_completion (O : Finset A) (g : A → Nat) (N : Nat)
    (hle : selectedV604ObservedSum O g ≤ N) (a : A) (ha : a ∉ O) :
    selectedV604Completion O g N
      (selectedV604Fill O g (selectedV604Deposit a (N - selectedV604ObservedSum O g))) := by
  refine ⟨selectedV604Fill_observed O g _, ?_⟩
  rw [selectedV604Fill_sum, selectedV604Deposit_sum O a _ ha]
  omega

theorem selectedV604Exists_iff (O : Finset A) (g : A → Nat) (N : Nat) :
    (∃ f : A → Nat, selectedV604Completion O g N f) ↔
      selectedV604ObservedSum O g ≤ N ∧
      (N = selectedV604ObservedSum O g ∨ ∃ a : A, a ∉ O) := by
  constructor
  · rintro ⟨f, hf⟩
    have hs := selectedV604Sum_split O g f hf.1
    have ht := hf.2
    have hle : selectedV604ObservedSum O g ≤ N := by omega
    refine ⟨hle, ?_⟩
    by_cases heq : N = selectedV604ObservedSum O g
    · exact Or.inl heq
    · right
      by_contra hn
      have hm : (∑ x ∈ selectedV604Missing O, f x) = 0 :=
        Finset.sum_eq_zero (fun x hx =>
          False.elim (hn ⟨x, (selectedV604MemMissing_iff O x).mp hx⟩))
      omega
  · rintro ⟨hle, heq | ⟨a, ha⟩⟩
    · exact ⟨_, selectedV604Zero_completion O g N heq⟩
    · exact ⟨_, selectedV604Deposit_completion O g N hle a ha⟩

theorem selectedV604Completion_eq_zero (O : Finset A) (g : A → Nat) (N : Nat)
    (hN : N = selectedV604ObservedSum O g) (f q : A → Nat)
    (hf : selectedV604Completion O g N f)
    (hq : selectedV604Completion O g N q) : f = q := by
  have sf := selectedV604Sum_split O g f hf.1
  have sq := selectedV604Sum_split O g q hq.1
  have tf := hf.2
  have tq := hq.2
  have zf : (∑ x ∈ selectedV604Missing O, f x) = 0 := by omega
  have zq : (∑ x ∈ selectedV604Missing O, q x) = 0 := by omega
  funext x
  by_cases hx : x ∈ O
  · exact (hf.1 x hx).trans (hq.1 x hx).symm
  · have hm := (selectedV604MemMissing_iff O x).mpr hx
    have lf : f x ≤ ∑ y ∈ selectedV604Missing O, f y :=
      Finset.single_le_sum (fun y _ => Nat.zero_le (f y)) hm
    have lq : q x ≤ ∑ y ∈ selectedV604Missing O, q y :=
      Finset.single_le_sum (fun y _ => Nat.zero_le (q y)) hm
    omega

theorem selectedV604Completion_eq_singleMissing (O : Finset A) (g : A → Nat)
    (N : Nat) (hsub : ∀ x y : A, x ∉ O → y ∉ O → x = y)
    (f q : A → Nat) (hf : selectedV604Completion O g N f)
    (hq : selectedV604Completion O g N q) : f = q := by
  have sf := selectedV604Sum_split O g f hf.1
  have sq := selectedV604Sum_split O g q hq.1
  have tf := hf.2
  have tq := hq.2
  funext x
  by_cases hx : x ∈ O
  · exact (hf.1 x hx).trans (hq.1 x hx).symm
  · have hm := (selectedV604MemMissing_iff O x).mpr hx
    have ef : (∑ y ∈ selectedV604Missing O, f y) = f x :=
      Finset.sum_eq_single_of_mem x hm (fun y hy hne =>
        False.elim (hne (hsub y x ((selectedV604MemMissing_iff O y).mp hy) hx)))
    have eq : (∑ y ∈ selectedV604Missing O, q y) = q x :=
      Finset.sum_eq_single_of_mem x hm (fun y hy hne =>
        False.elim (hne (hsub y x ((selectedV604MemMissing_iff O y).mp hy) hx)))
    omega

theorem selectedV604TwoMissing_obstruction (O : Finset A) (g : A → Nat)
    (N : Nat) (hlt : selectedV604ObservedSum O g < N)
    (a b : A) (ha : a ∉ O) (hb : b ∉ O) (hne : a ≠ b) :
    ∃ f q : A → Nat, selectedV604Completion O g N f ∧
      selectedV604Completion O g N q ∧ f ≠ q := by
  let B := N - selectedV604ObservedSum O g
  let f := selectedV604Fill O g (selectedV604Deposit a B)
  let q := selectedV604Fill O g (selectedV604Deposit b B)
  refine ⟨f, q, selectedV604Deposit_completion O g N (Nat.le_of_lt hlt) a ha,
    selectedV604Deposit_completion O g N (Nat.le_of_lt hlt) b hb, ?_⟩
  intro he
  have hv : f a = q a := congrFun he a
  have hB : B = 0 := by
    simpa [f, q, selectedV604Fill, selectedV604Deposit, ha, hne] using hv
  change N - selectedV604ObservedSum O g = 0 at hB
  omega

theorem selectedV604ExistsUnique_iff (O : Finset A) (g : A → Nat) (N : Nat) :
    (∃! f : A → Nat, selectedV604Completion O g N f) ↔
      selectedV604ObservedSum O g ≤ N ∧
      (N = selectedV604ObservedSum O g ∨ ∃ a : A, a ∉ O) ∧
      (N = selectedV604ObservedSum O g ∨
        ∀ a b : A, a ∉ O → b ∉ O → a = b) := by
  constructor
  · rintro ⟨f, hf, hu⟩
    have he := (selectedV604Exists_iff O g N).mp ⟨f, hf⟩
    refine ⟨he.1, he.2, ?_⟩
    by_cases hz : N = selectedV604ObservedSum O g
    · exact Or.inl hz
    · right
      intro a b ha hb
      by_contra hne
      have hlt : selectedV604ObservedSum O g < N := by omega
      obtain ⟨p, q, hp, hq, hpq⟩ :=
        selectedV604TwoMissing_obstruction O g N hlt a b ha hb hne
      exact hpq ((hu p hp).trans (hu q hq).symm)
  · rintro ⟨hle, hex, hu⟩
    obtain ⟨f, hf⟩ := (selectedV604Exists_iff O g N).mpr ⟨hle, hex⟩
    refine ⟨f, hf, ?_⟩
    intro q hq
    rcases hu with hz | hsub
    · exact selectedV604Completion_eq_zero O g N hz q f hq hf
    · exact selectedV604Completion_eq_singleMissing O g N hsub q f hq hf

end FiniteCoordinates

def selectedV604ContextOf (s : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites s → Nat) : SelectedV588UnitFreeTerm :=
  selectedV602Decode (selectedV603Rebuild s f)

theorem selectedV604Context_packet (s : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites s → Nat) :
    selectedV603ContextPacket (selectedV604ContextOf s f) = ⟨s, f⟩ := by
  change selectedV603Split
    (selectedV602Encode (selectedV602Decode (selectedV603Rebuild s f))) = ⟨s, f⟩
  rw [selectedV602Encode_decode, selectedV603Split_rebuild]

theorem selectedV604Context_skeleton (s : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites s → Nat) :
    selectedV602Skeleton (selectedV604ContextOf s f) = s := by
  rw [← selectedV603Context_skeleton, selectedV604Context_packet]

theorem selectedV604Context_budget (s : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites s → Nat) :
    selectedV602ReverseCount (selectedV604ContextOf s f) = selectedV604Sum s f := by
  rw [← selectedV602RunWeight_encode, selectedV604ContextOf,
    selectedV602Encode_decode, selectedV603Rebuild_weight, selectedV604Sum_budget]

theorem selectedV604Context_eq_iff (s : SelectedStrictOnlyChainTree)
    (f q : selectedV603Sites s → Nat) :
    selectedV604ContextOf s f = selectedV604ContextOf s q ↔ f = q := by
  constructor
  · intro h
    have hp : (⟨s, f⟩ : SelectedV603Packet) = ⟨s, q⟩ := by
      simpa only [selectedV604Context_packet] using congrArg selectedV603ContextPacket h
    exact eq_of_heq (Sigma.mk.inj hp).2
  · intro h
    rw [h]

#print axioms selectedV604SiteFintype
#print axioms selectedV604Card
#print axioms selectedV604Card_siteCount
#print axioms selectedV604Card_leafCount
#print axioms selectedV604Sum
#print axioms selectedV604Sum_budget
#print axioms selectedV604Missing
#print axioms selectedV604MemMissing_iff
#print axioms selectedV604ObservedSum
#print axioms selectedV604Completion
#print axioms selectedV604Sum_split
#print axioms selectedV604Fill
#print axioms selectedV604Fill_observed
#print axioms selectedV604Fill_missing
#print axioms selectedV604Fill_sum
#print axioms selectedV604Deposit
#print axioms selectedV604Deposit_sum
#print axioms selectedV604Zero_completion
#print axioms selectedV604Deposit_completion
#print axioms selectedV604Exists_iff
#print axioms selectedV604Completion_eq_zero
#print axioms selectedV604Completion_eq_singleMissing
#print axioms selectedV604TwoMissing_obstruction
#print axioms selectedV604ExistsUnique_iff
#print axioms selectedV604ContextOf
#print axioms selectedV604Context_packet
#print axioms selectedV604Context_skeleton
#print axioms selectedV604Context_budget
#print axioms selectedV604Context_eq_iff

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
