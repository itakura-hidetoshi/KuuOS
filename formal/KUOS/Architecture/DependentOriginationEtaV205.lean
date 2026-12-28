import KUOS.Architecture.DependentOriginationEtaV204

/-! Rigid extensions, cyclic cancellation and generator detection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV205
open KUOS.Architecture.DependentOriginationEtaV204
open KUOS.Architecture.DependentOriginationEtaV203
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



structure Mark205 (A : Cat.{u,u}) where
  obj : A
  root : Bool
#print axioms Mark205

section Marked
variable {A : Cat.{u,u}}

abbrev arrows205 (x y : Mark205 A) :=
  {f : x.obj ⟶ y.obj // y.root = true → x.root = true ∧ ∃ h : x.obj = y.obj, f = eqToHom h}
#print axioms arrows205

instance cat205 (B : Cat.{u,u}) : Category.{u} (Mark205 B) where
  Hom := arrows205
  id x := ⟨𝟙 x.obj,fun h => ⟨h,rfl,rfl⟩⟩
  comp f g := ⟨f.val ≫ g.val,by
    intro h
    obtain ⟨h₁,e,he⟩ := g.property h
    obtain ⟨h₂,d,hd⟩ := f.property h₁
    exact ⟨h₂,d.trans e,by rw [hd,he,eqToHom_trans]⟩⟩
  id_comp f := Subtype.ext (Category.id_comp f.val)
  comp_id f := Subtype.ext (Category.comp_id f.val)
  assoc f g h := Subtype.ext (Category.assoc f.val g.val h.val)
#print axioms cat205

def projection205 (B : Cat.{u,u}) : Mark205 B ⥤ B where
  obj x := x.obj
  map f := f.val
  map_id _ := rfl
  map_comp _ _ := rfl
#print axioms projection205

def section205 (B : Cat.{u,u}) : B ⥤ Mark205 B where
  obj x := ⟨x,false⟩
  map f := ⟨f,by simp⟩
  map_id _ := rfl
  map_comp _ _ := rfl
#print axioms section205

theorem root205 (x : Mark205 A) (h : x.root = true) (f : x ⟶ x) : f = 𝟙 x := by
  obtain ⟨_,e,he⟩ := f.property h
  exact Subtype.ext he
#print axioms root205

theorem force205 (m : 𝟭 (Mark205 A) ⟶ 𝟭 (Mark205 A)) (x : Mark205 A) :
    m.app x = 𝟙 x := by
  let y : Mark205 A := ⟨x.obj,true⟩
  let f : y ⟶ x := ⟨𝟙 x.obj,fun _ => ⟨rfl,rfl,rfl⟩⟩
  have h : f ≫ m.app x = m.app y ≫ f := m.naturality f
  have h₁ : f ≫ m.app x = f :=
    h.trans ((congrArg (fun g : y ⟶ y => g ≫ f) (root205 y rfl (m.app y))).trans
      (Category.id_comp f))
  have k : 𝟙 x.obj ≫ (projection205 A).map (m.app x) = 𝟙 x.obj :=
    congrArg (fun g : y ⟶ x => (projection205 A).map g) h₁
  have v : (projection205 A).map (m.app x) = 𝟙 x.obj :=
    (Category.id_comp ((projection205 A).map (m.app x))).symm.trans k
  exact Subtype.ext v
#print axioms force205

theorem rigid205 (B : Cat.{u,u}) :
    Subsingleton (𝟙 (Cat.of (Mark205 B)) ⟶ 𝟙 (Cat.of (Mark205 B))) := by
  constructor
  intro m n
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  exact (force205 (A := B) m.toNatTrans x).trans (force205 (A := B) n.toNatTrans x).symm
#print axioms rigid205

def retraction205 (B : Cat.{u,u}) :
    (section205 B).toCatHom ≫ (projection205 B).toCatHom ≅ 𝟙 B :=
  Iso.refl _
#print axioms retraction205
end Marked

section Site
variable {C : Type u} [SmallCategory C] [IsCofiltered C]
  {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem observe205 (Y : AdmissibleOnly (dense197 C) Cat.{u,u}) (t : C)
    (d : Change J (dense197 C) Cat.{u,u})
    (allowed : admissible (fixed197 C (Cat.of (Mark205 (Y.val.obj ⟨op (op t)⟩)))) (dense197 C))
    (e : Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op t)⟩)))
    (x : Index K) {w : C} (g : w ⟶ (d.val.obj x).as.unop.unop) :
    arrows196 d Y x g := by
  let B := Y.val.obj ⟨op (op t)⟩
  exact retract204 Y t d allowed (rigid205 B) e (projection205 B).toCatHom
    (section205 B).toCatHom (retraction205 B) x g
