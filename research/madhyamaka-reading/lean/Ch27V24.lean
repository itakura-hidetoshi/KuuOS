import Lean
namespace Madhyamaka.Ch27V24

#eval Lean.versionString

def Persistent {A : Type} (s : Nat → A) : Prop := ∀ n, s n = s 0
def PrefixEq {A : Type} (N : Nat) (s t : Nat → A) : Prop := ∀ n, n ≤ N → s n = t n
def stay : Nat → Bool := fun _ => true
def cutoff (N n : Nat) : Bool := decide (n ≤ N)
theorem persistent_stay : Persistent stay := by intro n; rfl
theorem cutoff_prefix (N : Nat) : PrefixEq N stay (cutoff N) := by
  intro n h
  simp [stay, cutoff, h]
theorem cutoff_after (N : Nat) : cutoff N (N+1) = false := by
  simp [cutoff]
theorem cutoff_not_persistent (N : Nat) : ¬ Persistent (cutoff N) := by
  intro h
  have e := h (N+1)
  rw [cutoff_after] at e
  simp [cutoff] at e
theorem finite_prefix_not_persistence (N : Nat) :
    ∃ s t : Nat → Bool, PrefixEq N s t ∧ Persistent s ∧ ¬ Persistent t :=
  ⟨stay, cutoff N, cutoff_prefix N, persistent_stay, cutoff_not_persistent N⟩
theorem all_prefix_eq {A : Type} {s t : Nat → A}
    (h : ∀ N, PrefixEq N s t) : s = t := by
  funext n
  exact h n n (Nat.le_refl n)
theorem persistence_iff_steps {A : Type} (s : Nat → A) :
    Persistent s ↔ ∀ n, s (n+1) = s n := by
  constructor
  · intro h n
    exact (h (n+1)).trans (h n).symm
  · intro h n
    induction n with
    | zero => rfl
    | succ n ih => exact (h n).trans ih

structure Rule where
  key : Bool
  behavior : Bool → Bool
def ruleA : Rule := ⟨false, id⟩
def ruleB : Rule := ⟨true, id⟩
def ruleC : Rule := ⟨false, fun _ => false⟩
def run (r : Rule) (e : Bool) : Bool := r.behavior e
def ExtEq (r s : Rule) : Prop := ∀ e, run r e = run s e
theorem ext_refl (r : Rule) : ExtEq r r := by intro e; rfl
theorem ext_symm {r s : Rule} (h : ExtEq r s) : ExtEq s r := by
  intro e; exact (h e).symm
theorem ext_trans {r s t : Rule} (h : ExtEq r s) (k : ExtEq s t) : ExtEq r t := by
  intro e; exact (h e).trans (k e)
theorem same_rule_same_environment (r : Rule) (e : Bool) : run r e = run r e := rfl
theorem persistence_of_rule_allows_change : run ruleA false ≠ run ruleA true := by decide
theorem changed_rules_same_reading : ruleA ≠ ruleC ∧ run ruleA false = run ruleC false := by
  refine ⟨?_,rfl⟩
  intro h
  have e := congrArg (fun r => run r true) h
  cases e
theorem changed_rules_separated_at_other_reading : run ruleA true ≠ run ruleC true := by decide
theorem ext_eq_not_identity : ExtEq ruleA ruleB ∧ ruleA ≠ ruleB := by
  refine ⟨fun _ => rfl,?_⟩
  intro h
  have e := congrArg Rule.key h
  cases e
theorem equality_implies_ext_eq {r s : Rule} (h : r = s) : ExtEq r s := by
  subst s; exact ext_refl r
theorem complete_behavior_observation {r s : Rule} (h : run r false = run s false)
    (k : run r true = run s true) : ExtEq r s := by
  intro e; cases e <;> assumption
theorem key_and_ext_eq_imply_identity {r s : Rule} (h : r.key = s.key) (k : ExtEq r s) :
    r = s := by
  cases r with
  | mk rk rf =>
    cases s with
    | mk sk sf =>
      change rk = sk at h
      have e : rf = sf := funext k
      subst sk
      subst sf
      rfl

structure Event where
  time : Nat
  value : Bool
  deriving DecidableEq
def generated (r : Rule) (e : Bool) (n : Nat) : Event := ⟨n, run r e⟩
def eventRead (a : Event) : Bool := a.value
theorem distinct_time_distinct_event (r : Rule) (e : Bool) (n m : Nat) (h : n ≠ m) :
    generated r e n ≠ generated r e m := by
  intro eq
  exact h (congrArg Event.time eq)
