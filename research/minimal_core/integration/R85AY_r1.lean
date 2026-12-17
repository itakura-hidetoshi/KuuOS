import Init
namespace R85AY

inductive Plan (Q V : Type) where
  | stop (answer : Option V)
  | ask (q : Q) (left right : Plan Q V)

variable {Q V W L : Type}

def run (read : Q → Bool) : Plan Q V → Option V
  | .stop a => a
  | .ask q l r => if read q then run read r else run read l

def prune (price : Q → Nat) : Plan Q V → Nat → Plan Q V
  | .stop a, _ => .stop a
  | .ask q l r, b =>
    if price q ≤ b then
      .ask q (prune price l (b - price q)) (prune price r (b - price q))
    else .stop none

theorem agree (p : Plan Q V) {a b : Q → Bool} (h : ∀ q, a q = b q) :
    run a p = run b p := by
  induction p with
  | stop v => rfl
  | ask q l r hl hr => simp only [run, h q, hl, hr]

theorem adaptiveTwins (log : W → L) (read : W → Q → Bool) (policy : L → Plan Q V)
    {x y : W} (e : log x = log y) (h : ∀ q, read x q = read y q) :
    run (read x) (policy (log x)) = run (read y) (policy (log y)) := by
  rw [e]
  exact agree _ h

def Sound (t : W → V) (a : W → Option V) : Prop :=
  ∀ w v, a w = some v → t w = v

theorem forcedHold {t : W → V} {a : W → Option V} (s : Sound t a)
    {x y : W} (e : a x = a y) (d : t x ≠ t y) : a x = none := by
  cases h : a x with
  | none => rfl
  | some v => exact False.elim (d ((s x v h).trans (s y v (e.symm.trans h)).symm))

theorem adaptiveNoGo (log : W → L) (read : W → Q → Bool) (policy : L → Plan Q V)
    (t : W → V) (s : Sound t (fun w => run (read w) (policy (log w))))
    {x y : W} (e : log x = log y) (h : ∀ q, read x q = read y q)
    (d : t x ≠ t y) : run (read x) (policy (log x)) = none :=
  forcedHold s (adaptiveTwins log read policy e h) d

def again (f : L → L) (a : L) : Nat → L
  | 0 => a
  | n+1 => f (again f a n)

theorem repeatSame (f : L → L) (n : Nat) {a b : L} (e : a = b) :
    again f a n = again f b n := by
  cases e
  rfl

theorem pruneAnswer (read : Q → Bool) (price : Q → Nat) (p : Plan Q V)
    (b : Nat) (v : V) (h : run read (prune price p b) = some v) :
    run read p = some v := by
  induction p generalizing b with
  | stop a => exact h
  | ask q l r hl hr =>
    by_cases ok : price q ≤ b
    · cases z : read q with
      | false =>
        simp [prune, ok, run, z] at h
        simpa [run, z] using hl (b - price q) h
      | true =>
        simp [prune, ok, run, z] at h
        simpa [run, z] using hr (b - price q) h
    · simp [prune, ok, run] at h

theorem budgetSound (read : W → Q → Bool) (price : Q → Nat) (p : W → Plan Q V)
    (t : W → V) (s : Sound t (fun w => run (read w) (p w))) (b : Nat) :
    Sound t (fun w => run (read w) (prune price (p w) b)) :=
  fun w v h => s w v (pruneAnswer (read w) price (p w) b v h)

theorem splitComplete (read : W → Q → Bool) (q : Q) (t : W → V) (l r : Plan Q V)
    (hl : ∀ w, read w q = false → run (read w) l = some (t w))
    (hr : ∀ w, read w q = true → run (read w) r = some (t w)) :
    ∀ w, run (read w) (.ask q l r) = some (t w) := by
  intro w
  cases h : read w q with
  | false => simpa [run, h] using hl w h
  | true => simpa [run, h] using hr w h

end R85AY
#print axioms R85AY.agree
#print axioms R85AY.adaptiveTwins
#print axioms R85AY.forcedHold
#print axioms R85AY.adaptiveNoGo
#print axioms R85AY.repeatSame
#print axioms R85AY.pruneAnswer
#print axioms R85AY.budgetSound
#print axioms R85AY.splitComplete
