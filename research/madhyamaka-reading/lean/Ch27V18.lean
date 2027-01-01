import Lean
namespace Madhyamaka.Ch27V18
#eval Lean.versionString

def Neither (p q : Prop) := ¬ p ∧ ¬ q
def Both (p q : Prop) := p ∧ q
theorem neither_complements_impossible (p : Prop) : ¬ Neither p (¬ p) :=
  fun h => h.2 h.1
theorem both_complements_impossible (p : Prop) : ¬ Both p (¬ p) :=
  fun h => h.2 h.1
theorem independent_neither : Neither False False :=
  ⟨fun h => h,fun h => h⟩
theorem independent_both : Both True True :=
  ⟨True.intro,True.intro⟩
theorem neither_not_either (p q : Prop) : Neither p q → ¬ (p ∨ q) := by
  intro h k
  cases k with
  | inl hp => exact h.1 hp
  | inr hq => exact h.2 hq
theorem not_either_neither (p q : Prop) : ¬ (p ∨ q) → Neither p q :=
  fun h => ⟨fun hp => h (Or.inl hp),fun hq => h (Or.inr hq)⟩

def Judged (frame : Prop) (p : Prop) := frame ∧ p
def Denied (frame : Prop) (p : Prop) := frame ∧ ¬ p
def RejectView (frame : Prop) (p : Prop) := ¬ Judged frame p
def EstablishedPair (f g : Prop) := f ∧ g
def NeitherJudged (f g p q : Prop) := EstablishedPair f g ∧ Neither p q

theorem judged_requires_frame (f p : Prop) (h : Judged f p) : f := h.1
theorem denied_requires_frame (f p : Prop) (h : Denied f p) : f := h.1
theorem judged_denied_conflict (f p : Prop) (h : Judged f p) (k : Denied f p) : False := k.2 h.2
theorem denied_rejects (f p : Prop) (h : Denied f p) : RejectView f p := fun k => h.2 k.2
theorem reject_denied_if_frame (f p : Prop) (hf : f) (h : RejectView f p) : Denied f p :=
  ⟨hf,fun hp => h ⟨hf,hp⟩⟩
theorem reject_not_denied : RejectView False True ∧ ¬ Denied False True :=
  ⟨fun h => h.1,fun h => h.1⟩
theorem frame_absence_rejects (f p : Prop) (h : ¬ f) : RejectView f p := fun k => h k.1
theorem frame_absence_no_denial (f p : Prop) (h : ¬ f) : ¬ Denied f p := fun k => h k.1
theorem frame_absence_not_truth_value :
    RejectView False True ∧ RejectView False False :=
  ⟨fun h => h.1,fun h => h.1⟩
theorem neither_requires_each_frame (f g p q : Prop)
    (h : NeitherJudged f g p q) : f ∧ g := h.1
theorem neither_failure_left (f g p q : Prop) (h : ¬ f) : ¬ NeitherJudged f g p q :=
  fun k => h k.1.1
theorem neither_failure_right (f g p q : Prop) (h : ¬ g) : ¬ NeitherJudged f g p q :=
  fun k => h k.1.2
theorem neither_ordinary_not_guarded :
    Neither False False ∧ ¬ NeitherJudged False True False False :=
  ⟨independent_neither,fun h => h.1.1⟩
theorem frame_pair_not_enough :
    EstablishedPair True True ∧ ¬ NeitherJudged True True True False :=
  ⟨⟨True.intro,True.intro⟩,fun h => h.2.1 True.intro⟩
theorem guard_not_both_truth :
    NeitherJudged True True False False ∧ ¬ Both False False :=
  ⟨⟨⟨True.intro,True.intro⟩,independent_neither⟩,fun h => h.1⟩
theorem independent_negation_exists_absent :
    ¬ (∃ x : Empty, x = x) := by
  intro ⟨x,_⟩
  exact nomatch x

def partialNeg (x : Option Bool) := x.map Bool.not
theorem partial_neg_none : partialNeg none = none := rfl
theorem partial_neg_true : partialNeg (some true) = some false := rfl
theorem partial_neg_false : partialNeg (some false) = some true := rfl
theorem partial_neg_involution (x : Option Bool) : partialNeg (partialNeg x) = x := by
  cases x with
  | none => rfl
  | some b => cases b <;> rfl
