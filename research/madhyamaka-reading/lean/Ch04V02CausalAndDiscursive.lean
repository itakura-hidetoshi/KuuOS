/-!
# MMK 4.2 — scoped causal and discursive roles (synthetic)
The types do not formalize rūpa, asaṃskṛta, or Nāgārjuna's doctrine.
An explicit coverage hypothesis is not derived from a failed search.
-/
namespace MadhyamakaReading.Ch04V02

def Causeless {C E : Type} (produces : C → E → Prop) (e : E) : Prop :=
  ∀ c, ¬ produces c e

theorem absentWithinScope (C E : Type) (produces : C → E → Prop)
    (occurs : E → Prop) (e : E)
    (coverage : occurs e → ∃ c, produces c e)
    (none : Causeless produces e) : ¬ occurs e := by
  intro h
  obtain ⟨c, hc⟩ := coverage h
  exact none c hc

theorem namedExclusionNeedsExhaustivity (C E : Type) (produces : C → E → Prop)
    (e : E) (c₀ : C)
    (covers : ∀ c, produces c e → c = c₀)
    (excluded : ¬ produces c₀ e) : Causeless produces e := by
  intro c hc
  have h := covers c hc
  cases h
  exact excluded hc

theorem verifiedExclusionFromCompleteObservation
    (C E : Type) (produces seen : C → E → Prop) (e : E)
    (complete : ∀ c, produces c e → seen c e)
    (notSeen : ∀ c, ¬ seen c e) : Causeless produces e := by
  intro c hc
  exact notSeen c (complete c hc)

inductive Route where
  | named
  | other

def actual : Route → Unit → Prop
  | .named, _ => False
  | .other, _ => True

def noTrace (_ : Route) (_ : Unit) : Prop := False

def tells (_ : Unit) (_ : Unit) : Prop := True

theorem oneRouteExcludedAndTargetStillCaused :
    (¬ actual .named ()) ∧ (∃ c, actual c ()) :=
  ⟨fun h => h, ⟨.other, True.intro⟩⟩

theorem noSearchHitDoesNotExcludeActualCause :
    (∀ c, ¬ noTrace c ()) ∧ (∃ c, actual c ()) :=
  ⟨fun _ h => h, ⟨.other, True.intro⟩⟩

theorem sameReportCanAccompanyDistinctEffectStates :
    ∃ occursA occursB : Unit → Prop,
      tells () () ∧ occursA () ∧ ¬ occursB () :=
  ⟨fun _ => True, fun _ => False, True.intro, True.intro, fun h => h⟩

theorem reliableReportSupportsOccurrenceWithoutIdentifyingCause
    (R C E : Type) (reports : R → E → Prop) (produces : C → E → Prop)
    (occurs : E → Prop) (r : R) (e : E) (named : C)
    (sound : reports r e → occurs e) (report : reports r e)
    (notNamed : ¬ produces named e) : occurs e ∧ ¬ produces named e :=
  ⟨sound report, notNamed⟩

def mirror : Route → Unit → Prop
  | .named, _ => True
  | .other, _ => False

-- The same report is sound for occurrence in both models; the named cause differs.
theorem soundOccurrenceReportLeavesAttributionOpen :
    ∃ occurs : Unit → Prop,
      (∀ e, tells () e → occurs e) ∧ tells () () ∧
      (occurs () → ∃ c, actual c ()) ∧
      (occurs () → ∃ c, mirror c ()) ∧
      (¬ actual .named ()) ∧ mirror .named () :=
  ⟨fun _ => True, fun _ _ => True.intro, True.intro,
    fun _ => ⟨.other, True.intro⟩, fun _ => ⟨.named, True.intro⟩,
    fun h => h, True.intro⟩

#print axioms absentWithinScope
#print axioms namedExclusionNeedsExhaustivity
#print axioms verifiedExclusionFromCompleteObservation
#print axioms oneRouteExcludedAndTargetStillCaused
#print axioms noSearchHitDoesNotExcludeActualCause
#print axioms sameReportCanAccompanyDistinctEffectStates
#print axioms reliableReportSupportsOccurrenceWithoutIdentifyingCause

#print axioms soundOccurrenceReportLeavesAttributionOpen

end MadhyamakaReading.Ch04V02
