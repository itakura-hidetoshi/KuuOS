namespace Ch20V12

inductive Phase where
  | past | present | future

def PastCauseRow (joins : Phase → Phase → Prop) : Prop :=
  ∀ result, ¬ joins .past result

def PastFruitColumn (joins : Phase → Phase → Prop) : Prop :=
  ∀ cause, ¬ joins cause .past

def intoPast (cause result : Phase) : Prop :=
  cause = .present ∧ result = .past

def outOfPast (cause result : Phase) : Prop :=
  cause = .past ∧ result = .present

theorem row_does_not_imply_column :
    PastCauseRow intoPast ∧ ¬ PastFruitColumn intoPast :=
  ⟨fun _ h => Phase.noConfusion h.1, fun h => h .present ⟨rfl, rfl⟩⟩

theorem column_does_not_imply_row :
    PastFruitColumn outOfPast ∧ ¬ PastCauseRow outOfPast :=
  ⟨fun _ h => Phase.noConfusion h.2, fun h => h .present ⟨rfl, rfl⟩⟩

def PresentAt (start finish ref : Nat) : Prop := start ≤ ref ∧ ref < finish

def PastAt (finish ref : Nat) : Prop := finish ≤ ref

def TogetherAt (cs ce fs fe ref : Nat) : Prop :=
  PresentAt cs ce ref ∧ PresentAt fs fe ref

def HasLineage (causeEvent fruitEvent : Nat) (witness : Bool) : Prop :=
  causeEvent < fruitEvent ∧ witness = true

theorem lineage_without_common_presence :
    HasLineage 0 2 true ∧ ¬ TogetherAt 0 1 2 3 4 := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro h
  exact (show ¬ 4 < 1 by decide) h.1.2

theorem past_items_could_have_met :
    PastAt 2 4 ∧ PastAt 3 4 ∧ TogetherAt 0 2 1 3 1 := by
  unfold PastAt TogetherAt PresentAt
  decide

theorem precedence_without_lineage : (0 : Nat) < 2 ∧ ¬ HasLineage 0 2 false :=
  ⟨by decide, fun h => Bool.noConfusion h.2⟩

theorem disjoint_intervals_never_meet (cs ce fs fe : Nat) (gap : ce ≤ fs) :
    ∀ ref, ¬ TogetherAt cs ce fs fe ref := by
  intro ref h
  exact Nat.not_lt_of_ge (Nat.le_trans gap h.2.1) h.1.2

theorem not_together_at_a_later_reference : ¬ TogetherAt 0 2 1 3 4 := by
  intro h
  exact (show ¬ 4 < 2 by decide) h.1.2

theorem symmetry_can_transport_row_to_column (joins : Phase → Phase → Prop)
    (flip : ∀ a b, joins a b → joins b a) (row : PastCauseRow joins) :
    PastFruitColumn joins :=
  fun cause h => row cause (flip cause .past h)

-- Order condition for a separate, chronological lineage model.
theorem row_to_column_with_temporal_order (joins : Phase → Phase → Prop)
    (order : ∀ c, joins c .past → c = .past) (row : PastCauseRow joins) :
    PastFruitColumn joins := by
  intro c h
  have hc := order c h
  cases hc
  exact row .past h

theorem ordered_column_still_does_not_imply_row :
    (∀ c, outOfPast c .past → c = .past) ∧
    PastFruitColumn outOfPast ∧ ¬ PastCauseRow outOfPast :=
  ⟨fun _ h => Phase.noConfusion h.2, column_does_not_imply_row⟩

theorem strict_precedence_keeps_cause_before_reference {C F : Type}
    (tc : C → Nat) (tf : F → Nat) (causes : C → F → Prop)
    (earlier : ∀ c f, causes c f → tc c < tf f) (ref : Nat)
    (row : ∀ c, tc c < ref → ∀ f, ¬ causes c f) :
    ∀ f, tf f < ref → ∀ c, ¬ causes c f := by
  intro f hf c edge
  exact row c (Nat.lt_trans (earlier c f edge) hf) f edge

theorem presence_is_symmetric (cs ce fs fe ref : Nat) :
    TogetherAt cs ce fs fe ref ↔ TogetherAt fs fe cs ce ref :=
  ⟨fun h => ⟨h.2, h.1⟩, fun h => ⟨h.2, h.1⟩⟩

#print axioms strict_precedence_keeps_cause_before_reference
#print axioms presence_is_symmetric
#print axioms row_to_column_with_temporal_order
#print axioms ordered_column_still_does_not_imply_row
#print axioms disjoint_intervals_never_meet
#print axioms not_together_at_a_later_reference
#print axioms symmetry_can_transport_row_to_column
#print axioms row_does_not_imply_column
#print axioms column_does_not_imply_row
#print axioms lineage_without_common_presence
#print axioms past_items_could_have_met
#print axioms precedence_without_lineage
end Ch20V12
