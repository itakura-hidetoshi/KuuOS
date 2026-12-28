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

theorem count192 (g : A ⟶ A) (m : g ⟶ 𝟙 A) [Epi m] (z : CategoryTheory.Aut (𝟙 A)) :
    orderOf z ∣ Nat.card (CategoryTheory.Aut g) := by
  let f := (move192 (ρ_ g).symm).comp (pre192 g (𝟙 A))
  have inj : Function.Injective f := by
    intro x y eq
    change act181 x g = act181 y g at eq
    have h := actNatural181 x m
    have k := actNatural181 y m
    rw [actId181,eq] at h
    rw [actId181] at k
    exact Iso.ext ((cancel_epi m).mp (h.trans k.symm))
  exact (period192 f inj z _).mpr pow_card_eq_one'
#print axioms count192

theorem coprime192 (g h : A ⟶ A) (m : g ⟶ 𝟙 A) (n : h ⟶ 𝟙 A) [Epi m] [Epi n]
    (co : Nat.Coprime (Nat.card (CategoryTheory.Aut g)) (Nat.card (CategoryTheory.Aut h))) :
    probe181 A := by
  refine ⟨A,𝟙 A,𝟙 A,⟨ρ_ _⟩,?_⟩
  intro z _
  have d := Nat.dvd_gcd (count192 g m z) (count192 h n z)
  rw [co.gcd_eq_one] at d
  have p := orderOf_dvd_iff_pow_eq_one.mp d
  rw [pow_one] at p
  exact p
#print axioms coprime192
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


variable (le : i ≤ m)

def circuit192 : CategoryTheory.Aut (path159 hc f (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) le) :=
  (spin161 hc f le (.left (.top a b c) d) ≪≫ spin161 hc f le (.top a (.fork b c) d) ≪≫
    spin161 hc f le (.right a (.top b c d))) ≪≫
    (spin161 hc f le (.top (.fork a b) c d) ≪≫ spin161 hc f le (.top a b (.fork c d))).symm
#print axioms circuit192

theorem inside192 : (circuit192 hc f a b c d le) ∈ holonomy186 hc f le (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) := by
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
    ∃ φ : CategoryTheory.Aut (path2 hc (G a).change (G b).change (G c).change (G d).change) →* CategoryTheory.Aut (path159 hc f (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) le),
      Function.Injective φ ∧ φ (defect190 hc f a b c d) = (circuit192 hc f a b c d le) := by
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
  exact embed192 u s (shift159 hc f (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) le) (shift159 hc f (DependentOriginationEtaV158.Bracket.fork a (.fork b (.fork c d))) le)
    (linkChain (L (.left (.top a b c) d))
      (linkChain (L (.top a (.fork b c) d)) (L (.right a (.top b c d)))))
    (linkChain (L (.top (.fork a b) c d)) (L (.top a b (.fork c d))))
    k₀ (invert190 hc f a b c d) _ r (defect190 hc f a b c d) (real191 hc f a b c d)
#print axioms transport192

theorem classify192 :
    Subgroup.zpowers (defect190 hc f a b c d) ≤ Subgroup.center (CategoryTheory.Aut (path2 hc (G a).change (G b).change (G c).change (G d).change)) ∧
    (∀ n : ℕ, orderOf (defect190 hc f a b c d) ∣ n ↔ circuit192 hc f a b c d (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d)).le ^ n = 1) := by
  let e := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d)).le
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d e
  refine ⟨central192 φ inj (fun x y => commute180 (path180 hc f e (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d)) y x) _,?_⟩
  intro n
  exact (period192 φ inj (defect190 hc f a b c d) n).trans (by rw [hφ])
#print axioms classify192

theorem test192 (n : ℕ) :
    (defect190 hc f a b c d) ^ n = 1 ↔ ∀ (A : Extensions (J m) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) le)).app A).hom) →
      (observeGroup186 hc f le A u (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) (circuit192 hc f a b c d le)) ^ n = 1 := by
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d le
  rw [← orderOf_dvd_iff_pow_eq_one,period192 φ inj,hφ]
  constructor
  · intro eq A u _
    rw [← map_pow,eq,map_one]
  intro h
  exact detect187 hc f le (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) _ (fun A u hu => (map_pow _ _ _).trans (h A u hu))
#print axioms test192

