import KUOS.Architecture.DependentOriginationEtaV147

/-! Transport calculus for the endpoints of site units and compositors.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV148Transfer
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
set_option maxHeartbeats 180000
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

section Move
universe a b c
variable {B : Type a} [Bicategory.{c,b} B] {X Y X' Y' : B}
  (s : X = X') (t' : Y = Y') {p q : X ⟶ Y}

def movePath (z : X ⟶ Y) : X' ⟶ Y' :=
  Eq.mp (congrArg₂ (fun A D : B => A ⟶ D) s t') z

#print axioms movePath

def moveCell (z : p ≅ q) : movePath s t' p ≅ movePath s t' q := by
  cases s
  cases t'
  exact z

#print axioms moveCell

theorem moveCompose {r : X ⟶ Y} (i : p ≅ q) (j : q ≅ r) :
    moveCell s t' (i ≪≫ j) = moveCell s t' i ≪≫ moveCell s t' j := by
  cases s
  cases t'
  rfl

#print axioms moveCompose

theorem moveInverse (i : p ≅ q) :
    moveCell s t' i.symm = (moveCell s t' i).symm := by
  cases s
  cases t'
  rfl

#print axioms moveInverse

theorem moveFaithful (i j : p ≅ q) :
    moveCell s t' i = moveCell s t' j ↔ i = j := by
  cases s
  cases t'
  exact Iff.rfl
#print axioms moveFaithful

theorem castTarget {A C D : Sort a} (x : A) (e : C = D) (y : C) :
    HEq x (Eq.mp e y) ↔ HEq x y := by
  cases e
  exact Iff.rfl

#print axioms castTarget

theorem castSource {A C D : Sort a} (x : A) (e : D = C) (y : C) :
    HEq x (Eq.mpr e y) ↔ HEq x y := by
  cases e
  exact Iff.rfl

#print axioms castSource

theorem moveHom (z : Bicategory.Equivalence X Y) (w' : Bicategory.Equivalence X' Y')
    (h : HEq z w') : movePath s t' z.hom = w'.hom := by
  cases s
  cases t'
  cases eq_of_heq h
  rfl

#print axioms moveHom

theorem moveInv (z : Bicategory.Equivalence X Y) (w' : Bicategory.Equivalence X' Y')
    (h : HEq z w') : movePath t' s z.inv = w'.inv := by
  cases s
  cases t'
  cases eq_of_heq h
  rfl

#print axioms moveInv

theorem moveBack (z : X ⟶ Y) : movePath s.symm t'.symm (movePath s t' z) = z := by
  cases s
  cases t'
  rfl

#print axioms moveBack

theorem movePair {Z Z' : B} (k : Z = Z') (z : X ⟶ Y) (w' : Y ⟶ Z) :
    movePath s k (z ≫ w') = movePath s t' z ≫ movePath t' k w' := by
  cases s
  cases t'
  cases k
  rfl

#print axioms movePair

theorem moveId : movePath s s (𝟙 X) = 𝟙 X' := by
  cases s
  rfl

#print axioms moveId

def compareAcross (z : X ⟶ Y) (w' : X' ⟶ Y') :
    (movePath s t' z ≅ w') ≃ (z ≅ movePath s.symm t'.symm w') := by
  cases s
  cases t'
  exact Equiv.refl _

#print axioms compareAcross

theorem transportTest (z : X ⟶ Y) (w' : X' ⟶ Y') :
    movePath s t' z = w' ↔ HEq z w' := by
  cases s
  cases t'
  exact ⟨fun h => heq_of_eq h, fun h => eq_of_heq h⟩

#print axioms transportTest

end Move

section Legs
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]
  {A B A' B' : Pseudofunctor X Y} {F G F' G' : Pseudofunctor Y Z}

theorem movePre (s : A = A') (u' : F = F') (v' : G = G') (q : F ⟶ G) :
    movePath (congrArg₂ (fun a f => Pseudofunctor.comp a f) s u')
      (congrArg₂ (fun a f => Pseudofunctor.comp a f) s v') (preLeg A q) =
    preLeg A' (movePath u' v' q) := by
  cases s
  cases u'
  cases v'
  rfl

#print axioms movePre

theorem movePost (s : A = A') (t' : B = B') (u' : F = F') (p : A ⟶ B) :
    movePath (congrArg₂ (fun a f => Pseudofunctor.comp a f) s u')
      (congrArg₂ (fun a f => Pseudofunctor.comp a f) t' u') (postLeg p F) =
    postLeg (movePath s t' p) F' := by
  cases s
  cases t'
  cases u'
  rfl

#print axioms movePost

def moveSwap (s : A = A') (t' : B = B') (u' : F = F') (v' : G = G')
    (p : A ⟶ B) (q : F ⟶ G) :
    (movePath (congrArg₂ (fun a f => Pseudofunctor.comp a f) s u')
      (congrArg₂ (fun a f => Pseudofunctor.comp a f) t' v') (early p q) ≅
      late (movePath s t' p) (movePath u' v' q)) := by
  cases s
  cases t'
  cases u'
  cases v'
  exact swapCell p q
#print axioms moveSwap

end Legs



section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

abbrev Change (A : GrothendieckTopology K) (B : GrothendieckTopology L)
    (Z : Type w) [Bicategory.{u,u} Z] :=
  {D : Pseudofunctor (Index K) (Index L) // compatible A B Z D}

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)



def rawComp :=
  postEquiv (postEquiv (baseSquare T S E hc g.val g.property) (pull J T E f.val f.property))
    (inverseRestriction J E (supply J E hc))

#print axioms rawComp

theorem sourceComp :
    (((trSite hc g).comp (restriction T E)).comp (pull J T E f.val f.property)).comp
      (inverseRestriction J E (supply J E hc)) =
      (trSite hc g).comp (trSite hc f) := by
  unfold trSite KUOS.Architecture.DependentOriginationEtaV143.transfer route
  simp only [pseudoAssocEq]

#print axioms sourceComp

theorem targetComp :
    ((route T S E g.val g.property).comp (pull J T E f.val f.property)).comp
      (inverseRestriction J E (supply J E hc)) = trSite hc (joinSites f g) := by
  change ((route T S E g.val g.property).comp (pull J T E f.val f.property)).comp
    (inverseRestriction J E (supply J E hc)) =
      ((restriction S E).comp (pull J S E (f.val.comp g.val)
        (compatibleComp J T S E f.val f.property g.val g.property))).comp
        (inverseRestriction J E (supply J E hc))
  rw [← pullComp J T S E f.val f.property g.val g.property]
  simp only [route,pseudoAssocEq]

#print axioms targetComp

theorem targetUnit :
    (restriction J E).comp (inverseRestriction J E (supply J E hc)) =
      trSite hc (stay J E) := by
  unfold trSite KUOS.Architecture.DependentOriginationEtaV143.transfer route stay
  simp only [pullId,rightIdentity]

#print axioms targetUnit

def unitComparison :=
  compareAcross (X := Pseudofunctor.id (Extensions J E)) rfl (targetUnit (J := J) hc)
    (unitEquivalence (completePresentation J E hc)).hom (unitLeaf hc J)

#print axioms unitComparison

def compComparison :=
  compareAcross (sourceComp hc f g) (targetComp hc f g) (rawComp hc f g).hom
    (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)

#print axioms compComparison

theorem unitRoundTrip :
    movePath (X := Pseudofunctor.id (Extensions J E)) rfl (targetUnit (J := J) hc)
      (movePath rfl (targetUnit (J := J) hc).symm (unitLeaf hc J)) = unitLeaf hc J :=
  moveBack rfl (targetUnit (J := J) hc).symm (unitLeaf hc J)

#print axioms unitRoundTrip

theorem compRoundTrip :
    movePath (sourceComp hc f g) (targetComp hc f g)
      (movePath (sourceComp hc f g).symm (targetComp hc f g).symm
        (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)) =
      KUOS.Architecture.DependentOriginationEtaV145.direct hc f g :=
  moveBack (sourceComp hc f g).symm (targetComp hc f g).symm _

#print axioms compRoundTrip

end Paths
end

end KUOS.Architecture.DependentOriginationEtaV148Transfer
