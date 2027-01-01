import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V04
universe u v w z
variable {W : Type u} {C : Type v} {K : Type w} {D : Type z}

def Determined (c : W → C) (k : W → K) : Prop :=
  ∀ x y, c x = c y → k x = k y

def Realized (c : W → C) := {a : C // ∃ x, c x = a}
def keyAt (c : W → C) (x : W) : Realized c := ⟨c x, ⟨x,rfl⟩⟩
def Reconstructs (c : W → C) (k : W → K) : Prop :=
  ∃ g : Realized c → K, ∀ x, g (keyAt c x) = k x

theorem reconstruction_sound {c : W → C} {k : W → K}
    (h : Reconstructs c k) : Determined c k := by
  obtain ⟨g,hg⟩ := h
  intro x y e
  rw [← hg x, ← hg y, show keyAt c x = keyAt c y from Subtype.ext e]

theorem reconstruction_complete {c : W → C} {k : W → K}
    (h : Determined c k) : Reconstructs c k := by
  classical
  let g : Realized c → K := fun a => k (Classical.choose a.property)
  exact ⟨g,fun x => h _ x (Classical.choose_spec (keyAt c x).property)⟩

theorem reconstruction_iff (c : W → C) (k : W → K) :
    Reconstructs c k ↔ Determined c k :=
  ⟨reconstruction_sound,reconstruction_complete⟩

theorem reconstruction_unique {c : W → C} {k : W → K}
    {f g : Realized c → K} (hf : ∀ x, f (keyAt c x) = k x)
    (hg : ∀ x, g (keyAt c x) = k x) : f = g := by
  funext a
  obtain ⟨x,hx⟩ := a.property
  have e : keyAt c x = a := Subtype.ext hx
  rw [← e,hf,hg]

theorem collision_no_reconstruction {c : W → C} {k : W → K}
    {x y : W} (e : c x = c y) (n : k x ≠ k y) :
    ¬ Reconstructs c k := fun h => n (reconstruction_sound h x y e)

def join (c : W → C) (d : W → D) (x : W) : C × D := (c x,d x)

theorem refine (c : W → C) (d : W → D) (k : W → K)
    (h : Determined c k) : Determined (join c d) k :=
  fun x y e => h x y (congrArg Prod.fst e)

theorem joint_iff (c : W → C) (d : W → D) (k : W → K) :
    Determined (join c d) k ↔
      ∀ x y, c x = c y → d x = d y → k x = k y := by
  constructor
  · intro h x y hc hd
    apply h x y
    simp [join,hc,hd]
  · intro h x y e
    exact h x y (congrArg Prod.fst e) (congrArg Prod.snd e)

theorem duplicate_no_gain {c : W → C} {d : W → D} {k : W → K}
    (h : Determined c d) :
    Determined (join c d) k ↔ Determined c k := by
  rw [joint_iff]
  exact ⟨fun g x y e => g x y e (h x y e),fun g x y e _ => g x y e⟩

theorem needs_new_separation {c : W → C} {d : W → D} {k : W → K}
    (h : Determined (join c d) k) {x y : W}
    (e : c x = c y) (n : k x ≠ k y) : d x ≠ d y :=
  fun ed => n ((joint_iff c d k).mp h x y e ed)

theorem two_worlds_no_reader {c : W → C} {k : W → K}
    {x y : W} (e : c x = c y) (n : k x ≠ k y) :
    ¬ ∃ read : C → K, ∀ w, read (c w) = k w := by
  intro ⟨r,hr⟩
  exact n (by rw [← hr x,← hr y,e])

def Candidates (c : W → C) (a : C) (k : W → K) (b : K) : Prop :=
  ∃ x, c x = a ∧ k x = b

def Grounded (c : W → C) (a : C) : Prop := ∃ x, c x = a
def Accepted (c : W → C) (a : C) (k : W → K) (b : K) : Prop :=
  Grounded c a ∧ ∀ x, c x = a → k x = b

theorem grounded_candidate {c : W → C} {a : C} (k : W → K) :
    Grounded c a ↔ ∃ b, Candidates c a k b := by
  constructor
  · rintro ⟨x,h⟩
    exact ⟨k x,x,h,rfl⟩
  · rintro ⟨_,x,h,_⟩
    exact ⟨x,h⟩

theorem accepted_candidate {c : W → C} {a : C} {k : W → K} {b : K}
    (h : Accepted c a k b) : Candidates c a k b := by
  obtain ⟨x,hx⟩ := h.1
  exact ⟨x,hx,h.2 x hx⟩

theorem accepted_unique {c : W → C} {a : C} {k : W → K} {b b' : K}
    (h : Accepted c a k b) (h' : Accepted c a k b') : b = b' := by
  obtain ⟨x,hx⟩ := h.1
  exact (h.2 x hx).symm.trans (h'.2 x hx)

theorem distinct_candidates_hold {c : W → C} {a : C} {k : W → K} {b b' : K}
    (h : Candidates c a k b) (h' : Candidates c a k b')
    (ne : b ≠ b') : ¬ ∃ z, Accepted c a k z := by
  rintro ⟨z,hz⟩
  obtain ⟨x,hx,e⟩ := h
  obtain ⟨y,hy,e'⟩ := h'
  exact ne (e.symm.trans ((hz.2 x hx).trans ((hz.2 y hy).symm.trans e')))

theorem empty_fiber_no_accept {c : W → C} {a : C} {k : W → K}
    (h : ¬ Grounded c a) : ¬ ∃ b, Accepted c a k b :=
  fun ⟨_,hb⟩ => h hb.1

theorem determined_accepts_realized {c : W → C} {k : W → K}
    (h : Determined c k) (x : W) : Accepted c (c x) k (k x) :=
  ⟨⟨x,rfl⟩,fun y e => h y x e⟩

theorem local_acceptance_iff_global {c : W → C} {k : W → K} :
    Determined c k ↔ ∀ a, Grounded c a → ∃ b, Accepted c a k b := by
  constructor
  · intro h a ⟨x,e⟩
    exact ⟨k x,⟨⟨x,e⟩,fun y hy => h y x (hy.trans e.symm)⟩⟩
  · intro h x y e
    obtain ⟨b,hb⟩ := h (c x) ⟨x,rfl⟩
    exact (hb.2 x rfl).trans (hb.2 y e.symm).symm

def SameLabel {T : Type u} {L : Type v} (k : T → L) (x y : T) : Prop := k x = k y

theorem injective_relabel {T : Type u} {L : Type v} {M : Type w}
    (k : T → L) (r : L → M) (hr : ∀ x y, r x = r y → x = y)
    (x y : T) : SameLabel (r ∘ k) x y ↔ SameLabel k x y :=
  ⟨fun e => hr _ _ e,fun e => congrArg r e⟩

theorem relabel_forward {T : Type u} {L : Type v} {M : Type w}
    (k : T → L) (r : L → M) {x y : T} (h : SameLabel k x y) :
    SameLabel (r ∘ k) x y := congrArg r h

theorem reidentification_not_recovered {T : Type u} {L : Type v} {M : Type w}
    {O : Type z} (obs : T → O) (k₁ : T → L) (k₂ : T → M)
    {x y : T} (h₁ : SameLabel k₁ x y) (h₂ : ¬ SameLabel k₂ x y) :
    ¬ ∃ F : O → O → Prop,
      (∀ a b, F (obs a) (obs b) ↔ SameLabel k₁ a b) ∧
      (∀ a b, F (obs a) (obs b) ↔ SameLabel k₂ a b) := by
  rintro ⟨F,h,g⟩
  exact h₂ ((g x y).mp ((h x y).mpr h₁))

def Controlled (c : W → C) (k : W → K) (p : W → D) (x y : W) : Prop :=
  c x = c y ∧ k x ≠ k y ∧ p x ≠ p y

theorem controlled_refutes_condition_only {c : W → C} {k : W → K} {p : W → D}
    {x y : W} (h : Controlled c k p x y) : ¬ Determined c p :=
  fun d => h.2.2 (d x y h.1)

theorem controlled_refutes_reconstruction {c : W → C} {k : W → K} {p : W → D}
    {x y : W} (h : Controlled c k p x y) : ¬ Reconstructs c p :=
  fun d => controlled_refutes_condition_only h (reconstruction_sound d)

theorem controlled_not_key_recoverable_from_conditions {c : W → C} {k : W → K}
    {p : W → D} {x y : W} (h : Controlled c k p x y) :
    ¬ Reconstructs c k :=
  collision_no_reconstruction h.1 h.2.1

theorem hidden_key_compatible_with_factoring {c : W → C} {k : W → K} {p : W → D}
    {x y : W} (h : Determined c p) (e : c x = c y) (n : k x ≠ k y) :
    p x = p y ∧ ¬ Reconstructs c k :=
  ⟨h x y e,collision_no_reconstruction e n⟩

def condition (_ : Bool) : Unit := ()
def hidden (x : Bool) : Bool := x
def constantResult (_ : Bool) : Bool := false
def varyingResult (x : Bool) : Bool := x
def separate (x : Bool) : Bool := x
def decorative (x : Bool) : Bool := x

theorem hidden_key_not_reconstructible : ¬ Reconstructs condition hidden :=
  collision_no_reconstruction (x := false) (y := true) rfl (by decide)

theorem constant_result_determined : Determined condition constantResult :=
  fun _ _ _ => rfl

theorem hidden_key_exists_without_effect :
    hidden false ≠ hidden true ∧ constantResult false = constantResult true :=
  ⟨by decide,rfl⟩

theorem separate_window_recovers : Reconstructs (join condition separate) hidden := by
  apply reconstruction_complete
  intro x y e
  exact congrArg Prod.snd e

theorem new_window_not_necessarily_recovery :
    decorative false ≠ decorative true ∧
    Determined (join condition decorative) constantResult :=
  ⟨by decide,fun _ _ _ => rfl⟩

theorem witness_controlled : Controlled condition hidden varyingResult false true :=
  ⟨rfl,by decide,by decide⟩

theorem same_observation_opposed_labels :
    SameLabel condition false true ∧ ¬ SameLabel hidden false true :=
  ⟨rfl,by change false ≠ true; decide⟩

theorem no_uniform_label_identity :
    ¬ ∃ F : Bool → Bool → Prop,
      (∀ a b, F (id a) (id b) ↔ SameLabel condition a b) ∧
      (∀ a b, F (id a) (id b) ↔ SameLabel hidden a b) :=
  reidentification_not_recovered id condition hidden
    same_observation_opposed_labels.1 same_observation_opposed_labels.2

theorem relabel_can_destroy_difference :
    ¬ SameLabel hidden false true ∧ SameLabel (condition ∘ hidden) false true :=
  ⟨by change false ≠ true; decide,rfl⟩

def explanatoryA (key _nuisance : Bool) := key
def explanatoryB (_key nuisance : Bool) := nuisance

theorem confounded_models_agree (b : Bool) :
    explanatoryA b b = explanatoryB b b := rfl

theorem independent_intervention_separates :
    explanatoryA true false ≠ explanatoryB true false := by decide

theorem observed_key_result_change_not_sufficient_for_direct_effect :
    explanatoryA false false ≠ explanatoryA true true ∧
    explanatoryB false false ≠ explanatoryB true true ∧
    explanatoryB false false = explanatoryB true false :=
  ⟨by decide,by decide,rfl⟩

theorem independent_effect_only_under_fixed_nuisance :
    (∀ n, explanatoryA false n ≠ explanatoryA true n) ∧
    (∀ n, explanatoryB false n = explanatoryB true n) :=
  ⟨fun _ => by change false ≠ true; decide,fun _ => rfl⟩

theorem distinct_hidden_candidates :
    Candidates condition () hidden false ∧ Candidates condition () hidden true :=
  ⟨⟨false,rfl,rfl⟩,⟨true,rfl,rfl⟩⟩

theorem hidden_hold : ¬ ∃ b, Accepted condition () hidden b :=
  distinct_candidates_hold distinct_hidden_candidates.1 distinct_hidden_candidates.2 (by decide)

theorem two_sources_can_share_same_data :
    (∀ b, explanatoryA b b = explanatoryB b b) ∧
      (∃ k n, explanatoryA k n ≠ explanatoryB k n) :=
  ⟨confounded_models_agree,⟨true,false,independent_intervention_separates⟩⟩


def WindowComplete (c : W → C) (d : W → D) (k : W → K) : Prop :=
  ∀ x y, c x = c y → k x ≠ k y → d x ≠ d y

def WindowSound (c : W → C) (d : W → D) (k : W → K) : Prop :=
  ∀ x y, c x = c y → d x ≠ d y → k x ≠ k y

theorem complete_iff_reconstructs (c : W → C) (d : W → D) (k : W → K) :
    WindowComplete c d k ↔ Reconstructs (join c d) k := by
  rw [reconstruction_iff, joint_iff]
  constructor
  · intro h x y hc hd
    exact Classical.byContradiction (fun ne => h x y hc ne hd)
  · intro h x y hc ne hd
    exact ne (h x y hc hd)

theorem sound_not_required :
    WindowComplete condition decorative constantResult ∧
    ¬ WindowSound condition decorative constantResult := by
  constructor
  · intro x y _ ne
    exact False.elim (ne rfl)
  · intro h
    exact h false true rfl (by decide) rfl

theorem sound_not_sufficient :
    WindowSound condition constantResult hidden ∧
    ¬ WindowComplete condition constantResult hidden := by
  constructor
  · intro x y _ ne
    exact False.elim (ne rfl)
  · intro h
    exact h false true rfl (by decide) rfl

theorem condition_generated_key_blocks_separate_intervention
    {c : W → C} {k : W → K} (h : Determined c k) :
    ¬ ∃ x y, c x = c y ∧ k x ≠ k y := by
  rintro ⟨x,y,e,ne⟩
  exact ne (h x y e)

theorem same_condition_local_can_be_known_despite_global_collision :
    let c : Nat → Bool := fun x => x = 0
    let k : Nat → Bool := fun x => x = 1
    Accepted c true k false ∧ ¬ Reconstructs c k := by
  dsimp
  constructor
  · refine ⟨⟨0,by decide⟩,?_⟩
    intro x h
    have e : x = 0 := of_decide_eq_true h
    subst x
    decide
  · apply collision_no_reconstruction (x := 1) (y := 2) <;> decide

def OptionalKey := Option (Bool → Bool)
def dataOnly (_ : OptionalKey) (x : Bool) := x
def posited (k : OptionalKey) : Prop := k.isSome = true

theorem no_key_model_same_data :
    (∀ x, dataOnly none x = dataOnly (some hidden) x) ∧
    ¬ posited none ∧ posited (some hidden) :=
  ⟨fun _ => rfl,by change false ≠ true; decide,rfl⟩

theorem no_uniform_key_presence_reader :
    ¬ ∃ F : (Bool → Bool) → Prop,
      ∀ m : OptionalKey, F (dataOnly m) ↔ posited m := by
  rintro ⟨F,h⟩
  have p : F (dataOnly (some hidden)) := (h (some hidden)).mpr rfl
  have q : posited none := (h none).mp p
  cases q

end Madhyamaka.Ch27V04

#print axioms Madhyamaka.Ch27V04.reconstruction_sound
#print axioms Madhyamaka.Ch27V04.reconstruction_complete
#print axioms Madhyamaka.Ch27V04.reconstruction_iff
#print axioms Madhyamaka.Ch27V04.reconstruction_unique
#print axioms Madhyamaka.Ch27V04.collision_no_reconstruction
#print axioms Madhyamaka.Ch27V04.refine
#print axioms Madhyamaka.Ch27V04.joint_iff
#print axioms Madhyamaka.Ch27V04.duplicate_no_gain
#print axioms Madhyamaka.Ch27V04.needs_new_separation
#print axioms Madhyamaka.Ch27V04.two_worlds_no_reader
#print axioms Madhyamaka.Ch27V04.grounded_candidate
#print axioms Madhyamaka.Ch27V04.accepted_candidate
#print axioms Madhyamaka.Ch27V04.accepted_unique
#print axioms Madhyamaka.Ch27V04.distinct_candidates_hold
#print axioms Madhyamaka.Ch27V04.empty_fiber_no_accept
#print axioms Madhyamaka.Ch27V04.determined_accepts_realized
#print axioms Madhyamaka.Ch27V04.local_acceptance_iff_global
#print axioms Madhyamaka.Ch27V04.injective_relabel
#print axioms Madhyamaka.Ch27V04.relabel_forward
#print axioms Madhyamaka.Ch27V04.reidentification_not_recovered
#print axioms Madhyamaka.Ch27V04.controlled_refutes_condition_only
#print axioms Madhyamaka.Ch27V04.controlled_refutes_reconstruction
#print axioms Madhyamaka.Ch27V04.controlled_not_key_recoverable_from_conditions
#print axioms Madhyamaka.Ch27V04.hidden_key_compatible_with_factoring
#print axioms Madhyamaka.Ch27V04.hidden_key_not_reconstructible
#print axioms Madhyamaka.Ch27V04.constant_result_determined
#print axioms Madhyamaka.Ch27V04.hidden_key_exists_without_effect
#print axioms Madhyamaka.Ch27V04.separate_window_recovers
#print axioms Madhyamaka.Ch27V04.new_window_not_necessarily_recovery
#print axioms Madhyamaka.Ch27V04.witness_controlled
#print axioms Madhyamaka.Ch27V04.same_observation_opposed_labels
#print axioms Madhyamaka.Ch27V04.no_uniform_label_identity
#print axioms Madhyamaka.Ch27V04.relabel_can_destroy_difference
#print axioms Madhyamaka.Ch27V04.confounded_models_agree
#print axioms Madhyamaka.Ch27V04.independent_intervention_separates
#print axioms Madhyamaka.Ch27V04.observed_key_result_change_not_sufficient_for_direct_effect
#print axioms Madhyamaka.Ch27V04.independent_effect_only_under_fixed_nuisance
#print axioms Madhyamaka.Ch27V04.distinct_hidden_candidates
#print axioms Madhyamaka.Ch27V04.hidden_hold
#print axioms Madhyamaka.Ch27V04.two_sources_can_share_same_data

#print axioms Madhyamaka.Ch27V04.complete_iff_reconstructs
#print axioms Madhyamaka.Ch27V04.sound_not_required
#print axioms Madhyamaka.Ch27V04.sound_not_sufficient
#print axioms Madhyamaka.Ch27V04.condition_generated_key_blocks_separate_intervention
#print axioms Madhyamaka.Ch27V04.same_condition_local_can_be_known_despite_global_collision
#print axioms Madhyamaka.Ch27V04.no_key_model_same_data
#print axioms Madhyamaka.Ch27V04.no_uniform_key_presence_reader
