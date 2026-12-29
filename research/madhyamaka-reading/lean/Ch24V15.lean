import Lean
namespace Madhyamaka.Ch24V15

-- Generic semantic premises, distinguished from their provenance and reports.
def Satisfiable {I W : Type} (holds : I → W → Prop) (scope : I → Prop) : Prop :=
  ∃ w, ∀ i, scope i → holds i w

def Unsatisfiable {I W : Type} (holds : I → W → Prop) (scope : I → Prop) : Prop :=
  ¬ Satisfiable holds scope

theorem sat_restrict {I W : Type} (holds : I → W → Prop) (a b : I → Prop)
    (sub : ∀ i, a i → b i) (h : Satisfiable holds b) : Satisfiable holds a := by
  obtain ⟨w,hw⟩ := h
  exact ⟨w,fun i hi => hw i (sub i hi)⟩
theorem unsat_extend {I W : Type} (holds : I → W → Prop) (a b : I → Prop)
    (sub : ∀ i, a i → b i) (h : Unsatisfiable holds a) : Unsatisfiable holds b :=
  fun hb => h (sat_restrict holds a b sub hb)

def Without {I : Type} (scope : I → Prop) (drop : I) : I → Prop :=
  fun i => scope i ∧ i ≠ drop
def Critical {I W : Type} (holds : I → W → Prop) (scope : I → Prop) (i : I) : Prop :=
  scope i ∧ Unsatisfiable holds scope ∧ Satisfiable holds (Without scope i)
def MinimalCore {I W : Type} (holds : I → W → Prop) (scope : I → Prop) : Prop :=
  Unsatisfiable holds scope ∧ ∀ i, scope i → Satisfiable holds (Without scope i)

theorem minimal_member_critical {I W : Type} (holds : I → W → Prop) (scope : I → Prop)
    (h : MinimalCore holds scope) (i : I) (hi : scope i) :
    Critical holds scope i := ⟨hi,h.1,h.2 i hi⟩
theorem independent_core_blocks_removal {I W : Type} (holds : I → W → Prop)
    (a full : I → Prop) (i : I) (sub : ∀ j, a j → full j)
    (outside : ¬ a i) (hu : Unsatisfiable holds a) :
    Unsatisfiable holds (Without full i) := by
  apply unsat_extend holds a (Without full i) _ hu
  intro j hj
  refine ⟨sub j hj,?_⟩
  intro e
  subst j
  exact outside hj

inductive Premise where
  | positiveP | notP | positiveQ | notQ
  deriving DecidableEq, Repr

structure World where
  p : Bool
  q : Bool
  deriving DecidableEq, Repr

def holds (a : Premise) (w : World) : Bool :=
  match a with
  | .positiveP => w.p
  | .notP => !w.p
  | .positiveQ => w.q
  | .notQ => !w.q

def worlds : List World := [⟨false,false⟩,⟨false,true⟩,⟨true,false⟩,⟨true,true⟩]
theorem worlds_complete (w : World) : w ∈ worlds := by
  obtain ⟨a,b⟩ := w
  cases a <;> cases b <;> decide

def fits (L : List Premise) (w : World) : Bool := L.all (fun p => holds p w)
def satisfiable (L : List Premise) : Prop := Satisfiable (fun p w => holds p w = true) (fun p => p ∈ L)
def unsatisfiable (L : List Premise) : Prop := ¬ satisfiable L
def checkedSat (L : List Premise) : Bool := worlds.any (fits L)
def checkedUnsat (L : List Premise) : Bool := !checkedSat L
def remove (L : List Premise) (a : Premise) : List Premise := L.filter (fun p => p != a)
def checkedCore (L : List Premise) : Bool :=
  checkedUnsat L && L.all (fun a => checkedSat (remove L a))

theorem fits_iff (L : List Premise) (w : World) :
    fits L w = true ↔ ∀ a, a ∈ L → holds a w = true := by
  simp [fits,List.all_eq_true]
theorem checkedSat_iff (L : List Premise) : checkedSat L = true ↔ satisfiable L := by
  simp only [checkedSat,List.any_eq_true,satisfiable,Satisfiable]
  constructor
  · rintro ⟨w,_,h⟩
    exact ⟨w,(fits_iff L w).mp h⟩
  · rintro ⟨w,h⟩
    exact ⟨w,worlds_complete w,(fits_iff L w).mpr h⟩
theorem checkedUnsat_iff (L : List Premise) :
    checkedUnsat L = true ↔ unsatisfiable L := by
  simp [checkedUnsat,unsatisfiable,← checkedSat_iff]
