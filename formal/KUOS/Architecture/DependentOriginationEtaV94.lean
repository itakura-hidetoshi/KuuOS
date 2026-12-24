import KUOS.Architecture.DependentOriginationEtaV93
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! The visible centre of the localization and self-comparisons of reflected generators.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV94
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

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

local notation "Idx" => LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ
local notation "E" => chartEta W J hi
local notation "L" => LocalizedContext W

def Central (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) : Prop :=
  ∀ (x y : C) (f : W.Q.obj x ⟶ W.Q.obj y), f ≫ a y = a x ≫ f

def Visible (x : C) : Prop := (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x)

def Supported (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) : Prop :=
  ∀ x, ¬ Visible W J x → a x = 𝟙 _

section Extend
variable (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x)

def spread (z : L) : z ⟶ z := by
  let x := (Localization.Construction.objEquiv W).symm z
  have e : W.Q.obj x = z := (Localization.Construction.objEquiv W).apply_symm_apply z
  exact eqToHom e.symm ≫ a x ≫ eqToHom e

theorem spreadAt (x : C) : spread W a (W.Q.obj x) = a x := by
  have aux (y : C) (e : W.Q.obj y = W.Q.obj x) :
      eqToHom e.symm ≫ a y ≫ eqToHom e = a x := by
    have d : y = x := (Localization.Construction.objEquiv W).injective e
    subst y
    simp
  exact aux _ _

def conjugate : L ⥤ L where
  obj z := z
  map {z w} f := by
    letI := hi (spread W a z)
    exact inv (spread W a z) ≫ f ≫ spread W a w
  map_id z := by
    letI := hi (spread W a z)
    simp
  map_comp {z w t} f g := by
    letI := hi (spread W a z)
    letI := hi (spread W a w)
    simp [Category.assoc]

include hi in
theorem centralIff : Central W a ↔
    ∀ (x y : C) (f : x ⟶ y), W.Q.map f ≫ a y = a x ≫ W.Q.map f := by
  refine ⟨fun h x y f => h x y (W.Q.map f), fun h => ?_⟩
  have e : conjugate W hi a = 𝟭 L := by
    apply Localization.Construction.uniq (W := W)
    refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
    intro x y f
    letI := hi (spread W a (W.Q.obj x))
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    change inv (spread W a (W.Q.obj x)) ≫ W.Q.map f ≫ spread W a (W.Q.obj y) = W.Q.map f
    have v : W.Q.map f ≫ spread W a (W.Q.obj y) =
        spread W a (W.Q.obj x) ≫ W.Q.map f := by rw [spreadAt, spreadAt, h]
    rw [v]
    simp
  intro x y f
  have aux (F G : L ⥤ L) (d : F = G) : HEq (F.map f) (G.map f) := by subst G; rfl
  letI := hi (spread W a (W.Q.obj x))
  have r : inv (spread W a (W.Q.obj x)) ≫ f ≫ spread W a (W.Q.obj y) = f :=
    eq_of_heq (aux _ _ e)
  have t : f ≫ spread W a (W.Q.obj y) = spread W a (W.Q.obj x) ≫ f := by
    simpa only [IsIso.hom_inv_id_assoc] using congrArg (fun k => spread W a (W.Q.obj x) ≫ k) r
  rw [spreadAt, spreadAt] at t
  exact t

theorem centreExtension (h : Central W a) :
    ∃! t : 𝟭 L ⟶ 𝟭 L, ∀ x, t.app (W.Q.obj x) = a x := by
  have nat : ∀ {z w : L} (f : z ⟶ w), f ≫ spread W a w = spread W a z ≫ f := by
    intro z w f
    obtain ⟨x,rfl⟩ := (Localization.Construction.objEquiv W).surjective z
    obtain ⟨y,rfl⟩ := (Localization.Construction.objEquiv W).surjective w
    change f ≫ spread W a (W.Q.obj y) = spread W a (W.Q.obj x) ≫ f
    rw [spreadAt, spreadAt]
    exact h x y f
  refine ⟨{ app := spread W a, naturality := fun _ _ f => nat f }, spreadAt W a, ?_⟩
  intro t ht
  apply NatTrans.ext
  funext z
  obtain ⟨x,rfl⟩ := (Localization.Construction.objEquiv W).surjective z
  exact (ht x).trans (spreadAt W a x).symm
end Extend

