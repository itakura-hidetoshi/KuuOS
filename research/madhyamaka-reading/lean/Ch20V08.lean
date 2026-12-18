/- Finite model for MMK 20.8, not a proof of the verse. -/
namespace Ch20V08

structure State where
  carrier : Nat
  futureMarked : Bool
  manifest : Bool

def before : State := ⟨7, true, false⟩
def update (s : State) (assembly : Bool) : State :=
  ⟨s.carrier, s.futureMarked && !assembly, s.manifest || (s.futureMarked && assembly)⟩

theorem same_carrier_distinct_manifestation :
    (update before true).carrier = before.carrier ∧
    before.futureMarked = true ∧ before.manifest = false ∧
    (update before true).manifest = true ∧ (update before false).manifest = false :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem later_assembly_not_producer {fruit assembly : Nat} {produces : Prop}
    (early : fruit < assembly) (requiresEarlier : produces → assembly < fruit) : ¬ produces :=
  fun h => Nat.lt_irrefl fruit (Nat.lt_trans early (requiresEarlier h))

theorem other_prior_candidate_can_remain :
    (0 : Nat) < 1 ∧ (1 : Nat) < 2 ∧ ¬ (2 : Nat) < 1 :=
  ⟨Nat.zero_lt_succ 0, Nat.lt_succ_self 1, fun h =>
    Nat.lt_irrefl 1 (Nat.lt_trans (Nat.lt_succ_self 1) h)⟩

theorem no_cause_only_under_coverage {support designated : Prop}
    (covered : support → designated) (excluded : ¬ designated) : ¬ support :=
  fun h => excluded (covered h)

end Ch20V08

#print axioms Ch20V08.same_carrier_distinct_manifestation
#print axioms Ch20V08.later_assembly_not_producer
#print axioms Ch20V08.other_prior_candidate_can_remain
#print axioms Ch20V08.no_cause_only_under_coverage
