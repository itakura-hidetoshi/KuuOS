import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch25V04

def Factor (obs : S → O) (p : S → Prop) := ∃ q : O → Prop, ∀ s, p s ↔ q (obs s)

theorem factor_fiber {obs : S → O} {p : S → Prop} (h : Factor obs p) {a b : S}
    (e : obs a = obs b) : p a ↔ p b := by
  obtain ⟨q,hq⟩ := h
  rw [hq a, hq b, e]

theorem no_factor {obs : S → O} {p : S → Prop} {a b : S}
    (e : obs a = obs b) (ha : p a) (hb : ¬ p b) : ¬ Factor obs p :=
  fun h => hb ((factor_fiber h e).mp ha)

theorem conditioned_not_independent {E Aging : S → Prop} (h : ∀ s, E s → Aging s)
    {x : S} (hx : ¬ Aging x) : ¬ E x := fun he => hx (h x he)

theorem incompatible_attributes {E Aging : S → Prop} (h : ∀ s, E s → Aging s) :
    ¬ ∃ x, E x ∧ ¬ Aging x := by
  intro ⟨x, he, hn⟩
  exact hn (h x he)

-- The premise above is supplied, not established for all objects.
theorem constant_predicate_counterexample : ∃ p : Bool → Prop, ∀ b, p b :=
  ⟨fun _ => True, fun _ => trivial⟩

structure World where
  support : Bool
  block : Bool
  deriving DecidableEq, Repr

def output (w : World) : Bool := w.support && !w.block
def removeBlock (w : World) : World := {w with block := false}
def addSupport (w : World) : World := {w with support := true}
def jointly (w : World) : World := addSupport (removeBlock w)

def absent : World := ⟨false,false⟩
def blocked : World := ⟨true,true⟩
def double : World := ⟨false,true⟩
def live : World := ⟨true,false⟩

theorem output_active_iff (w : World) : output w = true ↔ w.support = true ∧ w.block = false := by
  cases w with | mk s b => cases s <;> cases b <;> decide

theorem output_zero_iff (w : World) : output w = false ↔ w.support = false ∨ w.block = true := by
  cases w with | mk s b => cases s <;> cases b <;> decide

theorem absent_zero : output absent = false := rfl
theorem blocked_zero : output blocked = false := rfl
theorem double_zero : output double = false := rfl
theorem live_one : output live = true := rfl

theorem passive_no_block_classifier : ¬ Factor output (fun w => w.block = true) :=
  no_factor (a := blocked) (b := absent) rfl rfl (by decide)

theorem passive_no_support_classifier : ¬ Factor output (fun w => w.support = true) :=
  no_factor (a := blocked) (b := absent) rfl rfl (by decide)

theorem remove_preserves_support (w : World) : (removeBlock w).support = w.support := rfl
theorem remove_clears_block (w : World) : (removeBlock w).block = false := rfl
theorem add_preserves_block (w : World) : (addSupport w).block = w.block := rfl
theorem add_sets_support (w : World) : (addSupport w).support = true := rfl

theorem remove_result (w : World) : output (removeBlock w) = w.support := by
  cases w with | mk s b => cases s <;> rfl

theorem add_result (w : World) : output (addSupport w) = !w.block := rfl

theorem joint_result (w : World) : output (jointly w) = true := rfl

theorem interventions_commute (w : World) :
    removeBlock (addSupport w) = addSupport (removeBlock w) := rfl

theorem remove_recovers_blocked : output (removeBlock blocked) = true := rfl
theorem remove_not_recovers_absent : output (removeBlock absent) = false := rfl
theorem add_recovers_absent : output (addSupport absent) = true := rfl
theorem add_not_recovers_blocked : output (addSupport blocked) = false := rfl
theorem double_both_single_fail : output (removeBlock double) = false ∧ output (addSupport double) = false :=
  ⟨rfl,rfl⟩

def response (w : World) := (output (removeBlock w), output (addSupport w))

theorem response_formula (w : World) : response w = (w.support, !w.block) := by
  unfold response
  rw [remove_result, add_result]

