import Lean
namespace Madhyamaka.Ch27V02
#eval Lean.versionString

inductive Reach {S : Type} (R : S → S → Prop) : Nat → S → S → Prop where
  | zero (x : S) : Reach R 0 x x
  | step {n : Nat} {x y z : S} : Reach R n x y → R y z → Reach R (n+1) x z

def Possible {S : Type} (R : S → S → Prop) (n : Nat) (x : S) (P : S → Prop) : Prop :=
  ∃ y, Reach R n x y ∧ P y

def Necessary {S : Type} (R : S → S → Prop) (n : Nat) (x : S) (P : S → Prop) : Prop :=
  ∀ y, Reach R n x y → P y

def Serial {S : Type} (R : S → S → Prop) : Prop := ∀ x, ∃ y, R x y

def Included {S : Type} (R T : S → S → Prop) : Prop := ∀ x y, R x y → T x y

def Terminal {S : Type} (R : S → S → Prop) (x : S) : Prop := ∀ y, ¬ R x y

theorem reach_zero_iff {S : Type} {R : S → S → Prop} {x y : S} :
    Reach R 0 x y ↔ x = y := by
  constructor
  · intro h
    cases h
    rfl
  · intro h
    cases h
    exact Reach.zero x

theorem reach_succ_iff {S : Type} {R : S → S → Prop} {n : Nat} {x z : S} :
    Reach R (n+1) x z ↔ ∃ y, Reach R n x y ∧ R y z := by
  constructor
  · intro h
    cases h with
    | step hp he => exact ⟨_,hp,he⟩
  · rintro ⟨y, hp, he⟩
    exact Reach.step hp he

theorem reach_append {S : Type} {R : S → S → Prop} {m n : Nat} {x y z : S}
    (h : Reach R m x y) (k : Reach R n y z) : Reach R (m+n) x z := by
  induction k with
  | zero => simpa using h
  | step _ he ih => exact Reach.step (ih h) he

theorem reach_split {S : Type} {R : S → S → Prop} {m n : Nat} {x z : S}
    (h : Reach R (m+n) x z) : ∃ y, Reach R m x y ∧ Reach R n y z := by
  induction n generalizing z with
  | zero => exact ⟨z, by simpa using h, Reach.zero z⟩
  | succ n ih =>
    obtain ⟨w, hw, hz⟩ := reach_succ_iff.mp h
    obtain ⟨y, hy, hyw⟩ := ih hw
    exact ⟨y, hy, Reach.step hyw hz⟩

theorem reach_monotone {S : Type} {R T : S → S → Prop}
    (inc : Included R T) {n : Nat} {x y : S} (h : Reach R n x y) : Reach T n x y := by
  induction h with
  | zero x => exact Reach.zero x
  | step _ he ih => exact Reach.step ih (inc _ _ he)

theorem possible_monotone {S : Type} {R T : S → S → Prop} (inc : Included R T)
    {n : Nat} {x : S} {P : S → Prop} (h : Possible R n x P) : Possible T n x P := by
  rcases h with ⟨y,hy,hp⟩
  exact ⟨y,reach_monotone inc hy,hp⟩

theorem necessary_antitone {S : Type} {R T : S → S → Prop} (inc : Included R T)
    {n : Nat} {x : S} {P : S → Prop} (h : Necessary T n x P) : Necessary R n x P := by
  intro y hy
  exact h y (reach_monotone inc hy)

theorem serial_reachable {S : Type} {R : S → S → Prop} (hs : Serial R) (x : S) (n : Nat) :
    ∃ y, Reach R n x y := by
  induction n with
  | zero => exact ⟨x,Reach.zero x⟩
  | succ n ih =>
    rcases ih with ⟨y,hy⟩
    rcases hs y with ⟨z,hz⟩
    exact ⟨z,Reach.step hy hz⟩

