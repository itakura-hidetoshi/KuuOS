namespace Madhyamaka.Ch21V09

structure Trace where
  carrier : Bool → Prop
  state : Bool → Bool

def Rise (x : Trace) (i j : Bool) : Prop :=
  x.carrier i ∧ x.carrier j ∧ x.state i = false ∧ x.state j = true

def Fall (x : Trace) (i j : Bool) : Prop :=
  x.carrier i ∧ x.carrier j ∧ x.state i = true ∧ x.state j = false

def FixedAcross (x : Trace) : Prop := ∀ i j, x.state i = x.state j

theorem without_carrier (x : Trace) (i j : Bool) (h : ¬ x.carrier i) :
    ¬ Rise x i j ∧ ¬ Fall x i j :=
  ⟨(fun r => h r.1), (fun f => h f.1)⟩

theorem fixed_rules_out_change (x : Trace) (h : FixedAcross x) (i j : Bool) :
    ¬ Rise x i j ∧ ¬ Fall x i j := by
  constructor
  · intro r
    exact Bool.noConfusion (r.2.2.1.symm.trans ((h i j).trans r.2.2.2))
  · intro f
    exact Bool.noConfusion (f.2.2.1.symm.trans ((h i j).trans f.2.2.2))

def conditional : Trace := ⟨fun _ => True, id⟩

theorem conditional_rise_without_invariance :
    Rise conditional false true ∧ ¬ FixedAcross conditional := by
  refine ⟨⟨True.intro, True.intro, rfl, rfl⟩, ?_⟩
  intro h
  exact Bool.noConfusion (h false true)

def phantom : Trace := ⟨fun _ => False, id⟩

theorem displayed_change_without_attributed_change :
    phantom.state false ≠ phantom.state true ∧ ¬ Rise phantom false true :=
  ⟨(fun h => Bool.noConfusion h), (without_carrier phantom false true id).1⟩

def byContext (context _time : Bool) : Bool := context

theorem fixed_locally_not_across_contexts :
    (∀ c t u, byContext c t = byContext c u) ∧
    byContext false false ≠ byContext true false :=
  ⟨(fun _ _ _ => rfl), (fun h => Bool.noConfusion h)⟩

-- A support link and an observation are separate predicates.
theorem attributed_needs_support {S : Type} {e : Prop} {link : S → Prop}
    (bridge : e → ∃ s, link s) (absent : ¬ ∃ s, link s) : ¬ e :=
  fun he => absent (bridge he)

def localLink (context support : Bool) : Prop := context = support

theorem local_support_without_common_support :
    (∀ c, ∃ s, localLink c s) ∧ ¬ (∃ s, ∀ c, localLink c s) := by
  refine ⟨(fun c => ⟨c, rfl⟩), ?_⟩
  intro ⟨_, h⟩
  have hn : false = true := (h false).trans (h true).symm
  exact Bool.noConfusion hn

theorem missed_observation_with_local_support :
    ∃ observed : Bool → Prop, (¬ ∃ s, observed s) ∧ ∃ s, localLink true s :=
  ⟨(fun _ => False), (fun ⟨_, h⟩ => h), true, rfl⟩

#print axioms attributed_needs_support
#print axioms local_support_without_common_support
#print axioms missed_observation_with_local_support
#print axioms without_carrier
#print axioms fixed_rules_out_change
#print axioms conditional_rise_without_invariance
#print axioms displayed_change_without_attributed_change
#print axioms fixed_locally_not_across_contexts

end Madhyamaka.Ch21V09
