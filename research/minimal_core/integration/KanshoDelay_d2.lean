import KanshoK10
open KanshoK8 KanshoK9 KanshoK10
namespace K10Delay
set_option autoImplicit false

-- A receiver has k states. Even if a packet carries its full birth time,
-- the receiver gets no other clock. Delivery age is at most D.
def Reliable (D k : Nat) :=
  ∃ state : Nat → Nat, (∀ t, state t < k) ∧
    ∃ acceptAt : Nat → Nat → Prop, ∀ t i, i ≤ t → t ≤ i + D →
      (acceptAt (state t) i ↔ i = t)

theorem capacity (k n : Nat) (f : Nat → Nat)
    (small : ∀ i, i < n → f i < k)
    (sep : ∀ i j, i < j → j < n → f i ≠ f j) : n ≤ k := by
  induction k generalizing n f with
  | zero =>
    by_cases h : n = 0
    · exact Nat.le_of_eq h
    · have := small 0 (by omega)
      omega
  | succ k ih =>
    cases n with
    | zero => exact Nat.zero_le _
    | succ n =>
      let g := fun i => if f i = k then f n else f i
      have h : ∀ i, i < n → g i < k := by
        intro i hi
        have a := small i (by omega)
        have b := small n (by omega)
        have c := sep i n hi (by omega)
        unfold g
        split <;> omega
      have s : ∀ i j, i < j → j < n → g i ≠ g j := by
        intro i j ij jn
        have a := sep i n (by omega) (by omega)
        have b := sep j n jn (by omega)
        have c := sep i j ij (by omega)
        unfold g
        split <;> split <;> omega
      exact Nat.succ_le_succ (ih n g h s)

theorem window (i d m : Nat) (lt : d < m) :
    (i+d) % m = i % m ↔ d = 0 := by
  constructor
  · intro eq
    have h := Nat.mod_lt i (show 0 < m by omega)
    rw [Nat.add_mod, Nat.mod_eq_of_lt lt] at eq
    by_cases b : i % m + d < m
    · rw [Nat.mod_eq_of_lt b] at eq
      omega
    · have r : i % m + d - m < m := by omega
      rw [Nat.mod_eq_sub_mod (by omega : m ≤ i % m + d), Nat.mod_eq_of_lt r] at eq
      omega
  · rintro rfl
    rfl

theorem sharp (D k : Nat) : Reliable D k ↔ D < k := by
  constructor
  · rintro ⟨s,hs,a,h⟩
    apply capacity k (D+1) s (fun i _ => hs i)
    intro i j ij jD eq
    have now := (h i i (by omega) (by omega)).mpr rfl
    rw [eq] at now
    exact (Nat.ne_of_lt ij) ((h j i (by omega) (by omega)).mp now)
  · intro lt
    refine ⟨fun t => t % k,fun t => Nat.mod_lt t (by omega),
      fun s i => s = i % k,?_⟩
    intro t i le bound
    change t % k = i % k ↔ i = t
    obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le le
    rw [window i d k (by omega)]
    omega

theorem finiteLimit (k : Nat) : ¬ Reliable k k :=
  fun h => Nat.lt_irrefl k ((sharp k k).mp h)

theorem retire (i d D : Nat) (pos : 0 < d) (bd : d ≤ D) :
    (i+d) % (D+1) ≠ i % (D+1) ∧ (i+1,i) ∉ seat (i+d) := by
  exact ⟨fun eq => (Nat.ne_of_gt pos) ((window i d (D+1) (by omega)).mp eq),
    ((oneSeat i).2 (i+1,i) (List.mem_singleton.mpr rfl)).2.1 _ (by omega)⟩

section Local
variable {X : Type} (r : X) (E : Nat → X → X → Prop)
  (seen checked : Nat → X → Prop)
