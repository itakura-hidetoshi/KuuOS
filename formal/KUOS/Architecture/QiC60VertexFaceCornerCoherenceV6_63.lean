import KUOS.Architecture.QiC60ExpandedFaceBoundaryV6_62

/-!
Qi v6.63 R1 candidate: genuine physical vertex-face corner coherence.
The finite elimination order is constructed from the original C60 incidence
and the exact v6.60 tree, then checked by the kernel. Each rule consumes one
oriented corner comparison, three known arm equations, and site coherence.
Anchor units are not extra obligations. No commutativity, geometric
realization, unconditional flatness, or independence of the premises
is asserted. The excluded corner is the north pentagon at northSpoke 1.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV663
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
open KUOS.Architecture.QiC60SharedEdgeV661
open KUOS.Architecture.QiC60SharedEdgeV662
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 256000000
noncomputable section

abbrev SelectedV663CornerIndex := Vertex × Slot × Fin 3

def selectedV663Prev : Slot → Slot
  | .s0 => .s4
  | .s1 => .s0
  | .s2 => .s1
  | .s3 => .s2
  | .s4 => .s3

def selectedV663Dart (c : SelectedV663CornerIndex) : Dart :=
  incidentDart c.1 c.2.1

def selectedV663Face (c : SelectedV663CornerIndex) : Polygon :=
  match c.2.2.val with
  | 0 => .pentagon c.1
  | 1 => .hexagon (cornerTriangle c.1 (selectedV663Prev c.2.1))
  | _ => .hexagon (cornerTriangle c.1 c.2.1)

def selectedV663From (c : SelectedV663CornerIndex) : Edge :=
  if c.2.2.val = 0 then .around ⟨c.1, selectedV663Prev c.2.1⟩
  else .cross (selectedV663Dart c).edge

def selectedV663To (c : SelectedV663CornerIndex) : Edge :=
  if c.2.2.val = 1 then .around ⟨c.1, selectedV663Prev c.2.1⟩
  else .around ⟨c.1, c.2.1⟩

def selectedV663Label (c : SelectedV663CornerIndex) : Dart × Polygon :=
  (selectedV663Dart c, selectedV663Face c)

def selectedV663RootCorner : SelectedV663CornerIndex := (.north, .s1, 0)

def selectedV663Retained : Finset SelectedV663CornerIndex :=
  Finset.univ.erase selectedV663RootCorner

def selectedV663PhysicalCorners : Finset (Dart × Polygon) := by
  let dec : DecidablePred (fun p : Dart × Polygon => dartOnFace p.1 p.2) :=
    fun p => by
      rcases p with ⟨d, f⟩
      cases f <;> dsimp [dartOnFace] <;> infer_instance
  exact @Finset.filter (Dart × Polygon) (fun p => dartOnFace p.1 p.2) dec Finset.univ

theorem selectedV663CornerCount :
    Fintype.card SelectedV663CornerIndex = 180 ∧ selectedV663Retained.card = 179 := by
  decide

theorem selectedV663CornerCover :
    (Finset.univ : Finset SelectedV663CornerIndex).image selectedV663Label =
      selectedV663PhysicalCorners := by decide

theorem selectedV663PhysicalCount : selectedV663PhysicalCorners.card = 180 := by decide

theorem selectedV663RootLabel :
    selectedV663Label selectedV663RootCorner = (.first (.northSpoke 1), .pentagon .north) := by
  decide

theorem selectedV663CornerFacts :
    ∀ c : SelectedV663CornerIndex,
      selectedV663From c ≠ selectedV663To c ∧
      selectedV663From c ∈ selectedV658StarEdges (.vertex (selectedV663Dart c)) ∧
      selectedV663To c ∈ selectedV658StarEdges (.vertex (selectedV663Dart c)) ∧
      selectedV663From c ∈ selectedV658StarEdges (.face (selectedV663Face c)) ∧
      selectedV663To c ∈ selectedV658StarEdges (.face (selectedV663Face c)) := by decide

theorem selectedV663ExactPair :
    ∀ c : SelectedV663CornerIndex,
      selectedV658StarEdges (.vertex (selectedV663Dart c)) ∩
        selectedV658StarEdges (.face (selectedV663Face c)) =
        {selectedV663From c, selectedV663To c} := by decide

