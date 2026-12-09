namespace Madhyamaka.Ch03V07

def Reached {R : Type} (first next : R → Prop) : Prop :=
  ∃ r, first r ∧ next r

theorem no_output_of_no_required_support {R : Type}
    {first : R → Prop} {output : Prop}
    (need : output → ∃ r, first r) (none : ∀ r, ¬ first r) :
    ¬ output := by
  intro out
  obtain ⟨r, h⟩ := need out
  exact none r h

theorem no_output_of_aligned_chain {A B C : Prop}
    (needB : C → B) (needA : B → A) (noA : ¬ A) : ¬ C :=
  fun c => noA (needA (needB c))

inductive Route where
  | vision | other

inductive Starts : Route → Prop where
  | other : Starts .other

def Next (_ : Route) : Prop := True

theorem visual_route_loss_not_global_loss :
    ¬ Starts .vision ∧ Reached Starts Next := by
  constructor
  · intro h
    cases h
  · exact ⟨.other, Starts.other, True.intro⟩

def Actual (r : Route) : Prop := Starts r
def Recorded (_ : Route) : Prop := False

theorem no_record_does_not_refute_actual :
    ¬ Recorded .other ∧ Actual .other :=
  ⟨fun h => h, Starts.other⟩

theorem fixed_route_exclusion :
    ¬ (Starts .vision ∧ Next .vision) ∧ Reached Starts Next :=
  ⟨fun h => visual_route_loss_not_global_loss.1 h.1,
    visual_route_loss_not_global_loss.2⟩

def SupportAt (past : Bool) : Prop := past = true

theorem no_current_support_does_not_refute_past_supported_output :
    ¬ SupportAt false ∧ Reached SupportAt (fun _ => True) := by
  refine ⟨?_, ⟨true, rfl, True.intro⟩⟩
  intro h
  exact Bool.noConfusion h

#print axioms no_output_of_no_required_support
#print axioms no_output_of_aligned_chain
#print axioms visual_route_loss_not_global_loss
#print axioms no_record_does_not_refute_actual
#print axioms fixed_route_exclusion
#print axioms no_current_support_does_not_refute_past_supported_output

end Madhyamaka.Ch03V07
