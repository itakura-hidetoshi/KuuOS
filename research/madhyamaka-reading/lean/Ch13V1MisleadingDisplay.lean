namespace Ch13V1MisleadingDisplay

abbrev World := Bool × Bool

def display (w : World) : Bool := w.1

def supported (w : World) : Bool := w.2

theorem display_does_not_determine_support :
    ∃ a b : World, display a = true ∧ display a = display b ∧
      supported a = true ∧ supported b = false :=
  ⟨(true, true), (true, false), rfl, rfl, rfl, rfl⟩

theorem no_readout_from_display (readout : Bool → Bool)
    (h : ∀ w : World, readout (display w) = supported w) : False := by
  have a : readout true = true := h (true, true)
  have b : readout true = false := h (true, false)
  have bad : true = false := a.symm.trans b
  nomatch bad

theorem undetermined_support_does_not_remove_display :
    ∃ w : World, display w = true ∧ supported w = false :=
  ⟨(true, false), rfl, rfl⟩

#print axioms display_does_not_determine_support
#print axioms no_readout_from_display
#print axioms undetermined_support_does_not_remove_display

end Ch13V1MisleadingDisplay
