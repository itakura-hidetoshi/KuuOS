import KUOS.Architecture.DependentOriginationEtaV183

/-! Local orbit transport, rooted cones, Bellman selection and fair batches.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV184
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

section Values
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  (F : Pseudofunctor D (Extensions J E)) (A : D) (b : Index K)

def probes184 (g : value181 F A b ⟶ value181 F A b) :=
  ∃ m : g ⟶ 𝟙 _, Epi m
#print axioms probes184

theorem joint184 : separates182 (value181 F A b) (probes184 F A b) := by
  intro p q test
  let U := value181 F A b
  have eq := test (𝟙 U) ⟨𝟙 _,inferInstance⟩ (𝟙 _)
  simpa using eq
#print axioms joint184

theorem restricted184 (g : value181 F A b ⟶ value181 F A b)
    (p : probes184 F A b g) (uniq : small183 (value181 F A b) g) :
    probe181 (value181 F A b) ∧ Subsingleton (𝟙 (value181 F A b) ≅ 𝟙 _) := by
  obtain ⟨m,hm⟩ := p
  exact probes183 (cover183 g m uniq)
#print axioms restricted184

end Values

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket




def strips184 (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k))
    (z : Bundle159 hc (J k) (J l)) :=
  across159 (W := Extensions (J l) E) (X := Extensions (J k) E)
    (Y := Extensions (J j) E) (Z := Extensions (J i) E)
    (P := x.src) (Q := y.src) (R := z.src)
    (F := trSite hc x.change) (G := trSite hc y.change) (H := trSite hc z.change)
    (U := trSite hc (joinSites x.change y.change)) (V := trSite hc (joinSites y.change z.change))
    (D := trSite hc (joinSites (joinSites x.change y.change) z.change))
    (D' := trSite hc (joinSites x.change (joinSites y.change z.change)))
    x.leg y.leg z.leg
    (δ₁ hc x.change y.change) (δ₁ hc (joinSites x.change y.change) z.change)
    (δ₁ hc y.change z.change) (δ₁ hc x.change (joinSites y.change z.change))
    (linkChain (linkPair (stripA159 hc x.change y.change z.change)
      (stripB159 hc x.change y.change z.change))
      (linkChain (fixed (swapCell (firstLeg hc z.change) (thirdLeg hc x.change y.change)).symm)
        (unshift (linkPair (stripC159 hc x.change y.change z.change)
          (stripD159 hc x.change y.change z.change)))))
#print axioms strips184

theorem top184 (a : Br i j) (b : Br j k) (c : Br k l) :
    spinLink161 hc f (.top a b c) = (by
      rw [gatherFork159,gatherFork159,gatherFork159,gatherFork159]
      exact strips184 hc (gather159 hc f a) (gather159 hc f b) (gather159 hc f c)) := by
  rfl
#print axioms top184

variable (h : i ≤ j) (A : Extensions (J j) E) (b : Index (K i)) (r : Br i j)

def orbit184 (x : Br i j) : Set (face183 hc f h A b x ⟶ face183 hc f h A b r) :=
  {m | ∃ p : path159 hc f x h ≅ path159 hc f r h, Route160 (move161 hc f h) x r p ∧
    (cell183 hc f h A b (x := x) (y := r) p).hom = m}
#print axioms orbit184

theorem realize184 (x : Br i j) :
    ∃ p : Link (gather159 hc f x).leg (gather159 hc f r).leg,
      (raw183 hc f h A b r x p).hom ∈ orbit184 hc f h A b r x := by
  obtain ⟨a,ha⟩ := unfold183 hc f h (actual165 hc f h x r)
  refine ⟨a,route165 hc f h x r,actual165 hc f h x r,?_⟩
  unfold raw183
  rw [ha]
#print axioms realize184

theorem jointOrbit184 (x : Br i j) (u v : face183 hc f h A b r ⟶ face183 hc f h A b r)
    (eq : ∀ m ∈ orbit184 hc f h A b r x, m ≫ u = m ≫ v) : u = v := by
  obtain ⟨p,hp⟩ := realize184 hc f h A b r x
  exact (cancel_epi (raw183 hc f h A b r x p).hom).mp (eq _ hp)
#print axioms jointOrbit184

theorem transport184 {x y : Br i j} (s : Spin161 x y) :
    (fun m => (edge183 hc f h A b s).hom ≫ m) '' orbit184 hc f h A b r y =
      orbit184 hc f h A b r x := by
  have d : Route160 (move161 hc f h) x y (spin161 hc f h s) := .atom ⟨s,rfl⟩
  ext m
  constructor
  · rintro ⟨_,⟨p,t,rfl⟩,rfl⟩
    exact ⟨_,.cat d t,rfl⟩
  · rintro ⟨p,t,rfl⟩
    refine ⟨(edge183 hc f h A b s).inv ≫ (cell183 hc f h A b (x := x) (y := r) p).hom,
      ⟨_,.cat (.back d) t,rfl⟩,?_⟩
    exact Iso.hom_inv_id_assoc _ _
#print axioms transport184

def fixed184 (z : face183 hc f h A b r ⟶ face183 hc f h A b r) :=
  ∀ m ∈ orbit184 hc f h A b r r, m ≫ z = z
#print axioms fixed184

def spread184 (z : face183 hc f h A b r ⟶ face183 hc f h A b r) (x : Br i j) :=
  (cell183 hc f h A b (x := x) (y := r) (route165 hc f h x r)).hom ≫ z
#print axioms spread184

theorem generate184 (z : face183 hc f h A b r ⟶ face183 hc f h A b r) :
    fixed184 hc f h A b r z ↔
      ∃! q, stable183 hc f h A b r q ∧ q r = z := by
  constructor
  · intro hz
    refine ⟨spread184 hc f h A b r z,⟨?_,hz _ ⟨_,actual165 hc f h r r,rfl⟩⟩,?_⟩
    · intro x y s
      have eq := hz _ ⟨_,.cat (.back (actual165 hc f h x r))
        (.cat (.atom ⟨s,rfl⟩) (actual165 hc f h y r)),rfl⟩
      let u := cell183 hc f h A b (x := x) (y := r) (route165 hc f h x r)
      let v := cell183 hc f h A b (x := y) (y := r) (route165 hc f h y r)
      change (u.inv ≫ (edge183 hc f h A b s).hom ≫ v.hom) ≫ z = z at eq
      apply (cancel_epi u.inv).mp
      change u.inv ≫ (edge183 hc f h A b s).hom ≫ v.hom ≫ z = u.inv ≫ u.hom ≫ z
      rw [Iso.inv_hom_id_assoc]
      simpa only [Category.assoc] using eq
    · rintro q ⟨fixedQ,base⟩
      funext x
      have t := transport183 hc f h A b r q fixedQ (actual165 hc f h x r)
      rw [base] at t
      exact t.symm
  · rintro ⟨q,⟨fixedQ,rfl⟩,_⟩ _ ⟨p,d,rfl⟩
    exact transport183 hc f h A b r q fixedQ d
#print axioms generate184

theorem flat184 : balance181 hc f h r ↔
    ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      (orbit184 hc f h a u r r).Subsingleton := by
  constructor
  · intro bal a u _ _ hm _ hn
    obtain ⟨p,d,rfl⟩ := hm
    obtain ⟨q,t,rfl⟩ := hn
    have ind := (oneRoot164 hc f h r).mp ((elementary165 hc f h r).mpr
      ((individual181 hc f h r).mp bal))
    rw [ind _ _ _ _ d t]
  · intro unique
    apply (intrinsic183 hc f h r).mpr
    intro a u hu
    have fix : fixed184 hc f h a u r (𝟙 _) := by
      intro m hm
      have e : m = 𝟙 _ := unique a u hu hm ⟨_,.idle r,rfl⟩
      rw [e,Category.id_comp]
    obtain ⟨q,⟨stable,base⟩,_⟩ := (generate184 hc f h a u r _).mp fix
    intro v w tests
    have eq := tests q stable
    rwa [base,Category.comp_id,Category.comp_id] at eq
#print axioms flat184

theorem family184 (unique : ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      (orbit184 hc f h a u r r).Subsingleton) :
    ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      ∃ p : ∀ x : Br i j, Link (gather159 hc f x).leg (gather159 hc f r).leg,
      ∀ (x y : Br i j) (s : Spin161 x y),
        (raw183 hc f h a u r x (linkChain (spinLink161 hc f s) (p y))).hom =
        (raw183 hc f h a u r x (p x)).hom := by
  exact (rawCriterion183 hc f h r).mp ((flat184 hc f h r).mpr unique)
#print axioms family184


theorem free184 :
    (orbit184 hc f h A b r r).Subsingleton ↔
      ∃ q, stable183 hc f h A b r q ∧ Mono (q r) := by
  constructor
  · intro unique
    have fixed : fixed184 hc f h A b r (𝟙 _) := by
      intro m hm
      have e : m = 𝟙 _ := unique hm ⟨_,.idle r,rfl⟩
      rw [e,Category.id_comp]
    obtain ⟨q,⟨ok,base⟩,_⟩ := (generate184 hc f h A b r _).mp fixed
    exact ⟨q,ok,by rw [base]; infer_instance⟩
  · rintro ⟨q,ok,mono⟩ u ⟨p,hp,rfl⟩ v ⟨t,ht,rfl⟩
    apply (cancel_mono (q r)).mp
    exact (transport183 hc f h A b r q ok hp).trans
      (transport183 hc f h A b r q ok ht).symm
#print axioms free184

theorem universal184 (gen : ∀ (a : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r h)).app a).hom) →
      ∃ q, stable183 hc f h a u r q ∧ Mono (q r))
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
  refine universal183 hc f h r ?_ F
  apply (intrinsic183 hc f h r).mp
  exact (flat184 hc f h r).mpr (fun a u hu => (free184 hc f h a u r).mpr (gen a u hu))
