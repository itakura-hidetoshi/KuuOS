import Lean
namespace Madhyamaka.Ch24V08

-- A finite communication and dependency-evidence model, not two truth values for two truths.
structure World where
  x : Bool
  y : Bool
  deriving DecidableEq, Repr

structure Frame where
  target : Bool
  flip : Bool
  deriving DecidableEq, Repr

def value (w : World) (target : Bool) : Bool := if target then w.y else w.x
def code (f : Frame) (v : Bool) : Bool := v != f.flip
def decode (f : Frame) (b : Bool) : Bool := b != f.flip
def raw (w : World) (f : Frame) : Bool := code f (value w f.target)
def recode (f g : Frame) (b : Bool) : Bool := code g (decode f b)

theorem decode_code (f : Frame) (b : Bool) : decode f (code f b) = b := by
  cases f with | mk t p => cases p <;> cases b <;> rfl
theorem code_decode (f : Frame) (b : Bool) : code f (decode f b) = b := by
  cases f with | mk t p => cases p <;> cases b <;> rfl
theorem raw_decode (w : World) (f : Frame) : decode f (raw w f) = value w f.target :=
  decode_code _ _
theorem recode_id (f : Frame) (b : Bool) : recode f f b = b := code_decode _ _
theorem recode_comp (f g h : Frame) (b : Bool) :
    recode g h (recode f g b) = recode f h b := by
  unfold recode
  rw [decode_code]
theorem recode_inverse (f g : Frame) (b : Bool) :
    recode g f (recode f g b) = b := by rw [recode_comp, recode_id]
theorem recode_raw (w : World) (f g : Frame) :
    recode f g (raw w f) = code g (value w f.target) := by
  unfold recode
  rw [raw_decode]

def compatible (w z : World) (f g : Frame) : Prop :=
  f.target = g.target ∧ value w f.target = value z g.target

theorem compatible_transport (w z : World) (f g : Frame) (h : compatible w z f g) :
    recode f g (raw w f) = raw z g := by
  rw [recode_raw, h.2]
  rfl
theorem transport_iff_values (w z : World) (f g : Frame) :
    recode f g (raw w f) = raw z g ↔ value w f.target = value z g.target := by
  rw [recode_raw]
  constructor
  · intro h
    have e := congrArg (decode g) h
    unfold raw at e
    simpa only [decode_code] using e
  · intro h
    rw [h]
    rfl
theorem same_target_transport_iff (w z : World) (f g : Frame) (h : f.target = g.target) :
    recode f g (raw w f) = raw z g ↔ compatible w z f g := by
  rw [transport_iff_values]
  exact ⟨fun e => ⟨h,e⟩, fun e => e.2⟩
theorem stable_world_same_target (w : World) (f g : Frame) (h : f.target = g.target) :
    compatible w w f g := ⟨h, congrArg (value w) h⟩

def w00 : World := ⟨false,false⟩
def w01 : World := ⟨false,true⟩
def w10 : World := ⟨true,false⟩
def w11 : World := ⟨true,true⟩
def fX : Frame := ⟨false,false⟩
def fXneg : Frame := ⟨false,true⟩
def fY : Frame := ⟨true,false⟩

theorem raw_change_same_scope :
    raw w10 fX ≠ raw w10 fXneg ∧ decode fX (raw w10 fX) = decode fXneg (raw w10 fXneg) := by decide
theorem same_raw_different_value :
    raw w10 fX = raw w00 fXneg ∧ value w10 fX.target ≠ value w00 fXneg.target := by decide
theorem same_raw_not_same_target :
    raw w00 fX = raw w00 fY ∧ fX.target ≠ fY.target := by decide
theorem cross_target_accidental_transport :
    recode fX fY (raw w00 fX) = raw w00 fY ∧ fX.target ≠ fY.target := by decide
theorem cross_target_failed_transport :
    recode fX fY (raw w10 fX) ≠ raw w10 fY := by decide
theorem same_target_changed_world :
    fX.target = fXneg.target ∧ recode fX fXneg (raw w00 fX) ≠ raw w10 fXneg := by decide
theorem same_target_same_value_not_same_world :
    value w00 fX.target = value w01 fX.target ∧ w00 ≠ w01 := by decide
theorem accidental_not_compatible : ¬ compatible w00 w00 fX fY := by
  intro h
  exact cross_target_accidental_transport.2 h.1

theorem no_value_decoder_without_frame :
    ¬ ∃ g : Bool → Bool, ∀ w f, g (raw w f) = value w f.target := by
  intro ⟨g,h⟩
  have e : value w10 fX.target = value w00 fXneg.target := (h w10 fX).symm.trans (h w00 fXneg)
  exact same_raw_different_value.2 e
