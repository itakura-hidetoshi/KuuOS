import KUOS.Architecture.DependentOriginationEtaV184

/-! Regular loop actions, rooted representations and stochastic certificates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV185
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
section Values
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  (F : Pseudofunctor D (Extensions J E)) (A : D) (b : Index K)


theorem thin185 :
    separates182 (value181 F A b) (small183 (value181 F A b)) ↔
      Subsingleton (𝟙 (value181 F A b) ⟶ 𝟙 (value181 F A b)) := by
  constructor
  · intro sep
    exact ⟨fun a c => sep a c (fun _ h _ => h.elim _ _)⟩
  · intro thin a c _
    exact thin.elim _ _
#print axioms thin185

theorem test185 :
    (∃ g, probes184 F A b g ∧ small183 (value181 F A b) g) ↔
      separates182 (value181 F A b) (small183 (value181 F A b)) := by
  constructor
  · rintro ⟨g,⟨m,hm⟩,u⟩
    exact cover183 g m u
  · intro h
    exact ⟨𝟙 _,⟨𝟙 _,inferInstance⟩,(thin185 F A b).mp h⟩
#print axioms test185

end Values

theorem flip185 :
    Bool.not '' (Set.univ : Set Bool) = Set.univ ∧
    Function.Commute Bool.not Bool.not ∧ ¬ ∃ x : Bool, (!x) = x := by
  refine ⟨?_,fun _ => rfl,?_⟩
  · ext x
    exact ⟨fun _ => trivial,fun _ => ⟨!x,trivial,Bool.not_not x⟩⟩
  · rintro ⟨x,h⟩
    cases x <;> contradiction
#print axioms flip185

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




theorem unit185 : 𝟙 (face183 hc f h A b r) ∈ orbit184 hc f h A b r r := ⟨_,.idle r,rfl⟩
#print axioms unit185

theorem act185 {x : Br i j} {a : face183 hc f h A b x ⟶ face183 hc f h A b r} {z : face183 hc f h A b r ⟶ face183 hc f h A b r}
    (ha : a ∈ orbit184 hc f h A b r x) (hz : z ∈ orbit184 hc f h A b r r) : a ≫ z ∈ orbit184 hc f h A b r x := by
  obtain ⟨p,hp,rfl⟩ := ha
  obtain ⟨q,hq,rfl⟩ := hz
  exact ⟨_,.cat hp hq,rfl⟩
#print axioms act185

theorem commute185 {z w : face183 hc f h A b r ⟶ face183 hc f h A b r} (hz : z ∈ orbit184 hc f h A b r r) (hw : w ∈ orbit184 hc f h A b r r) :
    z ≫ w = w ≫ z := by
  obtain ⟨p,hp,rfl⟩ := hz
  obtain ⟨q,hq,rfl⟩ := hw
  exact congrArg (fun a => (cell183 hc f h A b (x := r) (y := r) a).hom)
    (commute180 (path180 hc f h r) p q)
#print axioms commute185

