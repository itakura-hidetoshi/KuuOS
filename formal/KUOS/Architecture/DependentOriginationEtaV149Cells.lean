import KUOS.Architecture.DependentOriginationEtaV148Transfer

/-! Composing invertible modifications across different endpoint presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV149Cells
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
section Calculus
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]

abbrev Link {A B A' B' : X} (p : A ⟶ B) (q : A' ⟶ B') :=
  Σ s : PLift (A = A'), Σ t' : PLift (B = B'), movePath s.down t'.down p ≅ q
#print axioms Link

section Basic
variable {A B C A' B' C' D D' : X} {p : A ⟶ B} {q : A' ⟶ B'} {r : D ⟶ D'}

def fixed {v : A ⟶ B} (z : p ≅ v) : Link p v :=
  ⟨⟨rfl⟩,⟨rfl⟩,z⟩
#print axioms fixed

def keep (z : A ⟶ B) : Link z z := fixed (Iso.refl z)
#print axioms keep

def shift (s : A = A') (t' : B = B') (z : A ⟶ B) :
    Link z (movePath s t' z) := ⟨⟨s⟩,⟨t'⟩,Iso.refl _⟩
#print axioms shift

def unshift (z : Link p q) : Link q p := by
  obtain ⟨⟨s⟩,⟨t'⟩,j⟩ := z
  cases s
  cases t'
  exact fixed j.symm
#print axioms unshift

def linkChain (x : Link p q) (y : Link q r) : Link p r := by
  obtain ⟨⟨s⟩,⟨t'⟩,j⟩ := x
  obtain ⟨⟨u'⟩,⟨v⟩,l⟩ := y
  cases s
  cases t'
  cases u'
  cases v
  exact fixed (j ≪≫ l)
#print axioms linkChain

def linkPair {a' : B ⟶ C} {b' : B' ⟶ C'} (x : Link p q) (y : Link a' b') :
    Link (p ≫ a') (q ≫ b') := by
  obtain ⟨⟨s⟩,⟨t'⟩,j⟩ := x
  obtain ⟨⟨_⟩,⟨v⟩,l⟩ := y
  cases s
  cases t'
  cases v
  exact fixed (Bicategory.whiskerRightIso j a' ≪≫ Bicategory.whiskerLeftIso q l)
#print axioms linkPair

def realizeLink {v : A ⟶ B} (z : Link p v) : p ≅ v := z.2.2
#print axioms realizeLink
end Basic

variable {A B A' B' : Pseudofunctor X Y} {F G F' G' : Pseudofunctor Y Z}
  {p : A ⟶ B} {p' : A' ⟶ B'} {q : F ⟶ G} {q' : F' ⟶ G'}

def linkPre (U : Pseudofunctor X Y) (z : Link q q') :
    Link (preLeg U q) (preLeg U q') := by
  obtain ⟨⟨s⟩,⟨t'⟩,j⟩ := z
  cases s
  cases t'
  exact fixed (preIso U j)
#print axioms linkPre

def linkPost (U : Pseudofunctor Y Z) (z : Link p p') :
    Link (postLeg p U) (postLeg p' U) := by
  obtain ⟨⟨s⟩,⟨t'⟩,j⟩ := z
  cases s
  cases t'
  exact fixed (StrongTransPostcomposition.iso U j)
#print axioms linkPost

theorem transFields (s : A = A') (t' : B = B')
    (i : HEq p.app p'.app) (j : HEq (@p.naturality) (@p'.naturality)) :
    movePath s t' p = p' := by
  cases s
  cases t'
  change p = p'
  change Pseudofunctor.StrongTrans A B at p p'
  cases p
  cases p'
  dsimp only at i j
  cases eq_of_heq i
  cases eq_of_heq j
  rfl
#print axioms transFields

def fromFields (s : A = A') (t' : B = B')
    (i : HEq p.app p'.app) (j : HEq (@p.naturality) (@p'.naturality)) :
    Link p p' :=
  ⟨⟨s⟩,⟨t'⟩,eqToIso (transFields s t' i j)⟩
#print axioms fromFields

def changePre (s : A = A') (z : F ⟶ G) : Link (preLeg A z) (preLeg A' z) := by
  cases s
  exact keep _
#print axioms changePre

def changePost (s : F = F') (z : A ⟶ B) : Link (postLeg z F) (postLeg z F') := by
  cases s
  exact keep _
#print axioms changePost

variable {W : Type w} [Bicategory.{v,t} W]

def preTwice (U : Pseudofunctor W X) (V : Pseudofunctor X Y) (z : F ⟶ G) :
    Link (preLeg U (preLeg V z)) (preLeg (U.comp V) z) :=
  fromFields (pseudoAssocEq U V F).symm (pseudoAssocEq U V G).symm HEq.rfl HEq.rfl
#print axioms preTwice

def mixed (U : Pseudofunctor W X) (z : A ⟶ B) (V : Pseudofunctor Y Z) :
    Link (preLeg U (postLeg z V)) (postLeg (preLeg U z) V) :=
  fromFields (pseudoAssocEq U A V).symm (pseudoAssocEq U B V).symm HEq.rfl HEq.rfl
#print axioms mixed

def postTwice (z : A ⟶ B) (U : Pseudofunctor Y Z) (V : Pseudofunctor Z W) :
    Link (postLeg (postLeg z U) V) (postLeg z (U.comp V)) := by
  refine fromFields (pseudoAssocEq A U V) (pseudoAssocEq B U V) HEq.rfl ?_
  apply heq_of_eq
  funext i j f
  apply Iso.ext
  change (MappedSquare.iso V (U.map (A.map f)) (U.map (B.map f))
    (U.map (z.app i)) (U.map (z.app j))
    (MappedSquare.iso U (A.map f) (B.map f) (z.app i) (z.app j) (z.naturality f))).hom =
    (MappedSquare.iso (U.comp V) (A.map f) (B.map f) (z.app i) (z.app j) (z.naturality f)).hom
  simp only [MappedSquare.iso_hom,PrelaxFunctor.map₂_comp,Category.assoc]
  rw [← Category.assoc]
  rfl
#print axioms postTwice

def postPair {C : Pseudofunctor X Y} (U : Pseudofunctor Y Z) (z : A ⟶ B) (j : B ⟶ C) :
    Link (postLeg (z ≫ j) U) (postLeg z U ≫ postLeg j U) :=
  fixed (KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71.Generic.PostcompositionVcomp.comparisonIso U z j)
#print axioms postPair

def prePair {H : Pseudofunctor Y Z} (U : Pseudofunctor X Y) (z : F ⟶ G) (j : G ⟶ H) :
    Link (preLeg U (z ≫ j)) (preLeg U z ≫ preLeg U j) :=
  fixed (Iso.refl _)
#print axioms prePair
end Calculus

section Square
universe a b c d e f g h i
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  {N : Type g} [Bicategory.{i,h} N]

theorem squareCast {A B C : Sort a} (s : C = B) (t' : A = B) (x : A) :
    HEq x (Eq.mpr s (Eq.mp t' x)) := by
  cases s
  cases t'
  rfl
#print axioms squareCast

variable (F : Pseudofunctor L M) (G : Pseudofunctor M N) (H : Pseudofunctor N M)
    (z : Bicategory.Equivalence (G.comp H) (Pseudofunctor.id M))

theorem squareHEq : HEq (precomposeEquivalence F z) (comparisonSquare F G H z) := by
  delta comparisonSquare
  exact squareCast _ _ _
#print axioms squareHEq

def squareLink : Link (preLeg F z.hom) (comparisonSquare F G H z).hom :=
  ⟨⟨(pseudoAssocEq F G H).symm⟩,⟨rightIdentity F⟩,
    eqToIso (moveHom (pseudoAssocEq F G H).symm (rightIdentity F)
      (precomposeEquivalence F z) (comparisonSquare F G H z) (squareHEq F G H z))⟩
#print axioms squareLink
end Square

open KUOS.Architecture.DependentOriginationEtaV25 (actualUnit actualCounit forwardUnit forwardCounit reverseCounit)
section Native
universe a b c d e k
variable {L : Type a} [Bicategory.{c,b} L] {M : Type d} [Bicategory.{k,e} M]
  (P : WhiteheadBiequivalenceData L M)

def firstUnitLink :
    Link (postLeg (actualUnit P) P.forward) (forwardUnit P) :=
  fromFields (leftIdentityEq P.forward) rfl HEq.rfl HEq.rfl
#print axioms firstUnitLink

def firstCounitLink :
    Link (preLeg P.forward (actualCounit P)) (forwardCounit P) :=
  fromFields (pseudoAssocEq P.forward (reversePseudo P) P.forward).symm
    (rightIdentity P.forward) HEq.rfl HEq.rfl
#print axioms firstCounitLink

def secondUnitLink :
    Link (preLeg (reversePseudo P) (actualUnit P))
      (KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleUnitV5_53.UnitPrecomposition.strongTrans
        (reversePseudo P) (actualUnit P)) :=
  fromFields (rightIdentity (reversePseudo P)) rfl HEq.rfl HEq.rfl
#print axioms secondUnitLink

def secondCounitLink :
    Link (postLeg (actualCounit P) (reversePseudo P)) (reverseCounit P) :=
  fromFields (pseudoAssocEq (reversePseudo P) P.forward (reversePseudo P))
    (leftIdentityEq (reversePseudo P)) HEq.rfl HEq.rfl
#print axioms secondCounitLink
end Native

section Strip
universe a b c d e k l' m n o r s'
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z] {W : Type w} [Bicategory.{v,t} W]
  {A B : Pseudofunctor X W} {F G : Pseudofunctor Y Z}
  {L : Pseudofunctor X Y} {H : Pseudofunctor Z W} {z : F ⟶ G} {p : A ⟶ B}

def beforeStrip {U : Type o} [Bicategory.{s',r} U] (D : Pseudofunctor U X)
    (j : Link p (postLeg (preLeg L z) H)) :
    Link (preLeg D p) (postLeg (preLeg (D.comp L) z) H) :=
  linkChain (linkPre D j) (linkChain (mixed D (preLeg L z) H)
    (linkPost H (preTwice D L z)))
#print axioms beforeStrip

def afterStrip {U : Type o} [Bicategory.{s',r} U] (D : Pseudofunctor W U)
    (j : Link p (postLeg (preLeg L z) H)) :
    Link (postLeg p D) (postLeg (preLeg L z) (H.comp D)) :=
  linkChain (linkPost D j) (postTwice (preLeg L z) H D)
#print axioms afterStrip

def sameStrip {A' B' : Pseudofunctor X W} {p' : A' ⟶ B'}
    {L' : Pseudofunctor X Y} {H' : Pseudofunctor Z W}
    (i : Link p (postLeg (preLeg L z) H)) (j : Link p' (postLeg (preLeg L' z) H'))
    (s : L = L') (t' : H = H') : Link p p' := by
  cases s
  cases t'
  exact linkChain i (unshift j)
#print axioms sameStrip

end Strip

end
end KUOS.Architecture.DependentOriginationEtaV149Cells
