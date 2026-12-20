import KUOS.Architecture.DependentOriginationEtaV23
import KUOS.DependentOriginationExactLiftableActualLiftSourceUnitV5_50

/-! An explicit reverse pseudofunctor for Whitehead data and for restriction along eta.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInversePrelaxV5_46
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseNaturalityV5_47
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInversePseudofunctorV5_48
open KUOS.DependentOriginationExactLiftableActualLiftTargetCounitV5_49
open KUOS.DependentOriginationExactLiftableActualLiftSourceUnitV5_50

open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 12000000
noncomputable section

universe a b c d e f

section Inverse
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  (E : WhiteheadBiequivalenceData L M)

def representative (X : M) : L :=
  Classical.choose (E.object_essentially_surjective X)

def cover (X : M) : Bicategory.Equivalence (E.forward.obj (representative E X)) X :=
  Classical.choice (Classical.choose_spec (E.object_essentially_surjective X))

/-- Keep the forward action definitionally equal to the actual hom functor. -/
def localEquiv (X Y : L) :
    CategoryTheory.Equivalence (X ⟶ Y) (E.forward.obj X ⟶ E.forward.obj Y) := by
  letI := (criterionOfWhitehead E).1 X Y
  exact (E.forward.mapFunctor X Y).asEquivalence

def targetLax : LaxFunctor M M where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun X => E.forward.obj (representative E X))
    (fun X Y => Conjugation.homFunctor (cover E X) (cover E Y))
  mapId X := (Conjugation.idIso (cover E X)).inv
  mapComp {X Y Z} p q := (Conjugation.compIso (cover E X) (cover E Y) (cover E Z) p q).inv
  mapComp_naturality_left := by
    intro X Y Z p p' m q
    exact ((ConjugationNaturality.compNatIsoLeft
      (cover E X) (cover E Y) (cover E Z) q).hom.naturality m).symm
  mapComp_naturality_right := by
    intro X Y Z p q q' m
    exact ((ConjugationNaturality.compNatIsoRight
      (cover E X) (cover E Y) (cover E Z) p).hom.naturality m).symm
  map₂_associator := by
    intro X Y Z T p q r
    exact ConjugationCoherence.associator (cover E X) (cover E Y)
      (cover E Z) (cover E T) p q r
  map₂_leftUnitor := by
    intro X Y p
    exact ConjugationCoherence.leftUnitor_inv (cover E X) (cover E Y) p
  map₂_rightUnitor := by
    intro X Y p
    exact ConjugationCoherence.rightUnitor_inv (cover E X) (cover E Y) p

def targetModel : Pseudofunctor M M :=
  Pseudofunctor.mkOfLax (targetLax E)
    { mapIdIso := fun X => Conjugation.idIso (cover E X)
      mapCompIso := fun {X Y Z} p q =>
        Conjugation.compIso (cover E X) (cover E Y) (cover E Z) p q
      mapIdIso_inv := by intro X; rfl
      mapCompIso_inv := by intro X Y Z p q; rfl }

def modelCounit : Pseudofunctor.StrongTrans (targetModel E) (Pseudofunctor.id M) where
  app X := (cover E X).hom
  naturality {X Y} p := ConjugationCounit.naturalityIso (cover E X) (cover E Y) p
  naturality_naturality {X Y _ _} m := ConjugationCounit.naturality (cover E X) (cover E Y) m
  naturality_id X :=
    (ConjugationCounit.naturality_hom_comp_whiskerLeft_id
      (cover E X) (cover E X) (𝟙 X)).trans (ConjugationCounit.id (cover E X))
  naturality_comp {X Y Z} p q :=
    (ConjugationCounit.naturality_hom_comp_whiskerLeft_id
      (cover E X) (cover E Z) (p ≫ q)).trans
        (ConjugationCounit.comp (cover E X) (cover E Y) (cover E Z) p q)

def modelReturn : Pseudofunctor.StrongTrans (Pseudofunctor.id M) (targetModel E) where
  app X := (cover E X).inv
  naturality {X Y} p := ConjugationUnit.naturalityIso (cover E X) (cover E Y) p
  naturality_naturality {X Y _ _} m := ConjugationUnit.naturality (cover E X) (cover E Y) m
  naturality_id X := ConjugationUnit.id (cover E X)
  naturality_comp {X Y Z} p q := ConjugationUnit.comp (cover E X) (cover E Y) (cover E Z) p q

def inverseHom (X Y : M) :
    CategoryTheory.Equivalence (X ⟶ Y) (representative E X ⟶ representative E Y) :=
  ((densityPre (cover E X) Y).trans
    (densityPost (E.forward.obj (representative E X)) (cover E Y))).trans
      (localEquiv E (representative E X) (representative E Y)).symm