theorem necessary_implies_possible_of_reached {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop} (h : Necessary R n x P)
    (hr : ∃ y, Reach R n x y) : Possible R n x P := by
  rcases hr with ⟨y,hy⟩
  exact ⟨y,hy,h y hy⟩

theorem necessary_implies_possible_of_serial {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop} (hs : Serial R) (h : Necessary R n x P) :
    Possible R n x P := necessary_implies_possible_of_reached h (serial_reachable hs x n)

theorem no_possible_iff_necessary_not {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop} :
    ¬ Possible R n x P ↔ Necessary R n x (fun y => ¬ P y) := by
  constructor
  · intro h y hy hp
    exact h ⟨y,hy,hp⟩
  · intro h hp
    rcases hp with ⟨y,hy,hp⟩
    exact h y hy hp

theorem opposite_possible_excludes_necessary {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop} (h : Possible R n x (fun y => ¬ P y)) :
    ¬ Necessary R n x P := by
  intro hn
  rcases h with ⟨y,hy,hp⟩
  exact hp (hn y hy)

theorem both_possible_not_contradiction {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop}
    (hp : Possible R n x P) (hn : Possible R n x (fun y => ¬ P y)) :
    ∃ y z, Reach R n x y ∧ Reach R n x z ∧ y ≠ z := by
  rcases hp with ⟨y,hy,hpy⟩
  rcases hn with ⟨z,hz,hnz⟩
  refine ⟨y,z,hy,hz,?_⟩
  intro e
  exact hnz (e ▸ hpy)

theorem no_reach_both_necessary {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop} (h : ¬ ∃ y, Reach R n x y) :
    Necessary R n x P ∧ Necessary R n x (fun y => ¬ P y) := by
  constructor
  · intro y hy
    exact False.elim (h ⟨y,hy⟩)
  · intro y hy
    exact False.elim (h ⟨y,hy⟩)

theorem both_necessary_no_reach {S : Type} {R : S → S → Prop}
    {n : Nat} {x : S} {P : S → Prop} (h : Necessary R n x P ∧ Necessary R n x (fun y => ¬ P y)) :
    ¬ ∃ y, Reach R n x y := by
  rintro ⟨y,hy⟩
  exact h.2 y hy (h.1 y hy)

theorem terminal_no_successor {S : Type} {R : S → S → Prop} {x : S}
    (h : Terminal R x) : ¬ ∃ y, Reach R 1 x y := by
  rintro ⟨y,hy⟩
  obtain ⟨z,hz,he⟩ := reach_succ_iff.mp hy
  have e := reach_zero_iff.mp hz
  exact h y (e.symm ▸ he)

theorem no_successor_terminal {S : Type} {R : S → S → Prop} {x : S}
    (h : ¬ ∃ y, Reach R 1 x y) : Terminal R x := by
  intro y hy
  exact h ⟨y,Reach.step (Reach.zero x) hy⟩

theorem reach_invariant {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : ∀ a b, P a → R a b → P b) {n : Nat} {x y : S}
    (hx : P x) (hr : Reach R n x y) : P y := by
  induction hr with
  | zero => exact hx
  | step _ he ih => exact h _ _ (ih hx) he

theorem invariant_necessary {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : ∀ a b, P a → R a b → P b) {n : Nat} {x : S} (hx : P x) :
    Necessary R n x P := fun _ hr => reach_invariant h hx hr

theorem necessary_then_possible {S : Type} {R : S → S → Prop} {P Q : S → Prop}
    {m n : Nat} {x : S} (hr : ∃ y, Reach R m x y) (h : Necessary R m x P)
    (k : ∀ y, P y → Possible R n y Q) : Possible R (m+n) x Q := by
  rcases hr with ⟨y,hy⟩
  rcases k y (h y hy) with ⟨z,hz,hq⟩
  exact ⟨z,reach_append hy hz,hq⟩

