namespace Ch21V05

structure Event where
  aspect : Nat
  time : Nat

def simultaneous (a b : Event) : Prop := a.time = b.time

def leads (a b : Event) : Prop := a.aspect = 0 ∧ b.aspect = 1

abbrev State := Nat → Prop

def Exclusive (stable destroyed : State) : Prop :=
  ∀ t, stable t → ¬ destroyed t

theorem simultaneitySymmetric {a b : Event} :
    simultaneous a b ↔ simultaneous b a :=
  ⟨Eq.symm, Eq.symm⟩

theorem symmetricTimeNotReverseLink :
    ∃ a b, simultaneous a b ∧ simultaneous b a ∧ leads a b ∧ ¬ leads b a :=
  ⟨⟨0, 1⟩, ⟨1, 1⟩, rfl, rfl, ⟨rfl, rfl⟩,
    fun h => (by decide : (1 : Nat) ≠ 0) h.1⟩

theorem stableRefutesAlwaysDestroyed {stable destroyed : State}
    (excl : Exclusive stable destroyed) (witness : ∃ t, stable t) :
    ¬ (∀ t, destroyed t) := by
  intro all
  obtain ⟨t, ht⟩ := witness
  exact excl t ht (all t)

theorem stableAllowsLaterDestruction :
    ∃ stable destroyed : State, Exclusive stable destroyed ∧ stable 0 ∧ destroyed 1 := by
  refine ⟨fun t => t = 0, fun t => t = 1, ?_, rfl, rfl⟩
  intro t hs hd
  exact (by decide : (0 : Nat) ≠ 1) (hs.symm.trans hd)

theorem degradationNeedNotBeDestruction :
    ∃ stable degrading destroyed : State, Exclusive stable destroyed ∧
      stable 0 ∧ degrading 0 ∧ ¬ destroyed 0 :=
  ⟨fun t => t = 0, fun t => t = 0, fun _ => False,
    fun _ _ h => h, rfl, rfl, id⟩

theorem withoutExclusionStableDoesNotRefuteAlways :
    ∃ stable destroyed : State, (∃ t, stable t) ∧ (∀ t, destroyed t) :=
  ⟨fun _ => True, fun _ => True, ⟨0, trivial⟩, fun _ => trivial⟩

theorem observedStabilityRefutesScopedDestruction {scope stable destroyed observed : State}
    (excl : Exclusive stable destroyed)
    (sound : ∀ t, observed t → stable t)
    (witness : ∃ t, scope t ∧ observed t) :
    ¬ (∀ t, scope t → destroyed t) := by
  intro claim
  obtain ⟨t, hs, ho⟩ := witness
  exact excl t (sound t ho) (claim t hs)

theorem stabilityOutsideScopeDoesNotRefute :
    ∃ scope stable destroyed : State, Exclusive stable destroyed ∧
      stable 0 ∧ (∀ t, scope t → destroyed t) := by
  refine ⟨fun t => t = 1, fun t => t = 0, fun t => t = 1, ?_, rfl, fun _ h => h⟩
  intro t hs hd
  exact (by decide : (0 : Nat) ≠ 1) (hs.symm.trans hd)

#print axioms observedStabilityRefutesScopedDestruction
#print axioms stabilityOutsideScopeDoesNotRefute
#print axioms simultaneitySymmetric
#print axioms symmetricTimeNotReverseLink
#print axioms stableRefutesAlwaysDestroyed
#print axioms stableAllowsLaterDestruction
#print axioms degradationNeedNotBeDestruction
#print axioms withoutExclusionStableDoesNotRefuteAlways

end Ch21V05
