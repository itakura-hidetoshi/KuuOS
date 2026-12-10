/-! Ch. 7.2: synthetic checks of local marks and linked histories. -/
namespace Madhyamaka.Ch07V02

inductive Phase where
  | birth | stay | cease
  deriving DecidableEq

structure Row where
  subject : Nat
  phase : Phase

structure Trace where
  first : Row
  second : Row
  third : Row
  link12 : Bool
  link23 : Bool

def Mark (r : Row) (p : Phase) : Prop := r.phase = p

def Covers (x : Trace) : Prop :=
  ∀ p : Phase, Mark x.first p ∨ Mark x.second p ∨ Mark x.third p

def Ordered (x : Trace) : Prop :=
  Mark x.first .birth ∧ Mark x.second .stay ∧ Mark x.third .cease

def SameSubject (x : Trace) : Prop :=
  x.first.subject = x.second.subject ∧ x.second.subject = x.third.subject

def Linked (x : Trace) : Prop := x.link12 = true ∧ x.link23 = true

def CertifiedLifecycle (x : Trace) : Prop := Ordered x ∧ SameSubject x ∧ Linked x

def good : Trace := ⟨⟨0, .birth⟩, ⟨0, .stay⟩, ⟨0, .cease⟩, true, true⟩
def mixed : Trace := ⟨⟨0, .birth⟩, ⟨1, .stay⟩, ⟨0, .cease⟩, true, true⟩
def reversed : Trace := ⟨⟨0, .cease⟩, ⟨0, .stay⟩, ⟨0, .birth⟩, true, true⟩
def unlinked : Trace := ⟨good.first, good.second, good.third, true, false⟩

theorem one_row_cannot_have_all_marks (r : Row) : ¬ ∀ p, Mark r p := by
  intro h
  have he : Phase.birth = Phase.stay := (h .birth).symm.trans (h .stay)
  cases he

theorem ordered_covers {x : Trace} (h : Ordered x) : Covers x := by
  intro p
  cases p
  · exact Or.inl h.1
  · exact Or.inr (Or.inl h.2.1)
  · exact Or.inr (Or.inr h.2.2)

theorem joined_history_without_a_joint_row :
    CertifiedLifecycle good ∧ Covers good ∧ ¬ ∃ r : Row, ∀ p, Mark r p := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩,
    ordered_covers ⟨rfl, rfl, rfl⟩, ?_⟩
  rintro ⟨r, h⟩
  exact one_row_cannot_have_all_marks r h

theorem pooling_subjects_is_not_enough : Covers mixed ∧ ¬ CertifiedLifecycle mixed := by
  refine ⟨ordered_covers ⟨rfl, rfl, rfl⟩, ?_⟩
  intro h
  have he : (0 : Nat) = 1 := h.2.1.1
  cases he

theorem same_subject_and_coverage_are_not_enough :
    SameSubject reversed ∧ Covers reversed ∧ ¬ CertifiedLifecycle reversed := by
  refine ⟨⟨rfl, rfl⟩, ?_, ?_⟩
  · intro p
    cases p
    · exact Or.inr (Or.inr rfl)
    · exact Or.inr (Or.inl rfl)
    · exact Or.inl rfl
  · intro h
    have he : Phase.cease = Phase.birth := h.1.1
    cases he

def rows (x : Trace) := (x.first, x.second, x.third)

theorem records_agree_but_certification_differs :
    rows good = rows unlinked ∧ CertifiedLifecycle good ∧ ¬ CertifiedLifecycle unlinked := by
  refine ⟨rfl, joined_history_without_a_joint_row.1, ?_⟩
  intro h
  have he : false = true := h.2.2.2
  cases he

-- No certificate, and a certificate of a failed link, are distinct data.
inductive LinkEvidence where
  | missing | verified | contradicted
  deriving DecidableEq

inductive Decision where
  | hold | admitted | obstructed
  deriving DecidableEq

def assessLink (a b : LinkEvidence) : Decision :=
  match a with
  | .contradicted => .obstructed
  | .missing =>
      match b with
      | .contradicted => .obstructed
      | .missing | .verified => .hold
  | .verified =>
      match b with
      | .contradicted => .obstructed
      | .missing => .hold
      | .verified => .admitted

theorem missing_does_not_become_obstruction :
    assessLink .verified .missing = .hold ∧
    assessLink .verified .contradicted = .obstructed := ⟨rfl, rfl⟩

theorem link_admission_requires_both_certificates (a b : LinkEvidence) :
    assessLink a b = .admitted ↔ a = .verified ∧ b = .verified := by
  cases a <;> cases b <;> decide

theorem incomplete_row_can_still_be_marked (r : Row) :
    (∃ p, Mark r p) ∧ (¬ ∀ p, Mark r p) :=
  ⟨⟨r.phase, rfl⟩, one_row_cannot_have_all_marks r⟩

-- Distinguish an observed ending from an allowed possible ending.
structure Continuation where
  observedStart : Row × Row
  ended : Bool

def continuation (ended : Bool) : Continuation := ⟨(good.first, good.second), ended⟩

def Allowed (w : Continuation) : Prop := w.observedStart = (good.first, good.second)

theorem common_prefix_does_not_identify_completion :
    (continuation true).observedStart = (continuation false).observedStart ∧
    (continuation true).ended ≠ (continuation false).ended := by
  refine ⟨rfl, ?_⟩
  decide

theorem allowed_ending_does_not_imply_necessary_ending :
    (∃ w, Allowed w ∧ w.ended = true) ∧
    ¬ (∀ w, Allowed w → w.ended = true) := by
  refine ⟨⟨continuation true, rfl, rfl⟩, ?_⟩
  intro h
  have he : false = true := h (continuation false) rfl
  cases he

-- All rows here concern one subject, but the branches are alternatives.
inductive Branch where
  | left | right

def SeenOn : Branch → Phase → Prop
  | .left, p => p = .birth ∨ p = .stay
  | .right, p => p = .cease

theorem pooling_alternative_branches_is_not_enough :
    (∀ p, ∃ b, SeenOn b p) ∧ ¬ (∃ b, ∀ p, SeenOn b p) := by
  constructor
  · intro p
    cases p
    · exact ⟨.left, Or.inl rfl⟩
    · exact ⟨.left, Or.inr rfl⟩
    · exact ⟨.right, rfl⟩
  · rintro ⟨b, h⟩
    cases b
    · have he : Phase.cease = Phase.birth ∨ Phase.cease = Phase.stay := h .cease
      rcases he with he | he <;> cases he
    · have he : Phase.birth = Phase.cease := h .birth
      cases he

#print axioms pooling_alternative_branches_is_not_enough
#print axioms common_prefix_does_not_identify_completion
#print axioms allowed_ending_does_not_imply_necessary_ending
#print axioms incomplete_row_can_still_be_marked
#print axioms missing_does_not_become_obstruction
#print axioms link_admission_requires_both_certificates
#print axioms one_row_cannot_have_all_marks
#print axioms ordered_covers
#print axioms joined_history_without_a_joint_row
#print axioms pooling_subjects_is_not_enough
#print axioms same_subject_and_coverage_are_not_enough
#print axioms records_agree_but_certification_differs

end Madhyamaka.Ch07V02
