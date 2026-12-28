import Lean
namespace Madhyamaka.Ch23V18

structure State where
  left : Bool
  right : Bool
  deriving DecidableEq, Repr

def empty : State := ⟨false,false⟩
def full : State := ⟨true,true⟩
def leftOnly : State := ⟨true,false⟩
def rightOnly : State := ⟨false,true⟩

def mixed (s : State) : Bool := s.left != s.right

def change (s t : State) : Bool := s != t

def atMostOne (s t : State) : Bool :=
  (s.left == t.left) || (s.right == t.right)

theorem partition (s : State) :
    s = empty ∨ s = full ∨ mixed s = true := by
  rcases s with ⟨l,r⟩
  cases l <;> cases r <;> decide

theorem mixedNotUniform (s : State) (h : mixed s = true) :
    s ≠ empty ∧ s ≠ full := by
  rcases s with ⟨l,r⟩
  cases l <;> cases r <;> simp_all [mixed,empty,full]

theorem mixedNotNoChange :
    mixed leftOnly = true ∧ change empty leftOnly = true := by decide

theorem mixedNotAlwaysChange :
    mixed leftOnly = true ∧ change leftOnly leftOnly = false := by decide

theorem sameSnapshotDifferentProcess :
    change leftOnly leftOnly ≠ change empty leftOnly := by decide

theorem noSnapshotDecoder :
    ¬ ∃ f : State → Bool, ∀ s t, f t = change s t := by
  rintro ⟨f,h⟩
  have h0 := h leftOnly leftOnly
  have h1 := h empty leftOnly
  change f leftOnly = false at h0
  change f leftOnly = true at h1
  rw [h0] at h1
  contradiction

theorem directSkipMixed :
    change empty full = true ∧ mixed empty = false ∧ mixed full = false ∧
    atMostOne empty full = false := by decide

theorem singleStepForcesMiddle (s : State)
    (h : atMostOne empty s = true) (k : atMostOne s full = true) :
    mixed s = true := by
  rcases s with ⟨l,r⟩
  cases l <;> cases r <;> simp_all [atMostOne,mixed,empty,full]

theorem twoRoutesDifferentMiddle :
    (atMostOne empty leftOnly && atMostOne leftOnly full) = true ∧
    (atMostOne empty rightOnly && atMostOne rightOnly full) = true ∧
    leftOnly ≠ rightOnly := by decide

theorem noEndpointDecoder :
    ¬ ∃ f : State → State → State, ∀ s m t,
      atMostOne s m = true → atMostOne m t = true → f s t = m := by
  rintro ⟨f,h⟩
  have h0 := h empty leftOnly full rfl rfl
  have h1 := h empty rightOnly full rfl rfl
  exact (by decide : leftOnly ≠ rightOnly) (h0.symm.trans h1)

structure Snapshot where
  subject : Bool
  frame : Bool
  epoch : Nat
  state : State
  deriving DecidableEq, Repr

def compatible (a b : Snapshot) : Bool :=
  a.subject == b.subject && a.frame == b.frame && decide (a.epoch < b.epoch)

structure Link where
  start : Snapshot
  finish : Snapshot
  gate : Bool
  deriving DecidableEq, Repr

-- A stipulated transition rule, not a theorem of physical causation.
def valid (e : Link) : Bool :=
  compatible e.start e.finish &&
  atMostOne e.start.state e.finish.state &&
  (!change e.start.state e.finish.state || e.gate)

theorem validImpliesOrdered (e : Link) (h : valid e = true) :
    e.start.epoch < e.finish.epoch := by
  simp [valid,compatible,Bool.and_eq_true] at h
  exact h.1.1.2

theorem validImpliesSameFrame (e : Link) (h : valid e = true) :
    e.start.subject = e.finish.subject ∧ e.start.frame = e.finish.frame := by
  simp [valid,compatible,Bool.and_eq_true] at h
  exact h.1.1.1

theorem validImpliesStepBound (e : Link) (h : valid e = true) :
    atMostOne e.start.state e.finish.state = true := by
  simp [valid,Bool.and_eq_true] at h
  exact h.1.2

theorem blockedChange (e : Link) (h : e.gate = false)
    (hc : change e.start.state e.finish.state = true) : valid e = false := by
  simp [valid,h,hc]

def a0 : Snapshot := ⟨false,false,0,empty⟩
def a1 : Snapshot := ⟨false,false,1,leftOnly⟩
def b1 : Snapshot := ⟨false,false,1,rightOnly⟩
def a2 : Snapshot := ⟨false,false,2,full⟩

theorem observedChangeNotEligible :
    compatible a0 a1 = true ∧ change a0.state a1.state = true ∧
    valid ⟨a0,a1,false⟩ = false := by decide

def glue (e f : Link) : Prop :=
  valid e = true ∧ valid f = true ∧ e.finish = f.start

