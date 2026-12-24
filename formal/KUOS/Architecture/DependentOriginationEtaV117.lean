import KUOS.Architecture.DependentOriginationEtaV116

/-! Arbitrary covers, weighted reflection and directed generator universality.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV117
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
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)


section Covers
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  (p : A ⟶ B) {x : K} {ι : Type v} {U : ι → K}
  (f : ∀ i, U i ⟶ x) (hf : Sieve.ofArrows _ f ∈ J x) (hb : B.IsStack J)

def descentEquiv (h : Sieve.ofArrows _ f ∈ J x) (k : B.IsStack J) :
    B.obj ⟨op x⟩ ≌ B.DescentData f := by
  letI := B.isEquivalence_toDescentData f h
  exact (B.toDescentData f).asEquivalence

/-- Gluing in each stack target, including empty families. -/
def glueInto (h : Sieve.ofArrows _ f ∈ J x) (k : B.IsStack J) :
    A.DescentData f ⥤ B.obj ⟨op x⟩ :=
  descMap p f ⋙ (descentEquiv J f h k).inverse

def glueComparison (h : Sieve.ofArrows _ f ∈ J x) (k : B.IsStack J) :
    glueInto J p f h k ⋙ B.toDescentData f ≅ descMap p f :=
  Functor.isoWhiskerLeft (descMap p f) (descentEquiv J f h k).counitIso ≪≫
    (descMap p f).rightUnitor

def glueRecovery (h : Sieve.ofArrows _ f ∈ J x) (k : B.IsStack J) :
    A.toDescentData f ⋙ glueInto J p f h k ≅ (p.app ⟨op x⟩).toFunctor :=
  (Functor.associator _ _ _).symm ≪≫
    Functor.isoWhiskerRight (descIso p f) (descentEquiv J f h k).inverse ≪≫
    Functor.associator _ _ _ ≪≫
    Functor.isoWhiskerLeft _ (descentEquiv J f h k).unitIso.symm ≪≫
    Functor.rightUnitor _

include hf hb in
theorem glueLift (D : A.DescentData f) (M : B.obj ⟨op x⟩)
    (m : (B.toDescentData f).obj M ⟶ (descMap p f).obj D) :
    ∃! g : M ⟶ (glueInto J p f hf hb).obj D,
      (B.toDescentData f).map g ≫ (glueComparison J p f hf hb).hom.app D = m := by
  letI := B.isEquivalence_toDescentData f hf
  let e := (glueComparison J p f hf hb).app D
  let L := B.toDescentData f
  refine ⟨L.preimage (m ≫ e.inv),?_,?_⟩
  · change L.map _ ≫ e.hom = _
    rw [L.map_preimage,Category.assoc,Iso.inv_hom_id,Category.comp_id]
  · intro g h
    apply L.map_injective
    rw [L.map_preimage]
    exact (Iso.eq_comp_inv e).mpr h

