import Lean
namespace Madhyamaka.Ch24V09

-- Pure logic: the negative implication is not its converse.
theorem contra_forward (D U : Prop) (h : U → D) : ¬ D → ¬ U := by
  intro nd u
  exact nd (h u)
theorem negative_to_double (D U : Prop) (h : ¬ D → ¬ U) : U → ¬ ¬ D := by
  intro u nd
  exact h nd u
theorem negative_to_decidable (D U : Prop) [Decidable D] (h : ¬ D → ¬ U) : U → D := by
  intro u
  by_cases d : D
  · exact d
  · exact False.elim (h d u)
theorem double_to_negative (D U : Prop) (h : U → ¬ ¬ D) : ¬ D → ¬ U := by
  intro nd u
  exact h u nd
theorem sufficient_not_implied : ∃ D U : Prop, (¬ D → ¬ U) ∧ D ∧ ¬ U := by
  exact ⟨True, False, fun _ u => u, True.intro, fun h => h⟩

-- A finite transfer classifier, not a definition of the two truths or insight.
structure Policy where
  ff : Bool
  ft : Bool
  tf : Bool
  tt : Bool
  deriving DecidableEq, Repr

def ask (p : Policy) (sameTarget equalValue : Bool) : Bool :=
  if sameTarget then (if equalValue then p.tt else p.tf)
  else (if equalValue then p.ft else p.ff)
def expected (sameTarget equalValue : Bool) : Bool := sameTarget && equalValue
def correct (p : Policy) (t v : Bool) : Prop := ask p t v = expected t v
def distinguish (p : Policy) : Prop := ∀ t, correct p t true
def full (p : Policy) : Prop := ∀ t v, correct p t v
def training (p : Policy) : Bool := !p.ft && p.tt
def whole (p : Policy) : Bool := !p.ff && !p.ft && !p.tf && p.tt

theorem full_implies_distinguish (p : Policy) (h : full p) : distinguish p := by
  intro t
  exact h t true
theorem no_distinguish_no_full (p : Policy) (h : ¬ distinguish p) : ¬ full p :=
  contra_forward _ _ (full_implies_distinguish p) h
theorem distinguish_rows (p : Policy) :
    distinguish p ↔ p.ft = false ∧ p.tt = true := by
  constructor
  · intro h
    exact ⟨h false, h true⟩
  · intro h t
    cases t
    · exact h.1
    · exact h.2
theorem full_rows (p : Policy) :
    full p ↔ p.ff = false ∧ p.ft = false ∧ p.tf = false ∧ p.tt = true := by
  constructor
  · intro h
    exact ⟨h false false, h false true, h true false, h true true⟩
  · intro h t v
    cases t <;> cases v
    · exact h.1
    · exact h.2.1
    · exact h.2.2.1
    · exact h.2.2.2
theorem training_iff (p : Policy) : training p = true ↔ distinguish p := by
  rw [distinguish_rows]
  cases p with | mk a b c d => cases b <;> cases d <;> simp [training]
theorem whole_iff (p : Policy) : whole p = true ↔ full p := by
  rw [full_rows]
  cases p with | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> simp [whole]

def correctPolicy : Policy := ⟨false,false,false,true⟩
def targetOnly : Policy := ⟨false,false,true,true⟩
def otherFailure : Policy := ⟨true,false,false,true⟩
def bothFailure : Policy := ⟨true,false,true,true⟩
def alwaysNo : Policy := ⟨false,false,false,false⟩

theorem correct_full : full correctPolicy := by
  intro t v
  cases t <;> cases v <;> rfl
theorem full_unique (p : Policy) (h : full p) : p = correctPolicy := by
  have q := (full_rows p).1 h
  cases p with
  | mk a b c d =>
    rcases q with ⟨ha,hb,hc,hd⟩
    simp_all [correctPolicy]
