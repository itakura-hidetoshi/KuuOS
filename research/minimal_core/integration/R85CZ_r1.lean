import Lean
import R85CYP
namespace R85CZ
open R85CL R85CX R85CY
variable {X A : Type} (step : X → A → X) (out : X → Bool)

def matchUp (d : Nat) (x y : X) :=
  ∀ w : List A, w.length ≤ d → trace step out x w = trace step out y w

theorem successor (d : Nat) (x y : X) :
    matchUp step out (d+1) x y ↔ out x = out y ∧
      ∀ a, matchUp step out d (step x a) (step y a) := by
  constructor
  · intro h
    refine ⟨h [] (Nat.zero_le _),?_⟩
    intro a w hw
    exact h (a::w) (Nat.succ_le_succ hw)
  · rintro ⟨e,m⟩ w le
    cases w with
    | nil => exact e
    | cons a w => exact m a w (Nat.le_of_succ_le_succ le)

theorem pullQuery (x y : X) (u w : List A)
    (h : trace step out (u.foldl step x) w ≠ trace step out (u.foldl step y) w) :
    trace step out x (u ++ w) ≠ trace step out y (u ++ w) := by
  simpa only [trace,List.foldl_append] using h

-- No inference from stability on a finite sample without forward closure.
theorem closedTest (R : X → Prop) (forward : ∀ x a, R x → R (step x a))
    (d : Nat) (separates : ∀ x y, R x → R y → matchUp step out d x y →
      matchUp step out (d+1) x y)
    (x y : X) (hx : R x) (hy : R y) (eq : matchUp step out d x y) (w : List A) :
    trace step out x w = trace step out y w := by
  induction w generalizing x y with
  | nil => exact eq [] (Nat.zero_le _)
  | cons a w ih =>
    have h := (successor step out d x y).mp (separates x y hx hy eq)
    exact ih _ _ (forward x a hx) (forward y a hy) (h.2 a)

theorem extendTag (gate : Raw → Bool) (z : Raw) (t : Tag) (w : List Tag) :
    accepts gate z (t::w) ↔ ∃ y, y.skip = t.1 ∧ gate y = t.2.1 ∧
      move gate y t.2.2 = z ∧ 0 < mass y ∧ accepts gate y w := by
  obtain ⟨k,on,b⟩ := t
  constructor
  · intro h
    obtain ⟨x,p,_⟩ := (uniqueOrigin gate z ((k,on,b)::w)).mp h
    rw [path] at p
    obtain ⟨y,s,g,m,v,r⟩ := p
    exact ⟨y,s,g,m,v,((taggedIff gate y x w).mp r).1⟩
  · rintro ⟨y,s,g,m,v,h⟩
    obtain ⟨x,p,_⟩ := (uniqueOrigin gate y w).mp h
    have a : path gate z ((k,on,b)::w) x := by
      rw [path]
      exact ⟨y,s,g,m,v,p⟩
    exact ((taggedIff gate z x _).mp a).1

theorem startPositive (gate : Raw → Bool) (z x : Raw) (w : List Tag)
    (h : path gate z w x) : 0 < mass x := by
  induction w generalizing z with
  | nil => rw [path] at h; exact h.2
  | cons t w ih =>
    obtain ⟨k,on,b⟩ := t
    rw [path] at h
    obtain ⟨y,_,_,_,_,p⟩ := h
    exact ih y p

theorem noCap (gate : Raw → Bool) (z : Nat → Raw) (w : Nat → List Tag)
    (yes : ∀ n, accepts gate (z n) (w n)) (len : ∀ n, (w n).length = n)
    (n : Nat) :
    24^n ≤ mass (z n) := by
  have h := originBudget gate (z n) (rewind (z n) (w n)) (w n)
    ((taggedIff gate _ _ _).mpr ⟨yes n,rfl⟩)
  rw [len] at h
  exact Nat.le_trans (Nat.le_mul_of_pos_right _ (startPositive gate (z n) (rewind (z n) (w n)) (w n) ((taggedIff gate _ _ _).mpr ⟨yes n,rfl⟩))) h

#print axioms successor
#print axioms pullQuery
#print axioms closedTest
#print axioms extendTag
#print axioms startPositive
#print axioms noCap
end R85CZ
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CZ.successor, ``R85CZ.pullQuery, ``R85CZ.closedTest, ``R85CZ.extendTag, ``R85CZ.startPositive, ``R85CZ.noCap]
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