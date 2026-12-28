import Lean
namespace Madhyamaka.Ch23V20
-- A finite intervention model; neither a theory of intrinsic existence nor an actual causal oracle.
abbrev Response := Bool → Bool → Bool
def FirstOnly (f : Response) : Prop := ∃ g : Bool → Bool, ∀ x y, f x y = g x
def SecondOnly (f : Response) : Prop := ∃ g : Bool → Bool, ∀ x y, f x y = g y
def Constant (f : Response) : Prop := ∃ z : Bool, ∀ x y, f x y = z
def EffectX (f : Response) (y : Bool) : Prop := f false y ≠ f true y
def EffectY (f : Response) (x : Bool) : Prop := f x false ≠ f x true

theorem firstOnlyNoEffectY {f : Response} (h : FirstOnly f) (x : Bool) : ¬ EffectY f x := by
  obtain ⟨g,hg⟩ := h
  intro e
  exact e ((hg x false).trans (hg x true).symm)
theorem secondOnlyNoEffectX {f : Response} (h : SecondOnly f) (y : Bool) : ¬ EffectX f y := by
  obtain ⟨g,hg⟩ := h
  intro e
  exact e ((hg false y).trans (hg true y).symm)
theorem firstOnlyIff (f : Response) : FirstOnly f ↔ ∀ x, f x false = f x true := by
  constructor
  · intro ⟨g,h⟩ x
    exact (h x false).trans (h x true).symm
  · intro h
    refine ⟨fun x => f x false, ?_⟩
    intro x y
    cases y
    · rfl
    · exact (h x).symm
theorem secondOnlyIff (f : Response) : SecondOnly f ↔ ∀ y, f false y = f true y := by
  constructor
  · intro ⟨g,h⟩ y
    exact (h false y).trans (h true y).symm
  · intro h
    refine ⟨fun y => f false y, ?_⟩
    intro x y
    cases x
    · rfl
    · exact (h y).symm
theorem constantBoth {f : Response} (h : Constant f) : FirstOnly f ∧ SecondOnly f := by
  obtain ⟨z,hz⟩ := h
  exact ⟨⟨fun _ => z,hz⟩,⟨fun _ => z,hz⟩⟩
theorem bothConstant {f : Response} (hx : FirstOnly f) (hy : SecondOnly f) : Constant f := by
  obtain ⟨g,hg⟩ := hx
  obtain ⟨k,hk⟩ := hy
  refine ⟨f false false, ?_⟩
  intro x y
  calc
    f x y = g x := hg x y
    _ = f x false := (hg x false).symm
    _ = k false := hk x false
    _ = f false false := (hk false false).symm

def conjunction : Response := fun x y => x && y
def disjunction : Response := fun x y => x || y
def parity : Response := fun x y => x != y
def first : Response := fun x _ => x
def second : Response := fun _ y => y

theorem jointFirstEffect : EffectX conjunction true := by simp [EffectX,conjunction]
theorem jointSecondEffect : EffectY conjunction true := by simp [EffectY,conjunction]
theorem noFirstAlone : ¬ FirstOnly conjunction := by
  intro h
  exact firstOnlyNoEffectY h true jointSecondEffect
theorem noSecondAlone : ¬ SecondOnly conjunction := by
  intro h
  exact secondOnlyNoEffectX h true jointFirstEffect
theorem jointOccurs : conjunction true true = true := rfl
theorem conjunctAbsentWhenEitherMissing (x y : Bool) :
    conjunction x y = true ↔ x = true ∧ y = true := by
  cases x <;> cases y <;> simp [conjunction]
theorem jointNoEffectInBlockedContext :
    ¬ EffectX conjunction false ∧ ¬ EffectY conjunction false := by simp [EffectX,EffectY,conjunction]
theorem orNoEffectAtTrue :
    ¬ EffectX disjunction true ∧ ¬ EffectY disjunction true := by simp [EffectX,EffectY,disjunction]
theorem orEffectsAtFalse :
    EffectX disjunction false ∧ EffectY disjunction false := by simp [EffectX,EffectY,disjunction]
theorem parityEffects (x y : Bool) : EffectX parity y ∧ EffectY parity x := by
  cases x <;> cases y <;> simp [EffectX,EffectY,parity]
theorem parityDirectionChanges :
    parity false false = false ∧ parity true false = true ∧
    parity false true = true ∧ parity true true = false := by decide

-- Observed joint variation does not identify off-diagonal responses.
def diagonal (f : Response) (b : Bool) : Bool := f b b
theorem sameDiagonal (b : Bool) : diagonal conjunction b = diagonal disjunction b := by
  cases b <;> rfl
