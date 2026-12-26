import KUOS.Architecture.DependentOriginationEtaV147

/-! Transport and removal of identity factors in the seven original reductions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV148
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
set_option maxHeartbeats 650000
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
section Transport
universe a b c
variable {B : Type a} [Bicategory.{c,b} B]
  {X Y X' Y' X'' Y'' : B}

def move (e : X = X') (d : Y = Y') (p : X ⟶ Y) : X' ⟶ Y' :=
  cast (congrArg₂ (fun x y : B => x ⟶ y) e d) p

theorem moveTwice (e : X = X') (d : Y = Y') (e' : X' = X'') (d' : Y' = Y'') (p : X ⟶ Y) :
    move e' d' (move e d p) = move (e.trans e') (d.trans d') p := by
  subst X' Y' X'' Y''
  rfl

def moveIso (e : X = X') (d : Y = Y') {p q : X ⟶ Y} (z : p ≅ q) :
    move e d p ≅ move e d q := by
  subst X' Y'
  exact z

theorem moveIsoComp (e : X = X') (d : Y = Y') {p q r : X ⟶ Y} (z : p ≅ q) (t : q ≅ r) :
    moveIso e d (z ≪≫ t) = moveIso e d z ≪≫ moveIso e d t := by
  subst X' Y'
  rfl

theorem moveComp {Z Z' : B} (e : X = X') (d : Y = Y') (k : Z = Z') (p : X ⟶ Y) (q : Y ⟶ Z) :
    move e k (p ≫ q) = move e d p ≫ move d k q := by
  subst X' Y' Z'
  rfl

theorem moveOfHEq {p : X ⟶ Y} {q : X' ⟶ Y'} (e : X = X') (d : Y = Y') (h : HEq p q) :
    move e d p = q := by
  subst X' Y'
  exact eq_of_heq h

def compareMoved {p t : X ⟶ Y} {q : X' ⟶ Y'} (e : X = X') (d : Y = Y') (h : HEq p q)
    (z : p ≅ t) : q ≅ move e d t :=
  (eqToIso (moveOfHEq e d h)).symm ≪≫ moveIso e d z

theorem castBack {A C : Sort a} (e : A = C) (p : A) : HEq p (Eq.mp e p) := by
  subst C
  rfl

theorem rawTransport (e : X = X') (d : Y = Y') (p : X ⟶ Y) :
    HEq p (Eq.mp (congrArg₂ (fun x y : B => x ⟶ y) e d) p) :=
  castBack _ _

theorem moveFive (e : X = X') (d : Y = Y') {p q r s t : X ⟶ Y}
    (i : p ≅ q) (j : q ≅ r) (k : r ≅ s) (l : p ≅ t) (m : t ≅ s)
    (h : i.hom ≫ j.hom ≫ k.hom = l.hom ≫ m.hom) :
    moveIso e d i ≪≫ moveIso e d j ≪≫ moveIso e d k = moveIso e d l ≪≫ moveIso e d m := by
  simp only [← moveIsoComp]
  exact congrArg (fun z : p ≅ s => moveIso e d z) (Iso.ext h)

def skipMiddle {Z : B} (p : X ⟶ Y) (q : Y ⟶ Y) (r : Y ⟶ Z) (z : q ≅ 𝟙 Y) :
    (p ≫ q ≫ r) ≅ (p ≫ r) :=
  Bicategory.whiskerLeftIso p (Bicategory.whiskerRightIso z r ≪≫ (λ_ r))

