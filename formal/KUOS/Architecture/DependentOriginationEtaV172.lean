import KUOS.Architecture.DependentOriginationEtaV171
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Fixed probes, image approximations, compact fibers, delayed observations and recurrent recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV172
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

section Boundary
universe a b
variable {C : Type a} [Category.{b} C] {A B M N L W : C}
  (x : A ≅ B) (y : B ≅ M) (z : M ≅ N) (u : A ≅ L) (v : L ≅ N)

def residue172 := (u ≪≫ v) ≪≫ (x ≪≫ y ≪≫ z).symm
#print axioms residue172

theorem generated172 (a : W ⟶ A) :
    (a ≫ (residue172 x y z u v).hom = a) ↔
      ∃! t : (W ⟶ B) × (W ⟶ M) × (W ⟶ N) × (W ⟶ L),
        a ≫ x.hom = t.1 ∧ t.1 ≫ y.hom = t.2.1 ∧ t.2.1 ≫ z.hom = t.2.2.1 ∧
        a ≫ u.hom = t.2.2.2 ∧ t.2.2.2 ≫ v.hom = t.2.2.1 := by
  have test : a ≫ (residue172 x y z u v).hom = a ↔
      a ≫ u.hom ≫ v.hom = a ≫ x.hom ≫ y.hom ≫ z.hom := by
    rw [← cancel_mono (x ≪≫ y ≪≫ z).hom]
    simp [residue172]
  rw [test]
  constructor
  · intro e
    refine ⟨(a ≫ x.hom,a ≫ x.hom ≫ y.hom,a ≫ x.hom ≫ y.hom ≫ z.hom,a ≫ u.hom),
      ⟨rfl,by simp,by simp,rfl,by simpa using e⟩,?_⟩
    rintro ⟨b,m,n,l⟩ ⟨hb,hm,hn,hl,_⟩
    dsimp only at hb hm hn hl
    subst b m n l
    simp
  · rintro ⟨⟨b,m,n,l⟩,⟨hb,hm,hn,hl,e⟩,_⟩
    dsimp only at hb hm hn hl e
    rw [← hl,← hn,← hm,← hb] at e
    simpa using e
#print axioms generated172

theorem residualLaw172 :
    (u ≪≫ v = x ≪≫ y ≪≫ z ↔ residue172 x y z u v = Iso.refl _) ∧
    (u.hom ≫ v.hom = (residue172 x y z u v).hom ≫ (x ≪≫ y ≪≫ z).hom) := by
  have t : (u ≪≫ v).hom = (residue172 x y z u v).hom ≫ (x ≪≫ y ≪≫ z).hom := by
    unfold residue172
    change _ = ((u ≪≫ v).hom ≫ (x ≪≫ y ≪≫ z).inv) ≫ (x ≪≫ y ≪≫ z).hom
    rw [Category.assoc,Iso.inv_hom_id,Category.comp_id]
  refine ⟨⟨?_,?_⟩,t⟩
  · intro h
    unfold residue172
    rw [h]
    apply Iso.ext
    simp
  · intro h
    rw [h,Iso.refl_hom,Category.id_comp] at t
    exact Iso.ext t
#print axioms residualLaw172

end Boundary

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket




theorem five172 {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m) :
    let x := spin161 hc f h (.left (.top a b c) d)
    let y := spin161 hc f h (.top a (.fork b c) d)
    let z := spin161 hc f h (.right a (.top b c d))
    let u := spin161 hc f h (.top (.fork a b) c d)
    let v := spin161 hc f h (.top a b (.fork c d))
    let w := residue172 x y z u v
    Epi (𝟙 (path159 hc f (.fork (.fork (.fork a b) c) d) h)) ∧
    (point163 hc f h (u ≪≫ v) (x ≪≫ y ≪≫ z) ↔ w = Iso.refl _) ∧
    (u.hom ≫ v.hom = w.hom ≫ (x ≪≫ y ≪≫ z).hom) := by
  intro x y z u v w
  have t := residualLaw172 x y z u v
  exact ⟨inferInstance,(detect163 hc f h _ _).trans t.1,t.2⟩
