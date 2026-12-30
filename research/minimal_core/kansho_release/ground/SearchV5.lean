import Lean
import KUOS.Architecture.KanshoGroundV2
import KUOS.Architecture.QiC60KanV7_203

/-! A bounded tactic with rollback. The pool contains existing rules only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
open KUOS.Architecture.QiC60KanV7203
open Lean Elab Tactic Meta
open KUOS.Architecture.KanshoGroundV1
open KUOS.Architecture.KanshoGroundV2
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option maxHeartbeats 4000000
set_option maxRecDepth 16384
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)


-- Discover theorems in a chosen scope. No hard-coded names in the search.
private def trial5 (g : MVarId) (scope : Name) (probe : Bool) : TacticM String := do
  let env ← getEnv
  let mut choices : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if n.getPrefix == scope then
      if let .thmInfo _ := ci then
        choices := choices.push n
  let mut tried := 0
  for n in choices.qsort (fun a b => a.toString < b.toString) do
    let saved ← saveState
    tried := tried + 1
    try
      let gs ← g.apply (← mkConstWithFreshMVarLevels n)
      setGoals gs
      if probe then
        if let [sub] := gs then
          let ty ← instantiateMVars (← sub.getType)
          if !ty.hasMVar then
            return s!"{n} residual={ty.getAppFn.constName?.getD Name.anonymous} trials={tried}"
      else
        evalTactic (← `(tactic| all_goals solve_by_elim (maxDepth := 5) only [*, And.left, And.right]))
        let term ← instantiateMVars (mkMVar g)
        if (← getGoals).isEmpty && !term.hasMVar then
          return s!"{n} trials={tried}"
    catch _ => pure ()
    saved.restore
  throwError "no admissible method in {scope}"

elab "synthesize5" : tactic => withMainContext do
  let g ← getMainGoal
  let msg ← trial5 g `KUOS.Architecture.QiC60KanV7203 false
  let term ← instantiateMVars (mkMVar g)
  logInfo m!"FOUND {msg} term={term}"

example (h : both203) : Nonempty (ℤ ≃+ G₀) := by synthesize5
example (h : True ∧ (both203 ∧ True)) : Nonempty (ℤ ≃+ G₀) := by synthesize5
example : both203 ↔ both202 := by synthesize5

elab "frontier5 " e:term : tactic => withMainContext do
  let ty ← Term.elabType e
  for scope in [`KUOS.Architecture.QiC60KanV7202, `KUOS.Architecture.QiC60KanV7203] do
    let snap ← saveState
    let hole ← mkFreshExprMVar ty
    setGoals [hole.mvarId!]
    let msg ← trial5 hole.mvarId! scope true
    snap.restore
    logInfo m!"OPEN {msg}"
  evalTactic (← `(tactic| exact True.intro))

example : True := by frontier5 (Nonempty (ℤ ≃+ G₀))
