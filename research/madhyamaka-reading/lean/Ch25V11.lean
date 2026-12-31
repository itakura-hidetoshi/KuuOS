import Lean
namespace Madhyamaka.Ch25V11
#eval Lean.versionString

def Opposed {W : Type} (P Q : W → Prop) : Prop := ∀ w, P w → Q w → False
def Separate {W : Type} (P Q : W → Prop) : Prop := (∃ w, P w) ∧ (∃ w, Q w)
def Joint {W : Type} (P Q : W → Prop) : Prop := ∃ w, P w ∧ Q w
def Covers {W : Type} (P Q : W → Prop) : Prop := ∀ w, P w ∨ Q w

theorem opposed_symm {W : Type} {P Q : W → Prop} (h : Opposed P Q) : Opposed Q P :=
  fun w q p => h w p q
theorem complement_opposed {W : Type} (P : W → Prop) : Opposed P (fun w => ¬ P w) :=
  fun _ p n => n p
theorem joint_separate {W : Type} {P Q : W → Prop} (h : Joint P Q) : Separate P Q := by
  obtain ⟨w,p,q⟩ := h
  exact ⟨⟨w,p⟩,⟨w,q⟩⟩
theorem opposed_no_joint {W : Type} {P Q : W → Prop} (h : Opposed P Q) : ¬ Joint P Q := by
  rintro ⟨w,p,q⟩
  exact h w p q
theorem no_joint_opposed {W : Type} {P Q : W → Prop} (h : ¬ Joint P Q) : Opposed P Q :=
  fun w p q => h ⟨w,p,q⟩
theorem opposed_iff_no_joint {W : Type} (P Q : W → Prop) : Opposed P Q ↔ ¬ Joint P Q :=
  ⟨opposed_no_joint,no_joint_opposed⟩
theorem complement_no_joint {W : Type} (P : W → Prop) : ¬ Joint P (fun w => ¬ P w) :=
  opposed_no_joint (complement_opposed P)
theorem separation_witness_distinct {W : Type} {P Q : W → Prop} (h : Opposed P Q)
    {u v : W} (p : P u) (q : Q v) : u ≠ v := by
  intro e
  subst v
  exact h u p q
theorem separate_complements : Separate (fun b : Bool => b = true) (fun b => b = false) :=
  ⟨⟨true,rfl⟩,⟨false,rfl⟩⟩
theorem complement_bool_no_joint : ¬ Joint (fun b : Bool => b = true) (fun b => b = false) := by
  rintro ⟨b,p,q⟩
  cases b <;> simp_all
theorem separate_not_sufficient : ¬ (∀ (P Q : Bool → Prop), Separate P Q → Joint P Q) :=
  fun h => complement_bool_no_joint (h _ _ separate_complements)
theorem joint_distinct_attributes : Joint (fun b : Bool × Bool => b.1 = true) (fun b => b.2 = false) :=
  ⟨(true,false),rfl,rfl⟩
theorem no_blanket_opposition : ¬ Opposed (fun b : Bool × Bool => b.1 = true) (fun b => b.2 = false) :=
  fun h => opposed_no_joint h joint_distinct_attributes
theorem opposed_not_cover : Opposed (fun _ : Bool => False) (fun _ => False) ∧
    ¬ Covers (fun _ : Bool => False) (fun _ => False) := by
  constructor
  · exact fun _ p _ => p
  · intro h
    exact (h false).elim id id
theorem cover_not_opposed : Covers (fun _ : Bool => True) (fun _ => True) ∧
    ¬ Opposed (fun _ : Bool => True) (fun _ => True) := by
  exact ⟨fun _ => Or.inl True.intro, fun h => h false True.intro True.intro⟩
theorem joint_under_identification {W : Type} {P Q R : W → Prop}
    (p : ∀ w, P w → R w) (q : ∀ w, Q w → ¬ R w) : ¬ Joint P Q :=
  fun ⟨w,hp,hq⟩ => q w hq (p w hp)

