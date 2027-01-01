import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V11

universe u v w x
variable {H : Type u} {A : Type v} {B : Type w} {R : Type x}

def FiberPreserves (obs : H → B) (origin : H → A) : Prop :=
  ∀ h k, obs h = obs k → origin h = origin k

def Realized (obs : H → B) := {b : B // ∃ h, obs h = b}

noncomputable def realizedOrigin (obs : H → B) (origin : H → A)
    (b : Realized obs) : A := origin (Classical.choose b.property)

theorem realized_origin_correct (obs : H → B) (origin : H → A)
    (hp : FiberPreserves obs origin) (h : H) :
    realizedOrigin obs origin ⟨obs h, ⟨h, rfl⟩⟩ = origin h :=
  hp _ h (Classical.choose_spec (⟨h, rfl⟩ : ∃ k, obs k = obs h))

theorem realized_factor_iff (obs : H → B) (origin : H → A) :
    FiberPreserves obs origin ↔
      ∃ d : Realized obs → A, ∀ h, d ⟨obs h, ⟨h, rfl⟩⟩ = origin h := by
  constructor
  · intro hp
    exact ⟨realizedOrigin obs origin, realized_origin_correct obs origin hp⟩
  · rintro ⟨d, hd⟩ h k e
    have he : (⟨obs h, ⟨h, rfl⟩⟩ : Realized obs) = ⟨obs k, ⟨k, rfl⟩⟩ := Subtype.ext e
    exact (hd h).symm.trans ((congrArg d he).trans (hd k))

theorem label_not_recoverable (obs : H → B) (origin : H → A)
    (h k : H) (e : obs h = obs k) (hne : origin h ≠ origin k) :
    ¬ FiberPreserves obs origin := fun hp => hne (hp h k e)

theorem preserves_under_refinement (obs : H → B) (origin : H → A)
    (extra : H → R) (hp : FiberPreserves obs origin) :
    FiberPreserves (fun h => (obs h, extra h)) origin :=
  fun h k e => hp h k (congrArg Prod.fst e)

theorem no_relabel_recovery (obs : H → B) (origin : H → A)
    (f : B → R) (hp : FiberPreserves (f ∘ obs) origin) :
    FiberPreserves obs origin :=
  fun h k e => hp h k (congrArg f e)

def Sound (causal claim : A → R → Prop) : Prop :=
  ∀ a r, claim a r → causal a r

def Complete (causal claim : A → R → Prop) : Prop :=
  ∀ a r, causal a r → claim a r

def Justified (causal evidence permission : A → R → Prop) (a : A) (r : R) : Prop :=
  causal a r ∧ evidence a r ∧ permission a r

def Eligible (source : H → A) (candidate : A → R → Prop) (h : H) (r : R) : Prop :=
  candidate (source h) r

theorem justified_influence (i e p : A → R → Prop) (a : A) (r : R)
    (h : Justified i e p a r) : i a r := h.1

theorem justified_evidence (i e p : A → R → Prop) (a : A) (r : R)
    (h : Justified i e p a r) : e a r := h.2.1

theorem justified_permission (i e p : A → R → Prop) (a : A) (r : R)
    (h : Justified i e p a r) : p a r := h.2.2

theorem justified_of_all (i e p : A → R → Prop) (a : A) (r : R)
    (hi : i a r) (he : e a r) (hp : p a r) : Justified i e p a r := ⟨hi, he, hp⟩

theorem no_justified_without_evidence (i e p : A → R → Prop) (a : A) (r : R)
    (h : ¬ e a r) : ¬ Justified i e p a r := fun j => h j.2.1

theorem no_justified_without_permission (i e p : A → R → Prop) (a : A) (r : R)
    (h : ¬ p a r) : ¬ Justified i e p a r := fun j => h j.2.2

theorem justified_sound (i e p : A → R → Prop) : Sound i (Justified i e p) :=
  fun _ _ h => h.1

theorem justified_complete_iff (i e p : A → R → Prop) :
    Complete i (Justified i e p) ↔ ∀ a r, i a r → e a r ∧ p a r := by
  constructor
  · intro h a r hi
    exact (h a r hi).2
  · intro h a r hi
    exact ⟨hi, h a r hi⟩

theorem sound_complete_iff (i e : A → R → Prop) :
    Sound i e ∧ Complete i e ↔ ∀ a r, i a r ↔ e a r := by
  constructor
  · intro h a r
    exact ⟨h.2 a r, h.1 a r⟩
  · intro h
    exact ⟨fun a r => (h a r).mpr, fun a r => (h a r).mp⟩

theorem justified_restrict (i e p e' p' : A → R → Prop)
    (he : ∀ a r, e' a r → e a r) (hp : ∀ a r, p' a r → p a r) :
    ∀ a r, Justified i e' p' a r → Justified i e p a r :=
  fun a r j => ⟨j.1, he a r j.2.1, hp a r j.2.2⟩

theorem origin_preserves_eligibility (obs : H → B) (orig : H → A)
    (hp : FiberPreserves obs orig) (claim : A → R → Prop) :
    ∀ h k r, obs h = obs k → (Eligible orig claim h r ↔ Eligible orig claim k r) := by
  intro h k r ee
  unfold Eligible
  rw [hp h k ee]

theorem eligibility_separation (obs : H → B) (orig : H → A)
    (claim : A → R → Prop) (h k : H) (r : R)
    (ee : obs h = obs k) (hh : Eligible orig claim h r) (hk : ¬ Eligible orig claim k r) :
    ¬ FiberPreserves obs orig :=
  fun hp => hk ((origin_preserves_eligibility obs orig hp claim h k r ee).mp hh)

def RelComp (s : A → B → Prop) (t : B → R → Prop) (a : A) (r : R) : Prop :=
  ∃ b, s a b ∧ t b r

def Shared (s t : A → B → Prop) (a : A) : Prop :=
  ∃ b, s a b ∧ t a b

theorem comp_witness (s : A → B → Prop) (t : B → R → Prop)
    (a : A) (b : B) (r : R) (hs : s a b) (ht : t b r) : RelComp s t a r :=
  ⟨b, hs, ht⟩

theorem comp_left_exists (s : A → B → Prop) (t : B → R → Prop)
    (a : A) (r : R) (h : RelComp s t a r) : ∃ b, s a b :=
  let ⟨b, hb, _⟩ := h; ⟨b, hb⟩

theorem comp_right_exists (s : A → B → Prop) (t : B → R → Prop)
    (a : A) (r : R) (h : RelComp s t a r) : ∃ b, t b r :=
  let ⟨b, _, hb⟩ := h; ⟨b, hb⟩

theorem comp_monotone (s s' : A → B → Prop) (t t' : B → R → Prop)
    (hs : ∀ a b, s a b → s' a b) (ht : ∀ b r, t b r → t' b r) :
    ∀ a r, RelComp s t a r → RelComp s' t' a r := by
  rintro a r ⟨b, h₁, h₂⟩
  exact ⟨b, hs a b h₁, ht b r h₂⟩

theorem comp_assoc {Q : Type u} (s : A → B → Prop) (t : B → R → Prop)
    (u' : R → Q → Prop) (a : A) (q : Q) :
    RelComp (RelComp s t) u' a q ↔ RelComp s (RelComp t u') a q := by
  constructor
  · rintro ⟨r, ⟨b, hs, ht⟩, hu⟩
    exact ⟨b, hs, r, ht, hu⟩
  · rintro ⟨b, hs, r, ht, hu⟩
    exact ⟨r, ⟨b, hs, ht⟩, hu⟩

theorem comp_sound_of_links (i : A → R → Prop) (s : A → B → Prop)
    (t : B → R → Prop) (hs : ∀ a b r, s a b → t b r → i a r) :
    Sound i (RelComp s t) := by
  rintro a r ⟨b, h₁, h₂⟩
  exact hs a b r h₁ h₂

theorem shared_separate (s t : A → B → Prop) (a : A) (h : Shared s t a) :
    (∃ b, s a b) ∧ (∃ b, t a b) :=
  let ⟨b, hs, ht⟩ := h; ⟨⟨b, hs⟩, ⟨b, ht⟩⟩

theorem shared_of_unique (s t : A → B → Prop) (a : A)
    (hs : ∃ b, s a b) (ht : ∃ b, t a b)
    (hw : ∀ b c, s a b → t a c → b = c) : Shared s t a := by
  rcases hs with ⟨b, hb⟩
  rcases ht with ⟨c, hc⟩
  have e := hw b c hb hc
  subst c
  exact ⟨b, hb, hc⟩

theorem no_shared_if_disjoint (s t : A → B → Prop) (a : A)
    (h : ∀ b, s a b → ¬ t a b) : ¬ Shared s t a := by
  rintro ⟨b, hs, ht⟩
  exact h b hs ht

def leftOnly (_ : Unit) (b : Bool) : Prop := b = false
def rightOnly (_ : Unit) (b : Bool) : Prop := b = true
def rightEnd (b : Bool) (_ : Unit) : Prop := b = true

theorem separate_no_shared :
    (∃ b, leftOnly () b) ∧ (∃ b, rightOnly () b) ∧ ¬ Shared leftOnly rightOnly () := by
  refine ⟨⟨false,rfl⟩, ⟨true,rfl⟩, ?_⟩
  rintro ⟨b, hb, hc⟩
  cases b <;> simp [leftOnly, rightOnly] at hb hc

theorem separate_no_comp :
    (∃ b, leftOnly () b) ∧ (∃ b, rightEnd b ()) ∧ ¬ RelComp leftOnly rightEnd () () := by
  refine ⟨⟨false,rfl⟩, ⟨true,rfl⟩, ?_⟩
  rintro ⟨b, hb, hc⟩
  cases b <;> simp [leftOnly, rightEnd] at hb hc

def forward (a b : Bool) : Prop := a = false ∧ b = true

theorem forward_not_reverse : forward false true ∧ ¬ forward true false := by
  refine ⟨⟨rfl,rfl⟩, ?_⟩
  intro h
  cases h.1

def yes (_ _ : Unit) : Prop := True
def no (_ _ : Unit) : Prop := False

theorem four_impact_evidence_cases (i e : Bool) :
    ∃ I E : Unit → Unit → Prop,
      (I () () ↔ i = true) ∧ (E () () ↔ e = true) := by
  exact ⟨fun _ _ => i = true, fun _ _ => e = true, Iff.rfl, Iff.rfl⟩

theorem impact_claim_no_authority : yes () () ∧ yes () () ∧ ¬ Justified yes yes no () () := by
  exact ⟨True.intro, True.intro, fun h => h.2.2⟩

theorem permission_without_impact : yes () () ∧ ¬ Justified no yes yes () () :=
  ⟨True.intro, fun h => h.1⟩

theorem empty_claim_sound_incomplete :
    Sound yes no ∧ ¬ Complete yes no :=
  ⟨fun _ _ h => h.elim, fun h => h () () True.intro⟩

theorem all_claim_complete_unsound :
    Complete no yes ∧ ¬ Sound no yes :=
  ⟨fun _ _ _ => True.intro, fun h => h () () True.intro⟩

def origin (h : Bool × Bool) : Bool := h.1
def observeOrigin (h : Bool × Bool) : Bool := h.1
def observeOutcome (_ : Bool × Bool) : Unit := ()

theorem partial_history_origin_preserved : FiberPreserves observeOrigin origin :=
  fun _ _ h => h

theorem partial_history_not_injective : ¬ Function.Injective observeOrigin := by
  intro h
  have e : (false,false) = (false,true) := h rfl
  cases e

theorem outcome_not_origin_preserved : ¬ FiberPreserves observeOutcome origin := by
  intro h
  have e := h (false,false) (true,false) rfl
  change false = true at e
  cases e

theorem outcome_equal_distinct_origins :
    observeOutcome (false,false) = observeOutcome (true,false) ∧
    origin (false,false) ≠ origin (true,false) := by
  exact ⟨rfl, by decide⟩

def observedClaim (a : Bool) : Option Bool := if a then some true else none

theorem missing_not_negative : observedClaim false = none ∧ observedClaim false ≠ some false := by
  exact ⟨rfl, by decide⟩

theorem authority_not_determined_by_origin :
    origin (false,false) = origin (false,true) ∧
    ((false,false) : Bool × Bool).2 ≠ ((false,true) : Bool × Bool).2 := by
  exact ⟨rfl, by decide⟩

theorem same_origin_authority_not_constant :
    ¬ FiberPreserves origin (fun h : Bool × Bool => h.2) := by
  intro h
  have e := h (false,false) (false,true) rfl
  change false = true at e
  cases e

theorem origin_retained_under_nonidentity :
    FiberPreserves (fun h : Bool × Bool => (h.1, !h.2)) origin :=
  by
  intro h k e
  change h.1 = k.1
  have q := congrArg (fun x : Bool × Bool => x.1) e
  exact q

theorem origin_nonidentity_transition :
    (fun h : Bool × Bool => (h.1, !h.2)) (false,false) ≠ (false,false) := by
  decide

theorem realized_factor_unique (obs : H → B) (orig : H → A)
    (f g : Realized obs → A)
    (hf : ∀ h, f ⟨obs h, ⟨h,rfl⟩⟩ = orig h)
    (hg : ∀ h, g ⟨obs h, ⟨h,rfl⟩⟩ = orig h) : f = g := by
  funext b
  rcases b with ⟨b, ⟨h, he⟩⟩
  subst b
  exact (hf h).trans (hg h).symm

def CycleOK (a b c : Bool) : Prop := a = b ∧ b = c ∧ c ≠ a

theorem cycle_no_global : ¬ ∃ a b c : Bool, CycleOK a b c := by
  rintro ⟨a,b,c,h₁,h₂,h₃⟩
  exact h₃ (h₁.trans h₂).symm

theorem every_two_cycle_constraints :
    (∃ a b c : Bool, a = b ∧ b = c) ∧
    (∃ a b c : Bool, b = c ∧ c ≠ a) ∧
    (∃ a b c : Bool, a = b ∧ c ≠ a) := by
  exact ⟨⟨false,false,false,rfl,rfl⟩, ⟨false,true,true,rfl,by decide⟩,
      ⟨false,false,true,rfl,by decide⟩⟩

def hiddenCause (h : Bool × Bool) : Bool := h.2

theorem origin_does_not_identify_cause : ¬ FiberPreserves observeOrigin hiddenCause := by
  intro h
  have e := h (false,false) (false,true) rfl
  change false = true at e
  cases e

def retainedOrigin (_ : Bool) : Unit := ()
def remains (t : Bool) : Bool := !t
def influencePersists (_ : Bool) : Bool := true
def allowedAt (t : Bool) (_ _ : Unit) : Prop := t = false

theorem past_absent_impact_present :
    remains true = false ∧ influencePersists true = true := ⟨rfl,rfl⟩

theorem branching_origin_not_unique_recipient :
    retainedOrigin false = retainedOrigin true ∧ false ≠ true := ⟨rfl, by decide⟩

theorem permission_revocation_preserves_origin :
    retainedOrigin false = retainedOrigin true ∧
    Justified yes yes (allowedAt false) () () ∧
    ¬ Justified yes yes (allowedAt true) () () := by
  refine ⟨rfl, ⟨True.intro,True.intro,rfl⟩, ?_⟩
  intro h
  have e := h.2.2
  change true = false at e
  cases e

end Madhyamaka.Ch27V11

#print axioms Madhyamaka.Ch27V11.realized_origin_correct
#print axioms Madhyamaka.Ch27V11.realized_factor_iff
#print axioms Madhyamaka.Ch27V11.label_not_recoverable
#print axioms Madhyamaka.Ch27V11.preserves_under_refinement
#print axioms Madhyamaka.Ch27V11.no_relabel_recovery
#print axioms Madhyamaka.Ch27V11.justified_influence
#print axioms Madhyamaka.Ch27V11.justified_evidence
#print axioms Madhyamaka.Ch27V11.justified_permission
#print axioms Madhyamaka.Ch27V11.justified_of_all
#print axioms Madhyamaka.Ch27V11.no_justified_without_evidence
#print axioms Madhyamaka.Ch27V11.no_justified_without_permission
#print axioms Madhyamaka.Ch27V11.justified_sound
#print axioms Madhyamaka.Ch27V11.justified_complete_iff
#print axioms Madhyamaka.Ch27V11.sound_complete_iff
#print axioms Madhyamaka.Ch27V11.justified_restrict
#print axioms Madhyamaka.Ch27V11.origin_preserves_eligibility
#print axioms Madhyamaka.Ch27V11.eligibility_separation
#print axioms Madhyamaka.Ch27V11.comp_witness
#print axioms Madhyamaka.Ch27V11.comp_left_exists
#print axioms Madhyamaka.Ch27V11.comp_right_exists
#print axioms Madhyamaka.Ch27V11.comp_monotone
#print axioms Madhyamaka.Ch27V11.comp_assoc
#print axioms Madhyamaka.Ch27V11.comp_sound_of_links
#print axioms Madhyamaka.Ch27V11.shared_separate
#print axioms Madhyamaka.Ch27V11.shared_of_unique
#print axioms Madhyamaka.Ch27V11.no_shared_if_disjoint
#print axioms Madhyamaka.Ch27V11.separate_no_shared
#print axioms Madhyamaka.Ch27V11.separate_no_comp
#print axioms Madhyamaka.Ch27V11.forward_not_reverse
#print axioms Madhyamaka.Ch27V11.four_impact_evidence_cases
#print axioms Madhyamaka.Ch27V11.impact_claim_no_authority
#print axioms Madhyamaka.Ch27V11.permission_without_impact
#print axioms Madhyamaka.Ch27V11.empty_claim_sound_incomplete
#print axioms Madhyamaka.Ch27V11.all_claim_complete_unsound
#print axioms Madhyamaka.Ch27V11.partial_history_origin_preserved
#print axioms Madhyamaka.Ch27V11.partial_history_not_injective
#print axioms Madhyamaka.Ch27V11.outcome_not_origin_preserved
#print axioms Madhyamaka.Ch27V11.outcome_equal_distinct_origins
#print axioms Madhyamaka.Ch27V11.missing_not_negative
#print axioms Madhyamaka.Ch27V11.authority_not_determined_by_origin
#print axioms Madhyamaka.Ch27V11.same_origin_authority_not_constant
#print axioms Madhyamaka.Ch27V11.origin_retained_under_nonidentity
#print axioms Madhyamaka.Ch27V11.origin_nonidentity_transition
#print axioms Madhyamaka.Ch27V11.realized_factor_unique
#print axioms Madhyamaka.Ch27V11.cycle_no_global
#print axioms Madhyamaka.Ch27V11.every_two_cycle_constraints
#print axioms Madhyamaka.Ch27V11.origin_does_not_identify_cause
#print axioms Madhyamaka.Ch27V11.past_absent_impact_present
#print axioms Madhyamaka.Ch27V11.branching_origin_not_unique_recipient
#print axioms Madhyamaka.Ch27V11.permission_revocation_preserves_origin