theorem target_only_distinguishes : distinguish targetOnly := (training_iff _).1 (by decide)
theorem other_failure_distinguishes : distinguish otherFailure := (training_iff _).1 (by decide)
theorem both_failure_distinguishes : distinguish bothFailure := (training_iff _).1 (by decide)
theorem target_only_not_full : ¬ full targetOnly := by
  intro h
  have e := h true false
  exact Bool.noConfusion e
theorem other_failure_not_full : ¬ full otherFailure := by
  intro h
  have e := h false false
  exact Bool.noConfusion e
theorem both_failure_not_full : ¬ full bothFailure := by
  intro h
  have e := h false false
  exact Bool.noConfusion e
theorem discriminate_not_sufficient : ∃ p, distinguish p ∧ ¬ full p :=
  ⟨targetOnly,target_only_distinguishes,target_only_not_full⟩
theorem always_no_fails_distinction : ¬ distinguish alwaysNo := by
  intro h
  have e := h true
  exact Bool.noConfusion e
theorem equal_training_unequal_whole :
    training correctPolicy = training targetOnly ∧ whole correctPolicy ≠ whole targetOnly := by decide
theorem no_whole_decoder_training :
    ¬ ∃ f : Bool → Bool, ∀ p, f (training p) = whole p := by
  intro ⟨f,h⟩
  exact equal_training_unequal_whole.2 ((h correctPolicy).symm.trans (h targetOnly))
theorem training_identical_heldout_difference :
    (∀ t, ask correctPolicy t true = ask targetOnly t true) ∧
    ask correctPolicy true false ≠ ask targetOnly true false := by
  constructor
  · intro t; cases t <;> rfl
  · decide

-- The four-row table is complete only for the specified two input bits.
def extendIgnore (p : Policy) (t v _ : Bool) : Bool := ask p t v
def extendGate (p : Policy) (t v c : Bool) : Bool := ask p t v && c
def expectedExtended (t v c : Bool) : Bool := t && v && c

theorem extensions_same_known (p : Policy) (t v : Bool) :
    extendIgnore p t v true = extendGate p t v true := by simp [extendIgnore,extendGate]
theorem full_known_correct (p : Policy) (h : full p) (t v : Bool) :
    extendGate p t v true = expectedExtended t v true := by
  simpa [extendGate,expectedExtended,expected,correct] using h t v
theorem extension_unknown_difference :
    extendIgnore correctPolicy true true false ≠ extendGate correctPolicy true true false := by decide
theorem full_not_generalization :
    full correctPolicy ∧ extendIgnore correctPolicy true true false ≠ expectedExtended true true false := by
  exact ⟨correct_full,by decide⟩
theorem gate_generalizes_on_model (t v c : Bool) :
    extendGate correctPolicy t v c = expectedExtended t v c := by
  cases t <;> cases v <;> cases c <;> rfl

-- Record, model behavior, and permission are separate.
structure Receipt where
  policy : Policy
  trainingSeen : Bool
  wholeSeen : Bool
  authorized : Bool
  deriving DecidableEq

def dReport (r : Receipt) : Option Bool := if r.trainingSeen then some (training r.policy) else none
def uReport (r : Receipt) : Option Bool := if r.wholeSeen then some (whole r.policy) else none
def permit (r : Receipt) : Bool := r.wholeSeen && whole r.policy && r.authorized
def certified (r : Receipt) : Prop := uReport r = some true

theorem report_full_when_seen (r : Receipt) (h : r.wholeSeen = true) :
    uReport r = some (whole r.policy) := by simp [uReport,h]
theorem no_report_when_missing (r : Receipt) (h : r.wholeSeen = false) : uReport r = none := by simp [uReport,h]
theorem certification_sound_in_model (r : Receipt) (h : certified r) : full r.policy := by
  apply (whole_iff r.policy).1
  change uReport r = some true at h
  cases r with
  | mk p d u a =>
    cases u <;> simp_all [uReport]
theorem permission_requires_authority (r : Receipt) (h : permit r = true) : r.authorized = true := by
  have h' : (r.wholeSeen && whole r.policy) = true ∧ r.authorized = true := by simpa [permit, Bool.and_eq_true] using h
  exact h'.2

