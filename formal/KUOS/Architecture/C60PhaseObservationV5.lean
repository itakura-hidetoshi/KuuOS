import KUOS.Architecture.C60PhaseObservationV4

/-! C60 phase observations: effective descent for arbitrary generalized elements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV5
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384
noncomputable section
local notation "SiteB" => LocallyDiscrete ((PhysicalLocalizationᵒᵖ)ᵒᵖ)
local notation "underlyingB" => higherStackObjectVal (W := physicalMarks) localizedFaceAtlas


open KUOS.Architecture.C60PhaseObservationV4
universe u
variable (X : (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)) {ι : Type u} (U : ι → Opens base60)
  (V : Opens base60) (j : ∀ i, U i ⟶ V) (cover : V ≤ iSup U)

def evaluateAt (a : X ⟶ sectionStack V) (t : SiteB) (x : (underlyingB X).obj t) :
    ringSheaf.obj.obj (op V) :=
  value (A := ↥(ringSheaf.obj.obj (op V))) a t x

theorem targetThin (a b : X ⟶ sectionStack V) (m n : a ⟶ b) : m = n :=
  thin (A := ↥(ringSheaf.obj.obj (op V))) (a := a) (b := b) m n

theorem isoFromMap (a b : X ⟶ sectionStack V) (m : a ⟶ b) : Nonempty (a ≅ b) :=
  (sectionTest a b).mpr (fun t x => Discrete.eq_of_hom ((m.hom.as.app t).toNatTrans.app x))

def compatibleFamily : ObjectProperty (∀ i, X ⟶ sectionStack (U i)) :=
  fun a => ∀ i k, Nonempty ((a i ≫ restrictStack (infLELeft (U i) (U k))) ≅
    (a k ≫ restrictStack (infLERight (U i) (U k))))


theorem compatibleIff (a : ∀ i, X ⟶ sectionStack (U i)) :
    compatibleFamily X U a ↔ ∀ t (x : (underlyingB X).obj t),
      TopCat.Presheaf.IsCompatible ringSheaf.obj U (fun i => evaluateAt X (U i) (a i) t x) := by
  constructor
  · intro h t x i k
    exact (sectionTest _ _).mp (h i k) t x
  · intro h i k
    exact (sectionTest _ _).mpr (fun t x => h t x i k)

theorem compatibleRestrictions (a : X ⟶ sectionStack V) :
    compatibleFamily X U (fun i => a ≫ restrictStack (j i)) := by
  intro i k
  exact (sectionTest _ _).mpr (fun _ _ => rfl)

def compareFamily : (X ⟶ sectionStack V) ⥤ (compatibleFamily X U).FullSubcategory :=
  (compatibleFamily X U).lift
    (CategoryTheory.Functor.pi' (C := fun i => (X ⟶ sectionStack (U i)))
      (fun i => Bicategory.postcomp (X) (restrictStack (j i))))
    (compatibleRestrictions X U V j)


include cover in
theorem effectiveFamily (a : ∀ i, X ⟶ sectionStack (U i)) :
    compatibleFamily X U a ↔ ∃ b : X ⟶ sectionStack V,
      ∀ i, Nonempty ((b ≫ restrictStack (j i)) ≅ a i) := by
  rw [compatibleIff]
  constructor
  · intro h
    have ex : ∀ t (x : (underlyingB X).obj t), ∃ z : ringSheaf.obj.obj (op V),
        ∀ i, ringSheaf.obj.map (j i).op z = evaluateAt X (U i) (a i) t x := by
      intro t x
      obtain ⟨z, hz, _⟩ := ringSheaf.existsUnique_gluing' U V j cover _ (h t x)
      exact ⟨z, hz⟩
    choose f hf using ex
    have m : ∀ t {x y : (underlyingB X).obj t}, (x ⟶ y) → f t x = f t y := by
      intro t x y k
      apply ringSheaf.eq_of_locally_eq' U V j cover
      intro i
      rw [hf, hf]
      exact Discrete.eq_of_hom (((a i).hom.app t).toFunctor.map k)
    have n : ∀ {t u : SiteB} (k : t ⟶ u) (x : (underlyingB X).obj t),
        f u (((underlyingB X).map k).toFunctor.obj x) = f t x := by
      intro t u k x
      apply ringSheaf.eq_of_locally_eq' U V j cover
      intro i
      rw [hf, hf]
      exact Discrete.eq_of_hom (((a i).hom.naturality k).hom.toNatTrans.app x)
    refine ⟨completion2MkHom (W := physicalMarks) localizedFaceAtlas (X := X)
      (Y := sectionStack V) (liftData (X := X) f m n), ?_⟩
    intro i
    exact (sectionTest _ _).mpr (fun t x => hf t x i)
  · rintro ⟨b, hb⟩ t x
    have e : (fun i => evaluateAt X (U i) (a i) t x) =
        (fun i => evaluateAt X (U i) (b ≫ restrictStack (j i)) t x) := by
      funext i
      exact ((sectionTest _ _).mp (hb i) t x).symm
    rw [e]
    exact (compatibleIff X U _).mp (compatibleRestrictions X U V j b) t x

