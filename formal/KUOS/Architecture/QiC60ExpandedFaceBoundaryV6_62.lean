import KUOS.Architecture.QiC60PhysicalFaceHolonomyV6_61

/-!
Qi v6.62: explicit physical face-boundary elimination certificate.
Pentagonal boundaries are expanded through the cross-edge anchor at each
physical dart; these cross edges need not lie on the pentagon. Hexagonal
boundaries already alternate cross and around edges. Every link retains
the genuine vertex site and orientation. The finite table is checked by
kernel decision; all five-cell comparisons remain conditional. No
commutativity, geometric filler, unconditional flatness or hyperdescent.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV662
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
open KUOS.Architecture.QiC60SharedEdgeV661
set_option maxHeartbeats 256000000
noncomputable section

abbrev SelectedV662Label := Σ _ : Site, Edge
abbrev SelectedV662Oriented := SelectedV662Label × Bool

/-- Leaf-to-root order in the dual tree of the actual v6.60 residual arms. -/
def selectedV662Data (i : Fin 31) :
    Polygon × SelectedV662Label × List SelectedV662Oriented :=
  match i.val with
  | 0 => (.hexagon (.top 0), ⟨.vertex (.second (.upperRing 0)), .around ⟨.upper 1, .s4⟩⟩,
      [(⟨.vertex (.first (.upperRing 0)), .around ⟨.upper 0, .s0⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 0)), .around ⟨.upper 0, .s0⟩⟩, false),
       (⟨.vertex (.first (.northSpoke 0)), .around ⟨.north, .s0⟩⟩, true),
       (⟨.vertex (.first (.northSpoke 1)), .around ⟨.north, .s0⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 1)), .around ⟨.upper 1, .s4⟩⟩, true)])
  | 1 => (.pentagon (.upper 1), ⟨.vertex (.first (.crossAligned 1)), .around ⟨.upper 1, .s2⟩⟩,
      [(⟨.vertex (.first (.crossAligned 1)), .around ⟨.upper 1, .s1⟩⟩, true),
       (⟨.vertex (.first (.upperRing 1)), .around ⟨.upper 1, .s1⟩⟩, false),
       (⟨.vertex (.first (.upperRing 1)), .around ⟨.upper 1, .s0⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 1)), .around ⟨.upper 1, .s0⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 1)), .around ⟨.upper 1, .s4⟩⟩, true),
       (⟨.vertex (.second (.upperRing 0)), .around ⟨.upper 1, .s4⟩⟩, false),
       (⟨.vertex (.second (.upperRing 0)), .around ⟨.upper 1, .s3⟩⟩, true),
       (⟨.vertex (.first (.crossShifted 0)), .around ⟨.upper 1, .s3⟩⟩, false),
       (⟨.vertex (.first (.crossShifted 0)), .around ⟨.upper 1, .s2⟩⟩, true)])
  | 2 => (.pentagon (.upper 0), ⟨.vertex (.first (.crossShifted 4)), .around ⟨.upper 0, .s2⟩⟩,
      [(⟨.vertex (.first (.crossShifted 4)), .around ⟨.upper 0, .s3⟩⟩, true),
       (⟨.vertex (.second (.upperRing 4)), .around ⟨.upper 0, .s3⟩⟩, false),
       (⟨.vertex (.second (.upperRing 4)), .around ⟨.upper 0, .s4⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 0)), .around ⟨.upper 0, .s4⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 0)), .around ⟨.upper 0, .s0⟩⟩, true),
       (⟨.vertex (.first (.upperRing 0)), .around ⟨.upper 0, .s0⟩⟩, false),
       (⟨.vertex (.first (.upperRing 0)), .around ⟨.upper 0, .s1⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 0)), .around ⟨.upper 0, .s1⟩⟩, false),
       (⟨.vertex (.first (.crossAligned 0)), .around ⟨.upper 0, .s2⟩⟩, true)])
  | 3 => (.hexagon (.beltUpper 0), ⟨.vertex (.second (.crossShifted 0)), .around ⟨.lower 0, .s2⟩⟩,
      [(⟨.vertex (.first (.crossShifted 0)), .around ⟨.upper 1, .s3⟩⟩, true),
       (⟨.vertex (.second (.upperRing 0)), .around ⟨.upper 1, .s3⟩⟩, false),
       (⟨.vertex (.first (.upperRing 0)), .around ⟨.upper 0, .s1⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 0)), .around ⟨.upper 0, .s1⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 0)), .around ⟨.lower 0, .s2⟩⟩, true)])
  | 4 => (.hexagon (.beltUpper 1), ⟨.vertex (.second (.crossShifted 1)), .around ⟨.lower 1, .s2⟩⟩,
      [(⟨.vertex (.first (.crossShifted 1)), .around ⟨.upper 2, .s3⟩⟩, true),
       (⟨.vertex (.second (.upperRing 1)), .around ⟨.upper 2, .s3⟩⟩, false),
       (⟨.vertex (.first (.upperRing 1)), .around ⟨.upper 1, .s1⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 1)), .around ⟨.upper 1, .s1⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 1)), .around ⟨.lower 1, .s2⟩⟩, true)])
  | 5 => (.hexagon (.beltLower 0), ⟨.vertex (.second (.lowerRing 0)), .around ⟨.lower 1, .s3⟩⟩,
      [(⟨.vertex (.first (.lowerRing 0)), .around ⟨.lower 0, .s1⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 0)), .around ⟨.lower 0, .s1⟩⟩, false),
       (⟨.vertex (.first (.crossShifted 0)), .around ⟨.upper 1, .s2⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 1)), .around ⟨.upper 1, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 1)), .around ⟨.lower 1, .s3⟩⟩, true)])
  | 6 => (.hexagon (.beltLower 4), ⟨.vertex (.first (.lowerRing 4)), .around ⟨.lower 4, .s1⟩⟩,
      [(⟨.vertex (.second (.lowerRing 4)), .around ⟨.lower 0, .s3⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 0)), .around ⟨.lower 0, .s3⟩⟩, false),
       (⟨.vertex (.first (.crossAligned 0)), .around ⟨.upper 0, .s2⟩⟩, true),
       (⟨.vertex (.first (.crossShifted 4)), .around ⟨.upper 0, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 4)), .around ⟨.lower 4, .s1⟩⟩, true)])
  | 7 => (.hexagon (.beltUpper 4), ⟨.vertex (.second (.crossAligned 4)), .around ⟨.lower 4, .s2⟩⟩,
      [(⟨.vertex (.first (.crossAligned 4)), .around ⟨.upper 4, .s1⟩⟩, true),
       (⟨.vertex (.first (.upperRing 4)), .around ⟨.upper 4, .s1⟩⟩, false),
       (⟨.vertex (.second (.upperRing 4)), .around ⟨.upper 0, .s3⟩⟩, true),
       (⟨.vertex (.first (.crossShifted 4)), .around ⟨.upper 0, .s3⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 4)), .around ⟨.lower 4, .s2⟩⟩, true)])
  | 8 => (.hexagon (.top 4), ⟨.vertex (.first (.upperRing 4)), .around ⟨.upper 4, .s0⟩⟩,
      [(⟨.vertex (.second (.upperRing 4)), .around ⟨.upper 0, .s4⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 0)), .around ⟨.upper 0, .s4⟩⟩, false),
       (⟨.vertex (.first (.northSpoke 0)), .around ⟨.north, .s4⟩⟩, true),
       (⟨.vertex (.first (.northSpoke 4)), .around ⟨.north, .s4⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 4)), .around ⟨.upper 4, .s0⟩⟩, true)])
  | 9 => (.pentagon (.lower 0), ⟨.vertex (.second (.southSpoke 0)), .around ⟨.lower 0, .s0⟩⟩,
      [(⟨.vertex (.second (.southSpoke 0)), .around ⟨.lower 0, .s4⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 4)), .around ⟨.lower 0, .s4⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 4)), .around ⟨.lower 0, .s3⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 0)), .around ⟨.lower 0, .s3⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 0)), .around ⟨.lower 0, .s2⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 0)), .around ⟨.lower 0, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 0)), .around ⟨.lower 0, .s1⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 0)), .around ⟨.lower 0, .s1⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 0)), .around ⟨.lower 0, .s0⟩⟩, true)])
  | 10 => (.pentagon (.lower 1), ⟨.vertex (.second (.southSpoke 1)), .around ⟨.lower 1, .s0⟩⟩,
      [(⟨.vertex (.second (.southSpoke 1)), .around ⟨.lower 1, .s4⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 0)), .around ⟨.lower 1, .s4⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 0)), .around ⟨.lower 1, .s3⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 1)), .around ⟨.lower 1, .s3⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 1)), .around ⟨.lower 1, .s2⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 1)), .around ⟨.lower 1, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 1)), .around ⟨.lower 1, .s1⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 1)), .around ⟨.lower 1, .s1⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 1)), .around ⟨.lower 1, .s0⟩⟩, true)])
  | 11 => (.pentagon (.lower 4), ⟨.vertex (.second (.southSpoke 4)), .around ⟨.lower 4, .s4⟩⟩,
      [(⟨.vertex (.second (.southSpoke 4)), .around ⟨.lower 4, .s0⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 4)), .around ⟨.lower 4, .s0⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 4)), .around ⟨.lower 4, .s1⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 4)), .around ⟨.lower 4, .s1⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 4)), .around ⟨.lower 4, .s2⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 4)), .around ⟨.lower 4, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 4)), .around ⟨.lower 4, .s3⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 3)), .around ⟨.lower 4, .s3⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 3)), .around ⟨.lower 4, .s4⟩⟩, true)])
  | 12 => (.pentagon (.upper 4), ⟨.vertex (.first (.crossShifted 3)), .around ⟨.upper 4, .s2⟩⟩,
      [(⟨.vertex (.first (.crossShifted 3)), .around ⟨.upper 4, .s3⟩⟩, true),
       (⟨.vertex (.second (.upperRing 3)), .around ⟨.upper 4, .s3⟩⟩, false),
       (⟨.vertex (.second (.upperRing 3)), .around ⟨.upper 4, .s4⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 4)), .around ⟨.upper 4, .s4⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 4)), .around ⟨.upper 4, .s0⟩⟩, true),
       (⟨.vertex (.first (.upperRing 4)), .around ⟨.upper 4, .s0⟩⟩, false),
       (⟨.vertex (.first (.upperRing 4)), .around ⟨.upper 4, .s1⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 4)), .around ⟨.upper 4, .s1⟩⟩, false),
       (⟨.vertex (.first (.crossAligned 4)), .around ⟨.upper 4, .s2⟩⟩, true)])
  | 13 => (.hexagon (.bottom 0), ⟨.vertex (.first (.southSpoke 1)), .around ⟨.south, .s0⟩⟩,
      [(⟨.vertex (.second (.southSpoke 1)), .around ⟨.lower 1, .s4⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 0)), .around ⟨.lower 1, .s4⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 0)), .around ⟨.lower 0, .s0⟩⟩, true),
       (⟨.vertex (.second (.southSpoke 0)), .around ⟨.lower 0, .s0⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 0)), .around ⟨.south, .s0⟩⟩, true)])
  | 14 => (.hexagon (.bottom 1), ⟨.vertex (.first (.southSpoke 2)), .around ⟨.south, .s1⟩⟩,
      [(⟨.vertex (.second (.southSpoke 2)), .around ⟨.lower 2, .s4⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 1)), .around ⟨.lower 2, .s4⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 1)), .around ⟨.lower 1, .s0⟩⟩, true),
       (⟨.vertex (.second (.southSpoke 1)), .around ⟨.lower 1, .s0⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 1)), .around ⟨.south, .s1⟩⟩, true)])
  | 15 => (.hexagon (.bottom 3), ⟨.vertex (.first (.southSpoke 3)), .around ⟨.south, .s3⟩⟩,
      [(⟨.vertex (.second (.southSpoke 3)), .around ⟨.lower 3, .s0⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 3)), .around ⟨.lower 3, .s0⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 3)), .around ⟨.lower 4, .s4⟩⟩, true),
       (⟨.vertex (.second (.southSpoke 4)), .around ⟨.lower 4, .s4⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 4)), .around ⟨.south, .s3⟩⟩, true)])
  | 16 => (.hexagon (.bottom 4), ⟨.vertex (.first (.southSpoke 4)), .around ⟨.south, .s4⟩⟩,
      [(⟨.vertex (.second (.southSpoke 4)), .around ⟨.lower 4, .s0⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 4)), .around ⟨.lower 4, .s0⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 4)), .around ⟨.lower 0, .s4⟩⟩, true),
       (⟨.vertex (.second (.southSpoke 0)), .around ⟨.lower 0, .s4⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 0)), .around ⟨.south, .s4⟩⟩, true)])
  | 17 => (.hexagon (.beltLower 3), ⟨.vertex (.first (.lowerRing 3)), .around ⟨.lower 3, .s1⟩⟩,
      [(⟨.vertex (.second (.lowerRing 3)), .around ⟨.lower 4, .s3⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 4)), .around ⟨.lower 4, .s3⟩⟩, false),
       (⟨.vertex (.first (.crossAligned 4)), .around ⟨.upper 4, .s2⟩⟩, true),
       (⟨.vertex (.first (.crossShifted 3)), .around ⟨.upper 4, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 3)), .around ⟨.lower 3, .s1⟩⟩, true)])
  | 18 => (.hexagon (.beltUpper 3), ⟨.vertex (.second (.crossShifted 3)), .around ⟨.lower 3, .s2⟩⟩,
      [(⟨.vertex (.first (.crossShifted 3)), .around ⟨.upper 4, .s3⟩⟩, true),
       (⟨.vertex (.second (.upperRing 3)), .around ⟨.upper 4, .s3⟩⟩, false),
       (⟨.vertex (.first (.upperRing 3)), .around ⟨.upper 3, .s1⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 3)), .around ⟨.upper 3, .s1⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 3)), .around ⟨.lower 3, .s2⟩⟩, true)])
  | 19 => (.hexagon (.top 1), ⟨.vertex (.second (.upperRing 1)), .around ⟨.upper 2, .s4⟩⟩,
      [(⟨.vertex (.first (.upperRing 1)), .around ⟨.upper 1, .s0⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 1)), .around ⟨.upper 1, .s0⟩⟩, false),
       (⟨.vertex (.first (.northSpoke 1)), .around ⟨.north, .s1⟩⟩, true),
       (⟨.vertex (.first (.northSpoke 2)), .around ⟨.north, .s1⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 2)), .around ⟨.upper 2, .s4⟩⟩, true)])
  | 20 => (.pentagon .south, ⟨.vertex (.first (.southSpoke 2)), .around ⟨.south, .s2⟩⟩,
      [(⟨.vertex (.first (.southSpoke 2)), .around ⟨.south, .s1⟩⟩, true),
       (⟨.vertex (.first (.southSpoke 1)), .around ⟨.south, .s1⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 1)), .around ⟨.south, .s0⟩⟩, true),
       (⟨.vertex (.first (.southSpoke 0)), .around ⟨.south, .s0⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 0)), .around ⟨.south, .s4⟩⟩, true),
       (⟨.vertex (.first (.southSpoke 4)), .around ⟨.south, .s4⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 4)), .around ⟨.south, .s3⟩⟩, true),
       (⟨.vertex (.first (.southSpoke 3)), .around ⟨.south, .s3⟩⟩, false),
       (⟨.vertex (.first (.southSpoke 3)), .around ⟨.south, .s2⟩⟩, true)])
  | 21 => (.pentagon (.lower 3), ⟨.vertex (.second (.southSpoke 3)), .around ⟨.lower 3, .s4⟩⟩,
      [(⟨.vertex (.second (.southSpoke 3)), .around ⟨.lower 3, .s0⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 3)), .around ⟨.lower 3, .s0⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 3)), .around ⟨.lower 3, .s1⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 3)), .around ⟨.lower 3, .s1⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 3)), .around ⟨.lower 3, .s2⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 3)), .around ⟨.lower 3, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 3)), .around ⟨.lower 3, .s3⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 2)), .around ⟨.lower 3, .s3⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 2)), .around ⟨.lower 3, .s4⟩⟩, true)])
  | 22 => (.pentagon (.upper 2), ⟨.vertex (.first (.crossAligned 2)), .around ⟨.upper 2, .s2⟩⟩,
      [(⟨.vertex (.first (.crossAligned 2)), .around ⟨.upper 2, .s1⟩⟩, true),
       (⟨.vertex (.first (.upperRing 2)), .around ⟨.upper 2, .s1⟩⟩, false),
       (⟨.vertex (.first (.upperRing 2)), .around ⟨.upper 2, .s0⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 2)), .around ⟨.upper 2, .s0⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 2)), .around ⟨.upper 2, .s4⟩⟩, true),
       (⟨.vertex (.second (.upperRing 1)), .around ⟨.upper 2, .s4⟩⟩, false),
       (⟨.vertex (.second (.upperRing 1)), .around ⟨.upper 2, .s3⟩⟩, true),
       (⟨.vertex (.first (.crossShifted 1)), .around ⟨.upper 2, .s3⟩⟩, false),
       (⟨.vertex (.first (.crossShifted 1)), .around ⟨.upper 2, .s2⟩⟩, true)])
  | 23 => (.hexagon (.bottom 2), ⟨.vertex (.second (.southSpoke 2)), .around ⟨.lower 2, .s0⟩⟩,
      [(⟨.vertex (.first (.southSpoke 2)), .around ⟨.south, .s2⟩⟩, true),
       (⟨.vertex (.first (.southSpoke 3)), .around ⟨.south, .s2⟩⟩, false),
       (⟨.vertex (.second (.southSpoke 3)), .around ⟨.lower 3, .s4⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 2)), .around ⟨.lower 3, .s4⟩⟩, false),
       (⟨.vertex (.first (.lowerRing 2)), .around ⟨.lower 2, .s0⟩⟩, true)])
  | 24 => (.hexagon (.beltUpper 2), ⟨.vertex (.second (.crossShifted 2)), .around ⟨.lower 2, .s2⟩⟩,
      [(⟨.vertex (.first (.crossShifted 2)), .around ⟨.upper 3, .s3⟩⟩, true),
       (⟨.vertex (.second (.upperRing 2)), .around ⟨.upper 3, .s3⟩⟩, false),
       (⟨.vertex (.first (.upperRing 2)), .around ⟨.upper 2, .s1⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 2)), .around ⟨.upper 2, .s1⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 2)), .around ⟨.lower 2, .s2⟩⟩, true)])
  | 25 => (.hexagon (.beltLower 1), ⟨.vertex (.second (.lowerRing 1)), .around ⟨.lower 2, .s3⟩⟩,
      [(⟨.vertex (.first (.lowerRing 1)), .around ⟨.lower 1, .s1⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 1)), .around ⟨.lower 1, .s1⟩⟩, false),
       (⟨.vertex (.first (.crossShifted 1)), .around ⟨.upper 2, .s2⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 2)), .around ⟨.upper 2, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 2)), .around ⟨.lower 2, .s3⟩⟩, true)])
  | 26 => (.pentagon (.lower 2), ⟨.vertex (.first (.lowerRing 2)), .around ⟨.lower 2, .s1⟩⟩,
      [(⟨.vertex (.first (.lowerRing 2)), .around ⟨.lower 2, .s0⟩⟩, true),
       (⟨.vertex (.second (.southSpoke 2)), .around ⟨.lower 2, .s0⟩⟩, false),
       (⟨.vertex (.second (.southSpoke 2)), .around ⟨.lower 2, .s4⟩⟩, true),
       (⟨.vertex (.second (.lowerRing 1)), .around ⟨.lower 2, .s4⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 1)), .around ⟨.lower 2, .s3⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 2)), .around ⟨.lower 2, .s3⟩⟩, false),
       (⟨.vertex (.second (.crossAligned 2)), .around ⟨.lower 2, .s2⟩⟩, true),
       (⟨.vertex (.second (.crossShifted 2)), .around ⟨.lower 2, .s2⟩⟩, false),
       (⟨.vertex (.second (.crossShifted 2)), .around ⟨.lower 2, .s1⟩⟩, true)])
  | 27 => (.hexagon (.top 3), ⟨.vertex (.first (.upperRing 3)), .around ⟨.upper 3, .s0⟩⟩,
      [(⟨.vertex (.second (.upperRing 3)), .around ⟨.upper 4, .s4⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 4)), .around ⟨.upper 4, .s4⟩⟩, false),
       (⟨.vertex (.first (.northSpoke 4)), .around ⟨.north, .s3⟩⟩, true),
       (⟨.vertex (.first (.northSpoke 3)), .around ⟨.north, .s3⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 3)), .around ⟨.upper 3, .s0⟩⟩, true)])
  | 28 => (.hexagon (.beltLower 2), ⟨.vertex (.first (.crossShifted 2)), .around ⟨.upper 3, .s2⟩⟩,
      [(⟨.vertex (.second (.crossShifted 2)), .around ⟨.lower 2, .s1⟩⟩, true),
       (⟨.vertex (.first (.lowerRing 2)), .around ⟨.lower 2, .s1⟩⟩, false),
       (⟨.vertex (.second (.lowerRing 2)), .around ⟨.lower 3, .s3⟩⟩, true),
       (⟨.vertex (.second (.crossAligned 3)), .around ⟨.lower 3, .s3⟩⟩, false),
       (⟨.vertex (.first (.crossAligned 3)), .around ⟨.upper 3, .s2⟩⟩, true)])
  | 29 => (.pentagon (.upper 3), ⟨.vertex (.second (.upperRing 2)), .around ⟨.upper 3, .s4⟩⟩,
      [(⟨.vertex (.second (.upperRing 2)), .around ⟨.upper 3, .s3⟩⟩, true),
       (⟨.vertex (.first (.crossShifted 2)), .around ⟨.upper 3, .s3⟩⟩, false),
       (⟨.vertex (.first (.crossShifted 2)), .around ⟨.upper 3, .s2⟩⟩, true),
       (⟨.vertex (.first (.crossAligned 3)), .around ⟨.upper 3, .s2⟩⟩, false),
       (⟨.vertex (.first (.crossAligned 3)), .around ⟨.upper 3, .s1⟩⟩, true),
       (⟨.vertex (.first (.upperRing 3)), .around ⟨.upper 3, .s1⟩⟩, false),
       (⟨.vertex (.first (.upperRing 3)), .around ⟨.upper 3, .s0⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 3)), .around ⟨.upper 3, .s0⟩⟩, false),
       (⟨.vertex (.second (.northSpoke 3)), .around ⟨.upper 3, .s4⟩⟩, true)])
  | _ => (.hexagon (.top 2), ⟨.vertex (.first (.northSpoke 3)), .around ⟨.north, .s2⟩⟩,
      [(⟨.vertex (.second (.northSpoke 3)), .around ⟨.upper 3, .s4⟩⟩, true),
       (⟨.vertex (.second (.upperRing 2)), .around ⟨.upper 3, .s4⟩⟩, false),
       (⟨.vertex (.first (.upperRing 2)), .around ⟨.upper 2, .s0⟩⟩, true),
       (⟨.vertex (.second (.northSpoke 2)), .around ⟨.upper 2, .s0⟩⟩, false),
       (⟨.vertex (.first (.northSpoke 2)), .around ⟨.north, .s2⟩⟩, true)])

