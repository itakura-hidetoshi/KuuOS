import KUOS.Architecture.DependentOriginationEtaV148
import KUOS.Architecture.DependentOriginationEtaV149
import KUOS.Architecture.DependentOriginationEtaV149Cells

/-! Comparison of the original contractions with the single-bracketing exchange diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV150Seven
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
set_option maxHeartbeats 3000000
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
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV25 (actualUnit actualCounit forwardUnit forwardCounit reverseCounit)

section General
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]

def relocated {A B A' B' : X} (s : A = A') (t' : B = B') (p : A ⟶ B) :
    Link p (move s t' p) := by
  cases s
  cases t'
  exact keep _

def identityLink {A B : X} (s : A = B) : Link (𝟙 A) (𝟙 B) := by
  cases s
  exact keep _

def joinThree {A B C D A' B' C' D' : X}
    {p : A ⟶ B} {q : B ⟶ C} {r : C ⟶ D}
    {p' : A' ⟶ B'} {q' : B' ⟶ C'} {r' : C' ⟶ D'}
    (x : Link p p') (y : Link q q') (z : Link r r') :
    Link (p ≫ q ≫ r) (p' ≫ q' ≫ r') :=
  linkPair x (linkPair y z)

variable {A B C : Pseudofunctor X Y} {F G H : Pseudofunctor Y Z}

def prep (U : Pseudofunctor X Y) (p : F ⟶ G) (q : G ⟶ H)
    {T : Pseudofunctor X Z} (d' : U.comp H ⟶ T) :
    Link (preLeg U (p ≫ q) ≫ d') (preLeg U p ≫ preLeg U q ≫ d') :=
  linkChain (linkPair (prePair U p q) (keep d')) (fixed (α_ _ _ _))

def postp (U : Pseudofunctor Y Z) (p : A ⟶ B) (q : B ⟶ C)
    {T : Pseudofunctor X Z} (d' : C.comp U ⟶ T) :
    Link (postLeg (p ≫ q) U ≫ d') (postLeg p U ≫ postLeg q U ≫ d') :=
  linkChain (linkPair (postPair U p q) (keep d')) (fixed (α_ _ _ _))

def reorder (p : A ⟶ B) (q : F ⟶ G) {T : Pseudofunctor X Z} (z : B.comp G ⟶ T) :
    Link (preLeg A q ≫ postLeg p G ≫ z) (postLeg p F ≫ preLeg B q ≫ z) :=
  fixed ((α_ _ _ _).symm ≪≫ Bicategory.whiskerRightIso (swapCell p q).symm z ≪≫ (α_ _ _ _))

def pastedPre (U : Pseudofunctor X Y) (p : F ⟶ G) (q : G ⟶ H)
    {T : Pseudofunctor X Z} (d' : T ⟶ U.comp F) :
    Link (d' ≫ preLeg U (p ≫ q)) (d' ≫ preLeg U p ≫ preLeg U q) :=
  linkPair (keep d') (prePair U p q)

def byEndpoint {A' B' : X} {U V : X} (s : A' = U) (d : B' = V)
    (p : A' ⟶ B') (q : U ⟶ V) (v' : movePath s d p = q) : Link p q :=
  ⟨⟨s⟩,⟨d⟩,eqToIso v'⟩

def joinBridge {A B C D : X} {p : A ⟶ B} {q : C ⟶ D}
    (s : C = A) (d' : D = B) (j : p ≅ move s d' q) : Link p q :=
  linkChain (fixed j) (unshift (relocated s d' q))

end General

section Conjugation
universe a' b'
variable {C : Type a'} [Category.{b'} C] {A B D F G A' B' D' F' G' : C}

def viaCell (i : A ≅ A') (j : B ≅ B') (x : A' ≅ B') : A ≅ B :=
  i ≪≫ x ≪≫ j.symm

theorem viaComp (i : A ≅ A') (j : B ≅ B') (k : D ≅ D')
    (x : A' ≅ B') (y : B' ≅ D') :
    viaCell i j x ≪≫ viaCell j k y = viaCell i k (x ≪≫ y) := by
  apply Iso.ext
  simp [viaCell]

theorem viaFive (i : A ≅ A') (j : B ≅ B') (k : D ≅ D') (l : F ≅ F') (m : G ≅ G')
    (x : A' ≅ B') (y : B' ≅ D') (z : D' ≅ F') (r : A' ≅ G') (s : G' ≅ F')
    (eq : x ≪≫ y ≪≫ z = r ≪≫ s) :
    viaCell i j x ≪≫ viaCell j k y ≪≫ viaCell k l z =
      viaCell i m r ≪≫ viaCell m l s := by
  simp only [viaComp,eq]

theorem viaTwo (i : A ≅ A') (j : B ≅ B') (x : A' ≅ D) (y : B' ≅ D) :
    viaCell i j (x ≪≫ y.symm) ≪≫ (j ≪≫ y) = i ≪≫ x := by
  apply Iso.ext
  simp [viaCell]

end Conjugation




section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)





def bin := KUOS.Architecture.DependentOriginationEtaV145.direct hc f g
def rt := route J T E f.val f.property
def eps (A : GrothendieckTopology K) := (counitEquivalence (completePresentation A E hc)).hom

def squareStep :
    Link (baseSquare J T E hc f.val f.property).hom
      (preLeg (rt f) (eps hc J)) :=
  unshift (squareLink (rt f) (inverseRestriction J E (supply J E hc)) (restriction J E) (counitEquivalence (completePresentation J E hc)))

def strip :
    Link (bin hc f g) (postLeg (preLeg (rt g) (eps hc T)) (tailSite hc f)) :=
  linkChain (unshift (byEndpoint (sourceComp hc f g) (targetComp hc f g)
      (rawComp hc f g).hom (bin hc f g) (compForward hc f g)))
    (linkChain (postTwice (baseSquare T S E hc g.val g.property).hom (pullSite f)
      (inverseRestriction J E (supply J E hc)))
      (linkPost (tailSite hc f) (squareStep hc g)))

def stripQ :
    Link (secondLeg hc h) (preLeg (pullSite h) (eps hc S)) :=
  unshift (squareLink (pullSite h) (inverseRestriction S E (supply S E hc)) (restriction S E) (counitEquivalence (completePresentation S E hc)))

def stripR :
    Link (thirdLeg hc f g) (postLeg (preLeg (pullSite g) (eps hc T)) (tailSite hc f)) :=
  linkPost (tailSite hc f) (stripQ hc g)

def stripUnit (A : GrothendieckTopology K) :
    Link (unitLeaf hc A) (actualUnit (completePresentation A E hc)) :=
  unshift (byEndpoint rfl (targetUnit (J := A) hc)
    (unitEquivalence (completePresentation A E hc)).hom (unitLeaf hc A) (unitForward (J := A) hc))

def changeBin {f' : Change J T E} {g' : Change T S E} (s : f = f') (t' : g = g') :
    Link (bin hc f g) (bin hc f' g') := by
  cases s
  cases t'
  exact keep _

def leftInner :
    Link (front hc f (stay T E) (unitLeaf hc T)) (leaf hc f) := by
  let P := completePresentation T E hc
  let U := tailSite hc f
  let D := restriction T E
  have u : Link (postLeg (unitLeaf hc T) (trSite hc f)) (postLeg (forwardUnit P) U) :=
    linkChain (changePost (pseudoAssocEq D (pullSite f) (inverseRestriction J E (supply J E hc)))
      (unitLeaf hc T)) (linkChain (unshift (postTwice (unitLeaf hc T) D U))
        (linkPost U (linkChain (linkPost D (stripUnit hc T)) (firstUnitLink P))))
  have e : rt (stay T E) = D := by
    unfold rt route stay
    rw [pullId,rightIdentity]
  have v : Link (bin hc f (stay T E)) (postLeg (forwardCounit P) U) :=
    linkChain (strip hc f (stay T E))
      (linkPost U (linkChain (changePre e (eps hc T)) (firstCounitLink P)))
  exact linkChain (linkPair u v)
    (linkChain (unshift (postPair U (forwardUnit P) (forwardCounit P)))
      (linkChain (fixed (forwardSiteCell hc f ≪≫ StrongTransPostcomposition.identityIso D U))
        (identityLink (pseudoAssocEq D (pullSite f) (inverseRestriction J E (supply J E hc))).symm)))

def rightInner :
    Link (back hc (stay T E) g (unitLeaf hc T)) (leaf hc g) := by
  let P := completePresentation T E hc
  let U := rt g
  let D := inverseRestriction T E (supply T E hc)
  let j := KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleUnitV5_53.UnitPrecomposition.strongTrans
    D (actualUnit P)
  have u : Link (preLeg (trSite hc g) (unitLeaf hc T)) (preLeg U j) :=
    linkChain (linkPre (trSite hc g) (stripUnit hc T))
      (linkChain (unshift (preTwice U D (actualUnit P))) (linkPre U (secondUnitLink P)))
  have e : tailSite hc (stay T E) = D := by
    unfold tailSite stay
    rw [pullId,leftIdentityEq]
  have v : Link (bin hc (stay T E) g) (preLeg U (reverseCounit P)) :=
    linkChain (strip hc (stay T E) g)
      (linkChain (changePost e (preLeg U (eps hc T)))
        (linkChain (unshift (mixed U (eps hc T) D)) (linkPre U (secondCounitLink P))))
  exact linkChain (linkPair u v)
    (linkChain (unshift (prePair U j (reverseCounit P))) (fixed (reverseSiteCell hc g)))


def isoLeft : insertLeft hc f g ≅ modelLeft hc f g :=
  realizeLink (linkChain (joinBridge (q := shortLeft hc f g)
    (by simp only [leftIdentityEq]) (by simp only [joinRight]) (bridgeLeft hc f g))
    (linkChain (linkPair (linkPre (trSite hc g) (leftInner hc f))
      (changeBin hc (joinSites f (stay T E)) g (joinRight f) (Eq.refl g)))
      (fixed ((λ_ (bin hc f g)) ≪≫ (modelL hc f g).symm))))

def isoRight : insertRight hc f g ≅ modelRight hc f g :=
  realizeLink (linkChain (joinBridge (q := shortRight hc f g)
    (by simp only [rightIdentity]) (by simp only [joinLeft]) (bridgeRight hc f g))
    (linkChain (linkPair (linkPost (trSite hc f) (rightInner hc g))
      (changeBin hc f (joinSites (stay T E) g) (Eq.refl f) (joinLeft g)))
      (fixed (Bicategory.whiskerRightIso
        (StrongTransPostcomposition.identityIso (trSite hc g) (trSite hc f)) (bin hc f g) ≪≫
        (λ_ (bin hc f g)) ≪≫ (modelR hc f g).symm))))

theorem unitDiagram :
    viaCell (isoLeft hc f g) (isoRight hc f g) (modelL hc f g ≪≫ (modelR hc f g).symm) ≪≫
      (isoRight hc f g ≪≫ modelR hc f g) = isoLeft hc f g ≪≫ modelL hc f g :=
  viaTwo _ _ _ _

theorem rtEq : rt f = (restriction T E).comp (pullSite f) := rfl
theorem trEq : trSite hc f = (rt f).comp (inverseRestriction J E (supply J E hc)) := rfl
theorem tailEq : tailSite hc f = (pullSite f).comp (inverseRestriction J E (supply J E hc)) := rfl
theorem peEq : pEnd i = rt i := rfl
theorem qsEq : qStart hc h = (tailSite hc h).comp (restriction S E) := rfl
theorem qeEq : qEnd h = pullSite h := rfl
theorem lsEq : lastStart hc f g = (qStart hc g).comp (tailSite hc f) := rfl
theorem leEq : lastEnd hc f g = (pullSite g).comp (tailSite hc f) := rfl

local macro "normalizeSites" : tactic =>
  `(tactic| first | rfl | simp only [pStart,peEq,qsEq,qeEq,lsEq,leEq,trEq,tailEq,rtEq,pullJoin,pseudoAssocEq])

def flatZero : Link (shortZero hc f g h i) (late (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g))) :=
  linkChain (prep (trSite hc i) (preLeg (trSite hc h) (bin hc f g)) (bin hc (joinSites f g) h) (bin hc (joinSites (joinSites f g) h) i))
    (linkChain (joinThree
      (sameStrip (beforeStrip (trSite hc i) (beforeStrip (trSite hc h) (strip hc f g)))
        (beforeStrip (pStart hc i) (beforeStrip (qStart hc h) (stripR hc f g))) (by normalizeSites) (by normalizeSites))
      (sameStrip (beforeStrip (trSite hc i) (strip hc (joinSites f g) h))
        (beforeStrip (pStart hc i) (linkPost (lastEnd hc f g) (stripQ hc h))) (by normalizeSites) (by normalizeSites))
      (sameStrip (strip hc (joinSites (joinSites f g) h) i)
        (linkPost ((qEnd h).comp (lastEnd hc f g)) (squareStep hc i)) (by normalizeSites) (by normalizeSites)))
      (unshift (prep (pStart hc i) (preLeg (qStart hc h) (thirdLeg hc f g)) (postLeg (secondLeg hc h) (lastEnd hc f g)) (postLeg (firstLeg hc i) ((qEnd h).comp (lastEnd hc f g))))))

def isoZero : path0 hc f g h i ≅ modelZero hc f g h i :=
  realizeLink (linkChain (joinBridge (q := shortZero hc f g h i)
    rfl (by simp only [joinAssoc]) (bridgeZero hc f g h i))
    (linkChain (flatZero hc f g h i)
      (relocated (startEq hc f g h i) (endEq hc f g h i)
        (late (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g))))))

def flatOne : Link (shortOne hc f g h i) (late (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g))) :=
  linkChain (prep (trSite hc i) (postLeg (bin hc g h) (trSite hc f)) (bin hc f (joinSites g h)) (bin hc (joinSites f (joinSites g h)) i))
    (linkChain (joinThree
      (sameStrip (beforeStrip (trSite hc i) (afterStrip (trSite hc f) (strip hc g h)))
        (beforeStrip (pStart hc i) (linkPost (lastStart hc f g) (stripQ hc h))) (by normalizeSites) (by normalizeSites))
      (sameStrip (beforeStrip (trSite hc i) (strip hc f (joinSites g h)))
        (beforeStrip (pStart hc i) (beforeStrip (qEnd h) (stripR hc f g))) (by normalizeSites) (by normalizeSites))
      (sameStrip (strip hc (joinSites f (joinSites g h)) i)
        (linkPost ((qEnd h).comp (lastEnd hc f g)) (squareStep hc i)) (by normalizeSites) (by normalizeSites)))
      (unshift (prep (pStart hc i) (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g)) (postLeg (firstLeg hc i) ((qEnd h).comp (lastEnd hc f g))))))

def isoOne : path1 hc f g h i ≅ modelOne hc f g h i :=
  realizeLink (linkChain (joinBridge (q := shortOne hc f g h i)
    (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (bridgeOne hc f g h i))
    (linkChain (flatOne hc f g h i)
      (relocated (startEq hc f g h i) (endEq hc f g h i)
        (late (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g))))))

def flatTwo : Link (shortTwo hc f g h i) (middle (firstLeg hc i)
  (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g))) :=
  linkChain (postp (trSite hc f) (preLeg (trSite hc i) (bin hc g h)) (bin hc (joinSites g h) i) (bin hc f (joinSites (joinSites g h) i)))
    (linkChain (joinThree
      (sameStrip (afterStrip (trSite hc f) (beforeStrip (trSite hc i) (strip hc g h)))
        (beforeStrip (pStart hc i) (linkPost (lastStart hc f g) (stripQ hc h))) (by normalizeSites) (by normalizeSites))
      (sameStrip (afterStrip (trSite hc f) (strip hc (joinSites g h) i))
        (linkPost ((qEnd h).comp (lastStart hc f g)) (squareStep hc i)) (by normalizeSites) (by normalizeSites))
      (sameStrip (strip hc f (joinSites (joinSites g h) i))
        (beforeStrip (pEnd i) (beforeStrip (qEnd h) (stripR hc f g))) (by normalizeSites) (by normalizeSites)))
      (unshift (keep (middle (firstLeg hc i) (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g))))))

def isoTwo : path2 hc f g h i ≅ modelTwo hc f g h i :=
  realizeLink (linkChain (joinBridge (q := shortTwo hc f g h i)
    (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (bridgeTwo hc f g h i))
    (linkChain (flatTwo hc f g h i)
      (relocated (startEq hc f g h i) (endEq hc f g h i)
        (middle (firstLeg hc i)
  (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g))))))

def flatThree : Link (shortThree hc f g h i) (early (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g))) :=
  linkChain (postp (trSite hc f) (postLeg (bin hc h i) (trSite hc g)) (bin hc g (joinSites h i)) (bin hc f (joinSites g (joinSites h i))))
    (linkChain (joinThree
      (sameStrip (afterStrip (trSite hc f) (afterStrip (trSite hc g) (strip hc h i)))
        (linkPost ((qStart hc h).comp (lastStart hc f g)) (squareStep hc i)) (by normalizeSites) (by normalizeSites))
      (sameStrip (afterStrip (trSite hc f) (strip hc g (joinSites h i)))
        (beforeStrip (pEnd i) (linkPost (lastStart hc f g) (stripQ hc h))) (by normalizeSites) (by normalizeSites))
      (sameStrip (strip hc f (joinSites g (joinSites h i)))
        (beforeStrip (pEnd i) (beforeStrip (qEnd h) (stripR hc f g))) (by normalizeSites) (by normalizeSites)))
      (unshift (pastedPre (pEnd i) (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g)) (postLeg (firstLeg hc i) ((qStart hc h).comp (lastStart hc f g))))))

def isoThree : path3 hc f g h i ≅ modelThree hc f g h i :=
  realizeLink (linkChain (joinBridge (q := shortThree hc f g h i)
    (by simp only [pseudoAssocEq]) rfl (bridgeThree hc f g h i))
    (linkChain (flatThree hc f g h i)
      (relocated (startEq hc f g h i) (endEq hc f g h i)
        (early (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g))))))

def flatFour : Link (shortFour hc f g h i) (early (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g))) :=
  linkChain (reorder (bin hc h i) (bin hc f g) (bin hc (joinSites f g) (joinSites h i)))
    (linkChain (joinThree
      (sameStrip (afterStrip ((trSite hc g).comp (trSite hc f)) (strip hc h i))
        (linkPost ((qStart hc h).comp (lastStart hc f g)) (squareStep hc i)) (by normalizeSites) (by normalizeSites))
      (sameStrip (beforeStrip (trSite hc (joinSites h i)) (strip hc f g))
        (beforeStrip (pEnd i) (beforeStrip (qStart hc h) (stripR hc f g))) (by normalizeSites) (by normalizeSites))
      (sameStrip (strip hc (joinSites f g) (joinSites h i))
        (beforeStrip (pEnd i) (linkPost (lastEnd hc f g) (stripQ hc h))) (by normalizeSites) (by normalizeSites)))
      (unshift (pastedPre (pEnd i) (preLeg (qStart hc h) (thirdLeg hc f g)) (postLeg (secondLeg hc h) (lastEnd hc f g)) (postLeg (firstLeg hc i) ((qStart hc h).comp (lastStart hc f g))))))

def isoFour : path4 hc f g h i ≅ modelFour hc f g h i :=
  realizeLink (linkChain (joinBridge (q := shortFour hc f g h i)
    (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (bridgeFour hc f g h i))
    (linkChain (flatFour hc f g h i)
      (relocated (startEq hc f g h i) (endEq hc f g h i)
        (early (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g))))))

theorem exchangeDiagram :
    viaCell (isoThree hc f g h i) (isoTwo hc f g h i) (a32 hc f g h i) ≪≫
      viaCell (isoTwo hc f g h i) (isoOne hc f g h i) (a21 hc f g h i) ≪≫
      viaCell (isoOne hc f g h i) (isoZero hc f g h i) (a10 hc f g h i) =
    viaCell (isoThree hc f g h i) (isoFour hc f g h i) (a34 hc f g h i) ≪≫
      viaCell (isoFour hc f g h i) (isoZero hc f g h i) (a40 hc f g h i) :=
  viaFive (isoThree hc f g h i) (isoTwo hc f g h i) (isoOne hc f g h i) (isoZero hc f g h i)
    (isoFour hc f g h i) (a32 hc f g h i)
    (a21 hc f g h i)
    (a10 hc f g h i)
    (a34 hc f g h i)
    (a40 hc f g h i)
    (alignedPentagon hc f g h i)

theorem coherentUniversalChange (P : Pseudofunctor (Index L) E) :
    ((admissible P T ↔ ∃ A : Extensions T E, Nonempty (Bicategory.Equivalence
      ((generators T (constructed T)).comp A.val) P)) ∧
    (admissible P T → ∃ B : Extensions J E, Nonempty (Bicategory.Equivalence
      ((generators J (constructed J)).comp B.val) (f.val.comp P))) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc f).comp (restriction J E))
      (route J T E f.val f.property)) ∧
    Nonempty (Bicategory.Equivalence (Pseudofunctor.id (Extensions J E))
      (trSite hc (stay J E))) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc g).comp (trSite hc f))
      (trSite hc (joinSites f g)))) ∧
    (viaCell (isoLeft hc f g) (isoRight hc f g) (modelL hc f g ≪≫ (modelR hc f g).symm) ≪≫
      (isoRight hc f g ≪≫ modelR hc f g) = isoLeft hc f g ≪≫ modelL hc f g) ∧
    (viaCell (isoThree hc f g h i) (isoTwo hc f g h i) (a32 hc f g h i) ≪≫
      viaCell (isoTwo hc f g h i) (isoOne hc f g h i) (a21 hc f g h i) ≪≫
      viaCell (isoOne hc f g h i) (isoZero hc f g h i) (a10 hc f g h i) =
    viaCell (isoThree hc f g h i) (isoFour hc f g h i) (a34 hc f g h i) ≪≫
      viaCell (isoFour hc f g h i) (isoZero hc f g h i) (a40 hc f g h i)) :=
  ⟨universalChange hc f g P,unitDiagram hc f g,exchangeDiagram hc f g h i⟩
end Paths
end

#print axioms relocated
#print axioms identityLink
#print axioms joinThree
#print axioms prep
#print axioms postp
#print axioms reorder
#print axioms pastedPre
#print axioms byEndpoint
#print axioms joinBridge
#print axioms viaCell
#print axioms viaComp
#print axioms viaFive
#print axioms viaTwo
#print axioms bin
#print axioms rt
#print axioms eps
#print axioms squareStep
#print axioms strip
#print axioms stripQ
#print axioms stripR
#print axioms stripUnit
#print axioms changeBin
#print axioms leftInner
#print axioms rightInner
#print axioms isoLeft
#print axioms isoRight
#print axioms unitDiagram
#print axioms rtEq
#print axioms trEq
#print axioms tailEq
#print axioms peEq
#print axioms qsEq
#print axioms qeEq
#print axioms lsEq
#print axioms leEq
#print axioms flatZero
#print axioms isoZero
#print axioms flatOne
#print axioms isoOne
#print axioms flatTwo
#print axioms isoTwo
#print axioms flatThree
#print axioms isoThree
#print axioms flatFour
#print axioms isoFour
#print axioms exchangeDiagram
#print axioms coherentUniversalChange
end KUOS.Architecture.DependentOriginationEtaV150Seven
