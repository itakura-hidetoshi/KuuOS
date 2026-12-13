namespace MMK.Ch10V13

inductive Origin where
  | arrived
  | revealed
  | newlyProduced

def visibleTrace (_ : Origin) : Bool × Bool := (false, true)

def Masked (orig : Origin) : Bool × Bool := visibleTrace orig

theorem all_three_can_show_same_trace :
    visibleTrace .arrived = visibleTrace .revealed ∧
    visibleTrace .revealed = visibleTrace .newlyProduced :=
  ⟨rfl, rfl⟩

theorem no_visible_trace_left_inverse
    (decode : Bool × Bool → Origin)
    (correct : ∀ o, decode (visibleTrace o) = o) : False := by
  have h : Origin.arrived = Origin.newlyProduced :=
    (correct .arrived).symm.trans (correct .newlyProduced)
  cases h

theorem rejecting_arrival_and_reveal_does_not_erase_trace :
    ∃ o : Origin, o ≠ .arrived ∧ o ≠ .revealed ∧
      visibleTrace o = (false, true) := by
  refine ⟨.newlyProduced, ?_, ?_, rfl⟩
  · intro h; cases h
  · intro h; cases h

def withProvenance (o : Origin) : (Bool × Bool) × Origin :=
  (visibleTrace o, o)

theorem independently_supplied_provenance_allows_projection
    (o : Origin) : (withProvenance o).2 = o := rfl

theorem masked_view_cannot_distinguish_import_and_reveal :
    Masked .arrived = Masked .revealed ∧ Origin.arrived ≠ .revealed := by
  refine ⟨rfl, ?_⟩
  intro h; cases h

#print axioms all_three_can_show_same_trace
#print axioms no_visible_trace_left_inverse
#print axioms rejecting_arrival_and_reveal_does_not_erase_trace
#print axioms independently_supplied_provenance_allows_projection
#print axioms masked_view_cannot_distinguish_import_and_reveal

end MMK.Ch10V13
