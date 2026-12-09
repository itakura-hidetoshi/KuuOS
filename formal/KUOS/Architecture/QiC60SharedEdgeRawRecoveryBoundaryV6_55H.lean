import KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26
import Mathlib.Tactic

/-!
C60 shared-edge raw recovery boundary, research candidate 6.55H.
Fixed canonical input: 82af4f2c8318fc2d5aaffd950d83576da5e9da40.
This is an additive candidate, NOT a Lean or CI certification.
Uses the genuine v6.13 reoriented K5 cycle, v6.20 typed formal completion,
v6.21 realization and five-cell quotient, and v6.25 all-flag product.
No identification of raw proofs; no claim of a geometric higher filler,
weak-transition bilimit, or hyperdescent. The historical N=1 shelling
word is not assumed to have a typed closed realization.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV655H
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV625
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

abbrev SelectedV655HEndpoint := Edge × Bool

theorem selectedV655HEndpoint_card : Fintype.card SelectedV655HEndpoint = 180 := by
  rw [Fintype.card_prod, edge_card]; decide

/-- Ordered repetition of the actual reoriented nine-face cycle. -/
def selectedV655HLoop : Nat → SelectedV613Three 0 0
  | 0 => .ident 0
  | n + 1 => .trans (selectedV655HLoop n) selectedV613Cycle

/-- Use the original pentagonator and explicit formal whiskering/unit moves.
No numerical relation is used to manufacture a four-cell. -/
def selectedV655HCollapse : (n : Nat) →
    SelectedV620FormalFour (selectedV655HLoop n) (.ident 0)
  | 0 => .ident (.ident 0)
  | n + 1 => .trans
      (.postcompose (selectedV655HCollapse n) selectedV613Cycle)
      (.trans (.leftUnit selectedV613Cycle)
        (.old SelectedV613Four.pentagonator))

theorem selectedV655HLoop_count (e : Edge) (i j : Bool) (n : Nat) :
    nativeK5NaturalityCount (selectedV613Word (selectedV655HLoop n)) =
      3 * (n : Int) := by
  induction n with
  | zero =>
    change nativeK5NaturalityCount 0 = 0
    exact map_zero _
  | succ n ih =>
    change nativeK5NaturalityCount
      (selectedV613Word (selectedV655HLoop n) + selectedV613Word selectedV613Cycle) = _
    rw [map_add, ih, selectedV613Cycle_N e i j]; omega

/-- The actual v6.25 global Hom object, not a separate scalar model. -/
def selectedV655HFamily (n : SelectedV623Flag → Nat) : SelectedV625Global 0 0 :=
  fun q => nativeV622Object
    (selectedV613Realize q.1 q.2.1 q.2.2 (selectedV655HLoop (n q)))

def selectedV655HCount (X : SelectedV625Global 0 0) (q : SelectedV623Flag) : Int :=
  nativeK5NaturalityCount (X q).term.p94cGroupWord

theorem selectedV655HFamily_count (n : SelectedV623Flag → Nat) (q : SelectedV623Flag) :
    selectedV655HCount (selectedV655HFamily n) q = 3 * (n q : Int) := by
  change nativeK5NaturalityCount
    (selectedV613Realize q.1 q.2.1 q.2.2 (selectedV655HLoop (n q))).p94cGroupWord = _
  rw [selectedV613Realize_word]
  exact selectedV655HLoop_count q.1 q.2.1 q.2.2 (n q)

theorem selectedV655HFamily_injective : Function.Injective selectedV655HFamily := by
  intro n m h
  funext q
  have hq := congrArg (fun X => selectedV655HCount X q) h
  change selectedV655HCount (selectedV655HFamily n) q =
    selectedV655HCount (selectedV655HFamily m) q at hq
  rw [selectedV655HFamily_count, selectedV655HFamily_count] at hq
  omega

/-- Exact recovery from one common raw term at BOTH faces of each genuine
physical edge endpoint. Different endpoints may have different terms.
This is not the claim of a single global geometric realization. -/
def SelectedV655HRawCompatible (X : SelectedV625Global 0 0) : Prop :=
  ∀ (e : Edge) (i : Bool), ∃ w : SelectedV613Three 0 0,
    (X (e, i, false)).term = selectedV613Realize e i false w ∧
    (X (e, i, true)).term = selectedV613Realize e i true w

def selectedV655HDifference (X : SelectedV625Global 0 0)
    (p : SelectedV655HEndpoint) : Int :=
  selectedV655HCount X (p.1, p.2, false) -
    selectedV655HCount X (p.1, p.2, true)

/-- The full ordered-word equality is necessary, even outside the cycle family. -/
theorem selectedV655HRaw_word (X : SelectedV625Global 0 0)
    (h : SelectedV655HRawCompatible X) (e : Edge) (i : Bool) :
    (X (e, i, false)).term.p94cGroupWord = (X (e, i, true)).term.p94cGroupWord := by
  obtain ⟨w, h0, h1⟩ := h e i
  rw [h0, h1]
  exact selectedV613BothWords e i w

