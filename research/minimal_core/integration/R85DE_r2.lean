import DDRoom
import DDSide
import DDTree
open R85DA R85DB R85DC R85DD R85CZ
namespace R85DE
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (start : X)

def Seed (d : Nat) := ∃ u v w : List Bool, w.length = d ∧
    Safe step out (u.foldl step start) (v.foldl step start) w

theorem missingLevel (d : Nat) :
    stable step out (Here step start) d ↔ ¬ Seed step out start (d+1) := by
  constructor
  · rintro h ⟨u,v,w,e,k⟩
    have q := (safeIff step out _ _ _).mp k
    exact q.2 (h _ _ ⟨u,rfl⟩ ⟨v,rfl⟩ (fun t ht => q.1 t (by omega)) w (by omega))
  · rintro none x y ⟨u,rfl⟩ ⟨v,rfl⟩ k w le
    by_cases small : w.length ≤ d
    · exact k w small
    apply Classical.byContradiction
    intro gap
    exact none ⟨u,v,w,by omega,(safeIff step out _ _ _).mpr
      ⟨fun t ht => k t (by omega),gap⟩⟩

theorem machineGap :
    Machine step out (Here step start) ↔ ∃ d, ¬ Seed step out start (d+1) := by
  have closed : ∀ x b, Here step start x → Here step start (step x b) := by
    rintro x b ⟨u,rfl⟩
    exact ⟨u ++ [b],by simp [List.foldl_append]⟩
  rw [stableMachine step out _ closed]
  exact exists_congr (missingLevel step out start)

theorem extendPool (spawn : ∀ d, Seed step out start d → Seed step out start (d+1))
    (root : Seed step out start 42) : ¬ Machine step out (Here step start) := by
  intro m
  obtain ⟨d,miss⟩ := (machineGap step out start).mp m
  have allSeeds : ∀ n : Nat, Seed step out start (42+n) := by
    intro n
    induction n with
    | zero => exact root
    | succ n ih => exact spawn _ ih
  obtain ⟨u,v,w,l,s⟩ := allSeeds d
  exact miss (downward step out start u v w (d+1) (by omega) ((safeIff step out _ _ _).mp s))

def code (s : X) (d : Nat) : List Bool :=
  (probes d).map (R85CL.trace step out s)

theorem codeTest (x y : X) (d : Nat) (h : code step out x d = code step out y d) :
    matchUp step out d x y := by
  intro w hw
  have e : ∀ l : List (List Bool), l.map (R85CL.trace step out x) =
      l.map (R85CL.trace step out y) → w ∈ l →
      R85CL.trace step out x w = R85CL.trace step out y w := by
    intro l
    induction l with
    | nil => simp
    | cons t l ih =>
      intro p q
      rw [List.map_cons,List.map_cons,List.cons.injEq] at p
      rcases List.mem_cons.mp q with rfl|q
      · exact p.1
      · exact ih p.2 q
  exact e _ h (includes d w hw)

theorem collision (u v : List Bool) (d : Nat) (w : List Bool)
    (same : code step out (u.foldl step start) d = code step out (v.foldl step start) d)
    (l : w.length = d+1)
    (gap : R85CL.trace step out (u.foldl step start) w ≠ R85CL.trace step out (v.foldl step start) w) :
    Seed step out start (d+1) :=
  ⟨u,v,w,l,(safeIff step out _ _ _).mpr ⟨fun t ht => codeTest step out _ _ d same t (by omega),gap⟩⟩

theorem tree23 {A : Type} (obs : X → Query → Bool) (decode : A → Query → Bool)
    (P : X → Prop) (xs : List A) (t : Tree X) (ok : Certified obs P t)
    (covers : ∀ x, P x → ∃ a ∈ xs, ∀ q, decode a q = obs x q)
    (count : 4194304 < leaves t) (bits : Nat) (cap : xs.length ≤ 2^bits) :
    23 ≤ bits := by
  have b := treeBound obs decode P xs t ok covers
  apply Classical.byContradiction
  intro n
  have h : (2:Nat)^bits ≤ 2^22 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

def inferTurn {A : Type} [DecidableEq A] (x y z : A) : Option Bool :=
  if x = y then none else if z = x then some false else if z = y then some true else none

theorem inferBoth {A : Type} [DecidableEq A] (x y : A) (h : x ≠ y) :
    inferTurn x y x = some false ∧ inferTurn x y y = some true := by
  simp [inferTurn,h,Ne.symm h]

theorem ambiguous {A : Type} [DecidableEq A] (x z : A) : inferTurn x x z = none := by
  simp [inferTurn]

theorem composeTurn (p q r : Bool) :
    align (inferTurn p (!p) q) (inferTurn q (!q) r) = align (some p) (some r) := by
  cases p <;> cases q <;> cases r <;> rfl

theorem credit (before now target spent : Nat)
    (eq : now = before + spent) (legal : spent ≤ target) :
    target - (now-before) + spent = target := by omega

theorem noCredit (target : Nat) (pos : 0 < target) :
    ¬ ∃ f : Unit → Nat, ∀ n : Nat, n ≤ target → f () = target-n := by
  rintro ⟨f,h⟩
  have a := h 0 (Nat.zero_le _)
  have b := h target (Nat.le_refl _)
  omega

theorem meterHold (v : Option Nat) (a b : Nat) :
    compareEnergy none v a b = none := (missingEnergy v a b).1

#print axioms missingLevel
#print axioms machineGap
#print axioms extendPool
#print axioms codeTest
#print axioms collision
#print axioms tree23
#print axioms inferBoth
#print axioms ambiguous
#print axioms composeTurn
#print axioms credit
#print axioms noCredit
#print axioms meterHold
end R85DE
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DE.missingLevel, ``R85DE.machineGap, ``R85DE.extendPool, ``R85DE.codeTest, ``R85DE.collision, ``R85DE.tree23, ``R85DE.inferBoth, ``R85DE.ambiguous, ``R85DE.composeTurn, ``R85DE.credit, ``R85DE.noCredit, ``R85DE.meterHold]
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