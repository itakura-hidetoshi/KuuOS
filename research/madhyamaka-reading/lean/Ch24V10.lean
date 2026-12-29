import Lean
namespace Madhyamaka.Ch24V10

-- Abstract implication chains. Teaching and attaining remain different.
theorem negative_chain (C T U N : Prop)
    (a : ¬ C → ¬ T) (b : ¬ T → ¬ U) (c : ¬ U → ¬ N) :
    ¬ C → ¬ N := fun nc => c (b (a nc))
theorem chain_without_middle_not_enough :
    ∃ C T U N : Prop, (¬ C → ¬ T) ∧ (¬ U → ¬ N) ∧ ¬ C ∧ N := by
  exact ⟨False, False, True, True, fun _ t => t, fun h _ => h True.intro, fun x => x, True.intro⟩
theorem necessary_not_sufficient :
    ∃ C T : Prop, (¬ C → ¬ T) ∧ C ∧ ¬ T := by
  exact ⟨True,False,fun _ t => t,True.intro,fun h => h⟩
theorem negative_chain_two (C U N : Prop) (a : ¬ C → ¬ U) (b : ¬ U → ¬ N) :
    ¬ C → ¬ N := fun nc => b (a nc)

-- A finite route protocol, NOT definitions of saṃvṛti, paramārtha or nirvāṇa.
structure Route where
  available : Bool
  used : Bool
  fit : Bool
  deriving DecidableEq, Repr

def successful (r : Route) : Bool := r.available && r.used && r.fit

theorem success_requires_available (r : Route) (h : successful r = true) :
    r.available = true := by
  cases r with | mk a b c => cases a <;> cases b <;> cases c <;> simp_all [successful]
theorem success_requires_use (r : Route) (h : successful r = true) :
    r.used = true := by
  cases r with | mk a b c => cases a <;> cases b <;> cases c <;> simp_all [successful]
theorem success_requires_fit (r : Route) (h : successful r = true) :
    r.fit = true := by
  cases r with | mk a b c => cases a <;> cases b <;> cases c <;> simp_all [successful]
theorem success_iff (r : Route) :
    successful r = true ↔ r.available = true ∧ r.used = true ∧ r.fit = true := by
  cases r with | mk a b c => cases a <;> cases b <;> cases c <;> simp [successful]

structure Process where
  a : Route
  b : Route
  receipt : Bool
  studied : Bool
  priorOther : Bool -- prior learning or other unobserved route, not metaphysical direct access
  practice : Bool
  deriving DecidableEq, Repr

def medium (p : Process) : Bool := p.a.available || p.b.available
def taught (p : Process) : Bool := successful p.a || successful p.b
def received (p : Process) : Bool := taught p && p.receipt
def attained (p : Process) : Bool := (received p && p.studied) || p.priorOther
def goal (p : Process) : Bool := attained p && p.practice

theorem taught_iff_routes (p : Process) :
    taught p = true ↔ successful p.a = true ∨ successful p.b = true := by
  simp [taught]
theorem taught_requires_medium (p : Process) (h : taught p = true) : medium p = true := by
  rcases (taught_iff_routes p).1 h with h1|h2
  · simp [medium,success_requires_available _ h1]
  · simp [medium,success_requires_available _ h2]
theorem no_medium_no_teaching (p : Process) (h : medium p = false) : taught p = false := by
  cases ht : taught p
  · rfl
  · have e := taught_requires_medium p ht
    rw [h] at e
    contradiction
theorem received_requires_teaching (p : Process) (h : received p = true) : taught p = true := by
  have e : taught p = true ∧ p.receipt = true := by simpa [received] using h
  exact e.1
theorem received_requires_receipt (p : Process) (h : received p = true) : p.receipt = true := by
  have e : taught p = true ∧ p.receipt = true := by simpa [received] using h
  exact e.2
theorem attained_via_branch (p : Process) :
    attained p = true ↔ (received p = true ∧ p.studied = true) ∨ p.priorOther = true := by
  simp [attained]
theorem attained_requires_receipt_without_other (p : Process) (o : p.priorOther = false)
    (h : attained p = true) : received p = true := by
  rcases (attained_via_branch p).1 h with e|e
  · exact e.1
  · rw [o] at e; contradiction
theorem attained_requires_study_without_other (p : Process) (o : p.priorOther = false)
    (h : attained p = true) : p.studied = true := by
  rcases (attained_via_branch p).1 h with e|e
  · exact e.2
  · rw [o] at e; contradiction
theorem goal_requires_attainment (p : Process) (h : goal p = true) : attained p = true := by
  have e : attained p = true ∧ p.practice = true := by simpa [goal] using h
  exact e.1
