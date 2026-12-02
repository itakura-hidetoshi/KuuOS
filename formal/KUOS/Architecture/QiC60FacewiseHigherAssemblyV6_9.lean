import KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8
import Kuu.F112.PolygonNativeF55P89StrictHorizontalCategory
import Kuu.F112.PolygonNativeF55P93FourQuotientStrictInterchange

/-!
Qi v6.09 R3: actual face-indexed F45/F54/F55 local witness categories.
Every physical face and every genuine boundary-sector anchor receives
two distinct real incidence-path block axes and four cyclically indexed
native F45 refinements. The P89 and P93 local 3-Hom categories use
actual Type-valued four-cell witnesses, never equality of shadows.
Every hexagon has an additional six-sector disjoint rotation square.
This is a local family, not a global strict 3-category or a proof that
different face fibres descend on their common edges.
-/

namespace KUOS.Architecture.QiC60FacewiseV609
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60IncidenceV608Core
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

/-- Rotate a real boundary sector by an arbitrary finite offset.
The modulus is the actual five/six-sided polygon boundary. -/
def selectedV609Sector (p : Polygon) (i : PolygonBoundarySector p)
    (k : Nat) : PolygonBoundarySector p :=
  let j := (i.1.val + k) % polygonSideCount p
  have hj : j < polygonSideCount p :=
    Nat.mod_lt _ (by cases p <;> simp [polygonSideCount])
  ⟨⟨j, Nat.lt_of_lt_of_le hj (by cases p <;> simp [polygonSideCount])⟩, hj⟩

theorem selectedV609Sector_zero (p : Polygon) (i : PolygonBoundarySector p) :
    selectedV609Sector p i 0 = i := by
  apply Subtype.ext
  apply Fin.ext
  change (i.1.val + 0) % polygonSideCount p = i.1.val
  rw [Nat.add_zero, Nat.mod_eq_of_lt i.2]

theorem selectedV609SectorIncidence_transport (p : Polygon)
    (i : PolygonBoundarySector p) :
    selectedV608SiteEquiv (Site.edge (cyclicBoundaryEdge p i.1.val)) ≤
      selectedV608SiteEquiv (Site.face p) :=
  (selectedV608Incidence_iff _ _).mp (cyclicBoundarySide_real p i.1 i.2).2.1

/-- Exact native block histories, with independent two-leg and one-leg
origins at the selected genuine physical sector. -/
def selectedV609First (p : Polygon) (i : PolygonBoundarySector p) :
    Nat → KuuNativeBlocks
      (Site.vertex (cyclicBoundaryDart p i.1.val)) (Site.face p)
  | 0 => (canonicalPolygonNativeDualAxisFrame p i).firstAxis
  | n + 1 => .snoc (selectedV609First p i n) (KuuNativePath.nil _)

def selectedV609Second (p : Polygon) (i : PolygonBoundarySector p) :
    Nat → KuuNativeBlocks
      (Site.vertex (cyclicBoundaryDart p i.1.val)) (Site.face p)
  | 0 => (canonicalPolygonNativeDualAxisFrame p i).secondAxis
  | n + 1 => .snoc (selectedV609Second p i n) (KuuNativePath.nil _)

theorem selectedV609FrameDistinct (p : Polygon) (i : PolygonBoundarySector p) :
    selectedV609First p i 0 ≠ selectedV609Second p i 0 :=
  canonicalPolygonNativeDualAxisFrame_distinct p i

def selectedV609Stage (p : Polygon) (i : PolygonBoundarySector p) (j : Fin 4) :
    KuuNativeF45Tree p 1 1
      (selectedV609First p i j.val) (selectedV609Second p i j.val)
      (selectedV609First p i (j.val + 1)) (selectedV609Second p i (j.val + 1)) :=
  .leaf (selectedV609Sector p i j.val)
    (if j.val % 2 = 0 then .firstAxisFirst else .secondAxisFirst)
    (KuuNativeAxisTrace.insertNilOnce _) (KuuNativeAxisTrace.insertNilOnce _)

def selectedV609Start (p : Polygon) (i : PolygonBoundarySector p) :=
  KuuNativeF45Tree.pentagon0 (selectedV609Stage p i 0)
    (selectedV609Stage p i 1) (selectedV609Stage p i 2) (selectedV609Stage p i 3)

def selectedV609Finish (p : Polygon) (i : PolygonBoundarySector p) :=
  KuuNativeF45Tree.pentagon3 (selectedV609Stage p i 0)
    (selectedV609Stage p i 1) (selectedV609Stage p i 2) (selectedV609Stage p i 3)

