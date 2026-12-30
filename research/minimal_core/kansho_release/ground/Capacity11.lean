import Std
namespace Capacity11
/-- Counts of distinguishable alternatives for an adaptive 20-output protocol.
At a node the disjoint answer classes must cover all remaining alternatives. -/
inductive Counts : Nat → Nat → Prop where
  | stop (d n : Nat) (h : n ≤ 1) : Counts d n
  | ask (d : Nat) (ns : List Nat) (width : ns.length ≤ 20)
      (sub : ∀ n ∈ ns, Counts d n) : Counts (d+1) ns.sum

theorem total (a : Nat) (xs : List Nat) (h : ∀ n ∈ xs, n ≤ a) :
    xs.sum ≤ a * xs.length := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have l := ih (fun y m => h y (List.mem_cons_of_mem x m))
    have u := h x (by simp)
    rw [List.sum_cons,List.length_cons,Nat.mul_succ]
    omega

theorem bound (d n : Nat) (c : Counts d n) : n ≤ 20^d := by
  induction c with
  | stop d n h => exact Nat.le_trans h (Nat.pow_pos (by decide))
  | ask d ns width _ ih =>
    rw [Nat.pow_succ]
    exact Nat.le_trans (total _ ns ih) (Nat.mul_le_mul_left _ width)

theorem both : ¬ Counts 3 9120 := by
  intro c
  exact (by decide : ¬ 9120 ≤ 20^3) (bound _ _ c)

theorem single (n : Nat) (h : 20 < n) : ¬ Counts 1 n := by
  intro c
  exact Nat.not_le_of_gt h (by simpa using bound _ _ c)
end Capacity11
#print axioms Capacity11.total
#print axioms Capacity11.bound
#print axioms Capacity11.both
#print axioms Capacity11.single
