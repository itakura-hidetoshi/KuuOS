import Lean
namespace Madhyamaka.Ch26V06
-- A temporal model of judgment, not an ontology of birth and death.
def mediated {A B C : Type} (f : A → B) (g : B → C) (a : A) := g (f a)
theorem same_mediator_same_result {A B C : Type} (f : A → B) (g : B → C) {x y : A}
    (h : f x = f y) : mediated f g x = mediated f g y := congrArg g h
theorem result_diff_mediator_diff {A B C : Type} (f : A → B) (g : B → C) {x y : A}
    (h : mediated f g x ≠ mediated f g y) : f x ≠ f y :=
  fun e => h (same_mediator_same_result f g e)
theorem mediator_recovery_if_injective {A B C : Type} (f : A → B) (g : B → C)
    (inj : ∀ u v, g u = g v → u = v) {x y : A}
    (h : mediated f g x = mediated f g y) : f x = f y := inj _ _ h
theorem mediator_recovery_fails : ∃ x y : Bool, x ≠ y ∧ mediated id (fun _ => true) x = mediated id (fun _ => true) y :=
  ⟨false,true,by decide,rfl⟩
def Factors {A B C : Type} (observe : A → B) (target : A → C) :=
  ∃ decoder : B → C, ∀ x, decoder (observe x) = target x
theorem factor_fiber {A B C : Type} {o : A → B} {t : A → C} (h : Factors o t)
    {x y : A} (e : o x = o y) : t x = t y := by
  obtain ⟨d,hd⟩ := h
  rw [← hd x, ← hd y, e]
theorem collision_blocks {A B C : Type} {o : A → B} {t : A → C}
    {x y : A} (e : o x = o y) (n : t x ≠ t y) : ¬ Factors o t :=
  fun h => n (factor_fiber h e)
theorem factor_on_section {A B C : Type} {o : A → B} {t : A → C}
    (s : B → A) (hs : ∀ b, o (s b) = b)
    (hf : ∀ x y, o x = o y → t x = t y) : Factors o t :=
  ⟨fun b => t (s b),fun x => hf _ _ (hs (o x))⟩
