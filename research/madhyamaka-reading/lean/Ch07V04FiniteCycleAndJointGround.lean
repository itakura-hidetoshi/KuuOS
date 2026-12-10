set_option autoImplicit false
set_option warningAsError true

/- Synthetic distinction between a finite cycle, semantic assignments,
   and rules that can actually produce grounded certificates. -/
namespace Madhyamaka.Ch07V04

inductive Role where
  | basic | arisingOfArising
  deriving DecidableEq

open Role

def other : Role → Role
  | basic => arisingOfArising
  | arisingOfArising => basic

theorem opposite_role (r : Role) : other r ≠ r := by
  cases r <;> decide

theorem returns_after_two (r : Role) : other (other r) = r := by
  cases r <;> rfl

def Compatible (p : Role → Prop) : Prop := ∀ r, p r ↔ p (other r)

theorem both_assignments_compatible :
    Compatible (fun _ => True) ∧ Compatible (fun _ => False) :=
  ⟨fun _ => Iff.rfl, fun _ => Iff.rfl⟩

theorem no_strict_time_assignment (time : Role → Nat) :
    ¬ (∀ r, time (other r) < time r) := by
  intro h
  exact (Nat.lt_asymm (h basic)) (h arisingOfArising)

-- The relation can be revisited, but there are no terminal rules.
inductive Circular : Role → Prop where
  | fromOther (r : Role) : Circular (other r) → Circular r

theorem no_finite_circular_derivation (r : Role) : ¬ Circular r := by
  intro h
  induction h with
  | fromOther _ _ ih => exact ih

-- A joint certificate is a separate premise, not supplied by the cycle.
inductive Grounded (joint : Prop) : Role → Prop where
  | byJoint (r : Role) : joint → Grounded joint r
  | fromOther (r : Role) : Grounded joint (other r) → Grounded joint r

theorem joint_suffices (joint : Prop) (h : joint) :
    Grounded joint basic ∧ Grounded joint arisingOfArising :=
  ⟨.byJoint basic h, .byJoint arisingOfArising h⟩

theorem grounded_requires_joint {joint : Prop} {r : Role}
    (h : Grounded joint r) : joint := by
  induction h with
  | byJoint _ hj => exact hj
  | fromOther _ _ ih => exact ih

theorem compat_does_not_supply_joint :
    Compatible (fun _ => True) ∧ ¬ Grounded False basic :=
  ⟨both_assignments_compatible.1, grounded_requires_joint⟩

-- The same simultaneous-presence record permits different assumptions
-- about directional generation, which are not inferred by the model.
def BothPresent (p : Role → Prop) : Prop := p basic ∧ p arisingOfArising

theorem presence_does_not_fix_generation :
    ∃ p : Role → Prop, BothPresent p ∧ Compatible p ∧
      (∃ g : Role → Role → Prop, g basic arisingOfArising) ∧
      (∃ g : Role → Role → Prop, ¬ g basic arisingOfArising) :=
  ⟨fun _ => True, ⟨True.intro, True.intro⟩, both_assignments_compatible.1,
    ⟨fun _ _ => True, True.intro⟩, ⟨fun _ _ => False, fun h => h⟩⟩

-- The commentary's seven named roles as declarations, not causes proved.
inductive NamedRole where
  | phenomenon | arising | abiding | ceasing
  | arisingOfArising | abidingOfAbiding | ceasingOfCeasing
  deriving DecidableEq

inductive DeclaredArrow : NamedRole → NamedRole → Prop where
  | fromBasic (dst : NamedRole) : dst ≠ .arising → DeclaredArrow .arising dst
  | fromArisingOfArising : DeclaredArrow .arisingOfArising .arising

theorem declared_basic_excludes_self :
    ¬ DeclaredArrow .arising .arising := by
  intro h
  cases h with
  | fromBasic _ hne => exact hne rfl

theorem declared_arising_of_arising_only_basic (dst : NamedRole) :
    DeclaredArrow .arisingOfArising dst ↔ dst = .arising := by
  constructor
  · intro h
    cases h
    rfl
  · intro h
    subst dst
    exact .fromArisingOfArising

theorem declared_range_asymmetric :
    DeclaredArrow .arising .phenomenon ∧
      ¬ DeclaredArrow .arisingOfArising .phenomenon := by
  constructor
  · exact .fromBasic _ (fun h => by cases h)
  · intro h
    cases h

theorem each_named_role_has_a_declared_source (dst : NamedRole) :
    ∃ src, DeclaredArrow src dst := by
  cases dst <;> first
    | exact ⟨.arisingOfArising, .fromArisingOfArising⟩
    | exact ⟨.arising, .fromBasic _ (fun h => by cases h)⟩

def NeedsJoint (joint : Prop) (p : Role → Prop) : Prop :=
  ∀ r, p r ↔ (joint ∧ p (other r))

theorem necessary_joint_keeps_false_model (joint : Prop) :
    NeedsJoint joint (fun _ => False) := by
  intro r
  exact ⟨fun h => False.elim h, fun h => h.2⟩

def DirectJoint (joint : Prop) (p : Role → Prop) : Prop :=
  ∀ r, p r ↔ (joint ∨ p (other r))

theorem direct_joint_forces_truth {joint : Prop} {p : Role → Prop}
    (h : joint) (hp : DirectJoint joint p) (r : Role) : p r :=
  (hp r).mpr (Or.inl h)

end Madhyamaka.Ch07V04

#print axioms Madhyamaka.Ch07V04.opposite_role
#print axioms Madhyamaka.Ch07V04.returns_after_two
#print axioms Madhyamaka.Ch07V04.both_assignments_compatible
#print axioms Madhyamaka.Ch07V04.no_strict_time_assignment
#print axioms Madhyamaka.Ch07V04.no_finite_circular_derivation
#print axioms Madhyamaka.Ch07V04.joint_suffices
#print axioms Madhyamaka.Ch07V04.grounded_requires_joint
#print axioms Madhyamaka.Ch07V04.compat_does_not_supply_joint
#print axioms Madhyamaka.Ch07V04.presence_does_not_fix_generation
#print axioms Madhyamaka.Ch07V04.declared_basic_excludes_self
#print axioms Madhyamaka.Ch07V04.declared_arising_of_arising_only_basic
#print axioms Madhyamaka.Ch07V04.declared_range_asymmetric
#print axioms Madhyamaka.Ch07V04.each_named_role_has_a_declared_source
#print axioms Madhyamaka.Ch07V04.necessary_joint_keeps_false_model
#print axioms Madhyamaka.Ch07V04.direct_joint_forces_truth