def selectedV662Face (i : Fin 31) : Polygon := (selectedV662Data i).1

def selectedV662PivotLabel (i : Fin 31) : SelectedV662Label :=
  (selectedV662Data i).2.1

def selectedV662Word (i : Fin 31) : List SelectedV662Oriented :=
  (selectedV662Data i).2.2

def selectedV662OnFace (f : Polygon) (t : SelectedV662Label) : Bool :=
  match t.2 with
  | .cross _ => false
  | .around a => decide (f = faceAt (.around a) false ∨ f = faceAt (.around a) true)

def selectedV662FaceArms (f : Polygon) : Finset SelectedV662Label :=
  selectedV661VertexArms.filter (fun t => selectedV662OnFace f t = true)

def selectedV662OtherArms (i : Fin 31) : Finset SelectedV662Label :=
  (selectedV662FaceArms (selectedV662Face i)).erase (selectedV662PivotLabel i)

def selectedV662EarlierArms (i : Fin 31) : Finset SelectedV662Label :=
  ((Finset.univ : Finset (Fin 31)).filter (fun j => j.val < i.val)).image
    selectedV662PivotLabel

theorem selectedV662FaceCount :
    ∀ f : Polygon, (selectedV662FaceArms f).card =
      (match f with | .pentagon _ => 10 | .hexagon _ => 6) := by decide

