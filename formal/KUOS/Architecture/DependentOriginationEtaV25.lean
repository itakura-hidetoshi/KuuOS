import KUOS.Architecture.DependentOriginationEtaV24
import KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62

/-! The native unit and counit of a chosen Whitehead inverse.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationClassificationUnitCounitCertificateV5_29
open KUOS.DependentOriginationClassificationCoherentBiequivalenceV5_31
open KUOS.DependentOriginationExactLiftableActualLiftTriangleComponentsV5_51
open KUOS.DependentOriginationExactLiftableActualLiftForwardTriangleModificationV5_52
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleUnitV5_53
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleV5_55
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleModificationV5_56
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

section Native
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  (E : WhiteheadBiequivalenceData L M)
  {X Y Z : M}

/-- Keep the native composite, with both of its original comparison cells. -/
def actualTarget : Pseudofunctor M M := Pseudofunctor.comp (reversePseudo E) E.forward

def edge (p : X ⟶ Y) : (actualTarget E).map p ≅ (targetModel E).map p :=
  point E p

theorem edgeCell {p q : X ⟶ Y} (m : p ⟶ q) :
    (actualTarget E).map₂ m ≫ (edge E q).hom =
      (edge E p).hom ≫ (targetModel E).map₂ m :=
  (square_iff E _ _ _ _).mp (cellSquare E m)

theorem edgeId (X : M) :
    ((actualTarget E).mapId X).hom = (edge E (𝟙 X)).hom ≫ ((targetModel E).mapId X).hom :=
  (square_iff E _ _ _ _).mp (idSquare E X)

theorem edgeComp (p : X ⟶ Y) (q : Y ⟶ Z) :
    ((actualTarget E).mapComp p q).hom ≫ (actualTarget E).map p ◁ (edge E q).hom ≫
        (edge E p).hom ▷ (targetModel E).map q =
      (edge E (p ≫ q)).hom ≫ ((targetModel E).mapComp p q).hom := by
  have h := (square_iff E _ _ _ _).mp (compSquare E p q)
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom] at h
  rw [← Category.assoc] at h
  exact h

def counitCell (p : X ⟶ Y) :
    (actualTarget E).map p ≫ (modelCounit E).app Y ≅ (modelCounit E).app X ≫ p :=
  whiskerRightIso (edge E p) ((modelCounit E).app Y) ≪≫ (modelCounit E).naturality p

theorem counitNatural {p q : X ⟶ Y} (m : p ⟶ q) :
    (actualTarget E).map₂ m ▷ (modelCounit E).app Y ≫ (counitCell E q).hom =
      (counitCell E p).hom ≫ (modelCounit E).app X ◁ m := by
  simp only [counitCell, Iso.trans_hom, whiskerRightIso_hom, Category.assoc]
  rw [← Category.assoc, ← comp_whiskerRight, edgeCell, comp_whiskerRight,
    Category.assoc, (modelCounit E).naturality_naturality]
  rfl

theorem counitId (X : M) :
    (counitCell E (𝟙 X)).hom ≫ (modelCounit E).app X ◁ ((Pseudofunctor.id M).mapId X).hom =
      ((actualTarget E).mapId X).hom ▷ (modelCounit E).app X ≫
        (λ_ ((modelCounit E).app X)).hom ≫ (ρ_ ((modelCounit E).app X)).inv := by
  rw [counitCell, Iso.trans_hom, whiskerRightIso_hom, Category.assoc,
    (modelCounit E).naturality_id, edgeId, comp_whiskerRight, Category.assoc]

