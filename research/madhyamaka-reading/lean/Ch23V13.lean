import Lean
namespace Ch23V13

abbrev Trace := Nat → Bool
def Constant (f : Trace) : Prop := ∀ t, f t = f 0
def Changed (f : Trace) : Prop := ∃ t u, f t ≠ f u
def StableUntil (f : Trace) (n : Nat) : Prop := ∀ t, t ≤ n → f t = f 0

theorem constantNoChange (f : Trace) (h : Constant f) : ¬ Changed f := by
  rintro ⟨t,u,hne⟩
  exact hne ((h t).trans (h u).symm)

theorem changedNotConstant (f : Trace) (h : Changed f) : ¬ Constant f :=
  fun c => constantNoChange f c h

theorem noChangeConstant (f : Trace) (h : ¬ Changed f) : Constant f := by
  intro t
  cases ht : f t <;> cases hz : f 0 <;> try rfl
  · exact (h ⟨t,0,by simp [ht,hz]⟩).elim
  · exact (h ⟨t,0,by simp [ht,hz]⟩).elim

theorem constantStable (f : Trace) (h : Constant f) (n : Nat) :
    StableUntil f n := fun t _ => h t

theorem stableShorter (f : Trace) {n m : Nat} (h : StableUntil f n) (hm : m ≤ n) :
    StableUntil f m := fun t ht => h t (Nat.le_trans ht hm)

def still : Trace := fun _ => false
def delayed (n : Nat) : Trace := fun t => decide (n < t)

theorem stillConstant : Constant still := fun _ => rfl

theorem delayedStable (n : Nat) : StableUntil (delayed n) n := by
  intro t ht
  have h0 : ¬ n < 0 := by omega
  have h1 : ¬ n < t := by omega
  simp [delayed,h0,h1]

theorem delayedChanges (n : Nat) : Changed (delayed n) := by
  refine ⟨0,n+1,?_⟩
  have h0 : ¬ n < 0 := by omega
  have h1 : n < n+1 := by omega
  simp [delayed,h0,h1]

theorem boundedStabilityNotPermanence (n : Nat) :
    StableUntil (delayed n) n ∧ ¬ Constant (delayed n) :=
  ⟨delayedStable n,changedNotConstant _ (delayedChanges n)⟩

def window (n : Nat) (f : Trace) (t : Nat) : Option Bool :=
  if t ≤ n then some (f t) else none

