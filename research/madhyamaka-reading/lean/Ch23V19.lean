import Lean
namespace Madhyamaka.Ch23V19
-- A scoped toy model, not a definition of intrinsic existence.
def Onset (pre post : Bool) : Prop := pre = false ∧ post = true
def Persists (pre post : Bool) : Prop := pre = true ∧ post = true
def Cleared (pre post : Bool) : Prop := pre = true ∧ post = false

theorem onsetPresent {a b : Bool} (h : Onset a b) : b = true := h.2
theorem onsetNotPreviouslyPresent {a b : Bool} (h : Onset a b) : a = false := h.1
theorem persistentNotOnset {a b : Bool} (h : Persists a b) : ¬ Onset a b := by
  intro g
  rw [h.1] at g
  exact Bool.noConfusion g.1
theorem noOnsetNotNoPresent : ¬ Onset true true ∧ true = true := by simp [Onset]
theorem absentNotCleared : ¬ Cleared false false := by simp [Cleared]
theorem absentCouldBeCleared : Cleared true false := by simp [Cleared]
theorem noOnsetCases (a b : Bool) : ¬ Onset a b ↔ a = true ∨ b = false := by
  cases a <;> cases b <;> simp [Onset]
theorem presentCases (a b : Bool) : b = true ↔ Onset a b ∨ Persists a b := by
  cases a <;> cases b <;> simp [Onset, Persists]

structure Conditions where
  recipient : Bool
  trigger : Bool
  permission : Bool
  deriving DecidableEq

def enabled (c : Conditions) : Bool := c.recipient && c.trigger && c.permission
def next (c : Conditions) (pre : Bool) : Bool := pre || enabled c
def Generates (c : Conditions) (pre : Bool) : Prop := Onset pre (next c pre)

theorem generationIff (c : Conditions) (pre : Bool) :
    Generates c pre ↔ pre = false ∧ enabled c = true := by
  cases pre <;> simp [Generates, Onset, next]
theorem noTriggerNoGeneration (c : Conditions) (h : c.trigger = false) (pre : Bool) :
    ¬ Generates c pre := by
  simp [generationIff, enabled, h]
theorem noRecipientNoGeneration (c : Conditions) (h : c.recipient = false) (pre : Bool) :
    ¬ Generates c pre := by
  simp [generationIff, enabled, h]
theorem noPermissionNoGeneration (c : Conditions) (h : c.permission = false) (pre : Bool) :
    ¬ Generates c pre := by
  simp [generationIff, enabled, h]
theorem persistenceWithoutGeneration (c : Conditions) :
    next c true = true ∧ ¬ Generates c true := by
  simp [next, generationIff]
def blocked : Conditions := ⟨true,false,true⟩
def openGate : Conditions := ⟨true,true,true⟩
theorem localFailure : ¬ Generates blocked false := by simp [generationIff, blocked, enabled]
theorem changedConditions : Generates openGate false := by simp [generationIff, openGate, enabled]
theorem localNotUniversal :
    (¬ Generates blocked false) ∧ ¬ (∀ c : Conditions, ¬ Generates c false) :=
  ⟨localFailure, fun h => h openGate changedConditions⟩

-- No negative certificate can be lifted outside its coverage without a new premise.
def NoGenerationOn (S : Conditions → Prop) (pre : Bool) : Prop :=
  ∀ c, S c → ¬ Generates c pre

theorem restrictNegative {S T : Conditions → Prop} {p : Bool}
    (h : NoGenerationOn T p) (sub : ∀ c, S c → T c) : NoGenerationOn S p :=
  fun c hc => h c (sub c hc)
theorem mergeNegative {S T : Conditions → Prop} {p : Bool}
    (hs : NoGenerationOn S p) (ht : NoGenerationOn T p) :
    NoGenerationOn (fun c => S c ∨ T c) p := by
  intro c hc
  exact hc.elim (hs c) (ht c)
theorem coveredNegative {S : Conditions → Prop} {p : Bool}
    (h : NoGenerationOn S p) (cover : ∀ c, S c) : ∀ c, ¬ Generates c p :=
  fun c => h c (cover c)
