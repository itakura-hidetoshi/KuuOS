import KUOS.Architecture.DependentOriginationEtaV102
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Directed generation, invisible loops and recovery after cuts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV103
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

abbrev Family := ∀ x : C, W.Q.obj x ⟶ W.Q.obj x
def oneFamily : Family W := fun x => 𝟙 (W.Q.obj x)
def multiply (a b : Family W) : Family W := fun x => a x ≫ b x

def twistEdge (a : Symmetry W hi J) : EdgeChoice W hi J J := by
  have e : SameBoundary W W J J := (visibleProfile W J W J).mpr fun _ => Iff.rfl
  exact ⟨⟨e⟩,KUOS.Architecture.DependentOriginationEtaV93.chain a (canonical W J hi W J hi e)⟩

def singleBranch (a : Symmetry W hi J) : Spine W hi J :=
  .step (.leaf J) (.inl (twistEdge W J hi a))

theorem singleWhole (a : Symmetry W hi J) : Whole W hi (singleBranch W J hi a) :=
  ⟨trivial,rfl⟩

theorem singleTrace (a : Symmetry W hi J) :
    traceAt W J hi (accumulate W hi (singleBranch W J hi a)).hom = traceAt W J hi a.hom := by
  funext x
  unfold singleBranch
  rw [fullStep]
  change traceAt W J hi (neutral W hi J).hom x ≫ _ = _
  rw [neutralTrace,Category.id_comp]
  exact congrFun (coordTwist W J hi a (canonical W J hi W J hi (twistEdge W J hi a).1.down)) x

section Directed
variable {I : Type w} [Quiver.{v} I] (S : ∀ i j : I, (i ⟶ j) → Spine W hi J)

def value {i j : I} (p : Quiver.Path i j) : Family W :=
  traceAt W J hi (along W J hi S p).hom

theorem valueNil (r : I) : value W J hi S (Quiver.Path.nil : Quiver.Path r r) = oneFamily W :=
  neutralTrace W hi J

theorem valueStep {i j k : I} (p : Quiver.Path i j) (e : j ⟶ k) :
    value W J hi S (p.cons e) = multiply W (value W J hi S p)
      (traceAt W J hi (accumulate W hi (S j k e)).hom) :=
  funext fun x => traceProduct W J hi (along W J hi S p).hom (accumulate W hi (S j k e)).hom x

theorem valueAppend {i j k : I} (p : Quiver.Path i j) (q : Quiver.Path j k) :
    value W J hi S (p.comp q) = multiply W (value W J hi S p) (value W J hi S q) :=
  ((traceIff W J hi _ _).mp (joinPath W J hi S p q)).trans
    (funext fun x => traceProduct W J hi (along W J hi S p).hom (along W J hi S q).hom x)

theorem commuteLoops {r : I} (p q : Quiver.Path r r) :
    Nonempty ((along W J hi S (p.comp q)).hom ≅ (along W J hi S (q.comp p)).hom) := by
  apply (traceIff W J hi _ _).mpr
  change value W J hi S (p.comp q) = value W J hi S (q.comp p)
  rw [valueAppend,valueAppend]
  exact funext fun x => traceCentral W J hi (along W J hi S q).hom x x (value W J hi S p x)

inductive Reach (r : I) : I → Family W → Prop where
  | start : Reach r r (oneFamily W)
  | extend {i j : I} {a : Family W} (h : Reach r i a) (e : i ⟶ j) :
      Reach r j (multiply W a (traceAt W J hi (accumulate W hi (S i j e)).hom))

theorem reachIff (r j : I) (a : Family W) :
    Reach W J hi S r j a ↔ ∃ p : Quiver.Path r j, value W J hi S p = a := by
  constructor
  · intro h
    induction h with
    | start => exact ⟨.nil,valueNil W J hi S r⟩
    | extend h e ih =>
      obtain ⟨p,rfl⟩ := ih
      exact ⟨p.cons e,valueStep W J hi S p e⟩
  · rintro ⟨p,rfl⟩
    induction p with
    | nil => rw [valueNil]; exact .start
    | cons p e ih => rw [valueStep]; exact .extend ih e

