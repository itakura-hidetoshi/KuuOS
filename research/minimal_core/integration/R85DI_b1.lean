import DILocal
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH
namespace R85DI
variable {X A : Type} (read : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X)
    (ok : Certified read P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = read x q)
include ok covers in
theorem anyBits (k : Nat) (count : 2^k < leaves t)
    (bits : Nat) (cap : xs.length ≤ 2^bits) : k+1 ≤ bits := by
  have h := treeBound read decode P xs t ok covers
  apply Classical.byContradiction
  intro low
  have small : (2:Nat)^bits ≤ 2^k := Nat.pow_le_pow_right (by decide) (by omega)
  omega

include ok covers in
theorem bits27 (count : 67108864 < leaves t) (bits : Nat) (cap : xs.length ≤ 2^bits) :
    27 ≤ bits := anyBits read decode P xs t ok covers 26 count bits cap

include ok covers in
theorem surplus (k : Nat) (count : 2^k < leaves t) :
    2^k < xs.length :=
  Nat.lt_of_lt_of_le count (treeBound read decode P xs t ok covers)
end R85DI

#print axioms R85DI.anyBits
#print axioms R85DI.bits27
#print axioms R85DI.surplus
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.anyBits, ``R85DI.bits27, ``R85DI.surplus]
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
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"