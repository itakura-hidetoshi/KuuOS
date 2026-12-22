import KUOS.Architecture.DependentOriginationEtaV47

/-! Preservation and reflection of weighted bicolimits in stack presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV48
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV5
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV44

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV47
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u w
variable {I K : Type u} [Category.{u} I] [Category.{u} K]
  {E : Type w} [Bicategory.{u,u} E]

section Target
variable (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E)
def targetProbes : Pseudofunctor (LocallyDiscrete I)
    Eᵒᵖ where
  obj a := op (F.obj ⟨op a.as⟩)
  map f := (F.map (homOp f)).op
  map₂ e := Bicategory.Opposite.op2 (F.map₂ (homOpCell e))
  mapId a := (F.mapId ⟨op a.as⟩).op2
  mapComp f g := (F.mapComp (homOp g) (homOp f)).op2
  map₂_id f := by
    rw [show homOpCell (𝟙 f) = 𝟙 (homOp f) from Subsingleton.elim _ _, F.map₂_id]
    rfl
  map₂_comp {a b f g h} e d := by
    rw [show homOpCell (e ≫ d) = homOpCell e ≫ homOpCell d from Subsingleton.elim _ _, F.map₂_comp]
    rfl
  map₂_whisker_left {a b c} f {g h} e := by
    rw [show homOpCell (f ◁ e) = homOpCell e ▷ homOp f from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_whisker_right (homOpCell e) (homOp f))
  map₂_whisker_right {a b c f g} e h := by
    rw [show homOpCell (e ▷ h) = homOp h ◁ homOpCell e from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_whisker_left (homOp h) (homOpCell e))
  map₂_associator f g h := by
    rw [show homOpCell (α_ f g h).hom = (α_ (homOp h) (homOp g) (homOp f)).inv from Subsingleton.elim _ _]
    have targetAssoc {a b c d : LocallyDiscrete Iᵒᵖ}
        (p : a ⟶ b) (q : b ⟶ c) (r : c ⟶ d) :
        F.map₂ (α_ p q r).inv =
          (F.mapComp p (q ≫ r)).hom ≫ F.map p ◁ (F.mapComp q r).hom ≫
          (α_ (F.map p) (F.map q) (F.map r)).inv ≫
          (F.mapComp p q).inv ▷ F.map r ≫ (F.mapComp (p ≫ q) r).inv := by
      rw [← Category.assoc (F.mapComp p (q ≫ r)).hom (F.map p ◁ (F.mapComp q r).hom),
        F.mapComp_assoc_right_hom]
      simp only [Category.assoc, Iso.hom_inv_id_assoc, hom_inv_whiskerRight_assoc,
        Iso.hom_inv_id, Category.comp_id]
    exact congrArg Bicategory.Opposite.op2 (targetAssoc (homOp h) (homOp g) (homOp f))
  map₂_left_unitor f := by
    rw [show homOpCell (λ_ f).hom = (ρ_ (homOp f)).hom from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_right_unitor (homOp f))
  map₂_right_unitor f := by
    rw [show homOpCell (ρ_ f).hom = (λ_ (homOp f)).hom from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_left_unitor (homOp f))

variable (X : E)

def targetLegs := (targetProbes F).comp (Bicategory.yoneda₀ X)

def targetAction (Y : E) :
    (X ⟶ Y) ⥤ (targetLegs F X ⟶ targetLegs F Y) :=
  Bicategory.postcomposing₂ X Y ⋙ probeRestriction (targetProbes F) (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Y)

variable (Y Z : E)
def targetComposition {X : E} (r : X ⟶ Y) :
    Bicategory.precomp Z r ⋙ targetAction F X Z ≅
      targetAction F Y Z ⋙ Bicategory.precomp (targetLegs F Z) ((targetAction F X Y).obj r) := by
  refine NatIso.ofComponents (fun t =>
    (probeRestriction (targetProbes F) (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Z)).mapIso
      (Bicategory.yoneda.mapComp r t)) ?_
  intro t u m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  exact Bicategory.associator_inv_naturality_right p r m

end Target

