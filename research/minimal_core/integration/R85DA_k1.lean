import Lean
namespace R85DA

def offer (credit left want : Nat) :=
  min credit (max (credit - 64*left) (min 64 want))

theorem reserve (credit left want : Nat) (ok : credit ≤ 64*(left+1)) :
    offer credit left want ≤ 64 ∧ offer credit left want ≤ credit ∧
    credit - offer credit left want ≤ 64*left := by
  unfold offer
  omega

theorem exactWindow (a b c d : Nat) :
    let p := offer 128 3 a
    let q := offer (128-p) 2 b
    let r := offer (128-p-q) 1 c
    let s := offer (128-p-q-r) 0 d
    p+q+r+s = 128 := by
  intro p q r s
  have hp := reserve 128 3 a (by decide)
  have hq := reserve (128-p) 2 b hp.2.2
  have hr := reserve (128-p-q) 1 c hq.2.2
  have hs := reserve (128-p-q-r) 0 d hr.2.2
  change p ≤ 64 ∧ p ≤ 128 ∧ _ at hp
  change q ≤ 64 ∧ q ≤ 128-p ∧ _ at hq
  change r ≤ 64 ∧ r ≤ 128-p-q ∧ _ at hr
  change s ≤ 64 ∧ s ≤ 128-p-q-r ∧ 128-p-q-r-s ≤ 64*0 at hs
  omega

theorem aboveBudget (cap measured : Nat) (h : measured > cap) :
    ¬ ∃ remaining, measured + remaining = cap := by omega

theorem boundary (first second cap : Nat) (h : first ≤ cap) :
    first + second ≤ cap ↔ second ≤ cap - first := by omega

#print axioms reserve
#print axioms exactWindow
#print axioms aboveBudget
#print axioms boundary
end R85DA
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DA.reserve, ``R85DA.exactWindow, ``R85DA.aboveBudget, ``R85DA.boundary]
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
    IO.FS.writeFile "da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"