/-!
# MMK 20.4: equal non-preexistence need not imply equal aptitude
Synthetic scope only; this is not a proof of the root verse.
-/
namespace Madhyamaka.Ch20V04

abbrev Material := Bool
abbrev Result := Bool

def milk : Material := true
def water : Material := false
def curd : Result := true
def other : Result := false

def prior (_ : Material) (_ : Result) : Bool := false

def aptitude (m : Material) (r : Result) (ready : Bool) : Bool :=
  m && r && ready

def Production (m : Material) (r : Result) (ready run seen : Bool) : Prop :=
  aptitude m r ready = true ∧ run = true ∧ seen = true

theorem equal_absence_different_aptitude :
    prior milk curd = false ∧ prior water curd = false ∧
    aptitude milk curd true ≠ aptitude water curd true :=
  ⟨rfl, rfl, fun e => Bool.noConfusion e⟩

theorem cannot_factor_through_presence :
    ¬ (∃ f : Bool → Bool, ∀ m, aptitude m curd true = f (prior m curd)) := by
  rintro ⟨f, h⟩
  exact equal_absence_different_aptitude.2.2 ((h milk).trans (h water).symm)

theorem equality_if_summary_suffices {A B C : Type} {key : A → B} {test : A → C}
    {a b : A} (bridge : ∃ f : B → C, ∀ x, test x = f (key x))
    (same : key a = key b) : test a = test b := by
  obtain ⟨f, h⟩ := bridge
  exact (h a).trans ((congrArg f same).trans (h b).symm)

theorem same_material_changing_conditions :
    aptitude milk curd true = true ∧ aptitude milk curd false = false := ⟨rfl, rfl⟩

theorem same_conditions_changing_target :
    aptitude milk curd true = true ∧ aptitude milk other true = false := ⟨rfl, rfl⟩

theorem aptitude_without_occurrence :
    aptitude milk curd true = true ∧ ¬ Production milk curd true false true :=
  ⟨rfl, fun h => Bool.noConfusion h.2.1⟩

theorem observation_without_route_success :
    ¬ Production water curd true true true := fun h => Bool.noConfusion h.1

theorem direct_assistance_requires_target {Prior Direct : Prop}
    (requiresTarget : Direct → Prior) (absent : ¬ Prior) : ¬ Direct :=
  fun d => absent (requiresTarget d)

theorem prior_absent_with_intermediate :
    ∃ Prior Changed Later : Prop, ¬ Prior ∧ Changed ∧ (Changed → Later) ∧ Later :=
  ⟨False, True, True, id, trivial, id, trivial⟩

#print axioms direct_assistance_requires_target
#print axioms prior_absent_with_intermediate
#print axioms equal_absence_different_aptitude
#print axioms cannot_factor_through_presence
#print axioms equality_if_summary_suffices
#print axioms same_material_changing_conditions
#print axioms same_conditions_changing_target
#print axioms aptitude_without_occurrence
#print axioms observation_without_route_success
end Madhyamaka.Ch20V04
