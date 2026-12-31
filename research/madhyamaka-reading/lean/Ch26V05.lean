import Lean
namespace Madhyamaka.Ch26V05
-- Operational analogies. Neither upādāna nor bhava is defined by these types.
inductive Mode where
  | sensual | view | observance | selfDoctrine
  deriving DecidableEq, Repr
def acquire (desire opportunity acceptance : Bool) := desire && opportunity && acceptance
def grasp (acquired fixed : Bool) := acquired && fixed
def retain (previous newAcquisition release : Bool) := (previous || newAcquisition) && !release
def carry (grasped previous alternative : Bool) := grasped || previous || alternative
theorem acquisition_requires_desire (d o a : Bool) (h : acquire d o a = true) : d = true := by
  cases d <;> cases o <;> cases a <;> simp_all [acquire]
theorem acquisition_requires_opportunity (d o a : Bool) (h : acquire d o a = true) : o = true := by
  cases d <;> cases o <;> cases a <;> simp_all [acquire]
theorem acquisition_requires_acceptance (d o a : Bool) (h : acquire d o a = true) : a = true := by
  cases d <;> cases o <;> cases a <;> simp_all [acquire]
theorem desire_not_acquire : acquire true false true = false := rfl
theorem acquisition_not_grasp : acquire true true true = true ∧ grasp true false = false := by decide
theorem grasp_requires_acquired (a f : Bool) (h : grasp a f = true) : a = true := by
  cases a <;> cases f <;> simp_all [grasp]
theorem grasp_requires_fixation (a f : Bool) (h : grasp a f = true) : f = true := by
  cases a <;> cases f <;> simp_all [grasp]
theorem stop_new_not_erase : retain true false false = true := rfl
theorem release_clears_model_latch (p n : Bool) : retain p n true = false := by
  cases p <;> cases n <;> rfl
theorem old_support_survives_new_removal : carry false true false = true := rfl
theorem alt_support_survives_grasp_removal : carry false false true = true := rfl
theorem sole_support_removal : carry false false false = false := rfl
theorem carry_true_iff (g p a : Bool) : carry g p a = true ↔ g = true ∨ p = true ∨ a = true := by
  cases g <;> cases p <;> cases a <;> decide
theorem no_grasp_not_no_state : grasp true false = false ∧ carry false true false = true := by decide
-- Revision based on independently supplied support, not a redefinition of observation as truth.
def useRule (support authorized : Bool) := support && authorized
def judgment (support fixation : Bool) := support || fixation
def action (goal ruleUse authorized feasible : Bool) := (goal || ruleUse) && authorized && feasible
theorem supported_rule_without_fixation : useRule true true = true ∧ grasp true false = false := by decide
theorem fixation_not_support : judgment false true = true ∧ useRule false true = false := by decide
theorem revise_supported_preserved : judgment true false = judgment true true := rfl
theorem unsupported_fixation_removed : judgment false true ≠ judgment false false := by decide
theorem no_fixation_not_no_action : grasp true false = false ∧ action true false true true = true := by decide
theorem fixation_not_authority : grasp true true = true ∧ action true true false true = false := by decide
theorem goal_not_grasp : action true false true true = true ∧ grasp false false = false := by decide
theorem same_action_distinct_rule_use : action true false true true = action false true true true ∧ true ≠ false := by decide
theorem action_needs_authority (g r a f : Bool) (h : action g r a f = true) : a = true := by
  cases g <;> cases r <;> cases a <;> cases f <;> simp_all [action]
-- Append-only observation history versus live commitment.
structure Record where
  archived : Bool
  live : Bool
  preserved : Bool
  deriving DecidableEq
def withdraw (r : Record) : Record := ⟨r.archived,false,r.preserved⟩
theorem withdraw_live (r : Record) : (withdraw r).live = false := rfl
theorem withdraw_history (r : Record) : (withdraw r).archived = r.archived := rfl
theorem withdraw_protected (r : Record) : (withdraw r).preserved = r.preserved := rfl
theorem withdraw_idempotent (r : Record) : withdraw (withdraw r) = withdraw r := rfl
theorem distinct_histories_after_withdrawal :
    withdraw ⟨true,true,false⟩ ≠ withdraw ⟨false,true,false⟩ := by decide
theorem withdraw_not_injective :
    ∃ a b : Record, a ≠ b ∧ withdraw a = withdraw b :=
  ⟨⟨true,true,false⟩,⟨true,false,false⟩,by decide,rfl⟩
def restrictUse (permitted current : Bool) := permitted && current
theorem withdrawal_does_not_grant_authority : restrictUse false false = false := rfl
-- Generic fibre obstruction and explicit section criterion.
def Factors {X Y Z : Type} (f : X → Y) (g : X → Z) := ∃ h : Y → Z, ∀ x, g x = h (f x)
theorem constant_fibre {X Y Z : Type} (f : X → Y) (g : X → Z) (h : Factors f g)
    (x y : X) (eq : f x = f y) : g x = g y := by
  obtain ⟨h,hg⟩ := h; rw [hg x,hg y,eq]
