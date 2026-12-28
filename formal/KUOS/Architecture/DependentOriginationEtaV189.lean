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

theorem mixId189 (p : A ⟶ B) (s : B ⟶ H) :
    mix189 (Iso.refl p) (Iso.refl s) = Iso.refl _ := by
  apply Iso.ext
  change 𝟙 p ▷ s ≫ p ◁ 𝟙 s = 𝟙 _
  simp
#print axioms mixId189

theorem leftId189 (p : A ⟶ B) (v : s ≅ s') :
    mix189 (Iso.refl p) v = Bicategory.whiskerLeftIso p v := by
  apply Iso.ext
  change 𝟙 p ▷ s ≫ p ◁ v.hom = p ◁ v.hom
  simp
#print axioms leftId189

theorem rightId189 (u : p ≅ p') (s : B ⟶ H) :
    mix189 u (Iso.refl s) = Bicategory.whiskerRightIso u s := by
  apply Iso.ext
  change u.hom ▷ s ≫ p' ◁ 𝟙 s = u.hom ▷ s
  simp
#print axioms rightId189

theorem endId189 (u : p ≅ p') : u ≪≫ Iso.refl p' = u := by
  apply Iso.ext
  simp
#print axioms endId189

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
  rw [rightId189,leftId189]
  let x := Bicategory.whiskerRightIso (post189 F u) (preLeg B r)
  let y := Bicategory.whiskerLeftIso (preLeg A r) (post189 G u)
  change fixed (swapCell p r ≪≫ y) = fixed (x ≪≫ swapCell p₁ r)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  exact (swapFirst u.hom r).symm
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
  have zz : Sq189 (mix189 (Iso.refl (preLeg H d)) (Iso.refl e))
      (mix189 (Iso.refl (postLeg l F)) (Iso.refl r)) z z := by
    rw [mixId189,mixId189]
    exact rigid189 z
  have mid := glue189 (reverse189 (assoc189 (Iso.refl (preLeg R d)) (post189 U w) (Iso.refl e)))
    (glue189 (side189 (reverse189 (swap189 w d)) (rigid189 (keep e)))
      (glue189 (assoc189 (post189 (G.comp F) w) (Iso.refl (preLeg H d)) (Iso.refl e))
        (side189 (reverse189 (postTwice189 (V := F) w G)) zz)))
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
  rw [endId189 (preIso Q u),endId189 (post189 F v)]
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

section Bridge
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E F G H I J K M N : D}
  {x : A ⟶ B} {y : C ⟶ E} {z : F ⟶ G} {p : H ⟶ I} {q : J ⟶ K}
  {d₀ d₁ d₂ d₃ d₄ : M ⟶ N}

def next189 (u : Link x d₀) (l : Link x y) (e : d₁ ≅ d₀) : Link y d₁ :=
  linkChain (unshift l) (linkChain u (fixed e.symm))
#print axioms next189

theorem align189 (u : Link x d₀) (l : Link x y) (e : d₁ ≅ d₀) :
    frame183 u (next189 u l e) l = e.symm := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := u
  cases a
  cases b
  obtain ⟨⟨g⟩,⟨h⟩,j⟩ := l
  cases g
  cases h
  change i.symm ≪≫ j ≪≫ j.symm ≪≫ i ≪≫ e.symm = e.symm
  apply Iso.ext
  simp
#print axioms align189

theorem fifth189 (u : Link x d₀) (a : Link x y) (b : Link y z) (c : Link z p)
    (d : Link x q) (e : Link q p)
    (a' : d₁ ≅ d₀) (b' : d₂ ≅ d₁) (c' : d₃ ≅ d₂) (d' : d₄ ≅ d₀) (e' : d₃ ≅ d₄)
    (pent : c'.hom ≫ b'.hom ≫ a'.hom = e'.hom ≫ d'.hom) :
    linkChain d e = linkChain a (linkChain b c) ↔
    frame183 (next189 (next189 u a a') b b') (next189 (next189 u d d') e e') c = c'.symm := by
  let v := next189 u a a'
  let w := next189 v b b'
  let t := next189 u d d'
  let s := next189 t e e'
  have eq : d'.symm ≪≫ e'.symm = a'.symm ≪≫ b'.symm ≪≫ c'.symm := by
    have h : c' ≪≫ b' ≪≫ a' = e' ≪≫ d' := Iso.ext pent
    apply Iso.ext
    exact (congrArg Iso.inv h).symm.trans (Category.assoc _ _ _)
  rw [← (reflect188 u s).eq_iff,← chain183 u t s,← chain183 u v s,← chain183 v w s]
  have h₁ : frame183 u t d = d'.symm := align189 u d d'
  have h₂ : frame183 t s e = e'.symm := align189 t e e'
  have h₃ : frame183 u v a = a'.symm := align189 u a a'
  have h₄ : frame183 v w b = b'.symm := align189 v b b'
  rw [h₁,h₂,h₃,h₄,eq]
  constructor
  · intro h
    apply Iso.ext
    exact ((cancel_epi a'.symm.hom).mp ((congrArg Iso.hom h).symm) |>
      (cancel_epi b'.symm.hom).mp)
  · intro h
    change frame183 w s c = c'.symm at h
    rw [h]
#print axioms fifth189
end Bridge

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket
variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)

local notation "L" => spinLink161 hc f
theorem connect189 {m : ℕ} (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
    (seed : Link (gather159 hc f (.fork (.fork (.fork a b) c) d)).leg
      (path0 hc (gather159 hc f a).change (gather159 hc f b).change
        (gather159 hc f c).change (gather159 hc f d).change)) :
    let A := (gather159 hc f a).change
    let B := (gather159 hc f b).change
    let C := (gather159 hc f c).change
    let D := (gather159 hc f d).change
    let u₁ := next189 seed (L (.left (.top a b c) d)) (transported10 hc A B C D)
    let u₂ := next189 u₁ (L (.top a (.fork b c) d)) (transported21 hc A B C D)
    let u₄ := next189 seed (L (.top (.fork a b) c d)) (transported40 hc A B C D)
    let u₃ := next189 u₄ (L (.top a b (.fork c d))) (transported34 hc A B C D)
    linkChain (apex188 hc f (.fork a b) c d) (apex188 hc f a b (.fork c d)) =
      linkChain (left188 hc f d (x := .fork (.fork a b) c) (y := .fork a (.fork b c)) (apex188 hc f a b c))
        (linkChain (apex188 hc f a (.fork b c) d)
          (right188 hc f a (x := .fork (.fork b c) d) (y := .fork b (.fork c d)) (apex188 hc f b c d))) ↔
      frame183 u₂ u₃ (L (.right a (.top b c d))) = (transported32 hc A B C D).symm := by
  let A := (gather159 hc f a).change
  let B := (gather159 hc f b).change
  let C := (gather159 hc f c).change
  let D := (gather159 hc f d).change
  exact (expanded188 hc f a b c d).symm.trans
    (fifth189 seed (L (.left (.top a b c) d)) (L (.top a (.fork b c) d))
      (L (.right a (.top b c d))) (L (.top (.fork a b) c d)) (L (.top a b (.fork c d)))
      (transported10 hc A B C D) (transported21 hc A B C D) (transported32 hc A B C D)
      (transported40 hc A B C D) (transported34 hc A B C D) (actualPentagon hc A B C D))
#print axioms connect189
end Compare

section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (X : I → B) (r : I) (d : ∀ {i j : I}, (i ⟶ j) → (X i ⟶ X j))
  (p : ∀ i, X r ⟶ X i) (c : ∀ {i j : I} (a : i ⟶ j), p i ≫ d a ≅ p j)
  {T : B}



def root189 (F : Pseudofunctor I B) (l : ∀ j, r ⟶ j)
    (m : ∀ {i j} (a : i ⟶ j), l i ≫ a ≅ l j) {i j} (a : i ⟶ j) :
    F.map (l i) ≫ F.map a ≅ F.map (l j) :=
  (F.mapComp (l i) a).symm ≪≫ F.map₂Iso (m a)
#print axioms root189

theorem object189 (F : Pseudofunctor I B) (l : ∀ j, r ⟶ j)
    (m : ∀ {i j} (a : i ⟶ j), l i ≫ a ≅ l j)
    (Y : ∀ i, T ⟶ F.obj i) (e : ∀ {i j} (a : i ⟶ j), Y i ≫ F.map a ≅ Y j)
    (coh : ∀ {i j k} (a : i ⟶ j) (b : j ⟶ k),
      (e a).hom ▷ F.map b ≫ (e b).hom =
        (α_ (Y i) (F.map a) (F.map b)).hom ≫ Y i ◁ (F.mapComp a b).inv ≫ (e (a ≫ b)).hom)
    (nat : ∀ {i j} {a b : i ⟶ j} (η : a ⟶ b), Y i ◁ F.map₂ η ≫ (e b).hom = (e a).hom) :
    ∃ (z : T ⟶ F.obj r) (u : ∀ i, z ≫ F.map (l i) ≅ Y i), ∀ {i j} (a : i ⟶ j),
      (u i).hom ▷ F.map a ≫ (e a).hom =
        (cone187 F.obj r (fun a => F.map a) (fun i => F.map (l i)) (root189 r F l m) a z).hom ≫
          (u j).hom := by
  refine ⟨Y r,fun i => e (l i),?_⟩
  intro i j a
  change (e (l i)).hom ▷ F.map a ≫ (e a).hom =
    ((α_ (Y r) (F.map (l i)) (F.map a)).hom ≫
      Y r ◁ ((F.mapComp (l i) a).inv ≫ F.map₂ (m a).hom)) ≫ (e (l j)).hom
  rw [coh,Bicategory.whiskerLeft_comp,Category.assoc,Category.assoc,nat]
#print axioms object189

theorem base189 {S : B} (u : S ⟶ T) (x : T ⟶ X r) {i j : I} (a : i ⟶ j) :
    (α_ u x (p i)).hom ▷ d a ≫ (α_ u (x ≫ p i) (d a)).hom ≫
      u ◁ (cone187 X r d p c a x).hom =
    (cone187 X r d p c a (u ≫ x)).hom ≫ (α_ u x (p j)).hom := by
  change (α_ u x (p i)).hom ▷ d a ≫ (α_ u (x ≫ p i) (d a)).hom ≫
    u ◁ ((α_ x (p i) (d a)).hom ≫ x ◁ (c a).hom) =
    ((α_ (u ≫ x) (p i) (d a)).hom ≫ (u ≫ x) ◁ (c a).hom) ≫ (α_ u x (p j)).hom
  rw [Bicategory.whiskerLeft_comp,Category.assoc,Bicategory.associator_naturality_right,
    ← Category.assoc (α_ u (x ≫ p i) (d a)).hom,← Category.assoc,Bicategory.pentagon,Category.assoc]
#print axioms base189
end Cones

section Policy
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
variable {L : Type}

abbrev Weights189 (L : Type) := List L → Joint177 i → ℕ → Set.Icc (0 : ℝ) 1
#print axioms Weights189

def prob189 (b : ℕ → ℝ) (p : Weights189 i L) (h : List L) (a : Joint177 i) (j : ℕ) :=
  if  (∑' n, b n * (p h a n).val) = 0 then (if j = 0 then (1 : ℝ) else 0)
  else (∑' n, b n * (p h a n).val)⁻¹ * (b j * (p h a j).val)
#print axioms prob189

theorem law189 (b : ℕ → ℝ) (pos : ∀ n, 0 ≤ b n) (sum : Summable b)
    (p : Weights189 i L) (h : List L) (a : Joint177 i) :
    (∀ j, 0 ≤ prob189 i b p h a j) ∧ HasSum (prob189 i b p h a) 1 := by
  let f := fun n => b n * (p h a n).val
  have nonneg (n) : 0 ≤ f n := mul_nonneg (pos n) (p h a n).property.1
  have conv : Summable f := Summable.of_nonneg_of_le nonneg
    (fun n => mul_le_of_le_one_right (pos n) (p h a n).property.2) sum
  by_cases hz : (∑' n, f n) = 0
  · have e : prob189 i b p h a = fun j => if j = 0 then (1 : ℝ) else 0 := by
      funext j
      unfold prob189
      rw [if_pos hz]
    rw [e]
    exact ⟨fun j => by by_cases e : j = 0 <;> simp [e],hasSum_ite_eq 0 1⟩
  · have e : prob189 i b p h a = fun j => (∑' n, f n)⁻¹ * f j := by
      funext j
      unfold prob189
      rw [if_neg hz]
    rw [e]
    refine ⟨fun j => mul_nonneg (inv_nonneg.mpr (tsum_nonneg nonneg)) (nonneg j),?_⟩
    have t := conv.hasSum.mul_left (∑' n, f n)⁻¹
    rw [inv_mul_cancel₀ hz] at t
    exact t
#print axioms law189

theorem optimal189 (S : Set (Joint177 i)) (b : ℕ → ℝ) (pos : ∀ n, 0 ≤ b n) (bs : Summable b)
    (test : Joint177 i → ℕ → Weights189 i L → ℝ)
    (ct : ∀ x n, Continuous (test x n))
    (feasible : ∀ x ∈ S, ∃ p, ∀ n, test x n p ≤ 0)
    (stage : Joint177 i → Weights189 i L → ℕ → ℝ)
    (cs : ∀ x n, Continuous (fun p => stage x p n))
    (bound : ℕ → ℝ) (sum : Summable bound)
    (dom : ∀ x n p, ‖stage x p n‖ ≤ bound n) :
    ∃ (V : S → ℝ) (pick : S → Weights189 i L), ∀ x : S, (∀ n, test x n (pick x) ≤ 0) ∧
      (∀ h a, (∀ j, 0 ≤ prob189 i b (pick x) h a j) ∧ HasSum (prob189 i b (pick x) h a) 1) ∧
      HasSum (stage x (pick x)) (V x) ∧
      ∀ p, (∀ n, test x n p ≤ 0) → V x ≤ ∑' n, stage x p n := by
  let A := fun x => {p | ∀ n, test x n p ≤ 0}
  have compact (x) : IsCompact (A x) := by
    have e : A x = ⋂ n, {p | test x n p ≤ 0} := by ext p; simp [A]
    rw [e]
    exact (isClosed_iInter fun n => isClosed_le (ct x n) continuous_const).isCompact
  apply minimum187 i S (prob189 i b) A (fun x _ => compact x) feasible (fun _ _ p _ => law189 i b pos bs p) stage
  · intro x _ p _
    exact Summable.of_norm_bounded sum (fun n => dom x n p)
  · intro x _
    exact (continuous_tsum (cs x) sum (dom x)).continuousOn
#print axioms optimal189
end Policy

section Resources
open Filter Topology
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))
theorem burst189 (cap rate : ℕ → ℕ) (initial B : ℕ)
    (burst : ∀ s n : ℕ, s ≤ n →
      (∑ t ∈ Finset.range n, rate t) + (∑ t ∈ Finset.range s, min (cap t) (need t).card) ≤
      B + (∑ t ∈ Finset.range s, rate t) + (∑ t ∈ Finset.range n, min (cap t) (need t).card))
    (again : ∀ N, ∃ t > N, 0 < min (cap t) (rate t)) :
    ∃ (alloc : ℕ → Finset (Fin k)) (bank : ℕ → ℕ),
      (∀ t, alloc t ⊆ need t ∧ (alloc t).card ≤ cap t ∧ bank t ≤ initial+B) ∧
      (∀ n, bank n + ∑ t ∈ Finset.range n, (alloc t).card =
        initial + ∑ t ∈ Finset.range n, rate t) ∧
      (∀ i N, (∀ t > N, i ∈ need t) → ∃ t > N, i ∈ alloc t) ∧
      Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, ((alloc t).card : ℝ)) -
        ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  let serve := fun t => min (cap t) (need t).card
  let bank : ℕ → ℕ := Nat.rec initial (fun t b => b + rate t - serve t)
  let inc := fun t => min (cap t) (bank t + rate t)
  choose alloc fair sub card using fill185 inc (fun _ => 0) k need
  have size (t) : (alloc t).card = min (need t).card (inc t) := by
    simpa [budget182] using card t
  have flow (t) : bank (t+1) + (alloc t).card = bank t + rate t := by
    rw [size]
    change bank t + rate t - serve t + min (need t).card (inc t) = _
    unfold serve inc
    omega
  have interval (n : ℕ) : ∃ s ≤ n, bank n + (∑ t ∈ Finset.range n, serve t) +
      (∑ t ∈ Finset.range s, rate t) ≤ initial + (∑ t ∈ Finset.range n, rate t) +
      (∑ t ∈ Finset.range s, serve t) := by
    induction n with
    | zero => exact ⟨0,le_rfl,by simp [bank]⟩
    | succ n ih =>
      have e : bank (n+1) = bank n + rate n - serve n := rfl
      by_cases h : serve n ≤ bank n + rate n
      · obtain ⟨s,le,hs⟩ := ih
        refine ⟨s,Nat.le.step le,?_⟩
        rw [Finset.sum_range_succ,Finset.sum_range_succ]
        omega
      · refine ⟨n+1,le_rfl,?_⟩
        omega
  have upper (n) : bank n ≤ initial+B := by
    obtain ⟨s,le,hs⟩ := interval n
    have z := burst s n le
    unfold serve at hs
    omega
  have bal := revenue185 (fun t => (alloc t).card) rate bank flow
  refine ⟨alloc,bank,?_,bal,?_,long188 bank rate _ _ (fun n => upper n) bal⟩
  · intro t
    refine ⟨sub t,?_,upper t⟩
    rw [size]
    exact le_trans (min_le_right _ _) (min_le_left _ _)
  · intro i N req
    have hit (n) : ∃ t > n, 0 < inc t := by
      obtain ⟨t,gt,z⟩ := again n
      exact ⟨t,gt,by unfold inc; omega⟩
    obtain ⟨s,gt,mem,_,_⟩ := delivery185 inc (fun _ => 0) k need alloc fair hit i N req
      (fun _ => 0) 0 (fun _ => le_rfl)
    exact ⟨s,gt,mem⟩
#print axioms burst189

theorem routes189 {R : Type} (route : ℕ → Fin k → R)
    (cap rate : R → ℕ → ℕ) (init B : R → ℕ)
    (burst : ∀ r s n, s ≤ n →
      (∑ t ∈ Finset.range n, rate r t) +
        (∑ t ∈ Finset.range s, min (cap r t) ((need t).filter (fun i => route t i = r)).card) ≤
      B r + (∑ t ∈ Finset.range s, rate r t) +
        (∑ t ∈ Finset.range n, min (cap r t) ((need t).filter (fun i => route t i = r)).card))
    (again : ∀ r N, ∃ t > N, 0 < min (cap r t) (rate r t)) :
    ∃ alloc : R → ℕ → Finset (Fin k),
      (∀ r t, (alloc r t).card ≤ cap r t) ∧
      (∀ r s t i, i ∈ alloc r t → i ∈ alloc s t → r = s) ∧
      (∀ r i N, (∀ t > N, i ∈ need t ∧ route t i = r) → ∃ t > N, i ∈ alloc r t) ∧
      ∀ r, Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, ((alloc r t).card : ℝ)) -
        ∑ t ∈ Finset.range n, (rate r t : ℝ)) / n) atTop (𝓝 0) := by
  let req := fun (r : R) t => (need t).filter (fun i => route t i = r)
  choose alloc bank ok bal fair mean using
    (fun r => burst189 k (req r) (cap r) (rate r) (init r) (B r) (burst r) (again r))
  refine ⟨alloc,fun r t => (ok r t).2.1,?_,?_,mean⟩
  · intro r s t i a b
    exact (Finset.mem_filter.mp ((ok r t).1 a)).2.symm.trans (Finset.mem_filter.mp ((ok s t).1 b)).2
  · intro r i N h
    exact fair r i N (fun t gt => Finset.mem_filter.mpr (h t gt))
#print axioms routes189

end Resources

section FinalSites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket
variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)

theorem keep189 (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k)) :
    beside161 hc x x y y rfl rfl (keep _) (keep _) = DependentOriginationEtaV149Cells.keep (fuse159 hc x y).leg := by
  obtain ⟨a,P,p⟩ := x
  obtain ⟨b,Q,q⟩ := y
  have e := fixed189 hc a b (Iso.refl p) (Iso.refl q)
  have id : combine189 (Iso.refl p) (Iso.refl q) (δ₁ hc a b) = Iso.refl _ := by
    unfold combine189
    rw [postId189]
    rw [mixId189 (postLeg q (trSite hc a))]
    exact mixId189 _ _
  rw [id] at e
  exact e
#print axioms keep189

set_option maxHeartbeats 380000
def head189 (p : Br i j) (q : Br j k) (s : Br k l) :
    Link (gather159 hc f (.fork (.fork p q) s)).leg (gather159 hc f (.fork p (.fork q s))).leg :=
  turned159 hc (gather159 hc f p) (gather159 hc f q) (gather159 hc f s)
#print axioms head189

theorem cast189 {α β γ : Sort v} {h : α = β} {x : β} {y : γ} (e : HEq x y) :
    HEq (Eq.mpr h x) y := by
  cases h
  exact e
#print axioms cast189

theorem embed189 (p p' : Br i j) (q q' : Br j k)
    (z : Link (fuse159 hc (gather159 hc f p) (gather159 hc f q)).leg
      (fuse159 hc (gather159 hc f p') (gather159 hc f q')).leg) :
    move186 hc (gatherFork159 hc f p q) (gatherFork159 hc f p' q') z = z := by
  unfold move186
  apply eq_of_heq
  apply cast189
  apply cast189
  exact HEq.rfl
#print axioms embed189

theorem top189 (p : Br i j) (q : Br j k) (s : Br k l) :
    spinLink161 hc f (.top p q s) =
      head189 hc f p q s := by
  refine (top188 hc f p q s).trans ?_
  unfold apex188
  apply eq_of_heq
  apply cast189
  apply cast189
  apply cast189
  apply cast189
  exact HEq.rfl
#print axioms top189

set_option maxHeartbeats 1200000
theorem squares189 : squares188 hc f i j := by
  intro a b c d _ _ p q s
  let P := gather159 hc f p
  let Q := gather159 hc f q
  let S := gather159 hc f s
  refine ⟨?_,?_,?_⟩
  · intro p' u
    have eq := turn189 hc P (gather159 hc f p') Q Q S S
      (change161 hc f p p') rfl rfl (spinLink161 hc f u) (keep _) (keep _)
    rw [keep189 hc Q S] at eq
    simp only [left186,top189,embed189]
    exact eq
  · intro q' u
    have eq := turn189 hc P P Q (gather159 hc f q') S S
      rfl (change161 hc f q q') rfl (keep _) (spinLink161 hc f u) (keep _)
    simp only [left186,right186,top189,embed189]
    exact eq
  · intro s' u
    have eq := turn189 hc P P Q Q S (gather159 hc f s')
      rfl rfl (change161 hc f s s') (keep _) (keep _) (spinLink161 hc f u)
    rw [keep189 hc P Q] at eq
    simp only [right186,top189,embed189]
    exact eq
#print axioms squares189

theorem pentOnly189 (ok : pent188 hc f i j) : holonomy186 hc f h r = ⊥ :=
  vanish188 hc f h r (roots188 hc f (squares189 hc f) ok)
#print axioms pentOnly189

include r in
theorem universal189 (ok : pent188 hc f i j)
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact universal188 hc f h r (roots188 hc f (squares189 hc f) ok) F
#print axioms universal189

end FinalSites
end
end KUOS.Architecture.DependentOriginationEtaV189
