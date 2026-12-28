import Mathlib.CategoryTheory.SingleObj
import Mathlib.CategoryTheory.Bicategory.Yoneda
import KUOS.Architecture.DependentOriginationEtaV193

/-! Empty covers, joint detection and the pentagon.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV194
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

open KUOS.Architecture.DependentOriginationEtaV193
open KUOS.Architecture.DependentOriginationEtaV65 (emptyHomIff)
set_option maxHeartbeats 3600000
section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

theorem boundary194 (Y : AdmissibleOnly T E) (x : Index L)
    (h : (⊥ : Sieve x.as.unop.unop) ∈ T x.as.unop.unop) :
    Subsingleton (𝟙 (Y.val.obj x) ⟶ 𝟙 (Y.val.obj x)) := by
  obtain ⟨e⟩ := forcedTerminal _ _ T (Y.property (Y.val.obj x)) h
  exact ⟨fun a b => e.functor.map_injective (a₁ := a) (a₂ := b) (Subsingleton.elim _ _)⟩
#print axioms boundary194

def detect194 (d : Change J T E) : Prop :=
  ∀ (Y : AdmissibleOnly T E) (x : Index K)
    (b : 𝟙 (Y.val.obj (d.val.obj x)) ⟶ 𝟙 (Y.val.obj (d.val.obj x))),
    (∀ (X : AdmissibleOnly T E) (f : X ⟶ Y),
      (∀ j : Index K, Subsingleton (𝟙 (X.val.obj (d.val.obj j)) ⟶ 𝟙 (X.val.obj (d.val.obj j)))) →
      f.hom.app (d.val.obj x) ◁ b = 𝟙 _) → b = 𝟙 _
#print axioms detect194

theorem pull194 (d : Change J T E) (ok : detect194 d) :
    probe181 (pull J T E d.val d.property) := by
  let P := pull J T E d.val d.property
  apply probe193
  intro z
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro Y
  apply cellExt
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  apply ok Y x
  intro X f rigid
  have zero : z.hom.as.app X = 𝟙 _ := by
    apply cellExt
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro j
    exact (rigid j).elim _ _
  have hit : P.map f ◁ z.hom.as.app Y = 𝟙 _ := hit193 (𝟙 P) z f zero
  exact congrArg (fun a => a.hom.as.app x) hit
#print axioms pull194

theorem empty194 (d : Change J T E)
    (h : ∀ x : Index K, (⊥ : Sieve (d.val.obj x).as.unop.unop) ∈ T (d.val.obj x).as.unop.unop) :
    detect194 d := fun Y x _ _ => (boundary194 Y _ (h x)).elim _ _
#print axioms empty194

theorem rep194 (i : (Lᵒᵖ)ᵒᵖ) (hi : ∀ {X Y : L} (g : X ⟶ Y), IsIso g) :
    admissible (rep i) T ↔ (⊥ : Sieve i.unop.unop) ∉ T i.unop.unop := by
  constructor
  · intro h e
    have t : IsEmpty ((rep i).obj ⟨i⟩) :=
      (emptyHomIff _).mp (fun Y => forcedTerminal _ _ T (h Y) e)
    exact t.false (Discrete.mk (𝟙 i))
  intro h Y
  apply (groupoidStackTest _ T hi).mpr
  intro x hx
  apply (emptyHomIff ((rep i).obj ⟨op (op x)⟩)).mpr _ Y
  change IsEmpty (Discrete (i ⟶ op (op x)))
  exact ⟨fun f => h (by simpa only [Sieve.pullback_bot] using T.pullback_stable f.as.unop.unop hx)⟩
#print axioms rep194