theorem glueOrdered (e f : Link) (h : glue e f) :
    e.start.epoch < f.finish.epoch := by
  obtain ⟨he,hf,hm⟩ := h
  have p := validImpliesOrdered e he
  have q := validImpliesOrdered f hf
  rw [hm] at p
  exact Nat.lt_trans p q

theorem glueRequiresMiddle (e f : Link) (h : glue e f) :
    e.finish = f.start := h.2.2

theorem glueSameFrame (e f : Link) (h : glue e f) :
    e.start.subject = f.finish.subject ∧ e.start.frame = f.finish.frame := by
  obtain ⟨he,hf,hm⟩ := h
  have ⟨h1,h2⟩ := validImpliesSameFrame e he
  have ⟨k1,k2⟩ := validImpliesSameFrame f hf
  rw [hm] at h1 h2
  exact ⟨h1.trans k1,h2.trans k2⟩

theorem sameValueNotSameMiddle :
    a1.state = (⟨true,false,1,leftOnly⟩ : Snapshot).state ∧
    a1 ≠ ⟨true,false,1,leftOnly⟩ := by decide

theorem sameEndpointsDifferentLinkHistory :
    glue ⟨a0,a1,true⟩ ⟨a1,a2,true⟩ ∧
    glue ⟨a0,b1,true⟩ ⟨b1,a2,true⟩ ∧ a1 ≠ b1 := by
  simp [glue, valid, compatible, atMostOne,change,a0,a1,b1,a2,empty,full,leftOnly,rightOnly]

theorem glueWithoutSupportFails :
    ¬ glue ⟨a0,a1,false⟩ ⟨a1,a2,true⟩ := by
  simp [glue,valid,compatible,atMostOne,change,a0,a1,a2,empty,full,leftOnly]

theorem reverseNotValid (e : Link) (h : valid e = true) :
    valid ⟨e.finish,e.start,e.gate⟩ = false := by
  have p := validImpliesOrdered e h
  cases he : valid ⟨e.finish,e.start,e.gate⟩
  · rfl
  · have q := validImpliesOrdered ⟨e.finish,e.start,e.gate⟩ he
    exact False.elim ((Nat.lt_asymm p) q)

inductive Verdict where
  | unknown | incomparable | same | changed
  deriving DecidableEq, Repr

def compare (a b : Option Snapshot) : Verdict :=
  match a,b with
  | some x,some y =>
    if compatible x y then
      if change x.state y.state then .changed else .same
    else .incomparable
  | _,_ => .unknown

theorem compareMissing (a : Option Snapshot) :
    compare none a = .unknown ∧ compare a none = .unknown := by
  cases a <;> simp [compare]

theorem compareChangedIff (a b : Snapshot) :
    compare (some a) (some b) = .changed ↔
      compatible a b = true ∧ a.state ≠ b.state := by
  simp [compare,change]
  split <;> simp_all

theorem compareSameIff (a b : Snapshot) :
    compare (some a) (some b) = .same ↔
      compatible a b = true ∧ a.state = b.state := by
  simp [compare,change]
  split <;> simp_all

-- Soundness assumes these are the true full endpoint snapshots.
theorem soundKnownChanged (a b : Snapshot)
    (h : compare (some a) (some b) = .changed) :
    a.subject = b.subject ∧ a.frame = b.frame ∧ a.epoch < b.epoch ∧
    a.state ≠ b.state := by
  obtain ⟨hc,hd⟩ := (compareChangedIff a b).mp h
  simp [compatible,Bool.and_eq_true] at hc
  exact ⟨hc.1.1,hc.1.2,hc.2,hd⟩

theorem frameChangeNotComparable :
    compare (some a0) (some ⟨false,true,1,leftOnly⟩) = .incomparable := by decide

theorem timeFailureNotComparable :
    compare (some a1) (some a0) = .incomparable := by decide

theorem differentValueSameFrame :
    compare (some a0) (some a1) = .changed := by decide

theorem comparisonNotPathCertificate :
    compare (some a0) (some a2) = .changed ∧ valid ⟨a0,a2,true⟩ = false := by decide

theorem hiddenIntermediateNoChange :
    compare (some a0) (some ⟨false,false,2,empty⟩) = .same ∧
    glue ⟨a0,a1,true⟩ ⟨a1,⟨false,false,2,empty⟩,true⟩ := by
  simp [compare,glue,valid,compatible,atMostOne,change,a0,a1,empty,leftOnly]

theorem partialQueryNotDenial :
    compare (some a0) none = .unknown ∧
    compare (some a0) (some a1) = .changed := by decide

theorem evidenceReobserve :
    compare (some a0) none = .unknown ∧
    compare (some a0) (some ⟨false,false,1,empty⟩) = .same ∧
    compare (some a0) (some a1) = .changed := by decide

theorem notStaticThirdValue (s : State) :
    (s.left = false ∨ s.left = true) ∧ (s.right = false ∨ s.right = true) := by
  rcases s with ⟨l,r⟩
  cases l <;> cases r <;> decide