#print axioms five172

variable (h : i ≤ j) (r : Br i j)
local notation "Obj" => (prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h))

def invariant172 {W : Obj} (a : W ⟶ path159 hc f r h) :=
  ∀ (x y : Br i j) (s : Spin161 x y), a ≫ (defect165 hc f h r s).hom = a
#print axioms invariant172

def legs172 {W : Obj} (a : W ⟶ path159 hc f r h) (x : Br i j) :=
  a ≫ (route165 hc f h x r).inv
#print axioms legs172

theorem extend172 {W : Obj} (a : W ⟶ path159 hc f r h) (ok : invariant172 hc f h r a)
    {x y : Br i j} (s : Spin161 x y) :
    legs172 hc f h r a x ≫ (spin161 hc f h s).hom = legs172 hc f h r a y := by
  apply (cancel_mono (route165 hc f h y r).hom).mp
  simpa only [legs172,defect165,Iso.trans_hom,Iso.symm_hom,Category.assoc,Iso.inv_hom_id,
    Category.comp_id] using ok x y s
#print axioms extend172

theorem classify172 {W : Obj} (a : W ⟶ path159 hc f r h) :
    invariant172 hc f h r a ↔
    ∃! leg : ∀ x : Br i j, W ⟶ path159 hc f x h, leg r = a ∧
      ∀ {x y : Br i j} (s : Spin161 x y), leg x ≫ (spin161 hc f h s).hom = leg y := by
  have via (leg : ∀ x : Br i j, W ⟶ path159 hc f x h)
      (edge : ∀ {x y : Br i j} (s : Spin161 x y), leg x ≫ (spin161 hc f h s).hom = leg y)
      (x y : Br i j) (z : path159 hc f x h ≅ path159 hc f y h)
      (hz : Route160 (move161 hc f h) x y z) : leg x ≫ z.hom = leg y := by
    refine path171 (move161 hc f h) leg ?_ hz
    rintro _ _ _ ⟨s,rfl⟩
    exact edge s
  constructor
  · intro ok
    let leg := legs172 hc f h r a
    have loop := via leg (extend172 hc f h r a ok) r r _ (actual165 hc f h r r)
    have eq : leg r = a := by
      exact loop.symm.trans (by simp only [leg,legs172,Category.assoc,Iso.inv_hom_id,Category.comp_id])
    refine ⟨leg,⟨eq,extend172 hc f h r a ok⟩,?_⟩
    rintro g ⟨b,e⟩
    funext x
    have t := via g e r x _ (.back (actual165 hc f h x r))
    rw [b] at t
    exact t.symm
  · rintro ⟨g,⟨b,e⟩,_⟩ x y s
    rw [← b]
    exact via g e r r _ (.cat (.back (actual165 hc f h x r))
      (.cat (.atom ⟨s,rfl⟩) (actual165 hc f h y r)))
#print axioms classify172

theorem separates172 :
    independent163 hc f h ↔ ∀ {Z : Obj} (p q : path159 hc f r h ⟶ Z),
      (∀ {W : Obj} (a : W ⟶ path159 hc f r h), invariant172 hc f h r a →
        a ≫ p = a ≫ q) → p = q := by
  constructor
  · intro d Z p q eq
    have g := (elementary165 hc f h r).mp ((oneRoot164 hc f h r).mpr d)
    simpa only [Category.id_comp] using eq (𝟙 _) (by intro x y s; rw [g x y s,Iso.refl_hom,Category.comp_id])
  · intro joint
    apply (oneRoot164 hc f h r).mp
    apply (elementary165 hc f h r).mpr
    intro x y s
    apply Iso.ext
    apply joint
    intro W a ok
    rw [ok x y s,Iso.refl_hom,Category.comp_id]
#print axioms separates172

theorem universal172 {W : Obj} (a : W ⟶ path159 hc f r h) [Epi a]
    (ok : invariant172 hc f h r a)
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
  obtain ⟨leg,⟨eq,edge⟩,_⟩ := (classify172 hc f h r a).mp ok
  haveI : Epi (leg r) := eq.symm ▸ (inferInstance : Epi a)
  exact coherent171 hc f h r leg edge F