def eraseFirst {Z W : B} (q q' : X ⟶ Z) (r : Z ⟶ W) (z : q ≅ q') :
    (𝟙 X ≫ q ≫ r) ≅ (q' ≫ r) :=
  (λ_ (q ≫ r)) ≪≫ Bicategory.whiskerRightIso z r

def eraseMiddle {Z : B} (p p' : X ⟶ Y) (q : Y ⟶ Y) (r : Y ⟶ Z)
    (z : p ≅ p') (k : q ≅ 𝟙 Y) : (p ≫ q ≫ r) ≅ (p' ≫ r) :=
  skipMiddle p q r k ≪≫ Bicategory.whiskerRightIso z r

end Transport


section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)




def front {Q : Pseudofunctor (Extensions S E) (Extensions T E)} (b : Q ⟶ trSite hc g) :
    Q.comp (trSite hc f) ⟶ trSite hc (joinSites f g) :=
  postLeg b (trSite hc f) ≫ (transferComp J T S E hc f.val f.property g.val g.property).hom

def back {P : Pseudofunctor (Extensions T E) (Extensions J E)} (a : P ⟶ trSite hc f) :
    (trSite hc g).comp P ⟶ trSite hc (joinSites f g) :=
  preLeg (trSite hc g) a ≫ (transferComp J T S E hc f.val f.property g.val g.property).hom

def frontIso {Q : Pseudofunctor (Extensions S E) (Extensions T E)}
    {b b' : Q ⟶ trSite hc g} (z : b ≅ b') :
    contract hc f g (leaf hc f) b ≅ front hc f g b' :=
  eraseFirst (postLeg b (trSite hc f)) (postLeg b' (trSite hc f))
    (transferComp J T S E hc f.val f.property g.val g.property).hom (postCell (trSite hc f) z)

def backIso {P : Pseudofunctor (Extensions T E) (Extensions J E)}
    {a a' : P ⟶ trSite hc f} (z : a ≅ a') :
    contract hc f g a (leaf hc g) ≅ back hc f g a' :=
  eraseMiddle (preLeg (trSite hc g) a) (preLeg (trSite hc g) a') (postLeg (leaf hc g) (trSite hc f))
    (transferComp J T S E hc f.val f.property g.val g.property).hom (preCell (trSite hc g) z)
    (StrongTransPostcomposition.identityIso (trSite hc g) (trSite hc f))

def rawLeft : (trSite hc g).comp ((Pseudofunctor.id _).comp (trSite hc f)) ⟶ trSite hc (joinSites (joinSites f (stay T E)) g) :=
  (contract hc (joinSites f (stay T E)) g
      (contract hc f (stay T E) (leaf hc f) (unitLeaf hc T)) (leaf hc g))

theorem unpackLeft : HEq (rawLeft hc f g) (insertLeft hc f g) :=
  rawTransport (X' := (trSite hc g).comp (trSite hc f)) (Y' := trSite hc (joinSites f g))
    (by simp only [leftIdentityEq]) (by simp only [joinRight]) (rawLeft hc f g)

def shortLeft : (trSite hc g).comp ((Pseudofunctor.id _).comp (trSite hc f)) ⟶ trSite hc (joinSites (joinSites f (stay T E)) g) :=
  back hc (joinSites f (stay T E)) g (front hc f (stay T E) (unitLeaf hc T))

def reduceLeft : PairPath hc f g :=
  move (by simp only [leftIdentityEq]) (by simp only [joinRight]) (shortLeft hc f g)

def bridgeLeft : insertLeft hc f g ≅ reduceLeft hc f g :=
  compareMoved (by simp only [leftIdentityEq]) (by simp only [joinRight]) (unpackLeft hc f g)
    (backIso hc (joinSites f (stay T E)) g (frontIso hc f (stay T E) (Iso.refl (unitLeaf hc T))))

def rawRight : ((trSite hc g).comp (Pseudofunctor.id _)).comp (trSite hc f) ⟶ trSite hc (joinSites f (joinSites (stay T E) g)) :=
  (contract hc f (joinSites (stay T E) g) (leaf hc f)
      (contract hc (stay T E) g (unitLeaf hc T) (leaf hc g)))

theorem unpackRight : HEq (rawRight hc f g) (insertRight hc f g) :=
  rawTransport (X' := (trSite hc g).comp (trSite hc f)) (Y' := trSite hc (joinSites f g))
    (by simp only [rightIdentity]) (by simp only [joinLeft]) (rawRight hc f g)

def shortRight : ((trSite hc g).comp (Pseudofunctor.id _)).comp (trSite hc f) ⟶ trSite hc (joinSites f (joinSites (stay T E) g)) :=
  front hc f (joinSites (stay T E) g) (back hc (stay T E) g (unitLeaf hc T))

def reduceRight : PairPath hc f g :=
  move (by simp only [rightIdentity]) (by simp only [joinLeft]) (shortRight hc f g)

def bridgeRight : insertRight hc f g ≅ reduceRight hc f g :=
  compareMoved (by simp only [rightIdentity]) (by simp only [joinLeft]) (unpackRight hc f g)
    (frontIso hc f (joinSites (stay T E) g) (backIso hc (stay T E) g (Iso.refl (unitLeaf hc T))))

def rawZero : (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f))) ⟶ trSite hc (joinSites (joinSites (joinSites f g) h) i) :=
  (contract hc (joinSites (joinSites f g) h) i (contract hc (joinSites f g) h (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) (leaf hc h)) (leaf hc i))

theorem unpackZero : HEq (rawZero hc f g h i) (path0 hc f g h i) :=
  rawTransport (X' := (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f)))) (Y' := trSite hc (joinSites f (joinSites g (joinSites h i))))
    rfl (by simp only [joinAssoc]) (rawZero hc f g h i)

def shortZero : (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f))) ⟶ trSite hc (joinSites (joinSites (joinSites f g) h) i) :=
  back hc (joinSites (joinSites f g) h) i (back hc (joinSites f g) h (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g))

