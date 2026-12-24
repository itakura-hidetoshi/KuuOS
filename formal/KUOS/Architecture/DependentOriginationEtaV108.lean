import KUOS.Architecture.DependentOriginationEtaV107
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Optimal depth, unbounded recovery and greatest obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV108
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
open KUOS.Architecture.DependentOriginationEtaV107

section Dynamics
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)

/-- A transition may change the state. Include the original in X when it is the target. -/
def afterRead (S : X → Prop) (q : Q) (r : R q) (b : X) :=
  ∃ a, S a ∧ step q a r b

def enabled (S : X → Prop) (q : Q) := ∀ a, S a → ∃ r b, step q a r b

def accepts : Plan R D → (X → Prop) → Prop
  | .done d, S => ∀ a, S a → g a = d
  | .ask q k, S => enabled step S q ∧ ∀ r, (∃ b, afterRead step S q r b) →
      accepts (k r) (afterRead step S q r)

def blocked (F : (X → Prop) → Prop) (S : X → Prop) :=
  (∃ a, S a) ∧ ¬ flatAnswer g S ∧ ∀ q, (∃ a, S a ∧ ∀ r b, ¬ step q a r b) ∨
    ∃ r, (∃ b, afterRead step S q r b) ∧ F (afterRead step S q r)

def lostSet (S : X → Prop) := (∃ a, S a) ∧ ¬ ∃ p, accepts step g p S

theorem trapSound (F : (X → Prop) → Prop) (closed : ∀ S, F S → blocked step g F S)
    (p : Plan R D) (S : X → Prop) (h : F S) : ¬ accepts step g p S := by
  induction p generalizing S with
  | done d =>
    rw [accepts]
    exact fun k => (closed S h).2.1 ⟨d,k⟩
  | ask q k ih =>
    rw [accepts]
    intro ok
    rcases (closed S h).2.2 q with ⟨a,ha,m⟩ | ⟨r,e,b⟩
    · obtain ⟨r,y,t₁⟩ := ok.1 a ha
      exact m r y t₁
    · exact ih r _ b (ok.2 r e)

theorem lossClosed (S : X → Prop) (h : lostSet step g S) :
    blocked step g (lostSet step g) S := by
  refine ⟨h.1,?_,?_⟩
  · rintro ⟨d,e⟩
    exact h.2 ⟨.done d,by rw [accepts]; exact e⟩
  · intro q
    by_cases en : enabled step S q
    · right
      by_contra noneBad
      obtain ⟨a,_⟩ := h.1
      have branches : ∀ r, ∃ p, (∃ b, afterRead step S q r b) →
          accepts step g p (afterRead step S q r) := by
        intro r
        by_cases e : ∃ b, afterRead step S q r b
        · have solv : ∃ p, accepts step g p (afterRead step S q r) :=
            Classical.byContradiction fun n => noneBad ⟨r,e,e,n⟩
          exact ⟨solv.choose,fun _ => solv.choose_spec⟩
        · exact ⟨.done (g a),fun u₁ => (e u₁).elim⟩
      choose k hk using branches
      exact h.2 ⟨.ask q k,by rw [accepts]; exact ⟨en,hk⟩⟩
    · left
      by_contra n
      exact en fun a ha => Classical.byContradiction fun b =>
        n ⟨a,ha,fun r y e => b ⟨r,y,e⟩⟩

theorem greatestTrap (F : (X → Prop) → Prop) (closed : ∀ S, F S → blocked step g F S)
    (S : X → Prop) (h : F S) : lostSet step g S := by
  exact ⟨(closed S h).1,fun ⟨p,hp⟩ => trapSound step g F closed p S h hp⟩

theorem lossFixed (S : X → Prop) :
    lostSet step g S ↔ blocked step g (lostSet step g) S := by
  refine ⟨lossClosed step g S,?_⟩
  intro b
  refine ⟨b.1,?_⟩
  rintro ⟨p,h⟩
  cases p with
  | done d =>
    rw [accepts] at h
    exact b.2.1 ⟨d,h⟩
  | ask q k =>
    rw [accepts] at h
    rcases b.2.2 q with ⟨a,ha,m⟩ | ⟨r,e,f⟩
    · obtain ⟨r,y,u₁⟩ := h.1 a ha
      exact m r y u₁
    · exact f.2 ⟨k r,h.2 r e⟩

