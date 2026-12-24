import KUOS.Architecture.DependentOriginationEtaV110
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Categories of observation words and maximal safety policies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV111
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

open KUOS.Architecture.DependentOriginationEtaV108
open KUOS.Architecture.DependentOriginationEtaV109

open KUOS.Architecture.DependentOriginationEtaV110

section Regions
variable {X : Type u} {Q : Type w} {R : Q → Type v}
  (step : ∀ q, X → R q → X → Prop) {D : Type t} (g : X → D)

/-- Objects are families of candidate sets satisfying a chosen invariant.
The transition law is an index. No choice of a global observation is required. -/
structure Region (step : ∀ q, X → R q → X → Prop) (I : (X → Prop) → Prop) where
  holds : (X → Prop) → Prop
  sound : ∀ S, holds S → I S

variable {I : (X → Prop) → Prop}

def carries (A B : Region step I) (xs : List Q) :=
  ∀ S, A.holds S → guarantee step xs B.holds S

theorem carryComp (A B C₁ : Region step I) (xs ys : List Q)
    (a : carries step A B xs) (b : carries step B C₁ ys) :
    carries step A C₁ (xs ++ ys) := by
  intro S h
  apply (concatenate step xs ys C₁.holds S).mpr
  obtain ⟨e,k⟩ := (endpointTest step xs B.holds S).mp (a S h)
  exact (endpointTest step xs _ S).mpr ⟨e,fun T t₁ => b T (k T t₁)⟩