def reduceZero : FourPath hc f g h i :=
  move rfl (by simp only [joinAssoc]) (shortZero hc f g h i)

def bridgeZero : path0 hc f g h i ≅ reduceZero hc f g h i :=
  compareMoved rfl (by simp only [joinAssoc]) (unpackZero hc f g h i)
    (backIso hc (joinSites (joinSites f g) h) i (backIso hc (joinSites f g) h (Iso.refl (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g))))

def rawOne : (trSite hc i).comp (((trSite hc h).comp (trSite hc g)).comp (trSite hc f)) ⟶ trSite hc (joinSites (joinSites f (joinSites g h)) i) :=
  (contract hc (joinSites f (joinSites g h)) i (contract hc f (joinSites g h) (leaf hc f) (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h)) (leaf hc i))

theorem unpackOne : HEq (rawOne hc f g h i) (path1 hc f g h i) :=
  rawTransport (X' := (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f)))) (Y' := trSite hc (joinSites f (joinSites g (joinSites h i))))
    (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (rawOne hc f g h i)

def shortOne : (trSite hc i).comp (((trSite hc h).comp (trSite hc g)).comp (trSite hc f)) ⟶ trSite hc (joinSites (joinSites f (joinSites g h)) i) :=
  back hc (joinSites f (joinSites g h)) i (front hc f (joinSites g h) (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h))

def reduceOne : FourPath hc f g h i :=
  move (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (shortOne hc f g h i)

def bridgeOne : path1 hc f g h i ≅ reduceOne hc f g h i :=
  compareMoved (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (unpackOne hc f g h i)
    (backIso hc (joinSites f (joinSites g h)) i (frontIso hc f (joinSites g h) (Iso.refl (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h))))

def rawTwo : ((trSite hc i).comp ((trSite hc h).comp (trSite hc g))).comp (trSite hc f) ⟶ trSite hc (joinSites f (joinSites (joinSites g h) i)) :=
  (contract hc f (joinSites (joinSites g h) i) (leaf hc f) (contract hc (joinSites g h) i (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h) (leaf hc i)))

theorem unpackTwo : HEq (rawTwo hc f g h i) (path2 hc f g h i) :=
  rawTransport (X' := (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f)))) (Y' := trSite hc (joinSites f (joinSites g (joinSites h i))))
    (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (rawTwo hc f g h i)

def shortTwo : ((trSite hc i).comp ((trSite hc h).comp (trSite hc g))).comp (trSite hc f) ⟶ trSite hc (joinSites f (joinSites (joinSites g h) i)) :=
  front hc f (joinSites (joinSites g h) i) (back hc (joinSites g h) i (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h))

def reduceTwo : FourPath hc f g h i :=
  move (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (shortTwo hc f g h i)

def bridgeTwo : path2 hc f g h i ≅ reduceTwo hc f g h i :=
  compareMoved (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (unpackTwo hc f g h i)
    (frontIso hc f (joinSites (joinSites g h) i) (backIso hc (joinSites g h) i (Iso.refl (KUOS.Architecture.DependentOriginationEtaV145.direct hc g h))))

def rawThree : (((trSite hc i).comp (trSite hc h)).comp (trSite hc g)).comp (trSite hc f) ⟶ trSite hc (joinSites f (joinSites g (joinSites h i))) :=
  (contract hc f (joinSites g (joinSites h i)) (leaf hc f) (contract hc g (joinSites h i) (leaf hc g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc h i)))

theorem unpackThree : HEq (rawThree hc f g h i) (path3 hc f g h i) :=
  rawTransport (X' := (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f)))) (Y' := trSite hc (joinSites f (joinSites g (joinSites h i))))
    (by simp only [pseudoAssocEq]) rfl (rawThree hc f g h i)

def shortThree : (((trSite hc i).comp (trSite hc h)).comp (trSite hc g)).comp (trSite hc f) ⟶ trSite hc (joinSites f (joinSites g (joinSites h i))) :=
  front hc f (joinSites g (joinSites h i)) (front hc g (joinSites h i) (KUOS.Architecture.DependentOriginationEtaV145.direct hc h i))

def reduceThree : FourPath hc f g h i :=
  move (by simp only [pseudoAssocEq]) rfl (shortThree hc f g h i)

def bridgeThree : path3 hc f g h i ≅ reduceThree hc f g h i :=
  compareMoved (by simp only [pseudoAssocEq]) rfl (unpackThree hc f g h i)
    (frontIso hc f (joinSites g (joinSites h i)) (frontIso hc g (joinSites h i) (Iso.refl (KUOS.Architecture.DependentOriginationEtaV145.direct hc h i))))

def rawFour : ((trSite hc i).comp (trSite hc h)).comp ((trSite hc g).comp (trSite hc f)) ⟶ trSite hc (joinSites (joinSites f g) (joinSites h i)) :=
  (contract hc (joinSites f g) (joinSites h i) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc h i))

theorem unpackFour : HEq (rawFour hc f g h i) (path4 hc f g h i) :=
  rawTransport (X' := (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f)))) (Y' := trSite hc (joinSites f (joinSites g (joinSites h i))))
    (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (rawFour hc f g h i)

def shortFour : ((trSite hc i).comp (trSite hc h)).comp ((trSite hc g).comp (trSite hc f)) ⟶ trSite hc (joinSites (joinSites f g) (joinSites h i)) :=
  (contract hc (joinSites f g) (joinSites h i) (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g) (KUOS.Architecture.DependentOriginationEtaV145.direct hc h i))

def reduceFour : FourPath hc f g h i :=
  move (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (shortFour hc f g h i)

def bridgeFour : path4 hc f g h i ≅ reduceFour hc f g h i :=
  compareMoved (by simp only [pseudoAssocEq]) (by simp only [joinAssoc]) (unpackFour hc f g h i)
    (Iso.refl _)

def pStart := (trSite hc i).comp (restriction R E)
def pEnd := route R V E i.val i.property
def qStart := ((pull S R E h.val h.property).comp (inverseRestriction S E (supply S E hc))).comp (restriction S E)
def qEnd := pull S R E h.val h.property
def tailSite := (pull J T E f.val f.property).comp (inverseRestriction J E (supply J E hc))
def lastStart :=
  (((pull T S E g.val g.property).comp (inverseRestriction T E (supply T E hc))).comp
    (restriction T E)).comp (tailSite hc f)
def lastEnd := (pull T S E g.val g.property).comp (tailSite hc f)

theorem startEq :
    (pStart hc i).comp ((qStart hc h).comp (lastStart hc f g)) =
    (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f))) := by
  simp only [pStart,qStart,lastStart,tailSite,trSite,
    KUOS.Architecture.DependentOriginationEtaV143.transfer,route,pseudoAssocEq]

def pullSite := pull J T E f.val f.property

theorem pullJoin : pullSite (joinSites f g) = (pullSite g).comp (pullSite f) :=
  (pullComp J T S E f.val f.property g.val g.property).symm

theorem endEq :
    (pEnd i).comp ((qEnd h).comp (lastEnd hc f g)) =
    trSite hc (joinSites f (joinSites g (joinSites h i))) := by
  change ((restriction V E).comp (pullSite i)).comp
    ((pullSite h).comp ((pullSite g).comp ((pullSite f).comp (inverseRestriction J E (supply J E hc))))) =
    ((restriction V E).comp (pullSite (joinSites f (joinSites g (joinSites h i))))).comp
      (inverseRestriction J E (supply J E hc))
  simp only [pullJoin,pseudoAssocEq]

abbrev ExchangePath :=
  (pStart hc i).comp ((qStart hc h).comp (lastStart hc f g)) ⟶
  (pEnd i).comp ((qEnd h).comp (lastEnd hc f g))

def align (p : ExchangePath hc f g h i) : FourPath hc f g h i :=
  move (startEq hc f g h i) (endEq hc f g h i) p

def alignCell {p q : ExchangePath hc f g h i} (z : p ≅ q) :
    align hc f g h i p ≅ align hc f g h i q :=
  moveIso (startEq hc f g h i) (endEq hc f g h i) z

def firstLeg : pStart hc i ⟶ pEnd i := (baseSquare R V E hc i.val i.property).hom
def secondLeg : qStart hc h ⟶ qEnd h := innerCounit hc h
def thirdLeg : lastStart hc f g ⟶ lastEnd hc f g := outerCounit hc f g

def modelZero := align hc f g h i (late (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g)))
def modelOne := align hc f g h i (late (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g)))
def modelTwo := align hc f g h i (middle (firstLeg hc i)
  (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g)))
def modelThree := align hc f g h i (early (firstLeg hc i) (early (secondLeg hc h) (thirdLeg hc f g)))
def modelFour := align hc f g h i (early (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g)))

def modelLeft : PairPath hc f g :=
  (preLoop (trSite hc g) (trSite hc f) (leftUnitLoop hc f)).1 ≫
    KUOS.Architecture.DependentOriginationEtaV145.direct hc f g
def modelRight : PairPath hc f g :=
  (postLoop (trSite hc g) (trSite hc f) (rightUnitLoop hc g)).1 ≫
    KUOS.Architecture.DependentOriginationEtaV145.direct hc f g

def modelL : modelLeft hc f g ≅ KUOS.Architecture.DependentOriginationEtaV145.direct hc f g :=
  reduceLoop _ (preLoop (trSite hc g) (trSite hc f) (leftUnitLoop hc f))
def modelR : modelRight hc f g ≅ KUOS.Architecture.DependentOriginationEtaV145.direct hc f g :=
  reduceLoop _ (postLoop (trSite hc g) (trSite hc f) (rightUnitLoop hc g))

def a32 : modelThree hc f g h i ≅ modelTwo hc f g h i :=
  alignCell hc f g h i (firstSwap (firstLeg hc i)
    (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g)))
