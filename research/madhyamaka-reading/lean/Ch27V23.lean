import Lean
namespace Madhyamaka.Ch27V23
variable {A E B : Type}
def Born (f : Option A → E → Option B) (a : Option A) (e : E) : Prop :=
  ∃ b, f a e = some b
def Absent (f : Option A → E → Option B) (a : Option A) (e : E) : Prop :=
  f a e = none
def OutputDiff (f : Option A → E → Option B) (a a' : Option A) (e : E) : Prop :=
  f a e ≠ f a' e
def ButFor (f : Option A → E → Option B) (a : A) (e : E) : Prop :=
  Born f (some a) e ∧ Absent f none e
def ValueChange (f : Option A → E → Option B) (a a' : Option A) (e : E) : Prop :=
  ∃ b b', f a e = some b ∧ f a' e = some b' ∧ b ≠ b'
def Independent (f : Option A → E → Option B) : Prop :=
  ∀ a a' e, f a e = f a' e
variable {f : Option A → E → Option B} {a a' : Option A} {e : E}
theorem born_not_absent (h : Born f a e) : ¬ Absent f a e := by
  intro n
  obtain ⟨b,v⟩ := h
  unfold Absent at n
  have k := v.symm.trans n
  cases k
theorem absent_not_born (h : Absent f a e) : ¬ Born f a e := fun b => born_not_absent b h
theorem born_or_absent (f : Option A → E → Option B) (a : Option A) (e : E) :
    Born f a e ∨ Absent f a e := by
  cases h : f a e with
  | none => exact Or.inr h
  | some b => exact Or.inl ⟨b,h⟩
theorem born_absent_diff (h : Born f a e) (n : Absent f a' e) : OutputDiff f a a' e := by
  intro eq
  unfold Absent at n
  exact born_not_absent h (eq.trans n)
theorem butFor_born {a : A} (h : ButFor f a e) : Born f (some a) e := h.1
theorem butFor_diff {a : A} (h : ButFor f a e) : OutputDiff f (some a) none e := born_absent_diff h.1 h.2
theorem value_change_diff (h : ValueChange f a a' e) : OutputDiff f a a' e := by
  obtain ⟨b,b',hb,hb',ne⟩ := h
  intro eq
  exact ne (Option.some.inj (hb.symm.trans (eq.trans hb')))
theorem value_change_both_born (h : ValueChange f a a' e) : Born f a e ∧ Born f a' e := by
  obtain ⟨b,b',hb,hb',_⟩ := h
  exact ⟨⟨b,hb⟩,⟨b',hb'⟩⟩
theorem value_change_not_existence_change (h : ValueChange f a a' e) :
    ¬ Absent f a e ∧ ¬ Absent f a' e := by
  obtain ⟨x,y⟩ := value_change_both_born h
  exact ⟨born_not_absent x,born_not_absent y⟩
theorem no_diff_transfer_birth (h : f a e = f a' e) : Born f a e ↔ Born f a' e := by
  unfold Born
  rw [h]
theorem independent_no_diff (h : Independent f) : ¬ OutputDiff f a a' e := fun d => d (h a a' e)
theorem independent_no_butFor {a : A} (h : Independent f) : ¬ ButFor f a e :=
  fun b => independent_no_diff h (butFor_diff b)
theorem no_diff_all_independent (h : ∀ a a' e, ¬ OutputDiff f a a' e) : Independent f := by
  classical
  intro a a' e
  apply Classical.byContradiction
  exact h a a' e
def copyOld (a : Option Bool) (_ : Bool) : Option Bool := a
def externalOnly (_ : Option Bool) (e : Bool) : Option Bool := if e then some true else none
def noLater (_ : Option Bool) (_ : Bool) : Option Bool := none
def withBoth (a : Option Bool) (e : Bool) : Option Bool :=
  if (a == some true) && e then some true else none
def eitherSupport (a : Option Bool) (e : Bool) : Option Bool :=
  if (a == some true) || e then some true else none
theorem copy_butFor (a e : Bool) : ButFor copyOld a e := ⟨⟨a,rfl⟩,rfl⟩
theorem copy_value_change (e : Bool) : ValueChange copyOld (some false) (some true) e :=
  ⟨false,true,rfl,rfl,by decide⟩
theorem external_independent : Independent externalOnly := fun _ _ _ => rfl
theorem external_birth_no_old : Born externalOnly none true := ⟨true,rfl⟩
theorem external_birth_no_butFor (a : Bool) : Born externalOnly (some a) true ∧ ¬ ButFor externalOnly a true :=
  ⟨⟨true,rfl⟩,independent_no_butFor external_independent⟩
theorem no_later_at_all (a : Option Bool) (e : Bool) : Absent noLater a e := rfl
theorem old_present_no_later : Absent noLater (some true) true := rfl
theorem old_alone_not_enough : Absent withBoth (some true) false := rfl
theorem external_alone_not_enough : Absent withBoth none true := rfl
theorem joint_gen : ButFor withBoth true true := ⟨⟨true,rfl⟩,rfl⟩
theorem overdetermination :
    Born eitherSupport (some true) true ∧ Born eitherSupport none true ∧ ¬ ButFor eitherSupport true true := by
  refine ⟨⟨true,rfl⟩,⟨true,rfl⟩,?_⟩
  intro h
  exact born_not_absent (f := eitherSupport) (a := none) (e := true) ⟨true,rfl⟩ h.2
theorem other_context_exposes_effect : ButFor eitherSupport true false := ⟨⟨true,rfl⟩,rfl⟩
theorem no_effect_here_not_globally_independent :
    eitherSupport (some true) true = eitherSupport none true ∧ ¬ Independent eitherSupport :=
  ⟨rfl,fun h => independent_no_butFor h other_context_exposes_effect⟩
theorem two_alternatives_single_removal_no_loss :
    Born eitherSupport (some true) true ∧ Born eitherSupport none true ∧
      Born eitherSupport (some true) false ∧ Absent eitherSupport none false :=
  ⟨⟨true,rfl⟩,⟨true,rfl⟩,⟨true,rfl⟩,rfl⟩
structure World where
  predecessorActive : Bool
  storedTrace : Option Bool
  external : Bool
  deriving DecidableEq
def outcome (f : Option Bool → Bool → Option Bool) (w : World) :=
  f w.storedTrace w.external
def vanished (w : World) : Prop := w.predecessorActive = false
def actualBorn (f : Option Bool → Bool → Option Bool) (w : World) : Prop :=
  Born f w.storedTrace w.external
def traceBlank (w : World) : World := {w with storedTrace := none}
def vanish (w : World) : World := {w with predecessorActive := false}
theorem vanished_trace_can_survive :
    vanished ⟨false,some true,false⟩ ∧ actualBorn copyOld ⟨false,some true,false⟩ :=
  ⟨rfl,⟨true,rfl⟩⟩
theorem vanishing_not_erasure (w : World) : (vanish w).storedTrace = w.storedTrace := rfl
theorem vanished_after_vanish (w : World) : vanished (vanish w) := rfl
theorem outcome_unchanged_under_vanish (f : Option Bool → Bool → Option Bool) (w : World) :
    outcome f (vanish w) = outcome f w := rfl
theorem trace_removal_not_same_as_vanish :
    outcome copyOld (vanish ⟨true,some true,false⟩) ≠
      outcome copyOld (traceBlank ⟨true,some true,false⟩) := by decide
theorem vanished_no_birth_possible :
    vanished ⟨false,some true,false⟩ ∧ ¬ actualBorn noLater ⟨false,some true,false⟩ := by
  exact ⟨rfl,absent_not_born rfl⟩
theorem existing_no_birth_possible :
    ¬ vanished ⟨true,some true,false⟩ ∧ ¬ actualBorn noLater ⟨true,some true,false⟩ := by
  constructor
  · simp [vanished]
  · exact absent_not_born rfl
theorem existing_birth_possible :
    ¬ vanished ⟨true,some true,false⟩ ∧ actualBorn copyOld ⟨true,some true,false⟩ := by
  exact ⟨by simp [vanished],⟨true,rfl⟩⟩
theorem same_birth_different_dependency :
    outcome copyOld ⟨false,some true,true⟩ = outcome externalOnly ⟨false,some true,true⟩ ∧
    ButFor copyOld true true ∧ ¬ ButFor externalOnly true true :=
  ⟨rfl,copy_butFor true true,independent_no_butFor external_independent⟩
theorem same_observed_outcome_different_absent_state :
    outcome copyOld ⟨true,some true,false⟩ = outcome copyOld ⟨false,some true,false⟩ ∧
    (⟨true,some true,false⟩ : World) ≠ ⟨false,some true,false⟩ := by decide
def Linked (old new : Bool) : Prop := old = true ∧ new = true
def Separate (_ _ : Bool) : Prop := False
theorem later_exists_without_link : (∃ y : Bool, y = true) ∧ ¬ ∃ y : Bool, Separate true y := by
  exact ⟨⟨true,rfl⟩,fun ⟨_,e⟩ => e⟩
theorem link_witness_implies_later : (∃ y : Bool, Linked true y) → (∃ y : Bool, y = true) := by
  intro ⟨y,e⟩
  exact ⟨y,e.2⟩
def inspect (available : Bool) (x : Option B) : Option (Option B) :=
  if available then some x else none
theorem no_data_not_observed_absent (x : Option B) : inspect false x ≠ inspect true none := by
  simp [inspect]
theorem missing_compatible_with_both :
    inspect false (some true) = inspect false (none : Option Bool) := rfl
def DependentInModel (f : Option A → E → Option B) (a : A) (e : E) : Prop :=
  OutputDiff f (some a) none e
def NoDependentBirth (f : Option A → E → Option B) (a : A) (e : E) : Prop :=
  ¬ (Born f (some a) e ∧ DependentInModel f a e)
theorem no_birth_implies_no_dependent_birth {a : A} (h : Absent f (some a) e) :
    NoDependentBirth f a e := fun k => absent_not_born h k.1
theorem no_dependent_birth_with_birth :
    NoDependentBirth externalOnly true true ∧ Born externalOnly (some true) true := by
  refine ⟨?_,⟨true,rfl⟩⟩
  intro h
  exact independent_no_diff external_independent h.2
theorem dependent_birth_with_same_existence :
    Born copyOld (some true) true ∧ Born copyOld (some false) true ∧
    OutputDiff copyOld (some true) (some false) true := by
  exact ⟨⟨true,rfl⟩,⟨false,rfl⟩,value_change_diff ⟨true,false,rfl,rfl,by decide⟩⟩
theorem observed_absence_different_from_dependence_absence :
    NoDependentBirth externalOnly true true ∧ ¬ Absent externalOnly (some true) true := by
  exact ⟨no_dependent_birth_with_birth.1,born_not_absent no_dependent_birth_with_birth.2⟩
def exclusiveChoice (a : Option Bool) (e : Bool) : Option Bool :=
  if (a == some true) != e then some true else none
theorem globally_dependent_not_monotone :
    ButFor exclusiveChoice true false ∧ Born exclusiveChoice none true ∧
    Absent exclusiveChoice (some true) true :=
  ⟨⟨⟨true,rfl⟩,rfl⟩,⟨true,rfl⟩,rfl⟩
def nextState : Bool × Nat → Option (Bool × Nat)
  | (false, _) => none
  | (true,n) => some (true,n+1)
theorem local_terminal_other_series :
    nextState (false,0) = none ∧ ∀ n, nextState (true,n) = some (true,n+1) :=
  ⟨rfl,fun _ => rfl⟩
theorem no_link_from_terminal (y : Bool × Nat) : nextState (false,0) ≠ some y := by
  intro h
  cases h
def finiteNext (n : Nat) : Option Nat := if n = 0 then some 1 else none
theorem finite_later_without_unbounded_series :
    finiteNext 0 = some 1 ∧ finiteNext 1 = none := ⟨rfl,rfl⟩
end Madhyamaka.Ch27V23
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V23.born_not_absent
#print axioms Madhyamaka.Ch27V23.absent_not_born
#print axioms Madhyamaka.Ch27V23.born_or_absent
#print axioms Madhyamaka.Ch27V23.born_absent_diff
#print axioms Madhyamaka.Ch27V23.butFor_born
#print axioms Madhyamaka.Ch27V23.butFor_diff
#print axioms Madhyamaka.Ch27V23.value_change_diff
#print axioms Madhyamaka.Ch27V23.value_change_both_born
#print axioms Madhyamaka.Ch27V23.value_change_not_existence_change
#print axioms Madhyamaka.Ch27V23.no_diff_transfer_birth
#print axioms Madhyamaka.Ch27V23.independent_no_diff
#print axioms Madhyamaka.Ch27V23.independent_no_butFor
#print axioms Madhyamaka.Ch27V23.no_diff_all_independent
#print axioms Madhyamaka.Ch27V23.copy_butFor
#print axioms Madhyamaka.Ch27V23.copy_value_change
#print axioms Madhyamaka.Ch27V23.external_independent
#print axioms Madhyamaka.Ch27V23.external_birth_no_old
#print axioms Madhyamaka.Ch27V23.external_birth_no_butFor
#print axioms Madhyamaka.Ch27V23.no_later_at_all
#print axioms Madhyamaka.Ch27V23.old_present_no_later
#print axioms Madhyamaka.Ch27V23.old_alone_not_enough
#print axioms Madhyamaka.Ch27V23.external_alone_not_enough
#print axioms Madhyamaka.Ch27V23.joint_gen
#print axioms Madhyamaka.Ch27V23.overdetermination
#print axioms Madhyamaka.Ch27V23.other_context_exposes_effect
#print axioms Madhyamaka.Ch27V23.no_effect_here_not_globally_independent
#print axioms Madhyamaka.Ch27V23.two_alternatives_single_removal_no_loss
#print axioms Madhyamaka.Ch27V23.vanished_trace_can_survive
#print axioms Madhyamaka.Ch27V23.vanishing_not_erasure
#print axioms Madhyamaka.Ch27V23.vanished_after_vanish
#print axioms Madhyamaka.Ch27V23.outcome_unchanged_under_vanish
#print axioms Madhyamaka.Ch27V23.trace_removal_not_same_as_vanish
#print axioms Madhyamaka.Ch27V23.vanished_no_birth_possible
#print axioms Madhyamaka.Ch27V23.existing_no_birth_possible
#print axioms Madhyamaka.Ch27V23.existing_birth_possible
#print axioms Madhyamaka.Ch27V23.same_birth_different_dependency
#print axioms Madhyamaka.Ch27V23.same_observed_outcome_different_absent_state
#print axioms Madhyamaka.Ch27V23.later_exists_without_link
#print axioms Madhyamaka.Ch27V23.link_witness_implies_later
#print axioms Madhyamaka.Ch27V23.no_data_not_observed_absent
#print axioms Madhyamaka.Ch27V23.missing_compatible_with_both
#print axioms Madhyamaka.Ch27V23.no_birth_implies_no_dependent_birth
#print axioms Madhyamaka.Ch27V23.no_dependent_birth_with_birth
#print axioms Madhyamaka.Ch27V23.dependent_birth_with_same_existence
#print axioms Madhyamaka.Ch27V23.observed_absence_different_from_dependence_absence
#print axioms Madhyamaka.Ch27V23.globally_dependent_not_monotone
#print axioms Madhyamaka.Ch27V23.local_terminal_other_series
#print axioms Madhyamaka.Ch27V23.no_link_from_terminal
#print axioms Madhyamaka.Ch27V23.finite_later_without_unbounded_series