theorem neg_none_iff (x : Option Bool) : partialNeg x = none ↔ x = none := by
  cases x with
  | none => simp [partialNeg]
  | some b => cases b <;> simp [partialNeg]
theorem missing_not_false : (none : Option Bool) ≠ some false := by decide
theorem partial_neg_not_default : partialNeg none ≠ some true := by decide

inductive Assessment where
  | outOfScope
  | missing
  | supported
  | refuted
  | conflict
  deriving DecidableEq, Repr

def assess (applicable pos neg : Bool) : Assessment :=
  if !applicable then .outOfScope
  else if pos then (if neg then .conflict else .supported)
  else if neg then .refuted else .missing

def negAssess : Assessment → Assessment
  | .outOfScope => .outOfScope
  | .missing => .missing
  | .supported => .refuted
  | .refuted => .supported
  | .conflict => .conflict

theorem assessment_neg_swap (a p n : Bool) :
    negAssess (assess a p n) = assess a n p := by
  cases a <;> cases p <;> cases n <;> rfl
theorem assessment_involution (a : Assessment) : negAssess (negAssess a) = a := by
  cases a <;> rfl
theorem absent_scope_not_missing : assess false false false ≠ assess true false false := by
  decide
theorem missing_not_refuted : assess true false false ≠ assess true false true := by
  decide
theorem no_pos_not_refute (a : Bool) : assess a false false ≠ .refuted := by
  cases a <;> decide
theorem valid_missing : assess true false false = .missing := rfl
theorem no_scope_overrides_flags (p n : Bool) : assess false p n = .outOfScope := by
  cases p <;> cases n <;> rfl
theorem supported_requires_scope (a p n : Bool) (h : assess a p n = .supported) : a = true := by
  cases a <;> cases p <;> cases n <;> simp_all [assess]
theorem refuted_requires_negative (a p n : Bool) (h : assess a p n = .refuted) :
    a = true ∧ p = false ∧ n = true := by
  cases a <;> cases p <;> cases n <;> simp_all [assess]
theorem no_data_consistent_true :
    (assess true false false = .missing) ∧ True := ⟨rfl,True.intro⟩
theorem no_data_consistent_false :
    (assess true false false = .missing) ∧ ¬ False := ⟨rfl,fun h => h⟩

def Sound (truth : Prop) (pos neg : Bool) :=
  (pos = true → truth) ∧ (neg = true → ¬ truth)
theorem sound_no_conflict (p : Prop) (a n : Bool) (s : Sound p a n) :
    ¬ (a = true ∧ n = true) := fun h => s.2 h.2 (s.1 h.1)
theorem empty_evidence_sound (p : Prop) : Sound p false false := by
  constructor <;> intro h <;> cases h
theorem missing_truth_underdetermined : Sound True false false ∧ Sound False false false :=
  ⟨empty_evidence_sound _,empty_evidence_sound _⟩
theorem evidence_not_scope_proof :
    Sound True true false ∧ assess false true false = .outOfScope := by
  refine ⟨⟨fun _ => True.intro,?_⟩,rfl⟩
  intro e
  cases e


inductive ScopedResult where
  | scopeUnknown
  | scopeKnown (a : Assessment)
  deriving DecidableEq, Repr

def assessScope (a : Option Bool) (p n : Bool) : ScopedResult :=
  match a with
  | none => .scopeUnknown
  | some b => .scopeKnown (assess b p n)

def scopedNeg : ScopedResult → ScopedResult
  | .scopeUnknown => .scopeUnknown
  | .scopeKnown a => .scopeKnown (negAssess a)

theorem scope_unknown_not_outside :
    assessScope none false false ≠ assessScope (some false) false false := by decide
theorem scope_unknown_not_missing :
    assessScope none false false ≠ assessScope (some true) false false := by decide
theorem unknown_scope_holds_flags (p n : Bool) :
    assessScope none p n = .scopeUnknown := rfl
theorem scoped_neg_swap (a : Option Bool) (p n : Bool) :
    scopedNeg (assessScope a p n) = assessScope a n p := by
  cases a with
  | none => rfl
  | some b => exact congrArg ScopedResult.scopeKnown (assessment_neg_swap b p n)
