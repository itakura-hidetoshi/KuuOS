import KUOS.Architecture.DependentOriginationEtaV56

/-! Stackification followed by Yoneda restriction, with both inverse choices retained.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV57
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
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

section Composition
universe a b c d e f g h i
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  {N : Type g} [Bicategory.{i,h} N]

def carry (F : Pseudofunctor L M) {X Y : L} (s : Bicategory.Equivalence X Y) :
    Bicategory.Equivalence (F.obj X) (F.obj Y) :=
  Classical.choose (mapInverse F s.hom ⟨s, rfl⟩)

theorem carryHom (F : Pseudofunctor L M) {X Y : L} (s : Bicategory.Equivalence X Y) :
    (carry F s).hom = F.map s.hom :=
  Classical.choose_spec (mapInverse F s.hom ⟨s, rfl⟩)

def chain {X Y Z : L} (s : Bicategory.Equivalence X Y) (t : Bicategory.Equivalence Y Z) :
    Bicategory.Equivalence X Z := by
  let u : 𝟙 X ≅ (s.hom ≫ t.hom) ≫ (t.inv ≫ s.inv) :=
    s.unit ≪≫ whiskerLeftIso s.hom ((λ_ s.inv).symm ≪≫
      whiskerRightIso t.unit s.inv ≪≫ (α_ t.hom t.inv s.inv)) ≪≫
      (α_ s.hom t.hom (t.inv ≫ s.inv)).symm
  let v : (t.inv ≫ s.inv) ≫ (s.hom ≫ t.hom) ≅ 𝟙 Z :=
    (α_ t.inv s.inv (s.hom ≫ t.hom)) ≪≫
      whiskerLeftIso t.inv ((α_ s.inv s.hom t.hom).symm ≪≫
        whiskerRightIso s.counit t.hom ≪≫ (λ_ t.hom)) ≪≫ t.counit
  exact Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := s.hom ≫ t.hom) (g := t.inv ≫ s.inv) u v

theorem chainHom {X Y Z : L} (s : Bicategory.Equivalence X Y) (t : Bicategory.Equivalence Y Z) :
    (chain s t).hom = s.hom ≫ t.hom := rfl

theorem localComposite (F : Pseudofunctor L M) (G : Pseudofunctor M N)
    (hf : LocalAndEssential F) (hg : LocalAndEssential G) (X Y : L) :
    ((F.comp G).mapFunctor X Y).IsEquivalence := by
  letI := hf.1 X Y
  letI := hg.1 (F.obj X) (F.obj Y)
  exact (inferInstance : (F.mapFunctor X Y ⋙ G.mapFunctor (F.obj X) (F.obj Y)).IsEquivalence)

theorem compositeCriterion (F : Pseudofunctor L M) (G : Pseudofunctor M N)
    (hf : LocalAndEssential F) (hg : LocalAndEssential G) : LocalAndEssential (F.comp G) := by
  refine ⟨localComposite F G hf hg, ?_⟩
  intro Z
  obtain ⟨Y, ⟨t⟩⟩ := hg.2 Z
  obtain ⟨X, ⟨s⟩⟩ := hf.2 Y
  exact ⟨X, ⟨chain (carry G s) t⟩⟩
end Composition

universe u w
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (E : Type w) [Bicategory.{u,u} E]
variable (R S : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)))
variable (Z : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)))

def stackRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  (cocontPullback J hi E).comp (admRestriction J hi E)

theorem stackRestrictionObj :
    ((stackRestriction J hi E).obj R).val =
      (diagram Kᵒᵖ).comp ((reflector.{u,u,u,u} J hi).comp R.val) := rfl

theorem stackEmptyCover (y : E) (x : K) (h : (⊥ : Sieve x) ∈ J x) :
    Nonempty ((R.val.obj ((reflector.{u,u,u,u} J hi).obj (rep (op x))) ⟶ y) ≌ Discrete Unit) :=
  emptyCoverConstraint J hi E ((cocontPullback J hi E).obj R) y x h

theorem stackLocal : ((stackRestriction J hi E).mapFunctor R S).IsEquivalence :=
  localComposite _ _ (cocontUniversal J hi E).1 (admUniversal J hi E).1 R S

def stackExtension := canonicalObject J hi E (admExtension J hi E Z)

