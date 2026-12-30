/- Candidate only: Lean CLI execution blocked at creation. Do not treat as verified. -/
import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V37

structure EventSystem (E P A S : Type) where
  actual : E → Prop
  actor : E → P
  action : E → A
  before : E → S
  after : E → S
  intended : E → Prop
  authorized : E → Prop
  possible : E → Prop

def Role {E P A S : Type} (M : EventSystem E P A S) (p : P) :=
  ∃ e, M.actual e ∧ M.actor e = p

def Did {E P A S : Type} (M : EventSystem E P A S) (p : P) (a : A) :=
  ∃ e, M.actual e ∧ M.actor e = p ∧ M.action e = a

def RecordedRole {E P A S : Type} (M : EventSystem E P A S) (obs : E → Prop) (p : P) :=
  ∃ e, obs e ∧ M.actor e = p

def Sound {E P A S : Type} (M : EventSystem E P A S) (obs : E → Prop) :=
  ∀ e, obs e → M.actual e

def CompleteAt {E P A S : Type} (M : EventSystem E P A S) (obs : E → Prop) (p : P) :=
  ∀ e, M.actual e → M.actor e = p → obs e

theorem actual_actor_role {E P A S : Type} {M : EventSystem E P A S} {e : E}
    (h : M.actual e) : Role M (M.actor e) := ⟨e,h,rfl⟩
theorem actual_actor_did {E P A S : Type} {M : EventSystem E P A S} {e : E}
    (h : M.actual e) : Did M (M.actor e) (M.action e) := ⟨e,h,rfl,rfl⟩
theorem did_role {E P A S : Type} {M : EventSystem E P A S} {p : P} {a : A}
    (h : Did M p a) : Role M p := by
  obtain ⟨e,he,hp,ha⟩ := h
  exact ⟨e,he,hp⟩

theorem role_some_act {E P A S : Type} {M : EventSystem E P A S} {p : P} :
    Role M p ↔ ∃ a, Did M p a := by
  constructor
  · rintro ⟨e,he,hp⟩
    exact ⟨M.action e,e,he,hp,rfl⟩
  · rintro ⟨a,h⟩
    exact did_role h

theorem no_actual_no_role {E P A S : Type} {M : EventSystem E P A S}
    (h : ∀ e, ¬ M.actual e) (p : P) : ¬ Role M p := by
  rintro ⟨e,he,_⟩
  exact h e he

theorem sound_record_role {E P A S : Type} {M : EventSystem E P A S} {obs : E → Prop}
    (h : Sound M obs) {p : P} (hr : RecordedRole M obs p) : Role M p := by
  obtain ⟨e,he,hp⟩ := hr
  exact ⟨e,h e he,hp⟩

theorem complete_role_record {E P A S : Type} {M : EventSystem E P A S} {obs : E → Prop}
    {p : P} (h : CompleteAt M obs p) (hr : Role M p) : RecordedRole M obs p := by
  obtain ⟨e,he,hp⟩ := hr
  exact ⟨e,h e he hp,hp⟩

theorem sound_complete_iff {E P A S : Type} {M : EventSystem E P A S} {obs : E → Prop}
    {p : P} (hs : Sound M obs) (hc : CompleteAt M obs p) :
    RecordedRole M obs p ↔ Role M p :=
  ⟨sound_record_role hs, complete_role_record hc⟩

theorem negative_record_complete {E P A S : Type} {M : EventSystem E P A S} {obs : E → Prop}
    {p : P} (hc : CompleteAt M obs p) (hn : ¬ RecordedRole M obs p) : ¬ Role M p :=
  fun hr => hn (complete_role_record hc hr)

theorem no_role_sound_negative {E P A S : Type} {M : EventSystem E P A S} {obs : E → Prop}
    {p : P} (hs : Sound M obs) (hn : ¬ Role M p) : ¬ RecordedRole M obs p :=
  fun hr => hn (sound_record_role hs hr)

def idle : EventSystem Unit Bool Bool Bool :=
  ⟨fun _ => False, fun _ => false, fun _ => false, fun _ => false, fun _ => false,
    fun _ => True, fun _ => True, fun _ => True⟩

def active : EventSystem Unit Bool Bool Bool :=
  ⟨fun _ => True, fun _ => false, fun _ => false, fun _ => false, fun _ => false,
    fun _ => True, fun _ => True, fun _ => True⟩

