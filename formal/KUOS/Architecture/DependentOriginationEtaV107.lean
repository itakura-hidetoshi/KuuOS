import KUOS.Architecture.DependentOriginationEtaV106
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Adaptive reobservation, finite recovery and memory updates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV107
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 2000000
noncomputable section
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
universe u w v t
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67

open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71

open KUOS.Architecture.DependentOriginationEtaV72

open KUOS.Architecture.DependentOriginationEtaV73

open KUOS.Architecture.DependentOriginationEtaV74

open KUOS.Architecture.DependentOriginationEtaV75

open KUOS.Architecture.DependentOriginationEtaV76
open CategoryTheory.Functor (isoWhiskerLeft isoWhiskerRight)

open KUOS.Architecture.DependentOriginationEtaV78

open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

open KUOS.Architecture.DependentOriginationEtaV86

open KUOS.Architecture.DependentOriginationEtaV87

open KUOS.Architecture.DependentOriginationEtaV88

open KUOS.Architecture.DependentOriginationEtaV89

open KUOS.Architecture.DependentOriginationEtaV90

open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79

open KUOS.Architecture.DependentOriginationEtaV92

open KUOS.Architecture.DependentOriginationEtaV93

open KUOS.Architecture.DependentOriginationEtaV94

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

open KUOS.Architecture.DependentOriginationEtaV95

open KUOS.Architecture.DependentOriginationEtaV96

open KUOS.Architecture.DependentOriginationEtaV97
open KUOS.Architecture.DependentOriginationEtaV98
open KUOS.Architecture.DependentOriginationEtaV99
open KUOS.Architecture.DependentOriginationEtaV100
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)



open KUOS.Architecture.DependentOriginationEtaV101
open KUOS.Architecture.DependentOriginationEtaV80

open KUOS.Architecture.DependentOriginationEtaV102

open KUOS.Architecture.DependentOriginationEtaV103
open scoped Classical

open KUOS.Architecture.DependentOriginationEtaV104

open KUOS.Architecture.DependentOriginationEtaV105
universe l m

open KUOS.Architecture.DependentOriginationEtaV106
section Adaptive
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}

/-- Well-founded, with no uniform height assumed. Only the answer selects the child. -/
inductive Plan (R : Q → Type v) (D : Type t) where
  | done (d : D)
  | ask (q : Q) (next : R q → Plan R D)

variable (rel : ∀ q, X → R q → Prop) (goal : X → D)

def correct : Plan R D → X → Prop
  | .done d, a => goal a = d
  | .ask q k, a => (∃ r, rel q a r) ∧ ∀ r, rel q a r → correct (k r) a

def within : ℕ → Plan R D → Prop
  | _, .done _ => True
  | 0, .ask _ _ => False
  | n+1, .ask _ k => ∀ r, within n (k r)

def solves (S : X → Prop) (p : Plan R D) := ∀ a, S a → correct rel goal p a

def child (S : X → Prop) (q : Q) (r : R q) (a : X) := S a ∧ rel q a r

def flatAnswer (S : X → Prop) := ∃ d, ∀ a, S a → goal a = d

/-- Only inhabited child fibres are obligations. -/
def win : ℕ → (X → Prop) → Prop
  | 0, S => flatAnswer goal S
  | n+1, S => flatAnswer goal S ∨ ∃ q, (∀ a, S a → ∃ r, rel q a r) ∧
      ∀ r, (∃ a, child rel S q r a) → win n (child rel S q r)

theorem boundedIff (n : ℕ) (S : X → Prop) (live : ∃ a, S a) :
    win rel goal n S ↔ ∃ p, within n p ∧ solves rel goal S p := by
  induction n generalizing S with
  | zero =>
    constructor
    · rintro ⟨d,h⟩
      exact ⟨.done d,by simp [within],fun a ha => by simpa only [correct] using h a ha⟩
    · rintro ⟨p,b,h⟩
      cases p with
      | done d => exact ⟨d,fun a ha => by simpa only [correct] using h a ha⟩
      | ask q k => simp [within] at b
  | succ n ih =>
    rw [win]
    constructor
    · rintro (⟨d,h⟩ | ⟨q,total,h⟩)
      · exact ⟨.done d,by simp [within],fun a ha => by simpa only [correct] using h a ha⟩
      obtain ⟨a₀,h₀⟩ := live
      have branch : ∀ r, ∃ p, within n p ∧ solves rel goal (child rel S q r) p := by
        intro r
        by_cases e : ∃ a, child rel S q r a
        · exact (ih _ e).mp (h r e)
        · exact ⟨.done (goal a₀),by cases n <;> simp [within],fun a ha => (e ⟨a,ha⟩).elim⟩
      choose k b s using branch
      refine ⟨.ask q k,by simpa only [within] using b,?_⟩
      intro a ha
      rw [correct]
      exact ⟨total a ha,fun r hr => s r a ⟨ha,hr⟩⟩
    · rintro ⟨p,b,h⟩
      cases p with
      | done d => exact .inl ⟨d,fun a ha => by simpa only [correct] using h a ha⟩
      | ask q k =>
        simp only [solves,correct] at h
        rw [within] at b
        exact .inr ⟨q,fun a ha => (h a ha).1,fun r e =>
          (ih _ e).mpr ⟨k r,b r,fun a ha => (h a ha.1).2 r ha.2⟩⟩

