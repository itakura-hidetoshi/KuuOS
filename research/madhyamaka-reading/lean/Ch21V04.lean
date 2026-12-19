namespace Ch21V04

abbrev Breaks := Nat → Nat → Prop

def Exposed (b : Breaks) (t : Nat) : Prop :=
  ∃ history u, t < u ∧ b history u

def Inevitable (b : Breaks) : Prop := ∀ history, ∃ u, b history u

def UniformBound (b : Breaks) : Prop := ∃ n, ∀ history, ∃ u, u ≤ n ∧ b history u

def QuietThrough (b : Breaks) (history last : Nat) : Prop :=
  ∀ u, u ≤ last → ¬ b history u

def branchBreak (history time : Nat) : Prop := history = 1 ∧ time = 2

theorem exposedWhileIntact : Exposed branchBreak 0 ∧ ¬ branchBreak 0 0 :=
  ⟨⟨1, 2, by decide, rfl, rfl⟩, fun h => (by decide : (0 : Nat) ≠ 1) h.1⟩

theorem exposureNotInevitability : Exposed branchBreak 0 ∧ ¬ Inevitable branchBreak := by
  refine ⟨exposedWhileIntact.1, ?_⟩
  intro all
  obtain ⟨u, hu⟩ := all 0
  exact (by decide : (0 : Nat) ≠ 1) hu.1

theorem quietPrefixMayEnd : QuietThrough branchBreak 1 1 ∧ branchBreak 1 2 := by
  constructor
  · intro u hu hb
    exact (by decide : ¬ (2 : Nat) ≤ 1) (hb.2 ▸ hu)
  · exact ⟨rfl, rfl⟩

theorem eventualWithoutUniformBound :
    Inevitable (fun h u => u = h + 1) ∧ ¬ UniformBound (fun h u => u = h + 1) := by
  constructor
  · intro history
    exact ⟨history + 1, rfl⟩
  · intro hb
    obtain ⟨n, hn⟩ := hb
    obtain ⟨u, hu, he⟩ := hn n
    subst u
    exact (Nat.not_succ_le_self n) hu

theorem actualWithoutObservation :
    ∃ log : Breaks, (∀ h u, log h u → branchBreak h u) ∧
      branchBreak 1 2 ∧ ¬ log 1 2 :=
  ⟨fun _ _ => False, fun _ _ h => False.elim h, ⟨rfl, rfl⟩, id⟩

theorem noIndependenceUnderBridge {Form Dependent : Prop}
    (bridge : Form → Dependent) (formed : Form) : ¬ ¬ Dependent :=
  fun claimsIndependent => claimsIndependent (bridge formed)

theorem eventualWithoutCommonInstant :
    Inevitable (fun h u => u = h + 1) ∧
      ¬ (∃ u : Nat, ∀ h : Nat, u = h + 1) := by
  refine ⟨eventualWithoutUniformBound.1, ?_⟩
  intro common
  obtain ⟨u, hu⟩ := common
  exact (by decide : (1 : Nat) ≠ 2) ((hu 0).symm.trans (hu 1))

#print axioms eventualWithoutCommonInstant
#print axioms noIndependenceUnderBridge
#print axioms exposedWhileIntact
#print axioms exposureNotInevitability
#print axioms quietPrefixMayEnd
#print axioms eventualWithoutUniformBound
#print axioms actualWithoutObservation

end Ch21V04
