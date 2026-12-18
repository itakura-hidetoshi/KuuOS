/- Synthetic review of transfer and outcome, not a proof of MMK 18.11. -/
namespace Madhyamaka.Ch18V11

structure Trial where
  received : Bool
  explained : Bool
  applied : Bool
  expectedVersion : Nat
  expectedContext : Nat
  expectedTime : Nat
  deriving DecidableEq

structure OutcomeObservation where
  version : Nat
  context : Nat
  time : Nat
  independent : Bool
  favorable : Bool
  deriving DecidableEq

inductive Verdict where
  | hold | contradiction | supported
  deriving DecidableEq

def assess (t : Trial) (o : Option OutcomeObservation) : Verdict :=
  if !(t.received && t.explained && t.applied) then .hold
  else match o with
  | none => .hold
  | some r =>
    if r.version != t.expectedVersion || r.context != t.expectedContext ||
        r.time != t.expectedTime || !r.independent then .hold
    else if r.favorable then .supported else .contradiction

theorem noObservationHolds (t : Trial) : assess t none = .hold := by
  unfold assess
  split <;> rfl

def explainedOnly : Trial := ⟨true, true, false, 3, 7, 1⟩
def transferred : Trial := ⟨true, true, true, 3, 7, 1⟩

theorem explanationNotTransfer :
    explainedOnly.explained = true ∧ explainedOnly.applied = false := by decide

theorem transferredButUnobserved : assess transferred none = .hold := by decide

theorem transferredWithAdverseObservation :
    assess transferred (some ⟨3, 7, 1, true, false⟩) = .contradiction := by decide

theorem matchedIndependentPositive :
    assess transferred (some ⟨3, 7, 1, true, true⟩) = .supported := by decide

theorem wrongVersionHolds :
    assess transferred (some ⟨2, 7, 1, true, true⟩) = .hold := by decide

theorem selfReportHolds :
    assess transferred (some ⟨3, 7, 1, false, true⟩) = .hold := by decide

theorem wrongContextHolds :
    assess transferred (some ⟨3, 8, 1, true, true⟩) = .hold := by decide

-- A separate finite counterfactual toy model, not an estimator from records.
def outcome (applied alternative : Bool) : Bool := applied || alternative

theorem sameObservedBenefitDifferentDependence :
    outcome true true = outcome true false ∧
    outcome false true = true ∧ outcome false false = false := by decide

theorem wrongTimeNegativeHolds :
    assess transferred (some ⟨3, 7, 0, true, false⟩) = .hold := by decide

-- The follow-up is a distinct checkpoint; checking it requires its own record.
def followUpTrial : Trial := { transferred with expectedTime := 2 }

theorem initialSuccessNotPersistence :
    assess transferred (some ⟨3, 7, 1, true, true⟩) = .supported ∧
    assess followUpTrial (some ⟨3, 7, 1, true, true⟩) = .hold ∧
    assess followUpTrial (some ⟨3, 7, 2, true, false⟩) = .contradiction := by decide

#print axioms wrongTimeNegativeHolds
#print axioms initialSuccessNotPersistence
#print axioms wrongContextHolds
#print axioms sameObservedBenefitDifferentDependence
#print axioms noObservationHolds
#print axioms explanationNotTransfer
#print axioms transferredButUnobserved
#print axioms transferredWithAdverseObservation
#print axioms matchedIndependentPositive
#print axioms wrongVersionHolds
#print axioms selfReportHolds

end Madhyamaka.Ch18V11
