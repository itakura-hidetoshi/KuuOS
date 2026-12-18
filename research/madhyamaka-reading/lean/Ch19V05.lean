/- Synthetic distinctions for MMK 19.5; not a proof of the verse. -/
namespace Ch19V05
structure World where
  interval : Nat
  independent : Prop
  apprehended : Prop
  designated : Prop

def ordinary : World := ⟨7, False, False, True⟩
def posited : World := ⟨7, True, False, True⟩

theorem same_measure_opposite_independence :
    ordinary.interval = posited.interval ∧ ¬ ordinary.independent ∧ posited.independent :=
  ⟨rfl, fun h => h, True.intro⟩

theorem ordinary_designation_without_independence : ordinary.designated ∧ ¬ ordinary.independent :=
  ⟨True.intro, fun h => h⟩

theorem designation_not_apprehension : ordinary.designated ∧ ¬ ordinary.apprehended :=
  ⟨True.intro, fun h => h⟩

theorem positing_not_apprehension : posited.independent ∧ ¬ posited.apprehended :=
  ⟨True.intro, fun h => h⟩

theorem scope_close {E S N C : Prop} (casesE : E → S ∨ N)
    (noS : S → False) (noNC : N → ¬ C) (bridge : E → C) : ¬ E :=
  fun e => (casesE e).elim noS (fun n => noNC n (bridge e))

theorem bridge_not_automatic :
    (True → False ∨ True) ∧ ¬ False ∧ (True → ¬ False) ∧ True :=
  ⟨fun _ => Or.inr True.intro, fun f => f, fun _ f => f, True.intro⟩

def unobserved (_ : World) : Option Bool := none

theorem no_data_has_opposite_models : unobserved ordinary = unobserved posited ∧
    ¬ ordinary.independent ∧ posited.independent :=
  ⟨rfl, fun h => h, True.intro⟩

def relationalIntervals : Nat × Nat × Nat := (1, 1, 1 + 1)
def coordinateIntervals (a b c : Nat) : Nat × Nat × Nat := (b-a, c-b, c-a)

theorem two_constructions_same_three_intervals :
    relationalIntervals = coordinateIntervals 0 1 2 := rfl

theorem no_candidate_but_measurement : ¬ ordinary.independent ∧
    ordinary.interval = 7 ∧ ordinary.designated :=
  ⟨fun h => h, rfl, True.intro⟩

#print axioms two_constructions_same_three_intervals
#print axioms no_candidate_but_measurement
#print axioms same_measure_opposite_independence
#print axioms ordinary_designation_without_independence
#print axioms designation_not_apprehension
#print axioms positing_not_apprehension
theorem scoped_inability_with_bridge {E P : Prop} (noP : ¬ P) (bridge : E → P) : ¬ E :=
  fun e => noP (bridge e)

theorem scoped_inability_without_bridge : ¬ False ∧ True :=
  ⟨fun h => h, True.intro⟩

theorem recognises_event_not_substrate : True ∧ ¬ ordinary.apprehended :=
  ⟨True.intro, fun h => h⟩

#print axioms scoped_inability_with_bridge
#print axioms scoped_inability_without_bridge
#print axioms recognises_event_not_substrate
#print axioms scope_close
#print axioms bridge_not_automatic
#print axioms no_data_has_opposite_models
end Ch19V05