theorem overlap (D : A.DescentData f) {y : K} (q : y ⟶ x)
    {i j : ι} (a : y ⟶ U i) (b : y ⟶ U j) (ha : a ≫ f i = q) (hb' : b ≫ f j = q) :
    ((descMap p f).obj D).hom q a b ha hb' =
      (rho p a (D.obj i)).inv ≫ (p.app ⟨op y⟩).toFunctor.map (D.hom q a b ha hb') ≫
        (rho p b (D.obj j)).hom := rfl

theorem triple (D : A.DescentData f) {y : K} (q : y ⟶ x)
    {i j k : ι} (a : y ⟶ U i) (b : y ⟶ U j) (c : y ⟶ U k)
    (ha : a ≫ f i = q) (hb' : b ≫ f j = q) (hc : c ≫ f k = q) :
    ((descMap p f).obj D).hom q a b ha hb' ≫ ((descMap p f).obj D).hom q b c hb' hc =
      ((descMap p f).obj D).hom q a c ha hc :=
  ((descMap p f).obj D).hom_comp q a b c ha hb' hc

theorem simultaneous (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    F.IsStack J ↔ (∀ x : K, (⊥ : Sieve x) ∈ J x →
      Nonempty (F.obj ⟨op x⟩ ≌ Discrete Unit)) ∧ effective J F ∧ arrows J F :=
  (descentIff J F).trans (and_congr_right fun _ => splitIntermediate J F)
end Covers

open KUOS.Architecture.DependentOriginationEtaV5 (homOp)
section Transport
variable {I : Type u} [Category.{u} I] {E : Type w} [Bicategory.{u,u} E]
  (V W : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E)
  (t : Pseudofunctor.StrongTrans V W) (Z : E)

/-- v50 restriction with no extra precomposition, retaining the actual composite constraints. -/
def changeLegs : targetLegs W Z ⟶ targetLegs V Z where
  app a := (Bicategory.precomp Z (t.app ⟨op a.as⟩)).toCatHom
  naturality f := Cat.Hom.isoMk (bend V W t Z (homOp f))
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (targetLegs W Z).map₂_id,
      (targetLegs V Z).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (W.obj ⟨op a.as⟩ ⟶ Z) at S
    let i := LocallyDiscrete.mk (op a.as)
    let U := V
    let T := W
    let b := t
    let r := b.app i
    change ((α_ r (T.map (𝟙 i)) S).inv ≫ (b.naturality (𝟙 i)).inv ▷ S ≫
        (α_ (U.map (𝟙 i)) r S).hom) ≫ ((U.mapId i).hom ▷ (r ≫ S) ≫ (λ_ _).hom) =
      r ◁ ((T.mapId i).hom ▷ S ≫ (λ_ S).hom) ≫ 𝟙 _ ≫ 𝟙 _
    calc
      _ = (α_ r (T.map (𝟙 i)) S).inv ≫
          ((b.naturality (𝟙 i)).inv ≫ (U.mapId i).hom ▷ r) ▷ S ≫
          (α_ (𝟙 _) r S).hom ≫ (λ_ _).hom := by bicategory
      _ = _ := by
        dsimp only [r]
        rw [reverseUnit U T b i]
        bicategory
  naturality_comp {a d e} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (W.obj ⟨op a.as⟩ ⟶ Z) at S
    let U := V
    let T := W
    let b := t
    let p := homOp g
    let q := homOp f
    let r := b.app ⟨op e.as⟩
    let s := b.app ⟨op d.as⟩
    let u := b.app ⟨op a.as⟩
    change ((α_ r (T.map (p ≫ q)) S).inv ≫ (b.naturality (p ≫ q)).inv ▷ S ≫
        (α_ (U.map (p ≫ q)) u S).hom) ≫
        ((U.mapComp p q).hom ▷ (u ≫ S) ≫ (α_ (U.map p) (U.map q) (u ≫ S)).hom) =
      r ◁ ((T.mapComp p q).hom ▷ S ≫ (α_ (T.map p) (T.map q) S).hom) ≫ 𝟙 _ ≫
        ((α_ r (T.map p) (T.map q ≫ S)).inv ≫ (b.naturality p).inv ▷ (T.map q ≫ S) ≫
          (α_ (U.map p) s (T.map q ≫ S)).hom) ≫ 𝟙 _ ≫
        U.map p ◁ ((α_ s (T.map q) S).inv ≫ (b.naturality q).inv ▷ S ≫
          (α_ (U.map q) u S).hom) ≫ 𝟙 _
    calc
      _ = (α_ r (T.map (p ≫ q)) S).inv ≫
          ((b.naturality (p ≫ q)).inv ≫ (U.mapComp p q).hom ▷ u) ▷ S ≫
          (α_ (U.map p ≫ U.map q) u S).hom ≫ (α_ (U.map p) (U.map q) (u ≫ S)).hom := by
            bicategory
      _ = _ := by
        dsimp only [u, s, r]
        rw [reversePair U T b p q]
        bicategory


theorem nerveDescent {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
    (F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E) (hw : HasWeights F)
    (ha : admissible F J) : admissible ((diagram Kᵒᵖ).comp (extension F hw)) J := by
  intro Y
  let e := yonedaRecovery F hw
  apply stackOfPointwise (changeLegs F _ e.hom Y) _ J (ha Y)
  intro a
  exact (densityPre (atObject e ⟨op a.as⟩) Y).isEquivalence_functor
end Transport

/- v56 restricted by the nerve stack test itself. No groupoid assumption. -/
section Generators
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
variable (E : Type w) [Bicategory.{u,u} E]
variable (R S : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)))
variable (Z : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)))

theorem restrictionAdmissible : admissible ((diagram Kᵒᵖ).comp R.val) J :=
  R.property.1

theorem restrictionWeights : HasWeights ((diagram Kᵒᵖ).comp R.val) :=
  restrictedHasWeights R.val R.property.2

theorem emptyCoverConstraint (y : E) (x : K) (h : (⊥ : Sieve x) ∈ J x) :
    Nonempty ((R.val.obj (rep (op x)) ⟶ y) ≌ Discrete Unit) :=
  forcedTerminal _ x J (R.property.1 y) h

def admObject : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  ⟨(diagram Kᵒᵖ).comp R.val, restrictionAdmissible J E R, restrictionWeights J E R⟩

def admHom : (R ⟶ S) ⥤ (admObject J E R ⟶ admObject J E S) where
  obj f := InducedBicategory.mkHom ((probeRestriction (diagram Kᵒᵖ) R.val S.val).obj f.hom)
  map m := ⟨(probeRestriction (diagram Kᵒᵖ) R.val S.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem admLocal : (admHom J E R S).IsEquivalence := by
  let L := forgetHom (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) R S
  let N := forgetHom (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) (admObject J E R) (admObject J E S)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI : (probeRestriction (diagram Kᵒᵖ) R.val S.val).IsEquivalence := by
    rw [← explicitForward R.val S.val R.property.2]
    exact (explicitEquivalence R.val S.val R.property.2).isEquivalence_functor
  letI : (admHom J E R S ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ probeRestriction (diagram Kᵒᵖ) R.val S.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (admHom J E R S) N.functor

def admRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) where
  obj X := admObject J E X
  map {X Y} := (admHom J E X Y).obj
  map₂ {X Y} := (admHom J E X Y).map
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl

def admExtension : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)) :=
  ⟨extension Z.val Z.property.2, nerveDescent J Z.val Z.property.2 Z.property.1,
    extensionPreserves Z.val Z.property.2⟩