def selectedV663VertexWitness (c : SelectedV663CornerIndex) :
    SharedSite (selectedV663From c) (selectedV663To c) :=
  ⟨(selectedV663CornerFacts c).1, .vertex (selectedV663Dart c),
    (selectedV658MemStar _ _).1 (selectedV663CornerFacts c).2.1,
    (selectedV658MemStar _ _).1 (selectedV663CornerFacts c).2.2.1⟩

def selectedV663FaceWitness (c : SelectedV663CornerIndex) :
    SharedSite (selectedV663From c) (selectedV663To c) :=
  ⟨(selectedV663CornerFacts c).1, .face (selectedV663Face c),
    (selectedV658MemStar _ _).1 (selectedV663CornerFacts c).2.2.2.1,
    (selectedV658MemStar _ _).1 (selectedV663CornerFacts c).2.2.2.2⟩

/-- Four arms in the order vertex-source, vertex-target, face-source, face-target. -/
def selectedV663Arm (c : SelectedV663CornerIndex) (k : Fin 4) : SelectedV662Label :=
  match k.val with
  | 0 => ⟨.vertex (selectedV663Dart c), selectedV663From c⟩
  | 1 => ⟨.vertex (selectedV663Dart c), selectedV663To c⟩
  | 2 => ⟨.face (selectedV663Face c), selectedV663From c⟩
  | _ => ⟨.face (selectedV663Face c), selectedV663To c⟩

abbrev SelectedV663Rule := SelectedV663CornerIndex × Fin 4

