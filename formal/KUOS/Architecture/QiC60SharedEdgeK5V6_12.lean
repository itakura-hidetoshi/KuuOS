import KUOS.Architecture.QiC60SharedEdgeWitnessDiagramV6_11
import Kuu.F112.PolygonNativeF55P94DK5TypedHorizontalPeifferInterchange

/-!
Qi v6.12 R1: specialize the original five-stage K5 to genuine shared-edge
flags. Five consecutive histories are supported at the physical shared-edge
anchor. Neither all-sector transport nor equality of raw four-cell witnesses
is asserted. The old word-faithful descent obstruction is retained.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV612
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV610
open KUOS.Architecture.QiC60SharedEdgeV611
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 8000000
noncomputable section

def selectedV612Stage (e : Edge) (i j : Bool) (k : Fin 5) :
    KuuNativeF45Tree (faceAt e j) 1 1
      (selectedV611First e i j k.val) (selectedV611Second e i j k.val)
      (selectedV611First e i j (k.val + 1)) (selectedV611Second e i j (k.val + 1)) :=
  .leaf (selectedV610Anchor e j)
    (if k.val % 2 = 0 then .firstAxisFirst else .secondAxisFirst)
    ((KuuNativeAxisTrace.insertNilOnce (selectedV611CommonFirst k.val)).map
      (selectedV611Flag e i j))
    ((KuuNativeAxisTrace.insertNilOnce (selectedV611CommonSecond k.val)).map
      (selectedV611Flag e i j))

theorem selectedV612Stage_restrict (e : Edge) (i j : Bool) (k : Fin 4) :
    selectedV612Stage e i j ⟨k.val, Nat.lt_trans k.isLt (by decide : 4 < 5)⟩ =
      selectedV611Stage e i j k := rfl

def selectedV612Vertex (e : Edge) (i j : Bool) (v : Fin 14) :=
  nativeK5TypedVertex
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4) v

theorem selectedV612Vertex_support (e : Edge) (i j : Bool) (v : Fin 14) :
    (selectedV612Vertex e i j v).2.2.sectors =
      List.replicate 5 (selectedV610Anchor e j) := by
  unfold selectedV612Vertex
  rw [nativeK5TypedVertex_sectors]
  rfl

theorem selectedV612Vertex_physicalSupport (e : Edge) (i j : Bool) (v : Fin 14) :
    ∀ k ∈ (selectedV612Vertex e i j v).2.2.sectors,
      cyclicBoundaryEdge (faceAt e j) k.1.val = e := by
  rw [selectedV612Vertex_support]
  intro k hk
  have h : k = selectedV610Anchor e j := (List.mem_replicate.mp hk).2
  rw [h]
  exact selectedV610Anchor_edge e j

def selectedV612Edge (e : Edge) (i j : Bool) (v : Fin 21) :=
  nativeK5TypedEdgeRoute
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4) v

theorem selectedV612Edge_rotationCount (e : Edge) (i j : Bool) (v : Fin 21) :
    (selectedV612Edge e i j v).rotationCount = 1 :=
  nativeK5TypedEdgeRoute_rotationCount
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4) v

def selectedV612Route (e : Edge) (i j : Bool) (v : Fin 9) :=
  nativeK5TypedGlobalF54Route
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4) v

def selectedV612Face (e : Edge) (i j : Bool) (tag : NativeK5FaceTag) :=
  nativeK5AnchoredFace
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4) tag

def selectedV612Cycle (e : Edge) (i j : Bool) :=
  nativeK5NineReorientedExtendedCycle
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

theorem selectedV612N (e : Edge) (i j : Bool) :
    nativeK5NaturalityCount (selectedV612Cycle e i j).p94cGroupWord = 3 :=
  nativeK5NineReorientedExtendedCycle_NCount_three
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

theorem selectedV612Shadow (e : Edge) (i j : Bool) :
    nativeF55P94CWordToShadow (selectedV612Cycle e i j).p94cGroupWord = 0 :=
  nativeK5NineReorientedExtendedCycle_shadow_zero
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

theorem selectedV612Word (e : Edge) (i j : Bool) :
    (selectedV612Cycle e i j).p94cGroupWord = nativeK5UniversalReorientedWord := by
  unfold selectedV612Cycle
  rw [nativeK5NineReorientedExtendedCycle_word, nativeK5NineReorientedWord_universal]

