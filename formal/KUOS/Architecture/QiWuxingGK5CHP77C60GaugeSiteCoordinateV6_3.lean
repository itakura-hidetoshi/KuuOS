import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2

/-!
Qi v6.03 R1B candidate (static warning prevention; R1 preserved) — skeleton-indexed site coordinates.
Parent source: v6.02 R2, validation HEAD
6f768efc9185d3f75e944d884870f37d6325c8a7,
blob 0dd76ffa57c740d727ee621b6a3ca6f737f06bcf.
This candidate is NOT Lean-checked. It does not change any old declaration,
root import, pin, or assumption. Raw claims retain the original fixed fiber.
-/

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uSix uIndex

namespace KUOS.Architecture.WuxingPentagonUnified
namespace FivefoldP77FiniteRefinement
namespace PentagonAdjoinedSixCell

open KUOS.Architecture.WuxingCyclicPaths
open Kuu.F112.Physical

/-- Every node has a site. At a join, none is the root and some
(inl/inr ...) is a site in the ordered left/right subtree. -/
def selectedV603Sites : SelectedStrictOnlyChainTree → Type
  | .leaf => Unit
  | .joined a b => Option (Sum (selectedV603Sites a) (selectedV603Sites b))

abbrev SelectedV603Packet :=
  Σ s : SelectedStrictOnlyChainTree, selectedV603Sites s → Nat

def selectedV603PackJoin (n : Nat) (p q : SelectedV603Packet) :
    SelectedV603Packet :=
  match p, q with
  | ⟨a, f⟩, ⟨b, g⟩ =>
      ⟨.joined a b, fun i =>
        match i with
        | none => n
        | some (.inl j) => f j
        | some (.inr j) => g j⟩

def selectedV603Split : SelectedV602RunTree → SelectedV603Packet
  | .leaf n => ⟨.leaf, fun _ => n⟩
  | .joined n a b =>
      selectedV603PackJoin n (selectedV603Split a) (selectedV603Split b)

def selectedV603Rebuild : (s : SelectedStrictOnlyChainTree) →
    (selectedV603Sites s → Nat) → SelectedV602RunTree
  | .leaf, f => .leaf (f ())
  | .joined a b, f => .joined (f none)
      (selectedV603Rebuild a (fun j => f (some (.inl j))))
      (selectedV603Rebuild b (fun j => f (some (.inr j))))

def selectedV603Unpack (p : SelectedV603Packet) : SelectedV602RunTree :=
  selectedV603Rebuild p.1 p.2

theorem selectedV603Unpack_packJoin (n : Nat) (p q : SelectedV603Packet) :
    selectedV603Unpack (selectedV603PackJoin n p q) =
      .joined n (selectedV603Unpack p) (selectedV603Unpack q) := by
  cases p
  cases q
  rfl

theorem selectedV603PackJoin_restrict (a b : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites (.joined a b) → Nat) :
    selectedV603PackJoin (f none)
      ⟨a, fun j => f (some (.inl j))⟩
      ⟨b, fun j => f (some (.inr j))⟩ = ⟨.joined a b, f⟩ := by
  have hf : (fun i : selectedV603Sites (.joined a b) =>
      match i with
      | none => f none
      | some (.inl j) => f (some (.inl j))
      | some (.inr j) => f (some (.inr j))) = f := by
    funext i
    change Option (Sum (selectedV603Sites a) (selectedV603Sites b)) at i
    cases i with
    | none => rfl
    | some j => cases j <;> rfl
  exact congrArg (fun g : selectedV603Sites (.joined a b) → Nat =>
    (⟨.joined a b, g⟩ : SelectedV603Packet)) hf

theorem selectedV603Unpack_split (t : SelectedV602RunTree) :
    selectedV603Unpack (selectedV603Split t) = t := by
  induction t with
  | leaf n => rfl
  | joined n a b ihA ihB =>
      change selectedV603Unpack
        (selectedV603PackJoin n (selectedV603Split a) (selectedV603Split b)) = _
      rw [selectedV603Unpack_packJoin, ihA, ihB]

