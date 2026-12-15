namespace MMK15V4

theorem denyWithinCoverage (B S T : Prop)
    (cover : B → S ∨ T) (ns : ¬ S) (nt : ¬ T) : ¬ B := by
  intro b
  rcases cover b with s | t
  · exact ns s
  · exact nt t

theorem noCoverageCounterexample :
    ∃ B S T : Prop, B ∧ ¬ S ∧ ¬ T ∧ ¬ (B → S ∨ T) := by
  refine ⟨True, False, False, trivial, id, id, ?_⟩
  intro h
  exact (h trivial).elim id id

theorem conjunctionSufficiencyNotCoverage :
    ∃ B S T : Prop, ((S ∧ T) → B) ∧ ¬ (B → S ∨ T) := by
  refine ⟨True, False, False, (fun _ => trivial), ?_⟩
  intro h
  exact (h trivial).elim id id

theorem disjunctionSufficiencyNotCoverage :
    ∃ B S T : Prop, ((S ∨ T) → B) ∧ ¬ (B → S ∨ T) := by
  refine ⟨True, False, False, (fun _ => trivial), ?_⟩
  intro h
  exact (h trivial).elim id id

theorem denialIffDoubleNegatedCoverage (B S T : Prop) :
    (¬ S → ¬ T → ¬ B) ↔ (B → ¬ ¬ (S ∨ T)) := by
  constructor
  · intro blocked b noCase
    exact blocked (fun s => noCase (Or.inl s)) (fun t => noCase (Or.inr t)) b
  · intro weak ns nt b
    exact weak b (fun h => h.elim ns nt)

theorem coverageWithDecidableCases (B S T : Prop) [Decidable (S ∨ T)]
    (blocked : ¬ S → ¬ T → ¬ B) : B → S ∨ T := by
  intro b
  by_cases h : S ∨ T
  · exact h
  · exact False.elim ((denialIffDoubleNegatedCoverage B S T).mp blocked b h)

end MMK15V4

#print axioms MMK15V4.denyWithinCoverage
#print axioms MMK15V4.noCoverageCounterexample
#print axioms MMK15V4.conjunctionSufficiencyNotCoverage
#print axioms MMK15V4.disjunctionSufficiencyNotCoverage
#print axioms MMK15V4.denialIffDoubleNegatedCoverage
#print axioms MMK15V4.coverageWithDecidableCases