theorem remove_membership (L : List Premise) (a p : Premise) :
    p ∈ remove L a ↔ p ∈ L ∧ p ≠ a := by
  simp [remove,List.mem_filter]
theorem checkedCore_iff (L : List Premise) :
    checkedCore L = true ↔ MinimalCore (fun p w => holds p w = true) (fun p => p ∈ L) := by
  simp only [checkedCore,Bool.and_eq_true,checkedUnsat_iff,List.all_eq_true,checkedSat_iff,
    MinimalCore,unsatisfiable,satisfiable,Unsatisfiable]
  constructor
  · rintro ⟨hu,hdel⟩
    refine ⟨hu,?_⟩
    intro a ha
    obtain ⟨w,hw⟩ := hdel a ha
    exact ⟨w,fun p hp => hw p ((remove_membership L a p).mpr hp)⟩
  · rintro ⟨hu,hdel⟩
    refine ⟨hu,?_⟩
    intro a ha
    obtain ⟨w,hw⟩ := hdel a ha
    exact ⟨w,fun p hp => hw p ((remove_membership L a p).mp hp)⟩

def coreP : List Premise := [.positiveP,.notP]
def coreQ : List Premise := [.positiveQ,.notQ]
def full : List Premise := coreP ++ coreQ

theorem p_core_verified : checkedCore coreP = true := by decide
theorem q_core_verified : checkedCore coreQ = true := by decide
theorem p_core_minimal :
    MinimalCore (fun p w => holds p w = true) (fun p => p ∈ coreP) :=
  (checkedCore_iff coreP).mp p_core_verified
theorem q_core_minimal :
    MinimalCore (fun p w => holds p w = true) (fun p => p ∈ coreQ) :=
  (checkedCore_iff coreQ).mp q_core_verified
theorem distinct_cores : coreP ≠ coreQ := by decide
theorem full_unsat : unsatisfiable full := (checkedUnsat_iff full).mp (by decide)
theorem full_not_minimal : checkedCore full = false := by decide
theorem remove_any_from_full (a : Premise) : checkedUnsat (remove full a) = true := by
  cases a <;> decide
theorem no_single_removal_repairs (a : Premise) : unsatisfiable (remove full a) :=
  (checkedUnsat_iff _).mp (remove_any_from_full a)
theorem remove_one_from_each_repairs :
    checkedSat (remove (remove full .notP) .notQ) = true := by decide
theorem p_and_q_consistent :
    satisfiable [.positiveP,.positiveQ] := (checkedSat_iff _).mp (by decide)
theorem p_core_remove_p :
    satisfiable (remove coreP .positiveP) := (checkedSat_iff _).mp (by decide)
theorem p_core_remove_notP :
    satisfiable (remove coreP .notP) := (checkedSat_iff _).mp (by decide)
theorem no_full_individual_critical (a : Premise) :
    ¬ Critical (fun p w => holds p w = true) (fun p => p ∈ full) a := by
  intro h
  obtain ⟨w,hw⟩ := h.2.2
  apply no_single_removal_repairs a
  exact ⟨w,fun p hp => hw p ((remove_membership full a p).mp hp)⟩

inductive Person where | first | second
  deriving DecidableEq, Repr

structure Report where
  premises : List Premise
  reporter : Person
  claimedSource : Person
  deriving DecidableEq, Repr

def validReport (r : Report) := checkedUnsat r.premises
def claimCore (r : Report) := checkedCore r.premises
theorem reporter_change_keeps_validity (r : Report) (p : Person) :
    validReport {r with reporter := p} = validReport r := rfl
theorem attribution_change_keeps_validity (r : Report) (p : Person) :
    validReport {r with claimedSource := p} = validReport r := rfl
theorem reporter_change_keeps_minimality (r : Report) (p : Person) :
    claimCore {r with reporter := p} = claimCore r := rfl
theorem false_report_possible :
    validReport ⟨[.positiveP,.positiveQ],.first,.second⟩ = false := by decide
theorem same_reporter_different_validity :
    validReport ⟨coreP,.first,.second⟩ ≠ validReport ⟨[.positiveP,.positiveQ],.first,.second⟩ := by decide
theorem valid_report_different_attribution :
    validReport ⟨coreP,.first,.second⟩ = validReport ⟨coreP,.first,.first⟩ ∧
    (⟨coreP,.first,.second⟩ : Report) ≠ ⟨coreP,.first,.first⟩ := by decide
