import Lean
namespace Ch23V11

inductive Verdict where
  | low | tie | high
  deriving DecidableEq, Repr

def classify (x t : Int) : Verdict :=
  if x < t then .low else if t < x then .high else .tie

theorem lowIff (x t : Int) : classify x t = .low ↔ x < t := by
  unfold classify
  by_cases h : x < t <;> by_cases k : t < x <;> simp [h,k]

theorem highIff (x t : Int) : classify x t = .high ↔ t < x := by
  unfold classify
  by_cases h : x < t <;> by_cases k : t < x <;> simp [h,k] <;> omega

theorem tieIff (x t : Int) : classify x t = .tie ↔ x = t := by
  unfold classify
  by_cases h : x < t <;> by_cases k : t < x <;> simp [h,k] <;> omega

theorem exclusive (x t : Int) :
    ¬ (classify x t = .low ∧ classify x t = .high) := by
  rw [lowIff,highIff]
  omega

theorem neitherStrictIff (x t : Int) :
    (¬ x < t ∧ ¬ t < x) ↔ x = t := by omega

theorem translation (x t c : Int) : classify (x+c) (t+c) = classify x t := by
  unfold classify
  by_cases h : x < t <;> by_cases k : t < x
  all_goals
    have h' : (x+c < t+c) ↔ x < t := by omega
    have k' : (t+c < x+c) ↔ t < x := by omega
    simp [h',k',h,k]

theorem gapFactor (x t : Int) : classify x t = classify (x-t) 0 := by
  have h := translation x t (-t)
  have z : t + -t = 0 := by omega
  simpa [Int.sub_eq_add_neg, z] using h.symm

theorem gapNotCoordinates :
    (1 : Int) - 0 = 2 - 1 ∧ ((1 : Int), (0 : Int)) ≠ (2,1) := by decide

theorem classifySameDifferentGaps :
    classify 1 0 = classify 2 0 ∧ (1 : Int) - 0 ≠ 2 - 0 := by decide

theorem fixedTargetReversal : classify 1 0 = .high ∧ classify 1 2 = .low := by decide

theorem fixedStandardReversal : classify 2 1 = .high ∧ classify 0 1 = .low := by decide

theorem noGlobalTargetLabel :
    ¬ ∃ f : Int → Verdict, ∀ x t, classify x t = f x := by
  rintro ⟨f,h⟩
  have e : classify 1 0 = classify 1 2 := (h 1 0).trans (h 1 2).symm
  contradiction

theorem fixedStandardLabel (t : Int) :
    ∃ f : Int → Verdict, ∀ x, classify x t = f x :=
  ⟨fun x => classify x t, fun _ => rfl⟩

theorem reuseAtTargetIff (x t u : Int) :
    classify x t = classify x u ↔
    (x < t ↔ x < u) ∧ (t < x ↔ u < x) := by
  constructor
  · intro h
    constructor
    · rw [← lowIff x t, ← lowIff x u, h]
    · rw [← highIff x t, ← highIff x u, h]
  · rintro ⟨h,k⟩
    unfold classify
    by_cases a : x < t <;> by_cases b : t < x
    all_goals
      have a' : (x < u) = (x < t) := propext h.symm
      have b' : (u < x) = (t < x) := propext k.symm
      simp [a',b',a,b]

-- Sufficient transfer condition for a specified comparison, not global necessity.
theorem transferIncreasing (f : Int → Int)
    (strict : ∀ a b, a < b ↔ f a < f b) (x t : Int) :
    classify (f x) (f t) = classify x t := by
  unfold classify
  simp only [← strict x t, ← strict t x]

structure Frame where
  target : Int
  standard : Int
  deriving DecidableEq, Repr

def result (f : Frame) : Verdict := classify f.target f.standard

def receive (window : Bool) (f : Frame) : Option Verdict :=
  if window then some (result f) else none

theorem missingNotTie : receive false ⟨1,1⟩ ≠ receive true ⟨1,1⟩ := by decide

theorem missingCompatibleWithBoth :
    receive false ⟨1,0⟩ = receive false ⟨1,2⟩ ∧
    result ⟨1,0⟩ ≠ result ⟨1,2⟩ := by decide

structure Change where
  before : Frame
  after : Frame
  deriving DecidableEq, Repr

def report (c : Change) : Verdict × Verdict := (result c.before, result c.after)

def targetChanged (c : Change) : Prop := c.before.target ≠ c.after.target
def standardChanged (c : Change) : Prop := c.before.standard ≠ c.after.standard

def byStandard : Change := ⟨⟨2,1⟩,⟨2,3⟩⟩
def byTarget : Change := ⟨⟨2,1⟩,⟨0,1⟩⟩

theorem identicalReports : report byStandard = report byTarget := by decide

theorem changedConditionNotIdentified :
    ¬ targetChanged byStandard ∧ standardChanged byStandard ∧
    targetChanged byTarget ∧ ¬ standardChanged byTarget := by
  unfold targetChanged standardChanged byStandard byTarget
  decide

