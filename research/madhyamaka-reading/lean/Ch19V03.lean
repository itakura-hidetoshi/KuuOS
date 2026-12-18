import Mathlib

namespace KuuOS.Madhyamaka.Ch19V03

/-- Closure requires one predicate and a genuine split on one question. -/
theorem sameScopeTwoBranches {Establish Depends : Prop}
    (split : Depends ∨ ¬ Depends)
    (dependent : Depends → ¬ Establish)
    (independent : (¬ Depends) → ¬ Establish) : ¬ Establish := by
  intro h
  rcases split with hd | hn
  · exact dependent hd h
  · exact independent hn h

theorem mixedScopesDoNotClose :
    ∃ A B D : Prop, (D ∨ ¬ D) ∧ (D → ¬ A) ∧
      ((¬ D) → ¬ B) ∧ B := by
  exact ⟨False, True, True, Or.inl True.intro, fun _ h => h,
    fun h _ => h True.intro, True.intro⟩

inductive Support where
  | past | reference

def supportUsed : Support → Prop
  | .past => False
  | .reference => True

theorem noPastDoesNotMeanNoSupport :
    ¬ supportUsed .past ∧ ∃ s, supportUsed s :=
  ⟨fun h => h, ⟨.reference, True.intro⟩⟩

def conventionalBefore (event reference : Nat) : Prop := event < reference

def intrinsic : Prop := False

theorem conventionalWithoutIntrinsic :
    conventionalBefore 0 1 ∧ ¬ intrinsic :=
  ⟨Nat.zero_lt_succ 0, fun h => h⟩

/-- A missing observation is not a proof of ¬Depends. -/
def hidden (usesPast : Bool) : Option Bool :=
  if usesPast then none else none

theorem neitherBranchIsNotUnobserved :
    hidden true = hidden false ∧ hidden true = none := ⟨rfl, rfl⟩

/-- Moving from a rejected establishment to a wider claim needs a bridge. -/
theorem widerClaimNeedsBridge {Wider Establish : Prop}
    (bridge : Wider → Establish) (rejected : ¬ Establish) : ¬ Wider :=
  fun h => rejected (bridge h)

/-- Both branch tests have inputs, but they consult different predicates. -/
theorem mixedScopesBothHaveWitnesses :
    (∀ d : Bool, d = true → ¬ (d = false)) ∧
    (∀ d : Bool, d = false → ¬ (d = true)) ∧
    (∃ d : Bool, d = false) ∧ (∃ d : Bool, d = true) := by
  refine ⟨?_, ?_, ⟨false, rfl⟩, ⟨true, rfl⟩⟩
  · intro d ht hf
    exact Bool.false_ne_true (hf.symm.trans ht)
  · intro d hf ht
    exact Bool.false_ne_true (hf.symm.trans ht)

theorem notJointDoesNotEraseEitherWitness :
    (¬ (True ∧ False) ∧ True) ∧ (¬ (False ∧ True) ∧ True) :=
  ⟨⟨fun h => h.2, True.intro⟩, ⟨fun h => h.1, True.intro⟩⟩

end KuuOS.Madhyamaka.Ch19V03

#print axioms KuuOS.Madhyamaka.Ch19V03.sameScopeTwoBranches
#print axioms KuuOS.Madhyamaka.Ch19V03.mixedScopesDoNotClose
#print axioms KuuOS.Madhyamaka.Ch19V03.noPastDoesNotMeanNoSupport
#print axioms KuuOS.Madhyamaka.Ch19V03.conventionalWithoutIntrinsic
#print axioms KuuOS.Madhyamaka.Ch19V03.neitherBranchIsNotUnobserved
#print axioms KuuOS.Madhyamaka.Ch19V03.widerClaimNeedsBridge
#print axioms KuuOS.Madhyamaka.Ch19V03.mixedScopesBothHaveWitnesses
#print axioms KuuOS.Madhyamaka.Ch19V03.notJointDoesNotEraseEitherWitness
