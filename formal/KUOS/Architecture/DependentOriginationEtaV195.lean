import Mathlib.CategoryTheory.SingleObj
import Mathlib.CategoryTheory.Bicategory.Yoneda
import KUOS.Architecture.DependentOriginationEtaV194

/-! Descent of scalar detection along noninvertible charts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV195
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
open KUOS.Architecture.DependentOriginationEtaV194
open KUOS.Architecture.DependentOriginationEtaV116 (Basis stackTest walk)
open KUOS.Architecture.DependentOriginationEtaV115 (point)
open KUOS.Architecture.DependentOriginationEtaV52 (repElement)
open KUOS.Architecture.DependentOriginationEtaV4 (repCatIso)
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV51
section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

def charts195 (T : GrothendieckTopology L) : Prop :=
  ∀ x : L, ∃ (I : Type u) (D : I → L) (g : ∀ i, D i ⟶ x),
    Sieve.generate (Presieve.ofArrows D g) ∈ T x ∧
    ∀ i, admissible (rep (op (op (D i)))) T
#print axioms charts195

theorem local195 (Y : AdmissibleOnly T E) (x : Index L)
    {I : Type u} {D : I → L} (g : ∀ i, D i ⟶ x.as.unop.unop)
    (cov : Sieve.generate (Presieve.ofArrows D g) ∈ T x.as.unop.unop)
    (b : 𝟙 (Y.val.obj x) ⟶ 𝟙 (Y.val.obj x))
    (obs : ∀ i, Y.val.map (g i).op.op.toLoc ◁ b = 𝟙 _) : b = 𝟙 _ := by
  let F := targetLegs Y.val (Y.val.obj x)
  letI : F.IsStack T := Y.property _
  have h := F.isStackFor' _ cov
  rw [F.IsStackFor_generate_iff,F.isStackFor_ofArrows_iff] at h
  letI : (F.toDescentData g).IsEquivalence := h
  apply (F.toDescentData g).map_injective
  rw [(F.toDescentData g).map_id]
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  exact obs i
#print axioms local195

def family195 (d : Change J T E) : Prop :=
  ∀ (Y : AdmissibleOnly T E) (x : Index K),
    ∃ (I : Type u) (D : I → L) (g : ∀ i, D i ⟶ (d.val.obj x).as.unop.unop),
    Sieve.generate (Presieve.ofArrows D g) ∈ T (d.val.obj x).as.unop.unop ∧
    ∀ i, ∃ (X : AdmissibleOnly T E) (f : X ⟶ Y)
      (a : Y.val.obj ⟨op (op (D i))⟩ ⟶ X.val.obj (d.val.obj x)),
      (∀ j : Index K, Subsingleton (𝟙 (X.val.obj (d.val.obj j)) ⟶ 𝟙 (X.val.obj (d.val.obj j)))) ∧
      Nonempty (a ≫ f.hom.app (d.val.obj x) ≅ Y.val.map (g i).op.op.toLoc)
#print axioms family195

theorem factor195 {A B C : E} (a : A ⟶ B) (f : B ⟶ C) (p : A ⟶ C)
    (e : a ≫ f ≅ p) (b : 𝟙 C ⟶ 𝟙 C) (h : f ◁ b = 𝟙 _) : p ◁ b = 𝟙 _ := by
  have k : (a ≫ f) ◁ b = 𝟙 _ := by
    rw [Bicategory.comp_whiskerLeft,h]
    simp
  have n := Bicategory.whisker_exchange e.hom b
  rw [k,Category.id_comp] at n
  exact (cancel_epi (e.hom ▷ 𝟙 C)).mp (n.symm.trans (Category.comp_id _).symm)
#print axioms factor195

theorem derive195 (d : Change J T E) (h : family195 d) : detect194 d := by
  intro Y x b test
  obtain ⟨I,D,g,cov,lift⟩ := h Y x
  apply local195 Y (d.val.obj x) g cov b
  intro i
  obtain ⟨X,f,a,rigid,⟨e⟩⟩ := lift i
  exact factor195 a _ _ e b (test X f rigid)
