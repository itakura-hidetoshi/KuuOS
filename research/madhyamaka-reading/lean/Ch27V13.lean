import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V13

inductive Status where
  | positive | negative | conflict | missing
  deriving DecidableEq, Repr

structure Evidence where
  pos : Bool
  neg : Bool
  deriving DecidableEq, Repr

def classify (e : Evidence) : Status :=
  match e.pos,e.neg with
  | true,false => .positive
  | false,true => .negative
  | true,true => .conflict
  | false,false => .missing

def merge (e f : Evidence) : Evidence := ⟨e.pos || f.pos, e.neg || f.neg⟩
def flip (e : Evidence) : Evidence := ⟨e.neg,e.pos⟩
def leInfo (e f : Evidence) : Prop :=
  (e.pos = true → f.pos = true) ∧ (e.neg = true → f.neg = true)

def Sound (P : Prop) (e : Evidence) : Prop :=
  (e.pos = true → P) ∧ (e.neg = true → ¬ P)
def Complete (P : Prop) (e : Evidence) : Prop :=
  (P → e.pos = true) ∧ (¬ P → e.neg = true)

theorem positive_iff (e : Evidence) :
    classify e = .positive ↔ e.pos = true ∧ e.neg = false := by
  rcases e with ⟨p,n⟩
  cases p <;> cases n <;> decide

theorem negative_iff (e : Evidence) :
    classify e = .negative ↔ e.pos = false ∧ e.neg = true := by
  rcases e with ⟨p,n⟩
  cases p <;> cases n <;> decide

theorem conflict_iff (e : Evidence) :
    classify e = .conflict ↔ e.pos = true ∧ e.neg = true := by
  rcases e with ⟨p,n⟩
  cases p <;> cases n <;> decide

theorem missing_iff (e : Evidence) :
    classify e = .missing ↔ e.pos = false ∧ e.neg = false := by
  rcases e with ⟨p,n⟩
  cases p <;> cases n <;> decide

theorem status_exhaustive (e : Evidence) :
    classify e = .positive ∨ classify e = .negative ∨
    classify e = .conflict ∨ classify e = .missing := by
  cases classify e <;> simp

theorem positive_sound (P : Prop) (e : Evidence) (hs : Sound P e)
    (h : classify e = .positive) : P :=
  hs.1 ((positive_iff e).mp h).1

theorem negative_sound (P : Prop) (e : Evidence) (hs : Sound P e)
    (h : classify e = .negative) : ¬ P :=
  hs.2 ((negative_iff e).mp h).2

theorem sound_no_conflict (P : Prop) (e : Evidence) (s : Sound P e) :
    classify e ≠ .conflict := by
  intro h
  have t := (conflict_iff e).mp h
  exact s.2 t.2 (s.1 t.1)

theorem complete_no_missing (P : Prop) (e : Evidence) (c : Complete P e) :
    classify e ≠ .missing := by
  intro h
  have t := (missing_iff e).mp h
  have np : ¬ P := by
    intro hp
    have epos := c.1 hp
    rw [t.1] at epos
    cases epos
  have en := c.2 np
  rw [t.2] at en
  cases en

theorem sound_complete_classical (P : Prop) (e : Evidence)
    (s : Sound P e) (c : Complete P e) :
    (P ↔ classify e = .positive) ∧ (¬ P ↔ classify e = .negative) := by
  refine ⟨⟨?_,positive_sound P e s⟩,⟨?_,negative_sound P e s⟩⟩
  · intro h
    apply (positive_iff e).mpr
    refine ⟨c.1 h, ?_⟩
    cases hn : e.neg
    · rfl
    · exact (s.2 hn h).elim
  · intro h
    apply (negative_iff e).mpr
    refine ⟨?_, c.2 h⟩
    cases hp : e.pos
    · rfl
    · exact (h (s.1 hp)).elim

theorem no_pos_under_complete (P : Prop) (e : Evidence) (c : Complete P e)
    (h : e.pos = false) : ¬ P := by
  intro p
  have k := c.1 p
  rw [h] at k
  cases k

theorem missing_sound_true : Sound True ⟨false,false⟩ := by
  constructor
  · intro _
    exact True.intro
  · intro h
    cases h

theorem missing_sound_false : Sound False ⟨false,false⟩ := by
  constructor
  · intro h
    cases h
  · intro _
    exact fun h => h

theorem missing_does_not_fix_truth :
    Sound True ⟨false,false⟩ ∧ Sound False ⟨false,false⟩ ∧
      classify ⟨false,false⟩ = .missing :=
  ⟨missing_sound_true,missing_sound_false,rfl⟩

