import Lean
namespace Madhyamaka.Ch24V22
#eval Lean.versionString

def Birth (before after : Bool) : Prop := before = false ∧ after = true
def Death (before after : Bool) : Prop := before = true ∧ after = false
def Persist (before after : Bool) : Prop := before = true ∧ after = true
def StillAbsent (before after : Bool) : Prop := before = false ∧ after = false
theorem prior_excludes_birth (h : before = true) : ¬ Birth before after :=
  fun b => by have k := h.symm.trans b.1; contradiction
theorem birth_not_persist (h : Birth before after) : ¬ Persist before after :=
  fun p => prior_excludes_birth p.1 h
theorem four_cases (before after : Bool) :
    Birth before after ∨ Death before after ∨ Persist before after ∨ StillAbsent before after := by
  cases before <;> cases after <;> simp [Birth,Death,Persist,StillAbsent]
theorem birth_death_exclusive (h : Birth before after) : ¬ Death before after :=
  fun d => prior_excludes_birth d.1 h
theorem no_birth_not_absence : ¬ Birth true true ∧ ¬ StillAbsent true true :=
  ⟨prior_excludes_birth rfl,by simp [StillAbsent]⟩

def Generate (eligible executed input : Bool) : Bool := eligible && executed && input
def Next (prior hold eligible executed input erase : Bool) : Bool :=
  ((prior && hold) || Generate eligible executed input) && !erase
def Candidate (eligible input : Bool) : Prop := eligible = true ∧ input = true
def Activated (eligible executed input : Bool) : Prop := Generate eligible executed input = true
theorem activated_iff (e x i : Bool) :
    Activated e x i ↔ e = true ∧ x = true ∧ i = true := by
  cases e <;> cases x <;> cases i <;> simp [Activated,Generate]
theorem activated_candidate (h : Activated e x i) : Candidate e i := by
  obtain ⟨a,_,b⟩ := (activated_iff e x i).mp h
  exact ⟨a,b⟩
theorem candidate_not_activation : Candidate true true ∧ ¬ Activated true false true := by
  simp [Candidate,Activated,Generate]
theorem no_birth_already_present (h e x i r : Bool) :
    ¬ Birth true (Next true h e x i r) := prior_excludes_birth rfl
theorem absent_next_iff (h e x i r : Bool) :
    Next false h e x i r = true ↔ Activated e x i ∧ r = false := by
  cases h <;> cases e <;> cases x <;> cases i <;> cases r <;> simp [Next,Activated,Generate]
theorem birth_iff (p h e x i r : Bool) :
    Birth p (Next p h e x i r) ↔ p = false ∧ Activated e x i ∧ r = false := by
  cases p
  · simp only [Birth,true_and,absent_next_iff]
  · simp [Birth]
theorem birth_needs_exec (b : Birth p (Next p h e x i r)) : x = true := by
  have k := (birth_iff p h e x i r).mp b
  exact ((activated_iff e x i).mp k.2.1).2.1
theorem birth_needs_input (b : Birth p (Next p h e x i r)) : i = true := by
  have k := (birth_iff p h e x i r).mp b
  exact ((activated_iff e x i).mp k.2.1).2.2
theorem birth_needs_eligible (b : Birth p (Next p h e x i r)) : e = true := by
  have k := (birth_iff p h e x i r).mp b
  exact ((activated_iff e x i).mp k.2.1).1
theorem birth_needs_no_erase (b : Birth p (Next p h e x i r)) : r = false :=
  ((birth_iff p h e x i r).mp b).2.2
theorem erase_prevents_presence (p h e x i : Bool) :
    Next p h e x i true = false := by simp [Next]
theorem active_can_be_masked_by_erase :
    Activated true true true ∧ Next false true true true true true = false := ⟨rfl,rfl⟩
theorem persist_with_no_generation (e x : Bool) : Next true true e x false false = true := by
  simp [Next,Generate]
