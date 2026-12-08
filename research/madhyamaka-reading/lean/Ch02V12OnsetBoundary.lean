/- Synthetic boundary models for T1564 4b24–25, not a proof of the verse. -/
namespace Madhyamaka.Ch02V12

inductive Phase where
  | before | going | after
  deriving DecidableEq

def StartsAt (active : Nat → Bool) (t : Nat) : Prop :=
  active t = false ∧ active (t + 1) = true

def activeA (t : Nat) : Bool := decide (1 ≤ t)
def activeB (t : Nat) : Bool := decide (2 ≤ t)

theorem same_end_samples_different_starts :
    activeA 0 = activeB 0 ∧ activeA 2 = activeB 2 ∧
    StartsAt activeA 0 ∧ StartsAt activeB 1 ∧
    ¬ StartsAt activeA 1 ∧ ¬ StartsAt activeB 0 := by
  unfold StartsAt activeA activeB
  decide

def leftPhase (t : Nat) : Phase := if activeA t then .going else .before
def rightPhase (t : Nat) : Phase := leftPhase (t + 1)

theorem boundary_labels_depend_on_endpoint :
    StartsAt activeA 0 ∧ leftPhase 0 = .before ∧ rightPhase 0 = .going := by
  unfold StartsAt rightPhase leftPhase activeA
  decide

theorem no_start_of_phase_if_complete {E : Type} (starts : E → Prop)
    (inPhase : E → Phase → Prop)
    (coversStarts : ∀ e, starts e → ∃ p, inPhase e p)
    (excluded : ∀ e p, inPhase e p → ¬ starts e) :
    ¬ ∃ e, starts e := by
  intro ⟨e, h⟩
  obtain ⟨p, hp⟩ := coversStarts e h
  exact excluded e p hp h

inductive PointOrBoundary where
  | point : Nat → PointOrBoundary
  | boundary : Nat → PointOrBoundary

def tag : PointOrBoundary → Phase → Prop
  | .point t, p => leftPhase t = p
  | .boundary _, _ => False

def onset : PointOrBoundary → Prop
  | .point _ => False
  | .boundary t => StartsAt activeA t

theorem point_coverage_does_not_cover_boundaries :
    (∀ t, ∃ p, tag (.point t) p) ∧
    (∀ e p, tag e p → ¬ onset e) ∧
    (∃ e, onset e) := by
  refine ⟨fun t => ⟨leftPhase t, rfl⟩, ?_, ⟨.boundary 0, ?_⟩⟩
  · intro e p h
    cases e with
    | point t => exact fun h' => h'
    | boundary t => exact False.elim h
  · change StartsAt activeA 0
    unfold StartsAt activeA
    decide

#print axioms same_end_samples_different_starts
#print axioms boundary_labels_depend_on_endpoint
#print axioms no_start_of_phase_if_complete
#print axioms point_coverage_does_not_cover_boundaries

end Madhyamaka.Ch02V12