def other : EventSystem Unit Bool Bool Bool :=
  ⟨fun _ => True, fun _ => true, fun _ => false, fun _ => false, fun _ => false,
    fun _ => True, fun _ => True, fun _ => True⟩

def unpermitted : EventSystem Unit Bool Bool Bool :=
  ⟨fun _ => True, fun _ => false, fun _ => false, fun _ => false, fun _ => false,
    fun _ => False, fun _ => False, fun _ => False⟩

theorem idle_intended_authorized_possible :
    idle.intended () ∧ idle.authorized () ∧ idle.possible () := ⟨trivial,trivial,trivial⟩
theorem idle_not_role : ¬ Role idle false := no_actual_no_role (fun _ h => h) _
theorem active_role : Role active false := ⟨(),trivial,rfl⟩
theorem active_no_change : active.before () = active.after () := rfl
theorem active_did : Did active false false := ⟨(),trivial,rfl,rfl⟩
theorem other_role : Role other true := ⟨(),trivial,rfl⟩
theorem other_not_role_false : ¬ Role other false := by
  rintro ⟨e,he,hp⟩
  cases hp
theorem unauthorized_actual : unpermitted.actual () ∧ ¬ unpermitted.authorized () :=
  ⟨trivial,fun h => h⟩
theorem actual_not_intended : unpermitted.actual () ∧ ¬ unpermitted.intended () :=
  ⟨trivial,fun h => h⟩

def SameEndpoints (M N : EventSystem Unit Bool Bool Bool) :=
  M.before () = N.before () ∧ M.after () = N.after ()

theorem idle_active_same_endpoints : SameEndpoints idle active := ⟨rfl,rfl⟩
theorem active_other_same_endpoints : SameEndpoints active other := ⟨rfl,rfl⟩

theorem endpoint_no_classifier :
    ¬ ∃ D : EventSystem Unit Bool Bool Bool → Bool,
      (∀ M N, SameEndpoints M N → D M = D N) ∧
      (∀ M, D M = true ↔ Role M false) := by
  rintro ⟨D,hs,hc⟩
  have he := (hc active).2 active_role
  exact idle_not_role ((hc idle).1 ((hs _ _ idle_active_same_endpoints).trans he))

theorem active_endpoints_no_actor_classifier :
    ¬ ∃ D : EventSystem Unit Bool Bool Bool → Bool,
      (∀ M N, SameEndpoints M N → M.actual () → N.actual () → D M = D N) ∧
      (∀ M, M.actual () → (D M = true ↔ Role M false)) := by
  rintro ⟨D,hs,hc⟩
  have he := (hc active trivial).2 active_role
  exact other_not_role_false ((hc other trivial).1 ((hs _ _ active_other_same_endpoints trivial trivial).symm.trans he))

theorem no_observation_sound : Sound active (fun _ => False) := by
  intro e h
  exact False.elim h
theorem no_observation_not_recorded : ¬ RecordedRole active (fun _ => False) false := by
  rintro ⟨e,h,_⟩
  exact h
theorem missing_negative_not_role_negative :
    ¬ RecordedRole active (fun _ => False) false ∧ Role active false :=
  ⟨no_observation_not_recorded,active_role⟩
theorem missing_not_complete : ¬ CompleteAt active (fun _ => False) false := by
  intro h
  exact h () trivial rfl

def Maintains {E P A S : Type} (M : EventSystem E P A S) (G : S → Prop) (e : E) :=
  M.actual e ∧ G (M.before e) ∧ G (M.after e)
def Produces {E P A S : Type} (M : EventSystem E P A S) (G : S → Prop) (e : E) :=
  M.actual e ∧ ¬ G (M.before e) ∧ G (M.after e)

theorem maintains_not_produces {E P A S : Type} {M : EventSystem E P A S} {G : S → Prop}
    {e : E} (h : Maintains M G e) : ¬ Produces M G e := fun hp => hp.2.1 h.2.1

theorem invariant_no_production {E P A S : Type} {M : EventSystem E P A S} {G : S → Prop}
    (h : ∀ e, M.actual e → (G (M.before e) ↔ G (M.after e))) (e : E) :
    ¬ Produces M G e := fun hp => hp.2.1 ((h e hp.1).2 hp.2.2)