theorem noMixedStaysEmpty (p : Nat → State) (n : Nat)
    (h0 : p 0 = empty)
    (steps : ∀ k, k < n → atMostOne (p k) (p (k+1)) = true)
    (hm : ∀ k, k ≤ n → mixed (p k) = false) : p n = empty := by
  induction n with
  | zero => exact h0
  | succ n ih =>
    have hp : p n = empty := ih (fun k hk => steps k (Nat.lt_trans hk (Nat.lt_succ_self n)))
      (fun k hk => hm k (Nat.le_trans hk (Nat.le_succ n)))
    have hs := steps n (Nat.lt_succ_self n)
    rw [hp] at hs
    rcases partition (p (n+1)) with a|b|c
    · exact a
    · rw [b] at hs
      contradiction
    · rw [hm (n+1) (Nat.le_refl _)] at c
      contradiction

theorem finitePathNeedsMixed (p : Nat → State) (n : Nat)
    (h0 : p 0 = empty) (hn : p n = full)
    (steps : ∀ k, k < n → atMostOne (p k) (p (k+1)) = true) :
    ∃ k, k ≤ n ∧ mixed (p k) = true := by
  classical
  by_cases he : ∃ k, k ≤ n ∧ mixed (p k) = true
  · exact he
  · have hm : ∀ k, k ≤ n → mixed (p k) = false := by
      intro k hk
      cases h : mixed (p k)
      · rfl
      · exact False.elim (he ⟨k,hk,h⟩)
    have h := noMixedStaysEmpty p n h0 steps hm
    exact False.elim ((by decide : full ≠ empty) (hn.symm.trans h))

structure HistoryLink where
  link : Link
  beforeToken : Bool
  afterToken : Bool

def historyGlue (e f : HistoryLink) : Prop :=
  glue e.link f.link ∧ e.afterToken = f.beforeToken

theorem matchingSnapshotNotMatchingHistory :
    glue ⟨a0,a1,true⟩ ⟨a1,a2,true⟩ ∧
    ¬ historyGlue ⟨⟨a0,a1,true⟩,false,true⟩ ⟨⟨a1,a2,true⟩,false,false⟩ := by
  simp [historyGlue,glue,valid,compatible,atMostOne,change,a0,a1,a2,empty,full,leftOnly]

structure Receipt where
  sample : Snapshot
  verified : Bool

def assess (a b : Receipt) : Verdict :=
  if a.verified && b.verified then compare (some a.sample) (some b.sample)
  else .unknown

theorem unverifiedNotAccepted (a b : Receipt) (h : a.verified = false) :
    assess a b = .unknown := by simp [assess,h]

theorem assessedChangedSound (a b : Receipt) (x y : Snapshot)
    (hx : a.sample = x) (hy : b.sample = y) (h : assess a b = .changed) :
    x.subject = y.subject ∧ x.frame = y.frame ∧ x.epoch < y.epoch ∧ x.state ≠ y.state := by
  have h' : compare (some a.sample) (some b.sample) = .changed := by
    unfold assess at h
    split at h <;> simp_all
  rw [hx,hy] at h'
  exact soundKnownChanged x y h'

theorem labelAloneNotSound :
    assess ⟨a0,true⟩ ⟨a1,true⟩ = .changed ∧
    a0.state = (⟨false,false,1,empty⟩ : Snapshot).state := by decide

#eval Lean.versionString
#print axioms partition
#print axioms mixedNotUniform
#print axioms mixedNotNoChange
#print axioms mixedNotAlwaysChange
#print axioms sameSnapshotDifferentProcess
#print axioms noSnapshotDecoder
#print axioms directSkipMixed
#print axioms singleStepForcesMiddle
#print axioms twoRoutesDifferentMiddle
#print axioms noEndpointDecoder
#print axioms validImpliesOrdered
#print axioms validImpliesSameFrame
#print axioms validImpliesStepBound
#print axioms blockedChange
#print axioms observedChangeNotEligible
#print axioms glueOrdered
#print axioms glueRequiresMiddle
#print axioms glueSameFrame
#print axioms sameValueNotSameMiddle
#print axioms sameEndpointsDifferentLinkHistory
#print axioms glueWithoutSupportFails
#print axioms reverseNotValid
#print axioms compareMissing
#print axioms compareChangedIff
#print axioms compareSameIff
#print axioms soundKnownChanged
#print axioms frameChangeNotComparable
#print axioms timeFailureNotComparable
#print axioms differentValueSameFrame
#print axioms comparisonNotPathCertificate
#print axioms hiddenIntermediateNoChange
#print axioms partialQueryNotDenial
#print axioms evidenceReobserve
#print axioms notStaticThirdValue
#print axioms noMixedStaysEmpty
#print axioms finitePathNeedsMixed
#print axioms matchingSnapshotNotMatchingHistory
#print axioms unverifiedNotAccepted
#print axioms assessedChangedSound
#print axioms labelAloneNotSound
end Madhyamaka.Ch23V18
