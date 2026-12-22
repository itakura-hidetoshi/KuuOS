import KUOS.Architecture.DependentOriginationEtaV55

/-! The explicit V55 extension as the inverse of Yoneda restriction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV55Recovery
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV6 (probeRestriction)
open KUOS.Architecture.DependentOriginationEtaV48 (PresheafCocont)
open KUOS.Architecture.DependentOriginationEtaV52 (diagram)
open KUOS.Architecture.DependentOriginationEtaV55
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w
variable {K : Type u} [Category.{u} K] {E : Type w} [Bicategory.{u,u} E]
  (P Q : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E)
  (hc : PresheafCocont P)
local notation "resY" => probeRestriction (diagram Kᵒᵖ) P Q
local notation "extY" => restore P Q hc
local notation "cmpY" => restoreIso P Q hc

variable {α β : P ⟶ Q} {γ δ τ : ((diagram Kᵒᵖ).comp P ⟶ (diagram Kᵒᵖ).comp Q)}

/-- Lift a specified modification, without assuming it invertible. -/
def liftModification (m : (resY).obj α ⟶ (resY).obj β) : α ⟶ β :=
  Classical.choose (uniqueModification P Q hc m).exists

theorem restrictLift (m : (resY).obj α ⟶ (resY).obj β) :
    (resY).map (liftModification P Q hc m) = m :=
  Classical.choose_spec (uniqueModification P Q hc m).exists

theorem liftRestrict (m : α ⟶ β) : liftModification P Q hc ((resY).map m) = m :=
  (uniqueModification P Q hc ((resY).map m)).unique (restrictLift P Q hc _) rfl

include hc in
theorem modificationExt {f g : α ⟶ β} (e : (resY).map f = (resY).map g) : f = g :=
  (uniqueModification P Q hc ((resY).map g)).unique e rfl

/-- The comparison isomorphisms fix the two boundaries of the lift. -/
def restoreMap (m : γ ⟶ δ) : extY γ ⟶ extY δ :=
  liftModification P Q hc ((cmpY γ).hom ≫ m ≫ (cmpY δ).inv)

theorem restoreMap_image (m : γ ⟶ δ) :
    (resY).map (restoreMap P Q hc m) = (cmpY γ).hom ≫ m ≫ (cmpY δ).inv :=
  restrictLift P Q hc _

theorem restoreMap_square (m : γ ⟶ δ) :
    (resY).map (restoreMap P Q hc m) ≫ (cmpY δ).hom = (cmpY γ).hom ≫ m := by
  rw [restoreMap_image, Category.assoc, Category.assoc, Iso.inv_hom_id, Category.comp_id]

theorem restoreMap_unique (m : γ ⟶ δ) (n : extY γ ⟶ extY δ)
    (e : (resY).map n ≫ (cmpY δ).hom = (cmpY γ).hom ≫ m) :
    n = restoreMap P Q hc m := by
  apply modificationExt P Q hc
  exact (cancel_mono (cmpY δ).hom).mp (e.trans (restoreMap_square P Q hc m).symm)

theorem restoreMap_id (γ : ((diagram Kᵒᵖ).comp P ⟶ (diagram Kᵒᵖ).comp Q)) : restoreMap P Q hc (𝟙 γ) = 𝟙 (extY γ) := by
  symm
  apply restoreMap_unique P Q hc
  rw [CategoryTheory.Functor.map_id, Category.id_comp, Category.comp_id]

theorem restoreMap_comp (m : γ ⟶ δ) (n : δ ⟶ τ) :
    restoreMap P Q hc (m ≫ n) = restoreMap P Q hc m ≫ restoreMap P Q hc n := by
  symm
  apply restoreMap_unique P Q hc
  rw [CategoryTheory.Functor.map_comp, Category.assoc, restoreMap_square,
    ← Category.assoc, restoreMap_square, Category.assoc]

def restoreFunctor : ((diagram Kᵒᵖ).comp P ⟶ (diagram Kᵒᵖ).comp Q) ⥤ (P ⟶ Q) where
  obj := extY
  map := restoreMap P Q hc
  map_id := restoreMap_id P Q hc
  map_comp := restoreMap_comp P Q hc

local notation "backY" => restoreFunctor P Q hc

def recoveryCounit : (backY) ⋙ (resY) ≅ 𝟭 _ :=
  NatIso.ofComponents (cmpY) (fun {_ _} m => restoreMap_square P Q hc m)

