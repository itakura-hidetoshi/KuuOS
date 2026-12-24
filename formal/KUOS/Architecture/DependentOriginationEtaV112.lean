import KUOS.Architecture.DependentOriginationEtaV111
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Safe factorisation, adaptive policies, terminating ranks and eta.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV112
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

open KUOS.Architecture.DependentOriginationEtaV111

section Universal
universe a b
variable {X : Type u} {Q : Type w} {R : Q → Type v}
  (step : ∀ q, X → R q → X → Prop) {D : Type t} (g : X → D)
  {K : Type a} [Category.{b} K]

def lands (F : K ⥤ Region step (fun _ => True)) :=
  ∀ k S, (F.obj k).holds S → recoverable step g S

def restrictSafe (F : K ⥤ Region step (fun _ => True)) (h : lands step g F) :
    K ⥤ Region step (recoverable step g) where
  obj k := ⟨(F.obj k).holds,h k⟩
  map f := ⟨(F.map f).val,(F.map f).property⟩
  map_id k := by
    apply Subtype.ext
    exact congrArg (wordOf step) (F.map_id k)
  map_comp f k := by
    apply Subtype.ext
    exact congrArg (wordOf step) (F.map_comp f k)

def modelsEquiv :
    (K ⥤ Region step (recoverable step g)) ≃
      {F : K ⥤ Region step (fun _ => True) // lands step g F} where
  toFun F := ⟨F ⋙ inclusion step (recoverable step g),fun k => (F.obj k).sound⟩
  invFun F := restrictSafe step g F.val F.property
  left_inv _ := rfl
  right_inv _ := rfl

theorem factorUnique (F : K ⥤ Region step (fun _ => True)) :
    lands step g F ↔ ∃! L : K ⥤ Region step (recoverable step g),
      L ⋙ inclusion step (recoverable step g) = F := by
  constructor
  · intro h
    refine ⟨restrictSafe step g F h,rfl,?_⟩
    intro L e
    apply (modelsEquiv (K := K) step g).injective
    exact Subtype.ext e
  · rintro ⟨L,rfl,_⟩
    exact fun k => (L.obj k).sound

theorem arrowCriterion (F : K ⥤ Region step (fun _ => True)) :
    lands step g F ↔ ∀ i j (f : i ⟶ j) S, (F.obj i).holds S →
      safeWord step g (wordOf step (F.map f)) S := by
  constructor
  · intro h i j f
    exact allSafeArrows step g _ _ ((restrictSafe step g F h).map f)
  · intro h i S a
    have e := h i i (𝟙 i) S a
    rw [F.map_id] at e
    change guarantee step [] (fun T => ¬ lostSet step g T) S at e
    rw [guarantee] at e
    exact e

variable (F G : K ⥤ Region step (recoverable step g))

def liftTransformation
    (α : F ⋙ inclusion step (recoverable step g) ⟶ G ⋙ inclusion step (recoverable step g)) :
    F ⟶ G where
  app i := (inclusionFull step (recoverable step g)).preimage (α.app i)
  naturality i j f := by
    apply Subtype.ext
    exact congrArg (wordOf step) (α.naturality f)

def transformationEquiv :
    (F ⟶ G) ≃ (F ⋙ inclusion step (recoverable step g) ⟶ G ⋙ inclusion step (recoverable step g)) where
  toFun α :=
    { app := fun i => (inclusion step (recoverable step g)).map (α.app i)
      naturality := by
        intro i j f
        apply Subtype.ext
        exact congrArg (wordOf step) (α.naturality f) }
  invFun := liftTransformation step g F G
  left_inv _ := rfl
  right_inv _ := rfl

theorem factorNatural (H : K ⥤ Region step (fun _ => True)) (h : lands step g H)
    {L : Type a} [Category.{b} L] (P : L ⥤ K) :
    P ⋙ restrictSafe step g H h =
      restrictSafe step g (P ⋙ H) (fun k => h (P.obj k)) := rfl
end Universal

section Change
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (old newStep : ∀ q, X → R q → X → Prop) (g : X → D)

/-- Remove possible transitions, preserving availability on each old enabled input. -/
def refinesLaw :=
  (∀ q a r b, newStep q a r b → old q a r b) ∧
  ∀ q a, (∃ r b, old q a r b) → ∃ r b, newStep q a r b

theorem childSub (h : refinesLaw old newStep) {S T : X → Prop}
    (sub : ∀ a, T a → S a) (q : Q) (r : R q) :
    ∀ b, afterRead newStep T q r b → afterRead old S q r b := by
  rintro b ⟨a,u₁,e⟩
  exact ⟨a,sub a u₁,h.1 q a r b e⟩

theorem planTransfer (h : refinesLaw old newStep) (p : Plan R D)
    (S T : X → Prop) (sub : ∀ a, T a → S a) (ok : accepts old g p S) :
    accepts newStep g p T := by
  induction p generalizing S T with
  | done d =>
    rw [accepts] at ok ⊢
    exact fun a e => ok a (sub a e)
  | ask q k ih =>
    rw [accepts] at ok ⊢
    refine ⟨fun a e => h.2 q a (ok.1 a (sub a e)),?_⟩
    rintro r ⟨b,e⟩
    have f := childSub old newStep h sub q r
    exact ih r _ _ f (ok.2 r ⟨b,f b e⟩)

theorem recoveryTransfer (h : refinesLaw old newStep) (S T : X → Prop)
    (sub : ∀ a, T a → S a) (ok : recoverable old g S) : recoverable newStep g T := by
  intro bad
  obtain ⟨a,e⟩ := bad.1
  apply ok
  refine ⟨⟨a,sub a e⟩,?_⟩
  rintro ⟨p,k⟩
  exact bad.2 ⟨p,planTransfer old newStep g h p S T sub k⟩

def downRegion (h : refinesLaw old newStep) (A : Region old (recoverable old g)) :
    Region newStep (recoverable newStep g) where
  holds T := ∃ S, A.holds S ∧ ∀ a, T a → S a
  sound := by
    rintro T ⟨S,k,sub⟩
    exact recoveryTransfer old newStep g h S T sub (A.sound S k)

theorem wordTransfer (h : refinesLaw old newStep) (xs : List Q)
    (P : (X → Prop) → Prop) (S T : X → Prop) (sub : ∀ a, T a → S a)
    (ok : guarantee old xs P S) :
    guarantee newStep xs (fun U => ∃ V, P V ∧ ∀ a, U a → V a) T := by
  induction xs generalizing S T with
  | nil =>
    rw [guarantee] at ok ⊢
    exact ⟨S,ok,sub⟩
  | cons q xs ih =>
    rw [guarantee] at ok ⊢
    refine ⟨fun a e => h.2 q a (ok.1 a (sub a e)),?_⟩
    rintro r ⟨b,e⟩
    have f := childSub old newStep h sub q r
    exact ih _ _ f (ok.2 r ⟨b,f b e⟩)

def changeFunctor (h : refinesLaw old newStep) :
    Region old (recoverable old g) ⥤ Region newStep (recoverable newStep g) where
  obj := downRegion old newStep g h
  map {A B} f := ⟨wordOf old f,by
    rintro T ⟨S,k,sub⟩
    exact wordTransfer old newStep h _ B.holds S T sub (f.property S k)⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem kernelTransfer (h : refinesLaw old newStep)
    (menu : (X → Prop) → Q → Prop)
    (hereditary : ∀ S T, (∀ a, T a → S a) → ∀ q, menu S q → menu T q)
    (S : X → Prop) (k : kernelSet old g menu S) : kernelSet newStep g menu S := by
  let F := fun T : X → Prop => (∃ a, T a) ∧ ∃ U, kernelSet old g menu U ∧ ∀ a, T a → U a
  refine kernelGreatest newStep g menu F ?_ S
    ⟨(kernelClosed old g menu S k).1,S,k,fun _ e => e⟩
  rintro T ⟨live,U,e,sub⟩
  obtain ⟨_,ok,q,m,en,next⟩ := kernelClosed old g menu U e
  refine ⟨live,recoveryTransfer old newStep g h U T sub ok,q,hereditary U T sub q m,
    fun a t₁ => h.2 q a (en a (sub a t₁)),?_⟩
  rintro r ⟨b,t₁⟩
  have f := childSub old newStep h sub q r
  exact ⟨⟨b,t₁⟩,_,next r ⟨b,f b t₁⟩,f⟩
end Change

section Strategies
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)
  {A B E : Type l}