structure Trace where
  before : Bool
  middle : Bool
  after : Bool
  goal : Bool
  deriving DecidableEq

def Gain (a b : Bool) : Prop := a = false ∧ b = true
def Loss (a b : Bool) : Prop := a = true ∧ b = false
def Cycle (t : Trace) : Prop := Gain t.before t.middle ∧ Loss t.middle t.after
def Attained (t : Trace) : Prop := t.goal = true
theorem gain_loss_opposed (a b : Bool) : Gain a b → Loss a b → False := by
  intro g l
  rw [g.1] at l
  cases l.1
theorem gain_changes {a b : Bool} (h : Gain a b) : a ≠ b := by
  rw [h.1,h.2]
  decide
theorem loss_changes {a b : Bool} (h : Loss a b) : a ≠ b := by
  rw [h.1,h.2]
  decide
theorem cycle_endpoints {t : Trace} (h : Cycle t) : t.before = t.after :=
  h.1.1.trans h.2.2.symm
theorem cycle_nonconstant {t : Trace} (h : Cycle t) : t.before ≠ t.middle := gain_changes h.1
theorem cycle_not_single_loss {t : Trace} (h : Cycle t) : ¬ Loss t.before t.after := by
  intro hl
  have e : false = true := h.1.1.symm.trans hl.1
  cases e
theorem cycle_not_single_gain {t : Trace} (h : Cycle t) : ¬ Gain t.before t.after := by
  intro hg
  have e : false = true := h.2.2.symm.trans hg.2
  cases e
theorem cycle_without_goal : Cycle ⟨false,true,false,false⟩ ∧ ¬ Attained ⟨false,true,false,false⟩ := by simp [Cycle, Gain, Loss, Attained]
theorem cycle_with_goal : Cycle ⟨false,true,false,true⟩ ∧ Attained ⟨false,true,false,true⟩ := by simp [Cycle, Gain, Loss, Attained]
theorem goal_without_cycle : Attained ⟨true,true,true,true⟩ ∧ ¬ Cycle ⟨true,true,true,true⟩ := by simp [Cycle, Gain, Loss, Attained]
theorem same_trace_goal_diverges :
    ∃ u v : Trace, u.before = v.before ∧ u.middle = v.middle ∧ u.after = v.after ∧
      Cycle u ∧ Cycle v ∧ Attained u ∧ ¬ Attained v :=
  ⟨⟨false,true,false,true⟩,⟨false,true,false,false⟩,rfl,rfl,rfl,
    cycle_with_goal.1,cycle_without_goal.1,cycle_with_goal.2,cycle_without_goal.2⟩
theorem no_trace_classifier : ¬ ∃ f : Bool → Bool → Bool → Bool,
    ∀ t : Trace, (f t.before t.middle t.after = true ↔ Attained t) := by
  rintro ⟨f,h⟩
  have p := (h ⟨false,true,false,true⟩).2 rfl
  exact cycle_without_goal.2 ((h ⟨false,true,false,false⟩).1 p)

structure Report where
  index : Bool
  value : Bool
  deriving DecidableEq

def Sound (state : Bool → Bool) (r : Report) : Prop := state r.index = r.value
def Clash (r s : Report) : Prop := r.index = s.index ∧ r.value ≠ s.value
theorem clashes_symm {r s : Report} (h : Clash r s) : Clash s r := ⟨h.1.symm,Ne.symm h.2⟩
theorem same_index_reports_agree {state : Bool → Bool} {r s : Report}
    (hr : Sound state r) (hs : Sound state s) (e : r.index = s.index) : r.value = s.value :=
  hr.symm.trans ((congrArg state e).trans hs)
theorem sound_no_clash {state : Bool → Bool} {r s : Report}
    (hr : Sound state r) (hs : Sound state s) : ¬ Clash r s :=
  fun h => h.2 (same_index_reports_agree hr hs h.1)
theorem clash_not_both_sound {state : Bool → Bool} {r s : Report} (h : Clash r s) :
    ¬ (Sound state r ∧ Sound state s) :=
  fun p => sound_no_clash p.1 p.2 h
