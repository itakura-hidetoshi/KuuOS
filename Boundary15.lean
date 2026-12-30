import Mathlib

/-! The active entropy gate never ties at positive integral weights.
This arithmetic result says nothing about uniformity over all histories.
Copyright Hidetoshi Itakura. -/
namespace Boundary15
set_option autoImplicit false
set_option maxHeartbeats 2000000

theorem integerGap (n v H A B C D K : ℕ)
    (co : Nat.Coprime n v) (lo : n+v < 4*n) (hi : n+v < 4*v)
    (hp : 0 < H) (cp : 0 < C) (small : K < 3*H) :
    (n+v)^H * (3^C * 2^D) ≠ 2^K * (n^A * v^B) := by
  intro eq
  have c1 : Nat.Coprime (n+v) n := by
    rw [Nat.add_comm, Nat.coprime_add_self_left]
    exact co.symm
  have c2 : Nat.Coprime (n+v) v := Nat.coprime_add_self_left.mpr co
  have dv : (n+v)^H ∣ 2^K :=
    (((c1.pow_right A).mul_right (c2.pow_right B)).pow_left H).dvd_of_dvd_mul_right
      ⟨_,eq.symm⟩
  have base : n+v ∣ 2^K := dvd_trans (dvd_pow_self _ (by omega : H ≠ 0)) dv
  obtain ⟨k,_,hk⟩ := (Nat.dvd_prime_pow Nat.prime_two).mp base
  have klt : k < 3 := by
    by_contra bad
    have le := Nat.le_of_dvd (by positivity : 0 < (2:ℕ)^K) dv
    rw [hk,← pow_mul] at le
    have h : K < k*H := lt_of_lt_of_le small (Nat.mul_le_mul_right H (by omega))
    exact (Nat.not_le_of_lt (Nat.pow_lt_pow_right (by decide : 1 < (2:ℕ)) h)) le
  interval_cases k
  · norm_num at hk
    omega
  · norm_num at hk
    have hn : n = 1 := by omega
    have hv : v = 1 := by omega
    subst n
    subst v
    simp only [one_pow, mul_one] at eq
    have t : 3 ∣ 2^K := by
      rw [← eq]
      exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_left (dvd_pow_self _ (by omega : C ≠ 0)) _) _
    exact (by decide : ¬ 3 ∣ (2:ℕ)) (Nat.prime_three.dvd_of_dvd_pow t)
  · norm_num at hk
    have hn : n = 2 := by omega
    have hv : v = 2 := by omega
    subst n
    subst v
    exact (by decide : ¬ Nat.Coprime 2 2) co

noncomputable def entropy (p : ℝ) :=
  -(p * Real.log p + (1-p) * Real.log (1-p)) / Real.log 2
noncomputable def score (p r : ℝ) :=
  p + entropy p - (r * entropy (1/4) + (1-r))

theorem quarter : entropy (1/4) = 2 - 3 * Real.log 3 / (4 * Real.log 2) := by
  have t : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  have k : Real.log 4 = 2 * Real.log 2 := by
    rw [show (4:ℝ) = 2^2 by norm_num,Real.log_pow]
    norm_num
  unfold entropy
  rw [show (1:ℝ)-1/4 = 3/4 by norm_num,Real.log_div (by norm_num) (by norm_num),
      Real.log_div (by norm_num) (by norm_num),Real.log_one,k]
  field_simp
  ring

theorem reduced (n v u b : ℕ) (co : Nat.Coprime n v)
    (lo : n+v < 4*n) (hi : n+v < 4*v) (pos : 0 < u) :
    score ((n:ℝ)/(n+v)) ((u:ℝ)/(u+b)) ≠ 3/5 := by
  have hn : 0 < n := by omega
  have hv : 0 < v := by omega
  have h2 : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  have h3 : 0 < (u+b)*(n+v) := by positivity
  intro e
  apply integerGap n v (20*((u+b)*(n+v))) (20*((u+b)*n)) (20*((u+b)*v))
    (15*((n+v)*u)) (20*((u+b)*n+(n+v)*b)) (52*((u+b)*(n+v)))
    co lo hi (by positivity) (by positivity) (by omega)
  apply Nat.cast_injective (R := ℝ)
  push_cast
  refine Real.log_injOn_pos ?_ ?_ ?_
  · rw [Set.mem_Ioi]; positivity
  · rw [Set.mem_Ioi]; positivity
  rw [Real.log_mul (by positivity) (by positivity),Real.log_mul (by positivity) (by positivity),
      Real.log_mul (by positivity) (by positivity),Real.log_mul (by positivity) (by positivity)]
  simp only [Real.log_pow]
  push_cast
  unfold score at e
  rw [quarter] at e
  unfold entropy at e
  have q : 1 - (n:ℝ)/(n+v) = (v:ℝ)/(n+v) := by field_simp; ring
  rw [q,Real.log_div (by positivity) (by positivity),Real.log_div (by positivity) (by positivity)] at e
  field_simp at e
  linarith only [e]

