import KUOS.Architecture.QiC60PhasePathsV7_135
import KUOS.Architecture.DependentOriginationEtaV153

/-! Associativity, interchange and C60 observation descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV154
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

section Coherence
universe a₀ b₀ c₀ d₀ e₀ f₀
variable {D : Type a₀} [Bicategory.{c₀,b₀} D]
  {C : Type d₀} [Bicategory.{f₀,e₀} C] (H : Pseudofunctor D C)
  {X Y Z W : D} (p : X ⟶ Y) (q : Y ⟶ Z) (r : Z ⟶ W)

theorem mappedAssoc :
    H.map₂ (α_ p q r).hom ≫ (H.mapComp p (q ≫ r)).hom ≫
      H.map p ◁ (H.mapComp q r).hom =
    (H.mapComp (p ≫ q) r).hom ≫ (H.mapComp p q).hom ▷ H.map r ≫
      (α_ (H.map p) (H.map q) (H.map r)).hom := by
  rw [H.map₂_associator]
  simp only [Category.assoc,Iso.inv_hom_id_assoc,← Bicategory.whiskerLeft_comp,
    Iso.inv_hom_id,Bicategory.whiskerLeft_id,Category.comp_id]

theorem liftAssoc {s : X ⟶ Z} {t' : Y ⟶ W} {l' r' : X ⟶ W}
    (m : l' ⟶ r') (x : s ⟶ p ≫ q) (y : t' ⟶ q ≫ r)
    (i : l' ⟶ s ≫ r) (j : r' ⟶ p ≫ t')
    (e : m ≫ j ≫ p ◁ y = i ≫ x ▷ r ≫ (α_ p q r).hom) :
    H.map₂ m ≫ (H.map₂ j ≫ (H.mapComp p t').hom) ≫
      H.map p ◁ (H.map₂ y ≫ (H.mapComp q r).hom) =
    (H.map₂ i ≫ (H.mapComp s r).hom) ≫
      (H.map₂ x ≫ (H.mapComp p q).hom) ▷ H.map r ≫
        (α_ (H.map p) (H.map q) (H.map r)).hom := by
  have k := congrArg (fun n => H.map₂ n ≫ (H.mapComp p (q ≫ r)).hom ≫
    H.map p ◁ (H.mapComp q r).hom) e
  simp only [PrelaxFunctor.map₂_comp,H.map₂_whisker_left,H.map₂_whisker_right,
    Category.assoc,mappedAssoc,Iso.inv_hom_id_assoc] at k
  simpa only [Bicategory.whiskerLeft_comp,Bicategory.comp_whiskerRight,Category.assoc] using k
end Coherence

section Sites
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f f' f'' : Change J T E) (g g' : Change T S E)

variable (f₃ : Change J T E)
  (a : f.val ⟶ f'.val) (b : f'.val ⟶ f''.val) (c : f''.val ⟶ f₃.val)

def pullIso {p q : f.val ⟶ f'.val} (m : p ≅ q) : pullCell f f' p ≅ pullCell f f' q := by
  refine Pseudofunctor.StrongTrans.isoMk (fun X => wrapIso
    (StrongTransPostcomposition.iso X.val m)) ?_
  intro X Y u'
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  let t' := m.hom.as.app i
  refine flipSquare (u'.hom.naturality (p.app i)) (u'.hom.naturality (q.app i)).symm
    (u'.hom.app _ ◁ Y.val.map₂ t') (X.val.map₂ t' ▷ u'.hom.app _) ?_
  exact (u'.hom.naturality_naturality t').symm

def extensionIso {p q : f.val ⟶ f'.val} (m : p ≅ q) :
    onExtension hc f f' p ≅ onExtension hc f f' q :=
  StrongTransPostcomposition.iso (extendAt (J := J) hc)
    (preIso (restriction T E) (pullIso f f' m))

theorem pullAssociativity :
    (pullIso f f₃ (α_ a b c)).hom ≫ (pullCompIso f f' f₃ a (b ≫ c)).hom ≫
      pullCell f f' a ◁ (pullCompIso f' f'' f₃ b c).hom =
    (pullCompIso f f'' f₃ (a ≫ b) c).hom ≫
      (pullCompIso f f' f'' a b).hom ▷ pullCell f'' f₃ c ≫
        (α_ (pullCell f f' a) (pullCell f' f'' b) (pullCell f'' f₃ c)).hom := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  exact mappedAssoc X.val (a.app i) (b.app i) (c.app i)

theorem verticalAssociativity :
    (extensionIso hc f f₃ (α_ a b c)).hom ≫ (extensionCompIso hc f f' f₃ a (b ≫ c)).hom ≫
      onExtension hc f f' a ◁ (extensionCompIso hc f' f'' f₃ b c).hom =
    (extensionCompIso hc f f'' f₃ (a ≫ b) c).hom ≫
      (extensionCompIso hc f f' f'' a b).hom ▷ onExtension hc f'' f₃ c ≫
        (α_ (onExtension hc f f' a) (onExtension hc f' f'' b) (onExtension hc f'' f₃ c)).hom := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  let Y := (restriction T E).obj X
  exact liftAssoc (extendAt (J := J) hc) ((pullCell f f' a).app Y)
    ((pullCell f' f'' b).app Y) ((pullCell f'' f₃ c).app Y)
    ((pullIso f f₃ (α_ a b c)).hom.as.app Y)
    ((pullCompIso f f' f'' a b).hom.as.app Y)
    ((pullCompIso f' f'' f₃ b c).hom.as.app Y)
    ((pullCompIso f f'' f₃ (a ≫ b) c).hom.as.app Y)
    ((pullCompIso f f' f₃ a (b ≫ c)).hom.as.app Y)
    (congrArg (fun m => m.as.app Y) (pullAssociativity f f' f'' f₃ a b c))

section Pasting
universe x₁ x₂ x₃ y₁ y₂ y₃ z₁ z₂ z₃
variable {X : Type x₁} [Bicategory.{x₃,x₂} X] {Y : Type y₁} [Bicategory.{y₃,y₂} Y]
  {Z : Type z₁} [Bicategory.{z₃,z₂} Z]
  {U V : Pseudofunctor X Y} {F G : Pseudofunctor Y Z}
  {p q : U ⟶ V} {l' r' : F ⟶ G}

def afterIso (H : Pseudofunctor Y Z) (z : p ≅ q) : postLeg p H ≅ postLeg q H :=
  StrongTransPostcomposition.iso H z

def crosses (z : p ≅ q) (i j : l' ≅ r') : Prop :=
  i = j ∧
  postLeg p F ◁ (preIso V i).hom ≫ (afterIso F z).hom ▷ preLeg V r' =
    (afterIso F z).hom ▷ preLeg V l' ≫ postLeg q F ◁ (preIso V j).hom

theorem crossOfEq (z : p ≅ q) (i j : l' ≅ r') (e : i.hom = j.hom) :
    crosses z i j := by
  have h : i = j := Iso.ext e
  subst j
  exact ⟨rfl,Bicategory.whisker_exchange _ _⟩
end Pasting

variable (d : g.val ⟶ g'.val)
  {P Q : Type u} [Category.{u} P] [Category.{u} Q]
  {A : GrothendieckTopology P} {B : GrothendieckTopology Q}
  (s : Change A B E) (t' : Change B R E) (h : Change R V E) (i : Change V J E)

theorem horizontalTriangle :
    crosses (nativeHorizontal hc f f' g g' a d)
      (along (compareLeft hc h i) (compareRight hc h i)
        (modelL hc h i ≪≫ (modelR hc h i).symm) ≪≫
        (compareRight hc h i ≪≫ modelR hc h i))
      (compareLeft hc h i ≪≫ modelL hc h i) :=
  crossOfEq _ _ _ (actualTriangle hc h i)

theorem horizontalPentagon :
    crosses (nativeHorizontal hc f f' g g' a d)
      (transported32 hc s t' h i ≪≫ transported21 hc s t' h i ≪≫ transported10 hc s t' h i)
      (transported34 hc s t' h i ≪≫ transported40 hc s t' h i) :=
  crossOfEq _ _ _ (actualPentagon hc s t' h i)

theorem higherSiteCoherence :
    Nonempty (onExtension hc f f₃ ((a ≫ b) ≫ c) ≅ onExtension hc f f₃ (a ≫ b ≫ c)) ∧
    (extensionIso hc f f₃ (α_ a b c)).hom ≫ (extensionCompIso hc f f' f₃ a (b ≫ c)).hom ≫
      onExtension hc f f' a ◁ (extensionCompIso hc f' f'' f₃ b c).hom =
    (extensionCompIso hc f f'' f₃ (a ≫ b) c).hom ≫
      (extensionCompIso hc f f' f'' a b).hom ▷ onExtension hc f'' f₃ c ≫
        (α_ (onExtension hc f f' a) (onExtension hc f' f'' b) (onExtension hc f'' f₃ c)).hom ∧
    crosses (nativeHorizontal hc f f' g g' a d)
      (along (compareLeft hc h i) (compareRight hc h i)
        (modelL hc h i ≪≫ (modelR hc h i).symm) ≪≫
        (compareRight hc h i ≪≫ modelR hc h i))
      (compareLeft hc h i ≪≫ modelL hc h i) ∧
    crosses (nativeHorizontal hc f f' g g' a d)
      (transported32 hc s t' h i ≪≫ transported21 hc s t' h i ≪≫ transported10 hc s t' h i)
      (transported34 hc s t' h i ≪≫ transported40 hc s t' h i) :=
  ⟨⟨extensionIso hc f f₃ (α_ a b c)⟩,verticalAssociativity hc f f' f'' f₃ a b c,
   horizontalTriangle hc f f' g g' a d h i,horizontalPentagon hc f f' g g' a d s t' h i⟩
end Sites

section Incidence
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

theorem incidenceAllShapes :
    SelectedV7135Local F ↔
      ∀ (D : Type u₁) [Category.{u₂} D] (Z : Type u₃) [Category.{u₄} Z]
        (j : D ⥤ Z) (Q : D ⥤ A), fills j (Q ⋙ F) → fills j Q := by
  rw [selectedV7135Retract,allTestsIff]
  constructor <;> rintro ⟨L,⟨e⟩⟩ <;> exact ⟨L,⟨e.symm⟩⟩

theorem incidencePreserves (loc : SelectedV7135Local F)
    {D : Type v} [Category.{t} D] {Z : Type w} [Category.{l} Z]
    (j : D ⥤ Z) (Q : D ⥤ A) {X : A} (p q : X ⟶ X) :
    (fills j (Q ⋙ F) ↔ fills j Q) ∧ SelectedV7133Keep F p q := by
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract F).mp loc
  exact ⟨reflectFill j Q F L e.symm,selectedV7134Split F L e p q⟩

theorem incidenceFailure (bad : ¬ SelectedV7135Local F) :
    ¬ fills F (𝟭 A) ∧ fills F ((𝟭 A) ⋙ F) := by
  apply (universalLoss F).mp
  rintro ⟨L,⟨e⟩⟩
  exact bad ((selectedV7135Retract F).mpr ⟨L,⟨e.symm⟩⟩)

theorem localOfEquivalence [F.IsEquivalence] : SelectedV7135Local F :=
  (selectedV7135Retract F).mpr ⟨F.asEquivalence.inverse,⟨F.asEquivalence.unitIso⟩⟩

theorem doIncidence {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
    (E : Type w) [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E) :
    (∀ X Y, SelectedV7135Local ((restriction J E).mapFunctor X Y)) ∧
    (∀ X Y, SelectedV7135Local ((extendAt (J := J) hc).mapFunctor X Y)) := by
  constructor
  · intro X Y
    letI := restrictionLocal J E X Y
    exact localOfEquivalence _
  · intro X Y
    letI : ((extendAt (J := J) hc).mapFunctor X Y).IsEquivalence :=
      (completeUniversal J E hc).2.1 X Y
    exact localOfEquivalence _

section Evidence
variable {C : Type} [Category.{0} C] {X : C} (p q : X ⟶ X)

theorem apartIff : SelectedV7125Apart p q ↔ ¬ SelectedV7133Fill p q := by
  constructor
  · rintro h ⟨Y,i,j,e⟩
    exact h ⟨Y,q ≫ j,⟨i,e⟩,⟨j,rfl⟩⟩
  · rintro h ⟨Y,m,⟨i,e⟩,⟨j,d⟩⟩
    exact h ⟨Y,i,j,e.trans d.symm⟩

theorem separateWords (h : SelectedV7125Apart p q) :
    Function.Injective (fun w : List Bool => fun n : ℕ => SelectedV7131Out p q (w.drop n)) := by
  intro x y e
  apply selectedV7133Tail
  intro n
  rw [← selectedV7131Detect p q h,← selectedV7131Detect p q h]
  exact congrFun e n

def retainsFork {Z : Type} [Category.{0} Z] {Y : Z} (i j : Y ⟶ Y) : Prop :=
  ¬ SelectedV7133Fill i j ∧ ¬ IsIso i ∧ ¬ IsIso j ∧ i ≫ j ≠ j ≫ i ∧
  Function.Injective (fun w : List Bool => fun n : ℕ => SelectedV7131Out i j (w.drop n))

theorem forkEvidence (h : SelectedV7125Apart p q) : retainsFork p q := by
  have bad := (apartIff p q).mp h
  refine ⟨bad,?_,?_,fun e => bad ⟨X,q,p,e⟩,separateWords p q h⟩
  · intro hp
    exact bad ⟨X,inv p ≫ q,𝟙 X,by rw [IsIso.hom_inv_id_assoc,Category.comp_id]⟩
  · intro hq
    exact bad ⟨X,𝟙 X,inv q ≫ p,by rw [IsIso.hom_inv_id_assoc,Category.comp_id]⟩

theorem forkTransport {Z : Type} [Category.{0} Z] (H : C ⥤ Z)
    (loc : SelectedV7135Local H) (h : SelectedV7125Apart p q) :
    retainsFork (H.map p) (H.map q) := by
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract H).mp loc
  exact forkEvidence _ _ ((apartIff _ _).mpr
    ((selectedV7134Split H L e p q).2.1 ((apartIff p q).mp h)))

end Evidence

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



theorem genuineDescent {r s : Rte} (f : Tri r s) {I : Type} (U : Set I) (hu : U.Nonempty) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      (∀ (Z : Type) [Category.{0} Z] (H : Space₅ f f ⥤ Z), SelectedV7135Local H →
        retainsFork (H.map i.val.1) (H.map i.val.2)) ∧
      ∃ decoder : ((SelectedV7130Eta U).obj (SelectedV7130Star U) ⟶
        (SelectedV7130Eta U).obj (SelectedV7130Star U)) → Dart → List Bool,
        (∀ y, SelectedV7135Glue (decoder y)) ∧
        ∀ b : Dart, Function.LeftInverse (fun y => decoder y b) (SelectedV7135Eta U) := by
  obtain ⟨X,⟨i⟩,_⟩ := selectedV7133Native f
  obtain ⟨dec,hg,hs⟩ := (selectedV7135Incidence i U).mp hu
  exact ⟨X,i,forkEvidence _ _ i.property.2.2,
    fun _ _ H loc => forkTransport _ _ H loc i.property.2.2,
    dec,hg,fun b => selectedV7135History i _ dec hg hs b⟩

end Native
end Incidence

#print axioms mappedAssoc
#print axioms liftAssoc
#print axioms pullIso
#print axioms extensionIso
#print axioms pullAssociativity
#print axioms verticalAssociativity
#print axioms afterIso
#print axioms crosses
#print axioms crossOfEq
#print axioms horizontalTriangle
#print axioms horizontalPentagon
#print axioms higherSiteCoherence
#print axioms incidenceAllShapes
#print axioms incidencePreserves
#print axioms incidenceFailure
#print axioms localOfEquivalence
#print axioms doIncidence
#print axioms apartIff
#print axioms separateWords
#print axioms retainsFork
#print axioms forkEvidence
#print axioms forkTransport
#print axioms genuineDescent
end
end KUOS.Architecture.DependentOriginationEtaV154
