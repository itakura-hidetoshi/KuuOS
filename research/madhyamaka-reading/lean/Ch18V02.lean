set_option autoImplicit false
namespace Ch18V02

inductive Ground where
  | supported | rejected | unobserved
  deriving DecidableEq

structure Reading where
  selfGround : Ground
  ownGround : Ground
  conventional : Bool
  quiet : Bool
  deriving DecidableEq

def Licensed (r : Reading) : Prop :=
  r.ownGround = .supported → r.selfGround = .supported

theorem rejected_self_excludes_supported_own (r : Reading)
    (h : Licensed r) (hs : r.selfGround = .rejected) :
    r.ownGround ≠ .supported := by
  intro ho
  have k := h ho
  rw [hs] at k
  cases k

theorem exclusion_is_not_positive_rejection :
    ∃ r : Reading, Licensed r ∧ r.selfGround = .rejected ∧
      r.ownGround ≠ .supported ∧ r.ownGround ≠ .rejected := by
  refine ⟨⟨.rejected, .unobserved, false, false⟩, ?_, rfl, ?_, ?_⟩
  · intro h; cases h
  · intro h; cases h
  · intro h; cases h

def WithoutGrounds (r : Reading) : Prop :=
  r.selfGround = .rejected ∧ r.ownGround = .rejected

theorem conventional_and_quiet_vary_independently (c q : Bool) :
    ∃ r : Reading, Licensed r ∧ WithoutGrounds r ∧
      r.conventional = c ∧ r.quiet = q := by
  refine ⟨⟨.rejected, .rejected, c, q⟩, ?_, ⟨rfl,rfl⟩, rfl, rfl⟩
  intro h; cases h

theorem unsupported_need_not_be_quiet :
    ¬ (∀ r : Reading, Licensed r → WithoutGrounds r → r.quiet = true) := by
  intro force
  obtain ⟨r, h, no, _, q⟩ := conventional_and_quiet_vary_independently true false
  have k := force r h no
  rw [q] at k
  cases k

theorem support_without_dependency_does_not_follow :
    ∃ r : Reading, r.selfGround = .rejected ∧ r.ownGround = .supported ∧
      ¬ Licensed r := by
  refine ⟨⟨.rejected, .supported, true, false⟩, rfl, rfl, ?_⟩
  intro h
  have k := h rfl
  cases k

-- Independent data model: appearance depends on position; water is a separate field.
def looksLikeWater (far : Bool) : Bool := far

theorem appearance_flip_not_water_flip (water : Bool) :
    (looksLikeWater true, water).1 ≠ (looksLikeWater false, water).1 ∧
    (looksLikeWater true, water).2 = (looksLikeWater false, water).2 := by
  constructor
  · intro h; cases h
  · rfl

#print axioms rejected_self_excludes_supported_own
#print axioms exclusion_is_not_positive_rejection
#print axioms conventional_and_quiet_vary_independently
#print axioms unsupported_need_not_be_quiet
#print axioms support_without_dependency_does_not_follow
#print axioms appearance_flip_not_water_flip
-- Observation evidence is independent of both appearance and the water field.
structure Mirage where
  far : Bool
  water : Bool
  observed : Ground

theorem same_appearance_and_missing_evidence_allow_both :
    ∃ a b : Mirage, looksLikeWater a.far = looksLikeWater b.far ∧
      a.observed = .unobserved ∧ b.observed = .unobserved ∧ a.water ≠ b.water := by
  refine ⟨⟨true, true, .unobserved⟩, ⟨true, false, .unobserved⟩, rfl, rfl, rfl, ?_⟩
  intro h; cases h

#print axioms same_appearance_and_missing_evidence_allow_both
end Ch18V02
