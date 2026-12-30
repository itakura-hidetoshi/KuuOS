import Std
namespace Diagnostic12
/-- Counts of distinguishable alternatives for an adaptive binary protocol.
At a node the disjoint answer classes must cover all remaining alternatives. -/
inductive Counts : Nat → Nat → Prop where
  | stop (d n : Nat) (h : n ≤ 1) : Counts d n
  | ask (d : Nat) (ns : List Nat) (width : ns.length ≤ 2)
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

theorem bound (d n : Nat) (c : Counts d n) : n ≤ 2^d := by
  induction c with
  | stop d n h => exact Nat.le_trans h (Nat.pow_pos (by decide))
  | ask d ns width _ ih =>
    rw [Nat.pow_succ]
    exact Nat.le_trans (total _ ns ih) (Nat.mul_le_mul_left _ width)


theorem depth : ¬ Counts 6 66 := by
  intro c
  exact (by decide : ¬ 66 ≤ 2^6) (bound _ _ c)
set_option maxHeartbeats 30000000
theorem exactTests : ∀ x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 : Bool, ((x0) && (x3) && (x4) && (x4 || x8) && (x4 || x8 || x9 || x10) && (x4 || x8 || x10) && (x4 || x9) && (x4 || x10) && (x5) && (x5 || x6) && (x5 || x6 || x7) && (x5 || x7) && (x6) && (x6 || x7) && (x7) && (x8 || x10) && (x9) && (x9 || x10) && (x10)) = true ↔ (x0 && x3 && x4 && x5 && x6 && x7 && x9 && x10) = true := by
  decide +kernel
theorem lower : ∀ x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 : Bool, (x0 && x3 && x4 && x5 && x6 && x7 && x9 && x10) = true → 8 ≤ (x0.toNat) + (x1.toNat) + (x2.toNat) + (x3.toNat) + (x4.toNat) + (x5.toNat) + (x6.toNat) + (x7.toNat) + (x8.toNat) + (x9.toNat) + (x10.toNat) := by
  decide +kernel
end Diagnostic12
#print axioms Diagnostic12.total
#print axioms Diagnostic12.bound
#print axioms Diagnostic12.depth
#print axioms Diagnostic12.exactTests
#print axioms Diagnostic12.lower
