import Lean
namespace Madhyamaka.Ch25V09
#eval Lean.versionString

def step (x support seed : Bool) : Bool := (x && support) || seed
def run (init : Bool) (support seed : Nat → Bool) : Nat → Bool
  | 0 => init
  | n+1 => step (run init support seed n) (support n) (seed n)
def Quiet (init : Bool) (support seed : Nat → Bool) (n : Nat) : Prop :=
  ∀ k, run init support seed (n+k) = false
def NoSeed (seed : Nat → Bool) (n : Nat) : Prop := ∀ k, seed (n+k) = false

theorem step_seed (x c : Bool) : step x c true = true := by simp [step]
theorem step_no_seed (x c : Bool) : step x c false = (x && c) := by simp [step]
theorem step_cut (x b : Bool) : step x false b = b := by simp [step]
theorem step_inactive (c b : Bool) : step false c b = b := by simp [step]
theorem step_persist (c : Bool) : step true c false = c := by simp [step]
theorem step_support_not_necessary : step true false true = true := rfl
theorem step_support_not_sufficient : step false true false = false := rfl
theorem cut_no_seed (x : Bool) : step x false false = false := by simp [step]
theorem cut_seed_survives (x : Bool) : step x false true = true := by simp [step]
theorem no_seed_support_persists : step true true false = true := rfl
theorem inactive_reopen_no_seed : step false true false = false := rfl
theorem inactive_new_seed : step false false true = true := rfl
theorem step_false_iff {x c b : Bool} :
    step x c b = false ↔ b = false ∧ (x = false ∨ c = false) := by
  cases x <;> cases c <;> cases b <;> decide
theorem step_true_iff {x c b : Bool} :
    step x c b = true ↔ b = true ∨ (x = true ∧ c = true) := by
  cases x <;> cases c <;> cases b <;> decide
theorem quiet_seed_false {x c b : Bool} (h : step x c b = false) : b = false :=
  step_false_iff.mp h |>.1
theorem quiet_active_support_false {x c b : Bool} (a : x = true) (h : step x c b = false) : c = false := by
  rcases (step_false_iff.mp h).2 with e | e
  · rw [a] at e
    contradiction
  · exact e

theorem run_zero (i : Bool) (c b : Nat → Bool) : run i c b 0 = i := rfl
theorem run_succ (i : Bool) (c b : Nat → Bool) (n : Nat) :
    run i c b (n+1) = step (run i c b n) (c n) (b n) := rfl
theorem run_cut (i : Bool) (c b : Nat → Bool) (n : Nat) (h : c n = false) :
    run i c b (n+1) = b n := by rw [run_succ,h,step_cut]
theorem run_seed (i : Bool) (c b : Nat → Bool) (n : Nat) (h : b n = true) :
    run i c b (n+1) = true := by rw [run_succ,h,step_seed]
theorem run_absent_next (i : Bool) (c b : Nat → Bool) (n : Nat)
    (h : run i c b n = false) : run i c b (n+1) = b n := by
  rw [run_succ,h,step_inactive]
theorem cut_one (i : Bool) (c b : Nat → Bool) (n : Nat)
    (h : c n = false) (z : b n = false) : run i c b (n+1) = false := by rw [run_cut i c b n h,z]
theorem quiet_from_absence (i : Bool) (c b : Nat → Bool) (n : Nat)
    (h : run i c b n = false) (z : NoSeed b n) : Quiet i c b n := by
  intro k
  induction k with
  | zero => simpa using h
  | succ k ih =>
    rw [Nat.add_succ,run_absent_next i c b (n+k) ih,z k]
theorem quiet_implies_absence {i : Bool} {c b : Nat → Bool} {n : Nat}
    (h : Quiet i c b n) : run i c b n = false := by simpa using h 0
theorem quiet_implies_no_seed {i : Bool} {c b : Nat → Bool} {n : Nat}
    (h : Quiet i c b n) : NoSeed b n := by
  intro k
  apply quiet_seed_false (x := run i c b (n+k)) (c := c (n+k))
  rw [← run_succ]
  simpa [Nat.add_assoc] using h (k+1)