theorem constant_output_distinct_events (r : Rule) (e : Bool) (n m : Nat) :
    eventRead (generated r e n) = eventRead (generated r e m) := rfl
theorem finite_values_infinite_events (r : Rule) (e : Bool) :
    Function.Injective (generated r e) := by
  intro n m h
  exact congrArg Event.time h
theorem output_no_event_decoder (r : Rule) (e : Bool) :
    ¬ ∃ d : Bool → Event, ∀ n, d (eventRead (generated r e n)) = generated r e n := by
  rintro ⟨d,h⟩
  have eq : generated r e 0 = generated r e 1 := (h 0).symm.trans (h 1)
  exact (distinct_time_distinct_event r e 0 1 (by decide)) eq

structure Frame where
  stored : Option Rule
  reading : Bool
  pulse : Bool
def unchangedFrame : Frame := ⟨some ruleA, false, false⟩
def heldFrame : Frame := ⟨some ruleA, false, true⟩
def changedFrame : Frame := ⟨some ruleA, true, false⟩
def NewEvent (f : Frame) : Prop := f.pulse = true
theorem storage_does_not_force_pulse :
    unchangedFrame.stored = some ruleA ∧ ¬ NewEvent unchangedFrame := by
  simp [unchangedFrame, NewEvent]
theorem same_storage_same_value_different_execution :
    unchangedFrame.stored = heldFrame.stored ∧ unchangedFrame.reading = heldFrame.reading ∧
      ¬ NewEvent unchangedFrame ∧ NewEvent heldFrame := by
  simp [unchangedFrame, heldFrame, NewEvent]
theorem value_change_not_pulse :
    unchangedFrame.reading ≠ changedFrame.reading ∧ ¬ NewEvent changedFrame := by
  simp [unchangedFrame, changedFrame, NewEvent]
theorem no_pulse_decoder :
    ¬ ∃ d : Bool → Bool, ∀ f : Frame, d f.reading = f.pulse := by
  rintro ⟨d,h⟩
  have a := h unchangedFrame
  have b := h heldFrame
  change d false = false at a
  change d false = true at b
  exact Bool.noConfusion (a.symm.trans b)

def suppress (r : Option Rule) (e : Bool) (enabled : Bool) : Option Bool :=
  if enabled then r.map (fun f => run f e) else none
def External (_r : Option Rule) (e : Bool) : Option Bool := some e
def silent (_r : Option Rule) (_e : Bool) : Option Bool := none
def Indep (f : Option Rule → Bool → Option Bool) : Prop := ∀ r e, f r e = f none e
theorem suppressed_not_generated (r : Option Rule) (e : Bool) : suppress r e false = none := rfl
theorem retained_capability_can_run : suppress (some ruleA) true true = some true := rfl
theorem retained_capability_can_be_silent : suppress (some ruleA) true false = none := rfl
theorem erased_capability_cannot_run (e : Bool) : suppress none e true = none := rfl
theorem silence_cannot_distinguish_retention :
    suppress (some ruleA) true false = suppress none true false ∧ (some ruleA : Option Rule) ≠ none := by
  simp [suppress]
theorem external_independent : Indep External := by intro r e; rfl
theorem silent_independent : Indep silent := by intro r e; rfl
theorem independent_but_generated : Indep External ∧ External (some ruleA) true = some true := by
  exact ⟨external_independent,rfl⟩
theorem independent_and_no_generation : Indep silent ∧ silent (some ruleA) true = none := by
  exact ⟨silent_independent,rfl⟩
theorem disabled_independent : Indep (fun r e => suppress r e false) := by
  intro r e; rfl
theorem enabled_not_independent : ¬ Indep (fun r e => suppress r e true) := by
  intro h
  have e := h (some ruleA) true
  change some true = none at e
  cases e
theorem observed_silence_does_not_identify_independence :
    (fun r e => suppress r e false) (some ruleA) false = silent (some ruleA) false ∧
      Indep (fun r e => suppress r e false) ∧
      ¬ Indep (fun r e => suppress r e true) :=
  ⟨rfl,disabled_independent,enabled_not_independent⟩
theorem presence_not_dependency :
    ∃ r : Option Rule, r ≠ none ∧ Indep External := ⟨some ruleA, by simp, external_independent⟩
theorem absence_not_nonproduction :
    External none true = some true := rfl

