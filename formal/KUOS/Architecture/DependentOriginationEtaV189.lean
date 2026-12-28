import KUOS.Architecture.DependentOriginationEtaV188

/-! Naturality of tree rotations, comparison and stochastic policies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV189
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
set_option maxHeartbeats 2300000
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

open KUOS.Architecture.DependentOriginationEtaV155

open KUOS.Architecture.DependentOriginationEtaV156
open KUOS.Architecture.DependentOriginationEtaV157

open KUOS.Architecture.DependentOriginationEtaV158

open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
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


open KUOS.Architecture.DependentOriginationEtaV161


open KUOS.Architecture.DependentOriginationEtaV162

open KUOS.Architecture.DependentOriginationEtaV163

open KUOS.Architecture.DependentOriginationEtaV164

open KUOS.Architecture.DependentOriginationEtaV165

open KUOS.Architecture.DependentOriginationEtaV166

open KUOS.Architecture.DependentOriginationEtaV167

open KUOS.Architecture.DependentOriginationEtaV168

open KUOS.Architecture.DependentOriginationEtaV168Supplement

open KUOS.Architecture.DependentOriginationEtaV169

open KUOS.Architecture.DependentOriginationEtaV170

open KUOS.Architecture.DependentOriginationEtaV171

open KUOS.Architecture.DependentOriginationEtaV172

open KUOS.Architecture.DependentOriginationEtaV173
open KUOS.Architecture.DependentOriginationEtaV174
open KUOS.Architecture.DependentOriginationEtaV175
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV178
open KUOS.Architecture.DependentOriginationEtaV179
open KUOS.Architecture.DependentOriginationEtaV180
set_option maxHeartbeats 2300000


open KUOS.Architecture.DependentOriginationEtaV181
open KUOS.Architecture.DependentOriginationEtaV182
open KUOS.Architecture.DependentOriginationEtaV183

