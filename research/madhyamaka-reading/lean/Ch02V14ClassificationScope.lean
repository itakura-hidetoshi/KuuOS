/- MMK 2.14: synthetic observation and scoped classification only. -/
namespace KuuOS.Madhyamaka.Ch02V14

theorem no_onset_of_no_report {onset reported : Prop}
    (complete : onset → reported) (nothingReported : ¬ reported) : ¬ onset := by
  intro h
  exact nothingReported (complete h)

def onsetIn (w : Bool) : Prop := w = true
def seenIn (_w : Bool) : Prop := False

theorem same_negative_observation_different_onset :
    (seenIn false ↔ seenIn true) ∧ ¬ onsetIn false ∧ onsetIn true := by
  refine ⟨⟨fun h => h, fun h => h⟩, ?_, rfl⟩
  intro h
  change false = true at h
  cases h

structure Exercise where
  subject : Option Nat
  anchor : Option Nat
  scheduled : Bool

def routeLabel (w : Exercise) : Option Nat :=
  match w.anchor with
  | some _ => w.subject
  | none => none

def planLabel (w : Exercise) : Option Nat :=
  if w.scheduled then w.subject else none

theorem missing_anchor_blocks_route_label (w : Exercise) (h : w.anchor = none) :
    routeLabel w = none := by
  unfold routeLabel
  rw [h]

def beforeStart : Exercise := ⟨some 7, none, true⟩

theorem route_label_loss_not_subject_loss :
    routeLabel beforeStart = none ∧ beforeStart.subject = some 7 := by
  exact ⟨rfl, rfl⟩

theorem a_different_plan_label_needs_no_onset :
    beforeStart.anchor = none ∧ planLabel beforeStart = some 7 := by
  exact ⟨rfl, rfl⟩

def movingAt (t : Int) : Prop := t + 1 ≠ t

theorem movement_without_least_moving_time :
    (∀ t, movingAt t) ∧ ¬ (∃ t, movingAt t ∧ ∀ u, movingAt u → t ≤ u) := by
  have allMoving (t : Int) : movingAt t := by
    unfold movingAt
    omega
  refine ⟨allMoving, ?_⟩
  rintro ⟨t, _, least⟩
  have h := least (t - 1) (allMoving (t - 1))
  omega

#print axioms movement_without_least_moving_time
#print axioms no_onset_of_no_report
#print axioms same_negative_observation_different_onset
#print axioms missing_anchor_blocks_route_label
#print axioms route_label_loss_not_subject_loss
#print axioms a_different_plan_label_needs_no_onset
end KuuOS.Madhyamaka.Ch02V14