variable (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
  (V : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E)
  (X : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (c : P ⟶ legs F X)

def legChangeIso {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}} (p : A ⟶ B) :
    Bicategory.precomp X p ⋙ V.mapFunctor A X ≅
      V.mapFunctor B X ⋙ Bicategory.precomp (V.obj X) (V.map p) :=
  NatIso.ofComponents (fun s => V.mapComp p s)
    (fun {_ _} m => V.toOplax.mapComp_naturality_right p m)

def mappedLegs : legs F X ⟶ targetLegs (F.comp V) (V.obj X) where
  app a := (V.mapFunctor (F.obj ⟨op a.as⟩) X).toCatHom
  naturality f := Cat.Hom.isoMk (legChangeIso V X (F.map (homOp f)))
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (legs F X).map₂_id,
      (targetLegs (F.comp V) (V.obj X)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let i := LocallyDiscrete.mk (op a.as)
    let m := (F.mapId i).hom
    change (V.mapComp (F.map (𝟙 i)) s).hom ≫
        ((V.map₂ m ≫ (V.mapId (F.obj i)).hom) ▷ V.map s ≫ (λ_ (V.map s)).hom) =
      V.map₂ (m ▷ s ≫ (λ_ s).hom) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [PrelaxFunctor.map₂_comp, V.map₂_whisker_right, V.map₂_left_unitor,
      Bicategory.comp_whiskerRight, Category.assoc, Iso.inv_hom_id_assoc, Category.comp_id]
  naturality_comp {a b d} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p := F.map (homOp g)
    let q := F.map (homOp f)
    let m := (F.mapComp (homOp g) (homOp f)).hom
    change (V.mapComp (F.map (homOp g ≫ homOp f)) s).hom ≫
        ((V.map₂ m ≫ (V.mapComp p q).hom) ▷ V.map s ≫ (α_ (V.map p) (V.map q) (V.map s)).hom) =
      V.map₂ (m ▷ s ≫ (α_ p q s).hom) ≫ 𝟙 _ ≫ (V.mapComp p (q ≫ s)).hom ≫ 𝟙 _ ≫
        V.map p ◁ (V.mapComp q s).hom ≫ 𝟙 _
    dsimp only [p, q]
    simp only [PrelaxFunctor.map₂_comp, V.map₂_whisker_right, V.map₂_associator,
      Bicategory.comp_whiskerRight, Category.assoc, Iso.inv_hom_id_assoc,
      Category.id_comp, Category.comp_id, Bicategory.whiskerLeft_inv_hom]

variable {Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}} (r : X ⟶ Y)

def mappedSquare :
    (action F X Y).obj r ≫ mappedLegs F V Y ≅
      mappedLegs F V X ≫ (targetAction (F.comp V) (V.obj X) (V.obj Y)).obj (V.map r) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun a => Cat.Hom.isoMk
    (NatIso.ofComponents (fun s => V.mapComp s r)
      (fun {_ _} m => V.toOplax.mapComp_naturality_left m r))) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext s
  let p := F.map (homOp f)
  change (V.mapComp (p ≫ s) r).hom ≫
      (𝟙 _ ≫ (V.mapComp p s).hom ▷ V.map r ≫ 𝟙 _ ≫ (α_ (V.map p) (V.map s) (V.map r)).hom ≫ 𝟙 _) =
    (𝟙 _ ≫ V.map₂ (α_ p s r).hom ≫ 𝟙 _ ≫ (V.mapComp p (s ≫ r)).hom ≫ 𝟙 _) ≫
      V.map p ◁ (V.mapComp s r).hom
  simp only [Category.id_comp, Category.comp_id, V.map₂_associator, Category.assoc,
    Iso.inv_hom_id_assoc, Bicategory.whiskerLeft_inv_hom]

def imageCone := c ≫ mappedLegs F V X

def imageComparison (Z : E) :=
  targetAction (F.comp V) (V.obj X) Z ⋙ Bicategory.precomp (targetLegs (F.comp V) Z)
    (imageCone F P V X c)

def Preserved : Prop := ∀ Z : E, (imageComparison F P V X c Z).IsEquivalence

variable (d : P ⟶ legs F Y)

def imageTransport (e : c ≫ (action F X Y).obj r ≅ d) :
    imageCone F P V X c ≫ (targetAction (F.comp V) (V.obj X) (V.obj Y)).obj (V.map r) ≅
      imageCone F P V Y d :=
  (α_ c (mappedLegs F V X) _) ≪≫
    Bicategory.whiskerLeftIso c (mappedSquare F V X r).symm ≪≫
    (α_ c ((action F X Y).obj r) (mappedLegs F V Y)).symm ≪≫
    Bicategory.whiskerRightIso e (mappedLegs F V Y)

def imageFactor (e : c ≫ (action F X Y).obj r ≅ d) (Z : E) :
    Bicategory.precomp Z (V.map r) ⋙ imageComparison F P V X c Z ≅
      imageComparison F P V Y d Z := by
  let b := imageCone F P V X c
  let t := (targetAction (F.comp V) (V.obj X) (V.obj Y)).obj (V.map r)
  let A := targetAction (F.comp V) (V.obj Y) Z
  let U := targetLegs (F.comp V) Z
  let i := CategoryTheory.Functor.isoWhiskerRight
    (targetComposition (F.comp V) (V.obj Y) Z (V.map r)) (Bicategory.precomp U b)
  let j := CategoryTheory.Functor.isoWhiskerLeft A (Bicategory.associatorNatIsoRight b t U).symm
  let k := CategoryTheory.Functor.isoWhiskerLeft A
    ((Bicategory.precomposing P (targetLegs (F.comp V) (V.obj Y)) U).mapIso
      (imageTransport F P V X c r d e))
  exact i ≪≫ j ≪≫ k