theorem generated (r : I) (a : Symmetry W hi J) :
    (∃ l : Quiver.Path r r, Nonempty ((along W J hi S l).hom ≅ a.hom)) ↔
      Reach W J hi S r r (traceAt W J hi a.hom) := by
  rw [reachIff]
  exact exists_congr fun l => traceIff W J hi (along W J hi S l).hom a.hom

theorem centralImage {r j : I} {a : Family W} (h : Reach W J hi S r j a) :
    Central W a ∧ Supported W J a := by
  obtain ⟨p,rfl⟩ := (reachIff W J hi S r j a).mp h
  exact ⟨traceCentral W J hi (along W J hi S p).hom,traceSupported W J hi (along W J hi S p).hom⟩

theorem closedProduct {r : I} {a b : Family W}
    (h : Reach W J hi S r r a) (k : Reach W J hi S r r b) :
    Reach W J hi S r r (multiply W a b) := by
  obtain ⟨p,rfl⟩ := (reachIff W J hi S r r a).mp h
  obtain ⟨q,rfl⟩ := (reachIff W J hi S r r b).mp k
  exact (reachIff W J hi S r r _).mpr ⟨p.comp q,valueAppend W J hi S p q⟩

theorem freeImage (r : I) (e : r ⟶ r) (a : Family W) :
    (∃ t : Spine W hi J, Whole W hi t ∧
      value W J hi (fun (_ _ : I) _ => t) (Quiver.Path.nil.cons e) = a) ↔
        Central W a ∧ Supported W J a := by
  constructor
  · rintro ⟨t,_,rfl⟩
    exact ⟨traceCentral W J hi (along W J hi (fun (_ _ : I) _ => t) (Quiver.Path.nil.cons e)).hom,
      traceSupported W J hi (along W J hi (fun (_ _ : I) _ => t) (Quiver.Path.nil.cons e)).hom⟩
  · rintro ⟨c,s⟩
    let b := realize W J hi a c
    refine ⟨singleBranch W J hi b,singleWhole W J hi b,?_⟩
    rw [valueStep,valueNil,singleTrace]
    funext x
    exact (Category.id_comp _).trans (congrFun (realizeSupported W J hi a c s) x)

variable {D : Type t} (V : D → MorphismProperty C)
  (K : ∀ d, GrothendieckTopology (LocalizedContext (V d)))
  (hj : ∀ d, ∀ {x y : LocalizedContext (V d)} (f : x ⟶ y), IsIso f)

def SameLocal {r : I} (p q : Quiver.Path r r) : Prop :=
  ∀ d, Nonempty ((restrictSym W J hi (V d) (K d) (hj d) (along W J hi S p).hom).hom ≅
    (restrictSym W J hi (V d) (K d) (hj d) (along W J hi S q).hom).hom)

theorem localTest {r : I} (p q : Quiver.Path r r) :
    SameLocal W J hi S V K hj p q ↔
      ∀ x, Seen V K x → value W J hi S p x = value W J hi S q x := by
  constructor
  · rintro h x ⟨d,v⟩
    exact (restrictKernel W J hi (V d) (K d) (hj d) _ _).mp (h d) x v
  · intro h d
    exact (restrictKernel W J hi (V d) (K d) (hj d) _ _).mpr fun x v => h x ⟨d,v⟩

def Hidden (r : I) : Prop :=
  ∃ l : Quiver.Path r r, SameLocal W J hi S V K hj l .nil ∧
    ¬ Nonempty ((along W J hi S l).hom ≅ 𝟙 (chartEta W J hi))

theorem hiddenReach (r : I) :
    Hidden W J hi S V K hj r ↔
      ∃ a : Family W, Reach W J hi S r r a ∧ a ≠ oneFamily W ∧
        ∀ x, Seen V K x → a x = 𝟙 _ := by
  constructor
  · rintro ⟨l,h,n⟩
    refine ⟨value W J hi S l,(reachIff W J hi S r r _).mpr ⟨l,rfl⟩,?_,?_⟩
    · intro z
      exact n ((traceIff W J hi _ _).mpr (z.trans (traceId W J hi).symm))
    · have m := (localTest W J hi S V K hj l .nil).mp h
      rw [valueNil] at m
      exact m
  · rintro ⟨a,h,n,k⟩
    obtain ⟨l,rfl⟩ := (reachIff W J hi S r r a).mp h
    refine ⟨l,(localTest W J hi S V K hj l .nil).mpr ?_,
      fun z => n (((traceIff W J hi _ _).mp z).trans (traceId W J hi))⟩
    rw [valueNil]
    exact k

