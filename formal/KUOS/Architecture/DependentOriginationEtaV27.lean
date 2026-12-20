import KUOS.Architecture.DependentOriginationEtaV26
import KUOS.DependentOriginationCoherentBiadjunctionNativeRightMateTriangleModificationsV5_111

/-! Adjunction mates of the native unit and counit and their global adjoint equivalences.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV27
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationCoherentBiadjunctionNativeMatesTwoCellNaturalityV5_108.Generic
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section

universe a b c d e f

section Mates
variable {B : Type a} [Bicategory.{c,b} B] {C : Type d} [Bicategory.{f,e} C]
  {P Q : Pseudofunctor B C} (t : Pseudofunctor.StrongTrans P Q)
  (r : ∀ X, Q.obj X ⟶ P.obj X)
  (D : ∀ X, Bicategory.Adjunction (t.app X) (r X))
  [hu : ∀ X, IsIso (D X).unit] [hc : ∀ X, IsIso (D X).counit]
  {X Y Z : B}

/-- The entries in the native mate formula are invertible because the
component adjunctions have invertible units and counits. -/
def mateIso (p : X ⟶ Y) :
    r X ≫ P.map p ≅ Q.map p ≫ r Y := by
  letI : IsIso (mateEquiv (D X) (D Y) (t.naturality p).hom) := by
    rw [Bicategory.mateEquiv_apply, Adjunction.homEquiv₂_apply, Adjunction.homEquiv₁_apply]
    infer_instance
  exact asIso (mateEquiv (D X) (D Y) (t.naturality p).hom)

theorem mateNatural {p q : X ⟶ Y} (m : p ⟶ q) :
    Q.map₂ m ▷ r Y ≫ (mateIso t r D q).inv =
      (mateIso t r D p).inv ≫ r X ◁ P.map₂ m := by
  apply (cancel_epi (mateIso t r D p).hom).mp
  apply (cancel_mono (mateIso t r D q).hom).mp
  simp only [Category.assoc, Iso.inv_hom_id, Category.comp_id, Iso.hom_inv_id_assoc]
  exact (rightMate_naturality_of_leftSquare (D X) (D Y) (P.map₂ m) (Q.map₂ m)
    (t.naturality p).hom (t.naturality q).hom (t.naturality_naturality m)).symm

theorem mateId (X : B) :
    (mateIso t r D (𝟙 X)).inv ≫ r X ◁ (P.mapId X).hom =
      (Q.mapId X).hom ▷ r X ≫ (λ_ (r X)).hom ≫ (ρ_ (r X)).inv := by
  have h := rightMate_naturality_of_leftSquare (D X) (D X)
    (P.mapId X).hom (Q.mapId X).hom (t.naturality (𝟙 X)).hom
    ((λ_ (t.app X)).hom ≫ (ρ_ (t.app X)).inv) (t.naturality_id X).symm
  rw [mateEquiv_leftUnitor_hom_rightUnitor_inv] at h
  let i := mateIso t r D (𝟙 X)
  have e : r X ◁ (P.mapId X).hom ≫ (ρ_ (r X)).hom ≫ (λ_ (r X)).inv =
      i.hom ≫ (Q.mapId X).hom ▷ r X := h
  apply (cancel_epi i.hom).mp
  change i.hom ≫ i.inv ≫ _ = i.hom ≫ _ ≫ _
  rw [Iso.hom_inv_id_assoc, ← Category.assoc, ← e]
  simp only [Category.assoc, Iso.inv_hom_id_assoc, Iso.hom_inv_id, Category.comp_id]

theorem mateComp (p : X ⟶ Y) (q : Y ⟶ Z) :
    (mateIso t r D (p ≫ q)).inv ≫ r X ◁ (P.mapComp p q).hom =
      (Q.mapComp p q).hom ▷ r Z ≫ (α_ (Q.map p) (Q.map q) (r Z)).hom ≫
        Q.map p ◁ (mateIso t r D q).inv ≫ (α_ (Q.map p) (r Y) (P.map q)).inv ≫
        (mateIso t r D p).inv ▷ P.map q ≫ (α_ (r X) (P.map p) (P.map q)).hom := by
  have h := rightMate_naturality_of_leftSquare (D X) (D Z)
    (P.mapComp p q).hom (Q.mapComp p q).hom (t.naturality (p ≫ q)).hom
    (leftAdjointSquare.vcomp (t.naturality p).hom (t.naturality q).hom)
    (t.naturality_comp p q).symm
  rw [mateEquiv_vcomp (D X) (D Y) (D Z)] at h
  let i := mateIso t r D (p ≫ q)
  have e : r X ◁ (P.mapComp p q).hom ≫
      rightAdjointSquare.vcomp (mateIso t r D p).hom (mateIso t r D q).hom =
      i.hom ≫ (Q.mapComp p q).hom ▷ r Z := h
  apply (cancel_epi i.hom).mp
  change i.hom ≫ i.inv ≫ _ = i.hom ≫ _ ≫ _
  rw [Iso.hom_inv_id_assoc, ← Category.assoc, ← e]
  simp only [rightAdjointSquare.vcomp, Category.assoc, Iso.inv_hom_id_assoc,
    Iso.hom_inv_id_assoc, Bicategory.whiskerLeft_hom_inv_assoc,
    Bicategory.hom_inv_whiskerRight_assoc, Iso.inv_hom_id, Category.comp_id]