def a21 : modelTwo hc f g h i ≅ modelOne hc f g h i :=
  alignCell hc f g h i (secondSwap (firstLeg hc i)
    (postLeg (secondLeg hc h) (lastStart hc f g)) (preLeg (qEnd h) (thirdLeg hc f g)))
def a10 : modelOne hc f g h i ≅ modelZero hc f g h i :=
  alignCell hc f g h i (lateMap (firstLeg hc i) (swapCell (secondLeg hc h) (thirdLeg hc f g)))
def a34 : modelThree hc f g h i ≅ modelFour hc f g h i :=
  alignCell hc f g h i (earlyMap (firstLeg hc i) (swapCell (secondLeg hc h) (thirdLeg hc f g)))
def a40 : modelFour hc f g h i ≅ modelZero hc f g h i :=
  alignCell hc f g h i (swapCell (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g)))

theorem alignedPentagon :
    a32 hc f g h i ≪≫ a21 hc f g h i ≪≫ a10 hc f g h i =
      a34 hc f g h i ≪≫ a40 hc f g h i :=
  moveFive (startEq hc f g h i) (endEq hc f g h i)
    (firstSwap (firstLeg hc i) (postLeg (secondLeg hc h) (lastStart hc f g))
      (preLeg (qEnd h) (thirdLeg hc f g)))
    (secondSwap (firstLeg hc i) (postLeg (secondLeg hc h) (lastStart hc f g))
      (preLeg (qEnd h) (thirdLeg hc f g)))
    (lateMap (firstLeg hc i) (swapCell (secondLeg hc h) (thirdLeg hc f g)))
    (earlyMap (firstLeg hc i) (swapCell (secondLeg hc h) (thirdLeg hc f g)))
    (swapCell (firstLeg hc i) (late (secondLeg hc h) (thirdLeg hc f g)))
    (threePentagon (firstLeg hc i) (secondLeg hc h) (thirdLeg hc f g))