def admReextension : Bicategory.Equivalence
    (admExtension J E ((admRestriction J E).obj R)) R := by
  apply liftEquivalence (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P)
  exact reextension R.val R.property.2

def admLift : Bicategory.Equivalence ((admRestriction J E).obj (admExtension J E Z)) Z := by
  let z := yonedaRecovery Z.val Z.property.2
  apply liftEquivalence (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := z.inv) (g := z.hom)
    z.counit.symm z.unit.symm

theorem admEssential :
    ∃ X : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)), Nonempty (Bicategory.Equivalence ((admRestriction J E).obj X) Z) :=
  ⟨admExtension J E Z, ⟨admLift J E Z⟩⟩

theorem admCriterion : LocalAndEssential (admRestriction J E) :=
  ⟨fun X Y => admLocal J E X Y, admEssential J E⟩

def admWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => admissible ((diagram Kᵒᵖ).comp P) J ∧ PresheafCocont P) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  whiteheadOfCriterion (admRestriction J E) (admCriterion J E)

theorem admForward : (admWhitehead J E).forward =
    admRestriction J E := rfl

def admReverse := reversePseudo (admWhitehead J E)
def admCoherent := coherent (admWhitehead J E)
def admUnit := unitEquivalence (admWhitehead J E)
def admCounitEquiv := counitEquivalence (admWhitehead J E)

theorem admUniversal :
    LocalAndEssential (admRestriction J E) ∧
    LocalAndEssential (admReverse J E) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (admRestriction J E) (admReverse J E)),
      i.hom = (admCoherent J E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (admReverse J E) (admRestriction J E))
        (Pseudofunctor.id _),
      j.hom = (admCoherent J E).datum.base.counit) ∧
    ForwardSwallowtailPredicate (admCoherent J E).datum
      (admCoherent J E).forwardInterchanger ∧
    ReverseSwallowtailPredicate (admCoherent J E).datum
      (admCoherent J E).reverseInterchanger := by
  let E := admWhitehead J E
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩


end Generators


section Restricted
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {E : Type w} [Bicategory.{u,u} E] (F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E)
  (h : admissible F J) (hw : HasWeights F)

