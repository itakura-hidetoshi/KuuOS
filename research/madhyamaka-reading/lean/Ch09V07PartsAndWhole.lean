/- Synthetic checks for MMK 9.7; not a proof of the verse. -/
namespace Madhyamaka.Ch09V07

def Joint (organ contact object : Bool) : Prop :=
  organ = true ∧ contact = true ∧ object = true

def OrganThinks (_ : Bool) : Prop := False

def Record (_separate : Bool) (o c d : Bool) : Prop := Joint o c d

theorem jointWithoutThinkingPart : ¬ OrganThinks true ∧
    Record false true true true ∧ ¬ Record false true false true := by
  exact ⟨id, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

theorem sameRecordBothHypotheses (o c d : Bool) :
    Record true o c d ↔ Record false o c d := Iff.rfl

def Earlier (s : Nat) (event : Bool) := s < (if event then 2 else 0)

theorem notBeforeAllAllowsBeforeSome :
    (¬ ∀ event, Earlier 1 event) ∧ (∃ event, Earlier 1 event) := by
  refine ⟨?_, ⟨true, by change 1 < 2; decide⟩⟩
  intro h
  exact (by decide : ¬ 1 < 0) (h false)

universe u

theorem noneFromCertifiedBridge {P : Type u} {whole : Prop}
    {part : P → Prop} (h : ∀ p, part p → whole) (hn : ¬ whole) :
    ∀ p, ¬ part p :=
  fun p hp => hn (h p hp)

theorem fixedCandidateNoUniversal {P : Type u} {r : P → Prop}
    (h : ¬ ∀ p, r p) (hall : ∀ p, r p) : False := h hall

-- A fixed constitutive scope, not the region or a changing forest.
def FixedForest (present : Bool → Nat → Prop) (t : Nat) :=
  ∀ tree, present tree t

theorem fixedForestNeedsThisTree {present : Bool → Nat → Prop}
    {t : Nat} {tree : Bool} (missing : ¬ present tree t) :
    ¬ FixedForest present t := fun h => missing (h tree)

-- The two observations must refer to the same production conditions.
def Oil (conditions sample : Bool) := conditions = true ∧ sample = true

theorem changingConditionsBlocksTransfer :
    (∀ sample, ¬ Oil false sample) ∧ Oil true true := by
  exact ⟨fun _ h => Bool.noConfusion h.1, ⟨rfl, rfl⟩⟩

-- A group test that ignores a working member is not such a bridge.
theorem failedTestDoesNotRuleOutMember :
    (¬ Joint true false true) ∧ Joint true true true :=
  ⟨fun h => Bool.noConfusion h.2.1, ⟨rfl, rfl, rfl⟩⟩

-- These extra fields are stipulated, not recovered from a response.
def Perception (resp awareness : Bool) : Prop :=
  resp = true ∧ awareness = true

def Attributed (resp awareness link : Bool) : Prop :=
  Perception resp awareness ∧ link = true

theorem responsePerceptionAttributionSeparate :
    Record false true true true ∧ ¬ Perception true false ∧
      Perception true true ∧ ¬ Attributed true true false := by
  exact ⟨⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2,
    ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

end Madhyamaka.Ch09V07

#print axioms Madhyamaka.Ch09V07.jointWithoutThinkingPart
#print axioms Madhyamaka.Ch09V07.sameRecordBothHypotheses
#print axioms Madhyamaka.Ch09V07.notBeforeAllAllowsBeforeSome
#print axioms Madhyamaka.Ch09V07.noneFromCertifiedBridge
#print axioms Madhyamaka.Ch09V07.fixedCandidateNoUniversal
#print axioms Madhyamaka.Ch09V07.fixedForestNeedsThisTree
#print axioms Madhyamaka.Ch09V07.changingConditionsBlocksTransfer
#print axioms Madhyamaka.Ch09V07.failedTestDoesNotRuleOutMember
#print axioms Madhyamaka.Ch09V07.responsePerceptionAttributionSeparate
