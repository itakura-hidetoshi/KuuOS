/- Synthetic scope, susceptibility, and finite persistence. -/
namespace Ch07V25

def InWindow (a b t : Nat) : Prop := a ≤ t ∧ t ≤ b

theorem no_exempt_stay_in_scope {A : Type}
    (InScope SubjectTo ExemptStay : A → Prop)
    (bearing : ∀ x, InScope x → SubjectTo x)
    (exemption : ∀ x, ExemptStay x → ¬ SubjectTo x) :
    ¬ ∃ x, InScope x ∧ ExemptStay x := by
  rintro ⟨x, hs, he⟩
  exact exemption x he (bearing x hs)

def Active (t : Nat) : Prop := 1 ≤ t ∧ t < 4

def EndEvent (t : Nat) : Prop := t = 4

def LiableBy (t : Nat) : Prop := ∃ u, t ≤ u ∧ EndEvent u

def Remaining (t : Nat) : Nat := 4 - t

def Output (t : Nat) : Nat := if 1 ≤ t ∧ t < 4 then 7 else 0

theorem conditioned_persistence :
    (1 : Nat) < 3 ∧ ∀ t, InWindow 1 3 t → Active t ∧ LiableBy t := by
  refine ⟨by decide, ?_⟩
  intro t ht
  have hu : t < 4 := Nat.lt_of_le_of_lt ht.2 (by decide)
  exact ⟨⟨ht.1, hu⟩, ⟨4, Nat.le_of_lt hu, rfl⟩⟩

theorem output_stable_while_remaining_changes :
    Output 1 = Output 2 ∧ Remaining 1 ≠ Remaining 2 := by
  constructor
  · rfl
  · change (3 : Nat) ≠ 2
    decide

theorem liability_not_manifest_ending :
    LiableBy 2 ∧ Active 2 ∧ ¬ EndEvent 2 := by
  refine ⟨⟨4, by decide, rfl⟩, ⟨by decide, by decide⟩, ?_⟩
  change (2 : Nat) ≠ 4
  decide

theorem later_end_and_no_unbounded_active :
    EndEvent 4 ∧ ¬ Active 4 ∧ ¬ (∀ t, 1 ≤ t → Active t) := by
  have h : ¬ Active 4 := fun ha => (Nat.lt_irrefl 4) ha.2
  exact ⟨rfl, h, fun ha => h (ha 4 (by decide))⟩

inductive Kind where
  | scoped | outside

def Scoped : Kind → Prop
  | .scoped => True
  | .outside => False

def Liable : Kind → Prop := Scoped

theorem scoped_universal_does_not_cover_outside :
    (∀ x, Scoped x → Liable x) ∧ ¬ Liable .outside :=
  ⟨fun _ h => h, id⟩

def ActiveUntil (limit t : Nat) : Prop := 1 ≤ t ∧ t < limit

theorem same_current_window_different_later :
    (∀ t, InWindow 1 3 t → ActiveUntil 4 t ∧ ActiveUntil 6 t) ∧
      ¬ ActiveUntil 4 4 ∧ ActiveUntil 6 4 := by
  refine ⟨?_, (fun h => Nat.lt_irrefl 4 h.2), ⟨by decide, by decide⟩⟩
  intro t ht
  exact ⟨⟨ht.1, Nat.lt_of_le_of_lt ht.2 (by decide)⟩,
    ⟨ht.1, Nat.lt_of_le_of_lt ht.2 (by decide)⟩⟩

#print axioms no_exempt_stay_in_scope
#print axioms conditioned_persistence
#print axioms output_stable_while_remaining_changes
#print axioms liability_not_manifest_ending
#print axioms later_end_and_no_unbounded_active
#print axioms scoped_universal_does_not_cover_outside

#print axioms same_current_window_different_later

end Ch07V25