theorem witness192 (bad : (defect190 hc f a b c d) ≠ 1) :
    ∃ (A : Extensions (J m) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) le)).app A).hom) ∧
      ∀ n : ℕ, (observeGroup186 hc f le A u (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) (circuit192 hc f a b c d le)) ^ n ≠ 1 ∨
        (observeGroup186 hc f le A u (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) (circuit192 hc f a b c d le)) ^ (n+1) ≠ 1 := by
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
    (defect190 hc f a b c d) ^ n = 1 ∧ (defect190 hc f a b c d) ^ (n+1) = 1 := by
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d le
  have eq : (defect190 hc f a b c d) = 1 := inj (hφ.trans ((scalar192 (path180 hc f le (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d)) probe (circuit192 hc f a b c d le)).trans (map_one φ).symm))
  simp [eq]
#print axioms intrinsic192


theorem arithmetic192
    (g h : prefix158 (source158 hc f) i m le ⟶ prefix158 (source158 hc f) i m le)
    (s : g ⟶ 𝟙 _) (t : h ⟶ 𝟙 _) [Epi s] [Epi t]
    (co : Nat.Coprime (Nat.card (CategoryTheory.Aut g)) (Nat.card (CategoryTheory.Aut h))) :
    (defect190 hc f a b c d) ^ 2 = 1 ∧ (defect190 hc f a b c d) ^ 3 = 1 ∧
      actual190 hc f a b c d =
        (transported32 hc (G a).change (G b).change (G c).change (G d).change).symm := by
  obtain ⟨sq,cu⟩ := intrinsic192 hc f a b c d le (coprime192 g h s t co) 2
  exact ⟨sq,cu,(identity190 hc f a b c d).mp (powers191 _ 2 sq cu)⟩
#print axioms arithmetic192

theorem size192 :
    Nat.card (Subgroup.zpowers (defect190 hc f a b c d)) =
      orderOf (circuit192 hc f a b c d le) := by
  rw [Nat.card_zpowers]
  obtain ⟨φ,inj,hφ⟩ := transport192 hc f a b c d le
  rw [← hφ]
  exact Nat.dvd_antisymm
    ((period192 φ inj _ _).mpr (pow_orderOf_eq_one _))
    (orderOf_dvd_iff_pow_eq_one.mpr (by rw [← map_pow,pow_orderOf_eq_one,map_one]))
#print axioms size192

theorem alternatives192 :
    let δ := defect190 hc f a b c d
    δ = 1 ∨ (∃ n : ℕ, 2 ≤ n ∧ orderOf δ = n ∧
      ∀ t : ℕ, (circuit192 hc f a b c d le) ^ t = 1 ↔ n ∣ t) ∨
    (orderOf δ = 0 ∧ Function.Injective (fun t : ℕ => (circuit192 hc f a b c d le) ^ t)) := by
  dsimp only
  have h := size192 hc f a b c d le
  rw [Nat.card_zpowers] at h
  by_cases e : orderOf (defect190 hc f a b c d) = 0
  · exact Or.inr (Or.inr ⟨e,fun _ _ q => (pow_inj_iff_of_orderOf_eq_zero (h.symm.trans e)).mp q⟩)
  by_cases o : orderOf (defect190 hc f a b c d) = 1
  · exact Or.inl (orderOf_eq_one_iff.mp o)
  refine Or.inr (Or.inl ⟨orderOf (defect190 hc f a b c d),by omega,rfl,?_⟩)
  intro t
  rw [h,orderOf_dvd_iff_pow_eq_one]
#print axioms alternatives192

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

set_option maxHeartbeats 1600000
section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (F : Pseudofunctor I B) {T S R : B}

structure Laws192 (Y : ∀ i, T ⟶ F.obj i)
    (e : ∀ {i j} (a : i ⟶ j), Y i ≫ F.map a ≅ Y j) : Prop where
  coh : ∀ {i j k} (a : i ⟶ j) (b : j ⟶ k),
      (e a).hom ▷ F.map b ≫ (e b).hom =
        (α_ (Y i) (F.map a) (F.map b)).hom ≫ Y i ◁ (F.mapComp a b).inv ≫ (e (a ≫ b)).hom
  nat : ∀ {i j} {a b : i ⟶ j} (η : a ⟶ b), Y i ◁ F.map₂ η ≫ (e b).hom = (e a).hom
  unit : ∀ i, Y i ◁ (F.mapId i).hom ≫ (ρ_ (Y i)).hom = (e (𝟙 i)).hom
#print axioms Laws192

structure Cone192 (T : B) where
  leg : ∀ i, T ⟶ F.obj i
  cell : ∀ {i j} (a : i ⟶ j), leg i ≫ F.map a ≅ leg j
  law : Laws192 F leg cell