theorem raw (a b c : ℕ) (ha : 0 < a) (hc : 0 < c) :
    score (((a:ℝ)+2*b+3*c)/(4*(a+b+c))) (((a:ℝ)+c)/(a+b+c)) ≠ 3/5 := by
  obtain ⟨n,v,co,e,f⟩ := Nat.exists_coprime (a+2*b+3*c) (3*a+2*b+c)
  generalize Nat.gcd (a+2*b+3*c) (3*a+2*b+c) = k at e f
  have hk : 0 < k := by
    by_contra h
    rw [show k = 0 by omega,mul_zero] at e
    omega
  have lo : n+v < 4*n := by
    suffices z : (n+v)*k < 4*n*k from Nat.lt_of_mul_lt_mul_right z
    rw [Nat.add_mul,Nat.mul_assoc]
    omega
  have hi : n+v < 4*v := by
    suffices z : (n+v)*k < 4*v*k from Nat.lt_of_mul_lt_mul_right z
    rw [Nat.add_mul,Nat.mul_assoc]
    omega
  have en : (a:ℝ)+2*b+3*c = (n:ℝ)*k := by exact_mod_cast e
  have ed : 4*((a:ℝ)+b+c) = ((n:ℝ)+v)*k := by
    have z : 4*(a+b+c) = (n+v)*k := by rw [Nat.add_mul]; omega
    exact_mod_cast z
  rw [en,ed,mul_div_mul_right _ _ (by positivity : (k:ℝ) ≠ 0)]
  have t := reduced n v (a+c) b co lo hi (by omega)
  push_cast at t
  rw [show (a:ℝ)+c+b = a+b+c by ring] at t
  exact t

theorem half (r : ℝ) : score (1/2) r = 1/2 + r*(1-entropy (1/4)) := by
  have t : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  have e : entropy (1/2) = 1 := by
    unfold entropy
    rw [show (1:ℝ)-1/2 = 1/2 by norm_num, Real.log_div (by norm_num) (by norm_num), Real.log_one]
    field_simp; ring
  unfold score
  rw [e]
  ring

theorem slope : 1/8 < 1-entropy (1/4) ∧ 1-entropy (1/4) < 1/4 := by
  have t : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have l : Real.log ((2:ℝ)^3) < Real.log ((3:ℝ)^2) := Real.log_lt_log (by norm_num) (by norm_num)
  have u : Real.log ((3:ℝ)^3) < Real.log ((2:ℝ)^5) := Real.log_lt_log (by norm_num) (by norm_num)
  rw [Real.log_pow, Real.log_pow] at l u
  norm_num at l u
  rw [quarter]
  constructor <;> field_simp <;> linarith

theorem symmetric (m n : ℕ) (p : 0 < n) (lt : n < m) :
    score (1/2) ((n:ℝ)/m) ≠ 3/5 := by
  have u := raw n (2*(m-n)) n p p
  have e : n + 2*(2*(m-n)) + 3*n = 4*m := by omega
  have k : n + 2*(m-n) + n = 2*m := by omega
  have e' : (n:ℝ) + 2*((2*(m-n):ℕ):ℝ) + 3*n = 4*m := by exact_mod_cast e
  have k' : (n:ℝ) + ((2*(m-n):ℕ):ℝ) + n = 2*m := by exact_mod_cast k
  have pm : 0 < m := by omega
  rw [e',k',show 4*(m:ℝ)/(4*(2*m)) = 1/2 by field_simp; ring,
    show ((n:ℝ)+n)/(2*m) = (n:ℝ)/m by field_simp; ring] at u
  exact u

