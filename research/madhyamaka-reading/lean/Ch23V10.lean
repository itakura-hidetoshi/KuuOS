import Lean
namespace Ch23V10

-- A strict relation is not a unary intrinsic classification.
theorem noUnaryReduction {X : Type} (R : X → X → Prop)
    (irrefl : ∀ x, ¬ R x x) {a b : X} (hab : R a b) :
    ¬ ∃ P : X → Prop, ∀ x y, R x y ↔ P x := by
  rintro ⟨P, h⟩
  exact irrefl a ((h a a).mpr ((h a b).mp hab))

theorem partnerFixed {X : Type} (R : X → X → Prop) (b : X) :
    ∃ P : X → Prop, ∀ x, R x b ↔ P x :=
  ⟨fun x => R x b, fun _ => Iff.rfl⟩

theorem asymmetricRoles {X : Type} (R : X → X → Prop)
    (asymm : ∀ x y, R x y → ¬ R y x) {a b : X} (hab : R a b) :
    ¬ R b a := asymm a b hab


theorem middleHasBothRoles {X : Type} (R : X → X → Prop)
    {a b c : X} (hab : R a b) (hbc : R b c) :
    (∃ x, R x b) ∧ (∃ y, R b y) := ⟨⟨a, hab⟩, ⟨c, hbc⟩⟩

theorem noExclusiveUnaryRoles {X : Type} (R : X → X → Prop)
    {a b c : X} (hab : R a b) (hbc : R b c) :
    ¬ ∃ P : X → Prop, (∀ x y, R x y → P x ∧ ¬ P y) := by
  rintro ⟨P, h⟩
  exact (h a b hab).2 (h b c hbc).1

theorem mutualImplicationDoesNotForceNeither :
    ∃ P Q : Prop, (P ↔ Q) ∧ P ∧ Q :=
  ⟨True, True, Iff.rfl, trivial, trivial⟩

theorem mutualImplicationDoesNotForceEither :
    ∃ P Q : Prop, (P ↔ Q) ∧ ¬ P ∧ ¬ Q :=
  ⟨False, False, Iff.rfl, id, id⟩

theorem noIndependentWitnessTransfer {P Q : Prop}
    (h : P → Q) (hn : ¬ Q) : ¬ P := fun hp => hn (h hp)

inductive Side where
  | low | tie | high | incomparable
  deriving DecidableEq, Repr

def swap : Side → Side
  | .low => .high
  | .high => .low
  | .tie => .tie
  | .incomparable => .incomparable

def cmp (a b : Nat) : Side :=
  if a < b then .low else if b < a then .high else .tie

theorem swapTwice (s : Side) : swap (swap s) = s := by cases s <;> rfl

theorem cmpSwap (a b : Nat) : cmp b a = swap (cmp a b) := by
  unfold cmp
  split <;> split <;> simp_all [swap] <;> omega

theorem cmpEqual (a b : Nat) : cmp a b = .tie ↔ a = b := by
  unfold cmp
  by_cases h : a < b <;> by_cases g : b < a <;> simp [h, g] <;> omega

theorem middleValueChanges : cmp 1 0 = .high ∧ cmp 1 2 = .low := by decide

theorem noUnaryComparator : ¬ ∃ f : Nat → Side, ∀ a b, cmp a b = f a := by
  rintro ⟨f, h⟩
  have h1 := h 1 0
  have h2 := h 1 2
  have hc : cmp 1 0 = cmp 1 2 := h1.trans h2.symm
  contradiction

-- Product order: both coordinates are required.
def lePair (a b : Nat × Nat) : Prop := a.1 ≤ b.1 ∧ a.2 ≤ b.2
instance (a b : Nat × Nat) : Decidable (lePair a b) := by
  unfold lePair
  infer_instance

def cmpPair (a b : Nat × Nat) : Side :=
  if lePair a b then
    if lePair b a then .tie else .low
  else if lePair b a then .high else .incomparable

theorem lePairTrans {a b c : Nat × Nat} (h : lePair a b) (g : lePair b c) :
    lePair a c := ⟨Nat.le_trans h.1 g.1, Nat.le_trans h.2 g.2⟩

theorem lePairAntisymm {a b : Nat × Nat} (h : lePair a b) (g : lePair b a) :
    a = b := Prod.ext (Nat.le_antisymm h.1 g.1) (Nat.le_antisymm h.2 g.2)

theorem pairSwap (a b : Nat × Nat) : cmpPair b a = swap (cmpPair a b) := by
  unfold cmpPair
  by_cases h : lePair a b <;> by_cases g : lePair b a <;> simp [h, g, swap]