#print axioms Cone192

instance cat192 : Category (Cone192 F T) where
  Hom Y Z := maps190 F.obj (fun a => F.map a) Y.leg Z.leg Y.cell Z.cell
  id Y := ⟨fun i => 𝟙 (Y.leg i),by intros; simp⟩
  comp f g := ⟨fun i => f.val i ≫ g.val i,by
    intro i j a
    rw [Bicategory.comp_whiskerRight,Category.assoc,g.property,← Category.assoc,f.property,Category.assoc]⟩
  id_comp f := by apply Subtype.ext; funext i; exact Category.id_comp _
  comp_id f := by apply Subtype.ext; funext i; exact Category.comp_id _
  assoc f g h := by apply Subtype.ext; funext i; exact Category.assoc _ _ _
#print axioms cat192


def preCone192 (u : S ⟶ T) (Y : Cone192 F T) : Cone192 F S where
  leg i := u ≫ Y.leg i
  cell {i j} a := α_ u (Y.leg i) (F.map a) ≪≫ Bicategory.whiskerLeftIso u (Y.cell a)
  law := by
    constructor
    · intro i j k a b
      change ((α_ u (Y.leg i) (F.map a)).hom ≫ u ◁ (Y.cell a).hom) ▷ F.map b ≫
        (α_ u (Y.leg j) (F.map b)).hom ≫ u ◁ (Y.cell b).hom =
        (α_ (u ≫ Y.leg i) (F.map a) (F.map b)).hom ≫
          (u ≫ Y.leg i) ◁ (F.mapComp a b).inv ≫
          (α_ u (Y.leg i) (F.map (a ≫ b))).hom ≫ u ◁ (Y.cell (a ≫ b)).hom
      rw [Bicategory.comp_whiskerRight,Category.assoc,
        ← Category.assoc ((u ◁ (Y.cell a).hom) ▷ F.map b),
        Bicategory.associator_naturality_middle,Category.assoc,
        ← Bicategory.whiskerLeft_comp,Y.law.coh,Bicategory.whiskerLeft_comp,
        Bicategory.whiskerLeft_comp,← Category.assoc (α_ u (Y.leg i ≫ F.map a) (F.map b)).hom,
        ← Category.assoc,Bicategory.pentagon,Category.assoc,
        ← Category.assoc ((u ≫ Y.leg i) ◁ (F.mapComp a b).inv),
        Bicategory.associator_naturality_right,Category.assoc]
    · intro i j a b η
      change (u ≫ Y.leg i) ◁ F.map₂ η ≫ (α_ u (Y.leg i) (F.map b)).hom ≫ u ◁ (Y.cell b).hom =
        (α_ u (Y.leg i) (F.map a)).hom ≫ u ◁ (Y.cell a).hom
      rw [← Category.assoc,Bicategory.associator_naturality_right,Category.assoc,
        ← Bicategory.whiskerLeft_comp,Y.law.nat]
    · intro i
      change (u ≫ Y.leg i) ◁ (F.mapId i).hom ≫ (ρ_ (u ≫ Y.leg i)).hom =
        (α_ u (Y.leg i) (F.map (𝟙 i))).hom ≫ u ◁ (Y.cell (𝟙 i)).hom
      rw [← Y.law.unit,Bicategory.whiskerLeft_comp]
      bicategory
#print axioms preCone192

def pull192 (u : S ⟶ T) : Cone192 F T ⥤ Cone192 F S where
  obj := preCone192 F u
  map {Y Z} f := ⟨fun i => u ◁ f.val i,by
    intro i j a
    change (u ◁ f.val i) ▷ F.map a ≫ (α_ u (Z.leg i) (F.map a)).hom ≫ u ◁ (Z.cell a).hom =
      ((α_ u (Y.leg i) (F.map a)).hom ≫ u ◁ (Y.cell a).hom) ≫ u ◁ f.val j
    rw [← Category.assoc,Bicategory.associator_naturality_middle,Category.assoc,
      ← Bicategory.whiskerLeft_comp,f.property,Bicategory.whiskerLeft_comp,Category.assoc]⟩
  map_id Y := by
    apply Subtype.ext
    funext i
    exact Bicategory.whiskerLeft_id u (Y.leg i)
  map_comp f g := by
    apply Subtype.ext
    funext i
    exact Bicategory.whiskerLeft_comp u (f.val i) (g.val i)
#print axioms pull192