/-- These are ambient positive weights, with no reachability premise. -/
theorem straddle (m : ℕ) (pm : 20 ≤ m) :
    ∃ n : ℕ, 0 < n ∧ n+1 < m ∧
      score (1/2) ((n:ℝ)/m) < 3/5 ∧ 3/5 < score (1/2) (((n:ℝ)+1)/m) ∧
      score (1/2) (((n:ℝ)+1)/m) - score (1/2) ((n:ℝ)/m) < 1/(4*(m:ℝ)) := by
  let s := 1-entropy (1/4)
  have a : 1/8 < s := slope.1
  have b : s < 1/4 := slope.2
  have ps : 0 < s := by linarith
  have l : (20:ℝ) ≤ m := by exact_mod_cast pm
  have h : (0:ℝ) < m := by linarith
  let n := ⌊(m:ℝ)/(10*s)⌋₊
  have k : (n:ℝ)*(10*s) ≤ m := (le_div_iff₀ (by positivity : 0 < 10*s)).mp
    (Nat.floor_le (by positivity))
  have t : (m:ℝ) < (n+1:ℝ)*(10*s) := (div_lt_iff₀ (by positivity : 0 < 10*s)).mp
    (Nat.lt_floor_add_one _)
  have pn : (0:ℝ) < n := by nlinarith
  have j : (n:ℝ)+1 < m := by nlinarith
  have nn : 0 < n := by exact_mod_cast pn
  have jm : n+1 < m := by exact_mod_cast j
  refine ⟨n,nn,jm,lt_of_le_of_ne ?_ (symmetric m n nn (by omega)),?_,?_⟩
  unfold s at a b k t
  all_goals
    simp only [half]
    field_simp
    linarith

open Filter Topology
/-- For any family tending to a single normalized positive integral centre,
the unrounded entropy decision eventually agrees with the centre. -/
theorem stableAt {ι : Type} {l : Filter ι} (a b c : ℕ) (ha : 0 < a) (hc : 0 < c)
    (p r : ι → ℝ)
    (hp : Tendsto p l (𝓝 (((a:ℝ)+2*b+3*c)/(4*(a+b+c)))))
    (hr : Tendsto r l (𝓝 (((a:ℝ)+c)/(a+b+c)))) :
    ∀ᶠ i in l, (3/5 ≤ score (p i) (r i) ↔
      3/5 ≤ score (((a:ℝ)+2*b+3*c)/(4*(a+b+c))) (((a:ℝ)+c)/(a+b+c))) := by
  let P := ((a:ℝ)+2*b+3*c)/(4*(a+b+c))
  let R := ((a:ℝ)+c)/(a+b+c)
  have u : 0 < P := by unfold P; positivity
  have v : 0 < 1-P := by
    unfold P
    have a' : (0:ℝ) < a := by exact_mod_cast ha
    have c' : (0:ℝ) < c := by exact_mod_cast hc
    field_simp
    linarith [Nat.cast_nonneg (α := ℝ) b]
  have t : Tendsto (fun i => score (p i) (r i)) l (𝓝 (score P R)) := by
    have q : Tendsto (fun i => 1 - p i) l (𝓝 (1-P)) := tendsto_const_nhds.sub hp
    have h : Tendsto (fun i => entropy (p i)) l (𝓝 (entropy P)) :=
      ((hp.mul (hp.log u.ne')).add (q.mul (q.log v.ne'))).neg.div_const _
    exact (hp.add h).sub ((hr.mul tendsto_const_nhds).add (tendsto_const_nhds.sub hr))
  have e : score P R ≠ 3/5 := raw a b c ha hc
  rcases lt_or_gt_of_ne e with lt | gt
  · filter_upwards [t.eventually (gt_mem_nhds lt)] with i hi
    exact iff_of_false (not_le.mpr hi) (not_le.mpr lt)
  filter_upwards [t.eventually (lt_mem_nhds gt)] with i hi
  exact iff_of_true (le_of_lt hi) (le_of_lt gt)

end Boundary15
#print axioms Boundary15.integerGap
#print axioms Boundary15.quarter
#print axioms Boundary15.reduced
#print axioms Boundary15.raw
#print axioms Boundary15.half
#print axioms Boundary15.slope
#print axioms Boundary15.symmetric
#print axioms Boundary15.straddle
#print axioms Boundary15.stableAt
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Boundary15.integerGap, ``Boundary15.quarter, ``Boundary15.reduced, ``Boundary15.raw, ``Boundary15.half, ``Boundary15.slope, ``Boundary15.symmetric, ``Boundary15.straddle, ``Boundary15.stableAt]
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