theorem mixed194 (d : Change J T Cat.{u,u})
    (ok : ∀ x : Index K, admissible (rep (d.val.obj x).as) T ∨
      (⊥ : Sieve (d.val.obj x).as.unop.unop) ∈ T (d.val.obj x).as.unop.unop) :
    detect194 d := by
  intro Y x b test
  rcases ok x with good | emp
  swap
  · exact (boundary194 Y _ emp).elim _ _
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let i := (d.val.obj x).as
  let X : AdmissibleOnly T Cat.{u,u} := ⟨rep i,good⟩
  have rigid : ∀ j : Index K, Subsingleton (𝟙 (X.val.obj (d.val.obj j)) ⟶ 𝟙 (X.val.obj (d.val.obj j))) := by
    intro j
    constructor
    intro a c
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext k
    exact (show ∀ (a b : (show Discrete (i ⟶ (d.val.obj j).as) from k) ⟶
      (show Discrete (i ⟶ (d.val.obj j).as) from k)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
  let e := DependentOriginationEtaV52.repEquivalence i Y.val
  let f : X ⟶ Y := InducedBicategory.mkHom (e.inverse.obj y)
  have hit := test X f rigid
  let w : 𝟭 (Y.val.obj ⟨i⟩) ⟶ 𝟭 (Y.val.obj ⟨i⟩) := b.toNatTrans
  have a : w.app (e.functor.obj (e.inverse.obj y)) = 𝟙 _ :=
    congrArg (fun t => t.toNatTrans.app (Discrete.mk (𝟙 i))) hit
  change w.app y = 𝟙 _
  have n := w.naturality (e.counitIso.app y).hom
  change (e.counitIso.app y).hom ≫ w.app y =
    w.app (e.functor.obj (e.inverse.obj y)) ≫ (e.counitIso.app y).hom at n
  rw [a,Category.id_comp] at n
  exact (cancel_epi (e.counitIso.app y).hom).mp (n.trans (Category.comp_id _).symm)
#print axioms mixed194

theorem site194 (d : Change J T Cat.{u,u}) (hi : ∀ {X Y : L} (g : X ⟶ Y), IsIso g) :
    detect194 d := by
  apply mixed194
  intro x
  rw [rep194 _ hi]
  exact (Classical.em _).symm
#print axioms site194
end Sites
section Compare
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def enough194 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ e : s ≤ t, detect194 (prefix158 (site158 f) s t e)
#print axioms enough194

theorem source194 (e : i ≤ j) (x : Br i j)
    (ok : detect194 (prefix158 (site158 f) i j e)) :
    pair193 (prefix158 (source158 hc f) i j e) := by
  obtain ⟨w,_⟩ := path180 hc f e x
  exact criterion193.mpr (reverse193 w (transfer193 hc _ (pull194 _ ok)))
#print axioms source194

theorem kill194 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
    (e : i ≤ m) (ok : detect194 (prefix158 (site158 f) i m e)) :
    defect190 hc f a b c d = 1 ∧ orderOf (defect190 hc f a b c d) = 1 := by
  obtain ⟨g,h,s,t,es,et,co⟩ := source194 hc f e (.fork (.fork (.fork a b) c) d) ok
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f a b c d e g h s t co
  have id := (identity190 hc f a b c d).mpr eq
  exact ⟨id,orderOf_eq_one_iff.mpr id⟩
#print axioms kill194

theorem flat194 (ok : enough194 f i j) : flat190 hc f i j := by
  intro s t u v w lo hi p q r z
  let e := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) r) z)).le
  exact (kill194 hc f p q r z e (ok lo hi e)).1
#print axioms flat194

theorem pent194 (ok : enough194 f i j) :
    pent188 hc f i j ∧ (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) :=
  ⟨(pent190 hc f).mpr (flat194 hc f ok),(group190 hc f).mp (flat194 hc f ok)⟩
#print axioms pent194

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal194 (ok : enough194 f i j)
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
  exact universal190 hc f h r (flat194 hc f ok) F
#print axioms universal194
end Compare