def inverseAction : PrelaxFunctor M L :=
  PrelaxFunctor.mkOfHomFunctors (representative E) (fun X Y => (inverseHom E X Y).functor)

theorem inverseLocal (X Y : M) : ((inverseAction E).mapFunctor X Y).IsEquivalence :=
  (inverseHom E X Y).isEquivalence_functor

/-- The local counit compares the actual lifted image with conjugation,
naturally in arbitrary, possibly noninvertible 2-cells. -/
def comparison (X Y : M) :
    (inverseAction E).mapFunctor X Y ⋙
      E.forward.mapFunctor (representative E X) (representative E Y) ≅
        (targetModel E).mapFunctor X Y :=
  CategoryTheory.Functor.isoWhiskerLeft
    (Conjugation.homFunctor (cover E X) (cover E Y))
    (localEquiv E (representative E X) (representative E Y)).counitIso

variable {X Y Z : M}

theorem comparisonNatural {p q : X ⟶ Y} (m : p ⟶ q) :
    E.forward.map₂ ((inverseAction E).map₂ m) ≫ ((comparison E X Y).app q).hom =
      ((comparison E X Y).app p).hom ≫ (targetModel E).map₂ m :=
  (comparison E X Y).hom.naturality m

def unitImage (X : M) :
    E.forward.map ((inverseAction E).map (𝟙 X)) ≅ E.forward.map (𝟙 (representative E X)) :=
  (comparison E X X).app (𝟙 X) ≪≫ (targetModel E).mapId X ≪≫
    (E.forward.mapId (representative E X)).symm

def pairImage (p : X ⟶ Y) (q : Y ⟶ Z) :
    E.forward.map ((inverseAction E).map (p ≫ q)) ≅
      E.forward.map ((inverseAction E).map p ≫ (inverseAction E).map q) :=
  (comparison E X Z).app (p ≫ q) ≪≫ (targetModel E).mapComp p q ≪≫
    Bicategory.whiskerRightIso ((comparison E X Y).app p).symm ((targetModel E).map q) ≪≫
    Bicategory.whiskerLeftIso (E.forward.map ((inverseAction E).map p))
      ((comparison E Y Z).app q).symm ≪≫
    (E.forward.mapComp ((inverseAction E).map p) ((inverseAction E).map q)).symm

def inverseId (X : M) : (inverseAction E).map (𝟙 X) ≅ 𝟙 (representative E X) := by
  let F := E.forward.mapFunctor (representative E X) (representative E X)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.preimageIso (unitImage E X)

def inverseComp (p : X ⟶ Y) (q : Y ⟶ Z) :
    (inverseAction E).map (p ≫ q) ≅ (inverseAction E).map p ≫ (inverseAction E).map q := by
  let F := E.forward.mapFunctor (representative E X) (representative E Z)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.preimageIso (pairImage E p q)

theorem inverseId_image (X : M) :
    E.forward.map₂ (inverseId E X).hom = (unitImage E X).hom := by
  let F := E.forward.mapFunctor (representative E X) (representative E X)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.map_preimage (X := (inverseAction E).map (𝟙 X))
    (Y := 𝟙 (representative E X)) (unitImage E X).hom

theorem inverseComp_image (p : X ⟶ Y) (q : Y ⟶ Z) :
    E.forward.map₂ (inverseComp E p q).hom = (pairImage E p q).hom := by
  let F := E.forward.mapFunctor (representative E X) (representative E Z)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.map_preimage (X := (inverseAction E).map (p ≫ q))
    (Y := (inverseAction E).map p ≫ (inverseAction E).map q) (pairImage E p q).hom

end Inverse

section Transfer
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  {A B C D : L} (H : WhiteheadBiequivalenceData L M)
  {p p' p'' : A ⟶ B} {q q' : B ⟶ C} {r : C ⟶ D}
  {x x' x'' : H.forward.obj A ⟶ H.forward.obj B} {y y' : H.forward.obj B ⟶ H.forward.obj C}
  {z : H.forward.obj C ⟶ H.forward.obj D}

def bridge (i : H.forward.map p ≅ x) (j : H.forward.map q ≅ y) :
    H.forward.map (p ≫ q) ≅ x ≫ y :=
  H.forward.mapComp p q ≪≫ Bicategory.whiskerLeftIso (H.forward.map p) j ≪≫
    Bicategory.whiskerRightIso i y

