import Lean
import CYSensor
namespace R85CZ
open R85CY
abbrev L := left exchange frame
abbrev R := right exchange frame

theorem different (x : Fin 3) : L x ≠ R x := by
  revert x
  decide

theorem afterSuffix (f : Fin 3 → Fin 3) (h : Function.Injective f) (x : Fin 3) :
    f (L x) ≠ f (R x) := fun e => different x (h e)

theorem orientation (x y : Fin 3) (n : x ≠ y) :
    ∃ i : Fin 3, (x = L i ∧ y = R i) ∨ (y = L i ∧ x = R i) := by
  revert x y
  decide

theorem universalRead {Y : Type} (d : Fin 3 → Y) :
    (∀ x, d (L x) ≠ d (R x)) ↔ Function.Injective d := by
  constructor
  · intro h x y e
    by_cases n : x = y
    · exact n
    obtain ⟨i,p⟩ := orientation x y n
    rcases p with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact (h i e).elim
    · exact (h i e.symm).elim
  · exact fun h x e => different x (h e)

theorem fixedBitFails (d : Fin 3 → Bool) :
    ¬ ∀ x, d (L x) ≠ d (R x) := by
  intro h
  have j := (universalRead d).mp h
  have a : d 0 ≠ d 1 := fun e => (by decide : (0:Fin 3) ≠ 1) (j e)
  have b : d 0 ≠ d 2 := fun e => (by decide : (0:Fin 3) ≠ 2) (j e)
  have c : d 1 ≠ d 2 := fun e => (by decide : (1:Fin 3) ≠ 2) (j e)
  cases u : d 0 <;> cases v : d 1 <;> cases w : d 2 <;> simp_all

theorem calibrated (x : Fin 3) (f : Fin 3 → Fin 3) (h : Function.Injective f) :
    ∃ d : Fin 3 → Bool, d (f (L x)) = true ∧ d (f (R x)) = false := by
  exact ⟨fun y => decide (y = f (L x)), by simp [(afterSuffix f h x).symm]⟩

theorem hiddenOrigin :
    ¬ ∃ d : Fin 3 → Bool, ∀ x, d (L x) = true ∧ d (R x) = false := by
  rintro ⟨d,h⟩
  apply fixedBitFails d
  intro x
  rw [(h x).1,(h x).2]
  decide

#print axioms different
#print axioms afterSuffix
#print axioms orientation
#print axioms universalRead
#print axioms fixedBitFails
#print axioms calibrated
#print axioms hiddenOrigin
end R85CZ
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CZ.different, ``R85CZ.afterSuffix, ``R85CZ.orientation, ``R85CZ.universalRead, ``R85CZ.fixedBitFails, ``R85CZ.calibrated, ``R85CZ.hiddenOrigin]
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
    IO.FS.writeFile "cz-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"