/-- Explicit candidate schedule. Each row fills exactly one previously unknown
actual arm, from the other three. The omitted corner is never used. -/
def selectedV663Schedule : List SelectedV663Rule :=
  [
    (⟨.north, .s0, 0⟩, 2),
    (⟨.north, .s0, 2⟩, 3),
    (⟨.north, .s1, 1⟩, 2),
    (⟨.north, .s1, 2⟩, 3),
    (⟨.north, .s2, 1⟩, 2),
    (⟨.north, .s2, 2⟩, 3),
    (⟨.north, .s3, 2⟩, 3),
    (⟨.north, .s4, 0⟩, 2),
    (⟨.north, .s4, 1⟩, 2),
    (⟨.north, .s4, 2⟩, 3),
    (⟨.north, .s0, 1⟩, 2),
    (⟨.south, .s0, 0⟩, 2),
    (⟨.south, .s0, 2⟩, 3),
    (⟨.south, .s1, 2⟩, 3),
    (⟨.upper 0, .s0, 0⟩, 2),
    (⟨.upper 0, .s0, 1⟩, 3),
    (⟨.upper 0, .s0, 2⟩, 3),
    (⟨.upper 0, .s1, 0⟩, 3),
    (⟨.upper 0, .s1, 1⟩, 2),
    (⟨.upper 0, .s1, 2⟩, 3),
    (⟨.upper 0, .s2, 0⟩, 3),
    (⟨.upper 0, .s2, 1⟩, 2),
    (⟨.upper 0, .s4, 0⟩, 2),
    (⟨.upper 0, .s3, 0⟩, 0),
    (⟨.upper 0, .s4, 1⟩, 3),
    (⟨.upper 0, .s3, 2⟩, 2),
    (⟨.upper 0, .s4, 2⟩, 2),
    (⟨.upper 1, .s0, 0⟩, 2),
    (⟨.upper 1, .s0, 1⟩, 3),
    (⟨.upper 1, .s0, 2⟩, 3),
    (⟨.upper 1, .s1, 0⟩, 3),
    (⟨.upper 1, .s1, 1⟩, 2),
    (⟨.upper 1, .s1, 2⟩, 3),
    (⟨.upper 1, .s2, 1⟩, 2),
    (⟨.upper 1, .s4, 1⟩, 3),
    (⟨.upper 1, .s3, 2⟩, 2),
    (⟨.upper 1, .s4, 2⟩, 1),
    (⟨.upper 1, .s4, 0⟩, 2),
    (⟨.upper 1, .s3, 0⟩, 2),
    (⟨.upper 1, .s2, 0⟩, 1),
    (⟨.upper 2, .s0, 0⟩, 2),
    (⟨.upper 2, .s0, 1⟩, 3),
    (⟨.upper 2, .s0, 2⟩, 3),
    (⟨.upper 2, .s1, 0⟩, 3),
    (⟨.upper 2, .s1, 1⟩, 2),
    (⟨.upper 2, .s1, 2⟩, 3),
    (⟨.upper 2, .s2, 1⟩, 2),
    (⟨.upper 2, .s4, 1⟩, 3),
    (⟨.upper 2, .s3, 2⟩, 2),
    (⟨.upper 2, .s4, 2⟩, 1),
    (⟨.upper 2, .s4, 0⟩, 2),
    (⟨.upper 2, .s3, 0⟩, 2),
    (⟨.upper 2, .s2, 0⟩, 1),
    (⟨.upper 3, .s0, 0⟩, 2),
    (⟨.upper 3, .s0, 2⟩, 3),
    (⟨.upper 3, .s1, 2⟩, 3),
    (⟨.upper 3, .s2, 1⟩, 2),
    (⟨.upper 3, .s4, 1⟩, 3),
    (⟨.upper 3, .s3, 2⟩, 2),
    (⟨.upper 4, .s0, 0⟩, 2),
    (⟨.upper 4, .s0, 1⟩, 3),
    (⟨.upper 4, .s0, 2⟩, 3),
    (⟨.upper 4, .s1, 1⟩, 1),
    (⟨.upper 4, .s1, 0⟩, 3),
    (⟨.upper 4, .s1, 2⟩, 3),
    (⟨.upper 4, .s2, 0⟩, 3),
    (⟨.upper 4, .s2, 1⟩, 2),
    (⟨.upper 4, .s4, 0⟩, 2),
    (⟨.upper 4, .s3, 0⟩, 0),
    (⟨.upper 4, .s4, 1⟩, 3),
    (⟨.upper 4, .s3, 2⟩, 2),
    (⟨.upper 4, .s4, 2⟩, 2),
    (⟨.upper 3, .s1, 1⟩, 1),
    (⟨.upper 3, .s1, 0⟩, 3),
    (⟨.upper 3, .s2, 0⟩, 3),
    (⟨.lower 0, .s1, 0⟩, 3),
    (⟨.lower 0, .s1, 2⟩, 3),
    (⟨.lower 0, .s2, 1⟩, 2),
    (⟨.upper 1, .s3, 1⟩, 3),
    (⟨.upper 1, .s2, 2⟩, 2),
    (⟨.lower 0, .s3, 1⟩, 3),
    (⟨.lower 0, .s2, 2⟩, 1),
    (⟨.lower 0, .s2, 0⟩, 3),
    (⟨.lower 0, .s3, 0⟩, 3),
    (⟨.lower 0, .s4, 0⟩, 3),
    (⟨.lower 0, .s0, 0⟩, 1),
    (⟨.lower 0, .s0, 2⟩, 3),
    (⟨.lower 0, .s1, 1⟩, 2),
    (⟨.lower 0, .s4, 1⟩, 3),
    (⟨.lower 0, .s3, 2⟩, 2),
    (⟨.upper 0, .s2, 2⟩, 3),
    (⟨.upper 0, .s3, 1⟩, 2),
    (⟨.lower 1, .s1, 0⟩, 3),
    (⟨.lower 1, .s1, 2⟩, 3),
    (⟨.lower 1, .s2, 1⟩, 2),
    (⟨.upper 2, .s3, 1⟩, 3),
    (⟨.upper 2, .s2, 2⟩, 2),
    (⟨.lower 1, .s3, 1⟩, 3),
    (⟨.lower 1, .s2, 2⟩, 1),
    (⟨.lower 1, .s2, 0⟩, 3),
    (⟨.lower 1, .s3, 0⟩, 3),
    (⟨.lower 1, .s3, 2⟩, 3),
    (⟨.lower 1, .s4, 1⟩, 1),
    (⟨.lower 1, .s4, 0⟩, 3),
    (⟨.lower 1, .s0, 0⟩, 1),
    (⟨.lower 1, .s0, 2⟩, 3),
    (⟨.lower 1, .s1, 1⟩, 2),
    (⟨.lower 1, .s4, 2⟩, 3),
    (⟨.lower 1, .s0, 1⟩, 2),
    (⟨.south, .s1, 1⟩, 1),
    (⟨.south, .s1, 0⟩, 3),
    (⟨.lower 2, .s3, 1⟩, 3),
    (⟨.lower 2, .s2, 2⟩, 1),
    (⟨.lower 2, .s3, 2⟩, 3),
    (⟨.lower 2, .s4, 1⟩, 1),
    (⟨.lower 2, .s4, 2⟩, 3),
    (⟨.lower 2, .s0, 1⟩, 2),
    (⟨.south, .s2, 1⟩, 1),
    (⟨.lower 3, .s0, 2⟩, 3),
    (⟨.lower 3, .s1, 1⟩, 2),
    (⟨.lower 3, .s3, 1⟩, 3),
    (⟨.lower 3, .s2, 2⟩, 1),
    (⟨.lower 3, .s4, 1⟩, 3),
    (⟨.lower 3, .s3, 2⟩, 2),
    (⟨.upper 3, .s2, 2⟩, 3),
    (⟨.lower 4, .s0, 2⟩, 3),
    (⟨.lower 4, .s1, 1⟩, 2),
    (⟨.lower 0, .s4, 2⟩, 3),
    (⟨.lower 0, .s0, 1⟩, 2),
    (⟨.south, .s0, 1⟩, 3),
    (⟨.south, .s4, 2⟩, 1),
    (⟨.south, .s4, 0⟩, 2),
    (⟨.lower 4, .s2, 1⟩, 3),
    (⟨.lower 4, .s1, 2⟩, 1),
    (⟨.lower 4, .s1, 0⟩, 3),
    (⟨.lower 4, .s2, 0⟩, 3),
    (⟨.lower 4, .s2, 2⟩, 3),
    (⟨.lower 4, .s3, 1⟩, 1),
    (⟨.lower 4, .s3, 0⟩, 3),
    (⟨.lower 4, .s4, 0⟩, 3),
    (⟨.lower 4, .s0, 0⟩, 0),
    (⟨.lower 4, .s4, 1⟩, 3),
    (⟨.lower 4, .s3, 2⟩, 2),
    (⟨.upper 4, .s2, 2⟩, 3),
    (⟨.upper 4, .s3, 1⟩, 2),
    (⟨.lower 3, .s2, 1⟩, 3),
    (⟨.lower 3, .s1, 2⟩, 1),
    (⟨.lower 3, .s1, 0⟩, 3),
    (⟨.lower 3, .s2, 0⟩, 3),
    (⟨.lower 3, .s3, 0⟩, 3),
    (⟨.lower 3, .s4, 0⟩, 3),
    (⟨.lower 3, .s0, 0⟩, 0),
    (⟨.lower 4, .s4, 2⟩, 3),
    (⟨.lower 4, .s0, 1⟩, 2),
    (⟨.south, .s4, 1⟩, 3),
    (⟨.south, .s3, 2⟩, 1),
    (⟨.south, .s3, 0⟩, 2),
    (⟨.south, .s2, 0⟩, 1),
    (⟨.south, .s2, 2⟩, 3),
    (⟨.south, .s3, 1⟩, 2),
    (⟨.lower 3, .s0, 1⟩, 3),
    (⟨.lower 3, .s4, 2⟩, 2),
    (⟨.lower 2, .s1, 1⟩, 3),
    (⟨.lower 2, .s0, 2⟩, 1),
    (⟨.lower 2, .s0, 0⟩, 2),
    (⟨.lower 2, .s4, 0⟩, 2),
    (⟨.lower 2, .s3, 0⟩, 2),
    (⟨.lower 2, .s2, 0⟩, 2),
    (⟨.lower 2, .s1, 0⟩, 1),
    (⟨.lower 2, .s1, 2⟩, 3),
    (⟨.lower 2, .s2, 1⟩, 2),
    (⟨.upper 3, .s3, 1⟩, 1),
    (⟨.upper 3, .s3, 0⟩, 3),
    (⟨.upper 3, .s4, 0⟩, 1),
    (⟨.upper 3, .s4, 2⟩, 3),
    (⟨.upper 3, .s0, 1⟩, 2),
    (⟨.north, .s3, 1⟩, 1),
    (⟨.north, .s3, 0⟩, 2),
    (⟨.north, .s2, 0⟩, 2)]

