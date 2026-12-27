import DCGuard
open R85DC R85DA R85DB R85CZ
namespace R85DD
variable {X : Type} (step : X → Bool → X) (out : X → Bool) (start : X)
abbrev Hist := List Bool
def Here (x : X) := ∃ u : Hist, u.foldl step start = x

def Room (R : X → X → Prop) : Nat → X → X → Prop
  | 0, x, y => Here step start x ∧ Here step start y
  | n+1, x, y => ∃ a b : X, ∃ i : Bool, step a i = x ∧ step b i = y ∧
      out a = out b ∧ R (step a (!i)) (step b (!i)) ∧ Room R n a b

theorem grow (R : X → X → Prop) (hr : Preserved step out R)
    (n : Nat) (x y : X) (w : Hist) (p : Safe step out x y w)
    (k : Room step out start R n x y) :
    ∃ u v t : Hist, t.length = w.length+n ∧
      Safe step out (u.foldl step start) (v.foldl step start) t := by
  induction n generalizing x y w with
  | zero =>
    rw [Room] at k
    obtain ⟨⟨u,rfl⟩,⟨v,rfl⟩⟩ := k
    exact ⟨u,v,w,rfl,p⟩
  | succ n ih =>
    rw [Room] at k
    obtain ⟨a,b,i,rfl,rfl,e,r,s⟩ := k
    have q := certifiedPreimage step out R hr a b i w e r p
    obtain ⟨u,v,t,l,h⟩ := ih a b (i::w) ((safeIff step out _ _ _).mpr q) s
    rw [List.length_cons] at l
    exact ⟨u,v,t,by omega,h⟩

theorem excludeMachine (R : X → X → Prop) (hr : Preserved step out R)
    (pool : ∀ n : Nat, ∃ x y : X, ∃ w : Hist, w.length = 42 ∧
      Safe step out x y w ∧ Room step out start R n x y) :
    ¬ Machine step out (Here step start) := by
  intro m
  have closed : ∀ x i, Here step start x → Here step start (step x i) := by
    rintro x i ⟨u,rfl⟩
    exact ⟨u ++ [i],by rw [List.foldl_append]; rfl⟩
  apply variableSeeds step out start _ ((machineIff step out _ closed).mp m)
  intro n
  obtain ⟨x,y,w,_,p,k⟩ := pool n
  obtain ⟨u,v,t,l,h⟩ := grow step out start R hr n x y w p k
  exact ⟨u,v,t,by omega,h⟩

theorem bit22 (bits : Nat) (capacity : 2097152 < 2^bits) : 22 ≤ bits := by
  apply Classical.byContradiction
  intro n
  have t : (2:Nat)^bits ≤ 2^21 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

def align (p q : Option Bool) : Option Bool := do
  let a ← p
  let b ← q
  return a != b

theorem sync (x y z : Bool) :
    align (align (some x) (some y)) (align (some y) (some z)) =
      align (some x) (some z) := by
  cases x <;> cases y <;> cases z <;> rfl

theorem erase (x : Option Bool) : align x none = none ∧ align none x = none := by
  cases x <;> exact ⟨rfl,rfl⟩

theorem forget {A B : Type} [Nonempty B] (rule : Hist → B) (keep : Hist → A)
    (extend : A → Bool → A) (update : ∀ h i, keep (h ++ [i]) = extend (keep h) i)
    (same : ∀ h k, keep h = keep k → rule h = rule k) :
    ∃ f : A → B, ∀ h w : Hist, f (w.foldl extend (keep h)) = rule (h ++ w) := by
  obtain ⟨f,hf⟩ := (recoveryIff keep rule).mpr same
  refine ⟨f,?_⟩
  intro h w
  induction w generalizing h with
  | nil => simpa using hf h
  | cons i w ih =>
    rw [List.foldl_cons,← update,ih,List.append_assoc]
    rfl

theorem overhead (x y a b ea eb cost : Nat)
    (xa : x ≤ a+ea) (ax : a ≤ x+ea) (yb : y ≤ b+eb) (byy : b ≤ y+eb)
    (h : compareEnergy (some (x+cost)) (some y) ea eb = some true) :
    a+cost < b := by
  have t := jointEnergy (x+cost) y (a+cost) b ea eb (by omega) (by omega) yb byy true h
  exact of_decide_eq_true t.symm


#print axioms grow
#print axioms excludeMachine
#print axioms bit22
#print axioms sync
#print axioms erase
#print axioms forget
#print axioms overhead
end R85DD
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DD.grow, ``R85DD.excludeMachine, ``R85DD.bit22, ``R85DD.sync, ``R85DD.erase, ``R85DD.forget, ``R85DD.overhead]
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