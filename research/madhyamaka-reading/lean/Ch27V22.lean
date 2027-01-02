import Lean
namespace Madhyamaka.Ch27V22
def supported (fuel air : Nat → Bool) (t : Nat) : Bool := fuel t && air t
def live (c : Nat → Bool) (initial : Bool) : Nat → Bool
  | 0 => initial
  | n+1 => live c initial n && c n
theorem live_initial (c : Nat → Bool) (i : Bool) : live c i 0 = i := rfl
theorem live_succ (c : Nat → Bool) (i : Bool) (n : Nat) :
    live c i (n+1) = (live c i n && c n) := rfl
theorem live_requires_previous {c : Nat → Bool} {i : Bool} {n : Nat}
    (h : live c i (n+1) = true) : live c i n = true := by
  simp [live] at h
  exact h.1
theorem live_requires_condition {c : Nat → Bool} {i : Bool} {n : Nat}
    (h : live c i (n+1) = true) : c n = true := by
  simp [live] at h
  exact h.2
theorem maintained {c : Nat → Bool} {i : Bool} {n : Nat} (a : live c i n = true) (b : c n = true) :
    live c i (n+1) = true := by simp [live,a,b]
theorem lack_stops (c : Nat → Bool) (i : Bool) (n : Nat) (h : c n = false) :
    live c i (n+1) = false := by simp [live,h]
theorem stopped_stays_stopped (c : Nat → Bool) (i : Bool) (n : Nat) (h : live c i n = false) :
    live c i (n+1) = false := by simp [live,h]
theorem live_prefix_iff (c : Nat → Bool) (i : Bool) (n : Nat) :
    live c i n = true ↔ i = true ∧ ∀ k < n, c k = true := by
  induction n with
  | zero => simp [live]
  | succ n ih =>
    constructor
    · intro h
      obtain ⟨hi,hp⟩ := ih.mp (live_requires_previous h)
      refine ⟨hi,?_⟩
      intro k hk
      by_cases e : k = n
      · subst k
        exact live_requires_condition h
      · exact hp k (by omega)
    · intro ⟨hi,h⟩
      exact maintained (ih.mpr ⟨hi,fun k hk => h k (by omega)⟩) (h n (by omega))
theorem all_live (c : Nat → Bool) (i : Bool) (h : i = true) (all : ∀ k, c k = true) :
    ∀ n, live c i n = true := fun n => (live_prefix_iff c i n).mpr ⟨h,fun k _ => all k⟩
theorem initial_false (c : Nat → Bool) (n : Nat) : live c false n = false := by
  induction n with
  | zero => rfl
  | succ n ih => exact stopped_stays_stopped c false n ih
theorem earlier_stop (c : Nat → Bool) (i : Bool) (n m : Nat) (h : live c i n = false) :
    live c i (n+m) = false := by
  induction m with
  | zero => exact h
  | succ m ih => exact stopped_stays_stopped c i (n+m) ih
theorem stopped_even_after_recovery (c : Nat → Bool) (i : Bool) (n m : Nat)
    (h : c n = false) : live c i (n+1+m) = false :=
  earlier_stop c i (n+1) m (lack_stops c i n h)
theorem first_lack (c : Nat → Bool) (n : Nat) (h : ∀ k < n, c k = true) (e : c n = false) :
    live c true n = true ∧ live c true (n+1) = false :=
  ⟨(live_prefix_iff c true n).mpr ⟨rfl,h⟩,lack_stops c true n e⟩
theorem two_conditions (fuel air : Nat → Bool) (i : Bool) (n : Nat) :
    live (supported fuel air) i (n+1) = true →
      live (supported fuel air) i n = true ∧ fuel n = true ∧ air n = true := by
  intro h
  have e := live_requires_condition h
  simp [supported] at e
  exact ⟨live_requires_previous h,e.1,e.2⟩
theorem fuel_not_enough (fuel air : Nat → Bool) (i : Bool) (n : Nat) (h : air n = false) :
    live (supported fuel air) i (n+1) = false := by
  apply lack_stops
  simp [supported,h]
theorem air_not_enough (fuel air : Nat → Bool) (i : Bool) (n : Nat) (h : fuel n = false) :
    live (supported fuel air) i (n+1) = false := by
  apply lack_stops
  simp [supported,h]
theorem joint_support_requires_initial : supported (fun _ => true) (fun _ => true) 0 = true ∧
    live (fun _ => true) false 1 = false := ⟨rfl,rfl⟩
def relightStep (prev support ignite : Bool) : Bool := support && (prev || ignite)
def relight (c ignition : Nat → Bool) (initial : Bool) : Nat → Bool
  | 0 => initial
  | n+1 => relightStep (relight c ignition initial n) (c n) (ignition n)
theorem relight_without_ignition (p c : Bool) : relightStep p c false = (p && c) := by
  cases p <;> cases c <;> rfl
