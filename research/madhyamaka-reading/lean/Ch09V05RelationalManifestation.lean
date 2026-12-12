/- Synthetic distinctions for MMK 9.5; not a proof of the verse. -/
namespace Madhyamaka.Ch09V05

structure PairKey where
  scope : Nat
  subject : Nat
  datum : Nat

structure LocalLink (Ground : PairKey → Prop) (k : PairKey) : Prop where
  ground : Ground k

def IdentifiesSubject (G : PairKey → Prop) (k : PairKey) := LocalLink G k
def IdentifiesDatum (G : PairKey → Prop) (k : PairKey) := LocalLink G k

theorem viewsFromOneGround {G : PairKey → Prop} {k : PairKey}
    (h : G k) : IdentifiesSubject G k ∧ IdentifiesDatum G k :=
  ⟨⟨h⟩, ⟨h⟩⟩

-- Synthetic recorded links, not claims about actual persons or objects.
def Ground0 (k : PairKey) : Prop :=
  (k.scope = 0 ∧ k.subject = 1 ∧ k.datum = 2) ∨
  (k.scope = 1 ∧ k.subject = 1 ∧ k.datum = 3)

theorem crossScopeNotJoint :
    IdentifiesSubject Ground0 ⟨0, 1, 2⟩ ∧
      IdentifiesDatum Ground0 ⟨1, 1, 3⟩ ∧
      ¬ IdentifiesDatum Ground0 ⟨0, 1, 3⟩ := by
  refine ⟨⟨Or.inl ⟨rfl, rfl, rfl⟩⟩, ⟨Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro h
  rcases h.ground with h0 | h1
  · exact (by decide : (3 : Nat) ≠ 2) h0.2.2
  · exact Nat.noConfusion h1.1

def DirectedProcess (edge : Nat → Nat → Prop) (x y : Nat) :=
  edge x y ∧ x < y

theorem viewsAndAsymmetricProcess :
    (IdentifiesSubject Ground0 ⟨0, 1, 2⟩ ∧
      IdentifiesDatum Ground0 ⟨0, 1, 2⟩) ∧
      DirectedProcess (fun _ _ => True) 1 2 ∧
      ¬ DirectedProcess (fun _ _ => True) 2 1 := by
  refine ⟨viewsFromOneGround (Or.inl ⟨rfl, rfl, rfl⟩), ⟨True.intro, by decide⟩, ?_⟩
  intro h
  exact (by decide : ¬ 2 < 1) h.2


def Taker (G : PairKey → Prop) (s p : Nat) :=
  ∃ d, G ⟨s, p, d⟩

def Taken (G : PairKey → Prop) (s d : Nat) :=
  ∃ p, G ⟨s, p, d⟩

def SameScopeGround (k : PairKey) : Prop :=
  (k.scope = 0 ∧ k.subject = 1 ∧ k.datum = 2) ∨
  (k.scope = 0 ∧ k.subject = 4 ∧ k.datum = 3)

theorem sameScopeNotSamePair :
    Taker SameScopeGround 0 1 ∧ Taken SameScopeGround 0 3 ∧
      ¬ SameScopeGround ⟨0, 1, 3⟩ := by
  refine ⟨⟨2, Or.inl ⟨rfl, rfl, rfl⟩⟩, ⟨4, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro h
  rcases h with h0 | h1
  · exact (by decide : (3 : Nat) ≠ 2) h0.2.2
  · exact (by decide : (1 : Nat) ≠ 4) h1.2.1

def SingleRecord (r : Nat) : Prop := r = 7

def RecordSupports (r : Nat) (k : PairKey) : Prop :=
  SingleRecord r ∧ Ground0 k

def TwoDistinctRecords (E : Nat → Prop) : Prop :=
  ∃ r t, E r ∧ E t ∧ r ≠ t

theorem twoViewsNotTwoRecords :
    (IdentifiesSubject Ground0 ⟨0, 1, 2⟩ ∧
      IdentifiesDatum Ground0 ⟨0, 1, 2⟩) ∧
      RecordSupports 7 ⟨0, 1, 2⟩ ∧ ¬ TwoDistinctRecords SingleRecord := by
  have h : RecordSupports 7 ⟨0, 1, 2⟩ := ⟨rfl, Or.inl ⟨rfl, rfl, rfl⟩⟩
  refine ⟨viewsFromOneGround h.2, h, ?_⟩
  rintro ⟨r, t, hr, ht, hne⟩
  exact hne (hr.trans ht.symm)

def Seed (n : Nat) : Prop := n = 0 ∨ n = 1

def Sprout (n : Nat) : Prop := n = 2

def SproutCause (s t : Nat) : Prop := s = 1 ∧ t = 2

theorem sproutDoesNotIdentifyAnyCandidate :
    Sprout 2 ∧ Seed 0 ∧ SproutCause 1 2 ∧ ¬ SproutCause 0 2 := by
  exact ⟨rfl, Or.inl rfl, ⟨rfl, rfl⟩, fun h => Nat.noConfusion h.1⟩

theorem seedWithoutSproutingRole : Seed 0 ∧ ¬ (∃ t, SproutCause 0 t) := by
  exact ⟨Or.inl rfl, fun ⟨_, h⟩ => Nat.noConfusion h.1⟩

def OtherSupport (s d : Nat) : Prop := s = 0 ∧ d = 3

theorem lackOfThisPairNotLackOfAllSupport :
    ¬ SameScopeGround ⟨0, 1, 3⟩ ∧ Taken SameScopeGround 0 3 ∧
      OtherSupport 0 3 :=
  ⟨sameScopeNotSamePair.2.2, sameScopeNotSamePair.2.1, ⟨rfl, rfl⟩⟩

end Madhyamaka.Ch09V05

#print axioms Madhyamaka.Ch09V05.viewsFromOneGround
#print axioms Madhyamaka.Ch09V05.crossScopeNotJoint
#print axioms Madhyamaka.Ch09V05.viewsAndAsymmetricProcess
#print axioms Madhyamaka.Ch09V05.sameScopeNotSamePair
#print axioms Madhyamaka.Ch09V05.twoViewsNotTwoRecords
#print axioms Madhyamaka.Ch09V05.sproutDoesNotIdentifyAnyCandidate
#print axioms Madhyamaka.Ch09V05.seedWithoutSproutingRole
#print axioms Madhyamaka.Ch09V05.lackOfThisPairNotLackOfAllSupport
