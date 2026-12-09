import Lean

namespace Madhyamaka.Ch03V01

inductive Channel where
  | eye | ear | nose | tongue | body | mind

inductive TargetKind where
  | form | sound | odor | taste | tangible | thoughtObject

def nominal : Channel → TargetKind
  | .eye => .form
  | .ear => .sound
  | .nose => .odor
  | .tongue => .taste
  | .body => .tangible
  | .mind => .thoughtObject

structure Episode where
  channelAvailable : Channel → Prop
  targetPresent : TargetKind → Prop
  direct : Channel → TargetKind → Prop

def Regulated (e : Episode) : Prop :=
  ∀ c k, e.direct c k → e.channelAvailable c ∧ e.targetPresent k ∧ nominal c = k

def idle : Episode := ⟨fun _ => True, fun _ => True, fun _ _ => False⟩
def seeing : Episode := ⟨fun _ => True, fun _ => True, fun c k => c = .eye ∧ k = .form⟩

theorem same_availability_different_direct :
    Regulated idle ∧ Regulated seeing ∧
      idle.channelAvailable = seeing.channelAvailable ∧
      idle.targetPresent = seeing.targetPresent ∧
      nominal .eye = .form ∧ seeing.direct .eye .form ∧ (¬ idle.direct .eye .form) := by
  refine ⟨fun _ _ h => False.elim h, ?_, rfl, rfl, rfl, ⟨rfl, rfl⟩, id⟩
  intro c k h
  rcases h with ⟨rfl, rfl⟩
  exact ⟨True.intro, True.intro, rfl⟩

theorem no_direct_ear_form {e : Episode} (h : Regulated e) : ¬ e.direct .ear .form := by
  intro he
  have hh : TargetKind.sound = TargetKind.form := (h .ear .form he).2.2
  cases hh

def Infers (e : Episode) (bridge : TargetKind → TargetKind → Prop) (k : TargetKind) : Prop :=
  ∃ c j, e.direct c j ∧ bridge j k

def hearing : Episode := ⟨fun _ => True, fun _ => True, fun c k => c = .ear ∧ k = .sound⟩

theorem mediated_report_not_direct :
    Infers hearing (fun j k => j = .sound ∧ k = .form) .form ∧
      (¬ hearing.direct .ear .form) ∧ (¬ hearing.direct .eye .form) := by
  refine ⟨⟨.ear, .sound, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩, ?_, ?_⟩
  · intro h; have h' : TargetKind.form = TargetKind.sound := h.2; cases h'
  · intro h; have h' : Channel.eye = Channel.ear := h.1; cases h'

inductive Verdict where
  | noData | observed | checkedAbsent

def report (event : Prop) : Verdict → Prop
  | .noData => True
  | .observed => event
  | .checkedAbsent => ¬ event

theorem missing_record_compatible_with_both :
    report (seeing.direct .eye .form) .noData ∧ seeing.direct .eye .form ∧
      report (idle.direct .eye .form) .noData ∧ (¬ idle.direct .eye .form) :=
  ⟨True.intro, ⟨rfl, rfl⟩, True.intro, id⟩

-- A scope extracted from the same sample checks only membership in that sample.
def SampleScope (sample : Episode) (c : Channel) (k : TargetKind) : Prop :=
  sample.direct c k

theorem sample_scope_accepts_its_own_sample (sample : Episode) (c : Channel)
    (k : TargetKind) (h : sample.direct c k) : SampleScope sample c k := h

theorem empty_sample_does_not_forbid_later_seeing :
    (¬ SampleScope idle .eye .form) ∧ nominal .eye = .form ∧ seeing.direct .eye .form :=
  ⟨id, rfl, ⟨rfl, rfl⟩⟩

-- The same individual object can offer several channel-relative aspects.
inductive Object where
  | bell

def Aspect : Object → TargetKind → Prop
  | .bell, k => k = .form ∨ k = .sound

theorem one_object_has_two_compatible_aspects :
    Aspect .bell (nominal .eye) ∧ Aspect .bell (nominal .ear) :=
  ⟨Or.inl rfl, Or.inr rfl⟩

def combined : Episode := ⟨fun _ => True, fun _ => True,
  fun c k => hearing.direct c k ∨ seeing.direct c k⟩

theorem inference_and_direct_can_coexist :
    Infers combined (fun j k => j = .sound ∧ k = .form) .form ∧
      combined.direct .eye .form :=
  ⟨⟨.ear, .sound, Or.inl ⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩, Or.inr ⟨rfl, rfl⟩⟩

end Madhyamaka.Ch03V01

#print axioms Madhyamaka.Ch03V01.same_availability_different_direct
#print axioms Madhyamaka.Ch03V01.no_direct_ear_form
#print axioms Madhyamaka.Ch03V01.mediated_report_not_direct
#print axioms Madhyamaka.Ch03V01.missing_record_compatible_with_both
#print axioms Madhyamaka.Ch03V01.sample_scope_accepts_its_own_sample
#print axioms Madhyamaka.Ch03V01.empty_sample_does_not_forbid_later_seeing
#print axioms Madhyamaka.Ch03V01.one_object_has_two_compatible_aspects
#print axioms Madhyamaka.Ch03V01.inference_and_direct_can_coexist
