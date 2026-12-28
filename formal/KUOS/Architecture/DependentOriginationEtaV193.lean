import Mathlib.CategoryTheory.SingleObj
import Mathlib.CategoryTheory.Bicategory.Yoneda
import KUOS.Architecture.DependentOriginationEtaV192

/-! Site probes and coherent representation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV193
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
open KUOS.Architecture.DependentOriginationEtaV191


open KUOS.Architecture.DependentOriginationEtaV192

section Tests
universe a b c d e g
variable {D : Type a} [Bicategory.{c,b} D] {A B : D}

theorem probe193 (h : ∀ z : CategoryTheory.Aut (𝟙 A), z = 1) : probe181 A :=
  ⟨A,𝟙 A,𝟙 A,⟨ρ_ _⟩,fun z _ => h z⟩
#print axioms probe193

def flip193 (p : Bicategory.Equivalence A B) : Bicategory.Equivalence B A :=
  Bicategory.Equivalence.mkOfAdjointifyCounit (f := p.inv) (g := p.hom) p.counit.symm p.unit.symm
#print axioms flip193

theorem reverse193 (p : Bicategory.Equivalence A B) (h : probe181 B) : probe181 A :=
  ⟨B,p.inv,p.hom,⟨p.unit.symm⟩,fun z _ => scalar192 (p := p.inv) ⟨flip193 p,rfl⟩ h z⟩
#print axioms reverse193

def pair193 (A : D) : Prop :=
  ∃ (g h : A ⟶ A) (s : g ⟶ 𝟙 A) (t : h ⟶ 𝟙 A), Epi s ∧ Epi t ∧
    Nat.Coprime (Nat.card (CategoryTheory.Aut g)) (Nat.card (CategoryTheory.Aut h))
#print axioms pair193

theorem criterion193 : pair193 A ↔ probe181 A := by
  constructor
  · rintro ⟨g,h,s,t,es,et,co⟩
    exact coprime192 g h s t co
  intro h
  letI : Subsingleton (CategoryTheory.Aut (𝟙 A)) := rigid181 h
  letI : Unique (CategoryTheory.Aut (𝟙 A)) := uniqueOfSubsingleton 1
  exact ⟨𝟙 A,𝟙 A,𝟙 _,𝟙 _,inferInstance,inferInstance,by simp⟩
#print axioms criterion193

variable {X : Type d} [Bicategory.{g,e} X] {Y : Type a} [Bicategory.{c,b} Y]
  {U : Type u} [Bicategory.{v,w} U]

theorem hit193 {L : Pseudofunctor X Y} (p : L ⟶ L) (z : p ≅ p)
    {x y : X} (f : x ⟶ y) (h : z.hom.as.app x = 𝟙 _) :
    L.map f ◁ z.hom.as.app y = 𝟙 _ := by
  apply (cancel_mono (p.naturality f).hom).mp
  rw [z.hom.as.naturality,h,Bicategory.id_whiskerRight,Category.comp_id,Category.id_comp]
#print axioms hit193

theorem preFaith193 (H : Pseudofunctor U X) (L : Pseudofunctor X Y)
    (dense : ∀ x, ∃ y, Nonempty (Bicategory.Equivalence (H.obj y) x))
    (p : L ⟶ L) (z t : p ≅ p) (eq : preIso H z = preIso H t) : z = t := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  obtain ⟨y,⟨a⟩⟩ := dense x
  have e : z.hom.as.app (H.obj y) = t.hom.as.app (H.obj y) :=
    congrArg (fun q => q.hom.as.app y) eq
  suffices w : L.map a.hom ◁ z.hom.as.app x = L.map a.hom ◁ t.hom.as.app x by
    let cell (q : p ≅ p) : CategoryTheory.Aut (p.app x) :=
      ⟨q.hom.as.app x,q.inv.as.app x,congrArg (fun m => m.as.app x) q.hom_inv_id,
        congrArg (fun m => m.as.app x) q.inv_hom_id⟩
    have eq' : cell z = cell t :=
      faithful192 (L.map a.hom) (mapInverse L _ ⟨a,rfl⟩) (p.app x) (Iso.ext w)
    exact congrArg Iso.hom eq'
  apply (cancel_mono (p.naturality a.hom).hom).mp
  rw [z.hom.as.naturality,t.hom.as.naturality,e]
