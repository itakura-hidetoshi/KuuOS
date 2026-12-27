import KUOS.Architecture.DependentOriginationEtaV185

/-! Independent rotations, residual fixed points and stochastic continuation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV186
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

section Generic
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {U V W : D}
  {p p' : U ⟶ V} {q q' : V ⟶ W}

theorem pairId186 (x : U ⟶ V) (y : V ⟶ W) :
    linkPair (keep x) (keep y) = keep (x ≫ y) := by
  change fixed (Bicategory.whiskerRightIso (Iso.refl x) y ≪≫
    Bicategory.whiskerLeftIso x (Iso.refl y)) = DependentOriginationEtaV149Cells.fixed (Iso.refl (x ≫ y))
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  change 𝟙 x ▷ y ≫ x ◁ 𝟙 y = 𝟙 _
  simp
#print axioms pairId186

theorem exchange186 (u : p ≅ p') (v : q ≅ q') :
    linkChain (linkPair (fixed u) (keep q)) (linkPair (keep p') (fixed v)) =
    linkChain (linkPair (keep p) (fixed v)) (linkPair (fixed u) (keep q')) := by
  let mix {a a' : U ⟶ V} {b b' : V ⟶ W} (i : a ≅ a') (j : b ≅ b') :=
    Bicategory.whiskerRightIso i b ≪≫ Bicategory.whiskerLeftIso a' j
  change fixed (mix u (Iso.refl q) ≪≫ mix (Iso.refl p') v) =
    fixed (mix (Iso.refl p) v ≪≫ mix u (Iso.refl q'))
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  change (u.hom ▷ q ≫ p' ◁ 𝟙 q) ≫ 𝟙 p' ▷ q ≫ p' ◁ v.hom =
    (𝟙 p ▷ q ≫ p ◁ v.hom) ≫ u.hom ▷ q' ≫ p' ◁ 𝟙 q'
  simp only [Bicategory.id_whiskerRight,Bicategory.whiskerLeft_id,Category.comp_id,Category.id_comp]
  exact (Bicategory.whisker_exchange _ _).symm
#print axioms exchange186

theorem tail186 (u : p ≅ p') (v : q ≅ q') {L : D} (d : W ⟶ L) :
    linkChain (linkPair (fixed u) (linkPair (keep q) (keep d)))
      (linkPair (keep p') (linkPair (fixed v) (keep d))) =
    linkChain (linkPair (keep p) (linkPair (fixed v) (keep d)))
      (linkPair (fixed u) (linkPair (keep q') (keep d))) := by
  rw [pairId186,pairId186]
  exact exchange186 u (Bicategory.whiskerRightIso v d ≪≫ Bicategory.whiskerLeftIso q' (Iso.refl d))
#print axioms tail186

theorem probe186 (g : U ⟶ U) (m : g ⟶ 𝟙 U) [Epi m] :
    Function.Injective (fun z : 𝟙 U ⟶ 𝟙 U => m ≫ z) :=
  fun _ _ h => (cancel_epi m).mp h
#print axioms probe186


def action186 (z : 𝟙 U ⟶ 𝟙 U) (a : V ⟶ U) :=
  (ρ_ a).inv ≫ a ◁ z ≫ (ρ_ a).hom
#print axioms action186

theorem identity186 (z : 𝟙 U ⟶ 𝟙 U) : action186 z (𝟙 U) = z := by
  unfold action186
  rw [Bicategory.id_whiskerLeft,Bicategory.unitors_equal,Bicategory.unitors_inv_equal]
  simp
#print axioms identity186

theorem natural186 (z : 𝟙 U ⟶ 𝟙 U) {a c : V ⟶ U} (m : a ⟶ c) :
    m ≫ action186 z c = action186 z a ≫ m := by
  unfold action186
  rw [← Category.assoc,Bicategory.rightUnitor_inv_naturality]
  simp only [Category.assoc]
  rw [← Category.assoc (m ▷ 𝟙 U),← Bicategory.whisker_exchange,Category.assoc,
    Bicategory.rightUnitor_naturality]
#print axioms natural186

theorem faithful186 (g : U ⟶ U) (m : g ⟶ 𝟙 U) [Epi m] :
    Function.Injective (fun z : 𝟙 U ⟶ 𝟙 U => action186 z g) := by
  intro z w eq
  have a := natural186 z m
  have c := natural186 w m
  change action186 z g = action186 w g at eq
  rw [identity186,eq] at a
  rw [identity186] at c
  exact probe186 g m (a.trans c.symm)
#print axioms faithful186

end Generic

section Values
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  (F : Pseudofunctor D (Extensions J E)) (A : D) (b : Index K)



theorem yoneda186 :
    ∃ (g : value181 F A b ⟶ value181 F A b) (m : g ⟶ 𝟙 _), Epi m ∧
      Function.Injective (fun z : 𝟙 (value181 F A b) ⟶ 𝟙 _ => action186 z g) := by
  let U := value181 F A b
  exact ⟨_,(ρ_ (𝟙 U)).hom,inferInstance,faithful186 _ (ρ_ (𝟙 U)).hom⟩
#print axioms yoneda186

end Values


section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket






set_option maxHeartbeats 450000

theorem fuse186 (x x' : Bundle159 hc (J i) (J j)) (y y' : Bundle159 hc (J j) (J k))
    (sx : x.change = x'.change) (sy : y.change = y'.change)
    (a : Link x.leg x'.leg) (b : Link y.leg y'.leg) :
    linkChain (beside161 hc x x' y y sx rfl a (keep _))
      (beside161 hc x' x' y y' rfl sy (keep _) b) =
    linkChain (beside161 hc x x y y' rfl sy (keep _) b)
      (beside161 hc x x' y' y' sx rfl a (keep _)) := by
  obtain ⟨s,X,p⟩ := x
  obtain ⟨s',X',p'⟩ := x'
  obtain ⟨t,Y,q⟩ := y
  obtain ⟨t',Y',q'⟩ := y'
  change s = s' at sx
  change t = t' at sy
  subst s' t'
  change Link p p' at a
  change Link q q' at b
  obtain ⟨⟨ex⟩,⟨_⟩,u⟩ := a
  obtain ⟨⟨ey⟩,⟨_⟩,v⟩ := b
  subst X' Y'
  let F := trSite hc s
  let d := δ₁ hc s t
  let l {m n : X ⟶ trSite hc s} (z : m ≅ n) : Link (preLeg Y m) (preLeg Y n) :=
    fixed (preIso Y z ≪≫ Iso.refl _)
  let w {m n : Y ⟶ trSite hc t} (z : m ≅ n) : Link (postLeg m F) (postLeg n F) :=
    fixed (StrongTransPostcomposition.iso F z ≪≫ Iso.refl _)
  have li (m : X ⟶ trSite hc s) : l (Iso.refl m) = keep (preLeg Y m) := by
    unfold l DependentOriginationEtaV149Cells.keep
    apply congrArg DependentOriginationEtaV149Cells.fixed
    apply Iso.ext
    rw [Iso.trans_hom,Iso.refl_hom,Category.comp_id]
    rfl
  have wi (m : Y ⟶ trSite hc t) : w (Iso.refl m) = keep (postLeg m F) := by
    unfold w DependentOriginationEtaV149Cells.keep
    apply congrArg DependentOriginationEtaV149Cells.fixed
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro z
    change F.map₂ (𝟙 (m.app z)) ≫ 𝟙 (F.map (m.app z)) = 𝟙 (F.map (m.app z))
    rw [PrelaxFunctor.map₂_id,Category.comp_id]
  change linkChain (linkPair (l u) (linkPair (w (Iso.refl q)) (keep d)))
      (linkPair (l (Iso.refl p')) (linkPair (w v) (keep d))) =
    linkChain (linkPair (l (Iso.refl p)) (linkPair (w v) (keep d)))
      (linkPair (l u) (linkPair (w (Iso.refl q')) (keep d)))
  rw [li,li,wi,wi]
  exact tail186 (preIso Y u ≪≫ Iso.refl _) (StrongTransPostcomposition.iso F v ≪≫ Iso.refl _) d
#print axioms fuse186

def move186 {p q p' q' : Bundle159 hc (J i) (J k)} (a : p = p') (b : q = q')
    (z : Link p'.leg q'.leg) : Link p.leg q.leg := by
  rw [a,b]
  exact z
#print axioms move186

theorem slide186 {p q l v p' q' l' v' : Bundle159 hc (J i) (J k)}
    (a : p = p') (b : q = q') (c : l = l') (d : v = v')
    (u : Link p'.leg q'.leg) (w : Link q'.leg v'.leg)
    (s : Link p'.leg l'.leg) (t : Link l'.leg v'.leg)
    (eq : linkChain u w = linkChain s t) :
    linkChain (move186 hc a b u) (move186 hc b d w) =
      linkChain (move186 hc a c s) (move186 hc c d t) := by
  cases a
  cases b
  cases c
  cases d
  exact eq
#print axioms slide186

theorem left186 {x x' : Br i j} (a : Spin161 x x') (y : Br j k) :
    spinLink161 hc f (.left a y) =
      move186 hc (gatherFork159 hc f x y) (gatherFork159 hc f x' y)
      (beside161 hc (gather159 hc f x) (gather159 hc f x') (gather159 hc f y)
        (gather159 hc f y) (change161 hc f x x') rfl (spinLink161 hc f a) (keep _)) := by
  rfl
#print axioms left186

theorem right186 (x : Br i j) {y y' : Br j k} (b : Spin161 y y') :
    spinLink161 hc f (.right x b) =
      move186 hc (gatherFork159 hc f x y) (gatherFork159 hc f x y')
      (beside161 hc (gather159 hc f x) (gather159 hc f x) (gather159 hc f y)
        (gather159 hc f y') rfl (change161 hc f y y') (keep _) (spinLink161 hc f b)) := by
  rfl
#print axioms right186

theorem sibling186 (h : i ≤ k) {x x' : Br i j} {y y' : Br j k}
    (a : Spin161 x x') (b : Spin161 y y') :
    spin161 hc f h (.left a y) ≪≫ spin161 hc f h (.right x' b) =
    spin161 hc f h (.right x b) ≪≫ spin161 hc f h (.left a y') := by
  have raw : linkChain (spinLink161 hc f (.left a y)) (spinLink161 hc f (.right x' b)) =
      linkChain (spinLink161 hc f (.right x b)) (spinLink161 hc f (.left a y')) :=
    by
      rw [left186 hc f a y,right186 hc f x' b,right186 hc f x b,left186 hc f a y']
      apply slide186
      exact fuse186 hc (gather159 hc f x) (gather159 hc f x') (gather159 hc f y)
        (gather159 hc f y') (change161 hc f x x') (change161 hc f y y')
        (spinLink161 hc f a) (spinLink161 hc f b)
  have e {p q : Br i k} (s : Spin161 p q) :
      spin161 hc f h s = frame183 (shift159 hc f p h) (shift159 hc f q h)
        (spinLink161 hc f s) := rfl
  rw [e (.left a y),e (.right x' b),e (.right x b),e (.left a y')]
  rw [chain183,chain183,raw]
#print axioms sibling186

theorem square186 (h : i ≤ k) (r : Br i k) {x x' : Br i j} {y y' : Br j k}
    (a : Spin161 x x') (b : Spin161 y y') :
    defect165 hc f h r (.left a y) ≪≫ defect165 hc f h r (.right x' b) =
    defect165 hc f h r (.right x b) ≪≫ defect165 hc f h r (.left a y') := by
  have e {p q : Br i k} (s : Spin161 p q) :
      defect165 hc f h r s = rooted181 (route165 hc f h p r) (route165 hc f h q r)
        (spin161 hc f h s) := rfl
  rw [e (.left a y),e (.right x' b),e (.right x b),e (.left a y')]
  rw [telescope181,telescope181,sibling186 hc f h a b]
#print axioms square186

variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)

def holonomy186 : Subgroup (CategoryTheory.Aut (path159 hc f r h)) where
  carrier := {p | Route160 (move161 hc f h) r r p}
  one_mem' := Route160.idle r
  mul_mem' := by
    intro p q hp hq
    exact Route160.cat hq hp
  inv_mem' := by
    intro p hp
    exact Route160.back hp
#print axioms holonomy186

theorem abelian186 (p q : holonomy186 hc f h r) : p * q = q * p := by
  apply Subtype.ext
  exact commute180 (path180 hc f h r) q.val p.val
#print axioms abelian186

theorem generator186 {x y : Br i j} (s : Spin161 x y) :
    defect165 hc f h r s ∈ holonomy186 hc f h r :=
  Route160.cat (.back (actual165 hc f h x r))
    (.cat (.atom ⟨s,rfl⟩) (actual165 hc f h y r))
#print axioms generator186

theorem span186 (H : Subgroup (CategoryTheory.Aut (path159 hc f r h))) :
    holonomy186 hc f h r ≤ H ↔
      ∀ (x y : Br i j) (s : Spin161 x y), defect165 hc f h r s ∈ H := by
  constructor
  · exact fun sub _ _ s => sub (generator186 hc f h r s)
  intro gen p hp
  let d := fun x => route165 hc f h x r
  have all {x y : Br i j} {q : path159 hc f x h ≅ path159 hc f y h}
      (hq : Route160 (move161 hc f h) x y q) : rooted181 (d x) (d y) q ∈ H := by
    refine close183 (move161 hc f h) (fun x y q => rooted181 (d x) (d y) q ∈ H)
      ?_ ?_ ?_ ?_ hq
    · rintro x y q ⟨s,rfl⟩
      exact gen x y s
    · intro x
      have e : rooted181 (d x) (d x) (Iso.refl _) = Iso.refl _ := by
        apply Iso.ext
        simp [rooted181]
      rw [e]
      exact H.one_mem
    · intro x y q ih
      have e : rooted181 (d y) (d x) q.symm = (rooted181 (d x) (d y) q).symm := by
        apply Iso.ext
        simp [rooted181]
      rw [e]
      exact H.inv_mem ih
    · intro x y z q t ih jh
      rw [← telescope181 (d x) (d y) (d z) q t]
      exact H.mul_mem jh ih
  have e : rooted181 (d r) (d r) p = p := by
    unfold rooted181
    rw [commute180 (path180 hc f h r) p (d r)]
    apply Iso.ext
    simp
  have mem := all (x := r) (y := r) (q := p) hp
  rw [e] at mem
  exact mem
#print axioms span186

def observeGroup186 : CategoryTheory.Aut (path159 hc f r h) →*
    CategoryTheory.Aut (face183 hc f h A b r) where
  toFun := fun p => cell183 hc f h A b (x := r) (y := r) p
  map_one' := Iso.ext rfl
  map_mul' := fun _ _ => Iso.ext rfl
#print axioms observeGroup186

theorem kernel186 : balance181 hc f h r ↔
    ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      holonomy186 hc f h r ≤ (observeGroup186 hc f h a u r).ker := by
  rw [spinTest185]
  constructor
  · intro fix a u hu
    apply (span186 hc f h r _).mpr
    intro x y s
    obtain ⟨t,m,hm,e⟩ := fix x y s a u hu
    change (cell183 hc f h a u (x := r) (y := r) (defect165 hc f h r s)) = Iso.refl _
    exact Iso.ext ((one185 hc f h a u r hm _).mp e)
  · intro sub x y s a u hu
    have eq : observeGroup186 hc f h a u r (defect165 hc f h r s) = 1 :=
      sub a u hu (generator186 hc f h r s)
    exact ⟨r,𝟙 _,unit185 hc f h a u r,
      (one185 hc f h a u r (unit185 hc f h a u r) _).mpr (congrArg Iso.hom eq)⟩
#print axioms kernel186

theorem point186 {x y : Br i j} (s : Spin161 x y)
    (small : j ≤ i + 3) :
    canonical185 hc f h A b r x ≫
      (cell183 hc f h A b (x := r) (y := r) (defect165 hc f h r s)).hom =
        canonical185 hc f h A b r x := by
  have eq := (elementary165 hc f h r).mp ((oneRoot164 hc f h r).mpr
    (short165 hc f h r small)) x y s
  rw [eq]
  exact Category.comp_id _
#print axioms point186


inductive Separate186 {i j : ℕ} : ∀ {x y z : Br i j}, Spin161 x y → Spin161 x z → Prop
  | same {x y} (a : Spin161 x y) : Separate186 a a
  | lr {k : ℕ} {x x' : Br i k} {y y' : Br k j} (a : Spin161 x x') (b : Spin161 y y') :
      Separate186 (.left a y) (.right x b)
  | rl {k : ℕ} {x x' : Br i k} {y y' : Br k j} (a : Spin161 x x') (b : Spin161 y y') :
      Separate186 (.right x b) (.left a y)
#print axioms Separate186

def lower186 {x y z : Br i j} (a : Spin161 x y) (c : Spin161 x z) :=
  Route160 (below162 (move161 hc f h) weight162 (weight162 x)) y z
    ((spin161 hc f h a).symm ≪≫ spin161 hc f h c)
#print axioms lower186

theorem separate186 {x y z : Br i j} (a : Spin161 x y) (c : Spin161 x z)
    (ok : Separate186 a c) : lower186 hc f h a c := by
  cases ok with
  | same =>
    unfold lower186
    have e {m n : Br i j} (s : Spin161 m n) : (spin161 hc f h s).symm ≪≫ spin161 hc f h s = Iso.refl _ := by
      apply Iso.ext
      simp
    rw [e]
    exact .idle _
  | lr u v =>
    exact cell162 _ _ (lower162 hc f h (.left u _) (.one (.right _ v)))
      (lower162 hc f h (.right _ v) (.one (.left u _)))
      (congrArg Iso.hom (sibling186 hc f h u v))
  | rl u v =>
    exact cell162 _ _ (lower162 hc f h (.right _ v) (.one (.left u _)))
      (lower162 hc f h (.left u _) (.one (.right _ v)))
      (congrArg Iso.hom (sibling186 hc f h u v).symm)
#print axioms separate186

def remaining186 :=
  ∀ {x y z : Br i j} (a : Spin161 x y) (c : Spin161 x z),
    ¬ Separate186 a c → lower186 hc f h a c
#print axioms remaining186

theorem reduce186 (ok : remaining186 hc f h) : balance181 hc f h r := by
  rw [individual181,← elementary165 hc f h r,oneRoot164 hc f h r]
  apply (loops160 _).mpr
  apply rotations162 hc f h r
  rintro x y z _ _ ⟨a,rfl⟩ ⟨c,rfl⟩
  by_cases e : Separate186 a c
  · exact separate186 hc f h a c e
  · exact ok a c e
#print axioms reduce186

theorem obstruction186 (bad : ¬ balance181 hc f h r) :
    ∃ (x y z : Br i j) (a : Spin161 x y) (c : Spin161 x z),
      ¬ Separate186 a c ∧ ¬ lower186 hc f h a c := by
  by_contra no
  apply bad
  apply reduce186
  intro x y z a c ne
  by_contra fail
  exact no ⟨x,y,z,a,c,ne,fail⟩
#print axioms obstruction186

include r in
theorem universal186 (ok : remaining186 hc f h)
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
  have bal := reduce186 hc f h r ok
  exact universal183 hc f h r ((intrinsic183 hc f h r).mp bal) F
#print axioms universal186


theorem allFixed186 (ok : remaining186 hc f h) {x y : Br i j} (s : Spin161 x y)
    (t : Br i j) (m : face183 hc f h A b t ⟶ face183 hc f h A b r) :
    m ≫ (cell183 hc f h A b (x := r) (y := r) (defect165 hc f h r s)).hom = m := by
  rw [(individual181 hc f h r).mp (reduce186 hc f h r ok) x y s]
  exact Category.comp_id _
#print axioms allFixed186

theorem dichotomy186 :
    (∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      stable183 hc f h a u r (canonical185 hc f h a u r) ∧
        canonical185 hc f h a u r r = 𝟙 _) ∨
    (∃ (v w z : Br i j) (p : Spin161 v w) (q : Spin161 v z),
      ¬ Separate186 p q ∧ ¬ lower186 hc f h p q) ∧
    i + 4 ≤ j ∧ ∃ (x y : Br i j) (s : Spin161 x y) (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) ∧
      ∀ (t : Br i j) (m : face183 hc f h a u t ⟶ face183 hc f h a u r),
        m ∈ orbit184 hc f h a u r t →
        m ≫ (cell183 hc f h a u (x := r) (y := r) (defect165 hc f h r s)).hom ≠ m := by
  rcases dichotomy185 hc f h r with good | bad
  · exact Or.inl good
  right
  have fail : ¬ balance181 hc f h r := by
    intro bal
    obtain ⟨x,y,s,a,u,mem,none⟩ := bad
    obtain ⟨t,m,hm,e⟩ := (spinTest185 hc f h r).mp bal x y s a u mem
    exact none t m hm e
  refine ⟨obstruction186 hc f h r fail,?_,bad⟩
  by_contra small
  apply fail
  rw [individual181,← elementary165 hc f h r,oneRoot164 hc f h r]
  exact short165 hc f h r (by omega)
#print axioms dichotomy186

end Sites

section Representation
variable {I : Type} [Category.{0} I] {D : Type u} [Bicategory.{0,0} D]
    (X : I → D) (d : ∀ {j k : I}, (j ⟶ k) → (X j ⟶ X k))
    (T : D) (o : I) (r : ∀ j, o ⟶ j)


def unit186 (u : d (r o) ≅ 𝟙 (X o)) : post185 X d T (r o) ≅ 𝟭 (T ⟶ X o) :=
  NatIso.ofComponents (fun x => Bicategory.whiskerLeftIso x u ≪≫ ρ_ x) (by
    intro x y m
    change (m ▷ d (r o)) ≫ y ◁ u.hom ≫ (ρ_ y).hom = (x ◁ u.hom ≫ (ρ_ x).hom) ≫ m
    rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,
      Bicategory.rightUnitor_naturality,Category.assoc])
#print axioms unit186

def comp186 {j k : I} (a : j ⟶ k) (v : d (r j) ≫ d a ≅ d (r k)) :
    post185 X d T (r j) ⋙ post185 X d T a ≅ post185 X d T (r k) :=
  NatIso.ofComponents (fun x => α_ x (d (r j)) (d a) ≪≫ Bicategory.whiskerLeftIso x v) (by
    intro x y m
    change ((m ▷ d (r j)) ▷ d a) ≫ (α_ y (d (r j)) (d a)).hom ≫ y ◁ v.hom =
      ((α_ x (d (r j)) (d a)).hom ≫ x ◁ v.hom) ≫ m ▷ d (r k)
    rw [← Category.assoc,Bicategory.associator_naturality_left,Category.assoc,
      ← Bicategory.whisker_exchange,Category.assoc])
#print axioms comp186

end Representation

section Control
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


variable {L : Type} (S : Set (Joint177 i)) (x : List L → Joint177 i)
  (old : Joint177 i) (menu : List L → Joint177 i → ℕ → Joint177 i)


variable (price : List L → Joint177 i → Joint177 i → ℝ)
  (terminal : List L → Joint177 i → ℝ) (next : List L → L)



variable (V : List L → Joint177 i → ℝ) (kernel : List L → ℕ → ℝ)
    (obs : List L → ℕ → L) (cost : List L → Joint177 i → ℕ → ℝ)


def expected186 (h : List L) (a : Joint177 i) (j : ℕ) :=
  ∑' t, kernel h t * loss183 i a menu price V h (obs h t) j
#print axioms expected186

theorem selector186 (closed : IsClosed S)
    (best : ∀ h a j, best179 i S (x h) (menu h a j))
    (keep : ∀ h a, best179 i S (x h) a → ∀ j, menu h a j = a)
    (law : ∀ h, HasSum (kernel h) 1) (pos : ∀ h t, 0 ≤ kernel h t)
    (summable : ∀ h a j, Summable (fun t => kernel h t * loss183 i a menu price V h (obs h t) j))
    (tail : ∀ h a, ∃ N, ∀ j ≥ N, ∀ t, expected186 i menu price V kernel obs h a 0 ≤
      loss183 i a menu price V h (obs h t) j) :
    ∃ π : List L → Joint177 i → ℕ, ∀ h a,
      (∃ z ∈ rules180 i S (x h) a, z (x h) = menu h a (π h a)) ∧
      stochastic185 i menu price V kernel obs (expected186 i menu price V kernel obs) h a (π h a) ∧
      ∀ (p : ℕ → ℝ), (∀ j, 0 ≤ p j) → HasSum p 1 → ∀ z,
        HasSum (fun j => p j * expected186 i menu price V kernel obs h a j) z →
        expected186 i menu price V kernel obs h a (π h a) ≤ z := by
  refine policy185 i S x menu price V kernel obs _ closed best keep ?_ ?_
  · intro h a
    obtain ⟨N,hn⟩ := tail h a
    let v := expected186 i menu price V kernel obs h a 0
    have mean : HasSum (fun t => kernel h t * v) v := by simpa using (law h).mul_right v
    exact ⟨N,fun j hj => hasSum_le (fun t => mul_le_mul_of_nonneg_left
      (hn j hj t) (pos h t)) mean (summable h a j).hasSum⟩
  · intro h a j
    exact (summable h a j).hasSum
#print axioms selector186

open Filter Topology

theorem value186 {P : Type} (stage : P → ℕ → ℝ) (residual : P → ℕ → ℝ)
    (total : P → ℝ) (v : ℝ) (w : P)
    (initial : ∀ p, residual p 0 = v)
    (lower : ∀ p n, residual p n ≤ stage p n + residual p (n+1))
    (tight : ∀ n, residual w n = stage w n + residual w (n+1))
    (sum : ∀ p, HasSum (stage p) (total p))
    (vanish : ∀ p, Tendsto (residual p) atTop (𝓝 0)) :
    IsLeast (Set.range total) v := by
  refine ⟨⟨w,(exact185 _ _ _ tight (sum w) (vanish w)).symm.trans (initial w)⟩,?_⟩
  rintro _ ⟨p,rfl⟩
  rw [← initial p]
  exact infinite185 _ _ _ (lower p) (sum p) (vanish p)
#print axioms value186

end Control

section Allocation
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))

def harvest186 (reward : ℕ → Fin k → ℕ) (t : ℕ) :=
  ∑ i ∈ need t, reward t i
#print axioms harvest186

def received186 (alloc : ℕ → Finset (Fin k)) (lost : ℕ → Fin k → Bool)
    (delay : ℕ → Fin k → ℕ) (i : Fin k) (t : ℕ) :=
  ∃ s, i ∈ alloc s ∧ lost s i = false ∧ s + delay s i = t
#print axioms received186

theorem receipt186 (reward : ℕ → Fin k → ℕ) (init : ℕ)
    (lost : ℕ → Fin k → Bool) (delay : ℕ → Fin k → ℕ)
    (supply : ∀ N, ∃ s > N, 0 < harvest186 k need reward s) :
    ∃ alloc : ℕ → Finset (Fin k),
      (∀ n, reserve185 k need (harvest186 k need reward) init n +
        ∑ t ∈ Finset.range n, (alloc t).card =
        init + ∑ t ∈ Finset.range n, harvest186 k need reward t) ∧
      ∀ i N, (∀ t > N, i ∈ need t) → (∀ t > N, lost t i = false) →
        ∃ t > N, received186 k alloc lost delay i t := by
  let rate := harvest186 k need reward
  obtain ⟨alloc,ok⟩ := dispatch185 k need rate init
  refine ⟨alloc,?_,?_⟩
  · intro n
    have eq (t) := (ok t).2.2
    simp only [eq]
    exact balance185 k need rate init n
  · intro i N req safe
    let inc := fun t => reserve185 k need rate init t + rate t
    have again : ∀ n, ∃ s > n, 0 < inc s := by
      intro n
      obtain ⟨s,lo,h⟩ := supply n
      exact ⟨s,lo,lt_of_lt_of_le h (Nat.le_add_left _ _)⟩
    obtain ⟨s,lo,mem,_,_⟩ := delivery185 inc (fun _ => 0) k need alloc
      (fun t => (ok t).1) again i N req (fun _ => 0) 0 (fun _ => le_rfl)
    exact ⟨s + delay s i,lt_of_lt_of_le lo (Nat.le_add_right _ _),s,mem,safe s lo,rfl⟩
#print axioms receipt186

end Allocation
end
end KUOS.Architecture.DependentOriginationEtaV186
