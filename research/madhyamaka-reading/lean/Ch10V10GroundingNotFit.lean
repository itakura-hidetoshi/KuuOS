namespace MMK.Ch10V10

inductive Role where
  | fire
  | fuel

inductive Derived (seed : Role → Prop) : Role → Prop where
  | given {r : Role} : seed r → Derived seed r
  | fireFromFuel : Derived seed .fuel → Derived seed .fire
  | fuelFromFire : Derived seed .fire → Derived seed .fuel

def noSeed (_ : Role) : Prop := False

def fireSeed : Role → Prop
  | .fire => True
  | .fuel => False

theorem no_role_from_unseeded_cycle {r : Role}
    (h : Derived noSeed r) : False := by
  induction h with
  | given hs => exact hs
  | fireFromFuel _ ih => exact ih
  | fuelFromFire _ ih => exact ih

theorem seed_breaks_derivational_deadlock :
    Derived fireSeed .fire ∧ Derived fireSeed .fuel := by
  have hf : Derived fireSeed .fire := .given True.intro
  exact ⟨hf, .fuelFromFire hf⟩

def Fits (fire fuel : Bool) : Prop := fire = fuel ∧ fuel = fire

theorem both_assignments_fit : Fits false false ∧ Fits true true :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

theorem selected_by_fire_value {fire fuel : Bool}
    (fit : Fits fire fuel) (seen : fire = true) :
    (fire, fuel) = (true, true) := by
  have hs : fuel = true := fit.2.trans seen
  cases seen
  cases hs
  rfl

theorem a_unique_fit_is_not_a_seed :
    (∀ fire fuel : Bool, Fits fire fuel → fire = true →
      (fire, fuel) = (true, true)) ∧ ¬ Derived noSeed .fuel :=
  ⟨fun _ _ h s => selected_by_fire_value h s,
    no_role_from_unseeded_cycle⟩

#print axioms no_role_from_unseeded_cycle
#print axioms seed_breaks_derivational_deadlock
#print axioms both_assignments_fit
#print axioms selected_by_fire_value
#print axioms a_unique_fit_is_not_a_seed

end MMK.Ch10V10