theorem collision_no_factor {X Y Z : Type} (f : X → Y) (g : X → Z)
    (x y : X) (e : f x = f y) (ne : g x ≠ g y) : ¬ Factors f g :=
  fun h => ne (constant_fibre f g h x y e)
theorem factor_section {X Y Z : Type} (f : X → Y) (g : X → Z) (pick : Y → X)
    (sec : ∀ y, f (pick y) = y) : Factors f g ↔ ∀ x y, f x = f y → g x = g y := by
  constructor
  · intro h x y e; exact constant_fibre f g h x y e
  · intro h; exact ⟨fun y => g (pick y),fun x => h x (pick (f x)) (sec (f x)).symm⟩
theorem desire_not_grasp_factor :
    ¬ Factors (fun _ : Bool => true) (fun f => grasp (acquire true true true) f) :=
  collision_no_factor _ _ true false rfl (by decide)
theorem action_not_fixation_factor :
    ¬ Factors (fun f : Bool => action (judgment true f) false true true) (fun f => f) :=
  collision_no_factor _ _ true false rfl (by decide)
theorem live_not_history_factor :
    ¬ Factors (fun r : Record => (withdraw r).live) (fun r => r.archived) :=
  collision_no_factor _ _ ⟨true,true,false⟩ ⟨false,true,false⟩ rfl (by decide)
theorem criterion_retained_observation_refines {X Y P : Type} (f : X → Y) (p : X → P)
    (a b : X) (h : (f a,p a) = (f b,p b)) : f a = f b := congrArg Prod.fst h
-- Four classes as a model index, not an exhaustive classification of AI cognition.
def modeValue : Mode → Nat
  | .sensual => 0 | .view => 1 | .observance => 2 | .selfDoctrine => 3
theorem mode_distinct (m n : Mode) (h : modeValue m = modeValue n) : m = n := by
  cases m <;> cases n <;> simp_all [modeValue]
def preferenceProjection (_ : Mode) := true
theorem mode_not_recovered_from_preference :
    ¬ Factors preferenceProjection modeValue :=
  collision_no_factor _ _ .view .observance rfl (by decide)
-- Finite derivations from an independently supplied root. Cycles alone cannot form a proof.
inductive Grounded {N : Type} (root : N → Prop) (edge : N → N → Prop) : N → Prop where
  | base {x : N} : root x → Grounded root edge x
  | step {x y : N} : Grounded root edge x → edge x y → Grounded root edge y
theorem grounded_needs_root {N : Type} {root : N → Prop} {edge : N → N → Prop}
    {x : N} (h : Grounded root edge x) : ∃ y, root y := by
  induction h with
  | base h => exact ⟨_,h⟩
  | step _ _ ih => exact ih
theorem no_root_no_grounded {N : Type} (edge : N → N → Prop) (x : N) :
    ¬ Grounded (fun _ => False) edge x := by
  intro h; obtain ⟨_,hf⟩ := grounded_needs_root h; exact hf
def crossEdge (x y : Bool) := x ≠ y
theorem cycle_exists : crossEdge false true ∧ crossEdge true false := by unfold crossEdge; decide
theorem cycle_without_ground : ¬ Grounded (fun _ : Bool => False) crossEdge true :=
  no_root_no_grounded crossEdge true
theorem cycle_with_root : Grounded (fun b : Bool => b = false) crossEdge true :=
  Grounded.step (x := false) (Grounded.base rfl) (by unfold crossEdge; decide)
theorem grounded_mono_root {N : Type} {p q : N → Prop} {e : N → N → Prop}
    (imp : ∀ x, p x → q x) {x : N} (h : Grounded p e x) : Grounded q e x := by
  induction h with
  | base h => exact Grounded.base (imp _ h)
  | step _ h ih => exact Grounded.step ih h
theorem alternate_root_preserves : Grounded (fun b : Bool => b = true) crossEdge true :=
  Grounded.base rfl
def mutualSupport (a b : Bool) := a = b ∧ b = a
theorem circular_two_models : mutualSupport false false ∧ mutualSupport true true :=
  ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
-- Natural observational equivalence does not resolve direction under intervention.
def naturalDirect (u : Bool) := (u,u)
def naturalShared (u : Bool) := (u,u)
def forceDirect (_u g : Bool) := (g,g)
def forceShared (u g : Bool) := (g,u)
theorem natural_same (u : Bool) : naturalDirect u = naturalShared u := rfl
theorem intervention_difference : forceDirect false true ≠ forceShared false true := by decide
-- Inductive reachability is the least root-containing edge-closed predicate.
def Closed {N : Type} (e : N → N → Prop) (p : N → Prop) :=
  ∀ x y, p x → e x y → p y
theorem grounded_closed {N : Type} (r : N → Prop) (e : N → N → Prop) :
    Closed e (Grounded r e) := fun _ _ h he => Grounded.step h he
theorem grounded_contains_root {N : Type} (r : N → Prop) (e : N → N → Prop) (x : N) :
    r x → Grounded r e x := Grounded.base
theorem grounded_least {N : Type} (r p : N → Prop) (e : N → N → Prop)
    (base : ∀ x, r x → p x) (closed : Closed e p) (x : N) (h : Grounded r e x) : p x := by
  induction h with
  | base hr => exact base _ hr
  | step _ he ih => exact closed _ _ ih he
