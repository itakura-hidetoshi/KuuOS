import KUOS.Architecture.DependentOriginationEtaV94
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Descent of eta symmetries over arbitrary families of groupoid presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV95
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

section Transport
variable (V : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext V))
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (U : MorphismProperty C) (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

def moveCentre (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) (x : C) :
    V.Q.obj x ⟶ V.Q.obj x := (shift W V hi hj).functor.map (a x)

theorem moveCentral (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) (h : Central W a) :
    Central V (moveCentre W hi V hj a) := by
  apply (centralIff V hj _).mpr
  intro x y f
  let G := (shift W V hi hj).functor
  have r := congrArg G.map (h x y (W.Q.map f))
  have d : G.map (W.Q.map f) = V.Q.map f := shiftGenerator W V hi hj f
  rw [G.map_comp,G.map_comp,d] at r
  exact r

theorem moveComp (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) :
    moveCentre V hj U hk (moveCentre W hi V hj a) = moveCentre W hi U hk a := by
  funext x
  exact mapCompAt W V hi hj U hk (a x)

theorem moveReturn (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) :
    moveCentre V hj W hi (moveCentre W hi V hj a) = a := by
  rw [moveComp]
  funext x
  exact mapIdAt W hi (a x)

theorem moveEq (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x)
    (b : ∀ x : C, V.Q.obj x ⟶ V.Q.obj x) (x : C) :
    moveCentre W hi V hj a x = b x ↔ a x = moveCentre V hj W hi b x := by
  constructor
  · intro e
    unfold moveCentre
    rw [← e]
    exact (congrFun (moveReturn W hi V hj a) x).symm
  · intro e
    unfold moveCentre
    rw [e]
    exact congrFun (moveReturn V hj W hi b) x

def restrictSym (p : chartEta W J hi ⟶ chartEta W J hi) :
    Bicategory.Equivalence (chartEta V K hj) (chartEta V K hj) :=
  realize V K hj _ (moveCentral W hi V hj _ (traceCentral W J hi p))

theorem restrictTest (p : chartEta W J hi ⟶ chartEta W J hi)
    (q : chartEta V K hj ⟶ chartEta V K hj) :
    Nonempty ((restrictSym W J hi V K hj p).hom ≅ q) ↔
      ∀ x, Visible V K x →
        traceAt W J hi p x = moveCentre V hj W hi (traceAt V K hj q) x := by
  rw [traceIff]
  constructor
  · intro e x v
    apply (moveEq W hi V hj _ _ x).mp
    exact (realizeLive V K hj _ (moveCentral W hi V hj _ (traceCentral W J hi p)) x v).symm.trans
      (congrFun e x)
  · intro e
    funext x
    by_cases v : Visible V K x
    · unfold restrictSym
      rw [realizeLive V K hj _ _ x v]
      exact (moveEq W hi V hj _ _ x).mpr (e x v)
    · exact (traceSupported V K hj _ x v).trans (traceSupported V K hj q x v).symm

theorem restrictKernel (p q : chartEta W J hi ⟶ chartEta W J hi) :
    Nonempty ((restrictSym W J hi V K hj p).hom ≅ (restrictSym W J hi V K hj q).hom) ↔
      ∀ x, Visible V K x → traceAt W J hi p x = traceAt W J hi q x := by
  unfold restrictSym
  rw [kernelIff]
  constructor
  · intro e x v
    have k := (moveEq W hi V hj _ _ x).mp (e x v)
    rw [moveReturn] at k
    exact k
  · intro e x v
    unfold moveCentre
    rw [e x v]

theorem restrictSelf (p : chartEta W J hi ⟶ chartEta W J hi) :
    Nonempty ((restrictSym W J hi W J hi p).hom ≅ p) := by
  rw [restrictTest]
  intro x _
  exact (mapIdAt W hi (traceAt W J hi p x)).symm

theorem restrictComp (D : GrothendieckTopology (LocalizedContext U))
    (inc : ∀ x, Visible U D x → Visible V K x)
    (p : chartEta W J hi ⟶ chartEta W J hi) :
    Nonempty ((restrictSym V K hj U D hk (restrictSym W J hi V K hj p).hom).hom ≅
      (restrictSym W J hi U D hk p).hom) := by
  unfold restrictSym
  rw [kernelIff]
  intro x v
  rw [← moveComp W hi V hj U hk (traceAt W J hi p)]
  exact congrArg (fun f : V.Q.obj x ⟶ V.Q.obj x => (shift V U hj hk).functor.map f)
    (realizeLive V K hj _ (moveCentral W hi V hj _ (traceCentral W J hi p)) x (inc x v))
end Transport

section Patches
variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (inc : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  (q : ∀ i, chartEta (V i) (K i) (hj i) ⟶ chartEta (V i) (K i) (hj i))

def Seen (x : C) : Prop := ∃ i, Visible (V i) (K i) x

def localValue (i : I) := moveCentre (V i) (hj i) W hi (traceAt (V i) (K i) (hj i) (q i))

def Compatible : Prop := ∀ i j x,
  Visible (V i) (K i) x → Visible (V j) (K j) x →
    localValue W hi V K hj q i x = localValue W hi V K hj q j x

def Glued (p : chartEta W J hi ⟶ chartEta W J hi) : Prop := ∀ i,
  Nonempty ((restrictSym W J hi (V i) (K i) (hj i) p).hom ≅ q i)

theorem glueValues (p : chartEta W J hi ⟶ chartEta W J hi) :
    Glued W J hi V K hj q p ↔ ∀ i x, Visible (V i) (K i) x →
      traceAt W J hi p x = localValue W hi V K hj q i x :=
  forall_congr' fun i => restrictTest W J hi (V i) (K i) (hj i) p (q i)

def patch (x : C) : W.Q.obj x ⟶ W.Q.obj x := by
  classical
  exact if e : Seen V K x then localValue W hi V K hj q e.choose x else 𝟙 _

theorem patchAt (h : Compatible W hi V K hj q) (i : I) (x : C) (v : Visible (V i) (K i) x) :
    patch W hi V K hj q x = localValue W hi V K hj q i x := by
  have e : Seen V K x := ⟨i,v⟩
  unfold patch
  rw [dif_pos e]
  exact h _ _ x e.choose_spec v

theorem offPatch (x : C) (e : ¬ Seen V K x) : patch W hi V K hj q x = 𝟙 _ := by
  unfold patch
  rw [dif_neg e]

include hi hj in
theorem visibleAlong (i : I) {x y : C} (f : W.Q.obj x ⟶ W.Q.obj y) :
    Visible (V i) (K i) x ↔ Visible (V i) (K i) y :=
  not_congr (emptyAlong (hj i) (K i) ((shift W (V i) hi (hj i)).functor.map f))

theorem patchCentral (h : Compatible W hi V K hj q) : Central W (patch W hi V K hj q) := by
  intro x y f
  by_cases e : Seen V K x
  · obtain ⟨i,v⟩ := e
    rw [patchAt W hi V K hj q h i x v,
      patchAt W hi V K hj q h i y ((visibleAlong W hi V K hj i f).mp v)]
    exact moveCentral (V i) (hj i) W hi _ (traceCentral (V i) (K i) (hj i) (q i)) x y f
  · have n : ¬ Seen V K y := fun ⟨i,v⟩ => e ⟨i,(visibleAlong W hi V K hj i f).mpr v⟩
    rw [offPatch W hi V K hj q x e,offPatch W hi V K hj q y n,Category.comp_id,Category.id_comp]

theorem necessary (p : chartEta W J hi ⟶ chartEta W J hi) (g : Glued W J hi V K hj q p) :
    Compatible W hi V K hj q := by
  have e := (glueValues W J hi V K hj q p).mp g
  exact fun i j x v u => (e i x v).symm.trans (e j x u)

include inc in
theorem descentIff :
    (∃ p : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi),
      Glued W J hi V K hj q p.hom) ↔ Compatible W hi V K hj q := by
  refine ⟨fun ⟨p,g⟩ => necessary W J hi V K hj q p.hom g, fun h => ?_⟩
  refine ⟨realize W J hi _ (patchCentral W hi V K hj q h), ?_⟩
  apply (glueValues W J hi V K hj q _).mpr
  intro i x v
  rw [realizeLive W J hi _ _ x (inc i x v)]
  exact patchAt W hi V K hj q h i x v

def Detects : Prop := ∀ p r : chartEta W J hi ⟶ chartEta W J hi,
  (∀ i, Nonempty ((restrictSym W J hi (V i) (K i) (hj i) p).hom ≅
    (restrictSym W J hi (V i) (K i) (hj i) r).hom)) → Nonempty (p ≅ r)

def GapRigid : Prop := ∀ x, Visible W J x → ¬ Seen V K x →
  ∀ c : W.Q.obj x ⟶ W.Q.obj x, (∀ f : W.Q.obj x ⟶ W.Q.obj x, f ≫ c = c ≫ f) → c = 𝟙 _

theorem gapWitness (x : C) (v : Visible W J x) (n : ¬ Seen V K x)
    (c : W.Q.obj x ⟶ W.Q.obj x) (h : ∀ f : W.Q.obj x ⟶ W.Q.obj x, f ≫ c = c ≫ f) :
    ∃ p : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi),
      traceAt W J hi p.hom x = c ∧ ∀ i,
      Nonempty ((restrictSym W J hi (V i) (K i) (hj i) p.hom).hom ≅
        (restrictSym W J hi (V i) (K i) (hj i) (𝟙 _)).hom) := by
  obtain ⟨a,k,e,d⟩ := extendLoop W hi x c h
  refine ⟨realize W J hi a k,(realizeLive W J hi a k x v).trans e,?_⟩
  intro i
  apply (restrictKernel W J hi (V i) (K i) (hj i) _ _).mpr
  intro y u
  rw [traceId]
  by_cases t : Visible W J y
  · rw [realizeLive W J hi a k y t]
    exact d y (fun ⟨f⟩ => n ⟨i,(visibleAlong W hi V K hj i f).mpr u⟩)
  · exact traceSupported W J hi _ y t

