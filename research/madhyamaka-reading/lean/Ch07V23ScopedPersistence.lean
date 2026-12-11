/- Synthetic distinction between scoped independent stay and ordinary continuity. -/
namespace Ch07V23

inductive Candidate where
  | unstayed | stayed | during | other

def Listed : Candidate → Prop
  | .unstayed | .stayed | .during => True
  | .other => False

theorem scoped_exclusion {S : Candidate → Prop}
    (cover : ∀ c, S c → Listed c)
    (h₁ : ¬ S .unstayed) (h₂ : ¬ S .stayed) (h₃ : ¬ S .during) :
    ¬ ∃ c, S c := by
  rintro ⟨c, hc⟩
  cases c with
  | unstayed => exact h₁ hc
  | stayed => exact h₂ hc
  | during => exact h₃ hc
  | other => exact cover .other hc

def UnlistedStay : Candidate → Prop
  | .other => True
  | .unstayed => False
  | .stayed => False
  | .during => False

theorem exclusion_without_cover :
    (¬ UnlistedStay .unstayed) ∧ (¬ UnlistedStay .stayed) ∧
      (¬ UnlistedStay .during) ∧ (∃ c, UnlistedStay c) :=
  ⟨id, id, id, .other, True.intro⟩

def BornBy (t : Nat) : Prop := 1 ≤ t

def LivesAt (t : Nat) : Prop := BornBy t ∧ t < 4

def Persists (a b : Nat) : Prop :=
  a < b ∧ ∀ t, a ≤ t → t ≤ b → LivesAt t

theorem no_birth_no_required_stay {B R : Prop}
    (needsBirth : R → B) (noBirth : ¬ B) : ¬ R :=
  fun h => noBirth (needsBirth h)

theorem born_not_enough : BornBy 4 ∧ ¬ LivesAt 4 := by
  exact ⟨by change 1 ≤ 4; decide, fun h => Nat.lt_irrefl 4 h.2⟩

theorem conditional_continuity : Persists 1 3 := by
  refine ⟨by decide, ?_⟩
  intro t ha hb
  exact ⟨ha, Nat.lt_of_le_of_lt hb (by decide)⟩

def UnconditionalStay (_ : Candidate) : Prop := ∀ t, LivesAt t

theorem continuity_without_unconditional_stay :
    Persists 1 3 ∧ ¬ ∃ c, UnconditionalStay c := by
  refine ⟨conditional_continuity, ?_⟩
  rintro ⟨_, h⟩
  exact born_not_enough.2 (h 4)

theorem expiry_not_unbirth : Persists 1 3 ∧ BornBy 4 ∧ ¬ LivesAt 4 :=
  ⟨conditional_continuity, born_not_enough⟩

theorem no_stay_without_birth_by {A : Type} (Birth Stay : A → Nat → Prop)
    (need : ∀ x t, Stay x t → ∃ s, s ≤ t ∧ Birth x s)
    (x : A) (t : Nat) (absent : ∀ s, s ≤ t → ¬ Birth x s) : ¬ Stay x t := by
  intro hs
  obtain ⟨s, hst, hb⟩ := need x t hs
  exact absent s hst hb

def BirthEvent (t : Nat) : Prop := t = 1

theorem no_new_birth_can_coexist_with_stay :
    ¬ BirthEvent 2 ∧ LivesAt 2 ∧ (∃ s, s ≤ 2 ∧ BirthEvent s) := by
  refine ⟨?_, ⟨by change 1 ≤ 2; decide, by decide⟩, ⟨1, by decide, rfl⟩⟩
  change ¬ (2 : Nat) = 1
  decide

theorem mutual_bridges_do_not_force_absence :
    ∃ B S : Prop, (B → S) ∧ (S → B) ∧ B ∧ S :=
  ⟨True, True, id, id, True.intro, True.intro⟩

#print axioms scoped_exclusion
#print axioms exclusion_without_cover
#print axioms no_birth_no_required_stay
#print axioms born_not_enough
#print axioms conditional_continuity
#print axioms continuity_without_unconditional_stay
#print axioms expiry_not_unbirth

#print axioms no_stay_without_birth_by
#print axioms no_new_birth_can_coexist_with_stay
#print axioms mutual_bridges_do_not_force_absence

end Ch07V23
