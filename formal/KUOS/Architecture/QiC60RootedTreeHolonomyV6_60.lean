import KUOS.Architecture.QiC60SiteAnchorHolonomyV6_59

/-!
Qi v6.60 R1: a genuine rooted C60 site-arm spanning tree.
The explicit table is a candidate obtained by traversing actual F112
dart/slot arms. The kernel checks the incidence, decreasing ranks and
exact 89/179 cardinalities. Actual typed paths construct the root gauge.
Local site coherence is retained: reversed tree traversal uses its
explicit reversal comparison. Only the 179 non-tree root comparisons
remain in the global condition. No unconditional flatness, geometric
five-cell realization or higher hyperdescent is claimed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV660
open CategoryTheory
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260
open KUOS.Architecture.QiC60IncidenceV608Core
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV657
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV659
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

def selectedV660AnchorEdge : Site → Edge
  | .vertex d => .cross d.edge
  | .edge e => e
  | .face (.pentagon v) => .around ⟨v, .s0⟩
  | .face (.hexagon (.top i)) => .cross (.northSpoke i)
  | .face (.hexagon (.bottom i)) => .cross (.southSpoke i)
  | .face (.hexagon (.beltUpper i)) => .cross (.upperRing i)
  | .face (.hexagon (.beltLower i)) => .cross (.lowerRing i)

theorem selectedV660AnchorMem :
    ∀ s : Site, selectedV660AnchorEdge s ∈ selectedV658StarEdges s := by
  decide

def selectedV660Anchor : SelectedV659SiteAnchor :=
  fun s => ⟨selectedV660AnchorEdge s, (selectedV658MemStar s _).1 (selectedV660AnchorMem s)⟩

def selectedV660Root : Edge := .cross (.northSpoke 0)

