import Init

namespace Madhyamaka.Ch02V02

/-- A derived display adds no distinguishing power to its source. -/
theorem derivedPairNoRefinement {W A B : Type} (obs : W → A) (label : A → B)
    (x y : W) :
    (obs x, label (obs x)) = (obs y, label (obs y)) ↔ obs x = obs y := by
  constructor
  · exact fun h => congrArg Prod.fst h
  · intro h
    rw [h]

structure Window where
  flash : Bool
  beforePos : Nat
  afterPos : Nat

def view (w : Window) : Bool := w.flash

def word (b : Bool) : String := if b then "motion-tag" else "no-tag"

def changed (w : Window) : Prop := w.beforePos ≠ w.afterPos

def moved : Window := ⟨true, 0, 1⟩
def still : Window := ⟨true, 0, 0⟩

theorem sameTagCanHideDifference :
    (view moved, word (view moved)) = (view still, word (view still)) ∧
      changed moved ∧ ¬ changed still := by
  exact ⟨rfl, (show 0 ≠ 1 by decide), fun h => h rfl⟩

theorem noDisplayOnlyClassifier :
    ¬ ∃ judge : Bool × String → Prop,
      ∀ w : Window, judge (view w, word (view w)) ↔ changed w := by
  intro h
  obtain ⟨judge, hj⟩ := h
  obtain ⟨he, yes, no⟩ := sameTagCanHideDifference
  have hm := (hj moved).mpr yes
  rw [he] at hm
  exact no ((hj still).mp hm)

structure Key where
  target : Nat
  slot : Nat
  deriving DecidableEq

structure Record where
  key : Key
  beforePos : Nat
  afterPos : Nat

def accept (expected : Key) (r : Record) : Option (Nat × Nat) :=
  if r.key = expected then some (r.beforePos, r.afterPos) else none

theorem mismatchDoesNotSupplyPositions (k : Key) (r : Record)
    (h : r.key ≠ k) : accept k r = none := by
  unfold accept
  split
  · next he => exact False.elim (h he)
  · rfl

theorem matchedAccurateRecordClassifiesChange (k : Key) (r : Record) (w : Window)
    (hk : r.key = k) (hb : r.beforePos = w.beforePos) (ha : r.afterPos = w.afterPos) :
    (∃ a b : Nat, accept k r = some (a, b) ∧ a ≠ b) ↔ changed w := by
  have hv : accept k r = some (w.beforePos, w.afterPos) := by
    unfold accept
    split
    · rw [hb, ha]
    · next hn => exact False.elim (hn hk)
  constructor
  · intro h
    obtain ⟨a, b, he, hn⟩ := h
    have hp := Option.some.inj (hv.symm.trans he)
    have h1 := congrArg Prod.fst hp
    have h2 := congrArg Prod.snd hp
    change w.beforePos ≠ w.afterPos
    exact fun e => hn (h1.symm.trans (e.trans h2))
  · intro hc
    exact ⟨w.beforePos, w.afterPos, hv, hc⟩

/-- A scope match alone is not calibration or a guarantee of accuracy. -/
theorem matchingKeyCanStillMisreport :
    accept ⟨3, 7⟩ ⟨⟨3, 7⟩, 0, 1⟩ = some (0, 1) ∧ ¬ changed still := by
  constructor
  · rfl
  · exact fun h => h rfl

/-- Body activity is not the same as displacement in a chosen window. -/
structure ActivityCase where
  bodyActive : Bool
  window : Window

def walking : ActivityCase := ⟨true, moved⟩
def steppingInPlace : ActivityCase := ⟨true, still⟩
def carried : ActivityCase := ⟨false, moved⟩

theorem genuineActivityDoesNotDetermineDisplacement :
    walking.bodyActive = true ∧ steppingInPlace.bodyActive = true ∧
      changed walking.window ∧ ¬ changed steppingInPlace.window := by
  exact ⟨rfl, rfl, (show 0 ≠ 1 by decide), fun h => h rfl⟩

theorem displacementNeedNotBeOwnActivity :
    carried.bodyActive = false ∧ changed carried.window := by
  exact ⟨rfl, (show 0 ≠ 1 by decide)⟩

#print axioms genuineActivityDoesNotDetermineDisplacement
#print axioms displacementNeedNotBeOwnActivity
#print axioms matchingKeyCanStillMisreport
#print axioms derivedPairNoRefinement
#print axioms sameTagCanHideDifference
#print axioms noDisplayOnlyClassifier
#print axioms mismatchDoesNotSupplyPositions
#print axioms matchedAccurateRecordClassifiesChange

end Madhyamaka.Ch02V02
