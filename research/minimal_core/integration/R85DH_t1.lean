import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Tactic
namespace R85DH

theorem dyadic (n k M r s a b : ℕ) (red : Nat.Coprime n k) (pos : 0 < M)
    (eq : (n+k)^M * 3^s = 2^r * n^a * k^b) :
    ∃ j : ℕ, n+k = 2^j ∧ j*M=r := by
  have ca : Nat.Coprime (n+k) n := Nat.coprime_self_add_left.mpr red.symm
  have cb : Nat.Coprime (n+k) k := Nat.coprime_add_self_left.mpr red
  have d : (n+k)^M ∣ 2^r * n^a * k^b := by rw [← eq]; exact dvd_mul_right _ _
  have dk : Nat.Coprime ((n+k)^M) (k^b) := (cb.pow_left M).pow_right b
  have dn : Nat.Coprime ((n+k)^M) (n^a) := (ca.pow_left M).pow_right a
  have l := dn.dvd_mul_right.mp (dk.dvd_mul_right.mp d)
  have c : Nat.Coprime 2 3 := by decide
  have back : 2^r ∣ (n+k)^M := by
    apply ((c.pow_left r).pow_right s).dvd_mul_right.mp
    rw [eq,mul_assoc]
    exact dvd_mul_right _ _
  have small : n+k ∣ 2^r := dvd_trans (dvd_pow_self _ pos.ne') l
  obtain ⟨j,_,hj⟩ := (Nat.dvd_prime_pow Nat.prime_two).mp small
  refine ⟨j,hj,?_⟩
  have e := Nat.dvd_antisymm l back
  rw [hj,← pow_mul] at e
  exact (pow_right_strictMono₀ (show (1:ℕ)<2 by decide)).injective e

theorem notTie (n k M r s a b : ℕ) (red : Nat.Coprime n k)
    (inside : n+k < 4*n) (other : n+k < 4*k)
    (lo : M < r) (hi : r < 3*M) :
    (n+k)^M * 3^s ≠ 2^r * n^a * k^b := by
  intro eq
  obtain ⟨j,e,h⟩ := dyadic n k M r s a b red (by omega) eq
  have two : j = 2 := by
    by_cases u : j ≤ 1
    · have := Nat.mul_le_mul_right M u
      omega
    by_cases t : 3 ≤ j
    · have := Nat.mul_le_mul_right M t
      omega
    omega
  rw [two] at e
  change n+k = 4 at e
  have hn : n = 2 := by omega
  have hk : k = 2 := by omega
  subst n; subst k
  exact (by decide : ¬ Nat.Coprime 2 2) red

theorem rawNoTie (x y z n k : ℕ) (px : 0 < x) (py : 0 < y) (pz : 0 < z)
    (red : Nat.Coprime n k)
    (fraction : (n+k)*(x+2*y+3*z) = n*(4*(x+y+z))) :
    (n+k)^(20*(x+y+z)) * 3^(15*(x+z)) ≠
      2^(47*x+22*y+37*z) * n^(5*(x+2*y+3*z)) * k^(5*(3*x+2*y+z)) := by
  have p : 0 < n+k := by
    by_contra! t
    have hn : n = 0 := by omega
    have hk : k = 0 := by omega
    subst n; subst k
    exact (by decide : ¬ Nat.Coprime 0 0) red
  apply notTie _ _ _ _ _ _ _ red
  · nlinarith [Nat.mul_pos p py,Nat.mul_pos p pz]
  · nlinarith [Nat.mul_pos p px,Nat.mul_pos p py]
  · omega
  · omega

#print axioms dyadic
#print axioms notTie
#print axioms rawNoTie
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.dyadic, ``R85DH.notTie, ``R85DH.rawNoTie]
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