/-- Rank, parent physical edge, shared original vertex site.
The root has a dummy self entry, never a tree arm. -/
def selectedV660Data : Edge → Nat × (Edge × Site)
  | .cross (.northSpoke i) =>
      match i.val with
      | 0 => (0, (.cross (.northSpoke 0), .edge selectedV660Root))
      | 1 => (2, (.around ⟨.north, .s0⟩, .vertex (.first (.northSpoke 1))))
      | 2 => (4, (.around ⟨.north, .s1⟩, .vertex (.first (.northSpoke 2))))
      | 3 => (4, (.around ⟨.north, .s3⟩, .vertex (.first (.northSpoke 3))))
      | _ => (2, (.around ⟨.north, .s4⟩, .vertex (.first (.northSpoke 4))))
  | .cross (.southSpoke i) =>
      match i.val with
      | 0 => (8, (.around ⟨.lower 0, .s4⟩, .vertex (.second (.southSpoke 0))))
      | 1 => (8, (.around ⟨.lower 1, .s4⟩, .vertex (.second (.southSpoke 1))))
      | 2 => (10, (.around ⟨.lower 2, .s4⟩, .vertex (.second (.southSpoke 2))))
      | 3 => (8, (.around ⟨.lower 3, .s0⟩, .vertex (.second (.southSpoke 3))))
      | _ => (8, (.around ⟨.lower 4, .s0⟩, .vertex (.second (.southSpoke 4))))
  | .cross (.upperRing i) =>
      match i.val with
      | 0 => (2, (.around ⟨.upper 0, .s0⟩, .vertex (.first (.upperRing 0))))
      | 1 => (4, (.around ⟨.upper 1, .s0⟩, .vertex (.first (.upperRing 1))))
      | 2 => (6, (.around ⟨.upper 2, .s0⟩, .vertex (.first (.upperRing 2))))
      | 3 => (4, (.around ⟨.upper 4, .s4⟩, .vertex (.second (.upperRing 3))))
      | _ => (2, (.around ⟨.upper 0, .s4⟩, .vertex (.second (.upperRing 4))))
  | .cross (.lowerRing i) =>
      match i.val with
      | 0 => (6, (.around ⟨.lower 0, .s1⟩, .vertex (.first (.lowerRing 0))))
      | 1 => (8, (.around ⟨.lower 1, .s1⟩, .vertex (.first (.lowerRing 1))))
      | 2 => (8, (.around ⟨.lower 3, .s3⟩, .vertex (.second (.lowerRing 2))))
      | 3 => (6, (.around ⟨.lower 4, .s3⟩, .vertex (.second (.lowerRing 3))))
      | _ => (6, (.around ⟨.lower 0, .s3⟩, .vertex (.second (.lowerRing 4))))
  | .cross (.crossAligned i) =>
      match i.val with
      | 0 => (4, (.around ⟨.upper 0, .s1⟩, .vertex (.first (.crossAligned 0))))
      | 1 => (6, (.around ⟨.upper 1, .s1⟩, .vertex (.first (.crossAligned 1))))
      | 2 => (8, (.around ⟨.upper 2, .s1⟩, .vertex (.first (.crossAligned 2))))
      | 3 => (6, (.around ⟨.upper 3, .s1⟩, .vertex (.first (.crossAligned 3))))
      | _ => (4, (.around ⟨.upper 4, .s1⟩, .vertex (.first (.crossAligned 4))))
  | .cross (.crossShifted i) =>
      match i.val with
      | 0 => (4, (.around ⟨.upper 1, .s3⟩, .vertex (.first (.crossShifted 0))))
      | 1 => (6, (.around ⟨.upper 2, .s3⟩, .vertex (.first (.crossShifted 1))))
      | 2 => (8, (.around ⟨.upper 3, .s3⟩, .vertex (.first (.crossShifted 2))))
      | 3 => (6, (.around ⟨.upper 4, .s3⟩, .vertex (.first (.crossShifted 3))))
      | _ => (4, (.around ⟨.upper 0, .s3⟩, .vertex (.first (.crossShifted 4))))
  | .around ⟨.north, .s0⟩ => (1, (.cross (.northSpoke 0), .vertex (.first (.northSpoke 0))))
  | .around ⟨.north, .s1⟩ => (3, (.cross (.northSpoke 1), .vertex (.first (.northSpoke 1))))
  | .around ⟨.north, .s2⟩ => (5, (.cross (.northSpoke 2), .vertex (.first (.northSpoke 2))))
  | .around ⟨.north, .s3⟩ => (3, (.cross (.northSpoke 4), .vertex (.first (.northSpoke 4))))
  | .around ⟨.north, .s4⟩ => (1, (.cross (.northSpoke 0), .vertex (.first (.northSpoke 0))))
  | .around ⟨.south, .s0⟩ => (9, (.cross (.southSpoke 0), .vertex (.first (.southSpoke 0))))
  | .around ⟨.south, .s1⟩ => (9, (.cross (.southSpoke 1), .vertex (.first (.southSpoke 1))))
  | .around ⟨.south, .s2⟩ => (9, (.cross (.southSpoke 3), .vertex (.first (.southSpoke 3))))
  | .around ⟨.south, .s3⟩ => (9, (.cross (.southSpoke 4), .vertex (.first (.southSpoke 4))))
  | .around ⟨.south, .s4⟩ => (9, (.cross (.southSpoke 0), .vertex (.first (.southSpoke 0))))
  | .around ⟨.upper i, .s0⟩ =>
      match i.val with
      | 0 => (1, (.cross (.northSpoke 0), .vertex (.second (.northSpoke 0))))
      | 1 => (3, (.cross (.northSpoke 1), .vertex (.second (.northSpoke 1))))
      | 2 => (5, (.cross (.northSpoke 2), .vertex (.second (.northSpoke 2))))
      | 3 => (5, (.cross (.northSpoke 3), .vertex (.second (.northSpoke 3))))
      | _ => (3, (.cross (.northSpoke 4), .vertex (.second (.northSpoke 4))))
  | .around ⟨.upper i, .s1⟩ =>
      match i.val with
      | 0 => (3, (.cross (.upperRing 0), .vertex (.first (.upperRing 0))))
      | 1 => (5, (.cross (.upperRing 1), .vertex (.first (.upperRing 1))))
      | 2 => (7, (.cross (.upperRing 2), .vertex (.first (.upperRing 2))))
      | 3 => (5, (.cross (.upperRing 3), .vertex (.first (.upperRing 3))))
      | _ => (3, (.cross (.upperRing 4), .vertex (.first (.upperRing 4))))
  | .around ⟨.upper i, .s2⟩ =>
      match i.val with
      | 0 => (5, (.cross (.crossAligned 0), .vertex (.first (.crossAligned 0))))
      | 1 => (5, (.cross (.crossShifted 0), .vertex (.first (.crossShifted 0))))
      | 2 => (7, (.cross (.crossShifted 1), .vertex (.first (.crossShifted 1))))
      | 3 => (7, (.cross (.crossAligned 3), .vertex (.first (.crossAligned 3))))
      | _ => (5, (.cross (.crossAligned 4), .vertex (.first (.crossAligned 4))))
  | .around ⟨.upper i, .s3⟩ =>
      match i.val with
      | 0 => (3, (.cross (.upperRing 4), .vertex (.second (.upperRing 4))))
      | 1 => (3, (.cross (.upperRing 0), .vertex (.second (.upperRing 0))))
      | 2 => (5, (.cross (.upperRing 1), .vertex (.second (.upperRing 1))))
      | 3 => (7, (.cross (.upperRing 2), .vertex (.second (.upperRing 2))))
      | _ => (5, (.cross (.upperRing 3), .vertex (.second (.upperRing 3))))
  | .around ⟨.upper i, .s4⟩ =>
      match i.val with
      | 0 => (1, (.cross (.northSpoke 0), .vertex (.second (.northSpoke 0))))
      | 1 => (3, (.cross (.northSpoke 1), .vertex (.second (.northSpoke 1))))
      | 2 => (5, (.cross (.northSpoke 2), .vertex (.second (.northSpoke 2))))
      | 3 => (5, (.cross (.northSpoke 3), .vertex (.second (.northSpoke 3))))
      | _ => (3, (.cross (.northSpoke 4), .vertex (.second (.northSpoke 4))))
  | .around ⟨.lower i, .s0⟩ =>
      match i.val with
      | 0 => (7, (.cross (.lowerRing 0), .vertex (.first (.lowerRing 0))))
      | 1 => (9, (.cross (.lowerRing 1), .vertex (.first (.lowerRing 1))))
      | 2 => (9, (.cross (.lowerRing 2), .vertex (.first (.lowerRing 2))))
      | 3 => (7, (.cross (.lowerRing 3), .vertex (.first (.lowerRing 3))))
      | _ => (7, (.cross (.lowerRing 4), .vertex (.first (.lowerRing 4))))
  | .around ⟨.lower i, .s1⟩ =>
      match i.val with
      | 0 => (5, (.cross (.crossShifted 0), .vertex (.second (.crossShifted 0))))
      | 1 => (7, (.cross (.crossShifted 1), .vertex (.second (.crossShifted 1))))
      | 2 => (9, (.cross (.crossShifted 2), .vertex (.second (.crossShifted 2))))
      | 3 => (7, (.cross (.crossShifted 3), .vertex (.second (.crossShifted 3))))
      | _ => (5, (.cross (.crossShifted 4), .vertex (.second (.crossShifted 4))))
  | .around ⟨.lower i, .s2⟩ =>
      match i.val with
      | 0 => (5, (.cross (.crossAligned 0), .vertex (.second (.crossAligned 0))))
      | 1 => (7, (.cross (.crossAligned 1), .vertex (.second (.crossAligned 1))))
      | 2 => (9, (.cross (.crossAligned 2), .vertex (.second (.crossAligned 2))))
      | 3 => (7, (.cross (.crossAligned 3), .vertex (.second (.crossAligned 3))))
      | _ => (5, (.cross (.crossShifted 4), .vertex (.second (.crossShifted 4))))
  | .around ⟨.lower i, .s3⟩ =>
      match i.val with
      | 0 => (5, (.cross (.crossAligned 0), .vertex (.second (.crossAligned 0))))
      | 1 => (7, (.cross (.crossAligned 1), .vertex (.second (.crossAligned 1))))
      | 2 => (9, (.cross (.crossAligned 2), .vertex (.second (.crossAligned 2))))
      | 3 => (7, (.cross (.crossAligned 3), .vertex (.second (.crossAligned 3))))
      | _ => (5, (.cross (.crossAligned 4), .vertex (.second (.crossAligned 4))))
  | .around ⟨.lower i, .s4⟩ =>
      match i.val with
      | 0 => (7, (.cross (.lowerRing 4), .vertex (.second (.lowerRing 4))))
      | 1 => (7, (.cross (.lowerRing 0), .vertex (.second (.lowerRing 0))))
      | 2 => (9, (.cross (.lowerRing 1), .vertex (.second (.lowerRing 1))))
      | 3 => (9, (.cross (.lowerRing 2), .vertex (.second (.lowerRing 2))))
      | _ => (7, (.cross (.lowerRing 3), .vertex (.second (.lowerRing 3))))

