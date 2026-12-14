namespace Ch12V4

structure Case where
  anchors : List Nat

def Attributed (c : Case) (person : Nat) : Prop := person ∈ c.anchors

def SeparateWitness (record : List Nat) (person : Nat) : Prop := person ∈ record

def StrongCandidate (c : Case) (record : List Nat) (person : Nat) : Prop :=
  Attributed c person ∧ SeparateWitness record person

theorem noStrongWithoutSeparate (c : Case) (record : List Nat) (p : Nat)
    (absent : ¬ SeparateWitness record p) : ¬ StrongCandidate c record p :=
  fun candidate => absent candidate.2

theorem contextualAttributionWithoutStrong :
    ∃ c : Case, ∃ record : List Nat, ∃ p : Nat,
      Attributed c p ∧ ¬ StrongCandidate c record p := by
  refine ⟨⟨[1]⟩, [2], 1, ?_, ?_⟩
  · simp [Attributed]
  · apply noStrongWithoutSeparate
    simp [SeparateWitness]

theorem positiveControl : StrongCandidate ⟨[1]⟩ [1, 2] 1 := by
  simp [StrongCandidate, Attributed, SeparateWitness]

#print axioms noStrongWithoutSeparate
#print axioms contextualAttributionWithoutStrong
#print axioms positiveControl

end Ch12V4
