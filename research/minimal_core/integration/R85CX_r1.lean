import R85CW
namespace R85CX
structure Raw where
  a : Nat
  b : Nat
  c : Nat
  skip : Nat

def mass (x : Raw) := x.a + x.b + x.c
def mix (a b c k : Nat) : Raw :=
  let m := a+b+c
  ⟨21*a+m,21*b+m,21*c+m,k⟩

def move (gate : Raw → Bool) (x : Raw) (bit : Bool) : Raw :=
  if gate x then
    if bit then mix x.a (2*x.b) (3*x.c) 0 else mix (3*x.a) (2*x.b) x.c 0
  else mix x.a x.b x.c (x.skip+1)

theorem readMix (a b c k : Nat) :
    mass (mix a b c k) = 24*(a+b+c) ∧
    (mix a b c k).a = 21*a + mass (mix a b c k)/24 := by
  simp only [mix,mass]
  omega

theorem growth (gate : Raw → Bool) (x : Raw) (b : Bool) :
    24 * mass x ≤ mass (move gate x b) := by
  unfold move
  split
  · split <;> simp only [mass,mix] <;> omega
  · simp only [mass,mix]; omega

theorem inverseBound (gate : Raw → Bool) (x : Raw) (w : List Bool) :
    24^w.length * mass x ≤ mass (w.foldl (move gate) x) := by
  induction w generalizing x with
  | nil => simp
  | cons i w ih =>
    rw [List.length_cons,Nat.pow_succ,Nat.mul_assoc]
    exact Nat.le_trans (Nat.mul_le_mul_left _ (growth gate x i)) (ih _)

theorem noPositiveBackward (gate : Raw → Bool) (xs : Nat → Raw) (bit : Nat → Bool)
    (pos : ∀ n, 0 < mass (xs n)) :
    ¬ ∀ n, move gate (xs (n+1)) (bit n) = xs n := by
  intro h
  have bound : ∀ n, mass (xs n) + n ≤ mass (xs 0) := by
    intro n
    induction n with
    | zero => exact Nat.le_refl _
    | succ n ih =>
      have g := growth gate (xs (n+1)) (bit n)
      rw [h] at g
      have := pos (n+1)
      omega
  have := bound (mass (xs 0)+1)
  omega

-- Threshold certificate from two tick deltas with assumed total error E.
def estimate (v e limit : Nat) : Option Bool :=
  if limit + e < v then some true else if v+e ≤ limit then some false else none

theorem safe (v e limit actual : Nat) (lo : v ≤ actual+e) (hi : actual ≤ v+e)
    (b : Bool) (known : estimate v e limit = some b) :
    b = decide (limit < actual) := by
  unfold estimate at known
  split at known
  · have h : limit < actual := by omega
    simpa [h] using (Option.some.inj known).symm
  · split at known
    · have h : ¬ limit < actual := by omega
      simpa [h] using (Option.some.inj known).symm
    · contradiction

theorem abstainNecessary (v e limit : Nat) (h : estimate v e limit = none) :
    ∃ a b : Nat, v ≤ a+e ∧ a ≤ v+e ∧ v ≤ b+e ∧ b ≤ v+e ∧ a ≤ limit ∧ limit < b := by
  unfold estimate at h
  split at h
  · contradiction
  · split at h
    · contradiction
    · exact ⟨limit,limit+1,by omega,by omega,by omega,by omega,by omega,by omega⟩
#print axioms readMix
#print axioms growth
#print axioms inverseBound
#print axioms noPositiveBackward
#print axioms safe
#print axioms abstainNecessary
end R85CX