theorem no_production_but_actual :
    Maintains active (fun _ => True) () ∧ ¬ Produces active (fun _ => True) () :=
  ⟨⟨trivial,trivial,trivial⟩, fun h => h.2.1 trivial⟩

def Omission {E P A S : Type} (M : EventSystem E P A S) (duty able : P → A → Prop)
    (p : P) (a : A) := duty p a ∧ able p a ∧ ¬ Did M p a

theorem omission_not_did {E P A S : Type} {M : EventSystem E P A S} {duty able : P → A → Prop}
    {p a} (h : Omission M duty able p a) : ¬ Did M p a := h.2.2
theorem no_did_not_omission_without_duty {E P A S : Type} {M : EventSystem E P A S}
    {duty able : P → A → Prop} {p a} (h : ¬ duty p a) : ¬ Omission M duty able p a :=
  fun ho => h ho.1
theorem no_did_not_omission_without_ability {E P A S : Type} {M : EventSystem E P A S}
    {duty able : P → A → Prop} {p a} (h : ¬ able p a) : ¬ Omission M duty able p a :=
  fun ho => h ho.2.1
theorem idle_omission_relative :
    Omission idle (fun _ _ => True) (fun _ _ => True) false false :=
  ⟨trivial,trivial,fun hd => idle_not_role (did_role hd)⟩
theorem omission_not_intrinsic_blame :
    ∃ blame : Bool → Bool → Prop,
      Omission idle (fun _ _ => True) (fun _ _ => True) false false ∧ ¬ blame false false :=
  ⟨fun _ _ => False,idle_omission_relative,fun h => h⟩

def DoubleSource : EventSystem Bool Bool Bool Bool :=
  ⟨fun _ => True, fun _ => false, fun _ => false, fun _ => false, fun _ => false,
    fun _ => True, fun _ => True, fun _ => True⟩

theorem two_distinct_witnesses :
    DoubleSource.actual false ∧ DoubleSource.actual true ∧
    DoubleSource.actor false = DoubleSource.actor true ∧ (false : Bool) ≠ true :=
  ⟨trivial,trivial,rfl,by decide⟩

theorem retraction_one_record_role_survives :
    RecordedRole DoubleSource (fun e => e = true) false :=
  ⟨true,rfl,rfl⟩

theorem no_records_after_both_retracted :
    ¬ RecordedRole DoubleSource (fun _ => False) false := by
  rintro ⟨e,h,_⟩
  exact h

def ScopedRole {E P : Type} (actual scope : E → Prop) (actsAs : E → P → Prop) (p : P) :=
  ∃ e, actual e ∧ scope e ∧ actsAs e p

theorem scoped_role_weaken {E P : Type} {actual scope broad : E → Prop}
    {actsAs : E → P → Prop} {p : P} (h : ∀ e, scope e → broad e)
    (hr : ScopedRole actual scope actsAs p) : ScopedRole actual broad actsAs p := by
  obtain ⟨e,ha,hs,hp⟩ := hr
  exact ⟨e,ha,h e hs,hp⟩

theorem scope_can_exclude_existing_role :
    ScopedRole (fun _ : Unit => True) (fun _ => True) (fun _ (_ : Bool) => True) false ∧
      ¬ ScopedRole (fun _ : Unit => True) (fun _ => False) (fun _ (_ : Bool) => True) false := by
  refine ⟨⟨(),trivial,trivial,trivial⟩, ?_⟩
  rintro ⟨e,ha,hs,hp⟩
  exact hs

theorem event_without_assigned_actor :
    ∃ actual : Unit → Prop, ∃ actsAs : Unit → Bool → Prop,
      actual () ∧ ∀ p, ¬ ScopedRole actual (fun _ => True) actsAs p := by
  refine ⟨fun _ => True, fun _ _ => False, trivial, ?_⟩
  intro p
  rintro ⟨e,he,hs,hp⟩
  exact hp

theorem event_with_multiple_actors :
    ∃ actual : Unit → Prop, ∃ actsAs : Unit → Bool → Prop,
      actual () ∧ ScopedRole actual (fun _ => True) actsAs false ∧
      ScopedRole actual (fun _ => True) actsAs true :=
  ⟨fun _ => True,fun _ _ => True,trivial,⟨(),trivial,trivial,trivial⟩,⟨(),trivial,trivial,trivial⟩⟩