theorem obstructionIff (n : ℕ) (S : X → Prop) :
    ¬ win rel goal (n+1) S ↔ ¬ flatAnswer goal S ∧ ∀ q,
      (∃ a, S a ∧ ∀ r, ¬ rel q a r) ∨
      ∃ r, (∃ a, child rel S q r a) ∧ ¬ win rel goal n (child rel S q r) := by
  rw [win,not_or]
  constructor
  · rintro ⟨f,h⟩
    refine ⟨f,fun q => ?_⟩
    by_cases b : ∀ a, S a → ∃ r, rel q a r
    · right
      by_contra k
      exact h ⟨q,b,fun r e => Classical.byContradiction fun w => k ⟨r,e,w⟩⟩
    · left
      by_contra k
      exact b fun a ha => Classical.byContradiction fun m => k ⟨a,ha,fun r e => m ⟨r,e⟩⟩
  · rintro ⟨f,h⟩
    refine ⟨f,?_⟩
    rintro ⟨q,b,k⟩
    rcases h q with ⟨a,ha,m⟩ | ⟨r,e,w⟩
    · obtain ⟨r,hr⟩ := b a ha
      exact m r hr
    · exact w (k r e)

theorem commonObstruction (a b : X) (diff : goal a ≠ goal b)
    (shared : ∀ q, ∃ r, rel q a r ∧ rel q b r) (p : Plan R D) :
    correct rel goal p a → correct rel goal p b → False := by
  induction p with
  | done d =>
    simp only [correct]
    exact fun x y => diff (x.trans y.symm)
  | ask q k ih =>
    obtain ⟨r,u₁,u₂⟩ := shared q
    simp only [correct]
    exact fun x y => ih r (x.2 r u₁) (y.2 r u₂)

/-- Successful paths count actual responses, including repeated queries. -/
inductive Success (rel : ∀ q, X → R q → Prop) (goal : X → D) (a : X) :
    Plan R D → ℕ → Prop where
  | stop : Success rel goal a (.done (goal a)) 0
  | step {q : Q} {k : R q → Plan R D} {r : R q} {n : ℕ} :
      rel q a r → Success rel goal a (k r) n → Success rel goal a (.ask q k) (n+1)

theorem hasPath (a : X) (p : Plan R D) (h : correct rel goal p a) :
    ∃ n, Success rel goal a p n := by
  induction p with
  | done d =>
    rw [correct] at h
    subst d
    exact ⟨0,.stop⟩
  | ask q k ih =>
    rw [correct] at h
    obtain ⟨r,e⟩ := h.1
    obtain ⟨n,s⟩ := ih r (h.2 r e)
    exact ⟨n+1,.step e s⟩

theorem pathBound (a : X) {p : Plan R D} {n : ℕ} (h : Success rel goal a p n)
    (m : ℕ) (b : within m p) : n ≤ m := by
  induction h generalizing m with
  | stop => exact Nat.zero_le _
  | @step q k r n e s ih =>
    cases m with
    | zero => simp [within] at b
    | succ m =>
      rw [within] at b
      exact Nat.succ_le_succ (ih m (b r))

def delayPlan : ℕ → Plan (fun _ : Unit => ℕ) Unit
  | 0 => .done ()
  | n+1 => .ask () (fun _ => delayPlan n)

theorem delayFacts (n : ℕ) :
    correct (fun _ _ _ => True) (fun _ : Unit => ()) (delayPlan n) () ∧
    Success (fun _ _ _ => True) (fun _ : Unit => ()) () (delayPlan n) n := by
  induction n with
  | zero => exact ⟨by simp [delayPlan,correct],.stop⟩
  | succ n ih =>
    rw [delayPlan,correct]
    exact ⟨⟨⟨0,trivial⟩,fun _ _ => ih.1⟩,.step (r := 0) trivial ih.2⟩