/-- Substitution preserves each query and each separate response branch. -/
def graft (k : A → Plan R B) : Plan R A → Plan R B
  | .done a => k a
  | .ask q f => .ask q (fun r => graft k (f r))

theorem graftId (p : Plan R A) : graft Plan.done p = p := by
  induction p with
  | done a => rfl
  | ask q f ih =>
    rw [graft]
    exact congrArg (Plan.ask q) (funext ih)

theorem graftAssoc (p : Plan R A) (k : A → Plan R B) (h : B → Plan R E) :
    graft h (graft k p) = graft (fun a => graft h (k a)) p := by
  induction p with
  | done a => rfl
  | ask q f ih =>
    rw [graft,graft,graft]
    exact congrArg (Plan.ask q) (funext ih)

def passes (post : A → (X → Prop) → Prop) : Plan R A → (X → Prop) → Prop
  | .done a, S => post a S
  | .ask q k, S => enabled step S q ∧ ∀ r, (∃ b, afterRead step S q r b) →
      passes post (k r) (afterRead step S q r)

theorem passesGraft (p : Plan R A) (k : A → Plan R B) (post : B → (X → Prop) → Prop)
    (S : X → Prop) :
    passes step post (graft k p) S ↔ passes step (fun a => passes step post (k a)) p S := by
  induction p generalizing S with
  | done a => simp only [graft,passes]
  | ask q f ih => simp only [graft,passes,ih]