theorem relational_role_sound {E P : Type} {actual obs scope : E → Prop}
    {actsAs observedActor : E → P → Prop}
    (hs : ∀ e, obs e → actual e)
    (hp : ∀ e p, observedActor e p → actsAs e p) {p : P}
    (h : ScopedRole obs scope observedActor p) : ScopedRole actual scope actsAs p := by
  obtain ⟨e,he,hc,ha⟩ := h
  exact ⟨e,hs e he,hc,hp e p ha⟩

theorem relational_role_complete {E P : Type} {actual obs scope : E → Prop}
    {actsAs observedActor : E → P → Prop} {p : P}
    (hc : ∀ e, actual e → scope e → actsAs e p → obs e ∧ observedActor e p)
    (h : ScopedRole actual scope actsAs p) : ScopedRole obs scope observedActor p := by
  obtain ⟨e,he,hs,ha⟩ := h
  obtain ⟨ho,hp⟩ := hc e he hs ha
  exact ⟨e,ho,hs,hp⟩

end Madhyamaka.Ch24V37
#print axioms Madhyamaka.Ch24V37.actual_actor_role
#print axioms Madhyamaka.Ch24V37.actual_actor_did
#print axioms Madhyamaka.Ch24V37.did_role
#print axioms Madhyamaka.Ch24V37.role_some_act
#print axioms Madhyamaka.Ch24V37.no_actual_no_role
#print axioms Madhyamaka.Ch24V37.sound_record_role
#print axioms Madhyamaka.Ch24V37.complete_role_record
#print axioms Madhyamaka.Ch24V37.sound_complete_iff
#print axioms Madhyamaka.Ch24V37.negative_record_complete
#print axioms Madhyamaka.Ch24V37.no_role_sound_negative
#print axioms Madhyamaka.Ch24V37.idle_intended_authorized_possible
#print axioms Madhyamaka.Ch24V37.idle_not_role
#print axioms Madhyamaka.Ch24V37.active_role
#print axioms Madhyamaka.Ch24V37.active_no_change
#print axioms Madhyamaka.Ch24V37.active_did
#print axioms Madhyamaka.Ch24V37.other_role
#print axioms Madhyamaka.Ch24V37.other_not_role_false
#print axioms Madhyamaka.Ch24V37.unauthorized_actual
#print axioms Madhyamaka.Ch24V37.actual_not_intended
#print axioms Madhyamaka.Ch24V37.idle_active_same_endpoints
#print axioms Madhyamaka.Ch24V37.active_other_same_endpoints
#print axioms Madhyamaka.Ch24V37.endpoint_no_classifier
#print axioms Madhyamaka.Ch24V37.active_endpoints_no_actor_classifier
#print axioms Madhyamaka.Ch24V37.no_observation_sound
#print axioms Madhyamaka.Ch24V37.no_observation_not_recorded
#print axioms Madhyamaka.Ch24V37.missing_negative_not_role_negative
#print axioms Madhyamaka.Ch24V37.missing_not_complete
#print axioms Madhyamaka.Ch24V37.maintains_not_produces
#print axioms Madhyamaka.Ch24V37.invariant_no_production
#print axioms Madhyamaka.Ch24V37.no_production_but_actual
#print axioms Madhyamaka.Ch24V37.omission_not_did
#print axioms Madhyamaka.Ch24V37.no_did_not_omission_without_duty
#print axioms Madhyamaka.Ch24V37.no_did_not_omission_without_ability
#print axioms Madhyamaka.Ch24V37.idle_omission_relative
#print axioms Madhyamaka.Ch24V37.omission_not_intrinsic_blame
#print axioms Madhyamaka.Ch24V37.two_distinct_witnesses
#print axioms Madhyamaka.Ch24V37.retraction_one_record_role_survives
#print axioms Madhyamaka.Ch24V37.no_records_after_both_retracted
#print axioms Madhyamaka.Ch24V37.scoped_role_weaken
#print axioms Madhyamaka.Ch24V37.scope_can_exclude_existing_role
#print axioms Madhyamaka.Ch24V37.event_without_assigned_actor
#print axioms Madhyamaka.Ch24V37.event_with_multiple_actors
#print axioms Madhyamaka.Ch24V37.relational_role_sound
#print axioms Madhyamaka.Ch24V37.relational_role_complete
