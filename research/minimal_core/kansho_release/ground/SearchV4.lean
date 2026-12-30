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

-- Retain the original rules, enumerate projections only on a miss.
macro "bank4" : tactic => `(tactic|
  solve_by_elim (maxDepth := 5) only [*, selectedV7202Integer,
    selectedV7202Powers.mpr, conservative, blockExcludes, noSlack,
    KUOS.Architecture.MandalaInclusionV1.uniquePair])

macro "grow4" : tactic => `(tactic|
  first
  | bank4
  | solve_by_elim (maxDepth := 5) only [*, selectedV7202Integer,
      selectedV7202Powers.mpr, conservative, blockExcludes, noSlack,
      KUOS.Architecture.MandalaInclusionV1.uniquePair, And.left, And.right])

elab "paired4" : tactic => do
  let g ← getMainGoal
  let snap ← saveState
  let old ← try
    evalTactic (← `(tactic| bank4))
    pure (← getGoals).isEmpty
  catch _ => pure false
  snap.restore
  evalTactic (← `(tactic| grow4))
  unless (← getGoals).isEmpty do throwError "incomplete synthesis"
  let term ← instantiateMVars (mkMVar g)
  if term.hasMVar then throwError "unfilled proof"
  logInfo m!"REPLAY before={old} after=true term={term}"

-- Closed examples have their assumptions in the local context.
example (h : powers201) : Nonempty (ℤ ≃+ G₀) := by paired4
example (h : both202 ∧ True) : Nonempty (ℤ ≃+ G₀) := by paired4
example (h : True ∧ powers201) : Nonempty (ℤ ≃+ G₀) := by paired4
example (k f : ℕ) (h : True ∧ 0 < f) : ¬ f + k ≤ k := by paired4
example (k f : ℕ) (h : 0 < f) : ¬ f + k ≤ k := by paired4
example {P : Type} (r : P → Set P → Prop) (b t : Set P) (q : P)
    (h : q ∈ Ground r t ∧ True) :
    Ground (KUOS.Architecture.KanshoGroundV1.Add r q t) b = Ground r b := by paired4

-- The unresolved target must remain conditional.
-- the original goal, and never export a metavariable as a declaration.
elab "probe_unproved " e:term : tactic => withMainContext do
  let ty ← Term.elabType e
  let saved ← saveState
  let hole ← mkFreshExprMVar ty
  setGoals [hole.mvarId!]
  evalTactic (← `(tactic| first | grow4 | apply selectedV7202Integer))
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