/-- Invert the right mate to obtain the reverse strong transformation. -/
def mateReturn : Pseudofunctor.StrongTrans Q P where
  app := r
  naturality p := (mateIso t r D p).symm
  naturality_naturality m := mateNatural t r D m
  naturality_id X := mateId t r D X
  naturality_comp p q := mateComp t r D p q

/-- The defining equivalence of mates is the unit modification equation
after inserting the two unitors and cancelling the invertible right mate. -/
theorem mateUnitLaw (p : X ⟶ Y) :
    P.map p ◁ (D Y).unit ≫
      ((Pseudofunctor.StrongTrans.vcomp t (mateReturn t r D)).naturality p).hom =
    ((Pseudofunctor.StrongTrans.id P).naturality p).hom ≫ (D X).unit ▷ P.map p := by
  let g := P.map p
  let h := Q.map p
  let u := t.app X
  let v := t.app Y
  let i := t.naturality p
  let j := mateIso t r D p
  have m := (mateEquiv_eq_iff (D X) (D Y) i.hom j.hom).mp rfl
  rw [Adjunction.homEquiv₁_symm_apply, Adjunction.homEquiv₂_apply] at m
  have z := congrArg (fun k => k ≫ t.app X ◁ j.inv ≫ (α_ (t.app X) (r X) (P.map p)).inv) m.symm
  change g ◁ (D Y).unit ≫ (α_ g v (r Y)).inv ≫ i.hom ▷ r Y ≫
    (α_ u h (r Y)).hom ≫ u ◁ j.inv ≫ (α_ u (r X) g).inv =
    ((ρ_ g).hom ≫ (λ_ g).inv) ≫ (D X).unit ▷ g
  apply (cancel_epi (ρ_ g).inv).mp
  simp only [Category.assoc, Bicategory.whiskerLeft_hom_inv_assoc, Iso.hom_inv_id,
    Category.comp_id] at z
  rw [Category.assoc (ρ_ g).hom, Iso.inv_hom_id_assoc]
  exact z

/-- The other expansion of the same mate gives the counit modification. -/
theorem mateCounitLaw (p : X ⟶ Y) :
    Q.map p ◁ (D Y).counit ≫ ((Pseudofunctor.StrongTrans.id Q).naturality p).hom =
      ((Pseudofunctor.StrongTrans.vcomp (mateReturn t r D) t).naturality p).hom ≫
        (D X).counit ▷ Q.map p := by
  let g := P.map p
  let h := Q.map p
  let u := t.app X
  let v := t.app Y
  let i := t.naturality p
  let j := mateIso t r D p
  have m : (D Y).homEquiv₂ ((α_ (r X) g v).hom ≫ (D X).homEquiv₁ i.hom) =
      j.hom := by
    change _ = mateEquiv (D X) (D Y) i.hom
    rw [mateEquiv_apply', Adjunction.homEquiv₂_apply, Adjunction.homEquiv₁_apply]
    bicategory
  have n := ((D Y).homEquiv₂).symm_apply_apply
    ((α_ (r X) g v).hom ≫ (D X).homEquiv₁ i.hom)
  rw [m, Adjunction.homEquiv₂_symm_apply, Adjunction.homEquiv₁_apply] at n
  have z := congrArg (fun k => (α_ (Q.map p) (r Y) (t.app Y)).inv ≫
    j.inv ▷ t.app Y ≫ k ≫ (λ_ (Q.map p)).inv) n
  simp only [Category.assoc, Bicategory.inv_hom_whiskerRight_assoc, Iso.inv_hom_id_assoc,
    Iso.hom_inv_id, Category.comp_id] at z
  change h ◁ (D Y).counit ≫ (ρ_ h).hom ≫ (λ_ h).inv =
    ((α_ h (r Y) v).inv ≫ j.inv ▷ v ≫ (α_ (r X) g v).hom ≫
      r X ◁ i.hom ≫ (α_ (r X) u h).inv) ≫ (D X).counit ▷ h
  simp only [Category.assoc]
  exact z

def mateUnit :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans P P)
      (Pseudofunctor.StrongTrans.homCategory (F := P) (G := P))
      (Pseudofunctor.StrongTrans.id P)
      (Pseudofunctor.StrongTrans.vcomp t (mateReturn t r D)) :=
  Pseudofunctor.StrongTrans.isoMk
    (η := Pseudofunctor.StrongTrans.id P)
    (θ := Pseudofunctor.StrongTrans.vcomp t (mateReturn t r D))
    (fun X => asIso (D X).unit) (fun {_ _} p => mateUnitLaw t r D p)