theorem pairTie (a b : Nat × Nat) : cmpPair a b = .tie ↔ a = b := by
  constructor
  · intro h
    unfold cmpPair at h
    split at h
    next hab =>
      split at h
      next hba => exact lePairAntisymm hab hba
      next => contradiction
    next =>
      split at h <;> contradiction
  · rintro rfl
    simp [cmpPair, lePair]

theorem incomparabilityWitness : cmpPair (0,1) (1,0) = .incomparable := by decide

def observe (window : Bool) (a b : Nat × Nat) : Option Side :=
  if window then some (cmpPair a b) else none

theorem unobservedNotIncomparable :
    observe false (0,1) (1,0) ≠ observe true (0,1) (1,0) := by decide

theorem sameMissingDifferentRelations :
    observe false (0,0) (1,1) = observe false (0,1) (1,0) ∧
    cmpPair (0,0) (1,1) ≠ cmpPair (0,1) (1,0) := by decide

theorem observedTieDistinctFromMissing :
    observe true (1,1) (1,1) ≠ observe false (1,1) (1,1) := by decide

theorem noDecoderOfMissing :
    ¬ ∃ f : Option Side → Side, ∀ w a b, f (observe w a b) = cmpPair a b := by
  rintro ⟨f, h⟩
  have h1 := h false (0,0) (1,1)
  have h2 := h false (0,1) (1,0)
  have hc : cmpPair (0,0) (1,1) = cmpPair (0,1) (1,0) :=
    h1.symm.trans h2
  contradiction

theorem observedRecovers (a b : Nat × Nat) : observe true a b = some (cmpPair a b) := rfl

-- Semantic converse is not a reversed causal arrow.
def longRelative (a b : Nat) : Prop := b < a
def shortRelative (a b : Nat) : Prop := a < b
theorem designationConverse (a b : Nat) :
    longRelative a b ↔ shortRelative b a := Iff.rfl

def causalEdge (a b : Nat) : Prop := b = a + 1
theorem converseDoesNotReverseCausation :
    (longRelative 1 0 ↔ shortRelative 0 1) ∧
    causalEdge 0 1 ∧ ¬ causalEdge 1 0 := by
  unfold longRelative shortRelative causalEdge
  decide

theorem unaryFactorIff {X : Type} (R : X → X → Prop) :
    (∃ P : X → Prop, ∀ x y, R x y ↔ P x) ↔
    (∀ x y z, R x y ↔ R x z) := by
  constructor
  · rintro ⟨P, h⟩ x y z
    exact (h x y).trans (h x z).symm
  · intro h
    exact ⟨fun x => R x x, fun x y => h x y x⟩

theorem sameMetricDifferentObjects :
    let x : Nat × Bool := (1, false)
    let y : Nat × Bool := (1, true)
    cmp x.1 y.1 = .tie ∧ x ≠ y := by decide

theorem notLessDoesNotImplyGreater :
    cmpPair (0,1) (1,0) ≠ .low ∧ cmpPair (0,1) (1,0) ≠ .high := by decide

end Ch23V10
#eval Lean.versionString
#print axioms Ch23V10.noUnaryReduction
#print axioms Ch23V10.partnerFixed
#print axioms Ch23V10.asymmetricRoles
#print axioms Ch23V10.middleHasBothRoles
#print axioms Ch23V10.noExclusiveUnaryRoles
#print axioms Ch23V10.mutualImplicationDoesNotForceNeither
#print axioms Ch23V10.mutualImplicationDoesNotForceEither
#print axioms Ch23V10.noIndependentWitnessTransfer
#print axioms Ch23V10.swapTwice
#print axioms Ch23V10.cmpSwap
#print axioms Ch23V10.cmpEqual
#print axioms Ch23V10.middleValueChanges
#print axioms Ch23V10.noUnaryComparator
#print axioms Ch23V10.lePairTrans
#print axioms Ch23V10.lePairAntisymm
#print axioms Ch23V10.pairSwap
#print axioms Ch23V10.pairTie
#print axioms Ch23V10.incomparabilityWitness
#print axioms Ch23V10.unobservedNotIncomparable
#print axioms Ch23V10.sameMissingDifferentRelations
#print axioms Ch23V10.observedTieDistinctFromMissing
#print axioms Ch23V10.noDecoderOfMissing
#print axioms Ch23V10.observedRecovers
#print axioms Ch23V10.designationConverse
#print axioms Ch23V10.converseDoesNotReverseCausation
#print axioms Ch23V10.unaryFactorIff
#print axioms Ch23V10.sameMetricDifferentObjects
#print axioms Ch23V10.notLessDoesNotImplyGreater