#print axioms preFaith193
end Tests

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : Change J T E)

theorem transfer193 (h : probe181 (pull J T E f.val f.property)) :
    probe181 (trSite hc f) := by
  let H := inverseRestriction T E (supply T E hc)
  let R := restriction J E
  let P := trSite hc f
  let Q := pull J T E f.val f.property
  have hQ : probe181 (H.comp (route J T E f.val f.property)) := by
    have b := postEquiv (counitEquivalence (completePresentation T E hc)) Q
    rw [leftIdentityEq] at b
    unfold route
    rw [← pseudoAssocEq]
    exact reverse193 b h
  have e := precomposeEquivalence H (baseSquare J T E hc f.val f.property)
  have ht : probe181 (H.comp (P.comp R)) := reverse193 e hQ
  apply probe193
  intro z
  apply (observedEquiv (𝟙 P) (𝟙 P)).injective
  apply preFaith193 H (P.comp R) (completeUniversal T E hc).2.2
  have inv : invertible180 (preLeg H (observe (𝟙 P))) :=
    ⟨precomposeEquivalence H (postEquiv (Bicategory.Equivalence.id P) R),rfl⟩
  exact (scalar192 inv ht _).trans (scalar192 inv ht _).symm
#print axioms transfer193

def tests193 (f : Change J T Cat.{u,u}) : Prop :=
  ∀ x : Index K, admissible (rep (f.val.obj x).as) T
#print axioms tests193

theorem pull193 (d : Change J T Cat.{u,u}) (ok : tests193 d) :
    probe181 (pull J T Cat.{u,u} d.val d.property) := by
  let P := pull J T Cat.{u,u} d.val d.property
  apply probe193
  intro z
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Y
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let i := (d.val.obj x).as
  let X : AdmissibleOnly T Cat.{u,u} := ⟨rep i,ok x⟩
  have zero : z.hom.as.app X = 𝟙 _ := by
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro j
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext k
    exact (show ∀ (a b : (show Discrete (i ⟶ (d.val.obj j).as) from k) ⟶
      (show Discrete (i ⟶ (d.val.obj j).as) from k)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
  let e := DependentOriginationEtaV52.repEquivalence i Y.val
  let f : X ⟶ Y := InducedBicategory.mkHom (e.inverse.obj y)
  have hit : P.map f ◁ z.hom.as.app Y = 𝟙 _ :=
    hit193 (𝟙 P) z f zero
  let w : 𝟭 (Y.val.obj ⟨i⟩) ⟶ 𝟭 (Y.val.obj ⟨i⟩) :=
    ((z.hom.as.app Y).hom.as.app x).toNatTrans
  have a : w.app (e.functor.obj (e.inverse.obj y)) = 𝟙 _ :=
    congrArg (fun t => (t.hom.as.app x).toNatTrans.app (Discrete.mk (𝟙 i))) hit
  change w.app y = 𝟙 _
  have n := w.naturality (e.counitIso.app y).hom
  change (e.counitIso.app y).hom ≫ w.app y =
    w.app (e.functor.obj (e.inverse.obj y)) ≫ (e.counitIso.app y).hom at n
  rw [a,Category.id_comp] at n
  exact (cancel_epi (e.counitIso.app y).hom).mp (n.trans (Category.comp_id _).symm)
#print axioms pull193
end Sites

section Compare
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def enough193 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ e : s ≤ t, tests193 (prefix158 (site158 f) s t e)
#print axioms enough193

theorem source193 (e : i ≤ j) (x : Br i j)
    (ok : tests193 (prefix158 (site158 f) i j e)) :
    pair193 (prefix158 (source158 hc f) i j e) := by
  obtain ⟨w,_⟩ := path180 hc f e x
  exact criterion193.mpr (reverse193 w (transfer193 hc _ (pull193 _ ok)))
#print axioms source193

theorem kill193 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
    (e : i ≤ m) (ok : tests193 (prefix158 (site158 f) i m e)) :
    defect190 hc f a b c d = 1 ∧ orderOf (defect190 hc f a b c d) = 1 := by
  obtain ⟨g,h,s,t,es,et,co⟩ := source193 hc f e (.fork (.fork (.fork a b) c) d) ok
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f a b c d e g h s t co
  have id := (identity190 hc f a b c d).mpr eq
  exact ⟨id,orderOf_eq_one_iff.mpr id⟩
#print axioms kill193

theorem flat193 (ok : enough193 f i j) : flat190 hc f i j := by
  intro s t u v w lo hi p q r z
  let e := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) r) z)).le
  exact (kill193 hc f p q r z e (ok lo hi e)).1
