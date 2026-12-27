import KUOS.Architecture.DependentOriginationEtaV175
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Generator paths, persistent blind sets, factorization and asynchronous renewal.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV176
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
section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)


open scoped Classical


def link176 (y x : X) :=
  (∃ f : y ⟶ x, Function.Injective (fun z : p.app x ⟶ p.app x => F.map f ◁ z)) ∨
  (∃ f : x ⟶ y, Function.Injective (fun z : p.app x ⟶ p.app x => z ▷ G.map f))
#print axioms link176

def generated176 :=
  ∀ x, ∃ a, reached173 p 0 a ∧ Relation.ReflTransGen (link176 p) a x
#print axioms generated176

theorem hit176 {x y : X} (l : link176 p y x) (u : p.app x ≅ p.app x)
    (ne : u.hom ≠ 𝟙 _) : detects175 p {y} x u := by
  refine ⟨y,rfl,?_⟩
  rcases l with ⟨f,h⟩|⟨f,h⟩
  · refine Or.inl ⟨f,fun e => ne (h ?_)⟩
    change F.map f ◁ u.hom = F.map f ◁ 𝟙 (p.app x)
    rw [e,Bicategory.whiskerLeft_id]
  · refine Or.inr ⟨f,fun e => ne (h ?_)⟩
    change u.hom ▷ G.map f = 𝟙 (p.app x) ▷ G.map f
    rw [e,Bicategory.id_whiskerRight]
#print axioms hit176

theorem crossing176 (S : Set X) {a x : X} (path : Relation.ReflTransGen (link176 p) a x)
    (outside : a ∉ S) (inside : x ∈ S) : ∃ b ∈ S, ∃ c ∉ S, link176 p c b := by
  induction path with
  | refl => exact False.elim (outside inside)
  | @tail y z _ e ih =>
    by_cases hy : y ∈ S
    · exact ih hy
    · exact ⟨z,inside,y,hy,e⟩
#print axioms crossing176

theorem finite176 (g : generated176 p) : finiteCut175 p := by
  intro S h
  obtain ⟨x,hx⟩ := h
  obtain ⟨a,seed,path⟩ := g x
  by_cases ha : a ∈ S
  · exact ⟨a,ha,Or.inl seed⟩
  obtain ⟨b,hb,c,hc,l⟩ := crossing176 p S path ha hx
  refine ⟨b,hb,Or.inr ⟨{c},?_,?_⟩⟩
  · simpa using hc
  · intro u ne
    simpa only [Finset.coe_singleton] using hit176 p l u ne
#print axioms finite176

theorem natural176 (finite : finiteCut175 p) : naturalCut175 p := by
  intro S h
  obtain ⟨x,hx,k⟩ := finite S h
  refine ⟨x,hx,?_⟩
  intro u ne nat
  rcases k with seed|⟨T,out,hit⟩
  · rw [reached173] at seed
    exact False.elim (ne (seed u nat))
  · obtain ⟨y,hy,d⟩ := hit u ne
    exact ⟨y,out y hy,d⟩
#print axioms natural176

def blind176 (S : Set X) :=
  ∀ x ∈ S, ∃ u : p.app x ≅ p.app x, u.hom ≠ 𝟙 _ ∧
    (∀ f : x ⟶ x, F.map f ◁ u.hom ≫ (p.naturality f).hom =
        (p.naturality f).hom ≫ u.hom ▷ G.map f) ∧ ¬ detects175 p Sᶜ x u
#print axioms blind176

def core176 : Set X := {x | ∃ S, blind176 p S ∧ x ∈ S}
#print axioms core176

theorem greatest176 : blind176 p (core176 p) := by
  rintro x ⟨S,h,hx⟩
  obtain ⟨u,ne,nat,no⟩ := h x hx
  refine ⟨u,ne,nat,?_⟩
  rintro ⟨y,hy,d⟩
  exact no ⟨y,fun m => hy ⟨S,h,m⟩,d⟩
