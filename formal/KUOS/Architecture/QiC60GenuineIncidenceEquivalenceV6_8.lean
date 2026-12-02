import Kuu.F112.Nerve
import KuuOSFormal.HistoricalF36F40BridgeP4
import KUOS.DependentOriginationC60KuuOnlyOriginalIncidenceDescentV5_291
import Mathlib.CategoryTheory.Whiskering

/-!
Qi v6.08 R1: genuine C60 incidence equivalence and all-site diagram transport.
Reuse the already certified constructor-wise P4/P9 physical equivalences.
The independent Kuu foundation is not modified; this is an old-side bridge.
Transport the actual F125 slice diagrams, with every original incidence
and both ordered face sides. Do not identify raw zigzags with their
composites, or promote a Cat-valued diagram to a strict 3-category or
hyperdescent. Existing higher-dimensional curvature obstructions remain.
-/

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

noncomputable section

namespace KUOS.Architecture.QiC60IncidenceV608

open CategoryTheory
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationIcosahedralTruncationSeedV3_84
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationTruncatedIcosahedralFlagSquaresV5_154
open KUOS.DependentOriginationGrayC60PhysicalFlagF55BridgeV5_194
open KUOS.DependentOriginationGrayC60AllNinetyMixedBoundaryV5_196
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuPhysicalFlagSourceBridgeV5_262
open KUOS.DependentOriginationC60KuuAllPhysicalSourcePathsV5_263
open KUOS.DependentOriginationC60KuuOnlyOriginalIncidenceDescentV5_291

/-- Combine the genuine P4/P9 equivalences, without a cardinality bijection. -/
def selectedV608SiteEquiv : Site ≃ C60F69PhysicalCellSite where
  toFun
    | .vertex v => .vertex (dartEquiv v)
    | .edge e => .edge (edgeEquiv e)
    | .face f => .face (polygonEquiv f)
  invFun
    | .vertex v => .vertex (dartEquiv.symm v)
    | .edge e => .edge (edgeEquiv.symm e)
    | .face f => .face (polygonEquiv.symm f)
  left_inv := by
    intro s
    cases s with
    | vertex v =>
        change Site.vertex (dartEquiv.symm (dartEquiv v)) = Site.vertex v
        rw [Equiv.symm_apply_apply]
    | edge e =>
        change Site.edge (edgeEquiv.symm (edgeEquiv e)) = Site.edge e
        rw [Equiv.symm_apply_apply]
    | face f =>
        change Site.face (polygonEquiv.symm (polygonEquiv f)) = Site.face f
        rw [Equiv.symm_apply_apply]
  right_inv := by
    intro s
    cases s with
    | vertex v =>
        change C60F69PhysicalCellSite.vertex (dartEquiv (dartEquiv.symm v)) = .vertex v
        rw [Equiv.apply_symm_apply]
    | edge e =>
        change C60F69PhysicalCellSite.edge (edgeEquiv (edgeEquiv.symm e)) = .edge e
        rw [Equiv.apply_symm_apply]
    | face f =>
        change C60F69PhysicalCellSite.face (polygonEquiv (polygonEquiv.symm f)) = .face f
        rw [Equiv.apply_symm_apply]

theorem selectedV608Incidence_iff (s t : Site) :
    s ≤ t ↔ selectedV608SiteEquiv s ≤ selectedV608SiteEquiv t := by
  cases s with
  | vertex v =>
    cases t with
    | vertex w =>
        change v = w ↔ dartEquiv v = dartEquiv w
        exact ⟨fun h => congrArg dartEquiv h, dartEquiv.injective⟩
    | edge e =>
        change (v = (edgeEndpoints e).1 ∨ v = (edgeEndpoints e).2) ↔
          (dartEquiv v = (truncatedIcosahedralEdgeEndpoints (edgeEquiv e)).1 ∨
           dartEquiv v = (truncatedIcosahedralEdgeEndpoints (edgeEquiv e)).2)
        rw [(edgeEndpoints_equiv e).1, (edgeEndpoints_equiv e).2]
        exact ⟨fun h => h.imp (congrArg dartEquiv) (congrArg dartEquiv),
          fun h => h.imp dartEquiv.injective dartEquiv.injective⟩
    | face f => exact dartOnFace_equiv v f
  | edge e =>
    cases t with
    | vertex v => rfl
    | edge d =>
        change e = d ↔ edgeEquiv e = edgeEquiv d
        exact ⟨fun h => congrArg edgeEquiv h, edgeEquiv.injective⟩
    | face f => exact edgeOnFace_equiv e f
  | face f =>
    cases t with
    | vertex v => rfl
    | edge e => rfl
    | face g =>
        change f = g ↔ polygonEquiv f = polygonEquiv g
        exact ⟨fun h => congrArg polygonEquiv h, polygonEquiv.injective⟩

