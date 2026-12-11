/- Synthetic closed-snapshot model. Not a theorem about MMK or external effects. -/
namespace Ch07V32ScopedReferent

structure Trace where
  before : List Nat
  after : List Nat
  endEntries : List Nat

def HasRecordedEnd (t : Trace) (id : Nat) : Prop := id ∈ t.endEntries
def Coherent (t : Trace) : Prop :=
  ∀ id, HasRecordedEnd t id → id ∈ t.before

theorem no_coherent_end_without_prior_target (t : Trace) (id : Nat)
    (ok : Coherent t) (missing : id ∉ t.before) :
    ¬ HasRecordedEnd t id := fun h => missing (ok id h)

def ended : Trace := ⟨[1], [], [1]⟩
def neverPresent : Trace := ⟨[], [], []⟩
def unrecorded : Trace := ⟨[1], [], []⟩

theorem ended_coherent : Coherent ended := fun _ h => h

theorem same_final_snapshot_distinct_histories :
    ended.after = neverPresent.after ∧
    1 ∈ ended.before ∧ 1 ∉ neverPresent.before ∧
    HasRecordedEnd ended 1 ∧ ¬ HasRecordedEnd neverPresent 1 :=
  ⟨rfl, by decide, by decide, by unfold HasRecordedEnd ended; decide,
    by unfold HasRecordedEnd neverPresent; decide⟩

theorem even_matching_endpoints_do_not_fix_the_record :
    ended.before = unrecorded.before ∧ ended.after = unrecorded.after ∧
    HasRecordedEnd ended 1 ∧ ¬ HasRecordedEnd unrecorded 1 :=
  ⟨rfl, rfl, by unfold HasRecordedEnd ended; decide,
    by unfold HasRecordedEnd unrecorded; decide⟩

theorem lack_of_observation_is_not_observed_absence :
    (none : Option Bool) ≠ some false := by decide

#print axioms no_coherent_end_without_prior_target
#print axioms ended_coherent
#print axioms same_final_snapshot_distinct_histories
#print axioms even_matching_endpoints_do_not_fix_the_record
#print axioms lack_of_observation_is_not_observed_absence

end Ch07V32ScopedReferent
