import Lean
namespace Madhyamaka.Ch23V17

abbrev State (A : Type) := A → Bool

def onset {A : Type} (pre post : State A) : State A :=
  fun i => !pre i && post i

def persists {A : Type} (pre post : State A) : State A :=
  fun i => pre i && post i

def cleared {A : Type} (pre post : State A) : State A :=
  fun i => pre i && !post i

theorem onsetIff {A : Type} (pre post : State A) (i : A) :
    onset pre post i = true ↔ pre i = false ∧ post i = true := by
  simp [onset]

theorem persistsIff {A : Type} (pre post : State A) (i : A) :
    persists pre post i = true ↔ pre i = true ∧ post i = true := by
  simp [persists]

theorem clearedIff {A : Type} (pre post : State A) (i : A) :
    cleared pre post i = true ↔ pre i = true ∧ post i = false := by
  simp [cleared]

theorem postDecompose {A : Type} (pre post : State A) (i : A) :
    post i = (onset pre post i || persists pre post i) := by
  cases h : pre i <;> cases k : post i <;> simp [onset,persists,h,k]

theorem preDecompose {A : Type} (pre post : State A) (i : A) :
    pre i = (cleared pre post i || persists pre post i) := by
  cases h : pre i <;> cases k : post i <;> simp [cleared,persists,h,k]

theorem onsetNotAlready {A : Type} (pre post : State A) (i : A)
    (h : pre i = true) : onset pre post i = false := by simp [onset,h]

theorem persistNotNew {A : Type} (pre post : State A) (i : A)
    (h : persists pre post i = true) : onset pre post i = false :=
  onsetNotAlready pre post i ((persistsIff pre post i).mp h).1

theorem onsetClearDisjoint {A : Type} (pre post : State A) (i : A) :
    ¬ (onset pre post i = true ∧ cleared pre post i = true) := by
  intro ⟨h,k⟩
  have a := ((onsetIff pre post i).mp h).1
  have b := ((clearedIff pre post i).mp k).1
  exact Bool.noConfusion (a.symm.trans b)

theorem changeIff {A : Type} (pre post : State A) (i : A) :
    pre i ≠ post i ↔ onset pre post i = true ∨ cleared pre post i = true := by
  cases h : pre i <;> cases k : post i <;> simp [onset,cleared,h,k]

theorem noOnsetIff {A : Type} (pre post : State A) :
    (∀ i, onset pre post i = false) ↔ (∀ i, post i = true → pre i = true) := by
  constructor
  · intro h i hpost
    cases hp : pre i
    · have t := h i
      simp [onset,hp,hpost] at t
    · rfl
  · intro h i
    cases hp : pre i <;> cases hq : post i <;> simp_all [onset]

theorem noClearIff {A : Type} (pre post : State A) :
    (∀ i, cleared pre post i = false) ↔ (∀ i, pre i = true → post i = true) := by
  constructor
  · intro h i hpre
    cases hpost : post i
    · have t := h i
      simp [cleared,hpre,hpost] at t
    · rfl
  · intro h i
    cases hp : pre i <;> cases hq : post i <;> simp_all [cleared]

theorem unchangedNoEvents {A : Type} (pre post : State A) (h : pre = post) :
    ∀ i, onset pre post i = false ∧ cleared pre post i = false := by
  subst post
  intro i
  cases h : pre i <;> simp [onset,cleared,h]

theorem noEventsUnchanged {A : Type} (pre post : State A)
    (h : ∀ i, onset pre post i = false ∧ cleared pre post i = false) :
    pre = post := by
  funext i
  have hi := h i
  cases hp : pre i <;> cases hq : post i <;> simp_all [onset,cleared]

def empty : State Bool := fun _ => false
def leftError : State Bool := fun i => !i
def rightError : State Bool := fun i => i
def bothErrors : State Bool := fun _ => true
def anyError (s : State Bool) : Bool := s false || s true
def countErrors (s : State Bool) : Nat :=
  (if s false then 1 else 0) + (if s true then 1 else 0)