section Arbitrary
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
  (hi : ∀ n, ∀ {X Y : K n} (g : X ⟶ Y), IsIso g)
  {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
include hi
theorem automatic194 : enough194 f i j := by
  intro s t lo up e
  exact site194 _ (hi t)
#print axioms automatic194

theorem arbitrary194 : flat190 hc f i j ∧ pent188 hc f i j ∧
    (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) :=
  ⟨flat194 hc f (automatic194 f hi),pent194 hc f (automatic194 f hi)⟩
#print axioms arbitrary194

variable (h : i ≤ j) (r : Br i j)
include r in
theorem general194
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
  exact universal190 hc f h r (flat194 hc f (automatic194 f hi)) F
#print axioms general194
end Arbitrary

section Independent
abbrev Two194 := Multiplicative (ZMod 2)
#print axioms Two194
abbrev Three194 := Multiplicative (ZMod 3)
#print axioms Three194

def left194 : Two194 × Three194 →* Two194 := MonoidHom.fst _ _
#print axioms left194
def right194 : Two194 × Three194 →* Three194 := MonoidHom.snd _ _
#print axioms right194

theorem independent194 :
    Nat.card Two194 = 2 ∧ Nat.card Three194 = 3 ∧
    Nat.Coprime (Nat.card Two194) (Nat.card Three194) ∧
    (∀ a b, ∃ z, left194 z = a ∧ right194 z = b) ∧
    (∀ z, left194 z = 1 → right194 z = 1 → z = 1) ∧
    (∃ z, left194 z = 1 ∧ right194 z ≠ 1) ∧
    (∃ z, left194 z ≠ 1 ∧ right194 z = 1) := by
  have h : Nat.card Two194 = 2 := by
    change Nat.card (ZMod 2) = 2
    rw [Nat.card_eq_fintype_card,ZMod.card]
  have k : Nat.card Three194 = 3 := by
    change Nat.card (ZMod 3) = 3
    rw [Nat.card_eq_fintype_card,ZMod.card]
  refine ⟨h,k,by rw [h,k]; decide,fun a b => ⟨(a,b),rfl,rfl⟩,
    fun _ p q => Prod.ext p q,⟨(1,Multiplicative.ofAdd 1),rfl,?_⟩,
    ⟨(Multiplicative.ofAdd 1,1),?_,rfl⟩⟩
  · exact (one_ne_zero : (1 : ZMod 3) ≠ 0)
  · exact (one_ne_zero : (1 : ZMod 2) ≠ 0)
#print axioms independent194

theorem joint194 {G : Type u} [Group G] (p : G →* Two194 × Three194)
    (inj : Function.Injective p) (g : G) :
    g = 1 ↔ (p g)^2 = 1 ∧ (p g)^3 = 1 := by
  constructor
  · rintro rfl
    simp
  rintro ⟨a,b⟩
  rw [pow_succ,a,one_mul] at b
  exact inj (b.trans p.map_one.symm)
#print axioms joint194
end Independent

section Real
abbrev Group194 := Two194 × Three194
#print axioms Group194

def diagram194 : Pseudofunctor (Index Site193) Cat.{0,0} :=
  ((Functor.const (Site193ᵒᵖ)ᵒᵖ).obj (Cat.of (SingleObj Group194))).toPseudofunctor'
#print axioms diagram194

theorem admitted194 : admissible diagram194 (⊥ : GrothendieckTopology Site193) :=
  fun _ => DependentOriginationEtaV4.isStackBot _
#print axioms admitted194

def translation194 (g : Group194) : 𝟭 (SingleObj Group194) ≅ 𝟭 (SingleObj Group194) :=
  NatIso.ofComponents (fun _ => ⟨g,g⁻¹,inv_mul_cancel g,mul_inv_cancel g⟩)
    (by intro x y f; exact mul_comm g (show Group194 from f))
#print axioms translation194

def symmetry194 (g : Group194) : CategoryTheory.Aut (𝟙 diagram194) :=
  Pseudofunctor.StrongTrans.isoMk (fun _ => Cat.Hom.isoMk (translation194 g)) (by
    intro i j a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (1 : Group194) * 1 * g = g * (1 * 1)
    simp)
#print axioms symmetry194

def read194 (q : CategoryTheory.Aut (𝟙 diagram194)) : Group194 :=
  (q.hom.as.app ⟨op (op (Discrete.mk ()))⟩).toNatTrans.app (SingleObj.star Group194)
#print axioms read194

theorem bijective194 : Function.Bijective read194 := by
  constructor
  · intro a b h
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    rintro ⟨⟨⟨⟨⟨⟩⟩⟩⟩⟩
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    cases x
    exact h
  · exact fun g => ⟨symmetry194 g,rfl⟩
#print axioms bijective194

theorem observed194 :
    (∀ a b, ∃! q, left194 (read194 q) = a ∧ right194 (read194 q) = b) ∧
    (∃ q, left194 (read194 q) = 1 ∧ right194 (read194 q) ≠ 1) ∧
    (∃ q, left194 (read194 q) ≠ 1 ∧ right194 (read194 q) = 1) := by
  obtain ⟨_,_,_,_,_,⟨a,ha⟩,⟨b,hb⟩⟩ := independent194
  refine ⟨?_,⟨symmetry194 a,ha⟩,⟨symmetry194 b,hb⟩⟩
  intro x y
  exact ⟨symmetry194 (x,y),⟨rfl,rfl⟩,fun _ p => bijective194.1 (Prod.ext p.1 p.2)⟩
#print axioms observed194
theorem nonrigid194 : ¬ probe181 diagram194 := by
  intro test
  obtain ⟨q,_,h⟩ := observed194.2.1
  have e : q = 1 := (rigid181 test).elim _ _
  rw [e] at h
  exact h rfl
#print axioms nonrigid194
local notation "J₀" => (⊥ : GrothendieckTopology Site193)

def sample194 : AdmissibleOnly J₀ Cat.{0,0} :=
  ⟨diagram194,admitted194⟩
#print axioms sample194

def extension194 := directExtension J₀ Cat.{0,0} catComplete sample194
#print axioms extension194


theorem sampleCore194 {n : ℕ} (x : DependentOriginationEtaV158.Bracket 0 n) :
    (core176 (((observe (path159 (J := sites193) catComplete step193 x (Nat.zero_le n))).app
      extension194).hom)).Nonempty := by
  let V := (InducedBicategory.forget (F := fun x : Subtype
    (fun D : Pseudofunctor (Index Site193) Cat.{0,0} => admissible D J₀) => x.val)).toPseudofunctor
  let p := path159 (J := sites193) catComplete step193 x (Nat.zero_le n)
  have hp : invertible180 p := path180 (J := sites193) catComplete step193 (Nat.zero_le n) x
  have hi : invertible180 (((observe p).app extension194).hom) := by
    obtain ⟨e,he⟩ := hp
    exact ⟨carry V (atObject (postEquiv e (restriction J₀ Cat.{0,0})) extension194),
      by rw [← he,DependentOriginationEtaV57.carryHom]; rfl⟩
  apply core193 _ hi
  intro bad
  apply nonrigid194
  change probe181 (((restriction J₀ Cat.{0,0}).obj
    ((trSite catComplete (prefix158 (site158 (J := sites193) step193) 0 n (Nat.zero_le n))).obj extension194)).val) at bad
  rw [composite193] at bad
  let e := carry V (carry (restriction J₀ Cat.{0,0}) (atObject (transferUnit J₀ Cat.{0,0} catComplete) extension194))
  let t := carry V (recoverContext J₀ Cat.{0,0} (supply J₀ Cat.{0,0} catComplete) sample194)
  exact reverse193 (chain (flip193 t) e) bad
#print axioms sampleCore194

theorem coexist194 {n : ℕ} (x : DependentOriginationEtaV158.Bracket 0 n) :
    (core176 (((observe (path159 (J := sites193) catComplete step193 x (Nat.zero_le n))).app
      extension194).hom)).Nonempty ∧
    flat190 (J := sites193) catComplete step193 0 n :=
  ⟨sampleCore194 x,flat193 (J := sites193) catComplete step193
    (bottom193 (K := fun _ => Site193) step193 (i := 0) (j := n))⟩
#print axioms coexist194
end Real

end
end KUOS.Architecture.DependentOriginationEtaV194