def iso192 {Y Z : Cone192 F T} (u : ∀ i, Y.leg i ≅ Z.leg i)
    (h : ∀ {i j} (a : i ⟶ j), (u i).hom ▷ F.map a ≫ (Z.cell a).hom =
      (Y.cell a).hom ≫ (u j).hom) : Y ≅ Z := by
  let f : Y ⟶ Z := ⟨fun i => (u i).hom,h⟩
  let g : Z ⟶ Y := ⟨fun i => (u i).inv,by
    intro i j a
    apply (cancel_epi ((u i).hom ▷ F.map a)).mp
    rw [← Category.assoc,← Bicategory.comp_whiskerRight,Iso.hom_inv_id,
      ← Category.assoc ((u i).hom ▷ F.map a),h]
    simp⟩
  refine ⟨f,g,?_,?_⟩
  · apply Subtype.ext
    funext i
    exact (u i).hom_inv_id
  · apply Subtype.ext
    funext i
    exact (u i).inv_hom_id
#print axioms iso192

variable (r : I) (P : Cone192 F (F.obj r))
def realize192 (T : B) : (T ⟶ F.obj r) ⥤ Cone192 F T where
  obj x := preCone192 F x P
  map m := ⟨fun i => m ▷ P.leg i,fun a =>
    lift187 F.obj r (fun a => F.map a) P.leg P.cell m a⟩
  map_id x := by
    apply Subtype.ext
    funext i
    exact Bicategory.id_whiskerRight x (P.leg i)
  map_comp f g := by
    apply Subtype.ext
    funext i
    exact Bicategory.comp_whiskerRight f g (P.leg i)
#print axioms realize192

def left192 (u : S ⟶ T) (R : B) : (T ⟶ R) ⥤ (S ⟶ R) where
  obj x := u ≫ x
  map m := u ◁ m
  map_id x := Bicategory.whiskerLeft_id u x
  map_comp f g := Bicategory.whiskerLeft_comp u f g
#print axioms left192

def pseudo192 (u : S ⟶ T) :
    left192 u (F.obj r) ⋙ realize192 F r P S ≅ realize192 F r P T ⋙ pull192 F u := by
  refine NatIso.ofComponents (fun x => iso192 F (Y := preCone192 F (u ≫ x) P)
    (Z := preCone192 F u (preCone192 F x P)) (fun i => α_ u x (P.leg i))
      (fun a => base189 F.obj r (fun a => F.map a) P.leg P.cell u x a)) ?_
  · intro x y η
    apply Subtype.ext
    funext i
    change (u ◁ η) ▷ P.leg i ≫ (α_ u y (P.leg i)).hom =
      (α_ u x (P.leg i)).hom ≫ u ◁ (η ▷ P.leg i)
    bicategory
#print axioms pseudo192

theorem unit192 (x : T ⟶ F.obj r) (i : I) :
    (α_ (𝟙 T) x (P.leg i)).hom ≫ (λ_ (x ≫ P.leg i)).hom =
      (λ_ x).hom ▷ P.leg i := by bicategory
#print axioms unit192

theorem two192 {u v : S ⟶ T} (η : u ⟶ v) (x : T ⟶ F.obj r) (i : I) :
    (η ▷ x) ▷ P.leg i ≫ (α_ v x (P.leg i)).hom =
      (α_ u x (P.leg i)).hom ≫ η ▷ (x ≫ P.leg i) := by bicategory
#print axioms two192

theorem comp192 (v : R ⟶ S) (u : S ⟶ T) (x : T ⟶ F.obj r) (i : I) :
    (α_ v u x).hom ▷ P.leg i ≫ (α_ v (u ≫ x) (P.leg i)).hom ≫ v ◁ (α_ u x (P.leg i)).hom =
      (α_ (v ≫ u) x (P.leg i)).hom ≫ (α_ v u (x ≫ P.leg i)).hom :=
  change190 F.obj r P.leg v u x i
#print axioms comp192

variable (l : ∀ j, r ⟶ j) (m : ∀ {i j} (a : i ⟶ j), l i ≫ a ≅ l j)
variable (law : Laws192 F ((fun i => F.map (l i))) (root189 r F l m))
def apex192 (law : Laws192 F (fun i => F.map (l i)) (root189 r F l m)) : Cone192 F (F.obj r) := ⟨((fun i => F.map (l i))),root189 r F l m,law⟩
#print axioms apex192

theorem essential192 (Y : Cone192 F T) :
    ∃ x, Nonempty ((realize192 F r (apex192 F r l m law) T).obj x ≅ Y) := by
  obtain ⟨x,u,h⟩ := object189 r F l m Y.leg Y.cell Y.law.coh Y.law.nat
  exact ⟨x,⟨iso192 F (Y := preCone192 F x (apex192 F r l m law)) (Z := Y) u h⟩⟩
