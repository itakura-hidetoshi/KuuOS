import KUOS.Architecture.DependentOriginationEtaV148
import KUOS.Architecture.DependentOriginationEtaV149
import KUOS.Architecture.DependentOriginationEtaV149Cells

/-! Comparison of concrete site transfers with the unit contractions and the exchange pentagon.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV150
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
set_option maxHeartbeats 95000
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

open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV149Cells

section Assembly
universe a b c
variable {X : Type a} [Bicategory.{c,b} X] {A B C D A' B' C' D' : X}

def reassociate {p : A ⟶ B} {q : B ⟶ C} {r : C ⟶ D}
    {p' : A' ⟶ B'} {q' : B' ⟶ C'} {r' : C' ⟶ D'}
    (x : Link p p') (y : Link q q') (z : Link r r') :
    Link ((p ≫ q) ≫ r) (p' ≫ q' ≫ r') :=
  linkChain (fixed (α_ p q r)) (linkPair x (linkPair y z))
#print axioms reassociate

def pairMoved {p : A ⟶ B} {q : C ⟶ D}
    (s : A = A') (t' : B = B') (u' : C = A') (v' : D = B') (j : Link p q) :
    move s t' p ≅ move u' v' q := by
  cases s
  cases t'
  cases u'
  cases v'
  exact realizeLink j
#print axioms pairMoved

def oneMoved {p : A ⟶ B} {q : A' ⟶ B'} (s : A = A') (t' : B = B') (j : Link p q) :
    move s t' p ≅ q := by
  cases s
  cases t'
  exact realizeLink j
#print axioms oneMoved

def identityLink (s : A = B) : Link (𝟙 A) (𝟙 B) :=
  ⟨⟨s⟩,⟨s⟩,eqToIso (moveId s)⟩
#print axioms identityLink

end Assembly

section Transport
universe a b
variable {C : Type a} [Category.{b} C]
  {P Q R S T P' Q' R' S' T' : C}

def along (p : P ≅ P') (q : Q ≅ Q') (e : P' ≅ Q') : P ≅ Q :=
  p ≪≫ e ≪≫ q.symm
#print axioms along

theorem acrossTriangle (p : P ≅ P') (q : Q ≅ Q') (a' : P' ≅ R) (b' : Q' ≅ R) :
    (along p q (a' ≪≫ b'.symm)).hom ≫ (q ≪≫ b').hom = (p ≪≫ a').hom := by
  simp [along, Category.assoc]
#print axioms acrossTriangle

theorem acrossPentagon (p : P ≅ P') (q : Q ≅ Q') (r : R ≅ R') (s : S ≅ S') (t' : T ≅ T')
    (a' : P' ≅ Q') (b' : Q' ≅ R') (c' : R' ≅ S') (d' : P' ≅ T') (e' : T' ≅ S')
    (h : a' ≪≫ b' ≪≫ c' = d' ≪≫ e') :
    (along p q a').hom ≫ (along q r b').hom ≫ (along r s c').hom =
    (along p t' d').hom ≫ (along t' s e').hom := by
  have m := congrArg (fun z : P' ≅ S' => p.hom ≫ z.hom ≫ s.inv) h
  simpa [along,Category.assoc] using m
#print axioms acrossPentagon

end Transport

section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)

def epsilon := (counitEquivalence (completePresentation J E hc)).hom
#print axioms epsilon

def baseLink :
    Link (firstLeg hc f) (preLeg (pEnd f) (epsilon (J := J) hc)) :=
  unshift (squareLink (pEnd f) (inverseRestriction J E (supply J E hc)) (restriction J E)
    (counitEquivalence (completePresentation J E hc)))
#print axioms baseLink

def innerLink :
    Link (secondLeg hc f) (preLeg (qEnd f) (epsilon (J := J) hc)) :=
  unshift (squareLink (qEnd f) (inverseRestriction J E (supply J E hc)) (restriction J E)
    (counitEquivalence (completePresentation J E hc)))
#print axioms innerLink

def outerLink :
    Link (thirdLeg hc f g) (postLeg (preLeg (qEnd g) (epsilon (J := T) hc)) (tailSite hc f)) :=
  linkPost (tailSite hc f) (innerLink hc g)
#print axioms outerLink

theorem directFamily :
    KUOS.Architecture.DependentOriginationEtaV145.direct (J := J) (T := T) (S := S) hc =
      fun (a : Change J T E) (b : Change T S E) =>
        (transferComp J T S E hc a.val a.property b.val b.property).hom := rfl
#print axioms directFamily

theorem unitFamily :
    unitLeaf (K := K) hc = fun A : GrothendieckTopology K => (transferUnit A E hc).hom := rfl
#print axioms unitFamily

def nameComp : Link (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)
    (transferComp J T S E hc f.val f.property g.val g.property).hom :=
  fixed (eqToIso (congrFun (congrFun (directFamily (J := J) (T := T) (S := S) hc) f) g))
#print axioms nameComp

def nameUnit : Link (unitLeaf hc J) (transferUnit J E hc).hom :=
  fixed (eqToIso (congrFun (unitFamily (K := K) hc) J))
#print axioms nameUnit

def directRaw :
    Link (transferComp J T S E hc f.val f.property g.val g.property).hom (rawComp hc f g).hom :=
  unshift ⟨⟨sourceComp hc f g⟩,⟨targetComp hc f g⟩,nativeComp hc f g⟩
#print axioms directRaw

def directPost :
    Link (transferComp J T S E hc f.val f.property g.val g.property).hom
      (postLeg (firstLeg hc g) (tailSite hc f)) :=
  linkChain (directRaw hc f g)
    (postTwice (firstLeg hc g) (pullSite f) (inverseRestriction J E (supply J E hc)))
#print axioms directPost

def projectionStrip :
    Link (transferComp J T S E hc f.val f.property g.val g.property).hom
      (postLeg (preLeg (pEnd g) (epsilon (J := T) hc)) (tailSite hc f)) :=
  linkChain (directPost hc f g) (linkPost (tailSite hc f) (baseLink hc g))
#print axioms projectionStrip


def directStrip :
    Link (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)
      (postLeg (preLeg (pEnd g) (epsilon (J := T) hc)) (tailSite hc f)) :=
  linkChain (nameComp hc f g) (projectionStrip hc f g)
#print axioms directStrip

theorem normalTr : trSite hc f =
    ((restriction T E).comp (pullSite f)).comp (inverseRestriction J E (supply J E hc)) := rfl
#print axioms normalTr


theorem normalStart : pStart hc f = (trSite hc f).comp (restriction J E) := rfl
#print axioms normalStart

theorem normalEnd : pEnd f = (restriction T E).comp (pullSite f) := rfl
#print axioms normalEnd

theorem normalTail : tailSite hc f = (pullSite f).comp (inverseRestriction J E (supply J E hc)) := rfl
#print axioms normalTail

theorem normalQ : qStart hc f = (tailSite hc f).comp (restriction J E) := rfl
#print axioms normalQ

theorem normalLast : lastStart hc f g = (qStart hc g).comp (tailSite hc f) := rfl
#print axioms normalLast

theorem normalAfter : lastEnd hc f g = (pullSite g).comp (tailSite hc f) := rfl
#print axioms normalAfter

theorem normalPull : qEnd f = pullSite f := rfl
#print axioms normalPull

def rawUnitLink :
    Link (transferUnit J E hc).hom (unitEquivalence (completePresentation J E hc)).hom :=
  unshift ⟨⟨rfl⟩,⟨targetUnit (J := J) hc⟩,nativeUnit (J := J) hc⟩
#print axioms rawUnitLink

def unitLink :
    Link (unitLeaf hc J) (unitEquivalence (completePresentation J E hc)).hom :=
  linkChain (nameUnit (J := J) hc) (rawUnitLink (J := J) hc)
#print axioms unitLink

theorem stayRoute : pEnd (stay J E) = restriction J E := by
  unfold pEnd route stay
  simp only [pullId,rightIdentity]
#print axioms stayRoute

theorem stayTail : tailSite hc (stay J E) = inverseRestriction J E (supply J E hc) := by
  unfold tailSite stay
  simp only [pullId,leftIdentityEq]
#print axioms stayTail

theorem routeTail : trSite hc f = (restriction T E).comp (tailSite hc f) :=
  pseudoAssocEq _ _ _
#print axioms routeTail

def forwardStart :
    Link (postLeg (unitLeaf hc T) (trSite hc f))
      (postLeg (KUOS.Architecture.DependentOriginationEtaV25.forwardUnit
        (completePresentation T E hc)) (tailSite hc f)) :=
  linkChain (changePost (q' := 𝟙 _) (routeTail hc f) (unitLeaf hc T))
    (linkChain (unshift (postTwice (unitLeaf hc T) (restriction T E) (tailSite hc f)))
      (linkPost (tailSite hc f) (linkChain (linkPost (restriction T E) (unitLink (J := T) hc))
        (firstUnitLink (completePresentation T E hc)))))
#print axioms forwardStart

def forwardEnd :
    Link (transferComp J T T E hc f.val f.property (stay T E).val (stay T E).property).hom
      (postLeg (KUOS.Architecture.DependentOriginationEtaV25.forwardCounit
        (completePresentation T E hc)) (tailSite hc f)) :=
  linkChain (projectionStrip hc f (stay T E)) (linkPost (tailSite hc f)
    (linkChain (changePre (p' := 𝟙 _) (stayRoute (J := T) (E := E)) (epsilon (J := T) hc))
      (firstCounitLink (completePresentation T E hc))))
#print axioms forwardEnd

def forwardDone :
    Link (front hc f (stay T E) (unitLeaf hc T)) (𝟙 (trSite hc f)) := by
  let P := completePresentation T E hc
  let U := tailSite hc f
  exact linkChain (linkPair (forwardStart hc f) (forwardEnd hc f))
    (linkChain (unshift (postPair U (KUOS.Architecture.DependentOriginationEtaV25.forwardUnit P)
        (KUOS.Architecture.DependentOriginationEtaV25.forwardCounit P)))
      (linkChain (fixed (forwardSiteCell hc f ≪≫ StrongTransPostcomposition.identityIso (restriction T E) U))
        (identityLink (routeTail hc f).symm)))
#print axioms forwardDone

def reverseStart :=
  linkChain (linkPre (trSite hc g) (unitLink (J := T) hc))
    (linkChain (unshift (preTwice (pEnd g) (inverseRestriction T E (supply T E hc))
      (KUOS.Architecture.DependentOriginationEtaV25.actualUnit (completePresentation T E hc))))
      (linkPre (pEnd g) (secondUnitLink (completePresentation T E hc))))
#print axioms reverseStart

def reverseEnd :=
  linkChain (projectionStrip hc (stay T E) g)
    (linkChain (changePost (q' := 𝟙 _) (stayTail (J := T) hc) (preLeg (pEnd g) (epsilon (J := T) hc)))
      (linkChain (unshift (mixed (pEnd g) (epsilon (J := T) hc)
          (inverseRestriction T E (supply T E hc))))
        (linkPre (pEnd g) (secondCounitLink (completePresentation T E hc)))))
#print axioms reverseEnd

def reverseDone :
    Link (back hc (stay T E) g (unitLeaf hc T)) (𝟙 (trSite hc g)) :=
  linkChain (linkPair (reverseStart hc g) (reverseEnd hc g)) (fixed (reverseSiteCell hc g))
#print axioms reverseDone

def shortL :
    Link (shortLeft hc f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) :=
  linkChain (linkPair (linkPre (trSite hc g) (forwardDone hc f))
    (by
      have z : ∀ a : Change J T E, a = f →
          Link (KUOS.Architecture.DependentOriginationEtaV145.direct hc a g)
            (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) := by
        rintro a rfl
        exact keep _
      exact linkChain (unshift (nameComp hc (joinSites f (stay T E)) g)) (z _ (joinRight f))))
    (fixed (λ_ (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)))
#print axioms shortL

def shortR :
    Link (shortRight hc f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) :=
  linkChain (linkPair (linkPost (trSite hc f) (reverseDone hc g))
    (by
      have z : ∀ a : Change T S E, a = g →
          Link (KUOS.Architecture.DependentOriginationEtaV145.direct hc f a)
            (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) := by
        rintro a rfl
        exact keep _
      exact linkChain (unshift (nameComp hc f (joinSites (stay T E) g))) (z _ (joinLeft g))))
    (fixed (Bicategory.whiskerRightIso (StrongTransPostcomposition.identityIso
      (trSite hc g) (trSite hc f)) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) ≪≫
      (λ_ (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g))))
#print axioms shortR

def actualL : insertLeft hc f g ≅ KUOS.Architecture.DependentOriginationEtaV145.direct hc f g :=
  bridgeLeft hc f g ≪≫ oneMoved (by simp only [leftIdentityEq]) (by simp only [joinRight]) (shortL hc f g)
#print axioms actualL

def actualR : insertRight hc f g ≅ KUOS.Architecture.DependentOriginationEtaV145.direct hc f g :=
  bridgeRight hc f g ≪≫ oneMoved (by simp only [rightIdentity]) (by simp only [joinLeft]) (shortR hc f g)
#print axioms actualR

def compareLeft : insertLeft hc f g ≅ modelLeft hc f g :=
  actualL hc f g ≪≫ (modelL hc f g).symm
#print axioms compareLeft

def compareRight : insertRight hc f g ≅ modelRight hc f g :=
  actualR hc f g ≪≫ (modelR hc f g).symm
#print axioms compareRight

section Atoms
set_option linter.unusedSimpArgs false

def atom00 :=
  sameStrip (beforeStrip (trSite hc i) (beforeStrip (trSite hc h) (directStrip hc f g)))
    (beforeStrip (pStart hc i) (beforeStrip (qStart hc h) (outerLink hc f g)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    rfl
#print axioms atom00

def atom01 :=
  sameStrip (beforeStrip (trSite hc i) (projectionStrip hc (joinSites f g) h))
    (beforeStrip (pStart hc i) (linkPost (lastEnd hc f g) (innerLink hc h)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom01

def atom02 :=
  sameStrip (projectionStrip hc (joinSites (joinSites f g) h) i)
    (linkPost ((qEnd h).comp (lastEnd hc f g)) (baseLink hc i))
    rfl
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom02

def atom10 :=
  sameStrip (beforeStrip (trSite hc i) (afterStrip (trSite hc f) (directStrip hc g h)))
    (beforeStrip (pStart hc i) (linkPost (lastStart hc f g) (innerLink hc h)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom10

def atom11 :=
  sameStrip (beforeStrip (trSite hc i) (projectionStrip hc f (joinSites g h)))
    (beforeStrip (pStart hc i) (beforeStrip (qEnd h) (outerLink hc f g)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    rfl
#print axioms atom11

def atom12 :=
  sameStrip (projectionStrip hc (joinSites f (joinSites g h)) i)
    (linkPost ((qEnd h).comp (lastEnd hc f g)) (baseLink hc i))
    rfl
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom12

def atom20 :=
  sameStrip (afterStrip (trSite hc f) (beforeStrip (trSite hc i) (directStrip hc g h)))
    (beforeStrip (pStart hc i) (linkPost (lastStart hc f g) (innerLink hc h)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom20

def atom21 :=
  sameStrip (afterStrip (trSite hc f) (projectionStrip hc (joinSites g h) i))
    (linkPost ((qEnd h).comp (lastStart hc f g)) (baseLink hc i))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom21

def atom22 :=
  sameStrip (projectionStrip hc f (joinSites (joinSites g h) i))
    (beforeStrip (pEnd i) (beforeStrip (qEnd h) (outerLink hc f g)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    rfl
#print axioms atom22

def atom30 :=
  sameStrip (afterStrip (trSite hc f) (afterStrip (trSite hc g) (directStrip hc h i)))
    (linkPost ((qStart hc h).comp (lastStart hc f g)) (baseLink hc i))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom30

def atom31 :=
  sameStrip (afterStrip (trSite hc f) (projectionStrip hc g (joinSites h i)))
    (beforeStrip (pEnd i) (linkPost (lastStart hc f g) (innerLink hc h)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom31

def atom32 :=
  sameStrip (projectionStrip hc f (joinSites g (joinSites h i)))
    (beforeStrip (pEnd i) (beforeStrip (qEnd h) (outerLink hc f g)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    rfl
#print axioms atom32

def atom40 :=
  sameStrip (beforeStrip ((trSite hc i).comp (trSite hc h)) (directStrip hc f g))
    (beforeStrip (pStart hc i) (beforeStrip (qStart hc h) (outerLink hc f g)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    rfl
#print axioms atom40

def atom41 :=
  sameStrip (afterStrip (trSite hc (joinSites f g)) (directStrip hc h i))
    (linkPost ((qStart hc h).comp (lastEnd hc f g)) (baseLink hc i))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom41

def atom42 :=
  sameStrip (projectionStrip hc (joinSites f g) (joinSites h i))
    (beforeStrip (pEnd i) (linkPost (lastEnd hc f g) (innerLink hc h)))
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
    (by simp only [normalStart, normalLast, normalAfter, normalQ, normalEnd, normalTr, normalTail, normalPull, pullJoin, pseudoAssocEq])
#print axioms atom42

end Atoms

def connectZero : Link (shortZero hc f g h i)
    (late (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g))) :=
  linkPair (linkChain (prePair (trSite hc i) (preLeg (trSite hc h) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)) (transferComp J S R E hc (joinSites f g).val (joinSites f g).property h.val h.property).hom)
      (linkChain (linkPair (atom00 hc f g h i) (atom01 hc f g h i))
        (unshift (prePair (pStart hc i) (preLeg (qStart hc h) (thirdLeg hc f g)) (postLeg (secondLeg hc h) (lastEnd hc f g))))))
    (atom02 hc f g h i)
#print axioms connectZero

def actualZero : path0 hc f g h i ≅ modelZero hc f g h i :=
  bridgeZero hc f g h i ≪≫
    pairMoved rfl (by simp only [joinAssoc])
      (startEq hc f g h i) (endEq hc f g h i) (connectZero hc f g h i)
#print axioms actualZero

def connectOne : Link (shortOne hc f g h i)
    (late (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g))) :=
  linkPair (linkChain (prePair (trSite hc i) (postLeg (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h) (trSite hc f)) (transferComp J T R E hc f.val f.property (joinSites g h).val (joinSites g h).property).hom)
      (linkChain (linkPair (atom10 hc f g h i) (atom11 hc f g h i))
        (unshift (prePair (pStart hc i) (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g))))))
    (atom12 hc f g h i)
#print axioms connectOne

def actualOne : path1 hc f g h i ≅ modelOne hc f g h i :=
  bridgeOne hc f g h i ≪≫
    pairMoved (by simp only [pseudoAssocEq]) (by simp only [joinAssoc])
      (startEq hc f g h i) (endEq hc f g h i) (connectOne hc f g h i)
#print axioms actualOne

def connectTwo : Link (shortTwo hc f g h i)
    (middle (firstLeg hc i)
  (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g))) :=
  linkChain (linkPair (postPair (trSite hc f)
        (preLeg (trSite hc i) (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h)) (transferComp T R V E hc (joinSites g h).val (joinSites g h).property i.val i.property).hom) (keep (transferComp J T V E hc f.val f.property (joinSites (joinSites g h) i).val (joinSites (joinSites g h) i).property).hom))
      (reassociate (atom20 hc f g h i) (atom21 hc f g h i) (atom22 hc f g h i))
#print axioms connectTwo

def actualTwo : path2 hc f g h i ≅ modelTwo hc f g h i :=
  bridgeTwo hc f g h i ≪≫
    pairMoved (by simp only [pseudoAssocEq]) (by simp only [joinAssoc])
      (startEq hc f g h i) (endEq hc f g h i) (connectTwo hc f g h i)
#print axioms actualTwo

def connectThree : Link (shortThree hc f g h i)
    (early (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g))) :=
  linkChain (linkPair (postPair (trSite hc f)
        (postLeg (KUOS.Architecture.DependentOriginationEtaV145.direct hc h i) (trSite hc g)) (transferComp T S V E hc g.val g.property (joinSites h i).val (joinSites h i).property).hom) (keep (transferComp J T V E hc f.val f.property (joinSites g (joinSites h i)).val (joinSites g (joinSites h i)).property).hom))
      (linkChain (reassociate (atom30 hc f g h i) (atom31 hc f g h i) (atom32 hc f g h i))
        (linkPair (keep (postLeg (firstLeg hc i) ((qStart hc h).comp (lastStart hc f g))))
          (unshift (prePair (pEnd i) (postLeg (secondLeg hc h) (lastStart hc f g))
            (preLeg (qEnd h) (thirdLeg hc f g))))))
#print axioms connectThree

def actualThree : path3 hc f g h i ≅ modelThree hc f g h i :=
  bridgeThree hc f g h i ≪≫
    pairMoved (by simp only [pseudoAssocEq]) rfl
      (startEq hc f g h i) (endEq hc f g h i) (connectThree hc f g h i)
#print axioms actualThree

def connectFour : Link (shortFour hc f g h i)
    (early (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g))) :=
  linkChain (linkPair (atom40 hc f g h i) (linkPair (atom41 hc f g h i) (atom42 hc f g h i)))
      (fixed (firstSwap (firstLeg hc i) (preLeg (qStart hc h) (thirdLeg hc f g))
        (postLeg (secondLeg hc h) (lastEnd hc f g))).symm)
#print axioms connectFour

def actualFour : path4 hc f g h i ≅ modelFour hc f g h i :=
  bridgeFour hc f g h i ≪≫
    pairMoved (by simp only [pseudoAssocEq]) (by simp only [joinAssoc])
      (startEq hc f g h i) (endEq hc f g h i) (connectFour hc f g h i)
#print axioms actualFour

def transported32 : path3 hc f g h i ≅ path2 hc f g h i :=
  along (actualThree hc f g h i) (actualTwo hc f g h i) (a32 hc f g h i)
#print axioms transported32

def transported21 : path2 hc f g h i ≅ path1 hc f g h i :=
  along (actualTwo hc f g h i) (actualOne hc f g h i) (a21 hc f g h i)
#print axioms transported21

def transported10 : path1 hc f g h i ≅ path0 hc f g h i :=
  along (actualOne hc f g h i) (actualZero hc f g h i) (a10 hc f g h i)
#print axioms transported10

def transported34 : path3 hc f g h i ≅ path4 hc f g h i :=
  along (actualThree hc f g h i) (actualFour hc f g h i) (a34 hc f g h i)
#print axioms transported34

def transported40 : path4 hc f g h i ≅ path0 hc f g h i :=
  along (actualFour hc f g h i) (actualZero hc f g h i) (a40 hc f g h i)
#print axioms transported40

def triangleLaw : Prop :=
    (along (compareLeft hc f g) (compareRight hc f g)
      (modelL hc f g ≪≫ (modelR hc f g).symm)).hom ≫
        (compareRight hc f g ≪≫ modelR hc f g).hom =
        (compareLeft hc f g ≪≫ modelL hc f g).hom
#print axioms triangleLaw

theorem actualTriangle : triangleLaw hc f g :=
  acrossTriangle (compareLeft hc f g) (compareRight hc f g) (modelL hc f g) (modelR hc f g)
#print axioms actualTriangle

def pentagonLaw : Prop :=
    (transported32 hc f g h i).hom ≫ (transported21 hc f g h i).hom ≫
      (transported10 hc f g h i).hom =
    (transported34 hc f g h i).hom ≫ (transported40 hc f g h i).hom
#print axioms pentagonLaw

theorem actualPentagon : pentagonLaw hc f g h i :=
  acrossPentagon (actualThree hc f g h i) (actualTwo hc f g h i) (actualOne hc f g h i) (actualZero hc f g h i) (actualFour hc f g h i)
    (a32 hc f g h i) (a21 hc f g h i) (a10 hc f g h i) (a34 hc f g h i) (a40 hc f g h i)
    (alignedPentagon hc f g h i)
#print axioms actualPentagon

theorem coherentSiteChange (P : Pseudofunctor (Index L) E) :
    triangleLaw hc f g ∧ pentagonLaw hc f g h i ∧
    (admissible P T ↔ ∃ A : Extensions T E, Nonempty (Bicategory.Equivalence
      ((generators T (constructed T)).comp A.val) P)) ∧
    (admissible P T → ∃ B : Extensions J E, Nonempty (Bicategory.Equivalence
      ((generators J (constructed J)).comp B.val) (f.val.comp P))) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc f).comp (restriction J E))
      (route J T E f.val f.property)) ∧
    Nonempty (Bicategory.Equivalence (Pseudofunctor.id (Extensions J E))
      (trSite hc (stay J E))) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc g).comp (trSite hc f))
      (trSite hc (joinSites f g))) :=
  ⟨actualTriangle hc f g,actualPentagon hc f g h i,universalChange hc f g P⟩
#print axioms coherentSiteChange

end Paths
end
end KUOS.Architecture.DependentOriginationEtaV150