theorem selectedV662Faces :
    (Finset.univ : Finset (Fin 31)).image selectedV662Face =
      (Finset.univ : Finset Polygon).erase (.pentagon .north) := by decide

theorem selectedV662PivotCover :
    (Finset.univ : Finset (Fin 31)).image selectedV662PivotLabel =
      selectedV661VertexCycles := by decide

theorem selectedV662PivotMem :
    ∀ i : Fin 31, selectedV662PivotLabel i ∈ selectedV661VertexCycles := by decide

theorem selectedV662PivotOnFace :
    ∀ i : Fin 31, selectedV662PivotLabel i ∈ selectedV662FaceArms
      (selectedV662Face i) := by decide

theorem selectedV662Earlier :
    ∀ i : Fin 31, selectedV662OtherArms i ⊆
      selectedV660TreeArms ∪ selectedV662EarlierArms i := by decide

theorem selectedV662OtherSubset :
    ∀ i : Fin 31, selectedV662OtherArms i ⊆ selectedV659Arms selectedV660Anchor := by
  decide

theorem selectedV662WordExact :
    ∀ i : Fin 31, ((selectedV662Word i).map Prod.fst).toFinset =
      selectedV662OtherArms i ∧ ((selectedV662Word i).map Prod.fst).Nodup := by
  decide

