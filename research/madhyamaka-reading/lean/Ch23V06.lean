import Lean

namespace Madhyamaka.Ch23V06

theorem intrinsicEffectBlocked
    {C E : Type} (intrinsicC : C → Prop) (intrinsicE : E → Prop)
    (supports : C → E → Prop)
    (bridge : ∀ e, intrinsicE e → ∃ c, intrinsicC c ∧ supports c e)
    (h : ∀ c, ¬ intrinsicC c) (e : E) : ¬ intrinsicE e := by
  intro he
  obtain ⟨c, hc, _⟩ := bridge e he
  exact h c hc

theorem noOrdinaryCauseBlocksEffect
    {C E : Type} (active : C → Prop) (effect : E → Prop)
    (supports : C → E → Prop)
    (bridge : ∀ e, effect e → ∃ c, active c ∧ supports c e)
    (h : ∀ c, ¬ active c) (e : E) : ¬ effect e := by
  intro he
  obtain ⟨c, hc, _⟩ := bridge e he
  exact h c hc

theorem intrinsicBridgeNotAutomatic :
    ∃ (intrinsicC intrinsicE : Unit → Prop) (supports : Unit → Unit → Prop),
      (∀ c, ¬ intrinsicC c) ∧ intrinsicE () ∧ supports () () := by
  exact ⟨fun _ => False, fun _ => True, fun _ _ => True, fun _ h => h,
    trivial, trivial⟩

theorem ordinaryEfficacyWithoutIntrinsicCause :
    ∃ (intrinsicC active effect : Unit → Prop) (supports : Unit → Unit → Prop),
      (∀ c, ¬ intrinsicC c) ∧ active () ∧ effect () ∧ supports () () ∧
      (∀ e, effect e → ∃ c, active c ∧ supports c e) := by
  exact ⟨fun _ => False, fun _ => True, fun _ => True, fun _ _ => True,
    fun _ h => h, trivial, trivial, trivial, fun _ _ => ⟨(),trivial,trivial⟩⟩

structure Context where
  stimulus : Bool
  reference : Bool
  rule : Bool
  enabled : Bool
  alternate : Bool
  observed : Bool

def appraisal (c : Context) : Bool := c.stimulus != c.rule
def distortion (c : Context) : Bool := appraisal c != c.reference
def reaction (c : Context) : Bool := (distortion c && c.enabled) || c.alternate
def receipt (c : Context) : Option Bool := if c.observed then some (appraisal c) else none

theorem sameInputDifferentAppraisal :
    ∃ x y : Context, x.stimulus = y.stimulus ∧ x.reference = y.reference ∧
      x.rule ≠ y.rule ∧ appraisal x ≠ appraisal y :=
  ⟨⟨false,false,false,true,false,true⟩, ⟨false,false,true,true,false,true⟩,
    rfl,rfl,fun h => Bool.noConfusion h,fun h => Bool.noConfusion h⟩

theorem falseContentActualDistortionAndReaction :
    ∃ c : Context, appraisal c ≠ c.reference ∧ distortion c = true ∧ reaction c = true :=
  ⟨⟨false,false,true,true,false,true⟩,fun h => Bool.noConfusion h,rfl,rfl⟩

theorem distortionNotSufficient :
    ∃ c : Context, distortion c = true ∧ reaction c = false :=
  ⟨⟨false,false,true,false,false,true⟩,rfl,rfl⟩

theorem distortionNotNecessaryWithAlternate :
    ∃ c : Context, distortion c = false ∧ reaction c = true :=
  ⟨⟨false,false,false,true,true,true⟩,rfl,rfl⟩

theorem distortionNecessaryWithoutAlternate (c : Context)
    (ha : c.alternate = false) (hr : reaction c = true) : distortion c = true := by
  unfold reaction at hr
  rw [ha, Bool.or_false] at hr
  exact (Bool.and_eq_true_iff.mp hr).1

theorem sufficientWithEnabling (c : Context)
    (hd : distortion c = true) (he : c.enabled = true) : reaction c = true := by
  simp [reaction, hd, he]

def revise (c : Context) : Context := { c with rule := !c.rule }

theorem revisionReversesAppraisal (c : Context) : appraisal (revise c) = ! appraisal c := by
  cases c with
  | mk s ref r e a o =>
    cases s <;> cases r <;> rfl

theorem selectiveRevisionChangesReaction :
    ∃ c : Context, c.stimulus = (revise c).stimulus ∧
      c.reference = (revise c).reference ∧
      reaction c = true ∧ reaction (revise c) = false :=
  ⟨⟨false,false,true,true,false,true⟩,rfl,rfl,rfl,rfl⟩

