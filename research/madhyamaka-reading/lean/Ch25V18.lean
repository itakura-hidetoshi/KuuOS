import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch25V18
universe u v k
variable {W : Type u} {O : Type v} {A : Type k}

-- Present equality is relative to a specified observation.
def ObsEq (obs : W → O) (x y : W) : Prop := obs x = obs y
def Separating (obs : W → O) : Prop := ∀ x y, ObsEq obs x y → x = y
def Stable (obs : W → O) (step : W → W) : Prop :=
  ∀ x y, ObsEq obs x y → ObsEq obs (step x) (step y)
def Preserves {W : Type u} (R : W → W → Prop) (step : W → W) : Prop :=
  ∀ x y, R x y → R (step x) (step y)

theorem obs_refl (obs : W → O) (x : W) : ObsEq obs x x := rfl
theorem obs_symm {obs : W → O} {x y : W} (h : ObsEq obs x y) : ObsEq obs y x := h.symm
theorem obs_trans {obs : W → O} {x y z : W} (h : ObsEq obs x y) (g : ObsEq obs y z) :
    ObsEq obs x z := h.trans g
theorem identity_implies_observed (obs : W → O) {x y : W} (h : x = y) : ObsEq obs x y :=
  congrArg obs h
theorem separating_means_identity (obs : W → O) (h : Separating obs) (x y : W) :
    ObsEq obs x y ↔ x = y := ⟨h x y,identity_implies_observed obs⟩
theorem any_step_stable_if_separating (obs : W → O) (f : W → W) (h : Separating obs) :
    Stable obs f := by
  intro x y e
  rw [h x y e]
  rfl
