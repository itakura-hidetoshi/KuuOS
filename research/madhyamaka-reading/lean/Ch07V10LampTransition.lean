/- Synthetic observations for T1564 Ch. 7, verse 10. Not a proof of MMK. -/
namespace Madhyamaka.Ch07V10

structure Trace where
  beforeDark : Bool
  afterDark : Bool
  lampPresent : Bool
  deriving DecidableEq

def DarknessLost (x : Trace) : Prop := x.beforeDark = true ∧ x.afterDark = false

def now (x : Trace) : Bool × Bool := (x.afterDark, x.lampPresent)

def newlyLit : Trace := ⟨true, false, true⟩
def alwaysLit : Trace := ⟨false, false, true⟩

theorem clearing_requires_prior_dark {x : Trace} (h : DarknessLost x) :
    x.beforeDark = true := h.1

theorem clearing_requires_present_no_dark {x : Trace} (h : DarknessLost x) :
    x.afterDark = false := h.2

theorem same_now_distinct_transition :
    now newlyLit = now alwaysLit ∧ DarknessLost newlyLit ∧ ¬ DarknessLost alwaysLit := by
  unfold now newlyLit alwaysLit DarknessLost
  decide

theorem no_now_only_detector : ¬ ∃ f : Bool × Bool → Prop,
    ∀ x : Trace, f (now x) ↔ DarknessLost x := by
  rintro ⟨f, hf⟩
  obtain ⟨he, hy, hn⟩ := same_now_distinct_transition
  have h := (hf newlyLit).2 hy
  rw [he] at h
  exact hn ((hf alwaysLit).1 h)

-- Checks of different places do not form a single-place transition.
structure Sample where
  place : Nat
  dark : Bool
  deriving DecidableEq

def DarknessLostAt (prior current : Sample) : Prop :=
  prior.place = current.place ∧ prior.dark = true ∧ current.dark = false

theorem cross_place_not_clearing :
    ¬ DarknessLostAt ⟨0, true⟩ ⟨1, false⟩ := by
  unfold DarknessLostAt
  decide

-- Finite counterfactual fixture: mask the lamp, hold the other source fixed.
structure Mechanism where
  lampEffective : Bool
  otherEffective : Bool

def darkAfter (m : Mechanism) (lampOn : Bool) : Bool :=
  !(lampOn && m.lampEffective || m.otherEffective)

def traceOn (m : Mechanism) : Trace := ⟨true, darkAfter m true, true⟩

def DependsOnLamp (m : Mechanism) : Prop :=
  darkAfter m true = false ∧ darkAfter m false = true

theorem same_transition_different_dependence :
    traceOn ⟨true, false⟩ = traceOn ⟨false, true⟩ ∧
    DarknessLost (traceOn ⟨false, true⟩) ∧
    DependsOnLamp ⟨true, false⟩ ∧ ¬ DependsOnLamp ⟨false, true⟩ := by
  unfold traceOn DarknessLost DependsOnLamp darkAfter
  decide

theorem no_trace_only_attribution : ¬ ∃ f : Trace → Prop,
    ∀ m : Mechanism, f (traceOn m) ↔ DependsOnLamp m := by
  rintro ⟨f, hf⟩
  obtain ⟨he, _, hy, hn⟩ := same_transition_different_dependence
  have h := (hf ⟨true, false⟩).2 hy
  rw [he] at h
  exact hn ((hf ⟨false, true⟩).1 h)

theorem non_dark_maintenance_not_clearing :
    alwaysLit.beforeDark = false ∧ alwaysLit.afterDark = false ∧
    ¬ DarknessLost alwaysLit := by
  unfold alwaysLit DarknessLost
  decide

-- Source contribution is stipulated by its Boolean branch, not by necessity.
def LampSupplies (m : Mechanism) : Prop := m.lampEffective = true

def LampSufficesAlone (m : Mechanism) : Prop :=
  darkAfter { m with otherEffective := false } true = false

theorem redundant_lamp_supplies_and_suffices_but_not_necessary :
    LampSupplies ⟨true, true⟩ ∧ LampSufficesAlone ⟨true, true⟩ ∧
    ¬ DependsOnLamp ⟨true, true⟩ := by
  unfold LampSupplies LampSufficesAlone DependsOnLamp darkAfter
  decide

#print axioms clearing_requires_prior_dark
#print axioms clearing_requires_present_no_dark
#print axioms same_now_distinct_transition
#print axioms no_now_only_detector
#print axioms cross_place_not_clearing
#print axioms same_transition_different_dependence
#print axioms no_trace_only_attribution
#print axioms non_dark_maintenance_not_clearing

#print axioms redundant_lamp_supplies_and_suffices_but_not_necessary

end Madhyamaka.Ch07V10
