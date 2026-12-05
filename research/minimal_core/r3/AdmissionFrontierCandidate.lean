import Mathlib

/-! R2 abstract frontier candidate. Not elaborated or independently certified.
This proves only properties of a declared list of check results, not that those
checks correctly express KuuOS semantics, or that Python implements them. -/
namespace KuuOSAdmissionFrontierCandidate

inductive Check where
  | satisfied | violated | unknown
  deriving DecidableEq, Repr

inductive Outcome where
  | admitted | blocked | hold
  deriving DecidableEq, Repr

-- The trusted registry provides `supported`; an unsupported edge stays unknown.
def gate (supported : Bool) (xs : List Check) : Outcome :=
  if supported = false then .hold
  else if Check.violated ∈ xs then .blocked
  else if Check.unknown ∈ xs then .hold
  else .admitted

def Eligible (supported : Bool) (xs : List Check) : Prop :=
  supported = true ∧ Check.violated ∉ xs ∧ Check.unknown ∉ xs

theorem admitted_iff_eligible (supported : Bool) (xs : List Check) :
    gate supported xs = .admitted ↔ Eligible supported xs := by
  cases supported <;>
    by_cases hv : Check.violated ∈ xs <;>
    by_cases hu : Check.unknown ∈ xs <;>
    simp [gate, Eligible, hv, hu]

theorem blocked_iff_violation (xs : List Check) :
    gate true xs = .blocked ↔ Check.violated ∈ xs := by
  by_cases hv : Check.violated ∈ xs <;>
    by_cases hu : Check.unknown ∈ xs <;>
    simp [gate, hv, hu]

theorem hold_iff_unknown_without_violation (xs : List Check) :
    gate true xs = .hold ↔ Check.violated ∉ xs ∧ Check.unknown ∈ xs := by
  by_cases hv : Check.violated ∈ xs <;>
    by_cases hu : Check.unknown ∈ xs <;>
    simp [gate, hv, hu]

theorem unsupported_never_admits (xs : List Check) :
    gate false xs = .hold := by
  simp [gate]

-- A competitor may be more restrictive but cannot safely admit more inputs.
def Sound (g : Bool → List Check → Outcome) : Prop :=
  ∀ s xs, g s xs = .admitted → Eligible s xs

theorem gate_sound : Sound gate := by
  intro s xs h
  exact (admitted_iff_eligible s xs).mp h

theorem gate_maximal_among_sound (g : Bool → List Check → Outcome)
    (hg : Sound g) (s : Bool) (xs : List Check)
    (h : g s xs = .admitted) : gate s xs = .admitted := by
  exact (admitted_iff_eligible s xs).mpr (hg s xs h)

-- This last theorem is relative to Eligible, not global or code-size minimality.
end KuuOSAdmissionFrontierCandidate