theorem differentOffDiagonal : conjunction true false ≠ disjunction true false := by decide
theorem noDiagonalDecoder :
    ¬ ∃ g : (Bool → Bool) → Bool, ∀ f : Response, g (diagonal f) = f true false := by
  intro ⟨g,h⟩
  have he : diagonal conjunction = diagonal disjunction := funext sameDiagonal
  have h0 := h conjunction
  have h1 := h disjunction
  rw [he] at h0
  exact differentOffDiagonal (h0.symm.trans h1)
theorem firstSecondSameDiagonal (b : Bool) : diagonal first b = diagonal second b := rfl
theorem firstSecondDifferentIntervention :
    EffectX first false ∧ ¬ EffectX second false := by simp [EffectX,first,second]

structure Table where
  ff : Bool
  ft : Bool
  tf : Bool
  tt : Bool
  deriving DecidableEq

def tabulate (f : Response) : Table := ⟨f false false,f false true,f true false,f true true⟩
def lookup (t : Table) : Response
  | false,false => t.ff
  | false,true => t.ft
  | true,false => t.tf
  | true,true => t.tt
theorem tableReconstructs (f : Response) (x y : Bool) : lookup (tabulate f) x y = f x y := by
  cases x <;> cases y <;> rfl
theorem tableRoundtrip (t : Table) : tabulate (lookup t) = t := by cases t; rfl
theorem tableIdentifiesResponse {f g : Response} (h : tabulate f = tabulate g) : f = g := by
  funext x y
  rw [← tableReconstructs f x y,← tableReconstructs g x y,h]

-- Full table identifies the response function, not its hidden implementation.
structure World where
  tag : Bool
  table : Table
  deriving DecidableEq
def sees (w : World) := w.table
def w0 : World := ⟨false,tabulate conjunction⟩
def w1 : World := ⟨true,tabulate conjunction⟩
theorem sameTableDifferentWorld : sees w0 = sees w1 ∧ w0 ≠ w1 := by
  constructor
  · rfl
  · intro h
    exact Bool.noConfusion (congrArg World.tag h)
theorem noWorldDecoder : ¬ ∃ g : Table → World, ∀ w, g (sees w) = w := by
  intro ⟨g,h⟩
  have e := (h w0).symm.trans (show g (sees w0) = w1 from h w1)
  exact sameTableDifferentWorld.2 e

-- The observation mask is separate from the world; no missing value is false.
def sample (f : Response) (m x y : Bool) : Option Bool := if m then some (f x y) else none
theorem missingBothValues (x y : Bool) : sample conjunction false x y = sample disjunction false x y := rfl
theorem missingNotFalse (f : Response) (x y : Bool) : sample f false x y ≠ some false := by
  simp [sample]
theorem visibleSound {f : Response} {m x y b : Bool} (h : sample f m x y = some b) :
    m = true ∧ f x y = b := by
  cases m <;> simp [sample] at h ⊢
  exact h

-- Dependence depends on the chosen factor coordinates.
def reframe (f : Response) : Response := fun u v => f (u != v) v
theorem reframeInvolution (f : Response) (x y : Bool) :
    reframe (reframe f) x y = f x y := by
  cases x <;> cases y <;> rfl
theorem parityBecomesFirst (x y : Bool) : reframe parity x y = first x y := by
  cases x <;> cases y <;> rfl
theorem firstFactorAfterReframe : FirstOnly (reframe parity) := ⟨id, parityBecomesFirst⟩
theorem parityNotFirstFactor : ¬ FirstOnly parity := by
  intro h
  exact firstOnlyNoEffectY h false (parityEffects false false).2
theorem parityNotSecondFactor : ¬ SecondOnly parity := by
  intro h
  exact secondOnlyNoEffectX h false (parityEffects false false).1

-- Two contexts may use distinct rules; do not transfer effects without a comparison.
def contextual (c : Bool) : Response := if c then disjunction else conjunction
theorem localEffectNotTransported :
    EffectX (contextual false) true ∧ ¬ EffectX (contextual true) true := by
  simp [contextual,EffectX,conjunction,disjunction]
theorem transferEffect {f g : Response} (y : Bool)
    (h0 : f false y = g false y) (h1 : f true y = g true y) :
    EffectX f y ↔ EffectX g y := by simp only [EffectX,h0,h1]
theorem sameCurrentOutputDifferentEffects :
    disjunction true false = disjunction false true ∧
    EffectX disjunction false ∧ ¬ EffectX disjunction true := by
  simp [disjunction,EffectX]