def selectedV662From (l : SelectedV662Oriented) : Edge :=
  if l.2 then selectedV660AnchorEdge l.1.1 else l.1.2

def selectedV662To (l : SelectedV662Oriented) : Edge :=
  if l.2 then l.1.2 else selectedV660AnchorEdge l.1.1

def selectedV662WalkOK (A : Finset SelectedV662Label) (e g : Edge) :
    List SelectedV662Oriented → Prop
  | [] => e = g
  | l :: ls => l.1 ∈ A ∧ e = selectedV662From l ∧
      selectedV662WalkOK A (selectedV662To l) g ls

instance selectedV662WalkOKDec (A : Finset SelectedV662Label) (e g : Edge)
    (ls : List SelectedV662Oriented) : Decidable (selectedV662WalkOK A e g ls) := by
  induction ls generalizing e with
  | nil =>
    change Decidable (e = g)
    infer_instance
  | cons l ls ih =>
    change Decidable (l.1 ∈ A ∧ e = selectedV662From l ∧
      selectedV662WalkOK A (selectedV662To l) g ls)
    letI := ih (selectedV662To l)
    infer_instance

theorem selectedV662WalkChecked :
    ∀ i : Fin 31, selectedV662WalkOK (selectedV662OtherArms i)
      (selectedV660AnchorEdge (selectedV662PivotLabel i).1)
      (selectedV662PivotLabel i).2 (selectedV662Word i) := by decide