theorem necessary_composition {S : Type} {R : S → S → Prop} {P Q : S → Prop}
    {m n : Nat} {x : S} (h : Necessary R m x P)
    (k : ∀ y, P y → Necessary R n y Q) : Necessary R (m+n) x Q := by
  intro z hz
  rcases reach_split hz with ⟨y,hy,hyz⟩
  exact k y (h y hy) z hyz

theorem possible_not_necessary_example :
    Possible (fun (_ _ : Bool) => True) 1 false (fun y => y = true) ∧
    ¬ Necessary (fun (_ _ : Bool) => True) 1 false (fun y => y = true) := by
  constructor
  · exact ⟨true,Reach.step (Reach.zero false) trivial,rfl⟩
  · intro h
    exact (by decide : false ≠ true) (h false (Reach.step (Reach.zero false) trivial))

theorem restrictive_necessary_not_possible :
    Necessary (fun (_ _ : Bool) => False) 1 false (fun y => y = true) ∧
    ¬ Possible (fun (_ _ : Bool) => False) 1 false (fun y => y = true) := by
  constructor
  · intro y hy
    rcases reach_succ_iff.mp hy with ⟨_,_,hf⟩
    exact False.elim hf
  · rintro ⟨y,hy,_⟩
    rcases reach_succ_iff.mp hy with ⟨_,_,hf⟩
    exact hf

def BoundedStep (N : Nat) (x y : Nat) : Prop := x < N ∧ y = x+1
def InfiniteStep (x y : Nat) : Prop := y = x+1

theorem bounded_included_infinite (N : Nat) : Included (BoundedStep N) InfiniteStep := by
  intro x y h
  exact h.2

theorem bounded_path (N n : Nat) (h : n ≤ N) : Reach (BoundedStep N) n 0 n := by
  induction n with
  | zero => exact Reach.zero 0
  | succ n ih =>
    exact Reach.step (ih (by omega)) (⟨by omega,rfl⟩ : BoundedStep N n (n+1))

theorem bounded_terminal (N : Nat) : Terminal (BoundedStep N) N := by
  intro y h
  exact (Nat.lt_irrefl N) h.1

theorem infinite_not_terminal (x : Nat) : ¬ Terminal InfiniteStep x := by
  intro h
  exact h (x+1) rfl

theorem infinite_endpoint {n x y : Nat} (h : Reach InfiniteStep n x y) : y = x+n := by
  induction h with
  | zero => simp
  | step _ he ih =>
    change _ = _ + 1 at he
    omega

theorem bounded_endpoint {N n x y : Nat} (h : Reach (BoundedStep N) n x y) : y = x+n :=
  infinite_endpoint (reach_monotone (bounded_included_infinite N) h)

theorem bounded_same_prefix (N n : Nat) (h : n ≤ N) (y : Nat) :
    Reach (BoundedStep N) n 0 y ↔ Reach InfiniteStep n 0 y := by
  constructor
  · exact reach_monotone (bounded_included_infinite N)
  · intro hr
    have e := infinite_endpoint hr
    simp at e
    rw [e]
    exact bounded_path N n h

theorem bounded_no_longer_path (N : Nat) : ¬ ∃ y, Reach (BoundedStep N) (N+1) 0 y := by
  rintro ⟨y,hy⟩
  rcases reach_succ_iff.mp hy with ⟨w,hw,he⟩
  have ew := bounded_endpoint hw
  simp at ew
  exact (bounded_terminal N y) (ew ▸ he)

theorem infinite_serial : Serial InfiniteStep := by
  intro x
  exact ⟨x+1,rfl⟩

theorem prefix_does_not_decide_nontermination (N : Nat) :
    (∀ n ≤ N, ∀ y, Reach (BoundedStep N) n 0 y ↔ Reach InfiniteStep n 0 y) ∧
    (¬ ∃ y, Reach (BoundedStep N) (N+1) 0 y) ∧
    (∃ y, Reach InfiniteStep (N+1) 0 y) :=
  ⟨fun n hn y => bounded_same_prefix N n hn y, bounded_no_longer_path N,
    serial_reachable infinite_serial 0 (N+1)⟩