#print axioms essential192

def equivalence192 (law : Laws192 F ((fun i => F.map (l i))) (root189 r F l m)) (T : B) (e : l r ≅ 𝟙 r) : (T ⟶ F.obj r) ≌ Cone192 F T := by
  let U := realize192 F r (apex192 F r l m law) T
  let hom := represent188 F.obj r (fun a => F.map a) ((fun i => F.map (l i))) (root189 r F l m)
    (fun i => ⟨l i⟩) (F.map₂Iso e ≪≫ F.mapId r) (T := T)
  letI : U.Full := ⟨fun {x y} => (hom x y).surjective⟩
  letI : U.Faithful := ⟨fun {x y} => (hom x y).injective⟩
  letI : U.EssSurj := ⟨essential192 F r l m law⟩
  letI : U.IsEquivalence := ⟨inferInstance,inferInstance,inferInstance⟩
  exact U.asEquivalence
#print axioms equivalence192

theorem rootLaw192 (thin : ∀ i (x y : r ⟶ i), Subsingleton (x ⟶ y)) :
    Laws192 F ((fun i => F.map (l i))) (root189 r F l m) := by
  constructor
  · intro i j k a b
    have e : (α_ (l i) a b).inv ≫ (m a).hom ▷ b ≫ (m b).hom = (m (a ≫ b)).hom :=
      (thin k _ _).elim _ _
    change ((F.mapComp (l i) a).inv ≫ F.map₂ (m a).hom) ▷ F.map b ≫
      (F.mapComp (l j) b).inv ≫ F.map₂ (m b).hom =
      (α_ (F.map (l i)) (F.map a) (F.map b)).hom ≫ F.map (l i) ◁ (F.mapComp a b).inv ≫
      (F.mapComp (l i) (a ≫ b)).inv ≫ F.map₂ (m (a ≫ b)).hom
    rw [← e,PrelaxFunctor.map₂_comp,PrelaxFunctor.map₂_comp,F.map₂_whisker_right,
      Bicategory.comp_whiskerRight,Category.assoc]
    have w := F.mapComp_assoc_left_inv (l i) a b
    have t := congrArg (fun q => q ≫ (F.mapComp (l i ≫ a) b).hom ≫
        F.map₂ (m a).hom ▷ F.map b ≫ (F.mapComp (l j) b).inv ≫ F.map₂ (m b).hom) w
    simp only [Category.assoc,Iso.inv_hom_id_assoc] at t ⊢
    exact t
  · intro i j a b η
    have e : l i ◁ η ≫ (m b).hom = (m a).hom := (thin j _ _).elim _ _
    change F.map (l i) ◁ F.map₂ η ≫ (F.mapComp (l i) b).inv ≫ F.map₂ (m b).hom =
      (F.mapComp (l i) a).inv ≫ F.map₂ (m a).hom
    rw [← e,PrelaxFunctor.map₂_comp,F.map₂_whisker_left]
    simp only [Category.assoc,Iso.inv_hom_id_assoc]
  · intro i
    have e : (m (𝟙 i)).hom = (ρ_ (l i)).hom := (thin i _ _).elim _ _
    change F.map (l i) ◁ (F.mapId i).hom ≫ (ρ_ (F.map (l i))).hom =
      (F.mapComp (l i) (𝟙 i)).inv ≫ F.map₂ (m (𝟙 i)).hom
    rw [e,F.map₂_right_unitor,Iso.inv_hom_id_assoc]
#print axioms rootLaw192

def full192 (T : B) (e : l r ≅ 𝟙 r)
    (thin : ∀ i (x y : r ⟶ i), Subsingleton (x ⟶ y)) : (T ⟶ F.obj r) ≌ Cone192 F T :=
  equivalence192 F r l m (rootLaw192 F r l m thin) T e
#print axioms full192

def fullChange192 (u : S ⟶ T) (e : l r ≅ 𝟙 r)
    (thin : ∀ i (x y : r ⟶ i), Subsingleton (x ⟶ y)) :
    left192 u (F.obj r) ⋙ (full192 F r l m S e thin).functor ≅
    (full192 F r l m T e thin).functor ⋙ pull192 F u :=
  pseudo192 F r (apex192 F r l m (rootLaw192 F r l m thin)) u
#print axioms fullChange192
end Cones

end
end KUOS.Architecture.DependentOriginationEtaV192
