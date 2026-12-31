import Lean
namespace Madhyamaka.Ch25V24
-- Operational finite models, not a proof of nirvana or doctrine.
def Local {C M : Type} (P : C → M → Prop) := ∀ c, ∃ m, P c m
def Fixed {C M : Type} (P : C → M → Prop) := ∃ m, ∀ c, P c m
def Policy {C M : Type} (P : C → M → Prop) := ∃ f : C → M, ∀ c, P c (f c)
theorem fixed_local {C M : Type} (P : C → M → Prop) : Fixed P → Local P :=
  fun ⟨m,h⟩ c => ⟨m,h c⟩
theorem policy_local {C M : Type} (P : C → M → Prop) : Policy P → Local P :=
  fun ⟨f,h⟩ c => ⟨f c,h c⟩
theorem fixed_policy {C M : Type} (P : C → M → Prop) : Fixed P → Policy P :=
  fun ⟨m,h⟩ => ⟨fun _ => m,h⟩
theorem local_policy_classical {C M : Type} (P : C → M → Prop) : Local P → Policy P := by
  classical
  intro h; exact ⟨fun c => Classical.choose (h c), fun c => Classical.choose_spec (h c)⟩
def decode (c m : Bool) : Bool := if c then !m else m
def Suc (c m : Bool) := decode c m = false
theorem context_changes_meaning : decode false false ≠ decode true false := by decide
theorem context_adaptive : Policy Suc := by
  refine ⟨id, ?_⟩
  intro c; cases c <;> rfl
theorem context_local : Local Suc := policy_local Suc context_adaptive
theorem context_no_fixed : ¬ Fixed Suc := by
  intro h; obtain ⟨m,hm⟩ := h
  cases m
  · exact (by unfold Suc decode; decide : ¬ Suc true false) (hm true)
  · exact (by unfold Suc decode; decide : ¬ Suc false true) (hm false)
theorem success_iff_match (c m : Bool) : Suc c m ↔ c = m := by
  cases c <;> cases m <;> unfold Suc decode <;> decide
def ObsPolicy {C O M : Type} (obs : C → O) (P : C → M → Prop) :=
  ∃ g : O → M, ∀ c, P c (g (obs c))
theorem observation_policy_is_policy {C O M : Type} (obs : C → O) (P : C → M → Prop) :
    ObsPolicy obs P → Policy P := fun ⟨g,h⟩ => ⟨fun c => g (obs c),h⟩
theorem fixed_observation_policy {C O M : Type} (obs : C → O) (P : C → M → Prop) :
    Fixed P → ObsPolicy obs P := fun ⟨m,h⟩ => ⟨fun _ => m,h⟩
theorem hidden_collision_no_policy {C O M : Type} (obs : C → O) (P : C → M → Prop)
    (a b : C) (same : obs a = obs b) (disjoint : ∀ m, P a m → ¬ P b m) :
    ¬ ObsPolicy obs P := by
  intro h; obtain ⟨g,hg⟩ := h
  have hb := hg b
  rw [← same] at hb
  exact disjoint _ (hg a) hb
theorem hidden_context_no_policy :
    ¬ ObsPolicy (fun _ : Bool => ()) Suc := by
  apply hidden_collision_no_policy _ Suc false true rfl
  intro m h1 h2
  exact Bool.noConfusion (((success_iff_match false m).mp h1).trans ((success_iff_match true m).mp h2).symm)
theorem visible_context_policy : ObsPolicy (fun c : Bool => c) Suc := ⟨id, by intro c; cases c <;> rfl⟩
theorem policy_refinement {C O R M : Type} (old : C → O) (extra : C → R) (P : C → M → Prop) :
    ObsPolicy old P → ObsPolicy (fun c => (old c, extra c)) P :=
  fun ⟨g,h⟩ => ⟨fun p => g p.1,h⟩
def PairSuccessful {C O M : Type} (obs : C → O) (P : C → M → Prop) :=
  ∀ o, ∃ m, ∀ c, obs c = o → P c m
theorem policy_fibre_condition {C O M : Type} (obs : C → O) (P : C → M → Prop) :
    ObsPolicy obs P ↔ PairSuccessful obs P := by
  constructor
  · intro h o; obtain ⟨g,hg⟩ := h
    refine ⟨g o, ?_⟩
    intro c e; rw [← e]; exact hg c
  · intro h
    classical
    exact ⟨fun o => Classical.choose (h o), fun c => Classical.choose_spec (h (obs c)) c rfl⟩
theorem empty_obs_fibre {C O M : Type} (obs : C → O) (P : C → M → Prop)
    (o : O) (m : M) (h : ∀ c, obs c ≠ o) :
    ∀ c, obs c = o → P c m := fun c eq => False.elim (h c eq)
theorem empty_context_local : Local (fun (_ : Empty) (_ : Empty) => True) := fun c => nomatch c
theorem empty_context_no_fixed : ¬ Fixed (fun (_ : Empty) (_ : Empty) => True) := by
  intro h; obtain ⟨m,_⟩ := h; exact nomatch m