theorem prefixDelayedSame (n : Nat) : window n still = window n (delayed n) := by
  funext t
  by_cases h : t ≤ n
  · have h' : ¬ n < t := by omega
    simp [window,still,delayed,h,h']
  · simp [window,h]

theorem prefixNoGlobalDecoder (n : Nat) :
    ¬ ∃ d : (Nat → Option Bool) → Prop, ∀ f, d (window n f) ↔ Constant f := by
  rintro ⟨d,h⟩
  have hp := (h still).mpr stillConstant
  rw [prefixDelayedSame n] at hp
  exact changedNotConstant _ (delayedChanges n) ((h (delayed n)).mp hp)

theorem prefixNextSeparates (n : Nat) :
    window (n+1) still (n+1) ≠ window (n+1) (delayed n) (n+1) := by
  have h : n < n+1 := by omega
  simp [window,still,delayed,h]

theorem prefixMissingNotNegative (n : Nat) :
    window n still (n+1) ≠ some false := by
  have h : ¬ n+1 ≤ n := by omega
  simp [window,h]

theorem prefixSoundChange (n : Nat) (f : Trace) (t u : Nat) (a b : Bool)
    (ht : window n f t = some a) (hu : window n f u = some b)
    (hne : a ≠ b) : Changed f := by
  have h1 : f t = a := by
    unfold window at ht
    split at ht <;> simp_all
  have h2 : f u = b := by
    unfold window at hu
    split at hu <;> simp_all
  exact ⟨t,u,fun e => hne (h1.symm.trans (e.trans h2))⟩

theorem stableAndChangeOutside (n : Nat) :
    StableUntil (delayed n) n ∧ Changed (delayed n) :=
  ⟨delayedStable n,delayedChanges n⟩

-- Same frame and a faithful observation are separate assumptions.
def observed {X Y : Type} (f : Nat → X) (m : X → Y) (t : Nat) : Y := m (f t)

theorem observedDiffImpliesActualDiff {X Y : Type} (f : Nat → X) (m : X → Y)
    {t u : Nat} (h : observed f m t ≠ observed f m u) : f t ≠ f u :=
  fun e => h (congrArg m e)

theorem observedEqWithInjectivity {X Y : Type} (f : Nat → X) (m : X → Y)
    (hm : Function.Injective m) {t u : Nat}
    (h : observed f m t = observed f m u) : f t = f u := hm h

theorem coarseObservationHidesChange :
    observed (delayed 0) (fun _ => false) 0 =
      observed (delayed 0) (fun _ => false) 1 ∧ Changed (delayed 0) := by
  exact ⟨rfl,delayedChanges 0⟩

def varyingObservation (f : Trace) (frame : Nat → Bool) (t : Nat) : Bool :=
  Bool.xor (f t) (frame t)

theorem changingFrameFalseChange :
    Constant still ∧ varyingObservation still (delayed 0) 0 ≠
      varyingObservation still (delayed 0) 1 :=
  ⟨stillConstant,by decide⟩

theorem frameHidesActualChange :
    Changed (delayed 0) ∧ varyingObservation (delayed 0) (delayed 0) 0 =
      varyingObservation (delayed 0) (delayed 0) 1 :=
  ⟨delayedChanges 0,by decide⟩

def targetTrace (target : Bool) : Trace := fun _ => target
def readTarget (selector : Nat → Bool) (t : Nat) : Bool :=
  targetTrace (selector t) t

theorem switchingTargetsNotSameTrajectory :
    Constant (targetTrace false) ∧ Constant (targetTrace true) ∧
      readTarget (delayed 0) 0 ≠ readTarget (delayed 0) 1 :=
  ⟨fun _ => rfl,fun _ => rfl,by decide⟩

-- Error is the conflict of a scoped assertion with a true counter-witness.
def permanenceError (applicable asserted : Prop) (f : Trace) : Prop :=
  applicable ∧ asserted ∧ Changed f

theorem errorRequiresScope (a p : Prop) (f : Trace) (h : permanenceError a p f) : a := h.1

theorem missingScopeNoError (a p : Prop) (f : Trace) (h : ¬ a) :
    ¬ permanenceError a p f := fun e => h e.1

theorem changedWithoutAssertionNotError (f : Trace) :
    ¬ permanenceError True False f := fun e => e.2.1

theorem scopedClaimRefuted (a p : Prop) (f : Trace) (h : permanenceError a p f) :
    ¬ Constant f := changedNotConstant f h.2.2

theorem noErrorDoesNotCertifyConstant :
    ¬ permanenceError False True (delayed 0) ∧ ¬ Constant (delayed 0) :=
  ⟨missingScopeNoError False True _ id,changedNotConstant _ (delayedChanges 0)⟩

theorem noFixedPredicateDoesNotExcludeChange :
    ∃ intrinsicConstant intrinsicChanging : Prop,
      ¬ intrinsicConstant ∧ ¬ intrinsicChanging ∧ Changed (delayed 0) :=
  ⟨False,False,id,id,delayedChanges 0⟩

-- Bounded scope is not necessarily globally exhaustive.
def compareWindow (f : Trace) (n : Nat) : Prop := ∀ t u, t ≤ n → u ≤ n → f t = f u

theorem stableIffPairwise (f : Trace) (n : Nat) :
    StableUntil f n ↔ compareWindow f n := by
  constructor
  · intro h t u ht hu
    exact (h t ht).trans (h u hu).symm
  · intro h t ht
    exact h t 0 ht (Nat.zero_le n)

theorem fullCoverageSufficient {T X : Type} (f : T → X) (base : T)
    (scope : T → Prop) (cover : ∀ t, scope t)
    (h : ∀ t, scope t → f t = f base) : ∀ t, f t = f base :=
  fun t => h t (cover t)


-- World-dependent trajectories: no unconditional one-trace reduction.
def worldTrace (world : Bool) : Trace :=
  if world then delayed 0 else still

theorem worldDependentAtOne :
    worldTrace false 1 ≠ worldTrace true 1 := by decide

theorem noWorldFreeTrajectory :
    ¬ ∃ f : Trace, ∀ world t, worldTrace world t = f t := by
  rintro ⟨f,h⟩
  exact worldDependentAtOne ((h false 1).trans (h true 1).symm)

theorem localStabilityAndChange :
    Constant (worldTrace false) ∧ Changed (worldTrace true) :=
  ⟨stillConstant,delayedChanges 0⟩

theorem noContextIndependentPermanence :
    ¬ ∃ p : Prop, ∀ world, Constant (worldTrace world) ↔ p := by
  rintro ⟨p,h⟩
  have hp := (h false).mp localStabilityAndChange.1
  exact changedNotConstant _ localStabilityAndChange.2 ((h true).mpr hp)
end Ch23V13
#eval Lean.versionString
#print axioms Ch23V13.constantNoChange
#print axioms Ch23V13.changedNotConstant
#print axioms Ch23V13.noChangeConstant
#print axioms Ch23V13.constantStable
#print axioms Ch23V13.stableShorter
#print axioms Ch23V13.stillConstant
#print axioms Ch23V13.delayedStable
#print axioms Ch23V13.delayedChanges
#print axioms Ch23V13.boundedStabilityNotPermanence
#print axioms Ch23V13.prefixDelayedSame
#print axioms Ch23V13.prefixNoGlobalDecoder
#print axioms Ch23V13.prefixNextSeparates
#print axioms Ch23V13.prefixMissingNotNegative
#print axioms Ch23V13.prefixSoundChange
#print axioms Ch23V13.stableAndChangeOutside
#print axioms Ch23V13.observedDiffImpliesActualDiff
#print axioms Ch23V13.observedEqWithInjectivity
#print axioms Ch23V13.coarseObservationHidesChange
#print axioms Ch23V13.changingFrameFalseChange
#print axioms Ch23V13.frameHidesActualChange
#print axioms Ch23V13.switchingTargetsNotSameTrajectory
#print axioms Ch23V13.errorRequiresScope
#print axioms Ch23V13.missingScopeNoError
#print axioms Ch23V13.changedWithoutAssertionNotError
#print axioms Ch23V13.scopedClaimRefuted
#print axioms Ch23V13.noErrorDoesNotCertifyConstant
#print axioms Ch23V13.noFixedPredicateDoesNotExcludeChange
#print axioms Ch23V13.stableIffPairwise
#print axioms Ch23V13.fullCoverageSufficient
#print axioms Ch23V13.worldDependentAtOne
#print axioms Ch23V13.noWorldFreeTrajectory
#print axioms Ch23V13.localStabilityAndChange
#print axioms Ch23V13.noContextIndependentPermanence
