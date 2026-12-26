import KUOS.Architecture.QiC60PhaseUniversalV7_136
import KUOS.Architecture.DependentOriginationEtaV154

/-! The pseudofunctor on changes of site, internal squares, and partial C60 observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV155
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
set_option maxHeartbeats 2800000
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

open KUOS.Architecture.DependentOriginationEtaV153

open KUOS.Architecture.DependentOriginationEtaV154

section Sites
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

abbrev SiteChanges (J : GrothendieckTopology K) (T : GrothendieckTopology L)
    (E : Type w) [Bicategory.{u,u} E] :=
  InducedBicategory _ (fun f : Change J T E => f.val)

def pullModification (f g : Change J T E) {a b : f.val ⟶ g.val} (m : a ⟶ b) :
    pullCell f g a ⟶ pullCell f g b where
  as.app X := ⟨⟨StrongTransPostcomposition.modification X.val m.as⟩⟩
  as.naturality := by
    intro X Y u'
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro i
    let t' := m.as.app i
    refine flipSquare (u'.hom.naturality (a.app i)) (u'.hom.naturality (b.app i)).symm
      (u'.hom.app _ ◁ Y.val.map₂ t') (X.val.map₂ t' ▷ u'.hom.app _) ?_
    exact (u'.hom.naturality_naturality t').symm

def moveModification (f g : Change J T E) {a b : f.val ⟶ g.val} (m : a ⟶ b) :
    onExtension hc f g a ⟶ onExtension hc f g b :=
  ⟨StrongTransPostcomposition.modification (extendAt (J := J) hc)
    (StrongTransPrecomposition.modification (restriction T E) (pullModification f g m).as)⟩

def atContext (X : AdmissibleOnly T E) :
    Pseudofunctor (SiteChanges J T E) (AdmissibleOnly J E) where
  obj f := (basePull f).obj X
  map {f g} a := (pullCell f g a.hom).app X
  map₂ {f g a b} m := (pullModification f g m.hom).as.app X
  mapId f := pullIdentity f X
  mapComp {f g h} a b := pullVertical f g h a.hom b.hom X
  map₂_id := by
    intro f g a
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_id (a.hom.app x)
  map₂_comp := by
    intro f g a b c m n
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_comp (m.hom.as.app x) (n.hom.as.app x)
  map₂_whisker_left := by
    intro f g h a b c m
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_whisker_left (a.hom.app x) (m.hom.as.app x)
  map₂_whisker_right := by
    intro f g h a b m c
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_whisker_right (m.hom.as.app x) (c.hom.app x)
  map₂_associator := by
    intro f g h i a b c
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_associator (a.hom.app x) (b.hom.app x) (c.hom.app x)
  map₂_left_unitor := by
    intro f g a
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_left_unitor (a.hom.app x)
  map₂_right_unitor := by
    intro f g a
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    exact X.val.map₂_right_unitor (a.hom.app x)

def atExtension (X : Extensions T E) :
    Pseudofunctor (SiteChanges J T E) (Extensions J E) :=
  (atContext (J := J) ((restriction T E).obj X)).comp (extendAt (J := J) hc)

def siteAction (J : GrothendieckTopology K) (T : GrothendieckTopology L) :
    Pseudofunctor (SiteChanges J T E) (Pseudofunctor (Extensions T E) (Extensions J E)) where
  obj f := trSite hc f
  map {f g} a := onExtension hc f g a.hom
  map₂ {f g a b} m := moveModification hc f g m.hom
  mapId f := extensionUnitIso hc f
  mapComp {f g h} a b := extensionCompIso hc f g h a.hom b.hom
  map₂_id := by
    intro f g a
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_id a
  map₂_comp := by
    intro f g a b c m n
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_comp m n
  map₂_whisker_left := by
    intro f g h a b c m
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_whisker_left a m
  map₂_whisker_right := by
    intro f g h a b m c
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_whisker_right m c
  map₂_associator := by
    intro f g h i a b c
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_associator a b c
  map₂_left_unitor := by
    intro f g a
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_left_unitor a
  map₂_right_unitor := by
    intro f g a
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    exact (atExtension (J := J) hc X).map₂_right_unitor a