theorem grounded_decompose {N : Type} (r : N → Prop) (e : N → N → Prop) (x : N) :
    Grounded r e x ↔ r x ∨ ∃ y, Grounded r e y ∧ e y x := by
  constructor
  · intro h; cases h with
    | base h => exact Or.inl h
    | step h he => exact Or.inr ⟨_,h,he⟩
  · intro h; cases h with
    | inl h => exact Grounded.base h
    | inr h => obtain ⟨_,hy,he⟩ := h; exact Grounded.step hy he
theorem grounded_union_roots {N : Type} (p q : N → Prop) (e : N → N → Prop)
    (x : N) (h : Grounded (fun z => p z ∨ q z) e x) :
    Grounded p e x ∨ Grounded q e x := by
  induction h with
  | base hr => cases hr with
    | inl hp => exact Or.inl (Grounded.base hp)
    | inr hq => exact Or.inr (Grounded.base hq)
  | step _ he ih => cases ih with
    | inl hp => exact Or.inl (Grounded.step hp he)
    | inr hq => exact Or.inr (Grounded.step hq he)
theorem grounded_union_iff {N : Type} (p q : N → Prop) (e : N → N → Prop) (x : N) :
    Grounded (fun z => p z ∨ q z) e x ↔ Grounded p e x ∨ Grounded q e x := by
  constructor
  · exact grounded_union_roots p q e x
  · intro h; cases h with
    | inl hp => exact grounded_mono_root (fun _ h => Or.inl h) hp
    | inr hq => exact grounded_mono_root (fun _ h => Or.inr h) hq
theorem unfounded_fixed_point : (∀ x : Bool, True ↔ False ∨ ∃ y : Bool, True ∧ crossEdge y x) := by
  intro x; constructor
  · intro _; exact Or.inr ⟨!x,trivial,by cases x <;> unfold crossEdge <;> decide⟩
  · intro _; trivial
-- Mode flags may overlap or be absent; no exclusivity or exhaustive diagnosis.
def multiMode (m : Mode) := m == Mode.view || m == Mode.observance
theorem mode_overlap : multiMode .view = true ∧ multiMode .observance = true := by decide
theorem no_mode_possible : ∃ f : Mode → Bool, ∀ m, f m = false := ⟨fun _ => false,fun _ => rfl⟩
def governed (r : Bool) (fixed : Bool) (authority : Bool) := judgment r fixed && authority
theorem gate_hides_fixation : governed false true false = governed false false false ∧ true ≠ false := by decide
theorem independent_support_preserves_action : governed true true true = governed true false true := rfl
theorem full_support_withdrawal_discriminates : governed false true true ≠ governed false false true := by decide
#eval Lean.versionString
#print axioms acquisition_requires_desire
#print axioms acquisition_requires_opportunity
#print axioms acquisition_requires_acceptance
#print axioms desire_not_acquire
#print axioms acquisition_not_grasp
#print axioms grasp_requires_acquired
#print axioms grasp_requires_fixation
#print axioms stop_new_not_erase
#print axioms release_clears_model_latch
#print axioms old_support_survives_new_removal
#print axioms alt_support_survives_grasp_removal
#print axioms sole_support_removal
#print axioms carry_true_iff
#print axioms no_grasp_not_no_state
#print axioms supported_rule_without_fixation
#print axioms fixation_not_support
#print axioms revise_supported_preserved
#print axioms unsupported_fixation_removed
#print axioms no_fixation_not_no_action
#print axioms fixation_not_authority
#print axioms goal_not_grasp
#print axioms same_action_distinct_rule_use
#print axioms action_needs_authority
#print axioms withdraw_live
#print axioms withdraw_history
#print axioms withdraw_protected
#print axioms withdraw_idempotent
#print axioms distinct_histories_after_withdrawal
#print axioms withdraw_not_injective
#print axioms withdrawal_does_not_grant_authority
#print axioms constant_fibre
#print axioms collision_no_factor
#print axioms factor_section
#print axioms desire_not_grasp_factor
#print axioms action_not_fixation_factor
#print axioms live_not_history_factor
#print axioms criterion_retained_observation_refines
#print axioms mode_distinct
#print axioms mode_not_recovered_from_preference
#print axioms grounded_needs_root
#print axioms no_root_no_grounded
#print axioms cycle_exists
#print axioms cycle_without_ground
#print axioms cycle_with_root
#print axioms grounded_mono_root
#print axioms alternate_root_preserves
#print axioms circular_two_models
#print axioms natural_same
#print axioms intervention_difference
#print axioms grounded_closed
#print axioms grounded_contains_root
#print axioms grounded_least
#print axioms grounded_decompose
#print axioms grounded_union_roots
#print axioms grounded_union_iff
#print axioms unfounded_fixed_point
#print axioms mode_overlap
#print axioms no_mode_possible
#print axioms gate_hides_fixation
#print axioms independent_support_preserves_action
#print axioms full_support_withdrawal_discriminates
end Madhyamaka.Ch26V05
