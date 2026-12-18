/- Finite role and time model for MMK 20.5; not a proof of the verse. -/
namespace Ch20V05

structure Trace where
  actor : Bool → Bool
  gave : Bool
  condition : Bool
  lineage : Bool
  observedFruit : Bool

def ordinary : Trace := ⟨fun later => !later, true, true, true, false⟩

theorem sequential_without_actor_persistence :
    ordinary.actor false = true ∧ ordinary.gave = true ∧
    ordinary.actor true = false ∧ ordinary.condition = true ∧
    ordinary.lineage = true := ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem residual_not_observation : ordinary.observedFruit = false := rfl

theorem extra_identity_bridge_conflicts (x : Trace)
    (residual : x.condition = true)
    (bridge : x.condition = true → x.actor true = true)
    (ceased : x.actor true = false) : False := by
  have h := (bridge residual).symm.trans ceased
  cases h

-- Two descriptions with opposite facts can share a referent at different times.
def ordinaryReferent (_ : Bool) : Bool := false

theorem different_roles_same_referent :
    ordinaryReferent false = ordinaryReferent true := rfl

-- For co-indexed opposed flags, referent separation follows only if the flag
-- is single-valued on referents. The result is not independence or existence.
theorem separation_under_shared_flag {α : Type} (flag : α → Bool) (a b : α)
    (persisting : flag a = true) (ceased : flag b = false) : a ≠ b := by
  intro same
  have h := persisting.symm.trans ((congrArg flag same).trans ceased)
  cases h

end Ch20V05

#print axioms Ch20V05.sequential_without_actor_persistence
#print axioms Ch20V05.residual_not_observation
#print axioms Ch20V05.extra_identity_bridge_conflicts
#print axioms Ch20V05.different_roles_same_referent
#print axioms Ch20V05.separation_under_shared_flag
