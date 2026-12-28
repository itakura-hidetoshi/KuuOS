import Lean
namespace Madhyamaka.Ch23V22
-- Partial predicate semantics. This is not a definition of svabhāva.
def neg (p : Option Bool) : Option Bool := p.map (! ·)
def Defined (p : Option Bool) : Prop := ∃ b, p = some b
def Pos (p : Option Bool) : Prop := p = some true
def Neg (p : Option Bool) : Prop := p = some false

theorem negNone : neg none = none := rfl
theorem negTrue : neg (some true) = some false := rfl
theorem negFalse : neg (some false) = some true := rfl
theorem negInvolution (p : Option Bool) : neg (neg p) = p := by
  cases p with
  | none => rfl
  | some b => cases b <;> rfl
theorem negDefinedIff (p : Option Bool) : Defined (neg p) ↔ Defined p := by
  cases p with
  | none => simp [Defined,neg]
  | some b => cases b <;> simp [Defined,neg]
theorem definedIffPosOrNeg (p : Option Bool) : Defined p ↔ Pos p ∨ Neg p := by
  cases p with
  | none => simp [Defined,Pos,Neg]
  | some b => cases b <;> simp [Defined,Pos,Neg]
theorem posNegDisjoint (p : Option Bool) : ¬ (Pos p ∧ Neg p) := by
  intro ⟨h1,h2⟩
  exact Bool.noConfusion (Option.some.inj (h1.symm.trans h2))
theorem negPositiveIff (p : Option Bool) : Pos (neg p) ↔ Neg p := by
  cases p with
  | none => simp [Pos,Neg,neg]
  | some b => cases b <;> simp [Pos,Neg,neg]
theorem negNegativeIff (p : Option Bool) : Neg (neg p) ↔ Pos p := by
  cases p with
  | none => simp [Pos,Neg,neg]
  | some b => cases b <;> simp [Pos,Neg,neg]
theorem notPosNotNeg : ¬ Pos none ∧ ¬ Neg none := by
  simp [Pos,Neg]
theorem notPositiveNotNegative (p : Option Bool) :
    ¬ Pos p ↔ p = none ∨ Neg p := by
  cases p with
  | none => simp [Pos,Neg]
  | some b => cases b <;> simp [Pos,Neg]
theorem negativeIffDefinedNotPositive (p : Option Bool) :
    Neg p ↔ Defined p ∧ ¬ Pos p := by
  constructor
  · intro h
    exact ⟨⟨false,h⟩,fun g => posNegDisjoint p ⟨g,h⟩⟩
  · intro ⟨hd,hn⟩
    exact ((definedIffPosOrNeg p).1 hd).resolve_left hn
theorem definedExcludedMiddle (p : Option Bool) (h : Defined p) : Pos p ∨ Pos (neg p) := by
  rcases (definedIffPosOrNeg p).1 h with hp|hn
  · exact Or.inl hp
  · exact Or.inr ((negPositiveIff p).2 hn)
theorem notDefinedNoPositiveEither (p : Option Bool) (h : ¬ Defined p) :
    ¬ Pos p ∧ ¬ Pos (neg p) := by
  constructor
  · intro hp
    exact h ⟨true,hp⟩
  · intro hp
    exact h ⟨false,(negPositiveIff p).1 hp⟩

-- Ordinary propositional negation has not been rejected.
theorem ordinaryNegation (P : Prop) (h : ¬ P) : ¬ P := h
theorem ordinaryExcludedMiddle (P : Prop) : P ∨ ¬ P := Classical.em P

-- Complement is relative to a defined domain.
def Domain {X : Type} (f : X → Option Bool) (x : X) : Prop := Defined (f x)
def PositiveSupport {X : Type} (f : X → Option Bool) (x : X) : Prop := Pos (f x)
def NegativeSupport {X : Type} (f : X → Option Bool) (x : X) : Prop := Neg (f x)
theorem relativeComplement {X : Type} (f : X → Option Bool) (x : X) :
    NegativeSupport f x ↔ Domain f x ∧ ¬ PositiveSupport f x :=
  negativeIffDefinedNotPositive (f x)