theorem no_maintain_no_generation : Next true false true true false false = false := rfl
theorem prior_true_can_need_generation :
    Next true false true true true false = true ∧
    Next true false true true false false = false := ⟨rfl,rfl⟩
theorem generation_without_birth :
    Activated true true true ∧ ¬ Birth true (Next true false true true true false) :=
  ⟨rfl,prior_excludes_birth rfl⟩
theorem erase_after_prior_is_death (h e x i : Bool) :
    Death true (Next true h e x i true) := ⟨rfl,erase_prevents_presence _ _ _ _ _⟩
theorem erase_allows_later_birth :
    Death true (Next true true true true true true) ∧
    Birth (Next true true true true true true) (Next (Next true true true true true true) false true true true false) :=
  ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem persistent_not_birth :
    Persist true (Next true true false false false false) ∧
    ¬ Birth true (Next true true false false false false) :=
  ⟨⟨rfl,rfl⟩,prior_excludes_birth rfl⟩

def Contrast (f : Bool → Bool) : Prop := f true ≠ f false
def InputEffect (p h e x r : Bool) : Prop := Contrast (fun i => Next p h e x i r)
theorem absent_input_effect_iff (h e x r : Bool) :
    InputEffect false h e x r ↔ e = true ∧ x = true ∧ r = false := by
  cases h <;> cases e <;> cases x <;> cases r <;> simp [InputEffect,Contrast,Next,Generate]
theorem held_prior_masks_input (e x r : Bool) : ¬ InputEffect true true e x r := by
  cases e <;> cases x <;> cases r <;> simp [InputEffect,Contrast,Next,Generate]
theorem unheld_prior_input_effect (e x r : Bool) :
    InputEffect true false e x r ↔ e = true ∧ x = true ∧ r = false := by
  cases e <;> cases x <;> cases r <;> simp [InputEffect,Contrast,Next,Generate]
theorem contrast_is_not_birth :
    InputEffect true false true true false ∧ ¬ Birth true (Next true false true true true false) :=
  ⟨by simp [InputEffect,Contrast,Next,Generate],prior_excludes_birth rfl⟩
theorem masked_effect_not_absent_activation :
    ¬ InputEffect true true true true false ∧ Activated true true true :=
  ⟨held_prior_masks_input _ _ _,rfl⟩

def OrCause (a b : Bool) : Bool := a || b
def AndCause (a b : Bool) : Bool := a && b
theorem or_first_alone : Birth false (OrCause true false) := ⟨rfl,rfl⟩
theorem or_second_alone : Birth false (OrCause false true) := ⟨rfl,rfl⟩
theorem or_first_masked : ¬ Contrast (fun a => OrCause a true) := by simp [Contrast,OrCause]
theorem or_second_masked : ¬ Contrast (OrCause true) := by simp [Contrast,OrCause]
theorem or_joint_withdrawal :
    OrCause true true = true ∧ OrCause false true = true ∧
    OrCause true false = true ∧ OrCause false false = false := ⟨rfl,rfl,rfl,rfl⟩
theorem or_first_effect_when_other_absent : Contrast (fun a => OrCause a false) := by simp [Contrast,OrCause]
theorem and_both_needed :
    AndCause true true = true ∧ AndCause false true = false ∧ AndCause true false = false := ⟨rfl,rfl,rfl⟩
theorem and_effect_if_other_true : Contrast (fun a => AndCause a true) := by simp [Contrast,AndCause]
theorem and_no_effect_if_other_false : ¬ Contrast (fun a => AndCause a false) := by simp [Contrast,AndCause]
theorem both_adequate_outputs_same : OrCause true true = AndCause true true := rfl
theorem removal_distinguishes_candidate_models : OrCause false true ≠ AndCause false true := by simp [OrCause,AndCause]
theorem no_decoder_of_cause :
    ¬ ∃ d : Bool → Bool, ∀ a b, d (OrCause a b) = a := by
  rintro ⟨d,h⟩
  have h1 := h true false
  have h0 := h false true
  change d true = true at h1
  change d true = false at h0
  have k := h1.symm.trans h0
  contradiction
