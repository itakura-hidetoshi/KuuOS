import ResourceOffer

namespace K14Budget.Trace
set_option autoImplicit false

-- A read-only proposal. cleared refers to evidence after a previous alarm.
def nextCount (fresh alarm cleared : Bool) (d c w u v ec ew : Nat) :=
  offer (fresh && (!alarm || cleared)) d c w (u+ec) (v+ew)

theorem cancelled (a b : Bool) (d c w u v x y : Nat) :
    nextCount false a b d c w u v x y = 0 :=
  rejected d c w (u+x) (v+y)

theorem pending (d c w u v x y : Nat) :
    nextCount true true false d c w u v x y = 0 :=
  rejected d c w (u+x) (v+y)

theorem restored (a : Bool) (d c w u v x y n : Nat)
    (hu : 0 < u) (hv : 0 < v) :
    n ≤ nextCount true a true d c w u v x y ↔
      n ≤ d ∧ n*(u+x) ≤ c ∧ n*(v+y) ≤ w := by
  cases a <;> exact feasible d c w (u+x) (v+y) n (by omega) (by omega)

theorem tighter (d c w u v x y : Nat) (hu : 0 < u) (hv : 0 < v) :
    offer true d c w (u+x) (v+y) ≤ offer true d c w u v := by
  obtain ⟨hd,hc,hw⟩ := safe d c w (u+x) (v+y) (by omega) (by omega)
  exact (feasible d c w u v _ hu hv).mpr
    ⟨hd, Nat.le_trans (Nat.mul_le_mul_left _ (Nat.le_add_right u x)) hc,
         Nat.le_trans (Nat.mul_le_mul_left _ (Nat.le_add_right v y)) hw⟩

-- Instantiate separately for CPU microseconds and elapsed nanoseconds.
-- A model breach is allowed if the actual cost still fits the available room.
inductive Ledger (cap floor : Nat) : Nat → Prop where
  | start (h : floor ≤ cap) : Ledger cap floor 0
  | charge {used actual : Nat} (prior : Ledger cap floor used)
      (fits : actual ≤ cap - (used + floor)) : Ledger cap floor (used + actual)

theorem invariant {cap floor used : Nat} (t : Ledger cap floor used) :
    used + floor ≤ cap := by
  induction t with
  | start h => omega
  | charge prior fits ih =>
    have h := reserve _ _ _ _ ih fits
    omega

theorem extend {cap floor used actual model : Nat} (t : Ledger cap floor used)
    (h : actual ≤ model) (k : model ≤ cap - (used + floor)) :
    Ledger cap floor (used + actual) :=
  .charge t (realized _ _ _ h k)

theorem breach {cap floor used actual : Nat}
    (h : cap - (used + floor) < actual) :
    ¬ Ledger cap floor (used + actual) := by
  intro t
  have k := invariant t
  omega

#print axioms cancelled
#print axioms pending
#print axioms restored
#print axioms tighter
#print axioms invariant
#print axioms extend
#print axioms breach

#eval show IO Unit from do
  for f in [false,true] do
    for a in [false,true] do
      for b in [false,true] do
        for c in [0:9] do
          for w in [0:9] do
            for x in [0:3] do
              for y in [0:3] do
                IO.println s!"TRACE {f} {a} {b} {c} {w} {x} {y} {nextCount f a b 4 c w 1 2 x y}"
end K14Budget.Trace