#print axioms universal184

end Sites

section Root
variable {I : Type} [Category.{0} I] {B : I → Type u} [∀ j, Category.{0} (B j)]
  (o : I) (r : ∀ j, o ⟶ j) (H : ∀ {j k : I}, (j ⟶ k) → B j ⥤ B k)
  (e : H (r o) ≅ 𝟭 (B o))
  (c : ∀ {j k : I} (f : j ⟶ k), H (r j) ⋙ H f ≅ H (r k))

def spreadCone184 (x : B o) (j : I) := (H (r j)).obj x
#print axioms spreadCone184

def glue184 (x : B o) {j k : I} (f : j ⟶ k) :
    (H f).obj (spreadCone184 o r H x j) ≅ spreadCone184 o r H x k :=
  (c f).app x
#print axioms glue184

variable (P Q : ∀ j, B j)
  (p : ∀ {j k : I} (f : j ⟶ k), (H f).obj (P j) ≅ P k)
  (q : ∀ {j k : I} (f : j ⟶ k), (H f).obj (Q j) ≅ Q k)

def rooted184 :=
  (p (r o)).hom = e.hom.app (P o) ∧
  ∀ {j k : I} (f : j ⟶ k),
    (H f).map (p (r j)).hom ≫ (p f).hom = (c f).hom.app (P o) ≫ (p (r k)).hom