theorem passesMono (p : Plan R A) (P H : A → (X → Prop) → Prop) (S : X → Prop)
    (sub : ∀ a T, P a T → H a T) (ok : passes step P p S) : passes step H p S := by
  induction p generalizing S with
  | done a =>
    rw [passes] at ok ⊢
    exact sub a S ok
  | ask q k ih =>
    rw [passes] at ok ⊢
    exact ⟨ok.1,fun r e => ih r _ (ok.2 r e)⟩

/-- Public boundary information selects the continuation, never a hidden state. -/
structure Port (step : ∀ q, X → R q → X → Prop) (g : X → D) where
  Out : Type l
  valid : Out → (X → Prop) → Prop
  safe : ∀ a S, valid a S → recoverable step g S

def routes (U V : Port.{u,w,v,t,l} step g) (f : U.Out → Plan R V.Out) :=
  ∀ a S, U.valid a S → passes step V.valid (f a) S

theorem routeComp (U V Z : Port.{u,w,v,t,l} step g)
    (p : U.Out → Plan R V.Out) (k : V.Out → Plan R Z.Out)
    (hp : routes step g U V p) (hk : routes step g V Z k) :
    routes step g U Z (fun a => graft k (p a)) := by
  intro a S h
  exact (passesGraft step _ _ _ _).mpr (passesMono step _ _ _ _ hk (hp a S h))