theorem incompleteCoverageCounterexample :
    NoGenerationOn (fun c => c = blocked) false ∧
      ¬ NoGenerationOn (fun _ => True) false := by
  constructor
  · intro c h
    subst c
    exact localFailure
  · intro h
    exact h openGate trivial changedConditions

-- Report is a value, soundness is a separate premise.
inductive Verdict where
  | unknown | negative | positive
  deriving DecidableEq, Repr

def observe (mask value : Bool) : Verdict :=
  if mask then (if value then .positive else .negative) else .unknown
def Sound (actual : Bool) (r : Verdict) : Prop :=
  match r with
  | .unknown => True
  | .negative => actual = false
  | .positive => actual = true

theorem observeSound (m b : Bool) : Sound b (observe m b) := by
  cases m <;> cases b <;> simp [Sound, observe]
theorem falseNegativeNotSound : ¬ Sound true .negative := by simp [Sound]
theorem falsePositiveNotSound : ¬ Sound false .positive := by simp [Sound]
theorem observedNegative {b : Bool} (h : Sound b .negative) : b = false := h
theorem observedPositive {b : Bool} (h : Sound b .positive) : b = true := h
theorem missingBoth : Sound false .unknown ∧ Sound true .unknown := by simp [Sound]
theorem missingNotNegative (b : Bool) : observe false b ≠ .negative := by
  cases b <;> decide
theorem noUnknownDecoder : ¬ ∃ f : Verdict → Bool, ∀ b, f (observe false b) = b := by
  intro ⟨f,h⟩
  have h0 := h false
  have h1 := h true
  have h2 : false = true := h0.symm.trans h1
  exact Bool.noConfusion h2
theorem reobserveBoth (b : Bool) : observe true b ≠ .unknown := by
  cases b <;> decide

-- An episode relation is independent of the existence of the ambient person type.
def Designated {Person Context : Type} (R : Person → Context → Prop) (p : Person) : Prop :=
  ∃ c, R p c
theorem noEpisodeNoDesignation {P C : Type} {R : P → C → Prop}
    (h : ∀ p c, ¬ R p c) : ∀ p, ¬ Designated R p := by
  intro p he
  obtain ⟨c,hc⟩ := he
  exact h p c hc
theorem designationWitness {P C : Type} {R : P → C → Prop} {p : P}
    (c : C) (h : R p c) : Designated R p := ⟨c,h⟩
theorem noAttributionNotNoPerson :
    (∀ p : Bool, ¬ Designated (fun (_ : Bool) (_ : Unit) => False) p) ∧
      Nonempty Bool := by
  exact ⟨noEpisodeNoDesignation (fun _ _ h => h), ⟨true⟩⟩

def episodic (p c : Bool) : Prop := p = c
theorem designationNotEveryContext : Designated episodic true ∧ ¬ episodic true false :=
  ⟨⟨true,rfl⟩, by simp [episodic]⟩
theorem differentContextDifferentAttribution : episodic false false ∧ ¬ episodic false true := by simp [episodic]
theorem noGlobalAttributionDecoder :
    ¬ ∃ f : Bool → Bool, ∀ p c, (f p = true ↔ episodic p c) := by
  intro ⟨f,h⟩
  have h0 : f false = true := (h false false).2 rfl
  exact (by simp [episodic] : ¬ episodic false true) ((h false true).1 h0)

-- Empty coverage is logically vacuous, not an observed negative instance.
theorem emptyCoverage (p : Bool) : NoGenerationOn (fun _ => False) p :=
  fun _ h => False.elim h
theorem noWitnessEmptyCoverage : ¬ ∃ _c : Conditions, False := by
  intro ⟨_,h⟩
  exact h
theorem nonemptyCoverageWitness {S : Conditions → Prop} {p : Bool}
    (h : NoGenerationOn S p) (w : ∃ c, S c) : ∃ c, S c ∧ ¬ Generates c p := by
  obtain ⟨c,hc⟩ := w
  exact ⟨c,hc,h c hc⟩