theorem selectedV612BothWords (e : Edge) (i : Bool) :
    (selectedV612Cycle e i false).p94cGroupWord =
      (selectedV612Cycle e i true).p94cGroupWord :=
  (selectedV612Word e i false).trans (selectedV612Word e i true).symm

def selectedV612Identity (e : Edge) (i j : Bool) :=
  nativeK5ReorientedStructuralIdentity
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

def selectedV612Pentagonator (e : Edge) (i j : Bool) :=
  nativeK5ReorientedTypedFourCell
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

theorem selectedV612IntegerN_ne (e : Edge) (i j : Bool) :
    nativeK5NaturalityCount (selectedV612Cycle e i j).p94cGroupWord ≠
      nativeK5NaturalityCount (selectedV612Identity e i j).p94cGroupWord :=
  nativeK5ReorientedTypedFourCell_integerN_ne
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

theorem selectedV612ModThree (e : Edge) (i j : Bool) :
    nativeK5NaturalityCountModThree (selectedV612Cycle e i j).p94cGroupWord =
      nativeK5NaturalityCountModThree (selectedV612Identity e i j).p94cGroupWord :=
  (selectedV612Pentagonator e i j).modThree_sound

theorem selectedV612HistoricalN (e : Edge) (i j : Bool) :
    nativeK5NaturalityCount
      (nativeK5GraphShellingWord
        (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)) = 1 :=
  nativeK5GraphShellingWord_NCount_one
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4)

theorem selectedV612NoOld (e : Edge) (i j : Bool)
    (u v : NativeF55P92AssocComparison (faceAt e j)
      (selectedV612Route e i j 0) (selectedV612Route e i j 0))
    (hu : u.p94cGroupWord = (selectedV612Cycle e i j).p94cGroupWord)
    (hv : v.p94cGroupWord = (selectedV612Identity e i j).p94cGroupWord) :
    ¬ Nonempty (NativeF55P94CGroupFourCell u v) :=
  nativeK5IndependentPentagonator_no_oldWordFaithfulFourCell
    (selectedV612Stage e i j 0)
    (selectedV612Stage e i j 1)
    (selectedV612Stage e i j 2)
    (selectedV612Stage e i j 3)
    (selectedV612Stage e i j 4) u v hu hv

theorem selectedV612Peiffer (e : Edge) (i j : Bool) :
    ((selectedV612Pentagonator e i j).horizontalViaTarget
      (selectedV612Pentagonator e i j)).toUniversalPeifferRelator =
    ((selectedV612Pentagonator e i j).horizontalViaSource
      (selectedV612Pentagonator e i j)).toUniversalPeifferRelator :=
  NativeK5StructuralFourCell.horizontalPeifferCoherence
    (selectedV612Pentagonator e i j) (selectedV612Pentagonator e i j)

theorem selectedV612BothRelators (e : Edge) (i : Bool) :
    (selectedV612Pentagonator e i false).toUniversalPeifferRelator =
      (selectedV612Pentagonator e i true).toUniversalPeifferRelator := by
  apply Subtype.ext
  change (selectedV612Cycle e i false).p94cGroupWord - 0 =
    (selectedV612Cycle e i true).p94cGroupWord - 0
  rw [selectedV612BothWords]

#print axioms selectedV612Stage
#print axioms selectedV612Stage_restrict
#print axioms selectedV612Vertex
#print axioms selectedV612Vertex_support
#print axioms selectedV612Vertex_physicalSupport
#print axioms selectedV612Edge
#print axioms selectedV612Edge_rotationCount
#print axioms selectedV612Route
#print axioms selectedV612Face
#print axioms selectedV612Cycle
#print axioms selectedV612N
#print axioms selectedV612Shadow
#print axioms selectedV612Word
#print axioms selectedV612BothWords
#print axioms selectedV612Identity
#print axioms selectedV612Pentagonator
#print axioms selectedV612IntegerN_ne
#print axioms selectedV612ModThree
#print axioms selectedV612HistoricalN
#print axioms selectedV612NoOld
#print axioms selectedV612Peiffer
#print axioms selectedV612BothRelators

end
end KUOS.Architecture.QiC60SharedEdgeV612