/-- Move the comparison on p past the counit square on q by interchange. -/
theorem counitComp (p : X ⟶ Y) (q : Y ⟶ Z) :
    (counitCell E (p ≫ q)).hom ≫ (modelCounit E).app X ◁ 𝟙 (p ≫ q) =
      ((actualTarget E).mapComp p q).hom ▷ (modelCounit E).app Z ≫
        (α_ ((actualTarget E).map p) ((actualTarget E).map q) ((modelCounit E).app Z)).hom ≫
        (actualTarget E).map p ◁ (counitCell E q).hom ≫
        (α_ ((actualTarget E).map p) ((modelCounit E).app Y) q).inv ≫
        (counitCell E p).hom ▷ q ≫ (α_ ((modelCounit E).app X) p q).hom := by
  have hm : ((modelCounit E).naturality (p ≫ q)).hom ≫
      (modelCounit E).app X ◁ 𝟙 (p ≫ q) =
      ((targetModel E).mapComp p q).hom ▷ (modelCounit E).app Z ≫
        (α_ ((targetModel E).map p) ((targetModel E).map q) ((modelCounit E).app Z)).hom ≫
        (targetModel E).map p ◁ ((modelCounit E).naturality q).hom ≫
        (α_ ((targetModel E).map p) ((modelCounit E).app Y) q).inv ≫
        ((modelCounit E).naturality p).hom ▷ q ≫ (α_ ((modelCounit E).app X) p q).hom :=
    (modelCounit E).naturality_comp p q
  rw [counitCell, Iso.trans_hom, whiskerRightIso_hom, Category.assoc, hm, ← Category.assoc, ← comp_whiskerRight,
    ← edgeComp, comp_whiskerRight, Category.assoc]
  apply congrArg (fun k => ((actualTarget E).mapComp p q).hom ▷ (modelCounit E).app Z ≫ k)
  calc
    _ = (α_ ((actualTarget E).map p) ((actualTarget E).map q) ((modelCounit E).app Z)).hom ≫
        (actualTarget E).map p ◁ ((edge E q).hom ▷ (modelCounit E).app Z) ≫
        (edge E p).hom ▷ ((targetModel E).map q ≫ (modelCounit E).app Z) ≫
        (targetModel E).map p ◁ ((modelCounit E).naturality q).hom ≫
        (α_ ((targetModel E).map p) ((modelCounit E).app Y) q).inv ≫
        ((modelCounit E).naturality p).hom ▷ q ≫ (α_ ((modelCounit E).app X) p q).hom := by
          bicategory
    _ = _ := by
      rw [← whisker_exchange_assoc (edge E p).hom ((modelCounit E).naturality q).hom]
      simp only [counitCell, Iso.trans_hom, whiskerRightIso_hom]
      bicategory

def actualCounit : Pseudofunctor.StrongTrans
    (Pseudofunctor.comp (reversePseudo E) E.forward) (Pseudofunctor.id M) where
  app X := (modelCounit E).app X
  naturality p := counitCell E p
  naturality_naturality m := counitNatural E m
  naturality_id X := counitId E X
  naturality_comp p q := counitComp E p q

/-- Invert the two vertical isomorphisms without assuming arbitrary 2-cells invertible. -/
theorem invertSquare {A B : L} {p q : A ⟶ B}
    {x y : E.forward.obj A ⟶ E.forward.obj B}
    {i : E.forward.map p ≅ x} {j : E.forward.map q ≅ y}
    (m : p ≅ q) (n : x ≅ y) (s : square E i j m.hom n.hom) :
    square E j i m.inv n.inv := by
  rw [square_iff] at s ⊢
  apply (cancel_epi (E.forward.map₂Iso m).hom).mp
  change E.forward.map₂ m.hom ≫ E.forward.map₂ m.inv ≫ i.hom =
    E.forward.map₂ m.hom ≫ j.hom ≫ n.inv
  rw [← Category.assoc, ← E.forward.map₂_comp, m.hom_inv_id, E.forward.map₂_id,
    Category.id_comp, ← Category.assoc, s, Category.assoc, n.hom_inv_id, Category.comp_id]

def actualSource : Pseudofunctor L L := Pseudofunctor.comp E.forward (reversePseudo E)

variable {A B C : L}

def liftedComponent (A : L) : A ⟶ (actualSource E).obj A := (sourceCover E A).hom

def componentImage (A : L) :
    E.forward.map (liftedComponent E A) ≅ (modelReturn E).app (E.forward.obj A) :=
  (localEquiv E A ((actualSource E).obj A)).counitIso.app
    (cover E (E.forward.obj A)).inv

def unitModel : Pseudofunctor.StrongTrans E.forward
    (Pseudofunctor.comp E.forward (targetModel E)) :=
  UnitPrecomposition.strongTrans E.forward (modelReturn E)

def unitCell (p : A ⟶ B) :
    p ≫ liftedComponent E B ≅ liftedComponent E A ≫ (actualSource E).map p := by
  let F := E.forward.mapFunctor A ((actualSource E).obj B)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.preimageIso
    (bridge E (Iso.refl (E.forward.map p)) (componentImage E B) ≪≫
      (unitModel E).naturality p ≪≫
        (bridge E (componentImage E A) (point E (E.forward.map p))).symm)