theorem trapIff (S : X → Prop) (live : ∃ a, S a) :
    (¬ ∃ p, accepts step g p S) ↔ ∃ F : (X → Prop) → Prop, F S ∧ ∀ T, F T → blocked step g F T := by
  exact ⟨fun h => ⟨lostSet step g,⟨live,h⟩,lossClosed step g⟩,
    fun ⟨F,h,c⟩ => (greatestTrap step g F c S h).2⟩

variable (rel : ∀ q, X → R q → Prop)

def stationary (q : Q) (a : X) (r : R q) (b : X) := rel q a r ∧ a = b

theorem stationaryIff (p : Plan R D) (S : X → Prop) :
    accepts (stationary rel) g p S ↔ solves rel g S p := by
  induction p generalizing S with
  | done d => simp only [accepts,solves,correct]
  | ask q k ih =>
    rw [accepts]
    simp only [solves,correct]
    constructor
    · rintro ⟨en,h⟩ a ha
      obtain ⟨r,b,u₁,_⟩ := en a ha
      refine ⟨⟨r,u₁⟩,?_⟩
      intro s hs
      have e : afterRead (stationary rel) S q s a := ⟨a,ha,hs,rfl⟩
      exact (ih s _).mp (h s ⟨a,e⟩) a e
    · intro h
      constructor
      · intro a ha
        obtain ⟨r,e⟩ := (h a ha).1
        exact ⟨r,a,e,rfl⟩
      · intro r _
        apply (ih r _).mpr
        rintro b ⟨a,ha,e,rfl⟩
        exact (h a ha).2 r e

theorem staticTrapIff (S : X → Prop) (live : ∃ a, S a) :
    (¬ ∃ p, solves rel g S p) ↔
      ∃ F : (X → Prop) → Prop, F S ∧ ∀ T, F T → blocked (stationary rel) g F T := by
  rw [← trapIff (stationary rel) g S live]
  exact not_congr (exists_congr fun p => (stationaryIff g rel p S).symm)
end Dynamics

section Optimal
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (rel : ∀ q, X → R q → Prop) (g : X → D)

theorem extendDepth (p : Plan R D) {n m : ℕ} (h : within n p) (le : n ≤ m) :
    within m p := by
  induction p generalizing n m with
  | done d => cases m <;> simp [within]
  | ask q k ih =>
    cases n with
    | zero => simp [within] at h
    | succ n =>
      cases m with
      | zero => exact (Nat.not_succ_le_zero _ le).elim
      | succ m =>
        rw [within] at h ⊢
        exact fun r => ih r (h r) (Nat.le_of_succ_le_succ le)

theorem finiteDepth (fin : ∀ q, Finite (R q)) (p : Plan R D) :
    ∃ n, within n p := by
  induction p with
  | done d => exact ⟨0,by simp [within]⟩
  | ask q k ih =>
    letI : Finite (R q) := fin q
    letI := Fintype.ofFinite (R q)
    choose n h using ih
    refine ⟨Finset.univ.sup n + 1,?_⟩
    rw [within]
    exact fun r => extendDepth _ (h r) (Finset.le_sup (f := n) (Finset.mem_univ r))

theorem winTransfer {S T : X → Prop} (e : ∃ a, T a) (sub : ∀ a, T a → S a)
    {n m : ℕ} (le : n ≤ m) (h : win rel g n S) : win rel g m T := by
  obtain ⟨a,ha⟩ := e
  obtain ⟨p,b,k⟩ := (boundedIff rel g n S ⟨a,sub a ha⟩).mp h
  exact (boundedIff rel g m T ⟨a,ha⟩).mpr ⟨p,extendDepth p b le,fun x hx => k x (sub x hx)⟩

def optimalAt (P : ℕ → Prop) (n : ℕ) := P n ∧ ∀ m, P m → n ≤ m

