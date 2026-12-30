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



-- Match a complete input proposition. Never merge by pretty-printed names.
private def candidates6 (scope : Name) : MetaM (Array Name) := do
  let env ← getEnv
  let mut arr : Array Name := #[]
  for (n,ci) in env.constants.toList do
    if n.getPrefix == scope then
      if let .thmInfo _ := ci then
        arr := arr.push n
  return arr.qsort (fun a b => a.toString < b.toString)

private def discover6 (pool : Array Name) (target : Expr) : TacticM (Name × Expr) := do
  for n in pool do
    let snap ← saveState
    try
      let hole ← mkFreshExprMVar target
      let sub ← hole.mvarId!.apply (← mkConstWithFreshMVarLevels n)
      if let [g] := sub then
        let t ← instantiateMVars (← g.getType)
        if !(t.hasMVar || t.hasFVar || t.hasLooseBVars) && (← isProp t) then
          let source := (← getConstInfo n).type
          if let .forallE _ a b _ := source then
            if (← isDefEq a t) && !b.hasLooseBVars && (← isDefEq b target) then
              snap.restore
              return (n,t)
    catch _ => pure ()
    snap.restore
  throwError "no closed single-obligation route"

private def link6 (pool : Array Name) (a b : Expr) : MetaM (Option Name) := do
  let ty := mkApp2 (mkConst ``Iff) a.consumeMData b.consumeMData
  for n in pool do
    let candidate := (← getConstInfo n).type.consumeMData
    if candidate == ty then
      return some n
  return none

elab "rebuild6 " e:term : tactic => withMainContext do
  let target ← instantiateMVars (← Term.elabType e)
  let earlier ← candidates6 `KUOS.Architecture.QiC60KanV7202
  let current ← candidates6 `KUOS.Architecture.QiC60KanV7203
  let (old,p) ← discover6 earlier target
  let (fresh,q) ← discover6 current target
  let found ← link6 current q p
  unless found.isSome do throwError "hold independent branches"
  let witness := found.getD Name.anonymous
  if (← link6 current q (mkConst ``True)).isSome then throwError "control merged"
  if (← link6 #[] q p).isSome then throwError "missing evidence accepted"
  logInfo m!"ROUTES {old} and {fresh} via {witness}"
  logInfo m!"HOLD no evidence and unrelated control"
  let ty ← getMainTarget
  let cert := mkConst witness
  let mut accepted := false
  for (a,route,dir) in [(p,fresh,``Iff.mpr),(q,old,``Iff.mp)] do
    let proof ← withLocalDeclD `evidence a fun h => do
      let transported ← mkAppM dir #[cert,h]
      mkLambdaFVars #[h] (mkApp (mkConst route) transported)
    let built ← inferType proof
    if (← isDefEq built ty) && !accepted then
      logInfo m!"CANDIDATE {proof}"
      (← getMainGoal).assign proof
      replaceMainGoal []
      accepted := true
  unless accepted do throwError "wrong target"

theorem fromOlder6 : both202 → Nonempty (ℤ ≃+ G₀) := by
  rebuild6 (Nonempty (ℤ ≃+ G₀))
theorem fromNewer6 : both203 → Nonempty (ℤ ≃+ G₀) := by
  rebuild6 (Nonempty (ℤ ≃+ G₀))

#print axioms fromOlder6
#print axioms fromNewer6