theorem merge_comm (e f : Evidence) : merge e f = merge f e := by
  rcases e with ⟨p,n⟩
  rcases f with ⟨q,m⟩
  cases p <;> cases n <;> cases q <;> cases m <;> rfl

theorem merge_assoc (e f g : Evidence) : merge (merge e f) g = merge e (merge f g) := by
  rcases e with ⟨p,n⟩
  rcases f with ⟨q,m⟩
  rcases g with ⟨r,s⟩
  cases p <;> cases n <;> cases q <;> cases m <;> cases r <;> cases s <;> rfl

theorem merge_idem (e : Evidence) : merge e e = e := by
  rcases e with ⟨p,n⟩
  cases p <;> cases n <;> rfl

theorem merge_left_info (e f : Evidence) : leInfo e (merge e f) := by
  constructor <;> intro h <;> simp [merge,h]

theorem merge_right_info (e f : Evidence) : leInfo f (merge e f) := by
  rw [merge_comm]
  exact merge_left_info f e

theorem info_trans (e f g : Evidence) (h : leInfo e f) (k : leInfo f g) :
    leInfo e g := ⟨fun p => k.1 (h.1 p),fun n => k.2 (h.2 n)⟩

theorem merge_sound (P : Prop) (e f : Evidence) (a : Sound P e) (b : Sound P f) :
    Sound P (merge e f) := by
  constructor
  · intro h
    have d : e.pos = true ∨ f.pos = true := by
      simpa [merge] using h
    exact d.elim a.1 b.1
  · intro h
    have d : e.neg = true ∨ f.neg = true := by
      simpa [merge] using h
    exact d.elim a.2 b.2

theorem complete_higher_info (P : Prop) (e f : Evidence) (h : Complete P e)
    (k : leInfo e f) : Complete P f :=
  ⟨fun p => k.1 (h.1 p),fun n => k.2 (h.2 n)⟩

theorem conflict_persists (e f : Evidence) (k : leInfo e f)
    (h : classify e = .conflict) : classify f = .conflict := by
  apply (conflict_iff f).mpr
  have h' := (conflict_iff e).mp h
  exact ⟨k.1 h'.1,k.2 h'.2⟩

theorem merge_missing_left (e : Evidence) : merge ⟨false,false⟩ e = e := rfl

theorem merge_positive_negative :
    classify (merge ⟨true,false⟩ ⟨false,true⟩) = .conflict := rfl

theorem empty_to_positive :
    classify (merge ⟨false,false⟩ ⟨true,false⟩) = .positive := rfl

theorem empty_to_conflict :
    classify (merge ⟨false,false⟩ ⟨true,true⟩) = .conflict := rfl

theorem flip_involution (e : Evidence) : flip (flip e) = e := by
  cases e
  rfl

theorem flip_positive_negative (e : Evidence) (h : classify e = .positive) :
    classify (flip e) = .negative := by
  have k := (positive_iff e).mp h
  exact (negative_iff (flip e)).mpr ⟨k.2,k.1⟩

theorem flip_conflict (e : Evidence) (h : classify e = .conflict) :
    classify (flip e) = .conflict := by
  have k := (conflict_iff e).mp h
  exact (conflict_iff (flip e)).mpr ⟨k.2,k.1⟩

theorem flip_missing (e : Evidence) (h : classify e = .missing) :
    classify (flip e) = .missing := by
  have k := (missing_iff e).mp h
  exact (missing_iff (flip e)).mpr ⟨k.2,k.1⟩

-- These four views are independently supplied claims, not Boolean truth statuses.
inductive View where
  | first | second | both | neither
  deriving DecidableEq

def Warrant (frame : Prop) (support : View → Prop) (v : View) : Prop :=
  frame ∧ support v

theorem invalid_frame_no_view (frame : Prop) (support : View → Prop)
    (bad : ¬ frame) (v : View) : ¬ Warrant frame support v :=
  fun h => bad h.1

theorem no_positive_negative_support_not_both (support : View → Prop)
    (h : ¬ support .first) (_k : ¬ support .second) :
    ¬ (support .first ∧ support .second) := fun b => h b.1
-- A condition for the compound view is an additional premise, not a truth of syntax.
theorem both_warrant_requires_components (frame : Prop) (support : View → Prop)
    (rule : support .both → support .first ∧ support .second)
    (h : ¬ Warrant frame support .first) :
    ¬ Warrant frame support .both :=
  fun w => h ⟨w.1,(rule w.2).1⟩

theorem neither_warrant_requires_frame (frame : Prop) (support : View → Prop)
    (h : Warrant frame support .neither) : frame := h.1

def noSupport (_ : View) : Prop := False

theorem no_warrants_even_with_frame : ∀ v, ¬ Warrant True noSupport v :=
  fun _ h => h.2