theorem selectedV655HRaw_difference_zero (X : SelectedV625Global 0 0)
    (h : SelectedV655HRawCompatible X) (p : SelectedV655HEndpoint) :
    selectedV655HDifference X p = 0 := by
  change selectedV655HCount X (p.1, p.2, false) -
    selectedV655HCount X (p.1, p.2, true) = 0
  unfold selectedV655HCount
  rw [selectedV655HRaw_word X h p.1 p.2, sub_self]

theorem selectedV655HFamily_raw_iff (n : SelectedV623Flag → Nat) :
    SelectedV655HRawCompatible (selectedV655HFamily n) ↔
      ∀ (e : Edge) (i : Bool), n (e, i, false) = n (e, i, true) := by
  constructor
  · intro h e i
    have hz := selectedV655HRaw_difference_zero _ h (e, i)
    change selectedV655HCount (selectedV655HFamily n) (e, i, false) -
      selectedV655HCount (selectedV655HFamily n) (e, i, true) = 0 at hz
    rw [selectedV655HFamily_count, selectedV655HFamily_count] at hz
    omega
  · intro h e i
    refine ⟨selectedV655HLoop (n (e, i, false)), rfl, ?_⟩
    change selectedV613Realize e i true (selectedV655HLoop (n (e, i, true))) =
      selectedV613Realize e i true (selectedV655HLoop (n (e, i, false)))
    rw [h e i]

/-- An actual typed local isomorphism, not equality of numerical readouts. -/
def selectedV655HAtIso (n : SelectedV623Flag → Nat) (q : SelectedV623Flag) :
    selectedV655HFamily n q ≅ selectedV625Identity 0 q :=
  nativeV622IsoOf
    (selectedV621RealizeFour q.1 q.2.1 q.2.2 (selectedV655HCollapse (n q)))

/-- Both inverse laws are inherited coordinatewise from actual formal
five-cell comparisons. No new higher comparison is postulated. -/
def selectedV655HGlobalIso (n : SelectedV623Flag → Nat) :
    selectedV655HFamily n ≅ selectedV625Identity 0 where
  hom q := (selectedV655HAtIso n q).hom
  inv q := (selectedV655HAtIso n q).inv
  hom_inv_id := by
    funext q
    exact (selectedV655HAtIso n q).hom_inv_id
  inv_hom_id := by
    funext q
    exact (selectedV655HAtIso n q).inv_hom_id

/-- Each genuine edge endpoint carries an independent signed mismatch.
Both nonnegative multiplicities are encoded by actual typed cycles. -/
def selectedV655HEncode (d : SelectedV655HEndpoint → Int)
    (q : SelectedV623Flag) : Nat :=
  if q.2.2 then (-d (q.1, q.2.1)).toNat else (d (q.1, q.2.1)).toNat

theorem selectedV655HEncode_difference (d : SelectedV655HEndpoint → Int)
    (p : SelectedV655HEndpoint) :
    selectedV655HDifference (selectedV655HFamily (selectedV655HEncode d)) p = 3 * d p := by
  rcases p with ⟨e, i⟩
  unfold selectedV655HDifference
  rw [selectedV655HFamily_count, selectedV655HFamily_count]
  simp [selectedV655HEncode]; omega

/-- Every signed mismatch vector occurs in the isomorphism class of the
identity of the actual global Hom category. -/
theorem selectedV655HAllDifferences (d : SelectedV655HEndpoint → Int) :
    ∃ X : SelectedV625Global 0 0,
      Nonempty (X ≅ selectedV625Identity 0) ∧
      ∀ p : SelectedV655HEndpoint, selectedV655HDifference X p = 3 * d p :=
  ⟨selectedV655HFamily (selectedV655HEncode d),
    ⟨selectedV655HGlobalIso (selectedV655HEncode d)⟩,
    selectedV655HEncode_difference d⟩

/-- Residue that really is preserved by every morphism of the existing
quotient Hom category, not only those arising from a common raw term. -/
def selectedV655HResidue (X : SelectedV625Global 0 0) (q : SelectedV623Flag) : ZMod 3 :=
  nativeK5NaturalityCountModThree (X q).term.p94cGroupWord

theorem selectedV655HResidue_invariant {X Y : SelectedV625Global 0 0}
    (m : X ⟶ Y) (q : SelectedV623Flag) :
    selectedV655HResidue X q = selectedV655HResidue Y q := by
  obtain ⟨w, _⟩ := nativeV622Representable (f := (X q).term) (g := (Y q).term) (m q)
  exact nativeV621ModThree_sound w

