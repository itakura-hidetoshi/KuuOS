import Lean
namespace Madhyamaka.Ch23V23
-- A finite, conditional state-transition model, not a definition of avidyā.
structure State where
  root : Bool
  mid : Bool
  tail : Bool
  deriving DecidableEq, Repr
def zero : State := ⟨false,false,false⟩
def full : State := ⟨true,true,true⟩
def step (u : Bool) (s : State) : State := ⟨u,s.root,s.mid⟩
def run (u : Bool) : Nat → State → State
  | 0,s => s
  | n+1,s => step u (run u n s)
theorem root_update (u : Bool) (s : State) : (step u s).root = u := rfl
theorem mid_update (u : Bool) (s : State) : (step u s).mid = s.root := rfl
theorem tail_update (u : Bool) (s : State) : (step u s).tail = s.mid := rfl
theorem stop_one (s : State) : run false 1 s = ⟨false,s.root,s.mid⟩ := rfl
theorem stop_two (s : State) : run false 2 s = ⟨false,false,s.root⟩ := rfl
theorem stop_three (s : State) : run false 3 s = zero := rfl
theorem zero_fixed : step false zero = zero := rfl
theorem full_fixed : step true full = full := rfl
theorem distinct_residual : run false 1 full ≠ zero := by decide
theorem second_residual : run false 2 full ≠ zero := by decide
theorem eventual_zero (n : Nat) (s : State) : run false (3+n) s = zero := by
  induction n with
  | zero => exact stop_three s
  | succ n ih => change step false (run false (3+n) s) = zero; rw [ih]; rfl
theorem zero_after_restart : step true zero ≠ zero := by decide
theorem restart_three (s : State) : run true 3 s = full := rfl
theorem stop_not_invertible : step false ⟨false,false,false⟩ = step false ⟨false,false,true⟩ := rfl
theorem no_previous_decoder : ¬ ∃ d : State → State, ∀ s, d (step false s) = s := by
  rintro ⟨d,h⟩
  have e := (h ⟨false,false,false⟩).symm.trans (h ⟨false,false,true⟩)
  exact Bool.noConfusion (congrArg State.tail e)
def alternative (u a : Bool) (s : State) : State := ⟨u,s.root || a,s.mid⟩
def latch (u : Bool) (s : State) : State := ⟨u,s.root || s.mid,s.mid || s.tail⟩
def skip (_ : Bool) (s : State) := s
theorem alternative_survives : alternative false true ⟨false,true,true⟩ = ⟨false,true,true⟩ := rfl
theorem alternative_creates : (alternative false true zero).mid = true := rfl
theorem same_snapshot_different_intervention : step false zero ≠ alternative false true zero := by decide
theorem no_alternative_needed (u : Bool) (s : State) : alternative u false s = step u s := by
  cases s; simp [alternative,step]
theorem latch_survives : latch false ⟨false,true,true⟩ = ⟨false,true,true⟩ := rfl
theorem latch_zero_fixed : latch false zero = zero := rfl
theorem skip_retains (s : State) : skip false s = s := rfl
theorem no_update_not_cleared : skip false full ≠ zero := by decide
theorem root_zero_not_tail_zero : ∃ s : State, s.root = false ∧ s.tail = true := ⟨⟨false,false,true⟩,rfl,rfl⟩
theorem tail_zero_not_root_zero : ∃ s : State, s.tail = false ∧ s.root = true := ⟨⟨true,false,false⟩,rfl,rfl⟩
def chainStep (u : Bool) (s : Nat → Bool) : Nat → Bool
  | 0 => u
  | k+1 => s k
def chainRun (u : Bool) : Nat → (Nat → Bool) → (Nat → Bool)
  | 0,s => s
  | n+1,s => chainStep u (chainRun u n s)
theorem chain_after (k n : Nat) (s : Nat → Bool) : chainRun false (k+1+n) s k = false := by
  induction k with
  | zero => simp [Nat.zero_add,Nat.add_comm 1 n,chainRun,chainStep]
  | succ k ih =>
    have eq : k+1+1+n = k+1+n+1 := by omega
    rw [eq]
    change chainRun false (k+1+n) s k = false
    exact ih