def stackNerveOf (h : admissible F J) : Pseudofunctor E (StackObjects J) where
  obj A := ⟨(nerve F).obj A, h A⟩
  map p := InducedBicategory.mkHom ((nerve F).map p)
  map₂ m := ⟨(nerve F).map₂ m⟩
  mapId A := {
    hom := ⟨((nerve F).mapId A).hom⟩
    inv := ⟨((nerve F).mapId A).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((nerve F).mapId A).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((nerve F).mapId A).inv_hom_id }
  mapComp p q := {
    hom := ⟨((nerve F).mapComp p q).hom⟩
    inv := ⟨((nerve F).mapComp p q).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((nerve F).mapComp p q).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((nerve F).mapComp p q).inv_hom_id }
  map₂_id p := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_id p
  map₂_comp m n := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_comp m n
  map₂_whisker_left {A B C} p {q r} m := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_whisker_left p m
  map₂_whisker_right m p := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_whisker_right m p
  map₂_associator p q r := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_associator p q r
  map₂_left_unitor p := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_left_unitor p
  map₂_right_unitor p := by apply InducedBicategory.hom₂_ext; exact (nerve F).map₂_right_unitor p


def stackValues (A : StackObjects J) := weighted F hw A.val

def stackInjections (h : admissible F J) (hw : HasWeights F) (A : StackObjects J) :
    A ⟶ (stackNerveOf J F h).obj (stackValues J F hw A) :=
  InducedBicategory.mkHom (injections F hw A.val)

theorem restrictedComparison (A : StackObjects J) (Y : E) :
    (KUOS.Architecture.DependentOriginationEtaV53.comparison (stackNerveOf J F h)
      (stackValues J F hw) (stackInjections J F h hw) A Y).IsEquivalence := by
  let R := forgetHom (fun B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => B.IsStack J)
    A ((stackNerveOf J F h).obj Y)
  letI := R.isEquivalence_functor
  let D := KUOS.Architecture.DependentOriginationEtaV53.comparison (stackNerveOf J F h)
    (stackValues J F hw) (stackInjections J F h hw) A Y
  letI : (D ⋙ R.functor).IsEquivalence := weightedUniversal F hw A.val Y
  exact Functor.isEquivalence_of_comp_right D R.functor

def fromStacks := leftLift (stackNerveOf J F h) (stackValues J F hw)
  (stackInjections J F h hw) (restrictedComparison J F h hw)

def stackAdjointUnit := liftUnit (stackNerveOf J F h) (stackValues J F hw)
  (stackInjections J F h hw) (restrictedComparison J F h hw)

theorem fromStacksCocont : NativeCocont (fromStacks J F h hw) :=
  leftCocont (fromStacks J F h hw) (stackNerveOf J F h)
    (stackAdjointUnit J F h hw) (restrictedComparison J F h hw)

theorem stackValueAt (A : StackObjects J) :
    (fromStacks J F h hw).obj A = (extension F hw).obj A.val := rfl
end Restricted

section WeightedReflection
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) (StackObjects J))
  (hw : HasWeights D)
  (r : Pseudofunctor.StrongTrans (nerve D) (KUOS.Architecture.DependentOriginationEtaV32.inclusion J))
  (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Z : StackObjects J)

def weightedArrow : A ⟶ (weighted D hw A).val :=
  injections D hw A ≫ r.app (weighted D hw A)

def weightedSquare :
    (KUOS.Architecture.DependentOriginationEtaV53.comparison (nerve D) (weighted D hw)
      (injections D hw) A Z) ⋙ Bicategory.postcomp A (r.app Z) ≅
    (KUOS.Architecture.DependentOriginationEtaV32.inclusion J).mapFunctor (weighted D hw A) Z ⋙
      Bicategory.precomp Z.val (weightedArrow J D hw r A) := by
  let c := injections D hw A
  let N := nerve D
  let I := KUOS.Architecture.DependentOriginationEtaV32.inclusion J
  let X := weighted D hw A
  refine NatIso.ofComponents (fun p => (α_ c (N.map p) (r.app Z)) ≪≫
    Bicategory.whiskerLeftIso c (r.naturality p) ≪≫ (α_ c (r.app X) (I.map p)).symm) ?_
  intro p q m
  change (c ◁ N.map₂ m) ▷ r.app Z ≫
      ((α_ c (N.map q) (r.app Z)).hom ≫ c ◁ (r.naturality q).hom ≫
        (α_ c (r.app X) (I.map q)).inv) =
    ((α_ c (N.map p) (r.app Z)).hom ≫ c ◁ (r.naturality p).hom ≫
        (α_ c (r.app X) (I.map p)).inv) ≫ (c ≫ r.app X) ◁ I.map₂ m
  calc
    _ = (α_ c (N.map p) (r.app Z)).hom ≫
        c ◁ (N.map₂ m ▷ r.app Z ≫ (r.naturality q).hom) ≫
        (α_ c (r.app X) (I.map q)).inv := by bicategory
    _ = _ := by rw [r.naturality_naturality m]; bicategory

