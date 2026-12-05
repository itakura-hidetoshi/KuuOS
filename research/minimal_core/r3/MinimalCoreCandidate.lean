import Mathlib

/-!
Independent formal candidate for the abstract single-cycle effectful path.
NOT elaborated or kernel-checked in the current environment.
Not a proof of the Python reference monitor or of the original KuuOS runtime.
Restricted Wa routes are collapsed here; actual digest, authorization,
cryptographic, concurrency, and persistence semantics remain obligations.
-/
namespace KuuOSMinimalCoreCandidate

inductive WaRoute where
  | endorse | restricted
  deriving DecidableEq, Repr

inductive Observation where
  | matched | divergent | inconclusive | conflicted
  deriving DecidableEq, Repr

inductive Verdict where
  | passed | failed | indeterminate
  deriving DecidableEq, Repr

inductive LearningKind where
  | reinforcement | repair | reobservation | hold
  deriving DecidableEq, Repr

structure Evidence where
  independent : Bool
  sufficient : Bool
  provenanceIntact : Bool
  reproducible : Bool
  criterionCovered : Bool
  unresolvedConflict : Bool
  satisfied : Bool
  falsifier : Bool
  deriving DecidableEq, Repr

def directional : Observation → Bool
  | .matched | .divergent => true
  | .inconclusive | .conflicted => false

def admissible (o : Observation) (e : Evidence) : Bool :=
  directional o && e.independent && e.sufficient && e.provenanceIntact &&
    e.reproducible && e.criterionCovered && !e.unresolvedConflict

def adjudicate (o : Observation) (e : Evidence) : Verdict :=
  if admissible o e then
    if o = .matched ∧ e.satisfied = true ∧ e.falsifier = false then
      .passed
    else .failed
  else .indeterminate

def compatible : Verdict → LearningKind → Prop
  | .passed, k => k = .reinforcement ∨ k = .hold
  | .failed, k => k = .repair ∨ k = .hold
  | .indeterminate, k => k = .reobservation ∨ k = .hold

inductive Phase where
  | free | decision | plural
  | wa (r : WaRoute) | replan (r : WaRoute) | plan (r : WaRoute)
  | reserved | effect
  | observed (o : Observation)
  | verified (v : Verdict)
  | staged (v : Verdict) (k : LearningKind)
  deriving DecidableEq, Repr

-- No arbitrary phase transition; rules generate the legal relation.
-- A Wa route is an abstract input, not proof that the runtime gate is sound.
inductive Edge : Phase → Phase → Prop where
  | decide : Edge .free .decision
  | pluralize : Edge .decision .plural
  | wa (r : WaRoute) : Edge .plural (.wa r)
  | replanEndorsed : Edge (.wa .endorse) (.replan .endorse)
  | replanRestricted : Edge (.wa .restricted) (.replan .restricted)
  | planEndorsed : Edge (.replan .endorse) (.plan .endorse)
  | planRestricted : Edge (.replan .restricted) (.plan .restricted)
  | reserve : Edge (.plan .endorse) .reserved
  | observeEffect : Edge .reserved .effect
  | observe (o : Observation) : Edge .effect (.observed o)
  | verify (o : Observation) (e : Evidence) :
      Edge (.observed o) (.verified (adjudicate o e))
  | stage (v : Verdict) (k : LearningKind) (hk : compatible v k) :
      Edge (.verified v) (.staged v k)

def afterEndorse : Phase → Prop
  | .replan .endorse | .plan .endorse | .reserved | .effect
  | .observed _ | .verified _ | .staged _ _ => True
  | _ => False

def rank : Phase → Nat
  | .free => 0
  | .decision => 1
  | .plural => 2
  | .wa _ => 3
  | .replan _ => 4
  | .plan _ => 5
  | .reserved => 6
  | .effect => 7
  | .observed _ => 8
  | .verified _ => 9
  | .staged _ _ => 10

-- Local consequences of the concrete transition constructors.
theorem noDecisionPlan (r : WaRoute) : ¬ Edge .decision (.plan r) := by
  intro h
  cases h

theorem noRestrictedReservation : ¬ Edge (.plan .restricted) .reserved := by
  intro h
  cases h

theorem reserveRequiresEndorsedPlan {p : Phase} (h : Edge p .reserved) :
    p = .plan .endorse := by
  cases h
  rfl

theorem recordedEffectRequiresReservation {p : Phase} (h : Edge p .effect) :
    p = .reserved := by
  cases h
  rfl

theorem edgeRankStrict {p q : Phase} (h : Edge p q) : rank p < rank q := by
  cases h <;> decide

theorem edgeNeedsWa {p q : Phase} (h : Edge p q) :
    afterEndorse q → afterEndorse p ∨ p = .wa .endorse := by
  cases h <;> simp [afterEndorse]

-- Histories are generated only by extending the existing trace.
inductive ValidTrace : List Phase → Phase → Prop where
  | start : ValidTrace [.free] .free
  | extend {xs : List Phase} {p q : Phase} :
      ValidTrace xs p → Edge p q → ValidTrace (xs ++ [q]) q

theorem traceTipMem {xs : List Phase} {p : Phase} (h : ValidTrace xs p) :
    p ∈ xs := by
  cases h <;> simp

-- Global path property: not merely a predicate assumed on a receipt.
theorem traceNeedsEndorsedWa {xs : List Phase} {p : Phase}
    (h : ValidTrace xs p) : afterEndorse p → Phase.wa .endorse ∈ xs := by
  induction h with
  | start => simp [afterEndorse]
  | @extend xs p q htrace hedge ih =>
      intro hq
      apply List.mem_append.mpr
      left
      rcases edgeNeedsWa hedge hq with hp | hp
      · exact ih hp
      · have hm := traceTipMem htrace
        rw [hp] at hm
        exact hm

theorem reservationTraceContainsWa {xs : List Phase}
    (h : ValidTrace xs .reserved) : Phase.wa .endorse ∈ xs :=
  traceNeedsEndorsedWa h (by trivial)

-- Verification and learning remain explicitly distinct.
theorem passedRequiresAdmissible (o : Observation) (e : Evidence)
    (h : adjudicate o e = .passed) : admissible o e = true := by
  cases ha : admissible o e <;> simp_all [adjudicate]

theorem failedCannotReinforce : ¬ compatible .failed .reinforcement := by
  simp [compatible]

theorem stagedHasNoNextEdge (v : Verdict) (k : LearningKind) (q : Phase) :
    ¬ Edge (.staged v k) q := by
  intro h
  cases h

end KuuOSMinimalCoreCandidate
