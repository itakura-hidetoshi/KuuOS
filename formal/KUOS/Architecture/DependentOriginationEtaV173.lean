import KUOS.Architecture.DependentOriginationEtaV172
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Naturality, compact approximation, joint charts, cyclic sensing and recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV173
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

section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

def reached173 : ℕ → X → Prop
  | 0, x => ∀ u : p.app x ≅ p.app x,
      (∀ f : x ⟶ x, F.map f ◁ u.hom ≫ (p.naturality f).hom =
        (p.naturality f).hom ≫ u.hom ▷ G.map f) → u.hom = 𝟙 _
  | n+1, x => reached173 n x ∨
      ∀ u : p.app x ≅ p.app x,
      (∀ y, reached173 n y → ∀ f : y ⟶ x, F.map f ◁ u.hom = 𝟙 _) →
      (∀ y, reached173 n y → ∀ f : x ⟶ y, u.hom ▷ G.map f = 𝟙 _) → u.hom = 𝟙 _
#print axioms reached173

def covers173 := ∀ x, ∃ n, reached173 p n x
#print axioms covers173

theorem propagate173 (w : p ≅ p) (n : ℕ) (x : X) (hx : reached173 p n x) :
    w.hom.as.app x = 𝟙 _ := by
  let u (y : X) : p.app y ≅ p.app y :=
    { hom := w.hom.as.app y
      inv := w.inv.as.app y
      hom_inv_id := congrArg (fun m => m.as.app y) w.hom_inv_id
      inv_hom_id := congrArg (fun m => m.as.app y) w.inv_hom_id }
  induction n generalizing x with
  | zero =>
    rw [reached173] at hx
    exact hx (u x) (fun f => w.hom.as.naturality f)
  | succ n ih =>
    rw [reached173] at hx
    rcases hx with old|test
    · exact ih x old
    apply test (u x)
    · intro y hy f
      apply (cancel_mono (p.naturality f).hom).mp
      change F.map f ◁ w.hom.as.app x ≫ _ = _
      rw [w.hom.as.naturality f,ih y hy,Bicategory.id_whiskerRight,Category.comp_id,Category.id_comp]
    · intro y hy f
      apply (cancel_epi (p.naturality f).hom).mp
      change _ ≫ w.hom.as.app x ▷ G.map f = _
      rw [← w.hom.as.naturality f,ih y hy,Bicategory.whiskerLeft_id,Category.id_comp,Category.comp_id]
#print axioms propagate173

theorem force173 (cover : covers173 p) (w : p ≅ p) : w = Iso.refl p := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  obtain ⟨n,h⟩ := cover x
  exact propagate173 p w n x h
#print axioms force173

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




def resolved173 (h : i ≤ j) (r : Br i j) :=
  ∀ A : Extensions (J j) E, covers173 (((observe (path159 hc f r h)).app A).hom)
#print axioms resolved173

theorem root173 (h : i ≤ j) (r : Br i j) (hR : resolved173 hc f h r) :
    independent163 hc f h := by
  apply (oneRoot164 hc f h r).mp
  intro z _ A b
  let a := ((observe (path159 hc f r h)).app A).hom
  let w : a ≅ a :=
    { hom := ((restrictIso z).hom.as.app A).hom
      inv := ((restrictIso z).inv.as.app A).hom
      hom_inv_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).hom_inv_id
      inv_hom_id := congrArg (fun m => (m.as.app A).hom) (restrictIso z).inv_hom_id }
  obtain ⟨n,hn⟩ := hR A b
  exact propagate173 a w n b hn
#print axioms root173

theorem pentagon173 {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m)
    (good : resolved173 hc f h (.fork (.fork (.fork a b) c) d)) :
    let x := spin161 hc f h (.left (.top a b c) d)
    let y := spin161 hc f h (.top a (.fork b c) d)
    let z := spin161 hc f h (.right a (.top b c d))
    let u := spin161 hc f h (.top (.fork a b) c d)
    let v := spin161 hc f h (.top a b (.fork c d))
    let w := residue172 x y z u v
    w = Iso.refl _ := by
  intro x y z u v w
  have ind := root173 hc f h (.fork (.fork (.fork a b) c) d) good
  have atom {s t : Br i m} (e : Spin161 s t) :
      Route160 (move161 hc f h) s t (spin161 hc f h e) := .atom ⟨e,rfl⟩
  apply (residualLaw172 x y z u v).1.mp
  exact ind _ _ _ _ (.cat (atom (.top (.fork a b) c d)) (atom (.top a b (.fork c d))))
    (.cat (atom (.left (.top a b c) d)) (.cat (atom (.top a (.fork b c) d)) (atom (.right a (.top b c d)))))
