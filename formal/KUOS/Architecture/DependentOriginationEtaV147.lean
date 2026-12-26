import KUOS.Architecture.DependentOriginationEtaV146

/-! Exchange of contractions and coherence on a fixed bracketing.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV147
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
set_option maxHeartbeats 1500000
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

section Exchange
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]
  {A B : Pseudofunctor X Y} {F G H : Pseudofunctor Y Z}
  (p : A ⟶ B) (q : F ⟶ G)

def preLeg (P : Pseudofunctor X Y) (z : F ⟶ G) : P.comp F ⟶ P.comp G :=
  StrongTransPrecomposition.strongTrans P z

def postLeg (P : Pseudofunctor Y Z) : A.comp P ⟶ B.comp P :=
  StrongTransPostcomposition.strongTrans P p

def early : A.comp F ⟶ B.comp G :=
  StrongTransPostcomposition.strongTrans F p ≫ StrongTransPrecomposition.strongTrans B q

def late : A.comp F ⟶ B.comp G :=
  StrongTransPrecomposition.strongTrans A q ≫ StrongTransPostcomposition.strongTrans G p

theorem expandNat {i j k' : Y} (r : i ⟶ j) (s : j ⟶ k') :
    (q.naturality (r ≫ s)).hom =
    (F.mapComp r s).hom ▷ q.app k' ≫ (α_ (F.map r) (F.map s) (q.app k')).hom ≫
    F.map r ◁ (q.naturality s).hom ≫ (α_ (F.map r) (q.app j) (G.map s)).inv ≫
    (q.naturality r).hom ▷ G.map s ≫ (α_ (q.app i) (G.map r) (G.map s)).hom ≫
    q.app i ◁ (G.mapComp r s).inv := by
  have h := congrArg (fun t => t ≫ q.app i ◁ (G.mapComp r s).inv) (q.naturality_comp r s)
  simpa only [Category.assoc, ← Bicategory.whiskerLeft_comp, Iso.hom_inv_id,
    Bicategory.whiskerLeft_id, Category.comp_id] using h

