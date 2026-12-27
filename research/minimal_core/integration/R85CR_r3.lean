import R85CQ
namespace R85CR

theorem restore (t due : Nat) (bound : due ≤ t + 48) :
    due - t ≤ 48 ∧ ∀ s, t ≤ s → (due ≤ s ↔ t + (due-t) ≤ s) := by
  constructor
  · omega
  · intro s hs
    omega

theorem age (t start : Nat) (le : start ≤ t) :
    ∀ s, t ≤ s → (15 ≤ s-start ↔ 15 ≤ s-t + min 15 (t-start)) := by omega

theorem stale (a b : Nat) (bs : List Nat) (h : b ≤ a ∨ b ∈ bs) :
    b ≤ R85CQ.join a bs := R85CQ.delivered a b bs h

theorem bindTarget {V T : Type} (lock : V → Option T) (A B : V → Prop)
    (meet : ∃ i, A i ∧ B i) (x y : T)
    (a : ∀ i, A i → lock i = some x) (b : ∀ i, B i → lock i = some y) : x = y := by
  obtain ⟨i,u,v⟩ := meet
  exact Option.some.inj ((a i u).symm.trans (b i v))

-- One unit of fuel per idle tick. A write re-arms the local countdown.
theorem localDrain (w fuel : Nat → Nat) (busy : Nat → Prop)
    (cap : ∀ t, w t ≤ 65536)
    (small : ∀ t, fuel t < 32)
    (step : ∀ t, busy (t+1) → busy t ∧
      (w t < w (t+1) ∨ (w t = w (t+1) ∧ fuel (t+1) < fuel t))) :
    ¬ busy (1032+32*65537) := by
  have span (t n : Nat) (h : busy (t+n)) :
      busy t ∧ (w t < w (t+n) ∨ (w t = w (t+n) ∧ fuel (t+n)+n ≤ fuel t)) := by
    induction n with
    | zero => exact ⟨h, Or.inr ⟨rfl,Nat.le_refl _⟩⟩
    | succ n ih =>
      obtain ⟨a,b⟩ := step (t+n) h
      obtain ⟨c,d⟩ := ih a
      exact ⟨c,by rw [← Nat.add_assoc]; omega⟩
  apply R85CQ.drain (fun n => w (1032+32*n)) busy
  · intro n
    have := cap (1032+32*n)
    omega
  · intro n
    rw [Nat.mul_succ, ← Nat.add_assoc]
    intro h
    obtain ⟨a,b⟩ := span (1032+32*n) 32 h
    have := small (1032+32*n)
    exact ⟨a,by omega⟩

#print axioms restore
#print axioms age
#print axioms stale
#print axioms bindTarget
#print axioms localDrain
end R85CR
