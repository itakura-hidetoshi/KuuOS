import Lean
namespace Madhyamaka.Ch23V15

-- A relational toy model, not a definition of svabhāva.
structure Roles where
  actor : Bool
  object : Bool
  instrument : Bool
  mode : Bool
  deriving DecidableEq, Repr

def parity (r : Roles) : Bool :=
  ((r.actor != r.object) != r.instrument) != r.mode

def Member (w : Bool) (r : Roles) : Prop := parity r = w

def withoutActor (r : Roles) := (r.object,r.instrument,r.mode)
def withoutObject (r : Roles) := (r.actor,r.instrument,r.mode)
def withoutInstrument (r : Roles) := (r.actor,r.object,r.mode)
def withoutMode (r : Roles) := (r.actor,r.object,r.instrument)

theorem actorCompletion (w a b c : Bool) :
    ∃ r : Roles, (Member w r ∧ withoutActor r = (a,b,c)) ∧
      ∀ t : Roles, Member w t ∧ withoutActor t = (a,b,c) → t = r := by
  refine ⟨⟨((w != a) != b) != c,a,b,c⟩,⟨?_,rfl⟩,?_⟩
  · cases w <;> cases a <;> cases b <;> cases c <;> rfl
  · rintro ⟨x,y,z,v⟩ ⟨h,e⟩
    simp [withoutActor] at e
    rcases e with ⟨rfl,rfl,rfl⟩
    cases w <;> cases x <;> cases y <;> cases z <;> cases v <;> simp_all [Member,parity]

theorem actorMarginal (w a b c : Bool) :
    ∃ r : Roles, Member w r ∧ withoutActor r = (a,b,c) :=
  by
  obtain ⟨r,h,_⟩ := actorCompletion w a b c
  exact ⟨r,h⟩

theorem objectMarginal (w a b c : Bool) :
    ∃ r : Roles, Member w r ∧ withoutObject r = (a,b,c) := by
  refine ⟨⟨a,((w != a) != b) != c,b,c⟩, ?_, rfl⟩
  cases w <;> cases a <;> cases b <;> cases c <;> rfl

theorem instrumentMarginal (w a b c : Bool) :
    ∃ r : Roles, Member w r ∧ withoutInstrument r = (a,b,c) := by
  refine ⟨⟨a,b,((w != a) != b) != c,c⟩, ?_, rfl⟩
  cases w <;> cases a <;> cases b <;> cases c <;> rfl

theorem modeMarginal (w a b c : Bool) :
    ∃ r : Roles, Member w r ∧ withoutMode r = (a,b,c) := by
  refine ⟨⟨a,b,c,((w != a) != b) != c⟩, ?_, rfl⟩
  cases w <;> cases a <;> cases b <;> cases c <;> rfl

theorem disjointWorlds (r : Roles) :
    ¬ (Member false r ∧ Member true r) := by
  intro ⟨h,k⟩
  exact Bool.noConfusion (h.symm.trans k)

theorem worldExhaustive (r : Roles) : Member false r ∨ Member true r := by
  cases h : parity r <;> simp [Member,h]

theorem differentWorlds : ∃ r : Roles, Member false r ∧ ¬ Member true r := by
  exact ⟨⟨false,false,false,false⟩,rfl,by simp [Member,parity]⟩

def meanRecord (w : Bool) (a b c : Bool) : Bool :=
  (parity ⟨a,b,false,c⟩ == w) || (parity ⟨a,b,true,c⟩ == w)

theorem meanRecordAlways (w a b c : Bool) :
    meanRecord w a b c = true := by
  cases w <;> cases a <;> cases b <;> cases c <;> decide

theorem noInstrumentFromMarginal :
    ¬ ∃ f : Bool × Bool × Bool → Bool, ∀ w r,
      Member w r → f (withoutInstrument r) = r.instrument := by
  rintro ⟨f,h⟩
  have h0 := h false ⟨false,false,false,false⟩ rfl
  have h1 := h true ⟨false,false,true,false⟩ rfl
  change f (false,false,false) = false at h0
  change f (false,false,false) = true at h1
  rw [h0] at h1
  contradiction