theorem absentMayBecome :
    anyError empty = false ∧ anyError leftError = true ∧
    onset empty leftError false = true := by decide

theorem alreadyMayGainDifferent :
    leftError false = true ∧ persists leftError bothErrors false = true ∧
    onset leftError bothErrors true = true := by decide

theorem sameSummaryDifferentOnset :
    anyError leftError = anyError rightError ∧
    onset leftError leftError true ≠ onset leftError rightError true := by decide

theorem sameCountDifferentOnset :
    countErrors leftError = countErrors rightError ∧
    onset leftError rightError true = true ∧ cleared leftError rightError false = true ∧
    onset leftError leftError true = false := by decide

theorem noSummaryDecoder :
    ¬ ∃ f : (Bool × Nat) → (Bool × Nat) → Bool,
      ∀ s t : State Bool,
      f (anyError s,countErrors s) (anyError t,countErrors t) = onset s t true := by
  rintro ⟨f,h⟩
  have h0 := h leftError leftError
  have h1 := h leftError rightError
  change f (true,1) (true,1) = false at h0
  change f (true,1) (true,1) = true at h1
  rw [h0] at h1
  contradiction

-- Memoryless model: states are computed from the condition, not from history.
theorem fixedLawNoChange {C A : Type} (law : C → State A) (c d : C) (h : c = d) :
    ∀ i, onset (law c) (law d) i = false := by
  subst d
  intro i
  exact (unchangedNoEvents _ _ rfl i).1

-- Stateful model: constancy of the input alone is not a fixed-point assumption.
theorem fixedPointNoOnset {C A : Type} (step : C → State A → State A)
    (c : C) (s : State A) (h : step c s = s) :
    ∀ i, onset s (step c s) i = false := by
  intro i
  exact (unchangedNoEvents _ _ h.symm i).1

def flipStep (_ : Bool) (s : State Bool) : State Bool := fun i => !s i

theorem fixedInputCanChange :
    onset empty (flipStep false empty) false = true ∧
    cleared (flipStep false empty) (flipStep false (flipStep false empty)) false = true := by decide

def inputLaw (c : Bool) : State Bool := fun _ => c

theorem changedInputCanCauseOnset :
    onset (inputLaw false) (inputLaw true) false = true := by decide

theorem differentInputNotSufficient :
    onset ((fun _ : Bool => empty) false) ((fun _ : Bool => empty) true) false = false := by decide

theorem relapseAfterClear :
    cleared leftError empty false = true ∧ onset empty leftError false = true := by decide

theorem endpointHistoryHidden :
    leftError false = leftError false ∧
    onset leftError leftError false = false ∧
    cleared leftError empty false = true ∧ onset empty leftError false = true := by decide

-- A changed observation map alone can create an apparent onset.
theorem frameChangeApparentOnset :
    onset leftError leftError true = false ∧
    onset leftError (fun i => leftError (!i)) true = true := by decide

theorem coarseFrameHidesOnset :
    onset leftError bothErrors true = true ∧ anyError leftError = anyError bothErrors := by decide

inductive OnsetVerdict where
  | unknown | confirmed | ruledOut
  deriving DecidableEq, Repr

def inspect (a b : Option Bool) : OnsetVerdict :=
  match a,b with
  | some x,some y => if !x && y then .confirmed else .ruledOut
  | _,_ => .unknown

def view (m : Bool) (s : Bool) : Option Bool := if m then some s else none

def inspectTransition (ma mb : Bool) (a b : Bool) : OnsetVerdict :=
  inspect (view ma a) (view mb b)

theorem confirmedOnsetSound (ma mb a b : Bool)
    (h : inspectTransition ma mb a b = .confirmed) : a = false ∧ b = true := by
  cases ma <;> cases mb <;> cases a <;> cases b <;> simp_all [inspectTransition,inspect,view]

