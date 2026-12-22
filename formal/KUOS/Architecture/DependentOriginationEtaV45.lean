import KUOS.Architecture.DependentOriginationEtaV44

/-! Local equivalence of stackification by naturality and double restriction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV45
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

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u v a b w x y l m n
variable {E : Type w} [Bicategory.{x,y} E]

section General
universe d e f
variable {B : Type l} [Bicategory.{n,m} B] {C : Type d} [Bicategory.{f,e} C]
variable (L : Pseudofunctor B C) (I : Pseudofunctor C B)
  (u₀ : Pseudofunctor.StrongTrans (Pseudofunctor.id B) (L.comp I))
  (P Q : Pseudofunctor B E)

def twice := probeRestriction I P Q ⋙ probeRestriction L (I.comp P) (I.comp Q)

def mixedAt (t : P ⟶ Q) :
    throughComparison P L I u₀ ≫ (twice L I P Q).obj t ≅ t ≫ throughComparison Q L I u₀ := by
  refine Pseudofunctor.StrongTrans.isoMk (fun A => (t.naturality (u₀.app A))) ?_
  intro A D p
  symm
  let q := I.map (L.map p)
  let s : p ≫ u₀.app D ≅ u₀.app A ≫ q := u₀.naturality p
  change ((α_ (P.map p) (P.map (u₀.app D)) (t.app (I.obj (L.obj D)))).inv ≫
      ((P.mapComp p (u₀.app D)).inv ≫ P.map₂ s.hom ≫
        (P.mapComp (u₀.app A) q).hom) ▷ t.app (I.obj (L.obj D)) ≫
      (α_ _ _ _).hom ≫ P.map (u₀.app A) ◁ (t.naturality q).hom ≫ (α_ _ _ _).inv) ≫
      (t.naturality (u₀.app A)).hom ▷ Q.map q =
    P.map p ◁ (t.naturality (u₀.app D)).hom ≫
      (α_ _ _ _).inv ≫ (t.naturality p).hom ▷ Q.map (u₀.app D) ≫
        (α_ _ _ _).hom ≫ t.app A ◁ ((Q.mapComp p (u₀.app D)).inv ≫ Q.map₂ s.hom ≫
          (Q.mapComp (u₀.app A) q).hom) ≫ (α_ _ _ _).inv
  apply (cancel_epi ((P.mapComp p (u₀.app D)).hom ▷ t.app (I.obj (L.obj D)) ≫
    (α_ (P.map p) (P.map (u₀.app D)) (t.app (I.obj (L.obj D)))).hom)).mp
  apply (cancel_mono (α_ (t.app A) (Q.map (u₀.app A)) (Q.map q)).hom).mp
  have h := t.naturality_naturality s.hom
  have k := congrArg (fun z => z ≫ t.app A ◁ (Q.mapComp (u₀.app A) q).hom) h
  simp only [Category.assoc] at k
  rw [t.naturality_comp] at k
  have j := congrArg (fun z => z ≫ t.app A ◁ ((Q.mapComp p (u₀.app D)).inv ≫
    Q.map₂ s.hom ≫ (Q.mapComp (u₀.app A) q).hom)) (t.naturality_comp p (u₀.app D))
  simp only [Category.assoc] at j
  rw [← Bicategory.whiskerLeft_comp, Iso.hom_inv_id_assoc,
    Bicategory.whiskerLeft_comp] at j
  rw [j] at k
  simp only [Category.assoc, Iso.inv_hom_id, Category.comp_id, Iso.hom_inv_id_assoc,
    Bicategory.comp_whiskerRight] at k ⊢
  rw [← Category.assoc, ← Bicategory.comp_whiskerRight, Iso.hom_inv_id,
    Bicategory.id_whiskerRight, Category.id_comp]
  exact k

def mixed :
    twice L I P Q ⋙ Bicategory.precomp (L.comp (I.comp Q)) (throughComparison P L I u₀) ≅
      Bicategory.postcomp P (throughComparison Q L I u₀) := by
  refine NatIso.ofComponents (mixedAt L I u₀ P Q) ?_
  intro t r m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact m.as.naturality (u₀.app A)

theorem twiceEquivalence (hp : ∀ A, InvertibleArrow (P.map (u₀.app A)))
    (hq : ∀ A, InvertibleArrow (Q.map (u₀.app A))) :
    (twice L I P Q).IsEquivalence := by
  let U := Bicategory.precomp (L.comp (I.comp Q)) (throughComparison P L I u₀)
  let V := Bicategory.postcomp P (throughComparison Q L I u₀)
  letI : U.IsEquivalence :=
    (densityPre (throughEquivalence P L I u₀ hp) _).isEquivalence_functor
  letI : V.IsEquivalence :=
    (densityPost P (throughEquivalence Q L I u₀ hq)).isEquivalence_inverse
  letI : (twice L I P Q ⋙ U).IsEquivalence :=
    Functor.isEquivalence_of_iso (mixed L I u₀ P Q).symm
  exact Functor.isEquivalence_of_comp_right (twice L I P Q) U

