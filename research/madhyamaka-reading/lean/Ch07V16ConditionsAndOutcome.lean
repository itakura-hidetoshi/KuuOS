/- Synthetic model for T1564 chapter 7, verse 16 (MMK 7.15).
   A visible snapshot is not the full generative context. -/
namespace Ch07V16

inductive Reading where
  | ready | notReady | unread

structure Trial where
  reading : Reading
  coupling : Bool

inductive Verdict where
  | readyReading | notReadyReading | noData

def outcome (t : Trial) : Bool :=
  match t.reading with
  | .ready => t.coupling
  | .notReady => false
  | .unread => t.coupling

def report (t : Trial) : Verdict :=
  match t.reading with
  | .ready => .readyReading
  | .notReady => .notReadyReading
  | .unread => .noData

-- This retrospective label is defined from an observed effect.
def retrospective (t : Trial) : Prop := outcome t = true

theorem retrospective_tracks_effect (t : Trial) :
    retrospective t ↔ outcome t = true := Iff.rfl

theorem equal_ready_readings_can_hide_different_outcomes :
    ∃ a b : Trial, a.reading = .ready ∧ a.reading = b.reading ∧
      outcome a = true ∧ outcome b = false :=
  ⟨⟨.ready, true⟩, ⟨.ready, false⟩, rfl, rfl, rfl, rfl⟩

theorem no_uniform_ready_rule :
    ¬ (∀ t : Trial, t.reading = .ready → outcome t = true) := by
  intro h
  cases h ⟨.ready, false⟩ rfl

theorem ready_with_coupling (t : Trial) (h : t.reading = .ready)
    (c : t.coupling = true) : outcome t = true := by
  unfold outcome
  rw [h]
  exact c

theorem not_ready_rules_out_effect_in_this_model (t : Trial)
    (h : t.reading = .notReady) : outcome t = false := by
  unfold outcome
  rw [h]

theorem missing_reading_does_not_rule_out_effect :
    ∃ t : Trial, report t = .noData ∧ outcome t = true :=
  ⟨⟨.unread, true⟩, rfl, rfl⟩

theorem missing_reading_does_not_entail_effect :
    ∃ t : Trial, report t = .noData ∧ outcome t = false :=
  ⟨⟨.unread, false⟩, rfl, rfl⟩

end Ch07V16

#print axioms Ch07V16.retrospective_tracks_effect
#print axioms Ch07V16.equal_ready_readings_can_hide_different_outcomes
#print axioms Ch07V16.no_uniform_ready_rule
#print axioms Ch07V16.ready_with_coupling
#print axioms Ch07V16.not_ready_rules_out_effect_in_this_model
#print axioms Ch07V16.missing_reading_does_not_rule_out_effect
#print axioms Ch07V16.missing_reading_does_not_entail_effect