theorem quiet_iff (i : Bool) (c b : Nat → Bool) (n : Nat) :
    Quiet i c b n ↔ run i c b n = false ∧ NoSeed b n :=
  ⟨fun h => ⟨quiet_implies_absence h,quiet_implies_no_seed h⟩,
   fun ⟨h,z⟩ => quiet_from_absence i c b n h z⟩
theorem cut_stable (i : Bool) (c b : Nat → Bool) (n : Nat)
    (h : c n = false) (z : NoSeed b n) : Quiet i c b (n+1) := by
  apply quiet_from_absence i c b (n+1)
  · apply cut_one i c b n h
    simpa using z 0
  · intro k
    have e : n+1+k = n+(k+1) := by omega
    rw [e]
    exact z (k+1)
theorem seed_prevents_quiet {i : Bool} {c b : Nat → Bool} {n k : Nat}
    (h : b (n+k) = true) : ¬Quiet i c b n := by
  intro q
  have z := quiet_implies_no_seed q k
  rw [h] at z
  contradiction
theorem no_seed_no_initial (c b : Nat → Bool) (z : NoSeed b 0) :
    Quiet false c b 0 := quiet_from_absence false c b 0 rfl z

def off (_ : Nat) : Bool := false
def on (_ : Nat) : Bool := true
def late (t : Nat) : Bool := t == 1
theorem stopped : Quiet true off off 1 := cut_stable true off off 0 rfl (fun _ => rfl)
theorem cut_then_relapse0 : run true off late 1 = false := rfl
theorem cut_then_relapse1 : run true off late 2 = true := rfl
theorem cut_then_relapse_not_quiet : ¬Quiet true off late 1 :=
  seed_prevents_quiet (k := 0) rfl
theorem quiet_with_support_reopen : Quiet false on off 0 :=
  quiet_from_absence false on off 0 rfl (fun _ => rfl)
theorem no_seed_from_active_not_quiet : ¬Quiet true on off 0 := by
  intro q
  have h : true = false := quiet_implies_absence q
  contradiction
theorem same_absence_two_histories : run true off off 1 = run false on off 1 := rfl
theorem different_initial_histories : run true off off 0 ≠ run false on off 0 := by decide
theorem same_next_different_support : step true false true = step true true false := rfl
theorem no_next_classifier : ¬∃ f : Bool → Prop, ∀ x c b : Bool,
    f (step x c b) ↔ c = false := by
  rintro ⟨f,h⟩
  have p := (h true false true).mpr rfl
  have q : true = false := (h true true false).mp p
  contradiction

-- An observation can be absent even while the process is present.
def observe (x visible : Bool) : Bool := x && visible
theorem obs_absent_actual : observe false true = false := rfl
theorem obs_absent_hidden : observe true false = false := rfl
theorem obs_faithful {x : Bool} : observe x true = x := by simp [observe]
theorem obs_not_faithful : observe true false ≠ true := by decide
theorem no_observation_classifier : ¬∃ f : Bool → Prop, ∀ x v : Bool,
    f (observe x v) ↔ x = false := by
  rintro ⟨f,h⟩
  have p := (h false true).mpr rfl
  have q : true = false := (h true false).mp p
  contradiction
theorem visible_absence {x : Bool} (h : observe x true = false) : x = false := by
  rw [obs_faithful] at h
  exact h
def AttemptedCut (action : Bool) : Prop := action = true
def RealCut (old new : Bool) : Prop := old = true ∧ new = false
theorem attempt_without_cut : AttemptedCut true ∧ ¬RealCut true true := by
  refine ⟨rfl,?_⟩
  intro h
  have e : true = false := h.2
  contradiction
theorem cut_without_attempt : ¬AttemptedCut false ∧ RealCut true false := by
  refine ⟨?_,rfl,rfl⟩
  intro h
  change false = true at h
  contradiction