#print axioms derive195

theorem cover195 (d : Change J T Cat.{u,u}) (h : charts195 T) : detect194 d := by
  intro Y x b test
  obtain ⟨I,D,g,cov,ok⟩ := h (d.val.obj x).as.unop.unop
  apply local195 Y (d.val.obj x) g cov b
  intro m
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let i := op (op (D m))
  let X : AdmissibleOnly T Cat.{u,u} := ⟨rep i,ok m⟩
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
  let f : X ⟶ Y := InducedBicategory.mkHom (repElement i Y.val y)
  exact congrArg (fun t => t.toNatTrans.app (Discrete.mk (g m).op.op)) (test X f rigid)
#print axioms cover195

theorem root195 (r : Basis T) : admissible (rep (op (op r.root))) T := by
  intro Z
  apply (stackTest r _).mpr
  intro x
  let i := op (op r.root)
  let f := (rep i).map (r.leg x).op.op.toLoc
  let v : (rep i).obj ⟨op (op x)⟩ ⟶ (rep i).obj ⟨i⟩ :=
    ((Functor.const _).obj (Discrete.mk (𝟙 i))).toCatHom
  have uniq (y : L) (a b : i ⟶ op (op y)) : a = b := by
    have e := (r.unique y a.unop.unop).trans (r.unique y b.unop.unop).symm
    exact congrArg (fun h : r.root ⟶ y => h.op.op) e
  let e := Bicategory.Equivalence.mkOfAdjointifyCounit (f := f) (g := v)
    (repCatIso (fun _ => congrArg Discrete.mk (uniq r.root _ _)))
    (repCatIso (fun _ => congrArg Discrete.mk (uniq x _ _)))
  exact (densityPre e Z).isEquivalence_functor
#print axioms root195

theorem basis195 (r : Basis T) : charts195 T := by
  intro x
  refine ⟨ULift.{u} Unit,fun _ => r.root,fun _ => r.leg x,?_,fun _ => root195 r⟩
  apply T.superset_covering _ (r.covers x)
  rw [Sieve.generate_le_iff]
  rintro y f ⟨i⟩
  exact Sieve.le_generate _ _ _ (Presieve.ofArrows.mk (ULift.up ()))
#print axioms basis195
end Sites
section Core
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

theorem kernel195 (x : X) : x ∈ core176 p ↔
    ∃ u : p.app x ≅ p.app x, u.hom ≠ 𝟙 _ ∧
      (∀ f : x ⟶ x, F.map f ◁ u.hom ≫ (p.naturality f).hom =
        (p.naturality f).hom ≫ u.hom ▷ G.map f) ∧
      (∀ y, y ∉ core176 p → ∀ f : y ⟶ x, F.map f ◁ u.hom = 𝟙 _) ∧
      (∀ y, y ∉ core176 p → ∀ f : x ⟶ y, u.hom ▷ G.map f = 𝟙 _) := by
  classical
  constructor
  · intro h
    obtain ⟨u,ne,nat,no⟩ := greatest176 p x h
    exact ⟨u,ne,nat,fun y hy f => Classical.byContradiction fun bad => no ⟨y,hy,.inl ⟨f,bad⟩⟩,
      fun y hy f => Classical.byContradiction fun bad => no ⟨y,hy,.inr ⟨f,bad⟩⟩⟩
  rintro ⟨u,ne,nat,left,right⟩
  refine ⟨insert x (core176 p),?_,Set.mem_insert _ _⟩
  intro z hz
  rcases Set.mem_insert_iff.mp hz with rfl | h
  · refine ⟨u,ne,nat,?_⟩
    rintro ⟨y,hy,⟨f,bad⟩|⟨f,bad⟩⟩
    · exact bad (left y (fun m => hy (Set.mem_insert_of_mem _ m)) f)
    · exact bad (right y (fun m => hy (Set.mem_insert_of_mem _ m)) f)
  · obtain ⟨v,n,k,no⟩ := greatest176 p z h
    refine ⟨v,n,k,?_⟩
    rintro ⟨y,hy,hit⟩
    exact no ⟨y,fun m => hy (Set.mem_insert_of_mem _ m),hit⟩