instance policyCategory : Category (Port.{u,w,v,t,l} step g) where
  Hom U V := {p : U.Out → Plan R V.Out // routes step g U V p}
  id U := ⟨Plan.done,fun a S e => by rw [passes]; exact e⟩
  comp f k := ⟨fun a => graft k.val (f.val a),routeComp step g _ _ _ _ _ f.property k.property⟩
  id_comp := by intros; rfl
  comp_id := by
    intro U V f
    apply Subtype.ext
    exact funext fun a => graftId (f.val a)
  assoc := by
    intro U V Z Y f k h
    apply Subtype.ext
    exact funext fun a => graftAssoc (f.val a) k.val h.val

theorem passesRecover (P : A → (X → Prop) → Prop)
    (safe : ∀ a S, P a S → recoverable step g S) (p : Plan R A)
    (S : X → Prop) (ok : passes step P p S) :
    recoverable step g S ∧ ((∃ x, S x) → obeys step (permits step g) p S) := by
  induction p generalizing S with
  | done a =>
    rw [passes] at ok
    exact ⟨safe a S ok,fun _ => by simp [obeys]⟩
  | ask q k ih =>
    rw [passes] at ok
    have allowed : (∃ x, S x) → permits step g S q := by
      intro live
      refine (permitsIff step g S q).mpr ⟨live,ok.1,?_⟩
      intro r bad
      exact (ih r _ (ok.2 r bad.1)).1 bad
    constructor
    · intro bad
      exact (policyProgress step g S bad.1).mpr (.inr ⟨q,allowed bad.1⟩) bad
    · intro live
      rw [obeys]
      exact ⟨allowed live,fun r e => (ih r _ (ok.2 r e)).2 e⟩

def script : List Q → Plan R Unit
  | [] => .done ()
  | q :: xs => .ask q (fun _ => script xs)

theorem scriptAppend (xs ys : List Q) :
    script (R := R) (xs ++ ys) = graft (fun _ => script ys) (script xs) := by
  induction xs with
  | nil => rfl
  | cons q xs ih =>
    rw [List.cons_append,script,script,graft]
    exact congrArg (Plan.ask q) (funext fun _ => ih)

theorem scriptIff (xs : List Q) (P : (X → Prop) → Prop) (S : X → Prop) :
    passes step (fun _ => P) (script xs) S ↔ guarantee step xs P S := by
  induction xs generalizing S with
  | nil => simp only [script,passes,guarantee]
  | cons q xs ih => simp only [script,passes,guarantee,ih]

def asPort (U : Region step (recoverable step g)) : Port.{u,w,v,t,0} step g :=
  ⟨Unit,fun _ => U.holds,fun _ => U.sound⟩

def wordPolicy : Region step (recoverable step g) ⥤ Port.{u,w,v,t,0} step g where
  obj := asPort step g
  map {U V} f := ⟨fun _ => script (wordOf step f),
    fun _ S h => (scriptIff step _ V.holds S).mpr (f.property S h)⟩
  map_id _ := rfl
  map_comp f k := by
    apply Subtype.ext
    exact funext fun _ => scriptAppend (R := R) (wordOf step f) (wordOf step k)
end Strategies

section Termination
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)
  (menu : (X → Prop) → Q → Prop)

def finishes (S : X → Prop) (n : ℕ) :=
  ∃ p, within n p ∧ accepts step g p S ∧ obeys step menu p S

theorem safeFinish (S : X → Prop) (live : ∃ a, S a) (n : ℕ) :
    finishes step g menu S n ↔
    ∃ p, within n p ∧ accepts step g p S ∧ obeys step menu p S ∧ obeys step (permits step g) p S := by
  exact ⟨fun ⟨p,b,k,h⟩ => ⟨p,b,k,h,keepAllPlans step g p S live k⟩,
    fun ⟨p,b,k,h,_⟩ => ⟨p,b,k,h⟩⟩

def ranked (F : (X → Prop) → Prop) (rank : (X → Prop) → ℕ) :=
  ∀ S, F S → (∃ a, S a) ∧ (flatAnswer g S ∨
    ∃ q, menu S q ∧ enabled step S q ∧ ∀ r, (∃ a, afterRead step S q r a) →
      F (afterRead step S q r) ∧ rank (afterRead step S q r) < rank S)

