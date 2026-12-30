import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch25V05

def Constant (f : A → B) := ∀ a b, f a = f b
def InitIndependent (init : E → S) := Constant init
def StepIndependent (step : E → S → S) := ∀ s e f, step e s = step f s
def StableAt (step : E → S → S) (e : E) (s : S) := step e s = s

def run (step : E → S → S) (s : S) : List E → S
  | [] => s
  | e::es => run step (step e s) es

theorem run_nil (step : E → S → S) (s : S) : run step s [] = s := rfl

theorem run_append (step : E → S → S) (s : S) (xs ys : List E) :
    run step s (xs ++ ys) = run step (run step s xs) ys := by
  induction xs generalizing s with
  | nil => rfl
  | cons e es ih => exact ih (step e s)

theorem stable_repeat {step : E → S → S} {e : E} {s : S} (h : StableAt step e s) (n : Nat) :
    run step s (List.replicate n e) = s := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change run step (step e s) (List.replicate n e) = s
    rw [h, ih]

theorem all_stable_run {step : E → S → S} {s : S} (h : ∀ e, StableAt step e s) (es : List E) :
    run step s es = s := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    change run step (step e s) es = s
    rw [h e, ih]

theorem step_independent_transfer {step : E → S → S} (h : StepIndependent step)
    {e : E} {s : S} (hs : StableAt step e s) : ∀ f, StableAt step f s := by
  intro f
  exact (h s f e).trans hs

theorem step_independent_same_length {step : E → S → S} (h : StepIndependent step)
    (s : S) (xs ys : List E) (len : xs.length = ys.length) :
    run step s xs = run step s ys := by
  induction xs generalizing s ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons b bs => contradiction
  | cons a as ih =>
    cases ys with
    | nil => contradiction
    | cons b bs =>
      have l : as.length = bs.length := Nat.succ.inj len
      change run step (step a s) as = run step (step b s) bs
      rw [h s a b]
      exact ih (step b s) bs l

theorem independent_init_and_step {init : E → S} {step : E → S → S}
    (hi : InitIndependent init) (hs : StepIndependent step)
    (e f : E) (xs ys : List E) (l : xs.length = ys.length) :
    run step (init e) xs = run step (init f) ys := by
  rw [hi e f]
  exact step_independent_same_length hs _ _ _ l

theorem init_contrast {init : E → S} {e f : E} (h : init e ≠ init f) :
    ¬ InitIndependent init := fun independent => h (independent e f)

theorem step_contrast {step : E → S → S} {e f : E} {s : S}
    (h : step e s ≠ step f s) : ¬ StepIndependent step :=
  fun independent => h (independent s e f)

theorem init_equiv_bool (init : Bool → S) : InitIndependent init ↔ init false = init true := by
  constructor
  · intro h
    exact h false true
  · intro h e f
    cases e <;> cases f <;> first | rfl | exact h | exact h.symm

theorem step_equiv_bool (step : Bool → Bool → Bool) :
    StepIndependent step ↔
    step false false = step true false ∧ step false true = step true true := by
  constructor
  · intro h
    exact ⟨h false false true, h true false true⟩
  · intro h s e f
    cases s <;> cases e <;> cases f <;>
      first | rfl | exact h.1 | exact h.1.symm | exact h.2 | exact h.2.symm

structure Model where
  birth : Bool
  upkeep : Bool
  deriving DecidableEq, Repr

def init (m : Model) (e : Bool) := if m.birth then e else true
def step (m : Model) (e s : Bool) := s && (if m.upkeep then e else true)
def constM : Model := ⟨false,false⟩
def latchM : Model := ⟨true,false⟩
def sustainM : Model := ⟨false,true⟩
def trackM : Model := ⟨true,true⟩

theorem init_true (m : Model) : init m true = true := by
  cases m with | mk b u => cases b <;> rfl

theorem init_false (m : Model) : init m false = !m.birth := by
  cases m with | mk b u => cases b <;> rfl

theorem step_true (m : Model) (s : Bool) : step m true s = s := by
  cases m with | mk b u => cases u <;> cases s <;> rfl