theorem finiteBranchesUnbounded :
    ∃ p : Plan (fun _ : Unit => ℕ) Unit,
      correct (fun _ _ _ => True) (fun _ : Unit => ()) p () ∧
      (∀ n, Success (fun _ _ _ => True) (fun _ : Unit => ()) () p (n+1)) ∧
      ¬ ∃ m, within m p := by
  let p : Plan (fun _ : Unit => ℕ) Unit := .ask () delayPlan
  have s : ∀ n, Success (fun _ _ _ => True) (fun _ : Unit => ()) () p (n+1) :=
    fun n => .step (r := n) trivial (delayFacts n).2
  refine ⟨p,?_,s,?_⟩
  · unfold p
    rw [correct]
    exact ⟨⟨0,trivial⟩,fun n _ => (delayFacts n).1⟩
  · rintro ⟨m,b⟩
    exact Nat.not_succ_le_self m (pathBound _ _ _ (s m) m b)

theorem somePathInsufficient :
    ∃ p : Plan (fun _ : Unit => Bool) Bool,
      Success (fun _ _ _ => True) (fun _ : Unit => true) () p 1 ∧
      ¬ correct (fun _ _ _ => True) (fun _ : Unit => true) p () := by
  refine ⟨.ask () (fun r => .done r),.step (r := true) trivial .stop,?_⟩
  intro h
  rw [correct] at h
  have e := h.2 false trivial
  simp [correct] at e

def bitRead (q : Option Bool) (a : Bool × Bool) (r : Bool) :=
  match q with
  | none => a.1 = r
  | some b => a.1 = b ∧ a.2 = r

theorem twoReads :
    win (R := fun _ => Bool) bitRead id 2 (fun _ => True) ∧
    ¬ win (R := fun _ => Bool) bitRead id 1 (fun _ => True) := by
  constructor
  · apply (boundedIff (R := fun _ => Bool) bitRead id 2 _ ⟨(true,true),trivial⟩).mpr
    refine ⟨.ask none (fun b => .ask (some b) (fun c => .done (b,c))),by simp [within],?_⟩
    rintro ⟨a,b⟩ _
    simp only [correct,bitRead,id_eq]
    exact ⟨⟨a,rfl⟩,fun r e => ⟨⟨b,e,rfl⟩,fun c h => Prod.ext e h.2⟩⟩
  · rw [win]
    rintro (⟨d,h⟩ | ⟨q,total,k⟩)
    · have e := (h (true,true) trivial).trans (h (false,true) trivial).symm
      cases e
    · cases q with
      | none =>
        obtain ⟨d,h⟩ := k true ⟨(true,true),trivial,rfl⟩
        have e := (h (true,true) ⟨trivial,rfl⟩).trans (h (true,false) ⟨trivial,rfl⟩).symm
        cases e
      | some b =>
        obtain ⟨r,h⟩ := total (!b,true) trivial
        cases b <;> simp [bitRead] at h

end Adaptive

section Memory
variable {H : Type w} {M : Type l} {E : Type v} {D : Type t}

/-- A controller can store a summary iff choices (including final outputs)
and subsequent summaries agree on each fibre. -/
theorem controllerIff (pack : H → M) (act : H → D) (update : H → E → H) :
    (∃ chooseAct : M → Option D, ∃ step : M → E → M,
      ∀ h, chooseAct (pack h) = some (act h) ∧ ∀ e, step (pack h) e = pack (update h e)) ↔
    ∀ h k, pack h = pack k → act h = act k ∧ ∀ e, pack (update h e) = pack (update k e) := by
  constructor
  · rintro ⟨f,g,h⟩ a b eq
    constructor
    · apply Option.some.inj
      rw [← (h a).1,← (h b).1,eq]
    · intro e
      rw [← (h a).2,← (h b).2,eq]
  · intro h
    refine ⟨fun m => if p : ∃ a, pack a = m then some (act p.choose) else none,
      fun m e => if p : ∃ a, pack a = m then pack (update p.choose e) else m,?_⟩
    intro a
    have p : ∃ b, pack b = pack a := ⟨a,rfl⟩
    simp only [dif_pos p]
    exact ⟨congrArg some (h _ a p.choose_spec).1,(h _ a p.choose_spec).2⟩

