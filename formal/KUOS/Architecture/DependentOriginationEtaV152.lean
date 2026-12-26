import KUOS.Architecture.DependentOriginationEtaV151Frames

/-! Transport of strong transformations between compatible changes of site.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV152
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
set_option maxHeartbeats 1400000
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

section Action
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

abbrev basePull (f : Change J T E) := pull J T E f.val f.property

theorem cellExt {X Y : AdmissibleOnly J E} {p q : X ⟶ Y} {a b : p ⟶ q}
    (e : a.hom = b.hom) : a = b := by
  exact congrArg (fun m : p.hom ⟶ q.hom => (⟨m⟩ : p ⟶ q)) e

def wrapIso {X Y : AdmissibleOnly J E} {p q : X ⟶ Y}
    (z : p.hom ≅ q.hom) : p ≅ q where
  hom := ⟨z.hom⟩
  inv := ⟨z.inv⟩
  hom_inv_id := cellExt z.hom_inv_id
  inv_hom_id := cellExt z.inv_hom_id

variable {f f' f'' : Change J T E} {g g' : Change T S E}

def actAt (a : f.val ⟶ f'.val) (X : AdmissibleOnly T E) :
    (basePull f).obj X ⟶ (basePull f').obj X :=
  InducedBicategory.mkHom (postLeg a X.val)

def exchangeAt (a : f.val ⟶ f'.val) {X Y : AdmissibleOnly T E} (q : X ⟶ Y) :
    (basePull f).map q ≫ actAt (f := f) (f' := f') a Y ≅
      actAt (f := f) (f' := f') a X ≫ (basePull f').map q :=
  wrapIso (swapCell a q.hom).symm

def pullCell (f f' : Change J T E) (a : f.val ⟶ f'.val) : basePull f ⟶ basePull f' where
  app := actAt (f := f) (f' := f') a
  naturality q := exchangeAt (f := f) (f' := f') a q
  naturality_naturality := by
    intro X Y p q m
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    let u := a.app x
    change m.hom.as.app _ ▷ Y.val.map u ≫ (q.hom.naturality u).inv =
      (p.hom.naturality u).inv ≫ X.val.map u ◁ m.hom.as.app _
    apply (cancel_epi (p.hom.naturality u).hom).mp
    rw [← Category.assoc,← m.hom.as.naturality u,Category.assoc,
      Iso.hom_inv_id,Category.comp_id,Iso.hom_inv_id_assoc]
  naturality_id := by
    intro X
    simp only [pull,restrictedPull,Iso.refl_hom,Bicategory.whiskerLeft_id,
      Bicategory.id_whiskerRight,Category.id_comp,Category.comp_id]
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    rfl
  naturality_comp := by
    intro X Y Z p q
    simp only [pull,restrictedPull,Iso.refl_hom,Bicategory.whiskerLeft_id,
      Bicategory.id_whiskerRight,Category.id_comp,Category.comp_id]
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    let u := a.app x
    let l := f.val.obj x
    let r := f'.val.obj x
    let i := (α_ (p.hom.app l) (q.hom.app l) (Z.val.map u)).hom
    let j := p.hom.app l ◁ (q.hom.naturality u).inv
    let k := (α_ (p.hom.app l) (Y.val.map u) (q.hom.app r)).inv
    let m := (p.hom.naturality u).inv ▷ q.hom.app r
    let n := (α_ (X.val.map u) (p.hom.app r) (q.hom.app r)).hom
    first
    | rfl
    | change (((i ≫ j) ≫ k) ≫ m) ≫ n = i ≫ j ≫ k ≫ m ≫ n
      simp only [Category.assoc]

def onRoute (f f' : Change J T E) (a : f.val ⟶ f'.val) :
    route J T E f.val f.property ⟶ route J T E f'.val f'.property :=
  preLeg (restriction T E) (pullCell f f' a)

def onExtension (f f' : Change J T E) (a : f.val ⟶ f'.val) :
    trSite hc f ⟶ trSite hc f' :=
  postLeg (onRoute f f' a) (inverseRestriction J E (supply J E hc))

def pullIdentity (f : Change J T E) (X : AdmissibleOnly T E) :
    (pullCell f f (𝟙 f.val)).app X ≅ 𝟙 ((basePull f).obj X) :=
  wrapIso (StrongTransPostcomposition.identityIso f.val X.val)

def pullVertical (f f' f'' : Change J T E) (a : f.val ⟶ f'.val)
    (b : f'.val ⟶ f''.val) (X : AdmissibleOnly T E) :
    (pullCell f f'' (a ≫ b)).app X ≅
      (pullCell f f' a).app X ≫ (pullCell f' f'' b).app X :=
  wrapIso (realizeLink (postPair X.val a b))

abbrev extendAt := inverseRestriction J E (supply J E hc)

def extensionIdentity (f : Change J T E) (X : Extensions T E) :
    (onExtension hc f f (𝟙 f.val)).app X ≅ 𝟙 ((trSite hc f).obj X) :=
  ((extendAt (J := J) hc).mapFunctor _ _).mapIso (pullIdentity f ((restriction T E).obj X)) ≪≫
    (extendAt (J := J) hc).mapId _

def extensionVertical (f f' f'' : Change J T E) (a : f.val ⟶ f'.val)
    (b : f'.val ⟶ f''.val) (X : Extensions T E) :
    (onExtension hc f f'' (a ≫ b)).app X ≅
      (onExtension hc f f' a).app X ≫ (onExtension hc f' f'' b).app X :=
  ((extendAt (J := J) hc).mapFunctor _ _).mapIso (pullVertical f f' f'' a b ((restriction T E).obj X)) ≪≫
    (extendAt (J := J) hc).mapComp _ _

def horizontalAt (f f' : Change J T E) (g g' : Change T S E)
    (a : f.val ⟶ f'.val) (b : g.val ⟶ g'.val) (X : AdmissibleOnly S E) :
    Link ((pullCell (joinSites f g) (joinSites f' g') (early a b)).app X).hom
      (early a (postLeg b X.val)) :=
  linkChain (postPair X.val (postLeg a g.val) (preLeg f'.val b))
    (linkPair (postTwice a g.val X.val) (unshift (mixed f'.val b X.val)))

def routeSquare (f f' : Change J T E) (a : f.val ⟶ f'.val) :=
  swapCell (onRoute f f' a) (counitEquivalence (completePresentation J E hc)).hom

def routeIdentity {A B : Pseudofunctor (Extensions T E) (AdmissibleOnly J E)}
    (p : A ⟶ B) : Link (postLeg p (Pseudofunctor.id _)) p := by
  refine fromFields (rightIdentity A) (rightIdentity B) HEq.rfl ?_
  apply heq_of_eq
  funext x y d
  apply Iso.ext
  change 𝟙 _ ≫ (p.naturality d).hom ≫ 𝟙 _ = (p.naturality d).hom
  rw [Category.id_comp,Category.comp_id]

def restrictedSquare (f f' : Change J T E) (a : f.val ⟶ f'.val) :
    Link (postLeg (onExtension hc f f' a) (restriction J E) ≫
      (baseSquare J T E hc f'.val f'.property).hom)
      ((baseSquare J T E hc f.val f.property).hom ≫ onRoute f f' a) :=
  let H := extendAt (J := J) hc
  let D := restriction J E
  let z := counitEquivalence (completePresentation J E hc)
  linkChain (linkPair (postTwice (onRoute f f' a) H D)
    (unshift (squareLink _ H D z)))
    (linkChain (fixed (routeSquare hc f f' a))
      (linkPair (squareLink _ H D z)
        (routeIdentity (onRoute f f' a))))

universe d₁₀ d₂₀ c₁₀ c₂₀
/-- Reversibility of a 1-cell up to invertible 2-cells in both orders. -/
def hasReturn {D : Type t} [Bicategory.{d₁₀,d₂₀} D] {X Y : D} (p : X ⟶ Y) : Prop :=
  ∃ q : Y ⟶ X, Nonempty (p ≫ q ≅ 𝟙 X) ∧ Nonempty (q ≫ p ≅ 𝟙 Y)

theorem returnAlong {D : Type t} [Bicategory.{d₁₀,d₂₀} D]
    {C : Type l} [Bicategory.{c₁₀,c₂₀} C] (H : Pseudofunctor D C)
    (localEq : ∀ X Y, (H.mapFunctor X Y).IsEquivalence) {X Y : D} (p : X ⟶ Y) :
    hasReturn (H.map p) ↔ hasReturn p := by
  constructor
  · rintro ⟨r,⟨s⟩,⟨t'⟩⟩
    let G := H.mapFunctor Y X
    letI : G.IsEquivalence := localEq Y X
    letI : (H.mapFunctor X X).IsEquivalence := localEq X X
    letI : (H.mapFunctor Y Y).IsEquivalence := localEq Y Y
    let q := G.asEquivalence.inverse.obj r
    let e : H.map q ≅ r := G.asEquivalence.counitIso.app r
    exact ⟨q,⟨(H.mapFunctor X X).preimageIso
      (H.mapComp p q ≪≫ Bicategory.whiskerLeftIso (H.map p) e ≪≫ s ≪≫ (H.mapId X).symm)⟩,
      ⟨(H.mapFunctor Y Y).preimageIso
      (H.mapComp q p ≪≫ Bicategory.whiskerRightIso e (H.map p) ≪≫ t' ≪≫ (H.mapId Y).symm)⟩⟩
  · rintro ⟨q,⟨s⟩,⟨t'⟩⟩
    exact ⟨H.map q,⟨(H.mapComp p q).symm ≪≫ (H.mapFunctor X X).mapIso s ≪≫ H.mapId X⟩,
      ⟨(H.mapComp q p).symm ≪≫ (H.mapFunctor Y Y).mapIso t' ≪≫ H.mapId Y⟩⟩

theorem siteIrreversible (f f' : Change J T E) (a : f.val ⟶ f'.val) (X : Extensions T E) :
    ¬ hasReturn ((onExtension hc f f' a).app X) ↔ ¬ hasReturn ((onRoute f f' a).app X) :=
  not_congr (returnAlong (extendAt (J := J) hc) (completeUniversal J E hc).2.1
    ((onRoute f f' a).app X))

theorem irreversibleExtension {X Y : AdmissibleOnly J E} {p q : X ⟶ Y} (m : p ⟶ q) :
    ¬ IsIso ((extendAt (J := J) hc).map₂ m) ↔ ¬ IsIso m := by
  let H := (extendAt (J := J) hc).mapFunctor X Y
  letI : H.IsEquivalence := (completeUniversal J E hc).2.1 X Y
  change ¬ IsIso (H.map m) ↔ _
  exact not_congr ⟨fun _ => isIso_of_reflects_iso m H,fun _ => inferInstance⟩

universe a₁ b₁ c₁ d₁
variable {B : Type a₁} [Category.{b₁} B] {A : Type c₁} [Category.{d₁} A]

theorem extensionShapes (j : B ⥤ A) {X Y : AdmissibleOnly J E} (Q : B ⥤ (X ⟶ Y)) :
    fills j (Q ⋙ (extendAt (J := J) hc).mapFunctor X Y) ↔ fills j Q := by
  let H := (extendAt (J := J) hc).mapFunctor X Y
  letI : H.IsEquivalence := (completeUniversal J E hc).2.1 X Y
  exact reflectFill j Q H H.asEquivalence.inverse H.asEquivalence.unitIso.symm

variable (f f' f'' : Change J T E) (g g' : Change T S E) (h : Change S R E) (i : Change R V E)

theorem twoCellUniversal (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val)
    (d : g.val ⟶ g'.val) (P : Pseudofunctor (Index L) E) (j : B ⥤ A) :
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
  ⟨⟨onExtension hc f f' a⟩,⟨restrictedSquare hc f f' a⟩,
    fun X => ⟨extensionIdentity hc f X⟩,fun X => ⟨extensionVertical hc f f' f'' a b X⟩,
    fun X => ⟨horizontalAt f f' g g' a d X⟩,
    fun X => siteIrreversible hc f f' a X,
    fun _ _ _ _ m => irreversibleExtension hc m,fun _ _ Q => extensionShapes hc j Q,
    indexedUniversal hc f g h i P⟩

#print axioms basePull
#print axioms cellExt
#print axioms wrapIso
#print axioms actAt
#print axioms exchangeAt
#print axioms pullCell
#print axioms onRoute
#print axioms onExtension
#print axioms pullIdentity
#print axioms pullVertical
#print axioms extendAt
#print axioms extensionIdentity
#print axioms extensionVertical
#print axioms horizontalAt
#print axioms routeSquare
#print axioms routeIdentity
#print axioms restrictedSquare
#print axioms hasReturn
#print axioms returnAlong
#print axioms siteIrreversible
#print axioms irreversibleExtension
#print axioms extensionShapes
#print axioms twoCellUniversal
end Action
end
end KUOS.Architecture.DependentOriginationEtaV152