#print axioms kernel195
end Core

section Limits
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

theorem noPair195 (d : Change J T E) (h : detect194 d)
    {A B : Type v} [Nontrivial A] [Nonempty B]
    (p : CategoryTheory.Aut (𝟙 (pull J T E d.val d.property)) → A × B) :
    ¬ Function.Surjective p := by
  have rigid := rigid181 (pull194 d h)
  intro sur
  obtain ⟨a,b,n⟩ := exists_pair_ne A
  obtain ⟨c⟩ := ‹Nonempty B›
  obtain ⟨x,hx⟩ := sur (a,c)
  obtain ⟨y,hy⟩ := sur (b,c)
  exact n (congrArg Prod.fst (hx.symm.trans ((congrArg p (rigid.elim x y)).trans hy)))
#print axioms noPair195
end Limits

section Arbitrary

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
  (hi : ∀ n, charts195 (J n))
  {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
include hi
theorem automatic195 : enough194 f i j := by
  intro s t lo up e
  exact cover195 _ (hi t)
#print axioms automatic195

theorem arbitrary195 : flat190 hc f i j ∧ pent188 hc f i j ∧
    (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) :=
  ⟨flat194 hc f (automatic195 f hi),pent194 hc f (automatic195 f hi)⟩
#print axioms arbitrary195

variable (h : i ≤ j) (r : Br i j)
include r in
theorem general195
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
  exact universal190 hc f h r (flat194 hc f (automatic195 f hi)) F
#print axioms general195
end Arbitrary

theorem missing195 : ¬ admissible (rep (op (op true))) point := by
  intro h
  let R := rep (op (op true))
  let Z := R.obj ⟨op (op false)⟩
  let F := targetLegs R Z
  let H := (F.map (walk.leg true).op.toLoc).toFunctor
  letI : H.IsEquivalence := (stackTest walk F).mp (h Z) true
  let f : R.obj ⟨op (op true)⟩ ⟶ Z := H.asEquivalence.inverse.obj (𝟙 Z)
  let t : Discrete (op (op true) ⟶ op (op false)) :=
    f.toFunctor.obj (Discrete.mk (𝟙 (op (op true))))
  exact (by decide : ¬ true ≤ false) (leOfHom t.as.unop.unop)
#print axioms missing195

theorem obstruction195 :
    ¬ ∃ p : CategoryTheory.Aut (𝟙 (pull point point Cat.{0,0}
      (stay point Cat.{0,0}).val (stay point Cat.{0,0}).property)) → Two194 × Three194,
      Function.Surjective p := by
  rintro ⟨p,h⟩
  exact noPair195 _ (cover195 (stay point Cat.{0,0}) (basis195 walk)) p h
#print axioms obstruction195

theorem walk195 (f : ∀ _ : ℕ, Change point point Cat.{0,0}) (i j : ℕ) :
    (¬ IsIso (DependentOriginationEtaV116.low true)) ∧
    flat190 (J := fun _ => point) catComplete f i j ∧
    pent188 (J := fun _ => point) catComplete f i j := by
  have h := arbitrary195 (J := fun _ => point) catComplete f (fun _ => basis195 walk)
    (i := i) (j := j)
  refine ⟨?_,h.1,h.2.1⟩
  intro k
  letI := k
  exact (by decide : ¬ true ≤ false) (leOfHom (inv (DependentOriginationEtaV116.low true)))
#print axioms walk195

end
end KUOS.Architecture.DependentOriginationEtaV195