theorem no_target_decoder_raw :
    ¬ ∃ g : Bool → Bool, ∀ w f, g (raw w f) = f.target := by
  intro ⟨g,h⟩
  have e : fX.target = fY.target := (h w00 fX).symm.trans (h w00 fY)
  exact same_raw_not_same_target.2 e

-- A second observational context, not proof of absence of intrinsic nature.
structure History where
  now : World
  alternative : World
  deriving DecidableEq

def delta (h : History) (f : Frame) : Bool :=
  value h.now f.target != value h.alternative f.target
def hFlat : History := ⟨w00,w00⟩
def hVar : History := ⟨w00,w10⟩

theorem delta_recode_invariant (h : History) (f g : Frame) (e : f.target = g.target) :
    delta h f = delta h g := by simp [delta,e]
theorem delta_from_two_decoded (h : History) (f : Frame) :
    delta h f = (decode f (raw h.now f) != decode f (raw h.alternative f)) := by
  rw [raw_decode, raw_decode]
  rfl
theorem same_now_diff_relation :
    raw hFlat.now fX = raw hVar.now fX ∧ delta hFlat fX ≠ delta hVar fX := by decide
theorem no_delta_decoder_now :
    ¬ ∃ d : Bool → Bool, ∀ h : History, d (raw h.now fX) = delta h fX := by
  intro ⟨d,h⟩
  have e : delta hFlat fX = delta hVar fX := (h hFlat).symm.trans (h hVar)
  exact same_now_diff_relation.2 e
theorem same_delta_diff_current :
    delta ⟨w00,w10⟩ fX = delta ⟨w10,w00⟩ fX ∧ raw w00 fX ≠ raw w10 fX := by decide

-- A specified protocol has two distinct supporting checks, not definitions of satya.
structure Lesson where
  sharedCode : Bool
  relationEvidence : Bool
  sent : Bool
  understood : Bool
  authority : Bool
  deriving DecidableEq

def supported (l : Lesson) : Bool := l.sharedCode && l.relationEvidence
def delivered (l : Lesson) : Bool := supported l && l.sent
def confirmed (l : Lesson) : Bool := delivered l && l.understood
def permitted (l : Lesson) : Bool := confirmed l && l.authority

theorem support_requires_both (l : Lesson) : supported l = true ↔ l.sharedCode = true ∧ l.relationEvidence = true := by
  simp [supported]
theorem delivery_requires_support (l : Lesson) (h : delivered l = true) : supported l = true := by
  have e : supported l = true ∧ l.sent = true := by simpa [delivered] using h
  exact e.1
theorem confirmation_requires_delivery (l : Lesson) (h : confirmed l = true) : delivered l = true := by
  have e : delivered l = true ∧ l.understood = true := by simpa [confirmed] using h
  exact e.1
theorem permission_requires_confirmation (l : Lesson) (h : permitted l = true) : confirmed l = true := by
  have e : confirmed l = true ∧ l.authority = true := by simpa [permitted] using h
  exact e.1

def codeOnly : Lesson := ⟨true,false,true,false,false⟩
def relationOnly : Lesson := ⟨false,true,true,false,false⟩
def noUnderstanding : Lesson := ⟨true,true,true,false,false⟩
def understoodNoAuthority : Lesson := ⟨true,true,true,true,false⟩
def allChecks : Lesson := ⟨true,true,true,true,true⟩
def unsent : Lesson := ⟨true,true,false,false,false⟩
theorem code_not_sufficient : codeOnly.sharedCode = true ∧ supported codeOnly = false := by decide
theorem relation_not_sufficient : relationOnly.relationEvidence = true ∧ supported relationOnly = false := by decide
theorem support_not_delivery : supported unsent = true ∧ delivered unsent = false := by decide
theorem delivery_not_understanding : delivered noUnderstanding = true ∧ confirmed noUnderstanding = false := by decide
theorem understanding_not_authority : confirmed understoodNoAuthority = true ∧ permitted understoodNoAuthority = false := by decide
theorem all_checks_permitted : permitted allChecks = true := by decide
theorem same_delivery_diff_understanding : delivered noUnderstanding = delivered understoodNoAuthority ∧ confirmed noUnderstanding ≠ confirmed understoodNoAuthority := by decide
theorem same_confirmation_diff_authority : confirmed allChecks = confirmed understoodNoAuthority ∧ permitted allChecks ≠ permitted understoodNoAuthority := by decide
theorem no_confirmation_decoder_delivered :
    ¬ ∃ d : Bool → Bool, ∀ l, d (delivered l) = confirmed l := by
  intro ⟨d,h⟩
  exact same_delivery_diff_understanding.2 ((h noUnderstanding).symm.trans (h understoodNoAuthority))
