import KUOS.Architecture.DependentOriginationEtaV98
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Topology repair ordered by inclusion of the changes on each side.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV99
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
set_option maxHeartbeats 128000000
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
variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)

def transfer (T : TopW) := alongProfile (shift U W hk hi).functor T

theorem transferAt (T : TopW) (x : C) :
    Visible U (transfer W hi U hk T) x ↔ Visible W T x :=
  not_congr (alongEmpty (shift U W hk hi).functor T (U.Q.obj x))

include hi in
theorem visibleExt (T R : TopW) (h : ∀ x, Visible W T x ↔ Visible W R x) : T = R := by
  have e := (visibleProfile W T W R).mpr h
  exact le_antisymm ((boundaryOrder W R T hi).mpr fun x => (e x).mp)
    ((boundaryOrder W T R hi).mpr fun x => (e x).mpr)

theorem repairIff (T : TopW) :
    SameBoundary W U T D ↔ D = transfer W hi U hk T := by
  rw [visibleProfile]
  constructor
  · intro h
    exact visibleExt U hk _ _ fun x => (h x).symm.trans (transferAt W hi U hk T x).symm
  · rintro rfl x
    exact (transferAt W hi U hk T x).symm

theorem pairCriterion (T : TopW) :
    UniversalComparison W U T D hi hk (liveAtlas T) (liveAtlas D)
      (liveMatches T hi) (liveMatches D hk) ↔ D = transfer W hi U hk T :=
  (KUOS.Architecture.DependentOriginationEtaV89.boundaryIff W U T D hi hk
    _ _ (liveMatches T hi) (liveMatches D hk)).trans (repairIff W hi U D hk T)

theorem repairUniversal (T : TopW) :
    UniversalComparison W U T (transfer W hi U hk T) hi hk
      (liveAtlas T) (liveAtlas (transfer W hi U hk T))
      (liveMatches T hi) (liveMatches _ hk) :=
  liveUniversal W T hi U _ hk ((repairIff W hi U _ hk T).mpr rfl)

include hi in
theorem preserveIff (T : GrothendieckTopology (LocalizedContext U)) :
    (∀ R, rawAdmissible W J R → rawAdmissible U T R) ↔
      ∀ x, Visible W J x → Visible U T x := by
  classical
  rw [admissibleTransfer W U J T (fun _ _ f _ => hi (W.Q.map f))]
  unfold boundaryIncludes Visible
  exact ⟨fun h x => mt (h x), fun h x => by simpa using mt (h x)⟩

include hi in
theorem lossIff :
    (¬ ∀ R, rawAdmissible W J R → rawAdmissible U D R) ↔
      ∃ x, rawAdmissible W J (detector W x) ∧ ¬ rawAdmissible U D (detector W x) := by
  classical
  constructor
  · intro n
    rw [preserveIff W J hi U D] at n
    obtain ⟨x,v,d⟩ := show ∃ x, Visible W J x ∧ ¬ Visible U D x by
      simpa only [not_forall,exists_prop] using n
    exact ⟨x,detectorLoss W U J D x v (not_not.mp d)⟩
  · exact fun ⟨_,v,n⟩ t => n (t _ v)

include hi hk in
theorem traceFaithful (keep : ∀ x, Visible W J x → Visible U D x)
    (p q : chartEta W J hi ⟶ chartEta W J hi) :
    Nonempty ((restrictSym W J hi U D hk p).hom ≅ (restrictSym W J hi U D hk q).hom) ↔
    Nonempty (p ≅ q) := by
  rw [restrictKernel, traceIff]
  constructor
  · intro h
    funext x
    by_cases v : Visible W J x
    · exact h x (keep x v)
    · rw [traceSupported W J hi p x v,traceSupported W J hi q x v]
  · exact fun e x _ => congrFun e x

def Guard (P : C → Prop) (z : SiteW) : Prop :=
  ∃ y, P y ∧ Nonempty (W.Q.obj y ⟶ z)