theorem selectedV609SectorLabels (p : Polygon) (i : PolygonBoundarySector p) :
    (selectedV609Start p i).erasePhysical.erase.leaves =
      [selectedV609Sector p i 0, selectedV609Sector p i 1,
        selectedV609Sector p i 2, selectedV609Sector p i 3] := by
  rfl

theorem selectedV609Axes_preserved (p : Polygon) (i : PolygonBoundarySector p) :
    (selectedV609First p i 0).flatten = (selectedV609First p i 4).flatten ∧
      (selectedV609Second p i 0).flatten = (selectedV609Second p i 4).flatten :=
  (selectedV609Start p i).axis_flatten_preserved

def selectedV609Long (p : Polygon) (i : PolygonBoundarySector p) :=
  KuuNativeF45Tree.DepthRotationRoute.pentagonLong (selectedV609Stage p i 0)
    (selectedV609Stage p i 1) (selectedV609Stage p i 2) (selectedV609Stage p i 3)

def selectedV609Short (p : Polygon) (i : PolygonBoundarySector p) :=
  KuuNativeF45Tree.DepthRotationRoute.pentagonShort (selectedV609Stage p i 0)
    (selectedV609Stage p i 1) (selectedV609Stage p i 2) (selectedV609Stage p i 3)

theorem selectedV609PentagonRaw_ne (p : Polygon) (i : PolygonBoundarySector p) :
    selectedV609Long p i ≠ selectedV609Short p i :=
  KuuNativeF45Tree.DepthRotationRoute.pentagonLong_ne_short
    (selectedV609Stage p i 0) (selectedV609Stage p i 1)
    (selectedV609Stage p i 2) (selectedV609Stage p i 3)

def selectedV609PentagonCell (p : Polygon) (i : PolygonBoundarySector p) :
    KuuNativeF45Tree.DepthRotationRoute.PresentedCell p
      (selectedV609Long p i) (selectedV609Short p i) :=
  .pentagon (selectedV609Stage p i 0) (selectedV609Stage p i 1)
    (selectedV609Stage p i 2) (selectedV609Stage p i 3)

theorem selectedV609PentagonWitness (p : Polygon) (i : PolygonBoundarySector p) :
    nativeF55P91FullWitnessRouteClass (selectedV609Start p i) (selectedV609Finish p i)
      (selectedV609Long p i) =
    nativeF55P91FullWitnessRouteClass (selectedV609Start p i) (selectedV609Finish p i)
      (selectedV609Short p i) :=
  nativeF55P91FullWitnessRouteClass_eq_of_cell _ _ (selectedV609PentagonCell p i)

/-- Actual P89 vertical category of original F54 routes and genuine
P89 Type-valued four-cell classes, for every face and sector. -/
def selectedV609P89Cat (p : Polygon) (i : PolygonBoundarySector p) : Cat :=
  letI := nativeF55P89VerticalCategory (selectedV609Start p i) (selectedV609Finish p i)
  Cat.of (KuuNativeF45Tree.DepthRotationRoute p
    (selectedV609Start p i) (selectedV609Finish p i))

def selectedV609P89Arrow (p : Polygon) (i : PolygonBoundarySector p) :=
  nativeF55P89FourClass (selectedV609Start p i) (selectedV609Finish p i)
    (selectedV609PentagonCell p i)

theorem selectedV609P89Kernel (p : Polygon) (i : PolygonBoundarySector p)
    (f g : KuuNativeF45Tree.DepthRotationRoute.PresentedCell p
      (selectedV609Long p i) (selectedV609Short p i)) :
    nativeF55P89FourClass (selectedV609Start p i) (selectedV609Finish p i) f =
      nativeF55P89FourClass (selectedV609Start p i) (selectedV609Finish p i) g ↔
        Nonempty (NativeF55P89InterchangeFourCell f g) :=
  nativeF55P89FourClass_eq_iff _ _ f g

/-- P92B remains a different source with its explicit original inclusion;
its P93 vertical category is not identified with P89. -/
def selectedV609P92Cell (p : Polygon) (i : PolygonBoundarySector p) :
    NativeF55P92AssocComparison p (selectedV609Long p i) (selectedV609Short p i) :=
  .original (selectedV609PentagonCell p i)

def selectedV609P93Cat (p : Polygon) (i : PolygonBoundarySector p) : Cat :=
  letI := nativeF55P93VerticalCategory (selectedV609Start p i) (selectedV609Finish p i)
  Cat.of (KuuNativeF45Tree.DepthRotationRoute p
    (selectedV609Start p i) (selectedV609Finish p i))