def selectedV660Rank (e : Edge) : Nat := (selectedV660Data e).1

def selectedV660Parent (e : Edge) : Edge := (selectedV660Data e).2.1

def selectedV660ParentSite (e : Edge) : Site := (selectedV660Data e).2.2

def selectedV660Forward : Edge → Bool
  | .cross _ => true
  | .around _ => false

def selectedV660ParentLabel (e : Edge) : Σ _ : Site, Edge :=
  ⟨selectedV660ParentSite e,
    if selectedV660Forward e = true then selectedV660Parent e else e⟩

/-- Exact finite physical certificate; no connectivity axiom. -/
theorem selectedV660ParentFacts :
    ∀ e : Edge, e ≠ selectedV660Root →
      selectedV660Rank (selectedV660Parent e) < selectedV660Rank e ∧
      (selectedV660ParentLabel e).2 ∈ selectedV658StarEdges (selectedV660ParentLabel e).1 ∧
      (selectedV660ParentLabel e).2 ≠ selectedV660AnchorEdge (selectedV660ParentLabel e).1 ∧
      (if selectedV660Forward e = true then
        selectedV660AnchorEdge (selectedV660ParentLabel e).1 = e ∧
          (selectedV660ParentLabel e).2 = selectedV660Parent e
       else
        (selectedV660ParentLabel e).2 = e ∧
          selectedV660AnchorEdge (selectedV660ParentLabel e).1 = selectedV660Parent e) := by
  decide

