import KUOS.Architecture.DependentOriginationEtaV37
import KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71

/-! Global pentagon and unit equations for the stack reflector.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV38
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.DependentOriginationExactLiftableActualLiftBiadjunctionTriangulatorsV5_58.Generic
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63

open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.Architecture.DependentOriginationEtaV34
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.Architecture.DependentOriginationEtaV35
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleV5_55
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleModificationV5_56
open KUOS.Architecture.DependentOriginationEtaV36
open KUOS.Architecture.DependentOriginationEtaV37
open KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71.Generic
attribute [local instance] unitCategory productCategory
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 1500000
noncomputable section
universe u v a b
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

variable (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

@[reducible]
def twice := (endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)
@[reducible]
def thrice := (twice.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)
@[reducible]
def four := (thrice.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)

def innermost : (four.{u,v,a,b} J hi) ⟶ (thrice.{u,v,a,b} J hi) :=
  StrongTransPostcomposition.strongTrans (endo.{u,v,a,b} J hi) (firstLeg.{u,v,a,b} J hi)

def central : (four.{u,v,a,b} J hi) ⟶ (thrice.{u,v,a,b} J hi) :=
  StrongTransPostcomposition.strongTrans (endo.{u,v,a,b} J hi) (secondLeg.{u,v,a,b} J hi)

def outermost : Pseudofunctor.StrongTrans (four.{u,v,a,b} J hi) (thrice.{u,v,a,b} J hi) where
  app X := (multiply.{u,v,a,b} J hi).app ((twice.{u,v,a,b} J hi).obj X)
  naturality p := (multiply.{u,v,a,b} J hi).naturality ((twice.{u,v,a,b} J hi).map p)
  naturality_naturality m := (multiply.{u,v,a,b} J hi).naturality_naturality ((twice.{u,v,a,b} J hi).map₂ m)
  naturality_id X := by
    have h := StrongTransPrecomposition.naturality_id (twice.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi) X
    rw [← TripleComparison.mapId_hom (twice.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) X] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (twice.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi) p q
    rw [← TripleComparison.mapComp_hom (twice.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) p q] at h
    exact h

def fourStart : (four.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) :=
  (innermost.{u,v,a,b} J hi) ≫ ((firstLeg.{u,v,a,b} J hi) : (thrice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi)) ≫ (multiply.{u,v,a,b} J hi)

def fourEnd : (four.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) :=
  (((outermost.{u,v,a,b} J hi) : (four.{u,v,a,b} J hi) ⟶ (thrice.{u,v,a,b} J hi)) ≫ (secondLeg.{u,v,a,b} J hi)) ≫ (multiply.{u,v,a,b} J hi)

theorem startApp : (fourStart J hi : (four.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi)).app A = fourSource J hi A := rfl
theorem endApp : (fourEnd J hi : (four.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi)).app A = fourTarget J hi A := rfl

def mappedGlobal : ((innermost.{u,v,a,b} J hi) ≫ ((firstLeg.{u,v,a,b} J hi) : (thrice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi))) ≅ ((central.{u,v,a,b} J hi) ≫ ((firstLeg.{u,v,a,b} J hi) : (thrice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi))) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (four.{u,v,a,b} J hi)) (G := (twice.{u,v,a,b} J hi))
  exact (PostcompositionVcomp.comparisonIso (endo.{u,v,a,b} J hi) (firstLeg.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi)).symm ≪≫
    StrongTransPostcomposition.iso (endo.{u,v,a,b} J hi) (globalAssociativity.{u,v,a,b} J hi) ≪≫
    PostcompositionVcomp.comparisonIso (endo.{u,v,a,b} J hi) (secondLeg.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi)

def shiftedGlobal : ((central.{u,v,a,b} J hi) ≫ ((secondLeg.{u,v,a,b} J hi) : (thrice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi))) ≅ (((outermost.{u,v,a,b} J hi) : (four.{u,v,a,b} J hi) ⟶ (thrice.{u,v,a,b} J hi)) ≫ (secondLeg.{u,v,a,b} J hi)) := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := Pseudofunctor.StrongTrans.vcomp (central.{u,v,a,b} J hi) (secondLeg.{u,v,a,b} J hi))
    (θ := Pseudofunctor.StrongTrans.vcomp (outermost.{u,v,a,b} J hi) (secondLeg.{u,v,a,b} J hi))
    (fun X => associativity J hi ((endo.{u,v,a,b} J hi).obj X)) ?_
  intro X Y p
  exact (globalAssociativity.{u,v,a,b} J hi).hom.as.naturality ((endo.{u,v,a,b} J hi).map p)

