import Lean
namespace Madhyamaka.Ch24V33
#eval Lean.versionString
universe u v w
variable {S : Type u} {A : Type v} {C : Type w}

def Gain (P : S → Prop) (x y : S) := ¬ P x ∧ P y
def Loss (P : S → Prop) (x y : S) := P x ∧ ¬ P y
def Keep (P : S → Prop) (x y : S) := P x ∧ P y
def AbsentBoth (P : S → Prop) (x y : S) := ¬ P x ∧ ¬ P y
def Fixed (E : C → S → A → S → Prop) (P : S → Prop) :=
  ∀ c x a y, E c x a y → (P x ↔ P y)
def Generated (E : C → S → A → S → Prop) (P : S → Prop) :=
  ∃ c x a y, E c x a y ∧ Gain P x y
def Destroyed (E : C → S → A → S → Prop) (P : S → Prop) :=
  ∃ c x a y, E c x a y ∧ Loss P x y

theorem fixed_no_generation {E : C → S → A → S → Prop} {P : S → Prop}
    (h : Fixed E P) : ¬ Generated E P := by
  rintro ⟨c,x,a,y,e,n,p⟩
  exact n ((h c x a y e).mpr p)

theorem fixed_no_destruction {E : C → S → A → S → Prop} {P : S → Prop}
    (h : Fixed E P) : ¬ Destroyed E P := by
  rintro ⟨c,x,a,y,e,p,n⟩
  exact n ((h c x a y e).mp p)

theorem generated_refutes_fixed {E : C → S → A → S → Prop} {P : S → Prop}
    (h : Generated E P) : ¬ Fixed E P := fun f => fixed_no_generation f h

theorem destroyed_refutes_fixed {E : C → S → A → S → Prop} {P : S → Prop}
    (h : Destroyed E P) : ¬ Fixed E P := fun f => fixed_no_destruction f h

theorem fixed_iff_no_gain_loss {E : C → S → A → S → Prop} {P : S → Prop} :
    Fixed E P ↔ (¬ Generated E P ∧ ¬ Destroyed E P) := by
  constructor
  · intro h; exact ⟨fixed_no_generation h,fixed_no_destruction h⟩
  · rintro ⟨ng,nl⟩ c x a y e
    constructor
    · intro p
      apply Classical.byContradiction
      intro n
      exact nl ⟨c,x,a,y,e,p,n⟩
    · intro p
      apply Classical.byContradiction
      intro n
      exact ng ⟨c,x,a,y,e,n,p⟩

theorem gain_not_keep {P : S → Prop} {x y : S} (h : Gain P x y) : ¬ Keep P x y :=
  fun k => h.1 k.1
theorem loss_not_gain {P : S → Prop} {x y : S} (h : Loss P x y) : ¬ Gain P x y :=
  fun k => k.1 h.1
theorem keep_not_loss {P : S → Prop} {x y : S} (h : Keep P x y) : ¬ Loss P x y :=
  fun k => k.2 h.2
theorem absence_not_gain {P : S → Prop} {x y : S} (h : AbsentBoth P x y) : ¬ Gain P x y :=
  fun k => h.2 k.2
theorem gain_requires_different_state {P : S → Prop} {x y : S} (h : Gain P x y) : x ≠ y := by
  intro e; cases e; exact h.1 h.2
theorem loss_requires_different_state {P : S → Prop} {x y : S} (h : Loss P x y) : x ≠ y := by
  intro e; cases e; exact h.2 h.1
theorem four_cases {P : S → Prop} {x y : S} :
    Gain P x y ∨ Loss P x y ∨ Keep P x y ∨ AbsentBoth P x y := by
  classical
  by_cases hx : P x <;> by_cases hy : P y
  · exact Or.inr (Or.inr (Or.inl ⟨hx,hy⟩))
  · exact Or.inr (Or.inl ⟨hx,hy⟩)
  · exact Or.inl ⟨hx,hy⟩
  · exact Or.inr (Or.inr (Or.inr ⟨hx,hy⟩))

def positiveB (b : Bool) : Prop := b = true
def flipE (_ : Unit) (x : Bool × Bool) (_ : Unit) (y : Bool × Bool) :=
  y = (x.1, !x.2)
def firstP (x : Bool × Bool) : Prop := x.1 = true

theorem fixed_but_changes_state :
    Fixed flipE firstP ∧ ∃ c x a y, flipE c x a y ∧ x ≠ y := by
  constructor
  · intro c x a y e; unfold flipE at e; subst y; rfl
  · exact ⟨(),(true,false),(),(true,true),rfl,by decide⟩