def selectedV662PivotArm (i : Fin 31) : SelectedV659ArmIndex selectedV660Anchor :=
  ⟨selectedV662PivotLabel i,
    (Finset.mem_sdiff.mp (Finset.mem_filter.mp (selectedV662PivotMem i)).1).1⟩

def selectedV662WalkLink (l : SelectedV662Oriented)
    (h : l.1 ∈ selectedV659Arms selectedV660Anchor) :
    SelectedV660Link (selectedV662From l) (selectedV662To l) := by
  let t : SelectedV659ArmIndex selectedV660Anchor := ⟨l.1, h⟩
  cases hd : l.2 with
  | false =>
    exact .inr ⟨t, by simp [selectedV662From, hd, t], by
      simp [selectedV662To, hd, t, selectedV660Anchor]⟩
  | true =>
    exact .inl ⟨t, by simp [selectedV662From, hd, t, selectedV660Anchor], by
      simp [selectedV662To, hd, t]⟩

def selectedV662WalkLinkLabelExportStatement : Prop :=
  ∀ (l : SelectedV662Oriented)
    (h : l.1 ∈ selectedV659Arms selectedV660Anchor),
    (selectedV660LinkArm (selectedV662WalkLink l h)).val = l.1

theorem selectedV662WalkLinkLabel : selectedV662WalkLinkLabelExportStatement := by
  change (∀ (l : SelectedV662Oriented)
    (h : l.1 ∈ selectedV659Arms selectedV660Anchor),
    (selectedV660LinkArm (selectedV662WalkLink l h)).val = l.1)
  intro l h
  rcases l with ⟨t, d⟩
  cases d <;> rfl