include hi in
theorem guardAlong (P : C → Prop) {z t : SiteW} (f : z ⟶ t) :
    Guard W P z ↔ Guard W P t := by
  letI := hi f
  exact ⟨fun ⟨y,p,⟨g⟩⟩ => ⟨y,p,⟨g ≫ f⟩⟩,fun ⟨y,p,⟨g⟩⟩ => ⟨y,p,⟨g ≫ inv f⟩⟩⟩

def Keep (P : C → Prop) (T : TopW) : Prop :=
  ∀ x, P x → (Visible W J x ∨ Visible U D x) → Visible W T x

include hi hk in
theorem keepGuard (P : C → Prop) (T : TopW) (k : Keep W J U D P T)
    (x : C) (g : Guard W P (W.Q.obj x)) (v : Visible W J x ∨ Visible U D x) :
    Visible W T x := by
  obtain ⟨y,p,⟨f⟩⟩ := g
  apply (not_congr (emptyAlong hi T f)).mp
  apply k y p
  exact v.imp (not_congr (emptyAlong hi J f)).mpr
    (not_congr (emptyAlong hk D ((shift W U hi hk).functor.map f))).mpr

def chooseProfile (H : SiteW → Prop) (z : SiteW) : Prop :=
  let a := (⊥ : Sieve z) ∉ J z
  let b := (⊥ : Sieve ((shift W U hi hk).functor.obj z)) ∉ D ((shift W U hi hk).functor.obj z)
  (a ∧ b) ∨ (H z ∧ (a ∨ b))

def blend (H : SiteW → Prop) (e : ∀ {z t : SiteW}, (z ⟶ t) → (H z ↔ H t)) : TopW :=
  fromProfile (fun z => ¬ chooseProfile W J hi U D hk H z) (by
    intro z t f n h
    apply n
    have a := (not_congr (emptyAlong hi J f)).mp
    have b := (not_congr (emptyAlong hk D ((shift W U hi hk).functor.map f))).mp
    exact h.imp (fun k => ⟨a k.1,b k.2⟩) (fun k => ⟨(e f).mp k.1,k.2.imp a b⟩))

theorem blendAt (H : SiteW → Prop) (e : ∀ {z t : SiteW}, (z ⟶ t) → (H z ↔ H t)) (x : C) :
    Visible W (blend W J hi U D hk H e) x ↔
      (Visible W J x ∧ Visible U D x) ∨ (H (W.Q.obj x) ∧ (Visible W J x ∨ Visible U D x)) := by
  classical
  unfold Visible blend
  rw [profileEmpty,not_not]
  · rfl
  ·
    intro z t f n h
    apply n
    have a := (not_congr (emptyAlong hi J f)).mp
    have b := (not_congr (emptyAlong hk D ((shift W U hi hk).functor.map f))).mp
    exact h.imp (fun k => ⟨a k.1,b k.2⟩) (fun k => ⟨(e f).mp k.1,k.2.imp a b⟩)

def broad := blend W J hi U D hk (fun _ => True) (fun _ => Iff.rfl)
def narrow (P : C → Prop) := blend W J hi U D hk (Guard W P) (fun f => guardAlong W hi P f)
def trim (T : TopW) := blend W J hi U D hk (fun z => (⊥ : Sieve z) ∉ T z)
  (fun f => not_congr (emptyAlong hi T f))

theorem broadAt (x : C) :
    Visible W (broad W J hi U D hk) x ↔ Visible W J x ∨ Visible U D x := by
  unfold broad
  rw [blendAt W J hi U D hk (fun _ => True) (fun _ => Iff.rfl)]
  tauto

theorem narrowAt (P : C → Prop) (x : C) :
    Visible W (narrow W J hi U D hk P) x ↔ (Visible W J x ∧ Visible U D x) ∨
      (Guard W P (W.Q.obj x) ∧ (Visible W J x ∨ Visible U D x)) :=
  blendAt W J hi U D hk (Guard W P) (fun f => guardAlong W hi P f) x

theorem trimAt (T : TopW) (x : C) :
    Visible W (trim W J hi U D hk T) x ↔ (Visible W J x ∧ Visible U D x) ∨
      (Visible W T x ∧ (Visible W J x ∨ Visible U D x)) :=
  blendAt W J hi U D hk (fun z => (⊥ : Sieve z) ∉ T z) (fun f => not_congr (emptyAlong hi T f)) x

