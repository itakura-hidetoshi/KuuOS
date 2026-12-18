import Mathlib

namespace KuuOS.Madhyamaka.Ch19V01

inductive Event where
  | basis | result
  deriving DecidableEq

def tick : Event → Nat
  | .basis => 0
  | .result => 1

def dependency (a b : Event) : Prop := a = .basis ∧ b = .result

def precedes (a b : Event) : Prop := tick a < tick b

def occursAt (e : Event) (t : Nat) : Prop := tick e = t

/-- Only the earlier event persists for an extra tick in the second world. -/
def presentAt (persists : Bool) (e : Event) (t : Nat) : Prop :=
  occursAt e t ∨ (persists = true ∧ e = .basis ∧ t = 1)

def coPresent (persists : Bool) (a b : Event) (t : Nat) : Prop :=
  presentAt persists a t ∧ presentAt persists b t

def pastAt (e : Event) (reference : Nat) : Prop := tick e < reference
def nowAt (e : Event) (reference : Nat) : Prop := tick e = reference
def futureAt (e : Event) (reference : Nat) : Prop := reference < tick e

/-- Only the added bridge equates occurrence times. -/
theorem clashOfBridge {a b : Event}
    (hd : dependency a b) (ht : precedes a b)
    (bridge : dependency a b → tick a = tick b) : False := by
  have eq : tick a = tick b := bridge hd
  exact (Nat.ne_of_lt ht) eq

theorem historicalWithoutCoPresence :
    dependency .basis .result ∧ precedes .basis .result ∧
      (∀ t, ¬coPresent false .basis .result t) := by
  refine ⟨⟨rfl, rfl⟩, Nat.zero_lt_succ 0, ?_⟩
  intro t h
  rcases h with ⟨ha, hb⟩
  rcases ha with ea | ha
  · rcases hb with eb | hb
    · have he : (0 : Nat) = 1 := ea.trans eb.symm
      cases he
    · cases hb.1
  · cases ha.1

theorem persistenceWithoutSameOccurrence :
    coPresent true .basis .result 1 ∧ precedes .basis .result :=
  ⟨⟨Or.inr ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩, Nat.zero_lt_succ 0⟩

theorem disjointAtOneReference (e : Event) (r : Nat) :
    ¬(pastAt e r ∧ nowAt e r) ∧ ¬(pastAt e r ∧ futureAt e r) ∧
      ¬(nowAt e r ∧ futureAt e r) := by
  refine ⟨?_, ?_, ?_⟩
  · intro ⟨h, he⟩
    exact (Nat.ne_of_lt h) he
  · intro ⟨h, hf⟩
    exact (Nat.lt_asymm h) hf
  · intro ⟨he, hf⟩
    exact (Nat.ne_of_lt hf) he.symm

theorem indexChangesPastLabel :
    futureAt .result 0 ∧ nowAt .result 1 ∧ pastAt .result 2 := by
  exact ⟨Nat.zero_lt_succ 0, rfl, Nat.lt_succ_self 1⟩

end KuuOS.Madhyamaka.Ch19V01

#print axioms KuuOS.Madhyamaka.Ch19V01.clashOfBridge
#print axioms KuuOS.Madhyamaka.Ch19V01.historicalWithoutCoPresence
#print axioms KuuOS.Madhyamaka.Ch19V01.persistenceWithoutSameOccurrence
#print axioms KuuOS.Madhyamaka.Ch19V01.disjointAtOneReference
#print axioms KuuOS.Madhyamaka.Ch19V01.indexChangesPastLabel