def sample (p : E ⟶ E) (x : C) (z : L) (f : z ⟶ W.Q.obj x)
    (i : Live J ⟨op z⟩) : z ⟶ W.Q.obj x :=
  ((((p.app ⟨x⟩).hom.app ⟨op (op z)⟩).toFunctor.obj
    (fun _ => Discrete.mk f.op)) i).as.unop

def traceAt (p : E ⟶ E) (x : C) : W.Q.obj x ⟶ W.Q.obj x := by
  classical
  exact if h : Visible W J x then sample W J hi p x _ (𝟙 _) ⟨h⟩ else 𝟙 _

theorem traceLive (p : E ⟶ E) (x : C) (i : Live J ⟨op (W.Q.obj x)⟩) :
    traceAt W J hi p x = sample W J hi p x _ (𝟙 _) i := by
  unfold traceAt
  rw [dif_pos (show Visible W J x from i.down)]

theorem traceSupported (p : E ⟶ E) : Supported W J (traceAt W J hi p) := by
  intro x h
  unfold traceAt
  rw [dif_neg h]

theorem actionFormula (p : E ⟶ E) (x : C) (z : L) (f : z ⟶ W.Q.obj x)
    (i : Live J ⟨op z⟩) :
    sample W J hi p x z f i = f ≫ traceAt W J hi p x := by
  letI := hi f
  let j : Live J ⟨op (W.Q.obj x)⟩ := ⟨mt (emptyAlong hi J f).mpr i.down⟩
  let g := (inv f).op.op.toLoc
  have h := readValues ((p.app ⟨x⟩).hom.naturality g).hom
    (fun _ => Discrete.mk (𝟙 (op (W.Q.obj x)))) i
  have r := congrArg (fun d => d.as.unop) h
  change sample W J hi p x z (inv (inv f) ≫ 𝟙 _) i =
    inv (inv f) ≫ sample W J hi p x _ (𝟙 _) j at r
  rw [IsIso.inv_inv, Category.comp_id] at r
  rw [traceLive W J hi p x j]
  exact r

theorem traceCentral (p : E ⟶ E) : Central W (traceAt W J hi p) := by
  apply (centralIff W hi _).mpr
  intro x y f
  by_cases v : Visible W J x
  · let i : Live J ⟨op (W.Q.obj x)⟩ := ⟨v⟩
    have h := readValues (((p.naturality f.toLoc).hom.hom.as.app ⟨op (op (W.Q.obj x))⟩))
      (fun _ => Discrete.mk (𝟙 (op (W.Q.obj x)))) i
    have r := congrArg (fun d => d.as.unop) h
    change sample W J hi p y _ (𝟙 _ ≫ W.Q.map f) i =
      sample W J hi p x _ (𝟙 _) i ≫ W.Q.map f at r
    rw [Category.id_comp, actionFormula, ← traceLive] at r
    exact r
  · have n : ¬ Visible W J y := fun u => v (mt (emptyAlong hi J (W.Q.map f)).mp u)
    rw [traceSupported W J hi p x v, traceSupported W J hi p y n,
      Category.id_comp, Category.comp_id]


theorem repThin {x : C} {P : Pseudofunctor Idx Cat.{u,u}}
    {p q : P ⟶ sourceRep W J hi x} (m n : p ⟶ q) : m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro z
  apply fibreThin

theorem sampleAll (p : E ⟶ E) (x : C) (z : Idx)
    (a : (sourceRep W J hi x).obj z) (i : Live J ⟨op z.as.unop.unop⟩) :
    ((p.app ⟨x⟩).hom.app z).toFunctor.obj a i =
      Discrete.mk ((a i).as.unop ≫ traceAt W J hi p x).op := by
  have d : a = fun _ => a i := by
    funext j
    have e : j = i := by cases j; cases i; rfl
    rw [e]
  have r := actionFormula W J hi p x z.as.unop.unop (a i).as.unop i
  rw [d]
  exact congrArg (fun k => Discrete.mk k.op) r