def loopE (_ : Unit) (x : Bool) (_ : Unit) (y : Bool) := y = x
theorem fixed_but_action_exists :
    Fixed loopE positiveB ∧ ∃ c x a y, loopE c x a y := by
  constructor
  · intro c x a y e; unfold loopE at e; subst y; rfl
  · exact ⟨(),true,(),true,rfl⟩

def Outcome (T : C → S → A → S → Prop) (c : C) (x : S) (a : A) (y : S) := T c x a y
def Contrast (T : C → S → A → S → Prop) (P : S → Prop)
    (c : C) (x : S) (actual baseline : A) (y z : S) :=
  T c x actual y ∧ T c x baseline z ∧ P y ∧ ¬ P z
def Maintenance (T : C → S → A → S → Prop) (P : S → Prop)
    (c : C) (x : S) (actual baseline : A) (y z : S) :=
  P x ∧ Contrast T P c x actual baseline y z
def Production (T : C → S → A → S → Prop) (P : S → Prop)
    (c : C) (x : S) (actual baseline : A) (y z : S) :=
  ¬ P x ∧ Contrast T P c x actual baseline y z
def Deterministic (T : C → S → A → S → Prop) :=
  ∀ c x a y z, T c x a y → T c x a z → y = z

theorem contrast_different_outcomes {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : Contrast T P c x a b y z) : y ≠ z := by
  intro e; cases e; exact h.2.2.2 h.2.2.1