theorem response_injective {a b : World} (h : response a = response b) : a = b := by
  cases a with | mk s t =>
    cases b with | mk u v =>
      cases s <;> cases t <;> cases u <;> cases v <;> first | rfl | contradiction

theorem response_support_factor : Factor response (fun w => w.support = true) := by
  refine ⟨fun r => r.1 = true, ?_⟩
  intro w
  rw [response_formula]

theorem response_block_factor : Factor response (fun w => w.block = true) := by
  refine ⟨fun r => r.2 = false, ?_⟩
  intro w
  rw [response_formula]
  cases w with | mk s b => cases s <;> cases b <;> decide

def passiveRemove (w : World) := (output w, output (removeBlock w))
def passiveAdd (w : World) := (output w, output (addSupport w))
def passiveJoint (w : World) := (output w, output (jointly w))

theorem remove_only_no_block : ¬ Factor passiveRemove (fun w => w.block = true) :=
  no_factor (a := double) (b := absent) rfl rfl (by decide)

theorem add_only_no_support : ¬ Factor passiveAdd (fun w => w.support = true) :=
  no_factor (a := blocked) (b := double) rfl rfl (by decide)

theorem joint_only_no_block : ¬ Factor passiveJoint (fun w => w.block = true) :=
  no_factor (a := blocked) (b := absent) rfl rfl (by decide)

def trace (f : Nat → World) := fun n => output (f n)

theorem trace_same : trace (fun _ => absent) = trace (fun _ => blocked) := rfl

theorem future_contrast : output (removeBlock absent) ≠ output (removeBlock blocked) := by decide

theorem trace_no_classifier :
    ¬ Factor trace (fun f => output (removeBlock (f 0)) = true) :=
  no_factor (a := fun _ => blocked) (b := fun _ => absent) rfl rfl (by decide)

-- A coupled action is not the independent intervention.
def coupled (w : World) : World := { w with support := false, block := false }

theorem coupled_clears (w : World) : (coupled w).block = false := rfl
theorem coupled_zero (w : World) : output (coupled w) = false := rfl
theorem coupled_not_preserve : (coupled blocked).support ≠ blocked.support := by decide
theorem labelled_removal_not_enough : output (coupled blocked) ≠ output (removeBlock blocked) := by decide

def GuardPrediction (w : World) := w.support = true ∧ w.block = false

theorem guard_matches (w : World) : GuardPrediction w ↔ output w = true :=
  (output_active_iff w).symm

-- Different structural explanations agree under the same passive condition.
def alternateOutput (w : World) : Bool := w.support
theorem same_at_absent : alternateOutput absent = output absent := rfl
theorem alternative_differs_at_blocked : alternateOutput blocked ≠ output blocked := by decide

def Sound (read : World → Option Bool) := ∀ w b, read w = some b → output w = b
def Complete (read : World → Option Bool) := ∀ w, ∃ b, read w = some b

theorem blank_sound : Sound (fun _ => none) := by
  intro w b h
  contradiction

theorem blank_not_complete : ¬ Complete (fun _ => none) := by
  intro h
  obtain ⟨b,hb⟩ := h live
  contradiction

theorem missing_not_zero : ∃ w, (none : Option Bool) = none ∧ output w = true :=
  ⟨live,rfl,rfl⟩

theorem sound_complete_read {read : World → Option Bool} (s : Sound read) (c : Complete read) :
    ∀ w, read w = some (output w) := by
  intro w
  obtain ⟨b,h⟩ := c w
  rw [s w b h]
  exact h

-- A hidden third enabling condition can mask both interventions.
def output3 (c : Bool) (w : World) : Bool := output w && c
def response3 (c : Bool) (w : World) :=
  (output3 c (removeBlock w), output3 c (addSupport w))

theorem third_condition_mask (w : World) : response3 false w = (false,false) := by
  cases w with | mk s b => cases s <;> cases b <;> rfl

theorem third_condition_present (w : World) : response3 true w = response w := by
  cases w with | mk s b => cases s <;> cases b <;> rfl

