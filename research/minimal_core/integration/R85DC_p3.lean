import DCResponse
open R85DB
namespace R85DC
variable {X : Type} (step : X → Bool → X) (out : X → Bool)

theorem strip (u w : List Bool) (x y : X)
    (h : shortest step out x y (u ++ w)) :
    shortest step out (u.foldl step x) (u.foldl step y) w := by
  induction u generalizing x y with
  | nil => exact h
  | cons b u ih =>
    exact ih _ _ ((liftIff step out x y b (u ++ w)).mp h).2.1

theorem seedAt (start : X) (l r w : List Bool) (i : Nat)
    (h : shortest step out (l.foldl step start) (r.foldl step start) w) :
    Safe step out ((l ++ w.take i).foldl step start)
      ((r ++ w.take i).foldl step start) (w.drop i) := by
  rw [safeIff,List.foldl_append,List.foldl_append]
  apply strip
  rw [List.take_append_drop]
  exact h

theorem downward (start : X) (l r w : List Bool) (d : Nat) (le : d ≤ w.length)
    (h : shortest step out (l.foldl step start) (r.foldl step start) w) :
    ∃ a b v : List Bool, v.length = d ∧
      Safe step out (a.foldl step start) (b.foldl step start) v := by
  refine ⟨_,_,_,?_,seedAt step out start l r w (w.length-d) h⟩
  rw [List.length_drop]
  omega

#print axioms strip
#print axioms seedAt
#print axioms downward
end R85DC
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DC.strip, ``R85DC.seedAt, ``R85DC.downward]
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
    IO.FS.writeFile "dcp-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"