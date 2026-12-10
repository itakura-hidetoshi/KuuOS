import KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58

/-!
Qi v6.59 R1: genuine C60 site anchors and the conditional finite reduction.
Each physical star has an actual anchor. The nonidentity arms number 268,
independently of the choice of anchor. The 1200 root equations split into
site-local triangle/reversal comparisons and 268 anchor root equations.
Site coherence remains a hypothesis, not an asserted geometric filler.
No unconditional reduction of the total number of independent relations,
raw four-cell equality, arbitrary F47 lift, or hyperdescent is claimed.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV659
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
open scoped BigOperators
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 96000000
noncomputable section

abbrev SelectedV659SiteAnchor := (s : Site) → {e : Edge // star e s}

/-- Kernel finite check on the original physical stars. -/
theorem selectedV659AllStarsNonempty :
    ∀ s : Site, (selectedV658StarEdges s).Nonempty := by
  decide

def selectedV659Anchor : SelectedV659SiteAnchor :=
  fun s => ⟨Classical.choose (selectedV659AllStarsNonempty s),
    (selectedV658MemStar _ _).1 (Classical.choose_spec (selectedV659AllStarsNonempty s))⟩

theorem selectedV659ArmSum :
    (∑ s : Site, ((selectedV658StarEdges s).card - 1)) = 268 := by
  decide

/-- Keep the shared site in the index, even if two sites share an edge pair. -/
def selectedV659Arms (A : SelectedV659SiteAnchor) : Finset (Σ _ : Site, Edge) :=
  (Finset.univ : Finset Site).sigma (fun s => (selectedV658StarEdges s).erase (A s).1)

abbrev SelectedV659ArmIndex (A : SelectedV659SiteAnchor) := ↥(selectedV659Arms A)

theorem selectedV659ArmIndexCount (A : SelectedV659SiteAnchor) :
    (selectedV659Arms A).card = 268 := by
  calc
    _ = ∑ s : Site, ((selectedV658StarEdges s).erase (A s).1).card :=
      Finset.card_sigma _ _
    _ = ∑ s : Site, ((selectedV658StarEdges s).card - 1) := by
      apply Finset.sum_congr rfl
      intro s _
      exact Finset.card_erase_of_mem ((selectedV658MemStar s _).2 (A s).2)
    _ = 268 := selectedV659ArmSum

theorem selectedV659ArmIndexFintypeCount (A : SelectedV659SiteAnchor) :
    Fintype.card (SelectedV659ArmIndex A) = 268 := by
  calc
    _ = (selectedV659Arms A).card := Fintype.card_coe _
    _ = 268 := selectedV659ArmIndexCount A

theorem selectedV659ArmTarget (A : SelectedV659SiteAnchor) (t : SelectedV659ArmIndex A) :
    star t.val.2 t.val.1 :=
  (selectedV658MemStar _ _).1 ((Finset.mem_erase.mp (Finset.mem_sigma.mp t.property).2).2)

def selectedV659ArmPath (A : SelectedV659SiteAnchor) (s : Site) (e : Edge)
    (he : star e s) : Quiver.Path (A s).1 e :=
  selectedV656NViaSite s (A s).2 he

theorem selectedV659ArmPathSelf (A : SelectedV659SiteAnchor) (s : Site)
    (he : star (A s).1 s) :
    selectedV659ArmPath A s (A s).1 he = .nil := by
  simp [selectedV659ArmPath, selectedV656NViaSite]

variable {a b : Fin 9}

def selectedV659ArmRootEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool) (s : Site) (e : Edge) (he : star e s) : Prop :=
  Nonempty (NativeV621Five
    (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath A s e he)))
      (selectedV621RealizeFour x i j (selectedV657FromSteps w S root e)))
    (selectedV621RealizeFour x i j (selectedV657FromSteps w S root (A s).1)))

def SelectedV659ArmCheck (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool) : Prop :=
  ∀ t : SelectedV659ArmIndex A,
    selectedV659ArmRootEquation w S A root x i j t.val.1 t.val.2 (selectedV659ArmTarget A t)

/-- Actual local star coherence: an arm followed by a genuine generator
compares with the target arm. Reverse and triangle relations are retained
as evidence, not silently inferred from incidence. -/
def SelectedV659SiteCoherence (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (x : Edge) (i j : Bool) : Prop :=
  ∀ g : SelectedV658Generator,
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
          (selectedV659ArmPath A g.2.2.common g.1 g.2.2.first)))
        (selectedV621RealizeFour x i j (S g.1 g.2.1 g.2.2)))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath A g.2.2.common g.2.1 g.2.2.second)))))