theorem no_decoder_prior :
    ¬ ∃ d : Bool → Bool, ∀ p h e x i r, d (Next p h e x i r) = p := by
  rintro ⟨d,h⟩
  have h1 := h true true false false false false
  have h0 := h false false true true true false
  change d true = true at h1
  change d true = false at h0
  have k := h1.symm.trans h0
  contradiction

def ReadBirth (v w p q : Bool) : Option Bool :=
  if v && w then some (!p && q) else none
theorem read_birth_reflects (h : ReadBirth v w p q = some true) : Birth p q := by
  cases v <;> cases w <;> cases p <;> cases q <;> simp [ReadBirth,Birth] at h ⊢
theorem read_birth_complete (h : Birth p q) : ReadBirth true true p q = some true := by
  obtain ⟨rfl,rfl⟩ := h
  rfl
theorem missing_birth_not_negative : ReadBirth false true false true = none := rfl
theorem same_missing_birth :
    ReadBirth false true true true = ReadBirth false true false true := rfl

def EssentialBridge (S : Prop) (p : Bool) : Prop := S → p = true
theorem bridge_excludes_birth (S : Prop) (h : EssentialBridge S p) (b : Birth p q) : ¬ S :=
  fun s => prior_excludes_birth (h s) b

def FeasibleContrast (feasible : Bool → Prop) (f : Bool → Bool) : Prop :=
  feasible true ∧ feasible false ∧ Contrast f
theorem feasible_implies_algebraic (h : FeasibleContrast feasible f) : Contrast f := h.2.2
theorem algebraic_not_feasible :
    Contrast id ∧ ¬ FeasibleContrast (fun x => x = false) id := by
  exact ⟨by simp [Contrast],fun h => by have k := h.1; contradiction⟩
def Diagonal (a b : Bool) : Prop := a = b
theorem confounded_agreement (a b : Bool) (h : Diagonal a b) :
    (fun x _ : Bool => x) a b = (fun _ y : Bool => y) a b := h
theorem confounded_first_effect :
    Contrast (fun a => (fun x _ : Bool => x) a false) := by simp [Contrast]
theorem confounded_first_no_effect :
    ¬ Contrast (fun a => (fun _ y : Bool => y) a false) := by simp [Contrast]
theorem confounded_observation_not_cause :
    (∀ a b, Diagonal a b → a = b) ∧
    Contrast (fun a => (fun x _ : Bool => x) a false) ∧
    ¬ Contrast (fun a => (fun _ y : Bool => y) a false) :=
  ⟨confounded_agreement,confounded_first_effect,confounded_first_no_effect⟩
def Aggregate (x : Bool × Bool) : Bool := x.1 || x.2
theorem stable_total_new_component :
    Persist (Aggregate (true,false)) (Aggregate (true,true)) ∧
    Birth ((true,false) : Bool × Bool).2 ((true,true) : Bool × Bool).2 :=
  ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem replacement_same_total :
    Aggregate (true,false) = Aggregate (false,true) ∧
    Death ((true,false) : Bool × Bool).1 ((false,true) : Bool × Bool).1 ∧
    Birth ((true,false) : Bool × Bool).2 ((false,true) : Bool × Bool).2 :=
  ⟨rfl,⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem endpoint_persistence_hides_rebirth :
    Persist true true ∧ Death true false ∧ Birth false true :=
  ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem no_birth_not_no_inner_birth :
    ¬ Birth true true ∧ ∃ mid : Bool, Death true mid ∧ Birth mid true :=
  ⟨prior_excludes_birth rfl,false,⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem equal_totals_no_decoder_identity :
    ¬ ∃ d : Bool → Bool × Bool, ∀ x, d (Aggregate x) = x := by
  rintro ⟨d,h⟩
  have ha := h (true,false)
  have hb := h (false,true)
  change d true = (true,false) at ha
  change d true = (false,true) at hb
  have hc := congrArg Prod.fst (ha.symm.trans hb)
  contradiction

