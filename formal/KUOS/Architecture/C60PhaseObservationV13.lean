import KUOS.Architecture.C60PhaseObservationV12
import KUOS.Architecture.DependentOriginationEtaV11

/-! C60 phase observations: bicategory of ring presentations and lifted descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.C60PhaseObservationV13
open CategoryTheory CategoryTheory.Bicategory Opposite TopologicalSpace TopologicalSpace.Opens
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.DependentOriginationEtaV3 KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.C60PhaseObservationV1 KUOS.Architecture.C60PhaseObservationV2
open KUOS.DependentOriginationHigherStackCarrierV2_9

open KUOS.Architecture.C60PhaseObservationV5
open KUOS.Architecture.DependentOriginationEtaV11

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 128000000
set_option maxRecDepth 32768
noncomputable section

open KUOS.Architecture.C60PhaseObservationV4 KUOS.Architecture.C60PhaseObservationV6
open KUOS.Architecture.DependentOriginationEtaV6

open KUOS.Architecture.C60PhaseObservationV7 KUOS.Architecture.C60PhaseObservationV8

open KUOS.Architecture.C60PhaseObservationV9


open KUOS.Architecture.C60PhaseObservationV10

open KUOS.Architecture.C60PhaseObservationV11

open KUOS.Architecture.C60PhaseObservationV12

abbrev Ambient := Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)ᵒᵖ Cat.{0,0}

variable {V : Opens base60} {F : Ambient}

/-- Existence of the action on generalized input maps. Uniqueness is already in v9. -/
def Acts (R : InternalRing V F) : Prop :=
  ∀ (P : Ambient) (a b c d : P ⟶ F), (a ⟶ c) → (b ⟶ d) →
    Nonempty (R.plusAt a b ⟶ R.plusAt c d) ∧
    Nonempty (R.timesAt a b ⟶ R.timesAt c d) ∧
    Nonempty (R.negAt a ⟶ R.negAt c)

structure Presentation where
  region : Opens base60
  obj : Ambient
  ring : InternalRing region obj
  acts : Acts ring

structure RingMap (R S : Presentation) where
  val : R.obj ⟶ S.obj
  preserves : PreservesAcross R.ring S.ring val

variable {R S T : Presentation}

theorem inputIso (R : Presentation) {P : Ambient} {a b c d : P ⟶ R.obj}
    (p : a ≅ c) (q : b ≅ d) :
    Nonempty (R.ring.plusAt a b ≅ R.ring.plusAt c d) ∧
    Nonempty (R.ring.timesAt a b ≅ R.ring.timesAt c d) ∧
    Nonempty (R.ring.negAt a ≅ R.ring.negAt c) := by
  obtain ⟨⟨u⟩, ⟨v⟩, ⟨w⟩⟩ := R.acts P a b c d p.hom q.hom
  obtain ⟨⟨x⟩, ⟨y⟩, ⟨z⟩⟩ := R.acts P c d a b p.inv q.inv
  have mk {f g : P ⟶ R.obj} (m : f ⟶ g) (n : g ⟶ f) : Nonempty (f ≅ g) :=
    ⟨⟨m, n, R.ring.uniqueCell P _ _ _ _, R.ring.uniqueCell P _ _ _ _⟩⟩
  exact ⟨mk u x, mk v y, mk w z⟩

theorem identityPreserves (R : Presentation) : PreservesAcross R.ring R.ring (𝟙 R.obj) := by
  intro P a b
  obtain ⟨⟨x⟩, ⟨y⟩, ⟨z⟩⟩ := inputIso R (ρ_ a).symm (ρ_ b).symm
  exact ⟨⟨(ρ_ _) ≪≫ x⟩, ⟨(ρ_ _) ≪≫ y⟩, ⟨(ρ_ _) ≪≫ z⟩, ⟨ρ_ _⟩, ⟨ρ_ _⟩⟩

theorem composePreserves (f : RingMap R S) (g : RingMap S T) :
    PreservesAcross R.ring T.ring (f.val ≫ g.val) := by
  intro P a b
  obtain ⟨⟨p⟩, ⟨q⟩, ⟨r⟩, ⟨s⟩, ⟨t⟩⟩ := f.preserves P a b
  obtain ⟨⟨p'⟩, ⟨q'⟩, ⟨r'⟩, ⟨s'⟩, ⟨t'⟩⟩ := g.preserves P (a ≫ f.val) (b ≫ f.val)
  obtain ⟨⟨x⟩, ⟨y⟩, ⟨z⟩⟩ := inputIso T (α_ a f.val g.val) (α_ b f.val g.val)
  let H := Bicategory.postcomp P g.val
  exact ⟨⟨(α_ _ f.val g.val).symm ≪≫ H.mapIso p ≪≫ p' ≪≫ x⟩,
    ⟨(α_ _ f.val g.val).symm ≪≫ H.mapIso q ≪≫ q' ≪≫ y⟩,
    ⟨(α_ _ f.val g.val).symm ≪≫ H.mapIso r ≪≫ r' ≪≫ z⟩,
    ⟨(α_ _ f.val g.val).symm ≪≫ H.mapIso s ≪≫ s'⟩,
    ⟨(α_ _ f.val g.val).symm ≪≫ H.mapIso t ≪≫ t'⟩⟩

