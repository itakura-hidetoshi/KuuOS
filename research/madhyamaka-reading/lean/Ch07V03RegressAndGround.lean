set_option autoImplicit false
set_option warningAsError true

/- Synthetic model for MMK 7.3. No claims about Nāgārjuna's intended
   semantics, ontology, or what should count as a mark in the text. -/
namespace Madhyamaka.Ch07V03

-- An obligation at n refers to the obligation at n+1. Acc uses
-- the dependency first, then the node whose explanation is sought.
def Depends (m n : Nat) : Prop := m = n + 1

theorem all_nodes_have_a_dependency (n : Nat) :
    ∃ m, Depends m n := ⟨n + 1, rfl⟩

theorem dependency_irreflexive (n : Nat) : ¬ Depends n n := by
  intro h
  exact Nat.succ_ne_self n h.symm

theorem no_accessible_start (n : Nat) (h : Acc Depends n) : False := by
  induction h with
  | intro k _ ih => exact ih (k + 1) rfl

theorem dependency_not_well_founded : ¬ WellFounded Depends := by
  intro h
  exact no_accessible_start 0 (h.apply 0)

-- Upward construction begins at a seed; this is not the dependency
-- rule above. These finite derivations coexist with the same graph.
inductive FromSeed : Nat → Prop where
  | seed : FromSeed 0
  | step (n : Nat) : FromSeed n → FromSeed (n + 1)

theorem finite_from_seed (n : Nat) : FromSeed n := by
  induction n with
  | zero => exact .seed
  | succ n ih => exact .step n ih

inductive OnlyLater : Nat → Prop where
  | later (n : Nat) : OnlyLater (n + 1) → OnlyLater n

theorem no_later_only_derivation (n : Nat) : ¬ OnlyLater n := by
  intro h
  induction h with
  | later k _ ih => exact ih

def Bounded : Nat → Nat → Prop
  | 0, _ => False
  | k + 1, n => Bounded k (n + 1)

theorem no_finite_budget (fuel n : Nat) : ¬ Bounded fuel n := by
  induction fuel generalizing n with
  | zero => exact fun h => h
  | succ k ih => exact ih (n + 1)

-- Same direction as OnlyLater, but one explicit, local ground.
inductive WithGround (ground : Nat) : Nat → Prop where
  | stop : WithGround ground ground
  | later (n : Nat) : WithGround ground (n + 1) → WithGround ground n

theorem ground_can_discharge_predecessor (n : Nat) :
    WithGround (n + 1) n := .later n .stop

-- Classification itself may be independent of a predicate saying that
-- the criterion is conditioned. Their implication is a further axiom.
def Marks (criterionHolds : Bool) : Prop := criterionHolds = true
def Conditioned (criterionIsConditioned : Bool) : Prop :=
  criterionIsConditioned = true

theorem marks_without_conditionedness : Marks true ∧ ¬ Conditioned false := by
  exact ⟨rfl, Bool.noConfusion⟩

-- The local equation alone does not select an inductive reading.
def SatisfiesLocalEquation (p : Nat → Prop) : Prop :=
  ∀ n, p n ↔ p (n + 1)

theorem both_constant_assignments_satisfy_local_equation :
    SatisfiesLocalEquation (fun _ => False) ∧
      SatisfiesLocalEquation (fun _ => True) := by
  exact ⟨fun _ => Iff.rfl, fun _ => Iff.rfl⟩

-- Distinctness from the immediately previous mark does not force
-- infinitely many distinct marks. A two-state cycle already suffices.
theorem two_cycle_changes_then_returns (b : Bool) :
    (!b) ≠ b ∧ (!(!b)) = b := by
  cases b <;> decide

-- A non-vacuous adequacy check for the grammar with a designated ground.
def GroundedWithin (ground : Nat) : Nat → Nat → Prop
  | 0, n => n = ground
  | k + 1, n => n = ground ∨ GroundedWithin ground k (n + 1)

theorem with_ground_has_budget {ground n : Nat} (h : WithGround ground n) :
    ∃ fuel, GroundedWithin ground fuel n := by
  induction h with
  | stop => exact ⟨0, rfl⟩
  | later k _ ih =>
      obtain ⟨fuel, hf⟩ := ih
      exact ⟨fuel + 1, Or.inr hf⟩

theorem grounded_budget_is_sound (ground fuel n : Nat)
    (h : GroundedWithin ground fuel n) : WithGround ground n := by
  induction fuel generalizing n with
  | zero =>
      change n = ground at h
      subst n
      exact .stop
  | succ k ih =>
      change n = ground ∨ GroundedWithin ground k (n + 1) at h
      rcases h with h | h
      · subst n
        exact .stop
      · exact .later n (ih (n + 1) h)

end Madhyamaka.Ch07V03

#print axioms Madhyamaka.Ch07V03.all_nodes_have_a_dependency
#print axioms Madhyamaka.Ch07V03.dependency_irreflexive
#print axioms Madhyamaka.Ch07V03.no_accessible_start
#print axioms Madhyamaka.Ch07V03.dependency_not_well_founded
#print axioms Madhyamaka.Ch07V03.finite_from_seed
#print axioms Madhyamaka.Ch07V03.no_later_only_derivation
#print axioms Madhyamaka.Ch07V03.no_finite_budget
#print axioms Madhyamaka.Ch07V03.ground_can_discharge_predecessor
#print axioms Madhyamaka.Ch07V03.marks_without_conditionedness
#print axioms Madhyamaka.Ch07V03.both_constant_assignments_satisfy_local_equation
#print axioms Madhyamaka.Ch07V03.two_cycle_changes_then_returns
#print axioms Madhyamaka.Ch07V03.with_ground_has_budget
#print axioms Madhyamaka.Ch07V03.grounded_budget_is_sound
