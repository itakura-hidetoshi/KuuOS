import Std

/- Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
R85I-C. Direct authorship, finite exact integer masses, no production authority.
Review 49544072437 (49543614697 drift retained, identical 44 hits). OpenHorizon.posteriorSuccess is
a binary rational definition, common density scaling assumes nonzero real
densities, and the mode mass results concern real mixing kernels. R85B2.optimal
assumes equal branch probabilities. None supplies this conditional triple.
Historical kernel observations stay HOLD. No novelty claim.
Each denominator is explicit. No integer division or rounded prediction. -/
namespace R85IC

inductive Law where
  | pos | nil | neg

-- Conditional probabilities in quarters. The outcome always uses the positive law.
def q (m : Law) (h x : Bool) : Nat :=
  match m with
  | .pos => if h = x then 3 else 1
  | .nil => 2
  | .neg => if (!h) = x then 3 else 1

def weight (m : Law) (h : Bool) : List Bool → Nat
  | [] => 1
  | x :: xs => q m h x * weight m h xs

-- Fair latent sign. Common denominator 2 * 4^(length xs + length ys).
def mass (m : Law) (xs ys : List Bool) : Nat :=
  weight m true xs * weight .pos true ys +
  weight m false xs * weight .pos false ys

theorem channel_total (m : Law) (h : Bool) :
    q m h true + q m h false = 4 := by
  cases m <;> cases h <;> rfl

theorem flip (h : Bool) (xs : List Bool) :
    weight .neg h xs = weight .pos (!h) xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    exact congrArg (fun t => q .neg h x * t) ih

theorem null_same (xs : List Bool) :
    weight .nil true xs = weight .nil false xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    exact congrArg (fun t => 2 * t) ih

theorem probe_equivalent (xs : List Bool) :
    mass .pos xs [] = mass .neg xs [] := by
  unfold mass
  rw [flip true, flip false]
  exact Nat.add_comm _ _

theorem outcome_partition (m : Law) (xs ys : List Bool) :
    mass m xs (true :: ys) + mass m xs (false :: ys) = 4 * mass m xs ys := by
  let a := weight m true xs
  let b := weight m false xs
  let c := weight .pos true ys
  let d := weight .pos false ys
  change a * (3*c) + b * (1*d) + (a * (1*c) + b * (3*d)) = 4 * (a*c + b*d)
  rw [Nat.one_mul, Nat.one_mul, Nat.mul_left_comm a 3 c, Nat.mul_left_comm b 3 d]
  omega

-- A fraction is its numerator and a strictly positive common denominator.
structure Belief where
  plus : Nat
  neutral : Nat
  minus : Nat
  den : Nat
  positive : 0 < den
  normalized : plus + neutral + minus = den

def update (b : Belief) (p u n : Nat)
    (hz : 0 < b.plus*p + b.neutral*u + b.minus*n) : Belief :=
  ⟨b.plus*p, b.neutral*u, b.minus*n, _, hz, rfl⟩

theorem posterior_mass (b : Belief) (p u n : Nat)
    (hz : 0 < b.plus*p + b.neutral*u + b.minus*n) :
    let a := update b p u n hz
    a.plus + a.neutral + a.minus = a.den ∧ 0 < a.den :=
  ⟨rfl, hz⟩

theorem preserve_direction (b : Belief) (xs : List Bool)
    (hz : 0 < b.plus * mass .pos xs [] + b.neutral * mass .nil xs [] +
      b.minus * mass .neg xs []) :
    let a := update b (mass .pos xs []) (mass .nil xs []) (mass .neg xs []) hz
    a.plus * b.minus = a.minus * b.plus := by
  change b.plus * mass .pos xs [] * b.minus = b.minus * mass .neg xs [] * b.plus
  rw [probe_equivalent]
  ac_rfl

def mix (xs ys : List Bool) : Nat :=
  mass .pos xs ys + mass .nil xs ys + mass .neg xs ys

theorem fair_before_feedback (xs : List Bool) :
    mix xs [true] = 2 * mix xs [] := by
  let a := fun m => weight m true xs
  let b := fun m => weight m false xs
  change a .pos * 3 + b .pos * 1 + (a .nil * 3 + b .nil * 1) +
    (a .neg * 3 + b .neg * 1) = 2 * (a .pos * 1 + b .pos * 1 +
      (a .nil * 1 + b .nil * 1) + (a .neg * 1 + b .neg * 1))
  have hp : a .neg = b .pos := flip true xs
  have hn : b .neg = a .pos := flip false xs
  have hu : a .nil = b .nil := null_same xs
  rw [hp, hn, hu]
  omega

-- One terminal hit, no later feedback. Cost is in the same scaled mass units.
theorem single_stop (xs : List Bool) (cost : Nat) (hc : 0 < cost) :
    mix xs [true] < 2 * mix xs [] + cost := by
  rw [fair_before_feedback]
  omega

def pair (m : Law) (y : Bool) : Nat := mass m [true] [y]

theorem agreement_counts :
    (pair .pos true, pair .nil true, pair .neg true) = (10,8,6) ∧
    (pair .pos false, pair .nil false, pair .neg false) = (6,8,10) :=
  ⟨rfl, rfl⟩

def uniform : Belief := ⟨1,1,1,3,by decide,rfl⟩

theorem paired_update :
    let a := update uniform (pair .pos true) (pair .nil true) (pair .neg true) (by decide)
    (a.plus,a.neutral,a.minus,a.den) = (10,8,6,24) := by
  rfl

-- Same law, two independent fair latent axes. X1 = X2 = true.
def two (ys zs : List Bool) : Nat :=
  mass .pos [true] ys * mass .pos [true] zs +
  mass .nil [true] ys * mass .nil [true] zs +
  mass .neg [true] ys * mass .neg [true] zs

theorem transfer :
    2 * two [] [true] = 4 * two [] [] ∧
    48 * two [true] [true] = 25 * (4 * two [true] []) ∧
    0 < two [true] [] ∧ 2 * two [true] [true] > 4 * two [true] [] := by
  decide

def best (xs ys : List Bool) : Nat :=
  max (mass .pos xs ys) (max (mass .nil xs ys) (mass .neg xs ys))

-- Correct guesses in common units conditional on xs; total mass = 4 * mix xs [].
theorem increasing_gain :
    best [] [true] + best [] [false] = 4 * best [] [] ∧
    12 * (best [true] [true] + best [true] [false]) =
      12 * (4 * best [true] []) + 4 * mix [true] [] ∧
    0 < mix [true] [] := by
  decide

end R85IC
