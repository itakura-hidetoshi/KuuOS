import Lean

namespace Madhyamaka.Pass2Dedication01

/-! Model of a consumer of reason-tagged observation requests, derived from a
read-only study of PhaseBank and v0.21. No claim of integration or authority. -/
inductive Reason where
  | missingRow | missingPhase | lengthMismatch | budgetExhausted
  | sameContext | familyExhausted
  deriving DecidableEq, Repr

inductive Action where
  | readRow | readPhase | alignWindow | askBudget | newContext | newTestFamily | hold
  deriving DecidableEq, Repr

def choose : Reason → Action
  | .missingRow => .readRow
  | .missingPhase => .readPhase
  | .lengthMismatch => .alignWindow
  | .budgetExhausted => .askBudget
  | .sameContext => .newContext
  | .familyExhausted => .newTestFamily

def Correct (r : Reason) (a : Action) : Prop := a = choose r

def generic (_r : Reason) : Unit := ()

def decode (a : Unit → Action) (r : Reason) : Action := a (generic r)

theorem typed_correct (r : Reason) : Correct r (choose r) := rfl

theorem choose_injective (r s : Reason) (h : choose r = choose s) : r = s := by
  cases r <;> cases s <;> simp [choose] at h ⊢

theorem different_reason_different_action (r s : Reason) (h : r ≠ s) :
    choose r ≠ choose s := fun he => h (choose_injective r s he)

theorem one_action_not_both (r s : Reason) (h : r ≠ s) (a : Action) :
    ¬ (Correct r a ∧ Correct s a) := by
  rintro ⟨hr,hs⟩
  exact different_reason_different_action r s h (hr.symm.trans hs)

theorem generic_no_decoder :
    ¬ ∃ f : Unit → Action, ∀ r : Reason, Correct r (decode f r) := by
  rintro ⟨f,h⟩
  have hr := h Reason.missingRow
  have hs := h Reason.budgetExhausted
  exact one_action_not_both Reason.missingRow Reason.budgetExhausted
    (by decide) (f ()) ⟨hr,hs⟩

theorem guessed_reason_correct_iff (actual guessed : Reason) :
    Correct actual (choose guessed) ↔ actual = guessed := by
  constructor
  · intro h
    exact (choose_injective guessed actual h).symm
  · rintro rfl
    rfl

def reasons : List Reason :=
  [.missingRow, .missingPhase, .lengthMismatch, .budgetExhausted, .sameContext, .familyExhausted]

def hits (a : Action) : Nat := (reasons.filter (fun r => decide (a = choose r))).length

theorem generic_at_most_one (a : Action) : hits a ≤ 1 := by
  cases a <;> decide

theorem generic_hold_zero : hits .hold = 0 := by decide

theorem typed_all_six :
    (reasons.filter (fun r => decide (choose r = choose r))).length = 6 := by decide

/-! General version: disjoint acceptable-action sets in a common observation
fiber block any policy restricted to that observation. No independence or
hash-collision assumption is necessary. -/
def Adequate {R O A : Type} (q : R → O) (P : R → A → Prop) (f : O → A) : Prop :=
  ∀ r, P r (f (q r))

theorem no_observed_policy_of_disjoint_fiber {R O A : Type} (q : R → O)
    (P : R → A → Prop) (r s : R) (heq : q r = q s)
    (hdis : ∀ a, ¬ (P r a ∧ P s a)) : ¬ ∃ f, Adequate q P f := by
  rintro ⟨f,hf⟩
  apply hdis (f (q r))
  exact ⟨hf r,heq.symm ▸ hf s⟩

theorem full_reason_policy_exists : ∃ f : Reason → Action, Adequate id Correct f :=
  ⟨choose,typed_correct⟩