theorem unitSquare (p : A ⟶ B) :
    square E (bridge E (Iso.refl (E.forward.map p)) (componentImage E B))
      (bridge E (componentImage E A) (point E (E.forward.map p)))
      (unitCell E p).hom ((unitModel E).naturality p).hom := by
  let F := E.forward.mapFunctor A ((actualSource E).obj B)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  let i := bridge E (Iso.refl (E.forward.map p)) (componentImage E B)
  let j := bridge E (componentImage E A) (point E (E.forward.map p))
  have h := F.map_preimage (X := p ≫ liftedComponent E B)
    (Y := liftedComponent E A ≫ (actualSource E).map p)
    (i ≪≫ (unitModel E).naturality p ≪≫ j.symm).hom
  rw [square_iff]
  change F.map (F.preimage (i ≪≫ (unitModel E).naturality p ≪≫ j.symm).hom) ≫ j.hom =
    i.hom ≫ ((unitModel E).naturality p).hom
  rw [h]
  simp only [Iso.trans_hom, Iso.symm_hom, Category.assoc, Iso.inv_hom_id, Category.comp_id]

theorem baseCell {p q : A ⟶ B} (m : p ⟶ q) :
    square E (Iso.refl (E.forward.map p)) (Iso.refl (E.forward.map q)) m
      (E.forward.map₂ m) := by
  rw [square_iff, Iso.refl_hom, Iso.refl_hom, Category.comp_id, Category.id_comp]

theorem baseId (A : L) :
    square E (Iso.refl (E.forward.map (𝟙 A))) (E.forward.mapId A) (𝟙 (𝟙 A))
      (E.forward.mapId A).hom := by
  rw [square_iff, E.forward.map₂_id, Iso.refl_hom]

theorem baseComp (p : A ⟶ B) (q : B ⟶ C) :
    square E (Iso.refl (E.forward.map (p ≫ q)))
      (bridge E (Iso.refl (E.forward.map p)) (Iso.refl (E.forward.map q)))
      (𝟙 (p ≫ q)) (E.forward.mapComp p q).hom := by
  rw [square_iff]
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.refl_hom, whiskerLeft_id, id_whiskerRight, Category.comp_id,
    E.forward.map₂_id, Category.id_comp]

/-- The component lifts satisfy all three strong naturality laws by reflecting
the precomposition of the original model return. -/
def actualUnit : Pseudofunctor.StrongTrans
    (Pseudofunctor.id L) (Pseudofunctor.comp E.forward (reversePseudo E)) where
  app A := liftedComponent E A
  naturality p := unitCell E p
  naturality_naturality := by
    intro A B p q m
    exact reflectSquare E
      (vertical (rightPaste (baseCell E m) (componentImage E B)) (unitSquare E q))
      (vertical (unitSquare E p)
        (leftPaste (componentImage E A) (cellSquare E (E.forward.map₂ m))))
      ((unitModel E).naturality_naturality m)
  naturality_id A := by
    exact reflectSquare E
      (vertical (unitSquare E (𝟙 A))
        (leftPaste (componentImage E A)
          (vertical (cellSquare E (E.forward.mapId A).hom) (idSquare E (E.forward.obj A)))))
      (vertical (rightPaste (baseId E A) (componentImage E A))
        (vertical (leftUnitPaste (H := E) (componentImage E A))
          (invertSquare E (ρ_ (liftedComponent E A)) (ρ_ ((unitModel E).app A))
            (rightUnitPaste (H := E) (componentImage E A)))))
      ((unitModel E).naturality_id A)
  naturality_comp := by
    intro A B C p q
    let i := Iso.refl (E.forward.map p)
    let j := Iso.refl (E.forward.map q)
    let k := point E (E.forward.map q)
    have mid := invertSquare E
      (α_ p (liftedComponent E B) ((actualSource E).map q))
      (α_ (E.forward.map p) ((unitModel E).app B) ((targetModel E).map (E.forward.map q)))
      (assocPaste (H := E) i (componentImage E B) k)
    exact reflectSquare E
      (vertical (unitSquare E (p ≫ q))
        (leftPaste (componentImage E A)
          (vertical (cellSquare E (E.forward.mapComp p q).hom)
            (compSquare E (E.forward.map p) (E.forward.map q)))))
      (vertical (rightPaste (baseComp E p q) (componentImage E C))
        (vertical (assocPaste (H := E) i j (componentImage E C))
          (vertical (leftPaste i (unitSquare E q))
            (vertical mid
              (vertical (rightPaste (unitSquare E p) k)
                (assocPaste (H := E) (componentImage E A) (point E (E.forward.map p)) k))))))
      ((unitModel E).naturality_comp p q)

