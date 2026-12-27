import DCStrip
import DCGuard
open R85DC R85DB
namespace R85DD
variable {X : Type} (step : X → Bool → X) (out : X → Bool)
theorem prefixObstruction (x y : X) (p u v : List Bool)
    (early : v.length < u.length)
    (gap : R85CL.trace step out (p.foldl step x) v ≠ R85CL.trace step out (p.foldl step y) v) :
    ¬ Safe step out x y (p ++ u) := by
  intro k
  have h := strip step out p u x y ((safeIff step out x y _).mp k)
  exact gap (h.1 v early)

theorem evenInactive (x y : X) (i : Bool) (w : List Bool)
    (same : out x = out y)
    (a : step x (!i) = step x i) (b : step y (!i) = step y i)
    (along : Safe step out (step x i) (step y i) w) :
    Safe step out x y (i::w) := by
  refine .more x y i w same ?_ along
  intro v h
  rw [a,b]
  exact ((safeIff step out _ _ w).mp along).1 v h


#print axioms prefixObstruction
#print axioms evenInactive
end R85DD
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DD.prefixObstruction, ``R85DD.evenInactive]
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
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"