def Enabled {A S : Type} (R : A → S → S → Prop) (a : A) (x : S) : Prop :=
  ∃ y, R a x y

def Guarantees {A S : Type} (R : A → S → S → Prop) (a : A) (x : S) (P : S → Prop) : Prop :=
  Enabled R a x ∧ ∀ y, R a x y → P y

theorem guarantee_implies_success_possible {A S : Type} {R : A → S → S → Prop}
    {a : A} {x : S} {P : S → Prop} (h : Guarantees R a x P) :
    ∃ y, R a x y ∧ P y := by
  rcases h.1 with ⟨y,hy⟩
  exact ⟨y,hy,h.2 y hy⟩

theorem failed_outcome_excludes_guarantee {A S : Type} {R : A → S → S → Prop}
    {a : A} {x y : S} {P : S → Prop} (h : R a x y) (hn : ¬ P y) :
    ¬ Guarantees R a x P := by
  intro hg
  exact hn (hg.2 y h)

theorem guarantee_not_from_possible :
    (∃ y : Bool, True ∧ y = true) ∧
    ¬ Guarantees (fun (_ : Unit) (_ _ : Bool) => True) () false (fun y => y = true) := by
  constructor
  · exact ⟨true,trivial,rfl⟩
  · exact failed_outcome_excludes_guarantee (y := false) trivial (by decide)

theorem choice_not_all_choices :
    (∃ a : Bool, Guarantees (fun a (_ : Bool) y => y = a) a false (fun y => y = true)) ∧
    ¬ (∀ a : Bool, Guarantees (fun a (_ : Bool) y => y = a) a false (fun y => y = true)) := by
  constructor
  · exact ⟨true,⟨true,rfl⟩,fun y hy => hy⟩
  · intro h
    exact (failed_outcome_excludes_guarantee (y := false)
      (R := fun a (_ : Bool) y => y = a) (a := false) (x := false)
      (P := fun y => y = true) rfl (by decide)) (h false)

theorem disabled_not_guarantee {A S : Type} {R : A → S → S → Prop}
    {a : A} {x : S} {P : S → Prop} (h : ¬ Enabled R a x) : ¬ Guarantees R a x P :=
  fun hg => h hg.1

theorem equal_default_different_intervention :
    ∃ f g : Bool → Bool, f false = g false ∧ f true ≠ g true :=
  ⟨fun _ => false,id,rfl,by decide⟩

theorem transition_and_difference :
    Reach InfiniteStep 1 0 1 ∧ (0 : Nat) ≠ 1 :=
  ⟨Reach.step (Reach.zero 0) rfl,by decide⟩


def CountdownStep : Option Nat → Option Nat → Prop
  | none, some _ => True
  | some a, some b => a = b+1
  | _, _ => False

theorem countdown_path (k : Nat) : ∀ n, Reach CountdownStep n (some (k+n)) (some k) := by
  intro n
  induction n generalizing k with
  | zero => exact Reach.zero _
  | succ n ih =>
    have h := ih (k+1)
    have e : k+1+n = k+(n+1) := by omega
    rw [e] at h
    exact Reach.step h rfl

theorem countdown_arbitrarily_long (n : Nat) : ∃ y, Reach CountdownStep n none y := by
  cases n with
  | zero => exact ⟨none,Reach.zero none⟩
  | succ n =>
    have h : Reach CountdownStep 1 none (some n) := Reach.step (Reach.zero none) trivial
    have hn : Reach CountdownStep n (some n) (some 0) := by simpa using countdown_path 0 n
    have k := reach_append h hn
    have e : 1+n = n+1 := by omega
    rw [e] at k
    exact ⟨some 0,k⟩