theorem selectedV603Split_rebuild (s : SelectedStrictOnlyChainTree) :
    ∀ f : selectedV603Sites s → Nat,
      selectedV603Split (selectedV603Rebuild s f) = ⟨s, f⟩ := by
  induction s with
  | leaf =>
      intro f
      have hf : (fun _ : selectedV603Sites .leaf => f ()) = f := by
        funext i
        change Unit at i
        cases i
        rfl
      exact congrArg (fun g : selectedV603Sites .leaf → Nat =>
        (⟨.leaf, g⟩ : SelectedV603Packet)) hf
  | joined a b ihA ihB =>
      intro f
      change selectedV603PackJoin (f none)
        (selectedV603Split (selectedV603Rebuild a
          (fun j => f (some (.inl j)))))
        (selectedV603Split (selectedV603Rebuild b
          (fun j => f (some (.inr j))))) = ⟨.joined a b, f⟩
      rw [ihA, ihB]
      exact selectedV603PackJoin_restrict a b f

theorem selectedV603Split_unpack (p : SelectedV603Packet) :
    selectedV603Split (selectedV603Unpack p) = p := by
  cases p with
  | mk s f => exact selectedV603Split_rebuild s f

def selectedV603SiteNormalForm : SelectedV602RunTree ≃ SelectedV603Packet where
  toFun := selectedV603Split
  invFun := selectedV603Unpack
  left_inv := selectedV603Unpack_split
  right_inv := selectedV603Split_unpack

theorem selectedV603Forget_rebuild (s : SelectedStrictOnlyChainTree) :
    ∀ f : selectedV603Sites s → Nat,
      selectedV602ForgetLabels (selectedV603Rebuild s f) = s := by
  induction s with
  | leaf => intro f; rfl
  | joined a b ihA ihB =>
      intro f
      change SelectedStrictOnlyChainTree.joined
        (selectedV602ForgetLabels (selectedV603Rebuild a
          (fun j => f (some (.inl j)))))
        (selectedV602ForgetLabels (selectedV603Rebuild b
          (fun j => f (some (.inr j))))) = .joined a b
      rw [ihA, ihB]

theorem selectedV603Forget_unpack (p : SelectedV603Packet) :
    selectedV602ForgetLabels (selectedV603Unpack p) = p.1 :=
  selectedV603Forget_rebuild p.1 p.2

theorem selectedV603Split_skeleton (t : SelectedV602RunTree) :
    (selectedV603Split t).1 = selectedV602ForgetLabels t := by
  have h := selectedV603Forget_unpack (selectedV603Split t)
  rw [selectedV603Unpack_split] at h
  exact h.symm

def selectedV603ContextPacket (t : SelectedV588UnitFreeTerm) :
    SelectedV603Packet := selectedV603Split (selectedV602Encode t)

def selectedV603ContextNormalForm : SelectedV588UnitFreeTerm ≃ SelectedV603Packet where
  toFun := selectedV603ContextPacket
  invFun := fun p => selectedV602Decode (selectedV603Unpack p)
  left_inv := by
    intro t
    change selectedV602Decode
      (selectedV603Unpack (selectedV603Split (selectedV602Encode t))) = t
    rw [selectedV603Unpack_split, selectedV602Decode_encode]
  right_inv := by
    intro p
    change selectedV603Split
      (selectedV602Encode (selectedV602Decode (selectedV603Unpack p))) = p
    rw [selectedV602Encode_decode, selectedV603Split_unpack]

theorem selectedV603ContextPacket_injective :
    Function.Injective selectedV603ContextPacket :=
  selectedV603ContextNormalForm.injective

