namespace KuuOS.Madhyamaka.Ch01V14

inductive Scope where
  | unknown
  | absent
  | available

def supports (inScope fits : Bool) : Bool := inScope && fits

def rejects (inScope fits : Bool) : Bool := inScope && !fits

def unrestrictedNegative (inScope fits : Bool) : Bool := !(supports inScope fits)

theorem neitherRoleOutside (fits : Bool) :
    supports false fits = false ∧ rejects false fits = false := ⟨rfl, rfl⟩

theorem complementStillTrueOutside (fits : Bool) : unrestrictedNegative false fits = true := rfl

theorem partitionInside (fits : Bool) :
    (supports true fits || rejects true fits) = true ∧
    (supports true fits && rejects true fits) = false := by
  cases fits <;> exact ⟨rfl, rfl⟩

inductive Verdict where
  | hold
  | outside
  | positive
  | negative

def classify (scope : Scope) (fits : Bool) : Verdict :=
  match scope with
  | .unknown => .hold
  | .absent => .outside
  | .available => if fits then .positive else .negative

theorem missingScopeIsNotOutside (fits : Bool) :
    classify .unknown fits ≠ classify .absent fits := by
  intro h
  exact Verdict.noConfusion h

theorem outsideIsNotNegative (fits : Bool) :
    classify .absent fits ≠ classify .available false := by
  intro h
  exact Verdict.noConfusion h

/-- Observational outcome is separate from the criterion's domain. -/
structure Case where
  scope : Scope
  fits : Bool
  occurred : Bool

def observedFailure : Case := ⟨.available, true, false⟩

def noApplicableQuestion : Case := ⟨.absent, true, false⟩

def verdict (c : Case) : Verdict := classify c.scope c.fits

theorem noOccurrenceDoesNotDetermineRole :
    observedFailure.occurred = false ∧
    noApplicableQuestion.occurred = false ∧
    verdict observedFailure = .positive ∧ verdict noApplicableQuestion = .outside :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem noOutcomeOnlyClassifier : ¬ ∃ f : Bool → Verdict, ∀ c, f c.occurred = verdict c := by
  intro ⟨f, h⟩
  have active := h observedFailure
  have outside := h noApplicableQuestion
  change f false = .positive at active
  change f false = .outside at outside
  exact Verdict.noConfusion (active.symm.trans outside)

theorem scopedNegativeIsRestrictedComplement (inScope fits : Bool) :
    rejects inScope fits = (inScope && unrestrictedNegative inScope fits) := by
  cases inScope <;> cases fits <;> rfl

/-- A separate logical bridge; the coverage premise is not inferred from the text. -/
theorem denyOccurrenceIfCovered {Y P N : Prop}
    (coverage : Y → P ∨ N) (notP : ¬ P) (notN : ¬ N) : ¬ Y := by
  intro hy
  cases coverage hy with
  | inl hp => exact notP hp
  | inr hn => exact notN hn

theorem doubleDenialAloneInsufficient :
    ¬ (∀ (Y P N : Prop), ¬ P → ¬ N → ¬ Y) := by
  intro exhausts
  exact exhausts True False False (fun h => h) (fun h => h) True.intro

#print axioms denyOccurrenceIfCovered
#print axioms doubleDenialAloneInsufficient
#print axioms noOccurrenceDoesNotDetermineRole
#print axioms noOutcomeOnlyClassifier
#print axioms scopedNegativeIsRestrictedComplement
#print axioms neitherRoleOutside
#print axioms complementStillTrueOutside
#print axioms partitionInside
#print axioms missingScopeIsNotOutside
#print axioms outsideIsNotNegative

end KuuOS.Madhyamaka.Ch01V14
