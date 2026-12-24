import KUOS.Architecture.DependentOriginationEtaV101
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Composition along recorded branches and global loop obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV102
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

abbrev Symmetry (T : TopW) :=
  Bicategory.Equivalence (chartEta W T hi) (chartEta W T hi)

def neutral (T : TopW) : Symmetry W hi T :=
  realize W T hi (fun x => 𝟙 (W.Q.obj x)) (by intro x y f; simp)

theorem neutralTrace (T : TopW) :
    traceAt W T hi (neutral W hi T).hom = fun x => 𝟙 (W.Q.obj x) :=
  realizeSupported W T hi _ _ (by intro x _; rfl)

def relative {A T : TopW} (e : EdgeChoice W hi A T) : Symmetry W hi A :=
  defect e.2 (canonical W A hi W T hi e.1.down)

theorem recoverEdge {A T : TopW} (e : EdgeChoice W hi A T) :
    Nonempty ((KUOS.Architecture.DependentOriginationEtaV93.chain (relative W hi e)
      (canonical W A hi W T hi e.1.down)).hom ≅ e.2.hom) :=
  ⟨restore e.2 (canonical W A hi W T hi e.1.down)⟩

inductive Spine : TopW → Type (u+2) where
  | leaf (T : TopW) : Spine T
  | step {A T : TopW} (p : Spine A) (e : EdgeRecord W hi A T) : Spine T

def branches {p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))}
    {T : TopW} (h : History W p T) :
    Selections W (EdgeRecord W hi) h → List (Spine W hi T) := by
  induction h with
  | tip A => exact fun _ => [.leaf A]
  | fork A B T a b m u v =>
    intro z
    change Selections W (EdgeRecord W hi) a × Selections W (EdgeRecord W hi) b ×
      EdgeRecord W hi A T × EdgeRecord W hi B T at z
    exact (u z.1).map (fun t => .step t z.2.2.1) ++
      (v z.2.1).map (fun t => .step t z.2.2.2)

def Whole : {T : TopW} → Spine W hi T → Prop
  | _, .leaf _ => True
  | _, .step (A := A) (T := T) p _ => Whole p ∧ A = T

def Cut : {T : TopW} → Spine W hi T → Prop
  | _, .leaf _ => False
  | _, .step p (.inl _) => Cut p
  | _, .step _ (.inr _) => True

theorem cutIff {T : TopW} (p : Spine W hi T) : Cut W hi p ↔ ¬ Whole W hi p := by
  induction p with
  | leaf T => simp [Cut, Whole]
  | @step A T p e ih =>
    cases e with
    | inl e =>
      have h := (edgeChange W hi A T).mp ⟨e⟩
      rw [Cut,Whole,and_iff_left h]
      exact ih
    | inr n =>
      have h : A ≠ T := fun t => n.down ((edgeIff W hi A T).mp ((edgeChange W hi A T).mpr t))
      simp [Cut,Whole,h]

/-- On a cut only the visible part of the incoming symmetry survives. -/
def advance {A T : TopW} (a : Symmetry W hi A) (e : EdgeRecord W hi A T) :
    Symmetry W hi T :=
  match e with
  | .inl c => restrictSym W A hi W T hi
      (KUOS.Architecture.DependentOriginationEtaV93.chain a (relative W hi c)).hom
  | .inr _ => restrictSym W A hi W T hi a.hom

def accumulate : {T : TopW} → Spine W hi T → Symmetry W hi T
  | _, .leaf T => neutral W hi T
  | _, .step p e => advance W hi (accumulate p) e

theorem liveTransfer (A T : TopW) (a : Symmetry W hi A) (x : C) (v : Visible W T x) :
    traceAt W T hi (restrictSym W A hi W T hi a.hom).hom x = traceAt W A hi a.hom x :=
  (realizeLive W T hi _ (moveCentral W hi W hi _ (traceCentral W A hi a.hom)) x v).trans
    (mapIdAt W hi _)