#print axioms flat193

theorem pent193 (ok : enough193 f i j) :
    pent188 hc f i j ∧ (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) :=
  ⟨(pent190 hc f).mpr (flat193 hc f ok),(group190 hc f).mp (flat193 hc f ok)⟩
#print axioms pent193

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal193 (ok : enough193 f i j)
    (F : Pseudofunctor (Index (K i)) Cat.{u,u}) :
    LocalAndEssential (restriction (J i) Cat.{u,u}) ∧
    LocalAndEssential (inverseRestriction (J i) Cat.{u,u} (supply (J i) Cat.{u,u} hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) Cat.{u,u} hc).datum
      (completeComparison (J i) Cat.{u,u} hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) Cat.{u,u} hc).datum
      (completeComparison (J i) Cat.{u,u} hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) Cat.{u,u}, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact universal190 hc f h r (flat193 hc f ok) F
#print axioms universal193
end Compare


section Bottom
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  (hc : SmallCocomplete.{u} Cat.{u,u})
  (f : ∀ n, Change (⊥ : GrothendieckTopology (K n))
    (⊥ : GrothendieckTopology (K (n+1))) Cat.{u,u})
  {i j : ℕ} (h : i ≤ j) (r : DependentOriginationEtaV158.Bracket i j)
local notation "Br" => DependentOriginationEtaV158.Bracket

theorem bottom193 : enough193 (J := fun n => (⊥ : GrothendieckTopology (K n))) f i j := by
  intro s t lo hi e x Y
  exact DependentOriginationEtaV4.isStackBot _
#print axioms bottom193

theorem actualPent193 :
    pent188 (J := fun n => (⊥ : GrothendieckTopology (K n))) hc f i j :=
  (pent193 hc f (bottom193 f)).1
#print axioms actualPent193

