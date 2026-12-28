import KUOS.Architecture.DependentOriginationEtaV198

/-! Joint based pentagon subgroups and independent period bounds.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV198
open KUOS.Architecture.DependentOriginationEtaV197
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
open KUOS.Architecture.DependentOriginationEtaV195
open KUOS.Architecture.DependentOriginationEtaV196
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
set_option maxHeartbeats 16000000

section Local
variable {C : Type u} [Category.{u} C] [IsCofiltered C]
  {E : Type w} [Bicategory.{u,u} E] {K : Type u} [Category.{u} K]
  {J : GrothendieckTopology K}


theorem section199 (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsStack (dense197 C)] {x y : C} (g : y ⟶ x) (a : x ⟶ y)
    (e : a ≫ g = 𝟙 x) : (F.map g.op.toLoc).toFunctor.IsEquivalence := by
  letI : Mono (a ≫ g) := by rw [e]; infer_instance
  exact refineEquiv198 F g a
#print axioms section199

theorem local199 (p : Change J (dense197 C) E)
    (h : ∀ (Y : AdmissibleOnly (dense197 C) E) (x : Index K),
      ∃ z w v : C, ∃ (g : w ⟶ z) (a : v ⟶ w),
        Mono (a ≫ g) ∧ split197 p Y z ∧ Nonempty (w ⟶ (p.val.obj x).as.unop.unop)) :
    obs196 p := by
  apply (sieve197 p).mpr
  intro Y x
  obtain ⟨z,w,v,g,a,ha,hz,⟨b⟩⟩ := h Y x
  letI := ha
  exact ⟨w,b,forward197 p Y x b (back198 p Y g a hz)⟩
#print axioms local199

theorem observe199 (p : Change J (dense197 C) E)
    (h : ∀ (Y : AdmissibleOnly (dense197 C) E) (x : Index K),
      ∃ z w : C, ∃ (g : w ⟶ z) (a : z ⟶ w),
        a ≫ g = 𝟙 z ∧ split197 p Y z ∧ Nonempty (w ⟶ (p.val.obj x).as.unop.unop)) :
    coherent196 p := by
  apply (criterion196 p).mpr
  apply pull194 p
  apply observe196 p
  apply local199 p
  intro Y x
  obtain ⟨z,w,g,a,e,s,b⟩ := h Y x
  exact ⟨z,w,z,g,a,by rw [e]; infer_instance,s,b⟩
#print axioms observe199
end Local

section Groups
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {A B : D} {p : A ⟶ B}

def scalar199 (e : Bicategory.Equivalence A B) :
    CategoryTheory.Aut e.hom →* CategoryTheory.Aut (𝟙 A) where
  toFun := scalar180 e
  map_mul' x y := multiply180 e y x
  map_one' := by
    apply Iso.ext
    change e.unit.hom ≫ (𝟙 e.hom) ▷ e.inv ≫ e.unit.inv = 𝟙 _
    simp
#print axioms scalar199

theorem bound199 (hp : invertible180 p) (g : A ⟶ A) (m : g ⟶ 𝟙 A) [Epi m]
    (z : CategoryTheory.Aut p) : orderOf z ∣ Nat.card (CategoryTheory.Aut g) := by
  obtain ⟨e,rfl⟩ := hp
  exact (period192 (scalar199 e) (inject180 e) z _).mpr
    (orderOf_dvd_iff_pow_eq_one.mp (count192 g m (scalar199 e z)))
#print axioms bound199

theorem independent199 {Z : Type*} [Category Z] {x y : Z}
    (u v : x ≅ y) (ab : ∀ a b : CategoryTheory.Aut y, a * b = b * a)
    (z : CategoryTheory.Aut y) : move192 u z = move192 v z := by
  have h : (u.symm ≪≫ v) ≪≫ z = z ≪≫ (u.symm ≪≫ v) := ab z (u.symm ≪≫ v)
  have t := congrArg (fun a => u ≪≫ a ≪≫ v.symm) h
  apply Iso.ext
  have k := congrArg Iso.hom t
  change u.hom ≫ z.hom ≫ u.inv = v.hom ≫ z.hom ≫ v.inv
  simpa using k.symm
