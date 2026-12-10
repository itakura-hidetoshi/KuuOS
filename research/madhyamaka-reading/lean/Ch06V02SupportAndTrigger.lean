/- Synthetic MMK 6.2 reading model; no claim about real causal laws. -/
namespace Ch06V02

structure State where
  person : Bool
  support : Bool
  trigger : Bool
  episode : Bool

def Scoped (s : State) : Prop := s.episode = true → s.support = true

def Ascribed (s : State) : Prop := s.person = true ∧ s.episode = true

theorem ascription_needs_support (s : State) (h : Scoped s)
    (a : Ascribed s) : s.support = true := h a.2

theorem no_ascription_without_support (s : State) (h : Scoped s)
    (n : s.support = false) : ¬ Ascribed s := by
  intro a
  have e := n.symm.trans (ascription_needs_support s h a)
  cases e

def detached : State := ⟨true, false, true, false⟩
def prior : State := ⟨true, true, false, false⟩
def later : State := ⟨true, true, true, true⟩

theorem trigger_without_support :
    detached.trigger = true ∧ detached.support = false := ⟨rfl, rfl⟩

theorem trigger_without_ascription :
    detached.trigger = true ∧ Scoped detached ∧ ¬ Ascribed detached := by
  refine ⟨rfl, ?_, ?_⟩
  · intro h
    cases h
  · intro a
    have h := a.2
    cases h

theorem support_not_sufficient :
    prior.support = true ∧ prior.episode = false := ⟨rfl, rfl⟩

theorem person_before_role :
    prior.person = later.person ∧ ¬ Ascribed prior ∧ Ascribed later := by
  refine ⟨rfl, ?_, ⟨rfl, rfl⟩⟩
  intro a
  have h := a.2
  cases h

theorem circular_precondition_requires_episode (s : State)
    (requiresRole : s.trigger = true → Ascribed s)
    (triggered : s.trigger = true) : s.episode = true :=
  (requiresRole triggered).2

end Ch06V02

#print axioms Ch06V02.ascription_needs_support
#print axioms Ch06V02.no_ascription_without_support
#print axioms Ch06V02.trigger_without_support
#print axioms Ch06V02.trigger_without_ascription
#print axioms Ch06V02.support_not_sufficient
#print axioms Ch06V02.person_before_role
#print axioms Ch06V02.circular_precondition_requires_episode

namespace Ch06V02

-- A weaker rule scopes attribution only, not occurrence itself.
def AttributionScoped (s : State) : Prop := Ascribed s → s.support = true

def unassignedEpisode : State := ⟨false, false, true, true⟩

theorem attribution_only_permits_unsupported_occurrence :
    AttributionScoped unassignedEpisode ∧ unassignedEpisode.episode = true ∧
      unassignedEpisode.support = false := by
  refine ⟨?_, rfl, rfl⟩
  intro a
  have h := a.1
  cases h

theorem occurrence_impossible_under_explicit_support_rule (s : State)
    (h : Scoped s) (absent : s.support = false) : s.episode = false := by
  cases he : s.episode with
  | false => rfl
  | true =>
    have bad := absent.symm.trans (h he)
    cases bad

end Ch06V02

#print axioms Ch06V02.attribution_only_permits_unsupported_occurrence
#print axioms Ch06V02.occurrence_impossible_under_explicit_support_rule