theorem factor_comp {A B C D : Type} {o : A → B} {t : A → C} {u : A → D}
    (h : Factors o t) (h' : Factors t u) : Factors o u := by
  obtain ⟨d,hd⟩ := h
  obtain ⟨e,he⟩ := h'
  exact ⟨fun b => e (d b),fun a => by change e (d (o a)) = u a; rw [hd,he]⟩
-- Two causal models agree on every naturally attained observation.
def via (_a m : Bool) : Bool := m
def bypass (a _m : Bool) : Bool := a
theorem natural_equivalent (a : Bool) : via a a = bypass a a := rfl
theorem all_natural_equivalent : ∀ a, via a a = bypass a a := natural_equivalent
theorem intervention_diff : via true false ≠ bypass true false := by decide
theorem intervene_other_diff : via false true ≠ bypass false true := by decide
theorem no_model_from_natural : ¬ Factors (fun w : Bool => if w then via true true else bypass true true)
    (fun w => if w then via true false else bypass true false) :=
  collision_blocks (x := true) (y := false) rfl (by decide)
def joint (a b : Bool) := a && b
def alternate (a b : Bool) := a || b
theorem joint_needs_left (b : Bool) : joint false b = false := rfl
theorem joint_needs_right (a : Bool) : joint a false = false := by cases a <;> rfl
theorem alternate_survives_left : alternate false true = true := rfl
theorem alternate_survives_right : alternate true false = true := rfl
theorem joint_same_natural (a : Bool) : joint a a = alternate a a := by cases a <;> rfl
theorem joint_different_intervention : joint true false ≠ alternate true false := by decide
-- A newly formed judgment is distinct from its continued presence.
def update (old fresh : Bool) : Bool := old || fresh
def born (old fresh : Bool) := !old && fresh
theorem new_present (o f : Bool) (h : born o f = true) : update o f = true := by
  cases o <;> cases f <;> simp_all [born,update]
theorem presence_without_birth : update true false = true ∧ born true false = false := ⟨rfl,rfl⟩
theorem two_routes_same_presence : update true false = update false true := rfl
theorem two_routes_different_birth : born true false ≠ born false true := by decide
theorem no_birth_from_presence : ¬ Factors (fun p : Bool × Bool => update p.1 p.2)
    (fun p => born p.1 p.2) :=
  collision_blocks (x := (true,false)) (y := (false,true)) rfl (by decide)
-- A time-inhomogeneous causal chain.
def run {S : Type} (step : Nat → S → S) : Nat → S → Nat → S
  | _, s, 0 => s
  | t, s, n+1 => run step (t+1) (step t s) n
theorem run_append {S : Type} (step : Nat → S → S) (t : Nat) (s : S) (m n : Nat) :
    run step t s (m+n) = run step (t+m) (run step t s m) n := by
  induction m generalizing t s with
  | zero => simp [run]
  | succ m ih =>
    rw [show m+1+n = (m+n)+1 by omega, run, ih]
    rw [show t+1+m = t+(m+1) by omega]
    rfl
theorem run_same_state {S : Type} (step : Nat → S → S) (t m n : Nat) (x y : S)
    (h : run step t x m = run step t y m) :
    run step t x (m+n) = run step t y (m+n) := by rw [run_append,run_append,h]
theorem run_stationary {S : Type} (step : Nat → S → S) (s : S)
    (h : ∀ t, step t s = s) (t n : Nat) : run step t s n = s := by
  induction n generalizing t with
  | zero => rfl
  | succ n ih => simp only [run,h,ih]
def retain (fresh : Nat → Bool) (t : Nat) (s : Bool) := s || fresh t
theorem no_new_input_retains (t n : Nat) (s : Bool) :
    run (retain fun _ => false) t s n = s :=
  run_stationary _ s (by intro k; cases s <;> rfl) t n
theorem retained_true (fresh : Nat → Bool) (t n : Nat) : run (retain fresh) t true n = true :=
  run_stationary _ true (fun _ => rfl) t n
def reset (_ : Nat) (_ : Bool) := false
theorem reset_after_step (t n : Nat) (s : Bool) : run reset t s (n+1) = false := by
  change run reset (t+1) false n = false
  exact run_stationary reset false (fun _ => rfl) _ _
theorem retention_vs_reset : run (retain fun _ => false) 0 true 3 ≠ run reset 0 true 3 := by decide
-- Same endpoint does not identify path, formation time, or temporal order.
def pulse (k : Nat) (t : Nat) : Bool := decide (k = t)
theorem early_late_same_endpoint :
    run (retain (pulse 0)) 0 false 2 = run (retain (pulse 1)) 0 false 2 := by decide
theorem early_late_different_intermediate :
    run (retain (pulse 0)) 0 false 1 ≠ run (retain (pulse 1)) 0 false 1 := by decide
theorem no_intermediate_from_endpoint : ¬ Factors
    (fun k : Bool => run (retain (pulse (if k then 0 else 1))) 0 false 2)
    (fun k => run (retain (pulse (if k then 0 else 1))) 0 false 1) :=
  collision_blocks (x := true) (y := false) (by decide) (by decide)
-- A later judgment can be produced through distinct conditional routes.
def nextJudgment (prior independent : Bool) := prior || independent
theorem withdrawing_prior_not_enough : nextJudgment false true = true := rfl
theorem withdrawing_all_sufficient : nextJudgment false false = false := rfl
-- Judgment-generating rules are themselves conditional objects.
def revise (rule : Bool → Bool) (evidence : Bool) : Bool → Bool :=
  if evidence then not else rule
theorem revision_changes_later_response :
    revise id true false ≠ revise id false false := by decide
theorem current_agreement_not_future_rule :
    (id false = (fun _ : Bool => false) false) ∧
    (id true ≠ (fun _ : Bool => false) true) := by decide
def ProtectedAgreement {A B : Type} (p : A → Prop) (f g : A → B) :=
  ∀ a, p a → f a = g a
theorem protected_refl {A B : Type} (p : A → Prop) (f : A → B) :
    ProtectedAgreement p f f := fun _ _ => rfl
theorem protected_chain {A B : Type} {p : A → Prop} {f g h : A → B}
    (a : ProtectedAgreement p f g) (b : ProtectedAgreement p g h) :
    ProtectedAgreement p f h := fun x hx => (a x hx).trans (b x hx)
theorem protected_local_not_global :
    ProtectedAgreement (fun b : Bool => b = false) id (fun _ => false) ∧
    id true ≠ (fun _ : Bool => false) true := by
  constructor
  · intro b h; cases b <;> simp_all
  · decide
theorem protected_composition {A B C : Type} {p : A → Prop} {q : B → Prop}
    {f g : A → B} {h k : B → C}
    (a : ProtectedAgreement p f g) (b : ProtectedAgreement q h k)
    (closed : ∀ x, p x → q (g x)) :
    ProtectedAgreement p (fun x => h (f x)) (fun x => k (g x)) := by
  intro x hx
  change h (f x) = k (g x)
  rw [a x hx, b (g x) (closed x hx)]
end Madhyamaka.Ch26V06
#eval Lean.versionString
#print axioms Madhyamaka.Ch26V06.same_mediator_same_result
#print axioms Madhyamaka.Ch26V06.result_diff_mediator_diff
#print axioms Madhyamaka.Ch26V06.mediator_recovery_if_injective
#print axioms Madhyamaka.Ch26V06.mediator_recovery_fails
#print axioms Madhyamaka.Ch26V06.factor_fiber
#print axioms Madhyamaka.Ch26V06.collision_blocks
#print axioms Madhyamaka.Ch26V06.factor_on_section
#print axioms Madhyamaka.Ch26V06.factor_comp
#print axioms Madhyamaka.Ch26V06.natural_equivalent
#print axioms Madhyamaka.Ch26V06.all_natural_equivalent
#print axioms Madhyamaka.Ch26V06.intervention_diff
#print axioms Madhyamaka.Ch26V06.intervene_other_diff
#print axioms Madhyamaka.Ch26V06.no_model_from_natural
#print axioms Madhyamaka.Ch26V06.joint_needs_left
#print axioms Madhyamaka.Ch26V06.joint_needs_right
#print axioms Madhyamaka.Ch26V06.alternate_survives_left
#print axioms Madhyamaka.Ch26V06.alternate_survives_right
#print axioms Madhyamaka.Ch26V06.joint_same_natural
#print axioms Madhyamaka.Ch26V06.joint_different_intervention
#print axioms Madhyamaka.Ch26V06.new_present
#print axioms Madhyamaka.Ch26V06.presence_without_birth
#print axioms Madhyamaka.Ch26V06.two_routes_same_presence
#print axioms Madhyamaka.Ch26V06.two_routes_different_birth
#print axioms Madhyamaka.Ch26V06.no_birth_from_presence
#print axioms Madhyamaka.Ch26V06.run_append
#print axioms Madhyamaka.Ch26V06.run_same_state
#print axioms Madhyamaka.Ch26V06.run_stationary
#print axioms Madhyamaka.Ch26V06.no_new_input_retains
#print axioms Madhyamaka.Ch26V06.retained_true
#print axioms Madhyamaka.Ch26V06.reset_after_step
#print axioms Madhyamaka.Ch26V06.retention_vs_reset
#print axioms Madhyamaka.Ch26V06.early_late_same_endpoint
#print axioms Madhyamaka.Ch26V06.early_late_different_intermediate
#print axioms Madhyamaka.Ch26V06.no_intermediate_from_endpoint
#print axioms Madhyamaka.Ch26V06.withdrawing_prior_not_enough
#print axioms Madhyamaka.Ch26V06.withdrawing_all_sufficient
#print axioms Madhyamaka.Ch26V06.revision_changes_later_response
#print axioms Madhyamaka.Ch26V06.current_agreement_not_future_rule
#print axioms Madhyamaka.Ch26V06.protected_refl
#print axioms Madhyamaka.Ch26V06.protected_chain
#print axioms Madhyamaka.Ch26V06.protected_local_not_global
#print axioms Madhyamaka.Ch26V06.protected_composition