#print axioms independent199
end Groups
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true



section Based
variable (le : i ≤ m) (r : Br i m)
  (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
local notation "G" => gather159 hc f
local notation "D" => defect190 hc f a b c d

def based199 : CategoryTheory.Aut (path159 hc f r le) :=
  move192 (route165 hc f le (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) r).symm
    (circuit192 hc f a b c d le)
#print axioms based199

theorem choice199 (u : path159 hc f r le ≅
    path159 hc f (DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d) le) :
    move192 u (circuit192 hc f a b c d le) = based199 hc f le r a b c d :=
  independent199 u _ (fun x y => commute180 (path180 hc f le _) y x) _
#print axioms choice199

theorem basedMem199 : based199 hc f le r a b c d ∈ holonomy186 hc f le r := by
  let x : Br i m := .fork (.fork (.fork a b) c) d
  exact Route160.cat (.back (actual165 hc f le x r))
    (.cat (inside192 hc f a b c d le) (actual165 hc f le x r))
#print axioms basedMem199

theorem period199 (n : ℕ) :
    based199 hc f le r a b c d ^ n = 1 ↔ D ^ n = 1 := by
  obtain ⟨φ,inj,eq⟩ := transport192 hc f a b c d le
  unfold based199
  rw [← eq,← period192 _ (mono192 _),orderOf_dvd_iff_pow_eq_one,
    ← period192 φ inj,orderOf_dvd_iff_pow_eq_one]
#print axioms period199

theorem coordinate199 (n : ℕ) :
    based199 hc f le r a b c d ^ n = 1 ↔
      ∀ x, (embed197 _ D x) ^ n = 1 :=
  (period199 hc f le r a b c d n).trans (periods198 hc f a b c d n)
#print axioms coordinate199

theorem singleBound199 (g : prefix158 (source158 hc f) i m le ⟶
    prefix158 (source158 hc f) i m le) (s : g ⟶ 𝟙 _) [Epi s]
    (n : ℕ) (hn : Nat.card (CategoryTheory.Aut g) ∣ n) :
    ∀ x, (embed197 _ D x) ^ n = 1 := by
  let x : Br i m := .fork (.fork (.fork a b) c) d
  apply (coordinate199 hc f le x a b c d n).mp
  exact orderOf_dvd_iff_pow_eq_one.mp
    (dvd_trans (bound199 (path180 hc f le x) g s _) hn)
#print axioms singleBound199

theorem square199 (g : prefix158 (source158 hc f) i m le ⟶
    prefix158 (source158 hc f) i m le) (s : g ⟶ 𝟙 _) [Epi s]
    (hn : Nat.card (CategoryTheory.Aut g) ∣ 2) :
    ∀ x, (embed197 _ D x) ^ 2 = 1 :=
  singleBound199 hc f le a b c d g s 2 hn
#print axioms square199

theorem cube199 (g : prefix158 (source158 hc f) i m le ⟶
    prefix158 (source158 hc f) i m le) (s : g ⟶ 𝟙 _) [Epi s]
    (hn : Nat.card (CategoryTheory.Aut g) ∣ 3) :
    ∀ x, (embed197 _ D x) ^ 3 = 1 :=
  singleBound199 hc f le a b c d g s 3 hn
#print axioms cube199

def seeds199 : Set (CategoryTheory.Aut (path159 hc f r le)) :=
  {z | ∃ (s t u : ℕ) (p : Br i s) (q : Br s t) (v : Br t u) (w : Br u m),
      based199 hc f le r p q v w = z}
#print axioms seeds199

def joint199 : Subgroup (CategoryTheory.Aut (path159 hc f r le)) :=
  Subgroup.closure (seeds199 hc f le r)
#print axioms joint199

theorem least199 (H : Subgroup (CategoryTheory.Aut (path159 hc f r le))) :
    joint199 hc f le r ≤ H ↔ ∀ {s t u : ℕ} (p : Br i s) (q : Br s t)
      (v : Br t u) (w : Br u m), based199 hc f le r p q v w ∈ H := by
  rw [joint199,Subgroup.closure_le]
  constructor
  · intro h s t u p q v w
    exact h ⟨s,t,u,p,q,v,w,rfl⟩
  rintro h z ⟨s,t,u,p,q,v,w,rfl⟩
  exact h p q v w
#print axioms least199

theorem inside199 : joint199 hc f le r ≤ holonomy186 hc f le r :=
  (least199 hc f le r _).mpr (fun p q v w => basedMem199 hc f le r p q v w)
#print axioms inside199

theorem central199 : joint199 hc f le r ≤ Subgroup.center (CategoryTheory.Aut (path159 hc f r le)) := by
  intro z _
  rw [Subgroup.mem_center_iff]
  intro y
  exact commute180 (path180 hc f le r) z y
#print axioms central199

theorem normal199 : (joint199 hc f le r).Normal := by
  constructor
  intro z hz y
  rw [Subgroup.mem_center_iff.mp (central199 hc f le r hz) y,
    mul_assoc,mul_inv_cancel,mul_one]
  exact hz
#print axioms normal199


theorem rebase199 (q : Br i m) (u : path159 hc f q le ≅ path159 hc f r le) :
    move192 u (based199 hc f le r a b c d) = based199 hc f le q a b c d := by
  let x : Br i m := .fork (.fork (.fork a b) c) d
  let v := (route165 hc f le x r).symm
  refine Eq.trans ?_ (choice199 hc f le q a b c d (u ≪≫ v))
  change move192 u (move192 v _) = _
  apply Iso.ext
  change u.hom ≫ (v.hom ≫ (circuit192 hc f a b c d le).hom ≫ v.inv) ≫ u.inv =
    (u.hom ≫ v.hom) ≫ (circuit192 hc f a b c d le).hom ≫ v.inv ≫ u.inv
  simp only [Category.assoc]
#print axioms rebase199

theorem image199 (q : Br i m) (u : path159 hc f q le ≅ path159 hc f r le) :
    (joint199 hc f le r).map (move192 u) = joint199 hc f le q := by
  apply le_antisymm
  · apply Subgroup.map_le_iff_le_comap.mpr
    apply (least199 hc f le r _).mpr
    intro s t v p b₀ c₀ d₀
    change move192 u (based199 hc f le r p b₀ c₀ d₀) ∈ joint199 hc f le q
    rw [rebase199 hc f le r p b₀ c₀ d₀ q u]
    exact (least199 hc f le q _).mp le_rfl p b₀ c₀ d₀
  apply (least199 hc f le q _).mpr
  intro s t v p b₀ c₀ d₀
  exact ⟨_,(least199 hc f le r _).mp le_rfl p b₀ c₀ d₀,
    rebase199 hc f le r p b₀ c₀ d₀ q u⟩
#print axioms image199

theorem jointPower199 (n : ℕ) :
    (∀ z ∈ joint199 hc f le r, z ^ n = 1) ↔
      ∀ {s t u : ℕ} (p : Br i s) (q : Br s t) (v : Br t u) (w : Br u m),
        ∀ x, (embed197 _ (defect190 hc f p q v w) x) ^ n = 1 := by
  let H : Subgroup (CategoryTheory.Aut (path159 hc f r le)) :=
    { carrier := {z | z ^ n = 1}
      one_mem' := one_pow n
      mul_mem' := by
        intro x y hx hy
        have h : Commute x y := commute180 (path180 hc f le r) y x
        change x ^ n = 1 at hx
        change y ^ n = 1 at hy
        change (x * y) ^ n = 1
        rw [h.mul_pow,hx,hy,one_mul]
      inv_mem' := by
        intro x hx
        change x ^ n = 1 at hx
        change x⁻¹ ^ n = 1
        rw [inv_pow,hx,inv_one] }
  constructor
  · intro h s t u p q v w
    exact (coordinate199 hc f le r p q v w n).mp
      ((least199 hc f le r H).mp (fun {_} hz => h _ hz) p q v w)
  intro h z hz
  exact (least199 hc f le r H).mpr
    (fun p q v w => (coordinate199 hc f le r p q v w n).mpr (h p q v w)) hz
#print axioms jointPower199
end Based

def pair199 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (r : Br s t),
    ∀ z ∈ joint199 hc f e r, z ^ 2 = 1 ∧ z ^ 3 = 1
#print axioms pair199

theorem flat199 : pair199 hc f i j ↔ flat190 hc f i j := by
  constructor
  · intro h s t u v w lo hi a b c d
    let x : Br s w := .fork (.fork (.fork a b) c) d
    let e := (span158 x).le
    have p := h lo hi e x
    have q := (jointPower199 hc f e x 2).mp (fun z hz => (p z hz).1) a b c d
    have t₀ := (jointPower199 hc f e x 3).mp (fun z hz => (p z hz).2) a b c d
    exact powers191 _ 2 ((periods198 hc f a b c d 2).mpr q)
      ((periods198 hc f a b c d 3).mpr t₀)
  intro h s t lo hi e r z hz
  have g := inside199 hc f e r hz
  rw [(group190 hc f).mp h lo hi e r,Subgroup.mem_bot] at g
  simp [g]
#print axioms flat199

theorem pent199 : pent188 hc f i j ↔ pair199 hc f i j :=
  (pent190 hc f).trans (flat199 hc f).symm
#print axioms pent199

theorem joint199_iff : pair199 hc f i j ↔
    ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (r : Br s t), joint199 hc f e r = ⊥ := by
  constructor
  · intro h s t lo hi e r
    apply le_bot_iff.mp
    intro z hz
    obtain ⟨a,b⟩ := h lo hi e r z hz
    exact Subgroup.mem_bot.mpr (powers191 z 2 a b)
  intro h s t lo hi e r z hz
  rw [h lo hi e r,Subgroup.mem_bot] at hz
  simp [hz]
#print axioms joint199_iff


theorem failure199 : ¬ pent188 hc f i j ↔
    ∃ (s t u v w : ℕ), i ≤ s ∧ w ≤ j ∧
    ∃ (a : Br s t) (b : Br t u) (c : Br u v) (d : Br v w),
      ∃ x, (embed197 _ (defect190 hc f a b c d) x) ^ 2 ≠ 1 ∨
        (embed197 _ (defect190 hc f a b c d) x) ^ 3 ≠ 1 := by
  rw [pent198]
  constructor
  · intro bad
    by_contra no
    apply bad
    intro s t u v w lo hi a b c d x
    apply powers191 _ 2
    · by_contra e
      exact no ⟨s,t,u,v,w,lo,hi,a,b,c,d,x,Or.inl e⟩
    · by_contra e
      exact no ⟨s,t,u,v,w,lo,hi,a,b,c,d,x,Or.inr e⟩
  rintro ⟨s,t,u,v,w,lo,hi,a,b,c,d,x,h⟩ ok
  have e := ok lo hi a b c d x
  rcases h with h | h
  · exact h (by rw [e,one_pow])
  · exact h (by rw [e,one_pow])
#print axioms failure199

theorem allRoots199 : pent188 hc f i j ↔
    ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (r : Br s t),
      joint199 hc f e r = ⊥ :=
  (pent199 hc f).trans (joint199_iff hc f)
#print axioms allRoots199

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal199 (ok : pair199 hc f i j)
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
  exact universal190 hc f h r ((flat199 hc f).mp ok) F
#print axioms universal199

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV199