-- Arbitrary changes outside the reference reachable region are permitted.
theorem transfer (F G : X → X → Prop)
    (agree : ∀ x, Reached F r x → ∀ y, F x y ↔ G x y) :
    ∀ x, Reached F r x ↔ Reached G r x := by
  intro x
  constructor
  · intro h
    induction h with
    | here => exact .here
    | more p e ih => exact .more ih ((agree _ p _).mp e)
  · intro h
    induction h with
    | here => exact .here
    | more _ e ih => exact .more ih ((agree _ ih _).mpr e)

theorem localStop (N : Nat)
    (agree : ∀ k x, Reached (E N) r x → ∀ y, E N x y ↔ E (N+k) x y)
    (start : ∀ k, seen (N+k) r)
    (real : ∀ k x, seen (N+k) x → Reached (E (N+k)) r x)
    (inc : ∀ j k, j ≤ k → ∀ x, checked (N+j) x → checked (N+k) x)
    (fair : ∀ k x, seen (N+k) x → ∀ y, E (N+k) x y → ∃ m, seen (N+m) y)
    (reply : ∀ k x, seen (N+k) x → ∃ m, checked (N+m) x)
    (fin : ∃ xs : List X, ∀ x, x ∈ xs ↔ Reached (E N) r x) :
    ∃ k, ∀ j, k ≤ j → closedNow r seen checked (N+j) := by
  have sound : ∀ k x, seen (N+k) x → Reached (E N) r x :=
    fun k x h => (transfer r _ _ (agree k) x).mpr (real k x h)
  obtain ⟨xs,hxs⟩ := fin
  have each : ∀ x ∈ xs, ∃ k, checked (N+k) x := by
    intro x hx
    obtain ⟨k,h⟩ := discover r (E N) (fun k => seen (N+k)) (start 0)
      (fun j a ha b e => fair j a ha b ((agree j a (sound j a ha) b).mp e)) x ((hxs x).mp hx)
    exact reply k x h
  obtain ⟨k,h⟩ := uniform (fun j => checked (N+j)) xs inc each
  exact ⟨k,fun j le => ⟨start j,fun x hx => inc k j le x (h x ((hxs x).mpr (sound j x hx)))⟩⟩

theorem current (D t : Nat)
    (issued : ∀ x, checked t x → ∃ i, i ≤ t ∧ t ≤ i+D ∧ t % (D+1) = i % (D+1) ∧
      ∀ y, E i x y → seen t y)
    (real : ∀ x, seen t x → Reached (E t) r x)
    (doneNow : closedNow r seen checked t) :
    ∀ x, Reached (E t) r x ↔ seen t x := by
  apply validate r E seen checked t doneNow real
  intro x hx
  obtain ⟨i,le,bd,eq,h⟩ := issued x hx
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le le
  have z := (window i d (D+1) (by omega)).mp eq
  subst d
  exact h
end Local
section Physical
open Kuu.F112.Physical KanshoK3
-- A fresh response rules out an old generation, yet the physical route
-- can still have two incompatible directions at that very generation.
theorem freshConflict (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) (i d D : Nat) (bd : d ≤ D)
    (tag : (i+d) % (D+1) = i % (D+1))
    (pick : Nat → List Step → Bool) :
    i+d = i ∧ ∃ b : Bool, l ∈ k8Branches env p [b] ∧ pick (i+d) l ≠ b := by
  have z := (window i d (D+1) (by omega)).mp tag
  have bad := (routeConflict env p l h).1.2
  refine ⟨by omega,?_⟩
  by_contra no
  apply bad
  refine ⟨pick (i+d) l,?_⟩
  intro b live _
  by_contra ne
  exact no ⟨b,live,ne⟩
end Physical
end K10Delay
#print axioms K10Delay.capacity
#print axioms K10Delay.window
#print axioms K10Delay.sharp
#print axioms K10Delay.finiteLimit
#print axioms K10Delay.retire
#print axioms K10Delay.transfer
#print axioms K10Delay.localStop
#print axioms K10Delay.current
#print axioms K10Delay.freshConflict