def unitCounit : WhiteheadUnitCounitCertificate L M where
  whitehead := E
  quasiInverse := reversePseudo E
  unit := actualUnit E
  counit := actualCounit E

/-- Use the original image square, with R's own two comparison cells.
The native triple is reassociated using the v5.54 theorems. -/
def reverseCounit : Pseudofunctor.StrongTrans
    (Pseudofunctor.comp (reversePseudo E) (actualSource E)) (reversePseudo E) where
  app X := (reversePseudo E).map ((actualCounit E).app X)
  naturality p := CounitPostcomposition.naturalityIso (reversePseudo E) (actualCounit E) p
  naturality_naturality m :=
    (CounitPostcomposition.strongTrans (reversePseudo E) (actualCounit E)).naturality_naturality m
  naturality_id X := by
    unfold actualSource
    rw [← TripleComparison.mapId_hom (reversePseudo E) E.forward (reversePseudo E) X]
    exact (CounitPostcomposition.strongTrans (reversePseudo E) (actualCounit E)).naturality_id X
  naturality_comp p q := by
    unfold actualSource
    rw [← TripleComparison.mapComp_hom (reversePseudo E) E.forward (reversePseudo E) p q]
    exact (CounitPostcomposition.strongTrans (reversePseudo E) (actualCounit E)).naturality_comp p q

def reverseTriangle : Pseudofunctor.StrongTrans (reversePseudo E) (reversePseudo E) :=
  Pseudofunctor.StrongTrans.vcomp
    (UnitPrecomposition.strongTrans (reversePseudo E) (actualUnit E)) (reverseCounit E)