#print axioms pentagon173

theorem universal173 (h : i ≤ j) (r : Br i j) (good : resolved173 hc f h r)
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
  have d := root173 hc f h r good
  have ok : invariant172 hc f h r (𝟙 _) := by
    intro x y s
    rw [(elementary165 hc f h r).mp ((oneRoot164 hc f h r).mpr d) x y s,
      Iso.refl_hom,Category.comp_id]
  exact universal172 hc f h r (𝟙 _) ok F
#print axioms universal173

theorem distinguish173 (h : i ≤ j) (r : Br i j) :
    ¬ independent163 hc f h ↔
    ∃ (x y : Br i j) (s : Spin161 x y),
      (defect165 hc f h r s).hom ≠ 𝟙 _ ∧
      (∀ {W : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
        (a : W ⟶ path159 hc f r h), invariant172 hc f h r a →
        a ≫ (defect165 hc f h r s).hom = a ≫ 𝟙 _) ∧
      (𝟙 _ ≫ (defect165 hc f h r s).hom ≠ 𝟙 _ ≫ 𝟙 _) := by
  classical
  rw [← oneRoot164 hc f h r,elementary165]
  constructor
  · intro bad
    push Not at bad
    obtain ⟨x,y,s,ne⟩ := bad
    have diff : (defect165 hc f h r s).hom ≠ 𝟙 _ := fun e => ne (Iso.ext e)
    refine ⟨x,y,s,diff,?_,?_⟩
    · intro W a inv
      rw [inv x y s,Category.comp_id]
    · simpa only [Category.id_comp] using diff
  · rintro ⟨x,y,s,diff,_⟩ all
    exact diff (congrArg Iso.hom (all x y s))
#print axioms distinguish173

end Sites

section Approximation
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)

abbrev Test173 := ℕ ⊕ (Σ T : D, (T ⟶ X 0) × (T ⟶ X 0))
#print axioms Test173

def check173 (e : X 0 ⟶ X 0) (w : e ⟶ 𝟙 (X 0)) : Test173 X → Prop
  | .inl n => ∃ b : X 0 ⟶ X n, Nonempty ((down169 X d (X 0) n).obj b ≅ e)
  | .inr ⟨_,a,b⟩ => inAll169 X d b →
      Function.Bijective (fun f : b ⟶ a ≫ e => f ≫ a ◁ w)
#print axioms check173

variable {K : Type v} [TopologicalSpace K] [CompactSpace K]
  (e : K → (X 0 ⟶ X 0)) (w : ∀ t, e t ⟶ 𝟙 (X 0))
  (closed : ∀ s, IsClosed {t | check173 X d (e t) (w t) s})
  (finite : ∀ S : Finset (Test173 X), ∃ t, ∀ s ∈ S, check173 X d (e t) (w t) s)
include closed finite

theorem select173 : ∃ t, inAll169 X d (e t) ∧ approximation172 X d (e t) (w t) := by
  classical
  let U : Test173 X → Set K := fun s => {t | check173 X d (e t) (w t) s}ᶜ
  have all : ∃ t, ∀ s, t ∉ U s := by
    by_contra bad
    push Not at bad
    have cover : Set.univ ⊆ ⋃ s, U s := fun t _ => Set.mem_iUnion.mpr (bad t)
    obtain ⟨S,hS⟩ := isCompact_univ.elim_finite_subcover U (fun s => (closed s).isOpen_compl) cover
    obtain ⟨t,ht⟩ := finite S
    obtain ⟨s,hs⟩ := Set.mem_iUnion.mp (hS (Set.mem_univ t))
    obtain ⟨m,h⟩ := Set.mem_iUnion.mp hs
    exact h (ht s m)
  obtain ⟨t,ht⟩ := all
  have good (s : Test173 X) : check173 X d (e t) (w t) s := Classical.byContradiction (ht s)
  exact ⟨t,fun n => good (.inl n),fun T a b => good (.inr ⟨T,a,b⟩)⟩
#print axioms select173