theorem actionAgrees (f g : SiteChanges J T E) (a : f ⟶ g) :
    (siteAction hc J T).map a = onExtension hc f g a.hom := rfl

end Sites

section Pasting
universe x₁ x₂ x₃ y₁ y₂ y₃ z₁ z₂ z₃
variable {X : Type x₁} [Bicategory.{x₃,x₂} X] {Y : Type y₁} [Bicategory.{y₃,y₂} Y]
  {Z : Type z₁} [Bicategory.{z₃,z₂} Z]
  {U V : Pseudofunctor X Y} {F G : Pseudofunctor Y Z}
  {p q : U ⟶ V} {l' r' : F ⟶ G}


def afterCell (H : Pseudofunctor Y Z) (m : p ⟶ q) : postLeg p H ⟶ postLeg q H :=
  ⟨StrongTransPostcomposition.modification H m.as⟩

def beforeCell (A : Pseudofunctor X Y) (n : l' ⟶ r') : preLeg A l' ⟶ preLeg A r' :=
  ⟨StrongTransPrecomposition.modification A n.as⟩

theorem swapFirst (m : p ⟶ q) (b : F ⟶ G) :
    afterCell F m ▷ preLeg V b ≫ (swapCell q b).hom =
      (swapCell p b).hom ≫ preLeg U b ◁ afterCell G m := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact b.naturality_naturality (m.as.app x)

