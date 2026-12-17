namespace Ch17V30
structure Context where
  clay : Bool
  shaped : Bool
  water : Bool

def retentionCapacity (c : Context) : Bool := c.clay && c.shaped

def holdsWater (c : Context) : Bool := retentionCapacity c && c.water

def shapeInvariant (c : Context) : Prop :=
  ∀ s : Bool, holdsWater {c with shaped := s} = holdsWater c

def pot : Context := ⟨true, true, true⟩
def dryPot : Context := ⟨true, true, false⟩

theorem pot_works : holdsWater pot = true := rfl

theorem working_but_not_shape_invariant : holdsWater pot = true ∧ ¬ shapeInvariant pot := by
  refine ⟨rfl, ?_⟩
  intro h
  exact Bool.noConfusion (show false = true from h false)

theorem shape_alone_not_sufficient : dryPot.shaped = true ∧ holdsWater dryPot = false :=
  ⟨rfl, rfl⟩

theorem dry_capacity_without_current_operation :
    retentionCapacity dryPot = true ∧ holdsWater dryPot = false := ⟨rfl, rfl⟩

structure Trace where
  occurred : Bool
  actionSeen : Bool
  actorMatched : Bool
  linkChecked : Bool

def attributed (t : Trace) : Bool :=
  t.occurred && t.actionSeen && t.actorMatched && t.linkChecked

def certified : Trace := ⟨true, true, true, true⟩
def unlinked : Trace := ⟨true, true, true, false⟩

theorem equal_outcome_distinct_attribution :
    certified.occurred = unlinked.occurred ∧
      attributed certified = true ∧ attributed unlinked = false := ⟨rfl, rfl, rfl⟩

theorem scoped_role_needs_its_result {A R : Type} {r : R}
    {result : R → Prop} {receives : A → R → Prop}
    (bound : ∀ a x, receives a x → result x) (absent : ¬ result r) :
    ¬ ∃ a, receives a r := by
  rintro ⟨a, ha⟩
  exact absent (bound a r ha)

theorem attributed_result_needs_sources {Act Actor Result : Type}
    {performed : Act → Prop} {qualified : Actor → Act → Prop}
    {fromAct : Result → Act → Actor → Prop} {r : Result} {k : Act} {a : Actor}
    (bound : ∀ z j b, fromAct z j b → performed j ∧ qualified b j)
    (absent : ¬ performed k ∨ ¬ qualified a k) : ¬ fromAct r k a := by
  intro h
  obtain ⟨hp, hq⟩ := bound r k a h
  exact absent.elim (fun n => n hp) (fun n => n hq)

def observation (inspected occurred : Bool) : Option Bool :=
  if inspected then some occurred else none

theorem unobserved_does_not_settle_outcome :
    observation false true = observation false false ∧ true ≠ false :=
  ⟨rfl, fun h => Bool.noConfusion h⟩

theorem observed_absence_differs_from_missing :
    observation true false ≠ observation false false :=
  by
    intro h
    change some false = none at h
    cases h

#print axioms unobserved_does_not_settle_outcome
#print axioms observed_absence_differs_from_missing
#print axioms pot_works
#print axioms working_but_not_shape_invariant
#print axioms shape_alone_not_sufficient
#print axioms dry_capacity_without_current_operation
#print axioms equal_outcome_distinct_attribution
#print axioms scoped_role_needs_its_result
#print axioms attributed_result_needs_sources
end Ch17V30
