import Lean
namespace R85CY
-- Letters A and B of the selected 13D free history. Involutions
-- make signed inverse letters act by the same permutation.
def left {X : Type} (a b : X → X) (x : X) := b (a (b (a x)))
def right {X : Type} (a b : X → X) (x : X) := a (b (a (b x)))
def exchange (i : Fin 3) : Fin 3 := if i = 0 then 1 else if i = 1 then 0 else 2
def frame (i : Fin 3) : Fin 3 := if i = 0 then 0 else if i = 1 then 2 else 1

theorem legal : (∀ i, exchange (exchange i) = i) ∧ (∀ i, frame (frame i) = i) := by
  decide

theorem bitRead : left exchange frame 0 = 1 ∧ right exchange frame 0 = 2 := by
  decide

theorem shape (a : Bool → Bool) (inj : Function.Injective a) :
    (∀ x, a x = x) ∨ (∀ x, a x = !x) := by
  have n : a false ≠ a true := fun e => Bool.false_ne_true (inj e)
  cases u : a false <;> cases v : a true <;> simp_all [Bool.forall_bool]

theorem small (a b : Bool → Bool) (i : Function.Injective a) (j : Function.Injective b)
    (x : Bool) : left a b x = right a b x := by
  rcases shape a i with h|h <;> rcases shape b j with k|k <;>
    simp [left,right,h,k]

theorem cancellation {X : Type} (step : Bool → X → X)
    (inv : ∀ c x, step c (step c x) = x)
    (pre post : List Bool) (c : Bool) (x : X) :
    (pre ++ c :: c :: post).foldl (fun y z => step z y) x =
      (pre ++ post).foldl (fun y z => step z y) x := by
  simp [List.foldl_append,inv]

#print axioms legal
#print axioms bitRead
#print axioms shape
#print axioms small
#print axioms cancellation
end R85CY
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CY.legal, ``R85CY.bitRead, ``R85CY.shape, ``R85CY.small, ``R85CY.cancellation]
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
    IO.FS.writeFile "cy-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"