theorem updateTrace (pack : H → M) (update : H → E → H) (step : M → E → M)
    (ok : ∀ h e, step (pack h) e = pack (update h e)) (xs : List E) (h : H) :
    xs.foldl step (pack h) = pack (xs.foldl update h) := by
  induction xs generalizing h with
  | nil => rfl
  | cons x xs ih => simp only [List.foldl_cons,ok,ih]

theorem repeatedForget (A B : List TopW) (n : ℕ) (a : Signal W J) :
    (forgetExtra W J hi A B)^[n+1] a = forgetExtra W J hi A B a := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Function.iterate_succ_apply',ih,forgetIdem]

theorem recodeThenForget (A B L U : List TopW) (s : Layout W J A) (n : ℕ)
    (observe : Layout W J L → Signal W J) :
    (forgetExtra W J hi L U)^[n+1] (observe (recode W J hi B L (recode W J hi A B s))) =
      forgetExtra W J hi L U (observe (recode W J hi A L s)) := by
  rw [recodeChain,repeatedForget]

variable {I : Type w} {O : I → Type t} {T : I → Type v}
  (watch : ∀ i, Signal W J → O i) (hist : ∀ i, Signal W J → T i → Prop)
  (code : Signal W J → M)

def fibreOf (A B : List TopW) (y : Signal W J) (m : M) (a : Signal W J) :=
  forgetExtra W J hi A B a = y ∧ code a = m

theorem adaptiveIff (A B : List TopW) {Q : Type w} {R : Q → Type v}
    (rel : ∀ q, Signal W J → R q → Prop) (g : Signal W J → D) (n : ℕ) :
    (∀ (y : Signal W J) (m : M), (∃ a : Signal W J, fibreOf W J hi code A B y m a) →
      win rel g n (fibreOf W J hi code A B y m)) ↔
    ∃ strategy : Signal W J → M → Plan R D, (∀ y m, within n (strategy y m)) ∧
      ∀ a, correct rel g (strategy (forgetExtra W J hi A B a) (code a)) a := by
  constructor
  · intro h
    have localPlan : ∀ y m, ∃ p, within n p ∧ solves rel g (fibreOf W J hi code A B y m) p := by
      intro y m
      by_cases e : ∃ a, fibreOf W J hi code A B y m a
      · exact (boundedIff rel g n _ e).mp (h y m e)
      · exact ⟨.done (g (blank W J)),by cases n <;> simp [within],fun a ha => (e ⟨a,ha⟩).elim⟩
    choose p b s using localPlan
    exact ⟨p,b,fun a => s _ _ a ⟨rfl,rfl⟩⟩
  · rintro ⟨p,b,s⟩ y m e
    refine (boundedIff rel g n _ e).mpr ⟨p y m,b y m,?_⟩
    rintro a ⟨rfl,rfl⟩
    exact s a

theorem singleAskIff (A B : List TopW) (P : I → Prop) :
    (∃ d : ∀ i, Signal W J → M → T i → O i, ∀ i, P i → ∀ a,
      correct hist (watch i) (.ask i (fun r => .done (d i (forgetExtra W J hi A B a) (code a) r))) a) ↔
    Ready W J hi watch hist code A B P := by
  constructor
  · rintro ⟨d,h⟩
    simp only [correct] at h
    exact ⟨fun i p a => (h i p a).1,d,fun i p a r e => ((h i p a).2 r e).symm⟩
  · rintro ⟨t,d,h⟩
    refine ⟨d,?_⟩
    simp only [correct]
    exact fun i p a => ⟨t i p a,fun r e => (h i p a r e).symm⟩

def packedRead {Z : I → Type m} (pack : ∀ i, T i → Z i) (i : I) (a : Signal W J) (z : Z i) :=
  ∃ r, hist i a r ∧ pack i r = z

variable {Z : I → Type m} (pack : ∀ i, T i → Z i)

theorem compressionIff (A B : List TopW) (P : I → Prop) :
    Ready W J hi watch (packedRead W J hist pack) code A B P ↔
      Available W J hist P ∧ Distinguishes W J hi watch (packedRead W J hist pack) code A B P := by
  unfold Ready
  rw [decodeIff]
  apply and_congr_left
  intro _
  constructor
  · intro h i p a
    obtain ⟨_,r,u,_⟩ := h i p a
    exact ⟨r,u⟩
  · intro h i p a
    obtain ⟨r,u⟩ := h i p a
    exact ⟨_,r,u,rfl⟩

