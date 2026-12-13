import Lean

namespace Madhyamaka.Ch11V2

-- Synthetic occupied indices, not a formalization of saṃsāra.
def First (S : Int → Prop) (a : Int) : Prop :=
  S a ∧ ∀ x, S x → a ≤ x

def Last (S : Int → Prop) (b : Int) : Prop :=
  S b ∧ ∀ x, S x → x ≤ b

def Anchored (S : Int → Prop) (m : Int) : Prop :=
  S m ∧ ∃ a b, First S a ∧ Last S b ∧ a < m ∧ m < b

def Local (S : Int → Prop) (m : Int) : Prop :=
  S m ∧ ∃ a b, S a ∧ S b ∧ a < m ∧ m < b

theorem anchoredLocal {S m} (h : Anchored S m) : Local S m := by
  obtain ⟨hm, a, b, ha, hb, hleft, hright⟩ := h
  exact ⟨hm, a, b, ha.1, hb.1, hleft, hright⟩

theorem noEndBlocks {S m}
    (h : (¬ ∃ a, First S a) ∨ (¬ ∃ b, Last S b)) : ¬ Anchored S m := by
  intro candidate
  obtain ⟨_, a, b, ha, hb, _, _⟩ := candidate
  exact h.elim (fun n => n ⟨a, ha⟩) (fun n => n ⟨b, hb⟩)

def All (_ : Int) : Prop := True

def Window (x : Int) : Prop := -1 ≤ x ∧ x ≤ 1

theorem allNoFirst : ¬ ∃ a, First All a := by
  rintro ⟨a, _, h⟩
  have hbad := h (a - 1) True.intro
  omega

theorem allNoLast : ¬ ∃ b, Last All b := by
  rintro ⟨b, _, h⟩
  have hbad := h (b + 1) True.intro
  omega

theorem allLocalNotAnchored : Local All 0 ∧ ¬ Anchored All 0 := by
  exact ⟨⟨True.intro, -1, 1, True.intro, True.intro, by decide, by decide⟩,
    noEndBlocks (Or.inl allNoFirst)⟩

theorem windowAnchored : Anchored Window 0 := by
  refine ⟨⟨by decide, by decide⟩, -1, 1, ?_, ?_, by decide, by decide⟩
  · exact ⟨⟨by decide, by decide⟩, fun _ h => h.1⟩
  · exact ⟨⟨by decide, by decide⟩, fun _ h => h.2⟩

#print axioms anchoredLocal
#print axioms noEndBlocks
#print axioms allNoFirst
#print axioms allNoLast
#print axioms allLocalNotAnchored
#print axioms windowAnchored

end Madhyamaka.Ch11V2