theorem chain_finite_clear (N n : Nat) (s : Nat → Bool) (k : Nat) (h : k < N) :
    chainRun false (N+n) s k = false := by
  have eq : N+n = k+1+(N+n-(k+1)) := by omega
  rw [eq]
  exact chain_after k _ s
theorem chain_delay (k : Nat) (s : Nat → Bool) : chainRun false k s k = s 0 := by
  induction k with
  | zero => rfl
  | succ k ih => exact ih
theorem chain_sharp (k : Nat) : chainRun false k (fun _ => true) k = true := chain_delay k _
def observe (seen : Bool) (b : Bool) : Option Bool := if seen then some b else none
theorem seen_false : observe true false = some false := rfl
theorem unknown_not_false : observe false true ≠ some false := by decide
theorem missing_equal : observe false true = observe false false := rfl
theorem missing_no_decoder : ¬ ∃ d : Option Bool → Bool, ∀ b, d (observe false b) = b := by
  rintro ⟨d,h⟩
  have e := (h true).symm.trans (h false)
  exact Bool.noConfusion e
theorem observed_tail_not_determining_root : (⟨true,false,false⟩ : State).tail = (⟨false,false,false⟩ : State).tail := rfl
theorem no_root_decoder : ¬ ∃ d : Bool → Bool, ∀ s : State, d s.tail = s.root := by
  rintro ⟨d,h⟩
  have e := (h ⟨true,false,false⟩).symm.trans (h ⟨false,false,false⟩)
  exact Bool.noConfusion e
-- Explicitly distinguish enabling an update from forcing a result.
def gated (enabled u : Bool) (s : State) := if enabled then step u s else s
theorem gated_enabled (u : Bool) (s : State) : gated true u s = step u s := rfl
theorem gated_blocked (u : Bool) (s : State) : gated false u s = s := rfl
def scheduleRun (u : Bool) : List Bool → State → State
  | [],s => s
  | a::as,s => scheduleRun u as (gated a u s)
def enabledCount : List Bool → Nat
  | [] => 0
  | a::as => (if a then 1 else 0) + enabledCount as
theorem run_step_commute (u : Bool) (n : Nat) (s : State) : run u n (step u s) = run u (n+1) s := by
  induction n with
  | zero => rfl
  | succ n ih => change step u (run u n (step u s)) = step u (run u (n+1) s); rw [ih]
theorem scheduled_equals_enabled (u : Bool) (as : List Bool) (s : State) :
    scheduleRun u as s = run u (enabledCount as) s := by
  induction as generalizing s with
  | nil => rfl
  | cons a as ih =>
    cases a with
    | false => simpa [scheduleRun,gated,enabledCount] using ih s
    | true =>
      simp only [scheduleRun,gated,if_true,enabledCount]
      rw [ih,run_step_commute,Nat.add_comm]
theorem three_enabled_stop (as : List Bool) (s : State) (h : enabledCount as ≥ 3) :
    scheduleRun false as s = zero := by
  rw [scheduled_equals_enabled]
  have eq : enabledCount as = 3+(enabledCount as-3) := by omega
  rw [eq]
  exact eventual_zero _ s
theorem three_ticks_not_enough : scheduleRun false [false,false,false] full = full := rfl
theorem same_endpoints_hidden_enabled : scheduleRun false [true,true,true] zero = scheduleRun false [false,false,false] zero := rfl
theorem distinct_enabled_histories : enabledCount [true,true,true] ≠ enabledCount [false,false,false] := by decide
theorem no_schedule_count_decoder :
    ¬ ∃ d : State → Nat, ∀ as : List Bool, d (scheduleRun false as zero) = enabledCount as := by
  rintro ⟨d,h⟩
  have e := (h [true,true,true]).symm.trans (h [false,false,false])
  exact distinct_enabled_histories e