#print axioms greatest176

theorem criterion176 : naturalCut175 p ↔ core176 p = ∅ := by
  constructor
  · intro cut
    apply Set.eq_empty_iff_forall_notMem.mpr
    intro a ha
    obtain ⟨x,hx,test⟩ := cut (core176 p) ⟨a,ha⟩
    obtain ⟨u,ne,nat,no⟩ := greatest176 p x hx
    exact no (test u ne nat)
  · intro empty S h
    by_contra fail
    have b : blind176 p S := by
      intro x hx
      by_contra notblind
      apply fail
      refine ⟨x,hx,?_⟩
      intro u ne nat
      by_contra no
      exact notblind ⟨u,ne,nat,no⟩
    obtain ⟨x,hx⟩ := h
    have hx' : x ∈ core176 p := ⟨S,b,hx⟩
    rw [empty] at hx'
    exact hx'
#print axioms criterion176

theorem anchor176 [Nonempty X] (cut : naturalCut175 p) :
    ∃ a, reached173 p 0 a := by
  obtain ⟨a,_,test⟩ := cut Set.univ Set.univ_nonempty
  refine ⟨a,?_⟩
  rw [reached173]
  intro u nat
  by_contra ne
  obtain ⟨y,hy,_⟩ := test u ne nat
  exact hy (Set.mem_univ y)
#print axioms anchor176

end Propagation
section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket







def generatedSite176 (h : i ≤ j) (r : Br i j) :=
  ∀ A : Extensions (J j) E, generated176 (((observe (path159 hc f r h)).app A).hom)
#print axioms generatedSite176

def clear176 (h : i ≤ j) (r : Br i j) :=
  ∀ A : Extensions (J j) E, core176 (((observe (path159 hc f r h)).app A).hom) = ∅
#print axioms clear176

theorem site176 (h : i ≤ j) (r : Br i j) (g : generatedSite176 hc f h r) :
    (∀ A : Extensions (J j) E, finiteCut175 (((observe (path159 hc f r h)).app A).hom)) ∧
    clear176 hc f h r ∧ resolved173 hc f h r ∧ ∀ A b, ∃ n, siteDepth175 hc f h r A b = some n := by
  have t := fun A => finite176 _ (g A)
  exact ⟨t,fun A => (criterion176 _).mp (natural176 _ (t A)),resolve175 hc f h r t⟩
#print axioms site176

theorem cut176 (h : i ≤ j) (r : Br i j) :
    cut175 hc f h r ↔ clear176 hc f h r :=
  ⟨fun c A => (criterion176 _).mp (c A),fun e A => (criterion176 _).mpr (e A)⟩
#print axioms cut176

theorem obstruction176 (h : i ≤ j) (r : Br i j) (bad : ¬ independent163 hc f h) :
    ∃ A : Extensions (J j) E, (core176 (((observe (path159 hc f r h)).app A).hom)).Nonempty := by
  by_contra no
  apply (obstruction175 hc f h r bad).2.1
  apply (cut176 hc f h r).mpr
  intro A
  exact Set.eq_empty_iff_forall_notMem.mpr (fun x hx => no ⟨A,x,hx⟩)
#print axioms obstruction176

