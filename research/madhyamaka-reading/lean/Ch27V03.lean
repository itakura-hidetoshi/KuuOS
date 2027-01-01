import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V03
universe u v w
variable {S : Type u} {K : Type v} {A : Type w}

def FiberConstant (k : S → K) (p : S → A) : Prop :=
  ∀ x y, k x = k y → p x = p y

def Realized (k : S → K) := {z : K // ∃ x, k x = z}

def atKey (k : S → K) (x : S) : Realized k := ⟨k x, ⟨x, rfl⟩⟩

def Descends (k : S → K) (p : S → A) : Prop :=
  ∃ f : Realized k → A, ∀ x, f (atKey k x) = p x

theorem observation_difference {p : S → A} {x y : S}
    (h : p x ≠ p y) : x ≠ y :=
  fun e => h (congrArg p e)

theorem time_difference {t : S → Nat} {x y : S}
    (h : t x ≠ t y) : x ≠ y :=
  fun e => h (congrArg t e)

theorem same_state_same_key {k : S → K} {x y : S}
    (h : x = y) : k x = k y := congrArg k h

theorem same_state_same_observation {p : S → A} {x y : S}
    (h : x = y) : p x = p y := congrArg p h

theorem factors_constant {k : S → K} {p : S → A}
    (f : K → A) (h : ∀ x, f (k x) = p x) : FiberConstant k p := by
  intro x y e
  rw [← h x, ← h y, e]

theorem realized_surjective (k : S → K) (z : Realized k) :
    ∃ x, atKey k x = z := by
  obtain ⟨x, hx⟩ := z.property
  exact ⟨x, Subtype.ext hx⟩

theorem descent_constant {k : S → K} {p : S → A}
    (h : Descends k p) : FiberConstant k p := by
  obtain ⟨f, hf⟩ := h
  intro x y e
  rw [← hf x, ← hf y, show atKey k x = atKey k y from Subtype.ext e]

theorem constant_descent {k : S → K} {p : S → A}
    (h : FiberConstant k p) : Descends k p := by
  classical
  let f : Realized k → A := fun z => p (Classical.choose z.property)
  refine ⟨f, ?_⟩
  intro x
  exact h _ x (Classical.choose_spec (atKey k x).property)

theorem descent_iff_constant (k : S → K) (p : S → A) :
    Descends k p ↔ FiberConstant k p :=
  ⟨descent_constant, constant_descent⟩

theorem descent_unique {k : S → K} {p : S → A}
    {f g : Realized k → A}
    (hf : ∀ x, f (atKey k x) = p x)
    (hg : ∀ x, g (atKey k x) = p x) : f = g := by
  funext z
  obtain ⟨x, rfl⟩ := realized_surjective k z
  rw [hf, hg]

theorem collision_no_descent {k : S → K} {p : S → A} {x y : S}
    (hk : k x = k y) (hp : p x ≠ p y) : ¬ Descends k p :=
  fun h => hp (descent_constant h x y hk)

theorem refine_constant {k : S → K} {p : S → A} {t : S → Nat}
    (h : FiberConstant k p) :
    FiberConstant (fun x => (k x, t x)) p := by
  intro x y e
  exact h x y (congrArg Prod.fst e)

theorem timed_factors {k : S → K} {t : S → Nat} {p : S → A}
    (f : K × Nat → A) (h : ∀ x, f (k x,t x) = p x) :
    FiberConstant (fun x => (k x,t x)) p :=
  factors_constant f h

theorem same_key_and_time {k : S → K} {t : S → Nat} {p : S → A}
    (h : FiberConstant (fun x => (k x,t x)) p)
    {x y : S} (hk : k x = k y) (ht : t x = t y) : p x = p y :=
  h x y (by change (k x,t x) = (k y,t y); rw [hk, ht])

def Advancing (t : S → Nat) (R : S → S → Prop) : Prop :=
  ∀ x y, R x y → t x < t y

theorem advance_not_self {t : S → Nat} {R : S → S → Prop}
    (h : Advancing t R) (x : S) : ¬ R x x :=
  fun e => (Nat.lt_irrefl _) (h x x e)

theorem advance_not_equal {t : S → Nat} {R : S → S → Prop}
    (h : Advancing t R) {x y : S} (e : R x y) : x ≠ y := by
  intro q
  subst y
  exact advance_not_self h x e

theorem advance_not_reverse {t : S → Nat} {R : S → S → Prop}
    (h : Advancing t R) {x y : S} (e : R x y) : ¬ R y x :=
  fun f => (Nat.lt_asymm (h x y e)) (h y x f)

theorem advance_comp {t : S → Nat} {R Q : S → S → Prop}
    (h : Advancing t R) (g : Advancing t Q) :
    Advancing t (fun x z => ∃ y, R x y ∧ Q y z) := by
  intro x z ⟨y, e, f⟩
  exact Nat.lt_trans (h _ _ e) (g _ _ f)

def RootedPath (R : S → S → Prop) (x : S) : Nat → S → Prop
  | 0, y => x = y
  | n+1, y => ∃ z, RootedPath R x n z ∧ R z y

theorem path_time {t : S → Nat} {R : S → S → Prop}
    (h : Advancing t R) {x y : S} {n : Nat}
    (p : RootedPath R x n y) : t x + n ≤ t y := by
  induction n generalizing y with
  | zero => change x = y at p; subst y; simp
  | succ n ih =>
    obtain ⟨z, q, r⟩ := p
    have a := ih q
    have b := h z y r
    omega

theorem positive_path_not_equal {t : S → Nat} {R : S → S → Prop}
    (h : Advancing t R) {x y : S} {n : Nat} (hn : 0 < n)
    (p : RootedPath R x n y) : x ≠ y := by
  have a := path_time h p
  intro e
  subst y
  omega

theorem key_persists_on_path {k : S → K} {R : S → S → Prop}
    (h : ∀ x y, R x y → k x = k y) {x y : S} {n : Nat}
    (p : RootedPath R x n y) : k x = k y := by
  induction n generalizing y with
  | zero => exact congrArg k p
  | succ n ih =>
    obtain ⟨z, q, r⟩ := p
    exact (ih q).trans (h z y r)

theorem continuity_with_change {k : S → K} {t : S → Nat}
    {R : S → S → Prop} (h : Advancing t R)
    (g : ∀ x y, R x y → k x = k y)
    {x y : S} {n : Nat} (hn : 0 < n) (p : RootedPath R x n y) :
    k x = k y ∧ x ≠ y :=
  ⟨key_persists_on_path g p, positive_path_not_equal h hn p⟩

def HasWitness (W : S → S → Prop) (x y : S) : Prop := W x y

theorem missing_witness_not_equality {W : S → S → Prop} {x y : S}
    (h : ∀ a b, W a b → a ≠ b) (e : x = y) : ¬ HasWitness W x y := by
  intro w
  exact h x y w e

theorem complete_witness_implies_equal {W : S → S → Prop} {x y : S}
    (h : x ≠ y → W x y) (n : ¬ W x y) : x = y :=
  Classical.byContradiction (fun ne => n (h ne))

def key (_ : Bool) : Unit := ()
def time (x : Bool) : Nat := if x then 1 else 0
def role (x : Bool) : Bool := x
def history (x y : Bool) : Prop := x = false ∧ y = true
def severed (_ _ : Bool) : Prop := False

theorem example_same_key : key false = key true := rfl
theorem example_different_role : role false ≠ role true := by decide
theorem example_distinct_states : (false : Bool) ≠ true := by decide
theorem example_continuity : history false true := ⟨rfl,rfl⟩
theorem example_no_continuity : ¬ severed false true := id
theorem example_no_reverse : ¬ history true false := by
  intro h; cases h.1
theorem example_advancing : Advancing time history := by
  intro x y ⟨hx,hy⟩
  subst x; subst y
  decide
theorem example_severed_advancing : Advancing time severed := by
  intro _ _ h; exact False.elim h
theorem example_key_persistent : ∀ x y, history x y → key x = key y :=
  fun _ _ _ => rfl
theorem example_untimed_no_descent : ¬ Descends key role :=
  collision_no_descent example_same_key example_different_role
theorem example_timed_descent : Descends (fun x => (key x,time x)) role := by
  apply constant_descent
  intro x y e
  cases x <;> cases y <;> simp [key,time,role] at e ⊢
theorem example_missing_witness : ¬ HasWitness severed false true := id
theorem missing_witness_counterexample :
    ¬ HasWitness severed false true ∧ (false : Bool) ≠ true :=
  ⟨example_missing_witness,example_distinct_states⟩
theorem observation_same_history_varies :
    key false = key true ∧ history false true ∧ ¬ severed false true :=
  ⟨rfl,example_continuity,example_no_continuity⟩
theorem identity_does_not_require_history :
    (false : Bool) = false ∧ ¬ history false false := by
  exact ⟨rfl, fun h => Bool.noConfusion h.2⟩


theorem joint_injective_recovers_state {k : S → K} {t : S → Nat}
    {p : S → A} (h : ∀ x y, (k x,t x,p x) = (k y,t y,p y) → x = y)
    {x y : S} (hk : k x = k y) (ht : t x = t y) (hp : p x = p y) :
    x = y := h x y (by rw [hk,ht,hp])

theorem timed_collision_counterexample :
    ¬ Descends (fun x : Bool => (key x, (0 : Nat))) role := by
  exact collision_no_descent (x := false) (y := true) rfl example_different_role

def adjacent (x y : Nat) : Prop := y = x + 1

theorem adjacent_advancing : Advancing id adjacent := by
  intro x y h
  change y = x + 1 at h
  change x < y
  omega

theorem advancing_not_transitive :
    ∃ R : Nat → Nat → Prop, Advancing id R ∧
      R 0 1 ∧ R 1 2 ∧ ¬ R 0 2 :=
  ⟨adjacent, adjacent_advancing, rfl, rfl, by change ¬ (2 = 0 + 1); decide⟩

theorem no_uniform_history_reconstruction :
    ¬ ∃ f : (Bool → Unit) → (Bool → Nat) → (Bool → Bool) → Bool → Bool → Prop,
      (∀ x y, f key time role x y ↔ history x y) ∧
      (∀ x y, f key time role x y ↔ severed x y) := by
  intro ⟨f,h,g⟩
  exact example_no_continuity ((g false true).mp ((h false true).mpr example_continuity))

end Madhyamaka.Ch27V03

#print axioms Madhyamaka.Ch27V03.observation_difference
#print axioms Madhyamaka.Ch27V03.time_difference
#print axioms Madhyamaka.Ch27V03.same_state_same_key
#print axioms Madhyamaka.Ch27V03.same_state_same_observation
#print axioms Madhyamaka.Ch27V03.factors_constant
#print axioms Madhyamaka.Ch27V03.realized_surjective
#print axioms Madhyamaka.Ch27V03.descent_constant
#print axioms Madhyamaka.Ch27V03.constant_descent
#print axioms Madhyamaka.Ch27V03.descent_iff_constant
#print axioms Madhyamaka.Ch27V03.descent_unique
#print axioms Madhyamaka.Ch27V03.collision_no_descent
#print axioms Madhyamaka.Ch27V03.refine_constant
#print axioms Madhyamaka.Ch27V03.timed_factors
#print axioms Madhyamaka.Ch27V03.same_key_and_time
#print axioms Madhyamaka.Ch27V03.advance_not_self
#print axioms Madhyamaka.Ch27V03.advance_not_equal
#print axioms Madhyamaka.Ch27V03.advance_not_reverse
#print axioms Madhyamaka.Ch27V03.advance_comp
#print axioms Madhyamaka.Ch27V03.path_time
#print axioms Madhyamaka.Ch27V03.positive_path_not_equal
#print axioms Madhyamaka.Ch27V03.key_persists_on_path
#print axioms Madhyamaka.Ch27V03.continuity_with_change
#print axioms Madhyamaka.Ch27V03.missing_witness_not_equality
#print axioms Madhyamaka.Ch27V03.complete_witness_implies_equal
#print axioms Madhyamaka.Ch27V03.example_same_key
#print axioms Madhyamaka.Ch27V03.example_different_role
#print axioms Madhyamaka.Ch27V03.example_distinct_states
#print axioms Madhyamaka.Ch27V03.example_continuity
#print axioms Madhyamaka.Ch27V03.example_no_continuity
#print axioms Madhyamaka.Ch27V03.example_no_reverse
#print axioms Madhyamaka.Ch27V03.example_advancing
#print axioms Madhyamaka.Ch27V03.example_severed_advancing
#print axioms Madhyamaka.Ch27V03.example_key_persistent
#print axioms Madhyamaka.Ch27V03.example_untimed_no_descent
#print axioms Madhyamaka.Ch27V03.example_timed_descent
#print axioms Madhyamaka.Ch27V03.example_missing_witness
#print axioms Madhyamaka.Ch27V03.missing_witness_counterexample
#print axioms Madhyamaka.Ch27V03.observation_same_history_varies
#print axioms Madhyamaka.Ch27V03.identity_does_not_require_history

#print axioms Madhyamaka.Ch27V03.joint_injective_recovers_state
#print axioms Madhyamaka.Ch27V03.timed_collision_counterexample
#print axioms Madhyamaka.Ch27V03.adjacent_advancing
#print axioms Madhyamaka.Ch27V03.advancing_not_transitive
#print axioms Madhyamaka.Ch27V03.no_uniform_history_reconstruction
