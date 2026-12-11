import Mathlib

/-! A synthetic model of scoped judgements, not a proof of MMK 7.30. -/
namespace Madhyamaka.Ch07V31

abbrev World := Nat → Nat → Nat → Bool

def Present (w : World) (subject criterion time : Nat) : Prop :=
  w subject criterion time = true

def Absent (w : World) (subject criterion time : Nat) : Prop :=
  w subject criterion time = false

def EndBetween (w : World) (subject criterion t u : Nat) : Prop :=
  t < u ∧ Present w subject criterion t ∧ Absent w subject criterion u

theorem same_scope_excludes {w : World} {x c t : Nat}
    (p : Present w x c t) (n : Absent w x c t) : False :=
  Bool.noConfusion (p.symm.trans n)

theorem simultaneous_account_blocked {w : World} {x c t : Nat}
    {HypotheticalEnd : Prop} (p : Present w x c t)
    (requiresAbsent : HypotheticalEnd → Absent w x c t) : ¬ HypotheticalEnd :=
  fun h => same_scope_excludes p (requiresAbsent h)

def demo : World := fun _ criterion time => decide (criterion = 0 ∧ time = 0)

theorem earlier_presence_and_later_end :
    EndBetween demo 0 0 0 1 := ⟨Nat.zero_lt_succ 0, rfl, rfl⟩

theorem distinct_criteria_can_disagree_at_same_time :
    Present demo 0 0 0 ∧ Absent demo 0 1 0 := ⟨rfl, rfl⟩

def report (available : Bool) (w : World) (x c t : Nat) : Option Bool :=
  if available then some (w x c t) else none

theorem missing_report_is_not_reported_absence :
    report false demo 0 0 0 = none ∧
    report true demo 0 0 0 = some true ∧ (none : Option Bool) ≠ some false :=
  ⟨rfl, rfl, by decide⟩

#print axioms same_scope_excludes
#print axioms simultaneous_account_blocked
#print axioms earlier_presence_and_later_end
#print axioms distinct_criteria_can_disagree_at_same_time
#print axioms missing_report_is_not_reported_absence

end Madhyamaka.Ch07V31