theorem countdown_from_some_bound {a : Nat} {n : Nat} {y : Option Nat}
    (h : Reach CountdownStep n (some a) y) : ∃ b, y = some b ∧ a = b+n := by
  induction n generalizing y with
  | zero =>
    exact ⟨a,(reach_zero_iff.mp h).symm,by simp⟩
  | succ n ih =>
    rcases reach_succ_iff.mp h with ⟨w,hw,he⟩
    rcases ih hw with ⟨b,rfl,hb⟩
    cases y with
    | none => cases he
    | some c =>
      change b = c+1 at he
      exact ⟨c,rfl,by omega⟩

theorem trajectory_reaches {S : Type} {R : S → S → Prop} (f : Nat → S)
    (hf : ∀ n, R (f n) (f (n+1))) (m n : Nat) : Reach R n (f m) (f (m+n)) := by
  induction n with
  | zero => simpa using Reach.zero (R := R) (f m)
  | succ n ih => exact Reach.step ih (hf (m+n))

theorem countdown_no_infinite_trajectory :
    ¬ ∃ f : Nat → Option Nat, f 0 = none ∧ ∀ n, CountdownStep (f n) (f (n+1)) := by
  rintro ⟨f,h0,hf⟩
  have h1 := hf 0
  rw [h0] at h1
  cases e : f 1 with
  | none => rw [e] at h1; contradiction
  | some a =>
    have h := trajectory_reaches f hf 1 (a+1)
    rw [e] at h
    rcases countdown_from_some_bound h with ⟨b,_,hb⟩
    omega

theorem arbitrarily_long_not_infinite :
    (∀ n, ∃ y, Reach CountdownStep n none y) ∧
    ¬ ∃ f : Nat → Option Nat, f 0 = none ∧ ∀ n, CountdownStep (f n) (f (n+1)) :=
  ⟨countdown_arbitrarily_long,countdown_no_infinite_trajectory⟩


def Nonvacuous {S : Type} (R : S → S → Prop) (n : Nat) (x : S) (P : S → Prop) : Prop :=
  (∃ y, Reach R n x y) ∧ Necessary R n x P

theorem nonvacuous_not_monotone :
    ∃ R T : Bool → Bool → Prop, Included R T ∧
      Nonvacuous R 1 false (fun y => y = true) ∧
      ¬ Nonvacuous T 1 false (fun y => y = true) := by
  refine ⟨fun _ y => y = true,fun _ _ => True,?_,?_,?_⟩
  · intro _ _ _
    trivial
  · refine ⟨⟨true,Reach.step (Reach.zero false) rfl⟩,?_⟩
    intro y hy
    rcases reach_succ_iff.mp hy with ⟨_,_,he⟩
    exact he
  · intro h
    exact possible_not_necessary_example.2 h.2

theorem nonvacuous_not_antitone :
    ∃ R T : Bool → Bool → Prop, Included R T ∧
      Nonvacuous T 1 false (fun y => y = true) ∧
      ¬ Nonvacuous R 1 false (fun y => y = true) := by
  refine ⟨fun _ _ => False,fun _ y => y = true,?_,?_,?_⟩
  · intro _ _ h
    exact False.elim h
  · refine ⟨⟨true,Reach.step (Reach.zero false) rfl⟩,?_⟩
    intro y hy
    rcases reach_succ_iff.mp hy with ⟨_,_,he⟩
    exact he
  · intro h
    exact terminal_no_successor (R := fun (_ _ : Bool) => False) (x := false)
      (fun _ hf => hf) h.1

theorem terminal_antitone {S : Type} {R T : S → S → Prop}
    (h : Included R T) {x : S} (ht : Terminal T x) : Terminal R x :=
  fun y hr => ht y (h x y hr)

theorem terminal_can_disappear (N : Nat) :
    Terminal (BoundedStep N) N ∧ ¬ Terminal InfiniteStep N :=
  ⟨bounded_terminal N,infinite_not_terminal N⟩