theorem step_false_true (m : Model) : step m false true = !m.upkeep := by
  cases m with | mk b u => cases u <;> rfl

theorem zero_absorbing (m : Model) (e : Bool) : step m e false = false := rfl

theorem zero_run (m : Model) (es : List Bool) : run (step m) false es = false :=
  all_stable_run (fun e => zero_absorbing m e) es

theorem baseline (m : Model) (n : Nat) :
    run (step m) (init m true) (List.replicate n true) = true := by
  rw [init_true]
  exact stable_repeat (step_true m true) n

theorem baseline_all_same (a b : Model) (n : Nat) :
    run (step a) (init a true) (List.replicate n true) =
    run (step b) (init b true) (List.replicate n true) := by rw [baseline,baseline]

theorem init_independence_iff (m : Model) :
    InitIndependent (init m) ↔ m.birth = false := by
  rw [init_equiv_bool,init_false,init_true]
  cases m with | mk b u => cases b <;> cases u <;> decide

theorem step_independence_iff (m : Model) :
    StepIndependent (step m) ↔ m.upkeep = false := by
  rw [step_equiv_bool,step_true,step_true,zero_absorbing,step_false_true]
  cases m with | mk b u => cases b <;> cases u <;> decide

theorem latch_generated : ¬ InitIndependent (init latchM) := by
  intro h
  have e := h false true
  contradiction

theorem latch_retained (es : List Bool) : run (step latchM) (init latchM true) es = true := by
  rw [init_true]
  exact all_stable_run (fun e => by cases e <;> rfl) es

theorem latch_not_initially_present (es : List Bool) :
    run (step latchM) (init latchM false) es = false := zero_run latchM es

theorem sustain_init_independent : InitIndependent (init sustainM) := fun _ _ => rfl

theorem sustain_fails : run (step sustainM) (init sustainM true) [false] = false := rfl
theorem sustain_not_step_independent : ¬ StepIndependent (step sustainM) :=
  step_contrast (e := false) (f := true) (s := true) (by decide)

theorem track_both_dependent :
    ¬ InitIndependent (init trackM) ∧ ¬ StepIndependent (step trackM) := by
  rw [init_independence_iff, step_independence_iff]
  decide

theorem constant_both_independent :
    InitIndependent (init constM) ∧ StepIndependent (step constM) :=
  ⟨fun _ _ => rfl, fun _ _ _ => rfl⟩

def response (m : Model) := (init m false, step m false (init m true))

theorem response_formula (m : Model) : response m = (!m.birth, !m.upkeep) := by
  unfold response
  rw [init_false, init_true, step_false_true]

theorem response_injective {a b : Model} (h : response a = response b) : a = b := by
  cases a with | mk a₁ a₂ =>
    cases b with | mk b₁ b₂ =>
      cases a₁ <;> cases a₂ <;> cases b₁ <;> cases b₂ <;> first | rfl | contradiction

def Factor (obs : A → O) (p : A → Prop) := ∃ q : O → Prop, ∀ a, p a ↔ q (obs a)

theorem no_factor {obs : A → O} {p : A → Prop} {a b : A}
    (e : obs a = obs b) (ha : p a) (hb : ¬ p b) : ¬ Factor obs p := by
  rintro ⟨q,h⟩
  exact hb ((h b).mpr (e ▸ (h a).mp ha))

def baselineTrace (m : Model) := fun n => run (step m) (init m true) (List.replicate n true)

theorem equal_baseline_trace (a b : Model) : baselineTrace a = baselineTrace b :=
  funext (baseline_all_same a b)

theorem baseline_no_birth_classifier :
    ¬ Factor baselineTrace (fun m => m.birth = true) :=
  no_factor (a := latchM) (b := constM) (equal_baseline_trace _ _) rfl (by decide)

theorem baseline_no_upkeep_classifier :
    ¬ Factor baselineTrace (fun m => m.upkeep = true) :=
  no_factor (a := sustainM) (b := constM) (equal_baseline_trace _ _) rfl (by decide)

theorem birth_probe_no_upkeep :
    ¬ Factor (fun m => init m false) (fun m => m.upkeep = true) :=
  no_factor (a := sustainM) (b := constM) rfl rfl (by decide)