theorem rankBound (F : (X → Prop) → Prop) (rank : (X → Prop) → ℕ)
    (decrease : ranked step g menu F rank) (n : ℕ) (S : X → Prop) (e : F S)
    (le : rank S ≤ n) : finishes step g menu S n := by
  induction n generalizing S with
  | zero =>
    rcases decrease S e with ⟨_,⟨d,h⟩ | ⟨q,_,en,k⟩⟩
    · exact ⟨.done d,by simp [within],by rw [accepts]; exact h,by simp [obeys]⟩
    · obtain ⟨a,ha⟩ := (decrease S e).1
      obtain ⟨r,b,u₁⟩ := en a ha
      exact (Nat.not_lt_zero _ (Nat.lt_of_lt_of_le (k r ⟨b,a,ha,u₁⟩).2 le)).elim
  | succ n ih =>
    obtain ⟨live,h⟩ := decrease S e
    rcases h with ⟨d,k⟩ | ⟨q,m₁,en,k⟩
    · exact ⟨.done d,by simp [within],by rw [accepts]; exact k,by simp [obeys]⟩
    obtain ⟨a,_⟩ := live
    have branches : ∀ r, ∃ p, within n p ∧ ((∃ b, afterRead step S q r b) →
        accepts step g p (afterRead step S q r) ∧ obeys step menu p (afterRead step S q r)) := by
      intro r
      by_cases t₁ : ∃ b, afterRead step S q r b
      · obtain ⟨f,h₁⟩ := k r t₁
        obtain ⟨p,b,u₁⟩ := ih _ f (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le h₁ le))
        exact ⟨p,b,fun _ => u₁⟩
      · exact ⟨.done (g a),by cases n <;> simp [within],fun h₁ => (t₁ h₁).elim⟩
    choose p b r₁ using branches
    refine ⟨.ask q p,?_,?_,?_⟩
    · rw [within]
      exact b
    · rw [accepts]
      exact ⟨en,fun r v₁ => (r₁ r v₁).1⟩
    · rw [obeys]
      exact ⟨m₁,fun r v₁ => (r₁ r v₁).2⟩

theorem rankIff (S : X → Prop) (live : ∃ a, S a) :
    (∃ n, finishes step g menu S n) ↔
    ∃ F : (X → Prop) → Prop, ∃ rank : (X → Prop) → ℕ, F S ∧ ranked step g menu F rank := by
  constructor
  · intro h
    let F := fun T : X → Prop => (∃ a, T a) ∧ ∃ n, finishes step g menu T n
    let rank := fun T => if k : ∃ n, finishes step g menu T n then Nat.find k else 0
    have minimal : ∀ T, F T → optimalAt (finishes step g menu T) (rank T) := by
      intro T k
      unfold rank
      rw [dif_pos k.2]
      exact ⟨Nat.find_spec k.2,fun _ e => Nat.find_min' k.2 e⟩
    refine ⟨F,rank,⟨live,h⟩,?_⟩
    intro T e
    refine ⟨e.1,?_⟩
    obtain ⟨p,b,k,u₁⟩ := (minimal T e).1
    cases p with
    | done d =>
      rw [accepts] at k
      exact .inl ⟨d,k⟩
    | ask q f =>
      rw [accepts] at k
      rw [obeys] at u₁
      refine .inr ⟨q,u₁.1,k.1,?_⟩
      intro r v₁
      cases z : rank T with
      | zero => rw [z,within] at b; exact b.elim
      | succ n =>
        rw [z,within] at b
        have fin : finishes step g menu (afterRead step T q r) n :=
          ⟨f r,b r,k.2 r v₁,u₁.2 r v₁⟩
        have a : F (afterRead step T q r) := ⟨v₁,n,fin⟩
        exact ⟨a,Nat.lt_succ_of_le ((minimal _ a).2 n fin)⟩
  · rintro ⟨F,rank,e,k⟩
    exact ⟨rank S,rankBound step g menu F rank k _ S e le_rfl⟩