/-- Each side retains at least the agreements retained by R. -/
def Fewer (T R : TopW) : Prop :=
  ∀ x, ((Visible W J x ↔ Visible W R x) → (Visible W J x ↔ Visible W T x)) ∧
    ((Visible U D x ↔ Visible W R x) → (Visible U D x ↔ Visible W T x))

def MinimalRepair (P : C → Prop) (T : TopW) : Prop :=
  Keep W J U D P T ∧ ∀ R, Keep W J U D P R → Fewer W J U D R T → R = T

def Between (T : TopW) : Prop :=
  ∀ x, (Visible W J x ∧ Visible U D x → Visible W T x) ∧
    (Visible W T x → Visible W J x ∨ Visible U D x)

theorem trimFewer (T : TopW) : Fewer W J U D (trim W J hi U D hk T) T := by
  classical
  intro x
  rw [trimAt]
  tauto

theorem trimKeep (P : C → Prop) (T : TopW) (h : Keep W J U D P T) :
    Keep W J U D P (trim W J hi U D hk T) :=
  fun x p v => (trimAt W J hi U D hk T x).mpr (.inr ⟨h x p v,v⟩)

include hi in
theorem incomparable (T R : TopW) (b : Between W J U D T) (f : Fewer W J U D R T) :
    R = T := by
  classical
  apply visibleExt W hi
  intro x
  have v := b x
  have u := f x
  tauto

include hi hk in
theorem minimalIff (P : C → Prop) (T : TopW) :
    MinimalRepair W J U D P T ↔ Keep W J U D P T ∧ Between W J U D T := by
  classical
  constructor
  · rintro ⟨k,m⟩
    refine ⟨k,?_⟩
    have a := m _ (trimKeep W J hi U D hk P T k) (trimFewer W J hi U D hk T)
    intro x
    have e := trimAt W J hi U D hk T x
    rw [a] at e
    tauto
  · exact fun ⟨k,b⟩ => ⟨k,fun R _ f => incomparable W J hi U D T R b f⟩

theorem broadMinimal (P : C → Prop) :
    MinimalRepair W J U D P (broad W J hi U D hk) := by
  apply (minimalIff W J hi U D hk _ _).mpr
  refine ⟨fun x _ => (broadAt W J hi U D hk x).mpr,?_⟩
  intro x
  rw [broadAt]
  tauto

theorem narrowMinimal (P : C → Prop) :
    MinimalRepair W J U D P (narrow W J hi U D hk P) := by
  apply (minimalIff W J hi U D hk _ _).mpr
  constructor
  · intro x p v
    exact (narrowAt W J hi U D hk P x).mpr (.inr ⟨⟨x,p,⟨𝟙 _⟩⟩,v⟩)
  · intro x
    rw [narrowAt]
    tauto

theorem intervalIff (P : C → Prop) (T : TopW) :
    MinimalRepair W J U D P T ↔
      ∀ x, (Visible W (narrow W J hi U D hk P) x → Visible W T x) ∧
        (Visible W T x → Visible W (broad W J hi U D hk) x) := by
  rw [minimalIff W J hi U D hk]
  constructor
  · rintro ⟨k,b⟩ x
    rw [narrowAt,broadAt]
    exact ⟨fun v => v.elim (b x).1 (fun t => keepGuard W J hi U D hk P T k x t.1 t.2),(b x).2⟩
  · intro f
    constructor
    · intro x p v
      exact (f x).1 ((narrowMinimal W J hi U D hk P).1 x p v)
    · intro x
      have e := f x
      rw [narrowAt,broadAt] at e
      tauto

def FreePoint (P : C → Prop) (x : C) : Prop :=
  ¬ Guard W P (W.Q.obj x) ∧ ¬ (Visible W J x ↔ Visible U D x)

theorem endpointsDiffer (P : C → Prop) (x : C) :
    FreePoint W J U D P x ↔
      Visible W (broad W J hi U D hk) x ∧ ¬ Visible W (narrow W J hi U D hk P) x := by
  classical
  unfold FreePoint
  rw [broadAt,narrowAt]
  tauto

