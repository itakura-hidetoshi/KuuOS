/- MMK 18.9: toy evidence routes, not a model of realization. -/
namespace MMK.Ch18V09

structure Reading where
  target : Nat
  revision : Nat
  value : Bool

inductive Route where
  | repeatedReport | inspectedRecord

def independentlyChecked : Route → Bool
  | .repeatedReport => false
  | .inspectedRecord => true

structure Trace where
  promptedByTeaching : Bool
  claim : Reading
  evidence : Option (Reading × Route)

inductive Result where
  | hold | matches | mismatch

def check (t : Trace) : Result :=
  match t.evidence with
  | none => .hold
  | some (r, route) =>
    if independentlyChecked route && (r.target == t.claim.target) &&
        (r.revision == t.claim.revision) then
      if r.value == t.claim.value then .matches else .mismatch
    else .hold

def sample : Reading := ⟨17, 3, true⟩

theorem teaching_alone_holds : check ⟨true, sample, none⟩ = .hold := rfl

theorem echoed_report_holds (r : Reading) :
    check ⟨true, r, some (r, .repeatedReport)⟩ = .hold := rfl

theorem teaching_can_prompt_check :
    check ⟨true, sample, some (sample, .inspectedRecord)⟩ = .matches := rfl

theorem version_mismatch_holds :
    check ⟨true, sample, some (⟨17, 4, true⟩, .inspectedRecord)⟩ = .hold := rfl

theorem same_scope_opposes :
    check ⟨true, sample, some (⟨17, 3, false⟩, .inspectedRecord)⟩ = .mismatch := rfl

def worldValue : Bool := false

theorem match_without_truth :
    check ⟨true, sample, some (sample, .inspectedRecord)⟩ = .matches ∧
      sample.value ≠ worldValue := ⟨rfl, by decide⟩

#print axioms teaching_alone_holds
#print axioms echoed_report_holds
#print axioms teaching_can_prompt_check
#print axioms version_mismatch_holds
#print axioms same_scope_opposes
#print axioms match_without_truth

structure Observation where
  reading : Reading
  observer : Nat
  origin : Nat
  methodSuitable : Bool

structure VersionLink where
  target : Nat
  left : Nat
  right : Nat

def compare (a b : Observation) (link : Option VersionLink) : Result :=
  let x := a.reading
  let y := b.reading
  let linked := match link with
    | none => false
    | some l => (l.target == x.target) && (l.left == x.revision) && (l.right == y.revision)
  if (x.target == y.target) && ((x.revision == y.revision) || linked) &&
      !(a.origin == b.origin) && a.methodSuitable && b.methodSuitable then
    if x.value == y.value then .matches else .mismatch
  else .hold

def obsA : Observation := ⟨sample, 1, 10, true⟩
def obsB : Observation := ⟨sample, 2, 20, true⟩

theorem independent_origins_can_share_error :
    obsA.origin ≠ obsB.origin ∧ compare obsA obsB none = .matches ∧
    obsA.reading.value ≠ worldValue ∧ obsB.reading.value ≠ worldValue :=
  ⟨by decide, rfl, by decide, by decide⟩

theorem different_reporters_same_origin_holds :
    compare obsA { obsB with origin := 10 } none = .hold := rfl

theorem scoped_revision_link_allows_comparison :
    compare obsA { obsB with reading := ⟨17, 4, true⟩ } (some ⟨17, 3, 4⟩) = .matches := rfl

theorem same_class_different_target_holds :
    compare obsA { obsB with reading := ⟨18, 3, true⟩ } none = .hold := rfl

theorem unsuitable_method_holds :
    compare obsA { obsB with methodSuitable := false } none = .hold := rfl

#print axioms independent_origins_can_share_error
#print axioms different_reporters_same_origin_holds
#print axioms scoped_revision_link_allows_comparison
#print axioms same_class_different_target_holds
#print axioms unsuitable_method_holds
end MMK.Ch18V09