def recoveryUnitAt (α : P ⟶ Q) : α ≅ extY ((resY).obj α) := by
  letI := yonedaRestriction P Q hc
  exact (resY).preimageIso (cmpY ((resY).obj α)).symm

theorem unitImage (α : P ⟶ Q) :
    (resY).map (recoveryUnitAt P Q hc α).hom = (cmpY ((resY).obj α)).inv := by
  letI := yonedaRestriction P Q hc
  exact (resY).map_preimage (X := α) (Y := extY ((resY).obj α)) (cmpY ((resY).obj α)).inv

theorem unitNaturality (m : α ⟶ β) :
    m ≫ (recoveryUnitAt P Q hc β).hom =
      (recoveryUnitAt P Q hc α).hom ≫ restoreMap P Q hc ((resY).map m) := by
  apply modificationExt P Q hc
  rw [CategoryTheory.Functor.map_comp, CategoryTheory.Functor.map_comp, unitImage,
    unitImage, restoreMap_image, Iso.inv_hom_id_assoc]

def recoveryUnit : 𝟭 _ ≅ (resY) ⋙ (backY) :=
  NatIso.ofComponents (recoveryUnitAt P Q hc) (fun {_ _} m => unitNaturality P Q hc m)

theorem restrictionTriangle (α : P ⟶ Q) :
    (resY).map ((recoveryUnit P Q hc).hom.app α) ≫
      (recoveryCounit P Q hc).hom.app ((resY).obj α) = 𝟙 ((resY).obj α) := by
  change (resY).map (recoveryUnitAt P Q hc α).hom ≫ (cmpY ((resY).obj α)).hom = _
  rw [unitImage, Iso.inv_hom_id]

theorem restoreTriangle (γ : ((diagram Kᵒᵖ).comp P ⟶ (diagram Kᵒᵖ).comp Q)) :
    (recoveryUnit P Q hc).hom.app ((backY).obj γ) ≫
      (backY).map ((recoveryCounit P Q hc).hom.app γ) = 𝟙 ((backY).obj γ) := by
  change (recoveryUnitAt P Q hc (extY γ)).hom ≫ restoreMap P Q hc (cmpY γ).hom = 𝟙 (extY γ)
  apply modificationExt P Q hc
  rw [CategoryTheory.Functor.map_comp, unitImage, restoreMap_image,
    Iso.inv_hom_id_assoc, Iso.hom_inv_id, CategoryTheory.Functor.map_id]

def explicitEquivalence : (P ⟶ Q) ≌ ((diagram Kᵒᵖ).comp P ⟶ (diagram Kᵒᵖ).comp Q) where
  functor := resY
  inverse := backY
  unitIso := recoveryUnit P Q hc
  counitIso := recoveryCounit P Q hc
  functor_unitIso_comp := restrictionTriangle P Q hc

theorem explicitForward : (explicitEquivalence P Q hc).functor = resY := rfl

theorem explicitInverse : (explicitEquivalence P Q hc).inverse = backY := rfl

/-- Relate the inverse obtained by general equivalence machinery to V55's explicit extension. -/
def inverseComparison : (homEquivalence P Q hc).inverse ≅ backY :=
  CategoryTheory.Functor.isoWhiskerLeft (homEquivalence P Q hc).inverse (recoveryUnit P Q hc) ≪≫
    CategoryTheory.Functor.isoWhiskerRight (homEquivalence P Q hc).counitIso (backY)

include hc in
theorem invertibleIff (m : α ⟶ β) : IsIso ((resY).map m) ↔ IsIso m := by
  letI := yonedaRestriction P Q hc
  constructor
  · intro i
    letI := i
    exact isIso_of_reflects_iso m (resY)
  · intro i
    letI := i
    infer_instance

end
#print axioms liftModification
#print axioms restrictLift
#print axioms liftRestrict
#print axioms modificationExt
#print axioms restoreMap
#print axioms restoreMap_image
#print axioms restoreMap_square
#print axioms restoreMap_unique
#print axioms restoreMap_id
#print axioms restoreMap_comp
#print axioms restoreFunctor
#print axioms recoveryCounit
#print axioms recoveryUnitAt
#print axioms unitImage
#print axioms unitNaturality
#print axioms recoveryUnit
#print axioms restrictionTriangle
#print axioms restoreTriangle
#print axioms explicitEquivalence
#print axioms explicitForward
#print axioms explicitInverse
#print axioms inverseComparison
#print axioms invertibleIff
end KUOS.Architecture.DependentOriginationEtaV55Recovery
