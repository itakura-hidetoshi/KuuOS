import KUOS.Architecture.DependentOriginationEtaV25
import KUOS.DependentOriginationCoherentBiadjunctionActualLiftV5_101

/-! Two swallowtail equations for the native Whitehead inverse.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.DependentOriginationExactLiftableActualLiftIncoherentBiadjunctionV5_59.Generic
open KUOS.DependentOriginationBiadjunctionTriangulatorHorizontalPastesV5_64.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationUnitSelfNaturalityCoreV5_67.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationForwardSwallowtailContractionExpansionV5_89.Generic
open KUOS.DependentOriginationForwardReverseContractionCancellationV5_91.Generic
open KUOS.DependentOriginationForwardConjugationFourCellCoherenceV5_92
open KUOS.DependentOriginationReverseSwallowtailTargetPasteExpansionV5_94.Generic
open KUOS.DependentOriginationReverseConjugationFourCellV5_98
open KUOS.DependentOriginationReverseConjugationFourCellTriangleV5_99
open KUOS.DependentOriginationCoherentBiadjunctionActualLiftV5_101.Generic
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


/-- Keep the original transformations, representatives and both modifications. -/
def datum : IncoherentBiadjunctionDatum L M :=
  IncoherentBiadjunctionDatum.ofTriangleCertificate (triangles E)

theorem sameForward :
    (datum E).triangulators.forward.contraction = forwardModification E := rfl

theorem sameReverse :
    (datum E).triangulators.reverse.contraction = reverseModification E := rfl

/-- Transport the v24 comparison across an isomorphism of target arrows. -/
def adjusted {p q : X ⟶ Y} (k : p ≅ q) :
    E.forward.map ((inverseAction E).map p) ≅ (targetModel E).map q :=
  point E p ≪≫ (targetModel E).map₂Iso k