theorem selectedV663ScheduleExact :
    selectedV663Schedule.length = 179 ∧
      (selectedV663Schedule.map Prod.fst).Nodup ∧
      (selectedV663Schedule.map Prod.fst).toFinset = selectedV663Retained := by decide

def selectedV663Known (A : Finset SelectedV662Label) (t : SelectedV662Label) : Prop :=
  t.2 = selectedV660AnchorEdge t.1 ∨ t ∈ A

instance selectedV663KnownDec (A : Finset SelectedV662Label) (t : SelectedV662Label) :
    Decidable (selectedV663Known A t) := by
  unfold selectedV663Known
  infer_instance

/-- Check all three predecessors, freshness of the target, and final coverage. -/
def selectedV663Replay (A : Finset SelectedV662Label) : List SelectedV663Rule → Prop
  | [] => selectedV659Arms selectedV660Anchor ⊆ A
  | r :: rs => r.1 ≠ selectedV663RootCorner ∧
      ¬ selectedV663Known A (selectedV663Arm r.1 r.2) ∧
      (∀ k : Fin 4, k ≠ r.2 → selectedV663Known A (selectedV663Arm r.1 k)) ∧
      selectedV663Replay (insert (selectedV663Arm r.1 r.2) A) rs

instance selectedV663ReplayDec (A : Finset SelectedV662Label) (rs : List SelectedV663Rule) :
    Decidable (selectedV663Replay A rs) := by
  induction rs generalizing A with
  | nil =>
    change Decidable (selectedV659Arms selectedV660Anchor ⊆ A)
    infer_instance
  | cons r rs ih =>
    change Decidable (r.1 ≠ selectedV663RootCorner ∧
      ¬ selectedV663Known A (selectedV663Arm r.1 r.2) ∧
      (∀ k : Fin 4, k ≠ r.2 → selectedV663Known A (selectedV663Arm r.1 k)) ∧
      selectedV663Replay (insert (selectedV663Arm r.1 r.2) A) rs)
    letI := ih (insert (selectedV663Arm r.1 r.2) A)
    infer_instance