instance wordCategory (J₁ : (X → Prop) → Prop) : Category.{w} (Region step J₁) where
  Hom A B := {xs : List Q // carries step A B xs}
  id A := ⟨[],fun S h => by rw [guarantee]; exact h⟩
  comp f k := ⟨f.val ++ k.val,carryComp step _ _ _ _ _ f.property k.property⟩
  id_comp := by intros; apply Subtype.ext; exact List.nil_append _
  comp_id := by intros; apply Subtype.ext; exact List.append_nil _
  assoc := by intros; apply Subtype.ext; exact List.append_assoc _ _ _

def wordOf {A B : Region step I} (f : A ⟶ B) : List Q := f.val

theorem wordComp {A B C₁ : Region step I} (f : A ⟶ B) (k : B ⟶ C₁) :
    wordOf step (f ≫ k) = wordOf step f ++ wordOf step k := rfl

theorem noInverseWord {A B : Region step I} (f : A ⟶ B) (k : B ⟶ A)
    (h : f ≫ k = 𝟙 A) : wordOf step f = [] ∧ wordOf step k = [] := by
  have e : wordOf step f ++ wordOf step k = [] := congrArg (wordOf step) h
  exact List.append_eq_nil_iff.mp e

/-- Forget only the proof of the invariant. -/
def inclusion (J₁ : (X → Prop) → Prop) :
    Region step J₁ ⥤ Region step (fun _ => True) where
  obj A := ⟨A.holds,fun _ _ => trivial⟩
  map f := ⟨f.val,f.property⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def inclusionFull (J₁ : (X → Prop) → Prop) : (inclusion step J₁).FullyFaithful where
  preimage f := ⟨f.val,f.property⟩
  map_preimage _ := rfl
  preimage_map _ := rfl

def recoverable (S : X → Prop) := ¬ lostSet step g S

theorem allSafeArrows (A B : Region step (recoverable step g)) (f : A ⟶ B)
    (S : X → Prop) (h : A.holds S) : safeWord step g (wordOf step f) S := by
  obtain ⟨e,k⟩ := (endpointTest step (wordOf step f) B.holds S).mp (f.property S h)
  exact (safeChoice step g _ _).mpr ⟨e,fun T b => B.sound T (k T b)⟩

/-- Any object family of a safe subcategory is constrained by its identity arrows. -/
theorem greatestObjects (objects : Region step (fun _ => True) → Prop)
    (arrows : ∀ A B : Region step (fun _ => True), (A ⟶ B) → Prop)
    (ids : ∀ A, objects A → arrows A A (𝟙 A))
    (sound : ∀ A B f, arrows A B f → ∀ S, A.holds S → safeWord step g (wordOf step f) S)
    (A : Region step (fun _ => True)) (a : objects A) :
    ∃ B : Region step (recoverable step g), (inclusion step (recoverable step g)).obj B = A := by
  have k : ∀ S, A.holds S → recoverable step g S := by
    intro S h
    have e := sound A A (𝟙 A) (ids A a) S h
    change guarantee step [] (fun T => ¬ lostSet step g T) S at e
    rw [guarantee] at e
    exact e
  exact ⟨⟨A.holds,k⟩,rfl⟩

def imageFamily (A : Region step I) (xs : List Q) (T : X → Prop) :=
  ∃ S, A.holds S ∧ endpoint step xs S T

theorem leastTarget (A B : Region step I) (xs : List Q) :
    carries step A B xs ↔
    (∀ S, A.holds S → executable step xs S) ∧
      ∀ T, imageFamily step A xs T → B.holds T := by
  constructor
  · intro h
    refine ⟨fun S a => ((endpointTest step xs _ S).mp (h S a)).1,?_⟩
    rintro T ⟨S,a,b⟩
    exact ((endpointTest step xs _ S).mp (h S a)).2 T b
  · rintro ⟨e,k⟩ S a
    exact (endpointTest step xs _ S).mpr ⟨e S a,fun T b => k T ⟨S,a,b⟩⟩

theorem arrowIff (A : Region step (recoverable step g)) (xs : List Q) :
    (∃ B : Region step (recoverable step g), ∃ f : A ⟶ B, wordOf step f = xs) ↔
    ∀ S, A.holds S → safeWord step g xs S := by
  constructor
  · rintro ⟨B,f,rfl⟩
    exact allSafeArrows step g A B f
  · intro h
    have ok : ∀ T, imageFamily step A xs T → recoverable step g T := by
      rintro T ⟨S,a,e⟩
      exact ((safeChoice step g xs S).mp (h S a)).2 T e
    let B : Region step (recoverable step g) := ⟨imageFamily step A xs,ok⟩
    have k := (leastTarget step A B xs).mpr
      ⟨fun S a => ((safeChoice step g xs S).mp (h S a)).1,fun _ b => b⟩
    exact ⟨B,⟨xs,k⟩,rfl⟩

theorem factorAtCut (A B : Region step (recoverable step g)) (xs ys : List Q)
    (f : A ⟶ B) (eq : wordOf step f = xs ++ ys) :
    ∃ U : Region step (recoverable step g), ∃ p : A ⟶ U, ∃ k : U ⟶ B,
      wordOf step p = xs ∧ wordOf step k = ys ∧ p ≫ k = f ∧ U.holds = imageFamily step A xs := by
  have h : carries step A B (xs ++ ys) := eq ▸ (show carries step A B (wordOf step f) from f.property)
  have pre : ∀ S, A.holds S → safeWord step g xs S := by
    intro S a
    apply safePrefix step g xs ys S
    rw [← eq]
    exact allSafeArrows step g A B f S a
  have ok : ∀ T, imageFamily step A xs T → recoverable step g T := by
    rintro T ⟨S,a,e⟩
    exact ((safeChoice step g xs S).mp (pre S a)).2 T e
  let U : Region step (recoverable step g) := ⟨imageFamily step A xs,ok⟩
  have p := (leastTarget step A U xs).mpr
    ⟨fun S a => ((safeChoice step g xs S).mp (pre S a)).1,fun _ b => b⟩
  have k : carries step U B ys := by
    rintro T ⟨S,a,e⟩
    exact ((endpointTest step xs _ S).mp ((concatenate step xs ys B.holds S).mp (h S a))).2 T e
  refine ⟨U,⟨xs,p⟩,⟨ys,k⟩,rfl,rfl,?_,rfl⟩
  apply Subtype.ext
  exact eq.symm

theorem contextualTransport (A B : Region step I) (pre xs ys tail : List Q)
    (swap : ∀ S, A.holds S → ∀ T, endpoint step pre S T → interchangeable step xs ys T) :
    carries step A B (pre ++ (xs ++ tail)) ↔ carries step A B (pre ++ (ys ++ tail)) := by
  exact ⟨fun h S a => (exchangeInContext step pre xs ys tail S (swap S a) B.holds).mp (h S a),
    fun h S a => (exchangeInContext step pre xs ys tail S (swap S a) B.holds).mpr (h S a)⟩
end Regions

section Policies
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)

/-- Controllers may stop if an answer is already known. -/
def permits (S : X → Prop) (q : Q) := (∃ a, S a) ∧ canStart step g S q

