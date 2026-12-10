import KUOS.Architecture.QiC60RootedTreeHolonomyV6_60

/-!
Qi v6.61 R1 candidate, fixed parent main
8f69f68e8b6169bb8fbcc3ab30032c33b1d37e40.
Split genuine site arms and construct face-boundary vertex paths.
All native five-cell comparisons remain explicit premises.
This candidate has not been checked by Lean.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV661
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
open KUOS.Architecture.QiC60SharedEdgeV660
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

def selectedV661IsVertex : Site → Bool
  | .vertex _ => true
  | _ => false

def selectedV661IsFace : Site → Bool
  | .face _ => true
  | _ => false

def selectedV661VertexArms : Finset (Σ _ : Site, Edge) :=
  (selectedV659Arms selectedV660Anchor).filter
    (fun t => selectedV661IsVertex t.1 = true)

def selectedV661FaceArms : Finset (Σ _ : Site, Edge) :=
  (selectedV659Arms selectedV660Anchor).filter
    (fun t => selectedV661IsFace t.1 = true)

def selectedV661VertexCycles : Finset (Σ _ : Site, Edge) :=
  selectedV660CycleArms.filter (fun t => selectedV661IsVertex t.1 = true)

theorem selectedV661VertexArmCount : selectedV661VertexArms.card = 120 := by
  decide

theorem selectedV661FaceArmCount : selectedV661FaceArms.card = 148 := by
  decide

theorem selectedV661TreeVertexOnly :
    selectedV660TreeArms ⊆ selectedV661VertexArms := by
  decide

theorem selectedV661VertexCycleCount : selectedV661VertexCycles.card = 31 := by
  decide

theorem selectedV661CyclePartition :
    selectedV660CycleArms = selectedV661VertexCycles ∪ selectedV661FaceArms := by
  decide

theorem selectedV661CycleDisjoint :
    Disjoint selectedV661VertexCycles selectedV661FaceArms := by
  decide

theorem selectedV661NoEdgeArm (e g : Edge) :
    (⟨Site.edge e, g⟩ : Σ _ : Site, Edge) ∉ selectedV659Arms selectedV660Anchor := by
  intro h
  have hmem := Finset.mem_erase.mp (Finset.mem_sigma.mp h).2
  have hg : star g (Site.edge e) := (selectedV658MemStar _ _).1 hmem.2
  change e = g ∨ g = e at hg
  apply hmem.1
  change g = e
  exact hg.elim Eq.symm id

/-- Physical endpoint relation; no fabricated overlap generator. -/
def selectedV661DartAt (d : Dart) (e : Edge) : Prop :=
  d = (edgeEndpoints e).1 ∨ d = (edgeEndpoints e).2

def selectedV661Adjacent (e g : Edge) : Prop :=
  e ≠ g ∧ (selectedV661DartAt (edgeEndpoints e).1 g ∨
    selectedV661DartAt (edgeEndpoints e).2 g)

instance selectedV661AdjacentDec (e g : Edge) : Decidable (selectedV661Adjacent e g) := by
  unfold selectedV661Adjacent selectedV661DartAt
  infer_instance

theorem selectedV661DartStar (d : Dart) (e : Edge)
    (h : selectedV661DartAt d e) : star e (.vertex d) := by
  exact Or.inl h

