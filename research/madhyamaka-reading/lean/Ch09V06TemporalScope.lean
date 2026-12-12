/- Synthetic tests for MMK 9.6. Not a proof of the text. -/
namespace Madhyamaka.Ch09V06

universe u v

def Local {E : Type u} {W : Type v} (r : W → E → Prop) : Prop :=
  ∀ e, ∃ w, r w e

def Uniform {E : Type u} {W : Type v} (r : W → E → Prop) : Prop :=
  ∃ w, ∀ e, r w e

theorem fixedWitness {E : Type u} {W : Type v}
    {r : W → E → Prop} (w : W) (h : ∀ e, r w e) : Uniform r :=
  ⟨w, h⟩

theorem localNotUniform : Local (fun w e : Bool => w = e) ∧
    ¬ Uniform (fun w e : Bool => w = e) := by
  refine ⟨fun e => ⟨e, rfl⟩, ?_⟩
  rintro ⟨w, hw⟩
  have h : false = true := (hw false).symm.trans (hw true)
  exact Bool.noConfusion h

def ManifestAt (eventTime observedTime : Nat) : Prop :=
  eventTime = observedTime

theorem atEventNotStrictlyBefore : ManifestAt 2 2 ∧ ¬ 2 < 2 :=
  ⟨rfl, by decide⟩

def Visual (eye object coupled : Bool) : Prop :=
  eye = true ∧ object = true ∧ coupled = true

theorem conditionsAreJoint : Visual true true true ∧
    ¬ Visual true true false ∧ ¬ Visual false true true ∧
    ¬ Visual true false true := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_, ?_, ?_⟩
  · intro h; exact Bool.noConfusion h.2.2
  · intro h; exact Bool.noConfusion h.1
  · intro h; exact Bool.noConfusion h.2.1

-- The full witness contains a subject identifier and a time.
def ScopedPrior (w : Nat × Nat) (e : Bool) : Prop :=
  w.1 = 7 ∧ w.2 = (if e then 1 else 0) ∧ w.2 < (if e then 2 else 1)

theorem sameSubjectNotFixedTime : Local ScopedPrior ∧ ¬ Uniform ScopedPrior := by
  refine ⟨?_, ?_⟩
  · intro e
    cases e
    · exact ⟨(7, 0), rfl, rfl, by decide⟩
    · exact ⟨(7, 1), rfl, rfl, by decide⟩
  · rintro ⟨w, h⟩
    have hf : w.2 = 0 := (h false).2.1
    have ht : w.2 = 1 := (h true).2.1
    exact Nat.noConfusion (hf.symm.trans ht)

-- Earlier existence is a separate predicate, not a recorded role.
def EarlierExists (existsAt : Nat → Prop) (eventTime : Nat) : Prop :=
  ∃ t, t < eventTime ∧ existsAt t

theorem manifestationLeavesEarlierExistenceOpen :
    ManifestAt 2 2 ∧ EarlierExists (fun t => t = 0) 2 ∧
      ¬ EarlierExists (fun t => t = 2) 2 := by
  refine ⟨rfl, ⟨0, by decide, rfl⟩, ?_⟩
  rintro ⟨t, hlt, ht⟩
  exact Nat.lt_irrefl 2 (ht ▸ hlt)

def VisualPrereq (eye object : Bool) : Prop := eye = true ∧ object = true

def VisualEpisode (eye object consciousness : Bool) : Prop :=
  VisualPrereq eye object ∧ consciousness = true

theorem prereqIsNotTheEpisode : VisualPrereq true true ∧
    ¬ VisualEpisode true true false := by
  exact ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

-- Requires an actual earliest event and a shared time order.
theorem beforeEarliestBeforeEvery {E : Type u} (time : E → Nat)
    (first : E) (hmin : ∀ e, time first ≤ time e)
    (t : Nat) (h : t < time first) : ∀ e, t < time e :=
  fun e => Nat.lt_of_lt_of_le h (hmin e)

-- Different roles in two observations do not force different IDs.
def HasRole (p : Nat) (hearing : Bool) (t : Nat) : Prop :=
  p = 7 ∧ t = (if hearing then 2 else 1)

theorem rolesDoNotDividePerson :
    HasRole 7 false 1 ∧ HasRole 7 true 2 ∧
      ¬ HasRole 7 false 2 := by
  exact ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, fun h => (by decide : (2 : Nat) ≠ 1) h.2⟩

-- In this observational model, the hidden premise does not enter the record.
def Observe (_earlier : Bool) (eye object consciousness : Bool) : Prop :=
  VisualEpisode eye object consciousness

theorem priorHypothesesSameObservation (e o c : Bool) :
    Observe true e o c ↔ Observe false e o c :=
  Iff.rfl

end Madhyamaka.Ch09V06

#print axioms Madhyamaka.Ch09V06.fixedWitness
#print axioms Madhyamaka.Ch09V06.localNotUniform
#print axioms Madhyamaka.Ch09V06.atEventNotStrictlyBefore
#print axioms Madhyamaka.Ch09V06.conditionsAreJoint
#print axioms Madhyamaka.Ch09V06.sameSubjectNotFixedTime
#print axioms Madhyamaka.Ch09V06.manifestationLeavesEarlierExistenceOpen
#print axioms Madhyamaka.Ch09V06.prereqIsNotTheEpisode
#print axioms Madhyamaka.Ch09V06.beforeEarliestBeforeEvery
#print axioms Madhyamaka.Ch09V06.rolesDoNotDividePerson
#print axioms Madhyamaka.Ch09V06.priorHypothesesSameObservation
