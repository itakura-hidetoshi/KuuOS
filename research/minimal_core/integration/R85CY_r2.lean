import Lean
import R85CX
namespace R85CY
open R85CX R85CW

-- A finite preimage chain can start afresh at each depth.
theorem fresh (gate : Raw → Bool) (start : Nat → Raw) (words : Nat → List Bool)
    (pos : ∀ n, 0 < mass (start n)) (len : ∀ n, (words n).length = n)
    (cap : Nat) :
    ∃ n, cap < mass ((words n).foldl (move gate) (start n)) := by
  have grow : ∀ n : Nat, n < 24^n := by
    intro n
    induction n with
    | zero => decide
    | succ n ih => rw [Nat.pow_succ]; omega
  refine ⟨cap,?_⟩
  have h := boundedWords gate (start cap) _ (words cap) (pos cap) rfl
  rw [len] at h
  exact Nat.lt_of_lt_of_le (grow cap) h

theorem guarded (v e l a : Nat) (b : Bool) (h : estimate v e l = some b)
    (bad : b ≠ decide (l < a)) : a+e < v ∨ v+e < a := by
  by_cases h₁ : v ≤ a+e
  · by_cases h₂ : a ≤ v+e
    · exact (bad (safe v e l a h₁ h₂ b h)).elim
    · omega
  · omega

universe u v w
theorem oneProbe {X : Type u} {I : Type v} {Y : Type w}
    (read : I → X → Y) (ok : I → Prop) (x y : X) :
    (∃ i, ok i ∧ ∃ d : Y → Bool, d (read i x) = false ∧ d (read i y) = true) ↔
    ∃ i, ok i ∧ read i x ≠ read i y := by
  classical
  constructor
  · rintro ⟨i,h,d,a,b⟩
    refine ⟨i,h,?_⟩
    intro e
    rw [e,b] at a
    contradiction
  · rintro ⟨i,h,n⟩
    exact ⟨i,h,fun z => decide (z = read i y), by simp [n]⟩

-- A retraction reflects invertibility; individual witnesses remain indexed.
theorem reflectInverse {A : Type u} {B : Type v} (put : A → B) (get : B → A)
    (r : ∀ x, get (put x) = x) (f : A → A) (g : B → B)
    (l : ∀ x, g (put x) = put (f x)) (s : ∀ y, get (g y) = f (get y))
    (no : ¬ ∃ h : A → A, (∀ a, h (f a) = a) ∧ ∀ a, f (h a) = a) :
    ¬ ∃ h : B → B, (∀ b, h (g b) = b) ∧ ∀ b, g (h b) = b := by
  rintro ⟨h,i,j⟩
  apply no
  refine ⟨fun a => get (h (put a)),?_,?_⟩
  · intro a
    change get (h (put (f a))) = a
    rw [← l,i,r]
  · intro a
    change f (get (h (put a))) = a
    rw [← s,j,r]

theorem commonReport (T : Tower)
    (h : Nonempty (T.Ext 14) ∧ ¬ Nonempty (T.Core 14))
    {Y : Type} (f : Bool → Y) :
    (∃ d : Y → Prop, ∀ k : Nat, ∀ b : Bool, d (f b) =
      (if b then Nonempty (T.Ext (14+k)) else Nonempty (T.Core (14+k)))) ↔
    f false ≠ f true := by
  constructor
  · rintro ⟨d,a⟩ e
    exact cvNoRecovery f e h ⟨d,a 0⟩
  · intro n
    refine ⟨fun y => y = f true,?_⟩
    intro k b
    obtain ⟨p,q⟩ := allHeights T 14 h k
    cases b <;> simp [n,p,q]

theorem doubleReturn (x : Nat → Bool) (r : Nat → Bool → Bool) (p d : Nat)
    (h : ∀ t, x (t+d) = r t (x t)) (hp : ∀ t, r (t+p) = r t) (t : Nat) :
    x (t+p*d+p*d) ≠ x (t+p*d) ↔
    ∀ b, period (block r d t p) b = !b := by
  rw [blockLaw x r d h (t+p*d) p,blockLaw x r d h t p,periodicBlock r p d hp t]
  generalize period (block r d t p) = f
  cases a : f false <;> cases b : f true <;> cases x t <;>
    simp [Bool.forall_bool,a,b]

#print axioms fresh
#print axioms guarded
#print axioms oneProbe
#print axioms reflectInverse
#print axioms commonReport
#print axioms doubleReturn
end R85CY

open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CY.fresh, ``R85CY.guarded, ``R85CY.oneProbe, ``R85CY.reflectInverse, ``R85CY.commonReport, ``R85CY.doubleReturn]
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