def stackRecovery :
    Bicategory.Equivalence ((stackRestriction J hi E).obj (stackExtension J hi E Z)) Z :=
  chain (carry (admRestriction J hi E) (canonicalLift J hi E (admExtension J hi E Z)))
    (admLift J hi E Z)

theorem stackEssentialImage :
    ∃ X : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)), Nonempty (Bicategory.Equivalence ((stackRestriction J hi E).obj X) Z) :=
  ⟨stackExtension J hi E Z, ⟨stackRecovery J hi E Z⟩⟩

theorem restrictionCriterion : LocalAndEssential (stackRestriction J hi E) :=
  ⟨stackLocal J hi E, stackEssentialImage J hi E⟩

def pastedReverse := (admReverse J hi E).comp (cocontReverse J hi E)

theorem pastedCriterion : LocalAndEssential (pastedReverse J hi E) :=
  compositeCriterion _ _ (admUniversal J hi E).2.1 (cocontUniversal J hi E).2.1

def pastedUnitAt : Bicategory.Equivalence R
    ((pastedReverse J hi E).obj ((stackRestriction J hi E).obj R)) :=
  chain (atObject (cocontUnit J hi E) R)
    (carry (cocontReverse J hi E) (atObject (admUnit J hi E) ((cocontPullback J hi E).obj R)))

def pastedCounitAt : Bicategory.Equivalence
    ((stackRestriction J hi E).obj ((pastedReverse J hi E).obj Z)) Z :=
  chain (carry (admRestriction J hi E)
    (atObject (cocontCounitEquiv J hi E) ((admReverse J hi E).obj Z)))
    (atObject (admCounitEquiv J hi E) Z)

def restrictionWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  whiteheadOfCriterion (stackRestriction J hi E) (restrictionCriterion J hi E)

theorem restrictionForward : (restrictionWhitehead J hi E).forward =
    stackRestriction J hi E := rfl

def restrictionReverse := reversePseudo (restrictionWhitehead J hi E)
def restrictionCoherent := coherent (restrictionWhitehead J hi E)
def restrictionUnit := unitEquivalence (restrictionWhitehead J hi E)
def restrictionCounitEquiv := counitEquivalence (restrictionWhitehead J hi E)

def inverseComparisonAt : Bicategory.Equivalence
    ((pastedReverse J hi E).obj Z) ((restrictionReverse J hi E).obj Z) :=
  chain (sourceCover (restrictionWhitehead J hi E) ((pastedReverse J hi E).obj Z))
    (carry (restrictionReverse J hi E) (pastedCounitAt J hi E Z))

theorem restrictionUniversal :
    LocalAndEssential (stackRestriction J hi E) ∧
    LocalAndEssential (restrictionReverse J hi E) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (stackRestriction J hi E) (restrictionReverse J hi E)),
      i.hom = (restrictionCoherent J hi E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (restrictionReverse J hi E) (stackRestriction J hi E))
        (Pseudofunctor.id _),
      j.hom = (restrictionCoherent J hi E).datum.base.counit) ∧
    ForwardSwallowtailPredicate (restrictionCoherent J hi E).datum
      (restrictionCoherent J hi E).forwardInterchanger ∧
    ReverseSwallowtailPredicate (restrictionCoherent J hi E).datum
      (restrictionCoherent J hi E).reverseInterchanger := by
  let E := restrictionWhitehead J hi E
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end
#print axioms carry
#print axioms carryHom
#print axioms chain
#print axioms chainHom
#print axioms localComposite
#print axioms compositeCriterion
#print axioms stackRestriction
#print axioms stackRestrictionObj
#print axioms stackEmptyCover
#print axioms stackLocal
#print axioms stackExtension
#print axioms stackRecovery
#print axioms stackEssentialImage
#print axioms restrictionCriterion
#print axioms pastedReverse
#print axioms pastedCriterion
#print axioms pastedUnitAt
#print axioms pastedCounitAt
#print axioms restrictionWhitehead
#print axioms restrictionForward
#print axioms restrictionReverse
#print axioms restrictionCoherent
#print axioms restrictionUnit
#print axioms restrictionCounitEquiv
#print axioms inverseComparisonAt
#print axioms restrictionUniversal
end KUOS.Architecture.DependentOriginationEtaV57
