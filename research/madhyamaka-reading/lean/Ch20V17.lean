import Mathlib

-- MMK 20.17: finite boundary model, not a proof of the verse.
namespace MMK.Ch20V17

def Arises (p : Nat → Prop) (n : Nat) : Prop := ¬ p n ∧ p (n+1)
def Ceases (p : Nat → Prop) (n : Nat) : Prop := p n ∧ ¬ p (n+1)

theorem stableExcludesChanges (p : Nat → Prop) (n : Nat)
    (h : p n ↔ p (n+1)) : ¬ Arises p n ∧ ¬ Ceases p n :=
  ⟨fun a => a.1 (h.mpr a.2), fun c => c.2 (h.mp c.1)⟩

theorem absenceOfBirthBlocksLossOnlyWithBridge (p : Nat → Prop) (n : Nat)
    (bridge : Ceases p n → ∃ m, m < n ∧ Arises p m)
    (noBirth : ∀ m, m < n → ¬ Arises p m) : ¬ Ceases p n := by
  intro c
  obtain ⟨m, hlt, birth⟩ := bridge c
  exact noBirth m hlt birth

def brief (n : Nat) : Prop := n = 1

theorem earlierBirth : Arises brief 0 :=
  ⟨fun h => Nat.noConfusion h, rfl⟩

theorem priorAndLoss : Ceases brief 1 :=
  ⟨rfl, fun h => Nat.noConfusion (Nat.succ.inj (show (2 : Nat) = 1 from h))⟩

theorem noBirthAtLossBoundary : ¬ Arises brief 1 :=
  fun h => h.1 rfl

def initialOnly (n : Nat) : Prop := n = 0

theorem noRecordedBirthYetLoss :
    (∀ n, ¬ Arises initialOnly n) ∧ Ceases initialOnly 0 :=
  ⟨fun _ h => Nat.noConfusion h.2, ⟨rfl, fun h => Nat.noConfusion h⟩⟩

-- Unlike the Nat-window trace, this trace has no first present time.
def halfLine (n : Int) : Prop := n ≤ 0

theorem halfLineNoBirth (n : Int) : ¬ (¬ halfLine n ∧ halfLine (n+1)) := by
  intro h
  apply h.1
  have hi : n + 1 ≤ 0 := h.2
  change n ≤ 0
  exact Int.le_trans (Int.le_add_of_nonneg_right (by decide : (0 : Int) ≤ 1)) hi

theorem halfLineCeases : halfLine 0 ∧ ¬ halfLine 1 := by
  unfold halfLine
  decide

#print axioms halfLineNoBirth
#print axioms halfLineCeases
#print axioms stableExcludesChanges
#print axioms absenceOfBirthBlocksLossOnlyWithBridge
#print axioms earlierBirth
#print axioms priorAndLoss
#print axioms noBirthAtLossBoundary
#print axioms noRecordedBirthYetLoss
end MMK.Ch20V17
