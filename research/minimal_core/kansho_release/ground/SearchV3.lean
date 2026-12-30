import Lean
import KUOS.Architecture.KanshoGroundV2
import KUOS.Architecture.QiC60KanV7_202

/-! A bounded tactic with rollback. The pool contains existing rules only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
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

-- Search the same pool at each goal. Complete search cannot use a failed
-- branch as evidence. The second phase keeps the first applicable step.
macro "ground_search" : tactic => `(tactic|
  first
  | solve_by_elim (maxDepth := 5) only
      [*, selectedV7202Integer, selectedV7202Powers.mpr, conservative,
       blockExcludes, noSlack, KUOS.Architecture.MandalaInclusionV1.uniquePair]
  | apply selectedV7202Integer
  | apply conservative
  | apply blockExcludes
  | apply noSlack)

elab "observe_search" : tactic => do
  let before ← getMainGoal
  let t ← before.getType
  evalTactic (← `(tactic| ground_search))
  let goals ← getGoals
  logInfo m!"SEARCH {t} OPEN {goals.length}"
  for g in goals do
    g.withContext do
      let ty ← instantiateMVars (← g.getType)
      logInfo m!"MISSING {ty}"

-- Probe a genuinely open target in a fresh metavariable context. Restore
-- the original goal, and never export a metavariable as a declaration.
elab "probe_unproved " e:term : tactic => withMainContext do
  let ty ← Term.elabType e
  let saved ← saveState
  let hole ← mkFreshExprMVar ty
  setGoals [hole.mvarId!]
  evalTactic (← `(tactic| ground_search))
  let goals ← getGoals
  unless goals.length == 1 do throwError "expected one residual"
  let g := goals.head!
  let residual ← g.withContext do
    let t ← instantiateMVars (← g.getType)
    unless t.isConstOf `KUOS.Architecture.QiC60KanV7202.both202 do
      throwError "unexpected residual {t}"
    pure (← ppExpr t).pretty
  saved.restore
  logInfo m!"UNPROVED [{residual}]"
  evalTactic (← `(tactic| exact True.intro))

example : True := by
  probe_unproved (Nonempty (ℤ ≃+ G₀))

example (h : powers201) : Nonempty (ℤ ≃+ G₀) := by
  observe_search

-- The conjunction projection is deliberately outside the search grammar.
-- No proof of both202 is assumed globally.
example (h : both202 ∧ True) : Nonempty (ℤ ≃+ G₀) := by
  observe_search
  exact h.1

example (fee k : ℕ) (h : 0 < fee) : ¬ fee + k ≤ k := by
  observe_search

example {P : Type} (r : P → Set P → Prop) (b t : Set P) (q : P)
    (h : q ∈ Ground r t) : Ground (KUOS.Architecture.KanshoGroundV1.Add r q t) b = Ground r b := by
  observe_search

example (a : Fin 5) (b : Fin 64) :
    ∃! n : ℕ, n < 320 ∧ n % 5 = a.val ∧ n % 64 = b.val := by
  observe_search