variable (hr : ∀ Z : StackObjects J, ∀ a, ((r.app Z).app a).toFunctor.IsEquivalence)
include hr in
theorem weightedTest :
    ((KUOS.Architecture.DependentOriginationEtaV32.inclusion J).mapFunctor (weighted D hw A) Z ⋙
      Bicategory.precomp Z.val (weightedArrow J D hw r A)).IsEquivalence := by
  let e := promote (r.app Z) (hr Z)
  let E := CategoryTheory.Equivalence.mk (Bicategory.postcomp A e.inv)
    (Bicategory.postcomp A e.hom)
    ((Bicategory.rightUnitorNatIso A _).symm ≪≫
      (Bicategory.postcomposing A _ _).mapIso e.counit.symm ≪≫
      (Bicategory.associatorNatIsoLeft A e.inv e.hom).symm)
    (Bicategory.associatorNatIsoLeft A e.hom e.inv ≪≫
      (Bicategory.postcomposing A _ _).mapIso e.unit.symm ≪≫
      Bicategory.rightUnitorNatIso A _)

  letI : (Bicategory.postcomp A (r.app Z)).IsEquivalence := E.isEquivalence_inverse
  letI := weightedUniversal D hw A Z
  exact Functor.isEquivalence_of_iso (weightedSquare J D hw r A Z)

set_option maxHeartbeats 2500000

def completed (hr : ∀ Z : StackObjects J, ∀ a, ((r.app Z).app a).toFunctor.IsEquivalence) :=
  leftLift (KUOS.Architecture.DependentOriginationEtaV32.inclusion J) (weighted D hw)
    (weightedArrow J D hw r) (fun A Z => weightedTest J D hw r A Z hr)

include hr in
theorem completedCocont : NativeCocont (completed J D hw r hr) :=
  leftCocont (completed J D hw r hr) (KUOS.Architecture.DependentOriginationEtaV32.inclusion J)
    (liftUnit (KUOS.Architecture.DependentOriginationEtaV32.inclusion J) (weighted D hw) (weightedArrow J D hw r)
      (fun A Z => weightedTest J D hw r A Z hr)) (fun A Z => weightedTest J D hw r A Z hr)

include hr in
theorem bothRepairs :
    (∀ x : K, (⊥ : Sieve x) ∈ J x → Nonempty
      (((completed J D hw r hr).obj A).val.obj ⟨op x⟩ ≌ Discrete Unit)) ∧
      effective J ((completed J D hw r hr).obj A).val ∧ arrows J ((completed J D hw r hr).obj A).val :=
  (simultaneous J _).mp ((completed J D hw r hr).obj A).property
end WeightedReflection