theorem no_permission_decoder_confirmed :
    ¬ ∃ d : Bool → Bool, ∀ l, d (confirmed l) = permitted l := by
  intro ⟨d,h⟩
  exact same_confirmation_diff_authority.2 ((h allChecks).symm.trans (h understoodNoAuthority))

theorem compatible_comp (w z u : World) (f g k : Frame)
    (a : compatible w z f g) (b : compatible z u g k) :
    compatible w u f k := ⟨a.1.trans b.1, a.2.trans b.2⟩
theorem compatible_recode_path (w z u : World) (f g k : Frame)
    (a : compatible w z f g) (b : compatible z u g k) :
    recode g k (recode f g (raw w f)) = raw u k := by
  rw [compatible_transport w z f g a, compatible_transport z u g k b]

-- The evidence report itself has conditional support; absent record is not negative.
structure Evidence where
  hist : History
  frame : Frame
  nowVerified : Bool
  altVerified : Bool

def report (e : Evidence) : Option Bool :=
  if e.nowVerified && e.altVerified then some (delta e.hist e.frame) else none

theorem report_requires_receipts (e : Evidence) (v : Bool) (h : report e = some v) :
    e.nowVerified = true ∧ e.altVerified = true := by
  cases e with | mk hist frame n a =>
    cases n <;> cases a <;> simp_all [report]
theorem report_complete (e : Evidence) (a : e.nowVerified = true) (b : e.altVerified = true) :
    report e = some (delta e.hist e.frame) := by simp [report,a,b]
theorem report_missing_alt (e : Evidence) (h : e.altVerified = false) : report e = none := by
  simp [report,h]
def checkedVar : Evidence := ⟨hVar,fX,true,true⟩
def missingVar : Evidence := ⟨hVar,fX,true,false⟩
def missingFlat : Evidence := ⟨hFlat,fX,true,false⟩
theorem withdrawal_changes_report_not_history :
    checkedVar.hist = missingVar.hist ∧ report checkedVar = some true ∧ report missingVar = none := by decide
theorem missing_relation_ambiguity :
    report missingVar = report missingFlat ∧ delta missingVar.hist missingVar.frame ≠ delta missingFlat.hist missingFlat.frame := by decide
theorem no_relation_decoder_from_report :
    ¬ ∃ d : Option Bool → Bool, ∀ e : Evidence, d (report e) = delta e.hist e.frame := by
  intro ⟨d,h⟩
  exact missing_relation_ambiguity.2 ((h missingVar).symm.trans (h missingFlat))

#eval Lean.versionString
#print axioms decode_code
#print axioms code_decode
#print axioms raw_decode
#print axioms recode_id
#print axioms recode_comp
#print axioms recode_inverse
#print axioms recode_raw
#print axioms compatible_transport
#print axioms transport_iff_values
#print axioms same_target_transport_iff
#print axioms stable_world_same_target
#print axioms raw_change_same_scope
#print axioms same_raw_different_value
#print axioms same_raw_not_same_target
#print axioms cross_target_accidental_transport
#print axioms cross_target_failed_transport
#print axioms same_target_changed_world
#print axioms same_target_same_value_not_same_world
#print axioms accidental_not_compatible
#print axioms no_value_decoder_without_frame
#print axioms no_target_decoder_raw
#print axioms delta_recode_invariant
#print axioms delta_from_two_decoded
#print axioms same_now_diff_relation
#print axioms no_delta_decoder_now
#print axioms same_delta_diff_current
#print axioms support_requires_both
#print axioms delivery_requires_support
#print axioms confirmation_requires_delivery
#print axioms permission_requires_confirmation
#print axioms code_not_sufficient
#print axioms relation_not_sufficient
#print axioms support_not_delivery
#print axioms delivery_not_understanding
#print axioms understanding_not_authority
#print axioms all_checks_permitted
#print axioms same_delivery_diff_understanding
#print axioms same_confirmation_diff_authority
#print axioms no_confirmation_decoder_delivered
#print axioms no_permission_decoder_confirmed
#print axioms compatible_comp
#print axioms compatible_recode_path
#print axioms report_requires_receipts
#print axioms report_complete
#print axioms report_missing_alt
#print axioms withdrawal_changes_report_not_history
#print axioms missing_relation_ambiguity
#print axioms no_relation_decoder_from_report
end Madhyamaka.Ch24V08