theorem refinement_transfers_policy {R O O' A : Type} (q : R → O) (q' : R → O')
    (P : R → A → Prop) (g : O' → O) (h : ∀ r, g (q' r) = q r)
    (f : O → A) (hf : Adequate q P f) : Adequate q' P (f ∘ g) := by
  intro r
  change P r (f (g (q' r)))
  rw [h r]
  exact hf r

theorem retrieval_suffices {O : Type} (q : Reason → O) (recover : O → Reason)
    (h : ∀ r, recover (q r) = r) : Adequate q Correct (choose ∘ recover) := by
  intro r
  change Correct r (choose (recover (q r)))
  rw [h]
  rfl

inductive Trigger where
  | unknown | contradicted | stale
  deriving DecidableEq, Repr

structure Detail where
  claim : Nat
  trigger : Trigger
  reason : Reason
  context : Nat
  basis : Nat
  deriving DecidableEq

def legacyKey (d : Detail) : Nat × Trigger := (d.claim,d.trigger)
def reasonKey (d : Detail) : Nat × Trigger × Reason := (d.claim,d.trigger,d.reason)
def versionKey (d : Detail) : Nat × Trigger × Reason × Nat × Nat :=
  (d.claim,d.trigger,d.reason,d.context,d.basis)

def before : Detail := ⟨1,.unknown,.missingRow,0,10⟩
def after : Detail := ⟨1,.unknown,.budgetExhausted,0,11⟩

theorem same_legacy_key : legacyKey before = legacyKey after := rfl
theorem different_reason_key : reasonKey before ≠ reasonKey after := by decide
theorem before_after_different : before ≠ after := by decide
theorem different_next_action : choose before.reason ≠ choose after.reason := by decide
theorem legacy_key_not_injective : ∃ a b : Detail, legacyKey a = legacyKey b ∧ a ≠ b :=
  ⟨before,after,same_legacy_key,before_after_different⟩

theorem legacy_dedup_not_reason_dedup :
    ∃ a b : Detail, legacyKey a = legacyKey b ∧ a.reason ≠ b.reason :=
  ⟨before,after,rfl,by decide⟩

def newBasis : Detail := { before with basis := 12 }
theorem reason_key_still_stale : reasonKey before = reasonKey newBasis := rfl
theorem version_key_differs : versionKey before ≠ versionKey newBasis := by decide

theorem version_key_injective (a b : Detail) (h : versionKey a = versionKey b) : a = b := by
  cases a <;> cases b
  simp [versionKey] at h
  rcases h with ⟨h1,h2,h3,h4,h5⟩
  subst_vars
  rfl

structure Hint where
  reason : Reason
  context : Nat
  basis : Nat
  deriving DecidableEq

def hint (d : Detail) : Hint := ⟨d.reason,d.context,d.basis⟩

def advise (d : Detail) (h : Option Hint) : Action :=
  match h with
  | none => .hold
  | some x =>
    if x.context = d.context ∧ x.basis = d.basis then choose x.reason else .hold

theorem no_hint_holds (d : Detail) : advise d none = .hold := rfl

theorem own_hint_correct (d : Detail) : advise d (some (hint d)) = choose d.reason := by
  simp [advise,hint]

theorem wrong_context_holds (d : Detail) (h : Hint) (hne : h.context ≠ d.context) :
    advise d (some h) = .hold := by
  simp [advise,hne]

theorem wrong_basis_holds (d : Detail) (h : Hint) (hne : h.basis ≠ d.basis) :
    advise d (some h) = .hold := by
  simp [advise,hne]

theorem old_hint_after_change_holds : advise after (some (hint before)) = .hold := by decide

theorem wrong_reason_same_stamp_not_certified :
    ∃ d : Detail, ∃ h : Hint,
      h.context = d.context ∧ h.basis = d.basis ∧ advise d (some h) ≠ choose d.reason := by
  exact ⟨before,⟨.budgetExhausted,0,10⟩,rfl,rfl,by decide⟩

structure Recommendation where
  action : Action
  grantsExecution : Bool
  deriving DecidableEq

def request (d : Detail) (h : Option Hint) : Recommendation :=
  ⟨advise d h,false⟩

theorem no_execution_authority (d : Detail) (h : Option Hint) :
    (request d h).grantsExecution = false := rfl

theorem matching_hint_not_authority (d : Detail) :
    (request d (some (hint d))).action = choose d.reason ∧
    (request d (some (hint d))).grantsExecution = false :=
  ⟨own_hint_correct d,rfl⟩

theorem hold_not_denial_of_proposition :
    ∃ p : Bool, p = true ∧ advise before none = .hold :=
  ⟨true,rfl,rfl⟩

def CommonAction {R O A : Type} (q : R → O) (P : R → A → Prop) : Prop :=
  ∀ o : O, ∃ a : A, ∀ r : R, q r = o → P r a

theorem policy_implies_common {R O A : Type} {q : R → O} {P : R → A → Prop}
    (h : ∃ f, Adequate q P f) : CommonAction q P := by
  obtain ⟨f,hf⟩ := h
  intro o
  refine ⟨f o,?_⟩
  intro r he
  rw [← he]
  exact hf r

theorem common_implies_policy {R O A : Type} {q : R → O} {P : R → A → Prop}
    (h : CommonAction q P) : ∃ f, Adequate q P f := by
  classical
  exact ⟨fun o => Classical.choose (h o),
    fun r => Classical.choose_spec (h (q r)) r rfl⟩

theorem policy_iff_common {R O A : Type} (q : R → O) (P : R → A → Prop) :
    (∃ f, Adequate q P f) ↔ CommonAction q P :=
  ⟨policy_implies_common,common_implies_policy⟩

theorem generic_can_be_adequate_with_shared_action :
    ∃ f : Unit → Action, Adequate generic (fun _ a => a = Action.hold) f :=
  ⟨fun _ => .hold,fun _ => rfl⟩

theorem pairwise_choices_not_global :
    (∀ r s : Fin 3, ∃ a : Fin 3, a ≠ r ∧ a ≠ s) ∧
      ¬ ∃ a : Fin 3, ∀ r : Fin 3, a ≠ r := by
  constructor
  · decide
  · rintro ⟨a,ha⟩
    exact ha a rfl

end Madhyamaka.Pass2Dedication01
#eval Lean.versionString
#print axioms Madhyamaka.Pass2Dedication01.typed_correct
#print axioms Madhyamaka.Pass2Dedication01.choose_injective
#print axioms Madhyamaka.Pass2Dedication01.different_reason_different_action
#print axioms Madhyamaka.Pass2Dedication01.one_action_not_both
#print axioms Madhyamaka.Pass2Dedication01.generic_no_decoder
#print axioms Madhyamaka.Pass2Dedication01.guessed_reason_correct_iff
#print axioms Madhyamaka.Pass2Dedication01.generic_at_most_one
#print axioms Madhyamaka.Pass2Dedication01.generic_hold_zero
#print axioms Madhyamaka.Pass2Dedication01.typed_all_six
#print axioms Madhyamaka.Pass2Dedication01.no_observed_policy_of_disjoint_fiber
#print axioms Madhyamaka.Pass2Dedication01.full_reason_policy_exists
#print axioms Madhyamaka.Pass2Dedication01.refinement_transfers_policy
#print axioms Madhyamaka.Pass2Dedication01.retrieval_suffices
#print axioms Madhyamaka.Pass2Dedication01.same_legacy_key
#print axioms Madhyamaka.Pass2Dedication01.different_reason_key
#print axioms Madhyamaka.Pass2Dedication01.before_after_different
#print axioms Madhyamaka.Pass2Dedication01.different_next_action
#print axioms Madhyamaka.Pass2Dedication01.legacy_key_not_injective
#print axioms Madhyamaka.Pass2Dedication01.legacy_dedup_not_reason_dedup
#print axioms Madhyamaka.Pass2Dedication01.reason_key_still_stale
#print axioms Madhyamaka.Pass2Dedication01.version_key_differs
#print axioms Madhyamaka.Pass2Dedication01.version_key_injective
#print axioms Madhyamaka.Pass2Dedication01.no_hint_holds
#print axioms Madhyamaka.Pass2Dedication01.own_hint_correct
#print axioms Madhyamaka.Pass2Dedication01.wrong_context_holds
#print axioms Madhyamaka.Pass2Dedication01.wrong_basis_holds
#print axioms Madhyamaka.Pass2Dedication01.old_hint_after_change_holds
#print axioms Madhyamaka.Pass2Dedication01.wrong_reason_same_stamp_not_certified
#print axioms Madhyamaka.Pass2Dedication01.no_execution_authority
#print axioms Madhyamaka.Pass2Dedication01.matching_hint_not_authority
#print axioms Madhyamaka.Pass2Dedication01.hold_not_denial_of_proposition
#print axioms Madhyamaka.Pass2Dedication01.policy_implies_common
#print axioms Madhyamaka.Pass2Dedication01.common_implies_policy
#print axioms Madhyamaka.Pass2Dedication01.policy_iff_common
#print axioms Madhyamaka.Pass2Dedication01.generic_can_be_adequate_with_shared_action
#print axioms Madhyamaka.Pass2Dedication01.pairwise_choices_not_global