theorem exchangeLaw {i j : X} (f : i ⟶ j) :
    (A.comp F).map f ◁ (q.naturality (p.app j)).hom ≫ ((late p q).naturality f).hom =
    ((early p q).naturality f).hom ≫ (q.naturality (p.app i)).hom ▷ (B.comp G).map f := by
  let r := A.map f
  let s := B.map f
  let u' := p.app i
  let v' := p.app j
  let t : r ≫ v' ≅ u' ≫ s := p.naturality f
  have h := congrArg (fun z =>
    (α_ (F.map r) (F.map v') (q.app (B.obj j))).inv ≫
    (F.mapComp r v').inv ▷ q.app (B.obj j) ≫ z ≫
    q.app (A.obj i) ◁ (G.mapComp u' s).hom ≫
    (α_ (q.app (A.obj i)) (G.map u') (G.map s)).inv)
    (q.naturality_naturality t.hom)
  dsimp only at h
  rw [expandNat,expandNat] at h
  simp only [Category.assoc, Bicategory.inv_hom_whiskerRight_assoc,
    Bicategory.whiskerLeft_inv_hom_assoc, Iso.inv_hom_id_assoc, Iso.hom_inv_id,
    Category.comp_id] at h
  change F.map r ◁ (q.naturality v').hom ≫
    (α_ (F.map r) (q.app (A.obj j)) (G.map v')).inv ≫
    (q.naturality r).hom ▷ G.map v' ≫ (α_ (q.app (A.obj i)) (G.map r) (G.map v')).hom ≫
    q.app (A.obj i) ◁ (MappedSquare.iso G r s u' v' t).hom ≫
    (α_ (q.app (A.obj i)) (G.map u') (G.map s)).inv =
    ((α_ (F.map r) (F.map v') (q.app (B.obj j))).inv ≫
      (MappedSquare.iso F r s u' v' t).hom ▷ q.app (B.obj j) ≫
      (α_ (F.map u') (F.map s) (q.app (B.obj j))).hom ≫
      F.map u' ◁ (q.naturality s).hom ≫ (α_ (F.map u') (q.app (B.obj i)) (G.map s)).inv) ≫
      (q.naturality u').hom ▷ G.map s
  simpa only [MappedSquare.iso_hom, Bicategory.comp_whiskerRight,
    Bicategory.whiskerLeft_comp, Category.assoc] using h.symm

def swapCell : early p q ≅ late p q :=
  Pseudofunctor.StrongTrans.isoMk (η := early p q) (θ := late p q)
    (fun x => q.naturality (p.app x)) (fun {_ _} f => exchangeLaw p q f)

variable {q} {q' : F ⟶ G}

def preIso (P : Pseudofunctor X Y) (z : q ≅ q') : preLeg P q ≅ preLeg P q' :=
  StrongTransPrecomposition.iso P z

def earlyMap (z : q ≅ q') : early p q ≅ early p q' :=
  Bicategory.whiskerLeftIso (postLeg p F)
    (preIso B z)

def lateMap (z : q ≅ q') : late p q ≅ late p q' :=
  Bicategory.whiskerRightIso (preIso A z)
    (postLeg p G)

theorem swapNatural (z : q ≅ q') :
    (earlyMap p z).hom ≫ (swapCell p q').hom =
      (swapCell p q).hom ≫ (lateMap p z).hom := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact z.hom.as.naturality (p.app x)

variable (q) (r : G ⟶ H)

def middle : A.comp F ⟶ B.comp H :=
  preLeg A q ≫ postLeg p G ≫ preLeg B r

def firstSwap : early p (q ≫ r) ≅ middle p q r :=
  (α_ (postLeg p F) (preLeg B q) (preLeg B r)).symm ≪≫
    Bicategory.whiskerRightIso (swapCell p q) (preLeg B r) ≪≫
    (α_ (preLeg A q) (postLeg p G) (preLeg B r))

def secondSwap : middle p q r ≅ late p (q ≫ r) :=
  Bicategory.whiskerLeftIso (preLeg A q) (swapCell p r) ≪≫
    (α_ (preLeg A q) (preLeg A r) (postLeg p H)).symm

theorem swapComposite :
    (firstSwap p q r).hom ≫ (secondSwap p q r).hom = (swapCell p (q ≫ r)).hom := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  change ((α_ (F.map (p.app x)) (q.app (B.obj x)) (r.app (B.obj x))).inv ≫
    (q.naturality (p.app x)).hom ▷ r.app (B.obj x) ≫
    (α_ (q.app (A.obj x)) (G.map (p.app x)) (r.app (B.obj x))).hom) ≫
    (q.app (A.obj x) ◁ (r.naturality (p.app x)).hom ≫
     (α_ (q.app (A.obj x)) (r.app (A.obj x)) (H.map (p.app x))).inv) =
    (α_ (F.map (p.app x)) (q.app (B.obj x)) (r.app (B.obj x))).inv ≫
    (q.naturality (p.app x)).hom ▷ r.app (B.obj x) ≫
    (α_ (q.app (A.obj x)) (G.map (p.app x)) (r.app (B.obj x))).hom ≫
    q.app (A.obj x) ◁ (r.naturality (p.app x)).hom ≫
    (α_ (q.app (A.obj x)) (r.app (A.obj x)) (H.map (p.app x))).inv
  simp only [Category.assoc]

theorem exchangePentagon {s : F ⟶ H} (z : (q ≫ r) ≅ s) :
    (firstSwap p q r).hom ≫ (secondSwap p q r).hom ≫ (lateMap p z).hom =
      (earlyMap p z).hom ≫ (swapCell p s).hom := by
  rw [← Category.assoc,swapComposite,swapNatural]

end Exchange

section Three
universe a b c d e k l' m n o v' w'
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z] {D : Type o} [Bicategory.{w',v'} D]
  {A B : Pseudofunctor X Y} {F G : Pseudofunctor Y Z} {L M : Pseudofunctor Z D}
  (p : A ⟶ B) (q : F ⟶ G) (r : L ⟶ M)

theorem threePentagon :
    (firstSwap p (postLeg q L) (preLeg G r)).hom ≫
      (secondSwap p (postLeg q L) (preLeg G r)).hom ≫ (lateMap p (swapCell q r)).hom =
    (earlyMap p (swapCell q r)).hom ≫ (swapCell p (late q r)).hom :=
  exchangePentagon p (postLeg q L) (preLeg G r) (swapCell q r)
end Three

section Recovery
universe a b c d e k l' m n
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K} {E : Type w} [Bicategory.{u,u} E]
  {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]
  {A B : Pseudofunctor X Y} {F G : Pseudofunctor Y Z}
  {L M : Pseudofunctor Z (Extensions J E)}
  (p : A ⟶ B) (q : F ⟶ G) (r : L ⟶ M)

theorem edgeAgrees {P Q : Pseudofunctor X (Extensions J E)}
    {a b t : P ⟶ Q} (i : a ≅ t) (j : b ≅ t) (m' : a ≅ b)
    (h : m'.hom ≫ j.hom = i.hom) :
    KUOS.Architecture.DependentOriginationEtaV145.edge
      (fromObserved (restrictIso i)) (fromObserved (restrictIso j)) = m' := by
  change KUOS.Architecture.DependentOriginationEtaV145.edge (canonicalFrame i) (canonicalFrame j) = _
  rw [exactEdge]
  apply Iso.ext
  change i.hom ≫ j.inv = m'.hom
  rw [← h,Category.assoc,Iso.hom_inv_id,Category.comp_id]

def fourComparisons :=
  (restrictIso (swapCell p (early q r) ≪≫ lateMap p (swapCell q r)),
   restrictIso (secondSwap p (postLeg q L) (preLeg G r) ≪≫ lateMap p (swapCell q r)),
   restrictIso (lateMap p (swapCell q r)),
   restrictIso (swapCell p (late q r)))

theorem restoredEdges :
    let z := swapCell q r
    let a' := swapCell p (early q r) ≪≫ lateMap p z
    let b' := secondSwap p (postLeg q L) (preLeg G r) ≪≫ lateMap p z
    let c' := lateMap p z
    let d' := swapCell p (late q r)
    KUOS.Architecture.DependentOriginationEtaV145.edge
      (fromObserved (restrictIso a')) (fromObserved (restrictIso b')) =
        firstSwap p (postLeg q L) (preLeg G r) ∧
    KUOS.Architecture.DependentOriginationEtaV145.edge
      (fromObserved (restrictIso b')) (fromObserved (restrictIso c')) =
        secondSwap p (postLeg q L) (preLeg G r) ∧
    KUOS.Architecture.DependentOriginationEtaV145.edge
      (fromObserved (restrictIso a')) (fromObserved (restrictIso d')) = earlyMap p z ∧
    descend (restrictIso c') = c' ∧ descend (restrictIso d') = d' := by
  refine ⟨edgeAgrees _ _ _ ?_,edgeAgrees _ _ _ rfl,edgeAgrees _ _ _ ?_,
    descendRestrict _,descendRestrict _⟩
  · rw [Iso.trans_hom, ← Category.assoc,swapComposite]
    rfl
  · exact swapNatural p (swapCell q r)

theorem restoredPentagon :
    (descend (restrictIso (firstSwap p (postLeg q L) (preLeg G r)))).hom ≫
      (descend (restrictIso (secondSwap p (postLeg q L) (preLeg G r)))).hom ≫
      (descend (restrictIso (lateMap p (swapCell q r)))).hom =
    (descend (restrictIso (earlyMap p (swapCell q r)))).hom ≫
      (descend (restrictIso (swapCell p (late q r)))).hom := by
  simp only [descendRestrict]
  exact threePentagon p q r

abbrev LoopData (P : Pseudofunctor X Y) := Σ a : P ⟶ P, a ≅ 𝟙 P

def postLoop (P : Pseudofunctor X Y) (U : Pseudofunctor Y Z) (w' : LoopData P) :
    LoopData (P.comp U) :=
  ⟨postLeg w'.1 U, StrongTransPostcomposition.iso U w'.2 ≪≫
    StrongTransPostcomposition.identityIso P U⟩

def preLoop (P : Pseudofunctor X Y) (U : Pseudofunctor Y Z) (w' : LoopData U) :
    LoopData (P.comp U) :=
  ⟨preLeg P w'.1,preIso P w'.2⟩

variable {U W : Pseudofunctor X (Extensions J E)} (d' : U ⟶ W)
  (l r' : LoopData U)

def reduceLoop : (l.1 ≫ d') ≅ d' :=
  Bicategory.whiskerRightIso l.2 d' ≪≫ (λ_ d')

def twoComparisons :=
  (restrictIso (reduceLoop d' l),restrictIso (reduceLoop d' r'))

theorem restoredTriangle :
    (descend (restrictIso (reduceLoop d' l ≪≫ (reduceLoop d' r').symm))).hom ≫
      (descend (restrictIso (reduceLoop d' r'))).hom =
      (descend (restrictIso (reduceLoop d' l))).hom := by
  simp only [descendRestrict,Iso.trans_hom,Iso.symm_hom,Category.assoc,Iso.inv_hom_id,Category.comp_id]
end Recovery

section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)



def leftUnitLoop : LoopData (trSite hc f) := by
  let U := (pull J T E f.val f.property).comp (inverseRestriction J E (supply J E hc))
  have t : LoopData ((restriction T E).comp U) :=
    ⟨_,forwardSiteCell hc f ≪≫ StrongTransPostcomposition.identityIso (restriction T E) U⟩
  unfold trSite KUOS.Architecture.DependentOriginationEtaV143.transfer route
  rw [pseudoAssocEq]
  exact t

def rightUnitLoop : LoopData (trSite hc f) :=
  ⟨_,reverseSiteCell hc f⟩

def unitPair :=
  twoComparisons (KUOS.Architecture.DependentOriginationEtaV145.direct hc f g)
    (preLoop (trSite hc g) (trSite hc f) (leftUnitLoop hc f))
    (postLoop (trSite hc g) (trSite hc f) (rightUnitLoop hc g))

theorem siteTriangle :
    let d' := KUOS.Architecture.DependentOriginationEtaV145.direct hc f g
    let l := preLoop (trSite hc g) (trSite hc f) (leftUnitLoop hc f)
    let r := postLoop (trSite hc g) (trSite hc f) (rightUnitLoop hc g)
    (descend (restrictIso (reduceLoop d' l ≪≫ (reduceLoop d' r).symm))).hom ≫
      (descend (restrictIso (reduceLoop d' r))).hom =
      (descend (restrictIso (reduceLoop d' l))).hom :=
  restoredTriangle _ _ _

def innerCounit :=
  (comparisonSquare (pull J T E f.val f.property)
    (inverseRestriction J E (supply J E hc)) (restriction J E)
    (counitEquivalence (completePresentation J E hc))).hom

def outerCounit :=
  postLeg (innerCounit hc g)
    ((pull J T E f.val f.property).comp (inverseRestriction J E (supply J E hc)))

def siteFour :=
  fourComparisons (baseSquare R V E hc i.val i.property).hom
    (innerCounit hc h) (outerCounit hc f g)

theorem sitePentagon :
    let p := (baseSquare R V E hc i.val i.property).hom
    let q := innerCounit hc h
    let r := outerCounit hc f g
    let L := ((pull T S E g.val g.property).comp (inverseRestriction T E (supply T E hc))).comp
      (restriction T E)
    let U := L.comp ((pull J T E f.val f.property).comp (inverseRestriction J E (supply J E hc)))
    (firstSwap p (postLeg q U) (preLeg (pull S R E h.val h.property) r)).hom ≫
      (secondSwap p (postLeg q U) (preLeg (pull S R E h.val h.property) r)).hom ≫
      (lateMap p (swapCell q r)).hom =
    (earlyMap p (swapCell q r)).hom ≫ (swapCell p (late q r)).hom :=
  threePentagon _ _ _
theorem universalChange (P : Pseudofunctor (Index L) E) :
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
  ⟨imageIff T E hc P,fun hP => (imageIff J E hc _).mp (f.property P hP),
    (siteUniversal hc f).2.2.1,⟨transferUnit J E hc⟩,
    ⟨transferComp J T S E hc f.val f.property g.val g.property⟩⟩
end Paths
end

#print axioms preLeg
#print axioms postLeg
#print axioms early
#print axioms late
#print axioms expandNat
#print axioms exchangeLaw
#print axioms swapCell
#print axioms preIso
#print axioms earlyMap
#print axioms lateMap
#print axioms swapNatural
#print axioms middle
#print axioms firstSwap
#print axioms secondSwap
#print axioms swapComposite
#print axioms exchangePentagon
#print axioms threePentagon
#print axioms edgeAgrees
#print axioms fourComparisons
#print axioms restoredEdges
#print axioms restoredPentagon
#print axioms LoopData
#print axioms postLoop
#print axioms preLoop
#print axioms reduceLoop
#print axioms twoComparisons
#print axioms restoredTriangle
#print axioms leftUnitLoop
#print axioms rightUnitLoop
#print axioms unitPair
#print axioms siteTriangle
#print axioms innerCounit
#print axioms outerCounit
#print axioms siteFour
#print axioms sitePentagon
#print axioms universalChange
end KUOS.Architecture.DependentOriginationEtaV147