theorem selectedV655HRaw_residue (X : SelectedV625Global 0 0)
    (h : SelectedV655HRawCompatible X) (p : SelectedV655HEndpoint) :
    selectedV655HResidue X (p.1, p.2, false) =
      selectedV655HResidue X (p.1, p.2, true) :=
  congrArg nativeK5NaturalityCountModThree (selectedV655HRaw_word X h p.1 p.2)

/-- Necessary condition for even weak recovery to an exactly common-raw
family. A mismatch cannot be repaired by the existing formal four/five cells.
No sufficiency or actual N=1 loop construction is claimed. -/
theorem selectedV655HWeakRecovery_obstruction (X : SelectedV625Global 0 0)
    (p : SelectedV655HEndpoint)
    (h : selectedV655HResidue X (p.1, p.2, false) ≠
      selectedV655HResidue X (p.1, p.2, true)) :
    ¬ ∃ Y : SelectedV625Global 0 0, SelectedV655HRawCompatible Y ∧ Nonempty (X ≅ Y) := by
  rintro ⟨Y, hY, ⟨u⟩⟩
  apply h
  exact (selectedV655HResidue_invariant u.hom _).trans
    ((selectedV655HRaw_residue Y hY p).trans
      (selectedV655HResidue_invariant u.hom _).symm)

/-- Use the existing full NONCOMMUTATIVE Peiffer normal quotient,
not only the Z/3 receiver. Both native block axes are the actual C60 Site. -/
def selectedV655HWordClass (X : SelectedV625Global 0 0)
    (q : SelectedV623Flag) : NativeK5UniversalWordQuotient (D := Site) (E := Site) :=
  nativeK5UniversalWordClass (D := Site) (E := Site) (X q).term.p94cGroupWord

theorem selectedV655HWordClass_invariant {X Y : SelectedV625Global 0 0}
    (m : X ⟶ Y) (q : SelectedV623Flag) :
    selectedV655HWordClass X q = selectedV655HWordClass Y q := by
  obtain ⟨w, _⟩ := nativeV622Representable (f := (X q).term) (g := (Y q).term) (m q)
  change QuotientAddGroup.mk' (nativeK5UniversalPentagonatorKernel (D := Site) (E := Site))
      (X q).term.p94cGroupWord =
    QuotientAddGroup.mk' (nativeK5UniversalPentagonatorKernel (D := Site) (E := Site))
      (Y q).term.p94cGroupWord
  exact (QuotientAddGroup.eq_iff_sub_mem).2 (nativeV621WordRelator_mem w)

theorem selectedV655HRaw_wordClass (X : SelectedV625Global 0 0)
    (h : SelectedV655HRawCompatible X) (p : SelectedV655HEndpoint) :
    selectedV655HWordClass X (p.1, p.2, false) =
      selectedV655HWordClass X (p.1, p.2, true) :=
  congrArg (nativeK5UniversalWordClass (D := Site) (E := Site))
    (selectedV655HRaw_word X h p.1 p.2)

theorem selectedV655HWeakWordRecovery_obstruction (X : SelectedV625Global 0 0)
    (p : SelectedV655HEndpoint)
    (h : selectedV655HWordClass X (p.1, p.2, false) ≠
      selectedV655HWordClass X (p.1, p.2, true)) :
    ¬ ∃ Y : SelectedV625Global 0 0, SelectedV655HRawCompatible Y ∧ Nonempty (X ≅ Y) := by
  rintro ⟨Y, hY, ⟨u⟩⟩
  apply h
  exact (selectedV655HWordClass_invariant u.hom _).trans
    ((selectedV655HRaw_wordClass Y hY p).trans
      (selectedV655HWordClass_invariant u.hom _).symm)

#print axioms SelectedV655HEndpoint
#print axioms selectedV655HEndpoint_card
#print axioms selectedV655HLoop
#print axioms selectedV655HCollapse
#print axioms selectedV655HLoop_count
#print axioms selectedV655HFamily
#print axioms selectedV655HCount
#print axioms selectedV655HFamily_count
#print axioms selectedV655HFamily_injective
#print axioms SelectedV655HRawCompatible
#print axioms selectedV655HDifference
#print axioms selectedV655HRaw_word
#print axioms selectedV655HRaw_difference_zero
#print axioms selectedV655HFamily_raw_iff
#print axioms selectedV655HAtIso
#print axioms selectedV655HGlobalIso
#print axioms selectedV655HEncode
#print axioms selectedV655HEncode_difference
#print axioms selectedV655HAllDifferences
#print axioms selectedV655HResidue
#print axioms selectedV655HResidue_invariant
#print axioms selectedV655HRaw_residue
#print axioms selectedV655HWeakRecovery_obstruction
#print axioms selectedV655HWordClass
#print axioms selectedV655HWordClass_invariant
#print axioms selectedV655HRaw_wordClass
#print axioms selectedV655HWeakWordRecovery_obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV655H