end General

section Cancellation
universe d₁ d₂ d₃ d₄ h₁ h₂ h₃ h₄
variable {A : Type d₁} {B : Type d₂} {C : Type d₃} {D : Type d₄}
  [Category.{h₁} A] [Category.{h₂} B] [Category.{h₃} C] [Category.{h₄} D]

theorem middle (F : A ⥤ B) (G : B ⥤ C) (H : C ⥤ D)
    [ (F ⋙ G).IsEquivalence ] [ (G ⋙ H).IsEquivalence ] : G.IsEquivalence := by
  letI : G.Faithful := ⟨fun {_ _ _ _} e => (G ⋙ H).map_injective (congrArg H.map e)⟩
  letI : G.Full := by
    constructor
    intro X Y m
    obtain ⟨f, hf⟩ := (G ⋙ H).map_surjective (H.map m)
    haveI : H.Faithful := by
      constructor
      intro U V i j e
      let a := (F ⋙ G).objObjPreimageIso U
      let b := (F ⋙ G).objObjPreimageIso V
      obtain ⟨p, hp⟩ := (F ⋙ G).map_surjective (a.hom ≫ i ≫ b.inv)
      obtain ⟨q, hq⟩ := (F ⋙ G).map_surjective (a.hom ≫ j ≫ b.inv)
      have t : F.map p = F.map q := by
        apply (G ⋙ H).map_injective
        change H.map ((F ⋙ G).map p) = H.map ((F ⋙ G).map q)
        rw [hp, hq]
        simp only [Functor.map_comp, e]
      apply (cancel_epi a.hom).mp
      apply (cancel_mono b.inv).mp
      rw [Category.assoc, Category.assoc, ← hp, ← hq]
      exact congrArg G.map t
    exact ⟨f, H.map_injective hf⟩
  letI : G.EssSurj := ⟨fun Y => ⟨F.obj ((F ⋙ G).objPreimage Y),
    ⟨(F ⋙ G).objObjPreimageIso Y⟩⟩⟩
  exact {}

end Cancellation

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E)

variable (R S : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E)

theorem localEquivalence : (probeRestriction (reflector.{u,v,a,b} J hi) R S).IsEquivalence := by
  let F := probeRestriction (reflector.{u,v,a,b} J hi) R S
  let G := probeRestriction (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) ((reflector.{u,v,a,b} J hi).comp R) ((reflector.{u,v,a,b} J hi).comp S)
  let H := probeRestriction (reflector.{u,v,a,b} J hi) ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp ((reflector.{u,v,a,b} J hi).comp R)) ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp ((reflector.{u,v,a,b} J hi).comp S))
  letI : (F ⋙ G).IsEquivalence :=
    twiceEquivalence (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) (stackEquivalence J hi).hom R S
      (fun A => mapInverse R _ ⟨atObject (stackEquivalence J hi) A, rfl⟩)
      (fun A => mapInverse S _ ⟨atObject (stackEquivalence J hi) A, rfl⟩)
  letI : (G ⋙ H).IsEquivalence :=
    twiceEquivalence (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (unitInto J hi) ((reflector.{u,v,a,b} J hi).comp R) ((reflector.{u,v,a,b} J hi).comp S)
      (fun A => mapInverse R _ (liftedArrow J hi _ (unitInverted J hi A)))
      (fun A => mapInverse S _ (liftedArrow J hi _ (unitInverted J hi A)))
  letI : G.IsEquivalence := middle F G H
  exact Functor.isEquivalence_of_comp_right F G

def homEquivalence : (R ⟶ S) ≌ ((reflector.{u,v,a,b} J hi).comp R ⟶ (reflector.{u,v,a,b} J hi).comp S) := by
  letI := localEquivalence J hi R S
  exact (probeRestriction (reflector.{u,v,a,b} J hi) R S).asEquivalence

theorem forward : (homEquivalence J hi R S).functor = probeRestriction (reflector.{u,v,a,b} J hi) R S := rfl

theorem modifications : (probeRestriction (reflector.{u,v,a,b} J hi) R S).Full ∧ (probeRestriction (reflector.{u,v,a,b} J hi) R S).Faithful := by
  letI := localEquivalence J hi R S
  exact ⟨inferInstance, inferInstance⟩

theorem transformations : (probeRestriction (reflector.{u,v,a,b} J hi) R S).EssSurj := by
  letI := localEquivalence J hi R S
  infer_instance

theorem localization :
    (FactorsThroughStacks J hi P ↔ InvertsUnits J hi P) ∧
      (probeRestriction (reflector.{u,v,a,b} J hi) R S).IsEquivalence :=
  ⟨factorIffUnits J hi P, localEquivalence J hi R S⟩

end
#print axioms twice
#print axioms mixedAt
#print axioms mixed
#print axioms twiceEquivalence
#print axioms middle
#print axioms localEquivalence
#print axioms homEquivalence
#print axioms forward
#print axioms modifications
#print axioms transformations
#print axioms localization
end KUOS.Architecture.DependentOriginationEtaV45