def Observation := Option (Option Bool)
theorem missing_ne_observed_silence : (none : Observation) ≠ some none := by decide
theorem observed_silence_ne_false_output : (some none : Observation) ≠ some (some false) := by decide
theorem fixed_output_does_not_fix_frame :
    unchangedFrame.reading = heldFrame.reading ∧ unchangedFrame ≠ heldFrame := by
  refine ⟨rfl,?_⟩
  intro h
  have e := congrArg Frame.pulse h
  cases e

def gateByContext (r : Option Rule) (e : Bool) : Option Bool := suppress r e e
theorem one_silent_sample_not_independence :
    gateByContext (some ruleA) false = silent (some ruleA) false ∧
      Indep silent ∧ ¬ Indep gateByContext := by
  refine ⟨rfl,silent_independent,?_⟩
  intro h
  have z := h (some ruleA) true
  change some true = none at z
  cases z

def dispatch (f : Frame) (e enabled : Bool) : Frame :=
  match suppress f.stored e enabled with
  | none => ⟨f.stored, f.reading, false⟩
  | some b => ⟨f.stored, b, true⟩
def refresh (f : Frame) (b : Bool) : Frame := ⟨f.stored,b,false⟩
theorem dispatch_preserves_storage (f : Frame) (e enabled : Bool) :
    (dispatch f e enabled).stored = f.stored := by
  unfold dispatch
  split <;> rfl
theorem same_output_distinct_dispatch :
    (dispatch unchangedFrame false false).reading = (dispatch unchangedFrame false true).reading ∧
    ¬ NewEvent (dispatch unchangedFrame false false) ∧ NewEvent (dispatch unchangedFrame false true) := by
  simp [dispatch, suppress, unchangedFrame, NewEvent, ruleA, run]
theorem refresh_without_generation :
    (refresh unchangedFrame true).reading ≠ unchangedFrame.reading ∧
      ¬ NewEvent (refresh unchangedFrame true) := by
  simp [refresh, unchangedFrame, NewEvent]
theorem after_cutoff_retention_not_eternal (N : Nat) :
    cutoff N N = true ∧ cutoff N (N+1) = false := by
  exact ⟨by simp [cutoff],cutoff_after N⟩

theorem output_change_implies_context_change {E B : Type} (f : E → B) {x y : E}
    (h : f x ≠ f y) : x ≠ y := by
  intro e
  exact h (congrArg f e)
theorem injective_output_change_iff {E B : Type} (f : E → B) (inj : Function.Injective f)
    (x y : E) : f x ≠ f y ↔ x ≠ y := by
  exact ⟨output_change_implies_context_change f, fun h e => h (inj e)⟩
theorem context_change_hidden_by_constant :
    false ≠ true ∧ run ruleC false = run ruleC true := by decide
theorem deterministic_fixed_point {A : Type} (step : A → A) (s : Nat → A)
    (law : ∀ n, s (n+1) = step (s n)) (fixed : step (s 0) = s 0) :
    Persistent s := by
  intro n
  induction n with
  | zero => rfl
  | succ n ih => rw [law,ih,fixed]
def reuseHistory : List Frame := [heldFrame, dispatch heldFrame false false, dispatch heldFrame false false]
def regenerateHistory : List Frame := [heldFrame, dispatch heldFrame false true, dispatch heldFrame false true]
theorem histories_equal_readings : reuseHistory.map Frame.reading = regenerateHistory.map Frame.reading := rfl
theorem histories_different_pulses : reuseHistory.map Frame.pulse ≠ regenerateHistory.map Frame.pulse := by decide
theorem no_trace_decoder : ¬ ∃ d : List Bool → List Bool, ∀ h : List Frame,
    d (h.map Frame.reading) = h.map Frame.pulse := by
  rintro ⟨d,h⟩
  apply histories_different_pulses
  calc
    reuseHistory.map Frame.pulse = d (reuseHistory.map Frame.reading) := (h reuseHistory).symm
    _ = d (regenerateHistory.map Frame.reading) := congrArg d histories_equal_readings
    _ = regenerateHistory.map Frame.pulse := h regenerateHistory
theorem no_hash_trace_decoder {H : Type} (hash : List Bool → H) :
    ¬ ∃ d : H → List Bool, ∀ h : List Frame, d (hash (h.map Frame.reading)) = h.map Frame.pulse := by
  rintro ⟨d,h⟩
  exact no_trace_decoder ⟨d ∘ hash,h⟩