theorem no_reporter_decoder :
    ¬ ∃ f : Bool → Person, ∀ r : Report, f (validReport r) = r.reporter := by
  rintro ⟨f,h⟩
  have a := h ⟨coreP,.first,.second⟩
  have b := h ⟨coreP,.second,.second⟩
  change f true = Person.first at a
  change f true = Person.second at b
  cases a.symm.trans b

-- A reported core is useful for a target only when its premises actually
-- belong to the target scope. Validity of the report alone is insufficient.
theorem core_transfers_if_in_scope (r : Report) (actual : List Premise)
    (ok : validReport r = true) (sub : ∀ a, a ∈ r.premises → a ∈ actual) :
    unsatisfiable actual :=
  unsat_extend _ _ _ sub ((checkedUnsat_iff _).mp ok)

theorem true_report_other_scope_not_unsat :
    validReport ⟨coreP,.first,.second⟩ = true ∧ satisfiable [.positiveP,.positiveQ] :=
  ⟨by decide,p_and_q_consistent⟩

def owners (a : Premise) : Person :=
  match a with
  | .positiveP | .positiveQ => .first
  | _ => .second

theorem individual_owners_consistent_joint_conflict :
    satisfiable (coreP.filter (fun a => owners a == .first)) ∧
    satisfiable (coreP.filter (fun a => owners a == .second)) ∧
    unsatisfiable coreP := by
  exact ⟨(checkedSat_iff _).mp (by decide),(checkedSat_iff _).mp (by decide),
    (checkedUnsat_iff _).mp (by decide)⟩

theorem change_attribution_not_change_actual_owner (r : Report) (p : Person) (a : Premise) :
    owners a = owners a ∧ ({r with claimedSource := p} : Report).premises = r.premises :=
  ⟨rfl,rfl⟩

-- A temporal index changes the semantic assignment, not just its label.
abbrev Stamped := Bool × Premise
abbrev History := Bool → World
def temporalHolds (a : Stamped) (h : History) : Prop :=
  holds a.2 (h a.1) = true

def across : List Stamped := [(false,.positiveP),(true,.notP)]
def sameTime : List Stamped := [(false,.positiveP),(false,.notP)]
def witnessHistory : History := fun t => ⟨!t,false⟩

theorem across_time_consistent :
    Satisfiable temporalHolds (fun a => a ∈ across) := by
  refine ⟨witnessHistory,?_⟩
  intro a ha
  simp [across] at ha
  rcases ha with he|he <;> subst a <;> rfl

theorem same_time_conflicts :
    Unsatisfiable temporalHolds (fun a => a ∈ sameTime) := by
  rintro ⟨h,hh⟩
  have p := hh (false,Premise.positiveP) (by decide)
  have n := hh (false,Premise.notP) (by decide)
  change (h false).p = true at p
  change (!(h false).p) = true at n
  rw [p] at n
  cases n

theorem forgetting_time_same_premises :
    across.map Prod.snd = sameTime.map Prod.snd := rfl
theorem forgetting_time_can_create_conflict :
    Satisfiable temporalHolds (fun a => a ∈ across) ∧
    unsatisfiable (across.map Prod.snd) :=
  ⟨across_time_consistent,(checkedUnsat_iff _).mp (by decide)⟩

-- A true report about inconsistency is not a causal intervention.
-- Independent interventions can leave other defects untouched.
def repaired (L : List Premise) (a : Premise) : Bool := checkedSat (remove L a)
theorem local_critical_not_global_repair :
    repaired coreP .positiveP = true ∧ repaired full .positiveP = false := by decide

-- Minimal under every strict subset with a supplied omitted member.
theorem minimal_strict_subset_sat {I W : Type} (holds : I → W → Prop)
    (small core : I → Prop) (h : MinimalCore holds core)
    (sub : ∀ a, small a → core a) (omitted : ∃ a, core a ∧ ¬ small a) :
    Satisfiable holds small := by
  obtain ⟨a,ha,hn⟩ := omitted
  apply sat_restrict holds small (Without core a) _ (h.2 a ha)
  intro b hb
  refine ⟨sub b hb,?_⟩
  intro e
  subst b
  exact hn hb

theorem reverse_unsat_monotonicity_fails :
    satisfiable [.positiveP] ∧ unsatisfiable coreP := by
  exact ⟨(checkedSat_iff _).mp (by decide),(checkedUnsat_iff _).mp (by decide)⟩
theorem removal_not_negation :
    fits (remove [.positiveP] .positiveP) ⟨true,false⟩ = true ∧
    fits [.notP] ⟨true,false⟩ = false := by decide