theorem swapSecond (a : U ⟶ V) (n : l' ⟶ r') :
    postLeg a F ◁ beforeCell V n ≫ (swapCell a r').hom =
      (swapCell a l').hom ≫ beforeCell U n ▷ postLeg a G := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact n.as.naturality (a.app x)

def faces (m : p ⟶ q) (n : l' ⟶ r') : Prop :=
  (postLeg p F ◁ beforeCell V n ≫ afterCell F m ▷ preLeg V r' =
    afterCell F m ▷ preLeg V l' ≫ postLeg q F ◁ beforeCell V n) ∧
  (preLeg U l' ◁ afterCell G m ≫ beforeCell U n ▷ postLeg q G =
    beforeCell U n ▷ postLeg p G ≫ preLeg U r' ◁ afterCell G m) ∧
  (postLeg p F ◁ beforeCell V n ≫ afterCell F m ▷ preLeg V r' ≫ (swapCell q r').hom =
    (swapCell p l').hom ≫ preLeg U l' ◁ afterCell G m ≫ beforeCell U n ▷ postLeg q G)

theorem allFaces (m : p ⟶ q) (n : l' ⟶ r') : faces m n := by
  refine ⟨Bicategory.whisker_exchange _ _, Bicategory.whisker_exchange _ _,?_⟩
  rw [← Category.assoc,Bicategory.whisker_exchange,Category.assoc,swapSecond,
    ← Category.assoc,swapFirst,Category.assoc]

end Pasting

section Universal
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f f' f'' : Change J T E) (g g' : Change T S E)



universe a₁ b₁ c₁ d₁
variable {B : Type a₁} [Category.{b₁} B] {A : Type c₁} [Category.{d₁} A]
  (h : Change S R E) (i : Change R V E)


universe z₄ z₅ z₆
def internalNaturality (a : f.val ⟶ f'.val) (d : g.val ⟶ g'.val) : Prop :=
  ∀ (Z : Type z₄) [Bicategory.{z₆,z₅} Z]
    (F G : Pseudofunctor (Extensions J E) Z) (l' r' : F ⟶ G) (n : l' ⟶ r'),
    faces (nativeHorizontal hc f f' g g' a d).hom n

theorem siteUniversal155 (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val)
    (d : g.val ⟶ g'.val) (P : Pseudofunctor (Index L) E) (j : B ⥤ A) :
    (∃ D : Pseudofunctor (SiteChanges J T E) (Pseudofunctor (Extensions T E) (Extensions J E)),
      (∀ k, D.obj k = trSite hc k) ∧ D = siteAction hc J T) ∧
    internalNaturality hc f f' g g' a d ∧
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
  ⟨⟨siteAction hc J T,fun _ => rfl,rfl⟩,
    fun _ _ _ _ _ _ n => allFaces _ n,globalSiteUniversal hc f f' f'' g g' h i a b d P j⟩
end Universal

section Incidence
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675

universe u₁ u₂ u₃ u₄
variable {A : Type u₁} [Category.{u₂} A] {B : Type u₃} [Category.{u₄} B] (F : A ⥤ B)


theorem generatorDescent (L : B ⥤ A) (e : ∀ X, X ≅ L.obj (F.obj X))
    (G : ∀ {X Y : A}, (X ⟶ Y) → Prop)
    (gen : ∀ (P : ∀ {X Y : A}, (X ⟶ Y) → Prop),
      (∀ X, P (𝟙 X)) → (∀ {X Y : A} (f : X ⟶ Y), G f → P f) →
      (∀ {X Y Z : A} (f : X ⟶ Y) (g : Y ⟶ Z), P f → P g → P (f ≫ g)) →
      ∀ {X Y : A} (f : X ⟶ Y), P f)
    (r : ∀ {X Y : A}, (X ⟶ Y) → Dart → (L.obj (F.obj X) ⟶ L.obj (F.obj Y)))
    (glue : ∀ {X Y : A} (f : X ⟶ Y), G f → SelectedV7135Glue (r f))
    (read : ∀ {X Y : A} (f : X ⟶ Y), G f → ∃ a, r f a = L.map (F.map f))
    (test : ∀ {X Y : A} (f : X ⟶ Y), G f → ∃ b, f ≫ (e Y).hom = (e X).hom ≫ r f b) :
    SelectedV7135Local F ∧
    ∀ (D : Type u₁) [Category.{u₂} D] (Z : Type u₃) [Category.{u₄} Z]
      (j : D ⥤ Z) (Q : D ⥤ A), fills j (Q ⋙ F) → fills j Q := by
  have h := selectedV7136Generators F L e G gen r glue read test
  exact ⟨h,(incidenceAllShapes F).mp h⟩

theorem successiveCovers {C : Type w} [Category.{u} C] (H : B ⥤ C)
    (a : SelectedV7135Local F) (b : SelectedV7135Local H) :
    SelectedV7135Local (F ⋙ H) := by
  apply (incidenceAllShapes _).mpr
  intro D _ Z _ j Q h
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract F).mp a
  obtain ⟨M,⟨t'⟩⟩ := (selectedV7135Retract H).mp b
  apply (reflectFill j Q F L e.symm).mp
  apply (reflectFill j (Q ⋙ F) H M t'.symm).mp
  obtain ⟨X,⟨z⟩⟩ := h
  exact ⟨X,⟨z ≪≫ (Functor.associator Q F H).symm⟩⟩

theorem changedCoverObstruction {C : Type w} [Category.{u} C] (H : B ⥤ C)
    (a : SelectedV7135Local F) (b : SelectedV7135Local H)
    {D : Type v} [Category.{t} D] {Z : Type l} [Category.{u} Z]
    (j : D ⥤ Z) (Q : D ⥤ A) :
    ¬ fills j (Q ⋙ (F ⋙ H)) ↔ ¬ fills j Q := by
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract _).mp (successiveCovers F H a b)
  exact not_congr (reflectFill j Q (F ⋙ H) L e.symm)

theorem transportedDescent {K L : Type u} [Category.{u} K] [Category.{u} L]
    {J : GrothendieckTopology K} {T : GrothendieckTopology L}
    {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
    (f : Change J T E) (X Y : Extensions T E)
    (mid : SelectedV7135Local ((basePull f).mapFunctor
      ((restriction T E).obj X) ((restriction T E).obj Y))) :
    SelectedV7135Local ((trSite hc f).mapFunctor X Y) := by
  let x := (restriction T E).obj X
  let y := (restriction T E).obj Y
  let U := (basePull f).obj x
  let V := (basePull f).obj y
  exact successiveCovers _ _ (successiveCovers _ _ ((doIncidence T E hc).1 X Y) mid)
    ((doIncidence J E hc).2 U V)

section Joint
variable {I : Type v} [Category.{t} I] (O : A ⥤ (I ⥤ B))

theorem jointDetection (loc : SelectedV7135Local O) {X : A} (p : X ⟶ X) :
    ¬ IsIso p ↔ ∃ i, ¬ IsIso ((O.map p).app i) := by
  constructor
  · intro h
    obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract O).mp loc
    have bad := (selectedV7134Split O L e p p).2.2 h
    by_contra hn
    haveI : ∀ i, IsIso ((O.map p).app i) :=
      fun i => Classical.byContradiction (fun x => hn ⟨i,x⟩)
    exact bad (NatIso.isIso_of_isIso_app _)
  · rintro ⟨i,k⟩ hp
    exact k (by infer_instance)

theorem jointOrder (loc : SelectedV7135Local O) {X : A} (p q : X ⟶ X)
    (ne : p ≫ q ≠ q ≫ p) :
    ∃ i, (O.map p).app i ≫ (O.map q).app i ≠ (O.map q).app i ≫ (O.map p).app i := by
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract O).mp loc
  have bad := (selectedV7134Split O L e (p ≫ q) (q ≫ p)).1 ne
  rw [O.map_comp,O.map_comp] at bad
  by_contra hn
  apply bad
  apply NatTrans.ext
  funext i
  exact Classical.byContradiction (fun h => hn ⟨i,h⟩)
end Joint

section Memory
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) {I : Type v} (live : I → Set ℕ)

def jointReads (w : List Bool) :=
  fun k : I => fun n : live k => SelectedV7133Test G w (i,n.val)

theorem missingBit (n : ℕ) :
    ∃ x y : List Bool, x ≠ y ∧ ∀ m : ℕ, m ≠ n → (x.drop m).head? = (y.drop m).head? := by
  induction n with
  | zero =>
    refine ⟨[false],[true],by decide,?_⟩
    intro m h
    cases m with
    | zero => exact (h rfl).elim
    | succ m => simp
  | succ n ih =>
    obtain ⟨x,y,ne,h⟩ := ih
    refine ⟨false :: x,false :: y,fun e => ne (List.cons.inj e).2,?_⟩
    intro m hm
    cases m with
    | zero => rfl
    | succ m => exact h m (fun e => hm (congrArg Nat.succ e))

theorem readCriterion :
    Function.Injective (jointReads i live) ↔ ∀ n, ∃ k, n ∈ live k := by
  constructor
  · intro inj n
    by_contra hn
    obtain ⟨x,y,ne,h⟩ := missingBit n
    apply ne
    apply inj
    funext k m
    change SelectedV7131Out i.val.1 i.val.2 (x.drop m.val) =
      SelectedV7131Out i.val.1 i.val.2 (y.drop m.val)
    rw [selectedV7131Detect _ _ i.property.2.2,selectedV7131Detect _ _ i.property.2.2]
    exact h m.val (fun e => hn ⟨k,e ▸ m.property⟩)
  · intro cover x y eq
    apply separateWords _ _ i.property.2.2
    funext n
    obtain ⟨k,h⟩ := cover n
    exact congrFun (congrFun eq k) ⟨n,h⟩

theorem boundedLoss (k : ℕ) (cap : ∀ j, SelectedV7134Fits i k (live j)) :
    ¬ Function.Injective (jointReads i live) := by
  intro h
  obtain ⟨j,hj⟩ := (readCriterion i live).mp h k
  exact (Nat.lt_irrefl k) (selectedV7134Budget i (cap j) hj)

theorem survivingReads (keep : I → Prop) :
    (∃ dec, Function.LeftInverse dec (jointReads i (fun k : Subtype keep => live k.val))) ↔
      ∀ n, ∃ k, keep k ∧ n ∈ live k := by
  constructor
  · rintro ⟨dec,h⟩ n
    obtain ⟨k,e⟩ := (readCriterion i _).mp h.injective n
    exact ⟨k.val,k.property,e⟩
  · intro h
    refine ⟨_,Function.leftInverse_invFun ?_⟩
    apply (readCriterion i _).mpr
    intro n
    obtain ⟨k,hk,e⟩ := h n
    exact ⟨⟨k,hk⟩,e⟩

theorem finiteWindow (N : ℕ) (cover : ∀ n < N, ∃ k, n ∈ live k)
    {x y : List Bool} (hx : x.length ≤ N) (hy : y.length ≤ N)
    (eq : jointReads i live x = jointReads i live y) : x = y := by
  apply selectedV7133Tail
  intro n
  by_cases h : n < N
  · obtain ⟨k,hk⟩ := cover n h
    have e := congrFun (congrFun eq k) ⟨n,hk⟩
    change SelectedV7131Out i.val.1 i.val.2 (x.drop n) =
      SelectedV7131Out i.val.1 i.val.2 (y.drop n) at e
    rwa [selectedV7131Detect _ _ i.property.2.2,selectedV7131Detect _ _ i.property.2.2] at e
  · have a : (x.drop n).length = 0 := by rw [List.length_drop]; omega
    have b : (y.drop n).length = 0 := by rw [List.length_drop]; omega
    rw [List.length_eq_zero_iff.mp a,List.length_eq_zero_iff.mp b]
end Memory

section Native





variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Space₅" => SelectedV675Space

open scoped Classical




theorem genuineJoint {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      (∀ (I Z : Type) [Category.{0} I] [Category.{0} Z]
        (O : Space₅ f f ⥤ (I ⥤ Z)), SelectedV7135Local O →
          (∃ j, ¬ IsIso ((O.map i.val.1).app j)) ∧
          (∃ j, ¬ IsIso ((O.map i.val.2).app j)) ∧
          (∃ j, (O.map i.val.1).app j ≫ (O.map i.val.2).app j ≠
            (O.map i.val.2).app j ≫ (O.map i.val.1).app j) ∧
          ¬ SelectedV7133Fill (O.map i.val.1) (O.map i.val.2)) ∧
      (∀ (I : Type) (live : I → Set ℕ), Function.Injective (jointReads i live) ↔
        ∀ n, ∃ j, n ∈ live j) := by
  obtain ⟨X,⟨i⟩,_⟩ := selectedV7133Native f
  have h := forkEvidence _ _ i.property.2.2
  refine ⟨X,i,h,?_,fun I live => readCriterion i live⟩
  intro I Z _ _ O loc
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract O).mp loc
  exact ⟨(jointDetection O loc _).mp h.2.1,(jointDetection O loc _).mp h.2.2.1,
    jointOrder O loc _ _ h.2.2.2.1,(selectedV7134Split O L e _ _).2.1 h.1⟩
end Native
end Incidence

#print axioms SiteChanges
#print axioms pullModification
#print axioms moveModification
#print axioms atContext
#print axioms atExtension
#print axioms siteAction
#print axioms actionAgrees
#print axioms afterCell
#print axioms beforeCell
#print axioms swapFirst
#print axioms swapSecond
#print axioms faces
#print axioms allFaces
#print axioms internalNaturality
#print axioms siteUniversal155
#print axioms generatorDescent
#print axioms successiveCovers
#print axioms changedCoverObstruction
#print axioms transportedDescent
#print axioms jointDetection
#print axioms jointOrder
#print axioms jointReads
#print axioms missingBit
#print axioms readCriterion
#print axioms boundedLoss
#print axioms survivingReads
#print axioms finiteWindow
#print axioms genuineJoint
end
end KUOS.Architecture.DependentOriginationEtaV155