include hi hk in
theorem uniqueIff (P : C → Prop) :
    (∃! T, MinimalRepair W J U D P T) ↔ ¬ ∃ x, FreePoint W J U D P x := by
  classical
  constructor
  · rintro ⟨T,_,m⟩ ⟨x,f⟩
    obtain ⟨v,n⟩ := (endpointsDiffer W J hi U D hk P x).mp f
    rw [m _ (broadMinimal W J hi U D hk P), ← m _ (narrowMinimal W J hi U D hk P)] at v
    exact n v
  · intro h
    refine ⟨_,broadMinimal W J hi U D hk P,?_⟩
    intro T m
    apply visibleExt W hi
    intro x
    have a := (intervalIff W J hi U D hk P T).mp m x
    refine ⟨a.2,fun v => a.1 ?_⟩
    exact Classical.byContradiction fun n => h ⟨x,(endpointsDiffer W J hi U D hk P x).mpr ⟨v,n⟩⟩

include hi hk in
theorem nonuniqueIff (P : C → Prop) :
    (∃ T R, MinimalRepair W J U D P T ∧ MinimalRepair W J U D P R ∧ T ≠ R) ↔
      ∃ x, FreePoint W J U D P x := by
  classical
  constructor
  · rintro ⟨T,R,t,r,n⟩
    apply Classical.byContradiction
    intro h
    obtain ⟨_,_,u⟩ := (uniqueIff W J hi U D hk P).mpr h
    exact n ((u T t).trans (u R r).symm)
  · rintro ⟨x,f⟩
    obtain ⟨v,n⟩ := (endpointsDiffer W J hi U D hk P x).mp f
    refine ⟨_,_,broadMinimal W J hi U D hk P,narrowMinimal W J hi U D hk P,?_⟩
    intro e
    rw [e] at v
    exact n v

include hi hk in
theorem leastIff (P : C → Prop) :
    (∃ T, Keep W J U D P T ∧ ∀ R, Keep W J U D P R → Fewer W J U D T R) ↔
      ¬ ∃ x, FreePoint W J U D P x := by
  classical
  constructor
  · rintro ⟨T,t,f⟩
    apply (uniqueIff W J hi U D hk P).mp
    refine ⟨_,broadMinimal W J hi U D hk P,?_⟩
    intro R r
    exact (r.2 T t (f R r.1)).symm.trans
      ((broadMinimal W J hi U D hk P).2 T t (f _ (broadMinimal W J hi U D hk P).1))
  · intro h
    refine ⟨_,(broadMinimal W J hi U D hk P).1,?_⟩
    intro R k x
    rw [broadAt]
    by_cases g : Guard W P (W.Q.obj x)
    · have e := keepGuard W J hi U D hk P R k x g
      tauto
    · have e : Visible W J x ↔ Visible U D x :=
        Classical.byContradiction fun n => h ⟨x,g,n⟩
      tauto

theorem preserveBoth (T : TopW) :
    ((∀ R, rawAdmissible W J R → rawAdmissible W T R) ∧
      (∀ R, rawAdmissible U D R → rawAdmissible W T R)) ↔
      ∀ x, Visible W (broad W J hi U D hk) x → Visible W T x := by
  rw [preserveIff W J hi W T, preserveIff U D hk W T]
  simp only [broadAt]
  exact ⟨fun ⟨a,b⟩ x v => v.elim (a x) (b x),
    fun h => ⟨fun x v => h x (.inl v), fun x v => h x (.inr v)⟩⟩

theorem leastLossless (T : TopW) :
    ((∀ R, rawAdmissible W J R → rawAdmissible W T R) ∧
      (∀ R, rawAdmissible U D R → rawAdmissible W T R)) ↔
    ∀ R, rawAdmissible W (broad W J hi U D hk) R → rawAdmissible W T R :=
  (preserveBoth W J hi U D hk T).trans (preserveIff W _ hi W T).symm