-- Labels may matter to admissibility in a separately specified protocol.
def admissiblePremises (L : List Premise) (owner : Premise → Person) (authorized : Person → Bool) :=
  L.filter (fun a => authorized (owner a))
def onlyFirst (p : Person) : Bool := p == .first
theorem provenance_gate_can_change_scope :
    admissiblePremises coreP owners onlyFirst = [.positiveP] ∧
    admissiblePremises coreP (fun _ => Person.first) onlyFirst = coreP := by decide
theorem provenance_gate_can_change_consistency :
    checkedSat (admissiblePremises coreP owners onlyFirst) = true ∧
    checkedUnsat (admissiblePremises coreP (fun _ => Person.first) onlyFirst) = true := by decide
theorem actual_owner_not_reported_source :
    owners .positiveP = Person.first ∧
    (⟨coreP,.first,.second⟩ : Report).claimedSource = Person.second ∧
    validReport ⟨coreP,.first,.second⟩ = true := by decide

end Madhyamaka.Ch24V15
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V15.sat_restrict
#print axioms Madhyamaka.Ch24V15.unsat_extend
#print axioms Madhyamaka.Ch24V15.minimal_member_critical
#print axioms Madhyamaka.Ch24V15.independent_core_blocks_removal
#print axioms Madhyamaka.Ch24V15.worlds_complete
#print axioms Madhyamaka.Ch24V15.fits_iff
#print axioms Madhyamaka.Ch24V15.checkedSat_iff
#print axioms Madhyamaka.Ch24V15.checkedUnsat_iff
#print axioms Madhyamaka.Ch24V15.remove_membership
#print axioms Madhyamaka.Ch24V15.checkedCore_iff
#print axioms Madhyamaka.Ch24V15.p_core_verified
#print axioms Madhyamaka.Ch24V15.q_core_verified
#print axioms Madhyamaka.Ch24V15.p_core_minimal
#print axioms Madhyamaka.Ch24V15.q_core_minimal
#print axioms Madhyamaka.Ch24V15.distinct_cores
#print axioms Madhyamaka.Ch24V15.full_unsat
#print axioms Madhyamaka.Ch24V15.full_not_minimal
#print axioms Madhyamaka.Ch24V15.remove_any_from_full
#print axioms Madhyamaka.Ch24V15.no_single_removal_repairs
#print axioms Madhyamaka.Ch24V15.remove_one_from_each_repairs
#print axioms Madhyamaka.Ch24V15.p_and_q_consistent
#print axioms Madhyamaka.Ch24V15.p_core_remove_p
#print axioms Madhyamaka.Ch24V15.p_core_remove_notP
#print axioms Madhyamaka.Ch24V15.no_full_individual_critical
#print axioms Madhyamaka.Ch24V15.reporter_change_keeps_validity
#print axioms Madhyamaka.Ch24V15.attribution_change_keeps_validity
#print axioms Madhyamaka.Ch24V15.reporter_change_keeps_minimality
#print axioms Madhyamaka.Ch24V15.false_report_possible
#print axioms Madhyamaka.Ch24V15.same_reporter_different_validity
#print axioms Madhyamaka.Ch24V15.valid_report_different_attribution
#print axioms Madhyamaka.Ch24V15.no_reporter_decoder
#print axioms Madhyamaka.Ch24V15.core_transfers_if_in_scope
#print axioms Madhyamaka.Ch24V15.true_report_other_scope_not_unsat
#print axioms Madhyamaka.Ch24V15.individual_owners_consistent_joint_conflict
#print axioms Madhyamaka.Ch24V15.change_attribution_not_change_actual_owner
#print axioms Madhyamaka.Ch24V15.across_time_consistent
#print axioms Madhyamaka.Ch24V15.same_time_conflicts
#print axioms Madhyamaka.Ch24V15.forgetting_time_same_premises
#print axioms Madhyamaka.Ch24V15.forgetting_time_can_create_conflict
#print axioms Madhyamaka.Ch24V15.local_critical_not_global_repair
#print axioms Madhyamaka.Ch24V15.minimal_strict_subset_sat
#print axioms Madhyamaka.Ch24V15.reverse_unsat_monotonicity_fails
#print axioms Madhyamaka.Ch24V15.removal_not_negation
#print axioms Madhyamaka.Ch24V15.provenance_gate_can_change_scope
#print axioms Madhyamaka.Ch24V15.provenance_gate_can_change_consistency
#print axioms Madhyamaka.Ch24V15.actual_owner_not_reported_source