#print axioms rooted184

def morph184 (t : ∀ j, P j ⟶ Q j) :=
  ∀ {j k : I} (f : j ⟶ k), (H f).map (t j) ≫ (q f).hom = (p f).hom ≫ t k
#print axioms morph184

theorem rootLift184 (hp : rooted184 o r H e c P p) (hq : rooted184 o r H e c Q q)
    (m : P o ⟶ Q o) :
    ∃! t, morph184 H P Q p q t ∧ t o = m := by
  let t := fun j => (p (r j)).inv ≫ (H (r j)).map m ≫ (q (r j)).hom
  have l (j) : (p (r j)).hom ≫ t j = (H (r j)).map m ≫ (q (r j)).hom :=
    Iso.hom_inv_id_assoc _ _
  refine ⟨t,⟨?_,?_⟩,?_⟩
  · intro j k a
    apply (cancel_epi ((H a).map (p (r j)).hom)).mp
    rw [← Category.assoc,← Functor.map_comp,l,Functor.map_comp,Category.assoc,hq.2 a,
      ← Category.assoc,← Category.assoc ((H a).map (p (r j)).hom),hp.2 a,
      Category.assoc _ (p (r k)).hom,l,← Category.assoc]
    exact congrArg (fun z => z ≫ (q (r k)).hom) ((c a).hom.naturality m)
  · apply (cancel_epi (p (r o)).hom).mp
    rw [l,hp.1,hq.1]
    exact e.hom.naturality m
  · rintro u ⟨ok,base⟩
    funext j
    apply (cancel_epi (p (r j)).hom).mp
    rw [l,← ok (r j),base]