theorem permitsIff (S : X → Prop) (q : Q) :
    permits step g S q ↔ (∃ a, S a) ∧ enabled step S q ∧
       ∀ r, ¬ lostSet step g (afterRead step S q r) := by
  exact ⟨fun h => ⟨h.1,(startIff step g S h.1 q).mp h.2⟩,
    fun h => ⟨h.1,(startIff step g S h.1 q).mpr h.2⟩⟩

def obeys (policy : (X → Prop) → Q → Prop) : Plan R D → (X → Prop) → Prop
  | .done _, _ => True
  | .ask q k, S => policy S q ∧ ∀ r, (∃ b, afterRead step S q r b) →
      obeys policy (k r) (afterRead step S q r)

theorem keepAllPlans (p : Plan R D) (S : X → Prop) (live : ∃ a, S a)
    (ok : accepts step g p S) : obeys step (permits step g) p S := by
  induction p generalizing S with
  | done d => simp [obeys]
  | ask q k ih =>
    rw [obeys]
    refine ⟨⟨live,k,ok⟩,?_⟩
    rw [accepts] at ok
    exact fun r e => ih r _ e (ok.2 r e)

theorem policyMaximum (policy : (X → Prop) → Q → Prop) :
    (∀ S q, policy S q → permits step g S q) ↔
    ∀ S q, policy S q → (∃ a, S a) ∧ safeWord step g [q] S := by
  constructor
  · intro h S q e
    obtain ⟨a,k⟩ := h S q e
    exact ⟨a,(singletonIff step g q S a).mpr k⟩
  · intro h S q e
    obtain ⟨a,k⟩ := h S q e
    exact ⟨a,(singletonIff step g q S a).mp k⟩

theorem policyProgress (S : X → Prop) (live : ∃ a, S a) :
    recoverable step g S ↔ flatAnswer g S ∨ ∃ q, permits step g S q := by
  constructor
  · intro h
    have solv : ∃ p, accepts step g p S := Classical.byContradiction fun n => h ⟨live,n⟩
    obtain ⟨p,hp⟩ := solv
    cases p with
    | done d =>
      rw [accepts] at hp
      exact .inl ⟨d,hp⟩
    | ask q k => exact .inr ⟨q,live,k,hp⟩
  · rintro (⟨d,k⟩ | ⟨q,_,k,h⟩) l₁
    · exact l₁.2 ⟨.done d,by rw [accepts]; exact k⟩
    · exact l₁.2 ⟨.ask q k,h⟩

/-- For mandatory continuation, the external menu may depend on candidates. -/
variable (menu : (X → Prop) → Q → Prop)

def viableStep (F : (X → Prop) → Prop) (S : X → Prop) (q : Q) :=
  menu S q ∧ enabled step S q ∧
    ∀ r, (∃ b, afterRead step S q r b) → F (afterRead step S q r)

def viable (F : (X → Prop) → Prop) (S : X → Prop) :=
  (∃ a, S a) ∧ recoverable step g S ∧ ∃ q, viableStep step menu F S q

def kernelSet (S : X → Prop) :=
  ∃ F : (X → Prop) → Prop, F S ∧ ∀ T, F T → viable step g menu F T

theorem kernelGreatest (F : (X → Prop) → Prop)
    (h : ∀ S, F S → viable step g menu F S) (S : X → Prop) (e : F S) :
    kernelSet step g menu S := ⟨F,e,h⟩

theorem kernelClosed (S : X → Prop) (e : kernelSet step g menu S) :
    viable step g menu (kernelSet step g menu) S := by
  obtain ⟨F,a,h⟩ := e
  obtain ⟨live,ok,q,m,en,k⟩ := h S a
  exact ⟨live,ok,q,m,en,fun r b => kernelGreatest step g menu F h _ (k r b)⟩

theorem kernelFixed (S : X → Prop) :
    kernelSet step g menu S ↔ viable step g menu (kernelSet step g menu) S := by
  refine ⟨kernelClosed step g menu S,?_⟩
  intro h
  let F := viable step g menu (kernelSet step g menu)
  refine kernelGreatest step g menu F ?_ S h
  intro T e
  obtain ⟨live,ok,q,m,en,k⟩ := e
  exact ⟨live,ok,q,m,en,fun r b => kernelClosed step g menu _ (k r b)⟩

def continuing (S : X → Prop) (q : Q) :=
  kernelSet step g menu S ∧ viableStep step menu (kernelSet step g menu) S q