def traceIso (p q : E ⟶ E) (h : traceAt W J hi p = traceAt W J hi q) : p ≅ q := by
  refine Pseudofunctor.StrongTrans.isoMk (fun x => ?_) ?_
  · have t : (p.app x).hom ≅ (q.app x).hom := by
      refine Pseudofunctor.StrongTrans.isoMk (fun z => fibreIso ?_) ?_
      · intro a i
        rw [sampleAll W J hi p x.as z a i, sampleAll W J hi q x.as z a i, h]
      · intros
        apply fibreThin
    exact { hom := ⟨t.hom⟩
            inv := ⟨t.inv⟩
            hom_inv_id := by apply InducedBicategory.hom₂_ext; exact t.hom_inv_id
            inv_hom_id := by apply InducedBicategory.hom₂_ext; exact t.inv_hom_id }
  · intros
    apply InducedBicategory.hom₂_ext
    apply repThin W J hi

theorem traceIff (p q : E ⟶ E) :
    Nonempty (p ≅ q) ↔ traceAt W J hi p = traceAt W J hi q := by
  refine ⟨?_, fun h => ⟨traceIso W J hi p q h⟩⟩
  rintro ⟨m⟩
  funext x
  by_cases v : Visible W J x
  · let i : Live J ⟨op (W.Q.obj x)⟩ := ⟨v⟩
    rw [traceLive W J hi p x i, traceLive W J hi q x i]
    have h := readValues ((m.hom.as.app ⟨x⟩).hom.as.app ⟨op (op (W.Q.obj x))⟩)
      (fun _ => Discrete.mk (𝟙 (op (W.Q.obj x)))) i
    exact congrArg (fun d => d.as.unop) h
  · rw [traceSupported W J hi p x v, traceSupported W J hi q x v]

section Realization
variable (a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) (h : Central W a)

def postEquiv (x : C) (z : L) :
    (op (W.Q.obj x) ⟶ op z) ≃ (op (W.Q.obj x) ⟶ op z) := by
  letI := hi (a x)
  exact { toFun := fun f => (f.unop ≫ a x).op
          invFun := fun f => (f.unop ≫ inv (a x)).op
          left_inv := by intro f; simp
          right_inv := by intro f; simp }

def repAct (x : C) : sourceRep W J hi x ⟶ sourceRep W J hi x where
  app z := sendFamily (Equiv.refl (Live J ⟨op z.as.unop.unop⟩))
    (postEquiv W hi a x z.as.unop.unop)
  naturality {z w} f := by
    apply fibreIso
    intro b i
    let g := f.as.unop.unop
    letI := hi g
    let k := (b (back J ((undoDoubleOpposite ⋙ reverseFunctor hi).map f.as).toLoc i)).as.unop
    change Discrete.mk ((inv g ≫ k) ≫ a x).op = Discrete.mk (inv g ≫ k ≫ a x).op
    rw [Category.assoc]
  naturality_naturality _ := by apply fibreThin
  naturality_id _ := by apply fibreThin
  naturality_comp _ _ := by apply fibreThin

def squareAct {x y : C} (f : x ⟶ y) :
    ((chartEta W J hi).map f.toLoc).hom ≫ repAct W J hi a y ≅ repAct W J hi a x ≫ ((chartEta W J hi).map f.toLoc).hom := by
  refine Pseudofunctor.StrongTrans.isoMk (fun z => fibreIso ?_) ?_
  · intro b i
    let k := (b i).as.unop
    change Discrete.mk ((k ≫ W.Q.map f) ≫ a y).op =
      Discrete.mk ((k ≫ a x) ≫ W.Q.map f).op
    rw [Category.assoc, h x y (W.Q.map f), Category.assoc]
  · intros
    apply fibreThin

def act : E ⟶ E where
  app x := InducedBicategory.mkHom (repAct W J hi a x.as)
  naturality {x y} f := by
    let s := squareAct W J hi a h f.as
    exact { hom := ⟨s.hom⟩
            inv := ⟨s.inv⟩
            hom_inv_id := by apply InducedBicategory.hom₂_ext; exact s.hom_inv_id
            inv_hom_id := by apply InducedBicategory.hom₂_ext; exact s.inv_hom_id }
  naturality_naturality := by intros; apply InducedBicategory.hom₂_ext; apply repThin W J hi
  naturality_id := by intros; apply InducedBicategory.hom₂_ext; apply repThin W J hi
  naturality_comp := by intros; apply InducedBicategory.hom₂_ext; apply repThin W J hi

