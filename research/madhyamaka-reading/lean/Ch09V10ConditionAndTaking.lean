/- MMK 9.10: synthetic relations, not a proof about elements or self. -/
namespace Madhyamaka.Ch09V10

inductive Stage where | basis | faculty | experience

inductive Direct : Stage → Stage → Prop where
  | prepare : Direct .basis .faculty
  | manifest : Direct .faculty .experience

inductive Path : Stage → Stage → Prop where
  | step {a b} : Direct a b → Path a b
  | join {a b c} : Path a b → Path b c → Path a c

theorem causal_path_is_not_a_direct_edge :
    Path .basis .experience ∧ ¬ Direct .basis .experience := by
  refine ⟨Path.join (Path.step Direct.prepare) (Path.step Direct.manifest), ?_⟩
  intro h
  cases h

structure Account where
  hasPriorPerson : Bool
  personInBasis : Bool
  takesBasis : Bool
  standsWithoutBasis : Bool

def conditions (_ : Account) : List Stage := [.basis, .faculty, .experience]
def ordinary : Account := ⟨true, false, false, false⟩
def rival : Account := ⟨true, true, true, true⟩
def noAddedPerson : Account := ⟨false, false, false, false⟩

theorem early_conditions_do_not_settle_subject_hypotheses :
    conditions ordinary = conditions rival ∧
    conditions ordinary = conditions noAddedPerson ∧
    ordinary.hasPriorPerson = true ∧ ordinary.personInBasis = false ∧
    ordinary.takesBasis = false ∧ ordinary.standsWithoutBasis = false ∧
    rival.personInBasis = true ∧ rival.takesBasis = true ∧
    rival.standsWithoutBasis = true ∧ noAddedPerson.hasPriorPerson = false := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

abbrev IndependentOfBasis (existsWithBasis : Bool → Prop) : Prop :=
  existsWithBasis false
abbrev RequiresBasis (existsWithBasis : Bool → Prop) : Prop :=
  ∀ on, existsWithBasis on → on = true

theorem same_basis_cannot_be_both_required_and_optional
    {existsWithBasis : Bool → Prop}
    (depend : RequiresBasis existsWithBasis) (indep : IndependentOfBasis existsWithBasis) :
    False :=
  Bool.noConfusion (depend false indep)

theorem contradiction_needs_a_dependence_bridge {existsWithBasis : Bool → Prop}
    (takes : Prop) (haveTake : takes)
    (bridge : takes → RequiresBasis existsWithBasis)
    (indep : IndependentOfBasis existsWithBasis) : False :=
  same_basis_cannot_be_both_required_and_optional (bridge haveTake) indep

def alternativeSupport (basis other : Bool) : Prop := basis = true ∨ other = true

theorem removing_one_basis_does_not_remove_alternative_support :
    ¬ alternativeSupport false false ∧ alternativeSupport false true := by
  refine ⟨?_, Or.inr rfl⟩
  intro h
  rcases h with h | h <;> exact Bool.noConfusion h

-- A synthetic individual may predate a particular taking relation.
def personPresent (_ : Nat) : Prop := True
def takesAt (t : Nat) : Prop := t = 2
def takingRoleAt (t : Nat) : Prop := personPresent t ∧ takesAt t

theorem earlier_person_need_not_be_earlier_taker :
    personPresent 0 ∧ (0 : Nat) < 2 ∧ takingRoleAt 2 ∧ ¬ takingRoleAt 0 :=
  ⟨True.intro, by decide, ⟨True.intro, rfl⟩,
    fun h => (by decide : (0 : Nat) ≠ 2) h.2⟩

theorem ordinary_taking_does_not_imply_person_requires_that_basis :
    takesAt 2 ∧ IndependentOfBasis (fun _ => personPresent 0) ∧
    ¬ RequiresBasis (fun _ => personPresent 0) :=
  ⟨rfl, True.intro, fun h => Bool.noConfusion (h false True.intro)⟩

theorem ancestor_in_a_path_can_coexist_with_an_alternative :
    Path .basis .experience ∧ alternativeSupport true false ∧
    alternativeSupport false true :=
  ⟨causal_path_is_not_a_direct_edge.1, Or.inl rfl, Or.inr rfl⟩

def observedAssertion (report : Option Bool) : Prop := report = some true
def observedDenial (report : Option Bool) : Prop := report = some false

theorem unassigned_subject_report_is_neither_assertion_nor_denial :
    ¬ observedAssertion none ∧ ¬ observedDenial none :=
  ⟨by change (none : Option Bool) ≠ some true; decide,
    by change (none : Option Bool) ≠ some false; decide⟩

end Madhyamaka.Ch09V10

#print axioms Madhyamaka.Ch09V10.causal_path_is_not_a_direct_edge
#print axioms Madhyamaka.Ch09V10.early_conditions_do_not_settle_subject_hypotheses
#print axioms Madhyamaka.Ch09V10.same_basis_cannot_be_both_required_and_optional
#print axioms Madhyamaka.Ch09V10.contradiction_needs_a_dependence_bridge
#print axioms Madhyamaka.Ch09V10.removing_one_basis_does_not_remove_alternative_support
#print axioms Madhyamaka.Ch09V10.earlier_person_need_not_be_earlier_taker
#print axioms Madhyamaka.Ch09V10.ordinary_taking_does_not_imply_person_requires_that_basis
#print axioms Madhyamaka.Ch09V10.ancestor_in_a_path_can_coexist_with_an_alternative
#print axioms Madhyamaka.Ch09V10.unassigned_subject_report_is_neither_assertion_nor_denial