#print axioms observe205

variable [FinCategory C] [IsFiltered C]

theorem constant205 (Y : AdmissibleOnly (dense197 C) Cat.{u,u}) :
    ∃ t : C, Nonempty (Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op t)⟩))) := by
  let c := IsFiltered.cocone (𝟭 C)
  refine ⟨c.pt,constantEquiv201 c.pt (fun x => c.ι.app x) ?_ Y⟩
  intro x y f
  exact c.w f
#print axioms constant205

theorem split205 (d : Change J (dense197 C) Cat.{u,u}) (h : principal197 C) :
    obs196 d := by
  intro Y x
  obtain ⟨t,⟨e⟩⟩ := constant205 Y
  have a := observe205 Y t d (allowed197 h _) e x (𝟙 _)
  have sp := (single202 d Y x (𝟙 _)).mp a
  rw [top201 d Y ⟨_,sp (d.val.obj x).as.unop.unop⟩ x]
  exact (dense197 C).top_mem _
#print axioms split205
end Site

def laps205 {Z : Type*} [Category Z] {x y z w t : Z}
    (a : x ≅ y) (b : y ≅ z) (c : z ≅ w) (d : w ≅ t) (e : t ≅ x) : CategoryTheory.Aut x :=
    asAut204 (a ≪≫ b ≪≫ c ≪≫ d ≪≫ e) *
    move192 a ((b ≪≫ c ≪≫ d ≪≫ e) ≪≫ a) *
    move192 (a ≪≫ b) ((c ≪≫ d ≪≫ e) ≪≫ (a ≪≫ b)) *
    move192 (a ≪≫ b ≪≫ c) ((d ≪≫ e) ≪≫ (a ≪≫ b ≪≫ c)) *
    move192 (a ≪≫ b ≪≫ c ≪≫ d) (e ≪≫ (a ≪≫ b ≪≫ c ≪≫ d))
#print axioms laps205

theorem cancel205 {Z : Type*} [Category Z] {x y z w t : Z}
    (a : x ≅ y) (b : y ≅ z) (c : z ≅ w) (d : w ≅ t) (e : t ≅ x) :
    laps205 a b c d e = asAut204 (a ≪≫ b ≪≫ c ≪≫ d ≪≫ e) ^ 5 :=
  product204 a b c d e
#print axioms cancel205

theorem inverse205 {G : Type*} [Group G] (z : G) (six : z ^ 6 = 1) :
    z ^ 5 = z⁻¹ := by
  rw [← mul_eq_one_iff_eq_inv]
  exact (pow_succ z 5).symm.trans six
#print axioms inverse205

theorem obstruction205 : ∃ z : Two194 × Three194, z ^ 5 = z⁻¹ ∧ z ^ 5 ≠ 1 := by
  obtain ⟨z,h,n⟩ := obstruction203
  exact ⟨z,inverse205 z h,n⟩
#print axioms obstruction205

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000
section Four
variable (e : i ≤ i+4)
local notation "A" => DependentOriginationEtaV158.Bracket.tip i
local notation "B" => DependentOriginationEtaV158.Bracket.tip (i+1)
local notation "U" => DependentOriginationEtaV158.Bracket.tip (i+2)
local notation "V" => DependentOriginationEtaV158.Bracket.tip (i+3)


theorem actual205 :
    laps205 (spin161 hc f e (.left (.top A B U) V)) (spin161 hc f e (.top A (.fork B U) V))
      (spin161 hc f e (.right A (.top B U V)))
      (spin161 hc f e (.top A B (.fork U V))).symm
      (spin161 hc f e (.top (.fork A B) U V)).symm =
      generator201 hc f e (root202 i) ^ 5 := by
  rw [cancel205]
  exact congrArg (fun z : CategoryTheory.Aut (path159 hc f (root202 i) e) => z ^ 5)
    (lap204 hc f e).symm
#print axioms actual205

theorem projected205 (r : Br i (i+4))
    (π : CategoryTheory.Aut (path159 hc f r e) →* Two194 × Three194) :
    π (generator201 hc f e r ^ 5) = (π (generator201 hc f e r))⁻¹ := by
  rw [map_pow]
  apply inverse205
  let z := π (generator201 hc f e r)
  have a : left194 z ^ 2 = 1 := cardPower202 _ independent194.1
  have b : right194 z ^ 3 = 1 := cardPower202 _ independent194.2.1
  change z ^ 6 = 1
  apply independent194.2.2.2.2.1
  · rw [map_pow,show (6 : ℕ) = 2 * 3 from rfl,pow_mul,a,one_pow]
  rw [map_pow,show (6 : ℕ) = 3 * 2 from rfl,pow_mul,b,one_pow]
