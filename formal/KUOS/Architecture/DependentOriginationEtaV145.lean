import KUOS.Architecture.DependentOriginationEtaV144

/-! Global lifting and normalized comparisons of actual site transfer paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV145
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
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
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
section Global
universe a b c
variable {B : Type a} [Bicategory.{c,b} B]
  {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E]
  {F G : Pseudofunctor B (Extensions J E)}
  (p q : F ⟶ G)

abbrev Components := ∀ x : B, (restriction J E).map (p.app x) ≅ (restriction J E).map (q.app x)

def componentIso (s : Components p q) (x : B) : p.app x ≅ q.app x :=
  liftedIso J E (F.obj x) (G.obj x) (a := p.app x) (b := q.app x) (s x)

/-- Only the forward square is tested. Both sides are observed by restriction. -/
def SquareTest (s : Components p q) : Prop :=
  ∀ ⦃x y : B⦄ (f : x ⟶ y),
    (restriction J E).map₂ (F.map f ◁ (componentIso p q s y).hom ≫ (q.naturality f).hom) =
    (restriction J E).map₂ ((p.naturality f).hom ≫ (componentIso p q s x).hom ▷ G.map f)

theorem forwardSquare (s : Components p q) (h : SquareTest p q s) {x y : B} (f : x ⟶ y) :
    F.map f ◁ (componentIso p q s y).hom ≫ (q.naturality f).hom =
    (p.naturality f).hom ≫ (componentIso p q s x).hom ▷ G.map f := by
  let H := (restriction J E).mapFunctor (F.obj x) (G.obj y)
  letI : H.IsEquivalence := restrictionLocal J E _ _
  apply H.map_injective
  exact h f

theorem reverseSquare (s : Components p q) (h : SquareTest p q s) {x y : B} (f : x ⟶ y) :
    F.map f ◁ (componentIso p q s y).inv ≫ (p.naturality f).hom =
    (q.naturality f).hom ≫ (componentIso p q s x).inv ▷ G.map f := by
  apply (cancel_epi (Bicategory.whiskerLeftIso (F.map f) (componentIso p q s y)).hom).mp
  rw [Bicategory.whiskerLeftIso_hom, ← Category.assoc, ← Bicategory.whiskerLeft_comp,
    Iso.hom_inv_id, Bicategory.whiskerLeft_id, Category.id_comp, ← Category.assoc,
    forwardSquare p q s h f, Category.assoc, ← Bicategory.comp_whiskerRight,
    Iso.hom_inv_id, Bicategory.id_whiskerRight, Category.comp_id]

def globalIso (s : Components p q) (h : SquareTest p q s) : p ≅ q where
  hom.as.app := fun x => (componentIso p q s x).hom
  hom.as.naturality := fun f => forwardSquare p q s h f
  inv.as.app := fun x => (componentIso p q s x).inv
  inv.as.naturality := fun f => reverseSquare p q s h f
  hom_inv_id := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact (componentIso p q s x).hom_inv_id
  inv_hom_id := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact (componentIso p q s x).inv_hom_id

def realizes (s : Components p q) (z : p ≅ q) : Prop :=
  ∀ x : B, (restriction J E).map₂ (z.hom.as.app x) = (s x).hom

theorem realizesGlobal (s : Components p q) (h : SquareTest p q s) :
    realizes p q s (globalIso p q s h) :=
  fun x => liftedMap J E (F.obj x) (G.obj x) (a := p.app x) (b := q.app x) (s x)

theorem componentForced (s : Components p q) (z : p ≅ q) (hz : realizes p q s z) (x : B) :
    z.hom.as.app x = (componentIso p q s x).hom := by
  let H := (restriction J E).mapFunctor (F.obj x) (G.obj x)
  letI : H.IsEquivalence := restrictionLocal J E _ _
  apply H.map_injective
  exact (hz x).trans (liftedMap J E (F.obj x) (G.obj x) (a := p.app x) (b := q.app x) (s x)).symm

theorem globalCriterion (s : Components p q) :
    SquareTest p q s ↔ ∃! z : p ≅ q, realizes p q s z := by
  constructor
  · intro h
    refine ⟨globalIso p q s h, realizesGlobal p q s h, ?_⟩
    intro z hz
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    exact fun x => componentForced p q s z hz x
  · rintro ⟨z,hz,_⟩ x y f
    rw [← componentForced p q s z hz x, ← componentForced p q s z hz y]
    exact congrArg (fun m => (restriction J E).map₂ m) (z.hom.as.naturality f)