theorem continuingSafe (S : X → Prop) (q : Q) (h : continuing step g menu S q) :
    permits step g S q := by
  have e := kernelClosed step g menu S h.1
  refine (permitsIff step g S q).mpr ⟨e.1,h.2.2.1,?_⟩
  intro r l₁
  exact (kernelClosed step g menu _ (h.2.2.2 r l₁.1)).2.1 l₁

theorem continuingMaximum (F : (X → Prop) → Prop) (policy : (X → Prop) → Q → Prop)
    (safe : ∀ S, F S → (∃ a, S a) ∧ recoverable step g S)
    (total : ∀ S, F S → ∃ q, policy S q)
    (closed : ∀ S q, F S → policy S q → viableStep step menu F S q)
    (S : X → Prop) (q : Q) (a : F S) (p : policy S q) : continuing step g menu S q := by
  have sub : ∀ T, F T → kernelSet step g menu T := by
    apply kernelGreatest step g menu F
    intro T h
    obtain ⟨u₁,k⟩ := total T h
    exact ⟨(safe T h).1,(safe T h).2,u₁,closed T u₁ h k⟩
  obtain ⟨m,en,k⟩ := closed S q a p
  exact ⟨sub S a,m,en,fun r b => sub _ (k r b)⟩

theorem feedbackExists :
    ∃ chooseAction : {S // kernelSet step g menu S} → Q,
      ∀ S, continuing step g menu S.val (chooseAction S) := by
  have e : ∀ S : {S // kernelSet step g menu S}, ∃ q, continuing step g menu S.val q := by
    intro S
    obtain ⟨q,k⟩ := (kernelClosed step g menu _ S.property).2.2
    exact ⟨q,S.property,k⟩
  choose f hf using e
  exact ⟨f,hf⟩

theorem emptyMenu (S : X → Prop) (h : ∀ q, ¬ menu S q) : ¬ kernelSet step g menu S := by
  intro e
  obtain ⟨q,m,_,_⟩ := (kernelClosed step g menu S e).2.2
  exact h q m

theorem prefixPolicy (xs : List Q) (S : X → Prop) (live : ∃ a, S a) :
    safeWord step g xs S ↔ ∃ p, follows step xs p S ∧ accepts step g p S ∧
      obeys step (permits step g) p S := by
  rw [continuationIff step g xs S live]
  exact ⟨fun ⟨p,f,h⟩ => ⟨p,f,h,keepAllPlans step g p S live h⟩,
    fun ⟨p,f,h,_⟩ => ⟨p,f,h⟩⟩
end Policies

section Robust
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)

/-- Safety even when every finite word is allowed. -/
def robust (S : X → Prop) := ∀ xs, safeWord step g xs S

def robustRegion : Region step (recoverable step g) where
  holds := robust step g
  sound S h := by
    have e := h []
    simpa only [safeWord,guarantee,recoverable] using e

theorem robustEnd (xs : List Q) : carries step (robustRegion step g) (robustRegion step g) xs := by
  apply (leastTarget step _ _ xs).mpr
  constructor
  · intro S a
    exact ((safeChoice step g xs S).mp (a xs)).1
  · rintro T ⟨S,a,e⟩ ys
    have k := (concatenate step xs ys (fun U => ¬ lostSet step g U) S).mp (a (xs ++ ys))
    exact ((endpointTest step xs _ S).mp k).2 T e

def wordEnd (xs : List Q) : robustRegion step g ⟶ robustRegion step g :=
  ⟨xs,robustEnd step g xs⟩

theorem endAppend (xs ys : List Q) :
    wordEnd step g (xs ++ ys) = wordEnd step g xs ≫ wordEnd step g ys := rfl

theorem greatestRobust (A : Region step (recoverable step g))
    (h : ∀ q, carries step A A [q]) (S : X → Prop) (a : A.holds S) : robust step g S := by
  have all : ∀ xs, carries step A A xs := by
    intro xs
    induction xs with
    | nil => exact fun T k => by rw [guarantee]; exact k
    | cons q xs ih => exact carryComp step A A A [q] xs (h q) ih
  exact fun xs => allSafeArrows step g A A ⟨xs,all xs⟩ S a

theorem noncommutingEnds (q p : Q) (diff : q ≠ p) :
    wordEnd step g [q] ≫ wordEnd step g [p] ≠ wordEnd step g [p] ≫ wordEnd step g [q] := by
  intro e
  have h : [q,p] = [p,q] := congrArg (wordOf step) e
  exact diff (List.cons.inj h).1

theorem forcedOrChoice (S : X → Prop) (live : ∃ a, S a) (h : robust step g S)
    (act : Nonempty Q) : kernelSet step g (fun _ _ => True) S := by
  refine kernelGreatest step g (fun _ _ => True)
    (fun T => (∃ a, T a) ∧ robust step g T) ?_ S ⟨live,h⟩
  rintro T ⟨e,k⟩
  obtain ⟨q⟩ := act
  have next := robustEnd step g [q] T k
  rw [guarantee] at next
  refine ⟨e,(robustRegion step g).sound T k,q,trivial,next.1,?_⟩
  intro r b
  have v₁ := next.2 r b
  rw [guarantee] at v₁
  exact ⟨b,v₁⟩
end Robust

section Concrete
variable {M : Type l}

theorem traceStrict (A B : List TopW) (write : Signal W J)
    (diff : ¬ Subsingleton (Increment W J A B)) :
    let s := machine (forgetExtra W J hi A B) write
    let S := initial (fun _ : Signal W J => True)
    kernelSet s Prod.fst (fun _ _ => True) S ∧ ¬ robust s Prod.fst S ∧
      ¬ interchangeable s [false,true] [true,false] S := by
  let s := machine (forgetExtra W J hi A B) write
  let S := initial (fun _ : Signal W J => True)
  have live : ∃ a, S a := ⟨(write,write),trivial,rfl⟩
  have read : safeWord s Prod.fst [false] S := readSafe _ _ [] _
  have ok : recoverable s Prod.fst S := by
    have e := safePrefix s Prod.fst [] [false] S read
    simpa only [recoverable,safeWord,guarantee] using e
  refine ⟨?_,?_,orderWitness W J hi A B write [] diff⟩
  · apply (kernelFixed s Prod.fst (fun _ _ => True) S).mpr
    refine ⟨live,ok,false,trivial,totalDevice _ _ _ _,?_⟩
    intro r e
    refine forcedOrChoice s Prod.fst _ e ?_ ⟨false⟩
    intro xs
    have k : safeWord s Prod.fst (false :: xs) S := readSafe _ _ xs _
    unfold safeWord at k
    rw [guarantee] at k
    exact k.2 r e
  · intro h
    exact diff ((blindIff W J hi A B write).mp ((singletonIff s Prod.fst true S live).mp (h [true])))

theorem robustCapacity (A B : List TopW) (write : Signal W J) :
    (∃ c : Retained W J A → M, ∀ z, (robustRegion (machine (forgetExtra W J hi A B) write)
      Prod.fst).holds (initial (fun a => c (keepPart W J hi A a) = z))) ↔
    Nonempty (Increment W J A B ↪ M) := by
  rw [← allWordsCapacity W J hi A B write]
  exact ⟨fun ⟨c,h⟩ => ⟨c,fun xs z => h z xs⟩,fun ⟨c,h⟩ => ⟨c,fun z xs => h xs z⟩⟩
end Concrete
end
#print axioms Region
#print axioms carries
#print axioms carryComp
#print axioms wordCategory
#print axioms wordOf
#print axioms wordComp
#print axioms noInverseWord
#print axioms inclusion
#print axioms inclusionFull
#print axioms recoverable
#print axioms allSafeArrows
#print axioms greatestObjects
#print axioms imageFamily
#print axioms leastTarget
#print axioms arrowIff
#print axioms factorAtCut
#print axioms contextualTransport
#print axioms permits
#print axioms permitsIff
#print axioms obeys
#print axioms keepAllPlans
#print axioms policyMaximum
#print axioms policyProgress
#print axioms viableStep
#print axioms viable
#print axioms kernelSet
#print axioms kernelGreatest
#print axioms kernelClosed
#print axioms kernelFixed
#print axioms continuing
#print axioms continuingSafe
#print axioms continuingMaximum
#print axioms feedbackExists
#print axioms emptyMenu
#print axioms prefixPolicy
#print axioms robust
#print axioms robustRegion
#print axioms robustEnd
#print axioms wordEnd
#print axioms endAppend
#print axioms greatestRobust
#print axioms noncommutingEnds
#print axioms forcedOrChoice
#print axioms traceStrict
#print axioms robustCapacity
end KUOS.Architecture.DependentOriginationEtaV111