/-- Postcomposition by F removes the trivial comparisons of the identity
source only. Both non-strict comparison cells of F remain. -/
def forwardUnit : Pseudofunctor.StrongTrans E.forward
    (Pseudofunctor.comp (actualSource E) E.forward) where
  app A := E.forward.map (liftedComponent E A)
  naturality p := StrongTransPostcomposition.naturalityIso E.forward (actualUnit E) p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality E.forward (actualUnit E) m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id E.forward (actualUnit E) A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id L) E.forward).mapId A).hom =
        (E.forward.mapId A).hom := by
      change E.forward.map₂ (𝟙 (𝟙 A)) ≫ (E.forward.mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp E.forward (actualUnit E) p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id L) E.forward).mapComp p q).hom =
        (E.forward.mapComp p q).hom := by
      change E.forward.map₂ (𝟙 (p ≫ q)) ≫ (E.forward.mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

def forwardCounit : Pseudofunctor.StrongTrans
    (Pseudofunctor.comp (actualSource E) E.forward) E.forward where
  app A := (actualCounit E).app (E.forward.obj A)
  naturality p := (actualCounit E).naturality (E.forward.map p)
  naturality_naturality m := (actualCounit E).naturality_naturality (E.forward.map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id E.forward (actualCounit E) A
    have t : ((Pseudofunctor.comp E.forward (Pseudofunctor.id M)).mapId A).hom =
        (E.forward.mapId A).hom := by
      change (E.forward.mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapId_hom E.forward (reversePseudo E) E.forward A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp E.forward (actualCounit E) p q
    have t : ((Pseudofunctor.comp E.forward (Pseudofunctor.id M)).mapComp p q).hom =
        (E.forward.mapComp p q).hom := by
      change (E.forward.mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapComp_hom E.forward (reversePseudo E) E.forward p q] at h
    exact h

def forwardTriangle : Pseudofunctor.StrongTrans E.forward E.forward :=
  Pseudofunctor.StrongTrans.vcomp (forwardUnit E) (forwardCounit E)

theorem forwardUnitImage (p : A ⟶ B) :
    ((forwardUnit E).naturality p).hom ≫ E.forward.map (liftedComponent E A) ◁
        (point E (E.forward.map p)).hom ≫
          (componentImage E A).hom ▷ (targetModel E).map (E.forward.map p) =
      E.forward.map p ◁ (componentImage E B).hom ≫ ((unitModel E).naturality p).hom := by
  have h := (square_iff E _ _ _ _).mp (unitSquare E p)
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    Iso.refl_hom, id_whiskerRight, Category.comp_id, Category.assoc] at h
  change ((E.forward.mapComp p (liftedComponent E B)).inv ≫
      E.forward.map₂ (unitCell E p).hom ≫
      (E.forward.mapComp (liftedComponent E A) ((inverseAction E).map (E.forward.map p))).hom) ≫ _ = _
  simp only [Category.assoc]
  rw [h, Iso.inv_hom_id_assoc]

theorem forwardPaste (p : A ⟶ B) :
    ((forwardTriangle E).naturality p).hom ≫
        ((componentImage E A).hom ▷ (cover E (E.forward.obj A)).hom) ▷ E.forward.map p =
      E.forward.map p ◁ ((componentImage E B).hom ▷ (cover E (E.forward.obj B)).hom) ≫
        (ForwardTriangle.naturalityIso (cover E (E.forward.obj A))
          (cover E (E.forward.obj B)) (E.forward.map p)).hom := by
  let g := E.forward.map p
  let u := E.forward.map (liftedComponent E A)
  let v := E.forward.map (liftedComponent E B)
  let x := cover E (E.forward.obj A)
  let y := cover E (E.forward.obj B)
  let t := (targetModel E).map g
  let s := (actualTarget E).map g
  let i : u ⟶ x.inv := (componentImage E A).hom
  let j := (componentImage E B).hom
  let k := (point E g).hom
  let m := ((forwardUnit E).naturality p).hom
  let n : t ≫ y.hom ⟶ x.hom ≫ g := ((modelCounit E).naturality g).hom
  let r := ((unitModel E).naturality p).hom
  have h : m ≫ u ◁ k ≫ i ▷ t = g ◁ j ≫ r := forwardUnitImage E p
  change ((α_ g v y.hom).inv ≫ m ▷ y.hom ≫ (α_ u s y.hom).hom ≫
    u ◁ (k ▷ y.hom ≫ n) ≫ (α_ u x.hom g).inv) ≫ (i ▷ x.hom) ▷ g =
      g ◁ (j ▷ y.hom) ≫ (α_ g y.inv y.hom).inv ≫ r ▷ y.hom ≫
        (α_ x.inv t y.hom).hom ≫ x.inv ◁ n ≫ (α_ x.inv x.hom g).inv
  calc
    _ = (α_ g v y.hom).inv ≫ (m ≫ u ◁ k) ▷ y.hom ≫ (α_ u t y.hom).hom ≫
        u ◁ n ≫ i ▷ (x.hom ≫ g) ≫ (α_ x.inv x.hom g).inv := by bicategory
    _ = (α_ g v y.hom).inv ≫ (m ≫ u ◁ k ≫ i ▷ t) ▷ y.hom ≫
        (α_ x.inv t y.hom).hom ≫ x.inv ◁ n ≫ (α_ x.inv x.hom g).inv := by
      rw [whisker_exchange_assoc i n]
      bicategory
    _ = _ := by
      rw [h]
      bicategory

def forwardContraction (A : L) : (forwardTriangle E).app A ≅ 𝟙 (E.forward.obj A) :=
  whiskerRightIso (componentImage E A) (cover E (E.forward.obj A)).hom ≪≫
    (cover E (E.forward.obj A)).counit

theorem forwardLaw (p : A ⟶ B) :
    E.forward.map p ◁ (forwardContraction E B).hom ≫ (ρ_ (E.forward.map p)).hom ≫
        (λ_ (E.forward.map p)).inv =
      ((forwardTriangle E).naturality p).hom ≫ (forwardContraction E A).hom ▷ E.forward.map p := by
  simp only [forwardContraction, Iso.trans_hom, whiskerRightIso_hom,
    whiskerLeft_comp, comp_whiskerRight, Category.assoc]
  rw [ForwardTriangle.naturality (cover E (E.forward.obj A))
    (cover E (E.forward.obj B)) (E.forward.map p), ← Category.assoc,
    ← forwardPaste, Category.assoc]

def forwardModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans E.forward E.forward)
      (Pseudofunctor.StrongTrans.homCategory (F := E.forward) (G := E.forward))
      (forwardTriangle E) (Pseudofunctor.StrongTrans.id E.forward) :=
  Pseudofunctor.StrongTrans.isoMk
    (η := forwardTriangle E) (θ := Pseudofunctor.StrongTrans.id E.forward)
    (forwardContraction E) (fun {_ _} p => forwardLaw E p)

/-- The middle edge in the reverse triangle compares F(R(F(Rp))) with T(Tp).
The two choices of covering equivalence at X and at F(RX) stay distinct. -/
def middle (p : X ⟶ Y) :
    E.forward.map ((reversePseudo E).map ((actualTarget E).map p)) ≅
      (targetModel E).map ((targetModel E).map p) :=
  point E ((actualTarget E).map p) ≪≫ (targetModel E).map₂Iso (point E p)

def atReverse (X : M) := componentImage E ((reversePseudo E).obj X)
def atCounit (X : M) := point E ((cover E X).hom)

theorem reverseUnitSquare (p : X ⟶ Y) :
    square E (bridge E (point E p) (atReverse E Y))
      (bridge E (atReverse E X) (middle E p))
      (unitCell E ((reversePseudo E).map p)).hom
      ((modelReturn E).naturality ((targetModel E).map p)).hom := by
  have h := (square_iff E _ _ _ _).mp (unitSquare E ((reversePseudo E).map p))
  have t := (modelReturn E).naturality_naturality (point E p).hom
  have i : (bridge E (atReverse E X) (middle E p)).hom =
      (bridge E (atReverse E X) (point E ((actualTarget E).map p))).hom ≫
        (modelReturn E).app ((targetModel E).obj X) ◁
          (targetModel E).map₂ (point E p).hom := by
    change _ = _ ≫ (modelReturn E).app ((targetModel E).obj X) ◁
      ((targetModel E).map₂Iso (point E p)).hom
    simp only [bridge, middle, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
      whiskerLeft_comp, Category.assoc]
    exact congrArg (fun z =>
      (E.forward.mapComp (liftedComponent E ((reversePseudo E).obj X))
        ((inverseAction E).map ((actualTarget E).map p))).hom ≫
      E.forward.map (liftedComponent E ((reversePseudo E).obj X)) ◁
        (point E ((actualTarget E).map p)).hom ≫ z)
      (whisker_exchange (atReverse E X).hom ((targetModel E).map₂Iso (point E p)).hom)
  rw [square_iff, i, ← Category.assoc]
  apply Eq.trans (congrArg (fun k => k ≫ (modelReturn E).app ((targetModel E).obj X) ◁
      (targetModel E).map₂ (point E p).hom) h)
  change ((bridge E (Iso.refl (E.forward.map ((reversePseudo E).map p))) (atReverse E Y)).hom ≫
    ((modelReturn E).naturality ((actualTarget E).map p)).hom) ≫ _ = _
  rw [Category.assoc]
  have h' : ((modelReturn E).naturality ((actualTarget E).map p)).hom ≫
      (modelReturn E).app ((targetModel E).obj X) ◁ (targetModel E).map₂ (point E p).hom =
      (point E p).hom ▷ (modelReturn E).app ((targetModel E).obj Y) ≫
        ((modelReturn E).naturality ((targetModel E).map p)).hom := t.symm
  rw [h']
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.refl_hom,
    id_whiskerRight, Category.comp_id, Category.assoc]
  rfl

theorem reverseMiddleSquare (p : X ⟶ Y) :
    square E (bridge E (middle E p) (atCounit E Y))
      (point E ((targetModel E).map p ≫ (cover E Y).hom))
      ((((reversePseudo E).mapComp ((actualTarget E).map p) (cover E Y).hom).inv) ≫
        (reversePseudo E).map₂ ((point E p).hom ▷ (cover E Y).hom))
      ((targetModel E).mapComp ((targetModel E).map p) (cover E Y).hom).inv := by
  let g := E.forward.map ((inverseAction E).map p)
  let u := (cover E Y).hom
  have h := vertical (invertSquare E (inverseComp E g u) ((targetModel E).mapComp g u)
      (compSquare E g u)) (cellSquare E ((point E p).hom ▷ u))
  rw [square_iff] at h ⊢
  apply Eq.trans h
  rw [(targetModel E).map₂_whisker_right, Iso.inv_hom_id_assoc]
  change _ = (bridge E (point E g ≪≫ (targetModel E).map₂Iso (point E p))
    (point E u)).hom ≫ _
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
    comp_whiskerRight, Category.assoc]
  all_goals rfl