def square (i : H.forward.map p ≅ x) (j : H.forward.map p' ≅ x') (m : p ⟶ p') (n : x ⟶ x') : Prop :=
  (localEquiv H A B).functor.map m ≫ j.hom = i.hom ≫ n

theorem square_iff (i : H.forward.map p ≅ x) (j : H.forward.map p' ≅ x') (m : p ⟶ p') (n : x ⟶ x') :
    square H i j m n ↔ H.forward.map₂ m ≫ j.hom = i.hom ≫ n := Iff.rfl

variable {H}
theorem vertical {i : H.forward.map p ≅ x} {j : H.forward.map p' ≅ x'} {k : H.forward.map p'' ≅ x''}
    {m : p ⟶ p'} {n : x ⟶ x'} {m' : p' ⟶ p''} {n' : x' ⟶ x''}
    (s : square H i j m n) (t : square H j k m' n') :
    square H i k (m ≫ m') (n ≫ n') := by
  simp only [square_iff] at *
  rw [H.forward.map₂_comp, Category.assoc, t, ← Category.assoc, s, Category.assoc]

theorem leftPaste (i : H.forward.map p ≅ x) {j : H.forward.map q ≅ y} {k : H.forward.map q' ≅ y'}
    {m : q ⟶ q'} {n : y ⟶ y'} (s : square H j k m n) :
    square H (bridge H i j) (bridge H i k) (p ◁ m) (x ◁ n) := by
  simp only [square_iff] at *
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    H.forward.map₂_whisker_left, Category.assoc, Iso.inv_hom_id_assoc]
  rw [← Category.assoc (H.forward.map p ◁ H.forward.map₂ m), ← Bicategory.whiskerLeft_comp, s,
    Bicategory.whiskerLeft_comp, Category.assoc, Bicategory.whisker_exchange i.hom n]

theorem rightPaste {i : H.forward.map p ≅ x} {j : H.forward.map p' ≅ x'}
    {m : p ⟶ p'} {n : x ⟶ x'} (s : square H i j m n) (k : H.forward.map q ≅ y) :
    square H (bridge H i k) (bridge H j k) (m ▷ q) (n ▷ y) := by
  simp only [square_iff] at *
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    H.forward.map₂_whisker_right, Category.assoc, Iso.inv_hom_id_assoc]
  rw [← Category.assoc (H.forward.map₂ m ▷ H.forward.map q),
    ← Bicategory.whisker_exchange (H.forward.map₂ m) k.hom, Category.assoc,
    ← Bicategory.comp_whiskerRight, s, Bicategory.comp_whiskerRight]

theorem assocPaste (i : H.forward.map p ≅ x) (j : H.forward.map q ≅ y) (k : H.forward.map r ≅ z) :
    square H (bridge H (bridge H i j) k) (bridge H i (bridge H j k))
      (α_ p q r).hom (α_ x y z).hom := by
  rw [square_iff]
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    H.forward.map₂_associator, Bicategory.whiskerLeft_comp, Bicategory.comp_whiskerRight,
    Category.assoc, Iso.inv_hom_id_assoc, Bicategory.whiskerLeft_inv_hom_assoc]
  rw [Bicategory.whisker_exchange_assoc (H.forward.mapComp p q).hom k.hom]
  bicategory

theorem leftUnitPaste (i : H.forward.map p ≅ x) :
    square H (bridge H (H.forward.mapId A) i) i (λ_ p).hom (λ_ x).hom := by
  rw [square_iff]
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    H.forward.map₂_left_unitor, Category.assoc]
  rw [Bicategory.whisker_exchange_assoc (H.forward.mapId A).hom i.hom]
  bicategory

theorem rightUnitPaste (i : H.forward.map p ≅ x) :
    square H (bridge H i (H.forward.mapId B)) i (ρ_ p).hom (ρ_ x).hom := by
  rw [square_iff]
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    H.forward.map₂_right_unitor, Category.assoc]
  bicategory

end Transfer

section Lift
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  (E : WhiteheadBiequivalenceData L M)
  {X Y Z : M}

def point {X Y : M} (p : X ⟶ Y) :
    E.forward.map ((inverseAction E).map p) ≅ (targetModel E).map p :=
  (comparison E X Y).app p

theorem cellSquare {p q : X ⟶ Y} (m : p ⟶ q) :
    square E (point E p) (point E q)
      ((inverseAction E).map₂ m) ((targetModel E).map₂ m) :=
  comparisonNatural E m

theorem idSquare (X : M) :
    square E (point E (𝟙 X)) (E.forward.mapId (representative E X))
      (inverseId E X).hom ((targetModel E).mapId X).hom := by
  rw [square_iff]
  rw [inverseId_image]
  simp only [unitImage, point, Iso.trans_hom, Iso.symm_hom, Category.assoc,
    Iso.inv_hom_id, Category.comp_id]

