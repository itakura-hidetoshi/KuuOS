namespace Ch15V1Condition

theorem produced_is_made (Produced Made : Prop)
    (bridge : Produced → Made) (h : Produced) : Made :=
  bridge h

theorem incompatibility_with_independence (Produced Made UnmadeInThisSense : Prop)
    (productionMakes : Produced → Made) (unmadeNotMade : UnmadeInThisSense → ¬ Made)
    (h : Produced) : ¬ UnmadeInThisSense :=
  fun hIndependent => unmadeNotMade hIndependent (productionMakes h)

inductive Account where
  | production
  | manifestation

def visible (_account : Account) (support : Bool) : Bool := support

def produced : Account → Bool
  | .production => true
  | .manifestation => false

theorem same_observation_different_origin :
    (∀ c, visible .production c = visible .manifestation c) ∧
      produced .production ≠ produced .manifestation :=
  ⟨(fun _ => rfl), fun h => nomatch h⟩

-- A changed value can stay constant over the modeled postproduction period.
def postProductionState : Nat → Bool
  | 0 => false
  | _ + 1 => true

theorem change_then_stability :
    postProductionState 0 ≠ postProductionState 1 ∧
      ∀ n, postProductionState (n + 1) = postProductionState 1 :=
  ⟨(fun h => nomatch h), fun _ => rfl⟩

#print axioms change_then_stability
#print axioms produced_is_made
#print axioms incompatibility_with_independence
#print axioms same_observation_different_origin
end Ch15V1Condition
