namespace MadhyamakaReading.Ch09V02

universe u

def Earlier {A : Type u} (present : A → Nat → Prop) (a : A) (t : Nat) : Prop :=
  ∃ s : Nat, s < t ∧ present a s

theorem actingPresence {A : Type u} {acts present : A → Nat → Prop}
    (sound : ∀ x n, acts x n → present x n) {a : A} {t : Nat}
    (action : acts a t) : present a t := sound a t action

theorem earlierThroughInitiation {A : Type u} {present : A → Nat → Prop}
    {a : A} {t s : Nat} {begins : A → Nat → Prop}
    (before : s < t) (start : begins a s)
    (sound : ∀ x n, begins x n → present x n) : Earlier present a t :=
  ⟨s, before, sound a s start⟩

def presentAt (_ : Bool) (s : Nat) : Prop := s = 0

def grows (t : Nat) : Prop := t = 1

def noCause (_ : Bool) (_ : Nat) : Prop := False

def otherCause (a : Bool) (t : Nat) : Prop := a = false ∧ t = 1

theorem orderDoesNotSupplyEvidence :
    Earlier presentAt true 1 ∧ grows 1 ∧ ¬ noCause true 1 :=
  ⟨⟨0, Nat.zero_lt_one, rfl⟩, rfl, fun h => h⟩

theorem generalEvidenceDoesNotSelectCandidate :
    Earlier presentAt true 1 ∧ grows 1 ∧
      (∃ a : Bool, otherCause a 1) ∧ ¬ otherCause true 1 := by
  refine ⟨⟨0, Nat.zero_lt_one, rfl⟩, rfl, ⟨false, rfl, rfl⟩, ?_⟩
  intro h
  cases h.1

def itemBirth : Nat := 0
def actorBirth : Nat := 1
def acquisitionTime : Nat := 2

theorem relationPriorNotObjectPrior :
    actorBirth < acquisitionTime ∧ itemBirth < acquisitionTime ∧
      ¬ actorBirth < itemBirth := by
  decide

#print axioms relationPriorNotObjectPrior
#print axioms actingPresence
#print axioms earlierThroughInitiation
#print axioms orderDoesNotSupplyEvidence
#print axioms generalEvidenceDoesNotSelectCandidate

end MadhyamakaReading.Ch09V02