#print axioms projected205
end Four

theorem separate205 (e : i ≤ j) (r : Br i j)
    (z w : CategoryTheory.Aut (path159 hc f r e)) :
    z = w ↔ ∀ (a : Extensions (J j) E) (x : Index (K i)),
      x ∈ core176 (((observe (path159 hc f r e)).app a).hom) →
      observeGroup186 hc f e a x r z = observeGroup186 hc f e a x r w := by
  constructor
  · rintro rfl _ _ _
    rfl
  intro h
  apply mul_inv_eq_one.mp
  apply detect187 hc f e r
  intro a x hx
  rw [map_mul,map_inv,h a x hx,mul_inv_cancel]
#print axioms separate205

theorem faithful205 (e : i ≤ j) (r : Br i j) (z w : joint199 hc f e r)
    (h : ∀ (a : Extensions (J j) E) (x : Index (K i)),
      x ∈ core176 (((observe (path159 hc f r e)).app a).hom) →
      observeGroup186 hc f e a x r z.val = observeGroup186 hc f e a x r w.val) :
    z = w :=
  Subtype.ext ((separate205 hc f e r z.val w.val).mpr h)
#print axioms faithful205

theorem range205 (e : i ≤ j) (r : Br i j) {P : Type*} [Group P]
    (p : CategoryTheory.Aut (path159 hc f r e) →* P)
    {a b : ℕ} (g : a ≤ b) (q : Br a b) (k : joint199 hc f g q →* P) :
    joint199 hc f e r ≤ k.range.comap p ↔
    ∀ {s t u : ℕ} (x : Br i s) (y : Br s t) (z : Br t u) (v : Br u j),
      ∃ w, k w = p (based199 hc f e r x y z v) :=
  least199 hc f e r _
#print axioms range205

def incidence205 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+5 ≤ t → ∀ (e : s ≤ t) (r : Br s t),
    ∀ {a b c : ℕ} (x : Br s a) (y : Br a b) (z : Br b c) (v : Br c t),
      ∀ (A₀ : Extensions (J t) E) (u : Index (K s)),
        u ∈ core176 (((observe (path159 hc f r e)).app A₀).hom) →
        ∃ (l m : ℕ) (_ : s ≤ l) (_ : m ≤ t) (_ : l + (t-s) > m)
          (g : l ≤ m) (q : Br l m)
          (k : joint199 hc f g q →* CategoryTheory.Aut (path159 hc f r e)) (w : joint199 hc f g q),
          observeGroup186 hc f e A₀ u r (k w) =
            observeGroup186 hc f e A₀ u r (based199 hc f e r x y z v)
#print axioms incidence205

theorem step205 (d : incidence205 hc f i j) : step201 hc f i j := by
  intro s t lo hi len left right e r
  apply le_bot_iff.mp
  apply (least199 hc f e r ⊥).mpr
  intro a b c x y z v
  change based199 hc f e r x y z v = 1
  apply (separate205 hc f e r _ _).mpr
  intro A₀ u hu
  obtain ⟨l,m,ll,mm,small,g,q,k,w,eq⟩ := d lo hi len e r x y z v A₀ u hu
  have zero : joint199 hc f g q ≤ ⊥ := by
    by_cases lt : m < t
    · exact le_of_eq ((allRoots199 hc f).mp left ll (by omega) g q)
    exact le_of_eq ((allRoots199 hc f).mp right (by omega) mm g q)
  have hw : w = 1 := Subtype.ext (zero w.property)
  rw [← eq,hw,map_one]
#print axioms step205

theorem all205 : pent188 hc f i j ↔
    (∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s) ∧ incidence205 hc f i j := by
  constructor
  · intro h
    refine ⟨((all204 hc f).mp h).1,?_⟩
    intro s t lo hi len e r a b c x y z v A₀ u _
    have sub : joint199 hc f e r ≤ ⊥ := le_of_eq ((allRoots199 hc f).mp h lo hi e r)
    have hv : based199 hc f e r x y z v = 1 := (least199 hc f e r ⊥).mp sub x y z v
    refine ⟨s,s+1,le_rfl,by omega,by omega,by omega,.tip s,1,1,?_⟩
    rw [hv,map_one]
  rintro ⟨a,d⟩
  exact propagate201 hc f a (step205 hc f d)
#print axioms all205

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal205 (atoms : ∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s)
    (d : incidence205 hc f i j)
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
  exact universal204 hc f h r atoms
    (((all204 hc f).mp ((all205 hc f).mpr ⟨atoms,d⟩)).2) F
#print axioms universal205

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV205