theorem fullStep {A T : TopW} (p : Spine W hi A) (e : EdgeChoice W hi A T) (x : C) :
    traceAt W T hi (accumulate W hi (.step p (.inl e))).hom x =
      traceAt W A hi (accumulate W hi p).hom x ≫ traceAt W A hi (relative W hi e).hom x := by
  have h := (edgeChange W hi A T).mp ⟨e⟩
  subst T
  let a := KUOS.Architecture.DependentOriginationEtaV93.chain (accumulate W hi p) (relative W hi e)
  exact (congrFun ((traceIff W A hi _ _).mp (restrictSelf W A hi a.hom)) x).trans
    (traceProduct W A hi (accumulate W hi p).hom (relative W hi e).hom x)

theorem cutStep {A T : TopW} (p : Spine W hi A) (n : PLift (¬ SameBoundary W W A T)) (x : C) :
    (Visible W T x → traceAt W T hi (accumulate W hi (.step p (.inr n))).hom x =
      traceAt W A hi (accumulate W hi p).hom x) ∧
    (¬ Visible W T x → traceAt W T hi (accumulate W hi (.step p (.inr n))).hom x = 𝟙 _) :=
  ⟨liveTransfer W hi A T (accumulate W hi p) x, traceSupported W T hi _ x⟩

theorem cutLoss {A T : TopW} (p q : Spine W hi A) (n : PLift (¬ SameBoundary W W A T)) :
    Nonempty ((accumulate W hi (.step p (.inr n))).hom ≅
      (accumulate W hi (.step q (.inr n))).hom) ↔
      ∀ x, Visible W T x → traceAt W A hi (accumulate W hi p).hom x =
        traceAt W A hi (accumulate W hi q).hom x :=
  restrictKernel W A hi W T hi (accumulate W hi p).hom (accumulate W hi q).hom

theorem bypass (A B T : TopW) (a : Symmetry W hi A)
    (inc : ∀ x, Visible W T x → Visible W B x) :
    Nonempty ((restrictSym W B hi W T hi (restrictSym W A hi W B hi a.hom).hom).hom ≅
      (restrictSym W A hi W T hi a.hom).hom) :=
  restrictComp W A hi W B hi W hi T inc a.hom

section Output

variable (V : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext V))
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
variable (k : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u},
  F.IsStack (liveAtlas K).generatedTopology →
    ((indexMap W V hj).comp F).IsStack (liveAtlas J).generatedTopology)


local notation "BaseCmp" => TargetChoice W J hi V K hj k