theorem selectedV663ReplayChecked :
    selectedV663Replay selectedV660TreeArms selectedV663Schedule := by decide

variable {a b : Fin 9}

/-- Exactly one oriented formal five-cell comparison at each retained corner. -/
def SelectedV663CornerCheck (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) : Prop :=
  ∀ c : SelectedV663CornerIndex, c ≠ selectedV663RootCorner →
    Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (S _ _ (selectedV663VertexWitness c)))
      (selectedV621RealizeFour x i j (S _ _ (selectedV663FaceWitness c))))

def selectedV663At (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (t : SelectedV662Label) : Prop :=
  ∀ he : star t.2 t.1,
    selectedV660EquationAt w S (selectedV660TreePotential w S) x i j t.1 t.2 he

def selectedV663StepEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    {e g : Edge} (W : SharedSite e g) : Prop :=
  Nonempty (NativeV621Five
    (.trans (selectedV621RealizeFour x i j (S e g W))
      (selectedV621RealizeFour x i j (selectedV660TreePotential w S g)))
    (selectedV621RealizeFour x i j (selectedV660TreePotential w S e)))

/-- Two root-arm equations and actual site coherence give the step equation. -/
theorem selectedV663StepRoot (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    {e g : Edge} (W : SharedSite e g)
    (E : selectedV663At w S x i j ⟨W.common, e⟩)
    (G : selectedV663At w S x i j ⟨W.common, g⟩) :
    selectedV663StepEquation w S x i j W := by
  let R := selectedV660TreePotential w S
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
    (selectedV659ArmPath selectedV660Anchor W.common e W.first))
  let C := selectedV621RealizeFour x i j (S e g W)
  let U := selectedV621RealizeFour x i j (R e)
  let V := selectedV621RealizeFour x i j (R g)
  obtain ⟨kl⟩ := L ⟨e, g, W⟩
  obtain ⟨ke⟩ := E W.first
  obtain ⟨kf⟩ := G W.second
  have k : NativeV621Five (.trans P (.trans C V)) (.trans P U) :=
    .trans (.symm (.vAssoc P C V))
      (.trans (.vcomp kl (.refl V)) (.trans kf (.symm ke)))
  exact ⟨.trans (.symm (.vLeft (.trans C V)))
    (.trans (.vcomp (.symm (.vInvLeft P)) (.refl (.trans C V)))
      (.trans (.vAssoc (.reverse P) P (.trans C V))
        (.trans (.vcomp (.refl (.reverse P)) k)
          (.trans (.symm (.vAssoc (.reverse P) P U))
            (.trans (.vcomp (.vInvLeft P) (.refl U)) (.vLeft U))))))⟩

theorem selectedV663SourceArm (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    {e g : Edge} (W : SharedSite e g)
    (G : selectedV663At w S x i j ⟨W.common, g⟩)
    (K : selectedV663StepEquation w S x i j W) :
    selectedV663At w S x i j ⟨W.common, e⟩ := by
  intro he
  let R := selectedV660TreePotential w S
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
    (selectedV659ArmPath selectedV660Anchor W.common e he))
  let C := selectedV621RealizeFour x i j (S e g W)
  let V := selectedV621RealizeFour x i j (R g)
  obtain ⟨kl⟩ := L ⟨e, g, W⟩
  obtain ⟨kg⟩ := G W.second
  obtain ⟨q⟩ := K
  exact ⟨.trans (.vcomp (.refl P) (.symm q))
    (.trans (.symm (.vAssoc P C V))
      (.trans (.vcomp kl (.refl V)) kg))⟩

theorem selectedV663TargetArm (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    {e g : Edge} (W : SharedSite e g)
    (E : selectedV663At w S x i j ⟨W.common, e⟩)
    (K : selectedV663StepEquation w S x i j W) :
    selectedV663At w S x i j ⟨W.common, g⟩ := by
  intro hg
  let R := selectedV660TreePotential w S
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
    (selectedV659ArmPath selectedV660Anchor W.common e W.first))
  let C := selectedV621RealizeFour x i j (S e g W)
  let V := selectedV621RealizeFour x i j (R g)
  obtain ⟨kl⟩ := L ⟨e, g, W⟩
  obtain ⟨ke⟩ := E W.first
  obtain ⟨q⟩ := K
  exact ⟨.trans (.vcomp (.symm kl) (.refl V))
    (.trans (.vAssoc P C V) (.trans (.vcomp (.refl P) q) ke))⟩

theorem selectedV663TransferStep (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    {e g : Edge} (W V : SharedSite e g)
    (H : Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (S e g W))
      (selectedV621RealizeFour x i j (S e g V))))
    (K : selectedV663StepEquation w S x i j V) :
    selectedV663StepEquation w S x i j W := by
  obtain ⟨h⟩ := H
  obtain ⟨k⟩ := K
  exact ⟨.trans (.vcomp h (.refl _)) k⟩

