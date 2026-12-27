import DGAlign
open R85DF R85DG
namespace R85DH
variable {P Q W V T : Type}

def joint (x : P → W → T → Nat) (y : Q → V → T → Nat)
    (a : P → Q) (b : W → V) :=
  ∀ i j t, near (x i j t) (y (a i) (b j) t)

theorem commonWindow (x : P → W → T → Nat) (y : Q → V → T → Nat)
    (a : P → Q) (b : W → V) (z : P → W → T → Nat)
    (l : ∀ i j t, x i j t ≤ z i j t ∧ z i j t ≤ x i j t + 1)
    (r : ∀ i j t, y (a i) (b j) t ≤ z i j t ∧ z i j t ≤ y (a i) (b j) t + 1) :
    joint x y a b := by
  intro i j t
  exact unlabelled _ _ _ (l i j t).1 (l i j t).2 (r i j t).1 (r i j t).2

theorem uniqueAlignment (x : P → W → T → Nat) (y : Q → V → T → Nat)
    (a c : P → Q) (b d : W → V) (one : joint x y a b) (two : joint x y c d)
    (sep : a ≠ c ∨ b ≠ d → ∃ i j t, y (a i) (b j) t + 2 < y (c i) (d j) t ∨
      y (c i) (d j) t + 2 < y (a i) (b j) t) :
    a = c ∧ b = d := by
  have k : ¬(a ≠ c ∨ b ≠ d) := by
    intro ne
    obtain ⟨i,j,t,h⟩ := sep ne
    have l := one i j t
    have r := two i j t
    unfold near at l r
    omega
  exact ⟨Classical.byContradiction fun h => k (.inl h),
    Classical.byContradiction fun h => k (.inr h)⟩

theorem windowObstruction (x : P → W → T → Nat) (y : Q → V → T → Nat)
    (a : P → Q) (b d : W → V) (h : joint x y a b) (ne : b ≠ d)
    (sym : ∀ i j t, y (a i) (b j) t = y (a i) (d j) t) :
    ¬ ∀ f, joint x y a f → f = b := by
  intro k
  apply ne
  symm
  apply k
  intro i j t
  rw [← sym i j t]
  exact h i j t

theorem twoLoss (i d x y u v : Nat) (pos : 0 < d)
    (sum : x+y=u+v) (moment : i*x+(i+d)*y=i*u+(i+d)*v) :
    x=u ∧ y=v := by
  have z := congrArg (fun a => i*a) sum
  change i*(x+y)=i*(u+v) at z
  rw [Nat.mul_add,Nat.mul_add] at z
  rw [Nat.add_mul,Nat.add_mul] at moment
  have e : d*y=d*v := by omega
  have := Nat.eq_of_mul_eq_mul_left pos e
  omega

theorem threeLoss :
    ∃ a b c x y z : Nat, a+b+c=x+y+z ∧ a+2*b+3*c=x+2*y+3*z ∧ a≠x := by
  exact ⟨1,0,1,0,2,0,by decide⟩

theorem recoveredRead (i d : Nat) (pos : 0 < d) (interpret : Nat → Nat → Nat) :
    ∃ decode : Nat × Nat → Nat, ∀ p : Nat × Nat,
      decode (p.1+p.2,i*p.1+(i+d)*p.2) = interpret p.1 p.2 := by
  apply (exactRepair (fun p : Nat × Nat => (p.1+p.2,i*p.1+(i+d)*p.2))
    (fun p => interpret p.1 p.2)).mpr
  rintro ⟨a,b⟩ ⟨c,e⟩ h
  obtain ⟨u,v⟩ := Prod.mk.inj h
  obtain ⟨rfl,rfl⟩ := twoLoss i d a b c e pos u v
  rfl

theorem robustSaving (a b idleA idleB overhead replayCost err : Nat)
    (h : a + overhead + replayCost + idleB + 2*err < b + idleA)
    (x y : Int) (p : x ≤ (a : Int) - idleA + err)
    (q : (b : Int) - idleB - err ≤ y) :
    x + overhead + replayCost < y := by
  have z := robustNet a b idleA idleB (overhead+replayCost) err (by omega) x y p q
  omega

#print axioms commonWindow
#print axioms uniqueAlignment
#print axioms windowObstruction
#print axioms twoLoss
#print axioms threeLoss
#print axioms recoveredRead
#print axioms robustSaving
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.commonWindow, ``R85DH.uniqueAlignment, ``R85DH.windowObstruction, ``R85DH.twoLoss, ``R85DH.threeLoss, ``R85DH.recoveredRead, ``R85DH.robustSaving]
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