theorem fullOnsetComplete (a b : Bool) :
    inspectTransition true true a b = .confirmed ↔ a = false ∧ b = true := by
  cases a <;> cases b <;> decide

theorem missingNotNegative :
    inspectTransition false true false true = .unknown ∧
    inspectTransition false true true true = .unknown := by decide

theorem noMaskedOnsetDecoder :
    ¬ ∃ f : Option Bool → Option Bool → Bool, ∀ a b,
      f (view false a) (view true b) = (!a && b) := by
  rintro ⟨f,h⟩
  have a := h false true
  have b := h true true
  change f none (some true) = true at a
  change f none (some true) = false at b
  rw [a] at b
  contradiction

structure Internal where
  activeError : Bool
  enabling : Bool
  deriving DecidableEq, Repr

def internalStep (x : Internal) : Internal :=
  ⟨x.activeError || x.enabling,x.enabling⟩

theorem sameCurrentDifferentFuture :
    (⟨false,false⟩ : Internal).activeError = (⟨false,true⟩ : Internal).activeError ∧
    (internalStep ⟨false,false⟩).activeError = false ∧
    (internalStep ⟨false,true⟩).activeError = true := by decide

theorem absorbingConditional (x : Internal) (h : x = ⟨false,false⟩) :
    internalStep x = x := by rw [h]; rfl

def hiddenPulse (t : Bool) : Internal :=
  ⟨false,t⟩

theorem equalErrorNotEqualInternal :
    (hiddenPulse false).activeError = (hiddenPulse true).activeError ∧
    hiddenPulse false ≠ hiddenPulse true := by decide

def qualifies (n : Nat) : Bool := n != 0

theorem samePresenceDifferentIntensity :
    qualifies 1 = qualifies 2 ∧ (1 : Nat) < 2 := by decide

def onsetWithin (first mid last : Bool) : Bool :=
  (!first && mid) || (!mid && last)

theorem hiddenIntervalOnset :
    onsetWithin false false false = false ∧
    onsetWithin false true false = true := by decide

theorem noEndpointHistoryDecoder :
    ¬ ∃ f : Bool → Bool → Bool, ∀ first mid last,
      f first last = onsetWithin first mid last := by
  rintro ⟨f,h⟩
  have a := h false false false
  have b := h false true false
  change f false false = false at a
  change f false false = true at b
  rw [a] at b
  contradiction

#eval Lean.versionString
#print axioms onsetIff
#print axioms persistsIff
#print axioms clearedIff
#print axioms postDecompose
#print axioms preDecompose
#print axioms onsetNotAlready
#print axioms persistNotNew
#print axioms onsetClearDisjoint
#print axioms changeIff
#print axioms noOnsetIff
#print axioms noClearIff
#print axioms unchangedNoEvents
#print axioms noEventsUnchanged
#print axioms absentMayBecome
#print axioms alreadyMayGainDifferent
#print axioms sameSummaryDifferentOnset
#print axioms sameCountDifferentOnset
#print axioms noSummaryDecoder
#print axioms fixedLawNoChange
#print axioms fixedPointNoOnset
#print axioms fixedInputCanChange
#print axioms changedInputCanCauseOnset
#print axioms differentInputNotSufficient
#print axioms relapseAfterClear
#print axioms endpointHistoryHidden
#print axioms frameChangeApparentOnset
#print axioms coarseFrameHidesOnset
#print axioms confirmedOnsetSound
#print axioms fullOnsetComplete
#print axioms missingNotNegative
#print axioms noMaskedOnsetDecoder
#print axioms sameCurrentDifferentFuture
#print axioms absorbingConditional
#print axioms equalErrorNotEqualInternal
#print axioms samePresenceDifferentIntensity
#print axioms hiddenIntervalOnset
#print axioms noEndpointHistoryDecoder
end Madhyamaka.Ch23V17