theorem goal_requires_practice (p : Process) (h : goal p = true) : p.practice = true := by
  have e : attained p = true ∧ p.practice = true := by simpa [goal] using h
  exact e.2
theorem goal_chain_without_other (p : Process) (o : p.priorOther = false)
    (h : goal p = true) : medium p = true ∧ taught p = true ∧ received p = true ∧ attained p = true := by
  have u := goal_requires_attainment p h
  have r := attained_requires_receipt_without_other p o u
  have t := received_requires_teaching p r
  exact ⟨taught_requires_medium p t,t,r,u⟩
theorem no_attainment_no_goal (p : Process) (h : attained p = false) :
    goal p = false := by simp [goal,h]
theorem no_teach_no_attain_without_other (p : Process) (h : taught p = false)
    (o : p.priorOther = false) : attained p = false := by simp [attained,received,h,o]
theorem no_medium_no_goal_without_other (p : Process) (h : medium p = false)
    (o : p.priorOther = false) : goal p = false :=
  no_attainment_no_goal p (no_teach_no_attain_without_other p (no_medium_no_teaching p h) o)

def missing : Route := ⟨false,false,false⟩
def unused : Route := ⟨true,false,true⟩
def wrong : Route := ⟨true,true,false⟩
def good : Route := ⟨true,true,true⟩
def noTeach : Process := ⟨unused,wrong,true,true,false,true⟩
def noReceive : Process := ⟨good,missing,false,true,false,true⟩
def noStudy : Process := ⟨good,missing,true,false,false,true⟩
def noPractice : Process := ⟨good,missing,true,true,false,false⟩
def allSteps : Process := ⟨good,missing,true,true,false,true⟩
def alternativeMedium : Process := ⟨missing,good,true,true,false,true⟩
def priorLearning : Process := ⟨missing,missing,false,false,true,true⟩
def noPrior : Process := ⟨missing,missing,false,false,false,true⟩
theorem available_not_enough : medium noTeach = true ∧ taught noTeach = false := by decide
theorem taught_not_receipt : taught noReceive = true ∧ received noReceive = false := by decide
theorem received_not_attainment : received noStudy = true ∧ attained noStudy = false := by decide
theorem attained_not_goal : attained noPractice = true ∧ goal noPractice = false := by decide
theorem all_steps_goal : goal allSteps = true := by decide
theorem no_specific_medium_other_works :
    successful alternativeMedium.a = false ∧ taught alternativeMedium = true ∧ goal alternativeMedium = true := by decide
theorem prior_route_counterexample :
    taught priorLearning = false ∧ attained priorLearning = true ∧ goal priorLearning = true := by decide
theorem no_current_medium_same_diff_attainment :
    medium priorLearning = medium noPrior ∧ attained priorLearning ≠ attained noPrior := by decide
theorem no_attainment_decoder_medium :
    ¬ ∃ f : Bool → Bool, ∀ p, f (medium p) = attained p := by
  intro ⟨f,h⟩
  exact no_current_medium_same_diff_attainment.2 ((h priorLearning).symm.trans (h noPrior))
theorem same_taught_diff_attain :
    taught noStudy = taught allSteps ∧ attained noStudy ≠ attained allSteps := by decide
theorem no_attained_decoder_taught :
    ¬ ∃ f : Bool → Bool, ∀ p, f (taught p) = attained p := by
  intro ⟨f,h⟩
  exact same_taught_diff_attain.2 ((h noStudy).symm.trans (h allSteps))
theorem same_attainment_diff_goal :
    attained noPractice = attained allSteps ∧ goal noPractice ≠ goal allSteps := by decide
theorem no_goal_decoder_attained :
    ¬ ∃ f : Bool → Bool, ∀ p, f (attained p) = goal p := by
  intro ⟨f,h⟩
  exact same_attainment_diff_goal.2 ((h noPractice).symm.trans (h allSteps))

-- An evidence witness is not itself the process or authority.
structure Record where
  process : Process
  seen : Bool
  authorized : Bool

def report (r : Record) : Option Bool := if r.seen then some (goal r.process) else none
def permit (r : Record) : Bool := r.seen && goal r.process && r.authorized
theorem report_when_seen (r : Record) (h : r.seen = true) :
    report r = some (goal r.process) := by simp [report,h]
theorem no_report_missing (r : Record) (h : r.seen = false) : report r = none := by simp [report,h]
theorem positive_report_sound (r : Record) (h : report r = some true) : goal r.process = true := by
  cases r with | mk p s a => cases s <;> simp_all [report]