-- A root already clamped at time zero needs only two further updates.
theorem already_clamped_two (s : State) (h : s.root = false) : run false 2 s = zero := by
  rw [stop_two,h]; rfl
theorem same_initial_distinct_stop :
    run false 3 full = zero ∧ latch false (latch false (latch false full)) ≠ zero := by
  constructor
  · exact stop_three full
  · decide
theorem no_universal_response_from_snapshot :
    ¬ ∃ d : State → State, d full = run false 3 full ∧
      d full = latch false (latch false (latch false full)) := by
  rintro ⟨d,h,k⟩
  exact same_initial_distinct_stop.2 (k.symm.trans (h.trans (stop_three full)))
end Madhyamaka.Ch23V23
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V23.root_update
#print axioms Madhyamaka.Ch23V23.mid_update
#print axioms Madhyamaka.Ch23V23.tail_update
#print axioms Madhyamaka.Ch23V23.stop_one
#print axioms Madhyamaka.Ch23V23.stop_two
#print axioms Madhyamaka.Ch23V23.stop_three
#print axioms Madhyamaka.Ch23V23.zero_fixed
#print axioms Madhyamaka.Ch23V23.full_fixed
#print axioms Madhyamaka.Ch23V23.distinct_residual
#print axioms Madhyamaka.Ch23V23.second_residual
#print axioms Madhyamaka.Ch23V23.eventual_zero
#print axioms Madhyamaka.Ch23V23.zero_after_restart
#print axioms Madhyamaka.Ch23V23.restart_three
#print axioms Madhyamaka.Ch23V23.stop_not_invertible
#print axioms Madhyamaka.Ch23V23.no_previous_decoder
#print axioms Madhyamaka.Ch23V23.alternative_survives
#print axioms Madhyamaka.Ch23V23.alternative_creates
#print axioms Madhyamaka.Ch23V23.same_snapshot_different_intervention
#print axioms Madhyamaka.Ch23V23.no_alternative_needed
#print axioms Madhyamaka.Ch23V23.latch_survives
#print axioms Madhyamaka.Ch23V23.latch_zero_fixed
#print axioms Madhyamaka.Ch23V23.skip_retains
#print axioms Madhyamaka.Ch23V23.no_update_not_cleared
#print axioms Madhyamaka.Ch23V23.root_zero_not_tail_zero
#print axioms Madhyamaka.Ch23V23.tail_zero_not_root_zero
#print axioms Madhyamaka.Ch23V23.chain_after
#print axioms Madhyamaka.Ch23V23.chain_finite_clear
#print axioms Madhyamaka.Ch23V23.chain_delay
#print axioms Madhyamaka.Ch23V23.chain_sharp
#print axioms Madhyamaka.Ch23V23.seen_false
#print axioms Madhyamaka.Ch23V23.unknown_not_false
#print axioms Madhyamaka.Ch23V23.missing_equal
#print axioms Madhyamaka.Ch23V23.missing_no_decoder
#print axioms Madhyamaka.Ch23V23.observed_tail_not_determining_root
#print axioms Madhyamaka.Ch23V23.no_root_decoder
#print axioms Madhyamaka.Ch23V23.gated_enabled
#print axioms Madhyamaka.Ch23V23.gated_blocked
#print axioms Madhyamaka.Ch23V23.run_step_commute
#print axioms Madhyamaka.Ch23V23.scheduled_equals_enabled
#print axioms Madhyamaka.Ch23V23.three_enabled_stop
#print axioms Madhyamaka.Ch23V23.three_ticks_not_enough
#print axioms Madhyamaka.Ch23V23.same_endpoints_hidden_enabled
#print axioms Madhyamaka.Ch23V23.distinct_enabled_histories
#print axioms Madhyamaka.Ch23V23.no_schedule_count_decoder
#print axioms Madhyamaka.Ch23V23.already_clamped_two
#print axioms Madhyamaka.Ch23V23.same_initial_distinct_stop
#print axioms Madhyamaka.Ch23V23.no_universal_response_from_snapshot