inductive SelectedV662Chain (A : Finset SelectedV662Label) : Edge → Edge → Type where
  | nil (e : Edge) : SelectedV662Chain A e e
  | cons {e g k : Edge} (L : SelectedV660Link e g)
      (h : (selectedV660LinkArm L).val ∈ A)
      (tail : SelectedV662Chain A g k) : SelectedV662Chain A e k

def selectedV662ChainPath {A : Finset SelectedV662Label} {e g : Edge}
    (p : SelectedV662Chain A e g) : Quiver.Path e g :=
  match p with
  | .nil _ => .nil
  | .cons L _ tail => (selectedV660LinkPath L).comp (selectedV662ChainPath tail)

def selectedV662WalkChain (A : Finset SelectedV662Label)
    (hA : A ⊆ selectedV659Arms selectedV660Anchor)
    (e g : Edge) (ls : List SelectedV662Oriented)
    (h : selectedV662WalkOK A e g ls) : SelectedV662Chain A e g := by
  induction ls generalizing e with
  | nil =>
    change e = g at h
    subst g
    exact .nil e
  | cons l ls ih =>
    change l.1 ∈ A ∧ e = selectedV662From l ∧
      selectedV662WalkOK A (selectedV662To l) g ls at h
    obtain ⟨hm, he, ht⟩ := h
    subst e
    let L := selectedV662WalkLink l (hA hm)
    exact .cons L (by
      change (selectedV660LinkArm (selectedV662WalkLink l (hA hm))).val ∈ A
      rw [selectedV662WalkLinkLabel]
      exact hm) (ih (selectedV662To l) ht)

