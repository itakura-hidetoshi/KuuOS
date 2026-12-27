import CXSide
import CXJoint
import Kuu.F112.PolygonNativeF55P94DK5FifteenCellPhysicalBridge
import Kuu.F112.PolygonNativeF55P94DK5PentagonatorFourteenCellNecessity

namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000
noncomputable section

universe uD vD uE vE
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]

section GenuineFiveStage

variable {p : Polygon} {a b : D} {x y : E}
variable {n₁ n₂ n₃ n₄ n₅ m₁ m₂ m₃ m₄ m₅ : Nat}
variable {p₀ p₁ p₂ p₃ p₄ p₅ : KuuNativeBlocks a b}
variable {q₀ q₁ q₂ q₃ q₄ q₅ : KuuNativeBlocks x y}
variable
  (t1 : KuuNativeF45Tree p n₁ m₁ p₀ q₀ p₁ q₁)
  (t2 : KuuNativeF45Tree p n₂ m₂ p₁ q₁ p₂ q₂)
  (t3 : KuuNativeF45Tree p n₃ m₃ p₂ q₂ p₃ q₃)
  (t4 : KuuNativeF45Tree p n₄ m₄ p₃ q₃ p₄ q₄)
  (t5 : KuuNativeF45Tree p n₅ m₅ p₄ q₄ p₅ q₅)




theorem czFifteenContext (u v : NativeK5FourteenHistoryWord) :
    u * (nativeK5PentagonatorFifteenLeftFirst t1 t2 t3 t4 t5).historyWord * v ≠
    u * (nativeK5PentagonatorFifteenRightFirst t1 t2 t3 t4 t5).historyWord * v := by
  intro h
  exact nativeK5PentagonatorFifteen_history_ne t1 t2 t3 t4 t5
    (mul_left_cancel (mul_right_cancel h))

def czFifteenBit (u v : NativeK5FourteenHistoryWord) :=
  cxOneBit (nativeK5PentagonatorFifteen_quotient_eq t1 t2 t3 t4 t5)
    (czFifteenContext t1 t2 t3 t4 t5 u v)

def czJoint1415 (Y : Type) (f : Bool → Y) :=
  cxJoint (nativeK5PentagonatorFourteen_relativeNecessity t1 t2 t3 t4 t5)
    (nativeK5PentagonatorFifteen_relativeNecessity t1 t2 t3 t4 t5) f

#print axioms czFifteenContext
#print axioms czFifteenBit
#print axioms czJoint1415
end GenuineFiveStage
end
end Kuu.F112.Physical
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Kuu.F112.Physical.czFifteenContext, ``Kuu.F112.Physical.czFifteenBit, ``Kuu.F112.Physical.czJoint1415]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "../cz-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"