#print axioms rootLift184

theorem recover184 (hp : rooted184 o r H e c P p) :
    ∃ a : ∀ j, spreadCone184 o r H (P o) j ≅ P j,
      ∀ {j k : I} (f : j ⟶ k), (H f).map (a j).hom ≫ (p f).hom =
        (glue184 o r H c (P o) f).hom ≫ (a k).hom :=
  ⟨fun j => p (r j),fun {_ _} f => hp.2 f⟩
#print axioms recover184


theorem evaluations184 (hp : rooted184 o r H e c P p) (hq : rooted184 o r H e c Q q) :
    Function.Bijective (fun t : {t // morph184 H P Q p q t} => t.val o) := by
  constructor
  · intro t u same
    obtain ⟨v,_,unique⟩ := rootLift184 o r H e c P Q p q hp hq (t.val o)
    exact Subtype.ext ((unique t.val ⟨t.property,rfl⟩).trans
      (unique u.val ⟨u.property,same.symm⟩).symm)
  · intro m
    obtain ⟨t,⟨ok,eq⟩,_⟩ := rootLift184 o r H e c P Q p q hp hq m
    exact ⟨⟨t,ok⟩,eq⟩
#print axioms evaluations184

theorem represent184
    (unit : ∀ x : B o, (c (r o)).hom.app x = e.hom.app ((H (r o)).obj x))
    (assoc : ∀ (x : B o) {j k : I} (f : j ⟶ k),
      (H f).map ((c (r j)).hom.app x) ≫ (c f).hom.app x =
        (c f).hom.app ((H (r o)).obj x) ≫ (c (r k)).hom.app x) :
    ∀ x : B o, ∃ R : ∀ j, B j, ∃ g : ∀ {j k : I} (f : j ⟶ k), (H f).obj (R j) ≅ R k,
      rooted184 o r H e c R g ∧ Nonempty (R o ≅ x) := by
  intro x
  exact ⟨spreadCone184 o r H x,glue184 o r H c x,⟨unit x,fun {_ _} f => assoc x f⟩,⟨e.app x⟩⟩
#print axioms represent184

end Root

section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


variable {L : Type} (S : Set (Joint177 i)) (x : List L → Joint177 i)
  (old : Joint177 i) (menu : List L → Joint177 i → ℕ → Joint177 i)


variable (price : List L → Joint177 i → Joint177 i → ℝ)
  (terminal : List L → Joint177 i → ℝ) (next : List L → L)
  (k : ℕ) [NeZero k]

def value184 : ℕ → List L → Joint177 i → ℝ
  | 0 => terminal
  | n+1 => fun h a => (Finset.univ : Finset (Fin k)).inf' Finset.univ_nonempty
      (fun j => loss183 i a menu price (value184 n) h (next h) j.val)
#print axioms value184

def finite184 := ∀ (h : List L) (a : Joint177 i) (j : ℕ),
    ∃ u : Fin k, menu h a j = menu h a u.val
#print axioms finite184

theorem bellman184 (finite : finite184 i menu k) (n : ℕ) (h : List L) (a : Joint177 i) :
    IsLeast (Set.range (loss183 i a menu price (value184 i menu price terminal next k n) h (next h)))
      (value184 i menu price terminal next k (n+1) h a) := by
  let cost := loss183 i a menu price (value184 i menu price terminal next k n) h (next h)
  let f := fun j : Fin k => cost j.val
  have ex := Finset.exists_min_image Finset.univ f Finset.univ_nonempty
  obtain ⟨w,hw,low⟩ := ex
  have least : (Finset.univ : Finset (Fin k)).inf' Finset.univ_nonempty f = f w :=
    le_antisymm (Finset.inf'_le f hw) (Finset.le_inf' _ f low)
  rw [value184]
  change IsLeast (Set.range cost) (Finset.univ.inf' Finset.univ_nonempty f)
  rw [least]
  refine ⟨⟨w.val,rfl⟩,?_⟩
  rintro _ ⟨j,rfl⟩
  obtain ⟨u,eq⟩ := finite h a j
  have e : cost j = cost u.val := by unfold cost loss183; rw [eq]
  rw [e]
  exact low u (Finset.mem_univ _)
#print axioms bellman184

theorem optimal184 (finite : finite184 i menu k) (closed : IsClosed S)
    (best : ∀ h a j, best179 i S (x h) (menu h a j))
    (keep : ∀ h a, best179 i S (x h) a → ∀ j, menu h a j = a) :
    ∃ policy : ℕ → List L → Joint177 i → ℕ, ∀ n h a,
      (∃ z ∈ rules180 i S (x h) a, z (x h) = menu h a (policy n h a)) ∧
      loss183 i a menu price (value184 i menu price terminal next k n) h (next h)
        (policy n h a) = value184 i menu price terminal next k (n+1) h a ∧
      ∀ (p : ℕ → ℝ), (∀ j, 0 ≤ p j) → HasSum p 1 → ∀ z,
        HasSum (fun j => p j * loss183 i a menu price (value184 i menu price terminal next k n)
          h (next h) j) z → value184 i menu price terminal next k (n+1) h a ≤ z := by
  obtain ⟨r,hr⟩ := policy183 i S x menu closed best keep
  have ex (n h a) := (bellman184 i menu price terminal next k finite n h a).1
  choose policy hp using ex
  refine ⟨policy,fun n h a => ⟨⟨_,hr a h (policy n h a)⟩,hp n h a,?_⟩⟩
  intro p pos law z sum
  have low := (bellman184 i menu price terminal next k finite n h a).2
  have eq : HasSum (fun j => p j * value184 i menu price terminal next k (n+1) h a)
      (value184 i menu price terminal next k (n+1) h a) := by
    simpa using law.mul_right (value184 i menu price terminal next k (n+1) h a)
  exact hasSum_le (fun j => mul_le_mul_of_nonneg_left (low ⟨j,rfl⟩) (pos j)) eq sum
#print axioms optimal184


def outcomes184 : ℕ → List L → Joint177 i → Set ℝ
  | 0, h, a => {terminal h a}
  | n+1, h, a => {z | ∃ p y : ℕ → ℝ, (∀ j, 0 ≤ p j) ∧ HasSum p 1 ∧
      (∀ j, y j ∈ outcomes184 n (next h :: h) (menu h a j)) ∧
      HasSum (fun j => p j * (price h a (menu h a j) + y j)) z}
#print axioms outcomes184

theorem dirac184 (w : ℕ) (g : ℕ → ℝ) :
    HasSum (fun j => (if j = w then (1 : ℝ) else 0) * g j) (g w) := by
  let f := fun j => (if j = w then (1 : ℝ) else 0) * g j
  have a : HasSum f (f w) := hasSum_single w (fun j hj => by simp [f,hj])
  simpa [f] using a
#print axioms dirac184

theorem attain184 (finite : finite184 i menu k) (n : ℕ) (h : List L) (a : Joint177 i) :
    IsLeast (outcomes184 i menu price terminal next n h a)
      (value184 i menu price terminal next k n h a) := by
  induction n generalizing h a with
  | zero =>
    rw [outcomes184,value184]
    exact ⟨rfl,fun _ e => le_of_eq (Eq.symm e)⟩
  | succ n ih =>
    let V := value184 i menu price terminal next k n
    have step := bellman184 i menu price terminal next k finite n h a
    obtain ⟨w,hw⟩ := step.1
    rw [outcomes184]
    constructor
    · refine ⟨fun j => if j = w then 1 else 0,fun j => V (next h :: h) (menu h a j),
        fun j => by by_cases hj : j = w <;> simp [hj],?_,fun j => (ih _ _).1,?_⟩
      · simpa using dirac184 w (fun _ => 1)
      · rw [← hw]
        exact dirac184 w (fun j => price h a (menu h a j) + V (next h :: h) (menu h a j))
    · rintro z ⟨p,y,pos,law,tail,sum⟩
      have eq : HasSum (fun j => p j * value184 i menu price terminal next k (n+1) h a)
          (value184 i menu price terminal next k (n+1) h a) := by
        simpa using law.mul_right (value184 i menu price terminal next k (n+1) h a)
      refine hasSum_le ?_ eq sum
      intro j
      apply mul_le_mul_of_nonneg_left _ (pos j)
      exact (step.2 ⟨j,rfl⟩).trans (add_le_add le_rfl ((ih _ _).2 (tail j)))
#print axioms attain184

end Repair

section Service
variable (income spend : ℕ → ℕ) (k : ℕ) [NeZero k]

def start184 (t : ℕ) : Fin k :=
  ⟨ticks181 (budget182 income spend) t % k,Nat.mod_lt _ (NeZero.pos k)⟩
#print axioms start184

def batch184 (t : ℕ) : Fin (min k (budget182 income spend t)) ↪ Fin k :=
  (batch183 income spend t k).trans (Equiv.addRight (start184 income spend k t)).toEmbedding
#print axioms batch184

theorem service184 (i : Fin k) (t : ℕ) (pos : 0 < budget182 income spend t)
    (hit : ticks181 (budget182 income spend) t % k = i.val) :
    i ∈ Set.range (batch184 income spend k t) := by
  have h : 0 < min k (budget182 income spend t) := lt_min (NeZero.pos k) pos
  refine ⟨⟨0,h⟩,?_⟩
  change (0 : Fin k) + start184 income spend k t = i
  rw [zero_add]
  exact Fin.ext hit
#print axioms service184

theorem fair184 (unbounded : ∀ n, ∃ t ≥ n, n ≤ ticks181 (budget182 income spend) t)
    (i : Fin k) (a : ℕ) :
    ∃ s > a, i ∈ Set.range (batch184 income spend k s) := by
  let u := ticks181 (budget182 income spend) a
  let j := (u+1)*k + i.val
  have hj : u < j :=
    lt_of_lt_of_le (Nat.lt_succ_self u)
      ((Nat.le_mul_of_pos_right (u+1) (NeZero.pos k)).trans (Nat.le_add_right _ _))
  obtain ⟨t,ht,hi⟩ := unbounded (a+j)
  obtain ⟨s,lo,_,pos,hs⟩ := reach181 (budget182 income spend) (a := a) (t := t) (j := j)
    (by omega) hj (by omega)
  refine ⟨s,lo,service184 income spend k i s pos ?_⟩
  rw [hs]
  simp [j,Nat.add_mod,Nat.mod_eq_of_lt i.isLt]
#print axioms fair184

theorem dry184 (N : ℕ) (dry : ∀ s > N, income s ≤ spend s) (t : ℕ) (ht : N < t) :
    Set.range (batch184 income spend k t) = ∅ := by
  have eq : budget182 income spend t = 0 := Nat.sub_eq_zero_of_le (dry t ht)
  ext i
  constructor
  · rintro ⟨j,rfl⟩
    have pos : 0 < budget182 income spend t :=
      lt_of_le_of_lt (Nat.zero_le _) (lt_of_lt_of_le j.isLt (min_le_right _ _))
    exact (Nat.ne_of_gt pos eq).elim
  · simp
#print axioms dry184


theorem returns184 (again : ∀ N, ∃ s > N, 0 < budget182 income spend s) :
    ∀ n, ∃ t ≥ n, n ≤ ticks181 (budget182 income spend) t := by
  intro n
  induction n with
  | zero => exact ⟨0,le_rfl,Nat.zero_le _⟩
  | succ n ih =>
    obtain ⟨t,ht,hi⟩ := ih
    obtain ⟨s,lo,pos⟩ := again t
    cases s with
    | zero => omega
    | succ s =>
      have h : t ≤ s := Nat.le_of_lt_succ lo
      refine ⟨s+1,by omega,?_⟩
      rw [ticks181,if_pos pos,clock182 income spend h]
      omega
#print axioms returns184

theorem reconnect184 (i : Fin k) :
    (∀ a, ∃ s > a, i ∈ Set.range (batch184 income spend k s)) ↔
      ∀ N, ∃ s > N, spend s < income s := by
  constructor
  · intro all N
    obtain ⟨s,lo,⟨j,_⟩⟩ := all N
    have pos := (lt_of_lt_of_le (lt_of_le_of_lt (Nat.zero_le _) j.isLt)
      (min_le_right k (budget182 income spend s)))
    exact ⟨s,lo,Nat.sub_pos_iff_lt.mp pos⟩
  · intro again
    refine fair184 income spend k ?_ i
    apply returns184
    intro N
    obtain ⟨s,lo,h⟩ := again N
    exact ⟨s,lo,Nat.sub_pos_iff_lt.mpr h⟩
#print axioms reconnect184

end Service
end
end KUOS.Architecture.DependentOriginationEtaV184