def Authorized (e x i a : Bool) : Prop := Activated e x i ∧ a = true
theorem authorized_implies_actual (h : Authorized e x i a) : Activated e x i := h.1
theorem actual_without_authority :
    Activated true true true ∧ ¬ Authorized true true true false := by
  simp [Authorized,Activated,Generate]
theorem authority_without_execution :
    (true : Bool) = true ∧ ¬ Authorized true false true true := by
  simp [Authorized,Activated,Generate]
def HoldOnly (p : Bool) : Bool := p
theorem both_fixed : HoldOnly false = false ∧ HoldOnly true = true := ⟨rfl,rfl⟩
theorem hold_only_no_birth (p : Bool) : ¬ Birth p (HoldOnly p) := by
  cases p <;> simp [Birth,HoldOnly]
def SubInputs (a b : Bool × Bool) : Prop :=
  (a.1 = true → b.1 = true) ∧ (a.2 = true → b.2 = true)
def MinimalSufficient (f : Bool × Bool → Bool) (a : Bool × Bool) : Prop :=
  f a = true ∧ ∀ b, SubInputs b a → f b = true → b = a
theorem or_minimal_first : MinimalSufficient Aggregate (true,false) := by
  refine ⟨rfl,?_⟩
  rintro ⟨a,b⟩ h k
  cases a <;> cases b <;> simp [SubInputs,Aggregate] at h k ⊢
theorem or_minimal_second : MinimalSufficient Aggregate (false,true) := by
  refine ⟨rfl,?_⟩
  rintro ⟨a,b⟩ h k
  cases a <;> cases b <;> simp [SubInputs,Aggregate] at h k ⊢
theorem or_both_not_minimal : ¬ MinimalSufficient Aggregate (true,true) := by
  intro h
  have k := h.2 (true,false) ⟨fun _ => rfl,fun _ => rfl⟩ rfl
  contradiction
theorem and_both_minimal : MinimalSufficient (fun p => p.1 && p.2) (true,true) := by
  refine ⟨rfl,?_⟩
  rintro ⟨a,b⟩ _ h
  cases a <;> cases b <;> simp at h ⊢
theorem transport_contrast (f : A → B) (g : C → D)
    (phi : A → C) (psi : B → D) (u v : A)
    (commute : ∀ a, psi (f a) = g (phi a))
    (reflect : ∀ x y, psi x = psi y → x = y)
    (d : f u ≠ f v) : g (phi u) ≠ g (phi v) := by
  intro eq
  exact d (reflect _ _ ((commute u).trans (eq.trans (commute v).symm)))
theorem collapse_output_loses_contrast :
    Contrast id ∧ ¬ Contrast (fun b : Bool => (fun _ : Bool => false) (id b)) := by
  simp [Contrast]