def realize : Bicategory.Equivalence E E := by
  refine assemble (act W J hi a h) (fun x => ?_)
  let e := promote (repAct W J hi a x.as) (fun z =>
    sendEquivalence (Equiv.refl (Live J ⟨op z.as.unop.unop⟩)) (postEquiv W hi a x.as z.as.unop.unop))
  exact ⟨liftEquivalence (fun F : Pseudofunctor Idx Cat.{u,u} =>
    F.IsStack (liveAtlas J).generatedTopology) (X := (chartEta W J hi).obj x) (Y := (chartEta W J hi).obj x) e,rfl⟩

theorem realizeHom : (realize W J hi a h).hom = act W J hi a h := by
  unfold realize
  exact assembleHom _ _

theorem realizeLive (x : C) (v : Visible W J x) :
    traceAt W J hi (realize W J hi a h).hom x = a x := by
  rw [realizeHom, traceLive W J hi _ x ⟨v⟩]
  change 𝟙 _ ≫ a x = a x
  exact Category.id_comp _

theorem realizeSupported (s : Supported W J a) :
    traceAt W J hi (realize W J hi a h).hom = a := by
  funext x
  by_cases v : Visible W J x
  · exact realizeLive W J hi a h x v
  · exact (traceSupported W J hi _ x v).trans (s x v).symm

theorem kernelIff (b : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x) (k : Central W b) :
    Nonempty ((realize W J hi a h).hom ≅ (realize W J hi b k).hom) ↔
      ∀ x, Visible W J x → a x = b x := by
  rw [traceIff]
  constructor
  · intro e x v
    rw [← realizeLive W J hi a h x v, ← realizeLive W J hi b k x v, e]
  · intro e
    funext x
    by_cases v : Visible W J x
    · rw [realizeLive W J hi a h x v, realizeLive W J hi b k x v, e x v]
    · rw [traceSupported W J hi _ x v, traceSupported W J hi _ x v]
end Realization

theorem classification (p : E ⟶ E) :
    ∃! a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x,
      Supported W J a ∧ ∃ h : Central W a, Nonempty (p ≅ (realize W J hi a h).hom) := by
  refine ⟨traceAt W J hi p, ⟨traceSupported W J hi p, traceCentral W J hi p,
    (traceIff W J hi _ _).mpr (realizeSupported W J hi _ (traceCentral W J hi p)
      (traceSupported W J hi p)).symm⟩, ?_⟩
  rintro a ⟨s,h,k⟩
  exact ((traceIff W J hi _ _).mp k |>.trans (realizeSupported W J hi a h s)).symm

theorem traceId : traceAt W J hi (𝟙 E) = fun x => 𝟙 (W.Q.obj x) := by
  funext x
  by_cases v : Visible W J x
  · rw [traceLive W J hi _ x ⟨v⟩]
    rfl
  · exact traceSupported W J hi _ x v

def Rigid : Prop := ∀ a : ∀ x : C, W.Q.obj x ⟶ W.Q.obj x,
  Central W a → ∀ x, Visible W J x → a x = 𝟙 _

theorem rigidIff : (∀ p : Bicategory.Equivalence E E, Nonempty (p.hom ≅ 𝟙 E)) ↔ Rigid W J := by
  constructor
  · intro k a h x v
    have r := (traceIff W J hi _ _).mp (k (realize W J hi a h))
    rw [← realizeLive W J hi a h x v, r, traceId]
  · intro k p
    apply (traceIff W J hi _ _).mpr
    rw [traceId]
    funext x
    by_cases v : Visible W J x
    · exact k _ (traceCentral W J hi p.hom) x v
    · exact traceSupported W J hi _ x v

def LocalRigid : Prop :=
  ∀ x : C, Visible W J x → ∀ c : W.Q.obj x ⟶ W.Q.obj x,
    (∀ l : W.Q.obj x ⟶ W.Q.obj x, l ≫ c = c ≫ l) → c = 𝟙 _