theorem selectedV660ParentRank (e : Edge) (h : e ≠ selectedV660Root) :
    selectedV660Rank (selectedV660Parent e) < selectedV660Rank e :=
  (selectedV660ParentFacts e h).1

def selectedV660ParentArm (e : Edge) (h : e ≠ selectedV660Root) :
    SelectedV659ArmIndex selectedV660Anchor :=
  ⟨selectedV660ParentLabel e, Finset.mem_sigma.mpr ⟨Finset.mem_univ _,
    Finset.mem_erase.mpr ⟨(selectedV660ParentFacts e h).2.2.1,
      (selectedV660ParentFacts e h).2.1⟩⟩⟩

def selectedV660TreeArms : Finset (Σ _ : Site, Edge) :=
  (Finset.univ.erase selectedV660Root).image selectedV660ParentLabel

theorem selectedV660TreeSubset : selectedV660TreeArms ⊆ selectedV659Arms selectedV660Anchor := by
  intro t ht
  obtain ⟨e, he, h⟩ := Finset.mem_image.mp ht
  rw [← h]
  exact (selectedV660ParentArm e (Finset.mem_erase.mp he).1).property

theorem selectedV660TreeCount : selectedV660TreeArms.card = 89 := by
  decide

theorem selectedV660TreeParentInjective :
    Set.InjOn selectedV660ParentLabel (↑(Finset.univ.erase selectedV660Root) : Set Edge) := by
  apply Finset.injOn_of_card_image_eq
  change selectedV660TreeArms.card = (Finset.univ.erase selectedV660Root).card
  rw [selectedV660TreeCount, Finset.card_erase_of_mem (Finset.mem_univ _),
    Finset.card_univ, Kuu.F112.Physical.edge_card]