theorem compSquare (p : X ⟶ Y) (q : Y ⟶ Z) :
    square E (point E (p ≫ q)) (bridge E (point E p) (point E q))
      (inverseComp E p q).hom ((targetModel E).mapComp p q).hom := by
  rw [square_iff]
  rw [inverseComp_image]
  simp only [pairImage, point, bridge, Iso.trans_hom, Iso.symm_hom,
    whiskerLeftIso_hom, whiskerRightIso_hom, Category.assoc, Iso.inv_hom_id_assoc,
    Bicategory.whiskerLeft_inv_hom_assoc, Bicategory.inv_hom_whiskerRight]
  exact congrArg (fun k => ((comparison E X Z).app (p ≫ q)).hom ≫ k)
    (Category.comp_id ((targetModel E).mapComp p q).hom)

theorem reflectSquare {A B : L} {p q : A ⟶ B}
    {x y : E.forward.obj A ⟶ E.forward.obj B}
    {i : E.forward.map p ≅ x} {j : E.forward.map q ≅ y}
    {m m' : p ⟶ q} {n n' : x ⟶ y}
    (s : square E i j m n) (t : square E i j m' n') (h : n = n') :
    m = m' := by
  letI := (criterionOfWhitehead E).1 A B
  apply (E.forward.mapFunctor A B).map_injective
  change E.forward.map₂ m = E.forward.map₂ m'
  apply (cancel_mono j.hom).mp
  rw [square_iff] at s t
  exact s.trans ((congrArg (fun k => i.hom ≫ k) h).trans t.symm)

def reverseOplax : OplaxFunctor M L where
  toPrelaxFunctor := inverseAction E
  mapId X := (inverseId E X).hom
  mapComp p q := (inverseComp E p q).hom
  mapComp_naturality_left := by
    intro X Y Z p p' m q
    exact reflectSquare E
      (vertical (cellSquare E (m ▷ q)) (compSquare E p' q))
      (vertical (compSquare E p q) (rightPaste (cellSquare E m) (point E q)))
      ((targetModel E).toOplax.mapComp_naturality_left m q)
  mapComp_naturality_right := by
    intro X Y Z p q q' m
    exact reflectSquare E
      (vertical (cellSquare E (p ◁ m)) (compSquare E p q'))
      (vertical (compSquare E p q) (leftPaste (point E p) (cellSquare E m)))
      ((targetModel E).toOplax.mapComp_naturality_right p m)
  map₂_associator := by
    intro X Y Z T p q r
    exact reflectSquare E
      (vertical (cellSquare E (α_ p q r).hom)
        (vertical (compSquare E p (q ≫ r)) (leftPaste (point E p) (compSquare E q r))))
      (vertical (compSquare E (p ≫ q) r)
        (vertical (rightPaste (compSquare E p q) (point E r))
          (assocPaste (H := E) (point E p) (point E q) (point E r))))
      ((targetModel E).toOplax.map₂_associator p q r)
  map₂_leftUnitor := by
    intro X Y p
    exact reflectSquare E (cellSquare E (λ_ p).hom)
      (vertical (compSquare E (𝟙 X) p)
        (vertical (rightPaste (idSquare E X) (point E p)) (leftUnitPaste (H := E) (point E p))))
      ((targetModel E).toOplax.map₂_leftUnitor p)
  map₂_rightUnitor := by
    intro X Y p
    exact reflectSquare E (cellSquare E (ρ_ p).hom)
      (vertical (compSquare E p (𝟙 Y))
        (vertical (leftPaste (point E p) (idSquare E Y)) (rightUnitPaste (H := E) (point E p))))
      ((targetModel E).toOplax.map₂_rightUnitor p)

def reversePseudo : Pseudofunctor M L :=
  Pseudofunctor.mkOfOplax (reverseOplax E)
    { mapIdIso := inverseId E
      mapCompIso := inverseComp E
      mapIdIso_hom := by intro X; rfl
      mapCompIso_hom := by intro X Y Z p q; rfl }

theorem reverseLocal (X Y : M) : ((reversePseudo E).mapFunctor X Y).IsEquivalence :=
  inverseLocal E X Y

end Lift

section Reflection
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  (E : WhiteheadBiequivalenceData L M)

def sourceCover (X : L) :
    Bicategory.Equivalence X ((reversePseudo E).obj (E.forward.obj X)) := by
  let Y := representative E (E.forward.obj X)
  let t := cover E (E.forward.obj X)
  let i := localEquiv E X Y
  let j := localEquiv E Y X
  let p : X ⟶ Y := i.inverse.obj t.inv
  let q : Y ⟶ X := j.inverse.obj t.hom
  let u : E.forward.map p ≅ t.inv := i.counitIso.app t.inv
  let v : E.forward.map q ≅ t.hom := j.counitIso.app t.hom
  letI : (E.forward.mapFunctor X X).IsEquivalence := (criterionOfWhitehead E).1 X X
  letI : (E.forward.mapFunctor Y Y).IsEquivalence := (criterionOfWhitehead E).1 Y Y
  let unit : 𝟙 X ≅ p ≫ q :=
    (E.forward.mapFunctor X X).preimageIso
      (E.forward.mapId X ≪≫ t.counit.symm ≪≫ (bridge E u v).symm)
  let counit : q ≫ p ≅ 𝟙 Y :=
    (E.forward.mapFunctor Y Y).preimageIso
      (bridge E v u ≪≫ t.unit.symm ≪≫ (E.forward.mapId Y).symm)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := p) (g := q) unit counit

theorem reverseCriterion : LocalAndEssential (reversePseudo E) :=
  ⟨reverseLocal E, fun X => ⟨E.forward.obj X, ⟨reverseAdjunction (sourceCover E X)⟩⟩⟩

def reverseWhitehead : WhiteheadBiequivalenceData M L :=
  whiteheadOfCriterion (reversePseudo E) (reverseCriterion E)

end Reflection

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))

def etaInverseAction :=
  inverseAction (etaWhiteheadBiequivalence W A hi hn)

theorem etaInverseLocal (X Y :
    InducedBicategory _ (fun x : Subtype
      (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
        HasHigherLocalizationFactorization (W := W) R) => x.val)) :
    ((etaInverseAction W A hi hn).mapFunctor X Y).IsEquivalence :=
  inverseLocal (etaWhiteheadBiequivalence W A hi hn) X Y

def etaModelCounit := modelCounit (etaWhiteheadBiequivalence W A hi hn)
def etaModelReturn := modelReturn (etaWhiteheadBiequivalence W A hi hn)

open Kuu.F112.Physical

def physicalInverseAction := inverseAction physicalWhiteheadBiequivalence

theorem physicalInverseLocal (X Y :
    InducedBicategory _ (fun x : Subtype
      (fun R : RawHigherContextualSystem.{0,0,0,0} (Context := Site) =>
        HasHigherLocalizationFactorization (W := physicalMarks) R) => x.val)) :
    (physicalInverseAction.mapFunctor X Y).IsEquivalence :=
  inverseLocal physicalWhiteheadBiequivalence X Y

def etaReverse := reversePseudo (etaWhiteheadBiequivalence W A hi hn)

theorem etaReverseCriterion : LocalAndEssential (etaReverse W A hi hn) :=
  reverseCriterion (etaWhiteheadBiequivalence W A hi hn)

def physicalReverse := reversePseudo physicalWhiteheadBiequivalence

theorem physicalReverseCriterion : LocalAndEssential physicalReverse :=
  reverseCriterion physicalWhiteheadBiequivalence

end
#print axioms representative
#print axioms cover
#print axioms localEquiv
#print axioms targetLax
#print axioms targetModel
#print axioms modelCounit
#print axioms modelReturn
#print axioms inverseHom
#print axioms inverseAction
#print axioms inverseLocal
#print axioms comparison
#print axioms comparisonNatural
#print axioms unitImage
#print axioms pairImage
#print axioms inverseId
#print axioms inverseComp
#print axioms inverseId_image
#print axioms inverseComp_image
#print axioms bridge
#print axioms square
#print axioms square_iff
#print axioms vertical
#print axioms leftPaste
#print axioms rightPaste
#print axioms assocPaste
#print axioms leftUnitPaste
#print axioms rightUnitPaste
#print axioms point
#print axioms cellSquare
#print axioms idSquare
#print axioms compSquare
#print axioms reflectSquare
#print axioms reverseOplax
#print axioms reversePseudo
#print axioms reverseLocal
#print axioms sourceCover
#print axioms reverseCriterion
#print axioms reverseWhitehead
#print axioms etaInverseAction
#print axioms etaInverseLocal
#print axioms etaModelCounit
#print axioms etaModelReturn
#print axioms physicalInverseAction
#print axioms physicalInverseLocal
#print axioms etaReverse
#print axioms etaReverseCriterion
#print axioms physicalReverse
#print axioms physicalReverseCriterion
end KUOS.Architecture.DependentOriginationEtaV24