theorem hiddenGap (r : I) (h : Hidden W J hi S V K hj r) : ¬ GapRigid W J V K := by
  obtain ⟨l,k,n⟩ := h
  intro g
  have t := (detectsIff W J hi V K hj).mpr g (along W J hi S l).hom (along W J hi S (.nil : Quiver.Path r r)).hom k
  have z := (traceIff W J hi _ _).mp t
  exact n ((traceIff W J hi _ _).mpr
    (z.trans ((valueNil W J hi S r).trans (traceId W J hi).symm)))

theorem gapRealization (r : I) (e : r ⟶ r) :
    ¬ GapRigid W J V K ↔
      ∃ t : Spine W hi J, Whole W hi t ∧ Hidden W J hi (fun (_ _ : I) _ => t) V K hj r := by
  constructor
  · intro n
    obtain ⟨a,u,k⟩ := (hiddenIff W J hi V K hj).mp n
    obtain ⟨t,f,h⟩ := (freeImage W J hi r e (traceAt W J hi a.hom)).mpr
      ⟨traceCentral W J hi a.hom,traceSupported W J hi a.hom⟩
    refine ⟨t,f,(hiddenReach W J hi _ V K hj r).mpr ⟨traceAt W J hi a.hom,
      (reachIff W J hi _ r r _).mpr ⟨Quiver.Path.nil.cons e,h⟩,?_,?_⟩⟩
    · exact fun z => u ((traceIff W J hi _ _).mpr (z.trans (traceId W J hi).symm))
    · rintro x ⟨d,v⟩
      exact ((restrictKernel W J hi (V d) (K d) (hj d) _ _).mp (k d) x v).trans
        (congrFun (traceId W J hi) x)
  · rintro ⟨t,_,h⟩
    exact hiddenGap W J hi _ V K hj r h

def Separates (r : I) : Prop :=
  ∀ p q : Quiver.Path r r, SameLocal W J hi S V K hj p q →
    Nonempty ((along W J hi S p).hom ≅ (along W J hi S q).hom)

theorem separatesIff (r : I) :
    Separates W J hi S V K hj r ↔
    ∀ a b : Family W, Reach W J hi S r r a → Reach W J hi S r r b →
      (∀ x, Seen V K x → a x = b x) → a = b := by
  constructor
  · intro h a b u v k
    obtain ⟨p,rfl⟩ := (reachIff W J hi S r r _).mp u
    obtain ⟨q,rfl⟩ := (reachIff W J hi S r r _).mp v
    exact (traceIff W J hi _ _).mp (h p q ((localTest W J hi S V K hj _ _).mpr k))
  · intro h p q k
    exact (traceIff W J hi _ _).mpr (h _ _
      ((reachIff W J hi S r r _).mpr ⟨p,rfl⟩)
      ((reachIff W J hi S r r _).mpr ⟨q,rfl⟩)
      ((localTest W J hi S V K hj _ _).mp k))

def Returns (r : I) : Prop :=
  ∀ q : Quiver.Path r r, ∃ u : Quiver.Path r r, value W J hi S (q.comp u) = oneFamily W

theorem kernelTest (r : I) (back : Returns W J hi S r) :
    Separates W J hi S V K hj r ↔ ¬ Hidden W J hi S V K hj r := by
  constructor
  · intro h
    rintro ⟨l,k,n⟩
    exact n ((traceIff W J hi _ _).mpr (((traceIff W J hi _ _).mp (h l .nil k)).trans
      ((valueNil W J hi S r).trans (traceId W J hi).symm)))
  · intro h p q k
    obtain ⟨u,e⟩ := back q
    have z : value W J hi S (p.comp u) = oneFamily W := by
      by_contra n
      apply h
      apply (hiddenReach W J hi S V K hj r).mpr
      refine ⟨_,(reachIff W J hi S r r _).mpr ⟨p.comp u,rfl⟩,n,?_⟩
      intro x v
      have t := congrFun e x
      rw [valueAppend] at t ⊢
      unfold multiply at t ⊢
      rw [(localTest W J hi S V K hj p q).mp k x v]
      exact t
    have f := z.trans e.symm
    rw [valueAppend,valueAppend] at f
    apply (traceIff W J hi _ _).mpr
    funext x
    letI := hi (value W J hi S u x)
    exact (cancel_mono (value W J hi S u x)).mp (congrFun f x)
