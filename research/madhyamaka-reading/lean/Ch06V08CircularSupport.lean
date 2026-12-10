namespace Madhyamaka.Ch06V08

inductive Side where
  | distinct
  | joined

def Mutual (a b : Bool) : Prop := a = b ∧ b = a

theorem mutualBothTrue : Mutual true true := ⟨rfl, rfl⟩
theorem mutualBothFalse : Mutual false false := ⟨rfl, rfl⟩

inductive Circular : Side → Prop where
  | toDistinct : Circular .joined → Circular .distinct
  | toJoined : Circular .distinct → Circular .joined

theorem noUnseededDerivation {s : Side} (d : Circular s) : False := by
  induction d with
  | toDistinct _ ih => exact ih
  | toJoined _ ih => exact ih

inductive Supported (basis : Prop) : Side → Prop where
  | joint : basis → ∀ s, Supported basis s
  | toDistinct : Supported basis .joined → Supported basis .distinct
  | toJoined : Supported basis .distinct → Supported basis .joined

theorem supportUsesBasis {basis : Prop} {s : Side} (d : Supported basis s) : basis := by
  induction d with
  | joint h _ => exact h
  | toDistinct _ ih => exact ih
  | toJoined _ ih => exact ih

theorem jointWithBasis {basis : Prop} (h : basis) :
    Supported basis .distinct ∧ Supported basis .joined :=
  ⟨.joint h .distinct, .joint h .joined⟩

theorem jointNotFromBothAssertionsAlone :
    Mutual true true ∧ ¬ (Supported False .distinct ∧ Supported False .joined) :=
  ⟨mutualBothTrue, fun h => supportUsesBasis h.1⟩

-- Roles can be distinct by rule without either being valid off-context.
def JointRole (sharedCondition : Bool) (_ : Side) : Prop := sharedCondition = true

theorem jointRoleDistinction :
    Side.distinct ≠ Side.joined ∧ JointRole true .distinct ∧ JointRole true .joined := by
  refine ⟨?_, rfl, rfl⟩
  intro h
  cases h

theorem jointRolesNotOffContext (s : Side) : ¬ JointRole false s := by
  intro h
  change false = true at h
  cases h

end Madhyamaka.Ch06V08

#print axioms Madhyamaka.Ch06V08.mutualBothTrue
#print axioms Madhyamaka.Ch06V08.mutualBothFalse
#print axioms Madhyamaka.Ch06V08.noUnseededDerivation
#print axioms Madhyamaka.Ch06V08.supportUsesBasis
#print axioms Madhyamaka.Ch06V08.jointWithBasis
#print axioms Madhyamaka.Ch06V08.jointNotFromBothAssertionsAlone
#print axioms Madhyamaka.Ch06V08.jointRoleDistinction
#print axioms Madhyamaka.Ch06V08.jointRolesNotOffContext
