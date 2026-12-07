namespace KuuOS.Madhyamaka.Ch01V09

inductive Context where
  | left | right | absent
deriving DecidableEq

/-- A scoped lookup table, not a model of the existence of objects. -/
def resolve (c : Context) (t : Nat) : Option Nat :=
  match c with
  | .left => if t == 7 || t == 8 then some 10 else none
  | .right => if t == 7 then some 20 else none
  | .absent => none

theorem sameSignDifferentReference :
    resolve .left 7 = some 10 ∧ resolve .right 7 = some 20 :=
  ⟨rfl, rfl⟩

theorem differentSignsSameReference :
    (7 : Nat) ≠ 8 ∧ resolve .left 7 = resolve .left 8 := by
  constructor
  · decide
  · rfl

theorem sameSignMayRemainUnresolved :
    resolve .left 7 = some 10 ∧ resolve .absent 7 = none :=
  ⟨rfl, rfl⟩

theorem noUnscopedResolver :
    ¬ ∃ f : Nat → Option Nat, ∀ c t, f t = resolve c t := by
  rintro ⟨f, hf⟩
  have h : some (10 : Nat) = some 20 := (hf .left 7).symm.trans (hf .right 7)
  have hn : (10 : Nat) ≠ 20 := by decide
  exact hn (Option.some.inj h)

/-- Availability is an external input to this synthetic example. -/
def available (flag : Bool) (id : Nat) : Bool := flag && (id == 10)

theorem referenceAndAvailabilitySeparate :
    (resolve .left 7 = some 10 ∧ available false 10 = false) ∧
    (resolve .absent 7 = none ∧ available true 10 = true) :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

/-- Recorded input to an inference, not an inferred causal relation. -/
def recordedSource (fromText : Bool) : Option Nat :=
  if fromText then some 10 else none

theorem resolvedReferenceDoesNotDecideUse :
    resolve .left 7 = some 10 ∧ available true 10 = true ∧
    recordedSource true = some 10 ∧ recordedSource false = none :=
  ⟨rfl, rfl, rfl, rfl⟩

#print axioms resolvedReferenceDoesNotDecideUse
#print axioms referenceAndAvailabilitySeparate
#print axioms sameSignDifferentReference
#print axioms differentSignsSameReference
#print axioms sameSignMayRemainUnresolved
#print axioms noUnscopedResolver

end KuuOS.Madhyamaka.Ch01V09