theorem contrast_distinct_actions {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (d : Deterministic T) (h : Contrast T P c x a b y z) :
    a ≠ b := by
  intro e; cases e
  exact contrast_different_outcomes h (d c x a y z h.1 h.2.1)

theorem production_gain {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : Production T P c x a b y z) : Gain P x y :=
  ⟨h.1,h.2.2.2.1⟩

theorem maintenance_keep {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : Maintenance T P c x a b y z) : Keep P x y :=
  ⟨h.1,h.2.2.2.1⟩

theorem maintenance_no_gain {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : Maintenance T P c x a b y z) : ¬ Gain P x y :=
  fun g => g.1 h.1

theorem production_not_maintenance {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : Production T P c x a b y z) :
    ¬ Maintenance T P c x a b y z := fun m => h.1 m.1

theorem contrast_partition {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} :
    Contrast T P c x a b y z ↔ Production T P c x a b y z ∨ Maintenance T P c x a b y z := by
  constructor
  · intro h; classical
    by_cases p : P x
    · exact Or.inr ⟨p,h⟩
    · exact Or.inl ⟨p,h⟩
  · rintro (h|h) <;> exact h.2

theorem contrast_refutes_global_fixed {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : Contrast T P c x a b y z) : ¬ Fixed T P := by
  intro f
  exact h.2.2.2 ((f c x b z h.2.1).mp ((f c x a y h.1).mpr h.2.2.1))

def Table (_ : Unit) (_ a : Bool) (y : Bool) := y = a
theorem maintenance_example :
    Maintenance Table positiveB () true true false true false := by
  exact ⟨rfl,rfl,rfl,rfl,by unfold positiveB; decide⟩

theorem creation_example :
    Production Table positiveB () false true false true false := by
  exact ⟨by unfold positiveB; decide,rfl,rfl,rfl,by unfold positiveB; decide⟩

def spontaneous (_ : Unit) (_ _ : Bool) (y : Bool) := y = true
theorem gain_without_positive_contrast :
    Gain positiveB false true ∧ spontaneous () false true true ∧
      ¬ ∃ z, Contrast spontaneous positiveB () false true false true z := by
  refine ⟨⟨by unfold positiveB; decide,rfl⟩,rfl,?_⟩
  rintro ⟨z,h⟩
  exact h.2.2.2 h.2.1

def permissive (_ : Unit) (_ _ _ : Bool) : Prop := True
theorem same_action_nondeterministic_contrast :
    Contrast permissive positiveB () true true true true false :=
  ⟨trivial,trivial,rfl,by unfold positiveB; decide⟩

def Authorized (T : C → S → A → S → Prop) (L : C → S → A → Prop)
    (c : C) (x : S) (a : A) (y : S) := L c x a ∧ T c x a y

theorem authorized_outcome {T : C → S → A → S → Prop} {L : C → S → A → Prop}
    {c : C} {x y : S} {a : A} (h : Authorized T L c x a y) : T c x a y := h.2

theorem contrast_not_permission : Contrast Table positiveB () false true false true false ∧
    ¬ Authorized Table (fun _ _ _ => False) () false true true :=
  ⟨creation_example.2,fun h => h.1⟩

def readResult (m : Option Bool) : Prop := m = some true
def readNegative (m : Option Bool) : Prop := m = some false

theorem missing_not_false : ¬ readNegative none := by unfold readNegative; decide
theorem missing_not_true : ¬ readResult none := by unfold readResult; decide
theorem negative_not_missing : (some false : Option Bool) ≠ none := by decide
theorem positive_not_negative {m : Option Bool} (h : readResult m) : ¬ readNegative m := by
  intro n
  have e : some true = some false := h.symm.trans n
  cases e

def Compatible (o : Option Bool) (b : Bool) : Prop := o = none ∨ o = some b
theorem missing_compatible_both : Compatible none true ∧ Compatible none false :=
  ⟨Or.inl rfl,Or.inl rfl⟩
theorem observed_false_excludes_true : ¬ Compatible (some false) true := by
  unfold Compatible; decide

structure Event where
  actor : Bool
  act : Bool
  before : Bool
  after : Bool
  deriving DecidableEq

def endpoints (e : Event) : Bool × Bool := (e.before,e.after)
def attributions (e : Event) : Bool × Bool := (e.actor,e.act)
def ev1 : Event := ⟨false,false,false,true⟩
def ev2 : Event := ⟨true,true,false,true⟩
theorem same_endpoints_distinct_event : endpoints ev1 = endpoints ev2 ∧ ev1 ≠ ev2 :=
  ⟨rfl,by decide⟩
theorem endpoints_no_attribution_decoder :
    ¬ ∃ f : Bool × Bool → Bool × Bool, ∀ e, f (endpoints e) = attributions e := by
  rintro ⟨f,h⟩
  have e : attributions ev1 = attributions ev2 := (h ev1).symm.trans (h ev2)
  exact (by decide : attributions ev1 ≠ attributions ev2) e

def label (c : Bool) (e : Event) : Bool := c == e.act
theorem same_event_changed_label : label false ev1 ≠ label true ev1 := by decide
theorem equal_label_not_equal_event :
    label false ev1 = label true ev2 ∧ ev1 ≠ ev2 := ⟨rfl,by decide⟩

theorem no_contrast_if_all_outcomes_same {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (h : ∀ y z, T c x a y → T c x b z → (P y ↔ P z)) :
    ¬ Contrast T P c x a b y z := by
  intro e; exact e.2.2.2 ((h y z e.1 e.2.1).mp e.2.2.1)

def Robust (T : C → S → A → S → Prop) (P : S → Prop)
    (c : C) (x : S) (a b : A) :=
  (∃ y, T c x a y) ∧ (∃ z, T c x b z) ∧
  (∀ y, T c x a y → P y) ∧ (∀ z, T c x b z → ¬ P z)

theorem robust_contrast {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x : S} {a b : A} (h : Robust T P c x a b) :
    ∃ y z, Contrast T P c x a b y z := by
  obtain ⟨⟨y,hy⟩,⟨z,hz⟩,p,n⟩ := h
  exact ⟨y,z,hy,hz,p y hy,n z hz⟩

theorem robust_distinct_actions {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x : S} {a b : A} (h : Robust T P c x a b) : a ≠ b := by
  intro e; cases e
  obtain ⟨⟨y,hy⟩,_,p,n⟩ := h
  exact n y hy (p y hy)

theorem robust_requires_nonempty_actual {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x : S} {a b : A} (h : Robust T P c x a b) : ∃ y, T c x a y := h.1
theorem robust_requires_nonempty_baseline {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x : S} {a b : A} (h : Robust T P c x a b) : ∃ y, T c x b y := h.2.1
theorem deterministic_contrast_robust {T : C → S → A → S → Prop} {P : S → Prop}
    {c : C} {x y z : S} {a b : A} (d : Deterministic T) (h : Contrast T P c x a b y z) :
    Robust T P c x a b := by
  refine ⟨⟨y,h.1⟩,⟨z,h.2.1⟩,?_,?_⟩
  · intro y' e; have eq := d c x a y' y e h.1; exact eq.symm ▸ h.2.2.1
  · intro z' e; have eq := d c x b z' z e h.2.1; exact eq.symm ▸ h.2.2.2

theorem possible_contrast_not_robust :
    Contrast permissive positiveB () true true false true false ∧
      ¬ Robust permissive positiveB () true true false := by
  refine ⟨⟨trivial,trivial,rfl,by unfold positiveB; decide⟩,?_⟩
  intro h
  have p := h.2.2.1 false trivial
  cases p

theorem actual_observations_equal (x y : Bool) :
    Table () x true y ↔ spontaneous () x true y := Iff.rfl

theorem table_deterministic : Deterministic Table := by
  intro c x a y z hy hz
  exact hy.trans hz.symm

theorem spontaneous_deterministic : Deterministic spontaneous := by
  intro c x a y z hy hz
  exact hy.trans hz.symm

theorem same_actual_different_counterfactual :
    (∀ x y, Table () x true y ↔ spontaneous () x true y) ∧
    Robust Table positiveB () true true false ∧
    ¬ Robust spontaneous positiveB () true true false := by
  refine ⟨actual_observations_equal,deterministic_contrast_robust table_deterministic maintenance_example.2,?_⟩
  intro r
  exact r.2.2.2 true rfl rfl

def hidden (world _ a : Bool) : Bool := if world then a else true
def actualReading (world x : Bool) : Bool := hidden world x true
def contrastReading (world x : Bool) : Bool :=
  hidden world x true && !(hidden world x false)

theorem actual_reading_same (x : Bool) : actualReading false x = actualReading true x := rfl

theorem counterfactual_different (x : Bool) :
    contrastReading false x ≠ contrastReading true x := by
  unfold contrastReading hidden
  decide

theorem no_actual_decoder :
    ¬ ∃ f : Bool → Bool → Bool, ∀ w x, f x (actualReading w x) = contrastReading w x := by
  rintro ⟨f,h⟩
  have e : contrastReading false true = contrastReading true true :=
    (h false true).symm.trans (h true true)
  exact counterfactual_different true e

theorem baseline_separates (x : Bool) : hidden false x false ≠ hidden true x false := by
  unfold hidden; decide

def SoundReading (P : S → Prop) (observe : S → Option Bool) :=
  (∀ x, observe x = some true → P x) ∧ (∀ x, observe x = some false → ¬ P x)

theorem sound_observed_gain {P : S → Prop} {observe : S → Option Bool} {x y : S}
    (h : SoundReading P observe) (hx : observe x = some false) (hy : observe y = some true) :
    Gain P x y := ⟨h.2 x hx,h.1 y hy⟩

theorem sound_observed_keep {P : S → Prop} {observe : S → Option Bool} {x y : S}
    (h : SoundReading P observe) (hx : observe x = some true) (hy : observe y = some true) :
    Keep P x y := ⟨h.1 x hx,h.1 y hy⟩

theorem all_missing_sound (P : S → Prop) : SoundReading P (fun _ => none) := by
  constructor <;> intro x h <;> cases h

theorem no_true_reading_without_sound :
    ((fun _ : Bool => some true) false = some true) ∧ ¬ positiveB false :=
  ⟨rfl,by unfold positiveB; decide⟩

theorem missing_before_compatible_gain :
    SoundReading positiveB (fun x => if x then some true else none) ∧
    (∃ x y : Bool, (if x then some true else none) = none ∧
      (if y then some true else none) = some true ∧ Gain positiveB x y) := by
  constructor
  · constructor
    · intro x hx; cases x <;> simp_all [positiveB]
    · intro x hx; cases x <;> simp_all
  · exact ⟨false,true,rfl,rfl,by unfold Gain positiveB; decide⟩

theorem missing_before_compatible_keep :
    SoundReading positiveB (fun _ => none) ∧
    (∃ x y : Bool, (none : Option Bool) = none ∧ some y = some true ∧ Keep positiveB x y) :=
  ⟨all_missing_sound positiveB,⟨true,true,rfl,rfl,rfl,rfl⟩⟩

def Receipt (Executed Allowed : Event → Prop) (e : Event) := Executed e ∧ Allowed e
def actualEvent (e : Event) : Prop := e = ev1
def permittedEvent (e : Event) : Prop := e = ev2

theorem executed_not_allowed :
    ∃ e : Event, actualEvent e ∧ ¬ permittedEvent e :=
  ⟨ev1,rfl,by unfold permittedEvent; decide⟩
theorem allowed_not_executed :
    ∃ e : Event, permittedEvent e ∧ ¬ actualEvent e :=
  ⟨ev2,rfl,by unfold actualEvent; decide⟩

theorem receipt_requires_both {Executed Allowed : Event → Prop} {e : Event}
    (h : Receipt Executed Allowed e) : Executed e ∧ Allowed e := h

def executedLoop : Event := ⟨false,true,true,true⟩
theorem execution_with_same_endpoint :
    (∃ e : Event, e = executedLoop ∧ e.before = e.after) :=
  ⟨executedLoop,rfl,rfl⟩

end Madhyamaka.Ch24V33

#print axioms Madhyamaka.Ch24V33.fixed_no_generation
#print axioms Madhyamaka.Ch24V33.fixed_no_destruction
#print axioms Madhyamaka.Ch24V33.generated_refutes_fixed
#print axioms Madhyamaka.Ch24V33.destroyed_refutes_fixed
#print axioms Madhyamaka.Ch24V33.fixed_iff_no_gain_loss
#print axioms Madhyamaka.Ch24V33.gain_not_keep
#print axioms Madhyamaka.Ch24V33.loss_not_gain
#print axioms Madhyamaka.Ch24V33.keep_not_loss
#print axioms Madhyamaka.Ch24V33.absence_not_gain
#print axioms Madhyamaka.Ch24V33.gain_requires_different_state
#print axioms Madhyamaka.Ch24V33.loss_requires_different_state
#print axioms Madhyamaka.Ch24V33.four_cases
#print axioms Madhyamaka.Ch24V33.fixed_but_changes_state
#print axioms Madhyamaka.Ch24V33.fixed_but_action_exists
#print axioms Madhyamaka.Ch24V33.contrast_different_outcomes
#print axioms Madhyamaka.Ch24V33.contrast_distinct_actions
#print axioms Madhyamaka.Ch24V33.production_gain
#print axioms Madhyamaka.Ch24V33.maintenance_keep
#print axioms Madhyamaka.Ch24V33.maintenance_no_gain
#print axioms Madhyamaka.Ch24V33.production_not_maintenance
#print axioms Madhyamaka.Ch24V33.contrast_partition
#print axioms Madhyamaka.Ch24V33.contrast_refutes_global_fixed
#print axioms Madhyamaka.Ch24V33.maintenance_example
#print axioms Madhyamaka.Ch24V33.creation_example
#print axioms Madhyamaka.Ch24V33.gain_without_positive_contrast
#print axioms Madhyamaka.Ch24V33.same_action_nondeterministic_contrast
#print axioms Madhyamaka.Ch24V33.authorized_outcome
#print axioms Madhyamaka.Ch24V33.contrast_not_permission
#print axioms Madhyamaka.Ch24V33.missing_not_false
#print axioms Madhyamaka.Ch24V33.missing_not_true
#print axioms Madhyamaka.Ch24V33.negative_not_missing
#print axioms Madhyamaka.Ch24V33.positive_not_negative
#print axioms Madhyamaka.Ch24V33.missing_compatible_both
#print axioms Madhyamaka.Ch24V33.observed_false_excludes_true
#print axioms Madhyamaka.Ch24V33.same_endpoints_distinct_event
#print axioms Madhyamaka.Ch24V33.endpoints_no_attribution_decoder
#print axioms Madhyamaka.Ch24V33.same_event_changed_label
#print axioms Madhyamaka.Ch24V33.equal_label_not_equal_event
#print axioms Madhyamaka.Ch24V33.no_contrast_if_all_outcomes_same
#print axioms Madhyamaka.Ch24V33.robust_contrast
#print axioms Madhyamaka.Ch24V33.robust_distinct_actions
#print axioms Madhyamaka.Ch24V33.robust_requires_nonempty_actual
#print axioms Madhyamaka.Ch24V33.robust_requires_nonempty_baseline
#print axioms Madhyamaka.Ch24V33.deterministic_contrast_robust
#print axioms Madhyamaka.Ch24V33.possible_contrast_not_robust
#print axioms Madhyamaka.Ch24V33.actual_observations_equal
#print axioms Madhyamaka.Ch24V33.table_deterministic
#print axioms Madhyamaka.Ch24V33.spontaneous_deterministic
#print axioms Madhyamaka.Ch24V33.same_actual_different_counterfactual
#print axioms Madhyamaka.Ch24V33.actual_reading_same
#print axioms Madhyamaka.Ch24V33.counterfactual_different
#print axioms Madhyamaka.Ch24V33.no_actual_decoder
#print axioms Madhyamaka.Ch24V33.baseline_separates
#print axioms Madhyamaka.Ch24V33.sound_observed_gain
#print axioms Madhyamaka.Ch24V33.sound_observed_keep
#print axioms Madhyamaka.Ch24V33.all_missing_sound
#print axioms Madhyamaka.Ch24V33.no_true_reading_without_sound
#print axioms Madhyamaka.Ch24V33.missing_before_compatible_gain
#print axioms Madhyamaka.Ch24V33.missing_before_compatible_keep
#print axioms Madhyamaka.Ch24V33.executed_not_allowed
#print axioms Madhyamaka.Ch24V33.allowed_not_executed
#print axioms Madhyamaka.Ch24V33.receipt_requires_both
#print axioms Madhyamaka.Ch24V33.execution_with_same_endpoint
