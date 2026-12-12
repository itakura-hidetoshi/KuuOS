namespace MadhyamakaReading.Ch09V04

universe u

def Apart {W : Type u} (p q : W → Prop) : Prop :=
  ∃ w, p w ∧ ¬ q w

def Needs {W : Type u} (p q : W → Prop) : Prop :=
  ∀ w, p w → q w

theorem apartRefutesNecessity {W : Type u} {p q : W → Prop}
    (h : Apart p q) : ¬ Needs p q := by
  intro need
  obtain ⟨w, hp, hq⟩ := h
  exact hq (need w hp)

def support (_ : Bool) : Prop := True
def phenomenon (w : Bool) : Prop := w = true

theorem asymmetricDependence :
    Apart support phenomenon ∧ Needs phenomenon support ∧
      ¬ Apart phenomenon support := by
  have need : Needs phenomenon support := fun _ _ => True.intro
  refine ⟨⟨false, True.intro, ?_⟩, need, ?_⟩
  · intro h
    cases h
  · intro h
    exact apartRefutesNecessity h need

def itemAt (_ : Bool) : Prop := (0 : Nat) = 0
def acquisition (w : Bool) : Prop := w = true

theorem lackOfRelationNotLackOfParty :
    ∃ w : Bool, support w ∧ itemAt w ∧ ¬ acquisition w := by
  refine ⟨false, True.intro, rfl, ?_⟩
  intro h
  cases h

theorem transferredApartRefutes {W V : Type u} {p q : W → Prop}
    {p' q' : V → Prop} (map : W → V)
    (carry : ∀ w, p w ∧ ¬ q w → p' (map w) ∧ ¬ q' (map w))
    (h : Apart p q) : ¬ Needs p' q' := by
  apply apartRefutesNecessity
  obtain ⟨w, hp, hq⟩ := h
  exact ⟨map w, carry w ⟨hp, hq⟩⟩

#print axioms transferredApartRefutes
#print axioms apartRefutesNecessity
#print axioms asymmetricDependence
#print axioms lackOfRelationNotLackOfParty

end MadhyamakaReading.Ch09V04