theorem uniqueDepth (P : ℕ → Prop) (h : ∃ n, P n) : ∃! n, optimalAt P n := by
  refine ⟨Nat.find h,⟨Nat.find_spec h,fun _ k => Nat.find_min' h k⟩,?_⟩
  exact fun n k => Nat.le_antisymm (k.2 _ (Nat.find_spec h)) (Nat.find_min' h k.1)

theorem optimalQuery (S : X → Prop) (live : ∃ a, S a) (n : ℕ)
    (h : optimalAt (fun m => win rel g m S) (n+1)) :
    (∃ q, (∀ a, S a → ∃ r, rel q a r) ∧
      (∀ r, (∃ a, child rel S q r a) → win rel g n (child rel S q r)) ∧
      ∃ r, (∃ a, child rel S q r a) ∧ optimalAt (fun m => win rel g m (child rel S q r)) n) ∧
    ∀ m, m < n → ∀ q, (∃ a, S a ∧ ∀ r, ¬ rel q a r) ∨
      ∃ r, (∃ a, child rel S q r a) ∧ ¬ win rel g m (child rel S q r) := by
  have below : ∀ m, m < n → ¬ win rel g (m+1) S :=
    fun m lt w₁ => (Nat.not_le_of_lt (Nat.succ_lt_succ lt)) (h.2 _ w₁)
  have w₁ : win rel g (n+1) S := h.1
  rw [win] at w₁
  rcases w₁ with f | ⟨q,en,k⟩
  · have zeroWin : win rel g 0 S := by
      rw [win]
      exact f
    exact (Nat.not_succ_le_zero n (h.2 0 zeroWin)).elim
  refine ⟨⟨q,en,k,?_⟩,fun m lt => ((obstructionIff rel g m S).mp (below m lt)).2⟩
  cases n with
  | zero =>
    obtain ⟨a,ha⟩ := live
    obtain ⟨r,u₁⟩ := en a ha
    have e : ∃ x, child rel S q r x := ⟨a,ha,u₁⟩
    exact ⟨r,e,k r e,fun _ _ => Nat.zero_le _⟩
  | succ n =>
    rcases ((obstructionIff rel g n S).mp (below n (Nat.lt_succ_self n))).2 q with
      ⟨a,ha,t₁⟩ | ⟨r,e,fail⟩
    · obtain ⟨r,v₁⟩ := en a ha
      exact (t₁ r v₁).elim
    · refine ⟨r,e,k r e,?_⟩
      intro m hm
      exact Nat.lt_of_not_ge fun le : m ≤ n => fail (winTransfer rel g e (fun _ x => x) le hm)

theorem finiteTrapIff (fin : ∀ q, Finite (R q)) (S : X → Prop) (live : ∃ a, S a) :
    (∀ n, ¬ win rel g n S) ↔ ∃ F : (X → Prop) → Prop, F S ∧ ∀ T, F T → blocked (stationary rel) g F T := by
  rw [← staticTrapIff g rel S live]
  constructor
  · rintro h ⟨p,s⟩
    obtain ⟨n,b⟩ := finiteDepth fin p
    exact h n ((boundedIff rel g n S live).mpr ⟨p,b,s⟩)
  · intro h n w₁
    obtain ⟨p,_,s⟩ := (boundedIff rel g n S live).mp w₁
    exact h ⟨p,s⟩

theorem depthClasses (S : X → Prop) (live : ∃ a, S a) :
    (∃! n, optimalAt (fun m => win rel g m S) n) ∨
    ((∃ p, solves rel g S p) ∧ ∀ n, ¬ win rel g n S) ∨
    (∃ F : (X → Prop) → Prop, F S ∧ ∀ T, F T → blocked (stationary rel) g F T) := by
  by_cases h : ∃ m, win rel g m S
  · exact .inl (uniqueDepth _ h)
  by_cases s : ∃ p, solves rel g S p
  · exact .inr (.inl ⟨s,fun n e => h ⟨n,e⟩⟩)
  · exact .inr (.inr ((staticTrapIff g rel S live).mp s))

end Optimal

section Gap
/-- The first coordinate is a public upper bound on the hidden second coordinate
once queried. An equality test at j is available only up to j. -/
def rangeRead (q : Option ℕ) (a : ℕ × ℕ) (r : ℕ) : Prop :=
  match q with
  | none => r = a.1
  | some j => a.2 ≤ j ∧ r = (if a.2 = j then 1 else 0)

def countdown : ℕ → Plan (fun _ : Option ℕ => ℕ) ℕ
  | 0 => .done 0
  | n+1 => .ask (some (n+1)) (fun r => if r = 1 then .done (n+1) else countdown n)

theorem countdownOK (n : ℕ) (a : ℕ × ℕ) (h : a.2 ≤ n) :
    correct (R := fun _ => ℕ) rangeRead Prod.snd (countdown n) a := by
  induction n with
  | zero =>
    rw [countdown,correct]
    exact Nat.eq_zero_of_le_zero h
  | succ n ih =>
    rw [countdown,correct]
    refine ⟨⟨_,h,rfl⟩,?_⟩
    intro r hr
    change a.2 ≤ n+1 ∧ r = (if a.2 = n+1 then 1 else 0) at hr
    rw [hr.2]
    by_cases eq : a.2 = n+1
    · rw [if_pos eq,if_pos rfl,correct]
      exact eq
    · rw [if_neg eq,if_neg (by decide : (0 : ℕ) ≠ 1)]
      exact ih (Nat.le_of_lt_succ (Nat.lt_of_le_of_ne h eq))

theorem rangeLower (n N : ℕ) (S : ℕ × ℕ → Prop)
    (cover : ∀ i ≤ n+1, S (N,i)) :
    ¬ win (R := fun _ => ℕ) rangeRead Prod.snd n S := by
  induction n generalizing S with
  | zero =>
    rw [win]
    rintro ⟨d,h⟩
    exact Nat.zero_ne_one ((h (N,0) (cover 0 (Nat.zero_le _))).trans
      (h (N,1) (cover 1 le_rfl)).symm)
  | succ n ih =>
    rw [win]
    rintro (f | ⟨q,en,k⟩)
    · obtain ⟨d,h⟩ := f
      exact Nat.zero_ne_one ((h (N,0) (cover 0 (Nat.zero_le _))).trans
        (h (N,1) (cover 1 (Nat.succ_le_succ (Nat.zero_le _)))).symm)
    have proceed : ∀ r, (∀ i ≤ n+1, rangeRead q (N,i) r) → False := by
      intro r hr
      have c : ∀ i ≤ n+1, child (R := fun _ => ℕ) rangeRead S q r (N,i) :=
        fun i hi₁ => ⟨cover i (Nat.le_succ_of_le hi₁),hr i hi₁⟩
      have e := k r ⟨(N,0),c 0 (Nat.zero_le _)⟩
      exact ih _ c e
    cases q with
    | none => exact proceed N (fun _ _ => rfl)
    | some j =>
      obtain ⟨r,u₁⟩ := en (N,n+2) (cover _ le_rfl)
      have hj : n+2 ≤ j := u₁.1
      apply proceed 0
      intro i hi₁
      have lt : i < j := Nat.lt_of_lt_of_le (Nat.lt_succ_of_le hi₁) hj
      exact ⟨lt.le,(if_neg lt.ne).symm⟩

theorem strictGap :
    (∃ p, solves (R := fun _ => ℕ) rangeRead Prod.snd (fun a => a.2 ≤ a.1) p) ∧
    ∀ n, ¬ win (R := fun _ => ℕ) rangeRead Prod.snd n (fun a => a.2 ≤ a.1) := by
  constructor
  · refine ⟨.ask none countdown,?_⟩
    intro a ha
    rw [correct]
    refine ⟨⟨a.1,rfl⟩,?_⟩
    intro r hr
    change r = a.1 at hr
    rw [hr]
    exact countdownOK _ _ ha
  · exact fun n => rangeLower n (n+1) _ (fun _ h => h)
end Gap

section Signals
variable {M : Type l} {N : Type m} {Q : Type w} {R : Q → Type v} {D : Type t}
  (rel : ∀ q, Signal W J → R q → Prop) (g : Signal W J → D)
  (c : Signal W J → M) (f : Signal W J → N)

def budget (A B : List TopW) (n : ℕ) :=
  ∃ p : Signal W J → M → Plan R D, (∀ y z, within n (p y z)) ∧
    ∀ a, correct rel g (p (forgetExtra W J hi A B a) (c a)) a

theorem budgetIff (A B : List TopW) (n : ℕ) :
    budget W J hi rel g c A B n ↔
    ∀ y z, (∃ a, fibreOf W J hi c A B y z a) → win rel g n (fibreOf W J hi c A B y z) :=
  (adaptiveIff W J hi c A B rel g n).symm

theorem finerBudget (A B : List TopW) (n : ℕ)
    (refines : ∀ a b, forgetExtra W J hi A B a = forgetExtra W J hi A B b →
      f a = f b → c a = c b) (h : budget W J hi rel g c A B n) :
    budget W J hi rel g f A B n := by
  rw [budgetIff] at h ⊢
  rintro y z ⟨a,ha⟩
  have e : ∃ b, fibreOf W J hi c A B y (c a) b := ⟨a,ha.1,rfl⟩
  refine winTransfer rel g ⟨a,ha⟩ ?_ le_rfl (h y (c a) e)
  exact fun b hb => ⟨hb.1,refines b a (hb.1.trans ha.1.symm) (hb.2.trans ha.2.symm)⟩

theorem optimalCost (A B : List TopW) (h : ∃ n, budget W J hi rel g c A B n) :
    ∃! n, optimalAt (budget W J hi rel g c A B) n :=
  uniqueDepth _ h

theorem costOrder (A B : List TopW) (n k : ℕ)
    (refines : ∀ a b, forgetExtra W J hi A B a = forgetExtra W J hi A B b →
      f a = f b → c a = c b)
    (coarse : optimalAt (budget W J hi rel g c A B) n)
    (fine : optimalAt (budget W J hi rel g f A B) k) : k ≤ n :=
  fine.2 n (finerBudget W J hi rel g c f A B n refines coarse.1)

theorem compressionLoss (A B : List TopW) (n : ℕ) :
    ¬ budget W J hi rel g c A B n ↔
      ∃ y z, (∃ a, fibreOf W J hi c A B y z a) ∧ ¬ win rel g n (fibreOf W J hi c A B y z) := by
  rw [budgetIff]
  constructor
  · intro fail
    by_contra e
    exact fail fun y z live => Classical.byContradiction fun bad => e ⟨y,z,live,bad⟩
  · rintro ⟨y,z,live,bad⟩ h
    exact bad (h y z live)

theorem fullInformation (A B : List TopW) :
    optimalAt (budget W J hi rel g g A B) 0 := by
  exact ⟨⟨fun _ d => .done d,fun _ _ => by simp [within],fun _ => by simp [correct]⟩,
    fun _ _ => Nat.zero_le _⟩

theorem noStrategyIff (A B : List TopW) :
    (¬ ∃ p : Signal W J → M → Plan R D,
      ∀ a, correct rel g (p (forgetExtra W J hi A B a) (c a)) a) ↔
    ∃ y z, ∃ F : (Signal W J → Prop) → Prop, (∃ a, fibreOf W J hi c A B y z a) ∧ F (fibreOf W J hi c A B y z) ∧
      ∀ T, F T → blocked (stationary rel) g F T := by
  constructor
  · intro h
    by_contra noTrap
    have all : ∀ y z, ∃ p, solves rel g (fibreOf W J hi c A B y z) p := by
      intro y z
      by_cases e : ∃ a, fibreOf W J hi c A B y z a
      · by_contra bad
        obtain ⟨F,b,k⟩ := (staticTrapIff g rel _ e).mp bad
        exact noTrap ⟨y,z,F,e,b,k⟩
      · exact ⟨.done (g (blank W J)),fun a ha => (e ⟨a,ha⟩).elim⟩
    choose p s using all
    exact h ⟨p,fun a => s _ _ a ⟨rfl,rfl⟩⟩
  · rintro ⟨y,z,F,e,b,k⟩ ⟨p,h⟩
    refine (staticTrapIff g rel _ e).mpr ⟨F,b,k⟩ ⟨p y z,?_⟩
    rintro a ⟨rfl,rfl⟩
    exact h a
end Signals
end
#print axioms afterRead
#print axioms enabled
#print axioms accepts
#print axioms blocked
#print axioms lostSet
#print axioms trapSound
#print axioms lossClosed
#print axioms greatestTrap
#print axioms lossFixed
#print axioms trapIff
#print axioms stationary
#print axioms stationaryIff
#print axioms staticTrapIff
#print axioms extendDepth
#print axioms finiteDepth
#print axioms winTransfer
#print axioms optimalAt
#print axioms uniqueDepth
#print axioms optimalQuery
#print axioms finiteTrapIff
#print axioms depthClasses
#print axioms rangeRead
#print axioms countdown
#print axioms countdownOK
#print axioms rangeLower
#print axioms strictGap
#print axioms budget
#print axioms budgetIff
#print axioms finerBudget
#print axioms optimalCost
#print axioms costOrder
#print axioms compressionLoss
#print axioms fullInformation
#print axioms noStrategyIff
end KUOS.Architecture.DependentOriginationEtaV108
