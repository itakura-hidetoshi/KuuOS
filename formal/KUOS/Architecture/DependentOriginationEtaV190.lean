import KUOS.Architecture.DependentOriginationEtaV189

/-! Intrinsic source comparison and residual pentagon tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV190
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
section Products
universe b₀ b₁ b₂ c₀ c₁ c₂ d₀ d₁ d₂
variable {X : Type b₀} [Bicategory.{b₂,b₁} X]
  {Y : Type c₀} [Bicategory.{c₂,c₁} Y]
  {Z : Type d₀} [Bicategory.{d₂,d₁} Z]
  {P F : Pseudofunctor Y Z} {Q G : Pseudofunctor X Y} {U : Pseudofunctor X Z}


def front190 (a : P ⟶ F) (b : Q ⟶ G) : Q.comp P ⟶ G.comp F :=
  preLeg Q a ≫ postLeg b F
#print axioms front190

theorem equiv190 {a : P ⟶ F} {b : Q ⟶ G} (ha : invertible180 a) (hb : invertible180 b) :
    invertible180 (front190 a b) := by
  obtain ⟨p,rfl⟩ := ha
  obtain ⟨q,rfl⟩ := hb
  exact ⟨chain (precomposeEquivalence Q p) (postEquiv q F),rfl⟩
#print axioms equiv190

def factor190 {M : Pseudofunctor Y Z} {a : P ⟶ F}
    (x : P ⟶ M) (d : M ⟶ F) (w : a ≅ x ≫ d) (b : Q ⟶ G) (t : G.comp F ⟶ U) :
    combine159 a b t ≅ front190 x b ≫ (preLeg G d ≫ t) :=
  Bicategory.whiskerRightIso (preIso Q w) (postLeg b F ≫ t) ≪≫
    (α_ (preLeg Q x) (preLeg Q d) (postLeg b F ≫ t)) ≪≫
    Bicategory.whiskerLeftIso (preLeg Q x)
      ((α_ (preLeg Q d) (postLeg b F) t).symm ≪≫
        Bicategory.whiskerRightIso (swapCell b d).symm t ≪≫
          (α_ (postLeg b M) (preLeg G d) t)) ≪≫
    (α_ (preLeg Q x) (postLeg b M) (preLeg G d ≫ t)).symm
#print axioms factor190
end Products

section Cancel
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C : D}

def undo190 (p : A ⟶ B) (q : B ⟶ A) (t : q ≫ p ≅ 𝟙 B) (x : B ⟶ C) :
    q ≫ (p ≫ x) ≅ x :=
  (α_ q p x).symm ≪≫ Bicategory.whiskerRightIso t x ≪≫ λ_ x
#print axioms undo190

def read190 (p : A ⟶ B) (q : B ⟶ A) (t : q ≫ p ≅ 𝟙 B) {x y : B ⟶ C}
    (m : p ≫ x ≅ p ≫ y) : x ≅ y :=
  (undo190 p q t x).symm ≪≫ Bicategory.whiskerLeftIso q m ≪≫ undo190 p q t y
#print axioms read190

theorem left190 (p : A ⟶ B) (q : B ⟶ A) (t : q ≫ p ≅ 𝟙 B) {x y : B ⟶ C} (m : x ≅ y) :
    read190 p q t (Bicategory.whiskerLeftIso p m) = m := by
  apply Iso.ext
  apply (cancel_epi (undo190 p q t x).hom).mp
  change (undo190 p q t x).hom ≫ (undo190 p q t x).inv ≫ q ◁ (p ◁ m.hom) ≫
    (undo190 p q t y).hom = _
  rw [Iso.hom_inv_id_assoc]
  change q ◁ p ◁ m.hom ≫ (α_ q p y).inv ≫ t.hom ▷ y ≫ (λ_ y).hom =
    ((α_ q p x).inv ≫ t.hom ▷ x ≫ (λ_ x).hom) ≫ m.hom
  apply (cancel_epi (α_ q p x).hom).mp
  rw [← Category.assoc,← Bicategory.associator_naturality_right,Category.assoc,
    Iso.hom_inv_id_assoc,← Category.assoc (α_ q p x).hom,Iso.hom_inv_id_assoc,
    ← Category.assoc,Bicategory.whisker_exchange,Category.assoc,
    Bicategory.leftUnitor_naturality,Category.assoc]