end Directed

def travel : List TopW → (T : TopW) → Symmetry W hi T → Symmetry W hi J
  | [], T, a => restrictSym W T hi W J hi a.hom
  | U :: us, T, a => travel us U (restrictSym W T hi W U hi a.hom)

theorem kept (T : TopW) (a : Symmetry W hi T) (us : List TopW) (x : C)
    (v : Visible W J x) (h : ∀ U ∈ us, Visible W U x) :
    traceAt W J hi (travel W J hi us T a).hom x = traceAt W T hi a.hom x := by
  induction us generalizing T with
  | nil => rw [travel]; exact liveTransfer W hi T J a x v
  | cons U us ih =>
    rw [travel]
    exact (ih U _ (fun B b => h B (List.mem_cons_of_mem U b))).trans
      (liveTransfer W hi T U a x (h U (by simp)))

theorem erased (T : TopW) (a : Symmetry W hi T) (us : List TopW) (x : C)
    (v : Visible W J x) (h : ¬ ∀ U ∈ us, Visible W U x) :
    traceAt W J hi (travel W J hi us T a).hom x = 𝟙 _ := by
  induction us generalizing T with
  | nil => exact (h (by simp)).elim
  | cons U us ih =>
    rw [travel]
    by_cases k : ∀ B ∈ us, Visible W B x
    · have n : ¬ Visible W U x := fun w => h (by
        intro B b
        rcases List.mem_cons.mp b with e | m
        · exact e.symm ▸ w
        · exact k B m)
      exact (kept W J hi U (restrictSym W T hi W U hi a.hom) us x v k).trans
        (traceSupported W U hi (restrictSym W T hi W U hi a.hom).hom x n)
    · exact ih U _ k

theorem recoverIff (a : Symmetry W hi J) (us : List TopW) :
    Nonempty ((travel W J hi us J a).hom ≅ a.hom) ↔
      ∀ x, traceAt W J hi a.hom x ≠ 𝟙 _ → ∀ U ∈ us, Visible W U x := by
  rw [traceIff]
  constructor
  · intro e x n
    have v : Visible W J x := by
      by_contra z
      exact n (traceSupported W J hi a.hom x z)
    by_contra m
    exact n ((congrFun e.symm x).trans (erased W J hi J a us x v m))
  · intro h
    funext x
    by_cases v : Visible W J x
    · by_cases k : ∀ U ∈ us, Visible W U x
      · exact kept W J hi J a us x v k
      · exact (erased W J hi J a us x v k).trans (not_not.mp (mt (h x) k)).symm
    · exact (traceSupported W J hi _ x v).trans (traceSupported W J hi a.hom x v).symm

theorem lossWitness (a : Symmetry W hi J) (us : List TopW) :
    (¬ Nonempty ((travel W J hi us J a).hom ≅ a.hom)) ↔
      ∃ x, traceAt W J hi a.hom x ≠ 𝟙 _ ∧ ∃ U ∈ us, ¬ Visible W U x := by
  rw [recoverIff]
  simp only [not_forall,exists_prop]
end
#print axioms Family
#print axioms oneFamily
#print axioms multiply
#print axioms twistEdge
#print axioms singleBranch
#print axioms singleWhole
#print axioms singleTrace
#print axioms value
#print axioms valueNil
#print axioms valueStep
#print axioms valueAppend
#print axioms commuteLoops
#print axioms Reach
#print axioms reachIff
#print axioms generated
#print axioms centralImage
#print axioms closedProduct
#print axioms freeImage
#print axioms SameLocal
#print axioms localTest
#print axioms Hidden
#print axioms hiddenReach
#print axioms hiddenGap
#print axioms gapRealization
#print axioms Separates
#print axioms separatesIff
#print axioms Returns
#print axioms kernelTest
#print axioms travel
#print axioms kept
#print axioms erased
#print axioms recoverIff
#print axioms lossWitness
end KUOS.Architecture.DependentOriginationEtaV103