theorem detectsIff : Detects W J hi V K hj ↔ GapRigid W J V K := by
  constructor
  · intro d x v n c h
    obtain ⟨p,e,t⟩ := gapWitness W J hi V K hj x v n c h
    have r := (traceIff W J hi _ _).mp (d p.hom _ t)
    rw [← e,r,traceId]
  · intro h p r t
    apply (traceIff W J hi p r).mpr
    funext x
    by_cases v : Visible W J x
    · by_cases u : Seen V K x
      · obtain ⟨i,m⟩ := u
        exact (restrictKernel W J hi (V i) (K i) (hj i) p r).mp (t i) x m
      · exact (h x v u _ (traceCentral W J hi p x x)).trans
          (h x v u _ (traceCentral W J hi r x x)).symm
    · exact (traceSupported W J hi p x v).trans (traceSupported W J hi r x v).symm

theorem glueUnique (h : GapRigid W J V K) (p r : chartEta W J hi ⟶ chartEta W J hi)
    (a : Glued W J hi V K hj q p) (b : Glued W J hi V K hj q r) : Nonempty (p ≅ r) := by
  apply (detectsIff W J hi V K hj).mpr h p r
  intro i
  exact ⟨(a i).some ≪≫ (b i).some.symm⟩

include inc in
theorem effectiveDescent :
    (∀ s : ∀ i, chartEta (V i) (K i) (hj i) ⟶ chartEta (V i) (K i) (hj i),
      Compatible W hi V K hj s →
      ∃ p : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi),
        Glued W J hi V K hj s p.hom ∧ ∀ r : chartEta W J hi ⟶ chartEta W J hi,
          Glued W J hi V K hj s r → Nonempty (p.hom ≅ r)) ↔ GapRigid W J V K := by
  constructor
  · intro d
    apply (detectsIff W J hi V K hj).mp
    intro p r t
    let s := fun i => (restrictSym W J hi (V i) (K i) (hj i) r).hom
    have g : Glued W J hi V K hj s r := fun _ => ⟨Iso.refl _⟩
    obtain ⟨b,_,u⟩ := d s (necessary W J hi V K hj s r g)
    exact ⟨(u p t).some.symm ≪≫ (u r g).some⟩
  · intro h s a
    obtain ⟨p,b⟩ := (descentIff W J hi V K hj inc s).mpr a
    exact ⟨p,b,fun r => glueUnique W J hi V K hj s h p.hom r b⟩
end Patches

end
#print axioms moveCentre
#print axioms moveCentral
#print axioms moveComp
#print axioms moveReturn
#print axioms moveEq
#print axioms restrictSym
#print axioms restrictTest
#print axioms restrictKernel
#print axioms restrictSelf
#print axioms restrictComp
#print axioms Seen
#print axioms localValue
#print axioms Compatible
#print axioms Glued
#print axioms glueValues
#print axioms patch
#print axioms patchAt
#print axioms offPatch
#print axioms visibleAlong
#print axioms patchCentral
#print axioms necessary
#print axioms descentIff
#print axioms Detects
#print axioms GapRigid
#print axioms gapWitness
#print axioms detectsIff
#print axioms glueUnique
#print axioms effectiveDescent
end KUOS.Architecture.DependentOriginationEtaV95