def selectedV608OrderIso : Site ≃o C60F69PhysicalCellSite :=
  { selectedV608SiteEquiv with
    map_rel_iff' := fun {a b} => (selectedV608Incidence_iff a b).symm }

def selectedV608CategoryEquiv : Site ≌ C60F69PhysicalCellSite :=
  selectedV608OrderIso.equivalence

/-- The historical set of incident polygons is precisely its two real
ordered face labels, not an extra square face or an arbitrary bijection. -/
theorem selectedV608HistoricalFaces_exact (e : TruncatedIcosahedralEdge) :
    truncatedEdgeIncidentFaceSet e =
      {c60F48AdjacentRealFace e false, c60F48AdjacentRealFace e true} := by
  symm
  apply Finset.eq_of_subset_of_card_le
  · intro f hf
    have he : f = c60F48AdjacentRealFace e false ∨
        f = c60F48AdjacentRealFace e true := by
      simpa only [Finset.mem_insert, Finset.mem_singleton] using hf
    apply Finset.mem_filter.mpr
    refine ⟨Finset.mem_univ f, ?_⟩
    rcases he with h | h
    · rw [h]
      exact c60F48AdjacentRealFace_incident e false
    · rw [h]
      exact c60F48AdjacentRealFace_incident e true
  · rw [truncatedEdgeIncidentFaceSet_card,
      Finset.card_pair (c60F48BothRealFaces_distinct e)]

/-- The first face choice is fixed by the authentic cross/around constructor. -/
theorem selectedV608FaceAt_first (e : Edge) :
    polygonEquiv (faceAt e false) = c60F48AdjacentRealFace (edgeEquiv e) false := by
  cases e with
  | cross o => cases o <;> rfl
  | around a => rfl

/-- The historical around-edge second face is chosen existentially.
Prove it is the unique other actual face; do not assume the two
implementations of this choice are definitionally equal. -/
theorem selectedV608FaceAt_equiv (e : Edge) (j : Bool) :
    polygonEquiv (faceAt e j) = c60F48AdjacentRealFace (edgeEquiv e) j := by
  cases j with
  | false => exact selectedV608FaceAt_first e
  | true =>
      have hmem : polygonEquiv (faceAt e true) ∈ truncatedEdgeIncidentFaceSet (edgeEquiv e) :=
        Finset.mem_filter.mpr ⟨Finset.mem_univ _,
          (edgeOnFace_equiv e (faceAt e true)).mp (each_edge_on_faces e true)⟩
      rw [selectedV608HistoricalFaces_exact] at hmem
      have h : polygonEquiv (faceAt e true) =
          c60F48AdjacentRealFace (edgeEquiv e) false ∨
          polygonEquiv (faceAt e true) = c60F48AdjacentRealFace (edgeEquiv e) true := by
        simpa only [Finset.mem_insert, Finset.mem_singleton] using hmem
      rcases h with h | h
      · exact False.elim (native_edge_two_faces_ne e
          (polygonEquiv.injective ((selectedV608FaceAt_first e).trans h.symm)))
      · exact h

theorem selectedV608FlagVertex_equiv (e : Edge) (i : Bool) :
    dartEquiv (flagVertex e i) = (c60F46PhysicalFourFlagSquare (edgeEquiv e)).vertex i := by
  cases i with
  | false => exact (edgeEndpoints_equiv e).1.symm
  | true => exact (edgeEndpoints_equiv e).2.symm

/-- The two incidence legs and direct diagonal are preserved in the
original thin incidence category. Raw zigzag histories are not identified. -/
theorem selectedV608Flag_transport (e : Edge) (i j : Bool) :
    selectedV608CategoryEquiv.functor.map
        (homOfLE (flag_vertex_edge e i)) ≫
      selectedV608CategoryEquiv.functor.map
        (homOfLE (flag_edge_face e j)) =
      selectedV608CategoryEquiv.functor.map
        (homOfLE (flag_vertex_face_incidence e i j)) := by
  apply Subsingleton.elim

/-- Transport the already existing F125 category-valued diagram,
including its actual Kuu slice transition functors, to native sites. -/
def selectedV608Diagram {n : Nat} (C : C60F108FaceContextFamily n) (i : Fin n) :
    Site ⥤ Cat :=
  selectedV608CategoryEquiv.functor ⋙ c60F125KuuFullOriginalIncidenceCatDiagram C i

theorem selectedV608Diagram_fibre {n : Nat} (C : C60F108FaceContextFamily n)
    (i : Fin n) (s : Site) :
    (selectedV608Diagram C i).obj s =
      (c60F125KuuFullOriginalIncidenceCatDiagram C i).obj (selectedV608SiteEquiv s) := rfl

theorem selectedV608Diagram_flag {n : Nat} (C : C60F108FaceContextFamily n)
    (i : Fin n) (e : Edge) (a b : Bool) :
    (selectedV608Diagram C i).map (homOfLE (flag_vertex_edge e a)) ≫
      (selectedV608Diagram C i).map (homOfLE (flag_edge_face e b)) =
      (selectedV608Diagram C i).map (homOfLE (flag_vertex_face_incidence e a b)) := by
  rw [← (selectedV608Diagram C i).map_comp]
  exact congrArg (fun f => (selectedV608Diagram C i).map f) (Subsingleton.elim _ _)

/-- All ninety actual edge-context charts, not a constant diagram. -/
def selectedV608AllNinety (i : Fin (Fintype.card TruncatedIcosahedralEdge)) :
    Site ⥤ Cat :=
  selectedV608Diagram c60F109AllNinetyFaceContexts i

theorem selectedV608AllNinety_flags (i : Fin (Fintype.card TruncatedIcosahedralEdge))
    (e : Edge) (a b : Bool) :
    (selectedV608AllNinety i).map (homOfLE (flag_vertex_edge e a)) ≫
      (selectedV608AllNinety i).map (homOfLE (flag_edge_face e b)) =
      (selectedV608AllNinety i).map (homOfLE (flag_vertex_face_incidence e a b)) :=
  selectedV608Diagram_flag c60F109AllNinetyFaceContexts i e a b

/-- Pulling the native diagram back along the inverse returns the
actual historical diagram by the categorical counit, not by an
assumption of strict equality of arbitrary dependent fibres. -/
def selectedV608Diagram_roundtrip {n : Nat} (C : C60F108FaceContextFamily n)
    (i : Fin n) :
    selectedV608CategoryEquiv.inverse ⋙ selectedV608Diagram C i ≅
      c60F125KuuFullOriginalIncidenceCatDiagram C i :=
  (Functor.associator _ _ _).symm ≪≫
    isoWhiskerRight selectedV608CategoryEquiv.counitIso
      (c60F125KuuFullOriginalIncidenceCatDiagram C i) ≪≫
    Functor.leftUnitor _

/-- The distinction between a two-leg physical raw word and the
one-leg diagonal remains an independent certified obstruction. -/
theorem selectedV608RawFlag_retained (e : Edge) (i j : Bool) :
    flagRawTwoStep e i j ≠ flagRawDiagonal e i j :=
  flagRawTwoStep_ne_diagonal e i j

#print axioms selectedV608SiteEquiv
#print axioms selectedV608Incidence_iff
#print axioms selectedV608OrderIso
#print axioms selectedV608CategoryEquiv
#print axioms selectedV608HistoricalFaces_exact
#print axioms selectedV608FaceAt_first
#print axioms selectedV608FaceAt_equiv
#print axioms selectedV608FlagVertex_equiv
#print axioms selectedV608Flag_transport
#print axioms selectedV608Diagram
#print axioms selectedV608Diagram_fibre
#print axioms selectedV608Diagram_flag
#print axioms selectedV608AllNinety
#print axioms selectedV608AllNinety_flags
#print axioms selectedV608Diagram_roundtrip
#print axioms selectedV608RawFlag_retained

end KUOS.Architecture.QiC60IncidenceV608
