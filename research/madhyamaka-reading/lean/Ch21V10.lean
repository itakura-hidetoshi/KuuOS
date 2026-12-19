namespace Madhyamaka.Ch21V10

-- A kind tag and a history identifier have distinct roles.
structure Event where
  run : Nat
  atTime : Nat
  isEnd : Bool

def start : Event := ⟨0, 1, false⟩
def finish : Event := ⟨0, 3, true⟩

def Arises (h : Nat) : Prop := start.run = h
def Ceases (h : Nat) : Prop := finish.run = h

def Unpaired : Prop := ∃ h, (Arises h ∧ ¬ Ceases h) ∨ (Ceases h ∧ ¬ Arises h)

theorem mutual_without_identity :
    (∀ h, Arises h ↔ Ceases h) ∧ start ≠ finish := by
  refine ⟨(fun _ => Iff.rfl), ?_⟩
  intro e
  have hf : false = true := congrArg Event.isEnd e
  exact Bool.noConfusion hf

theorem distinct_without_independence : start ≠ finish ∧ ¬ Unpaired := by
  refine ⟨mutual_without_identity.2, ?_⟩
  intro ⟨h, hx⟩
  rcases hx with ⟨a, nc⟩ | ⟨c, na⟩
  · exact nc ((mutual_without_identity.1 h).mp a)
  · exact na ((mutual_without_identity.1 h).mpr c)

theorem same_run_separate_times : start.run = finish.run ∧ start.atTime ≠ finish.atTime :=
  ⟨rfl, (by change 1 ≠ 3; decide)⟩

def InWindow (limit : Nat) (e : Event) : Prop := e.atTime ≤ limit

theorem partial_window_not_missing_event :
    InWindow 1 start ∧ ¬ InWindow 1 finish ∧ Ceases 0 :=
  ⟨by change 1 ≤ 1; decide, by change ¬ 3 ≤ 1; decide, rfl⟩

def CanSupport (source target : Event) : Prop :=
  source.run = target.run ∧ source.atTime < target.atTime

theorem directional_even_when_paired : CanSupport start finish ∧ ¬ CanSupport finish start := by
  exact ⟨⟨rfl, by decide⟩, fun e => (by decide : ¬ 3 < 1) e.2⟩

def Complete (r : Nat) : Prop := r = 0
def Started (r : Nat) : Prop := r = 0 ∨ r = 1

theorem complete_scope_not_all_started :
    (∀ r, Complete r → Arises r ∧ Ceases r) ∧
    (∃ r, Started r ∧ ¬ Complete r) := by
  refine ⟨?_, ⟨1, Or.inr rfl, by change 1 ≠ 0; decide⟩⟩
  intro r hr
  exact ⟨hr.symm, hr.symm⟩

def IsEndReceiptFor (e : Event) (r : Nat) : Prop := e.run = r ∧ e.isEnd = true

theorem same_run_does_not_substitute_receipt :
    IsEndReceiptFor finish 0 ∧ ¬ IsEndReceiptFor start 0 :=
  ⟨⟨rfl, rfl⟩, (fun h => Bool.noConfusion h.2)⟩

theorem literal_eq_and_neq_denials_conflict {A : Type} (a b : A) :
    ¬ (¬ (a = b) ∧ ¬ (a ≠ b)) := fun h => h.2 h.1

#print axioms complete_scope_not_all_started
#print axioms same_run_does_not_substitute_receipt
#print axioms literal_eq_and_neq_denials_conflict
#print axioms mutual_without_identity
#print axioms distinct_without_independence
#print axioms same_run_separate_times
#print axioms partial_window_not_missing_event
#print axioms directional_even_when_paired

end Madhyamaka.Ch21V10
