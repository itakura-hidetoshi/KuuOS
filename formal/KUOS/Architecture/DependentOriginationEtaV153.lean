import KUOS.Architecture.DependentOriginationEtaV152

/-! Global unit, composition and interchange for site transformations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV153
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
set_option maxHeartbeats 2500000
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

open KUOS.Architecture.DependentOriginationEtaV150

open KUOS.Architecture.DependentOriginationEtaV151Frames

open KUOS.Architecture.DependentOriginationEtaV152

section Action
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f f' f'' : Change J T E) (g g' : Change T S E)

theorem flipSquare {D : Type t} [Category.{v} D] {A B C D' : D}
    (s : A ≅ B) (t' : C ≅ D') (l : B ⟶ C) (r : A ⟶ D')
    (e : s.hom ≫ l = r ≫ t'.inv) : l ≫ t'.hom = s.inv ≫ r := by
  apply (cancel_epi s.hom).mp
  rw [← Category.assoc,e,Category.assoc,Iso.inv_hom_id,Category.comp_id,Iso.hom_inv_id_assoc]

def pullUnitIso : pullCell f f (𝟙 f.val) ≅ 𝟙 (basePull f) := by
  refine Pseudofunctor.StrongTrans.isoMk (pullIdentity f) ?_
  intro X Y q
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  let z := f.val.obj x
  let u := q.hom.app z
  refine flipSquare (q.hom.naturality (𝟙 z)) ((ρ_ u) ≪≫ (λ_ u).symm)
    (u ◁ (Y.val.mapId z).hom) ((X.val.mapId z).hom ▷ u) ?_
  exact q.hom.naturality_id z

def pullCompIso (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val) :
    pullCell f f'' (a ≫ b) ≅ pullCell f f' a ≫ pullCell f' f'' b := by
  refine Pseudofunctor.StrongTrans.isoMk (pullVertical f f' f'' a b) ?_
  intro X Y q
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  let u := a.app x
  let v' := b.app x
  let p := q.hom
  let i := f.val.obj x
  let j := f'.val.obj x
  let k := f''.val.obj x
  let z := (α_ (p.app i) (Y.val.map u) (Y.val.map v')).symm ≪≫
    Bicategory.whiskerRightIso (p.naturality u).symm (Y.val.map v') ≪≫
    (α_ (X.val.map u) (p.app j) (Y.val.map v')) ≪≫
    Bicategory.whiskerLeftIso (X.val.map u) (p.naturality v').symm ≪≫
    (α_ (X.val.map u) (X.val.map v') (p.app k)).symm
  refine flipSquare (p.naturality (u ≫ v')) z (p.app i ◁ (Y.val.mapComp u v').hom)
    ((X.val.mapComp u v').hom ▷ p.app k) ?_
  rw [p.naturality_comp]
  dsimp only [z,Iso.trans_inv,Iso.symm_inv,Bicategory.whiskerLeftIso_inv,
    Bicategory.whiskerRightIso_inv]
  simp only [Category.assoc]
  rfl

def extensionUnitIso :
    onExtension hc f f (𝟙 f.val) ≅ 𝟙 (trSite hc f) :=
  StrongTransPostcomposition.iso (extendAt (J := J) hc)
    (preIso (restriction T E) (pullUnitIso f)) ≪≫
  StrongTransPostcomposition.identityIso (route J T E f.val f.property) (extendAt (J := J) hc)

def extensionCompIso (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val) :
    onExtension hc f f'' (a ≫ b) ≅ onExtension hc f f' a ≫ onExtension hc f' f'' b :=
  StrongTransPostcomposition.iso (extendAt (J := J) hc)
    (preIso (restriction T E) (pullCompIso f f' f'' a b)) ≪≫
  realizeLink (postPair (extendAt (J := J) hc) (onRoute f f' a) (onRoute f' f'' b))

theorem unitComponent (X : Extensions T E) :
    (extensionUnitIso hc f).hom.as.app X = (extensionIdentity hc f X).hom := rfl

theorem compComponent (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val) (X : Extensions T E) :
    (extensionCompIso hc f f' f'' a b).hom.as.app X =
      (extensionVertical hc f f' f'' a b X).hom := rfl

theorem fieldHEq {U U' V V' : Pseudofunctor (Index K) E}
    {p : U ⟶ V} {q : U' ⟶ V'} (s : U = U') (t' : V = V')
    (i : HEq p.app q.app) (j : HEq (@p.naturality) (@q.naturality)) : HEq p q := by
  have h := transFields (p := p) (p' := q) s t' i j
  cases s
  cases t'
  exact heq_of_eq h

def nested {U V U' V' : Pseudofunctor (AdmissibleOnly S E) (AdmissibleOnly J E)}
    {p : U ⟶ V} {q : U' ⟶ V'} (s : U = U') (t' : V = V')
    (i : ∀ X, HEq (p.app X).hom (q.app X).hom)
    (j : ∀ {X Y} (m : X ⟶ Y) (x : Index K),
      HEq ((p.naturality m).hom.hom.as.app x) ((q.naturality m).hom.hom.as.app x)) :
    Link p q := by
  cases s
  cases t'
  have e : p.app = q.app := by
    funext X
    exact congrArg (fun z : (U.obj X).val ⟶ (V.obj X).val =>
      (InducedBicategory.mkHom z : U.obj X ⟶ V.obj X)) (eq_of_heq (i X))
  refine fromFields rfl rfl (heq_of_eq e) ?_
  change Pseudofunctor.StrongTrans U V at p q
  cases p
  cases q
  dsimp only at e
  cases e
  apply heq_of_eq
  funext X Y m
  apply Iso.ext
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact eq_of_heq (j m x)

def firstHorizontal (a : f.val ⟶ f'.val) :
    Link (pullCell (joinSites f g) (joinSites f' g) (postLeg a g.val))
      (preLeg (basePull g) (pullCell f f' a)) := by
  refine nested (pullJoin f g) (pullJoin f' g) ?_ ?_
  · intro X
    refine fieldHEq (pseudoAssocEq f.val g.val X.val) (pseudoAssocEq f'.val g.val X.val)
      HEq.rfl ?_
    apply heq_of_eq
    funext i j m
    apply Iso.ext
    change (MappedSquare.iso X.val (g.val.map (f.val.map m)) (g.val.map (f'.val.map m))
      (g.val.map (a.app i)) (g.val.map (a.app j))
      (MappedSquare.iso g.val (f.val.map m) (f'.val.map m) (a.app i) (a.app j)
        (a.naturality m))).hom =
      (MappedSquare.iso (g.val.comp X.val) (f.val.map m) (f'.val.map m)
        (a.app i) (a.app j) (a.naturality m)).hom
    simp only [MappedSquare.iso_hom,PrelaxFunctor.map₂_comp,Category.assoc]
    rw [← Category.assoc]
    rfl
  · intro X Y m x
    exact HEq.rfl

def secondHorizontal (b : g.val ⟶ g'.val) :
    Link (pullCell (joinSites f g) (joinSites f g') (preLeg f.val b))
      (postLeg (pullCell g g' b) (basePull f)) := by
  refine nested (pullJoin f g) (pullJoin f g') ?_ ?_
  · intro X
    exact fieldHEq (pseudoAssocEq f.val g.val X.val) (pseudoAssocEq f.val g'.val X.val)
      HEq.rfl HEq.rfl
  · intro X Y m x
    apply heq_of_eq
    let z := (m.hom.naturality (b.app (f.val.obj x))).inv
    change z = 𝟙 _ ≫ z ≫ 𝟙 _
    rw [Category.id_comp,Category.comp_id]

def pullHorizontal (a : f.val ⟶ f'.val) (b : g.val ⟶ g'.val) :
    Link (pullCell (joinSites f g) (joinSites f' g') (early a b))
      (late (pullCell g g' b) (pullCell f f' a)) :=
  linkChain (fixed (pullCompIso (joinSites f g) (joinSites f' g) (joinSites f' g')
    (postLeg a g.val) (preLeg f'.val b)))
    (linkPair (firstHorizontal f f' g a) (secondHorizontal f' g g' b))

def routeHorizontal (a : f.val ⟶ f'.val) (b : g.val ⟶ g'.val) :
    Link (onRoute (joinSites f g) (joinSites f' g') (early a b))
      (late (onRoute g g' b) (pullCell f f' a)) :=
  linkChain (linkPre (restriction S E) (pullHorizontal f f' g g' a b))
    (linkChain (prePair (restriction S E) (preLeg (basePull g) (pullCell f f' a))
      (postLeg (pullCell g g' b) (basePull f')))
      (linkPair (preTwice (restriction S E) (basePull g) (pullCell f f' a))
        (mixed (restriction S E) (pullCell g g' b) (basePull f'))))

def pasteSquare
    {U V U' V' : Pseudofunctor (Extensions S E) (AdmissibleOnly T E)}
    (p : U ⟶ U') (q : V ⟶ V') (c : U ⟶ V) (d : U' ⟶ V')
    (z : p ≫ d ≅ c ≫ q)
    {F G : Pseudofunctor (AdmissibleOnly T E) (AdmissibleOnly J E)} (r : F ⟶ G) :
    late p r ≫ postLeg d G ≅ postLeg c F ≫ late q r :=
  (α_ (preLeg U r) (postLeg p G) (postLeg d G)) ≪≫
    Bicategory.whiskerLeftIso (preLeg U r)
      ((realizeLink (postPair G p d)).symm ≪≫ StrongTransPostcomposition.iso G z ≪≫
        realizeLink (postPair G c q)) ≪≫
    (α_ (preLeg U r) (postLeg c G) (postLeg q G)).symm ≪≫
    Bicategory.whiskerRightIso (swapCell c r).symm (postLeg q G) ≪≫
    (α_ (postLeg c F) (preLeg V r) (postLeg q G))

def normalizeLate (a : f.val ⟶ f'.val) (b : g.val ⟶ g'.val) :
    Link (late (onExtension hc g g' b) (onExtension hc f f' a))
      (postLeg (late (postLeg (onExtension hc g g' b) (restriction T E))
        (pullCell f f' a)) (extendAt (J := J) hc)) :=
  let H := extendAt (J := J) hc
  let r := pullCell f f' a
  let p := onExtension hc g g' b
  let D := restriction T E
  let G := basePull f'
  linkChain (linkPair
    (linkChain (mixed (trSite hc g) (onRoute f f' a) H)
      (linkPost H (preTwice (trSite hc g) D r)))
    (linkChain (unshift (postTwice p (route J T E f'.val f'.property) H))
      (linkPost H (unshift (postTwice p D G)))))
    (unshift (postPair H (preLeg ((trSite hc g).comp D) r) (postLeg (postLeg p D) G)))

def nativeHorizontal (a : f.val ⟶ f'.val) (b : g.val ⟶ g'.val) :
    late (onExtension hc g g' b) (onExtension hc f f' a) ≫
      (transferComp J T S E hc f'.val f'.property g'.val g'.property).hom ≅
    (transferComp J T S E hc f.val f.property g.val g.property).hom ≫
      onExtension hc (joinSites f g) (joinSites f' g') (early a b) := by
  let H := extendAt (J := J) hc
  let F := basePull f
  let G := basePull f'
  let r := pullCell f f' a
  let p := postLeg (onExtension hc g g' b) (restriction T E)
  let q := onRoute g g' b
  let c := (baseSquare T S E hc g.val g.property).hom
  let d := (baseSquare T S E hc g'.val g'.property).hom
  let z := pasteSquare p q c d (realizeLink (restrictedSquare hc g g' b)) r
  let x := linkChain (linkPair (normalizeLate hc f f' g g' a b) (directRaw hc f' g'))
    (unshift (postPair H (late p r) (postLeg d G)))
  let y := linkChain (linkPair (directRaw hc f g) (linkPost H (routeHorizontal f f' g g' a b)))
    (unshift (postPair H (postLeg c F) (late q r)))
  exact realizeLink (linkChain x (linkChain (linkPost H (fixed z)) (unshift y)))

def otherOrder (a : f.val ⟶ f'.val) (b : g.val ⟶ g'.val) :
    early (onExtension hc g g' b) (onExtension hc f f' a) ≫
      (transferComp J T S E hc f'.val f'.property g'.val g'.property).hom ≅
    (transferComp J T S E hc f.val f.property g.val g.property).hom ≫
      onExtension hc (joinSites f g) (joinSites f' g') (early a b) :=
  Bicategory.whiskerRightIso (swapCell (onExtension hc g g' b) (onExtension hc f f' a))
    (transferComp J T S E hc f'.val f'.property g'.val g'.property).hom ≪≫
    nativeHorizontal hc f f' g g' a b

def detectsReturns : Prop :=
  ∀ a : f.val ⟶ f'.val, (∀ X : Extensions T E, hasReturn ((onRoute f f' a).app X)) →
    hasReturn a

theorem detectionIff :
    detectsReturns f f' ↔ ∀ a : f.val ⟶ f'.val, ¬ hasReturn a →
      ∃ X : Extensions T E, ¬ hasReturn ((onExtension hc f f' a).app X) := by
  constructor
  · intro h a ha
    by_contra hn
    apply ha
    apply h a
    intro X
    by_contra hx
    exact hn ⟨X,(siteIrreversible hc f f' a X).mpr hx⟩
  · intro h a ha
    by_contra hn
    obtain ⟨X,hx⟩ := h a hn
    exact (siteIrreversible hc f f' a X).mp hx (ha X)

theorem exchangeOfComparisons (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val)
    (d : g.val ⟶ g'.val) :
    (firstSwap (onExtension hc g g' d) (onExtension hc f f' a)
      (onExtension hc f' f'' b)).hom ≫
    (secondSwap (onExtension hc g g' d) (onExtension hc f f' a)
      (onExtension hc f' f'' b)).hom ≫
    (lateMap (onExtension hc g g' d) (extensionCompIso hc f f' f'' a b).symm).hom =
    (earlyMap (onExtension hc g g' d) (extensionCompIso hc f f' f'' a b).symm).hom ≫
    (swapCell (onExtension hc g g' d) (onExtension hc f f'' (a ≫ b))).hom :=
  exchangePentagon (onExtension hc g g' d) (onExtension hc f f' a)
    (onExtension hc f' f'' b) (extensionCompIso hc f f' f'' a b).symm

universe a₁ b₁ c₁ d₁
variable {B : Type a₁} [Category.{b₁} B] {A : Type c₁} [Category.{d₁} A]
  (h : Change S R E) (i : Change R V E)

theorem globalSiteUniversal (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val)
    (d : g.val ⟶ g'.val) (P : Pseudofunctor (Index L) E) (j : B ⥤ A) :
    Nonempty (onExtension hc f f (𝟙 f.val) ≅ 𝟙 (trSite hc f)) ∧
    Nonempty (onExtension hc f f'' (a ≫ b) ≅
      onExtension hc f f' a ≫ onExtension hc f' f'' b) ∧
    Nonempty (late (onExtension hc g g' d) (onExtension hc f f' a) ≫
      (transferComp J T S E hc f'.val f'.property g'.val g'.property).hom ≅
      (transferComp J T S E hc f.val f.property g.val g.property).hom ≫
      onExtension hc (joinSites f g) (joinSites f' g') (early a d)) ∧
    Nonempty (trSite hc f ⟶ trSite hc f') ∧
    Nonempty (Link (postLeg (onExtension hc f f' a) (restriction J E) ≫
      (baseSquare J T E hc f'.val f'.property).hom)
      ((baseSquare J T E hc f.val f.property).hom ≫ onRoute f f' a)) ∧
    (∀ X : Extensions T E, Nonempty ((onExtension hc f f (𝟙 f.val)).app X ≅
      𝟙 ((trSite hc f).obj X))) ∧
    (∀ X : Extensions T E, Nonempty ((onExtension hc f f'' (a ≫ b)).app X ≅
      (onExtension hc f f' a).app X ≫ (onExtension hc f' f'' b).app X)) ∧
    (∀ X : AdmissibleOnly S E, Nonempty (Link
      ((pullCell (joinSites f g) (joinSites f' g') (early a d)).app X).hom
      (early a (postLeg d X.val)))) ∧
    (∀ X : Extensions T E, ¬ hasReturn ((onExtension hc f f' a).app X) ↔
      ¬ hasReturn ((onRoute f f' a).app X)) ∧
    (∀ (X Y : AdmissibleOnly J E) (p q : X ⟶ Y) (m : p ⟶ q),
      ¬ IsIso ((extendAt (J := J) hc).map₂ m) ↔ ¬ IsIso m) ∧
    (∀ (X Y : AdmissibleOnly J E) (Q : B ⥤ (X ⟶ Y)),
      fills j (Q ⋙ (extendAt (J := J) hc).mapFunctor X Y) ↔ fills j Q) ∧
    LocalAndEssential (restriction J E) ∧
    LocalAndEssential (inverseRestriction J E (supply J E hc)) ∧
    unitFrames hc f g ∧ exchangeFrames hc f g h i ∧
    (∀ (p q : FourPath hc f g h i) (z : Observed p q), ∃! j : p ≅ q, restrictIso j = z) ∧
    (∀ (p q : FourPath hc f g h i) (z : Observed p q),
      ∃! a : Frame p q, restrictIso (normalizePath p q a) = z) ∧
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
  ⟨⟨extensionUnitIso hc f⟩,⟨extensionCompIso hc f f' f'' a b⟩,
    ⟨nativeHorizontal hc f f' g g' a d⟩,twoCellUniversal hc f f' f'' g g' h i a b d P j⟩

#print axioms flipSquare
#print axioms pullUnitIso
#print axioms pullCompIso
#print axioms extensionUnitIso
#print axioms extensionCompIso
#print axioms unitComponent
#print axioms compComponent
#print axioms fieldHEq
#print axioms nested
#print axioms firstHorizontal
#print axioms secondHorizontal
#print axioms pullHorizontal
#print axioms routeHorizontal
#print axioms pasteSquare
#print axioms normalizeLate
#print axioms nativeHorizontal
#print axioms otherOrder
#print axioms detectsReturns
#print axioms detectionIff
#print axioms exchangeOfComparisons
#print axioms globalSiteUniversal
end Action
end
end KUOS.Architecture.DependentOriginationEtaV153