abbrev Frame := {s : Components p q // SquareTest p q s}

def normalizePath (s : Frame p q) : p ≅ q := globalIso p q s.val s.property

variable {p q} {r d e n : F ⟶ G}

def edge (i : Frame p n) (j : Frame q n) : p ≅ q :=
  normalizePath p n i ≪≫ (normalizePath q n j).symm

theorem normalizedTriangle (i : Frame p n) (j : Frame q n) (k : Frame r n) :
    (edge i j).hom ≫ (edge j k).hom = (edge i k).hom := by
  simp [edge, Category.assoc]

theorem normalizedPentagon (i : Frame p n) (j : Frame q n) (k : Frame r n)
    (l : Frame d n) (m : Frame e n) :
    (edge i j).hom ≫ (edge j k).hom ≫ (edge k l).hom =
    (edge i m).hom ≫ (edge m l).hom := by
  rw [normalizedTriangle, normalizedTriangle, normalizedTriangle]
end Global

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

def joinSites : Change J S E :=
  ⟨f.val.comp g.val,compatibleComp J T S E f.val f.property g.val g.property⟩

def stay (A : GrothendieckTopology K) (Z : Type w) [Bicategory.{u,u} Z] : Change A A Z :=
  ⟨_,compatibleId A Z⟩

theorem joinAssoc : joinSites (joinSites f g) h = joinSites f (joinSites g h) :=
  Subtype.ext (pseudoAssocEq f.val g.val h.val)

theorem joinRight : joinSites f (stay T E) = f := Subtype.ext (rightIdentity f.val)
theorem joinLeft : joinSites (stay J E) f = f := Subtype.ext (leftIdentityEq f.val)

def trSite : Pseudofunctor (Extensions T E) (Extensions J E) :=
  transfer J T E hc f.val f.property

def leaf : trSite hc f ⟶ trSite hc f := 𝟙 _

def unitLeaf (A : GrothendieckTopology K) :
    Pseudofunctor.id (Extensions A E) ⟶ trSite hc (stay A E) :=
  (transferUnit A E hc).hom

def contract {P : Pseudofunctor (Extensions T E) (Extensions J E)}
    {Q : Pseudofunctor (Extensions S E) (Extensions T E)}
    (a : P ⟶ trSite hc f) (b : Q ⟶ trSite hc g) :
    Q.comp P ⟶ trSite hc (joinSites f g) :=
  StrongTransPrecomposition.strongTrans Q a ≫
    StrongTransPostcomposition.strongTrans (trSite hc f) b ≫
    (transferComp J T S E hc f.val f.property g.val g.property).hom

def direct : (trSite hc g).comp (trSite hc f) ⟶ trSite hc (joinSites f g) :=
  (transferComp J T S E hc f.val f.property g.val g.property).hom

abbrev PairPath := (trSite hc g).comp (trSite hc f) ⟶ trSite hc (joinSites f g)

def insertLeft : PairPath hc f g := by
  unfold PairPath
  simpa only [joinRight, rightIdentity, leftIdentityEq] using
    (contract hc (joinSites f (stay T E)) g
      (contract hc f (stay T E) (leaf hc f) (unitLeaf hc T)) (leaf hc g))

def insertRight : PairPath hc f g := by
  unfold PairPath
  simpa only [joinLeft, rightIdentity, leftIdentityEq] using
    (contract hc f (joinSites (stay T E) g) (leaf hc f)
      (contract hc (stay T E) g (unitLeaf hc T) (leaf hc g)))

abbrev FourPath :=
  (trSite hc i).comp ((trSite hc h).comp ((trSite hc g).comp (trSite hc f))) ⟶
    trSite hc (joinSites f (joinSites g (joinSites h i)))

def path0 : FourPath hc f g h i := by
  unfold FourPath
  simpa only [joinAssoc, pseudoAssocEq] using
    (contract hc (joinSites (joinSites f g) h) i (contract hc (joinSites f g) h (direct hc f g) (leaf hc h)) (leaf hc i))

def path1 : FourPath hc f g h i := by
  unfold FourPath
  simpa only [joinAssoc, pseudoAssocEq] using
    (contract hc (joinSites f (joinSites g h)) i (contract hc f (joinSites g h) (leaf hc f) (direct hc g h)) (leaf hc i))

def path2 : FourPath hc f g h i := by
  unfold FourPath
  simpa only [joinAssoc, pseudoAssocEq] using
    (contract hc f (joinSites (joinSites g h) i) (leaf hc f) (contract hc (joinSites g h) i (direct hc g h) (leaf hc i)))

def path3 : FourPath hc f g h i := by
  unfold FourPath
  simpa only [joinAssoc, pseudoAssocEq] using
    (contract hc f (joinSites g (joinSites h i)) (leaf hc f) (contract hc g (joinSites h i) (leaf hc g) (direct hc h i)))

def path4 : FourPath hc f g h i := by
  unfold FourPath
  simpa only [joinAssoc, pseudoAssocEq] using
    (contract hc (joinSites f g) (joinSites h i) (direct hc f g) (direct hc h i))

theorem transferTriangle (a : Frame (insertLeft hc f g) (direct hc f g))
    (b : Frame (insertRight hc f g) (direct hc f g))
    (c : Frame (direct hc f g) (direct hc f g)) :
    (edge a b).hom ≫ (edge b c).hom = (edge a c).hom :=
  normalizedTriangle a b c

theorem transferPentagon
    (a : Frame (path0 hc f g h i) (path3 hc f g h i))
    (b : Frame (path1 hc f g h i) (path3 hc f g h i))
    (c : Frame (path2 hc f g h i) (path3 hc f g h i))
    (d : Frame (path3 hc f g h i) (path3 hc f g h i))
    (e : Frame (path4 hc f g h i) (path3 hc f g h i)) :
    (edge a b).hom ≫ (edge b c).hom ≫ (edge c d).hom =
    (edge a e).hom ≫ (edge e d).hom :=
  normalizedPentagon a b c d e
end Paths
end

#print axioms Components
#print axioms componentIso
#print axioms SquareTest
#print axioms forwardSquare
#print axioms reverseSquare
#print axioms globalIso
#print axioms realizes
#print axioms realizesGlobal
#print axioms componentForced
#print axioms globalCriterion
#print axioms Frame
#print axioms normalizePath
#print axioms edge
#print axioms normalizedTriangle
#print axioms normalizedPentagon
#print axioms Change
#print axioms joinSites
#print axioms stay
#print axioms joinAssoc
#print axioms joinRight
#print axioms joinLeft
#print axioms trSite
#print axioms leaf
#print axioms unitLeaf
#print axioms contract
#print axioms direct
#print axioms PairPath
#print axioms insertLeft
#print axioms insertRight
#print axioms FourPath
#print axioms path0
#print axioms path1
#print axioms path2
#print axioms path3
#print axioms path4
#print axioms transferTriangle
#print axioms transferPentagon
end KUOS.Architecture.DependentOriginationEtaV145
