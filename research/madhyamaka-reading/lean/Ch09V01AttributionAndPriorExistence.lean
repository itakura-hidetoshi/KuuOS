namespace MadhyamakaReading.Ch09V01

universe u

def AttributedPresent {A : Type u} (owns existsAt : A → Nat → Prop) : Prop :=
  ∀ a t, owns a t → existsAt a t

def Earlier {A : Type u} (existsAt : A → Nat → Prop) (a : A) (t : Nat) : Prop :=
  ∃ s : Nat, s < t ∧ existsAt a s

def ownsNow (_ : Unit) (t : Nat) : Prop := t = 1

def presentNow (_ : Unit) (t : Nat) : Prop := t = 1

theorem simultaneous : AttributedPresent ownsNow presentNow :=
  fun _ _ h => h

theorem noPriorAtOne : ¬ Earlier presentNow () 1 := by
  intro h
  obtain ⟨s, hs, he⟩ := h
  change s = 1 at he
  subst s
  exact (Nat.lt_irrefl 1) hs

theorem presenceDoesNotEntailPrior :
    ¬ (AttributedPresent ownsNow presentNow →
      ∀ a t, ownsNow a t → Earlier presentNow a t) := by
  intro h
  exact noPriorAtOne (h simultaneous () 1 rfl)

theorem earlierFromGround {A : Type u} {existsAt ground : A → Nat → Prop}
    {a : A} {t s : Nat} (earlier : s < t) (hg : ground a s)
    (sound : ∀ x n, ground x n → existsAt x n) : Earlier existsAt a t :=
  ⟨s, earlier, sound a s hg⟩

def neverOwned (_ : Unit) (_ : Nat) : Prop := False

def presentEarly (_ : Unit) (_ : Nat) : Prop := True

theorem priorDoesNotEntailAttribution :
    Earlier presentEarly () 1 ∧ ¬ neverOwned () 1 :=
  ⟨⟨0, Nat.zero_lt_one, True.intro⟩, fun h => h⟩

#print axioms priorDoesNotEntailAttribution
#print axioms simultaneous
#print axioms noPriorAtOne
#print axioms presenceDoesNotEntailPrior
#print axioms earlierFromGround

end MadhyamakaReading.Ch09V01