end Madhyamaka.Ch24V22
#print axioms Madhyamaka.Ch24V22.prior_excludes_birth
#print axioms Madhyamaka.Ch24V22.birth_not_persist
#print axioms Madhyamaka.Ch24V22.four_cases
#print axioms Madhyamaka.Ch24V22.birth_death_exclusive
#print axioms Madhyamaka.Ch24V22.no_birth_not_absence
#print axioms Madhyamaka.Ch24V22.activated_iff
#print axioms Madhyamaka.Ch24V22.activated_candidate
#print axioms Madhyamaka.Ch24V22.candidate_not_activation
#print axioms Madhyamaka.Ch24V22.no_birth_already_present
#print axioms Madhyamaka.Ch24V22.absent_next_iff
#print axioms Madhyamaka.Ch24V22.birth_iff
#print axioms Madhyamaka.Ch24V22.birth_needs_exec
#print axioms Madhyamaka.Ch24V22.birth_needs_input
#print axioms Madhyamaka.Ch24V22.birth_needs_eligible
#print axioms Madhyamaka.Ch24V22.birth_needs_no_erase
#print axioms Madhyamaka.Ch24V22.erase_prevents_presence
#print axioms Madhyamaka.Ch24V22.active_can_be_masked_by_erase
#print axioms Madhyamaka.Ch24V22.persist_with_no_generation
#print axioms Madhyamaka.Ch24V22.no_maintain_no_generation
#print axioms Madhyamaka.Ch24V22.prior_true_can_need_generation
#print axioms Madhyamaka.Ch24V22.generation_without_birth
#print axioms Madhyamaka.Ch24V22.erase_after_prior_is_death
#print axioms Madhyamaka.Ch24V22.erase_allows_later_birth
#print axioms Madhyamaka.Ch24V22.persistent_not_birth
#print axioms Madhyamaka.Ch24V22.absent_input_effect_iff
#print axioms Madhyamaka.Ch24V22.held_prior_masks_input
#print axioms Madhyamaka.Ch24V22.unheld_prior_input_effect
#print axioms Madhyamaka.Ch24V22.contrast_is_not_birth
#print axioms Madhyamaka.Ch24V22.masked_effect_not_absent_activation
#print axioms Madhyamaka.Ch24V22.or_first_alone
#print axioms Madhyamaka.Ch24V22.or_second_alone
#print axioms Madhyamaka.Ch24V22.or_first_masked
#print axioms Madhyamaka.Ch24V22.or_second_masked
#print axioms Madhyamaka.Ch24V22.or_joint_withdrawal
#print axioms Madhyamaka.Ch24V22.or_first_effect_when_other_absent
#print axioms Madhyamaka.Ch24V22.and_both_needed
#print axioms Madhyamaka.Ch24V22.and_effect_if_other_true
#print axioms Madhyamaka.Ch24V22.and_no_effect_if_other_false
#print axioms Madhyamaka.Ch24V22.both_adequate_outputs_same
#print axioms Madhyamaka.Ch24V22.removal_distinguishes_candidate_models
#print axioms Madhyamaka.Ch24V22.no_decoder_of_cause
#print axioms Madhyamaka.Ch24V22.no_decoder_prior
#print axioms Madhyamaka.Ch24V22.read_birth_reflects
#print axioms Madhyamaka.Ch24V22.read_birth_complete
#print axioms Madhyamaka.Ch24V22.missing_birth_not_negative
#print axioms Madhyamaka.Ch24V22.same_missing_birth
#print axioms Madhyamaka.Ch24V22.bridge_excludes_birth
#print axioms Madhyamaka.Ch24V22.feasible_implies_algebraic
#print axioms Madhyamaka.Ch24V22.algebraic_not_feasible
#print axioms Madhyamaka.Ch24V22.confounded_agreement
#print axioms Madhyamaka.Ch24V22.confounded_first_effect
#print axioms Madhyamaka.Ch24V22.confounded_first_no_effect
#print axioms Madhyamaka.Ch24V22.confounded_observation_not_cause
#print axioms Madhyamaka.Ch24V22.stable_total_new_component
#print axioms Madhyamaka.Ch24V22.replacement_same_total
#print axioms Madhyamaka.Ch24V22.endpoint_persistence_hides_rebirth
#print axioms Madhyamaka.Ch24V22.no_birth_not_no_inner_birth
#print axioms Madhyamaka.Ch24V22.equal_totals_no_decoder_identity
#print axioms Madhyamaka.Ch24V22.authorized_implies_actual
#print axioms Madhyamaka.Ch24V22.actual_without_authority
#print axioms Madhyamaka.Ch24V22.authority_without_execution
#print axioms Madhyamaka.Ch24V22.both_fixed
#print axioms Madhyamaka.Ch24V22.hold_only_no_birth
#print axioms Madhyamaka.Ch24V22.or_minimal_first
#print axioms Madhyamaka.Ch24V22.or_minimal_second
#print axioms Madhyamaka.Ch24V22.or_both_not_minimal
#print axioms Madhyamaka.Ch24V22.and_both_minimal
#print axioms Madhyamaka.Ch24V22.transport_contrast
#print axioms Madhyamaka.Ch24V22.collapse_output_loses_contrast