theorem reverseCounitSquare (p : X ⟶ Y) :
    square E (bridge E (middle E p) (atCounit E Y))
      (bridge E (atCounit E X) (point E p))
      ((reverseCounit E).naturality p).hom
      (BackwardTriangle.counitNaturalityIso (cover E X) (cover E Y)
        (cover E ((targetModel E).obj X)) (cover E ((targetModel E).obj Y)) p).hom := by
  have h := vertical (reverseMiddleSquare E p)
    (vertical (cellSquare E ((modelCounit E).naturality p).hom)
      (compSquare E (cover E X).hom p))
  change square E _ _
    (((reversePseudo E).mapComp ((actualTarget E).map p) (cover E Y).hom).inv ≫
      (reversePseudo E).map₂ ((point E p).hom ▷ (cover E Y).hom ≫
        ((modelCounit E).naturality p).hom) ≫
      ((reversePseudo E).mapComp (cover E X).hom p).hom) _
  rw [PrelaxFunctor.map₂_comp, Category.assoc, ← Category.assoc]
  exact h

def triangleImage (X : M) := bridge E (atReverse E X) (atCounit E X)

def modelContraction (X : M) :=
  ConjugationTriangle.quasiInverseIso (cover E X) (cover E ((targetModel E).obj X))

def reverseContraction (X : M) :
    (reverseTriangle E).app X ≅ 𝟙 ((reversePseudo E).obj X) := by
  let F := E.forward.mapFunctor ((reversePseudo E).obj X) ((reversePseudo E).obj X)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.preimageIso (triangleImage E X ≪≫ modelContraction E X ≪≫
    (E.forward.mapId ((reversePseudo E).obj X)).symm)

