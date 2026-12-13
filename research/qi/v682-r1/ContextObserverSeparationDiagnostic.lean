import Kuu.F112.PolygonNativeC60AQFullPentagonPhysicalNativeGK4ADTripleNonfaithfulness
import Kuu.F112.PolygonNativeC60AQFullPentagonPhysicalNativeGK4AFMatrixInvariant

/-! Diagnostic only: compare two actual context orders using already proved
observers. No new theorem, logical axiom, relation or mathematical admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
open CategoryTheory
open Kuu.F112.Physical
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

local notation "NorthTree" => nativeGK4FPhysicalNorthTriple
local notation "CB" => nativeGK4ADCastBeforeBacktrack northHexagonNativeLeftRotation
local notation "BC" => nativeGK4ADCastAfterBacktrack northHexagonNativeLeftRotation
local notation "LR" =>
  KuuNativeF45Tree.DepthRotationRoute.trans
    (KuuNativeF45Tree.DepthRotationRoute.leftContext CB NorthTree)
    (KuuNativeF45Tree.DepthRotationRoute.rightContext NorthTree BC)
local notation "RL" =>
  KuuNativeF45Tree.DepthRotationRoute.trans
    (KuuNativeF45Tree.DepthRotationRoute.rightContext NorthTree BC)
    (KuuNativeF45Tree.DepthRotationRoute.leftContext CB NorthTree)

#check (LR : KuuNativeF45Tree.DepthRotationRoute
  (.hexagon (.top 0)) (.node NorthTree NorthTree) (.node NorthTree NorthTree))
#check (RL : KuuNativeF45Tree.DepthRotationRoute
  (.hexagon (.top 0)) (.node NorthTree NorthTree) (.node NorthTree NorthTree))
#reduce (LR).gk4adValue
#reduce (RL).gk4adValue
#reduce (LR).gk4afMatrix
#reduce (RL).gk4afMatrix
#reduce decide ((LR).gk4adValue = (((-2 : Int), (2 : Nat)), (-2 : Int)))
#reduce decide ((RL).gk4adValue = (((-2 : Int), (2 : Nat)), (-2 : Int)))
#reduce decide ((LR).gk4adValue = (RL).gk4adValue)
#reduce decide ((LR).gk4afMatrix = (((0 : Int), (-1 : Int)), ((1 : Int), (1 : Int))))
#reduce decide ((RL).gk4afMatrix = (((-1 : Int), (-1 : Int)), ((3 : Int), (2 : Int))))
#reduce decide ((LR).gk4afMatrix ≠ (RL).gk4afMatrix)

-- A distinct positive case: actual existing disjointSquare witness of two
-- primitive local rotations, not an inferred filler from an observer.
#check (NativeF55StructuralComparison.original
  (NativeF55P92AssocComparison.original
    (KuuNativeF45Tree.DepthRotationRoute.PresentedCell.disjointSquare
      northHexagonNativeLeftRotation northHexagonNativeLeftRotation)))

#check @nativeGK4AF_structural_sound
#print axioms nativeGK4AF_structural_sound
#print axioms nativeGK4AF_leftContext
#print axioms nativeGK4AF_rightContext
#print axioms nativeGK4AF_trans
#print axioms nativeGK4AD_structural_sound
#print axioms nativeGK4EStructuralRouteClass_eq_iff
end
