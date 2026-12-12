namespace MMK0809

/-- A synthetic scope; not the textual meaning of the three descriptions. -/
structure Scope where
  actor : Nat
  time : Nat
  version : Nat
  criterion : Nat

theorem noPerformWithinCover {W : Type} {Member Can A B C : Scope → W → Prop}
    (s : Scope) (covers : ∀ w, Member s w → A s w ∨ B s w ∨ C s w)
    (na : ∀ w, A s w → ¬ Can s w) (nb : ∀ w, B s w → ¬ Can s w)
    (nc : ∀ w, C s w → ¬ Can s w) : ∀ w, Member s w → ¬ Can s w := by
  intro w hm hc
  rcases covers w hm with ha | hb | hcc
  · exact na w ha hc
  · exact nb w hb hc
  · exact nc w hcc hc

inductive Work where
  | a | b | c | other

theorem uncoveredWorkCanRemain :
    ∃ (Can : Work → Prop), ¬ Can .a ∧ ¬ Can .b ∧ ¬ Can .c ∧ Can .other := by
  refine ⟨fun w => w = .other, ?_, ?_, ?_, rfl⟩
  · intro h; cases h
  · intro h; cases h
  · intro h; cases h

theorem overlapCanCover : ∃ (A B C : Unit → Prop),
    (∀ w, A w ∨ B w ∨ C w) ∧ ∃ w, A w ∧ B w :=
  ⟨fun _ => True, fun _ => True, fun _ => False,
    fun _ => Or.inl True.intro, (), True.intro, True.intro⟩

theorem anotherScopeCanPerform : ∃ (Can : Nat → Prop), ¬ Can 0 ∧ Can 1 :=
  ⟨fun k => k = 1, fun h => Nat.noConfusion h, rfl⟩

theorem descriptionWithoutPerformance :
    ∃ (Described Can : Work → Prop), Described .a ∧ ¬ Can .a :=
  ⟨fun _ => True, fun _ => False, True.intro, fun h => h⟩

theorem possibleButNotCertified :
    ∃ (Can Certified : Work → Prop), (∀ w, Certified w → Can w) ∧
      Can .a ∧ ¬ Certified .a :=
  ⟨fun _ => True, fun _ => False, fun _ _ => True.intro, True.intro, fun h => h⟩

/-- Reuse binds an earlier refutation to its premises in the present scope. -/
theorem reuseRequiresPresentPremise {W : Type} {Earlier Present : Scope → W → Prop}
    {Can : Scope → W → Prop} {old now : Scope}
    (earlierRefutation : ∀ w, Earlier old w → ¬ Can old w)
    (premiseTransport : ∀ w, Present now w → Earlier old w)
    (performanceBack : ∀ w, Can now w → Can old w) :
    ∀ w, Present now w → ¬ Can now w :=
  fun w hp hc => earlierRefutation w (premiseTransport w hp) (performanceBack w hc)

#print axioms noPerformWithinCover
#print axioms uncoveredWorkCanRemain
#print axioms overlapCanCover
#print axioms anotherScopeCanPerform
#print axioms descriptionWithoutPerformance
#print axioms possibleButNotCertified
#print axioms reuseRequiresPresentPremise

end MMK0809