theorem upkeep_probe_no_birth :
    ¬ Factor (fun m => step m false (init m true)) (fun m => m.birth = true) :=
  no_factor (a := latchM) (b := constM) rfl rfl (by decide)

theorem late_probe_not_birth (es : List Bool) :
    run (step latchM) (init latchM true) es = run (step constM) (init constM true) es := by
  rw [latch_retained, init_true]
  exact (all_stable_run (fun e => by cases e <;> rfl) es).symm

theorem restored_environment_not_restored_state :
    run (step sustainM) (init sustainM true) [false,true] = false := rfl

theorem order_can_block_regeneration :
    run (step trackM) (init trackM false) [true] = false := rfl

-- Lineage is an independent field, not a consequence of functional equality.
structure Artifact where
  behavior : Model
  generated : Bool
  deriving DecidableEq

def artifactReport (a : Artifact) := response a.behavior
def generatedConstant : Artifact := ⟨constM,true⟩
def suppliedConstant : Artifact := ⟨constM,false⟩

theorem identical_behavior : generatedConstant.behavior = suppliedConstant.behavior := rfl
theorem different_lineage : generatedConstant.generated ≠ suppliedConstant.generated := by decide

theorem same_all_runs (e : Bool) (es : List Bool) :
    run (step generatedConstant.behavior) (init generatedConstant.behavior e) es =
    run (step suppliedConstant.behavior) (init suppliedConstant.behavior e) es := rfl

theorem response_no_lineage :
    ¬ Factor artifactReport (fun a => a.generated = true) :=
  no_factor (a := generatedConstant) (b := suppliedConstant) rfl rfl (by decide)

def Read (a : Artifact) : Option Bool := some a.generated

theorem recorded_lineage_factor : Factor Read (fun a => a.generated = true) := by
  refine ⟨fun o => o = some true, ?_⟩
  intro a
  constructor
  · intro h
    exact congrArg some h
  · intro h
    exact Option.some.inj h

theorem blank_lineage_no_classifier :
    ¬ Factor (fun _ : Artifact => (none : Option Bool)) (fun a => a.generated = true) :=
  no_factor (a := generatedConstant) (b := suppliedConstant) rfl rfl (by decide)

-- Environmental independence does not force temporal stability.
def flip (_ : Bool) (s : Bool) := !s

theorem flip_independent : StepIndependent flip := fun _ _ _ => rfl
theorem flip_not_stable : ¬ StableAt flip true true := by
  intro h
  change false = true at h
  contradiction

def hiddenInit (e : Bool) : Bool × Bool := (true,e)
def plainInit (_ : Bool) : Bool × Bool := (true,false)
def keep (_ : Bool) (s : Bool × Bool) := s

theorem hidden_init_dependent : ¬ InitIndependent hiddenInit :=
  init_contrast (e := false) (f := true) (by decide)
theorem plain_init_independent : InitIndependent plainInit := fun _ _ => rfl

theorem keep_stable (s : Bool × Bool) (es : List Bool) : run keep s es = s :=
  all_stable_run (step := keep) (s := s) (fun _ => rfl) es

theorem hidden_same_visible (e f : Bool) (es fs : List Bool) :
    (run keep (hiddenInit e) es).1 = (run keep (plainInit f) fs).1 := by
  rw [keep_stable, keep_stable]
  rfl

theorem hidden_different_full : hiddenInit true ≠ plainInit true := by decide

-- A domain restriction can hide a step dependence at an unreachable state.
def dormantStep (e s : Bool) : Bool := if s then e else false

theorem dormant_run (es : List Bool) : run dormantStep false es = false :=
  all_stable_run (step := dormantStep) (s := false) (fun _ => rfl) es

theorem dormant_not_independent : ¬ StepIndependent dormantStep :=
  step_contrast (e := false) (f := true) (s := true) (by decide)

-- Enlarging the environment exposes dependence hidden in a fixed slice.
def extendedInit (e : Bool × Bool) := e.2

theorem fixed_slice_independent : InitIndependent (fun e : Bool => extendedInit (e,true)) :=
  fun _ _ => rfl