theorem transportIff (e : c ≫ (action F X Y).obj r ≅ d) (h : InvertibleArrow (V.map r)) :
    Preserved F P V X c ↔ Preserved F P V Y d := by
  apply forall_congr'
  intro Z
  let A := Bicategory.precomp Z (V.map r)
  let B := imageComparison F P V X c Z
  letI : A.IsEquivalence := precompOfInverse _ h Z
  rw [← CategoryTheory.Functor.isEquivalence_iff_of_iso (imageFactor F P V X c r d e Z)]
  constructor
  · intro hB
    letI : B.IsEquivalence := hB
    exact (inferInstance : (A ⋙ B).IsEquivalence)
  · intro hAB
    letI : (A ⋙ B).IsEquivalence := hAB
    exact Functor.isEquivalence_of_comp_left A B

def PresheafCocont : Prop :=
  ∀ (I : Type u) [Category.{u} I] (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})
    (c : P ⟶ legs F X), (∀ Y, (internalComparison F X c Y).IsEquivalence) →
      Preserved F P V X c

theorem standardIff :
    PresheafCocont V ↔ ∀ (I : Type u) [Category.{u} I] (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))
      (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}),
      Preserved F P V (vertex F P) (assembledCone F P) := by
  constructor
  · intro h I _ F P
    exact h I F P _ _ (assembledUniversal F P)
  · intro h I _ F P X c hc
    let r := reconstruct F P X c
    have hr : InvertibleArrow r := (twoTargets r).mpr
      ⟨(comparisonTest F P X c _).mp (hc _), (comparisonTest F P X c _).mp (hc _)⟩
    exact (transportIff F P V _ _ r c (recoverCone F P X c) (mapInverse V r hr)).mp (h I F P)

variable (J : GrothendieckTopology K)
  (hi : ∀ {A B : K} (g : A ⟶ B), IsIso g)
  (R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E)

theorem reflectedIff (hu : InvertsUnits J hi V) :
    Preserved F P V X c ↔ Preserved F P V (reflectSystem J X) (reflectedCone J F P X c) :=
  transportIff F P V X c (diagonal J X) _ (Iso.refl _) (hu X)

theorem stackTestIff (hu : InvertsUnits J hi V) (hc : StackUniversal J F P X c) :
    Preserved F P V (vertex F P) (assembledCone F P) ↔ Preserved F P V X c := by
  let r := reconstruct F P X c
  have hr : InvertibleArrow (V.map r) :=
    (unitCriterion J hi V).mpr hu r
      ((invertedIffStacks J hi r).mpr ((reconstructionTest J F P X c).mp hc))
  exact transportIff F P V _ _ r c (recoverCone F P X c) hr

def LocalCocont : Prop :=
  ∀ (I : Type u) [Category.{u} I] (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (B : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val))
    (c : P ⟶ legs F B.val), StackUniversal J F P B.val c → Preserved F P V B.val c

theorem transfer (hu : InvertsUnits J hi V) (h : PresheafCocont V) : LocalCocont V J := by
  intro I _ F P B c hc
  exact (stackTestIff F P V B.val c J hi hu hc).mp ((standardIff V).mp h I F P)

theorem reflectPreservation (hu : InvertsUnits J hi V) (h : LocalCocont V J) :
    PresheafCocont V := by
  apply (standardIff V).mpr
  intro I _ F P
  exact (reflectedIff F P V (vertex F P) (assembledCone F P) J hi hu).mpr
    (h I F P (stackColimit J hi F P) (stackLegs J F P) (stackLegsUniversal J F P))

theorem localIff (hu : InvertsUnits J hi V) :
    LocalCocont V J ↔ PresheafCocont V :=
  ⟨reflectPreservation V J hi hu, transfer V J hi hu⟩

def PresentedCocont : Prop := LocalCocont ((reflector.{u,u,u,u} J hi).comp R) J

theorem pullbackIff :
    PresentedCocont J hi R ↔ PresheafCocont ((reflector.{u,u,u,u} J hi).comp R) :=
  localIff ((reflector.{u,u,u,u} J hi).comp R) J hi (pullObject J hi E R).property

theorem stackDiagramTest (h : PresheafCocont ((reflector.{u,u,u,u} J hi).comp R))
    (D : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)))
    (B : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) (a : P ⟶ legs (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) B.val)
    (ha : StackUniversal J (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P B.val a) :
    Preserved (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P ((reflector.{u,u,u,u} J hi).comp R) B.val a :=
  (pullbackIff J hi R).mpr h I (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P B a ha

end
#print axioms targetProbes
#print axioms targetLegs
#print axioms targetAction
#print axioms targetComposition
#print axioms legChangeIso
#print axioms mappedLegs
#print axioms mappedSquare
#print axioms imageCone
#print axioms imageComparison
#print axioms Preserved
#print axioms imageTransport
#print axioms imageFactor
#print axioms transportIff
#print axioms PresheafCocont
#print axioms standardIff
#print axioms reflectedIff
#print axioms stackTestIff
#print axioms LocalCocont
#print axioms transfer
#print axioms reflectPreservation
#print axioms localIff
#print axioms PresentedCocont
#print axioms pullbackIff
#print axioms stackDiagramTest
end KUOS.Architecture.DependentOriginationEtaV48
