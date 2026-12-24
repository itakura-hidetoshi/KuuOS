import KUOS.Architecture.DependentOriginationEtaV100
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Repair histories, parallel comparisons and residual holonomy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV101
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



inductive History : Route.{u,u} C (GrothendieckTopology (LocalizedContext W)) → TopW → Type u where
  | tip (A : TopW) : History (.tip A) A
  | fork {P : C → Prop} {l r : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (A B T : TopW)
      (a : History l A) (b : History r B) (m : MinimalRepair W A W B P T) :
      History (.fork P l r) T

def Selections (F : TopW → TopW → Type w) :
    {p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} → {T : TopW} → History W p T → Type w
  | _, _, .tip _ => PUnit
  | _, _, .fork A B T a b _ => Selections F a × Selections F b × F A T × F B T

def EdgeChoice (A T : TopW) :=
  Σ e : PLift (SameBoundary W W A T), Bicategory.Equivalence (chartEta W A hi)
    (destination W A hi W T hi e.down)

theorem edgeIff (A T : TopW) : Nonempty (EdgeChoice W hi A T) ↔ SameBoundary W W A T :=
  ⟨fun ⟨⟨e,_⟩⟩ => e.down, fun e => ⟨⟨⟨e⟩, canonical W A hi W T hi e⟩⟩⟩


def EdgeRecord (A T : TopW) :=
  EdgeChoice W hi A T ⊕ PLift (¬ SameBoundary W W A T)

def recordEdges {p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} {T : TopW} (h : History W p T) :
    Selections W (EdgeRecord W hi) h := by
  classical
  have step : ∀ A B, EdgeRecord W hi A B := by
    intro A B
    by_cases e : SameBoundary W W A B
    · exact .inl ⟨⟨e⟩,canonical W A hi W B hi e⟩
    · exact .inr ⟨e⟩
  induction h with
  | tip A => exact PUnit.unit
  | fork A B T a b m u v => exact (u,v,step A T,step B T)

theorem edgeChange (A T : TopW) : Nonempty (EdgeChoice W hi A T) ↔ A = T := by
  rw [edgeIff, visibleProfile W A W T]
  exact ⟨visibleExt W hi A T, by rintro rfl x; rfl⟩

theorem historyIff (p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (T : TopW) : Nonempty (History W p T) ↔ attainable W p T := by
  constructor
  · rintro ⟨h⟩
    induction h with
    | tip A => rw [attainable]
    | fork A B T a b m ha hb => rw [attainable]; exact ⟨A,B,ha,hb,m⟩
  · induction p generalizing T with
    | tip A =>
      intro h
      change A = T at h
      subst T
      exact ⟨.tip A⟩
    | fork P l r a b =>
      rw [attainable]
      rintro ⟨A,B,u,v,m⟩
      obtain ⟨s⟩ := a A u
      obtain ⟨t⟩ := b B v
      exact ⟨.fork A B T s t m⟩

theorem jointInterval (p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (T : TopW) :
    Nonempty (History W p T × History W q T) ↔
      fits W (floorOf W hi p) T (roofOf W hi p) ∧ fits W (floorOf W hi q) T (roofOf W hi q) := by
  rw [← routeIff W hi p, ← routeIff W hi q, ← historyIff, ← historyIff]
  exact ⟨fun ⟨⟨a,b⟩⟩ => ⟨⟨a⟩,⟨b⟩⟩, fun ⟨⟨a⟩,⟨b⟩⟩ => ⟨(a,b)⟩⟩

theorem jointRoof (p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (s : sameInputs W p q) :
    Nonempty (History W p (roofOf W hi p) × History W q (roofOf W hi p)) := by
  obtain ⟨a⟩ := (historyIff W p _).2 (endpoints W hi p).2
  have t := (endpoints W hi q).2
  rw [← commonRoof W hi p q s] at t
  obtain ⟨b⟩ := (historyIff W q _).2 t
  exact ⟨(a,b)⟩

include hi in
theorem selectedEquality (p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (s : sameInputs W p q)
    (a : uniformGuard W (fun _ => True) p) (b : uniformGuard W (fun _ => True) q)
    {A B : TopW} (h : History W p A) (k : History W q B) : A = B :=
  ((allProtected W hi p a A).mp ((historyIff W p A).mp ⟨h⟩)).trans
    ((commonRoof W hi p q s).trans ((allProtected W hi q b B).mp ((historyIff W q B).mp ⟨k⟩)).symm)

include hi in
theorem reselect (P : C → Prop) (p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (s : sameInputs W p q)
    (a : uniformGuard W P p) (b : uniformGuard W P q) (T : TopW) :
    Nonempty (History W p T) ↔ Nonempty (History W q T) := by
  rw [historyIff, historyIff]
  exact coherence W hi P p q s a b T

theorem lostHistory (p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (s : sameInputs W p q) :
    (∃ T, Nonempty (History W p T) ∧ ¬ Nonempty (History W q T)) ↔
      ∃ x, Visible W (floorOf W hi q) x ∧ ¬ Visible W (floorOf W hi p) x := by
  simp only [historyIff]
  exact dependence W hi p q s

section Parallel
variable (V : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext V))
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
variable (k : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u},
  F.IsStack (liveAtlas K).generatedTopology →
    ((indexMap W V hj).comp F).IsStack (liveAtlas J).generatedTopology)

abbrev TargetChoice := Bicategory.Equivalence (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))
local notation "Cmp" => TargetChoice W J hi V K hj k
structure Selected (p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) where
  history : History W p J
  edges : Selections W (EdgeRecord W hi) history
  comparison : Cmp




theorem modIff {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (d : Cmp) :
    Nonempty (a.comparison.hom ≅ b.comparison.hom) ↔ coord W J hi a.comparison d = coord W J hi b.comparison d :=
  (completeInvariant a.comparison b.comparison d).trans (traceIff W J hi _ _)


def transportCoord (a b : Cmp) (x : C) : W.Q.obj x ≅ W.Q.obj x :=
  { hom := coord W J hi a b x
    inv := coord W J hi b a x
    hom_inv_id := (coordChain W J hi a b a x).symm.trans (congrFun (coordSelf W J hi a) x)
    inv_hom_id := (coordChain W J hi b a b x).symm.trans (congrFun (coordSelf W J hi b) x) }

theorem relativeLoop {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (d : Cmp) (x : C) :
    residual (transportCoord W J hi V K hj k a.comparison d x)
      (transportCoord W J hi V K hj k b.comparison d x) =
      transportCoord W J hi V K hj k a.comparison b.comparison x := by
  apply Iso.ext
  exact (coordChain W J hi a.comparison d b.comparison x).symm

theorem loopCriterion {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (d : Cmp) :
    Nonempty (a.comparison.hom ≅ b.comparison.hom) ↔ ∀ x,
      residual (transportCoord W J hi V K hj k a.comparison d x)
        (transportCoord W J hi V K hj k b.comparison d x) = Iso.refl _ := by
  rw [modIff W J hi V K hj k a b d]
  simp only [residualIff]
  exact ⟨fun h x => Iso.ext (congrFun h x), fun h => funext fun x => congrArg Iso.hom (h x)⟩

theorem modUnique {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (i j : a.comparison.hom ≅ b.comparison.hom) : i = j := by
  have h := (valuesIff W V J K hi hj k _ _).mp ⟨i⟩
  exact (uniqueWitness W V J K hi hj k _ _ h i).trans (uniqueWitness W V J K hi hj k _ _ h j).symm

theorem modTriangle {p q r : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (c : Selected.{u} W J hi V K hj k r)
    (i : a.comparison.hom ≅ b.comparison.hom) (j : b.comparison.hom ≅ c.comparison.hom)
    (l : a.comparison.hom ≅ c.comparison.hom) : i ≪≫ j = l :=
  modUnique W J hi V K hj k a c _ _

theorem residualClass {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) :
    ∃! f : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x,
      Supported W J f ∧ ∃ h : Central W f,
        Nonempty ((defect a.comparison b.comparison).hom ≅ (realize W J hi f h).hom) :=
  classification W J hi (defect a.comparison b.comparison).hom

theorem zeroResidual {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) :
    Nonempty (a.comparison.hom ≅ b.comparison.hom) ↔ coord W J hi a.comparison b.comparison = fun x => 𝟙 (W.Q.obj x) := by
  rw [modIff W J hi V K hj k a b b.comparison, coordSelf]

theorem chainResidual {p q r : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (c : Selected.{u} W J hi V K hj k r) (x : C) :
    coord W J hi a.comparison c.comparison x = coord W J hi a.comparison b.comparison x ≫ coord W J hi b.comparison c.comparison x :=
  coordChain W J hi a.comparison b.comparison c.comparison x

theorem restrictedResidual {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (d : Cmp) (T : TopW) :
    Nonempty ((restrictSym W J hi W T hi (defect a.comparison d).hom).hom ≅
      (restrictSym W J hi W T hi (defect b.comparison d).hom).hom) ↔
      ∀ x, Visible W T x → coord W J hi a.comparison d x = coord W J hi b.comparison d x :=
  restrictKernel W J hi W T hi (defect a.comparison d).hom (defect b.comparison d).hom

theorem fourSelected {p q r s : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) (c : Selected.{u} W J hi V K hj k r) (d : Selected.{u} W J hi V K hj k s) :
    whiskerRightIso (defectPaste a.comparison b.comparison c.comparison) (defect c.comparison d.comparison).hom ≪≫ defectPaste a.comparison c.comparison d.comparison =
      (α_ (defect a.comparison b.comparison).hom (defect b.comparison c.comparison).hom (defect c.comparison d.comparison).hom) ≪≫
        whiskerLeftIso (defect a.comparison b.comparison).hom (defectPaste b.comparison c.comparison d.comparison) ≪≫ defectPaste a.comparison b.comparison d.comparison :=
  fourDefects W V J K hi hj k a.comparison b.comparison c.comparison d.comparison

open KUOS.Architecture.DependentOriginationEtaV80
open KUOS.Architecture.DependentOriginationEtaV81
variable {I : Type w} [Quiver.{v} I]
  (X : C → I → LocalizedContext W)
  (S : ∀ x i j, (i ⟶ j) → (X x i ≅ X x j))

/-- A measured circuit is compared only after identifying its base fibre. -/
def Reads {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) {i : I} (l : Quiver.Path i i)
    (e : ∀ x, X x i ≅ W.Q.obj x) : Prop :=
  ∀ x, (e x).inv ≫ (pathIso (X x) (S x) l).hom ≫ (e x).hom = coord W J hi a.comparison b.comparison x


theorem realizeCircuit {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (b : Selected.{u} W J hi V K hj k q) (h : History W p J) {i : I}
    (l : Quiver.Path i i) (e : ∀ x, X x i ≅ W.Q.obj x) :
    (∃ a : Selected.{u} W J hi V K hj k p, a.history = h ∧ Reads W J hi V K hj k X S a b l e) ↔
      Central W (fun x => (e x).inv ≫ (pathIso (X x) (S x) l).hom ≫ (e x).hom) ∧
      Supported W J (fun x => (e x).inv ≫ (pathIso (X x) (S x) l).hom ≫ (e x).hom) := by
  let f := fun x => (e x).inv ≫ (pathIso (X x) (S x) l).hom ≫ (e x).hom
  change _ ↔ Central W f ∧ Supported W J f
  constructor
  · rintro ⟨a,_,m⟩
    have z : f = coord W J hi a.comparison b.comparison := funext (fun x => m x)
    rw [z]
    exact ⟨traceCentral W J hi (defect a.comparison b.comparison).hom,traceSupported W J hi (defect a.comparison b.comparison).hom⟩
  · rintro ⟨c,t⟩
    let d := realize W J hi f c
    let y := KUOS.Architecture.DependentOriginationEtaV93.chain d b.comparison
    refine ⟨⟨h,recordEdges W hi h,y⟩,rfl,?_⟩
    intro x
    exact congrFun ((coordTwist W J hi d b.comparison).trans (realizeSupported W J hi f c t)).symm x

theorem circuitIff {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) {i : I} (l : Quiver.Path i i)
    (e : ∀ x, X x i ≅ W.Q.obj x) (h : Reads W J hi V K hj k X S a b l e) :
    Nonempty (a.comparison.hom ≅ b.comparison.hom) ↔ ∀ x, pathIso (X x) (S x) l = Iso.refl (X x i) := by
  rw [zeroResidual W J hi V K hj k a b]
  constructor
  · intro z x
    have u := (h x).trans (congrFun z x)
    apply Iso.ext
    simpa [Category.assoc] using
      congrArg (fun f => (e x).hom ≫ f ≫ (e x).inv) u
  · intro z
    funext x
    rw [← h x, z x]
    simp

theorem detourTest {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) {i j : I} (l : Quiver.Path i i)
    (e : ∀ x, X x i ≅ W.Q.obj x) (h : Reads W J hi V K hj k X S a b l e)
    (u : Quiver.Path j i) (v : Quiver.Path i j) :
    Nonempty (a.comparison.hom ≅ b.comparison.hom) ↔ ∀ x,
      pathIso (X x) (S x) (u.comp (l.comp v)) = pathIso (X x) (S x) (u.comp v) :=
  (circuitIff W J hi V K hj k X S a b l e h).trans
    (forall_congr' fun x => (detourIff (X x) (S x) u v l).symm)

theorem obstruction {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) {i : I} (l : Quiver.Path i i)
    (e : ∀ x, X x i ≅ W.Q.obj x) (h : Reads W J hi V K hj k X S a b l e)
    (via : ∀ m n : I, Quiver.Path m n) (n : ¬ Nonempty (a.comparison.hom ≅ b.comparison.hom)) :
    ∃ x, NoFrame (X x) (S x) := by
  obtain ⟨x,hx⟩ := not_forall.mp (mt (circuitIff W J hi V K hj k X S a b l e h).mpr n)
  exact ⟨x,(obstructionIff (X x) (S x) via i).mp ⟨l,hx⟩⟩

section C60
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260
open KUOS.Architecture.QiC60IncidenceV608Core
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV657
open KUOS.Architecture.QiC60SharedEdgeV658

open KUOS.Architecture.QiC60SharedEdgeV655H

open KUOS.Architecture.DependentOriginationEtaV82
theorem reverseTest {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))} (F : C → Edge → LocalizedContext W)
    (G : ∀ x i j, (i ⟶ j) → (F x i ≅ F x j))
    (rev : ∀ x, Reversible (F x) (G x))
    (a : Selected.{u} W J hi V K hj k p) (b : Selected.{u} W J hi V K hj k q) {i j : Edge} (l : Quiver.Path i i)
    (e : ∀ x, F x i ≅ W.Q.obj x) (h : Reads W J hi V K hj k F G a b l e)
    (u : Quiver.Path j i) :
    Nonempty (a.comparison.hom ≅ b.comparison.hom) ↔ ∀ x,
      pathIso (F x) (G x) (u.comp (l.comp (selectedV656NReverse u))) = Iso.refl (F x j) :=
  (circuitIff W J hi V K hj k F G a b l e h).trans
    (forall_congr' fun x => (basedDetection (F x) (G x) (rev x) u l).symm)
end C60
end Parallel

section Generators
variable (V : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext V))
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (b : SameBoundary W V J K)
variable (U : MorphismProperty C) (L : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (c : SameBoundary V U K L)

local notation "Dom" => LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ
theorem generatorPasting (M : MorphismProperty C) (N : GrothendieckTopology (LocalizedContext M))
    (hm : ∀ {x y : LocalizedContext M} (f : x ⟶ y), IsIso f)
    (d : SameBoundary W U J L) (e : SameBoundary U M L N)
    (g : SameBoundary V M K N) (r : SameBoundary W M J N) (x : C) (z : Dom) :
    whiskerRightIso (compCell W V J K hi hj b U L hk c d x z)
      ((generatorMap U M L N hk hm e x).app ((indexMap W U hk).obj z)) ≪≫
        compCell W U J L hi hk d M N hm e r x z =
    (α_ ((generatorMap W V J K hi hj b x).app z)
      ((generatorMap V U K L hj hk c x).app ((indexMap W V hj).obj z))
      ((generatorMap U M L N hk hm e x).app ((indexMap W U hk).obj z))) ≪≫
      whiskerLeftIso ((generatorMap W V J K hi hj b x).app z)
        (compCell V U K L hj hk c M N hm e g x ((indexMap W V hj).obj z)) ≪≫
      compCell W V J K hi hj b M N hm g r x z :=
  fourCells W V J K hi hj b U L hk c M N hm d e g r x z
end Generators

section Reference
variable {Y : Pseudofunctor (LocallyDiscrete C)
    (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor
      (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} =>
        F.IsStack (liveAtlas J).generatedTopology) => x.val))}

variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (inc : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  {Z : ∀ i, Pseudofunctor (LocallyDiscrete C)
    (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor
      (LocallyDiscrete ((LocalizedContext (V i))ᵒᵖ)ᵒᵖ) Cat.{u,u} =>
        F.IsStack (liveAtlas (K i)).generatedTopology) => x.val))}
  (b : Bicategory.Equivalence (chartEta W J hi) Y)
  (d q : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i)) (Z i))

theorem rebaseSelection (p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (b' : Bicategory.Equivalence (chartEta W J hi) Y)
    (d' : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i)) (Z i))
    (h : Matches W J hi V K hj b' d' d b) :
    (∃ a, attainable W p J ∧ Matches W J hi V K hj b d q a) ↔
    ∃ a, Nonempty (History W p J) ∧ Matches W J hi V K hj b' d' q a := by
  apply exists_congr
  intro a
  exact and_congr (historyIff W p J).symm (baseChange W J hi V K hj b d q a b' d' h)
end Reference

section Descent
universe l
variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (S : I → MorphismProperty C)
  (N : ∀ i, GrothendieckTopology (LocalizedContext (S i)))
  (hs : ∀ i, ∀ {x y : LocalizedContext (S i)} (f : x ⟶ y), IsIso f)
  (loc : ∀ i, SameBoundary (V i) (S i) (K i) (N i))
  (q : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)))

variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,l} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext U))
  (ma : matchesAtlas J A) (mb : matchesAtlas D B)
  (left : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  (right : ∀ i x, Visible (S i) (N i) x → Visible U D x)

include left right in
theorem failure (p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) :
    ¬ (Nonempty (History W p J) ∧ Solution W J hi V K hj S N hs loc q U D hk A B ma mb) ↔
      ¬ attainable W p J ∨ BoundaryFault W J V K U D ∨ Mismatch W hi V K hj S N hs loc q := by
  rw [historyIff, ← obstructions W J hi V K hj S N hs loc q U D hk A B ma mb left right]
  tauto

include left right in
theorem fixedRepair (p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))) (P : I → Prop) :
    (Nonempty (History W p J) ∧ (∃ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      (∀ i, P i → s i = q i) ∧ Solution W J hi V K hj S N hs loc s U D hk A B ma mb)) ↔
      attainable W p J ∧
      ¬ BoundaryFault W J V K U D ∧ ¬ FixedConflict W hi V K hj S N hs loc q P :=
  and_congr (historyIff W p J)
    (partialReselection W J hi V K hj S N hs loc q left U D hk A B ma mb right P)
end Descent
end
#print axioms History
#print axioms Selections
#print axioms EdgeChoice
#print axioms edgeIff
#print axioms EdgeRecord
#print axioms recordEdges
#print axioms edgeChange
#print axioms historyIff
#print axioms jointInterval
#print axioms jointRoof
#print axioms selectedEquality
#print axioms reselect
#print axioms lostHistory
#print axioms TargetChoice
#print axioms Selected
#print axioms modIff
#print axioms transportCoord
#print axioms relativeLoop
#print axioms loopCriterion
#print axioms modUnique
#print axioms modTriangle
#print axioms residualClass
#print axioms zeroResidual
#print axioms chainResidual
#print axioms restrictedResidual
#print axioms fourSelected
#print axioms Reads
#print axioms realizeCircuit
#print axioms circuitIff
#print axioms detourTest
#print axioms obstruction
#print axioms reverseTest
#print axioms generatorPasting
#print axioms rebaseSelection
#print axioms failure
#print axioms fixedRepair
end KUOS.Architecture.DependentOriginationEtaV101