theorem rejected_all_with_excluded_middle (P : Prop) (support : View → Prop)
    (bad : ¬ False) : (P ∨ ¬ P) ∧ ∀ v, ¬ Warrant False support v := by
  exact ⟨Classical.em P,invalid_frame_no_view False support bad⟩

theorem rejected_first_not_negative_truth :
    ¬ Warrant True noSupport .first ∧ True :=
  ⟨no_warrants_even_with_frame .first,True.intro⟩

def onlyNeither (v : View) : Prop := v = .neither

theorem lack_components_neither_independent :
    (¬ Warrant True noSupport .first ∧ ¬ Warrant True noSupport .second ∧
       ¬ Warrant True noSupport .neither) ∧
    (¬ Warrant True onlyNeither .first ∧ ¬ Warrant True onlyNeither .second ∧
       Warrant True onlyNeither .neither) := by
  refine ⟨⟨no_warrants_even_with_frame .first,no_warrants_even_with_frame .second,
    no_warrants_even_with_frame .neither⟩,?_⟩
  refine ⟨?_,?_,⟨True.intro,rfl⟩⟩
  · intro h
    cases h.2
  · intro h
    cases h.2

universe u
variable {C : Type u}

def Joint (a b : C → Prop) : Prop := ∃ c, a c ∧ b c

def Separate (a b : C → Prop) : Prop := (∃ c, a c) ∧ (∃ c, b c)

theorem joint_separate (a b : C → Prop) (h : Joint a b) : Separate a b := by
  rcases h with ⟨c,ha,hb⟩
  exact ⟨⟨c,ha⟩,⟨c,hb⟩⟩

theorem separate_joint_of_common (a b : C → Prop)
    (h : Separate a b) (compat : ∀ c d, a c → b d → ∃ e, a e ∧ b e) : Joint a b := by
  rcases h with ⟨⟨c,hc⟩,⟨d,hd⟩⟩
  exact compat c d hc hd

theorem separate_not_joint : Separate (fun c : Bool => c = true) (fun c => c = false) ∧
    ¬ Joint (fun c : Bool => c = true) (fun c => c = false) := by
  refine ⟨⟨⟨true,rfl⟩,⟨false,rfl⟩⟩,?_⟩
  rintro ⟨c,h,k⟩
  cases c <;> contradiction

theorem scoped_conflict_impossible (P : C → Prop) (a b : C → Prop)
    (pa : ∀ c, a c → P c) (pb : ∀ c, b c → ¬ P c) :
    ¬ Joint a b := by
  rintro ⟨c,ha,hb⟩
  exact pb c hb (pa c ha)

theorem different_scopes_sound :
    (∀ c : Bool, Sound (c = true) (⟨c,!c⟩ : Evidence)) ∧
      classify (merge ⟨true,false⟩ ⟨false,true⟩) = .conflict := by
  refine ⟨?_,rfl⟩
  intro c
  cases c <;> simp [Sound]

theorem logical_noncontradiction (P : Prop) : ¬ (P ∧ ¬ P) :=
  fun h => h.2 h.1

theorem logical_excluded_middle (P : Prop) : P ∨ ¬ P := Classical.em P

theorem both_and_neither_not_equiv :
    ¬ (True ∧ False) ∧ ¬ (¬ True ∧ ¬ False) :=
  ⟨fun h => h.2,fun h => h.1 True.intro⟩

theorem neither_dependency_requires_proof :
    Warrant True onlyNeither .neither ∧ ¬ Warrant True onlyNeither .both :=
  ⟨⟨True.intro,rfl⟩,fun h => View.noConfusion h.2⟩

theorem all_views_blocked_under_dependencies (frame : Prop) (sup : View → Prop)
    (h₁ : ¬ Warrant frame sup .first) (h₂ : ¬ Warrant frame sup .second)
    (hb : sup .both → sup .first ∧ sup .second)
    (hn : sup .neither → sup .both) :
    ∀ v, ¬ Warrant frame sup v := by
  intro v
  cases v
  · exact h₁
  · exact h₂
  · exact both_warrant_requires_components frame sup hb h₁
  · intro h
    exact (both_warrant_requires_components frame sup hb h₁) ⟨h.1,hn h.2⟩

-- Only a proved obstruction licenses the inference below.
def Assessment (claim : Prop) (support obstacle : Prop) : Prop :=
  (support → claim) ∧ (obstacle → ¬ claim)

theorem obstacle_refutes (claim support obstacle : Prop)
    (a : Assessment claim support obstacle) (o : obstacle) : ¬ claim := a.2 o

