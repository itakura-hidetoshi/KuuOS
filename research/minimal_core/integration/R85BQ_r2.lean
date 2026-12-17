import R85BP
namespace R85BQ
open R85BO
variable {N X K V : Type}

def Covered (w eligible : N → Prop) :=
  ∃ loan : Option N, (∀ i, loan = some i → eligible i) ∧
    Fits (fun i => w i ∧ loan ≠ some i)

theorem baseline (w eligible : N → Prop) (h : Fits w) : Covered w eligible := by
  obtain ⟨s,t⟩ := h
  refine ⟨none, ?_, ?_⟩
  · intro i e
    cases e
  · exact ⟨s, fun i a => t i a.1⟩

theorem lend (w eligible : N → Prop) (x y : N) (e : eligible x)
    (h : ∀ i, w i → i = x ∨ i = y) : Covered w eligible := by
  refine ⟨some x, ?_, some y, ?_⟩
  · intro i a
    exact (Option.some.inj a) ▸ e
  · intro i a
    rcases h i a.1 with b | b
    · exact False.elim (a.2 (congrArg some b.symm))
    · exact congrArg some b.symm

theorem blocked (w eligible : N → Prop) (x y : N) (a : w x) (b : w y)
    (ne : x ≠ y) (u : ¬ eligible x) (v : ¬ eligible y) :
    ¬ Covered w eligible := by
  rintro ⟨loan,ok,h⟩
  exact overflow (fun i => w i ∧ loan ≠ some i) x y
    ⟨a,fun e => u (ok x e)⟩ ⟨b,fun e => v (ok y e)⟩ ne h

theorem reuse (key : X → K) (judge : K → Prop) (old now : X)
    (h : ¬ judge (key old)) (e : key old = key now) : ¬ judge (key now) := by
  rw [← e]
  exact h

theorem omission :
    ¬ ∃ decision : Unit → Prop, ∀ eligible : Bool → Prop,
      decision () ↔ Covered (fun _ => True) eligible := by
  rintro ⟨d,h⟩
  have yes := (h (fun _ => True)).mpr
    (lend (fun _ => True) (fun _ => True) false true trivial (by intro i _; cases i <;> simp))
  exact blocked (fun _ => True) (fun _ => False) false true trivial trivial
    (by decide) (fun a => a) (fun a => a) ((h (fun _ => False)).mp yes)

theorem staleHold (v w : V) (g : N → Option N) (fault : (N → Prop) → Prop)
    (ne : v ≠ w) (backup : Prop) :
    ¬ (R85BP.Ready v w g fault ∧ backup) :=
  fun h => R85BP.stale v w g fault ne h.1

end R85BQ
#print axioms R85BQ.baseline
#print axioms R85BQ.lend
#print axioms R85BQ.blocked
#print axioms R85BQ.reuse
#print axioms R85BQ.omission
#print axioms R85BQ.staleHold