theorem instrumentWithWorld (w : Bool) (r : Roles) (h : Member w r) :
    r.instrument = (((w != r.actor) != r.object) != r.mode) := by
  rcases r with ⟨a,b,c,d⟩
  cases w <;> cases a <;> cases b <;> cases c <;> cases d <;>
    simp_all [Member,parity]

structure Conditions where
  actorPresent : Bool
  objectPresent : Bool
  instrumentPresent : Bool
  attempt : Bool
  deriving DecidableEq, Repr

def available (c : Conditions) : Bool :=
  c.actorPresent && c.objectPresent && c.instrumentPresent

def occurs (w : Bool) (r : Roles) (c : Conditions) : Bool :=
  available c && c.attempt && (parity r == w)

theorem occurrenceConditions (w : Bool) (r : Roles) (c : Conditions) :
    occurs w r c = true ↔
      c.actorPresent = true ∧ c.objectPresent = true ∧
      c.instrumentPresent = true ∧ c.attempt = true ∧ Member w r := by
  simp [occurs,available,Member,Bool.and_eq_true, and_assoc]

theorem removeActor (w : Bool) (r : Roles) (c : Conditions) :
    occurs w r {c with actorPresent := false} = false := by
  simp [occurs,available]

theorem removeObject (w : Bool) (r : Roles) (c : Conditions) :
    occurs w r {c with objectPresent := false} = false := by
  simp [occurs,available]

theorem removeInstrument (w : Bool) (r : Roles) (c : Conditions) :
    occurs w r {c with instrumentPresent := false} = false := by
  simp [occurs,available]

theorem noAttempt (w : Bool) (r : Roles) (c : Conditions) :
    occurs w r {c with attempt := false} = false := by
  simp [occurs]

def ready : Conditions := ⟨true,true,true,true⟩

theorem allPresentNotCompatible :
    available ready = true ∧ ready.attempt = true ∧
    occurs true ⟨false,false,false,false⟩ ready = false := by decide

theorem readyCompatible (w : Bool) (r : Roles) (h : Member w r) :
    occurs w r ready = true := by
  simp [occurs, available, ready, Member] at *
  exact h

theorem occurrenceNotActorAlone :
    occurs false ⟨false,false,false,false⟩ ready = true ∧
    occurs false ⟨false,false,true,false⟩ ready = false := by decide

-- The report is a coarse readout; the history is a separate field.
def report (visible : Bool) (w : Bool) (r : Roles) (c : Conditions) : Option Bool :=
  if visible then some (occurs w r c) else none

theorem missingReport (w : Bool) (r : Roles) (c : Conditions) :
    report false w r c = none := rfl

theorem observedReport (w : Bool) (r : Roles) (c : Conditions) :
    report true w r c = some true ↔ occurs w r c = true := by simp [report]

theorem missingCanHideOccurrence :
    report false false ⟨false,false,false,false⟩ ready =
    report false true ⟨false,false,false,false⟩ ready ∧
    occurs false ⟨false,false,false,false⟩ ready = true ∧
    occurs true ⟨false,false,false,false⟩ ready = false := by decide

theorem noOccurrenceDecoder :
    ¬ ∃ f : Option Bool → Bool, ∀ v w r c, f (report v w r c) = occurs w r c := by
  rintro ⟨f,h⟩
  have h0 := h false false ⟨false,false,false,false⟩ ready
  have h1 := h false true ⟨false,false,false,false⟩ ready
  change f none = true at h0
  change f none = false at h1
  rw [h0] at h1
  contradiction

theorem sameReportDifferentRoles :
    report true false ⟨false,false,false,false⟩ ready =
    report true false ⟨false,true,true,false⟩ ready ∧
    (⟨false,false,false,false⟩ : Roles) ≠ ⟨false,true,true,false⟩ := by decide

theorem noHistoryDecoder :
    ¬ ∃ f : Option Bool → Roles, ∀ w r, Member w r → f (report true w r ready) = r := by
  rintro ⟨f,h⟩
  have a := h false ⟨false,false,false,false⟩ rfl
  have b := h false ⟨false,true,true,false⟩ rfl
  change f (some true) = ⟨false,false,false,false⟩ at a
  change f (some true) = ⟨false,true,true,false⟩ at b
  have e := a.symm.trans b
  exact Bool.noConfusion (congrArg Roles.object e)

