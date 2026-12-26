import KUOS.Architecture.DependentOriginationEtaV148Transfer

/-! Site transfer: recovering the native equivalences across endpoint transport.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV149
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
open KUOS.Architecture.DependentOriginationEtaV25 (forwardModification reverseModification)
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
set_option maxHeartbeats 220000
noncomputable section
universe u w v t l
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)

open KUOS.Architecture.DependentOriginationEtaV55 (changeLegs interchange)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry compositeCriterion)
open KUOS.Architecture.DependentOriginationEtaV117 (admRestriction admCriterion admLift admExtension stackNerveOf)
open KUOS.Architecture.DependentOriginationEtaV52 (evaluate evaluationSquareAt evaluationSquare evaluationEquivalence repEvaluation)
open KUOS.Architecture.DependentOriginationEtaV53 (extensionUnit)

open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV127 (allStackWeights)
open KUOS.Architecture.DependentOriginationEtaV66 (catWeights)


open KUOS.Architecture.DependentOriginationEtaV5 (pseudoAssocEq)
open KUOS.Architecture.DependentOriginationEtaV59 (comparisonSquare)
open KUOS.Architecture.DependentOriginationEtaV65 (includeFull includeLocal includeCriterionIff)
open KUOS.Architecture.DependentOriginationEtaV114 (intermediateDescent)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions AdmissibleOnly restriction
  recoverContext extendContext presentation inverseRestriction universalCriterion
  restrictionLocal rawAdmissible)


open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV59 (precomposeEquivalence rightIdentity)
open KUOS.Architecture.DependentOriginationEtaV62 (leftIdentityEq)
open KUOS.Architecture.DependentOriginationEtaV63 (restrictedPull restrictedComp restrictedId)

open KUOS.Architecture.DependentOriginationEtaV143

open KUOS.Architecture.DependentOriginationEtaV144 (liftedIso liftedMap)
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146

open KUOS.Architecture.DependentOriginationEtaV147

open KUOS.Architecture.DependentOriginationEtaV148Transfer

section Cast
universe a
theorem unitCast {A B C : Sort a} (e : C = B) (d : B = A) (x : A) :
    HEq x (id (id (Eq.mpr e (Eq.mpr d x)))) := by
  cases e
  cases d
  rfl
#print axioms unitCast

theorem compCast {A B C D : Sort a} (e : D = C) (d : C = B) (k : A = B) (x : A) :
    HEq x (id (id (Eq.mpr e (Eq.mpr d (Eq.mp k x))))) := by
  cases e
  cases d
  cases k
  rfl
#print axioms compCast
end Cast

section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)

theorem unitTransport :
    HEq (unitEquivalence (completePresentation J E hc)) (transferUnit J E hc) := by
  delta transferUnit
  exact unitCast _ _ _
#print axioms unitTransport

theorem compTransport :
    HEq (rawComp hc f g) (transferComp J T S E hc f.val f.property g.val g.property) := by
  delta transferComp rawComp
  exact compCast _ _ _ _
#print axioms compTransport

theorem unitForward :
    movePath (X := Pseudofunctor.id (Extensions J E)) rfl (targetUnit (J := J) hc)
      (unitEquivalence (completePresentation J E hc)).hom = unitLeaf hc J :=
  moveHom rfl (targetUnit (J := J) hc) (unitEquivalence (completePresentation J E hc))
    (transferUnit J E hc) (unitTransport (J := J) hc)
#print axioms unitForward

theorem compForward :
    movePath (sourceComp hc f g) (targetComp hc f g) (rawComp hc f g).hom =
      KUOS.Architecture.DependentOriginationEtaV145.direct hc f g :=
  moveHom (sourceComp hc f g) (targetComp hc f g) (rawComp hc f g)
    (transferComp J T S E hc f.val f.property g.val g.property) (compTransport hc f g)
#print axioms compForward

theorem unitBackward :
    movePath (Y := Pseudofunctor.id (Extensions J E)) (targetUnit (J := J) hc) rfl
      (unitEquivalence (completePresentation J E hc)).inv = (transferUnit J E hc).inv :=
  moveInv rfl (targetUnit (J := J) hc) (unitEquivalence (completePresentation J E hc))
    (transferUnit J E hc) (unitTransport (J := J) hc)
#print axioms unitBackward

theorem compBackward :
    movePath (targetComp hc f g) (sourceComp hc f g) (rawComp hc f g).inv =
      (transferComp J T S E hc f.val f.property g.val g.property).inv :=
  moveInv (sourceComp hc f g) (targetComp hc f g) (rawComp hc f g)
    (transferComp J T S E hc f.val f.property g.val g.property) (compTransport hc f g)
#print axioms compBackward

def nativeUnit := (unitComparison (J := J) hc) (eqToIso (unitForward (J := J) hc))
#print axioms nativeUnit

def nativeComp := (compComparison hc f g) (eqToIso (compForward hc f g))
#print axioms nativeComp

end Paths
end
end KUOS.Architecture.DependentOriginationEtaV149