def globalLong : (fourStart.{u,v,a,b} J hi) ≅ (fourEnd J hi) := by
  let f : (thrice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi) := (firstLeg.{u,v,a,b} J hi)
  let g : (thrice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi) := (secondLeg.{u,v,a,b} J hi)
  let m : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := (multiply.{u,v,a,b} J hi)
  exact (α_ (innermost.{u,v,a,b} J hi) f m).symm ≪≫
    whiskerRightIso (mappedGlobal J hi) m ≪≫
    (α_ (central.{u,v,a,b} J hi) f m) ≪≫
    whiskerLeftIso (central.{u,v,a,b} J hi) (globalAssociativity.{u,v,a,b} J hi) ≪≫
    (α_ (central.{u,v,a,b} J hi) g m).symm ≪≫
    whiskerRightIso (shiftedGlobal J hi) m

theorem longApp :
    (globalLong.{u,v,a,b} J hi).hom.as.app A = (longPath J hi A).hom := rfl

def globalShort : (fourStart.{u,v,a,b} J hi) ≅ (fourEnd J hi) := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := fourStart.{u,v,a,b} J hi) (θ := fourEnd J hi)
    (shortPath J hi) ?_
  intro X Y p
  have h := (globalLong.{u,v,a,b} J hi).hom.as.naturality p
  rw [longApp J hi Y, longApp J hi X, ← pentagonHom J hi Y, ← pentagonHom J hi X] at h
  exact h

theorem shortApp :
    (globalShort.{u,v,a,b} J hi).hom.as.app A = (shortPath J hi A).hom := rfl

theorem globalPentagon :
    globalShort.{u,v,a,b} J hi = globalLong J hi := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact pentagonHom J hi X

theorem outerApp :
    (globalOuter.{u,v,a,b} J hi).hom.as.app A = (outerUnit J hi A).hom := by
  apply (cancel_epi (outerUnit J hi A).inv).mp
  rw [Iso.inv_hom_id]
  exact congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app A)
    (doubling J hi).unit.hom_inv_id

def outerStart : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := ((multiply.{u,v,a,b} J hi) : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi)) ≫ ((expansion.{u,v,a,b} J hi) : (endo.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi)) ≫ (multiply.{u,v,a,b} J hi)
def outerEnd : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := 𝟙 (twice.{u,v,a,b} J hi) ≫ (multiply.{u,v,a,b} J hi)

def outerDirect : outerStart.{u,v,a,b} J hi ≅ outerEnd J hi := by
  let m : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := (multiply.{u,v,a,b} J hi)
  exact whiskerLeftIso m (globalOuter.{u,v,a,b} J hi) ≪≫ (ρ_ m) ≪≫ (λ_ m).symm

def outerCell : (outerStart.{u,v,a,b} J hi).app A ≅ (outerEnd J hi).app A := by
  let m := (multiply.{u,v,a,b} J hi).app A
  let n := (multiply.{u,v,a,b} J hi).app ((endo.{u,v,a,b} J hi).obj A)
  let u := (expansion.{u,v,a,b} J hi).app A
  let v := (expansion.{u,v,a,b} J hi).app ((endo.{u,v,a,b} J hi).obj A)
  exact ((α_ m u m).symm ≪≫ whiskerRightIso ((unitInto J hi).naturality m) m ≪≫
    (α_ v ((endo.{u,v,a,b} J hi).map m) m) ≪≫ whiskerLeftIso v (associativity J hi A) ≪≫
    (α_ v n m).symm) ≪≫ whiskerRightIso (outerUnit J hi ((endo.{u,v,a,b} J hi).obj A)) m

theorem outerCellEq :
    (outerDirect.{u,v,a,b} J hi).hom.as.app A = (outerCell J hi A).hom := by
  let m := (multiply.{u,v,a,b} J hi).app A
  change m ◁ (globalOuter.{u,v,a,b} J hi).hom.as.app A ≫ (ρ_ m).hom ≫ (λ_ m).inv = _
  rw [outerApp]
  exact outerCoherence J hi A

def middleLeg : (twice.{u,v,a,b} J hi) ⟶ (thrice.{u,v,a,b} J hi) := StrongTransPostcomposition.strongTrans (endo.{u,v,a,b} J hi) (expansion.{u,v,a,b} J hi)

