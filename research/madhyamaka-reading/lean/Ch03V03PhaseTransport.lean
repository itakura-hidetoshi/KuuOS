/- MMK 3.3: synthetic transport of a phase-local exclusion. -/
set_option autoImplicit false
set_option warningAsError true

namespace Madhyamaka.Ch03V03

inductive Phase where | prior | current | finished

def Excludes {X : Type} (p : X → Phase) (C : X → Prop) (q : Phase) : Prop :=
  ∀ x, p x = q → ¬ C x

-- Only positive target witnesses at q need a source witness at q.
theorem excludes_of_witness_reflection {X Y : Type}
    {p : X → Phase} {r : Y → Phase} {C : X → Prop} {D : Y → Prop}
    {q : Phase} (hs : Excludes p C q)
    (lift : ∀ y, r y = q → D y → ∃ x, p x = q ∧ C x) :
    Excludes r D q := by
  intro y hy hd
  obtain ⟨x, hx, hc⟩ := lift y hy hd
  exact hs x hx hc

def phase (x : Phase) : Phase := x
def present (x : Phase) : Prop := x = .current

theorem same_phase_labels_do_not_transfer :
    (∀ x : Phase, phase x = phase x) ∧
    Excludes phase (fun _ => False) .current ∧
    ¬ Excludes phase present .current := by
  refine ⟨fun _ => rfl, ?_, ?_⟩
  · intro _ _ h
    exact h
  · intro noPresent
    exact noPresent .current rfl rfl

theorem claim_elsewhere_is_not_local_coverage :
    (∃ x : Phase, x = .finished) ∧
    ¬ (∃ x : Phase, phase x = .current ∧ x = .finished) := by
  refine ⟨⟨.finished, rfl⟩, ?_⟩
  rintro ⟨x, hc, hf⟩
  subst x
  cases hc

theorem scope_preserves_ordinary_occurrence :
    present .current ∧ Excludes phase (fun _ => False) .current := by
  refine ⟨rfl, ?_⟩
  intro _ _ h
  exact h

-- If the current label is obtained from the occurrence itself, feeding that
-- label back as evidence adds nothing; it is already available from h.
theorem endogenous_current {X : Type} {p : X → Phase} {C : X → Prop}
    (label : ∀ x, C x → p x = .current) (h : ∃ x, C x) :
    ∃ x, p x = .current ∧ C x := by
  obtain ⟨x, hc⟩ := h
  exact ⟨x, label x hc, hc⟩

#print axioms excludes_of_witness_reflection
#print axioms same_phase_labels_do_not_transfer
#print axioms claim_elsewhere_is_not_local_coverage
#print axioms scope_preserves_ordinary_occurrence
#print axioms endogenous_current
#eval "EOF Ch03V03"

end Madhyamaka.Ch03V03
