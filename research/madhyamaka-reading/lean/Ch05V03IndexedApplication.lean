/- Synthetic checks for MMK 5.3, not a proof of the text's ontology. -/
namespace Madhyamaka.Ch05V03

inductive Mark where
  | a | b

structure Transition where
  prior : Mark → Prop
  later : Mark → Prop
  observed : Mark → Prop

def Fresh (s : Transition) (m : Mark) : Prop := ¬ s.prior m ∧ s.later m

theorem establishedNotFresh (s : Transition) (m : Mark) (old : s.prior m) :
    ¬ Fresh s m := fun h => h.1 old

theorem confirmedNotNecessarilyFresh (s : Transition) (m : Mark)
    (old : s.prior m) (newReading : s.observed m) : s.observed m ∧ ¬ Fresh s m :=
  ⟨newReading, establishedNotFresh s m old⟩

def addition : Transition := ⟨fun m => m = .a, fun _ => True, fun _ => False⟩

theorem hasMarkAndAddsAnother : addition.prior .a ∧ addition.later .a ∧ Fresh addition .b :=
  ⟨rfl, True.intro, (by intro h; cases h), True.intro⟩

theorem otherMarkBlockedOnlyUnderGivenConditions (s : Transition)
    (persists : s.prior .a → s.later .a)
    (exclusive : s.later .a → ¬ s.later .b)
    (old : s.prior .a) : ¬ Fresh s .b :=
  fun h => exclusive (persists old) h.2

def replacement : Transition := ⟨fun m => m = .a, fun m => m = .b, fun _ => False⟩

theorem exclusivityAllowsReplacement :
    replacement.prior .a ∧ (replacement.later .a → ¬ replacement.later .b) ∧
    Fresh replacement .b := by
  refine ⟨rfl, ?_, (by intro h; cases h), rfl⟩
  intro h
  cases h

theorem noThirdOutsideComplement (p : Prop) :
    ¬ (¬ p ∧ ¬ (¬ p)) := by
  intro h
  exact h.2 h.1

inductive Reading where
  | positive | negative | missing | conflicting

def witnessed (s : Transition) (m : Mark) : Prop := s.observed m

theorem missingNotNegative : ¬ witnessed addition .a ∧ addition.prior .a :=
  ⟨fun h => h, rfl⟩

theorem noFreshWithoutLaterBearer {B : Prop} (s : Transition) (m : Mark)
    (needs : s.later m → B) (absent : ¬ B) : ¬ Fresh s m :=
  fun h => absent (needs h.2)

def startsNow : Transition := ⟨fun _ => False, fun m => m = .a, fun _ => False⟩

theorem firstMarkAndLaterBearerCompatible :
    (∀ m, ¬ startsNow.prior m) ∧ Fresh startsNow .a ∧
    (∀ m, startsNow.later m → True) :=
  ⟨fun _ h => h, ⟨fun h => h, rfl⟩, fun _ _ => True.intro⟩

/-- Coverage does not itself discharge either branch of an exclusion. -/
theorem exclusionFromBranches (p act : Prop) (cover : p ∨ ¬ p)
    (positive : p → ¬ act) (negative : ¬ p → ¬ act) : ¬ act := by
  cases cover with
  | inl h => exact positive h
  | inr h => exact negative h

theorem coverageAloneDoesNotBlock :
    (addition.prior .b ∨ ¬ addition.prior .b) ∧ Fresh addition .b :=
  ⟨Or.inr hasMarkAndAddsAnother.2.2.1, hasMarkAndAddsAnother.2.2⟩

def projectReading (knownPositive knownNegative : Bool) : Reading :=
  match knownPositive with
  | false => match knownNegative with
    | false => .missing
    | true => .negative
  | true => match knownNegative with
    | false => .positive
    | true => .conflicting

theorem noRecordNotNegative : projectReading false false ≠ .negative := by
  intro h
  cases h

theorem conflictNotNoData : projectReading true true ≠ .missing := by
  intro h
  cases h

/-- Apply the two hypotheses at the same subject and context, not across a seam. -/
theorem indexedExclusion {X C T : Type} (has : X → C → T → Mark → Prop)
    (x : X) (c : C) (before after : T) (existing incoming : Mark)
    (keep : has x c before existing → has x c after existing)
    (excludes : has x c after existing → ¬ has x c after incoming)
    (prior : has x c before existing) : ¬ has x c after incoming := excludes (keep prior)

def hasTrigger (m : Mark) : Prop := m = .b

def enabledAddition (m : Mark) : Prop := Fresh addition m ∧ hasTrigger m

theorem specificPriorAbsenceCanHaveTrigger :
    addition.prior .a ∧ ¬ addition.prior .b ∧ enabledAddition .b :=
  ⟨rfl, hasMarkAndAddsAnother.2.2.1, hasMarkAndAddsAnother.2.2, rfl⟩

end Madhyamaka.Ch05V03

#print axioms Madhyamaka.Ch05V03.establishedNotFresh
#print axioms Madhyamaka.Ch05V03.confirmedNotNecessarilyFresh
#print axioms Madhyamaka.Ch05V03.hasMarkAndAddsAnother
#print axioms Madhyamaka.Ch05V03.otherMarkBlockedOnlyUnderGivenConditions
#print axioms Madhyamaka.Ch05V03.exclusivityAllowsReplacement
#print axioms Madhyamaka.Ch05V03.noThirdOutsideComplement
#print axioms Madhyamaka.Ch05V03.missingNotNegative
#print axioms Madhyamaka.Ch05V03.noFreshWithoutLaterBearer
#print axioms Madhyamaka.Ch05V03.firstMarkAndLaterBearerCompatible
#print axioms Madhyamaka.Ch05V03.exclusionFromBranches
#print axioms Madhyamaka.Ch05V03.coverageAloneDoesNotBlock
#print axioms Madhyamaka.Ch05V03.noRecordNotNegative
#print axioms Madhyamaka.Ch05V03.conflictNotNoData
#print axioms Madhyamaka.Ch05V03.indexedExclusion
#print axioms Madhyamaka.Ch05V03.specificPriorAbsenceCanHaveTrigger