include cover in
theorem jointFamily (a b : X ⟶ sectionStack V) :
    Nonempty (a ≅ b) ↔ ∀ i, Nonempty ((a ≫ restrictStack (j i)) ≅
      (b ≫ restrictStack (j i))) := by
  constructor
  · rintro ⟨h⟩ i
    exact ⟨(Bicategory.postcomp X (restrictStack (j i))).mapIso h⟩
  · intro h
    apply (sectionTest _ _).mpr
    intro t x
    exact ringSheaf.eq_of_locally_eq' U V j cover (evaluateAt X V a t x)
      (evaluateAt X V b t x) (fun i => (sectionTest _ _).mp (h i) t x)

include cover in
theorem descentFamily : (compareFamily X U V j).IsEquivalence := by
  let F := compareFamily X U V j
  letI : F.Faithful := ⟨fun {a b} {m n} _ => targetThin X V a b m n⟩
  letI : F.Full := by
    constructor
    intro a b m
    have h : Nonempty (a ≅ b) := by
      apply (jointFamily X U V j cover a b).mpr
      intro i
      exact isoFromMap X (U i) _ _ (m.hom i)
    obtain ⟨e⟩ := h
    refine ⟨e.hom, ?_⟩
    apply InducedCategory.hom_ext
    funext i
    apply targetThin
  letI : F.EssSurj := by
    constructor
    intro a
    obtain ⟨b, hb⟩ := (effectiveFamily X U V j cover a.obj).mp a.property
    refine ⟨b, ⟨?_⟩⟩
    apply ObjectProperty.isoMk
    exact CategoryTheory.Pi.isoMk (fun i => Classical.choice (hb i))
  change F.IsEquivalence
  exact ⟨inferInstance, inferInstance, inferInstance⟩

def descentFamilyEquivalence (h : V ≤ iSup U) :
    (X ⟶ sectionStack V) ≌ (compatibleFamily X U).FullSubcategory := by
  letI := descentFamily X U V j h
  exact (compareFamily X U V j).asEquivalence

include cover in
theorem glueOperations (a b : ∀ i, X ⟶ sectionStack (U i))
    (ha : compatibleFamily X U a) (hb : compatibleFamily X U b) :
    ∃ x y : X ⟶ sectionStack V, ∀ i,
      Nonempty ((x ≫ restrictStack (j i)) ≅ a i) ∧
      Nonempty ((y ≫ restrictStack (j i)) ≅ b i) ∧
      Nonempty ((sumAt x y ≫ restrictStack (j i)) ≅ sumAt (a i) (b i)) ∧
      Nonempty ((mulAt x y ≫ restrictStack (j i)) ≅ mulAt (a i) (b i)) := by
  obtain ⟨x, hx⟩ := (effectiveFamily X U V j cover a).mp ha
  obtain ⟨y, hy⟩ := (effectiveFamily X U V j cover b).mp hb
  refine ⟨x, y, fun i => ⟨hx i, hy i, ?_⟩⟩
  obtain ⟨⟨p⟩, ⟨q⟩, _⟩ := restrictions (j i) x y
  obtain ⟨⟨r⟩, ⟨t⟩⟩ := binaryCongr (hx i) (hy i)
  exact ⟨⟨p ≪≫ r⟩, ⟨q ≪≫ t⟩⟩


end
#print axioms evaluateAt
#print axioms targetThin
#print axioms isoFromMap
#print axioms compatibleFamily
#print axioms compatibleIff
#print axioms compatibleRestrictions
#print axioms compareFamily
#print axioms effectiveFamily
#print axioms jointFamily
#print axioms descentFamily
#print axioms descentFamilyEquivalence
#print axioms glueOperations
end KUOS.Architecture.C60PhaseObservationV5