def selectedV660CycleArms : Finset (Σ _ : Site, Edge) :=
  selectedV659Arms selectedV660Anchor \ selectedV660TreeArms

abbrev SelectedV660CycleIndex := ↥selectedV660CycleArms

theorem selectedV660CycleCount : Fintype.card SelectedV660CycleIndex = 179 := by
  calc
    _ = selectedV660CycleArms.card := Fintype.card_coe _
    _ = (selectedV659Arms selectedV660Anchor).card - selectedV660TreeArms.card :=
      Finset.card_sdiff_of_subset selectedV660TreeSubset
    _ = 179 := by rw [selectedV659ArmIndexCount, selectedV660TreeCount]

def selectedV660CycleArm (t : SelectedV660CycleIndex) :
    SelectedV659ArmIndex selectedV660Anchor :=
  ⟨t.val, (Finset.mem_sdiff.mp t.property).1⟩

/-- A tree link remembers an actual arm and its traversal orientation. -/
abbrev SelectedV660Link (e f : Edge) :=
  {t : SelectedV659ArmIndex selectedV660Anchor //
    (selectedV660Anchor t.val.1).1 = e ∧ t.val.2 = f} ⊕
  {t : SelectedV659ArmIndex selectedV660Anchor //
    t.val.2 = e ∧ (selectedV660Anchor t.val.1).1 = f}

def selectedV660LinkArm {e f : Edge} (L : SelectedV660Link e f) :
    SelectedV659ArmIndex selectedV660Anchor :=
  match L with
  | .inl t => t.val
  | .inr t => t.val

def selectedV660ParentLink (e : Edge) (h : e ≠ selectedV660Root) :
    SelectedV660Link e (selectedV660Parent e) := by
  let t := selectedV660ParentArm e h
  have hh := (selectedV660ParentFacts e h).2.2.2
  by_cases hf : selectedV660Forward e = true
  · rw [if_pos hf] at hh
    exact .inl ⟨t, hh⟩
  · rw [if_neg hf] at hh
    exact .inr ⟨t, hh⟩

theorem selectedV660ParentLinkArm (e : Edge) (h : e ≠ selectedV660Root) :
    selectedV660LinkArm (selectedV660ParentLink e h) = selectedV660ParentArm e h := by
  by_cases hf : selectedV660Forward e = true <;>
    simp [selectedV660ParentLink, hf, selectedV660LinkArm]

def selectedV660ArmWitness (t : SelectedV659ArmIndex selectedV660Anchor) :
    SharedSite (selectedV660Anchor t.val.1).1 t.val.2 :=
  ⟨Ne.symm (Finset.mem_erase.mp (Finset.mem_sigma.mp t.property).2).1,
    t.val.1, (selectedV660Anchor t.val.1).2, selectedV659ArmTarget selectedV660Anchor t⟩

def selectedV660LinkPath {e f : Edge} (L : SelectedV660Link e f) : Quiver.Path e f := by
  rcases L with ⟨t, he, hf⟩ | ⟨t, he, hf⟩
  · subst e
    subst f
    exact selectedV659ArmPath selectedV660Anchor t.val.1 t.val.2
      (selectedV659ArmTarget selectedV660Anchor t)
  · subst e
    subst f
    exact .cons .nil (selectedV656NSwap (selectedV660ArmWitness t))