#print axioms universal172

end Sites

section Approximation
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  {T : D} (e : X 0 ⟶ X 0) (w : e ⟶ 𝟙 (X 0))

def approximation172 :=
  ∀ (T : D) (a b : T ⟶ X 0), inAll169 X d b →
    Function.Bijective (fun f : b ⟶ a ≫ e => f ≫ a ◁ w)
#print axioms approximation172

variable [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem closed172 (image : inAll169 X d e) (a : T ⟶ X 0) : inAll169 X d (a ≫ e) := by
  obtain ⟨P,⟨h⟩⟩ := assemble169 X d e image
  let Q := (pull166 X d a).obj P
  exact fun n => ⟨Q.obj n,⟨comparison169 X d Q n ≪≫ Bicategory.whiskerLeftIso a h⟩⟩
#print axioms closed172

theorem invert172 (image : inAll169 X d e) (best : approximation172 X d e w)
    (a : T ⟶ X 0) (ha : inAll169 X d a) : IsIso (a ◁ w) := by
  obtain ⟨s,hs⟩ := (best T a a ha).2 (ρ_ a).inv
  change s ≫ a ◁ w = (ρ_ a).inv at hs
  refine ⟨⟨(ρ_ a).hom ≫ s,?_,?_⟩⟩
  · apply (best T a _ (closed172 X d e image a)).1
    change (a ◁ w ≫ (ρ_ a).hom ≫ s) ≫ a ◁ w = 𝟙 _ ≫ a ◁ w
    simp [hs]
  · rw [Category.assoc,hs,Iso.hom_inv_id]
#print axioms invert172

theorem apex172 (image : inAll169 X d e) (best : approximation172 X d e w)
    (split : ∀ p : X 0 ⟶ X 0, Nonempty (p ≫ p ≅ p) →
      ∃ (L : D) (j : L ⟶ X 0) (k : X 0 ⟶ L), Nonempty (j ≫ k ≅ 𝟙 L) ∧ Nonempty (k ≫ j ≅ p)) :
    ∃ (L : D) (P : View166 X d L), ∀ T, (cone167 X d P T).IsEquivalence := by
  haveI := invert172 X d e w image best e image
  obtain ⟨L,j,k,⟨z⟩,⟨b⟩⟩ := split e ⟨asIso (e ◁ w) ≪≫ (ρ_ e)⟩
  let iso : j ≫ e ≅ j := Bicategory.whiskerLeftIso j b.symm ≪≫
    (α_ j k j).symm ≪≫ Bicategory.whiskerRightIso z j ≪≫ (λ_ j)
  have ok : inAll169 X d j := by
    intro n
    obtain ⟨a,⟨g⟩⟩ := closed172 X d e image j n
    exact ⟨a,⟨g ≪≫ iso⟩⟩
  have fixed (U : D) (a : U ⟶ X 0) (h : inAll169 X d a) : IsIso (a ◁ (b.hom ≫ w)) := by
    haveI := invert172 X d e w image best a h
    rw [Bicategory.whiskerLeft_comp]
    infer_instance
  obtain ⟨P,_,q⟩ := project171 X d j k z (b.hom ≫ w) ok fixed
  exact ⟨L,P,q⟩
#print axioms apex172

end Approximation

section Charts
variable {A B : Type} [Finite A] [Finite B] {K : A → B → Type}
    [∀ a b, TopologicalSpace (K a b)] [∀ a b, CompactSpace (K a b)]
    {R : Type} [TopologicalSpace R] (chart : ∀ a b, K a b → R)
    (cov : ∀ r, ∃ a b t, chart a b t = r) (ct : ∀ a b, Continuous (chart a b))
include cov ct

theorem cover172 (S : Set R) (closed : ∀ a b, IsClosed (chart a b ⁻¹' S)) : IsCompact S := by
  have e : S = ⋃ a, ⋃ b, chart a b '' (chart a b ⁻¹' S) := by
    ext r
    simp only [Set.mem_iUnion,Set.mem_image,Set.mem_preimage]
    constructor
    · intro hr
      obtain ⟨a,b,t,rfl⟩ := cov r
      exact ⟨a,b,t,hr,rfl⟩
    · rintro ⟨a,b,t,h,rfl⟩
      exact h
  rw [e]
  exact isCompact_iUnion fun a => isCompact_iUnion fun b => (closed a b).isCompact.image (ct a b)
#print axioms cover172

theorem patch172 [T2Space R] {Z : Type} [TopologicalSpace Z] (f : R → Z)
    (test : ∀ a b, Continuous (f ∘ chart a b)) : Continuous f := by
  rw [continuous_iff_isClosed]
  intro S h
  exact (cover172 chart cov ct (f ⁻¹' S) (fun a b => h.preimage (test a b))).isClosed
#print axioms patch172

end Charts

section Five
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

abbrev Fiber172 (n : ℕ) (a : Local161 H p q n) (b : Local161 H p q (n+1)) :=
  a.target ≅ (H n).obj b.target
#print axioms Fiber172

def attach172 (n : ℕ) (a : Local161 H p q n) (b : Local161 H p q (n+1))
    (z : Fiber172 H p q n a b) : Raw171 H p q n := ⟨a,b,z⟩
#print axioms attach172

variable {U : Type} [TopologicalSpace U] [T2Space U]
  (readout : ∀ n (Z : B n), (Y.obj n ⟶ Z) → U)
  {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem fibers172 [∀ n, Finite (Local161 H p q n)]
    [∀ n, MetricSpace (Raw171 H p q n)]
    {K : ∀ n, Local161 H p q n → Local161 H p q (n+1) → Type}
    [∀ n a b, TopologicalSpace (K n a b)] [∀ n a b, CompactSpace (K n a b)]
    (param : ∀ n a b, K n a b → Fiber172 H p q n a b)
    (onto : ∀ n a b, Function.Surjective (param n a b))
    [∀ n, TopologicalSpace (Local161 H p q n)] [∀ n, T2Space (Local161 H p q n)]
    (sep : ∀ n Z, Function.Injective (readout n Z))
    (ct : ∀ n a b, Continuous (attach172 H p q n a b ∘ param n a b))
    (observe : ∀ n a b, Continuous (fun z : K n a b =>
       (readout n _ (a.a ≫ (param n a b z).hom),readout n _ (a.b ≫ (param n a b z).hom)))) :
    letI : ∀ n, MetricSpace (Edge168 H p q n) := fun n =>
      MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
    (∃ D : (ℕ → Bool) → Compatible170 H p q,
      Continuous D ∧ Function.Surjective (D ∘ code166 i)) ↔ ¬ retainsFork p q := by
  let chart (n : ℕ) (a : Local161 H p q n) (b : Local161 H p q (n+1)) :=
    attach172 H p q n a b ∘ param n a b
  have cov (n : ℕ) (x : Raw171 H p q n) : ∃ a b z, chart n a b z = x := by
    obtain ⟨a,b,z⟩ := x
    obtain ⟨t,rfl⟩ := onto n a b z
    exact ⟨a,b,t,rfl⟩
  haveI comp : ∀ n, CompactSpace (Raw171 H p q n) := fun n =>
    ⟨cover172 (chart n) (cov n) (ct n) Set.univ (fun _ _ => isClosed_univ)⟩
  refine @decode171 B _ H Y p q U readout C _ X G i _ _ _ comp _ _ sep ?_ ?_ ?_ ?_
  · exact fun n => patch172 (chart n) (cov n) (ct n) (fun x => x.1) (fun _ _ => continuous_const)
  · exact fun n => patch172 (chart n) (cov n) (ct n) (fun x => x.2.1) (fun _ _ => continuous_const)
  · exact fun n => patch172 (chart n) (cov n) (ct n) (tests171 H p q readout n) (observe n)
  · intro n
    apply patch172 (chart n) (cov n) (ct n) (images171 H p q readout n)
    intro a b
    change Continuous (fun _ : K n a b =>
      (readout n _ ((Y.glue n).hom ≫ (H n).map b.a),
       readout n _ ((Y.glue n).hom ≫ (H n).map b.b)))
    exact continuous_const
#print axioms fibers172

end Five

section Learning
variable {I Ω : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (prior : Finset I → ℕ)
  (noise : Ω → ℕ → Finset I → ℕ) (seed : Finset I)



variable (seen : ℕ → Finset I → Bool)

def memory172 : ℕ → Finset I → ℕ
  | 0, A => prior A
  | n+1, A => if seen n A then wire n A else memory172 n A
#print axioms memory172

def radius172 (D : ℕ) : ℕ → Finset I → ℕ
  | 0, _ => D
  | n+1, A => if seen n A then D else radius172 D n A + D
#print axioms radius172

def signal172 (n : ℕ) := memory172 wire prior seen (n+1)
#print axioms signal172

omit [DecidableEq I] in
theorem estimate172 (D : ℕ) (first : ∀ A, Nat.dist (wire 0 A) (prior A) ≤ D)
    (drift : ∀ n A, Nat.dist (wire (n+1) A) (wire n A) ≤ D) (n : ℕ) (A : Finset I) :
    Nat.dist (wire n A) (memory172 wire prior seen n A) ≤ radius172 seen D n A := by
  induction n with
  | zero => exact first A
  | succ n ih =>
    have h := drift n A
    rw [memory172,radius172]
    split
    · exact h
    · unfold Nat.dist at h ih ⊢
      omega
#print axioms estimate172

theorem partial172 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n)
    (D : ℕ) (first : ∀ A, Nat.dist (wire 0 A) (prior A) ≤ D)
    (drift : ∀ n A, Nat.dist (wire (n+1) A) (wire n A) ≤ D)
    (ω : Ω) (N : ℕ) :
    let U := play171 pool (signal172 wire prior seen) prior noise seed ω
    U (N+1) ∈ pool N ∧
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N +
      ∑ n ∈ Finset.range N, 2 * (radius172 seen D n (U (n+1)) + radius172 seen D n (V (n+1))) := by
  intro U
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
      wire n A ≤ prediction171 F prior n A + radius172 seen D n A ∧
      prediction171 F prior n A ≤ wire n A + radius172 seen D n A := by
    have h := estimate172 wire prior seen D first drift n A
    have eq : prediction171 F prior n A = memory172 wire prior seen n A := by cases n <;> rfl
    rw [eq]
    unfold Nat.dist at h
    omega
  refine ⟨(step N).1,?_⟩
  induction N with
  | zero => simp [total165,U,play171]
  | succ n ih =>
    have a := (step n).2
    have e := (err n (U (n+1))).1
    have f := (err n (V (n+1))).2
    have b : (U (n+1) \ U n).card ≤ (U (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    have c := Finset.card_inter_add_card_sdiff (V (n+1)) (V n)
    have d : (V (n+1) ∩ V n).card ≤ (V n).card := Finset.card_le_card Finset.inter_subset_right
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ,Finset.sum_range_succ,balance165,balance165]
    omega
#print axioms partial172

end Learning

section Delivery
variable {I V : Type} [DecidableEq I]
  (m : ℕ → I → Option V) (fault : ℕ → Finset I) (lag : ℕ → ℕ) (src dst : ℕ → I)
  (v : V)



def repeat172 {k l : ℕ} (D : ℕ) (base : I) (q : Fin k → I) (r : Fin l → I)
    (t : ℕ) := schedule171 D base q r (D + (t-D) % (k*l))
#print axioms repeat172

omit [DecidableEq I] in
theorem tick172 {k l : ℕ} (D : ℕ) (base : I) (q : Fin k → I) (r : Fin l → I)
    (n : ℕ) (i : Fin k) (j : Fin l) :
    repeat172 D base q r (slot171 (D+n*(k*l)) i j) = (r j,q i) := by
  unfold repeat172
  have h : slot171 (D+n*(k*l)) i j - D = (finProdFinEquiv (i,j)).val + (k*l)*n := by
    unfold slot171
    rw [Nat.mul_comm n]
    omega
  rw [h,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt (finProdFinEquiv (i,j)).isLt]
  exact hit171 D base q r i j
#print axioms tick172

variable {k l : ℕ} (D : ℕ) (base : I) (q : Fin k → I) (r : Fin l → I)
    (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst)
    (clock : ∀ t, (src t,dst t) = repeat172 D base q r t)
    (delay : ∀ t, lag t ≤ D)
    (live : ∀ n : ℕ, ∃ j, m (n*(k*l)) (r j) = some v ∧
      ∀ t, n*(k*l) ≤ t → t < D+(n+1)*(k*l) → r j ∉ fault t)

include init law clock delay live

theorem recurrent172 (n : ℕ) (i : Fin k) :
    ∃ t, D+n*(k*l) ≤ t ∧ t < D+(n+1)*(k*l) ∧
      dst t = q i ∧ m (t+1) (q i) = some v := by
  obtain ⟨j,copy,clean⟩ := live n
  let t := slot171 (D+n*(k*l)) i j
  have lo : D+n*(k*l) ≤ t := Nat.le_add_right _ _
  have hi : t < D+(n+1)*(k*l) := by
    rw [Nat.succ_mul,← Nat.add_assoc]
    exact Nat.add_lt_add_left (finProdFinEquiv (i,j)).isLt _
  have e : (src t,dst t) = (r j,q i) := (clock t).trans (tick172 D base q r n i j)
  have hs : src t = r j := congrArg Prod.fst e
  have hd : dst t = q i := congrArg Prod.snd e
  have send : inFlight169 m lag src t = some v := by
    rw [inFlight169,hs]
    have a := delay t
    exact persist171 m fault lag src dst v init law _ _ _ (by omega) copy
      (fun u hu h => clean u hu (by omega))
  refine ⟨t,lo,hi,hd,?_⟩
  rw [law,send,hd]
  exact Function.update_self _ _ _
#print axioms recurrent172

theorem stop172 (N : ℕ)
    (budget : ((Finset.range (D+N*(k*l))).filter
      (fun t => ¬ Disjoint (fault t) (Finset.univ.image q))).card < N) :
    ∃ n < N, ∀ i, m (D+(n+1)*(k*l)) (q i) = some v := by
  let bad := (Finset.range (D+N*(k*l))).filter (fun t => ¬ Disjoint (fault t) (Finset.univ.image q))
  by_contra h
  have fail (n : Fin N) : ∃ t, D+n.val*(k*l) ≤ t ∧ t < D+(n.val+1)*(k*l) ∧ t ∈ bad := by
    by_contra no
    apply h
    refine ⟨n.val,n.isLt,?_⟩
    intro i
    obtain ⟨s,lo,hi,_,a⟩ := recurrent172 m fault lag src dst v D base q r init law clock delay live n.val i
    apply persist171 m fault lag src dst v init law _ _ _ hi a
    intro t ht he hit
    apply no
    refine ⟨t,by omega,he,Finset.mem_filter.mpr ⟨Finset.mem_range.mpr ?_,?_⟩⟩
    · exact lt_of_lt_of_le he (Nat.add_le_add_left (Nat.mul_le_mul_right _ n.isLt) _)
    · exact fun d => Finset.disjoint_left.mp d hit (Finset.mem_image_of_mem _ (Finset.mem_univ i))
  choose time low high mem using fail
  have strict : StrictMono time := by
    intro a b lt
    have e : (a.val+1)*(k*l) ≤ b.val*(k*l) := Nat.mul_le_mul_right _ lt
    exact lt_of_lt_of_le (high a) (le_trans (Nat.add_le_add_left e D) (low b))
  have sub : Finset.univ.image time ⊆ bad := Finset.image_subset_iff.mpr (fun n _ => mem n)
  have c := Finset.card_le_card sub
  rw [Finset.card_image_of_injective _ strict.injective,Finset.card_univ,Fintype.card_fin] at c
  exact (Nat.not_le_of_lt budget) c
#print axioms stop172

end Delivery
end
end KUOS.Architecture.DependentOriginationEtaV172