theorem enlarged_not_independent : ¬ InitIndependent extendedInit :=
  init_contrast (e := (true,false)) (f := (true,true)) (by decide)

end Madhyamaka.Ch25V05

#print axioms Madhyamaka.Ch25V05.run_nil
#print axioms Madhyamaka.Ch25V05.run_append
#print axioms Madhyamaka.Ch25V05.stable_repeat
#print axioms Madhyamaka.Ch25V05.all_stable_run
#print axioms Madhyamaka.Ch25V05.step_independent_transfer
#print axioms Madhyamaka.Ch25V05.step_independent_same_length
#print axioms Madhyamaka.Ch25V05.independent_init_and_step
#print axioms Madhyamaka.Ch25V05.init_contrast
#print axioms Madhyamaka.Ch25V05.step_contrast
#print axioms Madhyamaka.Ch25V05.init_equiv_bool
#print axioms Madhyamaka.Ch25V05.step_equiv_bool
#print axioms Madhyamaka.Ch25V05.init_true
#print axioms Madhyamaka.Ch25V05.init_false
#print axioms Madhyamaka.Ch25V05.step_true
#print axioms Madhyamaka.Ch25V05.step_false_true
#print axioms Madhyamaka.Ch25V05.zero_absorbing
#print axioms Madhyamaka.Ch25V05.zero_run
#print axioms Madhyamaka.Ch25V05.baseline
#print axioms Madhyamaka.Ch25V05.baseline_all_same
#print axioms Madhyamaka.Ch25V05.init_independence_iff
#print axioms Madhyamaka.Ch25V05.step_independence_iff
#print axioms Madhyamaka.Ch25V05.latch_generated
#print axioms Madhyamaka.Ch25V05.latch_retained
#print axioms Madhyamaka.Ch25V05.latch_not_initially_present
#print axioms Madhyamaka.Ch25V05.sustain_init_independent
#print axioms Madhyamaka.Ch25V05.sustain_fails
#print axioms Madhyamaka.Ch25V05.sustain_not_step_independent
#print axioms Madhyamaka.Ch25V05.track_both_dependent
#print axioms Madhyamaka.Ch25V05.constant_both_independent
#print axioms Madhyamaka.Ch25V05.response_formula
#print axioms Madhyamaka.Ch25V05.response_injective
#print axioms Madhyamaka.Ch25V05.no_factor
#print axioms Madhyamaka.Ch25V05.equal_baseline_trace
#print axioms Madhyamaka.Ch25V05.baseline_no_birth_classifier
#print axioms Madhyamaka.Ch25V05.baseline_no_upkeep_classifier
#print axioms Madhyamaka.Ch25V05.birth_probe_no_upkeep
#print axioms Madhyamaka.Ch25V05.upkeep_probe_no_birth
#print axioms Madhyamaka.Ch25V05.late_probe_not_birth
#print axioms Madhyamaka.Ch25V05.restored_environment_not_restored_state
#print axioms Madhyamaka.Ch25V05.order_can_block_regeneration
#print axioms Madhyamaka.Ch25V05.identical_behavior
#print axioms Madhyamaka.Ch25V05.different_lineage
#print axioms Madhyamaka.Ch25V05.same_all_runs
#print axioms Madhyamaka.Ch25V05.response_no_lineage
#print axioms Madhyamaka.Ch25V05.recorded_lineage_factor
#print axioms Madhyamaka.Ch25V05.blank_lineage_no_classifier
#print axioms Madhyamaka.Ch25V05.flip_independent
#print axioms Madhyamaka.Ch25V05.flip_not_stable
#print axioms Madhyamaka.Ch25V05.hidden_init_dependent
#print axioms Madhyamaka.Ch25V05.plain_init_independent
#print axioms Madhyamaka.Ch25V05.keep_stable
#print axioms Madhyamaka.Ch25V05.hidden_same_visible
#print axioms Madhyamaka.Ch25V05.hidden_different_full
#print axioms Madhyamaka.Ch25V05.dormant_run
#print axioms Madhyamaka.Ch25V05.dormant_not_independent
#print axioms Madhyamaka.Ch25V05.fixed_slice_independent
#print axioms Madhyamaka.Ch25V05.enlarged_not_independent