#print axioms left190

theorem faithful190 (p : A ⟶ B) (q : B ⟶ A) (t : q ≫ p ≅ 𝟙 B) (s : p ≫ q ≅ 𝟙 A)
    {x y : B ⟶ C} (m n : p ≫ x ≅ p ≫ y) :
    read190 p q t m = read190 p q t n ↔ m = n := by
  refine ⟨fun h => ?_,fun h => congrArg _ h⟩
  have e : Bicategory.whiskerLeftIso q m = Bicategory.whiskerLeftIso q n := by
    apply Iso.ext
    have u := congrArg Iso.hom h
    simp only [read190,Iso.trans_hom] at u
    exact (cancel_mono (undo190 p q t y).hom).mp ((cancel_epi (undo190 p q t x).inv).mp u)
  rw [← left190 q p s m,← left190 q p s n,e]
#print axioms faithful190

theorem compare190 (p : A ⟶ B) (q : B ⟶ A) (t : q ≫ p ≅ 𝟙 B) (s : p ≫ q ≅ 𝟙 A)
    {x y : B ⟶ C} (m : p ≫ x ≅ p ≫ y) (n : x ≅ y) :
    m = Bicategory.whiskerLeftIso p n ↔ read190 p q t m = n := by
  rw [← faithful190 p q t s m (Bicategory.whiskerLeftIso p n),left190]
#print axioms compare190
end Cancel

section Edges
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E F G H I J K M N : D}
  {x : A ⟶ B} {y : C ⟶ E} {z : F ⟶ G} {p : H ⟶ I} {q : J ⟶ K}
  {d₀ d₁ d₂ d₃ d₄ : M ⟶ N}


variable {S : D}

theorem inverse190 (k : S ⟶ M) (hk : invertible180 k) :
    ∃ v : M ⟶ S, Nonempty (v ≫ k ≅ 𝟙 M) ∧ Nonempty (k ≫ v ≅ 𝟙 S) := by
  obtain ⟨e,rfl⟩ := hk
  exact ⟨e.inv,⟨e.counit⟩,⟨e.unit.symm⟩⟩
#print axioms inverse190

def pull190 (k : S ⟶ M) (hk : invertible180 k) {g h : M ⟶ N} (m : k ≫ g ≅ k ≫ h) : g ≅ h :=
  read190 k (inverse190 k hk).choose (Classical.choice (inverse190 k hk).choose_spec.1) m
#print axioms pull190

theorem reflect190 (k : S ⟶ M) (hk : invertible180 k) {g h : M ⟶ N} (m : k ≫ g ≅ k ≫ h)
    (n : g ≅ h) : m = Bicategory.whiskerLeftIso k n ↔ pull190 k hk m = n :=
  compare190 k (inverse190 k hk).choose (Classical.choice (inverse190 k hk).choose_spec.1)
    (Classical.choice (inverse190 k hk).choose_spec.2) m n
#print axioms reflect190