def goodMissing : Receipt := ⟨correctPolicy,true,false,true⟩
def badMissing : Receipt := ⟨targetOnly,true,false,true⟩
def goodRecorded : Receipt := ⟨correctPolicy,true,true,true⟩
def goodNoAuthority : Receipt := ⟨correctPolicy,true,true,false⟩
theorem missing_not_failure : full goodMissing.policy ∧ uReport goodMissing = none :=
  ⟨correct_full,by decide⟩
theorem missing_does_not_decode_full :
    uReport goodMissing = uReport badMissing ∧ whole goodMissing.policy ≠ whole badMissing.policy := by decide
theorem no_whole_decoder_missing :
    ¬ ∃ f : Option Bool → Bool, ∀ r, f (uReport r) = whole r.policy := by
  intro ⟨f,h⟩
  exact missing_does_not_decode_full.2 ((h goodMissing).symm.trans (h badMissing))
theorem report_not_permission :
    uReport goodRecorded = uReport goodNoAuthority ∧ permit goodRecorded ≠ permit goodNoAuthority := by decide
theorem withdrawal_preserves_policy :
    goodMissing.policy = goodRecorded.policy ∧ uReport goodMissing ≠ uReport goodRecorded := by decide

theorem distinguish_classification (p : Policy) :
    distinguish p ↔ p = correctPolicy ∨ p = targetOnly ∨ p = otherFailure ∨ p = bothFailure := by
  rw [distinguish_rows]
  cases p with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> decide

-- Matching the two-input table cannot select the correct extension.
def extension (p : Policy) (usesContext : Bool) (t v c : Bool) : Bool :=
  if usesContext then extendGate p t v c else extendIgnore p t v c
def knownTable (p : Policy) (m : Bool) : Policy :=
  ⟨extension p m false false true, extension p m false true true,
   extension p m true false true, extension p m true true true⟩
theorem known_table_independent (p : Policy) (m : Bool) : knownTable p m = p := by
  cases p with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases m <;> rfl
theorem no_extension_decoder :
    ¬ ∃ f : Policy → Bool, ∀ m : Bool,
      f (knownTable correctPolicy m) = extension correctPolicy m true true false := by
  intro ⟨f,h⟩
  have a := h false
  have b := h true
  rw [known_table_independent] at a b
  have e := a.symm.trans b
  exact extension_unknown_difference e

#eval Lean.versionString
#print axioms contra_forward
#print axioms negative_to_double
#print axioms negative_to_decidable
#print axioms double_to_negative
#print axioms sufficient_not_implied
#print axioms full_implies_distinguish
#print axioms no_distinguish_no_full
#print axioms distinguish_rows
#print axioms full_rows
#print axioms training_iff
#print axioms whole_iff
#print axioms correct_full
#print axioms full_unique
#print axioms target_only_distinguishes
#print axioms other_failure_distinguishes
#print axioms both_failure_distinguishes
#print axioms target_only_not_full
#print axioms other_failure_not_full
#print axioms both_failure_not_full
#print axioms discriminate_not_sufficient
#print axioms always_no_fails_distinction
#print axioms equal_training_unequal_whole
#print axioms no_whole_decoder_training
#print axioms training_identical_heldout_difference
#print axioms extensions_same_known
#print axioms full_known_correct
#print axioms extension_unknown_difference
#print axioms full_not_generalization
#print axioms gate_generalizes_on_model
#print axioms report_full_when_seen
#print axioms no_report_when_missing
#print axioms certification_sound_in_model
#print axioms permission_requires_authority
#print axioms missing_not_failure
#print axioms missing_does_not_decode_full
#print axioms no_whole_decoder_missing
#print axioms report_not_permission
#print axioms withdrawal_preserves_policy
#print axioms distinguish_classification
#print axioms known_table_independent
#print axioms no_extension_decoder
end Madhyamaka.Ch24V09