theorem adjustedComp {p p' : X ⟶ Y} (k : p ≅ p') (q : Y ⟶ Z) :
    square E (adjusted E (whiskerRightIso k q)) (bridge E (adjusted E k) (point E q))
      (inverseComp E p q).hom ((targetModel E).mapComp p' q).hom := by
  have h := (square_iff E _ _ _ _).mp (compSquare E p q)
  have t : (targetModel E).map₂ (k.hom ▷ q) ≫ ((targetModel E).mapComp p' q).hom =
      ((targetModel E).mapComp p q).hom ≫ (targetModel E).map₂ k.hom ▷ (targetModel E).map q :=
    (targetModel E).toOplax.mapComp_naturality_left k.hom q
  have i : (bridge E (adjusted E k) (point E q)).hom =
      (bridge E (point E p) (point E q)).hom ≫
        (targetModel E).map₂ k.hom ▷ (targetModel E).map q := by
    change _ = _ ≫ ((targetModel E).map₂Iso k).hom ▷ (targetModel E).map q
    simp only [bridge, adjusted, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
      comp_whiskerRight, Category.assoc]
  rw [square_iff, i, ← Category.assoc, h]
  change _ = ((point E (p ≫ q)).hom ≫ (targetModel E).map₂ (k.hom ▷ q)) ≫ _
  simp only [Category.assoc, t]

variable {A B : L}

theorem adjustedUnit (p : A ⟶ B) {g : E.forward.obj A ⟶ E.forward.obj B}
    (k : E.forward.map p ≅ g) :
    square E (bridge E k (componentImage E B))
      (bridge E (componentImage E A) (adjusted E k))
      (unitCell E p).hom ((modelReturn E).naturality g).hom := by
  have h := (square_iff E _ _ _ _).mp (unitSquare E p)
  have t := (modelReturn E).naturality_naturality k.hom
  have i : (bridge E (componentImage E A) (adjusted E k)).hom =
      (bridge E (componentImage E A) (point E (E.forward.map p))).hom ≫
        (modelReturn E).app (E.forward.obj A) ◁ (targetModel E).map₂ k.hom := by
    change _ = _ ≫ (modelReturn E).app (E.forward.obj A) ◁
      ((targetModel E).map₂Iso k).hom
    simp only [bridge, adjusted, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom,
      whiskerLeft_comp, Category.assoc]
    exact congrArg (fun z =>
      (E.forward.mapComp (liftedComponent E A)
        ((inverseAction E).map (E.forward.map p))).hom ≫
      E.forward.map (liftedComponent E A) ◁ (point E (E.forward.map p)).hom ≫ z)
      (whisker_exchange (componentImage E A).hom ((targetModel E).map₂Iso k).hom)
  rw [square_iff, i, ← Category.assoc]
  apply Eq.trans (congrArg (fun z => z ≫ (modelReturn E).app (E.forward.obj A) ◁
      (targetModel E).map₂ k.hom) h)
  change ((bridge E (Iso.refl (E.forward.map p)) (componentImage E B)).hom ≫
    ((modelReturn E).naturality (E.forward.map p)).hom) ≫ _ = _
  rw [Category.assoc]
  have h' : ((modelReturn E).naturality (E.forward.map p)).hom ≫
      (modelReturn E).app (E.forward.obj A) ◁ (targetModel E).map₂ k.hom =
      k.hom ▷ (modelReturn E).app (E.forward.obj B) ≫
        ((modelReturn E).naturality g).hom := t.symm
  rw [h']
  simp only [bridge, Iso.trans_hom, whiskerLeftIso_hom, whiskerRightIso_hom, Iso.refl_hom,
    id_whiskerRight, Category.comp_id, Category.assoc]

def pairImageAtUnit (A : L) :=
  adjusted E (whiskerRightIso (componentImage E A) (cover E (E.forward.obj A)).hom)

theorem adjustedCounit (A : L) :
    square E (pairImageAtUnit E A) (point E (𝟙 (E.forward.obj A)))
      ((inverseAction E).map₂ (forwardContraction E A).hom)
      ((targetModel E).map₂ (cover E (E.forward.obj A)).counit.hom) := by
  rw [square_iff]
  apply Eq.trans ((square_iff E _ _ _ _).mp (cellSquare E (forwardContraction E A).hom))
  let h := (cover E (E.forward.obj A)).hom
  let i := (componentImage E A).hom
  let j := (cover E (E.forward.obj A)).counit.hom
  let k := (point E (E.forward.map (liftedComponent E A) ≫ h)).hom
  change k ≫ (targetModel E).map₂ (i ▷ h ≫ j) =
    (k ≫ (targetModel E).map₂ (i ▷ h)) ≫ (targetModel E).map₂ j
  rw [(targetModel E).map₂_comp, Category.assoc]

/-- The unit's own naturality supplies the middle comparison, independently
of either triangle contraction. The comparison for R is retained. -/
def forwardCell (A : L) :
    (forwardSwallowtailLeft (datum E)).app A ≅
      (forwardSwallowtailRight (datum E)).app A := by
  let u := liftedComponent E A
  let h := (cover E (E.forward.obj A)).hom
  let R := reversePseudo E
  exact whiskerLeftIso u (R.mapComp (E.forward.map u) h) ≪≫
    (α_ u (R.map (E.forward.map u)) (R.map h)).symm ≪≫
    whiskerRightIso (unitSelfNaturalityIso (datum E) A).symm (R.map h) ≪≫
    (α_ u (liftedComponent E (R.obj (E.forward.obj A))) (R.map h))

theorem forwardCellSquare (A : L) :
    square E (bridge E (componentImage E A) (pairImageAtUnit E A))
      (bridge E (componentImage E A) (triangleImage E (E.forward.obj A)))
      (forwardCell E A).hom
      (conjugationForwardFourCell (cover E (E.forward.obj A))
        (cover E ((targetModel E).obj (E.forward.obj A)))).hom := by
  let i := componentImage E A
  let j := adjusted E i
  let k := atCounit E (E.forward.obj A)
  exact vertical (leftPaste i (adjustedComp E i (cover E (E.forward.obj A)).hom))
    (vertical (invertSquare E (α_ _ _ _) (α_ _ _ _) (assocPaste (H := E) i j k))
      (vertical (rightPaste (invertSquare E (unitCell E (liftedComponent E A))
        ((modelReturn E).naturality (cover E (E.forward.obj A)).inv)
        (adjustedUnit E (liftedComponent E A) i)) k)
        (assocPaste (H := E) i (atReverse E (E.forward.obj A)) k)))

theorem forwardCore (A : L) :
    (forwardCell E A).hom ≫ liftedComponent E A ◁ (reverseContraction E (E.forward.obj A)).hom =
      liftedComponent E A ◁ ((reversePseudo E).map₂ (forwardContraction E A).hom ≫
        ((reversePseudo E).mapId (E.forward.obj A)).hom) :=
  reflectSquare E
    (vertical (forwardCellSquare E A)
      (leftPaste (componentImage E A) (contractionSquare E (E.forward.obj A))))
    (leftPaste (componentImage E A)
      (vertical (adjustedCounit E A) (idSquare E (E.forward.obj A))))
    (conjugationForwardFourCell_cancelled (cover E (E.forward.obj A))
      (cover E ((targetModel E).obj (E.forward.obj A))))

/-- The second interchanger uses the inverse naturality of the actual counit.
In particular the final comparison is the inverse of F.mapComp. -/
def reverseCell (X : M) :
    (reverseSwallowtailLeft (datum E)).app X ≅
      (reverseSwallowtailRight (datum E)).app X := by
  let u := liftedComponent E ((reversePseudo E).obj X)
  let h := (actualCounit E).app X
  let g := E.forward.map u
  exact (α_ g ((actualCounit E).app ((actualTarget E).obj X)) h) ≪≫
    whiskerLeftIso g ((actualCounit E).naturality h).symm ≪≫
    (α_ g ((actualTarget E).map h) h).symm ≪≫
    whiskerRightIso (E.forward.mapComp u ((reversePseudo E).map h)).symm h

theorem reverseCellImage (X : M) :
    (reverseCell E X).hom ≫ (triangleImage E X).hom ▷ (cover E X).hom =
      ((atReverse E X).hom ▷ (cover E ((targetModel E).obj X)).hom) ▷ (cover E X).hom ≫
        (reverseConjugationFourCell (cover E X) (cover E ((targetModel E).obj X))).hom := by
  let h := (cover E X).hom
  let d := cover E ((targetModel E).obj X)
  let u := liftedComponent E ((reversePseudo E).obj X)
  let g := E.forward.map u
  let v := (reversePseudo E).map h
  let s := E.forward.map v
  let t := (targetModel E).map h
  let i : g ⟶ d.inv := (atReverse E X).hom
  let j : s ≅ t := point E h
  let n : d.hom ≫ h ⟶ t ≫ h := ((modelCounit E).naturality h).inv
  let c := E.forward.mapComp u v
  change ((α_ g d.hom h).hom ≫ g ◁ (n ≫ j.inv ▷ h) ≫
    (α_ g s h).inv ≫ c.inv ▷ h) ≫ (c.hom ≫ g ◁ j.hom ≫ i ▷ t) ▷ h =
      (i ▷ d.hom) ▷ h ≫ (α_ d.inv d.hom h).hom ≫ d.inv ◁ n ≫ (α_ d.inv t h).inv
  simp only [Category.assoc, comp_whiskerRight, Bicategory.inv_hom_whiskerRight_assoc]
  calc
    _ = (α_ g d.hom h).hom ≫ g ◁ n ≫ g ◁ ((j.inv ≫ j.hom) ▷ h) ≫
        i ▷ (t ≫ h) ≫ (α_ d.inv t h).inv := by bicategory
    _ = _ := by
      rw [j.inv_hom_id, id_whiskerRight, whiskerLeft_id, Category.id_comp,
        whisker_exchange_assoc i n]
      bicategory

theorem reverseCore (X : M) :
    (reverseCell E X).hom =
      ((forwardContraction E ((reversePseudo E).obj X)).hom ≫
        (E.forward.mapId ((reversePseudo E).obj X)).inv ≫
          E.forward.map₂ (reverseContraction E X).inv) ▷ (cover E X).hom := by
  let d := cover E ((targetModel E).obj X)
  let u := (reversePseudo E).obj X
  let h := (cover E X).hom
  let j := triangleImage E X
  let t := modelContraction E X
  have m : E.forward.map₂ (reverseContraction E X).inv ≫ j.hom =
      (E.forward.mapId u).hom ≫ t.inv :=
    (square_iff E _ _ _ _).mp (invertSquare E (reverseContraction E X) t
      (contractionSquare E X))
  have n : ((forwardContraction E u).hom ≫ (E.forward.mapId u).inv ≫
      E.forward.map₂ (reverseContraction E X).inv) ≫ j.hom =
      ((atReverse E X).hom ▷ d.hom) ≫ d.counit.hom ≫ t.inv := by
    rw [Category.assoc, Category.assoc, m, Iso.inv_hom_id_assoc]
    change ((atReverse E X).hom ▷ d.hom ≫ d.counit.hom) ≫ t.inv = _
    rw [Category.assoc]
  apply (cancel_mono (whiskerRightIso j h).hom).mp
  change (reverseCell E X).hom ≫ (triangleImage E X).hom ▷ (cover E X).hom =
    ((forwardContraction E u).hom ≫ (E.forward.mapId u).inv ≫
      E.forward.map₂ (reverseContraction E X).inv) ▷ h ≫ j.hom ▷ h
  rw [reverseCellImage, reverseConjugationFourCell_cancelled, ← comp_whiskerRight,
    ← comp_whiskerRight, n]
  rfl

/-- Use Mathlib's modification categories at these two universe boundaries,
as in the generic v5.89 and v5.94 expansions. -/
@[reducible]
def sourceModifications :
    Category (Pseudofunctor.StrongTrans (Pseudofunctor.id L) (sourceRoundtrip (datum E))) :=
  Pseudofunctor.StrongTrans.homCategory (B := L) (C := L)
    (F := Pseudofunctor.id L) (G := sourceRoundtrip (datum E))

@[reducible]
def targetModifications :
    Category (Pseudofunctor.StrongTrans (targetRoundtrip (datum E)) (Pseudofunctor.id M)) :=
  Pseudofunctor.StrongTrans.homCategory (B := M) (C := M)
    (F := targetRoundtrip (datum E)) (G := Pseudofunctor.id M)

attribute [local instance] sourceModifications targetModifications

theorem forwardPoint (A : L) :
    (forwardCell E A).hom = (forwardTriangulatorPaste (datum E)).hom.as.app A := by
  rw [forwardTriangulatorPaste_hom_app]
  exact (whiskerLeft_eq_comp_inv_iff (liftedComponent E A)
    ((reversePseudo E).map₂ (forwardContraction E A).hom ≫
      ((reversePseudo E).mapId (E.forward.obj A)).hom)
    (reverseContraction E (E.forward.obj A)) (forwardCell E A).hom).mpr (forwardCore E A)

theorem reversePoint (X : M) :
    (reverseCell E X).hom = (reverseTriangulatorPaste (datum E)).hom.as.app X := by
  rw [reverseTriangulatorPaste_hom_app]
  exact reverseCore E X

/-- Use the component equations only for the modification naturality proof. -/
def forwardInterchanger : ForwardSwallowtailInterchanger (datum E) :=
  Pseudofunctor.StrongTrans.isoMk
    (η := forwardSwallowtailLeft (datum E)) (θ := forwardSwallowtailRight (datum E))
    (forwardCell E) (by
      intro A B p
      have h := (forwardTriangulatorPaste (datum E)).hom.as.naturality p
      rw [← forwardPoint E B, ← forwardPoint E A] at h
      exact h)

def reverseInterchanger : ReverseSwallowtailInterchanger (datum E) :=
  Pseudofunctor.StrongTrans.isoMk
    (η := reverseSwallowtailLeft (datum E)) (θ := reverseSwallowtailRight (datum E))
    (reverseCell E) (by
      intro X Y p
      have h := (reverseTriangulatorPaste (datum E)).hom.as.naturality p
      rw [← reversePoint E Y, ← reversePoint E X] at h
      exact h)

theorem forwardSwallowtail :
    ForwardSwallowtailPredicate (datum E) (forwardInterchanger E) := by
  change forwardInterchanger E = forwardTriangulatorPaste (datum E)
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact forwardPoint E A

theorem reverseSwallowtail :
    ReverseSwallowtailPredicate (datum E) (reverseInterchanger E) := by
  change reverseInterchanger E = reverseTriangulatorPaste (datum E)
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact reversePoint E X

def coherent : CoherentBiadjunctionDatum L M where
  datum := datum E
  forwardInterchanger := forwardInterchanger E
  reverseInterchanger := reverseInterchanger E
  forward_swallowtail := forwardSwallowtail E
  reverse_swallowtail := reverseSwallowtail E

theorem coherentUnit : (coherent E).datum.base.unit = actualUnit E := rfl
theorem coherentCounit : (coherent E).datum.base.counit = actualCounit E := rfl

end Native

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))

def etaCoherent := coherent (etaWhiteheadBiequivalence W A hi hn)

theorem etaCoherent_forward :
    (etaCoherent W A hi hn).datum.base.whitehead.forward = etaRestriction W A hi hn := rfl

theorem etaCoherent_reverse :
    (etaCoherent W A hi hn).datum.base.quasiInverse = etaReverse W A hi hn := rfl

theorem etaSwallowtails :
    ForwardSwallowtailPredicate (etaCoherent W A hi hn).datum
      (etaCoherent W A hi hn).forwardInterchanger ∧
    ReverseSwallowtailPredicate (etaCoherent W A hi hn).datum
      (etaCoherent W A hi hn).reverseInterchanger :=
  ⟨(etaCoherent W A hi hn).forward_swallowtail, (etaCoherent W A hi hn).reverse_swallowtail⟩

open Kuu.F112.Physical

def physicalCoherent := coherent physicalWhiteheadBiequivalence

theorem physicalCoherent_forward :
    physicalCoherent.datum.base.whitehead.forward =
      etaRestriction physicalMarks localizedFaceAtlas physicalIso physicalNonempty := rfl

theorem physicalCoherent_reverse :
    physicalCoherent.datum.base.quasiInverse = physicalReverse := rfl

theorem physicalSwallowtails :
    ForwardSwallowtailPredicate physicalCoherent.datum physicalCoherent.forwardInterchanger ∧
    ReverseSwallowtailPredicate physicalCoherent.datum physicalCoherent.reverseInterchanger :=
  ⟨physicalCoherent.forward_swallowtail, physicalCoherent.reverse_swallowtail⟩

end
#print axioms datum
#print axioms sameForward
#print axioms sameReverse
#print axioms adjusted
#print axioms adjustedComp
#print axioms adjustedUnit
#print axioms pairImageAtUnit
#print axioms adjustedCounit
#print axioms forwardCell
#print axioms forwardCellSquare
#print axioms forwardCore
#print axioms reverseCell
#print axioms reverseCellImage
#print axioms reverseCore
#print axioms sourceModifications
#print axioms targetModifications
#print axioms forwardPoint
#print axioms reversePoint
#print axioms forwardInterchanger
#print axioms reverseInterchanger
#print axioms forwardSwallowtail
#print axioms reverseSwallowtail
#print axioms coherent
#print axioms coherentUnit
#print axioms coherentCounit
#print axioms etaCoherent
#print axioms etaCoherent_forward
#print axioms etaCoherent_reverse
#print axioms etaSwallowtails
#print axioms physicalCoherent
#print axioms physicalCoherent_forward
#print axioms physicalCoherent_reverse
#print axioms physicalSwallowtails
end KUOS.Architecture.DependentOriginationEtaV26