end Paths
end

#print axioms move
#print axioms moveTwice
#print axioms moveIso
#print axioms moveIsoComp
#print axioms moveComp
#print axioms moveOfHEq
#print axioms compareMoved
#print axioms castBack
#print axioms rawTransport
#print axioms moveFive
#print axioms skipMiddle
#print axioms eraseFirst
#print axioms eraseMiddle
#print axioms front
#print axioms back
#print axioms frontIso
#print axioms backIso
#print axioms rawLeft
#print axioms unpackLeft
#print axioms shortLeft
#print axioms reduceLeft
#print axioms bridgeLeft
#print axioms rawRight
#print axioms unpackRight
#print axioms shortRight
#print axioms reduceRight
#print axioms bridgeRight
#print axioms rawZero
#print axioms unpackZero
#print axioms shortZero
#print axioms reduceZero
#print axioms bridgeZero
#print axioms rawOne
#print axioms unpackOne
#print axioms shortOne
#print axioms reduceOne
#print axioms bridgeOne
#print axioms rawTwo
#print axioms unpackTwo
#print axioms shortTwo
#print axioms reduceTwo
#print axioms bridgeTwo
#print axioms rawThree
#print axioms unpackThree
#print axioms shortThree
#print axioms reduceThree
#print axioms bridgeThree
#print axioms rawFour
#print axioms unpackFour
#print axioms shortFour
#print axioms reduceFour
#print axioms bridgeFour
#print axioms pStart
#print axioms pEnd
#print axioms qStart
#print axioms qEnd
#print axioms tailSite
#print axioms lastStart
#print axioms lastEnd
#print axioms startEq
#print axioms pullSite
#print axioms pullJoin
#print axioms endEq
#print axioms ExchangePath
#print axioms align
#print axioms alignCell
#print axioms firstLeg
#print axioms secondLeg
#print axioms thirdLeg
#print axioms modelZero
#print axioms modelOne
#print axioms modelTwo
#print axioms modelThree
#print axioms modelFour
#print axioms modelLeft
#print axioms modelRight
#print axioms modelL
#print axioms modelR
#print axioms a32
#print axioms a21
#print axioms a10
#print axioms a34
#print axioms a40
#print axioms alignedPentagon
end KUOS.Architecture.DependentOriginationEtaV148