def assembleBranch {p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))}
    (h : History W p J) (s : Selections W (EdgeRecord W hi) h)
    (t : {z : Spine W hi J // z ∈ branches W hi h s ∧ Whole W hi z}) (b : BaseCmp) :
    Selected W J hi V K hj k p :=
  ⟨h,s,KUOS.Architecture.DependentOriginationEtaV93.chain (accumulate W hi t.val) b⟩

theorem branchCoordinate {p : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))}
    (h : History W p J) (s : Selections W (EdgeRecord W hi) h)
    (t : {z : Spine W hi J // z ∈ branches W hi h s ∧ Whole W hi z}) (b : BaseCmp) :
    coord W J hi (assembleBranch W J hi V K hj k h s t b).comparison b =
      traceAt W J hi (accumulate W hi t.val).hom :=
  coordTwist W J hi (accumulate W hi t.val) b

theorem branchComparison {p q : Route.{u,u} C (GrothendieckTopology (LocalizedContext W))}
    (h : History W p J) (s : Selections W (EdgeRecord W hi) h)
    (g : History W q J) (d : Selections W (EdgeRecord W hi) g)
    (t : {z : Spine W hi J // z ∈ branches W hi h s ∧ Whole W hi z})
    (u : {z : Spine W hi J // z ∈ branches W hi g d ∧ Whole W hi z}) (b : BaseCmp) :
    Nonempty ((assembleBranch W J hi V K hj k h s t b).comparison.hom ≅
      (assembleBranch W J hi V K hj k g d u b).comparison.hom) ↔
    Nonempty ((accumulate W hi t.val).hom ≅ (accumulate W hi u.val).hom) := by
  rw [modIff W J hi V K hj k _ _ b, branchCoordinate, branchCoordinate, traceIff]

end Output

section Network
variable {I : Type w} [Quiver.{v} I]
  (S : ∀ i j : I, (i ⟶ j) → Spine W hi J)

def along {i j : I} (p : Quiver.Path i j) : Symmetry W hi J := by
  induction p with
  | nil => exact neutral W hi J
  | cons p e a => exact KUOS.Architecture.DependentOriginationEtaV93.chain a (accumulate W hi (S _ _ e))

def fibre (x : C) (_ : I) := W.Q.obj x

def actionAt (x : C) (i j : I) (e : i ⟶ j) :
    fibre (I := I) W x i ≅ fibre W x j := by
  let a := traceAt W J hi (accumulate W hi (S i j e)).hom x
  letI := hi a
  exact asIso a

theorem alongTrace {i j : I} (p : Quiver.Path i j) (x : C) :
    traceAt W J hi (along W J hi S p).hom x =
      (pathIso (fibre W x) (actionAt W J hi S x) p).hom := by
  induction p with
  | nil => exact congrFun (neutralTrace W hi J) x
  | @cons j k p e ih =>
    exact (traceProduct W J hi (along W J hi S p).hom
      (accumulate W hi (S j k e)).hom x).trans
        (congrArg (fun f => f ≫ traceAt W J hi (accumulate W hi (S j k e)).hom x) ih)

theorem alongIff {i j : I} (p q : Quiver.Path i j) :
    Nonempty ((along W J hi S p).hom ≅ (along W J hi S q).hom) ↔
      ∀ x, pathIso (fibre W x) (actionAt W J hi S x) p =
        pathIso (fibre W x) (actionAt W J hi S x) q := by
  rw [traceIff]
  constructor
  · intro h x
    apply Iso.ext
    exact (alongTrace W J hi S p x).symm.trans ((congrFun h x).trans (alongTrace W J hi S q x))
  · intro h
    funext x
    rw [alongTrace,alongTrace,h x]

theorem joinPath {i j k : I} (p : Quiver.Path i j) (q : Quiver.Path j k) :
    Nonempty ((along W J hi S (p.comp q)).hom ≅
      ((along W J hi S p).hom ≫ (along W J hi S q).hom)) := by
  rw [traceIff]
  funext x
  rw [traceProduct,alongTrace,alongTrace,alongTrace,pathAppend, Iso.trans_hom]

def Independent : Prop :=
  ∀ i j (p q : Quiver.Path i j), Nonempty ((along W J hi S p).hom ≅ (along W J hi S q).hom)

theorem pointwiseIff : Independent W J hi S ↔
    ∀ x, PathAgreement (fibre W x) (actionAt W J hi S x) :=
  ⟨fun h x i j p q => (alongIff W J hi S p q).mp (h i j p q) x,
    fun h i j p q => (alongIff W J hi S p q).mpr fun x => h x i j p q⟩

variable (via : ∀ i j : I, Quiver.Path i j)
include via in
theorem loopTest (r : I) : Independent W J hi S ↔
    ∀ l : Quiver.Path r r, Nonempty ((along W J hi S l).hom ≅ 𝟙 (chartEta W J hi)) := by
  rw [pointwiseIff W J hi S]
  constructor
  · intro h l
    rw [traceIff,traceId]
    funext x
    exact (alongTrace W J hi S l x).trans (congrArg Iso.hom
      ((loopIffAgreement (fibre W x) (actionAt W J hi S x) via r).mpr (h x) l))
  · intro h x
    apply (loopIffAgreement (fibre W x) (actionAt W J hi S x) via r).mp
    intro l
    apply Iso.ext
    have t := (traceIff W J hi _ _).mp (h l)
    rw [traceId] at t
    exact (alongTrace W J hi S l x).symm.trans (congrFun t x)

include via in
theorem noFrameIff (r : I) : ¬ Independent W J hi S ↔
    ∃ x, NoFrame (fibre W x) (actionAt W J hi S x) := by
  rw [pointwiseIff W J hi S,not_forall]
  apply exists_congr
  intro x
  rw [← loopIffAgreement (fibre W x) (actionAt W J hi S x) via r,
    ← badLoopIff,obstructionIff (fibre W x) (actionAt W J hi S x) via r]

include via in
theorem frameIff (r : I) : Independent W J hi S ↔
    ∀ x, ∃! a : ∀ i, fibre W x i ≅ fibre W x r,
      Glues (fibre W x) (actionAt W J hi S x) a ∧ a r = Iso.refl (fibre W x r) := by
  rw [pointwiseIff W J hi S]
  exact forall_congr' fun x => ((normalizedDescentIff (fibre W x)
    (actionAt W J hi S x) via r).trans (loopIffAgreement (fibre W x) (actionAt W J hi S x) via r)).symm
end Network

section Local
variable {D : Type t} (V : D → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (inc : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  {I : Type w} [Quiver.{v} I]
  (L : ∀ d, ∀ i j : I, (i ⟶ j) → Spine (V d) (hj d) (K d))

def localLoop {r : I} (l : Quiver.Path r r) (d : D) :=
  (along (V d) (K d) (hj d) (L d) l).hom

include inc in
theorem localExistence {r : I} (l : Quiver.Path r r) :
    (∃ a : Symmetry W hi J, Glued W J hi V K hj (localLoop V K hj L l) a.hom) ↔
      KUOS.Architecture.DependentOriginationEtaV95.Compatible W hi V K hj (localLoop V K hj L l) :=
  descentIff W J hi V K hj inc (localLoop V K hj L l)

theorem localUniqueness {r : I} (l : Quiver.Path r r) (gap : GapRigid W J V K)
    (a b : Symmetry W hi J) (h : Glued W J hi V K hj (localLoop V K hj L l) a.hom)
    (k : Glued W J hi V K hj (localLoop V K hj L l) b.hom) :
    Nonempty (a.hom ≅ b.hom) :=
  glueUnique W J hi V K hj _ gap _ _ h k

theorem hiddenIff : ¬ GapRigid W J V K ↔
    ∃ a : Symmetry W hi J, (¬ Nonempty (a.hom ≅ 𝟙 (chartEta W J hi))) ∧
      ∀ d, Nonempty ((restrictSym W J hi (V d) (K d) (hj d) a.hom).hom ≅
        (restrictSym W J hi (V d) (K d) (hj d) (𝟙 _)).hom) := by
  constructor
  · intro n
    by_contra h
    apply n
    intro x v m c k
    obtain ⟨a,e,t⟩ := gapWitness W J hi V K hj x v m c k
    by_contra ne
    apply h
    refine ⟨a,fun z => ne ?_,t⟩
    have u := (traceIff W J hi _ _).mp z
    rw [traceId] at u
    exact e.symm.trans (congrFun u x)
  · rintro ⟨a,n,h⟩ g
    exact n ((detectsIff W J hi V K hj).mpr g a.hom _ h)

variable (S : ∀ i j : I, (i ⟶ j) → Spine W hi J)
  (via : ∀ i j : I, Quiver.Path i j)

include via in
theorem globalTest (r : I) (gap : GapRigid W J V K) :
    Independent W J hi S ↔ ∀ (l : Quiver.Path r r) (d : D),
      Nonempty ((restrictSym W J hi (V d) (K d) (hj d) (along W J hi S l).hom).hom ≅
        (restrictSym W J hi (V d) (K d) (hj d) (𝟙 _)).hom) := by
  rw [loopTest W J hi S via r]
  constructor
  · intro h l d
    apply (restrictKernel W J hi (V d) (K d) (hj d) _ _).mpr
    exact fun x _ => congrFun ((traceIff W J hi _ _).mp (h l)) x
  · exact fun h l => (detectsIff W J hi V K hj).mpr gap _ _ (h l)
end Local
end
#print axioms Symmetry
#print axioms neutral
#print axioms neutralTrace
#print axioms relative
#print axioms recoverEdge
#print axioms Spine
#print axioms branches
#print axioms Whole
#print axioms Cut
#print axioms cutIff
#print axioms advance
#print axioms accumulate
#print axioms liveTransfer
#print axioms fullStep
#print axioms cutStep
#print axioms cutLoss
#print axioms bypass
#print axioms assembleBranch
#print axioms branchCoordinate
#print axioms branchComparison
#print axioms along
#print axioms fibre
#print axioms actionAt
#print axioms alongTrace
#print axioms alongIff
#print axioms joinPath
#print axioms Independent
#print axioms pointwiseIff
#print axioms loopTest
#print axioms noFrameIff
#print axioms frameIff
#print axioms localLoop
#print axioms localExistence
#print axioms localUniqueness
#print axioms hiddenIff
#print axioms globalTest
end KUOS.Architecture.DependentOriginationEtaV102
