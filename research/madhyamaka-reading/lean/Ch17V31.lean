/- Synthetic model for MMK 17.31, not a formalization of the verse. -/
namespace MMK1731

structure Trace where
  intoMiddle : Option Nat
  fromMiddle : Option Nat
  direct : Bool

def Via (t : Trace) : Prop :=
  ∃ m, t.intoMiddle = some m ∧ t.fromMiddle = some m

def Reach (t : Trace) : Prop := Via t ∨ t.direct = true

def cutSecondLeg (t : Trace) : Trace := { t with fromMiddle := none }

def viaOnly : Trace := ⟨some 1, some 1, false⟩
def directOnly : Trace := ⟨some 1, none, true⟩
def dual : Trace := ⟨some 1, some 1, true⟩
def split : Trace := ⟨some 1, some 2, true⟩

theorem two_roles_one_witness : Via viaOnly := ⟨1, rfl, rfl⟩

theorem cut_removes_via (t : Trace) : ¬ Via (cutSecondLeg t) := by
  intro ⟨m, _, h⟩
  change none = some m at h
  cases h

theorem cut_reach_iff_direct (t : Trace) : Reach (cutSecondLeg t) ↔ t.direct = true := by
  constructor
  · intro h
    cases h with
    | inl hv => exact False.elim (cut_removes_via t hv)
    | inr hd => exact hd
  · intro h
    exact Or.inr h

theorem same_reach_different_paths : Reach viaOnly ∧ Reach directOnly ∧ ¬ Via directOnly := by
  refine ⟨Or.inl two_roles_one_witness, Or.inr rfl, ?_⟩
  exact cut_removes_via dual

theorem middle_needed_in_via_only : ¬ Reach (cutSecondLeg viaOnly) := by
  intro h
  have hd := (cut_reach_iff_direct viaOnly).mp h
  change false = true at hd
  cases hd

theorem middle_not_necessary_in_dual : Via dual ∧ Reach (cutSecondLeg dual) :=
  ⟨⟨1, rfl, rfl⟩, (cut_reach_iff_direct dual).mpr rfl⟩

theorem unmatched_middle_does_not_glue : Reach split ∧ ¬ Via split := by
  refine ⟨Or.inr rfl, ?_⟩
  intro ⟨m, h₁, h₂⟩
  change some 1 = some m at h₁
  change some 2 = some m at h₂
  have h : some (1 : Nat) = some 2 := h₁.trans h₂.symm
  have bad : true = false := congrArg (fun o : Option Nat =>
    match o with | some 1 => true | _ => false) h
  cases bad

-- Keep the past record fixed while varying a modeled present condition.
def enabledAt (conditioned support : Bool) : Bool := !conditioned || support

def ActiveVia (t : Trace) (conditioned support : Bool) : Prop :=
  Via t ∧ enabledAt conditioned support = true

theorem same_history_and_actual_role :
    ActiveVia viaOnly true true ∧ ActiveVia viaOnly false true :=
  ⟨⟨two_roles_one_witness, rfl⟩, ⟨two_roles_one_witness, rfl⟩⟩

theorem different_current_dependence :
    ¬ ActiveVia viaOnly true false ∧ ActiveVia viaOnly false false := by
  refine ⟨?_, ⟨two_roles_one_witness, rfl⟩⟩
  intro ⟨_, h⟩
  change false = true at h
  cases h

-- These fields are records, not consequences of graph reachability.
structure Account where
  graph : Trace
  seenMiddle : Option Nat
  seenLast : Bool
  attributedVia : Bool

def mediatedAccount : Account := ⟨viaOnly, some 1, true, true⟩
def directAccount : Account := ⟨directOnly, some 1, true, false⟩
def unattributedDual : Account := ⟨dual, some 1, true, false⟩

theorem same_observation_different_attribution :
    mediatedAccount.seenMiddle = directAccount.seenMiddle ∧
    mediatedAccount.seenLast = directAccount.seenLast ∧
    mediatedAccount.attributedVia ≠ directAccount.attributedVia := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  change true = false at h
  cases h

theorem via_without_attribution_record :
    Via unattributedDual.graph ∧ unattributedDual.attributedVia = false :=
  ⟨⟨1, rfl, rfl⟩, rfl⟩

#print axioms two_roles_one_witness
#print axioms cut_removes_via
#print axioms cut_reach_iff_direct
#print axioms same_reach_different_paths
#print axioms middle_needed_in_via_only
#print axioms middle_not_necessary_in_dual
#print axioms unmatched_middle_does_not_glue
#print axioms same_history_and_actual_role
#print axioms different_current_dependence
#print axioms same_observation_different_attribution
#print axioms via_without_attribution_record
end MMK1731
