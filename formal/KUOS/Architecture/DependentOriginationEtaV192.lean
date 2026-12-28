import KUOS.Architecture.DependentOriginationEtaV191

/-! Rotation periods, central cyclic subgroups and coherent cones.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV192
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

section Groups
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B C E M N S : D}
  {p : A ⟶ B} {q : C ⟶ E} {x y : M ⟶ N}

def move192 {Z : Type*} [Category Z] {x y : Z} (u : x ≅ y) :
    CategoryTheory.Aut y →* CategoryTheory.Aut x where
  toFun g := u ≪≫ g ≪≫ u.symm
  map_one' := by
    apply Iso.ext
    change u.hom ≫ 𝟙 _ ≫ u.inv = 𝟙 _
    simp
  map_mul' g h := by
    apply Iso.ext
    change u.hom ≫ (h.hom ≫ g.hom) ≫ u.inv =
      (u.hom ≫ h.hom ≫ u.inv) ≫ u.hom ≫ g.hom ≫ u.inv
    simp
#print axioms move192

theorem mono192 {Z : Type*} [Category Z] {x y : Z} (u : x ≅ y) :
    Function.Injective (move192 u) := by
  intro g h e
  have f := congrArg Iso.hom e
  change u.hom ≫ g.hom ≫ u.inv = u.hom ≫ h.hom ≫ u.inv at f
  exact Iso.ext ((cancel_mono u.inv).mp ((cancel_epi u.hom).mp f))
#print axioms mono192

def pre192 (k : S ⟶ M) (g : M ⟶ N) :
    CategoryTheory.Aut g →* CategoryTheory.Aut (k ≫ g) where
  toFun t := Bicategory.whiskerLeftIso k t
  map_one' := Iso.ext (Bicategory.whiskerLeft_id k g)
  map_mul' t s := Iso.ext (Bicategory.whiskerLeft_comp k s.hom t.hom)
#print axioms pre192

theorem faithful192 (k : S ⟶ M) (hk : invertible180 k) (g : M ⟶ N) :
    Function.Injective (pre192 k g) := by
  intro s t e
  have inv := inverse190 k hk
  exact (left190 k inv.choose (Classical.choice inv.choose_spec.1) s).symm.trans
    ((congrArg (read190 k inv.choose (Classical.choice inv.choose_spec.1)) e).trans
      (left190 k inv.choose (Classical.choice inv.choose_spec.1) t))
#print axioms faithful192

theorem relocate192 {U V : D} {z : U ⟶ V} (u : Link p x) (w : Link p z) (l : Link p p) :
    ∃ f : CategoryTheory.Aut x →* CategoryTheory.Aut z, Function.Injective f ∧
      f (frame183 u u l) = frame183 w w l := by
  obtain ⟨⟨a⟩,⟨b⟩,i⟩ := u
  obtain ⟨⟨c⟩,⟨d⟩,j⟩ := w
  cases a
  cases b
  cases c
  cases d
  obtain ⟨⟨_⟩,⟨_⟩,s⟩ := l
  refine ⟨move192 (j.symm ≪≫ i),mono192 _,?_⟩
  apply Iso.ext
  change (j.inv ≫ i.hom) ≫ (i.inv ≫ s.hom ≫ i.hom) ≫ i.inv ≫ j.hom =
    j.inv ≫ s.hom ≫ j.hom
  simp
#print axioms relocate192

theorem embed192 {U V : D} {z z' : U ⟶ V} (u : Link p x) (v : Link q y)
    (w : Link p z) (w' : Link q z') (s t : Link p q)
    {P : D} (k : M ⟶ P) (hk : invertible180 k) (g : P ⟶ N) (r : x ≅ k ≫ g)
    (δ : CategoryTheory.Aut g)
    (eq : frame183 u v s ≪≫ (frame183 u v t).symm =
      r ≪≫ Bicategory.whiskerLeftIso k δ ≪≫ r.symm) :
    ∃ f : CategoryTheory.Aut g →* CategoryTheory.Aut z, Function.Injective f ∧
      f δ = frame183 w w' s ≪≫ (frame183 w w' t).symm := by
  obtain ⟨b,hb,e⟩ := relocate192 u w (linkChain s (unshift t))
  rw [← reverse183,chain183] at eq
  rw [eq] at e
  refine ⟨b.comp ((move192 r).comp (pre192 k g)),
    hb.comp ((mono192 r).comp (faithful192 k hk g)),?_⟩
  rw [← reverse183,chain183]
  exact e
#print axioms embed192

theorem central192 {G H : Type*} [Group G] [Group H] (f : G →* H) (inj : Function.Injective f)
    (ab : ∀ a b : H, a * b = b * a) (g : G) :
    Subgroup.zpowers g ≤ Subgroup.center G := by
  intro x _
  rw [Subgroup.mem_center_iff]
  intro y
  apply inj
  rw [map_mul,map_mul,ab]
#print axioms central192

theorem period192 {G H : Type*} [Group G] [Group H] (f : G →* H) (inj : Function.Injective f)
    (g : G) (n : ℕ) : orderOf g ∣ n ↔ (f g) ^ n = 1 := by
  rw [orderOf_dvd_iff_pow_eq_one,← map_pow,← map_one f,inj.eq_iff]
#print axioms period192

theorem scalar192 (h : invertible180 p) (probe : probe181 A) (g : CategoryTheory.Aut p) :
    g = 1 := by
  obtain ⟨e,rfl⟩ := h
  apply inject180 e
  exact (rigid181 probe).elim _ _
#print axioms scalar192
end Groups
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

set_option maxHeartbeats 1700000


