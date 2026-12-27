import Lean
namespace R85DF
abbrev W := Nat × Nat × Nat
def rise : W → W
 | (a,b,c) => (22*a+2*b+3*c,a+44*b+3*c,a+2*b+66*c)
def ray (k : Nat) : Nat → W
 | 0 => (k,k,k)
 | n+1 => rise (ray k n)
def cone : W → Prop
 | (a,b,c) => 2*(a+b+c) ≤ 5*(c-a) ∧ a ≤ c
def times (k : Nat) : W → W
 | (a,b,c) => (k*a,k*b,k*c)

theorem cancelRise (x y : W) (h : rise x = rise y) : x=y := by
  obtain ⟨a,b,c⟩ := x
  obtain ⟨d,e,f⟩ := y
  simp only [rise,Prod.mk.injEq] at *
  omega

theorem coneStep (x : W) (h : cone x) : cone (rise x) := by
  obtain ⟨a,b,c⟩ := x
  simp only [rise,cone] at *
  omega

theorem coneTail (n : Nat) : cone (ray 1 (n+2)) := by
  induction n with
  | zero => simp [cone,ray,rise]
  | succ n ih => exact coneStep _ ih

theorem scaled (k n : Nat) : times k (ray 1 n) = ray k n := by
  induction n with
  | zero => simp [times,ray]
  | succ n ih =>
    rw [ray,ray,← ih]
    generalize ray 1 n = x
    obtain ⟨a,b,c⟩ := x
    simp [rise,times,Nat.mul_add,Nat.mul_assoc,Nat.mul_comm]

theorem positive (k : Nat) (hk : 0 < k) (n : Nat) :
    0 < (ray k n).1 ∧ (ray k n).1 ≤ (ray k n).2.2 := by
  induction n with
  | zero => exact ⟨hk, Nat.le_refl _⟩
  | succ n ih =>
    rw [ray]
    generalize ray k n = x at *
    obtain ⟨a,b,c⟩ := x
    simp only [rise] at *
    omega

theorem noReturn (k l : Nat) (hl : 0 < l) (n : Nat) :
    ray k 0 ≠ ray l (n+1) := by
  have h := positive l hl n
  intro eq
  rw [ray,ray] at eq
  generalize ray l n = x at *
  obtain ⟨a,b,c⟩ := x
  simp only [rise,Prod.mk.injEq] at *
  omega

theorem differentRays (k l : Nat) (hl : 0 < l) (m n : Nat) (lt : m < n) :
    times k (ray 1 m) ≠ times l (ray 1 n) := by
  rw [scaled,scaled]
  induction m generalizing n with
  | zero =>
    cases n with
    | zero => omega
    | succ n => exact noReturn k l hl n
  | succ m ih =>
    cases n with
    | zero => omega
    | succ n => exact fun h => ih n (by omega) (cancelRise _ _ h)

def next (a b c : Nat) (gate bit : Bool) : W :=
  if gate then
    if bit then rise (a,b,c) else (66*a+2*b+c,3*a+44*b+c,3*a+2*b+22*c)
  else (22*a+b+c,a+22*b+c,a+b+22*c)
theorem rawGrowth (a b c : Nat) (gate bit : Bool) (h : 0 < a) :
    a < (next a b c gate bit).1 := by
  cases gate <;> cases bit <;> simp [next,rise] <;> omega
#print axioms cancelRise
#print axioms coneStep
#print axioms coneTail
#print axioms scaled
#print axioms positive
#print axioms noReturn
#print axioms differentRays
#print axioms rawGrowth
end R85DF
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DF.cancelRise, ``R85DF.coneStep, ``R85DF.coneTail, ``R85DF.scaled, ``R85DF.positive, ``R85DF.noReturn, ``R85DF.differentRays, ``R85DF.rawGrowth]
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