variable [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem represent173
    (split : ∀ p : X 0 ⟶ X 0, Nonempty (p ≫ p ≅ p) →
      ∃ (L : D) (j : L ⟶ X 0) (k : X 0 ⟶ L), Nonempty (j ≫ k ≅ 𝟙 L) ∧ Nonempty (k ≫ j ≅ p)) :
    ∃ (L : D) (P : View166 X d L), ∀ T, (cone167 X d P T).IsEquivalence := by
  obtain ⟨t,h,b⟩ := select173 X d e w closed finite
  exact apex172 X d (e t) (w t) h b split
#print axioms represent173

end Approximation

section Joint
variable {K R : Type} [TopologicalSpace K] [CompactSpace K] [TopologicalSpace R]
  (f : K → R) (onto : Function.Surjective f) (ct : Continuous f)
include onto ct

theorem compact173 : CompactSpace R := by
  have h (r : R) : ∃ (_a _b : Unit) (z : K), f z = r := ⟨(),(),onto r⟩
  exact ⟨cover172 (K := fun _ _ : Unit => K) (fun _ _ => f) h
    (fun _ _ => ct) Set.univ (fun _ _ => isClosed_univ)⟩
#print axioms compact173

theorem descend173 [T2Space R] {U : Type} [TopologicalSpace U]
    (g : R → U) (h : Continuous (g ∘ f)) : Continuous g := by
  have p (r : R) : ∃ (_a _b : Unit) (z : K), f z = r := ⟨(),(),onto r⟩
  exact patch172 (K := fun _ _ : Unit => K) (fun _ _ => f) p
    (fun _ _ => ct) g (fun _ _ => h)
#print axioms descend173

end Joint

section Five
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

variable {U : Type} [TopologicalSpace U] [T2Space U]
  (readout : ∀ n (Z : B n), (Y.obj n ⟶ Z) → U)
  {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem joint173 [∀ n, MetricSpace (Raw171 H p q n)]
    [∀ n, TopologicalSpace (Local161 H p q n)] [∀ n, T2Space (Local161 H p q n)]
    {K : ℕ → Type} [∀ n, TopologicalSpace (K n)] [∀ n, CompactSpace (K n)]
    (S : ∀ n, Set (K n)) (cl : ∀ n, IsClosed (S n))
    (chart : ∀ n, S n → Raw171 H p q n) (onto : ∀ n, Function.Surjective (chart n))
    (ct : ∀ n, Continuous (chart n)) (sep : ∀ n Z, Function.Injective (readout n Z))
    (l : ∀ n, Continuous (fun t => (chart n t).1))
    (r : ∀ n, Continuous (fun t => (chart n t).2.1))
    (b : ∀ n, Continuous (tests171 H p q readout n ∘ chart n))
    (c : ∀ n, Continuous (images171 H p q readout n ∘ chart n)) :
    letI : ∀ n, MetricSpace (Edge168 H p q n) := fun n =>
      MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
    (∃ D : (ℕ → Bool) → Compatible170 H p q,
      Continuous D ∧ Function.Surjective (D ∘ code166 i)) ↔ ¬ retainsFork p q := by
  haveI : ∀ n, CompactSpace (S n) := fun n => isCompact_iff_compactSpace.mp (cl n).isCompact
  haveI comp : ∀ n, CompactSpace (Raw171 H p q n) :=
    fun n => compact173 (chart n) (onto n) (ct n)
  refine @decode171 B _ H Y p q U readout C _ X G i _ _ _ comp _ _ sep ?_ ?_ ?_ ?_
  · exact fun n => descend173 (chart n) (onto n) (ct n) (fun x => x.1) (l n)
  · exact fun n => descend173 (chart n) (onto n) (ct n) (fun x => x.2.1) (r n)
  · exact fun n => descend173 (chart n) (onto n) (ct n) (tests171 H p q readout n) (b n)
  · exact fun n => descend173 (chart n) (onto n) (ct n) (images171 H p q readout n) (c n)
#print axioms joint173

end Five

section Learning
variable {I Ω : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (prior : Finset I → ℕ)
  (noise : Ω → ℕ → Finset I → ℕ) (seed : Finset I)



variable {k : ℕ} (rank : Finset I → Fin k)

def scan173 (n : ℕ) (A : Finset I) := decide (n % k = (rank A).val)
#print axioms scan173

def stamp173 (A : Finset I) : ℕ → ℕ
  | 0 => 0
  | n+1 => if scan173 rank n A then n+1 else stamp173 A n
#print axioms stamp173

omit [DecidableEq I] in
theorem stampBound173 (A : Finset I) (n : ℕ) :
    stamp173 rank A n ≤ n ∧ n+1-k ≤ stamp173 rank A n ∧
      (stamp173 rank A n = 0 → n ≤ (rank A).val) ∧
      (stamp173 rank A n ≠ 0 → (stamp173 rank A n - 1) % k = (rank A).val) := by
  have hr := (rank A).isLt
  induction n with
  | zero => rw [stamp173]; omega
  | succ n ih =>
    rw [stamp173,scan173]
    split
    · rename_i h
      have e := of_decide_eq_true h
      simp only [Nat.add_sub_cancel]
      omega
    · rename_i h
      have ne : n % k ≠ (rank A).val := fun e => h (decide_eq_true e)
      have less : stamp173 rank A n = 0 → n+1 ≤ (rank A).val := by
        intro z
        have h₁ := ih.2.2.1 z
        rw [Nat.mod_eq_of_lt (by omega : n < k)] at ne
        omega
      by_cases z : stamp173 rank A n = 0
      · have := less z
        omega
      have e := ih.2.2.2 z
      have no : n ≠ stamp173 rank A n - 1 + k := by
        intro eq
        apply ne
        exact (congrArg (fun t => t % k) eq).trans ((Nat.add_mod_right _ _).trans e)
      omega
#print axioms stampBound173

variable (P : ℕ → ℕ) (mono : Monotone P) (zero : P 0 = 0)
  (first : ∀ A, Nat.dist (wire 0 A) (prior A) ≤ P 1)
  (drift : ∀ n A, Nat.dist (wire (n+1) A) (wire n A) + P (n+1) ≤ P (n+2))

def window173 (k n : ℕ) := ∑ j ∈ Finset.range k, P (n-j)
#print axioms window173

theorem slide173 (k n : ℕ) : window173 P k (n+1) + P (n+1-k) =
    window173 P k n + P (n+1) := by
  unfold window173
  have e := Finset.sum_range_succ' (fun j => P (n+1-j)) k
  rw [Finset.sum_range_succ] at e
  simpa only [Nat.add_sub_add_right,Nat.sub_zero] using e

include mono zero first drift
#print axioms slide173

omit [DecidableEq I] in
theorem stale173 (n : ℕ) (A : Finset I) :
    Nat.dist (wire n A) (memory172 wire prior (scan173 rank) n A) + P (n+1-k) ≤ P (n+1) := by
  have b := mono (stampBound173 rank A n).2.1
  apply le_trans (Nat.add_le_add_left b _)
  clear b
  induction n with
  | zero => rw [memory172,stamp173,zero,Nat.add_zero]; exact first A
  | succ n ih =>
    have d := drift n A
    rw [memory172,stamp173]
    split
    · exact d
    · change Nat.dist (wire (n+1) A) (memory172 wire prior (scan173 rank) n A) +
        P (stamp173 rank A n) ≤ P (n+2)
      unfold Nat.dist at d ih ⊢
      omega
#print axioms stale173

theorem cyclic173 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n)
    (ω : Ω) (N : ℕ) :
    let U := play171 pool (signal172 wire prior (scan173 rank)) prior noise seed ω
    U (N+1) ∈ pool N ∧
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N +
      4 * window173 P k N := by
  intro U
  let seen := scan173 rank
  let F := signal172 wire prior seen
  have step (n : ℕ) : U (n+1) ∈ pool n ∧
      3 * (U (n+1)).card + prediction171 F prior n (U (n+1)) ≤
      3 * (V (n+1)).card + prediction171 F prior n (V (n+1)) := by
    have h : (pool n).Nonempty := ⟨_,ok n⟩
    have best : U (n+1) ∈ pool n ∧ score171 F prior noise ω n (U (n+1)) ≤
        score171 F prior noise ω n (V (n+1)) := by
      dsimp only [U]
      rw [play171,dif_pos h]
      have e := (Finset.exists_min_image (pool n) (score171 F prior noise ω n) h).choose_spec
      exact ⟨e.1,e.2 _ (ok n)⟩
    unfold score171 at best
    exact ⟨best.1,by omega⟩
  have err (n : ℕ) (A : Finset I) :
      Nat.dist (wire n A) (prediction171 F prior n A) + P (n+1-k) ≤ P (n+1) := by
    have eq : prediction171 F prior n A = memory172 wire prior seen n A := by cases n <;> rfl
    rw [eq]
    exact stale173 wire prior rank P mono zero first drift n A
  refine ⟨(step N).1,?_⟩
  induction N with
  | zero => simp [total165,U,play171,window173,zero]
  | succ n ih =>
    have a := (step n).2
    have e := err n (U (n+1))
    have f := err n (V (n+1))
    have slide := slide173 P k n
    unfold Nat.dist at e f
    have b : (U (n+1) \ U n).card ≤ (U (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    have c := Finset.card_inter_add_card_sdiff (V (n+1)) (V n)
    have d : (V (n+1) ∩ V n).card ≤ (V n).card := Finset.card_le_card Finset.inter_subset_right
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ,balance165,balance165]
    omega
#print axioms cyclic173

theorem sublinear173 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n)
    (ω : Ω) (L c N : ℕ) (budget : P N ≤ L * Nat.sqrt N)
    (large : (c * (4 * (k*L)))^2 ≤ N) :
    let U := play171 pool (signal172 wire prior (scan173 rank)) prior noise seed ω
    c * (2 * total165 wire U N - (2 * seed.card + 3 * total165 wire V N)) ≤ N := by
  intro U
  have b := (cyclic173 pool wire prior noise seed rank P mono zero first drift V ok ω N).2
  have bound : window173 P k N ≤ k * (L * Nat.sqrt N) := by
    calc
      _ ≤ ∑ _j ∈ Finset.range k, L * Nat.sqrt N :=
        Finset.sum_le_sum fun j _ => le_trans (mono (Nat.sub_le N j)) budget
      _ = _ := by simp
  have lo : c * (4 * (k*L)) ≤ Nat.sqrt N := Nat.le_sqrt.mpr (by simpa [pow_two] using large)
  apply le_trans (b := c * (4 * (k * (L * Nat.sqrt N))))
  · apply Nat.mul_le_mul_left
    dsimp only [U]
    omega
  simp only [← Nat.mul_assoc] at lo ⊢
  exact le_trans (Nat.mul_le_mul_right _ lo) (Nat.sqrt_le N)
#print axioms sublinear173

end Learning

section Delivery
variable {I V : Type} [DecidableEq I]
  (m : ℕ → I → Option V) (fault : ℕ → Finset I) (lag : ℕ → ℕ) (src dst : ℕ → I)
  (v : V)



variable {k : ℕ} (D : ℕ) (base : I) (q : Fin k → I)
    (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst)
    (clock : ∀ t, (src t,dst t) = repeat172 D base q q t)
    (delay : ∀ t, lag t ≤ D)

def alive173 (n : ℕ) := ∃ j, m (n*(k*k)) (q j) = some v ∧
    ∀ t, n*(k*k) ≤ t → t < D+(n+1)*(k*k) → q j ∉ fault t

include init law clock delay
#print axioms alive173

theorem round173 (n : ℕ) (live : alive173 m fault v D q n) (i : Fin k) :
    ∃ t, D+n*(k*k) ≤ t ∧ t < D+(n+1)*(k*k) ∧
      dst t = q i ∧ m (t+1) (q i) = some v := by
  obtain ⟨j,copy,clean⟩ := live
  let t := slot171 (D+n*(k*k)) i j
  have lo : D+n*(k*k) ≤ t := Nat.le_add_right _ _
  have hi : t < D+(n+1)*(k*k) := by
    rw [Nat.succ_mul,← Nat.add_assoc]
    exact Nat.add_lt_add_left (finProdFinEquiv (i,j)).isLt _
  have e : (src t,dst t) = (q j,q i) := (clock t).trans (tick172 D base q q n i j)
  have hs : src t = q j := congrArg Prod.fst e
  have hd : dst t = q i := congrArg Prod.snd e
  have send : inFlight169 m lag src t = some v := by
    rw [inFlight169,hs]
    have a := delay t
    exact persist171 m fault lag src dst v init law _ _ _ (by omega) copy
      (fun u hu h => clean u hu (by omega))
  refine ⟨t,lo,hi,hd,?_⟩
  rw [law,send,hd]
  exact Function.update_self _ _ _
#print axioms round173

variable (short : D ≤ k*k) (copies : ∀ j, m 0 (q j) = some v)
    (budget : ∀ n : ℕ, (Finset.univ.filter (fun j =>
      q j ∈ (Finset.Ico ((n-2)*(k*k)) (D+(n+1)*(k*k))).biUnion fault)).card < k)

include short copies budget

theorem bootstrap173 (n : ℕ) : alive173 m fault v D q n := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    obtain ⟨j,hj⟩ : ∃ j, q j ∉ (Finset.Ico ((n-2)*(k*k)) (D+(n+1)*(k*k))).biUnion fault := by
      by_contra bad
      push Not at bad
      have b := budget n
      rw [Finset.filter_true_of_mem (fun j _ => bad j),Finset.card_univ,Fintype.card_fin] at b
      omega
    have clearAt (t : ℕ) (lo : (n-2)*(k*k) ≤ t) (hi : t < D+(n+1)*(k*k)) : q j ∉ fault t :=
      fun e => hj (Finset.mem_biUnion.mpr ⟨t,Finset.mem_Ico.mpr ⟨lo,hi⟩,e⟩)
    have low : (n-2)*(k*k) ≤ n*(k*k) := Nat.mul_le_mul_right _ (Nat.sub_le _ _)
    have high : n*(k*k) ≤ D+(n+1)*(k*k) := by rw [Nat.succ_mul]; omega
    refine ⟨j,?_,fun t h => clearAt t (le_trans low h)⟩
    by_cases early : n < 2
    · have z : n-2 = 0 := by omega
      rw [z,Nat.zero_mul] at clearAt
      exact persist171 m fault lag src dst v init law _ 0 _ (Nat.zero_le _) (copies j)
        (fun t ht he => clearAt t ht (by omega))
    obtain ⟨t,lo,hi,_,a⟩ := round173 m fault lag src dst v D base q init law clock delay
      (n-2) (ih (n-2) (by omega)) j
    have e : n*(k*k) = (n-2+1)*(k*k) + k*k := by
      rw [← Nat.succ_mul,show (n-2+1).succ = n by omega]
    exact persist171 m fault lag src dst v init law _ _ _ (by omega) a
      (fun s hs he => clearAt s (by omega) (by omega))
#print axioms bootstrap173

theorem recovery173 (N : ℕ)
    (sparse : ((Finset.range (D+N*(k*k))).filter
      (fun t => ¬ Disjoint (fault t) (Finset.univ.image q))).card < N) :
    (∀ n (i : Fin k), ∃ t, D+n*(k*k) ≤ t ∧ t < D+(n+1)*(k*k) ∧
      dst t = q i ∧ m (t+1) (q i) = some v) ∧
    (∃ n < N, ∀ i, m (D+(n+1)*(k*k)) (q i) = some v) := by
  have live := bootstrap173 m fault lag src dst v D base q init law clock delay short copies budget
  exact ⟨recurrent172 m fault lag src dst v D base q q init law clock delay live,
    stop172 m fault lag src dst v D base q q init law clock delay live N sparse⟩
#print axioms recovery173

end Delivery

section Reports
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
    {k : ℕ} (q : Fin k → I) (report : ℕ → Fin k → ℕ × Option V)

def ready173 (n : ℕ) := decide (∀ i, report n i = (n,some v))
#print axioms ready173

theorem detect173 (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i)) (n : ℕ) :
    ready173 v report n = true ↔
      (∀ i, (report n i).1 = n) ∧ ∀ i, m n (q i) = some v := by
  rw [ready173,decide_eq_true_eq]
  constructor
  · intro h
    constructor
    · intro i
      rw [h i]
    · intro i
      have e := valid n i
      rw [h i] at e
      exact e.symm
  · rintro ⟨fresh,ok⟩ i
    exact Prod.ext (fresh i) ((valid n i).trans (by rw [fresh i,ok i]))
#print axioms detect173

theorem restart173 (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i))
    (n : ℕ) (i : Fin k) (lost : m n (q i) ≠ some v) : ready173 v report n = false := by
  cases h : ready173 v report n with
  | false => rfl
  | true => exact False.elim (lost (((detect173 m v q report valid n).mp h).2 i))
#print axioms restart173

end Reports
end
end KUOS.Architecture.DependentOriginationEtaV173