def selectedV609P93Arrow (p : Polygon) (i : PolygonBoundarySector p) :=
  nativeF55P93AssocFourClass (selectedV609Start p i) (selectedV609Finish p i)
    (selectedV609P92Cell p i)

theorem selectedV609P93Kernel (p : Polygon) (i : PolygonBoundarySector p)
    (f g : NativeF55P92AssocComparison p
      (selectedV609Long p i) (selectedV609Short p i)) :
    nativeF55P93AssocFourClass (selectedV609Start p i) (selectedV609Finish p i) f =
      nativeF55P93AssocFourClass (selectedV609Start p i) (selectedV609Finish p i) g ↔
        Nonempty (NativeF55P93AssocFourCell f g) :=
  nativeF55P93AssocFourClass_eq_iff _ _ f g

/-- All twenty hexagons: six actual cyclic sectors of two typed native
axes, used in the original disjoint F54 rotation square. -/
def selectedV609HexUnit (t : Triangle) (i : PolygonBoundarySector (.hexagon t))
    (j : Fin 6) :
    KuuNativeF45Tree (.hexagon t) 0 0
      (selectedV609First (.hexagon t) i 0) (selectedV609Second (.hexagon t) i 0)
      (selectedV609First (.hexagon t) i 0) (selectedV609Second (.hexagon t) i 0) :=
  .refl (selectedV609Sector (.hexagon t) i j.val) _ _

def selectedV609HexLeftRotation (t : Triangle) (i : PolygonBoundarySector (.hexagon t)) :=
  KuuNativeF45Tree.LocalRotation.assoc
    (selectedV609HexUnit t i 0) (selectedV609HexUnit t i 1) (selectedV609HexUnit t i 2)

def selectedV609HexRightRotation (t : Triangle) (i : PolygonBoundarySector (.hexagon t)) :=
  KuuNativeF45Tree.LocalRotation.assoc
    (selectedV609HexUnit t i 3) (selectedV609HexUnit t i 4) (selectedV609HexUnit t i 5)

def selectedV609HexLeft (t : Triangle) (i : PolygonBoundarySector (.hexagon t)) :=
  KuuNativeF45Tree.DepthRotationRoute.squareLeftFirst
    (selectedV609HexLeftRotation t i) (selectedV609HexRightRotation t i)

def selectedV609HexRight (t : Triangle) (i : PolygonBoundarySector (.hexagon t)) :=
  KuuNativeF45Tree.DepthRotationRoute.squareRightFirst
    (selectedV609HexLeftRotation t i) (selectedV609HexRightRotation t i)

theorem selectedV609HexRaw_ne (t : Triangle) (i : PolygonBoundarySector (.hexagon t)) :
    selectedV609HexLeft t i ≠ selectedV609HexRight t i :=
  KuuNativeF45Tree.DepthRotationRoute.squareLeft_ne_right
    (selectedV609HexLeftRotation t i) (selectedV609HexRightRotation t i)

def selectedV609HexCell (t : Triangle) (i : PolygonBoundarySector (.hexagon t)) :
    KuuNativeF45Tree.DepthRotationRoute.PresentedCell (.hexagon t)
      (selectedV609HexLeft t i) (selectedV609HexRight t i) :=
  .disjointSquare (selectedV609HexLeftRotation t i) (selectedV609HexRightRotation t i)

#print axioms selectedV609Sector
#print axioms selectedV609Sector_zero
#print axioms selectedV609SectorIncidence_transport
#print axioms selectedV609First
#print axioms selectedV609Second
#print axioms selectedV609FrameDistinct
#print axioms selectedV609Stage
#print axioms selectedV609Start
#print axioms selectedV609Finish
#print axioms selectedV609SectorLabels
#print axioms selectedV609Axes_preserved
#print axioms selectedV609Long
#print axioms selectedV609Short
#print axioms selectedV609PentagonRaw_ne
#print axioms selectedV609PentagonCell
#print axioms selectedV609PentagonWitness
#print axioms selectedV609P89Cat
#print axioms selectedV609P89Arrow
#print axioms selectedV609P89Kernel
#print axioms selectedV609P92Cell
#print axioms selectedV609P93Cat
#print axioms selectedV609P93Arrow
#print axioms selectedV609P93Kernel
#print axioms selectedV609HexUnit
#print axioms selectedV609HexLeftRotation
#print axioms selectedV609HexRightRotation
#print axioms selectedV609HexLeft
#print axioms selectedV609HexRight
#print axioms selectedV609HexRaw_ne
#print axioms selectedV609HexCell

end
end KUOS.Architecture.QiC60FacewiseV609