def ringId (R : Presentation) : RingMap R R := ⟨𝟙 _, identityPreserves R⟩

def ringComp (f : RingMap R S) (g : RingMap S T) : RingMap R T :=
  ⟨f.val ≫ g.val, composePreserves f g⟩

structure RingCell (f g : RingMap R S) where
  val : f.val ⟶ g.val

theorem cellExt {f g : RingMap R S} (m n : RingCell f g) : m = n := by
  cases m with
  | mk x =>
    cases n with
    | mk y => exact congrArg RingCell.mk (S.ring.uniqueCell R.obj f.val g.val x y)

instance ringHomCategory (R S : Presentation) : Category (RingMap R S) where
  Hom := RingCell
  id f := ⟨𝟙 f.val⟩
  comp m n := ⟨m.val ≫ n.val⟩
  id_comp _ := by apply cellExt
  comp_id _ := by apply cellExt
  assoc _ _ _ := by apply cellExt

def liftCellIso {f g : RingMap R S} (e : f.val ≅ g.val) : f ≅ g where
  hom := ⟨e.hom⟩
  inv := ⟨e.inv⟩
  hom_inv_id := by apply cellExt
  inv_hom_id := by apply cellExt

instance presentationBicategory : Bicategory Presentation where
  Hom := RingMap
  id := ringId
  comp := ringComp
  homCategory := ringHomCategory
  whiskerLeft {_ _ _} f {_ _} m := ⟨f.val ◁ m.val⟩
  whiskerRight {_ _ _} {_ _} m g := ⟨m.val ▷ g.val⟩
  associator f g h := liftCellIso (α_ f.val g.val h.val)
  leftUnitor f := liftCellIso (λ_ f.val)
  rightUnitor f := liftCellIso (ρ_ f.val)
  whiskerLeft_id := by intros; apply cellExt
  whiskerLeft_comp := by intros; apply cellExt
  id_whiskerLeft := by intros; apply cellExt
  comp_whiskerLeft := by intros; apply cellExt
  id_whiskerRight := by intros; apply cellExt
  comp_whiskerRight := by intros; apply cellExt
  whiskerRight_id := by intros; apply cellExt
  whiskerRight_comp := by intros; apply cellExt
  whisker_assoc := by intros; apply cellExt
  whisker_exchange := by intros; apply cellExt
  pentagon := by intros; apply cellExt
  triangle := by intros; apply cellExt

variable {A B : LocallyDiscrete Covered}

theorem globalActs (V : Opens base60) : Acts (observationObject V) := by
  intro P a b c d p q
  have aux (n : Fin 5) (u v w z : P ⟶ Bicategory.yoneda₀ (sectionStack V))
      (m : u ⟶ w) (k : v ⟶ z) : Nonempty (globalOp V n u v ⟶ globalOp V n w z) := by
    have e : globalOp V n u v ≅ globalOp V n w z := by
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply globalExt)
      apply Cat.Hom.isoMk
      refine NatIso.ofComponents (fun x => ?_) (by intros; apply targetThin)
      exact Classical.choice (calcCongr n
        (isoFromMap _ V _ _ ((m.as.app Z).toNatTrans.app x))
        (isoFromMap _ V _ _ ((k.as.app Z).toNatTrans.app x)))
    exact ⟨e.hom⟩
  exact ⟨aux 0 a b c d p q, aux 1 a b c d p q, aux 2 a a c c p p⟩

theorem localActs (A : LocallyDiscrete Covered) : Acts (locRing A) := by
  intro P a b c d p q
  let U := A.as.atlas.chart
  have aux (n : Fin 5) (u v w z : P ⟶ families U)
      (m : u ⟶ w) (k : v ⟶ z) : Nonempty (localOp U n u v ⟶ localOp U n w z) := by
    have e : localOp U n u v ≅ localOp U n w z := by
      refine Pseudofunctor.StrongTrans.isoMk (fun Z => ?_) (by intros; apply familyCellExt)
      apply componentIso
      intro x i
      exact Classical.choice (calcCongr n
        (isoFromMap _ (U i) _ _ (((m.as.app Z).toNatTrans.app x).hom i))
        (isoFromMap _ (U i) _ _ (((k.as.app Z).toNatTrans.app x).hom i)))
    exact ⟨e.hom⟩
  exact ⟨aux 0 a b c d p q, aux 1 a b c d p q, aux 2 a a c c p p⟩