open KUOS.Architecture.DependentOriginationEtaV184
open KUOS.Architecture.DependentOriginationEtaV185
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaV187
open KUOS.Architecture.DependentOriginationEtaV188
section Paste
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E F G H I J : D}
  {p p' : A ⟶ B} {q q' : C ⟶ E} {r r' : F ⟶ G}
  {s s' : B ⟶ H} {t t' : E ⟶ I}

def mix189 (u : p ≅ p') (v : s ≅ s') : p ≫ s ≅ p' ≫ s' :=
  Bicategory.whiskerRightIso u s ≪≫ Bicategory.whiskerLeftIso p' v
#print axioms mix189

def Sq189 (u : p ≅ p') (v : q ≅ q') (x : Link p q) (y : Link p' q') :=
  linkChain x (fixed v) = linkChain (fixed u) y
#print axioms Sq189

theorem stay189 (u : p ≅ p') : Sq189 u u (keep p) (keep p') := by
  change fixed (Iso.refl p ≪≫ u) = fixed (u ≪≫ Iso.refl p')
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp
#print axioms stay189

theorem rigid189 (x : Link p q) : Sq189 (Iso.refl _) (Iso.refl _) x x := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := x
  cases a
  cases b
  change fixed (i ≪≫ Iso.refl q) = fixed (Iso.refl p ≪≫ i)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp
#print axioms rigid189

theorem glue189 {u : p ≅ p'} {v : q ≅ q'} {w : r ≅ r'}
    {x : Link p q} {y : Link p' q'} {z : Link q r} {l : Link q' r'}
    (m : Sq189 u v x y) (n : Sq189 v w z l) :
    Sq189 u w (linkChain x z) (linkChain y l) := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := x
  obtain ⟨⟨d⟩,⟨e⟩,k⟩ := z
  cases a
  cases b
  cases d
  cases e
  obtain ⟨⟨_⟩,⟨_⟩,j⟩ := y
  obtain ⟨⟨_⟩,⟨_⟩,h⟩ := l
  have m' : i ≪≫ v = u ≪≫ j := congrArg realizeLink m
  have n' : k ≪≫ w = v ≪≫ h := congrArg realizeLink n
  change fixed ((i ≪≫ k) ≪≫ w) = fixed (u ≪≫ j ≪≫ h)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  rw [Iso.trans_assoc,n',← Iso.trans_assoc,m',Iso.trans_assoc]
#print axioms glue189

theorem reverse189 {u : p ≅ p'} {v : q ≅ q'} {x : Link p q} {y : Link p' q'}
    (m : Sq189 u v x y) : Sq189 v u (unshift x) (unshift y) := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := x
  cases a
  cases b
  obtain ⟨⟨_⟩,⟨_⟩,j⟩ := y
  have m' : i ≪≫ v = u ≪≫ j := congrArg realizeLink m
  change fixed (i.symm ≪≫ u) = fixed (v ≪≫ j.symm)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  have eq := congrArg (fun a => i.inv ≫ a.hom ≫ j.inv) m'
  simpa only [Iso.trans_hom,Iso.symm_hom,Category.assoc,Iso.inv_hom_id_assoc,
    Iso.hom_inv_id,Category.comp_id] using eq.symm
#print axioms reverse189

theorem side189 {u : p ≅ p'} {v : q ≅ q'} {a : s ≅ s'} {b : t ≅ t'}
    {x : Link p q} {y : Link p' q'} {z : Link s t} {l : Link s' t'}
    (m : Sq189 u v x y) (n : Sq189 a b z l) :
    Sq189 (mix189 u a) (mix189 v b) (linkPair x z) (linkPair y l) := by
  change linkChain (linkPair x z) (linkPair (fixed v) (fixed b)) =
    linkChain (linkPair (fixed u) (fixed a)) (linkPair y l)
  unfold Sq189 at m n
  rw [pair188,pair188,m,n]
#print axioms side189

theorem assoc189 {l l' : H ⟶ J} (u : p ≅ p') (v : s ≅ s') (w : l ≅ l') :
    Sq189 (mix189 (mix189 u v) w) (mix189 u (mix189 v w))
      (fixed (α_ p s l)) (fixed (α_ p' s' l')) := by
  change fixed ((α_ p s l) ≪≫ mix189 u (mix189 v w)) =
    fixed (mix189 (mix189 u v) w ≪≫ (α_ p' s' l'))
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  change (α_ p s l).hom ≫ u.hom ▷ (s ≫ l) ≫ p' ◁ (v.hom ▷ l ≫ s' ◁ w.hom) =
    ((u.hom ▷ s ≫ p' ◁ v.hom) ▷ l ≫ (p' ≫ s') ◁ w.hom) ≫ (α_ p' s' l').hom
  simp only [Bicategory.comp_whiskerRight,Bicategory.whiskerLeft_comp,Category.assoc]
  rw [Bicategory.associator_naturality_right,← Category.assoc ((p' ◁ v.hom) ▷ l),
    Bicategory.associator_naturality_middle,Category.assoc,← Category.assoc (u.hom ▷ s ▷ l),
    Bicategory.associator_naturality_left,Category.assoc]
#print axioms assoc189
end Paste

section Fields
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]


variable {A B A' B' : Pseudofunctor X Y} {F G F' G' : Pseudofunctor Y Z}
  {p p₁ : A ⟶ B} {p' p₂ : A' ⟶ B'} {q q₁ : F ⟶ G}

def post189 (H : Pseudofunctor Y Z) (u : p ≅ p₁) : postLeg p H ≅ postLeg p₁ H :=
  StrongTransPostcomposition.iso H u
#print axioms post189

theorem fields189 (s : A = A') (t : B = B')
    (i : HEq p.app p'.app) (j : HEq (@p.naturality) (@p'.naturality))
    (k' : HEq p₁.app p₂.app) (l : HEq (@p₁.naturality) (@p₂.naturality))
    (u : p ≅ p₁) (v : p' ≅ p₂)
    (eq : HEq u.hom.as.app v.hom.as.app) :
    Sq189 u v (fromFields s t i j) (fromFields s t k' l) := by
  cases s
  cases t
  have e : p = p' := transFields rfl rfl i j
  have h : p₁ = p₂ := transFields rfl rfl k' l
  subst p' p₂
  have a : u = v := by
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    exact congrFun (eq_of_heq eq)
  subst v
  change fixed (Iso.refl p ≪≫ u) = fixed (u ≪≫ Iso.refl p₁)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp
#print axioms fields189

theorem prePair189 {H : Pseudofunctor Y Z} {r r' : G ⟶ H}
    (U : Pseudofunctor X Y) (u : q ≅ q₁) (v : r ≅ r') :
    Sq189 (preIso U (mix189 u v)) (mix189 (preIso U u) (preIso U v))
      (prePair U q r) (prePair U q₁ r') := by
  change fixed (Iso.refl _ ≪≫ mix189 (preIso U u) (preIso U v)) =
    fixed (preIso U (mix189 u v) ≪≫ Iso.refl _)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp only [Iso.trans_hom,Iso.refl_hom,Category.id_comp,Category.comp_id]
  rfl
#print axioms prePair189

theorem postPair189 {C : Pseudofunctor X Y} {r r' : B ⟶ C}
    (U : Pseudofunctor Y Z) (u : p ≅ p₁) (v : r ≅ r') :
    Sq189 (post189 U (mix189 u v)) (mix189 (post189 U u) (post189 U v))
      (postPair U p r) (postPair U p₁ r') := by
  let m {D E F : Pseudofunctor X Y} (x : D ⟶ E) (y : E ⟶ F) :
      postLeg (x ≫ y) U ≅ postLeg x U ≫ postLeg y U :=
    KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71.Generic.PostcompositionVcomp.comparisonIso U x y
  change fixed (m p r ≪≫ mix189 (post189 U u) (post189 U v)) =
    fixed (post189 U (mix189 u v) ≪≫ m p₁ r')
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  change (U.mapComp (p.app x) (r.app x)).hom ≫ U.map₂ (u.hom.as.app x) ▷ U.map (r.app x) ≫
    U.map (p₁.app x) ◁ U.map₂ (v.hom.as.app x) =
    U.map₂ (u.hom.as.app x ▷ r.app x ≫ p₁.app x ◁ v.hom.as.app x) ≫
      (U.mapComp (p₁.app x) (r'.app x)).hom
  simp only [PrelaxFunctor.map₂_comp,U.map₂_whisker_right,U.map₂_whisker_left,
    Category.assoc,Iso.inv_hom_id_assoc,Iso.inv_hom_id,Category.comp_id]
#print axioms postPair189

theorem swap189 (u : p ≅ p₁) (r : F ⟶ G) :
    Sq189 (mix189 (post189 F u) (Iso.refl (preLeg B r)))
      (mix189 (Iso.refl (preLeg A r)) (post189 G u))
      (fixed (swapCell p r)) (fixed (swapCell p₁ r)) := by
  let x := mix189 (post189 F u) (Iso.refl (preLeg B r))
  let y := mix189 (Iso.refl (preLeg A r)) (post189 G u)
  change fixed (swapCell p r ≪≫ y) = fixed (x ≪≫ swapCell p₁ r)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  change (swapCell p r).hom ≫ 𝟙 (preLeg A r) ▷ postLeg p G ≫ preLeg A r ◁ afterCell G u.hom =
    (afterCell F u.hom ▷ preLeg B r ≫ postLeg p₁ F ◁ 𝟙 (preLeg B r)) ≫ (swapCell p₁ r).hom
  rw [Bicategory.id_whiskerRight,Bicategory.whiskerLeft_id,Category.id_comp,Category.comp_id,swapFirst]
#print axioms swap189

universe z₀ z₁ z₂
variable {W : Type z₀} [Bicategory.{z₂,z₁} W]

theorem mixed189 (U : Pseudofunctor W X) (u : p ≅ p₁) (V : Pseudofunctor Y Z) :
    Sq189 (preIso U (post189 V u)) (post189 V (preIso U u)) (mixed U p V) (mixed U p₁ V) := by
  apply fields189
  exact HEq.rfl
#print axioms mixed189

theorem twice189 (U : Pseudofunctor W X) (V : Pseudofunctor X Y) (u : q ≅ q₁) :
    Sq189 (preIso U (preIso V u)) (preIso (U.comp V) u) (preTwice U V q) (preTwice U V q₁) := by
  apply fields189
  exact HEq.rfl
#print axioms twice189

theorem postTwice189 {V : Pseudofunctor Z W} (u : p ≅ p₁) (U : Pseudofunctor Y Z) :
    Sq189 (post189 V (post189 U u)) (post189 (U.comp V) u) (postTwice p U V) (postTwice p₁ U V) := by
  apply fields189
  exact HEq.rfl
#print axioms postTwice189
end Fields

section Cells
universe a₀ a₁ a₂ b₀ b₁ b₂ c₀ c₁ c₂ d₀ d₁ d₂
variable {W : Type a₀} [Bicategory.{a₂,a₁} W]
  {X : Type b₀} [Bicategory.{b₂,b₁} X]
  {Y : Type c₀} [Bicategory.{c₂,c₁} Y]
  {Z : Type d₀} [Bicategory.{d₂,d₁} Z]
  {P F : Pseudofunctor Y Z} {Q G : Pseudofunctor X Y}
  {R H : Pseudofunctor W X}
  {U : Pseudofunctor X Z} {V : Pseudofunctor W Y}
  {D D' : Pseudofunctor W Z}


theorem postId189 (a : Q ⟶ G) : post189 F (Iso.refl a) = Iso.refl _ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact F.map₂_id (a.app x)
#print axioms postId189

def combine189 {a a' : P ⟶ F} {b b' : Q ⟶ G} (u : a ≅ a') (v : b ≅ b') (d : G.comp F ⟶ U) :
    combine159 a b d ≅ combine159 a' b' d :=
  mix189 (preIso Q u) (mix189 (post189 F v) (Iso.refl d))
#print axioms combine189

theorem across189 {a a' : P ⟶ F} {b b' : Q ⟶ G} {c c' : R ⟶ H}
    (u : a ≅ a') (v : b ≅ b') (w : c ≅ c')
    (d : G.comp F ⟶ U) (e : H.comp U ⟶ D)
    (l : H.comp G ⟶ V) (r : V.comp F ⟶ D')
    (z : Link (preLeg H d ≫ e) (postLeg l F ≫ r)) :
    Sq189 (combine189 (combine189 u v d) w e) (combine189 u (combine189 v w l) r)
      (across159 a b c d e l r z) (across159 a' b' c' d e l r z) := by
  let m := mix189 (post189 F v) (Iso.refl d)
  let n := mix189 (post189 U w) (Iso.refl e)
  let o := mix189 (post189 G w) (Iso.refl l)
  have mid := glue189 (reverse189 (assoc189 (Iso.refl (preLeg R d)) (post189 U w) (Iso.refl e)))
    (glue189 (side189 (reverse189 (swap189 w d)) (rigid189 (keep e)))
      (glue189 (assoc189 (post189 (G.comp F) w) (Iso.refl (preLeg H d)) (Iso.refl e))
        (side189 (reverse189 (postTwice189 (V := F) w G)) (rigid189 z))))
  have tail := glue189 (side189 (prePair189 R (post189 F v) (Iso.refl d)) (stay189 n))
    (glue189 (assoc189 (preIso R (post189 F v)) (preIso R (Iso.refl d)) n)
      (side189 (mixed189 R v F) mid))
  have pp := postPair189 F (post189 G w) (Iso.refl l)
  rw [postId189] at pp
  have right := glue189 (side189 (postPair189 F (preIso R v) o) (rigid189 (keep r)))
    (glue189 (assoc189 (post189 F (preIso R v)) (post189 F o) (Iso.refl r))
      (side189 (stay189 (post189 F (preIso R v))) (glue189 (side189 pp (rigid189 (keep r)))
        (assoc189 (post189 F (post189 G w)) (Iso.refl (postLeg l F)) (Iso.refl r)))))
  exact glue189 (side189 (prePair189 R (preIso Q u) m) (stay189 n))
    (glue189 (assoc189 (preIso R (preIso Q u)) (preIso R m) n)
      (side189 (twice189 R Q u) (glue189 tail (reverse189 right))))
#print axioms across189
end Cells

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket
variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)

theorem fixed189 (x : Change (J i) (J j) E) (y : Change (J j) (J k) E)
    {P : Pseudofunctor (Extensions (J j) E) (Extensions (J i) E)}
    {Q : Pseudofunctor (Extensions (J k) E) (Extensions (J j) E)}
    {a a' : P ⟶ trSite hc x} {b b' : Q ⟶ trSite hc y} (u : a ≅ a') (v : b ≅ b') :
    beside161 hc ⟨x,P,a⟩ ⟨x,P,a'⟩ ⟨y,Q,b⟩ ⟨y,Q,b'⟩ rfl rfl (fixed u) (fixed v) =
      fixed (combine189 u v (δ₁ hc x y)) := by
  let d := δ₁ hc x y
  let F := trSite hc x
  change linkPair (fixed (preIso Q u ≪≫ Iso.refl _))
    (linkPair (fixed (post189 F v ≪≫ Iso.refl _)) (keep d)) = _
  have elim {D : Type*} [Category D] {p q : D} (r : p ≅ q) : r ≪≫ Iso.refl q = r := by
    apply Iso.ext
    simp
  rw [elim,elim]
  rfl
#print axioms fixed189

theorem turn189 (x x' : Bundle159 hc (J i) (J j)) (y y' : Bundle159 hc (J j) (J k))
    (z z' : Bundle159 hc (J k) (J l))
    (ex : x.change = x'.change) (ey : y.change = y'.change) (ez : z.change = z'.change)
    (u : Link x.leg x'.leg) (v : Link y.leg y'.leg) (w : Link z.leg z'.leg) :
    linkChain (turned159 hc x y z)
      (beside161 hc x x' (fuse159 hc y z) (fuse159 hc y' z') ex
        (congrArg₂ joinSites ey ez) u (beside161 hc y y' z z' ey ez v w)) =
    linkChain (beside161 hc (fuse159 hc x y) (fuse159 hc x' y') z z'
      (congrArg₂ joinSites ex ey) ez (beside161 hc x x' y y' ex ey u v) w)
      (turned159 hc x' y' z') := by
  obtain ⟨a,P,p⟩ := x
  obtain ⟨a',P',p'⟩ := x'
  obtain ⟨b,Q,q⟩ := y
  obtain ⟨b',Q',q'⟩ := y'
  obtain ⟨c,R,s⟩ := z
  obtain ⟨c',R',s'⟩ := z'
  change a = a' at ex
  change b = b' at ey
  change c = c' at ez
  subst a' b' c'
  change Link p p' at u
  change Link q q' at v
  change Link s s' at w
  obtain ⟨⟨ep⟩,⟨_⟩,m⟩ := u
  obtain ⟨⟨eq⟩,⟨_⟩,n⟩ := v
  obtain ⟨⟨er⟩,⟨_⟩,o⟩ := w
  subst P' Q' R'
  have aux := across189 (a := p) (a' := p') (b := q) (b' := q') (c := s) (c' := s') m n o
    (δ₁ hc a b) (δ₁ hc (joinSites a b) c) (δ₁ hc b c) (δ₁ hc a (joinSites b c))
    (rotate159 hc a b c)
  unfold Sq189 at aux
  rw [← fixed189 hc a (joinSites b c),← fixed189 hc (joinSites a b) c,
    ← fixed189 hc b c,← fixed189 hc a b] at aux
  exact aux
#print axioms turn189
end Sites
end
end KUOS.Architecture.DependentOriginationEtaV189