theorem sameDomainForOpposite {X : Type} (f : X → Option Bool) (x : X) :
    Domain (fun y => neg (f y)) x ↔ Domain f x := negDefinedIff (f x)
def undefinedAtFalse (x : Bool) : Option Bool := if x then some true else none
theorem ambientComplementTooLarge :
    ¬ PositiveSupport undefinedAtFalse false ∧ ¬ NegativeSupport undefinedAtFalse false := by
  exact notPosNotNeg
theorem negativeSupportDoesNotMeanOutside :
    NegativeSupport (fun (_ : Bool) => some false) true ∧
      Domain (fun (_ : Bool) => some false) true := by
  exact ⟨rfl,⟨false,rfl⟩⟩

-- Removing semantic applicability is not negating a defined statement.
def restrictValue (p : Option Bool) (keep : Bool) : Option Bool := if keep then p else none
theorem restrictNegCommute (p : Option Bool) (keep : Bool) :
    restrictValue (neg p) keep = neg (restrictValue p keep) := by
  cases keep <;> rfl
theorem eraseDoesNotCertifyOpposite (p : Option Bool) :
    ¬ Pos (neg (restrictValue p false)) := notPosNotNeg.1
theorem eraseDoesNotCertifyOriginal (p : Option Bool) :
    ¬ Pos (restrictValue p false) := notPosNotNeg.1
theorem reenableCanHaveEither :
    restrictValue (some true) false = restrictValue (some false) false ∧
    restrictValue (some true) true ≠ restrictValue (some false) true := by
  constructor
  · rfl
  · decide
theorem noErasureDecoder :
    ¬ ∃ f : Option Bool → Option Bool, ∀ b, f (restrictValue (some b) false) = some b := by
  intro ⟨f,h⟩
  have e : some false = some true := (h false).symm.trans (h true)
  exact Bool.noConfusion (Option.some.inj e)

-- Unknown observation and out-of-domain are different, even if a lossy display merges them.
inductive Report where
  | unknown | outside | known (value : Bool)
  deriving DecidableEq, Repr
def observe (actual : Option Bool) (mask : Bool) : Report :=
  if mask then match actual with
    | none => .outside
    | some b => .known b
  else .unknown
def oppositeReport : Report → Report
  | .unknown => .unknown
  | .outside => .outside
  | .known b => .known (!b)
theorem observedNegCommutes (p : Option Bool) (m : Bool) :
    observe (neg p) m = oppositeReport (observe p m) := by
  cases m
  · rfl
  · cases p <;> rfl
theorem unknownDistinctFromOutside : Report.unknown ≠ .outside := by decide
theorem outsideNotNegative : oppositeReport .outside ≠ .known true := by decide
theorem unknownNotNegative : oppositeReport .unknown ≠ .known true := by decide
theorem visibleOutside : observe none true = .outside := rfl
theorem visibleFalse : observe (some false) true = .known false := rfl
theorem hiddenOutsideAndFalse : observe none false = observe (some false) false := rfl
theorem noHiddenDomainDecoder :
    ¬ ∃ f : Report → Bool, ∀ p, (f (observe p false) = true ↔ Defined p) := by
  intro ⟨f,h⟩
  have h1 : f (observe (some true) false) = true := (h (some true)).2 ⟨true,rfl⟩
  have h0 : Defined none := (h none).1 h1
  obtain ⟨b,e⟩ := h0
  cases e

-- The relation 'opposite' needs a comparison rule; independent predicates need not be complements.
def OppositeOn {X : Type} (f g : X → Option Bool) (S : X → Prop) : Prop :=
  ∀ x, S x → g x = neg (f x)