def selectedV662BoundaryChain (i : Fin 31) :
    SelectedV662Chain (selectedV662OtherArms i)
      (selectedV660Anchor (selectedV662PivotArm i).val.1).1
      (selectedV662PivotArm i).val.2 :=
  selectedV662WalkChain (selectedV662OtherArms i) (selectedV662OtherSubset i)
    _ _ (selectedV662Word i) (selectedV662WalkChecked i)

variable {a b : Fin 9}

/-- Root equation for either orientation of a known arm. Reverse actual
traversal is related to its formal inverse only using site coherence. -/
theorem selectedV662LinkRoot (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool)
    (H : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    {e g : Edge} (L : SelectedV660Link e g)
    (K : selectedV660ArmEquation w S R x i j (selectedV660LinkArm L)) :
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV660LinkPath L))) (selectedV621RealizeFour x i j (R g)))
      (selectedV621RealizeFour x i j (R e))) := by
  rcases L with ⟨t, he, hg⟩ | ⟨t, he, hg⟩
  · subst e
    subst g
    exact K
  · subst e
    subst g
    let F := selectedV621RealizeFour x i j (selectedV656NPathFour w S
      (selectedV659ArmPath selectedV660Anchor t.val.1 t.val.2
        (selectedV659ArmTarget selectedV660Anchor t)))
    let W := selectedV656NSwap (selectedV660ArmWitness t)
    let D := selectedV621RealizeFour x i j (S _ _ W)
    let B := selectedV621RealizeFour x i j (selectedV656NPathFour w S (.cons .nil W))
    let P := selectedV621RealizeFour x i j (R (selectedV660Anchor t.val.1).1)
    let Q := selectedV621RealizeFour x i j (R t.val.2)
    obtain ⟨v⟩ := H ⟨t.val.2, (selectedV660Anchor t.val.1).1, W⟩
    change NativeV621Five (.trans F D)
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath selectedV660Anchor t.val.1 (selectedV660Anchor t.val.1).1
          (selectedV660Anchor t.val.1).2))) at v
    rw [selectedV659ArmPathSelf] at v
    have u : NativeV621Five (.trans F B)
        (.ident (selectedV613Realize x i j (w (selectedV660Anchor t.val.1).1))) :=
      .trans (.vcomp (.refl F) (.vLeft D)) v
    have inv : NativeV621Five B (.reverse F) :=
      .trans (.symm (.vLeft B))
        (.trans (.vcomp (.symm (.vInvLeft F)) (.refl B))
          (.trans (.vAssoc (.reverse F) F B)
            (.trans (.vcomp (.refl (.reverse F)) u) (.vRight (.reverse F)))))
    obtain ⟨k⟩ := K
    change NativeV621Five (.trans F Q) P at k
    exact ⟨.trans (.vcomp inv (.symm k))
      (.trans (.symm (.vAssoc (.reverse F) F Q))
        (.trans (.vcomp (.vInvLeft F) (.refl Q)) (.vLeft Q)))⟩

/-- Propagate along a chain of already certified arm equations. -/
theorem selectedV662ChainRoot (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (R : SelectedV657Potential w (w selectedV660Root))
    (x : Edge) (i j : Bool)
    (H : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (A : Finset SelectedV662Label)
    (K : ∀ t : SelectedV659ArmIndex selectedV660Anchor, t.val ∈ A →
      selectedV660ArmEquation w S R x i j t)
    {e g : Edge} (p : SelectedV662Chain A e g) :
    Nonempty (NativeV621Five
      (.trans (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV662ChainPath p))) (selectedV621RealizeFour x i j (R g)))
      (selectedV621RealizeFour x i j (R e))) := by
  induction p with
  | nil _ => exact ⟨.vLeft _⟩
  | @cons e g k L h tail ih =>
    obtain ⟨q⟩ := ih
    obtain ⟨r⟩ := selectedV662LinkRoot w S R x i j H L
      (K (selectedV660LinkArm L) h)
    let P := selectedV621RealizeFour x i j (selectedV656NPathFour w S
      (selectedV660LinkPath L))
    let Q := selectedV621RealizeFour x i j (selectedV656NPathFour w S
      (selectedV662ChainPath tail))
    let T := selectedV621RealizeFour x i j (R k)
    exact ⟨.trans (.vcomp (selectedV656NAppendFive w S
      (selectedV660LinkPath L) (selectedV662ChainPath tail) x i j) (.refl T))
      (.trans (.vAssoc P Q T) (.trans (.vcomp (.refl P) q) r))⟩

/-- A face relation compares its pivot with the full complementary
expanded boundary, not with a root path. -/
def SelectedV662FaceCheck (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) : Prop :=
  ∀ k : Fin 31,
    let t := selectedV662PivotArm k
    Nonempty (NativeV621Five
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV659ArmPath selectedV660Anchor t.val.1 t.val.2
          (selectedV659ArmTarget selectedV660Anchor t))))
      (selectedV621RealizeFour x i j (selectedV656NPathFour w S
        (selectedV662ChainPath (selectedV662BoundaryChain k)))))