theorem no_support_not_obstacle :
    Assessment True False False ∧ ¬ False := by
  exact ⟨⟨fun h => h.elim,fun h => h.elim⟩,fun h => h⟩

theorem both_unsupported_and_blocked :
    Assessment False False True ∧ ¬ False ∧ True :=
  ⟨⟨fun h => h,fun _ h => h⟩,fun h => h,True.intro⟩

theorem proved_obstacle_precludes_sound_support (c s o : Prop)
    (a : Assessment c s o) (h : o) : ¬ s :=
  fun e => a.2 h (a.1 e)

theorem no_obstacle_not_support :
    Assessment False False False ∧ ¬ False := by
  exact ⟨⟨fun h => h,fun h => h.elim⟩,fun h => h⟩

end Madhyamaka.Ch27V13

#print axioms Madhyamaka.Ch27V13.positive_iff
#print axioms Madhyamaka.Ch27V13.negative_iff
#print axioms Madhyamaka.Ch27V13.conflict_iff
#print axioms Madhyamaka.Ch27V13.missing_iff
#print axioms Madhyamaka.Ch27V13.status_exhaustive
#print axioms Madhyamaka.Ch27V13.positive_sound
#print axioms Madhyamaka.Ch27V13.negative_sound
#print axioms Madhyamaka.Ch27V13.sound_no_conflict
#print axioms Madhyamaka.Ch27V13.complete_no_missing
#print axioms Madhyamaka.Ch27V13.sound_complete_classical
#print axioms Madhyamaka.Ch27V13.no_pos_under_complete
#print axioms Madhyamaka.Ch27V13.missing_sound_true
#print axioms Madhyamaka.Ch27V13.missing_sound_false
#print axioms Madhyamaka.Ch27V13.missing_does_not_fix_truth
#print axioms Madhyamaka.Ch27V13.merge_comm
#print axioms Madhyamaka.Ch27V13.merge_assoc
#print axioms Madhyamaka.Ch27V13.merge_idem
#print axioms Madhyamaka.Ch27V13.merge_left_info
#print axioms Madhyamaka.Ch27V13.merge_right_info
#print axioms Madhyamaka.Ch27V13.info_trans
#print axioms Madhyamaka.Ch27V13.merge_sound
#print axioms Madhyamaka.Ch27V13.complete_higher_info
#print axioms Madhyamaka.Ch27V13.conflict_persists
#print axioms Madhyamaka.Ch27V13.merge_missing_left
#print axioms Madhyamaka.Ch27V13.merge_positive_negative
#print axioms Madhyamaka.Ch27V13.empty_to_positive
#print axioms Madhyamaka.Ch27V13.empty_to_conflict
#print axioms Madhyamaka.Ch27V13.flip_involution
#print axioms Madhyamaka.Ch27V13.flip_positive_negative
#print axioms Madhyamaka.Ch27V13.flip_conflict
#print axioms Madhyamaka.Ch27V13.flip_missing
#print axioms Madhyamaka.Ch27V13.invalid_frame_no_view
#print axioms Madhyamaka.Ch27V13.no_positive_negative_support_not_both
#print axioms Madhyamaka.Ch27V13.both_warrant_requires_components
#print axioms Madhyamaka.Ch27V13.neither_warrant_requires_frame
#print axioms Madhyamaka.Ch27V13.no_warrants_even_with_frame
#print axioms Madhyamaka.Ch27V13.rejected_all_with_excluded_middle
#print axioms Madhyamaka.Ch27V13.rejected_first_not_negative_truth
#print axioms Madhyamaka.Ch27V13.lack_components_neither_independent
#print axioms Madhyamaka.Ch27V13.joint_separate
#print axioms Madhyamaka.Ch27V13.separate_joint_of_common
#print axioms Madhyamaka.Ch27V13.separate_not_joint
#print axioms Madhyamaka.Ch27V13.scoped_conflict_impossible
#print axioms Madhyamaka.Ch27V13.different_scopes_sound
#print axioms Madhyamaka.Ch27V13.logical_noncontradiction
#print axioms Madhyamaka.Ch27V13.logical_excluded_middle
#print axioms Madhyamaka.Ch27V13.both_and_neither_not_equiv
#print axioms Madhyamaka.Ch27V13.neither_dependency_requires_proof
#print axioms Madhyamaka.Ch27V13.all_views_blocked_under_dependencies
#print axioms Madhyamaka.Ch27V13.obstacle_refutes
#print axioms Madhyamaka.Ch27V13.no_support_not_obstacle
#print axioms Madhyamaka.Ch27V13.both_unsupported_and_blocked
#print axioms Madhyamaka.Ch27V13.proved_obstacle_precludes_sound_support
#print axioms Madhyamaka.Ch27V13.no_obstacle_not_support