theorem regular185 {x : Br i j} {a c : face183 hc f h A b x ⟶ face183 hc f h A b r} (ha : a ∈ orbit184 hc f h A b r x) (hc' : c ∈ orbit184 hc f h A b r x) :
    ∃! z, z ∈ orbit184 hc f h A b r r ∧ a ≫ z = c := by
  obtain ⟨p,hp,rfl⟩ := ha
  obtain ⟨q,hq,rfl⟩ := hc'
  let u := cell183 hc f h A b (x := x) (y := r) p
  let v := cell183 hc f h A b (x := x) (y := r) q
  refine ⟨u.inv ≫ v.hom,⟨⟨_,.cat (.back hp) hq,rfl⟩,Iso.hom_inv_id_assoc u _⟩,?_⟩
  rintro z ⟨_,eq⟩
  exact (cancel_epi u.hom).mp (eq.trans (Iso.hom_inv_id_assoc u v.hom).symm)
#print axioms regular185

theorem one185 {x : Br i j} {a : face183 hc f h A b x ⟶ face183 hc f h A b r} (ha : a ∈ orbit184 hc f h A b r x) (z : face183 hc f h A b r ⟶ face183 hc f h A b r) :
    a ≫ z = a ↔ z = 𝟙 _ := by
  obtain ⟨p,_,rfl⟩ := ha
  constructor
  · intro e
    exact (cancel_epi (cell183 hc f h A b (x := x) (y := r) p).hom).mp
      (e.trans (Category.comp_id _).symm)
  · rintro rfl
    exact Category.comp_id _
#print axioms one185

def points185 :=
  ∀ z ∈ orbit184 hc f h A b r r, ∃ (x : Br i j) (a : face183 hc f h A b x ⟶ face183 hc f h A b r), a ∈ orbit184 hc f h A b r x ∧ a ≫ z = a
#print axioms points185

theorem individual185 :
    points185 hc f h A b r ↔ (orbit184 hc f h A b r r).Subsingleton := by
  constructor
  · intro pt
    have eq (z) (hz : z ∈ orbit184 hc f h A b r r) : z = 𝟙 _ := by
      obtain ⟨x,a,ha,e⟩ := pt z hz
      exact (one185 hc f h A b r ha z).mp e
    exact fun _ ha _ hb => (eq _ ha).trans (eq _ hb).symm
  · intro sub z hz
    exact ⟨r,𝟙 _,unit185 hc f h A b r,by rw [sub hz (unit185 hc f h A b r),Category.id_comp]⟩
#print axioms individual185

def canonical185 (x : Br i j) :=
  (cell183 hc f h A b (x := x) (y := r) (route165 hc f h x r)).hom
#print axioms canonical185

theorem construct185 (pt : points185 hc f h A b r) :
    stable183 hc f h A b r (canonical185 hc f h A b r) ∧
    canonical185 hc f h A b r r = 𝟙 _ ∧
    (∀ x, IsIso (canonical185 hc f h A b r x)) ∧
    ∀ q, stable183 hc f h A b r q → q r = 𝟙 _ → q = canonical185 hc f h A b r := by
  have sub := (individual185 hc f h A b r).mp pt
  have fix : fixed184 hc f h A b r (𝟙 _) := by
    intro z hz
    rw [sub hz (unit185 hc f h A b r),Category.id_comp]
  obtain ⟨q,⟨hq,hr⟩,uniq⟩ := (generate184 hc f h A b r _).mp fix
  have eq : q = canonical185 hc f h A b r := by
    funext x
    have d := transport183 hc f h A b r q hq (actual165 hc f h x r)
    rw [hr,Category.comp_id] at d
    exact d.symm
  subst q
  exact ⟨hq,hr,fun x => by unfold canonical185; infer_instance,fun t a c => uniq t ⟨a,c⟩⟩
#print axioms construct185

def ordered185 :=
  ∃ d : (face183 hc f h A b r ⟶ face183 hc f h A b r) → ℕ, Set.InjOn d (orbit184 hc f h A b r r) ∧
    ∀ z ∈ orbit184 hc f h A b r r, ∀ a ∈ orbit184 hc f h A b r r, ∀ c ∈ orbit184 hc f h A b r r, d a < d c → d (a ≫ z) < d (c ≫ z)
#print axioms ordered185

theorem minimum185 (ord : ordered185 hc f h A b r) : points185 hc f h A b r := by
  classical
  obtain ⟨d,inj,preserve⟩ := ord
  have ex : ∃ n : ℕ, ∃ a ∈ orbit184 hc f h A b r r, d a = n := ⟨_,_,unit185 hc f h A b r,rfl⟩
  obtain ⟨a,ha,ea⟩ := Nat.find_spec ex
  have low (v) (hv : v ∈ orbit184 hc f h A b r r) : d a ≤ d v :=
    ea.le.trans (Nat.find_min' ex ⟨v,hv,rfl⟩)
  intro z hz
  refine ⟨r,a,ha,?_⟩
  obtain ⟨p,hp,rfl⟩ := hz
  let u := cell183 hc f h A b (x := r) (y := r) p
  have inv : u.inv ∈ orbit184 hc f h A b r r := ⟨_,.back hp,rfl⟩
  have hom : u.hom ∈ orbit184 hc f h A b r r := ⟨_,hp,rfl⟩
  have back := act185 hc f h A b r ha inv
  have forward := act185 hc f h A b r ha hom
  apply inj forward ha
  apply le_antisymm _ (low _ forward)
  rcases (low _ back).eq_or_lt with eq | lt
  · have e := inj ha back eq
    have same : a ≫ u.hom = a := by
      calc
        _ = (a ≫ u.inv) ≫ u.hom := congrArg (fun v => v ≫ u.hom) e
        _ = a := by rw [Category.assoc,Iso.inv_hom_id,Category.comp_id]
    exact le_of_eq (congrArg d same)
  · have hlt := preserve _ hom _ ha _ back lt
    rw [Category.assoc,Iso.inv_hom_id,Category.comp_id] at hlt
    exact hlt.le
#print axioms minimum185

theorem universal185 (gen : ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      ordered185 hc f h a u r)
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
  refine universal184 hc f h r ?_ F
  intro a u hu
  have ok := construct185 hc f h a u r (minimum185 hc f h a u r (gen a u hu))
  exact ⟨_,ok.1,by rw [ok.2.1]; infer_instance⟩
#print axioms universal185


theorem spinTest185 : balance181 hc f h r ↔
    ∀ (x y : Br i j) (s : Spin161 x y) (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      ∃ (t : Br i j) (m : face183 hc f h a u t ⟶ face183 hc f h a u r),
        m ∈ orbit184 hc f h a u r t ∧
        m ≫ (cell183 hc f h a u (x := r) (y := r) (defect165 hc f h r s)).hom = m := by
  rw [individual181,← elementary165 hc f h r,oneRoot164 hc f h r,coreTest177 hc f h r]
  constructor
  · intro test x y s a u hu
    refine ⟨r,𝟙 _,unit185 hc f h a u r,?_⟩
    exact (one185 hc f h a u r (unit185 hc f h a u r) _).mpr (test x y s a u hu)
  · intro test x y s a u hu
    obtain ⟨t,m,hm,e⟩ := test x y s a u hu
    exact (one185 hc f h a u r hm _).mp e
#print axioms spinTest185

theorem dichotomy185 :
    (∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      stable183 hc f h a u r (canonical185 hc f h a u r) ∧
        canonical185 hc f h a u r r = 𝟙 _) ∨
    ∃ (x y : Br i j) (s : Spin161 x y) (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) ∧
      ∀ (t : Br i j) (m : face183 hc f h a u t ⟶ face183 hc f h a u r),
        m ∈ orbit184 hc f h a u r t →
        m ≫ (cell183 hc f h a u (x := r) (y := r) (defect165 hc f h r s)).hom ≠ m := by
  by_cases bal : balance181 hc f h r
  · left
    intro a u hu
    have pt := (individual185 hc f h a u r).mpr ((flat184 hc f h r).mp bal a u hu)
    have eq := construct185 hc f h a u r pt
    exact ⟨eq.1,eq.2.1⟩
  · right
    rw [spinTest185] at bal
    obtain ⟨x,hx⟩ := not_forall.mp bal
    obtain ⟨y,hy⟩ := not_forall.mp hx
    obtain ⟨s,hs⟩ := not_forall.mp hy
    obtain ⟨a,ha⟩ := not_forall.mp hs
    obtain ⟨u,hu⟩ := not_forall.mp ha
    obtain ⟨mem,bad⟩ := Classical.not_imp.mp hu
    exact ⟨x,y,s,a,u,mem,fun t m hm e => bad ⟨t,m,hm,e⟩⟩
#print axioms dichotomy185

end Sites

section Representation
variable {I : Type} [Category.{0} I] {D : Type u} [Bicategory.{0,0} D]
    (X : I → D) (d : ∀ {j k : I}, (j ⟶ k) → (X j ⟶ X k))
    (T : D) (o : I) (r : ∀ j, o ⟶ j)

def post185 {j k : I} (a : j ⟶ k) : (T ⟶ X j) ⥤ (T ⟶ X k) :=
  Bicategory.postcomp T (d a)
#print axioms post185


variable (e : (post185 X d T) (r o) ≅ 𝟭 (T ⟶ X o))
    (c : ∀ {j k : I} (f : j ⟶ k), (post185 X d T) (r j) ⋙ (post185 X d T) f ≅ (post185 X d T) (r k))
    (P Q : ∀ j, T ⟶ X j)
    (p : ∀ {j k : I} (f : j ⟶ k), ((post185 X d T) f).obj (P j) ≅ P k)
    (q : ∀ {j k : I} (f : j ⟶ k), ((post185 X d T) f).obj (Q j) ≅ Q k)

def hom185 (hp : rooted184 (B := fun j => T ⟶ X j) o r (post185 X d T) e c P p)
    (hq : rooted184 (B := fun j => T ⟶ X j) o r (post185 X d T) e c Q q) :
    {t // morph184 (B := fun j => T ⟶ X j) (post185 X d T) P Q p q t} ≃ (P o ⟶ Q o) :=
  Equiv.ofBijective _ (evaluations184 (B := fun j => T ⟶ X j) o r (post185 X d T) e c P Q p q hp hq)
#print axioms hom185

theorem represent185
    (unit : ∀ x : T ⟶ X o, (c (r o)).hom.app x = e.hom.app (((post185 X d T) (r o)).obj x))
    (assoc : ∀ (x : T ⟶ X o) {j k : I} (f : j ⟶ k),
      ((post185 X d T) f).map ((c (r j)).hom.app x) ≫ (c f).hom.app x =
        (c f).hom.app (((post185 X d T) (r o)).obj x) ≫ (c (r k)).hom.app x)
    (x : T ⟶ X o) :
    ∃ R : ∀ j, T ⟶ X j, ∃ g : ∀ {j k : I} (f : j ⟶ k), ((post185 X d T) f).obj (R j) ≅ R k,
      rooted184 (B := fun j => T ⟶ X j) o r (post185 X d T) e c R g ∧ Nonempty (R o ≅ x) :=
  represent184 (B := fun j => T ⟶ X j) o r (post185 X d T) e c unit assoc x
#print axioms represent185

end Representation

section Control

theorem minimumCost185 (g : ℕ → ℝ) (tail : ∃ N, ∀ j ≥ N, g 0 ≤ g j) :
    ∃ w, ∀ j, g w ≤ g j := by
  obtain ⟨N,h⟩ := tail
  obtain ⟨w,_,low⟩ := Finset.exists_min_image (Finset.range (N+1)) g
    ⟨0,Finset.mem_range.mpr (Nat.succ_pos _)⟩
  refine ⟨w,fun j => ?_⟩
  by_cases hj : j < N+1
  · exact low j (Finset.mem_range.mpr hj)
  exact (low 0 (Finset.mem_range.mpr (Nat.succ_pos N))).trans (h j (by omega))
#print axioms minimumCost185


variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


variable {L : Type} (S : Set (Joint177 i)) (x : List L → Joint177 i)
  (old : Joint177 i) (menu : List L → Joint177 i → ℕ → Joint177 i)


variable (price : List L → Joint177 i → Joint177 i → ℝ)
  (terminal : List L → Joint177 i → ℝ) (next : List L → L)



variable (V : List L → Joint177 i → ℝ) (kernel : List L → ℕ → ℝ)
    (obs : List L → ℕ → L) (cost : List L → Joint177 i → ℕ → ℝ)

def stochastic185 (h : List L) (a : Joint177 i) (j : ℕ) :=
  HasSum (fun t => kernel h t * loss183 i a menu price V h (obs h t) j) (cost h a j)
#print axioms stochastic185

theorem policy185 (closed : IsClosed S)
    (best : ∀ h a j, best179 i S (x h) (menu h a j))
    (keep : ∀ h a, best179 i S (x h) a → ∀ j, menu h a j = a)
    (tail : ∀ h a, ∃ N, ∀ j ≥ N, cost h a 0 ≤ cost h a j)
    (expected : ∀ h a j, stochastic185 i menu price V kernel obs cost h a j) :
    ∃ π : List L → Joint177 i → ℕ, ∀ h a,
      (∃ z ∈ rules180 i S (x h) a, z (x h) = menu h a (π h a)) ∧
      stochastic185 i menu price V kernel obs cost h a (π h a) ∧
      ∀ (p : ℕ → ℝ), (∀ j, 0 ≤ p j) → HasSum p 1 → ∀ z,
        HasSum (fun j => p j * cost h a j) z → cost h a (π h a) ≤ z := by
  obtain ⟨r,hr⟩ := policy183 i S x menu closed best keep
  choose π low using fun h a => minimumCost185 (cost h a) (tail h a)
  refine ⟨π,fun h a => ⟨⟨_,hr a h (π h a)⟩,expected _ _ _,?_⟩⟩
  intro p pos law z sum
  have eq : HasSum (fun j => p j * cost h a (π h a)) (cost h a (π h a)) := by
    simpa using law.mul_right (cost h a (π h a))
  exact hasSum_le (fun j => mul_le_mul_of_nonneg_left (low h a j) (pos j)) eq sum
#print axioms policy185

open Filter Topology

theorem infinite185 (stage residual : ℕ → ℝ) (z : ℝ)
    (step : ∀ n, residual n ≤ stage n + residual (n+1))
    (sum : HasSum stage z) (vanish : Tendsto residual atTop (𝓝 0)) :
    residual 0 ≤ z := by
  have bound (n : ℕ) : residual 0 ≤ (∑ t ∈ Finset.range n, stage t) + residual n := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ,add_assoc]
      exact ih.trans (add_le_add le_rfl (step n))
  have ht := sum.tendsto_sum_nat.add vanish
  rw [add_zero] at ht
  exact ge_of_tendsto ht (Eventually.of_forall bound)
#print axioms infinite185

theorem exact185 (stage residual : ℕ → ℝ) (z : ℝ)
    (step : ∀ n, residual n = stage n + residual (n+1))
    (sum : HasSum stage z) (vanish : Tendsto residual atTop (𝓝 0)) :
    residual 0 = z := by
  apply le_antisymm (infinite185 stage residual z (fun n => (step n).le) sum vanish)
  have h := infinite185 (fun n => -stage n) (fun n => -residual n) (-z)
    (fun n => by change -residual n ≤ -stage n + -residual (n+1); rw [step n,neg_add]) sum.neg (by simpa using vanish.neg)
  exact neg_le_neg_iff.mp h
#print axioms exact185

end Control

section Allocation
open scoped Classical
variable (income spend : ℕ → ℕ) (k : ℕ) [NeZero k]
  (need : ℕ → Finset (Fin k))

def eligible185 (t : ℕ) :=
  (need t).filter (fun i => i ∈ Set.range (batch184 income spend k t))
#print axioms eligible185

theorem fill185 (t : ℕ) :
    ∃ a : Finset (Fin k), eligible185 income spend k need t ⊆ a ∧ a ⊆ need t ∧
      a.card = min (need t).card (budget182 income spend t) := by
  let s := eligible185 income spend k need t
  have inc : s ⊆ need t := Finset.filter_subset _ _
  have sub : s ⊆ Finset.univ.image (batch184 income spend k t) := by
    intro i hi
    obtain ⟨j,e⟩ := (Finset.mem_filter.mp hi).2
    exact Finset.mem_image.mpr ⟨j,Finset.mem_univ _,e⟩
  have hi : s.card ≤ budget182 income spend t := by
    have z := (Finset.card_le_card sub).trans Finset.card_image_le
    rw [Finset.card_univ,Fintype.card_fin] at z
    exact z.trans (min_le_right _ _)
  let n := min (need t).card (budget182 income spend t)
  have hn : s.card ≤ n := le_min (Finset.card_le_card inc) hi
  have extend (m : ℕ) (lo : s.card ≤ m) (upper : m ≤ (need t).card) :
      ∃ a : Finset (Fin k), s ⊆ a ∧ a ⊆ need t ∧ a.card = m := by
    induction m, lo using Nat.le_induction with
    | base => exact ⟨s,fun _ hy => hy,inc,rfl⟩
    | succ m _ ih =>
      obtain ⟨a,left,right,card⟩ := ih (Nat.le_of_succ_le upper)
      have ex : ∃ x ∈ need t, x ∉ a := by
        by_contra bad
        have sub' : need t ⊆ a := by
          intro x hx
          by_contra e
          exact bad ⟨x,hx,e⟩
        have le := Finset.card_le_card sub'
        omega
      obtain ⟨x,hx,miss⟩ := ex
      refine ⟨insert x a,?_,?_,?_⟩
      · intro y hy
        exact Finset.mem_insert.mpr (Or.inr (left hy))
      · intro y hy
        rcases Finset.mem_insert.mp hy with rfl | h'
        · exact hx
        · exact right h'
      · rw [Finset.card_insert_of_notMem miss,card]
  exact extend n hn (min_le_left _ _)
#print axioms fill185

theorem delivery185 (alloc : ℕ → Finset (Fin k))
    (respect : ∀ t, eligible185 income spend k need t ⊆ alloc t)
    (again : ∀ N, ∃ s > N, spend s < income s)
    (i : Fin k) (N : ℕ) (persistent : ∀ s > N, i ∈ need s)
    (lag : ℕ → ℕ) (B : ℕ) (bounded : ∀ s, lag s ≤ B) :
    ∃ s > N, i ∈ alloc s ∧ N < s + lag s ∧ s + lag s ≤ s + B := by
  obtain ⟨s,lo,hit⟩ := (reconnect184 income spend k i).mpr again N
  exact ⟨s,lo,respect s (Finset.mem_filter.mpr ⟨persistent s lo,hit⟩),
    lt_of_lt_of_le lo (Nat.le_add_right _ _),Nat.add_le_add_left (bounded s) s⟩
#print axioms delivery185

theorem revenue185 (rate : ℕ → ℕ) (bank : ℕ → ℕ)
    (flow : ∀ t, bank (t+1) + spend t = bank t + rate t)
    (n : ℕ) : bank n + ∑ t ∈ Finset.range n, spend t =
      bank 0 + ∑ t ∈ Finset.range n, rate t := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ,Finset.sum_range_succ]
    have eq := flow n
    omega
#print axioms revenue185


def reserve185 (rate : ℕ → ℕ) (init : ℕ) : ℕ → ℕ
  | 0 => init
  | t+1 => reserve185 rate init t + rate t - (need t).card
#print axioms reserve185

def paid185 (rate : ℕ → ℕ) (init t : ℕ) :=
  min (need t).card (reserve185 k need rate init t + rate t)
#print axioms paid185

omit [NeZero k] in
theorem balance185 (rate : ℕ → ℕ) (init n : ℕ) :
    reserve185 k need rate init n + ∑ t ∈ Finset.range n, paid185 k need rate init t =
      init + ∑ t ∈ Finset.range n, rate t := by
  have flow (t : ℕ) :
      reserve185 k need rate init (t+1) + paid185 k need rate init t =
        reserve185 k need rate init t + rate t := by
    rw [reserve185,paid185]
    omega
  exact revenue185 (paid185 k need rate init) rate (reserve185 k need rate init) flow n
#print axioms balance185

theorem dispatch185 (rate : ℕ → ℕ) (init : ℕ) :
    ∃ alloc : ℕ → Finset (Fin k), ∀ t,
      eligible185 (fun s => reserve185 k need rate init s + rate s) (fun _ => 0) k need t ⊆ alloc t ∧
      alloc t ⊆ need t ∧ (alloc t).card = paid185 k need rate init t := by
  have ex := fill185 (fun s => reserve185 k need rate init s + rate s) (fun _ => 0) k need
  choose alloc inc sub card using ex
  exact ⟨alloc,fun t => ⟨inc t,sub t,by simpa [paid185,budget182] using card t⟩⟩
#print axioms dispatch185

end Allocation
end
end KUOS.Architecture.DependentOriginationEtaV185
