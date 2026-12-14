namespace Ch12V3

inductive Kind where
  | thread | cloth

def Available (k : Kind) (threadPresent weaving : Bool) : Prop :=
  match k with
  | .thread => threadPresent = true
  | .cloth => threadPresent = true ∧ weaving = true

def Separable (a b : Kind) : Prop :=
  ∃ p w, ¬ Available a p w ∧ Available b p w

theorem clothRequiresThread (p w : Bool) :
    Available .cloth p w → Available .thread p w :=
  fun h => h.1

theorem clothNotSeparable : ¬ Separable .thread .cloth :=
  fun ⟨p, w, hn, hc⟩ => hn (clothRequiresThread p w hc)

theorem threadSeparable : Separable .cloth .thread := by
  refine ⟨true, false, ?_, rfl⟩
  intro h
  have h' : false = true := h.2
  cases h'

theorem distinctButDependent :
    Kind.thread ≠ Kind.cloth ∧ ¬ Separable .thread .cloth := by
  refine ⟨?_, clothNotSeparable⟩
  intro h
  cases h

theorem otherUnderSeparationRefuted (claim : Prop)
    (requires : claim → Separable .thread .cloth) : ¬ claim :=
  fun h => clothNotSeparable (requires h)

#print axioms clothRequiresThread
#print axioms clothNotSeparable
#print axioms threadSeparable
#print axioms distinctButDependent
#print axioms otherUnderSeparationRefuted

end Ch12V3