theorem finiteStopIff (fin : ∀ q, Finite (R q)) (S : X → Prop) (live : ∃ a, S a) :
    (∃ p, accepts step g p S ∧ obeys step menu p S) ↔
    ∃ F : (X → Prop) → Prop, ∃ rank : (X → Prop) → ℕ, F S ∧ ranked step g menu F rank := by
  rw [← rankIff step g menu S live]
  constructor
  · rintro ⟨p,h⟩
    obtain ⟨n,b⟩ := finiteDepth fin p
    exact ⟨n,p,b,h⟩
  · rintro ⟨_,p,_,h⟩
    exact ⟨p,h⟩
end Termination

section EtaBridge
variable {X Q D : Type u} {R : Q → Type u}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)
  (V : MorphismProperty (Region step (recoverable step g)))
  (J₁ : GrothendieckTopology (LocalizedContext V))
  (iso : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (atlas : RefinementAtlas.{u,u,w} (LocalizedContext V))
  (charts : ∀ x, Nonempty (atlas.Index x))

theorem noReflection (q : Q) :
    ¬ IsIso (wordEnd step g [q]) := by
  intro h
  let f := wordEnd step g [q]
  letI : IsIso f := h
  have e : [q] = [] := (noInverseWord step f (inv f) (IsIso.hom_inv_id f)).1
  cases e

include iso in
theorem localizationBoundary (q : Q) :
    IsIso (V.Q.map (wordEnd step g [q])) ∧ ¬ IsIso (wordEnd step g [q]) :=
  ⟨iso _,noReflection step g q⟩

include iso charts in
theorem actionAtlas :
    matchesAtlas J₁ atlas ↔ ∀ x : LocalizedContext V, (⊥ : Sieve x) ∉ J₁ x :=
  matchesNonempty J₁ iso atlas charts

theorem actionEtaDomain
    (P : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := V) atlas) Cat.{u,u})
    (noEmpty : ∀ x : LocalizedContext V, (⊥ : Sieve x) ∉ J₁ x)
    (weights : ∀ L : HigherLocalizationFactorization (W := V) ((eta V atlas iso charts).comp P),
      HasWeights L.lift) :
    etaDomain V J₁ iso atlas charts P ↔ PreservesAllInternal V atlas P :=
  etaDomainIff V J₁ iso atlas charts P
    ((matchesNonempty J₁ iso atlas charts).mpr noEmpty) weights

theorem actionEtaUniversal :
    LocalAndEssential (originalRestriction V J₁ iso atlas charts) ∧
    LocalAndEssential (comparisonFunctor V J₁ iso atlas charts) ∧
    Nonempty (Bicategory.Equivalence
      ((comparisonFunctor V J₁ iso atlas charts).comp (originalRestriction V J₁ iso atlas charts))
      (stackToRaw V J₁ iso)) :=
  etaComparison V J₁ iso atlas charts
end EtaBridge
end
#print axioms lands
#print axioms restrictSafe
#print axioms modelsEquiv
#print axioms factorUnique
#print axioms arrowCriterion
#print axioms liftTransformation
#print axioms transformationEquiv
#print axioms factorNatural
#print axioms refinesLaw
#print axioms childSub
#print axioms planTransfer
#print axioms recoveryTransfer
#print axioms downRegion
#print axioms wordTransfer
#print axioms changeFunctor
#print axioms kernelTransfer
#print axioms graft
#print axioms graftId
#print axioms graftAssoc
#print axioms passes
#print axioms passesGraft
#print axioms passesMono
#print axioms Port
#print axioms routes
#print axioms routeComp
#print axioms policyCategory
#print axioms passesRecover
#print axioms script
#print axioms scriptAppend
#print axioms scriptIff
#print axioms asPort
#print axioms wordPolicy
#print axioms finishes
#print axioms safeFinish
#print axioms ranked
#print axioms rankBound
#print axioms rankIff
#print axioms finiteStopIff
#print axioms noReflection
#print axioms localizationBoundary
#print axioms actionAtlas
#print axioms actionEtaDomain
#print axioms actionEtaUniversal
end KUOS.Architecture.DependentOriginationEtaV112
