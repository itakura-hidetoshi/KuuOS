import KUOS.Architecture.DependentOriginationEtaV187

/-! Contextual rotation cells, cone morphisms and bounded policies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV188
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
section Generic
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {U V W U' V' W' U'' V'' W'' : D}
  {p : U ⟶ V} {q : V ⟶ W} {p' : U' ⟶ V'} {q' : V' ⟶ W'}
  {p'' : U'' ⟶ V''} {q'' : V'' ⟶ W''}

theorem pair188 (x : Link p p') (y : Link q q') (z : Link p' p'') (w : Link q' q'') :
    linkChain (linkPair x y) (linkPair z w) = linkPair (linkChain x z) (linkChain y w) := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := x
  obtain ⟨⟨_⟩,⟨d⟩,j⟩ := y
  obtain ⟨⟨e⟩,⟨f⟩,k⟩ := z
  obtain ⟨⟨_⟩,⟨g⟩,l⟩ := w
  cases a
  cases b
  cases d
  cases e
  cases f
  cases g
  let mix {m n : U ⟶ V} {s t : V ⟶ W} (a : m ≅ n) (b : s ≅ t) :=
    Bicategory.whiskerRightIso a s ≪≫ Bicategory.whiskerLeftIso n b
  change fixed (mix i j ≪≫ mix k l) = fixed (mix (i ≪≫ k) (j ≪≫ l))
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  change (i.hom ▷ q ≫ p' ◁ j.hom) ≫ k.hom ▷ q' ≫ p'' ◁ l.hom =
    (i.hom ≫ k.hom) ▷ q ≫ p'' ◁ (j.hom ≫ l.hom)
  rw [Bicategory.comp_whiskerRight,Bicategory.whiskerLeft_comp,Category.assoc,
    Category.assoc,← Category.assoc (p' ◁ j.hom),Bicategory.whisker_exchange,Category.assoc]
  rfl
#print axioms pair188

theorem id188 : linkChain (keep p) (keep p) = keep p := by
  change fixed (Iso.refl p ≪≫ Iso.refl p) = fixed (Iso.refl p)
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp
#print axioms id188
end Generic


section Reflect
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E M N : D}
  {p : A ⟶ B} {q : C ⟶ E} {x y : M ⟶ N}

theorem reflect188 (u : Link p x) (v : Link q y) :
    Function.Injective (frame183 u v) := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := u
  obtain ⟨⟨c⟩,⟨d⟩,j⟩ := v
  cases a
  cases b
  cases c
  cases d
  rintro ⟨⟨_⟩,⟨_⟩,s⟩ ⟨⟨_⟩,⟨_⟩,t⟩ eq
  change i.symm ≪≫ s ≪≫ j = i.symm ≪≫ t ≪≫ j at eq
  have e : s = t := by
    apply Iso.ext
    have f := congrArg Iso.hom eq
    simp only [Iso.trans_hom] at f
    exact (cancel_mono j.hom).mp ((cancel_epi i.symm.hom).mp f)
  cases e
  rfl
#print axioms reflect188
end Reflect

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
theorem both188 (x y z : Bundle159 hc (J i) (J j)) (a b c : Bundle159 hc (J j) (J k))
    (ex : x.change = y.change) (ey : y.change = z.change)
    (ea : a.change = b.change) (eb : b.change = c.change)
    (m : Link x.leg y.leg) (n : Link y.leg z.leg)
    (o : Link a.leg b.leg) (p : Link b.leg c.leg) :
    linkChain (beside161 hc x y a b ex ea m o) (beside161 hc y z b c ey eb n p) =
      beside161 hc x z a c (ex.trans ey) (ea.trans eb) (linkChain m n) (linkChain o p) := by
  obtain ⟨s,X,u⟩ := x
  obtain ⟨s',X',u'⟩ := y
  obtain ⟨s'',X'',u''⟩ := z
  obtain ⟨t,Y,v⟩ := a
  obtain ⟨t',Y',v'⟩ := b
  obtain ⟨t'',Y'',v''⟩ := c
  change s = s' at ex
  change s' = s'' at ey
  change t = t' at ea
  change t' = t'' at eb
  subst s'' s' t'' t'
  change Link u u' at m
  change Link u' u'' at n
  change Link v v' at o
  change Link v' v'' at p
  obtain ⟨⟨em⟩,⟨_⟩,M⟩ := m
  obtain ⟨⟨en⟩,⟨_⟩,N⟩ := n
  obtain ⟨⟨eo⟩,⟨_⟩,O⟩ := o
  obtain ⟨⟨ep⟩,⟨_⟩,P⟩ := p
  subst X'' X' Y'' Y'
  let F := trSite hc s
  let d := δ₁ hc s t
  let L {m n : X ⟶ trSite hc s} (z : m ≅ n) : Link (preLeg Y m) (preLeg Y n) :=
    fixed (preIso Y z ≪≫ Iso.refl _)
  let R {m n : Y ⟶ trSite hc t} (z : m ≅ n) : Link (postLeg m F) (postLeg n F) :=
    fixed (StrongTransPostcomposition.iso F z ≪≫ Iso.refl _)
  change linkChain (linkPair (L M) (linkPair (R O) (keep d)))
    (linkPair (L N) (linkPair (R P) (keep d))) =
    linkPair (L (M ≪≫ N)) (linkPair (R (O ≪≫ P)) (keep d))
  have left : linkChain (L M) (L N) = L (M ≪≫ N) := by
    change fixed ((preIso Y M ≪≫ Iso.refl _) ≪≫ (preIso Y N ≪≫ Iso.refl _)) =
      fixed (preIso Y (M ≪≫ N) ≪≫ Iso.refl _)
    apply congrArg DependentOriginationEtaV149Cells.fixed
    apply Iso.ext
    simp only [Iso.trans_hom,Iso.refl_hom,Category.comp_id]
    rfl
  have right : linkChain (R O) (R P) = R (O ≪≫ P) := by
    let post {m n : Y ⟶ trSite hc t} (z : m ≅ n) : postLeg m F ≅ postLeg n F :=
      StrongTransPostcomposition.iso F z
    change fixed ((post O ≪≫ Iso.refl _) ≪≫ (post P ≪≫ Iso.refl _)) =
      fixed (post (O ≪≫ P) ≪≫ Iso.refl _)
    apply congrArg DependentOriginationEtaV149Cells.fixed
    apply Iso.ext
    simp only [Iso.trans_hom,Iso.refl_hom,Category.comp_id]
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro w
    change F.map₂ (O.hom.as.app w) ≫ F.map₂ (P.hom.as.app w) =
      F.map₂ (O.hom.as.app w ≫ P.hom.as.app w)
    rw [PrelaxFunctor.map₂_comp]
  rw [pair188,pair188,left,right,id188]
#print axioms both188

theorem slide188 {x y z x' y' z' : Bundle159 hc (J i) (J k)}
    (a : x = x') (b : y = y') (c : z = z') (m : Link x'.leg y'.leg) (n : Link y'.leg z'.leg) :
    linkChain (move186 hc a b m) (move186 hc b c n) = move186 hc a c (linkChain m n) := by
  cases a
  cases b
  cases c
  rfl
#print axioms slide188

def left188 (c : Br j k) {x y : Br i j}
    (u : Link (gather159 hc f x).leg (gather159 hc f y).leg) :
    Link (gather159 hc f (.fork x c)).leg (gather159 hc f (.fork y c)).leg :=
  move186 hc (gatherFork159 hc f x c) (gatherFork159 hc f y c)
    (beside161 hc (gather159 hc f x) (gather159 hc f y) (gather159 hc f c) (gather159 hc f c) (change161 hc f x y) rfl u (keep _))
#print axioms left188

theorem leftChain188 (c : Br j k) {x y z : Br i j}
    (u : Link (gather159 hc f x).leg (gather159 hc f y).leg) (v : Link (gather159 hc f y).leg (gather159 hc f z).leg) :
    linkChain (left188 hc f c (x := x) (y := y) u) (left188 hc f c (x := y) (y := z) v) =
      left188 hc f c (x := x) (y := z) (linkChain u v) := by
  unfold left188
  rw [slide188,both188,id188]
#print axioms leftChain188

def right188 (c : Br k i) {x y : Br i j}
    (u : Link (gather159 hc f x).leg (gather159 hc f y).leg) :
    Link (gather159 hc f (.fork c x)).leg (gather159 hc f (.fork c y)).leg :=
  move186 hc (gatherFork159 hc f c x) (gatherFork159 hc f c y)
    (beside161 hc (gather159 hc f c) (gather159 hc f c) (gather159 hc f x) (gather159 hc f y) rfl (change161 hc f x y) (keep _) u)
#print axioms right188

theorem rightChain188 (c : Br k i) {x y z : Br i j}
    (u : Link (gather159 hc f x).leg (gather159 hc f y).leg) (v : Link (gather159 hc f y).leg (gather159 hc f z).leg) :
    linkChain (right188 hc f c (x := x) (y := y) u) (right188 hc f c (x := y) (y := z) v) =
      right188 hc f c (x := x) (y := z) (linkChain u v) := by
  unfold right188
  rw [slide188,both188,id188]
#print axioms rightChain188

local notation "L" => spinLink161 hc f
inductive Filled188 (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E) {i j : ℕ} {x : Br i j} :
    ∀ {y z : Br i j}, Spin161 x y → Spin161 x z → Prop
  | same {y : Br i j} (a : Spin161 x y) : Filled188 hc f a a
  | square {y z v : Br i j} {a : Spin161 x y} {b : Spin161 x z}
      (u : Spin161 y v) (w : Spin161 z v) :
      linkChain (spinLink161 hc f a) (spinLink161 hc f u) = linkChain (spinLink161 hc f b) (spinLink161 hc f w) → Filled188 hc f a b
  | long {y z u v : Br i j} {a : Spin161 x y} {b : Spin161 x z}
      (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v) :
      linkChain (spinLink161 hc f a) (spinLink161 hc f s) = linkChain (spinLink161 hc f b) (linkChain (spinLink161 hc f t) (spinLink161 hc f w)) → Filled188 hc f a b
  | flip {y z : Br i j} {a : Spin161 x y} {b : Spin161 x z} :
      Filled188 hc f a b → Filled188 hc f b a
#print axioms Filled188

theorem liftCell188 {x y z : Br i j} {a : Spin161 x y} {b : Spin161 x z}
    (p : Filled188 hc f a b) (F : Br i j → Br k l)
    (g : ∀ {u v}, Spin161 u v → Spin161 (F u) (F v))
    (M : ∀ {u v : Br i j}, Link (gather159 hc f u).leg (gather159 hc f v).leg →
      Link (gather159 hc f (F u)).leg (gather159 hc f (F v)).leg)
    (edge : ∀ {u v : Br i j} (s : Spin161 u v), L (g s) = M (u := u) (v := v) (L s))
    (comp : ∀ {u v w : Br i j} (m : Link (gather159 hc f u).leg (gather159 hc f v).leg)
      (n : Link (gather159 hc f v).leg (gather159 hc f w).leg),
      linkChain (M (u := u) (v := v) m) (M (u := v) (v := w) n) =
        M (u := u) (v := w) (linkChain m n)) : Filled188 hc f (g a) (g b) := by
  induction p with
  | same => exact .same _
  | square u w eq =>
    refine .square (g u) (g w) ?_
    simp only [edge,comp,eq]
  | long s t w eq =>
    refine .long (g s) (g t) (g w) ?_
    simp only [edge,comp,eq]
  | flip _ ih => exact .flip ih
#print axioms liftCell188

theorem siblings188 {x x' : Br i j} {y y' : Br j k}
    (a : Spin161 x x') (b : Spin161 y y') : Filled188 hc f (.left a y) (.right x b) := by
  refine .square (.right x' b) (.left a y') ?_
  rw [left186 hc f a y,right186 hc f x' b,right186 hc f x b,left186 hc f a y']
  apply slide186
  exact fuse186 hc (gather159 hc f x) (gather159 hc f x') (gather159 hc f y)
    (gather159 hc f y') (change161 hc f x x') (change161 hc f y y')
    (spinLink161 hc f a) (spinLink161 hc f b)
#print axioms siblings188

theorem lower188 {x y z : Br i j} {a : Spin161 x y} {b : Spin161 x z}
    (p : Filled188 hc f a b) : lower186 hc f h a b := by
  have e {p q : Br i j} (s : Spin161 p q) :
      spin161 hc f h s = frame183 (shift159 hc f p h) (shift159 hc f q h) (L s) := rfl
  induction p with
  | same => exact separate186 hc f h _ _ (.same _)
  | @square y z v a b u w eq =>
    apply cell162 _ _ (lower162 hc f h a (.one u)) (lower162 hc f h b (.one w))
    have r : spin161 hc f h a ≪≫ spin161 hc f h u = spin161 hc f h b ≪≫ spin161 hc f h w := by
      rw [e a,e b,e u,e w,chain183,chain183,eq]
    exact congrArg Iso.hom r
  | @long y z u v a b s t w eq =>
    apply cell162 _ _ (lower162 hc f h a (.one s)) (lower162 hc f h b (.two t w))
    have r : spin161 hc f h a ≪≫ spin161 hc f h s =
        spin161 hc f h b ≪≫ spin161 hc f h t ≪≫ spin161 hc f h w := by
      rw [e a,e b,e s,e t,e w,chain183,chain183,chain183,eq]
    exact congrArg Iso.hom r
  | flip _ ih => exact Route160.back ih
#print axioms lower188

def natural188 (i j : ℕ) := ∀ {a b c d : ℕ}, i ≤ a → d ≤ j →
  ∀ (x : Br a b) (y : Br b c) (z : Br c d) {v : Br a d}
    (t : Spin161 (.fork (.fork x y) z) v), Filled188 hc f (.top x y z) t
#print axioms natural188

theorem all188 {x y z : Br i j} (a : Spin161 x y) (b : Spin161 x z)
    (ok : natural188 hc f i j) : Filled188 hc f a b := by
  induction a with
  | top u v w => exact ok le_rfl le_rfl u v w b
  | left u c ih =>
    cases b with
    | top a b _ => exact .flip (ok le_rfl le_rfl a b c (.left u c))
    | left v _ =>
      have len := span158 c
      exact liftCell188 hc f (ih v (fun lo hi => ok lo (hi.trans len.le)))
        (fun x => .fork x c) (fun s => .left s c) (left188 hc f c)
        (fun s => left186 hc f s c) (leftChain188 hc f c)
    | right _ v => exact siblings188 hc f u v
  | right c u ih =>
    cases b with
    | top a b _ => exact .flip (ok le_rfl le_rfl a b _ (.right _ u))
    | left v _ => exact .flip (siblings188 hc f v u)
    | right _ v =>
      have len := span158 c
      exact liftCell188 hc f (ih v (fun lo hi => ok (len.le.trans lo) hi))
        (fun x => .fork c x) (fun s => .right c s) (right188 hc f c)
        (fun s => right186 hc f c s) (rightChain188 hc f c)
#print axioms all188

theorem vanish188 (ok : natural188 hc f i j) : holonomy186 hc f h r = ⊥ := by
  apply (trivial187 hc f h r).mpr
  apply reduce186
  intro x y z a b _
  exact lower188 hc f h (all188 hc f a b ok)
#print axioms vanish188

def pent188 (i j : ℕ) :=
  ∀ {a b c d e : ℕ}, i ≤ a → e ≤ j → ∀ (p : Br a b) (q : Br b c) (s : Br c d) (t : Br d e),
    linkChain (L (.top (.fork p q) s t)) (L (.top p q (.fork s t))) =
    linkChain (L (.left (.top p q s) t))
      (linkChain (L (.top p (.fork q s) t)) (L (.right p (.top q s t))))
#print axioms pent188


def squares188 (i j : ℕ) :=
  ∀ {a b c d : ℕ}, i ≤ a → d ≤ j → ∀ (p : Br a b) (q : Br b c) (s : Br c d),
  (∀ {p' : Br a b} (u : Spin161 p p'),
    linkChain (L (.top p q s)) (L (.left u (.fork q s))) =
    linkChain (L (.left (.left u q) s)) (L (.top p' q s))) ∧
  (∀ {q' : Br b c} (u : Spin161 q q'),
    linkChain (L (.top p q s)) (L (.right p (.left u s))) =
    linkChain (L (.left (.right p u) s)) (L (.top p q' s))) ∧
  (∀ {s' : Br c d} (u : Spin161 s s'),
    linkChain (L (.top p q s)) (L (.right p (.right q u))) =
    linkChain (L (.right (.fork p q) u)) (L (.top p q s')))
#print axioms squares188

theorem roots188 (sq : squares188 hc f i j) (pt : pent188 hc f i j) :
    natural188 hc f i j := by
  intro a b c d lo hi x y z v t
  obtain ⟨fst,mid,last⟩ := sq lo hi x y z
  cases t with
  | top => exact .same _
  | right _ u => exact .square (.right x (.right y u)) (.top _ _ _) (last u)
  | left u _ =>
    cases u with
    | top p q _ =>
      exact .long (.top p q (.fork y z)) (.top p (.fork q y) z)
        (.right p (.top q y z)) (pt lo hi p q y z)
    | left u _ => exact .square (.left u _) (.top _ _ _) (fst u)
    | right _ u => exact .square (.right _ (.left u _)) (.top _ _ _) (mid u)
#print axioms roots188

def apex188 (p : Br i j) (q : Br j k) (s : Br k l) :
    Link (gather159 hc f (.fork (.fork p q) s)).leg (gather159 hc f (.fork p (.fork q s))).leg := by
  rw [gatherFork159,gatherFork159,gatherFork159,gatherFork159]
  exact turned159 hc (gather159 hc f p) (gather159 hc f q) (gather159 hc f s)
#print axioms apex188

theorem top188 (p : Br i j) (q : Br j k) (s : Br k l) :
    L (.top p q s) = apex188 hc f p q s := by
  rfl
#print axioms top188

theorem expanded188 {m : ℕ} (p : Br i j) (q : Br j k) (s : Br k l) (t : Br l m) :
    linkChain (L (.top (.fork p q) s t)) (L (.top p q (.fork s t))) =
      linkChain (L (.left (.top p q s) t))
        (linkChain (L (.top p (.fork q s) t)) (L (.right p (.top q s t)))) ↔
    linkChain (apex188 hc f (.fork p q) s t) (apex188 hc f p q (.fork s t)) =
      linkChain (left188 hc f t (x := .fork (.fork p q) s) (y := .fork p (.fork q s)) (apex188 hc f p q s))
        (linkChain (apex188 hc f p (.fork q s) t)
          (right188 hc f p (x := .fork (.fork q s) t) (y := .fork q (.fork s t)) (apex188 hc f q s t))) := by
  simp only [left186,right186,top188,left188,right188]
#print axioms expanded188

theorem four188 (small : j ≤ i+4) (ok : pent188 hc f i j) :
    holonomy186 hc f h r = ⊥ := by
  apply vanish188
  intro a b c d lo hi x y z v t
  have hx := span158 x
  have hy := span158 y
  have hz := span158 z
  cases t with
  | top => exact .same _
  | right _ u => have := width165 u; omega
  | left u _ =>
    cases u with
    | top p q _ =>
      exact .long (.top p q (.fork y z)) (.top p (.fork q y) z)
        (.right p (.top q y z)) (ok lo hi p q y z)
    | left u _ => have := width165 u; omega
    | right _ u => have := width165 u; omega
#print axioms four188


theorem raw188 (ok : holonomy186 hc f h r = ⊥) {x y z : Br i j}
    (a : Spin161 x y) (b : Spin161 x z) : Filled188 hc f a b := by
  have ind := (trivial187 hc f h r).mp ok
  rw [individual181,← elementary165 hc f h r,oneRoot164 hc f h r] at ind
  obtain ⟨sq,pt⟩ := (exact166 hc f h r).mp ind
  have e {p q : Br i j} (s : Spin161 p q) :
      spin161 hc f h s = frame183 (shift159 hc f p h) (shift159 hc f q h) (L s) := rfl
  have peak := classify166 a b
  induction peak with
  | same => exact .same _
  | @square y z v a b len u w =>
    refine .square u w ?_
    have m := sq a b u w len
    simp only [e,chain183] at m
    exact reflect188 (shift159 hc f x h) (shift159 hc f v h) m
  | @long y z u v a b s t w =>
    refine .long s t w ?_
    have m := pt a b s t w
    simp only [e,chain183] at m
    exact reflect188 (shift159 hc f x h) (shift159 hc f v h) m
  | flip _ ih => exact .flip ih
#print axioms raw188

theorem localGlobal188 :
    natural188 hc f i j ↔ ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ (le : a ≤ b) (x : Br a b),
      holonomy186 hc f le x = ⊥ := by
  constructor
  · intro ok a b lo hi le x
    exact vanish188 hc f le x (fun u v => ok (lo.trans u) (v.trans hi))
  · intro ok a b c d lo hi x y z v t
    have le := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork x y) z)).le
    exact raw188 hc f le (.fork (.fork x y) z) (ok lo hi le (.fork (.fork x y) z)) (.top x y z) t
#print axioms localGlobal188

theorem exactFour188 (small : j ≤ i+4) : holonomy186 hc f h r = ⊥ ↔ pent188 hc f i j := by
  refine ⟨?_,four188 hc f h r small⟩
  intro flat a b c d e lo hi p q s t
  have hp := span158 p
  have hq := span158 q
  have hs := span158 s
  have ht := span158 t
  have eq₁ : a = i := by omega
  have eq₂ : e = j := by omega
  subst a e
  have eq := (four187 hc f h r small).mp flat (.top (.fork p q) s t) (.left (.top p q s) t)
    (.top p q (.fork s t)) (.top p (.fork q s) t) (.right p (.top q s t))
  have step {u v : Br i j} (m : Spin161 u v) :
      spin161 hc f h m = frame183 (shift159 hc f u h) (shift159 hc f v h) (L m) := rfl
  simp only [step,chain183] at eq
  exact reflect188 (shift159 hc f (.fork (.fork (.fork p q) s) t) h)
    (shift159 hc f (.fork p (.fork q (.fork s t))) h) eq
#print axioms exactFour188

include r in
theorem universal188 (ok : natural188 hc f i j)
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
  exact universal187 hc f h r (vanish188 hc f h r ok) F
#print axioms universal188
end Sites

section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (X : I → B) (r : I) (d : ∀ {i j : I}, (i ⟶ j) → (X i ⟶ X j))
  (p : ∀ i, X r ⟶ X i) (c : ∀ {i j : I} (a : i ⟶ j), p i ≫ d a ≅ p j)
  {T : B}


theorem two188 {i j : I} {a b : i ⟶ j} (η : a ⟶ b)
    (map : ∀ {s t : I} {u v : s ⟶ t}, (u ⟶ v) → (d u ⟶ d v))
    (law : (p i ◁ map η) ≫ (c b).hom = (c a).hom) (x : T ⟶ X r) :
    ((x ≫ p i) ◁ map η) ≫ (cone187 X r d p c b x).hom = (cone187 X r d p c a x).hom := by
  change ((x ≫ p i) ◁ map η) ≫ (α_ x (p i) (d b)).hom ≫ x ◁ (c b).hom =
    (α_ x (p i) (d a)).hom ≫ x ◁ (c a).hom
  rw [← Category.assoc,Bicategory.associator_naturality_right,Category.assoc,
    ← Bicategory.whiskerLeft_comp,law]
#print axioms two188

def hom188 (x y : T ⟶ X r) := { n : ∀ i, x ≫ p i ⟶ y ≫ p i //
    ∀ {i j : I} (a : i ⟶ j), (n i ▷ d a) ≫ (cone187 X r d p c a y).hom =
      (cone187 X r d p c a x).hom ≫ n j }
#print axioms hom188

def represent188 (reach : ∀ i, Nonempty (r ⟶ i)) (unit : p r ≅ 𝟙 (X r))
    (x y : T ⟶ X r) : (x ⟶ y) ≃ hom188 X r d p c x y := by
  let u (z : T ⟶ X r) := Bicategory.whiskerLeftIso z unit ≪≫ ρ_ z
  have nat (m : x ⟶ y) : (m ▷ p r) ≫ (u y).hom = (u x).hom ≫ m := by
    change (m ▷ p r) ≫ y ◁ unit.hom ≫ (ρ_ y).hom = (x ◁ unit.hom ≫ (ρ_ x).hom) ≫ m
    rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,
      Bicategory.rightUnitor_naturality,Category.assoc]
  refine ⟨fun m => ⟨fun i => m ▷ p i,fun a => lift187 X r d p c m a⟩,
    fun n => (u x).inv ≫ n.val r ≫ (u y).hom,?_,?_⟩
  · intro m
    change (u x).inv ≫ (m ▷ p r) ≫ (u y).hom = m
    rw [nat,Iso.inv_hom_id_assoc]
  · intro n
    apply Subtype.ext
    symm
    apply unique187 X r d p c _ n.val _ reach n.property
    apply (cancel_mono (u y).hom).mp
    rw [nat,Iso.hom_inv_id_assoc]
#print axioms represent188
end Cones

section Control
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
variable {L : Type}
abbrev Policy188 (L : Type) := List L → Joint177 i → Set.Icc (0 : ℝ) 1
#print axioms Policy188

theorem optimum188 (S : Set (Joint177 i))
    (π : Policy188 i L → List L → Joint177 i → ℕ → ℝ)
    (test : Joint177 i → ℕ → Policy188 i L → ℝ)
    (ct : ∀ x n, Continuous (test x n))
    (feasible : ∀ x ∈ S, ∃ p, ∀ n, test x n p ≤ 0)
    (law : ∀ x ∈ S, ∀ p, (∀ n, test x n p ≤ 0) → ∀ h a,
      (∀ j, 0 ≤ π p h a j) ∧ HasSum (π p h a) 1)
    (stage : Joint177 i → Policy188 i L → ℕ → ℝ)
    (cs : ∀ x n, Continuous (fun p => stage x p n))
    (bound : ℕ → ℝ) (sum : Summable bound)
    (dom : ∀ x n p, ‖stage x p n‖ ≤ bound n) :
    ∃ (V : S → ℝ) (pick : S → Policy188 i L), ∀ x : S, (∀ n, test x n (pick x) ≤ 0) ∧
      (∀ h a, (∀ j, 0 ≤ π (pick x) h a j) ∧ HasSum (π (pick x) h a) 1) ∧
      HasSum (stage x (pick x)) (V x) ∧
      ∀ p, (∀ n, test x n p ≤ 0) → V x ≤ ∑' n, stage x p n := by
  let A := fun x => {p | ∀ n, test x n p ≤ 0}
  have compact (x) : IsCompact (A x) := by
    have e : A x = ⋂ n, {p | test x n p ≤ 0} := by ext p; simp [A]
    rw [e]
    exact (isClosed_iInter fun n => isClosed_le (ct x n) continuous_const).isCompact
  apply minimum187 i S π A (fun x _ => compact x) feasible law stage
  · intro x _ p _
    exact Summable.of_norm_bounded sum (fun n => dom x n p)
  · intro x _
    exact (continuous_tsum (cs x) sum (dom x)).continuousOn
#print axioms optimum188
end Control

section Budget
open Filter Topology
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))
theorem capacity188 (cap rate : ℕ → ℕ) (initial : ℕ) :
    ∃ (alloc : ℕ → Finset (Fin k)) (bank : ℕ → ℕ),
      (∀ t, alloc t ⊆ need t ∧ (alloc t).card ≤ cap t ∧
        (alloc t).card = min (need t).card (min (cap t) (bank t + rate t))) ∧
      (∀ n, bank n + ∑ t ∈ Finset.range n, (alloc t).card =
        initial + ∑ t ∈ Finset.range n, rate t) := by
  let bank : ℕ → ℕ := Nat.rec initial (fun t b =>
    b + rate t - min (need t).card (min (cap t) (b + rate t)))
  let spend := fun t => min (need t).card (min (cap t) (bank t + rate t))
  have ex (t) : ∃ s ⊆ need t, s.card = spend t :=
    by
      obtain ⟨s,_,sub,card⟩ := fill185 (fun t => min (cap t) (bank t + rate t)) (fun _ => 0) k need t
      exact ⟨s,sub,by simpa [budget182,spend] using card⟩
  choose alloc sub eq using ex
  refine ⟨alloc,bank,fun t => ⟨sub t,?_,eq t⟩,?_⟩
  · rw [eq]
    exact le_trans (min_le_right _ _) (min_le_left _ _)
  · intro n
    apply revenue185 (fun t => (alloc t).card) rate bank _ n
    intro t
    change bank (t+1) + (alloc t).card = _
    rw [eq]
    change bank t + rate t - spend t + spend t = _
    exact Nat.sub_add_cancel (le_trans (min_le_right _ _) (min_le_right _ _))
#print axioms capacity188

theorem long188 (bank rate spend : ℕ → ℕ) (B : ℕ)
    (bounded : ∀ n, bank n ≤ B)
    (flow : ∀ n, bank n + ∑ t ∈ Finset.range n, spend t =
      bank 0 + ∑ t ∈ Finset.range n, rate t) :
    Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, (spend t : ℝ)) -
      ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  have van : Tendsto (fun n : ℕ => (B : ℝ) / n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_natCast_atTop_atTop
  have neg := van.neg
  rw [neg_zero] at neg
  have eq (n : ℕ) : (∑ t ∈ Finset.range n, (spend t : ℝ)) -
      ∑ t ∈ Finset.range n, (rate t : ℝ) = (bank 0 : ℝ) - bank n := by
    have e := congrArg (fun a : ℕ => (a : ℝ)) (flow n)
    push_cast at e
    linarith
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le neg van
  · intro n
    simp only [eq,← neg_div]
    apply div_le_div_of_nonneg_right _ (by positivity)
    have hn : (bank n : ℝ) ≤ B := by exact_mod_cast bounded n
    linarith [Nat.cast_nonneg (α := ℝ) (bank 0)]
  · intro n
    simp only [eq]
    apply div_le_div_of_nonneg_right _ (by positivity)
    have hz : (bank 0 : ℝ) ≤ B := by exact_mod_cast bounded 0
    linarith [Nat.cast_nonneg (α := ℝ) (bank n)]
#print axioms long188

theorem balanced188 (cap rate : ℕ → ℕ) (initial : ℕ)
    (supplyBound : ∀ t, rate t ≤ min (cap t) (need t).card) :
    ∃ alloc : ℕ → Finset (Fin k),
      (∀ t, alloc t ⊆ need t ∧ (alloc t).card ≤ cap t) ∧
      Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, ((alloc t).card : ℝ)) -
        ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  obtain ⟨alloc,bank,ok,flow⟩ := capacity188 k need cap rate initial
  have zero : bank 0 = initial := by simpa using flow 0
  have bound (n) : bank n ≤ initial := by
    induction n with
    | zero => exact zero.le
    | succ n ih =>
      have a := flow n
      have b := flow (n+1)
      rw [Finset.sum_range_succ,Finset.sum_range_succ] at b
      have m := (ok n).2.2
      have t := supplyBound n
      omega
  refine ⟨alloc,fun t => ⟨(ok t).1,(ok t).2.1⟩,?_⟩
  exact long188 bank rate (fun t => (alloc t).card) initial bound (by rw [zero]; exact flow)
#print axioms balanced188

end Budget
end
end KUOS.Architecture.DependentOriginationEtaV188
