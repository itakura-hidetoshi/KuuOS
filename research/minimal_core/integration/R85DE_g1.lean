import DEKernel
open R85DA R85DC R85DD
namespace R85DE
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (start : X)
abbrev Candidate := Query × Query × Query

def checkSeed (d : Nat) (u v w : Query) : Bool :=
  let x := u.foldl step start
  let y := v.foldl step start
  decide (w.length = d) &&
    ((probes d).all fun t => decide (t.length < d →
      R85CL.trace step out x t = R85CL.trace step out y t)) &&
    decide (R85CL.trace step out x w ≠ R85CL.trace step out y w)

theorem checkIff (d : Nat) (u v w : Query) :
    checkSeed step out start d u v w = true ↔
      w.length = d ∧ Safe step out (u.foldl step start) (v.foldl step start) w := by
  simp only [checkSeed,Bool.and_eq_true,decide_eq_true_eq,List.all_eq_true,safeIff]
  constructor
  · rintro ⟨⟨l,e⟩,g⟩
    exact ⟨l,fun t ht => e t (includes _ _ (by omega)) (by omega),g⟩
  · rintro ⟨l,e,g⟩
    exact ⟨⟨l,fun t _ ht => e t (by omega)⟩,g⟩

def generate (d budget : Nat) : List Candidate :=
  (probes budget).flatMap fun u =>
    (probes budget).flatMap fun v =>
      ((probes d).filter (checkSeed step out start d u v)).map fun w => (u,v,w)

theorem emitIff (d budget : Nat) (u v w : Query) :
    (u,v,w) ∈ generate step out start d budget ↔
    u ∈ probes budget ∧ v ∈ probes budget ∧ w ∈ probes d ∧ w.length = d ∧
    Safe step out (u.foldl step start) (v.foldl step start) w := by
  simp only [generate,List.mem_flatMap,List.mem_map,List.mem_filter,checkIff]
  constructor
  · rintro ⟨a,ha,b,hb,c,⟨hc,l,k⟩,e⟩
    cases e
    exact ⟨ha,hb,hc,l,k⟩
  · rintro ⟨a,b,c,l,k⟩
    exact ⟨u,a,v,b,w,⟨c,l,k⟩,rfl⟩

theorem eventual (d : Nat) :
    Seed step out start d ↔ ∃ n, ∀ m, n ≤ m → ∃ t, t ∈ generate step out start d m := by
  constructor
  · rintro ⟨u,v,w,l,k⟩
    refine ⟨u.length+v.length,?_⟩
    intro m hm
    exact ⟨(u,v,w),(emitIff step out start _ _ _ _ _).mpr
      ⟨includes _ _ (by omega),includes _ _ (by omega),includes _ _ (by omega),l,k⟩⟩
  · rintro ⟨n,h⟩
    obtain ⟨⟨u,v,w⟩,e⟩ := h n (Nat.le_refl _)
    exact ⟨u,v,w,((emitIff step out start _ _ _ _ _).mp e).2.2.2⟩

theorem machineSearch :
    Machine step out (Here step start) ↔ ∃ d, ∀ m, generate step out start (d+1) m = [] := by
  rw [machineGap]
  constructor
  · rintro ⟨d,h⟩
    refine ⟨d,?_⟩
    intro m
    cases e : generate step out start (d+1) m with
    | nil => rfl
    | cons t ts =>
      obtain ⟨u,v,w⟩ := t
      have k : (u,v,w) ∈ generate step out start (d+1) m := by rw [e]; simp
      exact (h ⟨u,v,w,((emitIff step out start _ _ _ _ _).mp k).2.2.2⟩).elim
  · rintro ⟨d,h⟩
    refine ⟨d,?_⟩
    intro s
    obtain ⟨n,k⟩ := (eventual step out start _).mp s
    obtain ⟨t,e⟩ := k n (Nat.le_refl _)
    rw [h n] at e
    contradiction

#print axioms checkIff
#print axioms emitIff
#print axioms eventual
#print axioms machineSearch
end R85DE
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DE.checkIff, ``R85DE.emitIff, ``R85DE.eventual, ``R85DE.machineSearch]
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