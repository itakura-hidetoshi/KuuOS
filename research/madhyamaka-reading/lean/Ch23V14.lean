import Lean
namespace Madhyamaka.Ch23V14

inductive Verdict where
  | outside | unknown | verifiedTrue | verifiedFalse
  deriving DecidableEq, Repr

structure Context where
  applicable : Bool
  changed : Bool
  observed : Option Bool
  deriving DecidableEq, Repr

def Sound (c : Context) : Prop :=
  ∀ v, c.observed = some v → v = c.changed

def Holds (c : Context) (claim : Bool) : Prop :=
  c.applicable = true ∧ c.changed = claim

def classify (c : Context) (claim : Bool) : Verdict :=
  if c.applicable then
    match c.observed with
    | none => .unknown
    | some v => if v = claim then .verifiedTrue else .verifiedFalse
  else .outside

theorem outsideIff (c : Context) (q : Bool) :
    classify c q = .outside ↔ c.applicable = false := by
  rcases c with ⟨a,b,o⟩
  cases a <;> cases o <;> cases q <;> simp [classify] <;> split <;> simp_all

theorem unknownIff (c : Context) (q : Bool) :
    classify c q = .unknown ↔ c.applicable = true ∧ c.observed = none := by
  rcases c with ⟨a,b,o⟩
  cases a <;> cases o <;> cases q <;> simp [classify] <;> split <;> simp_all

theorem verifiedTrueIff (c : Context) (q : Bool) :
    classify c q = .verifiedTrue ↔ c.applicable = true ∧ c.observed = some q := by
  rcases c with ⟨a,b,o⟩
  cases a <;> cases o with
  | none => simp [classify]
  | some v => cases v <;> cases q <;> simp [classify]

theorem verifiedFalseIff (c : Context) (q : Bool) :
    classify c q = .verifiedFalse ↔ c.applicable = true ∧ c.observed = some (!q) := by
  rcases c with ⟨a,b,o⟩
  cases a <;> cases o with
  | none => simp [classify]
  | some v => cases v <;> cases q <;> simp [classify]

theorem trueSound (c : Context) (q : Bool) (hs : Sound c)
    (h : classify c q = .verifiedTrue) : Holds c q := by
  have ⟨ha,ho⟩ := (verifiedTrueIff c q).mp h
  exact ⟨ha,(hs q ho).symm⟩

theorem falseSound (c : Context) (q : Bool) (hs : Sound c)
    (h : classify c q = .verifiedFalse) : Holds c (!q) := by
  have ⟨ha,ho⟩ := (verifiedFalseIff c q).mp h
  exact ⟨ha,(hs (!q) ho).symm⟩

theorem truthExclusive (c : Context) (q : Bool) :
    ¬ (Holds c q ∧ Holds c (!q)) := by
  cases q <;> simp [Holds] <;> intro h <;> simp_all

theorem fixedScopeExhaustive (c : Context) (ha : c.applicable = true) (q : Bool) :
    Holds c q ∨ Holds c (!q) := by
  cases q <;> cases h : c.changed <;> simp [Holds,ha,h]

theorem fullyObservedComplete (c : Context) (q : Bool)
    (ho : c.observed = some c.changed) (h : Holds c q) :
    classify c q = .verifiedTrue := by
  apply (verifiedTrueIff c q).mpr
  exact ⟨h.1, h.2 ▸ ho⟩

theorem oppositeVerified (c : Context) (q : Bool) :
    classify c q = .verifiedTrue ↔ classify c (!q) = .verifiedFalse := by
  rw [verifiedTrueIff, verifiedFalseIff]
  cases q <;> rfl

theorem bothOutside (c : Context) (q : Bool) (h : c.applicable = false) :
    classify c q = .outside ∧ classify c (!q) = .outside :=
  ⟨(outsideIff c q).mpr h,(outsideIff c (!q)).mpr h⟩

theorem bothUnknown (c : Context) (q : Bool)
    (ha : c.applicable = true) (ho : c.observed = none) :
    classify c q = .unknown ∧ classify c (!q) = .unknown :=
  ⟨(unknownIff c q).mpr ⟨ha,ho⟩,(unknownIff c (!q)).mpr ⟨ha,ho⟩⟩

theorem unknownNotOutside (c : Context) (q : Bool)
    (h : classify c q = .unknown) : c.applicable = true :=
  ((unknownIff c q).mp h).1

theorem noRefutationNotCertification :
    classify ⟨true,false,none⟩ true ≠ .verifiedFalse ∧
    classify ⟨true,false,none⟩ true ≠ .verifiedTrue ∧
    ¬ Holds ⟨true,false,none⟩ true := by simp [Holds, classify]

theorem actualTruthNotCertification :
    Holds ⟨true,true,none⟩ true ∧
    classify ⟨true,true,none⟩ true = .unknown := by simp [Holds, classify]

theorem unsoundObservationCounterexample :
    classify ⟨true,false,some true⟩ true = .verifiedTrue ∧
    ¬ Holds ⟨true,false,some true⟩ true := by simp [Holds, classify]

def visible (c : Context) : Bool × Option Bool :=
  (c.applicable,c.observed)

theorem sameVisibleDifferentTruth :
    visible ⟨true,false,none⟩ = visible ⟨true,true,none⟩ ∧
    ¬ Holds ⟨true,false,none⟩ true ∧ Holds ⟨true,true,none⟩ true := by simp [Holds,visible]