/-- The omitted anchor arm has the unit comparison; it is not an extra
global root obligation. -/
theorem selectedV659ArmRootAll (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool)
    (H : SelectedV659ArmCheck w S A root x i j)
    (s : Site) (e : Edge) (he : star e s) :
    selectedV659ArmRootEquation w S A root x i j s e he := by
  by_cases h : e = (A s).1
  · subst e
    unfold selectedV659ArmRootEquation
    rw [selectedV659ArmPathSelf A s he]
    exact ⟨.vLeft _⟩
  · exact H ⟨⟨s, e⟩, Finset.mem_sigma.mpr ⟨Finset.mem_univ _,
      Finset.mem_erase.mpr ⟨h, (selectedV658MemStar s e).2 he⟩⟩⟩

/-- Left cancellation of the common anchor arm uses the existing formal
five-cell groupoid laws, not a quotient or a geometric uniqueness axiom. -/
theorem selectedV659FiniteOfLocal (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S A x i j)
    (H : SelectedV659ArmCheck w S A root x i j) :
    SelectedV658FiniteCheck w S root x i j := by
  intro g
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
    (selectedV659ArmPath A g.2.2.common g.1 g.2.2.first))
  let C := selectedV621RealizeFour x i j (S g.1 g.2.1 g.2.2)
  let E := selectedV621RealizeFour x i j (selectedV657FromSteps w S root g.1)
  let F := selectedV621RealizeFour x i j (selectedV657FromSteps w S root g.2.1)
  obtain ⟨kl⟩ := L g
  obtain ⟨ke⟩ := selectedV659ArmRootAll w S A root x i j H
    g.2.2.common g.1 g.2.2.first
  obtain ⟨kf⟩ := selectedV659ArmRootAll w S A root x i j H
    g.2.2.common g.2.1 g.2.2.second
  have k : NativeV621Five (.trans P (.trans C F)) (.trans P E) :=
    .trans (.symm (.vAssoc P C F))
      (.trans (.vcomp kl (.refl F)) (.trans kf (.symm ke)))
  exact ⟨.trans (.symm (.vLeft (.trans C F)))
    (.trans (.vcomp (.symm (.vInvLeft P)) (.refl (.trans C F)))
      (.trans (.vAssoc (.reverse P) P (.trans C F))
        (.trans (.vcomp (.refl (.reverse P)) k)
          (.trans (.symm (.vAssoc (.reverse P) P E))
            (.trans (.vcomp (.vInvLeft P) (.refl E)) (.vLeft E))))))⟩

theorem selectedV659LocalOfPath (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool)
    (H : SelectedV658PathIndependent w S x i j) :
    SelectedV659SiteCoherence w S A x i j ∧ SelectedV659ArmCheck w S A root x i j := by
  constructor
  · intro g
    exact H _ _ (.cons (selectedV659ArmPath A g.2.2.common g.1 g.2.2.first) g.2.2)
      (selectedV659ArmPath A g.2.2.common g.2.1 g.2.2.second)
  · intro t
    let p := selectedV659ArmPath A t.val.1 t.val.2 (selectedV659ArmTarget A t)
    let q := selectedV656NBetween t.val.2 root
    obtain ⟨k⟩ := H (A t.val.1).1 root (p.comp q) (selectedV656NBetween (A t.val.1).1 root)
    exact ⟨.trans (.symm (selectedV656NAppendFive w S p q x i j)) k⟩

theorem selectedV659Local_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool) :
    (SelectedV659SiteCoherence w S A x i j ∧ SelectedV659ArmCheck w S A root x i j) ↔
      SelectedV658PathIndependent w S x i j :=
  ⟨fun h => selectedV658PathOfFinite w S root x i j
      (selectedV659FiniteOfLocal w S A root x i j h.1 h.2),
    selectedV659LocalOfPath w S A root x i j⟩

theorem selectedV659ArmObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool) (t : SelectedV659ArmIndex A)
    (h : ¬ selectedV659ArmRootEquation w S A root x i j
      t.val.1 t.val.2 (selectedV659ArmTarget A t)) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun H => h ((selectedV659LocalOfPath w S A root x i j H).2 t)

theorem selectedV659SiteObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (A : SelectedV659SiteAnchor)
    (root x : Edge) (i j : Bool)
    (h : ¬ SelectedV659SiteCoherence w S A x i j) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun H => h (selectedV659LocalOfPath w S A root x i j H).1

#print axioms SelectedV659SiteAnchor
#print axioms selectedV659AllStarsNonempty
#print axioms selectedV659Anchor
#print axioms selectedV659ArmSum
#print axioms selectedV659Arms
#print axioms SelectedV659ArmIndex
#print axioms selectedV659ArmIndexCount
#print axioms selectedV659ArmIndexFintypeCount
#print axioms selectedV659ArmTarget
#print axioms selectedV659ArmPath
#print axioms selectedV659ArmPathSelf
#print axioms selectedV659ArmRootEquation
#print axioms SelectedV659ArmCheck
#print axioms SelectedV659SiteCoherence
#print axioms selectedV659ArmRootAll
#print axioms selectedV659FiniteOfLocal
#print axioms selectedV659LocalOfPath
#print axioms selectedV659Local_iff
#print axioms selectedV659ArmObstruction
#print axioms selectedV659SiteObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV659
