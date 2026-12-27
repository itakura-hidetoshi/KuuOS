import R85BY
namespace R85BZ

-- Ratios are cleared to a common denominator. t is the common row sum
-- before adding 28 times the selected coordinate c.
theorem commonLow (l m t a c : Nat) (ml : l ≤ m) (ct : c ≤ t)
    (lo : l*c ≤ a) :
    (m+28*l)*(t+28*c) ≤ 29*(m*t+28*a) := by
  have h := Nat.mul_le_mul_left (m-l) ct
  rw [Nat.sub_mul, Nat.sub_mul] at h
  have hc := Nat.mul_le_mul_right c ml
  have ht := Nat.mul_le_mul_right t ml
  simp only [Nat.add_mul, Nat.mul_add, Nat.mul_assoc]
  rw [Nat.mul_left_comm m 28, Nat.mul_left_comm l 28]
  omega

theorem commonHigh (u m t a c : Nat) (mu : m ≤ u) (ct : c ≤ t)
    (hi : a ≤ u*c) :
    29*(m*t+28*a) ≤ (m+28*u)*(t+28*c) := by
  have h := Nat.mul_le_mul_left (u-m) ct
  rw [Nat.sub_mul, Nat.sub_mul] at h
  have hc := Nat.mul_le_mul_right c mu
  have ht := Nat.mul_le_mul_right t mu
  simp only [Nat.add_mul, Nat.mul_add, Nat.mul_assoc]
  rw [Nat.mul_left_comm m 28, Nat.mul_left_comm u 28]
  omega

theorem shrink (l u m a b : Nat) (h : b*u ≤ (b+a)*l) (lower : l ≤ m) :
    29*(b*(m+28*u)) ≤ (29*b+28*a)*(m+28*l) := by
  have le := Nat.mul_le_mul_left a lower
  rw [Nat.add_mul] at h
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_assoc]
  rw [Nat.mul_left_comm b 28 u, Nat.mul_left_comm b 28 l, Nat.mul_left_comm a 28]
  omega

-- b = Q - 1824. The common denominator of both new endpoints is immaterial.
def lower (b l m : Nat) := (b+1792)*(m+28*l)
def upper (b u m : Nat) := (b+1856)*(m+28*u)

theorem gridBound (b l u m : Nat) (h : b*u ≤ (b+1856)*l) (lo : l ≤ m) :
    b * upper b u m ≤ (b+1856) * lower b l m := by
  have s := shrink l u m 1856 b h lo
  have r : b*(m+28*u) ≤ (b+1792)*(m+28*l) := by
    refine Nat.le_of_mul_le_mul_left ?_ (show 0 < 29 by decide)
    rw [← Nat.mul_assoc 29 (b+1792), Nat.mul_add 29 b 1792]
    exact s
  unfold upper lower
  rw [Nat.mul_left_comm b (b+1856)]
  exact Nat.mul_le_mul_left _ r

theorem allSteps (b : Nat) (l u m : Nat → Nat)
    (start : l 0 = u 0) (avg : ∀ i, l i ≤ m i)
    (low : ∀ i, l (i+1) = lower b (l i) (m i))
    (high : ∀ i, u (i+1) = upper b (u i) (m i)) :
    ∀ i, b*u i ≤ (b+1856)*l i := by
  intro i
  induction i with
  | zero =>
    rw [start]
    exact Nat.mul_le_mul_right _ (by omega)
  | succ i ih =>
    rw [low i, high i]
    exact gridBound b _ _ _ ih (avg i)

theorem certify (x y a c : Nat)
    (left : a ≤ x) (right : y ≤ c) (yes : c ≤ a) :
    R85BW.high (x,y) = true :=
  decide_eq_true (show y ≤ x by omega)

theorem reject (x y a c : Nat)
    (left : x ≤ a) (right : c ≤ y) (no : a < c) :
    R85BW.high (x,y) = false :=
  decide_eq_false (show ¬ y ≤ x by omega)

theorem nearTie (n : Nat) :
    ¬ ∃ v : Bool, ∀ x, R85BW.Contains ⟨n,n+1,n+1,n+1⟩ x → R85BW.high x = v :=
  R85BW.ambiguous _ (Nat.lt_succ_self n) (Nat.le_refl _) (Nat.le_succ n) (Nat.le_refl _)

#print axioms commonLow
#print axioms commonHigh
#print axioms shrink
#print axioms gridBound
#print axioms allSteps
#print axioms certify
#print axioms reject
#print axioms nearTie
end R85BZ
