import Lean
namespace Madhyamaka.Ch26V08

-- Operational toy: evidence, belief, policy and authorized behavior are separate.
def Grounded (truth : Bool) (obs : Option Bool) : Prop := obs = some truth
def Correct (truth belief : Bool) : Prop := truth = belief
theorem missing_not_grounded (truth : Bool) : ¬ Grounded truth none := by
  intro h; cases h
theorem correct_guess_without_evidence :
    Correct true true ∧ ¬ Grounded true none :=
  ⟨rfl,missing_not_grounded true⟩
theorem evidence_without_correct_belief : Grounded true (some true) ∧ ¬ Correct true false := by
  constructor
  · rfl
  · unfold Correct; decide
theorem false_report_not_grounded : ¬ Grounded true (some false) := by
  intro h; change some false = some true at h; cases h
def revise (belief : Bool) (obs : Option Bool) : Bool := obs.getD belief
def fixed (belief : Bool) (_obs : Option Bool) : Bool := belief
theorem revise_on_grounded (t b : Bool) (o : Option Bool) (h : Grounded t o) :
    Correct t (revise b o) := by
  change o = some t at h
  rw [h]
  rfl
theorem missing_retains (b : Bool) : revise b none = b := rfl
theorem fixed_ignores_evidence (b : Bool) (o : Option Bool) : fixed b o = b := rfl
theorem fixed_wrong_with_evidence : ¬ Correct true (fixed false (some true)) := by unfold Correct; decide
theorem updating_false_report_can_fail : ¬ Correct true (revise true (some false)) := by unfold Correct; decide
theorem correct_fixed_and_revisable_same_outcome :
    revise true (some true) = fixed true (some true) := rfl
theorem fixed_and_revisable_disagree_on_counterevidence :
    revise true (some false) ≠ fixed true (some false) := by decide
def Factors {A B C : Type} (o : A → B) (t : A → C) :=
  ∃ d : B → C, ∀ x, d (o x) = t x
theorem factor_fiber {A B C : Type} {o : A → B} {t : A → C} (h : Factors o t)
    {x y : A} (e : o x = o y) : t x = t y := by
  obtain ⟨d,hd⟩ := h
  rw [← hd x, ← hd y,e]
theorem collision_blocks {A B C : Type} {o : A → B} {t : A → C}
    {x y : A} (e : o x = o y) (n : t x ≠ t y) : ¬ Factors o t :=
  fun h => n (factor_fiber h e)
def naturalResponse (locked : Bool) : Bool :=
  if locked then fixed true (some true) else revise true (some true)
def counterResponse (locked : Bool) : Bool :=
  if locked then fixed true (some false) else revise true (some false)
theorem current_same_rule_not_identified : naturalResponse true = naturalResponse false := rfl
theorem response_no_decoder : ¬ Factors naturalResponse counterResponse :=
  collision_blocks (x := true) (y := false) rfl (by decide)
-- Observation policy can exclude counterevidence without altering external truth.
def chooseWindow (belief probe : Bool) : Bool := belief == probe
def report (truth probe : Bool) : Bool := truth == probe
def restrictedObs (truth belief probe : Bool) : Option Bool :=
  if chooseWindow belief probe then some (report truth probe) else none
theorem excluded_window (t b : Bool) : restrictedObs t b (!b) = none := by
  cases b <;> rfl
theorem wrong_belief_has_negative_report (t b : Bool) (h : t ≠ b) :
    restrictedObs t b b = some false := by cases t <;> cases b <;> simp_all [restrictedObs,chooseWindow,report]
-- A different, confirmation-only rule hides negative evidence after observing.
def filterConfirm (truth belief : Bool) : Option Bool :=
  if truth == belief then some truth else none
theorem confirm_when_right (b : Bool) : filterConfirm b b = some b := by cases b <;> rfl
theorem confirm_when_wrong (t b : Bool) (h : t ≠ b) : filterConfirm t b = none := by
  cases t <;> cases b <;> simp_all [filterConfirm]
theorem confirmation_step_stagnates (t b : Bool) : revise b (filterConfirm t b) = b := by
  cases t <;> cases b <;> rfl
def iterate {S : Type} (f : S → S) : Nat → S → S
  | 0, s => s
  | n+1, s => iterate f n (f s)
theorem iterate_fixed {S : Type} (f : S → S) (s : S) (h : f s = s) (n : Nat) :
    iterate f n s = s := by
  induction n with
  | zero => rfl
  | succ n ih => rw [iterate,h,ih]
