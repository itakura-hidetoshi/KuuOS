import DFWeights
open R85DF
namespace R85DG
abbrev Raw := W × Nat
def advance (gate : Raw → Bool) (x : Raw) (b : Bool) : Raw :=
  (R85DF.next x.1.1 x.1.2.1 x.1.2.2 (gate x) b, if gate x then 0 else x.2+1)
def rank (x : Raw) := x.1.1
variable (gate : Raw → Bool)

theorem growth (x : Raw) (b : Bool) (p : 0 < rank x) :
    rank x < rank (advance gate x b) :=
  rawGrowth _ _ _ _ _ p

theorem steps (w : List Bool) (x : Raw) (p : 0 < rank x) :
    rank x + w.length ≤ rank (w.foldl (advance gate) x) := by
  induction w generalizing x with
  | nil => simp
  | cons b w ih =>
    have h := growth gate x b p
    have t := ih (advance gate x b) (by omega)
    simp only [List.length_cons,List.foldl_cons]
    omega

theorem positiveRoot (w : List Bool) :
    w.length < rank (w.foldl (advance gate) ((1,1,1),0)) := by
  have h := steps gate w ((1,1,1),0) (by exact Nat.zero_lt_succ 0)
  change 1 + w.length ≤ _ at h
  omega

theorem boundedBack (x : Raw) (n : Nat)
    (h : ∃ y : Raw, 0 < rank y ∧ ∃ w : List Bool,
      w.length = n ∧ w.foldl (advance gate) y = x) : n < rank x := by
  obtain ⟨y,p,w,rfl,rfl⟩ := h
  have := steps gate w y p
  omega

theorem impossiblePool (P : Raw → Prop)
    (positiveOn : ∀ x, P x → 0 < rank x)
    (closed : ∀ x, P x → ∃ y b, P y ∧ advance gate y b = x) :
    ∀ x, ¬ P x := by
  have bad : ∀ n : Nat, ∀ x, rank x ≤ n → ¬ P x := by
    intro n
    induction n with
    | zero =>
      intro x h p
      have := positiveOn x p
      omega
    | succ n ih =>
      intro x h p
      obtain ⟨y,b,q,rfl⟩ := closed x p
      have := growth gate y b (positiveOn y q)
      exact ih y (by omega) q
  exact fun x => bad (rank x) x (Nat.le_refl _)

theorem newRoot (w v : List Bool) (x : Raw) (p : 0 < rank x)
    (extra : 0 < v.length) :
    (w ++ v).foldl (advance gate) x ≠ w.foldl (advance gate) x := by
  have h := steps gate w x p
  have k := steps gate v (w.foldl (advance gate) x) (by omega)
  rw [List.foldl_append]
  intro e
  rw [e] at k
  omega

#print axioms growth
#print axioms steps
#print axioms positiveRoot
#print axioms boundedBack
#print axioms impossiblePool
#print axioms newRoot
end R85DG
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DG.growth, ``R85DG.steps, ``R85DG.positiveRoot, ``R85DG.boundedBack, ``R85DG.impossiblePool, ``R85DG.newRoot]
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