theorem empty_context_policy : Policy (fun (_ : Empty) (_ : Empty) => True) :=
  ⟨id, fun c => nomatch c⟩
theorem empty_context_nonempty_obs_no_policy :
    ¬ ObsPolicy (fun _ : Empty => ()) (fun (_ : Empty) (_ : Empty) => True) := by
  intro h; obtain ⟨g,_⟩ := h; exact nomatch g ()
-- Typed event record with independently verified propositions.
structure Event (S R C K M : Type) where
  sender : S
  recipient : R
  context : C
  channel : K
  message : M
  sent : Prop
  received : Prop
  decoded : Prop
  achieved : Prop
  intended : Prop
def Permitted {S R C K M : Type} (allow : S → R → C → K → M → Prop)
    (e : Event S R C K M) := allow e.sender e.recipient e.context e.channel e.message
def VerifiedTransmission {S R C K M : Type}
    (allow : S → R → C → K → M → Prop) (e : Event S R C K M) :=
  Permitted allow e ∧ e.sent ∧ e.received ∧ e.decoded
theorem verified_requires_sent {S R C K M : Type} (allow : S → R → C → K → M → Prop)
    (e : Event S R C K M) : VerifiedTransmission allow e → e.sent := fun h => h.2.1
theorem verified_requires_receipt {S R C K M : Type} (allow : S → R → C → K → M → Prop)
    (e : Event S R C K M) : VerifiedTransmission allow e → e.received := fun h => h.2.2.1
theorem verified_requires_decoding {S R C K M : Type} (allow : S → R → C → K → M → Prop)
    (e : Event S R C K M) : VerifiedTransmission allow e → e.decoded := fun h => h.2.2.2
theorem verified_requires_perm {S R C K M : Type} (allow : S → R → C → K → M → Prop)
    (e : Event S R C K M) : VerifiedTransmission allow e → Permitted allow e := fun h => h.1
def ToyEvent := Event Unit Unit Unit Unit Unit
def toy (s r d a i : Bool) : ToyEvent := ⟨(),(),(),(),(),s=true,r=true,d=true,a=true,i=true⟩
def allowAll (_ _ _ _ _ : Unit) : Prop := True
theorem permission_not_send : Permitted allowAll (toy false false false false false) ∧ ¬ (toy false false false false false).sent :=
  ⟨True.intro, by unfold toy; decide⟩
theorem send_not_receive : (toy true false false false false).sent ∧ ¬ (toy true false false false false).received := by unfold toy; decide
theorem receive_not_decode : (toy true true false false false).received ∧ ¬ (toy true true false false false).decoded := by unfold toy; decide
theorem transmission_not_goal : VerifiedTransmission allowAll (toy true true true false false) ∧ ¬ (toy true true true false false).achieved :=
  ⟨⟨True.intro,rfl,rfl,rfl⟩, by unfold toy; decide⟩
theorem intended_not_goal : (toy true true true false true).intended ∧ ¬ (toy true true true false true).achieved := by unfold toy; decide
theorem goal_not_intended : (toy true true true true false).achieved ∧ ¬ (toy true true true true false).intended := by unfold toy; decide
-- State update with an explicit independent signal rather than merely asserting a goal.
def update (prior : Bool) (speech observation : Option Bool) : Bool :=
  match speech with
  | some x => x
  | none => observation.getD prior
theorem silent_observation_updates : update false none (some true) = true := rfl
theorem silence_alone_no_update : update false none none = false := rfl
theorem silence_does_not_force_success : ¬ (∀ e : Option Bool, update false none e = true) := by
  intro h; exact Bool.noConfusion (h none)
theorem speech_can_fail : update false (some false) (some true) = false := rfl
theorem same_outcome_different_input : update false (some true) none = update false none (some true) := rfl
inductive Obs (A : Type) where
  | present : A → Obs A
  | absent : Obs A
  | noData : Obs A
def record {A : Type} (complete : Bool) (event : Option A) : Obs A :=
  if complete then match event with | some a => .present a | none => .absent
  else .noData
theorem absent_ne_nodata (A : Type) : (Obs.absent : Obs A) ≠ .noData := by intro h; cases h
theorem missing_unobserved {A : Type} (event : Option A) : record false event = .noData := rfl
theorem complete_absent {A : Type} : record true (none : Option A) = .absent := rfl
theorem complete_present {A : Type} (a : A) : record true (some a) = .present a := rfl
theorem absent_requires_complete {A : Type} (complete : Bool) (event : Option A)
    (h : record complete event = .absent) : complete = true ∧ event = none := by
  cases complete <;> cases event <;> simp [record] at h ⊢
theorem nodata_ambiguous : record false (some true) = record false (none : Option Bool) := rfl
-- Paired potential outcomes are specified, not inferred from one observed arm.
structure Outcome where
  without : Bool
  withMessage : Bool