theorem clash_not_identify_error :
    ∃ (f g : Bool → Bool) (r s : Report),
      Clash r s ∧ Sound f r ∧ ¬ Sound f s ∧ ¬ Sound g r ∧ Sound g s := by
  refine ⟨fun _ => true, fun _ => false, ⟨false,true⟩, ⟨false,false⟩, ?_⟩
  simp [Clash, Sound]
theorem diff_scope_both_sound :
    ∃ state : Bool → Bool, ∃ r s : Report,
      r.value ≠ s.value ∧ Sound state r ∧ Sound state s ∧ ¬ Clash r s := by
  refine ⟨id,⟨true,true⟩,⟨false,false⟩,?_⟩
  simp [Clash, Sound]
theorem identical_reports_same_soundness (state : Bool → Bool) (r s : Report)
    (h : r = s) : Sound state r ↔ Sound state s := by rw [h]
theorem agreement_can_be_wrong :
    ∃ (state : Bool → Bool) (r s : Report), r = s ∧ ¬ Sound state r ∧ ¬ Sound state s := by
  refine ⟨fun _ => false,⟨true,true⟩,⟨true,true⟩,?_⟩
  simp [Sound]
theorem no_soundness_from_clash_label : ¬ ∃ f : Report → Report → Bool,
    ∀ (state : Bool → Bool) (r s : Report), (f r s = true ↔ Sound state r) := by
  rintro ⟨f,h⟩
  have p := (h (fun _ => true) ⟨false,true⟩ ⟨false,false⟩).2 rfl
  have q := (h (fun _ => false) ⟨false,true⟩ ⟨false,false⟩).1 p
  cases q

def Compatible (r : Option Bool) (b : Bool) : Prop := r = none ∨ r = some b
def Common (r s : Option Bool) : Prop := ∃ b, Compatible r b ∧ Compatible s b
theorem compatible_none (b : Bool) : Compatible none b := Or.inl rfl
theorem compatible_exact (b : Bool) : Compatible (some b) b := Or.inr rfl
theorem common_symm {r s : Option Bool} (h : Common r s) : Common s r := by
  obtain ⟨b,hr,hs⟩ := h
  exact ⟨b,hs,hr⟩
theorem compatible_some_iff (a b : Bool) : Compatible (some a) b ↔ a = b := by
  constructor
  · intro h
    rcases h with h | h
    · cases h
    · exact Option.some.inj h
  · intro h
    subst b
    exact compatible_exact a
theorem common_some_some (a b : Bool) : Common (some a) (some b) ↔ a = b := by
  constructor
  · rintro ⟨c,ha,hb⟩
    exact ((compatible_some_iff a c).1 ha).trans ((compatible_some_iff b c).1 hb).symm
  · intro h
    subst b
    exact ⟨a,compatible_exact a,compatible_exact a⟩
theorem common_none_left (s : Option Bool) : Common none s := by
  cases s with
  | none => exact ⟨false,compatible_none _,compatible_none _⟩
  | some b => exact ⟨b,compatible_none _,compatible_exact _⟩
theorem common_none_right (r : Option Bool) : Common r none := common_symm (common_none_left r)
theorem incompatible_opposite : ¬ Common (some true) (some false) := by
  intro h
  have e := (common_some_some true false).1 h
  cases e
theorem missing_not_conflict : Common none (some false) ∧ Common none (some true) :=
  ⟨common_none_left _,common_none_left _⟩
theorem common_not_unique : Compatible none false ∧ Compatible none true := ⟨compatible_none _,compatible_none _⟩
theorem exact_common_unique {a b : Bool} (h : Compatible (some a) b) : b = a :=
  ((compatible_some_iff a b).1 h).symm
theorem compatible_joint_sound {r s : Option Bool} {b : Bool}
    (hr : Compatible r b) (hs : Compatible s b) : Common r s := ⟨b,hr,hs⟩