def mateCounit :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans Q Q)
      (Pseudofunctor.StrongTrans.homCategory (F := Q) (G := Q))
      (Pseudofunctor.StrongTrans.vcomp (mateReturn t r D) t)
      (Pseudofunctor.StrongTrans.id Q) :=
  Pseudofunctor.StrongTrans.isoMk
    (η := Pseudofunctor.StrongTrans.vcomp (mateReturn t r D) t)
    (θ := Pseudofunctor.StrongTrans.id Q)
    (fun X => asIso (D X).counit) (fun {_ _} p => mateCounitLaw t r D p)

/-- The triangle already holds for the specified unit and counit. -/
def mateEquivalence : Bicategory.Equivalence P Q where
  hom := t
  inv := mateReturn t r D
  unit := mateUnit t r D
  counit := mateCounit t r D
  left_triangle := by
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (D X).left_triangle

theorem mateReturn_app (X : B) : (mateEquivalence t r D).inv.app X = r X := rfl

theorem mateReturn_cell (p : X ⟶ Y) :
    ((mateEquivalence t r D).inv.naturality p).inv =
      mateEquiv (D X) (D Y) (t.naturality p).hom := rfl

theorem mateUnit_app (X : B) :
    (mateEquivalence t r D).unit.hom.as.app X = (D X).unit := rfl

theorem mateCounit_app (X : B) :
    (mateEquivalence t r D).counit.hom.as.app X = (D X).counit := rfl

end Mates

section Native
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  (E : WhiteheadBiequivalenceData L M)

/-- The chosen unit is the forward leg of an adjoint equivalence of
pseudofunctors. Its inverse has precisely the original inverse components. -/
def unitEquivalence :
    Bicategory.Equivalence (Pseudofunctor.id L) (actualSource E) := by
  let t := (coherent E).datum.base.unit
  let r : ∀ A, (actualSource E).obj A ⟶ A := fun A => (sourceCover E A).inv
  let D : ∀ A, Bicategory.Adjunction (t.app A) (r A) :=
    fun A => nativeAdjunctionOfEquivalence (sourceCover E A)
  letI : ∀ A, IsIso (D A).unit := fun A => by
    change IsIso (sourceCover E A).unit.hom
    infer_instance
  letI : ∀ A, IsIso (D A).counit := fun A => by
    change IsIso (sourceCover E A).counit.hom
    infer_instance
  exact mateEquivalence (P := Pseudofunctor.id L) (Q := actualSource E) t r D

def counitEquivalence :
    Bicategory.Equivalence (actualTarget E) (Pseudofunctor.id M) := by
  let t := (coherent E).datum.base.counit
  let r : ∀ X, X ⟶ (actualTarget E).obj X := fun X => (cover E X).inv
  let D : ∀ X, Bicategory.Adjunction (t.app X) (r X) :=
    fun X => nativeAdjunctionOfEquivalence (cover E X)
  letI : ∀ X, IsIso (D X).unit := fun X => by
    change IsIso (cover E X).unit.hom
    infer_instance
  letI : ∀ X, IsIso (D X).counit := fun X => by
    change IsIso (cover E X).counit.hom
    infer_instance
  exact mateEquivalence (P := actualTarget E) (Q := Pseudofunctor.id M) t r D

theorem unitEquivalence_hom : (unitEquivalence E).hom = actualUnit E := coherentUnit E
theorem counitEquivalence_hom : (counitEquivalence E).hom = actualCounit E := coherentCounit E

theorem unitInverse_app (A : L) :
    (unitEquivalence E).inv.app A = (sourceCover E A).inv := rfl

theorem counitInverse_app (X : M) :
    (counitEquivalence E).inv.app X = (cover E X).inv := rfl

theorem unitFrames (A : L) :
    (unitEquivalence E).unit.hom.as.app A = (sourceCover E A).unit.hom ∧
    (unitEquivalence E).counit.hom.as.app A = (sourceCover E A).counit.hom :=
  ⟨rfl, rfl⟩

theorem counitFrames (X : M) :
    (counitEquivalence E).unit.hom.as.app X = (cover E X).unit.hom ∧
    (counitEquivalence E).counit.hom.as.app X = (cover E X).counit.hom :=
  ⟨rfl, rfl⟩