/-- Actual witnessed root paths, constructed by decreasing physical rank. -/
def selectedV660TreePath (e : Edge) : Quiver.Path e selectedV660Root :=
  if h : e = selectedV660Root then by
    subst e
    exact .nil
  else (selectedV660LinkPath (selectedV660ParentLink e h)).comp
    (selectedV660TreePath (selectedV660Parent e))
termination_by selectedV660Rank e
decreasing_by exact selectedV660ParentRank e h

theorem selectedV660TreePathStep (e : Edge) (h : e ≠ selectedV660Root) :
    selectedV660TreePath e =
      (selectedV660LinkPath (selectedV660ParentLink e h)).comp
        (selectedV660TreePath (selectedV660Parent e)) := by
  rw [selectedV660TreePath, dif_neg h]

variable {a b : Fin 9}

def selectedV660TreePotential (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) :
    SelectedV657Potential w (w selectedV660Root) :=
  fun e => selectedV656NPathFour w S (selectedV660TreePath e)

def selectedV660EquationAt (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool) (s : Site) (e : Edge) (he : star e s) : Prop :=
  Nonempty (NativeV621Five
    (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath selectedV660Anchor s e he)))
      (selectedV621RealizeFour x i j (R e)))
    (selectedV621RealizeFour x i j (R (selectedV660Anchor s).1)))

def selectedV660ArmEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool) (t : SelectedV659ArmIndex selectedV660Anchor) : Prop :=
  selectedV660EquationAt w S R x i j t.val.1 t.val.2
    (selectedV659ArmTarget selectedV660Anchor t)

theorem selectedV660TreeLinkComparison (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (e : Edge) (h : e ≠ selectedV660Root) :
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
          (selectedV660LinkPath (selectedV660ParentLink e h))))
        (selectedV621RealizeFour x i j (selectedV660TreePotential w S (selectedV660Parent e))))
      (selectedV621RealizeFour x i j (selectedV660TreePotential w S e))) := by
  unfold selectedV660TreePotential
  rw [selectedV660TreePathStep e h]
  exact ⟨.symm (selectedV656NAppendFive w S _ _ x i j)⟩

/-- Reverse traversal is justified by the retained site-local relation,
not by silently identifying the reverse witnessed step with a formal inverse. -/
theorem selectedV660LinkEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool)
    (H : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    {e f : Edge} (L : SelectedV660Link e f)
    (K : Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
          (selectedV660LinkPath L))) (selectedV621RealizeFour x i j (R f)))
      (selectedV621RealizeFour x i j (R e)))) :
    selectedV660ArmEquation w S R x i j (selectedV660LinkArm L) := by
  rcases L with ⟨t, he, hf⟩ | ⟨t, he, hf⟩
  · subst e
    subst f
    exact K
  · subst e
    subst f
    obtain ⟨k⟩ := K
    let F := selectedV621RealizeFour x i j (selectedV656NPathFour w S
      (selectedV659ArmPath selectedV660Anchor t.val.1 t.val.2
        (selectedV659ArmTarget selectedV660Anchor t)))
    let W := selectedV656NSwap (selectedV660ArmWitness t)
    let D := selectedV621RealizeFour x i j (S _ _ W)
    let B := selectedV621RealizeFour x i j (selectedV656NPathFour w S (.cons .nil W))
    let P := selectedV621RealizeFour x i j (R (selectedV660Anchor t.val.1).1)
    obtain ⟨v⟩ := H ⟨t.val.2, (selectedV660Anchor t.val.1).1, W⟩
    change NativeV621Five (.trans F D)
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath selectedV660Anchor t.val.1 (selectedV660Anchor t.val.1).1
          (selectedV660Anchor t.val.1).2))) at v
    rw [selectedV659ArmPathSelf] at v
    have u : NativeV621Five (.trans F B)
        (.ident (selectedV613Realize x i j (w (selectedV660Anchor t.val.1).1))) :=
      .trans (.vcomp (.refl F) (.vLeft D)) v
    exact ⟨.trans (.vcomp (.refl F) (.symm k))
      (.trans (.symm (.vAssoc F B P)) (.trans (.vcomp u (.refl P)) (.vLeft P)))⟩