def shiftedInner : ((middleLeg.{u,v,a,b} J hi) ≫ (secondLeg.{u,v,a,b} J hi)) ≅ 𝟙 (twice.{u,v,a,b} J hi) := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := Pseudofunctor.StrongTrans.vcomp (middleLeg.{u,v,a,b} J hi) (secondLeg.{u,v,a,b} J hi))
    (θ := Pseudofunctor.StrongTrans.id (twice.{u,v,a,b} J hi))
    (fun X => innerUnit J hi ((endo.{u,v,a,b} J hi).obj X)) ?_
  intro X Y p
  have h := (globalInner.{u,v,a,b} J hi).hom.as.naturality ((endo.{u,v,a,b} J hi).map p)
  rw [innerComponent J hi ((endo.{u,v,a,b} J hi).obj Y), innerComponent J hi ((endo.{u,v,a,b} J hi).obj X)] at h
  exact h

def middleStart : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := ((middleLeg.{u,v,a,b} J hi) ≫ (secondLeg.{u,v,a,b} J hi)) ≫ (multiply.{u,v,a,b} J hi)
def middleEnd : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) :=
  (StrongTransPostcomposition.strongTrans (endo.{u,v,a,b} J hi) (Pseudofunctor.StrongTrans.vcomp (expansion.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi)) : (twice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi)) ≫ (multiply.{u,v,a,b} J hi)

def middleDirect : middleStart.{u,v,a,b} J hi ≅ middleEnd J hi := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (twice.{u,v,a,b} J hi)) (G := (twice.{u,v,a,b} J hi))
  exact whiskerRightIso (shiftedInner.{u,v,a,b} J hi ≪≫
    (StrongTransPostcomposition.identityIso (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi)).symm ≪≫
    (StrongTransPostcomposition.iso (endo.{u,v,a,b} J hi) (globalOuter.{u,v,a,b} J hi)).symm) ((multiply.{u,v,a,b} J hi) : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi))

def middleCell : (middleStart.{u,v,a,b} J hi).app A ≅ (middleEnd J hi).app A := by
  let m := (multiply.{u,v,a,b} J hi).app A
  let n := (multiply.{u,v,a,b} J hi).app ((endo.{u,v,a,b} J hi).obj A)
  let u := (expansion.{u,v,a,b} J hi).app A
  exact (α_ ((endo.{u,v,a,b} J hi).map u) n m) ≪≫ whiskerLeftIso ((endo.{u,v,a,b} J hi).map u) (associativity J hi A).symm ≪≫
    (α_ ((endo.{u,v,a,b} J hi).map u) ((endo.{u,v,a,b} J hi).map m) m).symm ≪≫ whiskerRightIso ((endo.{u,v,a,b} J hi).mapComp u m).symm m

theorem middleCellEq :
    (middleDirect.{u,v,a,b} J hi).hom.as.app A = (middleCell J hi A).hom :=
  (middleCoherence J hi A).symm

def innerStart : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) :=
  (StrongTransPostcomposition.strongTrans (endo.{u,v,a,b} J hi) (Pseudofunctor.StrongTrans.vcomp (innerLeg.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi)) : (twice.{u,v,a,b} J hi) ⟶ (twice.{u,v,a,b} J hi)) ≫ (multiply.{u,v,a,b} J hi)
def innerEnd : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := ((multiply.{u,v,a,b} J hi) : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi)) ≫ 𝟙 (endo.{u,v,a,b} J hi)

def innerDirect : innerStart.{u,v,a,b} J hi ≅ innerEnd J hi := by
  let m : (twice.{u,v,a,b} J hi) ⟶ (endo.{u,v,a,b} J hi) := (multiply.{u,v,a,b} J hi)
  exact whiskerRightIso (StrongTransPostcomposition.iso (endo.{u,v,a,b} J hi) (globalInner.{u,v,a,b} J hi)) m ≪≫
    whiskerRightIso (StrongTransPostcomposition.identityIso (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi)) m ≪≫ (λ_ m) ≪≫ (ρ_ m).symm