include r in
theorem all193
    (F : Pseudofunctor (Index (K i)) Cat.{u,u}) :
    LocalAndEssential (restriction (⊥ : GrothendieckTopology (K i)) Cat.{u,u}) ∧
    LocalAndEssential (inverseRestriction (⊥ : GrothendieckTopology (K i)) Cat.{u,u} (supply (⊥ : GrothendieckTopology (K i)) Cat.{u,u} hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (⊥ : GrothendieckTopology (K i)) Cat.{u,u} hc).datum
      (completeComparison (⊥ : GrothendieckTopology (K i)) Cat.{u,u} hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (⊥ : GrothendieckTopology (K i)) Cat.{u,u} hc).datum
      (completeComparison (⊥ : GrothendieckTopology (K i)) Cat.{u,u} hc).reverseInterchanger ∧
    (admissible F (⊥ : GrothendieckTopology (K i)) ↔ ∃ A : Extensions (⊥ : GrothendieckTopology (K i)) Cat.{u,u}, Nonempty (Bicategory.Equivalence
      ((generators (⊥ : GrothendieckTopology (K i)) (constructed (⊥ : GrothendieckTopology (K i)))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 (J := fun n => (⊥ : GrothendieckTopology (K n))) hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 (J := fun n => (⊥ : GrothendieckTopology (K n))) hc f h x y ≪≫ route165 (J := fun n => (⊥ : GrothendieckTopology (K n))) hc f h y z = route165 (J := fun n => (⊥ : GrothendieckTopology (K n))) hc f h x z) := by
  exact universal193 (J := fun n => (⊥ : GrothendieckTopology (K n))) hc f h r (bottom193 f) F
#print axioms all193
end Bottom

section Global
open Bicategory.Opposite
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2800000
variable {B : Type u} [Bicategory.{v,v} B] {I : Type} [Bicategory.{0,0} I]
  (F : Pseudofunctor I B) {T S R : B}

def arrow193 {u v : S ⟶ T} (η : u ⟶ v) : pull192 F u ⟶ pull192 F v where
  app Y := ⟨fun i => η ▷ Y.leg i,by
    intro i j a
    change (η ▷ Y.leg i) ▷ F.map a ≫ (α_ v (Y.leg i) (F.map a)).hom ≫ v ◁ (Y.cell a).hom =
      ((α_ u (Y.leg i) (F.map a)).hom ≫ u ◁ (Y.cell a).hom) ≫ η ▷ Y.leg j
    rw [← Category.assoc,Bicategory.associator_naturality_left,Category.assoc,
      ← Bicategory.whisker_exchange,Category.assoc]⟩
  naturality Y Z m := by
    apply Subtype.ext
    funext i
    exact Bicategory.whisker_exchange η (m.val i)
#print axioms arrow193

def unitor193 (T : B) : pull192 F (𝟙 T) ≅ 𝟭 (Cone192 F T) := by
  refine NatIso.ofComponents (fun Y => iso192 F (Y := preCone192 F (𝟙 T) Y)
    (Z := Y) (fun i => λ_ (Y.leg i)) (by
      intro i j a
      change (λ_ (Y.leg i)).hom ▷ F.map a ≫ (Y.cell a).hom =
        ((α_ (𝟙 T) (Y.leg i) (F.map a)).hom ≫ (𝟙 T) ◁ (Y.cell a).hom) ≫ (λ_ (Y.leg j)).hom
      bicategory)) ?_
  intro Y Z m
  apply Subtype.ext
  funext i
  exact Bicategory.leftUnitor_naturality (m.val i)
#print axioms unitor193

def assoc193 (v : R ⟶ S) (u : S ⟶ T) :
    pull192 F (v ≫ u) ≅ pull192 F u ⋙ pull192 F v := by
  refine NatIso.ofComponents (fun Y => iso192 F (Y := preCone192 F (v ≫ u) Y)
    (Z := preCone192 F v (preCone192 F u Y)) (fun i => α_ v u (Y.leg i)) (by
      intro i j a
      change (α_ v u (Y.leg i)).hom ▷ F.map a ≫ (α_ v (u ≫ Y.leg i) (F.map a)).hom ≫
        v ◁ ((α_ u (Y.leg i) (F.map a)).hom ≫ u ◁ (Y.cell a).hom) =
        ((α_ (v ≫ u) (Y.leg i) (F.map a)).hom ≫ (v ≫ u) ◁ (Y.cell a).hom) ≫ (α_ v u (Y.leg j)).hom
      bicategory)) ?_
  intro Y Z m
  apply Subtype.ext
  funext i
  exact Bicategory.associator_naturality_right v u (m.val i)
#print axioms assoc193

def cones193 : Pseudofunctor Bᵒᵖ Cat.{v,v} where
  obj t := Cat.of (Cone192 F t.unop)
  map f := (pull192 F f.unop).toCatHom
  map₂ η := NatTrans.toCatHom₂ (arrow193 F (Bicategory.Opposite.Hom2.unop2 η))
  mapId t := Cat.Hom.isoMk (unitor193 F t.unop)
  mapComp f g := Cat.Hom.isoMk (assoc193 F g.unop f.unop)
  map₂_id f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_id f)
  map₂_comp η θ := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_comp η θ)
  map₂_whisker_left f := by
    intro g h η
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_whisker_left f η)
  map₂_whisker_right η h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_whisker_right η h)
  map₂_associator f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_associator f g h)
  map₂_left_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_left_unitor f)
  map₂_right_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext Y
    apply Subtype.ext
    funext i
    exact congrArg (fun q => q.toNatTrans.app (Y.leg i)) ((Bicategory.yoneda₀ (F.obj i)).map₂_right_unitor f)