theorem selectedV660TreeArmEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (H : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (t : SelectedV659ArmIndex selectedV660Anchor) (ht : t.val ∈ selectedV660TreeArms) :
    selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j t := by
  obtain ⟨e, he, hval⟩ := Finset.mem_image.mp ht
  have hn := (Finset.mem_erase.mp he).1
  have hlink : selectedV660LinkArm (selectedV660ParentLink e hn) = t := by
    apply Subtype.ext
    calc
      _ = (selectedV660ParentArm e hn).val :=
        congrArg Subtype.val (selectedV660ParentLinkArm e hn)
      _ = t.val := hval
  rw [← hlink]
  exact selectedV660LinkEquation w S (selectedV660TreePotential w S) x i j H
    (selectedV660ParentLink e hn) (selectedV660TreeLinkComparison w S x i j e hn)

theorem selectedV660EquationAll (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool)
    (H : ∀ t, selectedV660ArmEquation w S R x i j t)
    (s : Site) (e : Edge) (he : star e s) :
    selectedV660EquationAt w S R x i j s e he := by
  by_cases h : e = (selectedV660Anchor s).1
  · subst e
    unfold selectedV660EquationAt
    rw [selectedV659ArmPathSelf]
    exact ⟨.vLeft _⟩
  · exact H ⟨⟨s, e⟩, Finset.mem_sigma.mpr ⟨Finset.mem_univ _,
      Finset.mem_erase.mpr ⟨h, (selectedV658MemStar s e).2 he⟩⟩⟩

/-- The v6.59 cancellation proof for an actual tree-derived potential. -/
def selectedV660AlignedOfArms (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (H : ∀ t, selectedV660ArmEquation w S R x i j t) :
    SelectedV657Aligned S R x i j := by
  intro e f W
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
    (selectedV659ArmPath selectedV660Anchor W.common e W.first))
  let C := selectedV621RealizeFour x i j (S e f W)
  let E := selectedV621RealizeFour x i j (R e)
  let F := selectedV621RealizeFour x i j (R f)
  let kl := Classical.choice (L ⟨e, f, W⟩)
  let ke := Classical.choice (selectedV660EquationAll w S R x i j H W.common e W.first)
  let kf := Classical.choice (selectedV660EquationAll w S R x i j H W.common f W.second)
  have k : NativeV621Five (.trans P (.trans C F)) (.trans P E) :=
    .trans (.symm (.vAssoc P C F))
      (.trans (.vcomp kl (.refl F)) (.trans kf (.symm ke)))
  have K : NativeV621Five (.trans C F) E :=
    .trans (.symm (.vLeft (.trans C F)))
      (.trans (.vcomp (.symm (.vInvLeft P)) (.refl (.trans C F)))
        (.trans (.vAssoc (.reverse P) P (.trans C F))
          (.trans (.vcomp (.refl (.reverse P)) k)
            (.trans (.symm (.vAssoc (.reverse P) P E))
              (.trans (.vcomp (.vInvLeft P) (.refl E)) (.vLeft E))))))
  exact .trans (.symm (.vRight C))
    (.trans (.vcomp (.refl C) (.symm (.vInvRight F)))
      (.trans (.symm (.vAssoc C F (.reverse F))) (.vcomp K (.refl (.reverse F)))))

def SelectedV660CycleCheck (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) : Prop :=
  ∀ t : SelectedV660CycleIndex, selectedV660ArmEquation w S
    (selectedV660TreePotential w S) x i j (selectedV660CycleArm t)

theorem selectedV660CycleOfPath (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (H : SelectedV658PathIndependent w S x i j) :
    SelectedV659SiteCoherence w S selectedV660Anchor x i j ∧
      SelectedV660CycleCheck w S x i j := by
  refine ⟨(selectedV659LocalOfPath w S selectedV660Anchor selectedV660Root x i j H).1, ?_⟩
  intro t
  let u := selectedV660CycleArm t
  let p := selectedV659ArmPath selectedV660Anchor u.val.1 u.val.2
    (selectedV659ArmTarget selectedV660Anchor u)
  let q := selectedV660TreePath u.val.2
  obtain ⟨k⟩ := H (selectedV660Anchor u.val.1).1 selectedV660Root
    (p.comp q) (selectedV660TreePath (selectedV660Anchor u.val.1).1)
  exact ⟨.trans (.symm (selectedV656NAppendFive w S p q x i j)) k⟩

/-- Exactly the 179 remaining root comparisons, conditional on the
separate site-local coherence family, suffice for arbitrary paths. -/
theorem selectedV660Cycle_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) :
    (SelectedV659SiteCoherence w S selectedV660Anchor x i j ∧
      SelectedV660CycleCheck w S x i j) ↔ SelectedV658PathIndependent w S x i j := by
  constructor
  · rintro ⟨L, C⟩
    have H : ∀ t, selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j t := by
      intro t
      by_cases ht : t.val ∈ selectedV660TreeArms
      · exact selectedV660TreeArmEquation w S x i j L t ht
      · exact C ⟨t.val, Finset.mem_sdiff.mpr ⟨t.property, ht⟩⟩
    intro e f p q
    exact ⟨selectedV657PathIndependent S (selectedV660TreePotential w S) x i j
      (selectedV660AlignedOfArms w S (selectedV660TreePotential w S) x i j L H) p q⟩
  · exact selectedV660CycleOfPath w S x i j

theorem selectedV660CycleObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) (t : SelectedV660CycleIndex)
    (h : ¬ selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j
      (selectedV660CycleArm t)) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun H => h ((selectedV660CycleOfPath w S x i j H).2 t)