theorem selectedV662PivotEquation (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (B : SelectedV662FaceCheck w S x i j) (k : Fin 31)
    (H : ∀ l : Fin 31, l.val < k.val →
      selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j
        (selectedV662PivotArm l)) :
    selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j
      (selectedV662PivotArm k) := by
  have K : ∀ t : SelectedV659ArmIndex selectedV660Anchor,
      t.val ∈ selectedV662OtherArms k →
      selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j t := by
    intro t ht
    rcases Finset.mem_union.mp (selectedV662Earlier k ht) with ht | ht
    · exact selectedV660TreeArmEquation w S x i j L t ht
    · obtain ⟨l, hl, hlabel⟩ := Finset.mem_image.mp ht
      have heq : selectedV662PivotArm l = t := Subtype.ext hlabel
      rw [← heq]
      exact H l (Finset.mem_filter.mp hl).2
  obtain ⟨q⟩ := selectedV662ChainRoot w S (selectedV660TreePotential w S) x i j L
    (selectedV662OtherArms k) K (selectedV662BoundaryChain k)
  obtain ⟨r⟩ := B k
  exact ⟨.trans (.vcomp r (.refl _)) q⟩

theorem selectedV662VertexOfFaces (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (L : SelectedV659SiteCoherence w S selectedV660Anchor x i j)
    (B : SelectedV662FaceCheck w S x i j) :
    SelectedV661VertexCheck w S x i j := by
  have all : ∀ n : Nat, ∀ k : Fin 31, k.val < n →
      selectedV660ArmEquation w S (selectedV660TreePotential w S) x i j
        (selectedV662PivotArm k) := by
    intro n
    induction n with
    | zero => intro k hk; omega
    | succ n ih =>
      intro k hk
      by_cases h : k.val < n
      · exact ih k h
      · exact selectedV662PivotEquation w S x i j L B k
          (fun l hl => ih l (by omega))
  intro t hv
  have hm : t.val ∈ selectedV661VertexCycles := Finset.mem_filter.mpr ⟨t.property, hv⟩
  rw [← selectedV662PivotCover] at hm
  obtain ⟨k, _, he⟩ := Finset.mem_image.mp hm
  have heq : selectedV662PivotArm k = selectedV660CycleArm t := Subtype.ext he
  rw [← heq]
  exact all 31 k k.isLt

theorem selectedV662FacesOfPath (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (H : SelectedV658PathIndependent w S x i j) :
    SelectedV662FaceCheck w S x i j := by
  intro k
  exact H _ _ _ _

theorem selectedV662FaceBoundary_iff (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool) :
    (SelectedV659SiteCoherence w S selectedV660Anchor x i j ∧
      SelectedV661FaceComparison w S x i j ∧ SelectedV662FaceCheck w S x i j) ↔
      SelectedV658PathIndependent w S x i j := by
  constructor
  · rintro ⟨L, B, F⟩
    exact (selectedV661FaceHolonomy_iff w S x i j).1
      ⟨L, B, selectedV662VertexOfFaces w S x i j L F⟩
  · intro H
    have K := (selectedV661FaceHolonomy_iff w S x i j).2 H
    exact ⟨K.1, K.2.1, selectedV662FacesOfPath w S x i j H⟩

theorem selectedV662FaceBoundaryObstruction (w : Edge → SelectedV613Three a b)
    (S : SelectedV656NStepData w) (x : Edge) (i j : Bool)
    (H : ¬ SelectedV662FaceCheck w S x i j) :
    ¬ SelectedV658PathIndependent w S x i j :=
  fun h => H (selectedV662FacesOfPath w S x i j h)

#print axioms SelectedV662Label
#print axioms SelectedV662Oriented
#print axioms selectedV662Data
#print axioms selectedV662Face
#print axioms selectedV662PivotLabel
#print axioms selectedV662Word
#print axioms selectedV662OnFace
#print axioms selectedV662FaceArms
#print axioms selectedV662OtherArms
#print axioms selectedV662EarlierArms
#print axioms selectedV662FaceCount
#print axioms selectedV662Faces
#print axioms selectedV662PivotCover
#print axioms selectedV662PivotMem
#print axioms selectedV662PivotOnFace
#print axioms selectedV662Earlier
#print axioms selectedV662OtherSubset
#print axioms selectedV662WordExact
#print axioms selectedV662From
#print axioms selectedV662To
#print axioms selectedV662WalkOK
#print axioms selectedV662WalkOKDec
#print axioms selectedV662WalkChecked
#print axioms selectedV662PivotArm
#print axioms selectedV662WalkLink
#print axioms selectedV662WalkLinkLabelExportStatement
#print axioms selectedV662WalkLinkLabel
#print axioms SelectedV662Chain
#print axioms selectedV662ChainPath
#print axioms selectedV662WalkChain
#print axioms selectedV662BoundaryChain
#print axioms selectedV662LinkRoot
#print axioms selectedV662ChainRoot
#print axioms SelectedV662FaceCheck
#print axioms selectedV662PivotEquation
#print axioms selectedV662VertexOfFaces
#print axioms selectedV662FacesOfPath
#print axioms selectedV662FaceBoundary_iff
#print axioms selectedV662FaceBoundaryObstruction

end
end KUOS.Architecture.QiC60SharedEdgeV662
