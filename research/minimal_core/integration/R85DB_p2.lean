import DABridge
open R85DA R85CZ R85CL
namespace R85DB
variable {X : Type} (step : X → Bool → X) (out : X → Bool)

def shortest (x y : X) (w : List Bool) :=
  (∀ v : List Bool, v.length < w.length → R85CL.trace step out x v = R85CL.trace step out y v) ∧
    R85CL.trace step out x w ≠ R85CL.trace step out y w

theorem liftIff (x y : X) (b : Bool) (w : List Bool) :
    shortest step out x y (b::w) ↔
    out x = out y ∧ shortest step out (step x b) (step y b) w ∧
    ∀ v : List Bool, v.length < w.length →
      R85CL.trace step out (step x (!b)) v = R85CL.trace step out (step y (!b)) v := by
  constructor
  · rintro ⟨small,gap⟩
    refine ⟨small [] (Nat.succ_pos _),⟨?_,gap⟩,?_⟩
    · intro v h
      exact small (b::v) (Nat.succ_lt_succ h)
    · intro v h
      exact small ((!b)::v) (Nat.succ_lt_succ h)
  · rintro ⟨e,⟨l,gap⟩,r⟩
    refine ⟨?_,gap⟩
    intro v h
    cases v with
    | nil => exact e
    | cons a v =>
      have q : v.length < w.length := Nat.lt_of_succ_lt_succ h
      by_cases k : a = b
      · subst a; exact l v q
      · have j : a = (!b) := by cases a <;> cases b <;> simp at k ⊢
        subst a
        exact r v q

theorem witnessSpine (P : X → Prop)
    (paths : ∀ n : Nat, ∃ x y w, P x ∧ P y ∧ n ≤ List.length w ∧ shortest step out x y w) :
    spine (freshWord step out P) := by
  apply (spineIff _).mpr
  intro n
  obtain ⟨x,y,w,hx,hy,l,g⟩ := paths n
  exact ⟨w,l,by rw [List.nil_append]; exact ⟨x,y,hx,hy,g⟩⟩

theorem noFixedMemory (start : X)
    (paths : ∀ n : Nat, ∃ u v w : List Bool, n ≤ w.length ∧
      shortest step out (u.foldl step start) (v.foldl step start) w)
    {A : Type} (enc : X → A) (codes : List A)
    (total : ∀ w : List Bool, enc (w.foldl step start) ∈ codes) :
    ∃ u v : List Bool, enc (u.foldl step start) = enc (v.foldl step start) ∧
      apart step out (u.foldl step start) (v.foldl step start) := by
  refine spineNoCode step out start enc codes (witnessSpine step out _ ?_) total
  intro n
  obtain ⟨u,v,w,l,g⟩ := paths n
  exact ⟨_,_,w,⟨u,rfl⟩,⟨v,rfl⟩,l,g⟩

#print axioms liftIff
#print axioms witnessSpine
#print axioms noFixedMemory
end R85DB
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DB.liftIff, ``R85DB.witnessSpine, ``R85DB.noFixedMemory]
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
    IO.FS.writeFile "p2-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"