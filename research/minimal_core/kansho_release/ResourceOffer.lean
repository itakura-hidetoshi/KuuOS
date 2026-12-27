import Std

namespace K14Budget
set_option autoImplicit false

def offer (fresh : Bool) (d cpu wall u v : Nat) : Nat :=
  if fresh && decide (0 < u) && decide (0 < v) then
    min d (min (cpu / u) (wall / v))
  else 0

theorem rejected (d cpu wall u v : Nat) :
    offer false d cpu wall u v = 0 := by simp [offer]

theorem unknown (d cpu wall u v : Nat) (h : u = 0 ∨ v = 0) :
    offer true d cpu wall u v = 0 := by
  rcases h with rfl | rfl <;> simp [offer]

theorem feasible (d cpu wall u v n : Nat) (hu : 0 < u) (hv : 0 < v) :
    n ≤ offer true d cpu wall u v ↔ n ≤ d ∧ n*u ≤ cpu ∧ n*v ≤ wall := by
  simp [offer, hu, hv, Nat.le_min, Nat.le_div_iff_mul_le hu, Nat.le_div_iff_mul_le hv]

theorem safe (d cpu wall u v : Nat) (hu : 0 < u) (hv : 0 < v) :
    let n := offer true d cpu wall u v
    n ≤ d ∧ n*u ≤ cpu ∧ n*v ≤ wall :=
  (feasible d cpu wall u v _ hu hv).mp (Nat.le_refl _)

theorem maximal (d cpu wall u v n : Nat) (hu : 0 < u) (hv : 0 < v)
    (h : offer true d cpu wall u v < n) :
    d < n ∨ cpu < n*u ∨ wall < n*v := by
  have k : ¬ (n ≤ d ∧ n*u ≤ cpu ∧ n*v ≤ wall) := fun a =>
    Nat.not_le_of_lt h ((feasible d cpu wall u v n hu hv).mpr a)
  omega

theorem reserve (cap used floor amount : Nat)
    (fits : used + floor ≤ cap) (bound : amount ≤ cap - (used + floor)) :
    used + floor + amount ≤ cap := by omega

theorem realized (spent model room : Nat)
    (h : spent ≤ model) (k : model ≤ room) : spent ≤ room := Nat.le_trans h k

theorem noForecastGuarantee (room : Nat) : ∃ spent : Nat, room < spent :=
  ⟨room+1, Nat.lt_succ_self _⟩

#print axioms rejected
#print axioms unknown
#print axioms feasible
#print axioms safe
#print axioms maximal
#print axioms reserve
#print axioms realized
#print axioms noForecastGuarantee

#eval show IO Unit from do
  for d in [0,1,4,8,64] do
    for cpu in [0:9] do
      for wall in [0:9] do
        for u in [0:4] do
          for v in [0:4] do
            for f in [false,true] do
              IO.println s!"CASE {f} {d} {cpu} {wall} {u} {v} {offer f d cpu wall u v}"
end K14Budget