theorem third_condition_noninjective :
    ¬ Factor (response3 false) (fun w => w.support = true) :=
  no_factor (a := blocked) (b := absent) rfl rfl (by decide)

def stuckRead (_ : World) : Option Bool := some false

theorem stuck_complete : Complete stuckRead := fun _ => ⟨false,rfl⟩

theorem stuck_not_sound : ¬ Sound stuckRead := by
  intro h
  have e := h live false rfl
  contradiction

end Madhyamaka.Ch25V04

#print axioms Madhyamaka.Ch25V04.factor_fiber
#print axioms Madhyamaka.Ch25V04.no_factor
#print axioms Madhyamaka.Ch25V04.conditioned_not_independent
#print axioms Madhyamaka.Ch25V04.incompatible_attributes
#print axioms Madhyamaka.Ch25V04.constant_predicate_counterexample
#print axioms Madhyamaka.Ch25V04.output_active_iff
#print axioms Madhyamaka.Ch25V04.output_zero_iff
#print axioms Madhyamaka.Ch25V04.absent_zero
#print axioms Madhyamaka.Ch25V04.blocked_zero
#print axioms Madhyamaka.Ch25V04.double_zero
#print axioms Madhyamaka.Ch25V04.live_one
#print axioms Madhyamaka.Ch25V04.passive_no_block_classifier
#print axioms Madhyamaka.Ch25V04.passive_no_support_classifier
#print axioms Madhyamaka.Ch25V04.remove_preserves_support
#print axioms Madhyamaka.Ch25V04.remove_clears_block
#print axioms Madhyamaka.Ch25V04.add_preserves_block
#print axioms Madhyamaka.Ch25V04.add_sets_support
#print axioms Madhyamaka.Ch25V04.remove_result
#print axioms Madhyamaka.Ch25V04.add_result
#print axioms Madhyamaka.Ch25V04.joint_result
#print axioms Madhyamaka.Ch25V04.interventions_commute
#print axioms Madhyamaka.Ch25V04.remove_recovers_blocked
#print axioms Madhyamaka.Ch25V04.remove_not_recovers_absent
#print axioms Madhyamaka.Ch25V04.add_recovers_absent
#print axioms Madhyamaka.Ch25V04.add_not_recovers_blocked
#print axioms Madhyamaka.Ch25V04.double_both_single_fail
#print axioms Madhyamaka.Ch25V04.response_formula
#print axioms Madhyamaka.Ch25V04.response_injective
#print axioms Madhyamaka.Ch25V04.response_support_factor
#print axioms Madhyamaka.Ch25V04.response_block_factor
#print axioms Madhyamaka.Ch25V04.remove_only_no_block
#print axioms Madhyamaka.Ch25V04.add_only_no_support
#print axioms Madhyamaka.Ch25V04.joint_only_no_block
#print axioms Madhyamaka.Ch25V04.trace_same
#print axioms Madhyamaka.Ch25V04.future_contrast
#print axioms Madhyamaka.Ch25V04.trace_no_classifier
#print axioms Madhyamaka.Ch25V04.coupled_clears
#print axioms Madhyamaka.Ch25V04.coupled_zero
#print axioms Madhyamaka.Ch25V04.coupled_not_preserve
#print axioms Madhyamaka.Ch25V04.labelled_removal_not_enough
#print axioms Madhyamaka.Ch25V04.guard_matches
#print axioms Madhyamaka.Ch25V04.same_at_absent
#print axioms Madhyamaka.Ch25V04.alternative_differs_at_blocked
#print axioms Madhyamaka.Ch25V04.blank_sound
#print axioms Madhyamaka.Ch25V04.blank_not_complete
#print axioms Madhyamaka.Ch25V04.missing_not_zero
#print axioms Madhyamaka.Ch25V04.sound_complete_read
#print axioms Madhyamaka.Ch25V04.third_condition_mask
#print axioms Madhyamaka.Ch25V04.third_condition_present
#print axioms Madhyamaka.Ch25V04.third_condition_noninjective
#print axioms Madhyamaka.Ch25V04.stuck_complete
#print axioms Madhyamaka.Ch25V04.stuck_not_sound