theorem selectedV661AdjacentWitness (e g : Edge) (h : selectedV661Adjacent e g) :
    Nonempty {W : SharedSite e g // selectedV661IsVertex W.common = true} := by
  rcases h with ⟨hne, h | h⟩
  · exact ⟨⟨⟨hne, .vertex (edgeEndpoints e).1,
      selectedV661DartStar _ _ (Or.inl rfl), selectedV661DartStar _ _ h⟩, rfl⟩⟩
  · exact ⟨⟨⟨hne, .vertex (edgeEndpoints e).2,
      selectedV661DartStar _ _ (Or.inr rfl), selectedV661DartStar _ _ h⟩, rfl⟩⟩

/-- BFS of physical vertex-adjacencies within a single real face. -/
def selectedV661Reach (f : Polygon) : Nat → Finset Edge
  | 0 => {selectedV660AnchorEdge (.face f)}
  | n + 1 =>
    let R := selectedV661Reach f n
    R ∪ R.biUnion (fun e => (selectedV658StarEdges (.face f)).filter
      (selectedV661Adjacent e))

theorem selectedV661ReachThree :
    ∀ f : Polygon, selectedV661Reach f 3 = selectedV658StarEdges (.face f) := by
  decide

/-- Typed paths remember actual physical vertices and stay inside the face.
The last index is an upper bound on the number of actual overlap steps. -/
inductive SelectedV661BoundaryPath (face : Polygon) :
    {e g : Edge} → Quiver.Path e g → Nat → Prop where
  | nil (e : Edge) (he : e ∈ selectedV658StarEdges (.face face)) :
      SelectedV661BoundaryPath face (Quiver.Path.nil : Quiver.Path e e) 0
  | cons {e g k : Edge} {p : Quiver.Path e g} {W : SharedSite g k} {n : Nat} :
      SelectedV661BoundaryPath face p n → selectedV661IsVertex W.common = true →
      k ∈ selectedV658StarEdges (.face face) →
      SelectedV661BoundaryPath face (.cons p W) (n + 1)
  | weaken {e g : Edge} {p : Quiver.Path e g} {n : Nat} :
      SelectedV661BoundaryPath face p n → SelectedV661BoundaryPath face p (n + 1)

theorem selectedV661ReachPath (f : Polygon) (n : Nat) (e : Edge)
    (he : e ∈ selectedV661Reach f n) :
    Nonempty {p : Quiver.Path (selectedV660AnchorEdge (.face f)) e //
      SelectedV661BoundaryPath f p n} := by
  induction n generalizing e with
  | zero =>
    have h : e = selectedV660AnchorEdge (.face f) := Finset.mem_singleton.mp he
    subst e
    exact ⟨⟨.nil, .nil _ (selectedV660AnchorMem (.face f))⟩⟩
  | succ n ih =>
    change e ∈ selectedV661Reach f n ∪ (selectedV661Reach f n).biUnion
      (fun g => (selectedV658StarEdges (.face f)).filter (selectedV661Adjacent g)) at he
    rcases Finset.mem_union.mp he with h | h
    · obtain ⟨p⟩ := ih e h
      exact ⟨⟨p.val, .weaken p.property⟩⟩
    · obtain ⟨g, hg, hge⟩ := Finset.mem_biUnion.mp h
      obtain ⟨p⟩ := ih g hg
      have hh := Finset.mem_filter.mp hge
      obtain ⟨W⟩ := selectedV661AdjacentWitness g e hh.2
      exact ⟨⟨.cons p.val W.val, .cons p.property W.property hh.1⟩⟩

def selectedV661FacePathData (f : Polygon) (e : Edge) (he : star e (.face f)) :
    {p : Quiver.Path (selectedV660Anchor (.face f)).1 e //
      SelectedV661BoundaryPath f p 3} :=
  Classical.choice (selectedV661ReachPath f 3 e
    (by rw [selectedV661ReachThree]; exact (selectedV658MemStar _ _).2 he))

variable {a b : Fin 9}

/-- Only the 31 residual vertex-arm equations are retained here. -/
def SelectedV661VertexCheck (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) : Prop :=
  ∀ t : SelectedV660CycleIndex, selectedV661IsVertex t.val.1 = true →
    selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j
      (selectedV660CycleArm t)

/-- Face chords compare with genuine boundary paths, NOT with root paths.
The anchor is excluded; the family has 148 nontrivial physical indices. -/
def SelectedV661FaceComparison (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) : Prop :=
  ∀ (f : Polygon) (e : Edge) (he : star e (.face f)),
    e ≠ selectedV660AnchorEdge (.face f) →
    Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath selectedV660Anchor (.face f) e he)))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV661FacePathData f e he).val)))