theorem unpackReady (A B : List TopW) (P : I → Prop)
    (h : Ready W J hi watch (packedRead W J hist pack) code A B P) :
    Ready W J hi watch hist code A B P := by
  refine ⟨((compressionIff W J hi watch hist code pack A B P).mp h).1,
    refineRead W J hi watch (packedRead W J hist pack) code A B P hist ?_ h.2⟩
  exact fun _ _ _ _ r u v => ⟨_,⟨r,u,rfl⟩,r,v,rfl⟩

theorem compressedFutureFailure (A B : List TopW) (req : ℕ → I → Prop) :
    ¬ Ready W J hi watch (packedRead W J hist pack) code A B (Future req) ↔
    ∃ n, (∃ i, Due req n i ∧ ∃ a, ∀ z, ¬ packedRead W J hist pack i a z) ∨
      ∃ a b, Collision W J hi watch (packedRead W J hist pack) A B (Due req n) a b ∧
        code a = code b := by
  rw [horizonIff,not_forall]
  exact exists_congr fun n => failureIff W J hi watch _ code A B (Due req n)

theorem safeRepeated (A B : List TopW) :
    (∀ n : ℕ, ∀ i a, watch i ((forgetExtra W J hi A B)^[n+1] a) = watch i a) ↔
    ∃ d : ∀ i, Retained W J (A ++ B) → Lost W J A → O i,
      ∀ i a, d i (keepPart W J hi (A ++ B) a) (memory W J hi A a) = watch i a := by
  rw [← safeForget W J hi A B watch]
  exact ⟨fun h => h 0,fun h n i a => by rw [repeatedForget,h]⟩

theorem packedExact (A B : List TopW) (r : Signal W J → H → Prop) (f : H → M) :
    (∃ d : Signal W J → M → Signal W J, ∀ a h, r a h →
      d (forgetExtra W J hi A B a) (f h) = a) ↔
    ∀ (y : Retained W J (A ++ B)) (o : Lost W J A) (z z' : Increment W J A B) (h k : H),
      r ((staged W J hi A B).symm (y,o,z)) h →
      r ((staged W J hi A B).symm (y,o,z')) k → f h = f k → z = z' := by
  let readP := fun a m => ∃ h, r a h ∧ f h = m
  have test := exactRead W J hi A B readP
  constructor
  · rintro ⟨d,hd⟩ y o z z' h k u v e
    refine test.mp ?_ y o z z' (f k) ⟨h,u,e⟩ ⟨k,v,rfl⟩
    refine ⟨d,?_⟩
    rintro a _ ⟨i,p,rfl⟩
    exact hd a i p
  · intro sep
    have s := test.mpr (by
      rintro y o z z' _ ⟨h,u,e⟩ ⟨k,v,b⟩
      exact sep y o z z' h k u v (e.trans b.symm))
    obtain ⟨d,h⟩ := s
    exact ⟨d,fun a i e => h a _ ⟨i,e,rfl⟩⟩

theorem designedBound (A B : List TopW) (f : Retained W J A → M) (r : Retained W J A → H)
    (packH : H → E) (d : Retained W J (A ++ B) → Lost W J A → M → E → Signal W J)
    (h : ∀ a, d (keepPart W J hi (A ++ B) a) (memory W J hi A a)
      (f (keepPart W J hi A a)) (packH (r (keepPart W J hi A a))) = a) :
    Nonempty (Increment W J A B ↪ (M × E)) :=
  (jointCapacity W J hi A B).mp ⟨f,packH ∘ r,d,h⟩
end Memory
end
#print axioms Plan
#print axioms correct
#print axioms within
#print axioms solves
#print axioms child
#print axioms flatAnswer
#print axioms win
#print axioms boundedIff
#print axioms obstructionIff
#print axioms commonObstruction
#print axioms Success
#print axioms hasPath
#print axioms pathBound
#print axioms delayPlan
#print axioms delayFacts
#print axioms finiteBranchesUnbounded
#print axioms somePathInsufficient
#print axioms bitRead
#print axioms twoReads
#print axioms controllerIff
#print axioms updateTrace
#print axioms repeatedForget
#print axioms recodeThenForget
#print axioms fibreOf
#print axioms adaptiveIff
#print axioms singleAskIff
#print axioms packedRead
#print axioms compressionIff
#print axioms unpackReady
#print axioms compressedFutureFailure
#print axioms safeRepeated
#print axioms packedExact
#print axioms designedBound
end KUOS.Architecture.DependentOriginationEtaV107
