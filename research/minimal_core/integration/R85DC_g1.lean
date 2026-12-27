import DCResponse
open R85CZ R85CX R85DB
namespace R85DC
variable {X : Type} (step : X → Bool → X) (out : X → Bool)

def Preserved (R : X → X → Prop) :=
  ∀ x y, R x y → out x = out y ∧ ∀ b, R (step x b) (step y b)

theorem sideSafe (R : X → X → Prop) (h : Preserved step out R)
    (x y : X) (p : R x y) (w : List Bool) :
    R85CL.trace step out x w = R85CL.trace step out y w := by
  induction w generalizing x y with
  | nil => exact (h x y p).1
  | cons b w ih => exact ih _ _ ((h x y p).2 b)

theorem certifiedPreimage (R : X → X → Prop) (h : Preserved step out R)
    (x y : X) (b : Bool) (w : List Bool) (same : out x = out y)
    (other : R (step x (!b)) (step y (!b)))
    (along : Safe step out (step x b) (step y b) w) :
    shortest step out x y (b::w) :=
  (safeIff step out x y _).mp (.more x y b w same
    (fun v _ => sideSafe step out R h _ _ other v) along)

def contexts {A : Type} : List A → List (List A)
  | [] => [[]]
  | a::l => (a::l)::contexts l

theorem contextIff {A : Type} (h w : List A) :
    w ∈ contexts h ↔ ∃ u, h = u ++ w := by
  induction h with
  | nil =>
    constructor
    · intro e
      have : w = [] := by simpa [contexts] using e
      exact ⟨[],by simp [this]⟩
    · rintro ⟨u,e⟩
      have t := congrArg List.length e
      simp only [List.length_nil,List.length_append] at t
      have z : w.length = 0 := by omega
      simp [contexts,List.eq_nil_of_length_eq_zero z]
  | cons a l ih =>
    rw [contexts,List.mem_cons,ih]
    constructor
    · rintro (rfl|⟨u,e⟩)
      · exact ⟨[],rfl⟩
      · exact ⟨a::u,by rw [e]; rfl⟩
    · rintro ⟨u,e⟩
      cases u with
      | nil => exact Or.inl e.symm
      | cons b u => exact Or.inr ⟨u,(List.cons.inj e).2⟩

theorem retainedSuffix {A : Type} (h w : List A) (a : A) (p : w ∈ contexts h) :
    w ++ [a] ∈ contexts (h ++ [a]) := by
  obtain ⟨u,e⟩ := (contextIff h w).mp p
  exact (contextIff _ _).mpr ⟨u,by rw [e,List.append_assoc]⟩

def compareEnergy (a b : Option Nat) (ea eb : Nat) : Option Bool :=
  match a,b with
  | some x,some y => if x+ea < y-eb then some true else
                      if y+eb ≤ x-ea then some false else none
  | _,_ => none

theorem missingEnergy (a : Option Nat) (ea eb : Nat) :
    compareEnergy none a ea eb = none ∧ compareEnergy a none ea eb = none := by
  cases a <;> exact ⟨rfl,rfl⟩

theorem jointEnergy (x y a b ea eb : Nat)
    (xa : x ≤ a+ea) (ax : a ≤ x+ea) (yb : y ≤ b+eb) (byy : b ≤ y+eb)
    (k : Bool) (known : compareEnergy (some x) (some y) ea eb = some k) :
    k = decide (a < b) := by
  simp only [compareEnergy] at known
  split at known
  · have h : a < b := by omega
    simpa [h] using (Option.some.inj known).symm
  · split at known
    · have h : ¬ a < b := by omega
      simpa [h] using (Option.some.inj known).symm
    · contradiction

#print axioms sideSafe
#print axioms certifiedPreimage
#print axioms contextIff
#print axioms retainedSuffix
#print axioms missingEnergy
#print axioms jointEnergy
end R85DC
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DC.sideSafe, ``R85DC.certifiedPreimage, ``R85DC.contextIff, ``R85DC.retainedSuffix, ``R85DC.missingEnergy, ``R85DC.jointEnergy]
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