/-- Unit at an anchor is not an extra condition. -/
theorem selectedV661AnchorEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (s : Site) (e : Edge) (he : star e s) (h : e = (selectedV660Anchor s).1) :
    selectedV660EquationAt w S (selectedV660TreePotential w S) x i j s e he := by
  subst e
  unfold selectedV660EquationAt
  rw [selectedV659ArmPathSelf]
  exact ⟨.vLeft _⟩

theorem selectedV661VertexEquationAt (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (H : SelectedV661VertexCheck w S x i j)
    (s : Site) (e : Edge) (he : star e s) (hs : selectedV661IsVertex s = true) :
    selectedV660EquationAt w S (selectedV660TreePotential w S) x i j s e he := by
  by_cases h : e = (selectedV660Anchor s).1
  · exact selectedV661AnchorEquation w S x i j s e he h
  · let t : SelectedV659ArmIndex selectedV660Anchor :=
      ⟨⟨s, e⟩, Finset.mem_sigma.mpr ⟨Finset.mem_univ _,
        Finset.mem_erase.mpr ⟨h, (selectedV658MemStar _ _).2 he⟩⟩⟩
    by_cases ht : t.val ∈ selectedV660TreeArms
    · exact selectedV660TreeArmEquation w S x i j L t ht
    · exact H ⟨t.val, Finset.mem_sdiff.mpr ⟨t.property, ht⟩⟩ hs

/-- Site-local composition and cancellation imply the root equation for
an arbitrary genuine vertex-shared generator, including reverse traversal. -/
theorem selectedV661VertexStepEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (H : SelectedV661VertexCheck w S x i j)
    {e g : Edge} (W : SharedSite e g) (hv : selectedV661IsVertex W.common = true) :
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (S e g W))
        (selectedV621RealizeFour x i j (selectedV660TreePotential w S g)))
      (selectedV621RealizeFour x i j (selectedV660TreePotential w S e))) := by
  let R := selectedV660TreePotential w S
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
    (selectedV659ArmPath selectedV660Anchor W.common e W.first))
  let C := selectedV621RealizeFour x i j (S e g W)
  let E := selectedV621RealizeFour x i j (R e)
  let F := selectedV621RealizeFour x i j (R g)
  let kl := Classical.choice (L ⟨e, g, W⟩)
  let ke := Classical.choice (selectedV661VertexEquationAt w S x i j L H W.common e W.first hv)
  let kf := Classical.choice (selectedV661VertexEquationAt w S x i j L H W.common g W.second hv)
  have k : NativeV621Five (.trans P (.trans C F)) (.trans P E) :=
    .trans (.symm (.vAssoc P C F))
      (.trans (.vcomp kl (.refl F)) (.trans kf (.symm ke)))
  exact ⟨.trans (.symm (.vLeft (.trans C F)))
    (.trans (.vcomp (.symm (.vInvLeft P)) (.refl (.trans C F)))
      (.trans (.vAssoc (.reverse P) P (.trans C F))
        (.trans (.vcomp (.refl (.reverse P)) k)
          (.trans (.symm (.vAssoc (.reverse P) P E))
            (.trans (.vcomp (.vInvLeft P) (.refl E)) (.vLeft E))))))⟩

/-- Propagate the root equation along a genuine bounded face-boundary path. -/
theorem selectedV661BoundaryEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (H : SelectedV661VertexCheck w S x i j)
    {f : Polygon} {e g : Edge} {p : Quiver.Path e g} {n : Nat}
    (hp : SelectedV661BoundaryPath f p n) :
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
        (selectedV621RealizeFour x i j (selectedV660TreePotential w S g)))
      (selectedV621RealizeFour x i j (selectedV660TreePotential w S e))) := by
  induction hp with
  | nil _ _ => exact ⟨.vLeft _⟩
  | @cons e g k p W n hp hv hk ih =>
    obtain ⟨q⟩ := ih
    obtain ⟨s⟩ := selectedV661VertexStepEquation w S x i j L H W hv
    let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S p)
    let C := selectedV621RealizeFour x i j (S g k W)
    let K := selectedV621RealizeFour x i j (selectedV660TreePotential w S k)
    exact ⟨.trans (.vAssoc P C K) (.trans (.vcomp (.refl P) s) q)⟩
  | weaken _ ih => exact ih