theorem noTruthDecoder :
    ¬ ∃ f : Bool × Option Bool → Bool, ∀ c : Context,
      c.applicable = true → f (visible c) = c.changed := by
  rintro ⟨f,h⟩
  have h0 := h ⟨true,false,none⟩ rfl
  have h1 := h ⟨true,true,none⟩ rfl
  change f (true,none) = false at h0
  change f (true,none) = true at h1
  rw [h0] at h1
  contradiction

theorem outsideNotEvidenceOfConstancy :
    classify ⟨false,true,some true⟩ false = .outside ∧
    classify ⟨false,true,some true⟩ true = .outside ∧
    (⟨false,true,some true⟩ : Context).changed = true := by simp [classify]

theorem contextTransferCounterexample :
    Holds ⟨true,true,some true⟩ true ∧
    ¬ Holds ⟨true,false,some false⟩ true := by simp [Holds]

theorem transferWithConditions (c d : Context) (q : Bool)
    (h : Holds c q) (ha : d.applicable = true)
    (he : d.changed = c.changed) : Holds d q :=
  ⟨ha, he.trans h.2⟩

theorem transferCertification (c d : Context) (q : Bool)
    (h : classify c q = .verifiedTrue)
    (ha : d.applicable = true) (he : d.observed = c.observed) :
    classify d q = .verifiedTrue := by
  exact (verifiedTrueIff d q).mpr ⟨ha,he.trans ((verifiedTrueIff c q).mp h).2⟩

theorem factoredVerdict (c d : Context) (h : visible c = visible d) (q : Bool) :
    classify c q = classify d q := by
  have ha := congrArg Prod.fst h
  have ho := congrArg Prod.snd h
  change c.applicable = d.applicable at ha
  change c.observed = d.observed at ho
  simp [classify,ha,ho]

theorem noUniformTruthAcrossContexts :
    ¬ ∃ q : Bool, ∀ c : Context, c.applicable = true → Holds c q := by
  rintro ⟨q,h⟩
  have h0 := (h ⟨true,false,none⟩ rfl).2
  have h1 := (h ⟨true,true,none⟩ rfl).2
  change false = q at h0
  change true = q at h1
  cases q <;> contradiction

theorem applicableUnknownHasTruth :
    ∀ c : Context, c.applicable = true → c.observed = none →
      (Holds c true ∨ Holds c false) ∧
      classify c true = .unknown ∧ classify c false = .unknown := by
  intro c ha ho
  exact ⟨fixedScopeExhaustive c ha true, bothUnknown c true ha ho⟩

-- A separate policy flag models scope-free assertion, not Buddhist grasping itself.
structure Judgment where
  context : Context
  claim : Bool
  unrestricted : Bool

def receipt (j : Judgment) : Verdict := classify j.context j.claim

theorem receiptIgnoresPolicy (c : Context) (q : Bool) :
    receipt ⟨c,q,true⟩ = receipt ⟨c,q,false⟩ := rfl

theorem correctButUnrestricted :
    receipt ⟨⟨true,true,some true⟩,true,true⟩ = .verifiedTrue ∧
    (⟨⟨true,true,some true⟩,true,true⟩ : Judgment).unrestricted = true := by decide

theorem unknownButUnrestricted :
    receipt ⟨⟨true,true,none⟩,true,true⟩ = .unknown ∧
    (⟨⟨true,true,none⟩,true,true⟩ : Judgment).unrestricted = true := by decide

theorem noPolicyDecoder :
    ¬ ∃ f : Verdict → Bool, ∀ j : Judgment, f (receipt j) = j.unrestricted := by
  rintro ⟨f,h⟩
  let c : Context := ⟨true,true,some true⟩
  have h0 := h ⟨c,true,false⟩
  have h1 := h ⟨c,true,true⟩
  change f (classify c true) = false at h0
  change f (classify c true) = true at h1
  rw [h0] at h1
  contradiction

def LocalSound (c : Context) : Prop :=
  c.applicable = true → Sound c

theorem localTrueSound (c : Context) (q : Bool) (hs : LocalSound c)
    (h : classify c q = .verifiedTrue) : Holds c q :=
  trueSound c q (hs ((verifiedTrueIff c q).mp h).1) h

theorem localFalseSound (c : Context) (q : Bool) (hs : LocalSound c)
    (h : classify c q = .verifiedFalse) : Holds c (!q) :=
  falseSound c q (hs ((verifiedFalseIff c q).mp h).1) h

#eval Lean.versionString
#print axioms outsideIff
#print axioms unknownIff
#print axioms verifiedTrueIff
#print axioms verifiedFalseIff
#print axioms trueSound
#print axioms falseSound
#print axioms truthExclusive
#print axioms fixedScopeExhaustive
#print axioms fullyObservedComplete
#print axioms oppositeVerified
#print axioms bothOutside
#print axioms bothUnknown
#print axioms unknownNotOutside
#print axioms noRefutationNotCertification
#print axioms actualTruthNotCertification
#print axioms unsoundObservationCounterexample
#print axioms sameVisibleDifferentTruth
#print axioms noTruthDecoder
#print axioms outsideNotEvidenceOfConstancy
#print axioms contextTransferCounterexample
#print axioms transferWithConditions
#print axioms transferCertification
#print axioms factoredVerdict
#print axioms noUniformTruthAcrossContexts
#print axioms applicableUnknownHasTruth
#print axioms receiptIgnoresPolicy
#print axioms correctButUnrestricted
#print axioms unknownButUnrestricted
#print axioms noPolicyDecoder
#print axioms localTrueSound
#print axioms localFalseSound
end Madhyamaka.Ch23V14