include hi hk in
theorem allUnique :
    ∃! T, MinimalRepair W J U D (fun _ => True) T := by
  apply (uniqueIff W J hi U D hk _).mpr
  exact fun ⟨x,g,_⟩ => g ⟨x,trivial,⟨𝟙 _⟩⟩

theorem preserveDifferences (p q : chartEta W J hi ⟶ chartEta W J hi)
    (r s : chartEta U D hk ⟶ chartEta U D hk) :
    (Nonempty ((restrictSym W J hi W (broad W J hi U D hk) hi p).hom ≅
       (restrictSym W J hi W (broad W J hi U D hk) hi q).hom) ↔ Nonempty (p ≅ q)) ∧
    (Nonempty ((restrictSym U D hk W (broad W J hi U D hk) hi r).hom ≅
       (restrictSym U D hk W (broad W J hi U D hk) hi s).hom) ↔ Nonempty (r ≅ s)) :=
  ⟨traceFaithful W J hi W _ hi (fun x v => (broadAt W J hi U D hk x).mpr (.inl v)) p q,
    traceFaithful U D hk W _ hi (fun x v => (broadAt W J hi U D hk x).mpr (.inr v)) r s⟩

def other := transfer W hi U hk (broad W J hi U D hk)

variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (S : I → MorphismProperty C)
  (N : ∀ i, GrothendieckTopology (LocalizedContext (S i)))
  (hs : ∀ i, ∀ {x y : LocalizedContext (S i)} (f : x ⟶ y), IsIso f)
  (loc : ∀ i, SameBoundary (V i) (S i) (K i) (N i))
  (q : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)))

variable (left : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  (right : ∀ i x, Visible (S i) (N i) x → Visible U D x)

include left right in
theorem repairedDescent (P : I → Prop) :
    (∃ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
      (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      (∀ i, P i → s i = q i) ∧
      Solution W (broad W J hi U D hk) hi V K hj S N hs loc s U (other W J hi U D hk) hk
        (liveAtlas _) (liveAtlas _) (liveMatches _ hi) (liveMatches _ hk)) ↔
      ¬ FixedConflict W hi V K hj S N hs loc q P := by
  have a : ∀ i x, Visible (V i) (K i) x → Visible W (broad W J hi U D hk) x :=
    fun i x v => (broadAt W J hi U D hk x).mpr (.inl (left i x v))
  have b : ∀ i x, Visible (S i) (N i) x → Visible U (other W J hi U D hk) x :=
    fun i x v => (transferAt W hi U hk _ x).mpr
      ((broadAt W J hi U D hk x).mpr (.inr (right i x v)))
  have n : ¬ BoundaryFault W (broad W J hi U D hk) V K U (other W J hi U D hk) :=
    fun ⟨x,_,k⟩ => k (transferAt W hi U hk _ x).symm
  exact (partialReselection W _ hi V K hj S N hs loc q a U _ hk
    (liveAtlas _) (liveAtlas _) (liveMatches _ hi) (liveMatches _ hk) b P).trans
      (and_iff_right n)

end
#print axioms transfer
#print axioms transferAt
#print axioms visibleExt
#print axioms repairIff
#print axioms pairCriterion
#print axioms repairUniversal
#print axioms preserveIff
#print axioms lossIff
#print axioms traceFaithful
#print axioms Guard
#print axioms guardAlong
#print axioms Keep
#print axioms keepGuard
#print axioms chooseProfile
#print axioms blend
#print axioms blendAt
#print axioms broad
#print axioms narrow
#print axioms trim
#print axioms broadAt
#print axioms narrowAt
#print axioms trimAt
#print axioms Fewer
#print axioms MinimalRepair
#print axioms Between
#print axioms trimFewer
#print axioms trimKeep
#print axioms incomparable
#print axioms minimalIff
#print axioms broadMinimal
#print axioms narrowMinimal
#print axioms intervalIff
#print axioms FreePoint
#print axioms endpointsDiffer
#print axioms uniqueIff
#print axioms nonuniqueIff
#print axioms leastIff
#print axioms preserveBoth
#print axioms leastLossless
#print axioms allUnique
#print axioms preserveDifferences
#print axioms other
#print axioms repairedDescent
end KUOS.Architecture.DependentOriginationEtaV99
