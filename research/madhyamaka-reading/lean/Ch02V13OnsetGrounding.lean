/- MMK 2.13: synthetic same-act scope, not an exegesis theorem. -/
namespace KuuOS.Madhyamaka.Ch02V13

def FirstOnset (onset : Nat → Prop) (s : Nat) : Prop :=
  onset s ∧ ∀ t, t < s → ¬ onset t

def Grounded (onset label : Nat → Prop) : Prop :=
  ∀ t, label t → ∃ u, u ≤ t ∧ onset u

theorem no_label_before_first {onset label : Nat → Prop} {s t : Nat}
    (first : FirstOnset onset s) (ground : Grounded onset label)
    (prior : t < s) : ¬ label t := by
  intro h
  obtain ⟨u, hut, hu⟩ := ground t h
  exact first.2 u (Nat.lt_of_le_of_lt hut prior) hu

theorem no_prior_either_label {onset moving gone : Nat → Prop} {s t : Nat}
    (first : FirstOnset onset s) (gm : Grounded onset moving)
    (gg : Grounded onset gone) (prior : t < s) : ¬ (moving t ∨ gone t) := by
  intro h
  cases h with
  | inl hm => exact no_label_before_first first gm prior hm
  | inr hg => exact no_label_before_first first gg prior hg

theorem no_strictly_prior_requirement_at_first
    {onset label : Nat → Prop} {s : Nat}
    (first : FirstOnset onset s) (ground : Grounded onset label) :
    ¬ (∃ t, t < s ∧ label t) := by
  intro h
  obtain ⟨t, hts, ht⟩ := h
  exact no_label_before_first first ground hts ht

def onsetExample (t : Nat) : Prop := t = 1
def movingExample (t : Nat) : Prop := t = 1
def goneExample (t : Nat) : Prop := 2 ≤ t
def preparedExample (t : Nat) : Prop := t = 0

theorem conventional_trace :
    FirstOnset onsetExample 1 ∧ Grounded onsetExample movingExample ∧
    Grounded onsetExample goneExample ∧ movingExample 1 ∧
    ¬ goneExample 1 ∧ goneExample 2 ∧ preparedExample 0 := by
  refine ⟨⟨rfl, ?_⟩, ?_, ?_, rfl, ?_, Nat.le_refl 2, rfl⟩
  · intro t ht h
    change t = 1 at h
    subst t
    exact (Nat.lt_irrefl 1) ht
  · intro t h
    change t = 1 at h
    subst t
    exact ⟨1, Nat.le_refl 1, rfl⟩
  · intro t h
    exact ⟨1, Nat.le_trans (by decide : 1 ≤ 2) h, rfl⟩
  · change ¬ (2 ≤ 1)
    decide

#print axioms no_label_before_first
#print axioms no_prior_either_label
#print axioms no_strictly_prior_requirement_at_first
#print axioms conventional_trace
end KuuOS.Madhyamaka.Ch02V13