end Madhyamaka.Ch27V02
#print axioms Madhyamaka.Ch27V02.reach_zero_iff
#print axioms Madhyamaka.Ch27V02.reach_succ_iff
#print axioms Madhyamaka.Ch27V02.reach_append
#print axioms Madhyamaka.Ch27V02.reach_split
#print axioms Madhyamaka.Ch27V02.reach_monotone
#print axioms Madhyamaka.Ch27V02.possible_monotone
#print axioms Madhyamaka.Ch27V02.necessary_antitone
#print axioms Madhyamaka.Ch27V02.serial_reachable
#print axioms Madhyamaka.Ch27V02.necessary_implies_possible_of_reached
#print axioms Madhyamaka.Ch27V02.necessary_implies_possible_of_serial
#print axioms Madhyamaka.Ch27V02.no_possible_iff_necessary_not
#print axioms Madhyamaka.Ch27V02.opposite_possible_excludes_necessary
#print axioms Madhyamaka.Ch27V02.both_possible_not_contradiction
#print axioms Madhyamaka.Ch27V02.no_reach_both_necessary
#print axioms Madhyamaka.Ch27V02.both_necessary_no_reach
#print axioms Madhyamaka.Ch27V02.terminal_no_successor
#print axioms Madhyamaka.Ch27V02.no_successor_terminal
#print axioms Madhyamaka.Ch27V02.reach_invariant
#print axioms Madhyamaka.Ch27V02.invariant_necessary
#print axioms Madhyamaka.Ch27V02.necessary_then_possible
#print axioms Madhyamaka.Ch27V02.necessary_composition
#print axioms Madhyamaka.Ch27V02.possible_not_necessary_example
#print axioms Madhyamaka.Ch27V02.restrictive_necessary_not_possible
#print axioms Madhyamaka.Ch27V02.bounded_included_infinite
#print axioms Madhyamaka.Ch27V02.bounded_path
#print axioms Madhyamaka.Ch27V02.bounded_terminal
#print axioms Madhyamaka.Ch27V02.infinite_not_terminal
#print axioms Madhyamaka.Ch27V02.infinite_endpoint
#print axioms Madhyamaka.Ch27V02.bounded_endpoint
#print axioms Madhyamaka.Ch27V02.bounded_same_prefix
#print axioms Madhyamaka.Ch27V02.bounded_no_longer_path
#print axioms Madhyamaka.Ch27V02.infinite_serial
#print axioms Madhyamaka.Ch27V02.prefix_does_not_decide_nontermination
#print axioms Madhyamaka.Ch27V02.guarantee_implies_success_possible
#print axioms Madhyamaka.Ch27V02.failed_outcome_excludes_guarantee
#print axioms Madhyamaka.Ch27V02.guarantee_not_from_possible
#print axioms Madhyamaka.Ch27V02.choice_not_all_choices
#print axioms Madhyamaka.Ch27V02.disabled_not_guarantee
#print axioms Madhyamaka.Ch27V02.equal_default_different_intervention
#print axioms Madhyamaka.Ch27V02.transition_and_difference
#print axioms Madhyamaka.Ch27V02.countdown_path
#print axioms Madhyamaka.Ch27V02.countdown_arbitrarily_long
#print axioms Madhyamaka.Ch27V02.countdown_from_some_bound
#print axioms Madhyamaka.Ch27V02.trajectory_reaches
#print axioms Madhyamaka.Ch27V02.countdown_no_infinite_trajectory
#print axioms Madhyamaka.Ch27V02.arbitrarily_long_not_infinite
#print axioms Madhyamaka.Ch27V02.nonvacuous_not_monotone
#print axioms Madhyamaka.Ch27V02.nonvacuous_not_antitone
#print axioms Madhyamaka.Ch27V02.terminal_antitone
#print axioms Madhyamaka.Ch27V02.terminal_can_disappear