theorem noCauseDecoder :
    ¬ ∃ d : Verdict × Verdict → Prop, ∀ c, d (report c) ↔ targetChanged c := by
  rintro ⟨d,h⟩
  have hS := (changedConditionNotIdentified).1
  have hT := (changedConditionNotIdentified).2.2.1
  have hp := (h byTarget).mpr hT
  rw [← identicalReports] at hp
  exact hS ((h byStandard).mp hp)

theorem sameReportWithTargetChange :
    let c : Change := ⟨⟨2,1⟩,⟨3,1⟩⟩
    result c.before = result c.after ∧ targetChanged c := by
  unfold targetChanged
  decide

-- Observing the actual coordinate at both times yields a sufficient test.
def targetPair (c : Change) : Int × Int := (c.before.target,c.after.target)

theorem recoverTargetChange (c : Change) :
    targetChanged c ↔ (targetPair c).1 ≠ (targetPair c).2 := Iff.rfl

theorem extraTargetObservationsSeparate :
    targetPair byStandard ≠ targetPair byTarget := by decide

-- Restoration of the present coordinate is not restoration of the history.
def changeStandard (t : Int) (s : Frame × List Int) : Frame × List Int :=
  (⟨s.1.target,t⟩,s.2 ++ [t])

theorem restorePresent :
    (changeStandard 1 (changeStandard 3 (⟨2,1⟩,[]))).1 = ⟨2,1⟩ := rfl

theorem restoreNotHistory :
    changeStandard 1 (changeStandard 3 (⟨2,1⟩,[])) ≠ (⟨2,1⟩,[]) := by decide

theorem nonSurjectiveStandardChange (t : Int) :
    ¬ Function.Surjective (changeStandard t) := by
  intro h
  obtain ⟨s, e⟩ := h (⟨0,0⟩,[])
  have j := congrArg Prod.snd e
  simp [changeStandard] at j


inductive PartialResult where
  | missing | outside | known (v : Verdict)
  deriving DecidableEq, Repr

def scopedReceive (window applicable : Bool) (f : Frame) : PartialResult :=
  if window then
    if applicable then .known (result f) else .outside
  else .missing

theorem scopeDistinctions :
    scopedReceive false true ⟨1,1⟩ ≠ scopedReceive true false ⟨1,1⟩ ∧
    scopedReceive true false ⟨1,1⟩ ≠ scopedReceive true true ⟨1,1⟩ ∧
    scopedReceive false true ⟨1,1⟩ ≠ scopedReceive true true ⟨1,1⟩ := by decide

theorem knownOnlyWithScope (w a : Bool) (f : Frame) (v : Verdict) :
    scopedReceive w a f = .known v ↔ w = true ∧ a = true ∧ result f = v := by
  cases w <;> cases a <;> simp [scopedReceive]

theorem noScopeDecoder :
    ¬ ∃ d : PartialResult → Verdict, ∀ w a f, d (scopedReceive w a f) = result f := by
  rintro ⟨d,h⟩
  have x := h true false ⟨1,0⟩
  have y := h true false ⟨1,2⟩
  have e : result ⟨1,0⟩ = result ⟨1,2⟩ := x.symm.trans y
  contradiction

end Ch23V11
#eval Lean.versionString
#print axioms Ch23V11.lowIff
#print axioms Ch23V11.highIff
#print axioms Ch23V11.tieIff
#print axioms Ch23V11.exclusive
#print axioms Ch23V11.neitherStrictIff
#print axioms Ch23V11.translation
#print axioms Ch23V11.gapFactor
#print axioms Ch23V11.gapNotCoordinates
#print axioms Ch23V11.classifySameDifferentGaps
#print axioms Ch23V11.fixedTargetReversal
#print axioms Ch23V11.fixedStandardReversal
#print axioms Ch23V11.noGlobalTargetLabel
#print axioms Ch23V11.fixedStandardLabel
#print axioms Ch23V11.reuseAtTargetIff
#print axioms Ch23V11.transferIncreasing
#print axioms Ch23V11.missingNotTie
#print axioms Ch23V11.missingCompatibleWithBoth
#print axioms Ch23V11.identicalReports
#print axioms Ch23V11.changedConditionNotIdentified
#print axioms Ch23V11.noCauseDecoder
#print axioms Ch23V11.sameReportWithTargetChange
#print axioms Ch23V11.recoverTargetChange
#print axioms Ch23V11.extraTargetObservationsSeparate
#print axioms Ch23V11.restorePresent
#print axioms Ch23V11.restoreNotHistory
#print axioms Ch23V11.nonSurjectiveStandardChange
#print axioms Ch23V11.scopeDistinctions
#print axioms Ch23V11.knownOnlyWithScope
#print axioms Ch23V11.noScopeDecoder