theorem scope_known_supported (p n : Bool)
    (h : assessScope (some true) p n = .scopeKnown .supported) : p = true ∧ n = false := by
  cases p <;> cases n <;> simp_all [assessScope,assess]
theorem scope_unknown_not_negative (p n : Bool) :
    scopedNeg (assessScope none p n) ≠ .scopeKnown .supported := by
  cases p <;> cases n <;> decide

end Madhyamaka.Ch27V18
#print axioms Madhyamaka.Ch27V18.neither_complements_impossible
#print axioms Madhyamaka.Ch27V18.both_complements_impossible
#print axioms Madhyamaka.Ch27V18.independent_neither
#print axioms Madhyamaka.Ch27V18.independent_both
#print axioms Madhyamaka.Ch27V18.neither_not_either
#print axioms Madhyamaka.Ch27V18.not_either_neither
#print axioms Madhyamaka.Ch27V18.judged_requires_frame
#print axioms Madhyamaka.Ch27V18.denied_requires_frame
#print axioms Madhyamaka.Ch27V18.judged_denied_conflict
#print axioms Madhyamaka.Ch27V18.denied_rejects
#print axioms Madhyamaka.Ch27V18.reject_denied_if_frame
#print axioms Madhyamaka.Ch27V18.reject_not_denied
#print axioms Madhyamaka.Ch27V18.frame_absence_rejects
#print axioms Madhyamaka.Ch27V18.frame_absence_no_denial
#print axioms Madhyamaka.Ch27V18.frame_absence_not_truth_value
#print axioms Madhyamaka.Ch27V18.neither_requires_each_frame
#print axioms Madhyamaka.Ch27V18.neither_failure_left
#print axioms Madhyamaka.Ch27V18.neither_failure_right
#print axioms Madhyamaka.Ch27V18.neither_ordinary_not_guarded
#print axioms Madhyamaka.Ch27V18.frame_pair_not_enough
#print axioms Madhyamaka.Ch27V18.guard_not_both_truth
#print axioms Madhyamaka.Ch27V18.independent_negation_exists_absent
#print axioms Madhyamaka.Ch27V18.partial_neg_none
#print axioms Madhyamaka.Ch27V18.partial_neg_true
#print axioms Madhyamaka.Ch27V18.partial_neg_false
#print axioms Madhyamaka.Ch27V18.partial_neg_involution
#print axioms Madhyamaka.Ch27V18.neg_none_iff
#print axioms Madhyamaka.Ch27V18.missing_not_false
#print axioms Madhyamaka.Ch27V18.partial_neg_not_default
#print axioms Madhyamaka.Ch27V18.assessment_neg_swap
#print axioms Madhyamaka.Ch27V18.assessment_involution
#print axioms Madhyamaka.Ch27V18.absent_scope_not_missing
#print axioms Madhyamaka.Ch27V18.missing_not_refuted
#print axioms Madhyamaka.Ch27V18.no_pos_not_refute
#print axioms Madhyamaka.Ch27V18.valid_missing
#print axioms Madhyamaka.Ch27V18.no_scope_overrides_flags
#print axioms Madhyamaka.Ch27V18.supported_requires_scope
#print axioms Madhyamaka.Ch27V18.refuted_requires_negative
#print axioms Madhyamaka.Ch27V18.no_data_consistent_true
#print axioms Madhyamaka.Ch27V18.no_data_consistent_false
#print axioms Madhyamaka.Ch27V18.sound_no_conflict
#print axioms Madhyamaka.Ch27V18.empty_evidence_sound
#print axioms Madhyamaka.Ch27V18.missing_truth_underdetermined
#print axioms Madhyamaka.Ch27V18.evidence_not_scope_proof
#print axioms Madhyamaka.Ch27V18.scope_unknown_not_outside
#print axioms Madhyamaka.Ch27V18.scope_unknown_not_missing
#print axioms Madhyamaka.Ch27V18.unknown_scope_holds_flags
#print axioms Madhyamaka.Ch27V18.scoped_neg_swap
#print axioms Madhyamaka.Ch27V18.scope_known_supported
#print axioms Madhyamaka.Ch27V18.scope_unknown_not_negative