theorem real_cut_not_sufficient_for_stop :
    RealCut true false ∧ step true false true = true := ⟨⟨rfl,rfl⟩,rfl⟩
theorem real_cut_no_seed :
    RealCut true false ∧ step true false false = false := ⟨⟨rfl,rfl⟩,rfl⟩
end Madhyamaka.Ch25V09

#print axioms Madhyamaka.Ch25V09.step_seed
#print axioms Madhyamaka.Ch25V09.step_no_seed
#print axioms Madhyamaka.Ch25V09.step_cut
#print axioms Madhyamaka.Ch25V09.step_inactive
#print axioms Madhyamaka.Ch25V09.step_persist
#print axioms Madhyamaka.Ch25V09.step_support_not_necessary
#print axioms Madhyamaka.Ch25V09.step_support_not_sufficient
#print axioms Madhyamaka.Ch25V09.cut_no_seed
#print axioms Madhyamaka.Ch25V09.cut_seed_survives
#print axioms Madhyamaka.Ch25V09.no_seed_support_persists
#print axioms Madhyamaka.Ch25V09.inactive_reopen_no_seed
#print axioms Madhyamaka.Ch25V09.inactive_new_seed
#print axioms Madhyamaka.Ch25V09.step_false_iff
#print axioms Madhyamaka.Ch25V09.step_true_iff
#print axioms Madhyamaka.Ch25V09.quiet_seed_false
#print axioms Madhyamaka.Ch25V09.quiet_active_support_false
#print axioms Madhyamaka.Ch25V09.run_zero
#print axioms Madhyamaka.Ch25V09.run_succ
#print axioms Madhyamaka.Ch25V09.run_cut
#print axioms Madhyamaka.Ch25V09.run_seed
#print axioms Madhyamaka.Ch25V09.run_absent_next
#print axioms Madhyamaka.Ch25V09.cut_one
#print axioms Madhyamaka.Ch25V09.quiet_from_absence
#print axioms Madhyamaka.Ch25V09.quiet_implies_absence
#print axioms Madhyamaka.Ch25V09.quiet_implies_no_seed
#print axioms Madhyamaka.Ch25V09.quiet_iff
#print axioms Madhyamaka.Ch25V09.cut_stable
#print axioms Madhyamaka.Ch25V09.seed_prevents_quiet
#print axioms Madhyamaka.Ch25V09.no_seed_no_initial
#print axioms Madhyamaka.Ch25V09.stopped
#print axioms Madhyamaka.Ch25V09.cut_then_relapse0
#print axioms Madhyamaka.Ch25V09.cut_then_relapse1
#print axioms Madhyamaka.Ch25V09.cut_then_relapse_not_quiet
#print axioms Madhyamaka.Ch25V09.quiet_with_support_reopen
#print axioms Madhyamaka.Ch25V09.no_seed_from_active_not_quiet
#print axioms Madhyamaka.Ch25V09.same_absence_two_histories
#print axioms Madhyamaka.Ch25V09.different_initial_histories
#print axioms Madhyamaka.Ch25V09.same_next_different_support
#print axioms Madhyamaka.Ch25V09.no_next_classifier
#print axioms Madhyamaka.Ch25V09.obs_absent_actual
#print axioms Madhyamaka.Ch25V09.obs_absent_hidden
#print axioms Madhyamaka.Ch25V09.obs_faithful
#print axioms Madhyamaka.Ch25V09.obs_not_faithful
#print axioms Madhyamaka.Ch25V09.no_observation_classifier
#print axioms Madhyamaka.Ch25V09.visible_absence
#print axioms Madhyamaka.Ch25V09.attempt_without_cut
#print axioms Madhyamaka.Ch25V09.cut_without_attempt
#print axioms Madhyamaka.Ch25V09.real_cut_not_sufficient_for_stop
#print axioms Madhyamaka.Ch25V09.real_cut_no_seed
