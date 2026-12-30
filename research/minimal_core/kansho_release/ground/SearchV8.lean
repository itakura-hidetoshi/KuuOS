import Lean
import KUOS.Architecture.KanshoGroundV2
import KUOS.Architecture.QiC60KanV7_205

/-! A bounded tactic with rollback. The pool contains existing rules only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7204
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

private def discover6 (pool : Array Name) (target : Expr) : TermElabM (Name × Expr) := do
  for n in pool do
    let snap ← Lean.Meta.saveState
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


-- Hold out the direct theorem in the newest namespace. Search only for
-- a common antecedent via the residual of the older target.
elab "build7 " e:term : command => Lean.Elab.Command.liftTermElabM do
  let target ← instantiateMVars (← Term.elabType e)
  let older ← candidates6 `KUOS.Architecture.QiC60KanV7202
  let middle ← candidates6 `KUOS.Architecture.QiC60KanV7203
  let newest ← candidates6 `KUOS.Architecture.QiC60KanV7204
  let (r,p) ← discover6 older target
  let (s,q) ← discover6 middle target
  let eqn ← link6 middle q p
  unless eqn.isSome do throwError "unrelated residuals"
  let cert := eqn.getD Name.anonymous
  let mut done := false
  for n in newest do
    let decl := (← getConstInfo n).type
    if let .forallE _ a b _ := decl then
      if !done && b.consumeMData == q.consumeMData && !a.hasLooseBVars &&
          !a.hasMVar && !a.hasFVar && a != q && a != p && a != target then
        let term ← withLocalDeclD `input a fun h => do
          let hq := mkApp (mkConst n) h
          let hp ← mkAppM ``Iff.mp #[mkConst cert,hq]
          let answer := mkApp (mkConst r) hp
          let joint ← mkAppM ``And.intro #[hp,answer]
          mkLambdaFVars #[h] joint
        let ty ← instantiateMVars (← inferType term)
        if term.hasMVar || ty.hasMVar then throwError "unbound candidate"
        logInfo m!"PLAN {n} via {cert} then {r}, alternative {s}"
        logInfo m!"INFERRED {ty}"
        logInfo m!"REMAINS {a}"
        Lean.addDecl (.thmDecl { name := `jointCandidate7, levelParams := [], type := ty, value := term })
        done := true
  unless done do throwError "no compatible shared premise"

build7 (Nonempty (ℤ ≃+ G₀))
#print axioms jointCandidate7
-- Independently check the inferred type after registration.
example : Atlas204 → both202 ∧ Nonempty (ℤ ≃+ G₀) := jointCandidate7

-- Revisit a typed failure with an enlarged bank. Use Nonempty only into Prop.
private def witness8 (scope : Name) (a : Expr) : MetaM (Option Name) := do
  let need ← mkAppM ``Nonempty #[a]
  for n in (← candidates6 scope) do
    let t := (← getConstInfo n).type.consumeMData
    if t == need then return some n
  return none

elab "resume8" : command => Lean.Elab.Command.liftTermElabM do
  let decl := (← getConstInfo `jointCandidate7).type
  if let .forallE _ a b _ := decl then
    if b.hasLooseBVars || !(← isProp b) then throwError "dependent or data target"
    let earlier ← witness8 `KUOS.Architecture.QiC60KanV7204 a
    if earlier.isSome then throwError "negative control failed"
    logInfo m!"HOLD204 {a}"
    let now ← witness8 `KUOS.Architecture.QiC60KanV7205 a
    unless now.isSome do throwError "no closed evidence"
    let n := now.getD Name.anonymous
    let proof ← mkAppM ``Nonempty.elim #[mkConst n,mkConst `jointCandidate7]
    let ty ← instantiateMVars (← inferType proof)
    unless (← isDefEq ty b) do throwError "route changed"
    logInfo m!"RESOLVED {n} using {proof}"
    Lean.addDecl (.thmDecl { name := `jointClosed8, levelParams := [], type := ty, value := proof })
  else throwError "malformed candidate"

resume8
#print axioms jointClosed8
example : both202 ∧ Nonempty (ℤ ≃+ G₀) := jointClosed8
