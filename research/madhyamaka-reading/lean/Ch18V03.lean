set_option autoImplicit false
namespace Ch18V03

inductive Basis where
  | accepted | refuted | unobserved
  deriving DecidableEq

structure Case where
  roleRecord : Bool
  extraBasis : Basis
  ordinaryReport : Bool
  relationFit : Bool
  authority : Bool

def Role (x : Case) : Prop := x.roleRecord = true
def Independent (x : Case) : Prop := x.extraBasis = .accepted
def FramedReport (x : Case) : Prop := x.ordinaryReport = true ∧ x.relationFit = true

theorem role_survives_refuted_basis :
    ∃ x : Case, Role x ∧ x.extraBasis = .refuted ∧ ¬ Independent x := by
  refine ⟨⟨true, .refuted, true, true, false⟩, rfl, rfl, ?_⟩
  intro h; cases h

theorem missing_is_not_refuted :
    ∃ x : Case, Role x ∧ ¬ Independent x ∧ x.extraBasis ≠ .refuted := by
  refine ⟨⟨true, .unobserved, true, true, false⟩, rfl, ?_, ?_⟩
  · intro h; cases h
  · intro h; cases h

theorem appearance_is_not_fit :
    ∃ x : Case, Role x ∧ x.ordinaryReport = true ∧ ¬ FramedReport x := by
  refine ⟨⟨true, .refuted, true, false, false⟩, rfl, rfl, ?_⟩
  intro h; cases h.2

theorem fit_does_not_require_independent_basis :
    ∃ x : Case, FramedReport x ∧ ¬ Independent x := by
  refine ⟨⟨true, .refuted, true, true, false⟩, ⟨rfl, rfl⟩, ?_⟩
  intro h; cases h

theorem authority_varies_with_same_report (p : Bool) :
    ∃ x : Case, Role x ∧ FramedReport x ∧ x.extraBasis = .refuted ∧
      x.authority = p :=
  ⟨⟨true, .refuted, true, true, p⟩, rfl, ⟨rfl, rfl⟩, rfl, rfl⟩

#print axioms role_survives_refuted_basis
#print axioms missing_is_not_refuted
#print axioms appearance_is_not_fit
#print axioms fit_does_not_require_independent_basis
#print axioms authority_varies_with_same_report
-- World assertions and available evidence are not identified.
structure Scoped where
  necessary : Prop
  intrinsic : Prop
  licensed : intrinsic → necessary

theorem refutation_excludes_intrinsic (s : Scoped) (h : ¬ s.necessary) :
    ¬ s.intrinsic := fun hi => h (s.licensed hi)

theorem missing_allows_either_world (b : Bool) :
    ∃ x : Case, ∃ s : Scoped, x.extraBasis = .unobserved ∧
      (s.intrinsic ↔ b = true) := by
  exact ⟨⟨true, .unobserved, true, true, false⟩,
    ⟨b = true, b = true, fun h => h⟩, rfl, Iff.rfl⟩

theorem same_role_and_report_allow_either_fit (b : Bool) :
    ∃ x : Case, Role x ∧ x.ordinaryReport = true ∧
      (FramedReport x ↔ b = true) := by
  refine ⟨⟨true, .refuted, true, b, false⟩, rfl, rfl, ?_⟩
  exact ⟨fun h => h.2, fun h => ⟨rfl, h⟩⟩

#print axioms refutation_excludes_intrinsic
#print axioms missing_allows_either_world
#print axioms same_role_and_report_allow_either_fit
end Ch18V03