def innerCell : (innerStart.{u,v,a,b} J hi).app A ≅ (innerEnd J hi).app A := by
  let m := (multiply.{u,v,a,b} J hi).app A
  let n := (multiply.{u,v,a,b} J hi).app ((endo.{u,v,a,b} J hi).obj A)
  let u := (unitInto J hi).app A
  let g := (endo.{u,v,a,b} J hi).map u
  exact (whiskerRightIso ((endo.{u,v,a,b} J hi).mapComp g m) m ≪≫ (α_ ((endo.{u,v,a,b} J hi).map g) ((endo.{u,v,a,b} J hi).map m) m) ≪≫
    whiskerLeftIso ((endo.{u,v,a,b} J hi).map g) (associativity J hi A) ≪≫ (α_ ((endo.{u,v,a,b} J hi).map g) n m).symm ≪≫
    whiskerRightIso ((multiply.{u,v,a,b} J hi).naturality u) m ≪≫ (α_ m g m)) ≪≫ whiskerLeftIso m (innerUnit J hi A)

theorem innerCellEq :
    (innerDirect.{u,v,a,b} J hi).hom.as.app A = (innerCell J hi A).hom := by
  let m := (multiply.{u,v,a,b} J hi).app A
  change (endo.{u,v,a,b} J hi).map₂ ((globalInner.{u,v,a,b} J hi).hom.as.app A) ▷ m ≫
    ((endo.{u,v,a,b} J hi).mapId ((endo.{u,v,a,b} J hi).obj A)).hom ▷ m ≫ (λ_ m).hom ≫ (ρ_ m).inv = _
  rw [innerComponent]
  exact innerCoherence J hi A

def outerPasted : outerStart.{u,v,a,b} J hi ≅ outerEnd J hi := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := outerStart.{u,v,a,b} J hi) (θ := outerEnd J hi)
    (outerCell J hi) ?_
  intro X Y p
  have h := (outerDirect.{u,v,a,b} J hi).hom.as.naturality p
  rw [outerCellEq J hi Y, outerCellEq J hi X] at h
  exact h

theorem outerEquation : outerDirect.{u,v,a,b} J hi = outerPasted J hi := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact outerCellEq J hi X

def middlePasted : middleStart.{u,v,a,b} J hi ≅ middleEnd J hi := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := middleStart.{u,v,a,b} J hi) (θ := middleEnd J hi)
    (middleCell J hi) ?_
  intro X Y p
  have h := (middleDirect.{u,v,a,b} J hi).hom.as.naturality p
  rw [middleCellEq J hi Y, middleCellEq J hi X] at h
  exact h

theorem middleEquation : middleDirect.{u,v,a,b} J hi = middlePasted J hi := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact middleCellEq J hi X

def innerPasted : innerStart.{u,v,a,b} J hi ≅ innerEnd J hi := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := innerStart.{u,v,a,b} J hi) (θ := innerEnd J hi)
    (innerCell J hi) ?_
  intro X Y p
  have h := (innerDirect.{u,v,a,b} J hi).hom.as.naturality p
  rw [innerCellEq J hi Y, innerCellEq J hi X] at h
  exact h

theorem innerEquation : innerDirect.{u,v,a,b} J hi = innerPasted J hi := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact innerCellEq J hi X

theorem coherence :
    globalShort.{u,v,a,b} J hi = globalLong J hi ∧
    outerDirect.{u,v,a,b} J hi = outerPasted J hi ∧
    middleDirect.{u,v,a,b} J hi = middlePasted J hi ∧
    innerDirect.{u,v,a,b} J hi = innerPasted J hi :=
  ⟨globalPentagon J hi, outerEquation J hi, middleEquation J hi, innerEquation J hi⟩

end
#print axioms twice
#print axioms thrice
#print axioms four
#print axioms innermost
#print axioms central
#print axioms outermost
#print axioms fourStart
#print axioms fourEnd
#print axioms startApp
#print axioms endApp
#print axioms mappedGlobal
#print axioms shiftedGlobal
#print axioms globalLong
#print axioms longApp
#print axioms globalShort
#print axioms shortApp
#print axioms globalPentagon
#print axioms outerApp
#print axioms outerStart
#print axioms outerEnd
#print axioms outerDirect
#print axioms outerCell
#print axioms outerCellEq
#print axioms middleLeg
#print axioms shiftedInner
#print axioms middleStart
#print axioms middleEnd
#print axioms middleDirect
#print axioms middleCell
#print axioms middleCellEq
#print axioms innerStart
#print axioms innerEnd
#print axioms innerDirect
#print axioms innerCell
#print axioms innerCellEq
#print axioms outerPasted
#print axioms outerEquation
#print axioms middlePasted
#print axioms middleEquation
#print axioms innerPasted
#print axioms innerEquation
#print axioms coherence
end KUOS.Architecture.DependentOriginationEtaV38
