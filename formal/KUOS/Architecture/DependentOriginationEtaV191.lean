import KUOS.Architecture.DependentOriginationEtaV190

/-! Conjugacy of the pentagon discrepancy, represented cones and allocation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV191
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
open KUOS.Architecture.DependentOriginationEtaV189

open KUOS.Architecture.DependentOriginationEtaV190
section Bridge
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E F G H I J K M N : D}
  {x : A ⟶ B} {y : C ⟶ E} {z : F ⟶ G} {p : H ⟶ I} {q : J ⟶ K}
  {d₀ d₁ d₂ d₃ d₄ : M ⟶ N}


theorem conjugate191 (u : Link x d₀) (a : Link x y) (b : Link y z) (c : Link z p)
    (d : Link x q) (e : Link q p)
    (a' : d₁ ≅ d₀) (b' : d₂ ≅ d₁) (c' : d₃ ≅ d₂) (d' : d₄ ≅ d₀) (e' : d₃ ≅ d₄)
    (pent : c'.hom ≫ b'.hom ≫ a'.hom = e'.hom ≫ d'.hom) :
    let w := next189 (next189 u a a') b b'
    let s := next189 (next189 u d d') e e'
    let r := a'.symm ≪≫ b'.symm
    frame183 u s (linkChain a (linkChain b c)) ≪≫ (frame183 u s (linkChain d e)).symm =
      r ≪≫ (frame183 w s c ≪≫ c') ≪≫ r.symm := by
  let v := next189 u a a'
  let w := next189 v b b'
  let t := next189 u d d'
  let s := next189 t e e'
  have eq : d'.symm ≪≫ e'.symm = a'.symm ≪≫ b'.symm ≪≫ c'.symm := by
    have h : c' ≪≫ b' ≪≫ a' = e' ≪≫ d' := Iso.ext pent
    apply Iso.ext
    exact (congrArg Iso.inv h).symm.trans (Category.assoc _ _ _)
  dsimp only
  rw [← chain183 u t s,← chain183 u v s,← chain183 v w s]
  have h₁ : frame183 u t d = d'.symm := align189 u d d'
  have h₂ : frame183 t s e = e'.symm := align189 t e e'
  have h₃ : frame183 u v a = a'.symm := align189 u a a'
  have h₄ : frame183 v w b = b'.symm := align189 v b b'
  rw [h₁,h₂,h₃,h₄,eq]
  apply Iso.ext
  simp
  rfl
#print axioms conjugate191

variable {S : D}
theorem lift191 (k : S ⟶ M) (hk : invertible180 k) {g h : M ⟶ N}
    (m : k ≫ g ≅ k ≫ h) (n : h ≅ g) :
    Bicategory.whiskerLeftIso k (pull190 k hk m ≪≫ n) =
      m ≪≫ Bicategory.whiskerLeftIso k n := by
  have e := (reflect190 k hk m (pull190 k hk m)).mpr rfl
  conv => rhs; lhs; rw [e]
  apply Iso.ext
  exact Bicategory.whiskerLeft_comp _ _ _
#print axioms lift191
theorem loop191 (k : S ⟶ M) (hk : invertible180 k) (u : Link x (k ≫ d₀))
    (a : Link x y) (b : Link y z) (c : Link z p) (d : Link x q) (e : Link q p)
    (a' : d₁ ≅ d₀) (b' : d₂ ≅ d₁) (c' : d₃ ≅ d₂) (d' : d₄ ≅ d₀) (e' : d₃ ≅ d₄)
    (pent : c'.hom ≫ b'.hom ≫ a'.hom = e'.hom ≫ d'.hom) :
    let A := Bicategory.whiskerLeftIso k a'
    let B := Bicategory.whiskerLeftIso k b'
    let D := Bicategory.whiskerLeftIso k d'
    let E := Bicategory.whiskerLeftIso k e'
    let s := next189 (next189 u d D) e E
    let r := A.symm ≪≫ B.symm
    frame183 u s (linkChain a (linkChain b c)) ≪≫ (frame183 u s (linkChain d e)).symm =
      r ≪≫ Bicategory.whiskerLeftIso k
        (edge190 k hk u a b c d e a' b' d' e' ≪≫ c') ≪≫ r.symm := by
  have eq : k ◁ c'.hom ≫ k ◁ b'.hom ≫ k ◁ a'.hom = k ◁ e'.hom ≫ k ◁ d'.hom := by
    simp only [← Bicategory.whiskerLeft_comp,pent]
  dsimp only
  unfold edge190
  rw [lift191]
  exact conjugate191 u a b c d e (Bicategory.whiskerLeftIso k a')
    (Bicategory.whiskerLeftIso k b') (Bicategory.whiskerLeftIso k c')
    (Bicategory.whiskerLeftIso k d') (Bicategory.whiskerLeftIso k e') eq
#print axioms loop191

end Bridge

theorem powers191 {H : Type*} [Group H] (g : H) (n : ℕ)
    (s : g ^ n = 1) (t : g ^ (n+1) = 1) : g = 1 := by
  rwa [pow_succ,s,one_mul] at t
#print axioms powers191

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

variable {m : ℕ} (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
local notation "G" => gather159 hc f

set_option maxHeartbeats 380000

theorem real191 :
    let k₀ := prefix190 hc (G a) (G b) (G c) (G d)
    let u := seed190 hc (G a) (G b) (G c) (G d)
    let A := Bicategory.whiskerLeftIso k₀ (transported10 hc (G a).change (G b).change (G c).change (G d).change)
    let B := Bicategory.whiskerLeftIso k₀ (transported21 hc (G a).change (G b).change (G c).change (G d).change)
    let D := Bicategory.whiskerLeftIso k₀ (transported40 hc (G a).change (G b).change (G c).change (G d).change)
    let E₀ := Bicategory.whiskerLeftIso k₀ (transported34 hc (G a).change (G b).change (G c).change (G d).change)
    let s := next189 (next189 u (L (.top (.fork a b) c d)) D) (L (.top a b (.fork c d))) E₀
    let r := A.symm ≪≫ B.symm
    frame183 u s (linkChain (L (.left (.top a b c) d))
      (linkChain (L (.top a (.fork b c) d)) (L (.right a (.top b c d))))) ≪≫
      (frame183 u s (linkChain (L (.top (.fork a b) c d)) (L (.top a b (.fork c d))))).symm =
      r ≪≫ Bicategory.whiskerLeftIso k₀ (defect190 hc f a b c d) ≪≫ r.symm := by
  exact loop191 (prefix190 hc (G a) (G b) (G c) (G d)) (invert190 hc f a b c d)
    (seed190 hc (G a) (G b) (G c) (G d))
    (L (.left (.top a b c) d)) (L (.top a (.fork b c) d))
    (L (.right a (.top b c d))) (L (.top (.fork a b) c d)) (L (.top a b (.fork c d)))
    (transported10 hc (G a).change (G b).change (G c).change (G d).change) (transported21 hc (G a).change (G b).change (G c).change (G d).change)
    (transported32 hc (G a).change (G b).change (G c).change (G d).change) (transported40 hc (G a).change (G b).change (G c).change (G d).change)
    (transported34 hc (G a).change (G b).change (G c).change (G d).change) (actualPentagon hc (G a).change (G b).change (G c).change (G d).change)
#print axioms real191

theorem compare191 (le : i ≤ m)
    (test : ∀ q ∈ holonomy186 hc f le (.fork (.fork (.fork a b) c) d),
      ∀ (A : Extensions (J m) E) (u : Index (K i)),
        u ∈ core176 (((observe (path159 hc f (.fork (.fork (.fork a b) c) d) le)).app A).hom) →
        ∃ n : ℕ, let g := observeGroup186 hc f le A u (.fork (.fork (.fork a b) c) d) q; g ^ n = 1 ∧ g ^ (n+1) = 1) :
    actual190 hc f a b c d = (transported32 hc (G a).change (G b).change (G c).change (G d).change).symm := by
  apply (identity190 hc f a b c d).mp
  by_contra bad
  obtain ⟨q,hq,A,u,hu,ne⟩ := witness190 hc f a b c d le bad
  obtain ⟨n,s,t⟩ := test q hq A u hu
  exact ne (powers191 _ n s t)
#print axioms compare191

def coreFree191 (i j : ℕ) :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (le : s ≤ t) (x : Br s t)
    (A : Extensions (J t) E) (u : Index (K s)),
    u ∉ core176 (((observe (path159 hc f x le)).app A).hom)
#print axioms coreFree191

theorem flat191 (h₀ : coreFree191 hc f i j) : flat190 hc f i j := by
  intro s t u v w lo hi p q r z
  by_contra bad
  let x : Br s w := .fork (.fork (.fork p q) r) z
  obtain ⟨_,_,A,b,hb,_⟩ := witness190 hc f p q r z (span158 x).le bad
  exact h₀ lo hi (span158 x).le x A b hb
#print axioms flat191

theorem global191 (h₀ : coreFree191 hc f i j) :
    pent188 hc f i j ∧ (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (le : s ≤ t) (x : Br s t),
      holonomy186 hc f le x = ⊥) :=
  ⟨(pent190 hc f).mpr (flat191 hc f h₀),(group190 hc f).mp (flat191 hc f h₀)⟩
#print axioms global191

include r in
theorem universal191 (ok : coreFree191 hc f i j)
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
  exact universal190 hc f h r (flat191 hc f ok) F
#print axioms universal191
end Compare
set_option maxHeartbeats 900000
section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (X : I → B) (r : I) (d : ∀ {i j : I}, (i ⟶ j) → (X i ⟶ X j))
  (p : ∀ i, X r ⟶ X i) (c : ∀ {i j : I} (a : i ⟶ j), p i ≫ d a ≅ p j)
  {T : B}




structure Cone191 (T : B) where
  leg : ∀ i, T ⟶ X i
  cell : ∀ {i j} (a : i ⟶ j), leg i ≫ d a ≅ leg j
  rep : ∃ (x : T ⟶ X r) (u : ∀ i, x ≫ p i ≅ leg i), ∀ {i j} (a : i ⟶ j),
      (u i).hom ▷ d a ≫ (cell a).hom = (cone187 X r d p c a x).hom ≫ (u j).hom
#print axioms Cone191

local notation "CC" => Cone191 X r d p c T

instance cat191 : Category (CC) where
  Hom Y Z := maps190 X d Y.leg Z.leg Y.cell Z.cell
  id Y := ⟨fun i => 𝟙 (Y.leg i),by intros; simp⟩
  comp f g := ⟨fun i => f.val i ≫ g.val i,by
    intro i j a
    rw [Bicategory.comp_whiskerRight,Category.assoc,g.property,← Category.assoc,f.property,Category.assoc]⟩
  id_comp f := by apply Subtype.ext; funext i; exact Category.id_comp _
  comp_id f := by apply Subtype.ext; funext i; exact Category.comp_id _
  assoc f g h := by apply Subtype.ext; funext i; exact Category.assoc _ _ _
#print axioms cat191

def model191 (x : T ⟶ X r) : CC :=
  ⟨fun i => x ≫ p i,fun a => cone187 X r d p c a x,
    ⟨x,fun _ => Iso.refl _,by intros; simp⟩⟩
#print axioms model191

def fun191 (T : B) : (T ⟶ X r) ⥤ Cone191 X r d p c T where
  obj := model191 X r d p c
  map m := ⟨fun i => m ▷ p i,fun a => lift187 X r d p c m a⟩
  map_id x := by
    apply Subtype.ext
    funext i
    exact Bicategory.id_whiskerRight x (p i)
  map_comp f g := by
    apply Subtype.ext
    funext i
    exact Bicategory.comp_whiskerRight f g (p i)
#print axioms fun191

theorem ess191 (Y : CC) : ∃ x, Nonempty ((fun191 X r d p c T).obj x ≅ Y) := by
  obtain ⟨x,u,h⟩ := Y.rep
  let f : model191 X r d p c x ⟶ Y := ⟨fun i => (u i).hom,h⟩
  let g : Y ⟶ model191 X r d p c x := ⟨fun i => (u i).inv,by
    intro i j a
    change (u i).inv ▷ d a ≫ (cone187 X r d p c a x).hom = (Y.cell a).hom ≫ (u j).inv
    apply (cancel_epi ((u i).hom ▷ d a)).mp
    rw [← Category.assoc,← Bicategory.comp_whiskerRight,Iso.hom_inv_id,
      ← Category.assoc ((u i).hom ▷ d a),h]
    simp⟩
  refine ⟨x,⟨⟨f,g,?_,?_⟩⟩⟩
  · apply Subtype.ext
    funext i
    exact (u i).hom_inv_id
  · apply Subtype.ext
    funext i
    exact (u i).inv_hom_id
#print axioms ess191

def equivalence191 (T : B) (reach : ∀ i, Nonempty (r ⟶ i)) (unit : p r ≅ 𝟙 (X r)) :
    (T ⟶ X r) ≌ Cone191 X r d p c T := by
  let F := fun191 X r d p c T
  letI : F.Full := ⟨fun {x y} => (represent188 X r d p c reach unit x y).surjective⟩
  letI : F.Faithful := ⟨fun {x y} => (represent188 X r d p c reach unit x y).injective⟩
  letI : F.EssSurj := ⟨ess191 X r d p c⟩
  letI : F.IsEquivalence := ⟨inferInstance,inferInstance,inferInstance⟩
  exact F.asEquivalence
#print axioms equivalence191

def actualCone191 (F : Pseudofunctor I B) (l : ∀ j, r ⟶ j)
    (m : ∀ {i j} (a : i ⟶ j), l i ≫ a ≅ l j)
    (Y : ∀ i, T ⟶ F.obj i) (e : ∀ {i j} (a : i ⟶ j), Y i ≫ F.map a ≅ Y j)
    (coh : ∀ {i j k} (a : i ⟶ j) (b : j ⟶ k),
      (e a).hom ▷ F.map b ≫ (e b).hom =
        (α_ (Y i) (F.map a) (F.map b)).hom ≫ Y i ◁ (F.mapComp a b).inv ≫ (e (a ≫ b)).hom)
    (nat : ∀ {i j} {a b : i ⟶ j} (η : a ⟶ b), Y i ◁ F.map₂ η ≫ (e b).hom = (e a).hom) :
    Cone191 F.obj r (fun a => F.map a) (fun i => F.map (l i)) (root189 r F l m) T :=
  ⟨Y,e,object189 r F l m Y e coh nat⟩
#print axioms actualCone191
def base191 {S : B} (u : S ⟶ T) (x : T ⟶ X r) : Cone191 X r d p c S :=
  ⟨fun i => u ≫ x ≫ p i,
   fun {i _} a => α_ u (x ≫ p i) (d a) ≪≫
     Bicategory.whiskerLeftIso u (cone187 X r d p c a x),
   ⟨u ≫ x,fun i => α_ u x (p i),fun a => base189 X r d p c u x a⟩⟩
#print axioms base191

def changeMap191 {S : B} (u : S ⟶ T) (x : T ⟶ X r) :
    model191 X r d p c (u ≫ x) ⟶ base191 X r d p c u x :=
  ⟨fun i => (α_ u x (p i)).hom,fun a => base189 X r d p c u x a⟩
#print axioms changeMap191

omit [Bicategory I] in
theorem natural191 {S : B} (u : S ⟶ T) {x y : T ⟶ X r} (η : x ⟶ y) (i : I) :
    (u ◁ η) ▷ p i ≫ (α_ u y (p i)).hom =
      (α_ u x (p i)).hom ≫ u ◁ (η ▷ p i) := by
  bicategory
#print axioms natural191

end Cones

section Policy
open Filter Topology
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
variable {L : Type}

def tight191 (tail : List L → Joint177 i → ℕ → ℝ) (p : Weights189 i L) :=
  ∀ h a n, (∑ j ∈ Finset.range n, (p h a j).val) ∈ Set.Icc (1 - tail h a n) 1
#print axioms tight191

theorem law191 (tail : List L → Joint177 i → ℕ → ℝ) (ht : ∀ h a, Tendsto (tail h a) atTop (𝓝 0))
    (p : Weights189 i L) (hp : tight191 i tail p) (h : List L) (a : Joint177 i) :
    HasSum (fun j => (p h a j).val) 1 := by
  have s := summable_of_sum_range_le (f := fun j => (p h a j).val)
    (fun n => (p h a n).property.1) (fun n => (hp h a n).2)
  have t : Tendsto (fun n => 1 - tail h a n) atTop (𝓝 1) := by
    simpa using (tendsto_const_nhds (x := (1:ℝ))).sub (ht h a)
  have e := tendsto_nhds_unique s.hasSum.tendsto_sum_nat
    (tendsto_of_tendsto_of_tendsto_of_le_of_le t tendsto_const_nhds
      (fun n => (hp h a n).1) (fun n => (hp h a n).2))
  have hs := s.hasSum
  rw [e] at hs
  exact hs
#print axioms law191

theorem optimal191 (tail : List L → Joint177 i → ℕ → ℝ) (ht : ∀ h a, Tendsto (tail h a) atTop (𝓝 0))
    (stage : Weights189 i L → ℕ → ℝ) (pos : ∀ p n, 0 ≤ stage p n)
    (cs : ∀ n, Continuous (fun p => stage p n))
    (A : Set (Weights189 i L)) (cl : IsClosed A)
    (z : Weights189 i L) (hz : z ∈ A) (tz : tight191 i tail z) (sz : Summable (stage z))
    (localize : ∀ q ∈ A, Summable (stage q) → (∑' n, stage q n) ≤ ∑' n, stage z n → tight191 i tail q) :
    ∃ p ∈ A, tight191 i tail p ∧ (∀ h a, HasSum (fun j => (p h a j).val) 1) ∧
      Summable (stage p) ∧ ∀ q ∈ A, Summable (stage q) →
        (∑' n, stage p n) ≤ ∑' n, stage q n := by
  let b := ∑' n, stage z n
  let D := Weights189 i L × Set.Icc (0:ℝ) b
  let P : Set D := {x | x.1 ∈ A}
  let Q : Set D := ⋂ h, ⋂ a, ⋂ n : ℕ, {x : D |
    (∑ j ∈ Finset.range n, (x.1 h a j).val) ∈ Set.Icc (1 - tail h a n) 1}
  let R : Set D := ⋂ n : ℕ, {x : D | (∑ j ∈ Finset.range n, stage x.1 j) ≤ x.2.val}
  have cq : IsClosed Q := by
    refine isClosed_iInter fun h => isClosed_iInter fun a => isClosed_iInter fun n => ?_
    exact isClosed_Icc.preimage (show Continuous (fun x : D =>
      ∑ j ∈ Finset.range n, (x.1 h a j).val) by unfold D; fun_prop)
  have cr : IsClosed R := by
    refine isClosed_iInter fun n => isClosed_le ?_ (continuous_subtype_val.comp continuous_snd)
    exact continuous_finset_sum _ fun j _ => (cs j).comp continuous_fst
  have cp : IsClosed P := cl.preimage continuous_fst
  have mem (x : D) : x ∈ P ∩ Q ∩ R ↔ (x.1 ∈ A ∧ tight191 i tail x.1) ∧
      ∀ n, (∑ j ∈ Finset.range n, stage x.1 j) ≤ x.2.val := by
    simp only [P,Q,R,Set.mem_inter_iff,Set.mem_iInter,Set.mem_setOf_eq,tight191]
  let w : D := (z,⟨b,tsum_nonneg (pos z),le_rfl⟩)
  have hw := (mem w).mpr ⟨⟨hz,tz⟩,fun n => sz.sum_le_tsum _ (fun j _ => pos z j)⟩
  obtain ⟨x,hx,minimal⟩ := ((cp.inter cq).inter cr).isCompact.exists_isMinOn ⟨w,hw⟩
    (show Continuous (fun y : D => y.2.val) from continuous_subtype_val.comp continuous_snd).continuousOn
  obtain ⟨⟨ax,tx⟩,bx⟩ := (mem x).mp hx
  have sx := summable_of_sum_range_le (pos x.1) bx
  refine ⟨x.1,ax,tx,law191 i tail ht x.1 tx,sx,?_⟩
  intro q aq sq
  refine le_trans (le_of_tendsto sx.hasSum.tendsto_sum_nat (Eventually.of_forall bx)) ?_
  by_cases h : (∑' n, stage q n) ≤ b
  · let y : D := (q,⟨_,tsum_nonneg (pos q),h⟩)
    exact minimal ((mem y).mpr ⟨⟨aq,localize q aq sq h⟩,fun n => sq.sum_le_tsum _ (fun j _ => pos q j)⟩)
  · exact x.2.property.2.trans (le_of_not_ge h)
#print axioms optimal191
theorem escape191 (weight : List L → Joint177 i → ℕ → ℝ)
    (positive : ∀ h a n, 0 < weight h a n)
    (grow : ∀ h a, Tendsto (weight h a) atTop atTop)
    (stage : Weights189 i L → ℕ → ℝ) (pos : ∀ p n, 0 ≤ stage p n)
    (cs : ∀ n, Continuous (fun p => stage p n))
    (A : Set (Weights189 i L)) (cl : IsClosed A)
    (z : Weights189 i L) (hz : z ∈ A) (sz : Summable (stage z))
    (bound : ∀ q ∈ A, Summable (stage q) → ∀ h a n,
      (∑ j ∈ Finset.range n, (q h a j).val) ≤ 1 ∧
      (1 - ∑ j ∈ Finset.range n, (q h a j).val) * weight h a n ≤ ∑' j, stage q j) :
    ∃ p ∈ A, (∀ h a, HasSum (fun j => (p h a j).val) 1) ∧
      Summable (stage p) ∧ ∀ q ∈ A, Summable (stage q) →
        (∑' n, stage p n) ≤ ∑' n, stage q n := by
  let b := ∑' n, stage z n
  let tail := fun h a n => b / weight h a n
  have ht (h) (a) : Tendsto (tail h a) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (grow h a)
  have loc (q) (hq : q ∈ A) (sq : Summable (stage q)) (le : (∑' j, stage q j) ≤ b) :
      tight191 i tail q := by
    intro h a n
    obtain ⟨u,v⟩ := bound q hq sq h a n
    exact ⟨sub_le_comm.mp ((le_div_iff₀ (positive h a n)).mpr (v.trans le)),u⟩
  obtain ⟨q,hq,_,law,sq,mn⟩ := optimal191 i tail ht stage pos cs A cl z hz (loc z hz sz le_rfl) sz loc
  exact ⟨q,hq,law,sq,mn⟩
#print axioms escape191
end Policy

section Resources
open Filter Topology
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))

omit [NeZero k] in
theorem hall191 {R : Type} (cap : R → ℕ) (allow : Fin k → Finset (Σ r, Fin (cap r)))
    (s : Finset (Fin k))
    (hs : ∀ u : Finset ↥s, u.card ≤ (u.biUnion (fun i => allow i.val)).card) :
    ∃ f : ↥s → (Σ r, Fin (cap r)), (∀ i, f i ∈ allow i.val) ∧
      ∀ r, (Finset.univ.filter (fun i => (f i).1 = r)).card ≤ cap r := by
  obtain ⟨b,injb,ok⟩ :=
    (Finset.all_card_le_biUnion_card_iff_exists_injective (fun i : ↥s => allow i.val)).mp hs
  refine ⟨b,ok,?_⟩
  intro r
  let a := Finset.univ.filter (fun i => (b i).1 = r)
  have m (i : ↥a) : (b i.val).1 = r := (Finset.mem_filter.mp i.property).2
  let g : ↥a → Fin (cap r) := fun i => Fin.cast (congrArg cap (m i)) (b i.val).2
  have inj : Function.Injective g := by
    intro i j eq
    have lift (i : ↥a) : b i.val = Sigma.mk r (g i) := by
      apply Sigma.ext (m i)
      dsimp [g]
      generalize congrArg cap (m i) = h
      exact (show ∀ {n m : ℕ} (x : Fin n) (e : n = m), HEq x (Fin.cast e x) from
        fun x e => by cases e; rfl) _ h
    apply Subtype.ext
    apply injb
    rw [lift i,lift j,eq]
  have h := Fintype.card_le_of_injective g inj
  rw [Fintype.card_coe,Fintype.card_fin] at h
  exact h
#print axioms hall191

theorem fair191 {R : Type} (cap : ℕ → R → ℕ)
    (allow : ∀ t, Fin k → Finset (Σ r, Fin (cap t r)))
    (budget rate : ℕ → ℕ)
    (hall : ∀ t (s : Finset (Fin k)), s ⊆ need t → s.card ≤ budget t →
      ∀ u : Finset ↥s, u.card ≤ (u.biUnion (fun i => allow t i.val)).card)
    (initial B : ℕ)
    (burst : ∀ s n : ℕ, s ≤ n →
      (∑ t ∈ Finset.range n, rate t) + (∑ t ∈ Finset.range s, min (budget t) (need t).card) ≤
      B + (∑ t ∈ Finset.range s, rate t) + (∑ t ∈ Finset.range n, min (budget t) (need t).card))
    (again : ∀ N, ∃ t > N, 0 < min (budget t) (rate t)) :
    ∃ (alloc : ℕ → Finset (Fin k)) (bank : ℕ → ℕ) (f : ∀ t, ↥(alloc t) → (Σ r, Fin (cap t r))),
      (∀ t, alloc t ⊆ need t ∧ bank t ≤ initial+B) ∧
      (∀ t i, f t i ∈ allow t i.val) ∧
      (∀ t r, (Finset.univ.filter (fun i => (f t i).1 = r)).card ≤ cap t r) ∧
      (∀ n, bank n + ∑ t ∈ Finset.range n, (alloc t).card =
        initial + ∑ t ∈ Finset.range n, rate t) ∧
      (∀ i N, (∀ t > N, i ∈ need t) → ∃ t > N, i ∈ alloc t) ∧
      Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, ((alloc t).card : ℝ)) -
        ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  obtain ⟨s,b,h,bal,fair,zero⟩ := burst189 k need budget rate initial B burst again
  choose f ok using fun t => hall191 k (cap t) (allow t) (s t) (hall t _ (h t).1 (h t).2.1)
  exact ⟨s,b,f,fun t => ⟨(h t).1,(h t).2.2⟩,fun t => (ok t).1,fun t => (ok t).2,bal,fair,zero⟩
#print axioms fair191
end Resources
end
end KUOS.Architecture.DependentOriginationEtaV191
