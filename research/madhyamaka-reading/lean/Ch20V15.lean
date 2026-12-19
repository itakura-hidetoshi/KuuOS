-- MMK 20.15: synthetic separation, not a proof of the verse.
namespace MMK.Ch20V15

theorem noFreshByPriorMeeting {Meeting Prior Fresh : Prop}
    (need : Fresh → Meeting) (present : Meeting → Prior)
    (novel : Fresh → ¬ Prior) : ¬ Fresh :=
  fun h => novel h (present (need h))

theorem noFreshWithoutMeeting {Meeting Fresh : Prop}
    (need : Fresh → Meeting) (absent : ¬ Meeting) : ¬ Fresh :=
  fun h => absent (need h)

theorem noFreshWithPrior {Meeting Prior Fresh : Prop}
    (present : Meeting → Prior) (novel : Fresh → ¬ Prior)
    (meet : Meeting) : ¬ Fresh :=
  fun h => novel h (present meet)

inductive Tick where | before | after

def inputA : Tick → Bool | .before => true | .after => false
def inputB : Tick → Bool | .before => true | .after => false
def fruit : Tick → Bool | .before => false | .after => inputA .before && inputB .before

def coPresent (t : Tick) : Bool := inputA t && fruit t

theorem jointlyEnabled : (inputA .before && inputB .before) = true := rfl
theorem freshFruit : fruit .before = false ∧ fruit .after = true := ⟨rfl, rfl⟩
theorem noCoPresence : ∀ t, coPresent t = false := by
  intro t
  cases t <;> rfl

theorem lossOfEitherInput :
    (false && inputB .before) = false ∧ (inputA .before && false) = false := ⟨rfl, rfl⟩

-- Another trace: the cause remains available at the fruit's first appearance.
def retainedCause (_ : Tick) : Bool := true

def boundaryMeeting (t : Tick) : Bool := retainedCause t && fruit t

theorem firstFruitWithBoundaryMeeting :
    boundaryMeeting .before = false ∧ boundaryMeeting .after = true ∧
    fruit .before = false ∧ fruit .after = true := ⟨rfl, rfl, rfl, rfl⟩

theorem boundaryMeetingNotPrior :
    ¬ (boundaryMeeting .after = true → fruit .before = true) := by
  intro h
  have bad : false = true := h rfl
  cases bad

-- A missed observation is not a verified negative.
inductive Status where | unknown | absentChecked | presentChecked

def decode : Status → Option Bool
  | .unknown => none
  | .absentChecked => some false
  | .presentChecked => some true

theorem unknownNotNegative : decode .unknown ≠ some false := by
  intro h
  cases h

theorem onlyCheckedNegative (s : Status) (h : decode s = some false) :
    s = .absentChecked := by
  cases s <;> cases h <;> rfl

#print axioms noFreshByPriorMeeting
#print axioms noFreshWithoutMeeting
#print axioms noFreshWithPrior
#print axioms jointlyEnabled
#print axioms freshFruit
#print axioms noCoPresence
#print axioms lossOfEitherInput
#print axioms firstFruitWithBoundaryMeeting
#print axioms boundaryMeetingNotPrior
#print axioms unknownNotNegative
#print axioms onlyCheckedNegative
end MMK.Ch20V15