theorem conditionalTransport (w : Bool) (r : Roles) (c d : Conditions)
    (h : occurs w r c = true) (he : d = c) : occurs w r d = true := he.symm ▸ h

theorem fullEvidenceSufficient (w : Bool) (r : Roles) (c : Conditions)
    (h : Member w r) (ha : c.actorPresent = true) (ho : c.objectPresent = true)
    (hi : c.instrumentPresent = true) (ht : c.attempt = true) :
    occurs w r c = true := (occurrenceConditions w r c).mpr ⟨ha,ho,hi,ht,h⟩

theorem identityDoesNotEstablishOccurrence :
    (⟨false,false,false,false⟩ : Roles) = ⟨false,false,false,false⟩ ∧
    occurs false ⟨false,false,false,false⟩ ready ≠
    occurs true ⟨false,false,false,false⟩ ready := by decide

inductive Omit where
  | actor | object | instrument | mode

def project (o : Omit) (r : Roles) : Bool × Bool × Bool :=
  match o with
  | .actor => withoutActor r
  | .object => withoutObject r
  | .instrument => withoutInstrument r
  | .mode => withoutMode r

def marginal (w : Bool) (o : Omit) (p : Bool × Bool × Bool) : Prop :=
  ∃ r, Member w r ∧ project o r = p

theorem allTripleMarginals (w : Bool) (o : Omit) (p : Bool × Bool × Bool) :
    marginal w o p := by
  rcases p with ⟨a,b,c⟩
  cases o with
  | actor => exact actorMarginal w a b c
  | object => exact objectMarginal w a b c
  | instrument => exact instrumentMarginal w a b c
  | mode => exact modeMarginal w a b c

theorem equalMarginalViews : marginal false = marginal true := by
  funext o p
  exact propext ⟨fun _ => allTripleMarginals true o p,
    fun _ => allTripleMarginals false o p⟩

theorem noWorldDecoder :
    ¬ ∃ f : (Omit → Bool × Bool × Bool → Prop) → Bool,
      ∀ w, f (marginal w) = w := by
  rintro ⟨f,h⟩
  have a := h false
  have b := h true
  rw [equalMarginalViews] at a
  rw [a] at b
  contradiction

-- Separate verification of a result from the enabling model.
def realized (w : Bool) (r : Roles) (c : Conditions) (post : Bool) : Bool :=
  occurs w r c && post

theorem realizedImpliesEnabled (w : Bool) (r : Roles) (c : Conditions) (p : Bool)
    (h : realized w r c p = true) : occurs w r c = true := by
  simp [realized] at h
  exact h.1

theorem enabledNotRealized :
    occurs false ⟨false,false,false,false⟩ ready = true ∧
    realized false ⟨false,false,false,false⟩ ready false = false := by decide

theorem postconditionNecessary (w : Bool) (r : Roles) (c : Conditions) (p : Bool) :
    realized w r c p = true ↔ occurs w r c = true ∧ p = true := by
  simp [realized]

#eval Lean.versionString
#print axioms actorCompletion
#print axioms actorMarginal
#print axioms objectMarginal
#print axioms instrumentMarginal
#print axioms modeMarginal
#print axioms disjointWorlds
#print axioms worldExhaustive
#print axioms differentWorlds
#print axioms meanRecordAlways
#print axioms noInstrumentFromMarginal
#print axioms instrumentWithWorld
#print axioms occurrenceConditions
#print axioms removeActor
#print axioms removeObject
#print axioms removeInstrument
#print axioms noAttempt
#print axioms allPresentNotCompatible
#print axioms readyCompatible
#print axioms occurrenceNotActorAlone
#print axioms missingReport
#print axioms observedReport
#print axioms missingCanHideOccurrence
#print axioms noOccurrenceDecoder
#print axioms sameReportDifferentRoles
#print axioms noHistoryDecoder
#print axioms conditionalTransport
#print axioms fullEvidenceSufficient
#print axioms identityDoesNotEstablishOccurrence
#print axioms allTripleMarginals
#print axioms equalMarginalViews
#print axioms noWorldDecoder
#print axioms realizedImpliesEnabled
#print axioms enabledNotRealized
#print axioms postconditionNecessary
end Madhyamaka.Ch23V15