theorem notIndependentIfComplement {X : Type} {f g : X → Option Bool} {S : X → Prop}
    (h : OppositeOn f g S) {x : X} (hx : S x) : Defined (g x) ↔ Defined (f x) := by
  rw [h x hx]
  exact negDefinedIff (f x)
theorem independentOppositeCanBeDefined {X : Type} (x : X) :
    ¬ Defined ((fun (_ : X) => (none : Option Bool)) x) ∧
    Defined ((fun (_ : X) => (some true : Option Bool)) x) := by
  refine ⟨?_,⟨true,rfl⟩⟩
  intro ⟨b,h⟩
  cases h
theorem independentPredicatesMayBothTrue :
    Pos (some true) ∧ Pos (some true) ∧ some true ≠ neg (some true) := by
  exact ⟨rfl,rfl,by decide⟩
theorem oppositeRestricts {X : Type} {f g : X → Option Bool} {S T : X → Prop}
    (h : OppositeOn f g T) (sub : ∀ x, S x → T x) : OppositeOn f g S :=
  fun x hx => h x (sub x hx)
theorem oppositeGlues {X : Type} {f g : X → Option Bool} {S T : X → Prop}
    (h : OppositeOn f g S) (k : OppositeOn f g T) : OppositeOn f g (fun x => S x ∨ T x) :=
  fun x hx => hx.elim (h x) (k x)
def leftPred (_ : Bool) : Option Bool := some true
def rightPred (x : Bool) : Option Bool := if x then some true else some false
theorem localOppositeNotUniversal :
    OppositeOn leftPred rightPred (fun x => x = false) ∧
      ¬ OppositeOn leftPred rightPred (fun _ => True) := by
  constructor
  · intro x h
    subst x
    rfl
  · intro h
    have e : some true = some false := h true trivial
    exact Bool.noConfusion (Option.some.inj e)

-- A generic independence tag makes non-entailment explicit; not a model of Buddhist ontology.
structure PairTag where
  left : Bool
  right : Bool
  deriving DecidableEq
theorem leftTagAbsentNotRightTagPresent :
    ∃ p : PairTag, p.left = false ∧ p.right = false := ⟨⟨false,false⟩,rfl,rfl⟩
theorem leftTagAbsentNotRightTagAbsent :
    ∃ p : PairTag, p.left = false ∧ p.right = true := ⟨⟨false,true⟩,rfl,rfl⟩

-- Absence statements can be meaningful despite empty extension.
def extension (_ : Bool) : Prop := False
theorem meaningfulEmptyExtension : ¬ ∃ x, extension x := by
  intro ⟨_,h⟩
  exact h
theorem neitherIndependentAntonym :
    Neg (some false) ∧ Neg (some false) ∧ Defined (some false) := ⟨rfl,rfl,⟨false,rfl⟩⟩

-- Track why the partial semantic value is unavailable.
inductive Detailed where
  | noTarget | inapplicable | unobserved | blocked | value (b : Bool)
  deriving DecidableEq, Repr
def eraseReason : Detailed → Option Bool
  | .value b => some b
  | _ => none
def negateDetailed : Detailed → Detailed
  | .value b => .value (!b)
  | r => r
theorem preserveReasons :
    negateDetailed .noTarget = .noTarget ∧
    negateDetailed .inapplicable = .inapplicable ∧
    negateDetailed .unobserved = .unobserved ∧
    negateDetailed .blocked = .blocked := ⟨rfl,rfl,rfl,rfl⟩
theorem forgetReasonCommutes (r : Detailed) :
    eraseReason (negateDetailed r) = neg (eraseReason r) := by cases r <;> rfl
theorem detailedInvolutive (r : Detailed) : negateDetailed (negateDetailed r) = r := by
  cases r with
  | value b => cases b <;> rfl
  | _ => rfl