end Madhyamaka.Ch27V24

#print axioms Madhyamaka.Ch27V24.persistent_stay
#print axioms Madhyamaka.Ch27V24.cutoff_prefix
#print axioms Madhyamaka.Ch27V24.cutoff_after
#print axioms Madhyamaka.Ch27V24.cutoff_not_persistent
#print axioms Madhyamaka.Ch27V24.finite_prefix_not_persistence
#print axioms Madhyamaka.Ch27V24.all_prefix_eq
#print axioms Madhyamaka.Ch27V24.persistence_iff_steps
#print axioms Madhyamaka.Ch27V24.ext_refl
#print axioms Madhyamaka.Ch27V24.ext_symm
#print axioms Madhyamaka.Ch27V24.ext_trans
#print axioms Madhyamaka.Ch27V24.same_rule_same_environment
#print axioms Madhyamaka.Ch27V24.persistence_of_rule_allows_change
#print axioms Madhyamaka.Ch27V24.changed_rules_same_reading
#print axioms Madhyamaka.Ch27V24.changed_rules_separated_at_other_reading
#print axioms Madhyamaka.Ch27V24.ext_eq_not_identity
#print axioms Madhyamaka.Ch27V24.equality_implies_ext_eq
#print axioms Madhyamaka.Ch27V24.complete_behavior_observation
#print axioms Madhyamaka.Ch27V24.key_and_ext_eq_imply_identity
#print axioms Madhyamaka.Ch27V24.distinct_time_distinct_event
#print axioms Madhyamaka.Ch27V24.constant_output_distinct_events
#print axioms Madhyamaka.Ch27V24.finite_values_infinite_events
#print axioms Madhyamaka.Ch27V24.output_no_event_decoder
#print axioms Madhyamaka.Ch27V24.storage_does_not_force_pulse
#print axioms Madhyamaka.Ch27V24.same_storage_same_value_different_execution
#print axioms Madhyamaka.Ch27V24.value_change_not_pulse
#print axioms Madhyamaka.Ch27V24.no_pulse_decoder
#print axioms Madhyamaka.Ch27V24.suppressed_not_generated
#print axioms Madhyamaka.Ch27V24.retained_capability_can_run
#print axioms Madhyamaka.Ch27V24.retained_capability_can_be_silent
#print axioms Madhyamaka.Ch27V24.erased_capability_cannot_run
#print axioms Madhyamaka.Ch27V24.silence_cannot_distinguish_retention
#print axioms Madhyamaka.Ch27V24.external_independent
#print axioms Madhyamaka.Ch27V24.silent_independent
#print axioms Madhyamaka.Ch27V24.independent_but_generated
#print axioms Madhyamaka.Ch27V24.independent_and_no_generation
#print axioms Madhyamaka.Ch27V24.disabled_independent
#print axioms Madhyamaka.Ch27V24.enabled_not_independent
#print axioms Madhyamaka.Ch27V24.observed_silence_does_not_identify_independence
#print axioms Madhyamaka.Ch27V24.presence_not_dependency
#print axioms Madhyamaka.Ch27V24.absence_not_nonproduction
#print axioms Madhyamaka.Ch27V24.missing_ne_observed_silence
#print axioms Madhyamaka.Ch27V24.observed_silence_ne_false_output
#print axioms Madhyamaka.Ch27V24.fixed_output_does_not_fix_frame
#print axioms Madhyamaka.Ch27V24.one_silent_sample_not_independence
#print axioms Madhyamaka.Ch27V24.dispatch_preserves_storage
#print axioms Madhyamaka.Ch27V24.same_output_distinct_dispatch
#print axioms Madhyamaka.Ch27V24.refresh_without_generation
#print axioms Madhyamaka.Ch27V24.after_cutoff_retention_not_eternal
#print axioms Madhyamaka.Ch27V24.output_change_implies_context_change
#print axioms Madhyamaka.Ch27V24.injective_output_change_iff
#print axioms Madhyamaka.Ch27V24.context_change_hidden_by_constant
#print axioms Madhyamaka.Ch27V24.deterministic_fixed_point
#print axioms Madhyamaka.Ch27V24.histories_equal_readings
#print axioms Madhyamaka.Ch27V24.histories_different_pulses
#print axioms Madhyamaka.Ch27V24.no_trace_decoder
#print axioms Madhyamaka.Ch27V24.no_hash_trace_decoder