/-- One genuine corner fills the fourth arm, in any of the four positions. -/
theorem selectedV663FillArm (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (C : SelectedV663CornerCheck w S x i j)
    (c : SelectedV663CornerIndex) (hc : c ≠ selectedV663RootCorner) (k : Fin 4)
    (H : ∀ l : Fin 4, l ≠ k → selectedV663At w S x i j (selectedV663Arm c l)) :
    selectedV663At w S x i j (selectedV663Arm c k) := by
  let V := selectedV663VertexWitness c
  let F := selectedV663FaceWitness c
  obtain ⟨q⟩ := C c hc
  fin_cases k
  · exact selectedV663SourceArm w S x i j L V (H 1 (by decide))
      (selectedV663TransferStep w S x i j V F ⟨q⟩
        (selectedV663StepRoot w S x i j L F (H 2 (by decide)) (H 3 (by decide))))
  · exact selectedV663TargetArm w S x i j L V (H 0 (by decide))
      (selectedV663TransferStep w S x i j V F ⟨q⟩
        (selectedV663StepRoot w S x i j L F (H 2 (by decide)) (H 3 (by decide))))
  · exact selectedV663SourceArm w S x i j L F (H 3 (by decide))
      (selectedV663TransferStep w S x i j F V ⟨.symm q⟩
        (selectedV663StepRoot w S x i j L V (H 0 (by decide)) (H 1 (by decide))))
  · exact selectedV663TargetArm w S x i j L F (H 2 (by decide))
      (selectedV663TransferStep w S x i j F V ⟨.symm q⟩
        (selectedV663StepRoot w S x i j L V (H 0 (by decide)) (H 1 (by decide))))

theorem selectedV663KnownSound (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (A : Finset SelectedV662Label)
    (K : ∀ t : SelectedV662Label, t ∈ A → selectedV663At w S x i j t)
    (t : SelectedV662Label) (h : selectedV663Known A t) :
    selectedV663At w S x i j t := by
  intro he
  rcases h with h | h
  · exact selectedV661AnchorEquation w S x i j t.1 t.2 he h
  · exact K t h he

theorem selectedV663ReplaySound (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (C : SelectedV663CornerCheck w S x i j)
    (A : Finset SelectedV662Label) (rs : List SelectedV663Rule)
    (h : selectedV663Replay A rs)
    (K : ∀ t : SelectedV662Label, t ∈ A → selectedV663At w S x i j t) :
    ∀ t : SelectedV662Label, t ∈ selectedV659Arms selectedV660Anchor →
      selectedV663At w S x i j t := by
  induction rs generalizing A with
  | nil =>
    intro t ht
    exact K t (h ht)
  | cons r rs ih =>
    change r.1 ≠ selectedV663RootCorner ∧
      ¬ selectedV663Known A (selectedV663Arm r.1 r.2) ∧
      (∀ k : Fin 4, k ≠ r.2 → selectedV663Known A (selectedV663Arm r.1 k)) ∧
      selectedV663Replay (insert (selectedV663Arm r.1 r.2) A) rs at h
    obtain ⟨hr, _, hprev, htail⟩ := h
    have hn := selectedV663FillArm w S x i j L C r.1 hr r.2
      (fun l hl => selectedV663KnownSound w S x i j A K _ (hprev l hl))
    apply ih (insert (selectedV663Arm r.1 r.2) A) htail
    intro t ht
    rcases Finset.mem_insert.mp ht with ht | ht
    · subst t
      exact hn
    · exact K t ht

theorem selectedV663ArmsOfCorners (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (C : SelectedV663CornerCheck w S x i j) :
    ∀ t : SelectedV659ArmIndex selectedV660Anchor,
      selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j t := by
  have K : ∀ t : SelectedV662Label, t ∈ selectedV660TreeArms →
      selectedV663At w S x i j t := by
    intro t ht he
    exact selectedV660TreeArmEquation w S x i j L
      ⟨t, selectedV660TreeSubset ht⟩ ht
  have H := selectedV663ReplaySound w S x i j L C selectedV660TreeArms
    selectedV663Schedule selectedV663ReplayChecked K
  intro t
  exact H t.val t.property (selectedV659ArmTarget selectedV660Anchor t)

/-- Cancel a common right root path with formal five-cell laws. -/
theorem selectedV663PathOfRoot (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    {e g : Edge} (p q : Quiver.Path e g)
    (hp : Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
        (selectedV621RealizeFour x i j (selectedV660TreePotential w S g)))
      (selectedV621RealizeFour x i j (selectedV660TreePotential w S e))))
    (hq : Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S q))
        (selectedV621RealizeFour x i j (selectedV660TreePotential w S g)))
      (selectedV621RealizeFour x i j (selectedV660TreePotential w S e)))) :
    Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S p))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S q))) := by
  let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S p)
  let Q := selectedV621RealizeFour x i j (selectedV656NPathFour w S q)
  let T := selectedV621RealizeFour x i j (selectedV660TreePotential w S g)
  obtain ⟨h⟩ := hp
  obtain ⟨k⟩ := hq
  exact ⟨.trans (.symm (.vRight P))
    (.trans (.vcomp (.refl P) (.symm (.vInvRight T)))
      (.trans (.symm (.vAssoc P T (.reverse T)))
        (.trans (.vcomp (.trans h (.symm k)) (.refl (.reverse T)))
          (.trans (.vAssoc Q T (.reverse T))
            (.trans (.vcomp (.refl Q) (.vInvRight T)) (.vRight Q))))))⟩

