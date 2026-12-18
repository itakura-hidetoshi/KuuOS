/- Finite evidence model for MMK 20.6; not a proof of the verse. -/
namespace Ch20V06

structure Trace where
  actorNow : Bool
  direct : Bool
  derived : Bool
  other : Bool
  fruit : Bool
  seenDirect : Option Bool

def fromOriginal (t : Trace) := t.direct || t.derived
def modeledSupport (t : Trace) := fromOriginal t || t.other

def mediated : Trace := ⟨false, false, true, false, true, some false⟩
def independent : Trace := ⟨false, false, false, true, true, some false⟩
def unobserved : Trace := ⟨false, true, false, false, true, none⟩

theorem cessation_and_no_direct_with_mediation :
    mediated.actorNow = false ∧ mediated.direct = false ∧
    fromOriginal mediated = true ∧ mediated.fruit = true := ⟨rfl, rfl, rfl, rfl⟩

theorem support_without_original_attribution :
    modeledSupport independent = true ∧ fromOriginal independent = false := ⟨rfl, rfl⟩

theorem no_record_with_real_direct :
    unobserved.seenDirect = none ∧ unobserved.direct = true := ⟨rfl, rfl⟩

theorem no_support_under_coverage (t : Trace) (support : Prop)
    (covered : support → modeledSupport t = true)
    (excluded : modeledSupport t = false) : ¬ support := by
  intro present
  have h := (covered present).symm.trans excluded
  cases h

theorem observed_fruit_conflicts_with_covered_exclusion (t : Trace) (support : Prop)
    (covered : support → modeledSupport t = true)
    (excluded : modeledSupport t = false)
    (required : t.fruit = true → support) (fruit : t.fruit = true) : False :=
  no_support_under_coverage t support covered excluded (required fruit)

end Ch20V06

#print axioms Ch20V06.cessation_and_no_direct_with_mediation
#print axioms Ch20V06.support_without_original_attribution
#print axioms Ch20V06.no_record_with_real_direct
#print axioms Ch20V06.no_support_under_coverage
#print axioms Ch20V06.observed_fruit_conflicts_with_covered_exclusion
