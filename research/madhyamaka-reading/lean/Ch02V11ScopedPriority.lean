/- T1564 4b16–21: synthetic scope and priority model, not a proof of the verse. -/
namespace Madhyamaka.Ch02V11

structure Trace where
  present : Nat → Prop
  acts : Nat → Nat → Prop
  actor_present : ∀ e t, acts e t → present t

def ActiveAt (w : Trace) (e t : Nat) : Prop := w.acts e t

def HasActedBy (w : Trace) (e t : Nat) : Prop := ∃ s, s ≤ t ∧ w.acts e s

theorem before_first_act_no_same_role (w : Trace) (e t : Nat)
    (firstAfter : ∀ s, w.acts e s → t < s) : ¬ HasActedBy w e t := by
  intro ⟨s, hs, ha⟩
  exact (Nat.not_lt_of_ge hs) (firstAfter s ha)

theorem act_establishes_role_now (w : Trace) (e t : Nat) (h : w.acts e t) :
    HasActedBy w e t := ⟨t, Nat.le_refl t, h⟩

def exampleTrace : Trace where
  present := fun _ => True
  acts := fun e t => (e = 0 ∧ t = 0) ∨ (e = 1 ∧ t = 1)
  actor_present := fun _ _ _ => True.intro

theorem earlier_person_and_other_role_not_same_role :
    exampleTrace.present 0 ∧ HasActedBy exampleTrace 0 0 ∧
    ¬ HasActedBy exampleTrace 1 0 ∧ HasActedBy exampleTrace 1 1 := by
  refine ⟨True.intro, ⟨0, Nat.le_refl 0, Or.inl ⟨rfl, rfl⟩⟩, ?_,
    ⟨1, Nat.le_refl 1, Or.inr ⟨rfl, rfl⟩⟩⟩
  apply before_first_act_no_same_role
  intro s hs
  change (1 = 0 ∧ s = 0) ∨ (1 = 1 ∧ s = 1) at hs
  rcases hs with ⟨he, _⟩ | ⟨_, rfl⟩
  · cases he
  · exact Nat.zero_lt_succ 0

structure Report where
  event : Nat
  recordedAt : Nat

def ReportHasActedBy (w : Trace) (r : Report) : Prop := HasActedBy w r.event r.recordedAt

theorem earlier_report_can_share_event :
    ∃ a b : Report, a.recordedAt < b.recordedAt ∧ a.event = b.event ∧
      ReportHasActedBy exampleTrace a ∧ ReportHasActedBy exampleTrace b := by
  refine ⟨⟨0, 0⟩, ⟨0, 1⟩, Nat.zero_lt_succ 0, rfl, ?_, ?_⟩
  · exact ⟨0, Nat.le_refl 0, Or.inl ⟨rfl, rfl⟩⟩
  · exact ⟨0, Nat.zero_le 1, Or.inl ⟨rfl, rfl⟩⟩

theorem history_does_not_entail_current_activity :
    HasActedBy exampleTrace 0 1 ∧ ¬ ActiveAt exampleTrace 0 1 := by
  refine ⟨⟨0, Nat.zero_le 1, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro h
  change (0 = 0 ∧ 1 = 0) ∨ (0 = 1 ∧ 1 = 1) at h
  rcases h with ⟨_, ht⟩ | ⟨he, _⟩
  · cases ht
  · cases he

#print axioms history_does_not_entail_current_activity
#print axioms before_first_act_no_same_role
#print axioms act_establishes_role_now
#print axioms earlier_person_and_other_role_not_same_role
#print axioms earlier_report_can_share_event

end Madhyamaka.Ch02V11
