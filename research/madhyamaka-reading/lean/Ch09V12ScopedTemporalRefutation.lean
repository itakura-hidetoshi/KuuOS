/- A synthetic argument-scope model, not a proof of MMK 9.12 or of karma. -/
namespace Ch09V12

inductive Place where
  | before | withEvent | after

theorem bounded_refutation (p : Place → Prop)
    (hb : ¬ p .before) (hw : ¬ p .withEvent) (ha : ¬ p .after) :
    ¬ ∃ t, p t := by
  rintro ⟨t, h⟩
  cases t with
  | before => exact hb h
  | withEvent => exact hw h
  | after => exact ha h

theorem refutation_needs_coverage {W : Type} (locate : W → Place)
    (candidate : W → Prop) (localClaim : Place → Prop)
    (bridge : ∀ w, candidate w → localClaim (locate w))
    (h : ¬ ∃ t, localClaim t) : ¬ ∃ w, candidate w := by
  rintro ⟨w, hw⟩
  exact h ⟨locate w, bridge w hw⟩

def absentInListedPlaces (_ : Place) : Prop := False

theorem listed_refutations_do_not_cover_unmapped_domain :
    (¬ ∃ t, absentInListedPlaces t) ∧ (∃ w : Option Place, w = none ∧ ∀ t : Place, w ≠ some t) := by
  refine ⟨?_, ⟨none, rfl, by intro t h; cases h⟩⟩
  rintro ⟨_, h⟩
  exact h

theorem a_missing_report_is_not_a_refutation :
    ∃ (report : Place → Option Bool) (p : Place → Prop),
      report .withEvent = none ∧ p .withEvent :=
  ⟨fun _ => none, fun _ => True, rfl, True.intro⟩

theorem temporal_roles_can_coexist_with_no_fixed_hypothesis :
    ∃ (role p : Place → Prop), (∀ t, role t) ∧ ¬ ∃ t, p t := by
  refine ⟨fun _ => True, absentInListedPlaces, (fun _ => True.intro), ?_⟩
  exact bounded_refutation absentInListedPlaces (fun h => h) (fun h => h) (fun h => h)

structure Entry where
  eventId : Nat
  actorLabel : Nat
  sourceEvent : Option Nat
  enabled : Bool

def Carries (a b : Entry) : Prop :=
  a.enabled = true ∧ b.enabled = true ∧ b.sourceEvent = some a.eventId

private def start : Entry := ⟨11, 4, none, true⟩
private def later : Entry := ⟨12, 5, some 11, true⟩
private def sameLabelOnly : Entry := ⟨13, 4, none, true⟩

theorem lineage_link_does_not_require_matching_labels :
    ∃ a b, Carries a b ∧ a.actorLabel ≠ b.actorLabel := by
  refine ⟨start, later, ⟨rfl, rfl, rfl⟩, ?_⟩
  intro h
  change 4 = 5 at h
  exact Nat.noConfusion (Nat.succ.inj (Nat.succ.inj (Nat.succ.inj (Nat.succ.inj h))))

theorem matching_labels_do_not_supply_lineage_link :
    ∃ a b, a.actorLabel = b.actorLabel ∧ ¬ Carries a b := by
  refine ⟨start, sameLabelOnly, rfl, ?_⟩
  intro h
  cases h.2.2


/-- At concerns the same candidate and indexed event in every branch.
The exclusions are separate inputs, not consequences of enumerating Place. -/
theorem exclude_under_scoped_cover {W E : Type} (inScope intrinsic : E → W → Prop)
    (atPlace : E → W → Place → Prop)
    (cover : ∀ e w, inScope e w → intrinsic e w → ∃ t, atPlace e w t)
    (beforeConflict : ∀ e w, inScope e w → atPlace e w .before → ¬ intrinsic e w)
    (withConflict : ∀ e w, inScope e w → atPlace e w .withEvent → ¬ intrinsic e w)
    (afterConflict : ∀ e w, inScope e w → atPlace e w .after → ¬ intrinsic e w) :
    ∀ e w, inScope e w → ¬ intrinsic e w := by
  intro e w hs hi
  obtain ⟨t, ht⟩ := cover e w hs hi
  cases t with
  | before => exact beforeConflict e w hs ht hi
  | withEvent => exact withConflict e w hs ht hi
  | after => exact afterConflict e w hs ht hi

structure Account where
  log : List Entry
  independentSubjectHypothesis : Bool

def visibleLog (a : Account) : List Entry := a.log

theorem identical_logs_do_not_determine_subject_hypothesis :
    ∃ a b, visibleLog a = visibleLog b ∧
      a.independentSubjectHypothesis = false ∧
      b.independentSubjectHypothesis = true ∧ Carries start later := by
  let log := [start, later]
  exact ⟨⟨log, false⟩, ⟨log, true⟩, rfl, rfl, rfl, ⟨rfl, rfl, rfl⟩⟩

/-- This records a later report about an earlier event without changing the event time. -/
structure AttributionTime where
  eventTime : Nat
  actorAtEvent : Nat
  recordedTime : Nat
  recordedActor : Nat

theorem later_attribution_can_match_an_earlier_actor :
    ∃ a : AttributionTime, a.eventTime < a.recordedTime ∧
      a.actorAtEvent = a.recordedActor := by
  exact ⟨⟨2, 7, 3, 7⟩, Nat.lt_succ_self 2, rfl⟩

end Ch09V12

#print axioms Ch09V12.bounded_refutation
#print axioms Ch09V12.refutation_needs_coverage
#print axioms Ch09V12.listed_refutations_do_not_cover_unmapped_domain
#print axioms Ch09V12.a_missing_report_is_not_a_refutation
#print axioms Ch09V12.temporal_roles_can_coexist_with_no_fixed_hypothesis
#print axioms Ch09V12.lineage_link_does_not_require_matching_labels
#print axioms Ch09V12.matching_labels_do_not_supply_lineage_link
#print axioms Ch09V12.exclude_under_scoped_cover
#print axioms Ch09V12.identical_logs_do_not_determine_subject_hypothesis
#print axioms Ch09V12.later_attribution_can_match_an_earlier_actor
