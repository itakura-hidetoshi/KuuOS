/- Synthetic model for MMK 17.18 reading. No doctrine is axiomatized. -/
namespace Madhyamaka.Ch17V18

inductive Scope where
  | rebirth (realm event : Nat)
  | present (life deed : Nat)

inductive Phase where
  | ready
  | settled

structure Record where
  scope : Scope
  phase : Phase

inductive OneUse : Record → Record → Prop where
  | mature (s : Scope) : OneUse ⟨s, .ready⟩ ⟨s, .settled⟩

inductive Alternative : Record → Record → Prop where
  | mature (s : Scope) : Alternative ⟨s, .ready⟩ ⟨s, .settled⟩
  | repeat (s : Scope) : Alternative ⟨s, .settled⟩ ⟨s, .settled⟩

def display (r : Option Record) : Bool := r.isSome

theorem scopes_disjoint (realm event life deed : Nat) :
    Scope.rebirth realm event ≠ Scope.present life deed := by
  intro h
  cases h

theorem transition_keeps_scope {a b : Record} (h : OneUse a b) :
    a.scope = b.scope := by
  cases h
  rfl

theorem display_survives (s : Scope) :
    display (some ⟨s, .ready⟩) = display (some ⟨s, .settled⟩) := rfl

theorem settled_no_step (s : Scope) (b : Record) :
    ¬ OneUse ⟨s, .settled⟩ b := by
  intro h
  cases h

theorem no_second_step {a b c : Record} (h : OneUse a b) :
    ¬ OneUse b c := by
  cases h with
  | mature s => exact settled_no_step s c

theorem same_display_different_eligibility (s : Scope) :
    ∃ a b : Record, display (some a) = display (some b) ∧
      (∃ c, OneUse a c) ∧ ¬ (∃ c, OneUse b c) := by
  refine ⟨⟨s, .ready⟩, ⟨s, .settled⟩, rfl, ⟨⟨s, .settled⟩, OneUse.mature s⟩, ?_⟩
  intro h
  obtain ⟨c, hc⟩ := h
  exact settled_no_step s c hc

theorem alternative_allows_repeat (s : Scope) :
    display (some ⟨s, .settled⟩) = true ∧
      Alternative ⟨s, .settled⟩ ⟨s, .settled⟩ :=
  ⟨rfl, Alternative.repeat s⟩

structure Ticket where
  id : Nat
  origin : Nat
  scope : Scope
  effect : Nat

structure Ledger where
  present : Nat → Bool
  settled : Nat → Bool
  observed : Nat → Option Bool
  enabled : Nat → Bool

def Eligible (l : Ledger) (t : Ticket) : Prop :=
  l.present t.id = true ∧ l.settled t.effect = false ∧ l.enabled t.effect = true

def spend (l : Ledger) (effect : Nat) : Ledger :=
  { l with settled := fun i => if i = effect then true else l.settled i }

theorem missing_condition_blocks (l : Ledger) (t : Ticket)
    (h : l.enabled t.effect = false) : ¬ Eligible l t := by
  intro he
  have hc := he.2.2
  rw [h] at hc
  cases hc

theorem spend_blocks_same_effect (l : Ledger) (a b : Ticket)
    (h : b.effect = a.effect) : ¬ Eligible (spend l a.effect) b := by
  intro he
  have hs := he.2.1
  simp [spend, h] at hs

theorem missing_report_compatible_with_settled (t : Ticket) :
    ∃ l : Ledger, l.observed t.effect = none ∧ l.settled t.effect = true :=
  ⟨⟨fun _ => true, fun _ => true, fun _ => none, fun _ => true⟩, rfl, rfl⟩

theorem id_local_tracking_allows_duplicate :
    ∃ a b : Ticket, a.id ≠ b.id ∧ a.effect = b.effect ∧
      (spend ⟨fun _ => true, fun _ => false, fun _ => none, fun _ => true⟩ a.id).settled b.id = false := by
  refine ⟨⟨0, 0, .present 0 0, 7⟩, ⟨1, 0, .present 0 0, 7⟩, ?_, rfl, rfl⟩
  intro h
  cases h

#print axioms missing_condition_blocks
#print axioms spend_blocks_same_effect
#print axioms missing_report_compatible_with_settled
#print axioms id_local_tracking_allows_duplicate
#print axioms scopes_disjoint
#print axioms transition_keeps_scope
#print axioms display_survives
#print axioms settled_no_step
#print axioms no_second_step
#print axioms same_display_different_eligibility
#print axioms alternative_allows_repeat

end Madhyamaka.Ch17V18