section Histories
open KUOS.Architecture.DependentOriginationEtaV53 (adj comparison)
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (O : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} → StackObjects J)
  (d : ∀ X, X ⟶ (KUOS.Architecture.DependentOriginationEtaV32.inclusion J).obj (O X))
  (k : ∀ X Y, (comparison (KUOS.Architecture.DependentOriginationEtaV32.inclusion J)
    O d X Y).IsEquivalence)
  {X Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
local notation "LJ" => leftLift (KUOS.Architecture.DependentOriginationEtaV32.inclusion J) O d k
local notation "HJ" => adj (KUOS.Architecture.DependentOriginationEtaV32.inclusion J) O d k X (O Y)

theorem directedIff (p q : X ⟶ Y) :
    Nonempty ((LJ).map p ⟶ (LJ).map q) ↔ Nonempty (p ≫ d Y ⟶ q ≫ d Y) := by
  let H := (HJ).inverse
  change Nonempty (H.obj (p ≫ d Y) ⟶ H.obj (q ≫ d Y)) ↔ _
  exact ⟨fun ⟨m⟩ => ⟨H.preimage m⟩,fun ⟨m⟩ => ⟨H.map m⟩⟩

theorem historyIso (p q : X ⟶ Y) :
    Nonempty ((LJ).map p ≅ (LJ).map q) ↔ Nonempty (p ≫ d Y ≅ q ≫ d Y) := by
  let e := HJ
  change Nonempty (e.inverse.obj (p ≫ d Y) ≅ e.inverse.obj (q ≫ d Y)) ↔ _
  exact ⟨fun ⟨m⟩ => ⟨(e.counitIso.app _).symm ≪≫ e.functor.mapIso m ≪≫ e.counitIso.app _⟩,
    fun ⟨m⟩ => ⟨e.inverse.mapIso m⟩⟩

theorem mergeIff {p q : X ⟶ Y} (m n : p ⟶ q) :
    (LJ).map₂ m = (LJ).map₂ n ↔ m ▷ d Y = n ▷ d Y :=
  ⟨fun h => (HJ).inverse.map_injective h,fun h => congrArg (HJ).inverse.map h⟩

theorem becomesInvertible {p q : X ⟶ Y} (m : p ⟶ q) :
    IsIso ((LJ).map₂ m) ↔ IsIso (m ▷ d Y) := by
  let H := (HJ).inverse
  change IsIso (H.map (m ▷ d Y)) ↔ _
  constructor
  · intro h
    exact isIso_of_reflects_iso _ H
  · intro h
    infer_instance
end Histories


section Policies
open KUOS.Architecture.DependentOriginationEtaV107
open KUOS.Architecture.DependentOriginationEtaV108
open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV116 (Refines gate askOnce trial)

variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  (step : ∀ q, X → R q → X → Prop) {g : X → D} {A B : Type l}

def paid (P : A → (X → Prop) → ℕ → Prop) : Plan R A → (X → Prop) → ℕ → Prop
  | .done a, S, n => P a S n
  | .ask q f, S, n => enabled step S q ∧ ∀ r, (∃ y, afterRead step S q r y) →
      paid P (f r) (afterRead step S q r) (n+1)

def Down (P : A → (X → Prop) → ℕ → Prop) := ∀ a S n m, n ≤ m → P a S m → P a S n

theorem paidMono (p : Plan R A) (P H : A → (X → Prop) → ℕ → Prop)
    (h : ∀ a S n, P a S n → H a S n) (S : X → Prop) (n : ℕ) :
    paid step P p S n → paid step H p S n := by
  induction p generalizing S n with
  | done a => exact h a S n
  | ask q f ih =>
    rw [paid,paid]
    exact fun e => ⟨e.1,fun r a => ih r _ _ (e.2 r a)⟩

theorem paidDown (p : Plan R A) (P : A → (X → Prop) → ℕ → Prop) (h : Down P)
    (S : X → Prop) (n m : ℕ) (e : n ≤ m) : paid step P p S m → paid step P p S n := by
  induction p generalizing S n m with
  | done a => exact h a S n m e
  | ask q f ih =>
    rw [paid,paid]
    exact fun k => ⟨k.1,fun r a => ih r _ _ _ (Nat.succ_le_succ e) (k.2 r a)⟩

theorem paidGraft (p : Plan R A) (k : A → Plan R B) (P : B → (X → Prop) → ℕ → Prop)
    (S : X → Prop) (n : ℕ) :
    paid step P (graft k p) S n ↔ paid step (fun a => paid step P (k a)) p S n := by
  induction p generalizing S n with
  | done a => rfl
  | ask q f ih => simp only [graft,paid,ih]

theorem paidShift (p : Plan R A) (P : A → (X → Prop) → ℕ → Prop)
    (S : X → Prop) (n d : ℕ) :
    paid step P p S (n+d) ↔ paid step (fun a T k => P a T (k+d)) p S n := by
  induction p generalizing S n with
  | done a => rfl
  | ask q f ih =>
    rw [paid,paid,show n+d+1=n+1+d by omega]
    simp only [ih]

theorem freeTest (p : Plan R A) (P : A → (X → Prop) → Prop) (S : X → Prop) (n : ℕ) :
    paid step (fun a T _ => P a T) p S n ↔ passes step P p S := by
  induction p generalizing S n with
  | done a => rfl
  | ask q f ih => simp only [paid,passes,ih]

variable {step} {U V W Z : Port.{u,w,v,t,l} step g}

structure Certificate (p q : U ⟶ V) where
  extra : ℕ
  sound : ∀ a P, Down P → ∀ S n,
    paid step P (p.val a) S (n+extra) → paid step P (q.val a) S n

theorem forgetCost {p q : U ⟶ V} (e : Certificate p q) : Refines p q := by
  intro a P S h
  exact (freeTest step _ P S 0).mp (e.sound a (fun b T _ => P b T)
    (fun _ _ _ _ _ k => k) S 0 ((freeTest step _ P S _).mpr h))

def allowance (p : U ⟶ V) (d : ℕ) : Certificate p p where
  extra := d
  sound a P h S n := paidDown step (p.val a) P h S n _ (Nat.le_add_right n d)

def seqCert {p q r : U ⟶ V} (e : Certificate p q) (f : Certificate q r) : Certificate p r where
  extra := e.extra + f.extra
  sound a P h S n k := by
    apply f.sound a P h S n
    apply e.sound a P h S (n+f.extra)
    rwa [show n+f.extra+e.extra=n+(e.extra+f.extra) by omega]

def pasteCert {p q : U ⟶ V} {r s : V ⟶ W}
    (e : Certificate p q) (f : Certificate r s) : Certificate (p ≫ r) (q ≫ s) where
  extra := e.extra + f.extra
  sound a P h S n k := by
    let H := fun b => paid step P (r.val b)
    have dh : Down H := fun b T i j hij => paidDown step _ P h T i j hij
    have z := (paidGraft step (p.val a) r.val P S _).mp k
    have b := e.sound a H dh S (n+f.extra) (by
      rw [show n+f.extra+e.extra=n+(e.extra+f.extra) by omega]
      exact z)
    apply (paidGraft step (q.val a) s.val P S n).mpr
    exact paidMono step (q.val a) (fun c T j => H c T (j+f.extra))
      (fun c => paid step P (s.val c)) (fun c T j => f.sound c P h T j) S n
      ((paidShift step (q.val a) H S n f.extra).mp b)

theorem certExt {p q : U ⟶ V} {e f : Certificate p q} (h : e.extra = f.extra) : e = f := by
  obtain ⟨a,ha⟩ := e
  obtain ⟨b,hb⟩ := f
  change a = b at h
  subst b
  rfl

scoped instance certificateCategory (U V : Port.{u,w,v,t,l} step g) : Category (U ⟶ V) where
  Hom := Certificate
  id p := allowance p 0
  comp := seqCert
  id_comp _ := certExt (Nat.zero_add _)
  comp_id _ := certExt (Nat.add_zero _)
  assoc _ _ _ := certExt (Nat.add_assoc _ _ _)

theorem costExchange {p q r : U ⟶ V} {s t' z : V ⟶ W}
    (e : Certificate p q) (f : Certificate q r) (i : Certificate s t') (j : Certificate t' z) :
    pasteCert (seqCert e f) (seqCert i j) = seqCert (pasteCert e i) (pasteCert f j) := by
  apply certExt
  change (e.extra + f.extra) + (i.extra + j.extra) = (e.extra + i.extra) + (f.extra + j.extra)
  omega

def pasteFunctor (U V W : Port.{u,w,v,t,l} step g) : ((U ⟶ V) × (V ⟶ W)) ⥤ (U ⟶ W) where
  obj x := x.1 ≫ x.2
  map m := pasteCert m.1 m.2
  map_id _ := certExt rfl
  map_comp m n := costExchange m.1 n.1 m.2 n.2

theorem differentBudgets (p : U ⟶ V) : allowance p 0 ≠ allowance p 1 :=
  fun h => Nat.zero_ne_one (congrArg Certificate.extra h)

theorem noPaidReverse : ¬ Nonempty (Certificate (askOnce true) (askOnce false)) :=
  fun ⟨e⟩ => KUOS.Architecture.DependentOriginationEtaV116.strictCell.2 (forgetCost e)

def paidForward : Certificate (askOnce false) (askOnce true) where
  extra := 0
  sound a P _ S n h := by
    change paid trial P (Plan.ask false (fun _ => Plan.done ())) S n at h
    change paid trial P (Plan.ask true (fun _ => Plan.done ())) S n
    rw [paid] at h ⊢
    refine ⟨fun _ _ => ⟨false,false,Or.inl rfl,rfl⟩,?_⟩
    rintro r ⟨y,x,k,d,e⟩
    have u : r = false := d.elim id (fun a => False.elim (Bool.noConfusion a))
    subst u
    have eq : afterRead trial S true false = afterRead trial S false false := by
      funext z
      apply propext
      constructor
      · rintro ⟨v,w,_,j⟩
        exact ⟨v,w,Or.inl rfl,j⟩
      · rintro ⟨v,w,_,j⟩
        exact ⟨v,w,Or.inl rfl,j⟩
    rw [eq]
    exact h.2 false ⟨y,x,k,Or.inl rfl,e⟩

/-- An actual extra observation. It changes the query count even if the state is unchanged. -/
def tick (_q _x _r _y : Unit) : Prop := True

def clockPort : Port.{0,0,0,0,0} (R := fun _ => Unit) tick (fun _ => ()) where
  Out := Unit
  valid _ _ := True
  safe _ _ _ bad := bad.2 ⟨Plan.done (),by rw [accepts]; intros; rfl⟩

def oneRead : clockPort ⟶ clockPort := by
  refine ⟨fun a => Plan.ask () (fun _ => Plan.done a),?_⟩
  intro a S _
  rw [passes]
  exact ⟨fun _ _ => ⟨(),(),trivial⟩,fun _ _ => by rw [passes]; trivial⟩

def oneExtra : Certificate (𝟙 clockPort) oneRead where
  extra := 1
  sound a P _ S n h := by
    change P a S (n+1) at h
    change paid tick P (Plan.ask () (fun _ => Plan.done a)) S n
    rw [paid]
    refine ⟨fun _ _ => ⟨(),(),trivial⟩,?_⟩
    rintro r ⟨y,x,k,_⟩
    have e : afterRead tick S () r = S := by
      funext z
      apply propext
      exact ⟨fun _ => (Subsingleton.elim x z : x = z) ▸ k,fun hz => ⟨z,hz,trivial⟩⟩
    rw [paid,e]
    exact h

theorem sharpExtra (e : Certificate (𝟙 clockPort) oneRead) : oneExtra.extra ≤ e.extra := by
  let P := fun (_ : Unit) (_ : Unit → Prop) (n : ℕ) => n ≤ e.extra
  have h : Down P := fun _ _ _ _ a b => Nat.le_trans a b
  have k := e.sound () P h (fun _ => True) 0 (by
    change 0 + e.extra ≤ e.extra
    exact Nat.zero_add _ |>.le)
  change paid tick P (Plan.ask () (fun _ => Plan.done ())) (fun _ => True) 0 at k
  rw [paid] at k
  exact k.2 () ⟨(),(),trivial,trivial⟩
end Policies
end
#print axioms descentEquiv
#print axioms glueInto
#print axioms glueComparison
#print axioms glueRecovery
#print axioms glueLift
#print axioms overlap
#print axioms triple
#print axioms simultaneous
#print axioms changeLegs
#print axioms nerveDescent
#print axioms restrictionAdmissible
#print axioms restrictionWeights
#print axioms emptyCoverConstraint
#print axioms admObject
#print axioms admHom
#print axioms admLocal
#print axioms admRestriction
#print axioms admExtension
#print axioms admReextension
#print axioms admLift
#print axioms admEssential
#print axioms admCriterion
#print axioms admWhitehead
#print axioms admForward
#print axioms admReverse
#print axioms admCoherent
#print axioms admUnit
#print axioms admCounitEquiv
#print axioms admUniversal
#print axioms stackNerveOf
#print axioms stackValues
#print axioms stackInjections
#print axioms restrictedComparison
#print axioms fromStacks
#print axioms stackAdjointUnit
#print axioms fromStacksCocont
#print axioms stackValueAt
#print axioms weightedArrow
#print axioms weightedSquare
#print axioms weightedTest
#print axioms completed
#print axioms completedCocont
#print axioms bothRepairs
#print axioms directedIff
#print axioms historyIso
#print axioms mergeIff
#print axioms becomesInvertible
#print axioms paid
#print axioms Down
#print axioms paidMono
#print axioms paidDown
#print axioms paidGraft
#print axioms paidShift
#print axioms freeTest
#print axioms Certificate
#print axioms forgetCost
#print axioms allowance
#print axioms seqCert
#print axioms pasteCert
#print axioms certExt
#print axioms certificateCategory
#print axioms costExchange
#print axioms pasteFunctor
#print axioms differentBudgets
#print axioms noPaidReverse
#print axioms paidForward
#print axioms tick
#print axioms clockPort
#print axioms oneRead
#print axioms oneExtra
#print axioms sharpExtra
end KUOS.Architecture.DependentOriginationEtaV117