theorem unitInverse_mate {A B : L} (p : A ⟶ B) :
    ((unitEquivalence E).inv.naturality p).inv =
      mateEquiv (nativeAdjunctionOfEquivalence (originalEquivalenceRoundtrip (sourceCover E A)))
        (nativeAdjunctionOfEquivalence (originalEquivalenceRoundtrip (sourceCover E B)))
        ((actualUnit E).naturality p).hom := rfl

theorem counitInverse_mate {X Y : M} (p : X ⟶ Y) :
    ((counitEquivalence E).inv.naturality p).inv =
      mateEquiv (nativeAdjunctionOfEquivalence (originalEquivalenceRoundtrip (cover E X)))
        (nativeAdjunctionOfEquivalence (originalEquivalenceRoundtrip (cover E Y)))
        ((actualCounit E).naturality p).hom := rfl

/-- Both global equivalences use exactly the arrows in the v26 certificate. -/
theorem actualRoundtrips :
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id L)
      (Pseudofunctor.comp E.forward (reversePseudo E)),
      i.hom = (coherent E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence (Pseudofunctor.comp (reversePseudo E) E.forward)
      (Pseudofunctor.id M), j.hom = (coherent E).datum.base.counit) :=
  ⟨⟨unitEquivalence E, rfl⟩, ⟨counitEquivalence E, rfl⟩⟩

end Native

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))

def etaUnitEquivalence := unitEquivalence (etaWhiteheadBiequivalence W A hi hn)
def etaCounitEquivalence := counitEquivalence (etaWhiteheadBiequivalence W A hi hn)

theorem etaEquivalenceLegs :
    (etaUnitEquivalence W A hi hn).hom = (etaCoherent W A hi hn).datum.base.unit ∧
    (etaCounitEquivalence W A hi hn).hom = (etaCoherent W A hi hn).datum.base.counit :=
  ⟨rfl, rfl⟩

theorem etaRoundtrips :
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
      (Pseudofunctor.comp (etaRestriction W A hi hn) (etaReverse W A hi hn)),
      i.hom = etaUnit W A hi hn) ∧
    (∃ j : Bicategory.Equivalence (Pseudofunctor.comp
        (etaReverse W A hi hn) (etaRestriction W A hi hn))
      (Pseudofunctor.id _), j.hom = etaCounit W A hi hn) :=
  actualRoundtrips (etaWhiteheadBiequivalence W A hi hn)

open Kuu.F112.Physical

def physicalUnitEquivalence := unitEquivalence physicalWhiteheadBiequivalence
def physicalCounitEquivalence := counitEquivalence physicalWhiteheadBiequivalence

theorem physicalEquivalenceLegs :
    physicalUnitEquivalence.hom = physicalCoherent.datum.base.unit ∧
    physicalCounitEquivalence.hom = physicalCoherent.datum.base.counit :=
  ⟨rfl, rfl⟩

theorem physicalRoundtrips :
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
      (Pseudofunctor.comp
        (etaRestriction physicalMarks localizedFaceAtlas physicalIso physicalNonempty)
        physicalReverse), i.hom = physicalUnit) ∧
    (∃ j : Bicategory.Equivalence (Pseudofunctor.comp physicalReverse
        (etaRestriction physicalMarks localizedFaceAtlas physicalIso physicalNonempty))
      (Pseudofunctor.id _), j.hom = physicalCounit) :=
  actualRoundtrips physicalWhiteheadBiequivalence

end
#print axioms mateIso
#print axioms mateNatural
#print axioms mateId
#print axioms mateComp
#print axioms mateReturn
#print axioms mateUnitLaw
#print axioms mateCounitLaw
#print axioms mateUnit
#print axioms mateCounit
#print axioms mateEquivalence
#print axioms mateReturn_app
#print axioms mateReturn_cell
#print axioms mateUnit_app
#print axioms mateCounit_app
#print axioms unitEquivalence
#print axioms counitEquivalence
#print axioms unitEquivalence_hom
#print axioms counitEquivalence_hom
#print axioms unitInverse_app
#print axioms counitInverse_app
#print axioms unitFrames
#print axioms counitFrames
#print axioms unitInverse_mate
#print axioms counitInverse_mate
#print axioms actualRoundtrips
#print axioms etaUnitEquivalence
#print axioms etaCounitEquivalence
#print axioms etaEquivalenceLegs
#print axioms etaRoundtrips
#print axioms physicalUnitEquivalence
#print axioms physicalCounitEquivalence
#print axioms physicalEquivalenceLegs
#print axioms physicalRoundtrips
end KUOS.Architecture.DependentOriginationEtaV27