#print axioms cones193

variable (r : I) (P : Cone192 F (F.obj r))
def compare193 : Pseudofunctor.StrongTrans (Bicategory.yoneda₀ (F.obj r)) (cones193 F) where
  app t := (realize192 F r P t.unop).toCatHom
  naturality f := Cat.Hom.isoMk (pseudo192 F r P f.unop)
  naturality_naturality η := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Subtype.ext
    funext i
    exact two192 F r P (Bicategory.Opposite.Hom2.unop2 η) x i
  naturality_id t := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Subtype.ext
    funext i
    change (α_ (𝟙 t.unop) x (P.leg i)).hom ≫ (λ_ (x ≫ P.leg i)).hom =
      (λ_ x).hom ▷ P.leg i ≫ 𝟙 _ ≫ 𝟙 _
    rw [Category.id_comp,Category.comp_id]
    exact unit192 F r P x i
  naturality_comp f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply Subtype.ext
    funext i
    change (α_ (g.unop ≫ f.unop) x (P.leg i)).hom ≫ (α_ g.unop f.unop (x ≫ P.leg i)).hom =
      (α_ g.unop f.unop x).hom ▷ P.leg i ≫ 𝟙 _ ≫ (α_ g.unop (f.unop ≫ x) (P.leg i)).hom ≫
        𝟙 _ ≫ g.unop ◁ (α_ f.unop x (P.leg i)).hom ≫ 𝟙 _
    simp only [Category.id_comp,Category.comp_id]
    exact (comp192 F r P g.unop f.unop x i).symm
#print axioms compare193

def global193 (l : ∀ j, r ⟶ j) (m : ∀ {i j} (a : i ⟶ j), l i ≫ a ≅ l j)
    (e : l r ≅ 𝟙 r) (thin : ∀ i (x y : r ⟶ i), Subsingleton (x ⟶ y)) :
    Bicategory.Equivalence (Bicategory.yoneda₀ (F.obj r)) (cones193 F) := by
  refine assemble (compare193 F r (apex192 F r l m (rootLaw192 F r l m thin))) ?_
  intro t
  let a := full192 F r l m t.unop e thin
  exact ⟨Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := a.functor.toCatHom) (g := a.inverse.toCatHom)
    (Cat.Hom.isoMk a.unitIso) (Cat.Hom.isoMk a.counitIso),rfl⟩
#print axioms global193
end Global

section Example
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2700000

theorem core193 {X : Type u} [Bicategory.{v,w} X] {Y : Type t} [Bicategory Y]
    {F G : Pseudofunctor X Y} (p : F ⟶ G)
    (inv : invertible180 p) (bad : ¬ probe181 G) : (core176 p).Nonempty := by
  by_contra empty
  obtain ⟨e,rfl⟩ := inv
  apply bad
  refine ⟨F,e.hom,e.inv,⟨e.counit⟩,?_⟩
  intro z _
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact outside177 e.hom z x (fun h => empty ⟨x,h⟩)
#print axioms core193

abbrev Site193 := Discrete Unit
#print axioms Site193

def diagram193 : Pseudofunctor (Index Site193) Cat.{0,0} :=
  ((Functor.const (Site193ᵒᵖ)ᵒᵖ).obj (Cat.of (SingleObj (Multiplicative ℤ)))).toPseudofunctor'
#print axioms diagram193

def shift193 : 𝟭 (SingleObj (Multiplicative ℤ)) ≅ 𝟭 (SingleObj (Multiplicative ℤ)) :=
  NatIso.ofComponents (fun _ => ⟨Multiplicative.ofAdd (1 : ℤ),Multiplicative.ofAdd (-1 : ℤ),
    by change (-1 : ℤ) + 1 = 0; decide,by change (1 : ℤ) + -1 = 0; decide⟩)
    (by intro x y f; exact mul_comm (Multiplicative.ofAdd (1 : ℤ)) (show Multiplicative ℤ from f))
#print axioms shift193