theorem confirmation_stagnates_forever (t b : Bool) (n : Nat) :
    iterate (fun b' => revise b' (filterConfirm t b')) n b = b :=
  iterate_fixed (fun b' => revise b' (filterConfirm t b')) b (confirmation_step_stagnates t b) n
theorem wrong_forever_in_model (n : Nat) :
    ¬ Correct true (iterate (fun b => revise b (filterConfirm true b)) n false) := by
  rw [confirmation_stagnates_forever]
  unfold Correct
  decide
theorem independent_observation_escapes : revise false (some true) = true := rfl
theorem no_data_not_counterevidence : (none : Option Bool) ≠ some false := by decide
-- Knowing the local state and changing a behavior-producing rule are separate.
def badFormation (misleading locked : Bool) : Bool := misleading || locked
def dropLock (_locked : Bool) : Bool := false
def ordinaryAction (goal permission : Bool) : Bool := goal && permission
theorem correct_model_not_enough_to_change_rule :
    badFormation false true = true := rfl
theorem release_lock_not_enough_if_model_wrong :
    badFormation true (dropLock true) = true := rfl
theorem joint_change_stops_bad_formation :
    badFormation false (dropLock true) = false := rfl
theorem formation_false_iff (m l : Bool) :
    badFormation m l = false ↔ m = false ∧ l = false := by
  cases m <;> cases l <;> decide
theorem no_bad_formation_still_action :
    badFormation false false = false ∧ ordinaryAction true true = true := ⟨rfl,rfl⟩
theorem no_action_not_no_bad_formation :
    ordinaryAction true false = false ∧ badFormation true true = true := ⟨rfl,rfl⟩
theorem no_authority_no_ordinary_execution (g : Bool) : ordinaryAction g false = false := by cases g <;> rfl
theorem authorized_not_necessarily_executed : ordinaryAction false true = false := rfl
-- General adaptive judgment: a separating observation is required to infer a target.
theorem no_uniform_policy_in_collision {W E A : Type} (o : W → E) (ok : W → A → Prop)
    {w v : W} (h : o w = o v) (disjoint : ∀ a, ¬ (ok w a ∧ ok v a)) :
    ¬ ∃ policy : E → A, ∀ x, ok x (policy (o x)) := by
  intro hp
  obtain ⟨p,hp⟩ := hp
  have hv := hp v
  rw [← h] at hv
  exact disjoint _ ⟨hp w,hv⟩
theorem uniform_policy_from_common_fiber {W E A : Type} (o : W → E) (ok : W → A → Prop)
    (p : E → A) (h : ∀ e w, o w = e → ok w (p e)) :
    ∀ w, ok w (p (o w)) := fun w => h _ w rfl
theorem refinement_preserves_old_judgments {W E F A : Type}
    (old : W → E) (newer : W → F) (policy : E → A)
    (decode : F → E) (h : ∀ w, decode (newer w) = old w) :
    ∀ w, policy (decode (newer w)) = policy (old w) := fun w => congrArg policy (h w)
def ProtectedAgreement {A B : Type} (p : A → Prop) (f g : A → B) :=
  ∀ a, p a → f a = g a
theorem local_repair_preserves_other :
    ProtectedAgreement (fun b : Bool => b = false) (fun _ => false) id := by
  intro b h; rw [h]; rfl
theorem local_repair_corrects_counterexample :
    (fun _ : Bool => false) true ≠ id true := by decide
theorem local_repair_does_not_guarantee_global {A B : Type} (p : A → Prop) (f g : A → B)
    (h : ProtectedAgreement p f g) {x : A} (n : f x ≠ g x) : ¬ p x :=
  fun px => n (h x px)
-- Fixing an erroneous rule need not erase the historical evidence.
structure Snapshot where
  belief : Bool
  archive : List Bool
  deriving DecidableEq
def repair (s : Snapshot) (obs : Option Bool) : Snapshot :=
  ⟨revise s.belief obs,s.archive⟩
theorem repair_archive (s : Snapshot) (o : Option Bool) : (repair s o).archive = s.archive := rfl
theorem repair_grounded (s : Snapshot) (t : Bool) (o : Option Bool) (h : Grounded t o) :
    Correct t (repair s o).belief := revise_on_grounded t s.belief o h
theorem repair_can_change_not_erase : (repair ⟨false,[false]⟩ (some true)).belief = true ∧
    (repair ⟨false,[false]⟩ (some true)).archive = [false] := ⟨rfl,rfl⟩
-- Full knowledge can coexist with an independently defective policy.
def know (w : Bool) := w
def fixedPolicy (_ : Bool) := false
def adaptivePolicy (k : Bool) := k
theorem complete_knowledge (w : Bool) : know w = w := rfl
theorem defective_policy_despite_knowledge : fixedPolicy (know true) ≠ true := by decide
theorem adaptive_policy_correct (w : Bool) : adaptivePolicy (know w) = w := rfl
theorem fixed_policy_correct_only_false (w : Bool) : fixedPolicy (know w) = w ↔ w = false := by
  cases w <;> decide
-- Preserve an independently obtained distinguishing witness, not just the repaired output.
def Separates {W Q R : Type} (obs : W → Q → R) (allow : Q → Prop) (w v : W) :=
  ∃ q, allow q ∧ obs w q ≠ obs v q
theorem separation_retained {W Q R : Type} {obs : W → Q → R} {p q : Q → Prop}
    (inc : ∀ x, p x → q x) {w v : W} (h : Separates obs p w v) : Separates obs q w v := by
  obtain ⟨x,hp,hd⟩ := h
  exact ⟨x,inc _ hp,hd⟩
theorem no_separation_on_retained_window {W Q R : Type} {obs : W → Q → R} {p : Q → Prop}
    {w v : W} (h : ∀ q, p q → obs w q = obs v q) : ¬ Separates obs p w v := by
  intro sep
  obtain ⟨q,hp,hd⟩ := sep
  exact hd (h q hp)
def modelObs (w q : Bool) := w && q
theorem only_safe_query_not_separating :
    ¬ Separates modelObs (fun q => q = false) true false := by
  apply no_separation_on_retained_window
  intro q h; subst q; rfl
theorem extra_query_separates : Separates modelObs (fun _ => True) true false :=
  ⟨true,True.intro,by decide⟩
theorem truthful_output_without_retained_witness :
    adaptivePolicy (know true) = true ∧ ¬ Separates modelObs (fun q => q = false) true false :=
  ⟨rfl,only_safe_query_not_separating⟩
end Madhyamaka.Ch26V08
#eval Lean.versionString
#print axioms Madhyamaka.Ch26V08.missing_not_grounded
#print axioms Madhyamaka.Ch26V08.correct_guess_without_evidence
#print axioms Madhyamaka.Ch26V08.evidence_without_correct_belief
#print axioms Madhyamaka.Ch26V08.false_report_not_grounded
#print axioms Madhyamaka.Ch26V08.revise_on_grounded
#print axioms Madhyamaka.Ch26V08.missing_retains
#print axioms Madhyamaka.Ch26V08.fixed_ignores_evidence
#print axioms Madhyamaka.Ch26V08.fixed_wrong_with_evidence
#print axioms Madhyamaka.Ch26V08.updating_false_report_can_fail
#print axioms Madhyamaka.Ch26V08.correct_fixed_and_revisable_same_outcome
#print axioms Madhyamaka.Ch26V08.fixed_and_revisable_disagree_on_counterevidence
#print axioms Madhyamaka.Ch26V08.factor_fiber
#print axioms Madhyamaka.Ch26V08.collision_blocks
#print axioms Madhyamaka.Ch26V08.current_same_rule_not_identified
#print axioms Madhyamaka.Ch26V08.response_no_decoder
#print axioms Madhyamaka.Ch26V08.excluded_window
#print axioms Madhyamaka.Ch26V08.wrong_belief_has_negative_report
#print axioms Madhyamaka.Ch26V08.confirm_when_right
#print axioms Madhyamaka.Ch26V08.confirm_when_wrong
#print axioms Madhyamaka.Ch26V08.confirmation_step_stagnates
#print axioms Madhyamaka.Ch26V08.iterate_fixed
#print axioms Madhyamaka.Ch26V08.confirmation_stagnates_forever
#print axioms Madhyamaka.Ch26V08.wrong_forever_in_model
#print axioms Madhyamaka.Ch26V08.independent_observation_escapes
#print axioms Madhyamaka.Ch26V08.no_data_not_counterevidence
#print axioms Madhyamaka.Ch26V08.correct_model_not_enough_to_change_rule
#print axioms Madhyamaka.Ch26V08.release_lock_not_enough_if_model_wrong
#print axioms Madhyamaka.Ch26V08.joint_change_stops_bad_formation
#print axioms Madhyamaka.Ch26V08.formation_false_iff
#print axioms Madhyamaka.Ch26V08.no_bad_formation_still_action
#print axioms Madhyamaka.Ch26V08.no_action_not_no_bad_formation
#print axioms Madhyamaka.Ch26V08.no_authority_no_ordinary_execution
#print axioms Madhyamaka.Ch26V08.authorized_not_necessarily_executed
#print axioms Madhyamaka.Ch26V08.no_uniform_policy_in_collision
#print axioms Madhyamaka.Ch26V08.uniform_policy_from_common_fiber
#print axioms Madhyamaka.Ch26V08.refinement_preserves_old_judgments
#print axioms Madhyamaka.Ch26V08.local_repair_preserves_other
#print axioms Madhyamaka.Ch26V08.local_repair_corrects_counterexample
#print axioms Madhyamaka.Ch26V08.local_repair_does_not_guarantee_global
#print axioms Madhyamaka.Ch26V08.repair_archive
#print axioms Madhyamaka.Ch26V08.repair_grounded
#print axioms Madhyamaka.Ch26V08.repair_can_change_not_erase
#print axioms Madhyamaka.Ch26V08.complete_knowledge
#print axioms Madhyamaka.Ch26V08.defective_policy_despite_knowledge
#print axioms Madhyamaka.Ch26V08.adaptive_policy_correct
#print axioms Madhyamaka.Ch26V08.fixed_policy_correct_only_false
#print axioms Madhyamaka.Ch26V08.separation_retained
#print axioms Madhyamaka.Ch26V08.no_separation_on_retained_window
#print axioms Madhyamaka.Ch26V08.only_safe_query_not_separating
#print axioms Madhyamaka.Ch26V08.extra_query_separates
#print axioms Madhyamaka.Ch26V08.truthful_output_without_retained_witness