#print axioms selectedV660AnchorEdge
#print axioms selectedV660AnchorMem
#print axioms selectedV660Anchor
#print axioms selectedV660Root
#print axioms selectedV660Data
#print axioms selectedV660Rank
#print axioms selectedV660Parent
#print axioms selectedV660ParentSite
#print axioms selectedV660Forward
#print axioms selectedV660ParentLabel
#print axioms selectedV660ParentFacts
#print axioms selectedV660ParentRank
#print axioms selectedV660ParentArm
#print axioms selectedV660TreeArms
#print axioms selectedV660TreeSubset
#print axioms selectedV660TreeCount
#print axioms selectedV660TreeParentInjective
#print axioms selectedV660CycleArms
#print axioms SelectedV660CycleIndex
#print axioms selectedV660CycleCount
#print axioms selectedV660CycleArm
#print axioms SelectedV660Link
#print axioms selectedV660LinkArm
#print axioms selectedV660ParentLink
#print axioms selectedV660ParentLinkArm
#print axioms selectedV660ArmWitness
#print axioms selectedV660LinkPath
#print axioms selectedV660TreePath
#print axioms selectedV660TreePathStep
#print axioms selectedV660TreePotential
#print axioms selectedV660EquationAt
#print axioms selectedV660ArmEquation
#print axioms selectedV660TreeLinkComparison
#print axioms selectedV660LinkEquation
#print axioms selectedV660TreeArmEquation
#print axioms selectedV660EquationAll
#print axioms selectedV660AlignedOfArms
#print axioms SelectedV660CycleCheck
#print axioms selectedV660CycleOfPath
#print axioms selectedV660Cycle_iff
#print axioms selectedV660CycleObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV660
