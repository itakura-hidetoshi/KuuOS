namespace Ch21V06

inductive Mode where
  | together | apart | mediated
  deriving DecidableEq

abbrev Establishes := Nat → Mode → Prop

def Covered (est : Establishes) (target : Nat) : Prop :=
  ∀ mode, est target mode → mode = .together ∨ mode = .apart

theorem excludedUnderCoverage {est : Establishes} {target : Nat}
    (cover : Covered est target)
    (together : ¬ est target .together) (apart : ¬ est target .apart) :
    ¬ (∃ mode, est target mode) := by
  rintro ⟨mode, witness⟩
  rcases cover mode witness with h | h
  · subst mode
    exact together witness
  · subst mode
    exact apart witness

def mediatedOnly (_ : Nat) (m : Mode) : Prop := m = .mediated

theorem missingCoverageLeavesWitness :
    ¬ mediatedOnly 0 .together ∧ ¬ mediatedOnly 0 .apart ∧
      (∃ mode, mediatedOnly 0 mode) ∧ ¬ Covered mediatedOnly 0 := by
  refine ⟨(by intro h; cases h), (by intro h; cases h), ⟨.mediated, rfl⟩, ?_⟩
  intro h
  exact (by decide : ¬ (Mode.mediated = .together ∨ Mode.mediated = .apart)) (h .mediated rfl)

def targetOne (target : Nat) (m : Mode) : Prop := target = 1 ∧ m = .together

theorem denialDoesNotTransportAcrossTargets :
    Covered targetOne 0 ∧ ¬ targetOne 0 .together ∧ ¬ targetOne 0 .apart ∧
      targetOne 1 .together := by
  refine ⟨fun _ h => Or.inl h.2, ?_, ?_, ⟨rfl, rfl⟩⟩
  · exact fun h => (by decide : (0 : Nat) ≠ 1) h.1
  · exact fun h => (by decide : (0 : Nat) ≠ 1) h.1

theorem utteranceDoesNotEstablish :
    ∃ expressible : Nat → Prop, ∃ est : Establishes,
      expressible 0 ∧ ¬ (∃ mode, est 0 mode) :=
  ⟨fun _ => True, fun _ _ => False, trivial, fun ⟨_, h⟩ => h⟩

theorem rejectAndUncertifiedDiffer :
    ∃ actual certified : Nat → Prop,
      (∀ x, certified x → actual x) ∧
      ¬ actual 0 ∧ ¬ certified 0 ∧ actual 1 ∧ ¬ certified 1 :=
  ⟨fun x => x = 1, fun _ => False, fun _ h => False.elim h,
    (by decide : (0 : Nat) ≠ 1), id, rfl, id⟩

#print axioms rejectAndUncertifiedDiffer
#print axioms excludedUnderCoverage
#print axioms missingCoverageLeavesWitness
#print axioms denialDoesNotTransportAcrossTargets
#print axioms utteranceDoesNotEstablish

end Ch21V06
