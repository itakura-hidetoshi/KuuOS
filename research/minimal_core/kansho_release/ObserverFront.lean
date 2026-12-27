import DerivedPolicy
namespace K14Budget.Trace.Probe.Derived.Frontier
set_option autoImplicit false

structure Cost where
  risk : Nat
  cpu : Nat
  lag : Nat

def wins (a b : Cost) : Bool :=
  decide (a.risk ≤ b.risk ∧ a.cpu ≤ b.cpu ∧ a.lag ≤ b.lag ∧
    (a.risk < b.risk ∨ a.cpu < b.cpu ∨ a.lag < b.lag))

def keep (xs : List Cost) :=
  xs.filter fun b => !(xs.any fun a => wins a b)

theorem exactFront (xs : List Cost) (b : Cost) :
    b ∈ keep xs ↔ b ∈ xs ∧ ∀ a ∈ xs, wins a b = false := by
  simp [keep]

theorem transitive (a b c : Cost) (ab : wins a b = true) (bc : wins b c = true) :
    wins a c = true := by
  simp only [wins, decide_eq_true_eq] at *
  omega

def score (w a : Cost) := w.risk*a.risk + w.cpu*a.cpu + w.lag*a.lag

theorem strictScore (a b w : Cost) (x : 0 < w.risk) (y : 0 < w.cpu)
    (z : 0 < w.lag) (h : wins a b = true) : score w a < score w b := by
  simp only [wins, decide_eq_true_eq] at h
  obtain ⟨r,c,l,s⟩ := h
  have r' := Nat.mul_le_mul_left w.risk r
  have c' := Nat.mul_le_mul_left w.cpu c
  have l' := Nat.mul_le_mul_left w.lag l
  unfold score
  rcases s with e|e|e
  · have := Nat.mul_lt_mul_of_pos_left e x
    omega
  · have := Nat.mul_lt_mul_of_pos_left e y
    omega
  · have := Nat.mul_lt_mul_of_pos_left e z
    omega

theorem optimal (xs : List Cost) (w b : Cost) (x : 0 < w.risk) (y : 0 < w.cpu)
    (z : 0 < w.lag) (hb : b ∈ xs) (best : ∀ a ∈ xs, score w b ≤ score w a) :
    b ∈ keep xs := by
  refine (exactFront xs b).mpr ⟨hb,?_⟩
  intro a ha
  cases h : wins a b with
  | false => rfl
  | true => exact False.elim (Nat.not_le_of_lt (strictScore a b w x y z h) (best a ha))

-- Observers emit positive evaluation weights. A union preserves provenance.
def born (miss over wait : Nat) : Cost := ⟨over+1,miss+1,wait+1⟩

theorem generatedOptimal (xs : List Cost) (m o t : Nat) (b : Cost) (hb : b ∈ xs)
    (h : ∀ a ∈ xs, score (born m o t) b ≤ score (born m o t) a) : b ∈ keep xs :=
  optimal xs (born m o t) b (Nat.zero_lt_succ _) (Nat.zero_lt_succ _) (Nat.zero_lt_succ _) hb h

theorem merge (xs ys : List Cost) (b : Cost) (hb : b ∈ xs) :
    b ∈ keep (xs ++ ys) ↔ b ∈ keep xs ∧ ∀ a ∈ ys, wins a b = false := by
  simp [exactFront,hb]
  exact ⟨fun f => ⟨fun a ha => f a (.inl ha), fun a ha => f a (.inr ha)⟩,
    fun h a ha => ha.elim (h.1 a) (h.2 a)⟩

def delay (probe k : Nat) := min 8000 (max 250 (probe * (k+1)))

theorem waitBounds (p k : Nat) : 250 ≤ delay p k ∧ delay p k ≤ 8000 := by
  unfold delay
  omega

theorem backoff (p k : Nat) : delay p k ≤ delay p (k+1) := by
  have mono : ∀ a b : Nat, a ≤ b →
      min 8000 (max 250 a) ≤ min 8000 (max 250 b) := by
    intro a b h
    omega
  exact mono _ _ (Nat.mul_le_mul_left p (Nat.le_succ (k+1)))

theorem finiteFuel (fuel cost k : Nat) (p : 0 < cost) (h : (k+1)*cost ≤ fuel) :
    k < fuel / cost := by
  have := (Nat.le_div_iff_mul_le p).mpr h
  omega

theorem revoked (g n : Nat) (ls : List Nat) :
    batch g (g+1) n ls = 0 := stale _ _ _ (by omega)

theorem gate (g n : Nat) (axes : List Nat) :
    1 ≤ batch g g n axes ↔ 1 ≤ n ∧ ∀ a ∈ axes, 1 ≤ a := by
  simp [eligible]

theorem noPermanentHold (i g d : Nat → Nat) (ls : Nat → List Nat)
    (again : ∀ t, ∃ s, t ≤ s ∧ i s = g s ∧ 1 ≤ d s ∧ ∀ a ∈ ls s, 1 ≤ a) :
    ∀ n, ∃ t, n ≤ doneBy (fun s => batch (i s) (g s) (d s) (ls s)) t :=
  (availableIff i g d ls).mpr again

#print axioms exactFront
#print axioms transitive
#print axioms strictScore
#print axioms optimal
#print axioms generatedOptimal
#print axioms merge
#print axioms waitBounds
#print axioms backoff
#print axioms finiteFuel
#print axioms revoked
#print axioms gate
#print axioms noPermanentHold

#eval show IO Unit from do
  for a in [0:3] do
    for b in [0:3] do
      for c in [0:3] do
        for x in [0:3] do
          for y in [0:3] do
            for z in [0:3] do
              let v := Cost.mk a b c
              let u := Cost.mk x y z
              IO.println s!"FRONT {a} {b} {c} {x} {y} {z} {wins v u} {score (born a b c) u} {delay (100*x) y}"
end K14Budget.Trace.Probe.Derived.Frontier