theorem correctionDoesNotRemoveAlternate :
    ∃ c : Context, distortion c = true ∧ distortion (revise c) = false ∧
      reaction c = true ∧ reaction (revise c) = true :=
  ⟨⟨false,false,true,true,true,true⟩,rfl,rfl,rfl,rfl⟩

theorem missingReceiptDoesNotExcludeDistortion :
    ∃ c : Context, receipt c = none ∧ distortion c = true ∧ reaction c = true :=
  ⟨⟨false,false,true,true,false,false⟩,rfl,rfl,rfl⟩

theorem changingObservationLeavesReaction (c : Context) (o : Bool) :
    reaction {c with observed := o} = reaction c := rfl

theorem localizedIntrinsicEffectBlocked
    {C E : Type} (intrinsicC : C → Prop) (intrinsicE : E → Prop)
    (supports : C → E → Prop) (e : E)
    (bridge : intrinsicE e → ∃ c, intrinsicC c ∧ supports c e)
    (h : ∀ c, supports c e → ¬ intrinsicC c) : ¬ intrinsicE e := by
  intro he
  obtain ⟨c, hc, hs⟩ := bridge he
  exact h c hs hc

theorem dependentEffectNotIntrinsic
    (intrinsic dependent : Prop) (exclusive : intrinsic → ¬ dependent)
    (hd : dependent) : ¬ intrinsic :=
  fun hi => exclusive hi hd

theorem unrelatedIntrinsicCauseDoesNotPreventLocalConclusion :
    ∃ (intrinsic : Bool → Prop) (supports : Bool → Unit → Prop),
      (∃ c, intrinsic c) ∧ (∀ c, supports c () → ¬ intrinsic c) ∧
      (∃ c, supports c ()) := by
  refine ⟨fun c => c = true, fun c _ => c = false,
    ⟨true,rfl⟩, ?_, ⟨false,rfl⟩⟩
  intro c hs hi
  exact Bool.noConfusion (hs.symm.trans hi)

theorem revisionEffectExactlyWhenEnabledNoAlternate (c : Context) :
    reaction c ≠ reaction (revise c) ↔
      c.enabled = true ∧ c.alternate = false := by
  cases c with
  | mk s ref r e a o =>
    cases s <;> cases ref <;> cases r <;> cases e <;> cases a <;>
      simp [reaction, distortion, appraisal, revise]

theorem equalReceiptDifferentReaction :
    ∃ x y : Context, receipt x = receipt y ∧
      x.stimulus = y.stimulus ∧ x.rule = y.rule ∧ reaction x ≠ reaction y :=
  ⟨⟨false,false,true,true,false,true⟩, ⟨false,false,true,false,false,true⟩,
    rfl,rfl,rfl,fun h => Bool.noConfusion h⟩

end Madhyamaka.Ch23V06
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V06.intrinsicEffectBlocked
#print axioms Madhyamaka.Ch23V06.noOrdinaryCauseBlocksEffect
#print axioms Madhyamaka.Ch23V06.intrinsicBridgeNotAutomatic
#print axioms Madhyamaka.Ch23V06.ordinaryEfficacyWithoutIntrinsicCause
#print axioms Madhyamaka.Ch23V06.sameInputDifferentAppraisal
#print axioms Madhyamaka.Ch23V06.falseContentActualDistortionAndReaction
#print axioms Madhyamaka.Ch23V06.distortionNotSufficient
#print axioms Madhyamaka.Ch23V06.distortionNotNecessaryWithAlternate
#print axioms Madhyamaka.Ch23V06.distortionNecessaryWithoutAlternate
#print axioms Madhyamaka.Ch23V06.sufficientWithEnabling
#print axioms Madhyamaka.Ch23V06.revisionReversesAppraisal
#print axioms Madhyamaka.Ch23V06.selectiveRevisionChangesReaction
#print axioms Madhyamaka.Ch23V06.correctionDoesNotRemoveAlternate
#print axioms Madhyamaka.Ch23V06.missingReceiptDoesNotExcludeDistortion
#print axioms Madhyamaka.Ch23V06.changingObservationLeavesReaction

#print axioms Madhyamaka.Ch23V06.localizedIntrinsicEffectBlocked
#print axioms Madhyamaka.Ch23V06.dependentEffectNotIntrinsic
#print axioms Madhyamaka.Ch23V06.unrelatedIntrinsicCauseDoesNotPreventLocalConclusion
#print axioms Madhyamaka.Ch23V06.revisionEffectExactlyWhenEnabledNoAlternate
#print axioms Madhyamaka.Ch23V06.equalReceiptDifferentReaction
