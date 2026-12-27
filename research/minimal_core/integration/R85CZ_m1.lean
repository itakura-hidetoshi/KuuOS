import Lean
import R85CW
namespace R85CZ
open R85CW

-- Prefix cost c of q out of n requests with observed total t.
def compatible (n q t c : Nat) :=
  c ≤ t ∧ (q = 0 → c = 0) ∧ (q = n → c = t)

theorem possible (n q t b : Nat) :
    (∃ c, compatible n q t c ∧ b < c) ↔ 0 < q ∧ b < t := by
  unfold compatible
  constructor
  · rintro ⟨c,h,k⟩
    omega
  · intro h
    exact ⟨t,by omega⟩

theorem forced (n q t b : Nat) (hp : 0 < n) :
    (∀ c, compatible n q t c → b < c) ↔ q = n ∧ b < t := by
  unfold compatible
  constructor
  · intro h
    by_cases k : q = n
    · exact ⟨k,h t (by omega)⟩
    · have m := h 0 (by omega)
      omega
  · intro h c k
    omega

theorem indistinguishable (n q t b : Nat) (p : 0 < q) (k : q < n) (e : b < t) :
    ¬ ∃ d : Bool, ∀ c, compatible n q t c → d = decide (b < c) := by
  rintro ⟨d,h⟩
  have a := h 0 (by unfold compatible; omega)
  have z := h t (by unfold compatible; omega)
  simp [e] at a z
  exact Bool.false_ne_true (a.symm.trans z)

theorem shiftBlock (r : Nat → Bool → Bool) (d s : Nat) (hp : ∀ t, r (t+s) = r t)
    (t n : Nat) : block r d (t+s) n = block r d t n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [block,ih]
    rw [Nat.add_right_comm t s (n*d),hp]

theorem reducedReturn (x : Nat → Bool) (r : Nat → Bool → Bool) (d m : Nat)
    (h : ∀ t, x (t+d) = r t (x t)) (hp : ∀ t, r (t+m*d) = r t) (t : Nat) :
    x (t+m*d+m*d+m*d) = x (t+m*d) := by
  have tri : ∀ (f : Bool → Bool) b, f (f (f b)) = f b := by
    intro f b
    cases a : f false <;> cases k : f true <;> cases b <;> simp [a,k]
  rw [blockLaw x r d h (t+m*d+m*d) m,blockLaw x r d h (t+m*d) m,
    blockLaw x r d h t m,shiftBlock r d (m*d) hp (t+m*d),shiftBlock r d (m*d) hp t]
  exact tri _ _

theorem lockedIff (x : Nat → Bool) (r : Nat → Bool → Bool) (d m : Nat)
    (h : ∀ t, x (t+d) = r t (x t)) :
    (∀ t, x (t+m*d) = x t) ↔ ∀ t, period (block r d t m) (x t) = x t := by
  simp only [blockLaw x r d h]

#print axioms possible
#print axioms forced
#print axioms indistinguishable
#print axioms shiftBlock
#print axioms reducedReturn
#print axioms lockedIff
end R85CZ
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CZ.possible, ``R85CZ.forced, ``R85CZ.indistinguishable, ``R85CZ.shiftBlock, ``R85CZ.reducedReturn, ``R85CZ.lockedIff]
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