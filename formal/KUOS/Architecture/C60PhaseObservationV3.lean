import KUOS.Architecture.C60PhaseObservationV2
import Mathlib.Topology.Sheaves.SheafCondition.UniqueGluing
import Mathlib.CategoryTheory.Pi.Basic
import Mathlib.CategoryTheory.ObjectProperty.FullSubcategory

/-! Effective descent for physical probes of the C60 observation stacks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV3
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384
noncomputable section

universe u
variable (s : Site) {ι : Type u} (U : ι → Opens base60)
  (V : Opens base60) (j : ∀ i, U i ⟶ V) (cover : V ≤ iSup U)

/-- Thinness is local to these probe categories. It gives uniqueness of
overlap comparisons and commutativity of parallel cocycle composites. -/
theorem probeThin (a b : physicalEta.obj ⟨s⟩ ⟶ sectionStack V) (m n : a ⟶ b) : m = n := by
  apply (sectionEvaluation s V).functor.map_injective
  exact Subsingleton.elim _ _

def matching : ObjectProperty (∀ i, physicalEta.obj ⟨s⟩ ⟶ sectionStack (U i)) :=
  fun a => ∀ i k, Nonempty ((a i ≫ restrictStack (infLELeft (U i) (U k))) ≅
    (a k ≫ restrictStack (infLERight (U i) (U k))))

theorem matchingIff (a : ∀ i, physicalEta.obj ⟨s⟩ ⟶ sectionStack (U i)) :
    matching s U a ↔ TopCat.Presheaf.IsCompatible ringSheaf.obj U
      (fun i => ((sectionEvaluation s (U i)).functor.obj (a i)).as) := by
  unfold matching TopCat.Presheaf.IsCompatible
  apply forall_congr'
  intro i
  apply forall_congr'
  intro k
  rw [evalDetect s (U i ⊓ U k), evaluateRestrict, evaluateRestrict]

theorem restrictMatching (a : physicalEta.obj ⟨s⟩ ⟶ sectionStack V) :
    matching s U (fun i => a ≫ restrictStack (j i)) := by
  apply (matchingIff s U _).mpr
  intro i k
  simp only [evaluateRestrict]
  rfl

/-- Morphisms are actual families of modifications. All overlap squares
commute by probeThin. No quotient of local arrows is taken. -/
def comparison : (physicalEta.obj ⟨s⟩ ⟶ sectionStack V) ⥤ (matching s U).FullSubcategory :=
  (matching s U).lift
    (CategoryTheory.Functor.pi' (C := fun i => (physicalEta.obj ⟨s⟩ ⟶ sectionStack (U i)))
      (fun i => Bicategory.postcomp (physicalEta.obj ⟨s⟩) (restrictStack (j i))))
    (restrictMatching s U V j)

include cover in
theorem effective (a : ∀ i, physicalEta.obj ⟨s⟩ ⟶ sectionStack (U i)) :
    matching s U a ↔ ∃ b : physicalEta.obj ⟨s⟩ ⟶ sectionStack V,
      ∀ i, Nonempty ((b ≫ restrictStack (j i)) ≅ a i) := by
  rw [matchingIff]
  constructor
  · intro h
    obtain ⟨x, hx, _⟩ := ringSheaf.existsUnique_gluing' U V j cover _ h
    let e := sectionEvaluation s V
    refine ⟨e.inverse.obj ⟨x⟩, ?_⟩
    intro i
    rw [evalDetect s (U i), evaluateRestrict]
    have k : (e.functor.obj (e.inverse.obj ⟨x⟩)).as = x :=
      Discrete.eq_of_hom (e.counitIso.app ⟨x⟩).hom
    exact (congrArg (fun t => ringSheaf.obj.map (j i).op t) k).trans (hx i)
  · rintro ⟨b, hb⟩
    have eq : (fun i => ((sectionEvaluation s (U i)).functor.obj (a i)).as) =
        (fun i => ((sectionEvaluation s (U i)).functor.obj (b ≫ restrictStack (j i))).as) := by
      funext i
      exact ((evalDetect s (U i) _ _).mp (hb i)).symm
    rw [eq]
    exact (matchingIff s U _).mp (restrictMatching s U V j b)

include cover in
theorem joint (a b : physicalEta.obj ⟨s⟩ ⟶ sectionStack V) :
    Nonempty (a ≅ b) ↔ ∀ i, Nonempty ((a ≫ restrictStack (j i)) ≅
      (b ≫ restrictStack (j i))) := by
  rw [evalDetect s V]
  constructor
  · intro h i
    rw [localTest s (j i), h]
  · intro h
    exact ringSheaf.eq_of_locally_eq' U V j cover _ _
      (fun i => (localTest s (j i) a b).mp (h i))

include cover in
theorem descent : (comparison s U V j).IsEquivalence := by
  let F := comparison s U V j
  letI : F.Faithful := ⟨fun {a b} {m n} _ => probeThin s V a b m n⟩
  letI : F.Full := by
    constructor
    intro a b m
    have h : Nonempty (a ≅ b) := by
      apply (joint s U V j cover a b).mpr
      intro i
      apply (evalDetect s (U i) _ _).mpr
      exact Discrete.eq_of_hom ((sectionEvaluation s (U i)).functor.map (m.hom i))
    obtain ⟨e⟩ := h
    refine ⟨e.hom, ?_⟩
    apply InducedCategory.hom_ext
    funext i
    apply probeThin
  letI : F.EssSurj := by
    constructor
    intro a
    obtain ⟨b, hb⟩ := (effective s U V j cover a.obj).mp a.property
    refine ⟨b, ⟨?_⟩⟩
    apply ObjectProperty.isoMk
    exact CategoryTheory.Pi.isoMk (fun i => Classical.choice (hb i))
  change F.IsEquivalence
  exact ⟨inferInstance, inferInstance, inferInstance⟩

def descentEquivalence (h : V ≤ iSup U) :
    (physicalEta.obj ⟨s⟩ ⟶ sectionStack V) ≌ (matching s U).FullSubcategory := by
  letI := descent s U V j h
  exact (comparison s U V j).asEquivalence

end
#print axioms probeThin
#print axioms matching
#print axioms matchingIff
#print axioms restrictMatching
#print axioms comparison
#print axioms effective
#print axioms joint
#print axioms descent
#print axioms descentEquivalence
end KUOS.Architecture.C60PhaseObservationV3
