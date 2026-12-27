import ObserverFront

namespace K14Budget.Trace.Probe.Derived.Frontier.Axis
set_option autoImplicit false

-- A contextual coordinate is live precisely when a witness remains.
def live (k : Nat) (support : List Nat) := support.contains k

theorem birth (k : Nat) (xs : List Nat) : live k (k::xs) = true := by
  simp [live]

theorem retirement (k : Nat) (xs : List Nat) :
    live k xs = false ↔ k ∉ xs := by simp [live]

inductive Rule where
  | axis (k : Nat)
  | combine (left right : Rule)

def evalRule (f : Nat → Nat) : Rule → Nat
  | .axis k => f k
  | .combine l r => evalRule f l + evalRule f r

def generate : List Nat → Rule → Rule
  | [], r => r
  | k::ks, r => generate ks (.combine r (.axis k))

theorem generated (ks : List Nat) (r : Rule) (f : Nat → Nat) :
    evalRule f (generate ks r) = evalRule f r + (ks.map f).sum := by
  induction ks generalizing r with
  | nil => simp [generate]
  | cons k ks ih => simp [generate,ih,evalRule,Nat.add_assoc]

-- Tight coordinate bounds recover even unsupported efficient points.
def bounded (a b : Cost) := a.risk ≤ b.risk ∧ a.cpu ≤ b.cpu ∧ a.lag ≤ b.lag

theorem box (xs : List Cost) (b : Cost) :
    b ∈ keep xs ↔ b ∈ xs ∧ ∀ a ∈ xs, bounded a b → bounded b a := by
  rw [exactFront]
  apply and_congr_right
  intro _
  constructor
  · intro h a ha hab
    have z := h a ha
    simp only [wins, decide_eq_false_iff_not] at z
    unfold bounded at hab ⊢
    omega
  · intro h a ha
    have z := h a ha
    unfold bounded at z
    simp only [wins, decide_eq_false_iff_not]
    omega

def valley : List Cost := [⟨0,4,0⟩,⟨2,3,0⟩,⟨4,0,0⟩]

theorem unsupported :
    (Cost.mk 2 3 0) ∈ keep valley ∧
    ∀ w : Cost, 0 < w.cpu → ¬ (∀ a ∈ valley, score w ⟨2,3,0⟩ ≤ score w a) := by
  constructor
  · rw [exactFront]
    refine ⟨by simp [valley],?_⟩
    intro a ha
    simp only [valley,List.mem_cons,List.not_mem_nil,or_false] at ha
    rcases ha with rfl | rfl | rfl <;> decide
  · intro w hw h
    have x := h ⟨0,4,0⟩ (by simp [valley])
    have y := h ⟨4,0,0⟩ (by simp [valley])
    simp only [score,Nat.mul_zero,Nat.add_zero,Nat.zero_add] at x y
    omega

-- Independent local partial readings. Missing values are not zero.
def join (a b : Option Nat) := a.orElse fun _ => b

theorem compatible (a b : Option Nat) :
    (∃ s : Option Nat, (∀ x, a = some x → s = some x) ∧
        (∀ y, b = some y → s = some y)) ↔
      ∀ x y, a = some x → b = some y → x = y := by
  constructor
  · rintro ⟨s,l,r⟩ x y hx hy
    exact Option.some.inj ((l x hx).symm.trans (r y hy))
  · intro h
    refine ⟨join a b,?_,?_⟩
    · rintro x rfl
      rfl
    · rintro y rfl
      cases a with
      | none => rfl
      | some x => exact congrArg some (h x y rfl rfl)

theorem fuelBarrier (fuel : Nat) (f : Nat → Nat) (cap : ∀ t, doneBy f t ≤ fuel) :
    ¬ (∀ t, ∃ s, t ≤ s ∧ 0 < f s) := by
  intro h
  obtain ⟨t,ht⟩ := (unboundedIff f).mpr h (fuel+1)
  have := cap t
  omega

theorem hold (g n : Nat) (axes : List Nat) (h : 0 ∈ axes) :
    batch g g n axes = 0 := by
  unfold batch
  rw [missing _ _ h]
  simp [generationQuota]

#print axioms birth
#print axioms retirement
#print axioms generated
#print axioms box
#print axioms unsupported
#print axioms compatible
#print axioms fuelBarrier
#print axioms hold

#eval show IO Unit from do
  for i in [0:5] do
    for j in [0:5] do
      for k in [0:5] do
        for t in [0:5] do
          let f := fun x : Nat => (x + t) % 5
          IO.println s!"AXIS {i} {j} {k} {t} {live t [i,j,k]} {evalRule f (generate [j,k] (.axis i))}"
end K14Budget.Trace.Probe.Derived.Frontier.Axis