def ScopedDesignation {P A C : Type} (R : P → A → C → Prop)
    (p : P) (c : C) : Prop := ∃ a, R p a c
theorem noScopedEpisode {P A C : Type} {R : P → A → C → Prop} {p : P} {c : C}
    (h : ∀ a, ¬ R p a c) : ¬ ScopedDesignation R p c := by
  intro ⟨a,ha⟩
  exact h a ha
theorem scopedDesignationWitness {P A C : Type} {R : P → A → C → Prop} {p : P} {c : C}
    (a : A) (h : R p a c) : ScopedDesignation R p c := ⟨a,h⟩
def scopedExample (p a c : Bool) : Prop := p = a ∧ a = c
theorem scopeCannotBeErased :
    ScopedDesignation scopedExample false false ∧ ¬ ScopedDesignation scopedExample false true := by
  constructor
  · exact ⟨false,rfl,rfl⟩
  · intro ⟨a,h1,h2⟩
    exact Bool.noConfusion (h1.trans h2)

end Madhyamaka.Ch23V19
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V19.onsetPresent
#print axioms Madhyamaka.Ch23V19.onsetNotPreviouslyPresent
#print axioms Madhyamaka.Ch23V19.persistentNotOnset
#print axioms Madhyamaka.Ch23V19.noOnsetNotNoPresent
#print axioms Madhyamaka.Ch23V19.absentNotCleared
#print axioms Madhyamaka.Ch23V19.absentCouldBeCleared
#print axioms Madhyamaka.Ch23V19.noOnsetCases
#print axioms Madhyamaka.Ch23V19.presentCases
#print axioms Madhyamaka.Ch23V19.generationIff
#print axioms Madhyamaka.Ch23V19.noTriggerNoGeneration
#print axioms Madhyamaka.Ch23V19.noRecipientNoGeneration
#print axioms Madhyamaka.Ch23V19.noPermissionNoGeneration
#print axioms Madhyamaka.Ch23V19.persistenceWithoutGeneration
#print axioms Madhyamaka.Ch23V19.localFailure
#print axioms Madhyamaka.Ch23V19.changedConditions
#print axioms Madhyamaka.Ch23V19.localNotUniversal
#print axioms Madhyamaka.Ch23V19.restrictNegative
#print axioms Madhyamaka.Ch23V19.mergeNegative
#print axioms Madhyamaka.Ch23V19.coveredNegative
#print axioms Madhyamaka.Ch23V19.incompleteCoverageCounterexample
#print axioms Madhyamaka.Ch23V19.observeSound
#print axioms Madhyamaka.Ch23V19.falseNegativeNotSound
#print axioms Madhyamaka.Ch23V19.falsePositiveNotSound
#print axioms Madhyamaka.Ch23V19.observedNegative
#print axioms Madhyamaka.Ch23V19.observedPositive
#print axioms Madhyamaka.Ch23V19.missingBoth
#print axioms Madhyamaka.Ch23V19.missingNotNegative
#print axioms Madhyamaka.Ch23V19.noUnknownDecoder
#print axioms Madhyamaka.Ch23V19.reobserveBoth
#print axioms Madhyamaka.Ch23V19.noEpisodeNoDesignation
#print axioms Madhyamaka.Ch23V19.designationWitness
#print axioms Madhyamaka.Ch23V19.noAttributionNotNoPerson
#print axioms Madhyamaka.Ch23V19.designationNotEveryContext
#print axioms Madhyamaka.Ch23V19.differentContextDifferentAttribution
#print axioms Madhyamaka.Ch23V19.noGlobalAttributionDecoder
#print axioms Madhyamaka.Ch23V19.emptyCoverage
#print axioms Madhyamaka.Ch23V19.noWitnessEmptyCoverage
#print axioms Madhyamaka.Ch23V19.nonemptyCoverageWitness
#print axioms Madhyamaka.Ch23V19.noScopedEpisode
#print axioms Madhyamaka.Ch23V19.scopedDesignationWitness
#print axioms Madhyamaka.Ch23V19.scopeCannotBeErased
