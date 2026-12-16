/- MMK 16.7: synthetic evidence model, not a proof of the verse. -/
namespace Ch16V07

structure Observation where
  prior : Bool
  supported : Bool
  matched : Bool
  applied : Option Bool

def CertifiedBound (o : Observation) : Prop :=
  o.supported = true ∧ o.matched = true ∧ o.applied = some true

theorem prior_not_sufficient : ∃ o : Observation, o.prior = true ∧ ¬ CertifiedBound o := by
  exact ⟨⟨true, false, true, some true⟩, rfl, fun h => Bool.noConfusion h.1⟩

theorem no_prior_not_impossible : ∃ o : Observation, o.prior = false ∧ CertifiedBound o := by
  exact ⟨⟨false, true, true, some true⟩, rfl, rfl, rfl, rfl⟩

theorem certification_requires_support_and_match (o : Observation) (h : CertifiedBound o) :
    o.supported = true ∧ o.matched = true := ⟨h.1, h.2.1⟩

theorem refuted_use_blocks_certification (o : Observation) (h : o.applied = some false) : ¬ CertifiedBound o := by
  intro b
  have e : some false = some true := h.symm.trans b.2.2
  exact Bool.noConfusion (Option.some.inj e)

theorem missing_use_blocks_certification (o : Observation) (h : o.applied = none) :
    ¬ CertifiedBound o := by
  intro b
  have e : (none : Option Bool) = some true := h.symm.trans b.2.2
  cases e

theorem missing_is_not_refutation (o : Observation) (h : o.applied = none) :
    o.applied ≠ some false := by
  intro hn
  have e : (none : Option Bool) = some false := h.symm.trans hn
  cases e

#print axioms missing_use_blocks_certification
#print axioms missing_is_not_refutation
#print axioms prior_not_sufficient
#print axioms no_prior_not_impossible
#print axioms certification_requires_support_and_match
#print axioms refuted_use_blocks_certification
end Ch16V07