theorem separate176 (h : i ≤ j) (r : Br i j)
    (ok : clear176 hc f h r)
    {Z : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
    (p q : path159 hc f r h ⟶ Z)
    (eq : ∀ {W : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
      (a : W ⟶ path159 hc f r h), invariant172 hc f h r a → a ≫ p = a ≫ q) :
    p = q := (separates172 hc f h r).mp (root175 hc f h r ((cut176 hc f h r).mpr ok)) p q eq
#print axioms separate176

theorem universal176 (h : i ≤ j) (r : Br i j) (good : clear176 hc f h r)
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
  exact universal175 hc f h r (Or.inr (Or.inr ((cut176 hc f h r).mpr good))) F
#print axioms universal176

end Sites

section Tower
variable {D : Type u} [Bicategory.{0,0} D] {L M : D}

def test176 (j : L ⟶ M) : (L ⟶ L) ⥤ (L ⟶ M) where
  obj a := a ≫ j
  map f := f ▷ j
  map_id _ := by simp
  map_comp _ _ := by simp
#print axioms test176

variable (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]
  (e : X 0 ⟶ X 0) (w : e ⟶ 𝟙 (X 0)) (j : L ⟶ X 0) (k : X 0 ⟶ L)
  [Functor.Full (test176 j)] [Functor.Faithful (test176 j)]
  (factor : k ≫ j ≅ e) (image : inAll169 X d e)
  (best : approximation172 X d e w) (inside : inAll169 X d j)
include factor image best inside

theorem split176 : Nonempty (j ≫ k ≅ 𝟙 L) := by
  haveI := invert172 X d e w image best j inside
  let z : (j ≫ k) ≫ j ≅ (𝟙 L) ≫ j :=
    (α_ j k j) ≪≫ Bicategory.whiskerLeftIso j factor ≪≫ asIso (j ◁ w) ≪≫
      (ρ_ j) ≪≫ (λ_ j).symm
  have t : (test176 j).obj (j ≫ k) ≅ (test176 j).obj (𝟙 L) := z
  exact ⟨(test176 j).preimageIso t⟩
#print axioms split176

theorem apex176 : ∃ P : View166 X d L, Nonempty (P.obj 0 ≅ j) ∧
    ∀ T, (cone167 X d P T).IsEquivalence := by
  obtain ⟨z⟩ := split176 X d e w j k factor image best inside
  have fixed (T : D) (a : T ⟶ X 0) (h : inAll169 X d a) : IsIso (a ◁ (factor.hom ≫ w)) := by
    haveI := invert172 X d e w image best a h
    rw [Bicategory.whiskerLeft_comp]
    infer_instance
  exact project171 X d j k z (factor.hom ≫ w) inside fixed
#print axioms apex176

end Tower

section Five
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

variable {U : Type} [TopologicalSpace U] [T2Space U]
  (readout : ∀ n (Z : B n), (Y.obj n ⟶ Z) → U)
  {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)



theorem lift176 (n : ℕ) [MetricSpace (Raw171 H p q n)]
    {K : Type} [TopologicalSpace K] (f : K → Raw171 H p q n)
    (ct : Continuous f) (sep : ∀ n Z, Function.Injective (readout n Z))
    (ok : ∀ x, tests171 H p q readout n (f x) = images171 H p q readout n (f x))
    (cov : ∀ e : Edge168 H p q n, ∃ x, f x = forget171 H p q n e) :
    letI : MetricSpace (Edge168 H p q n) :=
      MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
    ∃ g : K → Edge168 H p q n, Continuous g ∧ Function.Surjective g ∧
      ∀ x, forget171 H p q n (g x) = f x := by
  letI : MetricSpace (Edge168 H p q n) :=
    MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
  have hit (x : K) : f x ∈ Set.range (forget171 H p q n) := by
    rw [range171 H p q readout sep]
    exact ok x
  choose g h using (show ∀ x, ∃ e, forget171 H p q n e = f x from hit)
  have emb : Isometry (forget171 H p q n) := fun _ _ => rfl
  refine ⟨g,?_,?_,h⟩
  · apply emb.isEmbedding.isInducing.continuous_iff.mpr
    rwa [show forget171 H p q n ∘ g = f from funext h]
  · intro e
    obtain ⟨x,hx⟩ := cov e
    exact ⟨x,inject171 H p q n ((h x).trans hx)⟩
#print axioms lift176

theorem joint176 (n : ℕ) [MetricSpace (Raw171 H p q n)] [CompactSpace (Raw171 H p q n)]
    [Nonempty (Raw171 H p q n)] (sep : ∀ n Z, Function.Injective (readout n Z)) :
    letI : MetricSpace (Edge168 H p q n) :=
      MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
    ∃ f : Set.range (joint174 i) → Raw171 H p q n, Continuous f ∧ Function.Surjective f ∧
      let S := {x | tests171 H p q readout n (f x) = images171 H p q readout n (f x)}
      ∃ g : S → Edge168 H p q n, Continuous g ∧ Function.Surjective g ∧
        ∀ x, forget171 H p q n (g x) = f x.val := by
  obtain ⟨f,ct,h⟩ := raw175 H p q i n
  let S := {x | tests171 H p q readout n (f x) = images171 H p q readout n (f x)}
  refine ⟨f,ct,h,?_⟩
  apply lift176 H p q readout n (fun x : S => f x.val) (ct.comp continuous_subtype_val) sep
    (fun x => x.property)
  intro e
  obtain ⟨x,hx⟩ := h (forget171 H p q n e)
  have m : f x ∈ Set.range (forget171 H p q n) := ⟨e,hx.symm⟩
  rw [range171 H p q readout sep] at m
  exact ⟨⟨x,m⟩,hx⟩
#print axioms joint176

end Five

section Learning

def path176 (p : List (Finset ℕ) → Finset ℕ → ℕ) (N : ℕ) : ℕ → List (Finset ℕ) × ℕ
  | 0 => ([],0)
  | n+1 =>
    let z := path176 p N n
    let pool := (Finset.range (N+2)).erase z.2
    (pool :: z.1,p z.1 pool)
#print axioms path176

def cost176 (x : ℕ → ℕ) (N : ℕ) :=
  total165 (fun _ _ => 0) (fun t => ({x t} : Finset ℕ)) N
#print axioms cost176

theorem rates176 (x : ℕ → ℕ) (N : ℕ) :
    2*N ≤ cost176 x N ∧ cost176 x N ≤ 3*N ∧
    ((∀ t, x (t+1) ≠ x t) → cost176 x N = 3*N) ∧
    ((∀ t, x (t+1) = x t) → cost176 x N = 2*N) := by
  induction N with
  | zero => simp [cost176,total165]
  | succ n ih =>
    have step : cost176 x (n+1) = cost176 x n + (2 + (({x (n+1)} : Finset ℕ) \ {x n}).card) := by
      unfold cost176 total165
      rw [Finset.sum_range_succ,balance165]
      simp
    have small : (({x (n+1)} : Finset ℕ) \ {x n}).card ≤ 1 :=
      (Finset.card_le_card Finset.sdiff_subset).trans_eq (Finset.card_singleton _)
    refine ⟨by omega,by omega,?_,?_⟩
    · intro h
      have old := ih.2.2.1 h
      have m : (({x (n+1)} : Finset ℕ) \ {x n}) = {x (n+1)} := by
        ext z
        simp only [Finset.mem_sdiff,Finset.mem_singleton]
        exact ⟨And.left,fun e => ⟨e,fun he => h n (e.symm.trans he)⟩⟩
      rw [m,Finset.card_singleton] at step
      omega
    · intro h
      have old := ih.2.2.2 h
      rw [h n,Finset.sdiff_self,Finset.card_empty] at step
      omega
#print axioms rates176

theorem upper176 (x y : ℕ → ℕ) (N : ℕ) : 2 * cost176 x N ≤ 3 * cost176 y N := by
  have a := (rates176 x N).2.1
  have b := (rates176 y N).1
  omega
#print axioms upper176

variable (p : List (Finset ℕ) → Finset ℕ → ℕ)
    (legal : ∀ h (A : Finset ℕ), A.Nonempty → p h A ∈ A)
include legal

theorem avoid176 (N : ℕ) :
    let x := fun n => (path176 p N n).2
    cost176 x N = 3*N ∧ ∃ y, (∀ t < N, y ∈ (Finset.range (N+2)).erase (x t)) ∧
      cost176 (fun _ => y) N = 2*N := by
  intro x
  have move (n : ℕ) : x (n+1) ≠ x n := by
    let A := (Finset.range (N+2)).erase (x n)
    have h : A.Nonempty := by
      by_cases e : x n = 0
      · exact ⟨1,Finset.mem_erase.mpr ⟨by omega,Finset.mem_range.mpr (by omega)⟩⟩
      · exact ⟨0,Finset.mem_erase.mpr ⟨Ne.symm e,Finset.mem_range.mpr (by omega)⟩⟩
    have m : x (n+1) ∈ A := by
      unfold x
      rw [path176]
      exact legal _ A h
    exact (Finset.mem_erase.mp m).1
  refine ⟨(rates176 x N).2.2.1 move,?_⟩
  have outside : ¬ Finset.range (N+2) ⊆ (Finset.range N).image x := by
    intro h
    have z := (Finset.card_le_card h).trans Finset.card_image_le
    rw [Finset.card_range,Finset.card_range] at z
    omega
  obtain ⟨y,hy,ne⟩ := Finset.not_subset.mp outside
  refine ⟨y,?_,(rates176 (fun _ => y) N).2.2.2 (fun _ => rfl)⟩
  intro t ht
  exact Finset.mem_erase.mpr ⟨fun e => ne (Finset.mem_image.mpr
    ⟨t,Finset.mem_range.mpr ht,e.symm⟩),hy⟩
#print axioms avoid176

theorem lower176 (a b K : ℕ)
    (bound : ∀ N y, (∀ t < N, y ∈ (Finset.range (N+2)).erase (path176 p N t).2) →
      b * cost176 (fun n => (path176 p N n).2) N ≤ a * cost176 (fun _ => y) N + K) :
    3*b ≤ 2*a := by
  obtain ⟨u,y,ok,v⟩ := avoid176 p legal (K+1)
  have h := bound (K+1) y ok
  rw [u,v,← Nat.mul_assoc,← Nat.mul_assoc] at h
  by_contra bad
  have e := Nat.mul_le_mul_right (K+1) (show a*2+1 ≤ b*3 by omega)
  rw [Nat.add_mul,one_mul] at e
  omega
#print axioms lower176

omit legal in
theorem hidden176 (choose : List (Bool × ℕ) → Bool) (a b K : ℕ) (pos : 0 < b) :
    ∃ w : Finset Bool → ℕ, ∃ y : Bool,
      a * charge165 w ∅ {y} + K < b * charge165 w ∅ {choose []} := by
  let x := choose []
  let w := fun A : Finset Bool => if A = {x} then a*2+K+1 else 0
  refine ⟨w,!x,?_⟩
  have ne : ({!x} : Finset Bool) ≠ {x} := by cases x <;> decide
  change a * charge165 w ∅ {!x} + K < b * charge165 w ∅ {x}
  rw [balance165,balance165]
  have h := Nat.mul_le_mul_right (2+(a*2+K+1)) (show 1 ≤ b from pos)
  rw [one_mul] at h
  simp [w,ne]
  omega
#print axioms hidden176

end Learning
section Reports
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
    {k : ℕ} (q : Fin k → I) (report : ℕ → Fin k → ℕ × Option V)


variable (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i))
  (causal : ∀ t i, (report t i).1 ≤ t)
  (epoch : ℕ → ℕ)
  (invalidate : ∀ t i s, s ≤ t → m s (q i) = some v → m t (q i) ≠ some v → s < epoch t)
include valid

theorem report176 (t : ℕ) :
    barrier174 v report (epoch t) t = true ↔
      ∀ i, epoch t ≤ (report t i).1 ∧ m (report t i).1 (q i) = some v := by
  simp only [barrier174,decide_eq_true_eq,valid]
#print axioms report176

include causal invalidate in
theorem steady176 :
    (∃ N, ∀ t ≥ N, barrier174 v report (epoch t) t = true) ↔
    (∃ N, ∀ t ≥ N, ∀ i, m t (q i) = some v) ∧
    (∃ N, ∀ t ≥ N, ∀ i, epoch t ≤ (report t i).1) ∧
    (∃ N, ∀ t ≥ N, ∀ i, m (report t i).1 (q i) = some v) := by
  constructor
  · rintro ⟨N,h⟩
    have a := fun t ht => (report176 m v q report valid epoch t).mp (h t ht)
    exact ⟨⟨N,fun t ht => safeEpoch175 m v q report valid causal epoch invalidate t (h t ht)⟩,
      ⟨N,fun t ht i => (a t ht i).1⟩,⟨N,fun t ht i => (a t ht i).2⟩⟩
  · rintro ⟨_,⟨N,h⟩,⟨M,k'⟩⟩
    refine ⟨max N M,fun t ht => (report176 m v q report valid epoch t).mpr ?_⟩
    exact fun i => ⟨h t (by omega) i,k' t (by omega) i⟩
#print axioms steady176

include causal invalidate in
theorem advancing176 (advance : ∀ N, ∃ M, ∀ t ≥ M, N ≤ epoch t) :
    (∃ N, ∀ t ≥ N, barrier174 v report (epoch t) t = true) ↔
    (∃ N, ∀ t ≥ N, ∀ i, m t (q i) = some v) ∧
    (∃ N, ∀ t ≥ N, ∀ i, epoch t ≤ (report t i).1) := by
  rw [steady176 m v q report valid causal epoch invalidate]
  constructor
  · exact fun h => ⟨h.1,h.2.1⟩
  · rintro ⟨⟨N,h⟩,⟨M,f⟩⟩
    obtain ⟨L,l⟩ := advance N
    exact ⟨⟨N,h⟩,⟨M,f⟩,max L M,fun t ht i =>
      h _ (le_trans (l t (by omega)) (f t (by omega) i)) i⟩
#print axioms advancing176

include causal invalidate in
theorem restart176 (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v) :
    (∀ N, ∃ t ≥ N, barrier174 v report (epoch t) t = false ∧
      ∃ s > t, barrier174 v report (epoch s) s = true) ↔
    ∀ N, ∃ s ≥ N, ∀ i, epoch s ≤ (report s i).1 ∧ m (report s i).1 (q i) = some v := by
  constructor
  · intro N
    -- The forward implication uses the later successful report.
    intro n
    obtain ⟨t,ht,_,s,hs,yes⟩ := N n
    exact ⟨s,by omega,(report176 m v q report valid epoch s).mp yes⟩
  · intro h N
    obtain ⟨t,ht,i,bad⟩ := loss N
    obtain ⟨s,hs,ok⟩ := h (t+1)
    refine ⟨t,ht,?_,s,hs,(report176 m v q report valid epoch s).mpr ok⟩
    cases e : barrier174 v report (epoch t) t with
    | false => rfl
    | true => exact False.elim (bad (safeEpoch175 m v q report valid causal epoch invalidate t e i))
#print axioms restart176

omit valid in
theorem partition176 (i : Fin k) (B N : ℕ) (stuck : ∀ t ≥ N, (report t i).1 ≤ B)
    (advance : ∀ n, ∃ M, ∀ t ≥ M, n ≤ epoch t) :
    ∃ M, ∀ t ≥ M, barrier174 v report (epoch t) t = false := by
  obtain ⟨M,h⟩ := advance (B+1)
  refine ⟨max N M,?_⟩
  intro t ht
  rw [barrier174,decide_eq_false_iff_not]
  intro yes
  have a := h t (by omega)
  have b := stuck t (by omega)
  have c := (yes i).1
  omega
#print axioms partition176

end Reports
end
end KUOS.Architecture.DependentOriginationEtaV176