theorem stable_id (obs : W → O) : Stable obs id := fun _ _ h => h
theorem stable_comp {obs : W → O} {f g : W → W} (h : Stable obs f) (k' : Stable obs g) :
    Stable obs (g ∘ f) := fun x y e => k' (f x) (f y) (h x y e)
theorem stable_constant (obs : W → O) (w : W) : Stable obs (fun _ => w) :=
  fun _ _ _ => rfl
theorem stable_required_for_observed_update {obs : W → O} {f : W → W}
    (g : O → O) (h : ∀ w, obs (f w) = g (obs w)) : Stable obs f := by
  intro x y e
  exact (h x).trans ((congrArg g e).trans (h y).symm)
theorem unstable_no_observed_update {obs : W → O} {f : W → W}
    (h : ¬ Stable obs f) : ¬ ∃ g : O → O, ∀ w, obs (f w) = g (obs w) :=
  fun ⟨g,e⟩ => h (stable_required_for_observed_update g e)

-- A genuinely constructed quotient transition, only where it is well-defined.
abbrev Q (obs : W → O) := Quot (ObsEq obs)
def qRead (obs : W → O) : Q obs → O :=
  Quot.lift obs (fun _ _ h => h)
def qStep (obs : W → O) (step : W → W) (h : Stable obs step) : Q obs → Q obs :=
  Quot.lift (fun w => Quot.mk (ObsEq obs) (step w))
    (fun x y e => Quot.sound (h x y e))
theorem qread_mk (obs : W → O) (x : W) : qRead obs (Quot.mk (ObsEq obs) x) = obs x := rfl
theorem qstep_mk (obs : W → O) (step : W → W) (h : Stable obs step) (x : W) :
    qStep obs step h (Quot.mk (ObsEq obs) x) = Quot.mk (ObsEq obs) (step x) := rfl
theorem quotient_eq_iff (obs : W → O) (x y : W) :
    Quot.mk (ObsEq obs) x = Quot.mk (ObsEq obs) y ↔ ObsEq obs x y :=
  ⟨fun h => congrArg (qRead obs) h, Quot.sound⟩
def HasDescent (obs : W → O) (step : W → W) : Prop :=
  ∃ g : Q obs → Q obs, ∀ x, g (Quot.mk (ObsEq obs) x) = Quot.mk (ObsEq obs) (step x)
theorem stable_has_descent (obs : W → O) (f : W → W) (h : Stable obs f) :
    HasDescent obs f := ⟨qStep obs f h,qstep_mk obs f h⟩
theorem descent_implies_stable {obs : W → O} {f : W → W} (h : HasDescent obs f) :
    Stable obs f := by
  obtain ⟨g,hg⟩ := h
  intro x y e
  apply (quotient_eq_iff obs (f x) (f y)).mp
  exact (hg x).symm.trans ((congrArg g (Quot.sound e)).trans (hg y))
theorem descent_iff_stable (obs : W → O) (f : W → W) :
    HasDescent obs f ↔ Stable obs f :=
  ⟨descent_implies_stable,stable_has_descent obs f⟩
theorem descent_unique {obs : W → O} {f : W → W} {g h : Q obs → Q obs}
    (e : ∀ x, g (Quot.mk (ObsEq obs) x) = Quot.mk (ObsEq obs) (f x))
    (d : ∀ x, h (Quot.mk (ObsEq obs) x) = Quot.mk (ObsEq obs) (f x)) : g = h := by
  funext q
  induction q using Quot.ind with
  | mk w => exact (e w).trans (d w).symm

variable {V : Type k}
def joint (obs : W → O) (extra : W → V) (w : W) : O × V := (obs w,extra w)
theorem joint_eq_iff (obs : W → O) (extra : W → V) (x y : W) :
    ObsEq (joint obs extra) x y ↔ ObsEq obs x y ∧ ObsEq extra x y := by
  constructor
  · intro h
    exact ⟨congrArg Prod.fst h,congrArg Prod.snd h⟩
  · rintro ⟨h,g⟩
    exact Prod.ext h g
theorem refinement_preserves_old_observation {obs : W → O} {extra : W → V} {x y : W}
    (h : ObsEq (joint obs extra) x y) : ObsEq obs x y := ((joint_eq_iff obs extra x y).mp h).1
theorem extra_separates_fibers_iff (obs : W → O) (extra : W → V) :
    Separating (joint obs extra) ↔
      ∀ x y, ObsEq obs x y → ObsEq extra x y → x = y := by
  constructor
  · intro h x y e g
    exact h x y ((joint_eq_iff obs extra x y).mpr ⟨e,g⟩)
  · intro h x y e
    exact h x y ((joint_eq_iff obs extra x y).mp e).1 ((joint_eq_iff obs extra x y).mp e).2
theorem duplicate_probe_no_refinement (obs : W → O) (x y : W) :
    ObsEq (joint obs obs) x y ↔ ObsEq obs x y := by
  rw [joint_eq_iff]
  exact ⟨And.left,fun h => ⟨h,h⟩⟩

-- The largest relation compatible with all finite action words and observation.
def run (act : A → W → W) : List A → W → W
  | [], w => w
  | a :: rest, w => run act rest (act a w)
def BehaviorEq (obs : W → O) (act : A → W → W) (x y : W) : Prop :=
  ∀ word, ObsEq obs (run act word x) (run act word y)
theorem behavior_refl (obs : W → O) (act : A → W → W) (x : W) : BehaviorEq obs act x x :=
  fun _ => rfl
theorem behavior_symm {obs : W → O} {act : A → W → W} {x y : W}
    (h : BehaviorEq obs act x y) : BehaviorEq obs act y x := fun w => (h w).symm
theorem behavior_trans {obs : W → O} {act : A → W → W} {x y z : W}
    (h : BehaviorEq obs act x y) (g : BehaviorEq obs act y z) : BehaviorEq obs act x z :=
  fun w => (h w).trans (g w)
theorem behavior_implies_present {obs : W → O} {act : A → W → W} {x y : W}
    (h : BehaviorEq obs act x y) : ObsEq obs x y := h []
theorem behavior_preserved (obs : W → O) (act : A → W → W) (a : A) :
    Preserves (BehaviorEq obs act) (act a) := fun _ _ h word => h (a :: word)
theorem relation_preserved_under_run (R : W → W → Prop) (act : A → W → W)
    (h : ∀ a, Preserves R (act a)) (word : List A) (x y : W) (e : R x y) :
    R (run act word x) (run act word y) := by
  induction word generalizing x y with
  | nil => exact e
  | cons a word ih => exact ih (act a x) (act a y) (h a x y e)
theorem behavior_maximal (obs : W → O) (act : A → W → W) (R : W → W → Prop)
    (h : ∀ a, Preserves R (act a)) (sound : ∀ x y, R x y → ObsEq obs x y)
    {x y : W} (e : R x y) : BehaviorEq obs act x y :=
  fun word => sound _ _ (relation_preserved_under_run R act h word x y e)
theorem present_behavior_iff_if_stable (obs : W → O) (act : A → W → W)
    (h : ∀ a, Stable obs (act a)) (x y : W) :
    BehaviorEq obs act x y ↔ ObsEq obs x y :=
  ⟨behavior_implies_present,fun e => behavior_maximal obs act (ObsEq obs) h (fun _ _ e => e) e⟩
theorem one_action_distinction {obs : W → O} {act : A → W → W} {x y : W}
    (a : A) (h : ¬ ObsEq obs (act a x) (act a y)) : ¬ BehaviorEq obs act x y :=
  fun e => h (e [a])
theorem behavior_mono {obs : W → O} {extra : W → V} {act : A → W → W} {x y : W}
    (h : BehaviorEq (joint obs extra) act x y) : BehaviorEq obs act x y :=
  fun word => refinement_preserves_old_observation (h word)

-- All states have a total, known current observation, not missing data.
abbrev State := Bool × Bool
def visible (w : State) : Bool := w.1
def hidden (w : State) : Bool := w.2
def reveal (w : State) : State := (w.2,w.1)
def eraseVisible (w : State) : State := (false,w.2)
def noop (w : State) : State := w
def p : State := (false,false)
def q : State := (false,true)
theorem present_alias : ObsEq visible p q := rfl
theorem hidden_diff : ¬ ObsEq hidden p q := by simp [ObsEq,hidden,p,q]
theorem present_not_identity : p ≠ q := by decide
theorem present_not_separating : ¬ Separating visible :=
  fun h => present_not_identity (h p q present_alias)
theorem both_probes_separating : Separating (joint visible hidden) := by
  intro x y h
  obtain ⟨e,g⟩ := (joint_eq_iff visible hidden x y).mp h
  exact Prod.ext e g
theorem reveal_involutive (w : State) : reveal (reveal w) = w := by cases w; rfl
theorem reveal_not_stable : ¬ Stable visible reveal := by
  intro h
  have e := h p q present_alias
  cases e
theorem reveal_no_descent : ¬ HasDescent visible reveal :=
  fun h => reveal_not_stable (descent_implies_stable h)
theorem erase_stable : Stable visible eraseVisible := fun _ _ _ => rfl
theorem erase_has_descent : HasDescent visible eraseVisible := stable_has_descent _ _ erase_stable
theorem erase_not_injective : ∃ x y : State, x ≠ y ∧ eraseVisible x = eraseVisible y := by
  refine ⟨(false,false),(true,false),?_,rfl⟩
  decide
theorem reveal_full_descent : HasDescent (joint visible hidden) reveal :=
  stable_has_descent _ _ (any_step_stable_if_separating _ _ both_probes_separating)
theorem noop_all_behavior_alias : BehaviorEq visible (fun _ : Unit => noop) p q :=
  (present_behavior_iff_if_stable visible (fun _ : Unit => noop) (fun _ => stable_id _) p q).mpr present_alias
theorem reveal_behavior_diff : ¬ BehaviorEq visible (fun _ : Unit => reveal) p q :=
  one_action_distinction () (by simp [ObsEq,visible,reveal,p,q])
theorem behavior_reveal_separating (x y : State) :
    BehaviorEq visible (fun _ : Unit => reveal) x y → x = y := by
  intro h
  apply Prod.ext
  · exact h []
  · exact h [()]

-- A two-step separating intervention exists even when all one-step tests agree.
abbrev Triple := Bool × Bool × Bool
def first (w : Triple) : Bool := w.1
def rotate (w : Triple) : Triple := (w.2.1,w.2.2,w.1)
def t0 : Triple := (false,false,false)
def t1 : Triple := (false,false,true)
theorem first_equal : ObsEq first t0 t1 := rfl
theorem one_step_equal : ObsEq first (rotate t0) (rotate t1) := rfl
theorem two_step_diff : ¬ ObsEq first (rotate (rotate t0)) (rotate (rotate t1)) := by simp [ObsEq,first,rotate,t0,t1]
theorem rotate_three (w : Triple) : rotate (rotate (rotate w)) = w := by
  rcases w with ⟨a,b,c⟩
  rfl
theorem depth_two_complete (x y : Triple) :
    ObsEq first x y → ObsEq first (rotate x) (rotate y) →
      ObsEq first (rotate (rotate x)) (rotate (rotate y)) → x = y := by
  intro a b c
  exact Prod.ext a (Prod.ext b c)
theorem triple_behavior_separating (x y : Triple) :
    BehaviorEq first (fun _ : Unit => rotate) x y → x = y := by
  intro h
  exact depth_two_complete x y (h []) (h [()]) (h [(),()])
theorem one_step_tests_not_complete :
    ∃ x y : Triple, x ≠ y ∧ ObsEq first x y ∧ ObsEq first (rotate x) (rotate y) := by
  refine ⟨t0,t1,?_,first_equal,one_step_equal⟩
  decide
theorem no_one_step_predictor_of_two_step :
    ¬ ∃ g : Bool × Bool → Bool, ∀ x : Triple,
      g (first x,first (rotate x)) = first (rotate (rotate x)) := by
  rintro ⟨g,h⟩
  exact two_step_diff ((h t0).symm.trans (h t1))
-- A failed descent produces a separating pullback observation, if the
-- relevant intervention and exact observation are available.
theorem generated_probe_separates {obs : W → O} {f : W → W} {x y : W}
    (same : ObsEq obs x y) (diff : ¬ ObsEq obs (f x) (f y)) :
    ObsEq obs x y ∧ ¬ ObsEq (joint obs (obs ∘ f)) x y :=
  ⟨same,fun h => diff ((joint_eq_iff obs (obs ∘ f) x y).mp h).2⟩
theorem strict_refinement_iff (obs : W → O) (extra : W → V) :
    (¬ ∀ x y, ObsEq obs x y → ObsEq (joint obs extra) x y) ↔
      ∃ x y, ObsEq obs x y ∧ ¬ ObsEq extra x y := by
  classical
  constructor
  · intro h
    by_cases e : ∃ x y, ObsEq obs x y ∧ ¬ ObsEq extra x y
    · exact e
    · exfalso
      apply h
      intro x y same
      apply (joint_eq_iff obs extra x y).mpr
      refine ⟨same,?_⟩
      exact Classical.byContradiction (fun diff => e ⟨x,y,same,diff⟩)
  · rintro ⟨x,y,same,diff⟩ h
    exact diff ((joint_eq_iff obs extra x y).mp (h x y same)).2
theorem unstable_iff_new_probe (obs : W → O) (f : W → W) :
    (¬ Stable obs f) ↔ ¬ ∀ x y, ObsEq obs x y → ObsEq (joint obs (obs ∘ f)) x y := by
  constructor
  · intro h e
    apply h
    intro x y same
    exact ((joint_eq_iff obs (obs ∘ f) x y).mp (e x y same)).2
  · intro h e
    apply h
    intro x y same
    exact (joint_eq_iff obs (obs ∘ f) x y).mpr ⟨same,e x y same⟩
theorem new_probe_reveal : ¬ ObsEq (joint visible (visible ∘ reveal)) p q :=
  (generated_probe_separates present_alias (by simp [ObsEq,visible,reveal,p,q])).2
-- Equality for all specified context probes and equality under actions are
-- distinct when the two test families are not linked by a hypothesis.
def AllContexts {C : Type k} (probe : C → W → O) (x y : W) : Prop :=
  ∀ c, ObsEq (probe c) x y
def twoContexts (c : Bool) : State → Bool := if c then hidden else visible
theorem context_eq_implies_base {C : Type k} (probe : C → W → O)
    (c : C) {x y : W} (h : AllContexts probe x y) : ObsEq (probe c) x y := h c
theorem context_separation (x y : State) : AllContexts twoContexts x y ↔ x = y := by
  constructor
  · intro h
    exact Prod.ext (h false) (h true)
  · intro e c
    exact congrArg (twoContexts c) e
theorem behavior_not_all_contexts :
    BehaviorEq visible (fun _ : Unit => noop) p q ∧ ¬ AllContexts twoContexts p q :=
  ⟨noop_all_behavior_alias,fun h => present_not_identity ((context_separation p q).mp h)⟩
theorem all_contexts_not_behavior :
    AllContexts (fun _ : Bool => visible) p q ∧ ¬ BehaviorEq visible (fun _ : Unit => reveal) p q :=
  ⟨fun _ => present_alias,reveal_behavior_diff⟩
-- Arbitrary finite coordinate lists fail to distinguish all infinite bit sequences.
def bound : List Nat → Nat
  | [] => 0
  | n :: ns => max (n+1) (bound ns)
theorem mem_lt_bound (ns : List Nat) (i : Nat) (h : i ∈ ns) : i < bound ns := by
  induction ns with
  | nil => cases h
  | cons n ns ih =>
    rcases List.mem_cons.mp h with e|e
    · subst i
      exact Nat.lt_of_lt_of_le (Nat.lt_succ_self n) (Nat.le_max_left _ _)
    · exact Nat.lt_of_lt_of_le (ih e) (Nat.le_max_right _ _)
def zeroBits (_ : Nat) : Bool := false
def oneAt (n i : Nat) : Bool := i == n
theorem finite_probes_alias (ns : List Nat) :
    ∀ i ∈ ns, zeroBits i = oneAt (bound ns) i := by
  intro i h
  have e : i ≠ bound ns := Nat.ne_of_lt (mem_lt_bound ns i h)
  simp [zeroBits,oneAt,e]
theorem outside_probe_diff (ns : List Nat) : zeroBits (bound ns) ≠ oneAt (bound ns) (bound ns) := by
  simp [zeroBits,oneAt]
theorem finite_coordinates_not_separating (ns : List Nat) :
    ∃ x y : Nat → Bool, (∀ i ∈ ns, x i = y i) ∧ x ≠ y :=
  ⟨zeroBits,oneAt (bound ns),finite_probes_alias ns,
    fun e => outside_probe_diff ns (congrArg (fun g : Nat → Bool => g (bound ns)) e)⟩

end Madhyamaka.Ch25V18

#print axioms Madhyamaka.Ch25V18.obs_refl
#print axioms Madhyamaka.Ch25V18.obs_symm
#print axioms Madhyamaka.Ch25V18.obs_trans
#print axioms Madhyamaka.Ch25V18.identity_implies_observed
#print axioms Madhyamaka.Ch25V18.separating_means_identity
#print axioms Madhyamaka.Ch25V18.any_step_stable_if_separating
#print axioms Madhyamaka.Ch25V18.stable_id
#print axioms Madhyamaka.Ch25V18.stable_comp
#print axioms Madhyamaka.Ch25V18.stable_constant
#print axioms Madhyamaka.Ch25V18.stable_required_for_observed_update
#print axioms Madhyamaka.Ch25V18.unstable_no_observed_update
#print axioms Madhyamaka.Ch25V18.qread_mk
#print axioms Madhyamaka.Ch25V18.qstep_mk
#print axioms Madhyamaka.Ch25V18.quotient_eq_iff
#print axioms Madhyamaka.Ch25V18.stable_has_descent
#print axioms Madhyamaka.Ch25V18.descent_implies_stable
#print axioms Madhyamaka.Ch25V18.descent_iff_stable
#print axioms Madhyamaka.Ch25V18.descent_unique
#print axioms Madhyamaka.Ch25V18.joint_eq_iff
#print axioms Madhyamaka.Ch25V18.refinement_preserves_old_observation
#print axioms Madhyamaka.Ch25V18.extra_separates_fibers_iff
#print axioms Madhyamaka.Ch25V18.duplicate_probe_no_refinement
#print axioms Madhyamaka.Ch25V18.behavior_refl
#print axioms Madhyamaka.Ch25V18.behavior_symm
#print axioms Madhyamaka.Ch25V18.behavior_trans
#print axioms Madhyamaka.Ch25V18.behavior_implies_present
#print axioms Madhyamaka.Ch25V18.behavior_preserved
#print axioms Madhyamaka.Ch25V18.relation_preserved_under_run
#print axioms Madhyamaka.Ch25V18.behavior_maximal
#print axioms Madhyamaka.Ch25V18.present_behavior_iff_if_stable
#print axioms Madhyamaka.Ch25V18.one_action_distinction
#print axioms Madhyamaka.Ch25V18.behavior_mono
#print axioms Madhyamaka.Ch25V18.present_alias
#print axioms Madhyamaka.Ch25V18.hidden_diff
#print axioms Madhyamaka.Ch25V18.present_not_identity
#print axioms Madhyamaka.Ch25V18.present_not_separating
#print axioms Madhyamaka.Ch25V18.both_probes_separating
#print axioms Madhyamaka.Ch25V18.reveal_involutive
#print axioms Madhyamaka.Ch25V18.reveal_not_stable
#print axioms Madhyamaka.Ch25V18.reveal_no_descent
#print axioms Madhyamaka.Ch25V18.erase_stable
#print axioms Madhyamaka.Ch25V18.erase_has_descent
#print axioms Madhyamaka.Ch25V18.erase_not_injective
#print axioms Madhyamaka.Ch25V18.reveal_full_descent
#print axioms Madhyamaka.Ch25V18.noop_all_behavior_alias
#print axioms Madhyamaka.Ch25V18.reveal_behavior_diff
#print axioms Madhyamaka.Ch25V18.behavior_reveal_separating
#print axioms Madhyamaka.Ch25V18.first_equal
#print axioms Madhyamaka.Ch25V18.one_step_equal
#print axioms Madhyamaka.Ch25V18.two_step_diff
#print axioms Madhyamaka.Ch25V18.rotate_three
#print axioms Madhyamaka.Ch25V18.depth_two_complete
#print axioms Madhyamaka.Ch25V18.triple_behavior_separating
#print axioms Madhyamaka.Ch25V18.one_step_tests_not_complete
#print axioms Madhyamaka.Ch25V18.no_one_step_predictor_of_two_step
#print axioms Madhyamaka.Ch25V18.generated_probe_separates
#print axioms Madhyamaka.Ch25V18.strict_refinement_iff
#print axioms Madhyamaka.Ch25V18.unstable_iff_new_probe
#print axioms Madhyamaka.Ch25V18.new_probe_reveal
#print axioms Madhyamaka.Ch25V18.context_eq_implies_base
#print axioms Madhyamaka.Ch25V18.context_separation
#print axioms Madhyamaka.Ch25V18.behavior_not_all_contexts
#print axioms Madhyamaka.Ch25V18.all_contexts_not_behavior
#print axioms Madhyamaka.Ch25V18.mem_lt_bound
#print axioms Madhyamaka.Ch25V18.finite_probes_alias
#print axioms Madhyamaka.Ch25V18.outside_probe_diff
#print axioms Madhyamaka.Ch25V18.finite_coordinates_not_separating
