import KUOS.Architecture.DependentOriginationEtaV40

/-! Universal detection of stacks by a single identity lift.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV41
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
universe u v a b w x y
section Detection
variable {B : Type w} [Bicategory.{x,y} B] {X Y : B}
variable (f : X ⟶ Y) (r : Y ⟶ X)

def returnImage (d : f ≫ r ≅ 𝟙 X) :
    (Bicategory.precomp Y f).obj (r ≫ f) ≅ (Bicategory.precomp Y f).obj (𝟙 Y) :=
  (α_ f r f).symm ≪≫ whiskerRightIso d f ≪≫ (λ_ f) ≪≫ (ρ_ f).symm

def returnIso (d : f ≫ r ≅ 𝟙 X) (h : (Bicategory.precomp Y f).IsEquivalence) :
    r ≫ f ≅ 𝟙 Y := by
  letI := h
  exact (Bicategory.precomp Y f).preimageIso (returnImage f r d)

def liftEquiv (d : f ≫ r ≅ 𝟙 X) (h : (Bicategory.precomp Y f).IsEquivalence) :
    Bicategory.Equivalence X Y :=
  Bicategory.Equivalence.mkOfAdjointifyCounit (f := f) (g := r)
    d.symm (returnIso f r d h)

theorem liftForward (d : f ≫ r ≅ 𝟙 X) (h : (Bicategory.precomp Y f).IsEquivalence) :
    (liftEquiv f r d h).hom = f := rfl

theorem identityOfPrecomp (h : (Bicategory.precomp X f).IsEquivalence) :
    ∃ s : Y ⟶ X, Nonempty (f ≫ s ≅ 𝟙 X) := by
  letI := h
  let E := (Bicategory.precomp X f).asEquivalence
  exact ⟨E.inverse.obj (𝟙 X), ⟨E.counitIso.app (𝟙 X)⟩⟩

end Detection

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (F G : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

def IdentityLift : Prop :=
  ∃ r : (stackMonad J hi).data.T.obj G ⟶ G,
    Nonempty ((stackMonad J hi).data.η.app G ≫ r ≅ 𝟙 G)

def UniversalTarget : Prop :=
  ∀ A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b},
    (Bicategory.precomp G ((stackMonad J hi).data.η.app A)).IsEquivalence

theorem fixedOfIdentity (h : IdentityLift J hi G) : UnitFixed J hi G := by
  obtain ⟨r, ⟨d⟩⟩ := h
  have t := fixedPrecomp J hi G _ (reflectedFixed J hi G)
  exact ⟨liftEquiv _ r d t, liftForward _ r d t⟩

theorem fixedIffIdentity : UnitFixed J hi G ↔ IdentityLift J hi G := by
  refine ⟨?_, fixedOfIdentity J hi G⟩
  intro h
  exact identityOfPrecomp _ (fixedPrecomp J hi G G h)

theorem identityIffSelf :
    IdentityLift J hi G ↔
      (Bicategory.precomp G ((stackMonad J hi).data.η.app G)).IsEquivalence :=
  ⟨fun h => fixedPrecomp J hi G G (fixedOfIdentity J hi G h),
    fun h => identityOfPrecomp _ h⟩

theorem universalIffIdentity : UniversalTarget J hi G ↔ IdentityLift J hi G :=
  ⟨fun h => (identityIffSelf J hi G).mpr (h G),
    fun h A => fixedPrecomp J hi A G (fixedOfIdentity J hi G h)⟩

theorem stackIffUniversal : G.IsStack J ↔ UniversalTarget J hi G :=
  (stackIffFixed J hi G).trans
    ((fixedIffIdentity J hi G).trans (universalIffIdentity J hi G).symm)

theorem stackIffIdentity : G.IsStack J ↔ IdentityLift J hi G :=
  (stackIffFixed J hi G).trans (fixedIffIdentity J hi G)

theorem identityObstruction :
    ¬ IdentityLift J hi G ↔ ∃ X : K, (⊥ : Sieve X) ∈ J X ∧
      ¬ Nonempty (G.obj (.mk (op X)) ≌ Discrete Unit) :=
  (not_congr (fixedIffIdentity J hi G).symm).trans (obstruction J hi G)

def extensionFromIdentity (h : IdentityLift J hi G) :
    (((stackMonad J hi).data.T.obj F) ⟶ G) ≌ (F ⟶ G) :=
  fixedHom J hi F G (fixedOfIdentity J hi G h)

end
#print axioms returnImage
#print axioms returnIso
#print axioms liftEquiv
#print axioms liftForward
#print axioms identityOfPrecomp
#print axioms IdentityLift
#print axioms UniversalTarget
#print axioms fixedOfIdentity
#print axioms fixedIffIdentity
#print axioms identityIffSelf
#print axioms universalIffIdentity
#print axioms stackIffUniversal
#print axioms stackIffIdentity
#print axioms identityObstruction
#print axioms extensionFromIdentity
end KUOS.Architecture.DependentOriginationEtaV41
