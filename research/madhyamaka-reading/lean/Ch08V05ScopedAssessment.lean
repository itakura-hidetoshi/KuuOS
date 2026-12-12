/-!
MMK / T1564 08.05: a synthetic audit of appraisal and attribution.
A rule here is a model input, not a theorem of normative ethics.
-/
namespace Madhyamaka.Ch08V05

inductive Conduct where
  | performed | restraint

inductive Verdict where
  | permitted | prohibited

structure Trace where
  conduct : Option Conduct
  display : Bool
  linkChecked : Bool

def assess (rule : Conduct → Verdict) (t : Trace) : Option Verdict :=
  t.conduct.map rule

def Attributed (rule : Conduct → Verdict) (t : Trace) (v : Verdict) : Prop :=
  assess rule t = some v ∧ t.display = true ∧ t.linkChecked = true

theorem noAssessmentNoAttribution (rule : Conduct → Verdict) (t : Trace)
    (h : assess rule t = none) (v : Verdict) : ¬ Attributed rule t v := by
  intro hAttr
  have imposs : (none : Option Verdict) = some v := h.symm.trans hAttr.1
  cases imposs

def unknownTrace : Trace := ⟨none, true, false⟩
def verifiedRestraint : Trace := ⟨some .restraint, true, true⟩
def allowRule (_ : Conduct) : Verdict := .permitted
def denyRule (_ : Conduct) : Verdict := .prohibited

theorem visibleOutcomeWithoutAssessment :
    unknownTrace.display = true ∧ assess allowRule unknownTrace = none := ⟨rfl, rfl⟩

theorem observedRestraintIsNotMissing :
    assess allowRule verifiedRestraint = some .permitted ∧
      assess allowRule unknownTrace = none := ⟨rfl, rfl⟩

theorem sameDisplayDifferentRules :
    Attributed allowRule verifiedRestraint .permitted ∧
      Attributed denyRule verifiedRestraint .prohibited := ⟨⟨rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩

theorem assessmentWithoutDisplayedSuccess :
    assess allowRule ⟨some .performed, false, false⟩ = some .permitted := rfl

def unlinked : Trace := ⟨some .performed, true, false⟩

theorem displayAndAssessmentNotEnough :
    assess allowRule unlinked = some .permitted ∧ unlinked.display = true ∧
      ¬ Attributed allowRule unlinked .permitted := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  have bad : false = true := h.2.2
  cases bad

structure Situation where
  happened : Prop
  merit : Prop
  demerit : Prop
  record : Trace

def unrecordedMerit : Situation := ⟨True, True, False, unknownTrace⟩
def neither : Situation := ⟨True, False, False, unknownTrace⟩

theorem occurrenceAndMeritWithoutRecord :
    unrecordedMerit.happened ∧ unrecordedMerit.merit ∧
      assess allowRule unrecordedMerit.record = none := ⟨True.intro, True.intro, rfl⟩

theorem lackOfMeritNeedNotBeDemerit : ¬ neither.merit ∧ ¬ neither.demerit :=
  ⟨fun h => h, fun h => h⟩

#print axioms noAssessmentNoAttribution
#print axioms visibleOutcomeWithoutAssessment
#print axioms observedRestraintIsNotMissing
#print axioms sameDisplayDifferentRules
#print axioms assessmentWithoutDisplayedSuccess
#print axioms displayAndAssessmentNotEnough
#print axioms occurrenceAndMeritWithoutRecord
#print axioms lackOfMeritNeedNotBeDemerit
end Madhyamaka.Ch08V05
