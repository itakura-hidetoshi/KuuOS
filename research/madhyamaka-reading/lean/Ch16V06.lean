/- MMK 16.6: finite distinction of states, transitions and observations. -/
namespace Madhyamaka.Ch16V06

def NewBinding (pre post : Bool) : Prop := pre = false ∧ post = true

def Continuing (pre post : Bool) : Prop := pre = true ∧ post = true

def Reads (o : Option Bool) (s : Bool) : Prop :=
  match o with
  | none => True
  | some x => x = s

theorem no_same_time_binding (s : Bool) : ¬ NewBinding s s :=
  fun h => Bool.noConfusion (h.1.symm.trans h.2)

theorem distinct_times_allow_binding : NewBinding false true := ⟨rfl, rfl⟩

theorem same_endpoint_allows_two_histories :
    NewBinding false true ∧ Continuing true true ∧ ¬ NewBinding true true :=
  ⟨distinct_times_allow_binding, ⟨rfl, rfl⟩, no_same_time_binding true⟩

theorem missing_does_not_resolve_state : Reads none true ∧ Reads none false :=
  ⟨True.intro, True.intro⟩

theorem observed_absence_excludes_presence : ¬ Reads (some false) true :=
  fun h => Bool.noConfusion h

def Ends (pre _mid post : Bool) : Bool × Bool := (pre, post)

theorem different_constraints_can_differ :
    Continuing true true ∧ NewBinding false true :=
  ⟨⟨rfl, rfl⟩, distinct_times_allow_binding⟩

theorem matching_ends_do_not_show_continuity :
    Ends true true true = Ends true false true ∧
      Continuing true true ∧ NewBinding false true :=
  ⟨rfl, ⟨rfl, rfl⟩, distinct_times_allow_binding⟩

def Attributed (pre post : Bool) (causeEvidence : Prop) : Prop :=
  NewBinding pre post ∧ causeEvidence

theorem transition_without_cause_evidence :
    NewBinding false true ∧ ¬ Attributed false true False :=
  ⟨distinct_times_allow_binding, fun h => h.2⟩

#print axioms different_constraints_can_differ
#print axioms matching_ends_do_not_show_continuity
#print axioms transition_without_cause_evidence
#print axioms no_same_time_binding
#print axioms distinct_times_allow_binding
#print axioms same_endpoint_allows_two_histories
#print axioms missing_does_not_resolve_state
#print axioms observed_absence_excludes_presence

end Madhyamaka.Ch16V06