include hi in
theorem extendLoop (x : C) (c : W.Q.obj x ⟶ W.Q.obj x)
    (h : ∀ l : W.Q.obj x ⟶ W.Q.obj x, l ≫ c = c ≫ l) :
    ∃ a : ∀ y : C, W.Q.obj y ⟶ W.Q.obj y, Central W a ∧ a x = c ∧
      ∀ y, ¬ Nonempty (W.Q.obj x ⟶ W.Q.obj y) → a y = 𝟙 _ := by
  classical
  have loc (y : C) : ∃ b : W.Q.obj y ⟶ W.Q.obj y,
      (∀ f : W.Q.obj x ⟶ W.Q.obj y, f ≫ b = c ≫ f) ∧
      (¬ Nonempty (W.Q.obj x ⟶ W.Q.obj y) → b = 𝟙 _) := by
    by_cases d : Nonempty (W.Q.obj x ⟶ W.Q.obj y)
    · obtain ⟨g⟩ := d
      letI := hi g
      refine ⟨inv g ≫ c ≫ g, ?_, fun n => (n ⟨g⟩).elim⟩
      intro f
      calc
        _ = ((f ≫ inv g) ≫ c) ≫ g := by simp only [Category.assoc]
        _ = (c ≫ (f ≫ inv g)) ≫ g := by rw [h (f ≫ inv g)]
        _ = c ≫ f := by simp
    · exact ⟨𝟙 _,fun f => (d ⟨f⟩).elim,fun _ => rfl⟩
  choose a ha using loc
  refine ⟨a, ?_, ?_, fun y => (ha y).2⟩
  · intro y z f
    by_cases d : Nonempty (W.Q.obj x ⟶ W.Q.obj y)
    · obtain ⟨g⟩ := d
      letI := hi g
      apply (cancel_epi g).mp
      rw [← Category.assoc, (ha z).1 (g ≫ f), ← Category.assoc g (a y), (ha y).1 g,
        Category.assoc]
    · letI := hi f
      have n : ¬ Nonempty (W.Q.obj x ⟶ W.Q.obj z) := fun ⟨g⟩ => d ⟨g ≫ inv f⟩
      rw [(ha z).2 n, (ha y).2 d, Category.comp_id, Category.id_comp]
  · simpa using (ha x).1 (𝟙 _)

include hi in
theorem localCriterion : Rigid W J ↔ LocalRigid W J := by
  constructor
  · intro r x v c h
    obtain ⟨a,k,e,_⟩ := extendLoop W hi x c h
    exact e.symm.trans (r a k x v)
  · exact fun r a k x v => r x v (a x) (k x x)

theorem presentedRigid (T : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
    (e : T = (liveAtlas J).generatedTopology) :
    (∀ p : Bicategory.Equivalence (presentedEta W J hi T e) (presentedEta W J hi T e),
      Nonempty (p.hom ≅ 𝟙 _)) ↔ Rigid W J := by
  subst T
  exact rigidIff W J hi

variable (V : MorphismProperty C) (K : GrothendieckTopology (LocalizedContext V))
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)
  (h : UniversalComparison W V J K hi hj A B ma mb)

theorem independenceCriterion :
    (∀ p : Bicategory.Equivalence (atlasEta W J hi A ma)
      ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h)),
        Nonempty (p.hom ≅ (atlasExplicit W V J K hi hj A B ma mb h).hom)) ↔ Rigid W J :=
  (atlasIndependence W V J K hi hj A B ma mb h).trans
    (presentedRigid W J hi _ ((matchesGenerated J hi A).mp ma))

theorem localIndependence :
    (∀ p : Bicategory.Equivalence (atlasEta W J hi A ma)
      ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h)),
        Nonempty (p.hom ≅ (atlasExplicit W V J K hi hj A B ma mb h).hom)) ↔ LocalRigid W J :=
  (independenceCriterion W J hi V K hj A B ma mb h).trans (localCriterion W J hi)

end
#print axioms Central
#print axioms Visible
#print axioms Supported
#print axioms spread
#print axioms spreadAt
#print axioms conjugate
#print axioms centralIff
#print axioms centreExtension
#print axioms sample
#print axioms traceAt
#print axioms traceLive
#print axioms traceSupported
#print axioms actionFormula
#print axioms traceCentral
#print axioms repThin
#print axioms sampleAll
#print axioms traceIso
#print axioms traceIff
#print axioms postEquiv
#print axioms repAct
#print axioms squareAct
#print axioms act
#print axioms realize
#print axioms realizeHom
#print axioms realizeLive
#print axioms realizeSupported
#print axioms kernelIff
#print axioms classification
#print axioms traceId
#print axioms Rigid
#print axioms rigidIff
#print axioms LocalRigid
#print axioms extendLoop
#print axioms localCriterion
#print axioms presentedRigid
#print axioms independenceCriterion
#print axioms localIndependence
end KUOS.Architecture.DependentOriginationEtaV94
