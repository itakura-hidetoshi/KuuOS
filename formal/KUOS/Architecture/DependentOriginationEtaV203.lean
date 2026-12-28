import KUOS.Architecture.DependentOriginationEtaV202

/-! Rigid observations and detection on overlapping intervals.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV203
open KUOS.Architecture.DependentOriginationEtaV202
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV200
open KUOS.Architecture.DependentOriginationEtaV199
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






theorem self203 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E)
    (h : rigid196 d Y) (x : Index K) {w : C} (g : w ⟶ (d.val.obj x).as.unop.unop) :
    arrows196 d Y x g := by
  exact ⟨Y,𝟙 Y,Y.val.map g.op.op.toLoc,h,⟨ρ_ _⟩⟩
#print axioms self203

theorem total203 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E)
    (h : rigid196 d Y) (x : Index K) :
    (∀ z, split197 d Y z) ∧ Sieve.generate (arrows196 d Y x) = ⊤ := by
  have q := (single202 d Y x (𝟙 _)).mp (self203 d Y h x _)
  exact ⟨q,top201 d Y ⟨_,q (d.val.obj x).as.unop.unop⟩ x⟩
#print axioms total203
end Local

theorem unique203 {A B : Cat.{u,u}} (h : ∀ x : B, Subsingleton (x ≅ x))
    {p q : A ⟶ B} (m n : p ⟶ q) [IsIso m] [IsIso n] : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let a := (Cat.Hom.toNatIso (asIso m)).app x
  let b := (Cat.Hom.toNatIso (asIso n)).app x
  have e := (h _).elim (a ≪≫ b.symm) (Iso.refl _)
  have k := congrArg (fun r => r ≪≫ b) e
  have t : a = b := by simpa using k
  exact congrArg Iso.hom t
#print axioms unique203

section Constant
variable {C : Type u} [Category.{u} C] [IsCofiltered C]
  (W₀ : AdmissibleOnly (dense197 C) Cat.{u,u}) (t : C)
  (rig : ∀ x : W₀.val.obj ⟨op (op t)⟩, Subsingleton (x ≅ x))

def cone203 (rig : ∀ x : W₀.val.obj ⟨op (op t)⟩, Subsingleton (x ≅ x)) :
    W₀.val ⟶ fixed197 C (W₀.val.obj ⟨op (op t)⟩) where
  app X := (leg202 W₀ X.as.unop.unop t).choose.hom
  naturality {X Z} g :=
    (Classical.choice (compare202 W₀ (x := X.as.unop.unop) (t := t) _
      (W₀.val.map g ≫ (leg202 W₀ Z.as.unop.unop t).choose.hom)
      (leg202 W₀ X.as.unop.unop t).choose_spec
      (along202 W₀ g.as.unop.unop _ (leg202 W₀ Z.as.unop.unop t).choose_spec))).symm
  naturality_naturality {X Y f g} m := by
    have e := LocallyDiscrete.eq_of_hom m
    subst g
    have k : m = 𝟙 f := Subsingleton.elim _ _
    subst m
    simp
  naturality_id := by intros; exact unique203 rig _ _
  naturality_comp := by intros; exact unique203 rig _ _
#print axioms cone203