theorem orNotFirstFactor : ¬ FirstOnly disjunction := by
  intro h
  exact firstOnlyNoEffectY h false orEffectsAtFalse.2
theorem orNotSecondFactor : ¬ SecondOnly disjunction := by
  intro h
  exact secondOnlyNoEffectX h false orEffectsAtFalse.1

-- Availability of both interventions is an additional gate, not a theorem from f.
def paired (f : Response) (allow0 allow1 y : Bool) : Option (Bool × Bool) :=
  if allow0 && allow1 then some (f false y, f true y) else none
theorem gatedMissing (f : Response) (y : Bool) :
    paired f false true y = none := rfl
theorem fullPairSound {f : Response} {a b y : Bool} {r : Bool × Bool}
    (h : paired f a b y = some r) :
    a = true ∧ b = true ∧ r = (f false y,f true y) := by
  cases a <;> cases b <;> simp [paired] at h ⊢
  exact h.symm
theorem availablePairDetectsEffect {f : Response} {y : Bool} {r : Bool × Bool}
    (h : paired f true true y = some r) : EffectX f y ↔ r.1 ≠ r.2 := by
  have e := (fullPairSound h).2.2
  subst r
  rfl

end Madhyamaka.Ch23V20
#eval Lean.versionString
#print axioms Madhyamaka.Ch23V20.firstOnlyNoEffectY
#print axioms Madhyamaka.Ch23V20.secondOnlyNoEffectX
#print axioms Madhyamaka.Ch23V20.firstOnlyIff
#print axioms Madhyamaka.Ch23V20.secondOnlyIff
#print axioms Madhyamaka.Ch23V20.constantBoth
#print axioms Madhyamaka.Ch23V20.bothConstant
#print axioms Madhyamaka.Ch23V20.jointFirstEffect
#print axioms Madhyamaka.Ch23V20.jointSecondEffect
#print axioms Madhyamaka.Ch23V20.noFirstAlone
#print axioms Madhyamaka.Ch23V20.noSecondAlone
#print axioms Madhyamaka.Ch23V20.jointOccurs
#print axioms Madhyamaka.Ch23V20.conjunctAbsentWhenEitherMissing
#print axioms Madhyamaka.Ch23V20.jointNoEffectInBlockedContext
#print axioms Madhyamaka.Ch23V20.orNoEffectAtTrue
#print axioms Madhyamaka.Ch23V20.orEffectsAtFalse
#print axioms Madhyamaka.Ch23V20.parityEffects
#print axioms Madhyamaka.Ch23V20.parityDirectionChanges
#print axioms Madhyamaka.Ch23V20.sameDiagonal
#print axioms Madhyamaka.Ch23V20.differentOffDiagonal
#print axioms Madhyamaka.Ch23V20.noDiagonalDecoder
#print axioms Madhyamaka.Ch23V20.firstSecondSameDiagonal
#print axioms Madhyamaka.Ch23V20.firstSecondDifferentIntervention
#print axioms Madhyamaka.Ch23V20.tableReconstructs
#print axioms Madhyamaka.Ch23V20.tableRoundtrip
#print axioms Madhyamaka.Ch23V20.tableIdentifiesResponse
#print axioms Madhyamaka.Ch23V20.sameTableDifferentWorld
#print axioms Madhyamaka.Ch23V20.noWorldDecoder
#print axioms Madhyamaka.Ch23V20.missingBothValues
#print axioms Madhyamaka.Ch23V20.missingNotFalse
#print axioms Madhyamaka.Ch23V20.visibleSound
#print axioms Madhyamaka.Ch23V20.reframeInvolution
#print axioms Madhyamaka.Ch23V20.parityBecomesFirst
#print axioms Madhyamaka.Ch23V20.firstFactorAfterReframe
#print axioms Madhyamaka.Ch23V20.parityNotFirstFactor
#print axioms Madhyamaka.Ch23V20.parityNotSecondFactor
#print axioms Madhyamaka.Ch23V20.localEffectNotTransported
#print axioms Madhyamaka.Ch23V20.transferEffect
#print axioms Madhyamaka.Ch23V20.sameCurrentOutputDifferentEffects
#print axioms Madhyamaka.Ch23V20.orNotFirstFactor
#print axioms Madhyamaka.Ch23V20.orNotSecondFactor
#print axioms Madhyamaka.Ch23V20.gatedMissing
#print axioms Madhyamaka.Ch23V20.fullPairSound
#print axioms Madhyamaka.Ch23V20.availablePairDetectsEffect
