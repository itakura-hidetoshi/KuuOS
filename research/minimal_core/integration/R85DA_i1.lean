import Lean
import DAReach
namespace R85DA
open R85CL R85CZ
variable {X : Type} (step : X → Bool → X) (out : X → Bool)

def probes : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [] :: ((probes n).map (false :: ·) ++ (probes n).map (true :: ·))

theorem includes (n : Nat) (w : List Bool) (h : w.length ≤ n) : w ∈ probes n := by
  induction n generalizing w with
  | zero => cases w <;> simp_all [probes]
  | succ n ih =>
    cases w with
    | nil => simp [probes]
    | cons b w =>
      have k := ih w (Nat.le_of_succ_le_succ h)
      cases b <;> simp [probes,k]

theorem representatives (qs : List (List Bool)) (P : X → Prop) :
    ∃ xs : List X, ∀ x, P x → ∃ y ∈ xs, P y ∧
      ∀ q ∈ qs, trace step out x q = trace step out y q := by
  classical
  induction qs generalizing P with
  | nil =>
    by_cases e : ∃ x, P x
    · obtain ⟨y,k⟩ := e
      exact ⟨[y],fun _ _ => ⟨y,by simp,k,by simp⟩⟩
    · exact ⟨[],fun x k => (e ⟨x,k⟩).elim⟩
  | cons a qs ih =>
    obtain ⟨l,p⟩ := ih (fun x => P x ∧ trace step out x a = false)
    obtain ⟨r,t⟩ := ih (fun x => P x ∧ trace step out x a = true)
    refine ⟨l++r,?_⟩
    intro x k
    cases h : trace step out x a with
    | false =>
      obtain ⟨y,m,⟨u,v⟩,f⟩ := p x ⟨k,h⟩
      refine ⟨y,List.mem_append.mpr (.inl m),u,?_⟩
      intro q g
      rcases List.mem_cons.mp g with e | z
      · subst q; exact h.trans v.symm
      · exact f q z
    | true =>
      obtain ⟨y,m,⟨u,v⟩,f⟩ := t x ⟨k,h⟩
      refine ⟨y,List.mem_append.mpr (.inr m),u,?_⟩
      intro q g
      rcases List.mem_cons.mp g with e | z
      · subst q; exact h.trans v.symm
      · exact f q z

theorem uniformList {A : Type} (P : A → Nat → Prop)
    (up : ∀ a i j, i ≤ j → P a i → P a j) (each : ∀ a, ∃ i, P a i) (xs : List A) :
    ∃ d, ∀ x ∈ xs, P x d := by
  induction xs with
  | nil => exact ⟨0,by simp⟩
  | cons a xs ih =>
    obtain ⟨i,h⟩ := each a
    obtain ⟨j,g⟩ := ih
    refine ⟨i+j,?_⟩
    intro x hx
    rcases List.mem_cons.mp hx with rfl|k
    · exact up _ i _ (by omega) h
    · exact up _ j _ (by omega) (g _ k)

def finiteResponses (P : X → Prop) :=
  ∃ xs : List X, ∀ x, P x → ∃ y ∈ xs, P y ∧ ∀ w, trace step out x w = trace step out y w

theorem finiteCriterion (P : X → Prop) (fw : ∀ x b, P x → P (step x b)) :
    finiteResponses step out P ↔ ∃ d, stable step out P d := by
  classical
  constructor
  · rintro ⟨xs,k⟩
    let C := fun x y n => matchUp step out n x y → ∀ w, trace step out x w = trace step out y w
    have mono : ∀ x y i j, i ≤ j → C x y i → C x y j := by
      intro x y i j le h e
      exact h (fun w b => e w (Nat.le_trans b le))
    have one : ∀ x y, ∃ n, C x y n := by
      intro x y
      by_cases h : ∀ w, trace step out x w = trace step out y w
      · exact ⟨0,fun _ => h⟩
      · apply Classical.byContradiction
        intro no
        apply h
        intro w
        exact Classical.byContradiction (fun ne =>
          no ⟨w.length,fun e => (ne (e w (Nat.le_refl _))).elim⟩)
    obtain ⟨d,H⟩ := uniformList (fun x n => ∀ y ∈ xs, C x y n)
      (fun x i j le h y hy => mono x y i j le (h y hy))
      (fun x => uniformList (C x) (mono x) (one x) xs) xs
    refine ⟨d,?_⟩
    intro x y hx hy e w _
    obtain ⟨a,ha,_,f⟩ := k x hx
    obtain ⟨b,hb,_,g⟩ := k y hy
    have u : matchUp step out d a b := fun q h =>
      (f q).symm.trans ((e q h).trans (g q))
    exact (f w).trans ((H a ha b hb u w).trans (g w).symm)
  · rintro ⟨d,h⟩
    obtain ⟨xs,k⟩ := representatives step out (probes d) P
    refine ⟨xs,?_⟩
    intro x hx
    obtain ⟨y,m,u,g⟩ := k x hx
    exact ⟨y,m,u,closedTest step out P fw d h x y hx u (fun w l => g w (includes d w l))⟩

theorem infiniteIff (start : X) :
    let P := fun x => ∃ w : List Bool, w.foldl step start = x
    (¬ finiteResponses step out P) ↔ spine (freshWord step out P) := by
  intro P
  have fw : ∀ x b, P x → P (step x b) := by
    rintro x b ⟨w,rfl⟩
    exact ⟨w ++ [b],by simp [List.foldl_append]⟩
  rw [finiteCriterion step out P fw,responseCriterion step out P fw]

#print axioms includes
#print axioms representatives
#print axioms uniformList
#print axioms finiteCriterion
#print axioms infiniteIff
end R85DA
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DA.includes, ``R85DA.representatives, ``R85DA.uniformList, ``R85DA.finiteCriterion, ``R85DA.infiniteIff]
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
    IO.FS.writeFile "da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"