include rig in
theorem constant203 :
    Nonempty (Bicategory.Equivalence W₀.val (fixed197 C (W₀.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (cone203 W₀ t rig) ?_⟩
  intro X
  let p := (leg202 W₀ X.as.unop.unop t).choose
  let q := CategoryTheory.Equivalence.mk p.hom.toFunctor p.inv.toFunctor
    (Cat.Hom.toNatIso p.unit) (Cat.Hom.toNatIso p.counit)
  exact q.isEquivalence_functor
#print axioms constant203
end Constant

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true






section Four
variable (e : i ≤ i+4)
local notation "A" => DependentOriginationEtaV158.Bracket.tip i
local notation "B" => DependentOriginationEtaV158.Bracket.tip (i+1)
local notation "U" => DependentOriginationEtaV158.Bracket.tip (i+2)
local notation "V" => DependentOriginationEtaV158.Bracket.tip (i+3)


theorem rotate203 (r : Br i (i+4)) (u : path159 hc f r e ≅ path159 hc f (root202 i) e) :
    move192 u (generator201 hc f e (root202 i)) = generator201 hc f e r := by
  rw [direct202]
  exact choice199 hc f e r A B U V u
#print axioms rotate203

theorem reflect203 (r : Br i (i+4)) (u : path159 hc f r e ≅ path159 hc f (root202 i) e) :
    move192 u ((generator201 hc f e (root202 i))⁻¹) = generator201 hc f e r ↔
    generator201 hc f e r ^ 2 = 1 := by
  rw [map_inv,rotate203,square202,eq_comm]
#print axioms reflect203

theorem coordinates203 (r : Br i (i+4))
    (π : CategoryTheory.Aut (path159 hc f r e) →* Two194 × Three194) :
    left194 (π (generator201 hc f e r ^ 3)) = left194 (π (generator201 hc f e r)) ∧
    right194 (π (generator201 hc f e r ^ 4)) = right194 (π (generator201 hc f e r)) ∧
    left194 (π (generator201 hc f e r ^ 4)) = 1 ∧
    right194 (π (generator201 hc f e r ^ 3)) = 1 := by
  let z := π (generator201 hc f e r)
  have a : left194 z ^ 2 = 1 := cardPower202 _ independent194.1
  have b : right194 z ^ 3 = 1 := cardPower202 _ independent194.2.1
  simp only [map_pow]
  change left194 z ^ 3 = _ ∧ right194 z ^ 4 = _ ∧ left194 z ^ 4 = 1 ∧ right194 z ^ 3 = 1
  exact ⟨by rw [pow_succ,a,one_mul],by rw [pow_succ,b,one_mul],
    by rw [show (4 : ℕ) = 2 * 2 from rfl,pow_mul,a,one_pow],b⟩
#print axioms coordinates203

theorem fifth203 (r : Br i (i+4))
    (π : CategoryTheory.Aut (path159 hc f r e) →* Two194 × Three194)
    (sep : ∀ z ∈ joint199 hc f e r, π z = 1 → z = 1) :
    atom201 hc f i ↔
    ∀ (a : Extensions (J (i+4)) E) (x : Index (K i)),
      x ∈ core176 (((observe (path159 hc f r e)).app a).hom) →
      (observeGroup186 hc f e a x r (generator201 hc f e r)) ^ 5 = 1 := by
  rw [← period202]
  have h : atom201 hc f i ↔ generator201 hc f e r = 1 := by
    simpa only [atom201,generator201,pow_one] using (period199 hc f e r A B U V 1).symm
  rw [h]
  exact ⟨fun t => by rw [t,one_pow],fun t => powers191 _ 5 t (cross202 hc f e r π sep).2.2⟩
#print axioms fifth203
end Four

theorem obstruction203 : ∃ z : Two194 × Three194, z ^ 6 = 1 ∧ z ^ 5 ≠ 1 := by
  obtain ⟨z,h,_⟩ := noGo202
  have a : left194 z ^ 2 = 1 := cardPower202 _ independent194.1
  have b : right194 z ^ 3 = 1 := cardPower202 _ independent194.2.1
  have c : z ^ 6 = 1 := by
    apply independent194.2.2.2.2.1
    · rw [map_pow,show (6 : ℕ) = 2 * 3 from rfl,pow_mul,a,one_pow]
    rw [map_pow,show (6 : ℕ) = 3 * 2 from rfl,pow_mul,b,one_pow]
  exact ⟨z,c,fun q => h (by rw [powers191 z 5 q c,one_pow])⟩
#print axioms obstruction203

def restrict203 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+6 ≤ t → ∀ (e : s ≤ t) (r : Br s t),
    ∀ z ∈ joint199 hc f e r, z ≠ 1 →
      ∃ (a b : ℕ) (_ : s ≤ a) (_ : b ≤ t) (_ : a + (t-s) > b)
        (g : a ≤ b) (q : Br a b), ∃ y ∈ joint199 hc f g q, y ≠ 1
#print axioms restrict203

def windows203 (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+5 ≤ j →
    five202 hc f (.tip s) (.tip (s+1)) (.tip (s+2)) (.tip (s+3)) (.tip (s+4))
#print axioms windows203

theorem all203 : pent188 hc f i j ↔
    (∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s) ∧ windows203 hc f i j ∧ restrict203 hc f i j := by
  constructor
  · intro h
    obtain ⟨a,b⟩ := (all202 hc f).mp h
    refine ⟨a,fun s lo hi => b lo hi (.tip s) (.tip (s+1)) (.tip (s+2)) (.tip (s+3)) (.tip (s+4)),?_⟩
    intro s t lo hi _ e r z hz ne
    rw [(allRoots199 hc f).mp h lo hi e r] at hz
    exact (ne hz).elim
  rintro ⟨a,w,d⟩
  apply propagate201 hc f a
  intro s t lo hi len left right e r
  by_cases eq : t = s+5
  · subst t
    refine (allRoots199 hc f (i := s) (j := s+5)).mp ?_ le_rfl le_rfl e r
    apply (lengthFive202 hc f (i := s)).mpr
    exact ⟨a s lo (by omega),a (s+1) (by omega) hi,w s lo hi⟩
  apply le_bot_iff.mp
  intro z hz
  change z = 1
  by_contra ne
  obtain ⟨x,y,l,u,small,g,q,v,hv,nv⟩ := d lo hi (by omega) e r z hz ne
  have zero : joint199 hc f g q = ⊥ := by
    by_cases lt : y < t
    · exact (allRoots199 hc f).mp left l (by omega) g q
    exact (allRoots199 hc f).mp right (by omega) u g q
  rw [zero] at hv
  exact nv hv
#print axioms all203

theorem substitution203 (a : ∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s)
    (w : windows203 hc f i j) (d : restrict203 hc f i j) : block202 hc f i j :=
  ((all202 hc f).mp ((all203 hc f).mpr ⟨a,w,d⟩)).2
#print axioms substitution203

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal203 (atoms : ∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s)
    (w : windows203 hc f i j) (d : restrict203 hc f i j)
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
  exact universal202 hc f h r atoms (substitution203 hc f atoms w d) F
#print axioms universal203

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV203