theorem compatible_individually_not_joint :
    (∃ b, Compatible (some true) b) ∧ (∃ b, Compatible (some false) b) ∧
    ¬ Common (some true) (some false) :=
  ⟨⟨true,compatible_exact _⟩,⟨false,compatible_exact _⟩,incompatible_opposite⟩

end Madhyamaka.Ch25V11
#print axioms Madhyamaka.Ch25V11.opposed_symm
#print axioms Madhyamaka.Ch25V11.complement_opposed
#print axioms Madhyamaka.Ch25V11.joint_separate
#print axioms Madhyamaka.Ch25V11.opposed_no_joint
#print axioms Madhyamaka.Ch25V11.no_joint_opposed
#print axioms Madhyamaka.Ch25V11.opposed_iff_no_joint
#print axioms Madhyamaka.Ch25V11.complement_no_joint
#print axioms Madhyamaka.Ch25V11.separation_witness_distinct
#print axioms Madhyamaka.Ch25V11.separate_complements
#print axioms Madhyamaka.Ch25V11.complement_bool_no_joint
#print axioms Madhyamaka.Ch25V11.separate_not_sufficient
#print axioms Madhyamaka.Ch25V11.joint_distinct_attributes
#print axioms Madhyamaka.Ch25V11.no_blanket_opposition
#print axioms Madhyamaka.Ch25V11.opposed_not_cover
#print axioms Madhyamaka.Ch25V11.cover_not_opposed
#print axioms Madhyamaka.Ch25V11.joint_under_identification
#print axioms Madhyamaka.Ch25V11.gain_loss_opposed
#print axioms Madhyamaka.Ch25V11.gain_changes
#print axioms Madhyamaka.Ch25V11.loss_changes
#print axioms Madhyamaka.Ch25V11.cycle_endpoints
#print axioms Madhyamaka.Ch25V11.cycle_nonconstant
#print axioms Madhyamaka.Ch25V11.cycle_not_single_loss
#print axioms Madhyamaka.Ch25V11.cycle_not_single_gain
#print axioms Madhyamaka.Ch25V11.cycle_without_goal
#print axioms Madhyamaka.Ch25V11.cycle_with_goal
#print axioms Madhyamaka.Ch25V11.goal_without_cycle
#print axioms Madhyamaka.Ch25V11.same_trace_goal_diverges
#print axioms Madhyamaka.Ch25V11.no_trace_classifier
#print axioms Madhyamaka.Ch25V11.clashes_symm
#print axioms Madhyamaka.Ch25V11.same_index_reports_agree
#print axioms Madhyamaka.Ch25V11.sound_no_clash
#print axioms Madhyamaka.Ch25V11.clash_not_both_sound
#print axioms Madhyamaka.Ch25V11.clash_not_identify_error
#print axioms Madhyamaka.Ch25V11.diff_scope_both_sound
#print axioms Madhyamaka.Ch25V11.identical_reports_same_soundness
#print axioms Madhyamaka.Ch25V11.agreement_can_be_wrong
#print axioms Madhyamaka.Ch25V11.no_soundness_from_clash_label
#print axioms Madhyamaka.Ch25V11.compatible_none
#print axioms Madhyamaka.Ch25V11.compatible_exact
#print axioms Madhyamaka.Ch25V11.common_symm
#print axioms Madhyamaka.Ch25V11.compatible_some_iff
#print axioms Madhyamaka.Ch25V11.common_some_some
#print axioms Madhyamaka.Ch25V11.common_none_left
#print axioms Madhyamaka.Ch25V11.common_none_right
#print axioms Madhyamaka.Ch25V11.incompatible_opposite
#print axioms Madhyamaka.Ch25V11.missing_not_conflict
#print axioms Madhyamaka.Ch25V11.common_not_unique
#print axioms Madhyamaka.Ch25V11.exact_common_unique
#print axioms Madhyamaka.Ch25V11.compatible_joint_sound
#print axioms Madhyamaka.Ch25V11.compatible_individually_not_joint