theorem selectedV603Context_skeleton (t : SelectedV588UnitFreeTerm) :
    (selectedV603ContextPacket t).1 = selectedV602Skeleton t := by
  change (selectedV603Split (selectedV602Encode t)).1 = _
  rw [selectedV603Split_skeleton, selectedV602Forget_encode]

/-- Recursive structural site count; a Fintype.card bridge is deferred. -/
def selectedV603SiteCount : SelectedStrictOnlyChainTree → Nat
  | .leaf => 1
  | .joined a b => 1 + selectedV603SiteCount a + selectedV603SiteCount b

def selectedV603LeafCount : SelectedStrictOnlyChainTree → Nat
  | .leaf => 1
  | .joined a b => selectedV603LeafCount a + selectedV603LeafCount b

theorem selectedV603SiteCount_leafCount (s : SelectedStrictOnlyChainTree) :
    selectedV603SiteCount s + 1 = 2 * selectedV603LeafCount s := by
  induction s with
  | leaf => rfl
  | joined a b ihA ihB =>
      change 1 + selectedV603SiteCount a + selectedV603SiteCount b + 1 =
        2 * (selectedV603LeafCount a + selectedV603LeafCount b)
      omega

def selectedV603Root : (s : SelectedStrictOnlyChainTree) → selectedV603Sites s
  | .leaf => ()
  | .joined _ _ => none

def selectedV603Budget : (s : SelectedStrictOnlyChainTree) →
    (selectedV603Sites s → Nat) → Nat
  | .leaf, f => f ()
  | .joined a b, f => f none +
      selectedV603Budget a (fun j => f (some (.inl j))) +
      selectedV603Budget b (fun j => f (some (.inr j)))

theorem selectedV603Rebuild_root (s : SelectedStrictOnlyChainTree)
    (f : selectedV603Sites s → Nat) :
    selectedV602RootLabel (selectedV603Rebuild s f) = f (selectedV603Root s) := by
  cases s <;> rfl

theorem selectedV603Rebuild_weight (s : SelectedStrictOnlyChainTree) :
    ∀ f : selectedV603Sites s → Nat,
      selectedV602RunWeight (selectedV603Rebuild s f) = selectedV603Budget s f := by
  induction s with
  | leaf => intro f; rfl
  | joined a b ihA ihB =>
      intro f
      change f none + selectedV602RunWeight (selectedV603Rebuild a
        (fun j => f (some (.inl j)))) + selectedV602RunWeight
        (selectedV603Rebuild b (fun j => f (some (.inr j)))) =
        f none + selectedV603Budget a (fun j => f (some (.inl j))) +
          selectedV603Budget b (fun j => f (some (.inr j)))
      rw [ihA, ihB]

/-- Local restrictions over one fixed skeleton only. -/
def selectedV603Compatible {s : SelectedStrictOnlyChainTree} {I : Type uIndex}
    (U : I → selectedV603Sites s → Prop)
    (g : ∀ i x, U i x → Nat) : Prop :=
  ∀ i j x (hi : U i x) (hj : U j x), g i x hi = g j x hj

def selectedV603Glue {s : SelectedStrictOnlyChainTree} {I : Type uIndex}
    (U : I → selectedV603Sites s → Prop)
    (g : ∀ i x, U i x → Nat)
    (pick : selectedV603Sites s → I)
    (cover : ∀ x, U (pick x) x) : selectedV603Sites s → Nat :=
  fun x => g (pick x) x (cover x)

/-- The cover is supplied explicitly. No selection of a preferred
incompatible local value can establish descent. -/
theorem selectedV603Glue_iff {s : SelectedStrictOnlyChainTree} {I : Type uIndex}
    (U : I → selectedV603Sites s → Prop)
    (g : ∀ i x, U i x → Nat)
    (pick : selectedV603Sites s → I)
    (cover : ∀ x, U (pick x) x) :
    (∃! f : selectedV603Sites s → Nat, ∀ i x (h : U i x), f x = g i x h) ↔
      selectedV603Compatible U g := by
  constructor
  · rintro ⟨f, hf, _⟩
    intro i j x hi hj
    exact (hf i x hi).symm.trans (hf j x hj)
  · intro h
    refine ⟨selectedV603Glue U g pick cover, ?_, ?_⟩
    · intro i x hx
      exact h (pick x) i x (cover x) hx
    · intro other hother
      funext x
      exact hother (pick x) x (cover x)

