namespace Ch13V9Remedy

structure State where
  priorGrip : Bool
  remedyGrip : Bool

def ClearsPrior (s : State) : Prop := s.priorGrip = false

def ReleasesRemedy (s : State) : Prop := s.remedyGrip = false

def UseRemedy (retain : Bool) (_ : State) : State := ⟨false, retain⟩

theorem clears_with_or_without_retention (s : State) (retain : Bool) :
    ClearsPrior (UseRemedy retain s) := rfl

theorem clearing_does_not_force_release :
    ∃ s : State, ClearsPrior s ∧ ¬ ReleasesRemedy s :=
  ⟨UseRemedy true ⟨true, false⟩, rfl, (fun h => nomatch h)⟩

theorem same_prior_result_distinct_remedy (s : State) :
    (UseRemedy true s).priorGrip = (UseRemedy false s).priorGrip ∧
      ¬ ReleasesRemedy (UseRemedy true s) ∧ ReleasesRemedy (UseRemedy false s) :=
  ⟨rfl, (fun h => nomatch h), rfl⟩

theorem release_if_retention_off (s : State) (r : Bool) (h : r = false) :
    ReleasesRemedy (UseRemedy r s) := h

structure ArchivedState where
  live : State
  auditId : Nat

def ReleaseArchived (s : ArchivedState) : ArchivedState :=
  ⟨⟨s.live.priorGrip, false⟩, s.auditId⟩

theorem release_preserves_trace_and_prior (s : ArchivedState) :
    (ReleaseArchived s).auditId = s.auditId ∧
      (ReleaseArchived s).live.priorGrip = s.live.priorGrip ∧
      ReleasesRemedy (ReleaseArchived s).live :=
  ⟨rfl, rfl, rfl⟩

#print axioms release_preserves_trace_and_prior
#print axioms clears_with_or_without_retention
#print axioms clearing_does_not_force_release
#print axioms same_prior_result_distinct_remedy
#print axioms release_if_retention_off

end Ch13V9Remedy