theorem relight_equiv (c : Nat → Bool) (i : Bool) (n : Nat) :
    relight c (fun _ => false) i n = live c i n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [relight,live,ih,relight_without_ignition]
theorem ignite_required_after_extinction (c ignition : Nat → Bool) (i : Bool) (n : Nat)
    (off : relight c ignition i n = false) (on : relight c ignition i (n+1) = true) :
    c n = true ∧ ignition n = true := by
  simpa [relight,relightStep,off] using on
theorem ignite_not_enough (p : Bool) : relightStep p false true = false := rfl
theorem support_without_ignition_not_restart : relightStep false true false = false := rfl
theorem restart_possible : relightStep false true true = true := rfl
theorem maintained_or_relight_same_result :
    relightStep true true false = relightStep false true true := rfl
def sourceTag (p c ignition : Bool) : Option Bool :=
  if c then if p then some false else if ignition then some true else none else none
theorem maintained_restart_different_tag :
    sourceTag true true false ≠ sourceTag false true true := by decide
theorem tag_sound (p c ignition : Bool) :
    (∃ b, sourceTag p c ignition = some b) ↔ relightStep p c ignition = true := by
  cases p <;> cases c <;> cases ignition <;> simp [sourceTag,relightStep]
theorem sourceTag_maintenance (p c ignition : Bool) (h : sourceTag p c ignition = some false) :
    p = true ∧ c = true := by
  cases p <;> cases c <;> cases ignition <;> simp_all [sourceTag]
theorem sourceTag_restart (p c ignition : Bool) (h : sourceTag p c ignition = some true) :
    p = false ∧ c = true ∧ ignition = true := by
  cases p <;> cases c <;> cases ignition <;> simp_all [sourceTag]
def readCondition (available c : Bool) : Option Bool := if available then some c else none
theorem missing_not_false (c : Bool) : readCondition false c ≠ readCondition true false := by
  simp [readCondition]
theorem missing_both_possible : readCondition false true = readCondition false false := rfl
theorem missing_forecast_conflict :
    readCondition false true = readCondition false false ∧ relightStep true true false ≠ relightStep true false false := by
  exact ⟨rfl,by decide⟩
theorem shared_prefix (a b : Nat → Bool) (i : Bool) (n : Nat) (eq : ∀ k < n, a k = b k) :
    live a i n = live b i n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [live]
    rw [ih (fun k hk => eq k (by omega)),eq n (by omega)]
def cutoff (n k : Nat) : Bool := decide (k < n)
theorem finite_window_same (n : Nat) : ∀ k ≤ n, live (fun _ => true) true k = live (cutoff n) true k := by
  intro k hk
  apply shared_prefix
  intro j hj
  have h : j < n := by omega
  simp [cutoff,h]
theorem future_diff (n : Nat) :
    live (fun _ => true) true (n+1) ≠ live (cutoff n) true (n+1) := by
  rw [all_live _ true rfl (fun _ => rfl),lack_stops (cutoff n) true n (by simp [cutoff])]
  decide
theorem finite_history_both_futures (n : Nat) :
    (∀ k ≤ n, live (fun _ => true) true k = live (cutoff n) true k) ∧
    live (fun _ => true) true (n+1) ≠ live (cutoff n) true (n+1) :=
  ⟨finite_window_same n,future_diff n⟩
def token (n : Nat) := (n,true)
def readRole (x : Nat × Bool) := x.2
theorem distinct_successive_token (n : Nat) : token n ≠ token (n+1) := by
  intro h
  have e := congrArg Prod.fst h
  change n = n+1 at e
  omega
theorem same_role_all_tokens (n m : Nat) : readRole (token n) = readRole (token m) := rfl
theorem every_token_new_but_function_stable (n : Nat) :
    token n ≠ token (n+1) ∧ readRole (token n) = readRole (token (n+1)) :=
  ⟨distinct_successive_token n,rfl⟩
def Allowed (c : Nat → Bool) (t : Nat) (x y : Bool) : Prop :=
  y = true → x = true ∧ c t = true
def Actual (c : Nat → Bool) (t : Nat) (x y : Bool) : Prop :=
  y = (x && c t)
theorem actual_allowed (c : Nat → Bool) (t : Nat) (x y : Bool) (h : Actual c t x y) :
    Allowed c t x y := by
  intro e
  unfold Actual at h
  rw [e] at h
  have k := h.symm
  simp at k
  exact k
theorem allowed_not_actual : Allowed (fun _ => true) 0 true false ∧
    ¬ Actual (fun _ => true) 0 true false := by
  constructor
  · intro h
    contradiction
  · simp [Actual]
