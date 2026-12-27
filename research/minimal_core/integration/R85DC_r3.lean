import DBPre
open R85DA R85DB R85CL R85CZ
namespace R85DC
variable {X : Type} (step : X → Bool → X) (out : X → Bool)

inductive Safe : X → X → List Bool → Prop where
  | stop (x y : X) (gap : out x ≠ out y) : Safe x y []
  | more (x y : X) (b : Bool) (w : List Bool)
      (eq : out x = out y)
      (side : ∀ v : List Bool, v.length < w.length →
        R85CL.trace step out (step x (!b)) v = R85CL.trace step out (step y (!b)) v)
      (rest : Safe (step x b) (step y b) w) : Safe x y (b::w)

theorem safeIff (x y : X) (w : List Bool) : Safe step out x y w ↔ shortest step out x y w := by
  induction w generalizing x y with
  | nil =>
    constructor
    · intro h
      cases h with
      | stop _ _ e => exact ⟨fun v hv => (Nat.not_lt_zero _ hv).elim,e⟩
    · intro h; exact .stop x y h.2
  | cons b w ih =>
    rw [liftIff]
    constructor
    · intro h
      cases h with
      | more _ _ _ _ eq side rest => exact ⟨eq,(ih _ _).mp rest,side⟩
    · rintro ⟨eq,k,side⟩
      exact .more x y b w eq side ((ih _ _).mpr k)

theorem variableSeeds (start : X)
    (h : ∀ n : Nat, ∃ u v w : List Bool, n ≤ w.length ∧
      Safe step out (u.foldl step start) (v.foldl step start) w) :
    ¬ finiteResponses step out (fun x => ∃ u : List Bool, u.foldl step start = x) := by
  apply (infiniteIff step out start).mpr
  apply witnessSpine
  intro n
  obtain ⟨u,v,w,k,p⟩ := h n
  exact ⟨_,_,w,⟨u,rfl⟩,⟨v,rfl⟩,k,(safeIff step out _ _ w).mp p⟩

def Machine (P : X → Prop) :=
  ∃ xs : List X, ∃ norm : X → X, (∀ x, P x → norm x ∈ xs ∧ P (norm x)) ∧
  ∀ x, P x → ∀ w : List Bool,
    R85CL.trace step out x w = R85CL.trace (fun y b => norm (step y b)) out (norm x) w

theorem machineIff (P : X → Prop) (closed : ∀ x b, P x → P (step x b)) :
    Machine step out P ↔ finiteResponses step out P := by
  classical
  constructor
  · rintro ⟨xs,f,k,h⟩
    apply finiteCode step out P f xs (fun x hx => (k x hx).1)
    intro x y hx hy e w
    rw [h x hx,h y hy,e]
  · rintro ⟨xs,h⟩
    let f : X → X := fun x => if hx : P x then Classical.choose (h x hx) else x
    have norm : ∀ x, P x → f x ∈ xs ∧ P (f x) ∧ ∀ w,
        R85CL.trace step out x w = R85CL.trace step out (f x) w := by
      intro x hx
      simp only [f,dif_pos hx]
      exact Classical.choose_spec (h x hx)
    refine ⟨xs,f,fun x hx => ⟨(norm x hx).1,(norm x hx).2.1⟩,?_⟩
    intro x hx w
    induction w generalizing x with
    | nil => exact (norm x hx).2.2 []
    | cons b w ih =>
      rw [(norm x hx).2.2 (b::w)]
      exact ih (step (f x) b) (closed _ _ (norm x hx).2.1)

theorem stableMachine (P : X → Prop) (closed : ∀ x b, P x → P (step x b)) :
    Machine step out P ↔ ∃ d, stable step out P d :=
  (machineIff step out P closed).trans (finiteCriterion step out P closed)

theorem bitFloor (bits : Nat) (capacity : 1048576 < 2^bits) : 21 ≤ bits := by
  apply Classical.byContradiction
  intro n
  have t : (2:Nat)^bits ≤ 2^20 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

def sideRead {Y : Type} [DecidableEq Y] (p a b x z : Y) :=
  (reader p a x z, reader p b x z)

theorem unoriented {Y : Type} [DecidableEq Y] (f : Fin 3 → Y) (hf : Function.Injective f)
    (p x : Fin 3) :
    sideRead (f p) (f (L p)) (f (R p)) (f x) (f (L x)) = (true,false) ∧
    sideRead (f p) (f (L p)) (f (R p)) (f x) (f (R x)) = (false,true) := by
  unfold sideRead
  rw [(onePulse f hf p x).1,(onePulse f hf p x).2,transport f hf,transport f hf]
  revert p x
  decide

theorem noAbsolute :
    ¬ ∃ d : Fin 3 → Fin 3 → Fin 3 → Fin 3 → Fin 3 → Bool, ∀ p x,
      d p (L p) (R p) x (L x) = true ∧ d p (R p) (L p) x (L x) = true ∧
      d (flipFrame p) (flipFrame (R p)) (flipFrame (L p)) (flipFrame x) (flipFrame (R x)) = false := by
  rintro ⟨d,h⟩
  have bad := (h 0 0).2.2
  simp only [swapped.1,swapped.2] at bad
  rw [(h (flipFrame 0) (flipFrame 0)).1] at bad
  contradiction

theorem recoveryImpossible {H A B : Type} (keep : H → A) (rule : H → B)
    (x y : H) (same : keep x = keep y) (gap : rule x ≠ rule y) :
    ¬ ∃ restore : A → B, ∀ h, restore (keep h) = rule h := by
  rintro ⟨f,k⟩
  exact gap ((k x).symm.trans ((congrArg f same).trans (k y)))

theorem recoveryIff {H A B : Type} [Nonempty B] (keep : H → A) (rule : H → B) :
    (∃ restore : A → B, ∀ h, restore (keep h) = rule h) ↔
    ∀ x y, keep x = keep y → rule x = rule y := by
  classical
  constructor
  · rintro ⟨f,h⟩ x y e
    exact (h x).symm.trans ((congrArg f e).trans (h y))
  · intro h
    refine ⟨fun a => if k : ∃ x, keep x = a then rule (Classical.choose k) else Classical.choice (inferInstance : Nonempty B),?_⟩
    intro x
    have k : ∃ y, keep y = keep x := ⟨x,rfl⟩
    simp only [dif_pos k]
    exact h _ _ (Classical.choose_spec k)

#print axioms safeIff
#print axioms variableSeeds
#print axioms machineIff
#print axioms stableMachine
#print axioms bitFloor
#print axioms unoriented
#print axioms noAbsolute
#print axioms recoveryImpossible
#print axioms recoveryIff
end R85DC
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DC.safeIff, ``R85DC.variableSeeds, ``R85DC.machineIff, ``R85DC.stableMachine, ``R85DC.bitFloor, ``R85DC.unoriented, ``R85DC.noAbsolute, ``R85DC.recoveryImpossible, ``R85DC.recoveryIff]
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
    IO.FS.writeFile "dc-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"