def symmetry193 : CategoryTheory.Aut (𝟙 diagram193) :=
  Pseudofunctor.StrongTrans.isoMk (fun _ => Cat.Hom.isoMk shift193) (by
    intro i j a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (0 : ℤ) + 0 + 1 = 1 + (0 + 0)
    decide)
#print axioms symmetry193

theorem nonrigid193 : ¬ probe181 diagram193 := by
  intro test
  have e : symmetry193 = 1 := (rigid181 test).elim _ _
  let x : Index Site193 := ⟨op (op (Discrete.mk ()))⟩
  have h := congrArg (fun q : CategoryTheory.Aut (𝟙 diagram193) =>
    (q.hom.as.app x).toNatTrans.app (SingleObj.star (Multiplicative ℤ))) e
  exact one_ne_zero (show (1 : ℤ) = 0 from h)
#print axioms nonrigid193

local notation "J₀" => (⊥ : GrothendieckTopology Site193)
def sample193 : AdmissibleOnly J₀ Cat.{0,0} :=
  ⟨diagram193,fun _ => DependentOriginationEtaV4.isStackBot _⟩
#print axioms sample193

def extension193 := directExtension J₀ Cat.{0,0} catComplete sample193
#print axioms extension193

def sites193 (_ : ℕ) : GrothendieckTopology Site193 := ⊥
#print axioms sites193

def step193 (n : ℕ) : Change (sites193 n) (sites193 (n+1)) Cat.{0,0} :=
  stay J₀ Cat.{0,0}
#print axioms step193

theorem composite193 (n : ℕ) :
    prefix158 (site158 (J := sites193) step193) 0 n (Nat.zero_le n) = stay J₀ Cat.{0,0} := by
  induction n with
  | zero => exact start158 _ 0
  | succ n ih =>
    rw [prefix158,dif_pos (Nat.zero_le n)]
    exact (joinRight _).trans ih
#print axioms composite193

theorem sampleCore193 {n : ℕ} (x : DependentOriginationEtaV158.Bracket 0 n) :
    (core176 (((observe (path159 (J := sites193) catComplete step193 x (Nat.zero_le n))).app
      extension193).hom)).Nonempty := by
  let V := (InducedBicategory.forget (F := fun x : Subtype
    (fun D : Pseudofunctor (Index Site193) Cat.{0,0} => admissible D J₀) => x.val)).toPseudofunctor
  let p := path159 (J := sites193) catComplete step193 x (Nat.zero_le n)
  have hp : invertible180 p := path180 (J := sites193) catComplete step193 (Nat.zero_le n) x
  have hi : invertible180 (((observe p).app extension193).hom) := by
    obtain ⟨e,he⟩ := hp
    exact ⟨carry V (atObject (postEquiv e (restriction J₀ Cat.{0,0})) extension193),
      by rw [← he,DependentOriginationEtaV57.carryHom]; rfl⟩
  apply core193 _ hi
  intro bad
  apply nonrigid193
  change probe181 (((restriction J₀ Cat.{0,0}).obj
    ((trSite catComplete (prefix158 (site158 (J := sites193) step193) 0 n (Nat.zero_le n))).obj extension193)).val) at bad
  rw [composite193] at bad
  let e := carry V (carry (restriction J₀ Cat.{0,0}) (atObject (transferUnit J₀ Cat.{0,0} catComplete) extension193))
  let t := carry V (recoverContext J₀ Cat.{0,0} (supply J₀ Cat.{0,0} catComplete) sample193)
  exact reverse193 (chain (flip193 t) e) bad
#print axioms sampleCore193

theorem coexist193 {n : ℕ} (x : DependentOriginationEtaV158.Bracket 0 n) :
    (core176 (((observe (path159 (J := sites193) catComplete step193 x (Nat.zero_le n))).app
      extension193).hom)).Nonempty ∧
    flat190 (J := sites193) catComplete step193 0 n :=
  ⟨sampleCore193 x,flat193 (J := sites193) catComplete step193
    (bottom193 (K := fun _ => Site193) step193 (i := 0) (j := n))⟩
#print axioms coexist193
end Example

end
end KUOS.Architecture.DependentOriginationEtaV193