def edge190 (k : S ⟶ M) (hk : invertible180 k) (u : Link x (k ≫ d₀))
    (a : Link x y) (b : Link y z) (c : Link z p) (d : Link x q) (e : Link q p)
    (a' : d₁ ≅ d₀) (b' : d₂ ≅ d₁) (d' : d₄ ≅ d₀) (e' : d₃ ≅ d₄) : d₂ ≅ d₃ :=
  pull190 k hk (frame183
    (next189 (next189 u a (Bicategory.whiskerLeftIso k a')) b (Bicategory.whiskerLeftIso k b'))
    (next189 (next189 u d (Bicategory.whiskerLeftIso k d')) e (Bicategory.whiskerLeftIso k e')) c)
#print axioms edge190

theorem fifth190 (k : S ⟶ M) (hk : invertible180 k) (u : Link x (k ≫ d₀))
    (a : Link x y) (b : Link y z) (c : Link z p) (d : Link x q) (e : Link q p)
    (a' : d₁ ≅ d₀) (b' : d₂ ≅ d₁) (c' : d₃ ≅ d₂) (d' : d₄ ≅ d₀) (e' : d₃ ≅ d₄)
    (pent : c'.hom ≫ b'.hom ≫ a'.hom = e'.hom ≫ d'.hom) :
    linkChain d e = linkChain a (linkChain b c) ↔
    edge190 k hk u a b c d e a' b' d' e' = c'.symm := by
  have eq : k ◁ c'.hom ≫ k ◁ b'.hom ≫ k ◁ a'.hom = k ◁ e'.hom ≫ k ◁ d'.hom := by
    simp only [← Bicategory.whiskerLeft_comp,pent]
  rw [fifth189 u a b c d e (Bicategory.whiskerLeftIso k a') (Bicategory.whiskerLeftIso k b')
    (Bicategory.whiskerLeftIso k c') (Bicategory.whiskerLeftIso k d') (Bicategory.whiskerLeftIso k e') eq]
  exact reflect190 k hk _ c'.symm
#print axioms fifth190
end Edges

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

local notation "L" => spinLink161 hc f

variable {m : ℕ} (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k))
  (z : Bundle159 hc (J k) (J l)) (t : Bundle159 hc (J l) (J m))

def prefix190 :=
  front190 (front190 (front190 x.leg y.leg) z.leg) t.leg
#print axioms prefix190

theorem invert190 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m) :
    invertible180 (prefix190 hc (gather159 hc f a) (gather159 hc f b)
      (gather159 hc f c) (gather159 hc f d)) :=
  equiv190 (equiv190 (equiv190 (gather180 hc f a) (gather180 hc f b)) (gather180 hc f c))
    (gather180 hc f d)
#print axioms invert190

set_option maxHeartbeats 270000

def first190 : combine159 x.leg y.leg (δ₁ hc x.change y.change) ≅
    front190 x.leg y.leg ≫ δ₁ hc x.change y.change :=
  (α_ (preLeg y.src x.leg) (postLeg y.leg (trSite hc x.change)) (δ₁ hc x.change y.change)).symm
#print axioms first190

def second190 :
    combine159 (combine159 x.leg y.leg (δ₁ hc x.change y.change)) z.leg
      (δ₁ hc (joinSites x.change y.change) z.change) ≅
    front190 (front190 x.leg y.leg) z.leg ≫
      (preLeg (trSite hc z.change) (δ₁ hc x.change y.change) ≫
        δ₁ hc (joinSites x.change y.change) z.change) :=
  factor190 (a := combine159 x.leg y.leg (δ₁ hc x.change y.change))
    (front190 x.leg y.leg) (δ₁ hc x.change y.change) (first190 hc x y) z.leg
      (δ₁ hc (joinSites x.change y.change) z.change)
#print axioms second190

def third190 :
    combine159 (combine159 (combine159 x.leg y.leg (δ₁ hc x.change y.change)) z.leg
      (δ₁ hc (joinSites x.change y.change) z.change)) t.leg
        (δ₁ hc (joinSites (joinSites x.change y.change) z.change) t.change) ≅
    front190 (front190 (front190 x.leg y.leg) z.leg) t.leg ≫
      (preLeg (trSite hc t.change) (preLeg (trSite hc z.change) (δ₁ hc x.change y.change) ≫
          δ₁ hc (joinSites x.change y.change) z.change) ≫
        δ₁ hc (joinSites (joinSites x.change y.change) z.change) t.change) :=
  factor190 (a := combine159 (combine159 x.leg y.leg (δ₁ hc x.change y.change))
      z.leg (δ₁ hc (joinSites x.change y.change) z.change))
    (front190 (front190 x.leg y.leg) z.leg)
    (preLeg (trSite hc z.change) (δ₁ hc x.change y.change) ≫ δ₁ hc (joinSites x.change y.change) z.change)
    (second190 hc x y z) t.leg (δ₁ hc (joinSites (joinSites x.change y.change) z.change) t.change)
#print axioms third190

set_option maxHeartbeats 800000
theorem back190 {P : Pseudofunctor (Extensions (J j) E) (Extensions (J i) E)}
    (u : Change (J i) (J j) E) (v : Change (J j) (J k) E) (a : P ⟶ trSite hc u) :
    DependentOriginationEtaV148.back hc u v a =
      preLeg (trSite hc v) a ≫ δ₁ hc u v := by
  rw [DependentOriginationEtaV148.back, KUOS.Architecture.DependentOriginationEtaV145.direct]
#print axioms back190

def start190 :
    (fuse159 hc (fuse159 hc (fuse159 hc x y) z) t).leg ≅
      prefix190 hc x y z t ≫ shortZero hc x.change y.change z.change t.change := by
  unfold shortZero
  rw [back190 hc,back190 hc]
  exact third190 hc x y z t
#print axioms start190

def shifted190 {U : Type*} [Bicategory U] {A B C : U} (e : B = C) (p : A ⟶ B) :
    Link p (DependentOriginationEtaV148.move rfl e p) := by
  cases e
  exact keep p
#print axioms shifted190

def zero190 :
    Link (shortZero hc x.change y.change z.change t.change)
      (path0 hc x.change y.change z.change t.change) := by
  let e : trSite hc (joinSites (joinSites (joinSites x.change y.change) z.change) t.change) =
      trSite hc (joinSites x.change (joinSites y.change (joinSites z.change t.change))) := by
    simp only [joinAssoc]
  exact linkChain (shifted190 e (shortZero hc x.change y.change z.change t.change))
    (fixed (bridgeZero hc x.change y.change z.change t.change).symm)
#print axioms zero190

def seed190 :
    Link (fuse159 hc (fuse159 hc (fuse159 hc x y) z) t).leg
      (prefix190 hc x y z t ≫ path0 hc x.change y.change z.change t.change) :=
  linkChain (fixed (start190 hc x y z t))
    (linkPair (keep (prefix190 hc x y z t)) (zero190 hc x y z t))
#print axioms seed190
end Sites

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
def actual190 : path2 hc (G a).change (G b).change (G c).change (G d).change ≅ path3 hc (G a).change (G b).change (G c).change (G d).change :=
  edge190 (prefix190 hc (G a) (G b) (G c) (G d)) (invert190 hc f a b c d)
    (seed190 hc (G a) (G b) (G c) (G d))
    (L (.left (.top a b c) d)) (L (.top a (.fork b c) d))
    (L (.right a (.top b c d))) (L (.top (.fork a b) c d)) (L (.top a b (.fork c d)))
    (transported10 hc (G a).change (G b).change (G c).change (G d).change) (transported21 hc (G a).change (G b).change (G c).change (G d).change)
    (transported40 hc (G a).change (G b).change (G c).change (G d).change) (transported34 hc (G a).change (G b).change (G c).change (G d).change)
#print axioms actual190

def defect190 : CategoryTheory.Aut (path2 hc (G a).change (G b).change (G c).change (G d).change) :=
  actual190 hc f a b c d ≪≫ transported32 hc (G a).change (G b).change (G c).change (G d).change
#print axioms defect190

theorem aut190 {D : Type*} [Category D] {x y : D} (p : x ≅ y) (t : y ≅ x) :
    p ≪≫ t = Iso.refl _ ↔ p = t.symm := by
  constructor
  · intro eq
    apply Iso.ext
    have h := congrArg Iso.hom eq
    change p.hom ≫ t.hom = 𝟙 _ at h
    apply (cancel_mono t.hom).mp
    exact h.trans t.inv_hom_id.symm
  · intro eq
    rw [eq]
    apply Iso.ext
    exact t.inv_hom_id
#print axioms aut190

theorem identity190 : defect190 hc f a b c d = 1 ↔
    actual190 hc f a b c d = (transported32 hc (G a).change (G b).change (G c).change (G d).change).symm := by
  let t := transported32 hc (G a).change (G b).change (G c).change (G d).change
  exact aut190 (actual190 hc f a b c d) t
#print axioms identity190

theorem exact190 :
    linkChain (L (.top (.fork a b) c d)) (L (.top a b (.fork c d))) =
    linkChain (L (.left (.top a b c) d))
      (linkChain (L (.top a (.fork b c) d)) (L (.right a (.top b c d)))) ↔
    defect190 hc f a b c d = 1 := by
  rw [identity190]
  exact fifth190 (prefix190 hc (G a) (G b) (G c) (G d)) (invert190 hc f a b c d)
    (seed190 hc (G a) (G b) (G c) (G d))
    (L (.left (.top a b c) d)) (L (.top a (.fork b c) d))
    (L (.right a (.top b c d))) (L (.top (.fork a b) c d)) (L (.top a b (.fork c d)))
    (transported10 hc (G a).change (G b).change (G c).change (G d).change) (transported21 hc (G a).change (G b).change (G c).change (G d).change)
    (transported32 hc (G a).change (G b).change (G c).change (G d).change) (transported40 hc (G a).change (G b).change (G c).change (G d).change)
    (transported34 hc (G a).change (G b).change (G c).change (G d).change) (actualPentagon hc (G a).change (G b).change (G c).change (G d).change)
#print axioms exact190

theorem expanded190 :
    linkChain (apex188 hc f (.fork a b) c d) (apex188 hc f a b (.fork c d)) =
      linkChain (left188 hc f d (x := .fork (.fork a b) c) (y := .fork a (.fork b c)) (apex188 hc f a b c))
        (linkChain (apex188 hc f a (.fork b c) d)
          (right188 hc f a (x := .fork (.fork b c) d) (y := .fork b (.fork c d)) (apex188 hc f b c d))) ↔
    actual190 hc f a b c d = (transported32 hc (G a).change (G b).change (G c).change (G d).change).symm :=
  (expanded188 hc f a b c d).symm.trans
    ((exact190 hc f a b c d).trans (identity190 hc f a b c d))
#print axioms expanded190

theorem witness190 (le : i ≤ m) (bad : defect190 hc f a b c d ≠ 1) :
    ∃ q ∈ holonomy186 hc f le (.fork (.fork (.fork a b) c) d),
      ∃ (A : Extensions (J m) E) (u : Index (K i)),
        u ∈ core176 (((observe (path159 hc f (.fork (.fork (.fork a b) c) d) le)).app A).hom) ∧
        observeGroup186 hc f le A u (.fork (.fork (.fork a b) c) d) q ≠ 1 := by
  let x : Br i m := .fork (.fork (.fork a b) c) d
  let y : Br i m := .fork a (.fork b (.fork c d))
  let s := spin161 hc f le (.top (.fork a b) c d) ≪≫ spin161 hc f le (.top a b (.fork c d))
  let t := spin161 hc f le (.left (.top a b c) d) ≪≫ spin161 hc f le (.top a (.fork b c) d) ≪≫
    spin161 hc f le (.right a (.top b c d))
  have hs : Route160 (move161 hc f le) x y s :=
    .cat (.atom ⟨.top (.fork a b) c d,rfl⟩) (.atom ⟨.top a b (.fork c d),rfl⟩)
  have ht : Route160 (move161 hc f le) x y t :=
    .cat (.atom ⟨.left (.top a b c) d,rfl⟩)
      (.cat (.atom ⟨.top a (.fork b c) d,rfl⟩) (.atom ⟨.right a (.top b c d),rfl⟩))
  refine ⟨s ≪≫ t.symm,Route160.cat hs (.back ht),?_⟩
  by_contra! no
  have one : s ≪≫ t.symm = Iso.refl _ := by
    apply joint187 hc f le x
    intro A u hu
    exact (no A u hu).trans (map_one _).symm
  have eq : s = t := by
    have e := congrArg (fun q => q ≪≫ t) one
    simpa using e
  have step {u v : Br i m} (n : Spin161 u v) :
      spin161 hc f le n = frame183 (shift159 hc f u le) (shift159 hc f v le) (L n) := rfl
  simp only [s,t,step,chain183] at eq
  exact bad ((exact190 hc f a b c d).mp
    (reflect188 (shift159 hc f x le) (shift159 hc f y le) eq))
#print axioms witness190

def flat190 (i j : ℕ) :=
  ∀ {a b c d e : ℕ}, i ≤ a → e ≤ j → ∀ (p : Br a b) (q : Br b c) (s : Br c d) (t : Br d e),
    defect190 hc f p q s t = 1
#print axioms flat190

theorem pent190 : pent188 hc f i j ↔ flat190 hc f i j := by
  constructor
  · intro h a b c d e lo hi p q s t
    exact (exact190 hc f p q s t).mp (h lo hi p q s t)
  · intro h a b c d e lo hi p q s t
    exact (exact190 hc f p q s t).mpr (h lo hi p q s t)
#print axioms pent190

theorem group190 : flat190 hc f i j ↔
    ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (le : s ≤ t) (x : Br s t), holonomy186 hc f le x = ⊥ := by
  rw [← pent190]
  constructor
  · intro h
    exact (localGlobal188 hc f (i := i) (j := j)).mp (roots188 hc f (squares189 hc f) h)
  intro ok s t u v w lo hi p q r z
  let x : Br s w := .fork (.fork (.fork p q) r) z
  let le := (span158 x).le
  have ind := (trivial187 hc f le x).mp (ok lo hi le x)
  rw [individual181,← elementary165 hc f le x,oneRoot164 hc f le x] at ind
  have eq := ((exact166 hc f le x).mp ind).2 (.top (.fork p q) r z) (.left (.top p q r) z)
    (.top p q (.fork r z)) (.top p (.fork q r) z) (.right p (.top q r z))
  have step {a b : Br s w} (m : Spin161 a b) :
      spin161 hc f le m = frame183 (shift159 hc f a le) (shift159 hc f b le) (L m) := rfl
  simp only [step,chain183] at eq
  exact reflect188 (shift159 hc f x le) (shift159 hc f (.fork p (.fork q (.fork r z))) le) eq
#print axioms group190

include r in
theorem universal190 (ok : flat190 hc f i j)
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
  exact universal189 hc f h r ((pent190 hc f).mpr ok) F
#print axioms universal190
end Compare
set_option maxHeartbeats 900000
section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (X : I → B) (r : I) (d : ∀ {i j : I}, (i ⟶ j) → (X i ⟶ X j))
  (p : ∀ i, X r ⟶ X i) (c : ∀ {i j : I} (a : i ⟶ j), p i ≫ d a ≅ p j)
  {T : B}



def maps190 (Y Z : ∀ i, T ⟶ X i)
    (e : ∀ {i j} (a : i ⟶ j), Y i ≫ d a ≅ Y j)
    (g : ∀ {i j} (a : i ⟶ j), Z i ≫ d a ≅ Z j) :=
  {n : ∀ i, Y i ⟶ Z i // ∀ {i j} (a : i ⟶ j), n i ▷ d a ≫ (g a).hom = (e a).hom ≫ n j}
#print axioms maps190

def allMaps190 (reach : ∀ i, Nonempty (r ⟶ i)) (unit : p r ≅ 𝟙 (X r))
    (x y : T ⟶ X r) (Y Z : ∀ i, T ⟶ X i)
    (e : ∀ {i j} (a : i ⟶ j), Y i ≫ d a ≅ Y j)
    (g : ∀ {i j} (a : i ⟶ j), Z i ≫ d a ≅ Z j)
    (u : ∀ i, x ≫ p i ≅ Y i) (v : ∀ i, y ≫ p i ≅ Z i)
    (hu : ∀ {i j} (a : i ⟶ j), (u i).hom ▷ d a ≫ (e a).hom =
      (cone187 X r d p c a x).hom ≫ (u j).hom)
    (hv : ∀ {i j} (a : i ⟶ j), (v i).hom ▷ d a ≫ (g a).hom =
      (cone187 X r d p c a y).hom ≫ (v j).hom) :
    (x ⟶ y) ≃ maps190 X d Y Z e g := by
  refine (represent188 X r d p c reach unit x y).trans ?_
  refine ⟨fun n => ⟨fun i => (u i).inv ≫ n.val i ≫ (v i).hom,?_⟩,
    fun n => ⟨fun i => (u i).hom ≫ n.val i ≫ (v i).inv,?_⟩,?_,?_⟩
  · intro i j a
    apply (cancel_epi ((u i).hom ▷ d a)).mp
    rw [← Category.assoc,← Bicategory.comp_whiskerRight,Iso.hom_inv_id_assoc,
      Bicategory.comp_whiskerRight,Category.assoc,hv,← Category.assoc,n.property,
      ← Category.assoc ((u i).hom ▷ d a),hu]
    simp only [Category.assoc,Iso.hom_inv_id_assoc]
  · intro i j a
    apply (cancel_mono (v j).hom).mp
    simp only [Category.assoc,Iso.inv_hom_id,Category.comp_id]
    rw [← hv,← Category.assoc,← Bicategory.comp_whiskerRight,
      Category.assoc,Category.assoc,Iso.inv_hom_id,Category.comp_id,
      Bicategory.comp_whiskerRight,Category.assoc,n.property,← Category.assoc,hu,Category.assoc]
  · intro n
    apply Subtype.ext
    funext i
    simp
  · intro n
    apply Subtype.ext
    funext i
    simp
#print axioms allMaps190

omit [Bicategory I] in
theorem change190 {R S : B} (v : R ⟶ S) (u : S ⟶ T) (x : T ⟶ X r) (i : I) :
    (α_ v u x).hom ▷ p i ≫ (α_ v (u ≫ x) (p i)).hom ≫ v ◁ (α_ u x (p i)).hom =
      (α_ (v ≫ u) x (p i)).hom ≫ (α_ v u (x ≫ p i)).hom :=
  Bicategory.pentagon v u x (p i)
#print axioms change190
end Cones

section Policy
open Filter Topology
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
variable {L : Type}

def tight190 (tail : ℕ → ℝ) (p : Weights189 i L) :=
  ∀ h a n, (∑ j ∈ Finset.range n, (p h a j).val) ∈ Set.Icc (1 - tail n) 1
#print axioms tight190

theorem law190 (tail : ℕ → ℝ) (ht : Tendsto tail atTop (𝓝 0))
    (p : Weights189 i L) (hp : tight190 i tail p) (h : List L) (a : Joint177 i) :
    HasSum (fun j => (p h a j).val) 1 := by
  have s := summable_of_sum_range_le (f := fun j => (p h a j).val)
    (fun n => (p h a n).property.1) (fun n => (hp h a n).2)
  have t : Tendsto (fun n => 1 - tail n) atTop (𝓝 1) := by
    simpa using (tendsto_const_nhds (x := (1:ℝ))).sub ht
  have e := tendsto_nhds_unique s.hasSum.tendsto_sum_nat
    (tendsto_of_tendsto_of_tendsto_of_le_of_le t tendsto_const_nhds
      (fun n => (hp h a n).1) (fun n => (hp h a n).2))
  have hs := s.hasSum
  rw [e] at hs
  exact hs
#print axioms law190

theorem optimal190 (tail : ℕ → ℝ) (ht : Tendsto tail atTop (𝓝 0))
    (stage : Weights189 i L → ℕ → ℝ) (pos : ∀ p n, 0 ≤ stage p n)
    (cs : ∀ n, Continuous (fun p => stage p n))
    (A : Set (Weights189 i L)) (cl : IsClosed A)
    (z : Weights189 i L) (hz : z ∈ A) (tz : tight190 i tail z) (sz : Summable (stage z)) :
    ∃ p ∈ A, tight190 i tail p ∧ (∀ h a, HasSum (fun j => (p h a j).val) 1) ∧
      Summable (stage p) ∧ ∀ q ∈ A, tight190 i tail q → Summable (stage q) →
        (∑' n, stage p n) ≤ ∑' n, stage q n := by
  let b := ∑' n, stage z n
  let D := Weights189 i L × Set.Icc (0:ℝ) b
  let P : Set D := {x | x.1 ∈ A}
  let Q : Set D := ⋂ h, ⋂ a, ⋂ n : ℕ, {x : D |
    (∑ j ∈ Finset.range n, (x.1 h a j).val) ∈ Set.Icc (1 - tail n) 1}
  let R : Set D := ⋂ n : ℕ, {x : D | (∑ j ∈ Finset.range n, stage x.1 j) ≤ x.2.val}
  have cq : IsClosed Q := by
    refine isClosed_iInter fun h => isClosed_iInter fun a => isClosed_iInter fun n => ?_
    exact isClosed_Icc.preimage (show Continuous (fun x : D =>
      ∑ j ∈ Finset.range n, (x.1 h a j).val) by unfold D; fun_prop)
  have cr : IsClosed R := by
    refine isClosed_iInter fun n => isClosed_le ?_ (continuous_subtype_val.comp continuous_snd)
    exact continuous_finset_sum _ fun j _ => (cs j).comp continuous_fst
  have cp : IsClosed P := cl.preimage continuous_fst
  have mem (x : D) : x ∈ P ∩ Q ∩ R ↔ (x.1 ∈ A ∧ tight190 i tail x.1) ∧
      ∀ n, (∑ j ∈ Finset.range n, stage x.1 j) ≤ x.2.val := by
    simp only [P,Q,R,Set.mem_inter_iff,Set.mem_iInter,Set.mem_setOf_eq,tight190]
  let w : D := (z,⟨b,tsum_nonneg (pos z),le_rfl⟩)
  have hw := (mem w).mpr ⟨⟨hz,tz⟩,fun n => sz.sum_le_tsum _ (fun j _ => pos z j)⟩
  obtain ⟨x,hx,minimal⟩ := ((cp.inter cq).inter cr).isCompact.exists_isMinOn ⟨w,hw⟩
    (show Continuous (fun y : D => y.2.val) from continuous_subtype_val.comp continuous_snd).continuousOn
  obtain ⟨⟨ax,tx⟩,bx⟩ := (mem x).mp hx
  have sx := summable_of_sum_range_le (pos x.1) bx
  refine ⟨x.1,ax,tx,law190 i tail ht x.1 tx,sx,?_⟩
  intro q aq tq sq
  refine le_trans (le_of_tendsto sx.hasSum.tendsto_sum_nat (Eventually.of_forall bx)) ?_
  by_cases h : (∑' n, stage q n) ≤ b
  · let y : D := (q,⟨_,tsum_nonneg (pos q),h⟩)
    exact minimal ((mem y).mpr ⟨⟨aq,tq⟩,fun n => sq.sum_le_tsum _ (fun j _ => pos q j)⟩)
  · exact x.2.property.2.trans (le_of_not_ge h)
#print axioms optimal190
end Policy

section Resources
open Filter Topology
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))

theorem route190 {R : Type} [Fintype R] (cap : R → ℕ)
    (s : Finset (Fin k)) (hs : s.card ≤ ∑ r, cap r) :
    ∃ f : ↥s → R, ∀ r, (Finset.univ.filter (fun i => f i = r)).card ≤ cap r := by
  let U := Σ r, Fin (cap r)
  have le : Fintype.card ↥s ≤ Fintype.card U := by
    simpa [U,Fintype.card_sigma] using hs
  let b : ↥s ↪ U := (Fintype.equivFin ↥s).toEmbedding.trans
    ((Fin.castLEEmb le).trans (Fintype.equivFin U).symm.toEmbedding)
  refine ⟨fun i => (b i).1,?_⟩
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
    apply b.injective
    rw [lift i,lift j,eq]
  have h := Fintype.card_le_of_injective g inj
  rw [Fintype.card_coe,Fintype.card_fin] at h
  exact h
#print axioms route190

theorem roaming190 {R : Type} [Fintype R] (cap : ℕ → R → ℕ) (rate : ℕ → ℕ)
    (initial B : ℕ)
    (burst : ∀ s n : ℕ, s ≤ n →
      (∑ t ∈ Finset.range n, rate t) + (∑ t ∈ Finset.range s, min (∑ r, cap t r) (need t).card) ≤
      B + (∑ t ∈ Finset.range s, rate t) + (∑ t ∈ Finset.range n, min (∑ r, cap t r) (need t).card))
    (again : ∀ N, ∃ t > N, 0 < min (∑ r, cap t r) (rate t)) :
    ∃ (alloc : ℕ → Finset (Fin k)) (bank : ℕ → ℕ) (f : ∀ t, ↥(alloc t) → R),
      (∀ t, alloc t ⊆ need t ∧ bank t ≤ initial+B) ∧
      (∀ t r, (Finset.univ.filter (fun i => f t i = r)).card ≤ cap t r) ∧
      (∀ n, bank n + ∑ t ∈ Finset.range n, (alloc t).card =
        initial + ∑ t ∈ Finset.range n, rate t) ∧
      (∀ i N, (∀ t > N, i ∈ need t) → ∃ t > N, i ∈ alloc t) ∧
      Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, ((alloc t).card : ℝ)) -
        ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  obtain ⟨s,b,h,bal,fair,zero⟩ := burst189 k need (fun t => ∑ r, cap t r) rate initial B burst again
  choose f ok using fun t => route190 k (cap t) (s t) (h t).2.1
  exact ⟨s,b,f,fun t => ⟨(h t).1,(h t).2.2⟩,ok,bal,fair,zero⟩
#print axioms roaming190
end Resources
end
end KUOS.Architecture.DependentOriginationEtaV190