theorem contractionSquare (X : M) :
    square E (triangleImage E X) (E.forward.mapId ((reversePseudo E).obj X))
      (reverseContraction E X).hom (modelContraction E X).hom := by
  let F := E.forward.mapFunctor ((reversePseudo E).obj X) ((reversePseudo E).obj X)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  let i := triangleImage E X
  let j := E.forward.mapId ((reversePseudo E).obj X)
  let n := modelContraction E X
  have h := F.map_preimage (X := (reverseTriangle E).app X)
    (Y := 𝟙 ((reversePseudo E).obj X)) (i ≪≫ n ≪≫ j.symm).hom
  rw [square_iff]
  change F.map (F.preimage (i ≪≫ n ≪≫ j.symm).hom) ≫ j.hom = i.hom ≫ n.hom
  rw [h]
  simp only [Iso.trans_hom, Iso.symm_hom, Category.assoc, Iso.inv_hom_id, Category.comp_id]

theorem reversePaste (p : X ⟶ Y) :
    square E (bridge E (point E p) (triangleImage E Y))
      (bridge E (triangleImage E X) (point E p)) ((reverseTriangle E).naturality p).hom
      (BackwardTriangle.naturalityIso (cover E X) (cover E Y)
        (cover E ((targetModel E).obj X)) (cover E ((targetModel E).obj Y)) p).hom := by
  let i := point E p
  let j := atReverse E X
  let k := atCounit E Y
  exact vertical
    (invertSquare E (α_ _ _ _) (α_ _ _ _)
      (assocPaste (H := E) i (atReverse E Y) k))
    (vertical (rightPaste (reverseUnitSquare E p) k)
      (vertical (assocPaste (H := E) j (middle E p) k)
        (vertical (leftPaste j (reverseCounitSquare E p))
          (invertSquare E (α_ _ _ _) (α_ _ _ _)
            (assocPaste (H := E) j (atCounit E X) i)))))

theorem reverseLaw (p : X ⟶ Y) :
    (reversePseudo E).map p ◁ (reverseContraction E Y).hom ≫
        (ρ_ ((reversePseudo E).map p)).hom ≫ (λ_ ((reversePseudo E).map p)).inv =
      ((reverseTriangle E).naturality p).hom ≫
        (reverseContraction E X).hom ▷ (reversePseudo E).map p :=
  reflectSquare E
    (vertical (leftPaste (point E p) (contractionSquare E Y))
      (vertical (rightUnitPaste (H := E) (point E p))
        (invertSquare E (λ_ _) (λ_ _) (leftUnitPaste (H := E) (point E p)))))
    (vertical (reversePaste E p) (rightPaste (contractionSquare E X) (point E p)))
    (BackwardTriangleCoherence.naturality (cover E X) (cover E Y)
      (cover E ((targetModel E).obj X)) (cover E ((targetModel E).obj Y)) p)

def reverseModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reversePseudo E) (reversePseudo E))
      (Pseudofunctor.StrongTrans.homCategory (F := reversePseudo E) (G := reversePseudo E))
      (reverseTriangle E) (Pseudofunctor.StrongTrans.id (reversePseudo E)) :=
  Pseudofunctor.StrongTrans.isoMk
    (η := reverseTriangle E) (θ := Pseudofunctor.StrongTrans.id (reversePseudo E))
    (reverseContraction E) (fun {_ _} p => reverseLaw E p)

/-- Both representatives are the native composites built above. -/
def triangles : WhiteheadTriangleRepresentativeCertificate L M where
  base := unitCounit E
  forwardTriangleRepresentative := forwardTriangle E
  forwardTriangleModification := forwardModification E
  quasiInverseTriangleRepresentative := reverseTriangle E
  quasiInverseTriangleModification := reverseModification E

theorem forwardRepresentative :
    (triangles E).forwardTriangleRepresentative =
      Pseudofunctor.StrongTrans.vcomp (forwardUnit E) (forwardCounit E) := rfl

theorem reverseRepresentative :
    (triangles E).quasiInverseTriangleRepresentative =
      Pseudofunctor.StrongTrans.vcomp
        (UnitPrecomposition.strongTrans (reversePseudo E) (actualUnit E)) (reverseCounit E) := rfl

end Native

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))

def etaCounit := actualCounit (etaWhiteheadBiequivalence W A hi hn)
def etaUnit := actualUnit (etaWhiteheadBiequivalence W A hi hn)
def etaTriangles := triangles (etaWhiteheadBiequivalence W A hi hn)

theorem etaTriangles_forward :
    (etaTriangles W A hi hn).base.whitehead.forward = etaRestriction W A hi hn := rfl

theorem etaTriangles_reverse :
    (etaTriangles W A hi hn).base.quasiInverse = etaReverse W A hi hn := rfl

open Kuu.F112.Physical

def physicalCounit := actualCounit physicalWhiteheadBiequivalence
def physicalUnit := actualUnit physicalWhiteheadBiequivalence
def physicalTriangles := triangles physicalWhiteheadBiequivalence

theorem physicalTriangles_reverse :
    physicalTriangles.base.quasiInverse = physicalReverse := rfl

theorem physicalTriangles_forward :
    physicalTriangles.base.whitehead.forward = etaRestriction
      physicalMarks localizedFaceAtlas physicalIso physicalNonempty := rfl

end
#print axioms actualTarget
#print axioms edge
#print axioms edgeCell
#print axioms edgeId
#print axioms edgeComp
#print axioms counitCell
#print axioms counitNatural
#print axioms counitId
#print axioms counitComp
#print axioms actualCounit
#print axioms invertSquare
#print axioms actualSource
#print axioms liftedComponent
#print axioms componentImage
#print axioms unitModel
#print axioms unitCell
#print axioms unitSquare
#print axioms baseCell
#print axioms baseId
#print axioms baseComp
#print axioms actualUnit
#print axioms unitCounit
#print axioms reverseCounit
#print axioms reverseTriangle
#print axioms forwardUnit
#print axioms forwardCounit
#print axioms forwardTriangle
#print axioms forwardUnitImage
#print axioms forwardPaste
#print axioms forwardContraction
#print axioms forwardLaw
#print axioms forwardModification
#print axioms middle
#print axioms atReverse
#print axioms atCounit
#print axioms reverseUnitSquare
#print axioms reverseMiddleSquare
#print axioms reverseCounitSquare
#print axioms triangleImage
#print axioms modelContraction
#print axioms reverseContraction
#print axioms contractionSquare
#print axioms reversePaste
#print axioms reverseLaw
#print axioms reverseModification
#print axioms triangles
#print axioms forwardRepresentative
#print axioms reverseRepresentative
#print axioms etaCounit
#print axioms etaUnit
#print axioms etaTriangles
#print axioms etaTriangles_forward
#print axioms etaTriangles_reverse
#print axioms physicalCounit
#print axioms physicalUnit
#print axioms physicalTriangles
#print axioms physicalTriangles_reverse
#print axioms physicalTriangles_forward
end KUOS.Architecture.DependentOriginationEtaV25
