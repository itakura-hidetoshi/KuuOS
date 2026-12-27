import DDRoom
import DDSide
import DDTree
open R85DC R85DD
namespace R85DE

def Inj3 (f : Fin 3 → Fin 3) := f 0 ≠ f 1 ∧ f 0 ≠ f 2 ∧ f 1 ≠ f 2

theorem third (a b c d : Fin 3) (u : a ≠ b) (v : a ≠ c) (w : b ≠ c)
    (r : a ≠ d) (s : b ≠ d) : c = d := by
  omega

theorem twoLinks (f g : Fin 3 → Fin 3) (p : Inj3 f) (q : Inj3 g)
    (a : f 0 = g 0) (b : f 1 = g 1) : f = g := by
  have k : f 2 = g 2 := third (f 0) (f 1) _ _ p.1 p.2.1 p.2.2
    (by rw [a]; exact q.2.1) (by rw [b]; exact q.2.2)
  funext i
  have h : i = 0 ∨ i = 1 ∨ i = 2 := by omega
  rcases h with rfl|rfl|rfl
  · exact a
  · exact b
  · exact k

theorem oneLink :
    ∃ f g : Fin 3 → Fin 3, Inj3 f ∧ Inj3 g ∧ f 0 = g 0 ∧ f 1 ≠ g 1 := by
  refine ⟨id,fun i => if i = 0 then 0 else if i = 1 then 2 else 1,?_⟩
  unfold Inj3
  decide

theorem transportUnique {Y : Type} (read : (Fin 3 → Fin 3) → Y)
    (f g : Fin 3 → Fin 3) (p : Inj3 f) (q : Inj3 g)
    (a : f 0 = g 0) (b : f 1 = g 1) : read f = read g :=
  congrArg read (twoLinks f g p q a b)

theorem lostReceipt (cap seen total hidden : Nat)
    (ledger : total = seen+hidden) (legal : total ≤ cap) :
    total-seen = hidden ∧ cap-total+seen+hidden = cap := by omega

theorem partialHold (cap seen a b : Nat) (ha : seen+a ≤ cap) (hb : seen+b ≤ cap)
    (gap : a ≠ b) : cap-(seen+a) ≠ cap-(seen+b) := by omega

theorem rebuildGrammar {H Obs G : Type} [Nonempty G]
    (keep : H → Obs) (grammar : H → G) (best : G → Nat)
    (unique : ∀ x y, keep x = keep y → grammar x = grammar y) :
    ∃ restore : Obs → G, ∀ x, best (restore (keep x)) = best (grammar x) := by
  obtain ⟨r,k⟩ := (recoveryIff keep grammar).mpr unique
  exact ⟨r,fun x => congrArg best (k x)⟩

#print axioms third
#print axioms twoLinks
#print axioms oneLink
#print axioms transportUnique
#print axioms lostReceipt
#print axioms partialHold
#print axioms rebuildGrammar
end R85DE
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DE.third, ``R85DE.twoLinks, ``R85DE.oneLink, ``R85DE.transportUnique, ``R85DE.lostReceipt, ``R85DE.partialHold, ``R85DE.rebuildGrammar]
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