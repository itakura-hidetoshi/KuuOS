import Close16
import Lean

/-! Search only imported theorem signatures, by head of the result.
No supplied local lemma list or search of proofs in the test namespace.
Copyright Hidetoshi Itakura. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale Close16
namespace Search16
open Lean Meta Elab Tactic
set_option autoImplicit false
set_option maxHeartbeats 3000000

private partial def resultHead (t : Expr) : Name :=
  match t.consumeMData with
  | .forallE _ _ b _ => resultHead b
  | e => e.getAppFn.constName?.getD .anonymous

private partial def cleanInputs (t : Expr) : Bool :=
  match t.consumeMData with
  | .forallE _ a b _ =>
    !(a.getUsedConstants.contains ``live || a.getUsedConstants.contains ``finiteResponses) &&
      cleanInputs b
  | _ => true

private partial def findPath (pool : Array (Name × Name)) (g : MVarId)
    (fuel : Nat) (used : List Name) : MetaM Unit := g.withContext do
  if ← g.isAssigned then return
  let ty ← instantiateMVars (← g.getType)
  let key := resultHead ty
  if key != ``live && key != ``finiteResponses then
    let s ← saveState
    try
      g.assumption
      return
    catch _ => s.restore
  if fuel == 0 then throwError "depth"
  for (name,k) in pool do
    if k != key || used.contains name then continue
    let s ← saveState
    try
      let sub ← g.apply (← mkConstWithFreshMVarLevels name)
      for h in sub do findPath pool h (fuel-1) (name::used)
      return
    catch _ => s.restore
  throwError "NEEDS16 {ty}"

elab "discover16" : tactic => withMainContext do
  let env ← getEnv
  let mut pool : Array (Name × Name) := #[]
  for (n,ci) in env.constants.toList do
    if !([`R85DI,`DHScale,`Close16].contains n.getPrefix) then continue
    unless ci.isTheorem && cleanInputs ci.type do continue
    pool := pool.push (n,resultHead ci.type)
  let g ← getMainGoal
  logInfo m!"OPEN16 {← g.getType} pool {pool.size}"
  findPath (pool.qsort (fun a b => Name.quickLt a.1 b.1)) g 4 []
  let term ← instantiateMVars (mkMVar g)
  if term.hasExprMVar then throwError "unresolved"
  logInfo m!"SOLVED16 {term}"
  replaceMainGoal []

theorem conditionalLive (x : DHScale.State) (a : 0 < x.a) (c : 0 < x.c)
    (s : OneSide x) : live (step gate) gate root [] := by
  discover16

theorem conditionalInfinite (x : DHScale.State) (a : 0 < x.a) (c : 0 < x.c)
    (s : OneSide x) : ¬ finiteResponses (step gate) gate (Here (step gate) root) := by
  apply (nonfinite _ _ _).mp
  discover16

-- A separate negative branch cannot use a local copy of the target.
example (x : DHScale.State) (a : 0 < x.a) (c : 0 < x.c)
    (s : OneSide x) : live (step gate) gate root [] := by
  fail_if_success
    clear s
    discover16
  exact conditionalLive x a c s
end Search16
#print axioms Search16.conditionalLive
#print axioms Search16.conditionalInfinite
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Search16.conditionalLive, ``Search16.conditionalInfinite]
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