def observedGoal : Record := ⟨allSteps,true,true⟩
def hiddenGoal : Record := ⟨allSteps,false,true⟩
def hiddenFailure : Record := ⟨noPrior,false,true⟩
def noAuthority : Record := ⟨allSteps,true,false⟩
theorem missing_not_failure : report hiddenGoal = none ∧ goal hiddenGoal.process = true := by decide
theorem missing_ambiguity : report hiddenGoal = report hiddenFailure ∧ goal hiddenGoal.process ≠ goal hiddenFailure.process := by decide
theorem no_goal_decoder_report :
    ¬ ∃ f : Option Bool → Bool, ∀ r, f (report r) = goal r.process := by
  intro ⟨f,h⟩
  exact missing_ambiguity.2 ((h hiddenGoal).symm.trans (h hiddenFailure))
theorem same_report_not_authority :
    report observedGoal = report noAuthority ∧ permit observedGoal ≠ permit noAuthority := by decide
theorem withdrawal_keeps_process :
    hiddenGoal.process = observedGoal.process ∧ report hiddenGoal ≠ report observedGoal := by decide

-- A prior branch can itself be backed by a previous conventional route.
def connectPrior (now old : Process) : Process := { now with priorOther := attained old }
theorem prior_route_support (now old : Process) (closedOld : old.priorOther = false)
    (h : attained (connectPrior now old) = true) :
    taught now = true ∨ taught old = true := by
  rcases (attained_via_branch (connectPrior now old)).1 h with cur|prev
  · exact Or.inl (received_requires_teaching _ cur.1)
  · exact Or.inr (received_requires_teaching old
      (attained_requires_receipt_without_other old closedOld prev))
theorem prior_goal_support (now old : Process) (closedOld : old.priorOther = false)
    (h : goal (connectPrior now old) = true) :
    taught now = true ∨ taught old = true :=
  prior_route_support now old closedOld (goal_requires_attainment _ h)
theorem prior_goal_medium (now old : Process) (closedOld : old.priorOther = false)
    (h : goal (connectPrior now old) = true) :
    medium now = true ∨ medium old = true := by
  rcases prior_goal_support now old closedOld h with c|d
  · exact Or.inl (taught_requires_medium now c)
  · exact Or.inr (taught_requires_medium old d)
theorem prior_closed_witness :
    goal (connectPrior noPrior allSteps) = true ∧ taught noPrior = false ∧ taught allSteps = true := by decide
theorem no_either_teaching_no_goal (now old : Process) (closedOld : old.priorOther = false)
    (nc : taught now = false) (oc : taught old = false) :
    goal (connectPrior now old) = false := by
  cases h : goal (connectPrior now old)
  · rfl
  · rcases prior_goal_support now old closedOld h with c|d
    · rw [nc] at c; contradiction
    · rw [oc] at d; contradiction

#eval Lean.versionString
#print axioms negative_chain
#print axioms chain_without_middle_not_enough
#print axioms necessary_not_sufficient
#print axioms negative_chain_two
#print axioms success_requires_available
#print axioms success_requires_use
#print axioms success_requires_fit
#print axioms success_iff
#print axioms taught_iff_routes
#print axioms taught_requires_medium
#print axioms no_medium_no_teaching
#print axioms received_requires_teaching
#print axioms received_requires_receipt
#print axioms attained_via_branch
#print axioms attained_requires_receipt_without_other
#print axioms attained_requires_study_without_other
#print axioms goal_requires_attainment
#print axioms goal_requires_practice
#print axioms goal_chain_without_other
#print axioms no_attainment_no_goal
#print axioms no_teach_no_attain_without_other
#print axioms no_medium_no_goal_without_other
#print axioms available_not_enough
#print axioms taught_not_receipt
#print axioms received_not_attainment
#print axioms attained_not_goal
#print axioms all_steps_goal
#print axioms no_specific_medium_other_works
#print axioms prior_route_counterexample
#print axioms no_current_medium_same_diff_attainment
#print axioms no_attainment_decoder_medium
#print axioms same_taught_diff_attain
#print axioms no_attained_decoder_taught
#print axioms same_attainment_diff_goal
#print axioms no_goal_decoder_attained
#print axioms report_when_seen
#print axioms no_report_missing
#print axioms positive_report_sound
#print axioms missing_not_failure
#print axioms missing_ambiguity
#print axioms no_goal_decoder_report
#print axioms same_report_not_authority
#print axioms withdrawal_keeps_process
#print axioms prior_route_support
#print axioms prior_goal_support
#print axioms prior_goal_medium
#print axioms prior_closed_witness
#print axioms no_either_teaching_no_goal
end Madhyamaka.Ch24V10
