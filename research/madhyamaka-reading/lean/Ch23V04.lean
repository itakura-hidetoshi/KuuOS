import Lean

namespace Madhyamaka.Ch23V04

theorem intrinsicNeedsEstablishedBearer
    {B A : Type} (fixed : B → Prop) (belongs : B → A → Prop)
    (intrinsic : A → Prop)
    (bridge : ∀ a, intrinsic a → ∃ b, fixed b ∧ belongs b a)
    (noFixed : ∀ b, ¬ fixed b) (a : A) : ¬ intrinsic a := by
  intro h
  obtain ⟨b, hb, _⟩ := bridge a h
  exact noFixed b hb

theorem noBearerBlocksAttributedOccurrence
    {B A : Type} (occurs : A → Prop) (belongs : B → A → Prop)
    (bridge : ∀ a, occurs a → ∃ b, belongs b a)
    (a : A) (absent : ∀ b, ¬ belongs b a) : ¬ occurs a := by
  intro h
  obtain ⟨b, hb⟩ := bridge a h
  exact absent b hb

theorem conventionalBelongingWithoutFixed :
    ∃ (fixed : Unit → Prop) (occurs : Unit → Prop)
      (belongs : Unit → Unit → Prop),
      (∀ b, ¬ fixed b) ∧ occurs () ∧ belongs () () := by
  exact ⟨fun _ => False, fun _ => True, fun _ _ => True,
    fun _ h => h, trivial, trivial⟩

theorem occurrenceWithoutBelonging :
    (true = true) ∧ (∀ b : Bool, ¬ (false = true ∧ b = true)) := by
  exact ⟨rfl, fun _ h => Bool.noConfusion h.1⟩

theorem belongingWithoutOccurrence :
    (∃ b : Bool, b = true) ∧ ¬ (false = true) := by
  exact ⟨⟨true, rfl⟩, fun h => Bool.noConfusion h⟩

def localBelongs (context bearer : Bool) : Prop := context = bearer

theorem localUniqueBearer (c : Bool) :
    ∃ b : Bool, localBelongs c b ∧ ∀ d, localBelongs c d → d = b := by
  exact ⟨c, rfl, fun d hd => hd.symm⟩

theorem noConstantBearer : ¬ ∃ b : Bool, ∀ c, localBelongs c b := by
  intro ⟨b, h⟩
  have e : false = true := (h false).trans (h true).symm
  exact Bool.noConfusion e

theorem varyingBearerWithTransport :
    ∃ choose : Bool → Bool, (∀ c, localBelongs c (choose c)) ∧
      (∀ c, choose (!c) = !(choose c)) := by
  exact ⟨id, fun _ => rfl, fun _ => rfl⟩

theorem sharedConditionNotUniqueBearer :
    ∃ (condition : Unit → Prop) (belongs : Bool → Unit → Prop),
      condition () ∧ ∃ b d, b ≠ d ∧ belongs b () ∧ belongs d () := by
  exact ⟨fun _ => True, fun _ _ => True, trivial,
    false, true, fun h => Bool.noConfusion h, trivial, trivial⟩

def coEmerges (condition : Bool) : Bool × Bool := (condition, condition)

theorem coEmergenceWithoutPriorBearer :
    coEmerges false = (false, false) ∧
    coEmerges true = (true, true) ∧ (∀ _ : Bool, ¬ False) := by
  exact ⟨rfl, rfl, fun _ h => h⟩

theorem allOccurrenceAttributionStates (o a : Bool) :
    ∃ (occurs : Unit → Prop) (belongs : Unit → Unit → Prop),
      (occurs () ↔ o = true) ∧
      ((∃ b, belongs b ()) ↔ a = true) := by
  refine ⟨fun _ => o = true, fun _ _ => a = true, Iff.rfl, ?_⟩
  exact ⟨fun ⟨_, h⟩ => h, fun h => ⟨(), h⟩⟩

structure Episode where
  occurs : Bool
  attributed : Bool
  observed : Bool

def received (e : Episode) : Option Bool :=
  if e.observed then some e.attributed else none

theorem missingReceiptDifferentAttribution :
    ∃ x y : Episode, received x = none ∧ received y = none ∧
      x.occurs = y.occurs ∧ x.attributed ≠ y.attributed := by
  exact ⟨⟨true, true, false⟩, ⟨true, false, false⟩,
    rfl, rfl, rfl, fun h => Bool.noConfusion h⟩

theorem positiveReceiptSound (e : Episode) (h : received e = some true) :
    e.observed = true ∧ e.attributed = true := by
  cases e with
  | mk o a v =>
    cases v <;> cases a <;> simp_all [received]

theorem negativeReceiptSound (e : Episode) (h : received e = some false) :
    e.observed = true ∧ e.attributed = false := by
  cases e with
  | mk o a v =>
    cases v <;> cases a <;> simp_all [received]

end Madhyamaka.Ch23V04

#eval Lean.versionString
#print axioms Madhyamaka.Ch23V04.intrinsicNeedsEstablishedBearer
#print axioms Madhyamaka.Ch23V04.noBearerBlocksAttributedOccurrence
#print axioms Madhyamaka.Ch23V04.conventionalBelongingWithoutFixed
#print axioms Madhyamaka.Ch23V04.occurrenceWithoutBelonging
#print axioms Madhyamaka.Ch23V04.belongingWithoutOccurrence
#print axioms Madhyamaka.Ch23V04.localUniqueBearer
#print axioms Madhyamaka.Ch23V04.noConstantBearer
#print axioms Madhyamaka.Ch23V04.varyingBearerWithTransport
#print axioms Madhyamaka.Ch23V04.sharedConditionNotUniqueBearer
#print axioms Madhyamaka.Ch23V04.missingReceiptDifferentAttribution
#print axioms Madhyamaka.Ch23V04.positiveReceiptSound
#print axioms Madhyamaka.Ch23V04.negativeReceiptSound
#print axioms Madhyamaka.Ch23V04.coEmergenceWithoutPriorBearer
#print axioms Madhyamaka.Ch23V04.allOccurrenceAttributionStates
