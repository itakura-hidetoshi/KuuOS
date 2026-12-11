import Mathlib

/-! Synthetic traces, not a proof of MMK 7.28. -/
namespace Madhyamaka.Ch07V29

structure Sample where
  subject : Nat
  tick : Nat
  hasPhase : Bool

/-- Equality of subject keys is a model input, not real-world identity. -/
def PhaseExit (pre post : Sample) : Prop :=
  pre.subject = post.subject ∧ pre.tick < post.tick ∧
    pre.hasPhase = true ∧ post.hasPhase = false

theorem same_tick_no_exit {pre post : Sample} (h : pre.tick = post.tick) :
    ¬ PhaseExit pre post := by
  intro e
  exact Nat.lt_irrefl pre.tick (h.symm ▸ e.2.1)

theorem different_keys_no_exit {pre post : Sample}
    (h : pre.subject ≠ post.subject) : ¬ PhaseExit pre post :=
  fun e => h e.1

theorem no_source_phase_no_exit {pre post : Sample} (h : pre.hasPhase = false) :
    ¬ PhaseExit pre post := fun e => Bool.noConfusion (e.2.2.1.symm.trans h)

def after : Sample := ⟨3, 1, false⟩

theorem same_after_different_histories :
    PhaseExit ⟨3, 0, true⟩ after ∧ ¬ PhaseExit ⟨3, 0, false⟩ after :=
  ⟨⟨rfl, Nat.zero_lt_succ 0, rfl, rfl⟩, no_source_phase_no_exit rfl⟩

theorem later_other_subject_with_same_value_is_not_a_history :
    (⟨4, 0, true⟩ : Sample).tick < after.tick ∧
    (⟨4, 0, true⟩ : Sample).hasPhase = true ∧ after.hasPhase = false ∧
    ¬ PhaseExit ⟨4, 0, true⟩ after :=
  ⟨Nat.zero_lt_succ 0, rfl, rfl, different_keys_no_exit (by decide)⟩

theorem different_ticks_can_keep_the_phase :
    (⟨3, 0, true⟩ : Sample).tick < (⟨3, 1, true⟩ : Sample).tick ∧
    (⟨3, 0, true⟩ : Sample).hasPhase = (⟨3, 1, true⟩ : Sample).hasPhase :=
  ⟨Nat.zero_lt_succ 0, rfl⟩

#print axioms same_tick_no_exit
#print axioms different_keys_no_exit
#print axioms no_source_phase_no_exit
#print axioms same_after_different_histories
#print axioms later_other_subject_with_same_value_is_not_a_history
#print axioms different_ticks_can_keep_the_phase

end Madhyamaka.Ch07V29