def globalPresentation (A : LocallyDiscrete Covered) : Presentation :=
  ⟨A.as.region, varyingGlobal.obj A, observationObject A.as.region, globalActs _⟩

def localPresentation (A : LocallyDiscrete Covered) : Presentation :=
  ⟨A.as.region, varyingLocal.obj A, locRing A, localActs A⟩

def globalRingDiagram : Pseudofunctor (LocallyDiscrete Covered) Presentation where
  obj := globalPresentation
  map f := ⟨varyingGlobal.map f, basePreserves f.as.base⟩
  map₂ e := ⟨varyingGlobal.map₂ e⟩
  map₂_id _ := by apply cellExt
  map₂_comp _ _ := by apply cellExt
  mapId A := by apply liftCellIso; exact varyingGlobal.mapId A
  mapComp f g := by apply liftCellIso; exact varyingGlobal.mapComp f g
  map₂_whisker_left := by intros; apply cellExt
  map₂_whisker_right _ _ := by apply cellExt
  map₂_associator _ _ _ := by apply cellExt
  map₂_left_unitor _ := by apply cellExt
  map₂_right_unitor _ := by apply cellExt

def localRingDiagram : Pseudofunctor (LocallyDiscrete Covered) Presentation where
  obj := localPresentation
  map f := ⟨varyingLocal.map f, locPreserves f⟩
  map₂ e := ⟨varyingLocal.map₂ e⟩
  map₂_id _ := by apply cellExt
  map₂_comp _ _ := by apply cellExt
  mapId A := by apply liftCellIso; exact varyingLocal.mapId A
  mapComp f g := by apply liftCellIso; exact varyingLocal.mapComp f g
  map₂_whisker_left := by intros; apply cellExt
  map₂_whisker_right _ _ := by apply cellExt
  map₂_associator _ _ _ := by apply cellExt
  map₂_left_unitor _ := by apply cellExt
  map₂_right_unitor _ := by apply cellExt

def ringDescentMap : globalRingDiagram ⟶ localRingDiagram where
  app A := ⟨varyingDescent.app A, (varyingRingEquivalence.property A).1⟩
  naturality f := by apply liftCellIso; exact varyingDescent.naturality f
  naturality_naturality _ := by apply cellExt
  naturality_id _ := by apply cellExt
  naturality_comp _ _ := by apply cellExt

def ringAssemblyMap : localRingDiagram ⟶ globalRingDiagram where
  app A := ⟨varyingAssembly.app A, (varyingRingEquivalence.property A).2⟩
  naturality f := by apply liftCellIso; exact varyingAssembly.naturality f
  naturality_naturality _ := by apply cellExt
  naturality_id _ := by apply cellExt
  naturality_comp _ _ := by apply cellExt

def liftedDescent : Bicategory.Equivalence globalRingDiagram localRingDiagram := by
  let u : 𝟙 globalRingDiagram ≅ (ringDescentMap ≫ ringAssemblyMap) := by
    refine Pseudofunctor.StrongTrans.isoMk (fun A => ?_) (by intros; apply cellExt)
    apply liftCellIso
    exact (fiberEq A).unit
  let c : (ringAssemblyMap ≫ ringDescentMap) ≅ 𝟙 localRingDiagram := by
    refine Pseudofunctor.StrongTrans.isoMk (fun A => ?_) (by intros; apply cellExt)
    apply liftCellIso
    exact (fiberEq A).counit
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := ringDescentMap) (g := ringAssemblyMap) u c

theorem underlyingDescent (f : A ⟶ B) :
    (globalRingDiagram.map f).val = varyingGlobal.map f ∧
    (localRingDiagram.map f).val = varyingLocal.map f ∧
    (liftedDescent.hom.app A).val = varyingDescent.app A ∧
    (liftedDescent.inv.app A).val = varyingAssembly.app A ∧
    (liftedDescent.hom.naturality f).hom.val = (changeSquare f).hom :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

end
#print axioms Ambient
#print axioms Acts
#print axioms Presentation
#print axioms RingMap
#print axioms inputIso
#print axioms identityPreserves
#print axioms composePreserves
#print axioms ringId
#print axioms ringComp
#print axioms RingCell
#print axioms cellExt
#print axioms ringHomCategory
#print axioms liftCellIso
#print axioms presentationBicategory
#print axioms globalActs
#print axioms localActs
#print axioms globalPresentation
#print axioms localPresentation
#print axioms globalRingDiagram
#print axioms localRingDiagram
#print axioms ringDescentMap
#print axioms ringAssemblyMap
#print axioms liftedDescent
#print axioms underlyingDescent
end KUOS.Architecture.C60PhaseObservationV13
