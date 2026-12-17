/- Synthetic identity and evidence model for MMK 18.1, not a proof of no-self. -/
namespace MMK181

def Stable (trace : Bool → Nat) : Prop := trace false = trace true

theorem same_trace_transfers_change {basis candidate : Bool → Nat}
    (same : ∀ t, candidate t = basis t) (changed : ¬ Stable basis) :
    ¬ Stable candidate := by
  intro h
  exact changed ((same false).symm.trans (h.trans (same true)))

def basis (t : Bool) : Nat := if t then 12 else 10

def label (_ : Bool) : Nat := 7

theorem stable_label_does_not_freeze_basis : Stable label ∧ ¬ Stable basis := by
  refine ⟨rfl, ?_⟩
  intro h
  change 10 = 12 at h
  cases h

structure Evidence where
  profile : Nat
  independentLink : Option Bool

def ReportsLink (e : Evidence) : Prop := e.independentLink = some true

def ReportsNoLink (e : Evidence) : Prop := e.independentLink = some false

def unresolved : Evidence := ⟨10, none⟩
def linked : Evidence := ⟨10, some true⟩

theorem missing_does_not_record_either_side :
    ¬ ReportsLink unresolved ∧ ¬ ReportsNoLink unresolved := by
  constructor
  · intro h
    change none = some true at h
    cases h
  · intro h
    change none = some false at h
    cases h

theorem same_profile_not_same_link_evidence :
    unresolved.profile = linked.profile ∧ ReportsLink linked ∧ ¬ ReportsLink unresolved :=
  ⟨rfl, rfl, missing_does_not_record_either_side.1⟩

def BasisDesignation (context : Nat) (support : Option Nat) : Option (Nat × Nat) :=
  support.map (fun s => (context, s))

theorem designation_has_no_output_without_support (c : Nat) :
    BasisDesignation c none = none := rfl

theorem designation_with_support (c s : Nat) :
    BasisDesignation c (some s) = some (c, s) := rfl

-- An unchanging-value requirement belongs to the candidate, not to identity itself.
theorem unchanged_candidate_excludes_same_changing_basis {candidate : Bool → Nat}
    (permanent : Stable candidate) : ¬ (∀ t, candidate t = basis t) := by
  intro same
  exact same_trace_transfers_change same stable_label_does_not_freeze_basis.2 permanent

theorem different_values_can_share_stability :
    label false ≠ 8 ∧ Stable label ∧ Stable (fun _ => 8) := by
  refine ⟨?_, rfl, rfl⟩
  intro h
  change 7 = 8 at h
  cases h

structure InferenceScope where
  calibrated : Option Nat
  current : Nat

def TransportAllowed (r : InferenceScope) : Prop := r.calibrated = some r.current

theorem calibration_in_other_scope_is_not_transfer {r : InferenceScope} {c : Nat}
    (cal : r.calibrated = some c) (different : c ≠ r.current) : ¬ TransportAllowed r := by
  intro h
  exact different (Option.some.inj (cal.symm.trans h))

theorem no_calibration_is_not_authorization (c : Nat) :
    ¬ TransportAllowed ⟨none, c⟩ := by
  intro h
  change none = some c at h
  cases h

-- Matching a maintained lineage is an input, not inferred from profiles.
def lineageAt (_ : Bool) : Option Nat := some 7

theorem maintained_designation_with_changing_profile :
    BasisDesignation 1 (lineageAt false) = some (1, 7) ∧
      BasisDesignation 1 (lineageAt true) = some (1, 7) ∧ ¬ Stable basis :=
  ⟨rfl, rfl, stable_label_does_not_freeze_basis.2⟩

-- Test an explicit evidential criterion, not metaphysical existence.
def SeparateCandidate (e : Evidence) (separateMark : Option Nat) : Prop :=
  ReportsLink e ∧ ∃ mark, separateMark = some mark

theorem named_mark_without_link_is_insufficient (m : Nat) :
    ¬ SeparateCandidate unresolved (some m) := by
  intro h
  exact missing_does_not_record_either_side.1 h.1

theorem linked_mark_is_admissible (m : Nat) : SeparateCandidate linked (some m) :=
  ⟨rfl, m, rfl⟩

-- Two candidate models agree at baseline and differ on a nominated test.
def modelA (test : Bool) : Bool := test
def modelB (_ : Bool) : Bool := false

def Fits (predict : Bool → Bool) (test outcome : Bool) : Prop :=
  predict test = outcome

theorem baseline_fits_both : Fits modelA false false ∧ Fits modelB false false :=
  ⟨rfl, rfl⟩

theorem test_distinguishes_only_the_specified_predictions :
    Fits modelA true true ∧ ¬ Fits modelB true true := by
  refine ⟨rfl, ?_⟩
  intro h
  change false = true at h
  cases h

structure CaseRecord where
  id : Bool
  present : Bool → Bool
  property : Bool → Nat

def liveA : CaseRecord := ⟨false, fun _ => true, basis⟩
def liveB : CaseRecord := ⟨true, fun _ => true, basis⟩
def ending : CaseRecord := ⟨false, fun t => !t, label⟩

theorem changing_property_does_not_require_cessation :
    (∀ t, liveA.present t = true) ∧ ¬ Stable liveA.property :=
  ⟨fun _ => rfl, stable_label_does_not_freeze_basis.2⟩

theorem same_values_do_not_identify_records :
    (∀ t, liveA.property t = liveB.property t) ∧ liveA.id ≠ liveB.id := by
  refine ⟨fun _ => rfl, ?_⟩
  intro h
  change false = true at h
  cases h

theorem matched_presence_transfers_cessation {a b : CaseRecord}
    (h : ∀ t, a.present t = b.present t)
    (initial : a.present false = true) (later : a.present true = false) :
    b.present false = true ∧ b.present true = false :=
  ⟨(h false).symm.trans initial, (h true).symm.trans later⟩

theorem constant_stored_property_can_coexist_with_cessation :
    Stable ending.property ∧ ending.present false = true ∧ ending.present true = false :=
  ⟨rfl, rfl, rfl⟩

#print axioms same_trace_transfers_change
#print axioms stable_label_does_not_freeze_basis
#print axioms missing_does_not_record_either_side
#print axioms same_profile_not_same_link_evidence
#print axioms designation_has_no_output_without_support
#print axioms designation_with_support
#print axioms unchanged_candidate_excludes_same_changing_basis
#print axioms different_values_can_share_stability
#print axioms calibration_in_other_scope_is_not_transfer
#print axioms no_calibration_is_not_authorization
#print axioms maintained_designation_with_changing_profile
#print axioms named_mark_without_link_is_insufficient
#print axioms linked_mark_is_admissible
#print axioms baseline_fits_both
#print axioms test_distinguishes_only_the_specified_predictions
#print axioms changing_property_does_not_require_cessation
#print axioms same_values_do_not_identify_records
#print axioms matched_presence_transfers_cessation
#print axioms constant_stored_property_can_coexist_with_cessation
end MMK181