theorem selectedV663FaceBoundary (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (C : SelectedV663CornerCheck w S x i j) :
    SelectedV662FaceCheck w S x i j := by
  have K := selectedV663ArmsOfCorners w S x i j L C
  intro k
  let t := selectedV662PivotArm k
  exact selectedV663PathOfRoot w S x i j
    (selectedV659ArmPath selectedV660Anchor t.val.1 t.val.2
      (selectedV659ArmTarget selectedV660Anchor t))
    (selectedV662ChainPath (selectedV662BoundaryChain k))
    (K t) (selectedV662ChainRoot w S (selectedV660TreePotential w S) x i j L
      (selectedV662OtherArms k) (fun u _ => K u) (selectedV662BoundaryChain k))

theorem selectedV663FaceComparison (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (C : SelectedV663CornerCheck w S x i j) :
    SelectedV661FaceComparison w S x i j := by
  have K := selectedV663ArmsOfCorners w S x i j L C
  have H := selectedV662VertexOfFaces w S x i j L (selectedV663FaceBoundary w S x i j L C)
  intro f e he hn
  let t : SelectedV659ArmIndex selectedV660Anchor :=
    ⟨⟨.face f, e⟩, Finset.mem_sigma.mpr ⟨Finset.mem_univ _,
      Finset.mem_erase.mpr ⟨hn, (selectedV658MemStar _ _).2 he⟩⟩⟩
  exact selectedV663PathOfRoot w S x i j
    (selectedV659ArmPath selectedV660Anchor (.face f) e he)
    (selectedV661FacePathData f e he).val (K t)
    (selectedV661BoundaryEquation w S x i j L H (selectedV661FacePathData f e he).property)

theorem selectedV663CornersOfPath (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (H : SelectedV658PathIndependent w S x i j) :
    SelectedV663CornerCheck w S x i j := by
  intro c _
  obtain ⟨q⟩ := H _ _ (.cons .nil (selectedV663VertexWitness c))
    (.cons .nil (selectedV663FaceWitness c))
  exact ⟨.trans (.symm (.vLeft _)) (.trans q (.vLeft _))⟩

theorem selectedV663CornerCoherence_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) :
    (SelectedV659SiteCoherence w S selectedV660Anchor x i j ∧
      SelectedV663CornerCheck w S x i j) ↔ SelectedV658PathIndependent w S x i j := by
  constructor
  · rintro ⟨L, C⟩
    exact (selectedV662FaceBoundary_iff w S x i j).1
      ⟨L, selectedV663FaceComparison w S x i j L C, selectedV663FaceBoundary w S x i j L C⟩
  · intro H
    exact ⟨(selectedV660CycleOfPath w S x i j H).1, selectedV663CornersOfPath w S x i j H⟩

theorem selectedV663CornerObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (H : ¬ SelectedV663CornerCheck w S x i j) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun h => H (selectedV663CornersOfPath w S x i j h)

#print axioms SelectedV663CornerIndex
#print axioms selectedV663Prev
#print axioms selectedV663Dart
#print axioms selectedV663Face
#print axioms selectedV663From
#print axioms selectedV663To
#print axioms selectedV663Label
#print axioms selectedV663RootCorner
#print axioms selectedV663Retained
#print axioms selectedV663PhysicalCorners
#print axioms selectedV663CornerCount
#print axioms selectedV663CornerCover
#print axioms selectedV663PhysicalCount
#print axioms selectedV663RootLabel
#print axioms selectedV663CornerFacts
#print axioms selectedV663ExactPair
#print axioms selectedV663VertexWitness
#print axioms selectedV663FaceWitness
#print axioms selectedV663Arm
#print axioms SelectedV663Rule
#print axioms selectedV663Schedule
#print axioms selectedV663ScheduleExact
#print axioms selectedV663Known
#print axioms selectedV663KnownDec
#print axioms selectedV663Replay
#print axioms selectedV663ReplayDec
#print axioms selectedV663ReplayChecked
#print axioms SelectedV663CornerCheck
#print axioms selectedV663At
#print axioms selectedV663StepEquation
#print axioms selectedV663StepRoot
#print axioms selectedV663SourceArm
#print axioms selectedV663TargetArm
#print axioms selectedV663TransferStep
#print axioms selectedV663FillArm
#print axioms selectedV663KnownSound
#print axioms selectedV663ReplaySound
#print axioms selectedV663ArmsOfCorners
#print axioms selectedV663PathOfRoot
#print axioms selectedV663FaceBoundary
#print axioms selectedV663FaceComparison
#print axioms selectedV663CornersOfPath
#print axioms selectedV663CornerCoherence_iff
#print axioms selectedV663CornerObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV663
