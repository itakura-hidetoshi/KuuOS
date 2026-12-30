import Lean
import KUOS.Architecture.KanshoGroundV1
import KUOS.Architecture.DependentOriginationEtaV139
import KUOS.Architecture.QiC60KanV7_199

/-! Dependency observation and tactic-state observation are separate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
open Lean Elab Tactic Meta
open KUOS.Architecture.KanshoGroundV1
set_option maxHeartbeats 0

-- Select namespaces, not theorem names or manually labelled dependency edges.
run_cmd do
  let env ← getEnv
  let scopes := ["KanshoGroundV1","KanshoLanguageV2","KanshoBlindV1",
    "MandalaInclusionV1","TwoTruthsReobservationV12",
    "DependentOriginationEtaV139","QiC60KanV7199"]
  for (name, info) in env.constants.toList do
    let n := name.toString
    if !scopes.any (fun s => n.startsWith ("KUOS.Architecture." ++ s ++ ".")) then continue
    let .thmInfo th := info | continue
    if name.isInternal then continue
    let some body := info.value? true | throwError "unavailable {name}"
    if body.hasMVar then throwError "metavariable in declaration {name}"
    IO.println s!"NODE {name}"
    for d in th.type.getUsedConstants do
      IO.println s!"TYPEEDGE {name} {d}"
    for d in body.getUsedConstants do
      IO.println s!"PROOFEDGE {name} {d}"

-- Can be inserted before or after any tactic. No synthetic holes.
elab "ground_snapshot " nextStep:tactic : tactic => do
  let goals ← getGoals
  logInfo m!"PENDING {goals.length}"
  for g in goals do
    g.withContext do
      let t ← instantiateMVars (← g.getType)
      logInfo m!"OBLIGATION {t}"
  evalTactic nextStep

example {P : Type} (r : P → Set P → Prop) (b t : Set P) (q : P)
    (h : q ∈ Ground r t) : Ground (KUOS.Architecture.KanshoGroundV1.Add r q t) b = Ground r b := by
  apply conservative
  ground_snapshot exact h

example {P : Type} (r : P → Set P → Prop) (b u : Set P) (q : P)
    (h : Block r b u) (hu : q ∈ u) : q ∉ Ground r b := by
  apply (unsupported r b q).mpr
  refine ⟨u, ?_, ?_⟩
  ground_snapshot exact h
  exact hu
