import Lean
import R85CX
namespace R85CY
open R85CX
abbrev Tag := Nat × Bool × Bool
def rewind (z : Raw) : List Tag → Raw
  | [] => z
  | (k,on,b)::w => rewind (undo z k on b) w

def path (gate : Raw → Bool) (z : Raw) : List Tag → Raw → Prop
  | [], x => z = x ∧ 0 < mass x
  | (k,on,b)::w, x => ∃ y, y.skip = k ∧ gate y = on ∧ move gate y b = z ∧
      0 < mass y ∧ path gate y w x

def accepts (gate : Raw → Bool) (z : Raw) : List Tag → Prop
  | [] => 0 < mass z
  | (k,on,b)::w => valid gate z k on b ∧ accepts gate (undo z k on b) w

theorem taggedIff (gate : Raw → Bool) (z x : Raw) (w : List Tag) :
    path gate z w x ↔ accepts gate z w ∧ rewind z w = x := by
  induction w generalizing z with
  | nil =>
    simp only [path,accepts,rewind]
    constructor
    · rintro ⟨rfl,h⟩
      exact ⟨h,rfl⟩
    · rintro ⟨h,rfl⟩
      exact ⟨rfl,h⟩
  | cons t w ih =>
    obtain ⟨k,on,b⟩ := t
    simp only [path,accepts,rewind]
    constructor
    · rintro ⟨y,s,g,m,p,h⟩
      have e : undo z k on b = y := by rw [← m,← g,← s,undoMove]
      have a := (ih y).mp h
      unfold valid
      rw [e]
      exact ⟨⟨⟨g,m,p⟩,a.1⟩,a.2⟩
    · rintro ⟨⟨v,h⟩,e⟩
      have s : (undo z k on b).skip = k := by cases on <;> cases b <;> rfl
      exact ⟨_,s,v.1,v.2.1,v.2.2,(ih _).mpr ⟨h,e⟩⟩

theorem uniqueOrigin (gate : Raw → Bool) (z : Raw) (w : List Tag) :
    accepts gate z w ↔ ∃ x, path gate z w x ∧ ∀ y, path gate z w y → y = x := by
  constructor
  · intro h
    refine ⟨rewind z w,(taggedIff gate z (rewind z w) w).mpr ⟨h,rfl⟩,?_⟩
    intro y p
    exact ((taggedIff gate z y w).mp p).2.symm
  · rintro ⟨x,h,_⟩
    exact ((taggedIff gate z x w).mp h).1

theorem originBudget (gate : Raw → Bool) (z x : Raw) (w : List Tag)
    (h : path gate z w x) : 24^w.length * mass x ≤ mass z := by
  induction w generalizing z with
  | nil =>
    change z = x ∧ _ at h
    simp [h.1]
  | cons t w ih =>
    obtain ⟨k,on,b⟩ := t
    rw [path] at h
    obtain ⟨y,_,_,rfl,_,p⟩ := h
    rw [List.length_cons,Nat.pow_succ,Nat.mul_comm (24^w.length),Nat.mul_assoc]
    exact Nat.le_trans (Nat.mul_le_mul_left 24 (ih y p)) (growth gate y b)

#print axioms taggedIff
#print axioms uniqueOrigin
#print axioms originBudget
end R85CY
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CY.taggedIff, ``R85CY.uniqueOrigin, ``R85CY.originBudget]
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