/-- The two retained local families and the 31 vertex cycles imply all
179 residual root comparisons, hence arbitrary finite path independence. -/
theorem selectedV661FaceHolonomy_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) :
    (SelectedV659SiteCoherence w S selectedV660Anchor x i j ∧
      SelectedV661FaceComparison w S x i j ∧ SelectedV661VertexCheck w S x i j) ↔
      SelectedV658PathIndependent w S x i j := by
  constructor
  · rintro ⟨L, B, H⟩
    apply (selectedV660Cycle_iff w S x i j).1
    refine ⟨L, ?_⟩
    intro t
    rcases t with ⟨⟨s, e⟩, ht⟩
    cases s with
    | vertex d => exact H ⟨⟨.vertex d, e⟩, ht⟩ rfl
    | edge g =>
      exact False.elim (selectedV661NoEdgeArm g e (Finset.mem_sdiff.mp ht).1)
    | face f =>
      let t : SelectedV660CycleIndex := ⟨⟨.face f, e⟩, ht⟩
      let u := selectedV660CycleArm t
      have he : star e (.face f) := selectedV659ArmTarget selectedV660Anchor u
      have hn : e ≠ selectedV660AnchorEdge (.face f) :=
        (Finset.mem_erase.mp (Finset.mem_sigma.mp u.property).2).1
      obtain ⟨k⟩ := B f e he hn
      obtain ⟨q⟩ := selectedV661BoundaryEquation w S x i j L H
        (selectedV661FacePathData f e he).property
      exact ⟨.trans (.vcomp k (.refl _)) q⟩
  · intro H
    have K := selectedV660CycleOfPath w S x i j H
    refine ⟨K.1, ?_, ?_⟩
    · intro f e he _
      exact H _ _ (selectedV659ArmPath selectedV660Anchor (.face f) e he)
        (selectedV661FacePathData f e he).val
    · intro t _
      exact K.2 t

theorem selectedV661FaceObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (f : Polygon) (e : Edge) (he : star e (.face f))
    (h : ¬ Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath selectedV660Anchor (.face f) e he)))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV661FacePathData f e he).val)))) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun H => h (H _ _ _ _)

#print axioms selectedV661IsVertex
#print axioms selectedV661IsFace
#print axioms selectedV661VertexArms
#print axioms selectedV661FaceArms
#print axioms selectedV661VertexCycles
#print axioms selectedV661VertexArmCount
#print axioms selectedV661FaceArmCount
#print axioms selectedV661TreeVertexOnly
#print axioms selectedV661VertexCycleCount
#print axioms selectedV661CyclePartition
#print axioms selectedV661CycleDisjoint
#print axioms selectedV661NoEdgeArm
#print axioms selectedV661DartAt
#print axioms selectedV661Adjacent
#print axioms selectedV661AdjacentDec
#print axioms selectedV661DartStar
#print axioms selectedV661AdjacentWitness
#print axioms selectedV661Reach
#print axioms selectedV661ReachThree
#print axioms SelectedV661BoundaryPath
#print axioms selectedV661ReachPath
#print axioms selectedV661FacePathData
#print axioms SelectedV661VertexCheck
#print axioms SelectedV661FaceComparison
#print axioms selectedV661AnchorEquation
#print axioms selectedV661VertexEquationAt
#print axioms selectedV661VertexStepEquation
#print axioms selectedV661BoundaryEquation
#print axioms selectedV661FaceHolonomy_iff
#print axioms selectedV661FaceObstruction
end
end KUOS.Architecture.QiC60SharedEdgeV661