/-- Missing sites obstruct unrestricted reconstruction. This does not
assert ambiguity after an additional exact total-budget constraint. -/
theorem selectedV603Uncovered_obstruction {s : SelectedStrictOnlyChainTree}
    {I : Type uIndex} (U : I → selectedV603Sites s → Prop)
    (x0 : selectedV603Sites s) (hmiss : ∀ i, ¬ U i x0) :
    ∃ f g : selectedV603Sites s → Nat,
      f ≠ g ∧ ∀ i x, U i x → f x = g x := by
  classical
  refine ⟨fun _ => 0, fun x => if x = x0 then 1 else 0, ?_, ?_⟩
  · intro h
    have hx := congrFun h x0
    simp at hx
  · intro i x hx
    have hne : x ≠ x0 := by
      intro he
      exact hmiss i (he ▸ hx)
    simp [hne]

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

theorem selectedV603Raw_packetHistory_eq_iff
    (M L : SelectedLocalEighteen W l r J N)
    (hM : selectedV597OriginalPrimitiveUnit l r M)
    (hL : selectedV597OriginalPrimitiveUnit l r L)
    (t u : SelectedV588UnitFreeTerm) :
    selectedV598ReverseLeftContext l r J N t M =
      selectedV598ReverseLeftContext l r J N u L ↔
    selectedV603ContextPacket t = selectedV603ContextPacket u ∧
      selectedV592OriginalUnitHistory l r
        (selectedV598ReverseLeftContext l r J N t M) =
      selectedV592OriginalUnitHistory l r
        (selectedV598ReverseLeftContext l r J N u L) := by
  rw [selectedV602Raw_runHistory_eq_iff l r J N M L hM hL t u]
  constructor
  · rintro ⟨he, hh⟩
    exact ⟨congrArg selectedV603Split he, hh⟩
  · rintro ⟨he, hh⟩
    have ht := selectedV603ContextPacket_injective he
    exact ⟨congrArg selectedV602Encode ht, hh⟩

end GenuineRawFiber

#print axioms selectedV603Sites
#print axioms SelectedV603Packet
#print axioms selectedV603PackJoin
#print axioms selectedV603Split
#print axioms selectedV603Rebuild
#print axioms selectedV603Unpack
#print axioms selectedV603Unpack_packJoin
#print axioms selectedV603PackJoin_restrict
#print axioms selectedV603Unpack_split
#print axioms selectedV603Split_rebuild
#print axioms selectedV603Split_unpack
#print axioms selectedV603SiteNormalForm
#print axioms selectedV603Forget_rebuild
#print axioms selectedV603Forget_unpack
#print axioms selectedV603Split_skeleton
#print axioms selectedV603ContextPacket
#print axioms selectedV603ContextNormalForm
#print axioms selectedV603ContextPacket_injective
#print axioms selectedV603Context_skeleton
#print axioms selectedV603SiteCount
#print axioms selectedV603LeafCount
#print axioms selectedV603SiteCount_leafCount
#print axioms selectedV603Root
#print axioms selectedV603Budget
#print axioms selectedV603Rebuild_root
#print axioms selectedV603Rebuild_weight
#print axioms selectedV603Compatible
#print axioms selectedV603Glue
#print axioms selectedV603Glue_iff
#print axioms selectedV603Uncovered_obstruction
#print axioms selectedV603Raw_packetHistory_eq_iff

end PentagonAdjoinedSixCell
end FivefoldP77FiniteRefinement
end KUOS.Architecture.WuxingPentagonUnified
