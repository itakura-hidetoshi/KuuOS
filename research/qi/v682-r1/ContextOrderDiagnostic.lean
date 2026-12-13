import Kuu.F112.PolygonNativeC60AQFullPentagonPhysicalNativeGK4ADTripleNonfaithfulness
import Kuu.F112.PolygonNativeC60AQFullPentagonPhysicalNativeGK4ITypedStructuralCategoryFunctor

/-!
Diagnostic only: actual closed original F54 routes in two tree contexts.
No new theorem, logical axiom, relation, or mathematical research admission.
Observe actual existing GK4AD value on both raw routes; compare reductions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
open CategoryTheory
open Kuu.F112.Physical
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

local notation "NorthTree" => nativeGK4FPhysicalNorthTriple
local notation "NorthCast" => nativeGK4WCastRoute NorthTree
local notation "NorthBacktrack" => nativeGK4FBacktrack northHexagonNativeLeftRotation
local notation "LeftThenRight" =>
  KuuNativeF45Tree.DepthRotationRoute.trans
    (KuuNativeF45Tree.DepthRotationRoute.leftContext NorthCast NorthTree)
    (KuuNativeF45Tree.DepthRotationRoute.rightContext NorthTree NorthBacktrack)
local notation "RightThenLeft" =>
  KuuNativeF45Tree.DepthRotationRoute.trans
    (KuuNativeF45Tree.DepthRotationRoute.rightContext NorthTree NorthBacktrack)
    (KuuNativeF45Tree.DepthRotationRoute.leftContext NorthCast NorthTree)

#check (LeftThenRight : KuuNativeF45Tree.DepthRotationRoute
  (.hexagon (.top 0)) (.node NorthTree NorthTree) (.node NorthTree NorthTree))
#check (RightThenLeft : KuuNativeF45Tree.DepthRotationRoute
  (.hexagon (.top 0)) (.node NorthTree NorthTree) (.node NorthTree NorthTree))

#reduce (LeftThenRight).gk4adValue
#reduce (RightThenLeft).gk4adValue
#reduce decide ((LeftThenRight).gk4adValue = (((-1 : Int), (1 : Nat)), (0 : Int)))
#reduce decide ((RightThenLeft).gk4adValue = (((-1 : Int), (1 : Nat)), (-1 : Int)))
#reduce decide ((LeftThenRight).gk4adValue ≠ (RightThenLeft).gk4adValue)

#check @nativeGK4AD_structural_sound
#check @nativeGK4EStructuralRouteClass_eq_iff
#print axioms nativeGK4AD_structural_sound
#print axioms nativeGK4EStructuralRouteClass_eq_iff
#print axioms nativeGK4AD_leftContext
#print axioms nativeGK4AD_rightContext
#print axioms nativeGK4AD_trans
#print axioms nativeGK4ADCastBefore_value
#print axioms nativeGK4ADCastAfter_value
end