theorem noReasonDecoder :
    ¬ ∃ f : Option Bool → Detailed, ∀ r, f (eraseReason r) = r := by
  intro ⟨f,h⟩
  have e : Detailed.noTarget = Detailed.inapplicable := (h .noTarget).symm.trans (h .inapplicable)
  exact Detailed.noConfusion e

end Madhyamaka.Ch23V22
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V22.negNone
#print axioms Madhyamaka.Ch23V22.negTrue
#print axioms Madhyamaka.Ch23V22.negFalse
#print axioms Madhyamaka.Ch23V22.negInvolution
#print axioms Madhyamaka.Ch23V22.negDefinedIff
#print axioms Madhyamaka.Ch23V22.definedIffPosOrNeg
#print axioms Madhyamaka.Ch23V22.posNegDisjoint
#print axioms Madhyamaka.Ch23V22.negPositiveIff
#print axioms Madhyamaka.Ch23V22.negNegativeIff
#print axioms Madhyamaka.Ch23V22.notPosNotNeg
#print axioms Madhyamaka.Ch23V22.notPositiveNotNegative
#print axioms Madhyamaka.Ch23V22.negativeIffDefinedNotPositive
#print axioms Madhyamaka.Ch23V22.definedExcludedMiddle
#print axioms Madhyamaka.Ch23V22.notDefinedNoPositiveEither
#print axioms Madhyamaka.Ch23V22.ordinaryNegation
#print axioms Madhyamaka.Ch23V22.ordinaryExcludedMiddle
#print axioms Madhyamaka.Ch23V22.relativeComplement
#print axioms Madhyamaka.Ch23V22.sameDomainForOpposite
#print axioms Madhyamaka.Ch23V22.ambientComplementTooLarge
#print axioms Madhyamaka.Ch23V22.negativeSupportDoesNotMeanOutside
#print axioms Madhyamaka.Ch23V22.restrictNegCommute
#print axioms Madhyamaka.Ch23V22.eraseDoesNotCertifyOpposite
#print axioms Madhyamaka.Ch23V22.eraseDoesNotCertifyOriginal
#print axioms Madhyamaka.Ch23V22.reenableCanHaveEither
#print axioms Madhyamaka.Ch23V22.noErasureDecoder
#print axioms Madhyamaka.Ch23V22.observedNegCommutes
#print axioms Madhyamaka.Ch23V22.unknownDistinctFromOutside
#print axioms Madhyamaka.Ch23V22.outsideNotNegative
#print axioms Madhyamaka.Ch23V22.unknownNotNegative
#print axioms Madhyamaka.Ch23V22.visibleOutside
#print axioms Madhyamaka.Ch23V22.visibleFalse
#print axioms Madhyamaka.Ch23V22.hiddenOutsideAndFalse
#print axioms Madhyamaka.Ch23V22.noHiddenDomainDecoder
#print axioms Madhyamaka.Ch23V22.notIndependentIfComplement
#print axioms Madhyamaka.Ch23V22.independentOppositeCanBeDefined
#print axioms Madhyamaka.Ch23V22.independentPredicatesMayBothTrue
#print axioms Madhyamaka.Ch23V22.oppositeRestricts
#print axioms Madhyamaka.Ch23V22.oppositeGlues
#print axioms Madhyamaka.Ch23V22.localOppositeNotUniversal
#print axioms Madhyamaka.Ch23V22.leftTagAbsentNotRightTagPresent
#print axioms Madhyamaka.Ch23V22.leftTagAbsentNotRightTagAbsent
#print axioms Madhyamaka.Ch23V22.meaningfulEmptyExtension
#print axioms Madhyamaka.Ch23V22.neitherIndependentAntonym
#print axioms Madhyamaka.Ch23V22.preserveReasons
#print axioms Madhyamaka.Ch23V22.forgetReasonCommutes
#print axioms Madhyamaka.Ch23V22.detailedInvolutive
#print axioms Madhyamaka.Ch23V22.noReasonDecoder
