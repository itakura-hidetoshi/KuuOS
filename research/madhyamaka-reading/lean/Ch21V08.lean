namespace Madhyamaka.Ch21V08

structure History where
  Role : Type
  borne : Role → Prop
  arising : Role → Nat → Prop
  ceasing : Role → Nat → Prop

-- Only for completed histories, not objects still active.
def RolesNeedMarks (h : History) : Prop :=
  ∀ r, h.borne r → (∃ t, h.arising r t) ∧ (∃ t, h.ceasing r t)

def MarksNeedRoles (h : History) : Prop :=
  ∀ r t, (h.arising r t ∨ h.ceasing r t) → h.borne r

def Mutual (h : History) : Prop := RolesNeedMarks h ∧ MarksNeedRoles h

theorem role_iff_both_marks (h : History) (m : Mutual h) (r : h.Role) :
    h.borne r ↔ (∃ t, h.arising r t) ∧ (∃ t, h.ceasing r t) := by
  constructor
  · exact m.1 r
  · intro ⟨⟨t, ht⟩, _⟩
    exact m.2 r t (Or.inl ht)

def uninstantiated : History := ⟨Unit, fun _ => False, fun _ _ => False, fun _ _ => False⟩

theorem mutual_without_instance : Mutual uninstantiated ∧ ¬ (∃ r, uninstantiated.borne r) := by
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · intro _ h
    exact False.elim h
  · intro _ _ h
    exact h.elim (fun hf => hf) (fun hf => hf)
  · intro ⟨_, h⟩
    exact h

def staged : History := ⟨Unit, fun _ => True, fun _ t => t = 0, fun _ t => t = 1⟩

theorem mutual_with_separated_marks : Mutual staged ∧ (∃ r, staged.borne r) ∧
    ¬ (∃ r t, staged.arising r t ∧ staged.ceasing r t) := by
  refine ⟨⟨?_, ?_⟩, ⟨(), True.intro⟩, ?_⟩
  · intro _ _
    exact ⟨⟨0, rfl⟩, ⟨1, rfl⟩⟩
  · intro _ _ _
    exact True.intro
  · intro ⟨_, _, h₀, h₁⟩
    change _ = 0 at h₀
    change _ = 1 at h₁
    exact Nat.noConfusion (h₀.symm.trans h₁)

theorem witness_yields_marks (h : History) (m : RolesNeedMarks h) (r : h.Role)
    (w : h.borne r) : ∃ a c, h.arising r a ∧ h.ceasing r c := by
  obtain ⟨⟨a, ha⟩, ⟨c, hc⟩⟩ := m r w
  exact ⟨a, c, ha, hc⟩

def ongoing : History := ⟨Unit, fun _ => True, fun _ t => t = 0, fun _ _ => False⟩

theorem ongoing_needs_no_realized_end : MarksNeedRoles ongoing ∧
    ongoing.borne () ∧ ongoing.arising () 0 ∧ ¬ RolesNeedMarks ongoing := by
  refine ⟨(fun _ _ _ => True.intro), True.intro, rfl, ?_⟩
  intro h
  obtain ⟨_, hc⟩ := (h () True.intro).2
  exact hc

def splitMarks : History := ⟨Bool, fun _ => True,
  fun r t => r = false ∧ t = 0, fun r t => r = true ∧ t = 1⟩

theorem separate_roles_cannot_be_pooled :
    (∃ r t, splitMarks.arising r t) ∧ (∃ r t, splitMarks.ceasing r t) ∧
    ¬ (∃ r a c, splitMarks.arising r a ∧ splitMarks.ceasing r c) := by
  refine ⟨⟨false, 0, rfl, rfl⟩, ⟨true, 1, rfl, rfl⟩, ?_⟩
  intro ⟨_, _, _, ha, hc⟩
  have hf : false = true := ha.1.symm.trans hc.1
  exact Bool.noConfusion hf

structure RunClaims where
  planLinksRecord : Prop
  recordLinksPlan : Prop
  observedExecution : Prop

theorem circular_links_not_execution : ∃ w : RunClaims,
    w.planLinksRecord ∧ w.recordLinksPlan ∧ ¬ w.observedExecution :=
  ⟨⟨True, True, False⟩, True.intro, True.intro, id⟩

#print axioms ongoing_needs_no_realized_end
#print axioms separate_roles_cannot_be_pooled
#print axioms circular_links_not_execution
#print axioms role_iff_both_marks
#print axioms mutual_without_instance
#print axioms mutual_with_separated_marks
#print axioms witness_yields_marks

end Madhyamaka.Ch21V08