def alternatives (a b : Bool) : Bool := a || b
theorem single_loss_not_joint_loss : alternatives false true = true := rfl
theorem both_loss : alternatives false false = false := rfl
theorem factorization_not_causal_identity :
    supported (fun _ => true) (fun _ => false) 0 =
      supported (fun _ => false) (fun _ => true) 0 ∧
    (fun (_ : Nat) => true) 0 ≠ (fun (_ : Nat) => false) 0 := by
  exact ⟨rfl,by decide⟩
def chained (x y : Nat × Bool) : Prop := y.1 = x.1 + 1 ∧ x.2 = true ∧ y.2 = true
theorem linked_tokens (n : Nat) : chained (token n) (token (n+1)) := ⟨rfl,rfl,rfl⟩
theorem equal_role_not_linked (n : Nat) :
    readRole (token n) = readRole (token (n+2)) ∧ ¬ chained (token n) (token (n+2)) := by
  refine ⟨rfl,?_⟩
  intro h
  have e := h.1
  change n+2 = n+1 at e
  omega
theorem same_tokens_different_relations (n : Nat) :
    chained (token n) (token (n+1)) ∧ ¬ (fun (_ _ : Nat × Bool) => False) (token n) (token (n+1)) :=
  ⟨linked_tokens n,fun h => h⟩
def alternateRelight (p c i : Bool) := (p && c) || i
theorem restart_rule_difference : relightStep false false true ≠ alternateRelight false false true := by decide
theorem rules_agree_without_ignition (p c : Bool) :
    relightStep p c false = alternateRelight p c false := by
  cases p <;> cases c <;> rfl
end Madhyamaka.Ch27V22
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V22.live_initial
#print axioms Madhyamaka.Ch27V22.live_succ
#print axioms Madhyamaka.Ch27V22.live_requires_previous
#print axioms Madhyamaka.Ch27V22.live_requires_condition
#print axioms Madhyamaka.Ch27V22.maintained
#print axioms Madhyamaka.Ch27V22.lack_stops
#print axioms Madhyamaka.Ch27V22.stopped_stays_stopped
#print axioms Madhyamaka.Ch27V22.live_prefix_iff
#print axioms Madhyamaka.Ch27V22.all_live
#print axioms Madhyamaka.Ch27V22.initial_false
#print axioms Madhyamaka.Ch27V22.earlier_stop
#print axioms Madhyamaka.Ch27V22.stopped_even_after_recovery
#print axioms Madhyamaka.Ch27V22.first_lack
#print axioms Madhyamaka.Ch27V22.two_conditions
#print axioms Madhyamaka.Ch27V22.fuel_not_enough
#print axioms Madhyamaka.Ch27V22.air_not_enough
#print axioms Madhyamaka.Ch27V22.joint_support_requires_initial
#print axioms Madhyamaka.Ch27V22.relight_without_ignition
#print axioms Madhyamaka.Ch27V22.relight_equiv
#print axioms Madhyamaka.Ch27V22.ignite_required_after_extinction
#print axioms Madhyamaka.Ch27V22.ignite_not_enough
#print axioms Madhyamaka.Ch27V22.support_without_ignition_not_restart
#print axioms Madhyamaka.Ch27V22.restart_possible
#print axioms Madhyamaka.Ch27V22.maintained_or_relight_same_result
#print axioms Madhyamaka.Ch27V22.maintained_restart_different_tag
#print axioms Madhyamaka.Ch27V22.tag_sound
#print axioms Madhyamaka.Ch27V22.sourceTag_maintenance
#print axioms Madhyamaka.Ch27V22.sourceTag_restart
#print axioms Madhyamaka.Ch27V22.missing_not_false
#print axioms Madhyamaka.Ch27V22.missing_both_possible
#print axioms Madhyamaka.Ch27V22.missing_forecast_conflict
#print axioms Madhyamaka.Ch27V22.shared_prefix
#print axioms Madhyamaka.Ch27V22.finite_window_same
#print axioms Madhyamaka.Ch27V22.future_diff
#print axioms Madhyamaka.Ch27V22.finite_history_both_futures
#print axioms Madhyamaka.Ch27V22.distinct_successive_token
#print axioms Madhyamaka.Ch27V22.same_role_all_tokens
#print axioms Madhyamaka.Ch27V22.every_token_new_but_function_stable
#print axioms Madhyamaka.Ch27V22.actual_allowed
#print axioms Madhyamaka.Ch27V22.allowed_not_actual
#print axioms Madhyamaka.Ch27V22.single_loss_not_joint_loss
#print axioms Madhyamaka.Ch27V22.both_loss
#print axioms Madhyamaka.Ch27V22.factorization_not_causal_identity
#print axioms Madhyamaka.Ch27V22.linked_tokens
#print axioms Madhyamaka.Ch27V22.equal_role_not_linked
#print axioms Madhyamaka.Ch27V22.same_tokens_different_relations
#print axioms Madhyamaka.Ch27V22.restart_rule_difference
#print axioms Madhyamaka.Ch27V22.rules_agree_without_ignition
