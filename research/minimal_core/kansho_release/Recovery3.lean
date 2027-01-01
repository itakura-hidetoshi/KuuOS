import Lean
namespace KanshoRecovery
theorem twoRows (a b c d x y u v : Nat)
    (sep : a*d ≠ b*c) (r : a*x+b*y=a*u+b*v) (s : c*x+d*y=c*u+d*v) :
    x=u ∧ y=v := by
  have left := congrArg (fun z => d*z) r
  have right := congrArg (fun z => b*z) s
  have up := congrArg (fun z => a*z) s
  have down := congrArg (fun z => c*z) r
  simp only [Nat.mul_add,← Nat.mul_assoc,Nat.mul_comm d a,Nat.mul_comm d b,
    Nat.mul_comm c a,Nat.mul_comm c b] at left right up down
  have cancel (m n i j : Nat) (h : m ≠ n)
      (e : m*i+n*j=m*j+n*i) : i=j := by
    rcases Nat.lt_or_gt_of_ne h with f | f
    · have z : (n-m)*i=(n-m)*j := by rw [Nat.sub_mul,Nat.sub_mul]; omega
      exact Nat.eq_of_mul_eq_mul_left (by omega) z
    · have z : (m-n)*i=(m-n)*j := by rw [Nat.sub_mul,Nat.sub_mul]; omega
      exact Nat.eq_of_mul_eq_mul_left (by omega) z
  exact ⟨cancel _ _ _ _ sep (by omega),cancel _ _ _ _ sep (by omega)⟩

theorem restoreAnyTwo (i j x y u v : Nat) (hi : 0 < i) (lt : i < j)
    (checks : let p := x+y=u+v
              let q := i*x+j*y=i*u+j*v
              let r := (i*i)*x+(j*j)*y=(i*i)*u+(j*j)*v
              (p ∧ q) ∨ (p ∧ r) ∨ (q ∧ r)) : x=u ∧ y=v := by
  have a := Nat.mul_lt_mul_of_pos_left lt hi
  have b := Nat.mul_lt_mul_of_pos_right lt (Nat.lt_trans hi lt)
  rcases checks with ⟨p,q⟩|⟨p,r⟩|⟨q,r⟩
  · exact twoRows 1 1 i j x y u v (by simp;omega) (by simpa using p) q
  · exact twoRows 1 1 (i*i) (j*j) x y u v (by simp;omega) (by simpa using p) r
  · apply twoRows i j (i*i) (j*j) x y u v _ q r
    rw [← Nat.mul_assoc,Nat.mul_comm j (i*i)]
    have := Nat.mul_lt_mul_of_pos_right a (Nat.lt_trans hi lt)
    omega

theorem interpreter (f : Nat → Nat → Bool) {x y u v : Nat} (e : x=u ∧ y=v) :
    f x y = f u v := by rw [e.1,e.2]

theorem preserve (old extra : Bool) (h : old = true) : (old || extra) = true := by simp [h]
end KanshoRecovery

#print axioms KanshoRecovery.twoRows
#print axioms KanshoRecovery.restoreAnyTwo
#print axioms KanshoRecovery.interpreter
#print axioms KanshoRecovery.preserve
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``KanshoRecovery.twoRows, ``KanshoRecovery.restoreAnyTwo, ``KanshoRecovery.interpreter, ``KanshoRecovery.preserve]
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