local notation "R₀" => DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d
local notation "R₁" => DependentOriginationEtaV158.Bracket.fork a (.fork b (.fork c d))
local notation "Δ" => defect190 hc f a b c d
variable (le : i ≤ m)
local notation "P₂" => path2 hc (G a).change (G b).change (G c).change (G d).change

def circuit192 : CategoryTheory.Aut (path159 hc f R₀ le) :=
  (spin161 hc f le (.left (.top a b c) d) ≪≫ spin161 hc f le (.top a (.fork b c) d) ≪≫
    spin161 hc f le (.right a (.top b c d))) ≪≫
    (spin161 hc f le (.top (.fork a b) c d) ≪≫ spin161 hc f le (.top a b (.fork c d))).symm
#print axioms circuit192
local notation "Q₀" => circuit192 hc f a b c d le

theorem inside192 : Q₀ ∈ holonomy186 hc f le R₀ := by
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
  exact Route160.cat ht (.back hs)
#print axioms inside192

theorem transport192 :
    ∃ φ : CategoryTheory.Aut P₂ →* CategoryTheory.Aut (path159 hc f R₀ le),
      Function.Injective φ ∧ φ Δ = Q₀ := by
  let k₀ := prefix190 hc (G a) (G b) (G c) (G d)
  let u := seed190 hc (G a) (G b) (G c) (G d)
  let A := Bicategory.whiskerLeftIso k₀ (transported10 hc (G a).change (G b).change (G c).change (G d).change)
  let B := Bicategory.whiskerLeftIso k₀ (transported21 hc (G a).change (G b).change (G c).change (G d).change)
  let D := Bicategory.whiskerLeftIso k₀ (transported40 hc (G a).change (G b).change (G c).change (G d).change)
  let E₀ := Bicategory.whiskerLeftIso k₀ (transported34 hc (G a).change (G b).change (G c).change (G d).change)
  let s := next189 (next189 u (L (.top (.fork a b) c d)) D) (L (.top a b (.fork c d))) E₀
  let r := A.symm ≪≫ B.symm
  have step {u v : Br i m} (n : Spin161 u v) :
      spin161 hc f le n = frame183 (shift159 hc f u le) (shift159 hc f v le) (L n) := rfl
  unfold circuit192
  simp only [step,chain183]
  exact embed192 u s (shift159 hc f R₀ le) (shift159 hc f R₁ le)
    (linkChain (L (.left (.top a b c) d))
      (linkChain (L (.top a (.fork b c) d)) (L (.right a (.top b c d)))))
    (linkChain (L (.top (.fork a b) c d)) (L (.top a b (.fork c d))))
    k₀ (invert190 hc f a b c d) _ r Δ (real191 hc f a b c d)
#print axioms transport192

theorem classify192 :
    Subgroup.zpowers Δ ≤ Subgroup.center (CategoryTheory.Aut P₂) ∧
    (∀ n : ℕ, orderOf Δ ∣ n ↔ circuit192 hc f a b c d (span158 R₀).le ^ n = 1) := by
  let e := (span158 R₀).le
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d e
  refine ⟨central192 φ inj (fun x y => commute180 (path180 hc f e R₀) y x) _,?_⟩
  intro n
  exact (period192 φ inj Δ n).trans (by rw [hφ])
#print axioms classify192

theorem test192 (n : ℕ) :
    Δ ^ n = 1 ↔ ∀ (A : Extensions (J m) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f R₀ le)).app A).hom) →
      (observeGroup186 hc f le A u R₀ Q₀) ^ n = 1 := by
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d le
  rw [← orderOf_dvd_iff_pow_eq_one,period192 φ inj,hφ]
  constructor
  · intro eq A u _
    rw [← map_pow,eq,map_one]
  intro h
  exact detect187 hc f le R₀ _ (fun A u hu => (map_pow _ _ _).trans (h A u hu))
#print axioms test192

theorem witness192 (bad : Δ ≠ 1) :
    ∃ (A : Extensions (J m) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f R₀ le)).app A).hom) ∧
      ∀ n : ℕ, (observeGroup186 hc f le A u R₀ Q₀) ^ n ≠ 1 ∨
        (observeGroup186 hc f le A u R₀ Q₀) ^ (n+1) ≠ 1 := by
  by_contra! no
  apply bad
  have hh := (test192 hc f a b c d le 1).mpr (by
    intro A u hu
    obtain ⟨n,s,t⟩ := no A u hu
    rw [pow_one]
    exact powers191 _ n s t)
  simpa only [pow_one] using hh
#print axioms witness192

theorem intrinsic192 (probe : probe181 (prefix158 (source158 hc f) i m le)) (n : ℕ) :
    Δ ^ n = 1 ∧ Δ ^ (n+1) = 1 := by
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d le
  have eq : Δ = 1 := inj (hφ.trans ((scalar192 (path180 hc f le R₀) probe Q₀).trans (map_one φ).symm))
  simp [eq]
#print axioms intrinsic192

theorem interval192 (probe : ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ e : s ≤ t,
    probe181 (prefix158 (source158 hc f) s t e)) :
    pent188 hc f i j ∧ (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) := by
  have ok : flat190 hc f i j := by
    intro s t u v w lo hi p q r z
    let e := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) r) z)).le
    obtain ⟨h₂,h₃⟩ := intrinsic192 hc f p q r z e (probe lo hi e) 2
    exact powers191 _ 2 h₂ h₃
  exact ⟨(pent190 hc f).mpr ok,(group190 hc f).mp ok⟩
#print axioms interval192
end Compare

end
end KUOS.Architecture.DependentOriginationEtaV192
