import Lean
import CZSensor
namespace R85DA
open R85CZ

def reader {Y : Type} [DecidableEq Y] (a b x z : Y) : Bool :=
  if x = a then decide (z = b) else if x = b then decide (z ≠ a) else decide (z = a)

theorem generatedReader (p x : Fin 3) :
    reader p (L p) x (L x) = true ∧ reader p (L p) x (R x) = false := by
  revert p x
  decide

theorem transport {Y : Type} [DecidableEq Y] (f : Fin 3 → Y) (h : Function.Injective f)
    (a b x z : Fin 3) : reader (f a) (f b) (f x) (f z) = reader a b x z := by
  have reflectEq : ∀ i j, f i = f j ↔ i = j := fun i j => ⟨fun e => h e,congrArg f⟩
  simp [reader,reflectEq,ne_eq]

theorem onePulse {Y : Type} [DecidableEq Y] (f : Fin 3 → Y) (h : Function.Injective f)
    (p x : Fin 3) :
    reader (f p) (f (L p)) (f x) (f (L x)) = true ∧
    reader (f p) (f (L p)) (f x) (f (R x)) = false := by
  rw [transport f h,transport f h]
  exact generatedReader p x

def flipFrame (x : Fin 3) : Fin 3 := if x = 0 then 0 else if x = 1 then 2 else 1

theorem hiddenFlip :
    Function.Injective flipFrame ∧ flipFrame 0 = 0 ∧ flipFrame (R 0) = L 0 := by
  have invol : ∀ x, flipFrame (flipFrame x) = x := by decide
  refine ⟨?_,by decide,by decide⟩
  intro x y e
  exact (invol x).symm.trans ((congrArg flipFrame e).trans (invol y))

theorem zeroPulse :
    ¬ ∃ d : Fin 3 → Fin 3 → Bool, ∀ (f : Fin 3 → Fin 3), Function.Injective f →
      ∀ x, d (f x) (f (L x)) = true ∧ d (f x) (f (R x)) = false := by
  rintro ⟨d,H⟩
  have a : d 0 (L 0) = true := (H id (fun _ _ e => e) 0).1
  have b := (H flipFrame hiddenFlip.1 0).2
  rw [hiddenFlip.2.1,hiddenFlip.2.2,a] at b
  contradiction

#print axioms generatedReader
#print axioms transport
#print axioms onePulse
#print axioms hiddenFlip
#print axioms zeroPulse
end R85DA
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DA.generatedReader, ``R85DA.transport, ``R85DA.onePulse, ``R85DA.hiddenFlip, ``R85DA.zeroPulse]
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