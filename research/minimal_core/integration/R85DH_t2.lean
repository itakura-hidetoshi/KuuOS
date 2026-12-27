import DHTie
import Mathlib.Analysis.SpecialFunctions.Log.Basic
open Real
namespace R85DH
noncomputable section
set_option maxHeartbeats 1500000
def test (x y z : ℝ) :=
  let m := x+y+z
  let n := x+2*y+3*z
  let k := 3*x+2*y+z
  5*n*log 2 - 5*n*log (n/(4*m)) - 5*k*log (k/(4*m)) -
    20*y*log 2 - 5*(x+z)*(8*log 2-3*log 3) - 12*m*log 2

theorem reducedTest (x y z n k : ℕ) (px : 0 < x) (py : 0 < y) (pz : 0 < z)
    (pn : 0 < n) (pk : 0 < k) (red : Nat.Coprime n k)
    (fraction : (n+k)*(x+2*y+3*z) = n*(4*(x+y+z))) :
    test x y z ≠ 0 := by
  intro h
  have fr : ((n:ℝ)+k)*(x+2*(y:ℝ)+3*(z:ℝ)) = n*(4*((x:ℝ)+y+z)) := by exact_mod_cast fraction
  have en : ((x:ℝ)+2*y+3*z)/(4*(x+y+z)) = n/((n:ℝ)+k) := by
    apply (div_eq_div_iff (by positivity) (by positivity)).mpr
    linarith only [fr]
  have ek : (3*(x:ℝ)+2*y+z)/(4*(x+y+z)) = k/((n:ℝ)+k) := by
    apply (div_eq_div_iff (by positivity) (by positivity)).mpr
    linarith only [fr]
  unfold test at h
  dsimp only at h
  rw [en,ek,log_div (by positivity) (by positivity),log_div (by positivity) (by positivity)] at h
  apply rawNoTie x y z n k px py pz red fraction
  apply Nat.cast_injective (R := ℝ)
  push_cast
  apply Real.log_injOn_pos (Set.mem_Ioi.2 (by positivity)) (Set.mem_Ioi.2 (by positivity))
  rw [log_mul (by positivity) (by positivity),log_mul (by positivity) (by positivity),
      log_mul (by positivity) (by positivity)]
  simp only [Real.log_pow]
  push_cast
  linarith only [h]

theorem strictGate (x y z : ℕ) (px : 0 < x) (py : 0 < y) (pz : 0 < z) :
    test x y z ≠ 0 := by
  obtain ⟨n,k,red,e,f⟩ := Nat.exists_coprime (x+2*y+3*z) (3*x+2*y+z)
  have pn : 0 < n := by
    by_contra! h
    have u : n = 0 := by omega
    rw [u,zero_mul] at e
    omega
  have pk : 0 < k := by
    by_contra! h
    have u : k = 0 := by omega
    rw [u,zero_mul] at f
    omega
  apply reducedTest x y z n k px py pz pn pk red
  have eq : 4*(x+y+z) = (n+k)*((x+2*y+3*z).gcd (3*x+2*y+z)) := by
    rw [Nat.add_mul]; omega
  rw [eq]
  calc
    _ = (n+k)*(n*((x+2*y+3*z).gcd (3*x+2*y+z))) := congrArg (fun a => (n+k)*a) e
    _ = _ := by ring
end

#print axioms reducedTest
#print axioms strictGate
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.reducedTest, ``R85DH.strictGate]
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
    IO.FS.writeFile "../da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"