def Benefit (p : Outcome) := p.without = false ∧ p.withMessage = true
def Harm (p : Outcome) := p.without = true ∧ p.withMessage = false
theorem benefit_success (p : Outcome) : Benefit p → p.withMessage = true := fun h => h.2
theorem success_not_benefit : (Outcome.mk true true).withMessage = true ∧ ¬ Benefit ⟨true,true⟩ := by unfold Benefit; decide
theorem observed_success_ambiguous :
    (Outcome.mk false true).withMessage = (Outcome.mk true true).withMessage ∧
    Benefit ⟨false,true⟩ ∧ ¬ Benefit ⟨true,true⟩ := by unfold Benefit; decide
theorem observed_failure_ambiguous :
    (Outcome.mk true false).withMessage = (Outcome.mk false false).withMessage ∧
    Harm ⟨true,false⟩ ∧ ¬ Harm ⟨false,false⟩ := by unfold Harm; decide
-- Scoped withdrawal of support. Other conclusions only remain if a separate live support exists.
def withdraw {A : Type} (P : A → Prop) (a : A) (x : A) := P x ∧ x ≠ a
def Supported {A B : Type} (root : A → Prop) (via : B → A → Prop) (b : B) :=
  ∃ a, root a ∧ via b a
theorem withdrawn_absent {A : Type} (P : A → Prop) (a : A) : ¬ withdraw P a a :=
  fun h => h.2 rfl
theorem unrelated_root_preserved {A : Type} (P : A → Prop) (a b : A) (h : P b) (ne : b ≠ a) :
    withdraw P a b := ⟨h,ne⟩
theorem withdraw_preserves_only_live {A B : Type} (P : A → Prop) (via : B → A → Prop) (a : A) (b : B) :
    Supported (withdraw P a) via b → Supported P via b :=
  fun ⟨r,hr,hv⟩ => ⟨r,hr.1,hv⟩
theorem alternative_root_survives {A B : Type} (P : A → Prop) (via : B → A → Prop)
    (a r : A) (b : B) (hp : P r) (ne : r ≠ a) (hv : via b r) :
    Supported (withdraw P a) via b := ⟨r,⟨hp,ne⟩,hv⟩
theorem unique_root_retracted {A B : Type} (P : A → Prop) (via : B → A → Prop)
    (a : A) (b : B) (only : ∀ r, P r → via b r → r = a) :
    ¬ Supported (withdraw P a) via b := by
  intro h; obtain ⟨r,hr,hv⟩ := h; exact hr.2 (only r hr.1 hv)
theorem supported_iff_independent {A B : Type} (P : A → Prop) (via : B → A → Prop) (a : A) (b : B) :
    Supported (withdraw P a) via b ↔ ∃ r, P r ∧ r ≠ a ∧ via b r :=
  ⟨fun ⟨r,h,v⟩ => ⟨r,h.1,h.2,v⟩, fun ⟨r,h,n,v⟩ => ⟨r,⟨h,n⟩,v⟩⟩
#eval Lean.versionString
#print axioms fixed_local
#print axioms policy_local
#print axioms fixed_policy
#print axioms local_policy_classical
#print axioms context_changes_meaning
#print axioms context_adaptive
#print axioms context_local
#print axioms context_no_fixed
#print axioms success_iff_match
#print axioms observation_policy_is_policy
#print axioms fixed_observation_policy
#print axioms hidden_collision_no_policy
#print axioms hidden_context_no_policy
#print axioms visible_context_policy
#print axioms policy_refinement
#print axioms policy_fibre_condition
#print axioms empty_obs_fibre
#print axioms empty_context_local
#print axioms empty_context_no_fixed
#print axioms empty_context_policy
#print axioms empty_context_nonempty_obs_no_policy
#print axioms verified_requires_sent
#print axioms verified_requires_receipt
#print axioms verified_requires_decoding
#print axioms verified_requires_perm
#print axioms permission_not_send
#print axioms send_not_receive
#print axioms receive_not_decode
#print axioms transmission_not_goal
#print axioms intended_not_goal
#print axioms goal_not_intended
#print axioms silent_observation_updates
#print axioms silence_alone_no_update
#print axioms silence_does_not_force_success
#print axioms speech_can_fail
#print axioms same_outcome_different_input
#print axioms absent_ne_nodata
#print axioms missing_unobserved
#print axioms complete_absent
#print axioms complete_present
#print axioms absent_requires_complete
#print axioms nodata_ambiguous
#print axioms benefit_success
#print axioms success_not_benefit
#print axioms observed_success_ambiguous
#print axioms observed_failure_ambiguous
#print axioms withdrawn_absent
#print axioms unrelated_root_preserved
#print axioms withdraw_preserves_only_live
#print axioms alternative_root_survives
#print axioms unique_root_retracted
#print axioms supported_iff_independent
end Madhyamaka.Ch25V24
