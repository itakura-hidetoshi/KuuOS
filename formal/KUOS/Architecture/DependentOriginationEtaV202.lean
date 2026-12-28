import KUOS.Architecture.DependentOriginationEtaV201

/-! Span comparison, first circuit powers and five-block substitution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV202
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





theorem lift202 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E)
    (x : Index K) {w : C} (g : w ⟶ (d.val.obj x).as.unop.unop)
    (h : arrows196 d Y x g) : split197 d Y (d.val.obj x).as.unop.unop := by
  obtain ⟨X,f,a,r,⟨e⟩⟩ := h
  let V := Y.val.map g.op.op.toLoc
  have test (Z : E) : (Bicategory.precomp Z V).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack (dense197 C) := Y.property Z
    exact equivalence200 F g
  obtain ⟨v,⟨ev⟩⟩ := identityOfPrecomp V (test _)
  exact ⟨X,f,v ≫ a,r,⟨(α_ _ _ _) ≪≫ whiskerLeftIso v e ≪≫ returnIso V v ev (test _)⟩⟩
#print axioms lift202

theorem single202 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E)
    (x : Index K) {w : C} (g : w ⟶ (d.val.obj x).as.unop.unop) :
    arrows196 d Y x g ↔ ∀ z, split197 d Y z := by
  constructor
  · intro h
    exact (split201 d Y).mp ⟨_,lift202 d Y x g h⟩
  exact fun h => forward197 d Y x g (h w)
#print axioms single202

theorem split202 (d : Change J (dense197 C) E) (x : Index K) :
    obs196 d ↔ ∀ Y : AdmissibleOnly (dense197 C) E, ∀ z, split197 d Y z := by
  constructor
  · intro h Y
    obtain ⟨w,g,a⟩ := (sieve197 d).mp h Y x
    exact (single202 d Y x g).mp a
  exact fun h => cover200 d (fun Y => (split201 d Y).mpr (h Y))
#print axioms split202

variable (W₀ : AdmissibleOnly (dense197 C) E)


def span202 {x t : C} (p : W₀.val.obj ⟨op (op x)⟩ ⟶ W₀.val.obj ⟨op (op t)⟩) : Prop :=
  ∃ (w : C) (a : w ⟶ x) (b : w ⟶ t),
    Nonempty (W₀.val.map a.op.op.toLoc ≫ p ≅ W₀.val.map b.op.op.toLoc)
#print axioms span202

theorem leg202 (x t : C) :
    ∃ p : Bicategory.Equivalence (W₀.val.obj ⟨op (op x)⟩) (W₀.val.obj ⟨op (op t)⟩),
      span202 W₀ (x := x) (t := t) p.hom := by
  obtain ⟨w,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs x t
  obtain ⟨u,hu⟩ := edge201 W₀ a
  obtain ⟨v,hv⟩ := edge201 W₀ b
  refine ⟨chain (flip193 u) v,w,a,b,⟨?_⟩⟩
  rw [← hu,← hv]
  exact (α_ u.hom u.inv v.hom).symm ≪≫ whiskerRightIso u.unit.symm v.hom ≪≫ (λ_ _)
#print axioms leg202

def refine202 {x t w z : C} (a : w ⟶ x) (b : w ⟶ t) (g : z ⟶ w)
    (p : W₀.val.obj ⟨op (op x)⟩ ⟶ W₀.val.obj ⟨op (op t)⟩)
    (k : W₀.val.map a.op.op.toLoc ≫ p ≅ W₀.val.map b.op.op.toLoc) :
    W₀.val.map (g ≫ a).op.op.toLoc ≫ p ≅ W₀.val.map (g ≫ b).op.op.toLoc :=
  whiskerRightIso (W₀.val.mapComp g.op.op.toLoc a.op.op.toLoc) p ≪≫
    (α_ _ _ _) ≪≫ whiskerLeftIso _ k ≪≫ (W₀.val.mapComp g.op.op.toLoc b.op.op.toLoc).symm
#print axioms refine202

theorem compare202 {x t : C} (p q : W₀.val.obj ⟨op (op x)⟩ ⟶ W₀.val.obj ⟨op (op t)⟩)
    (hp : span202 W₀ (x := x) (t := t) p) (hq : span202 W₀ (x := x) (t := t) q) :
    Nonempty (p ≅ q) := by
  obtain ⟨v,a,b,⟨e⟩⟩ := hp
  obtain ⟨w,c,d,⟨k⟩⟩ := hq
  obtain ⟨u,g,h,eq⟩ := refine197 a c
  obtain ⟨z,l,el⟩ := IsCofilteredOrEmpty.cone_maps (g ≫ b) (h ≫ d)
  let R := targetLegs W₀.val (W₀.val.obj ⟨op (op t)⟩)
  letI : R.IsStack (dense197 C) := W₀.property _
  let T := Bicategory.precomp (W₀.val.obj ⟨op (op t)⟩) (W₀.val.map (l ≫ g ≫ a).op.op.toLoc)
  letI : T.IsEquivalence := equivalence200 R (l ≫ g ≫ a)
  have left := refine202 W₀ (g ≫ a) (g ≫ b) l p (refine202 W₀ a b g p e)
  have right := refine202 W₀ (h ≫ c) (h ≫ d) l q (refine202 W₀ c d h q k)
  rw [← eq,← el] at right
  exact ⟨T.preimageIso (left ≪≫ right.symm)⟩
#print axioms compare202

theorem along202 {x y t : C} (g : x ⟶ y)
    (q : W₀.val.obj ⟨op (op y)⟩ ⟶ W₀.val.obj ⟨op (op t)⟩) (hq : span202 W₀ (x := y) (t := t) q) :
    span202 W₀ (x := x) (t := t) (W₀.val.map g.op.op.toLoc ≫ q) := by
  obtain ⟨v,a,b,⟨k⟩⟩ := hq
  obtain ⟨w,u,h,e⟩ := refine197 g a
  have z := refine202 W₀ a b h q k
  rw [← e] at z
  exact ⟨w,u,h ≫ b,⟨(α_ _ _ _).symm ≪≫
    whiskerRightIso (W₀.val.mapComp u.op.op.toLoc g.op.op.toLoc).symm q ≪≫ z⟩⟩
#print axioms along202
end Local

section Constant
variable {C : Type u} [Category.{u} C] [IsCofiltered C]
  (W₀ : AdmissibleOnly (dense197 C) Cat.{u,u}) (t : C)
  (thin : ∀ a b : W₀.val.obj ⟨op (op t)⟩, Subsingleton (a ⟶ b))

include thin in
theorem thin202 {A : Cat.{u,u}} {p q : A ⟶ W₀.val.obj ⟨op (op t)⟩} (m n : p ⟶ q) : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext a
  exact (thin _ _).elim _ _
#print axioms thin202

def cone202 (thin : ∀ a b : W₀.val.obj ⟨op (op t)⟩, Subsingleton (a ⟶ b)) :
    W₀.val ⟶ fixed197 C (W₀.val.obj ⟨op (op t)⟩) where
  app X := (leg202 W₀ X.as.unop.unop t).choose.hom
  naturality {X Z} g :=
    (Classical.choice (compare202 W₀ (x := X.as.unop.unop) (t := t) _
      (W₀.val.map g ≫ (leg202 W₀ Z.as.unop.unop t).choose.hom)
      (leg202 W₀ X.as.unop.unop t).choose_spec
      (along202 W₀ g.as.unop.unop _ (leg202 W₀ Z.as.unop.unop t).choose_spec))).symm
  naturality_naturality := by intros; exact thin202 W₀ t thin _ _
  naturality_id := by intros; exact thin202 W₀ t thin _ _
  naturality_comp := by intros; exact thin202 W₀ t thin _ _
#print axioms cone202

include thin in
theorem constant202 :
    Nonempty (Bicategory.Equivalence W₀.val (fixed197 C (W₀.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (cone202 W₀ t thin) ?_⟩
  intro X
  let p := (leg202 W₀ X.as.unop.unop t).choose
  let q := CategoryTheory.Equivalence.mk p.hom.toFunctor p.inv.toFunctor
    (Cat.Hom.toNatIso p.unit) (Cat.Hom.toNatIso p.counit)
  exact q.isEquivalence_functor
#print axioms constant202
end Constant

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true






def root202 (i : ℕ) : Br i (i+4) :=
  .fork (.fork (.fork (.tip i) (.tip (i+1))) (.tip (i+2))) (.tip (i+3))
#print axioms root202

theorem moveRefl202 {Z : Type*} [Category Z] {x : Z} (z : CategoryTheory.Aut x) :
    move192 (Iso.refl x) z = z := by
  apply Iso.ext
  change 𝟙 x ≫ z.hom ≫ 𝟙 x = z.hom
  simp
#print axioms moveRefl202

set_option maxHeartbeats 1800000
section Four
variable (e : i ≤ i+4)
local notation "A" => DependentOriginationEtaV158.Bracket.tip i
local notation "B" => DependentOriginationEtaV158.Bracket.tip (i+1)
local notation "U" => DependentOriginationEtaV158.Bracket.tip (i+2)
local notation "V" => DependentOriginationEtaV158.Bracket.tip (i+3)

theorem direct202 : generator201 hc f e (root202 i) =
    (spin161 hc f e (.left (.top A B U) V) ≪≫ spin161 hc f e (.top A (.fork B U) V) ≪≫
      spin161 hc f e (.right A (.top B U V))) ≪≫
    (spin161 hc f e (.top (.fork A B) U V) ≪≫ spin161 hc f e (.top A B (.fork U V))).symm := by
  have h := choice199 hc f e (root202 i) A B U V (Iso.refl _)
  exact h.symm.trans (moveRefl202 (circuit192 hc f A B U V e))
#print axioms direct202

theorem period202 (r : Br i (i+4)) (n : ℕ) :
    generator201 hc f e r ^ n = 1 ↔
    ∀ (a : Extensions (J (i+4)) E) (x : Index (K i)),
      x ∈ core176 (((observe (path159 hc f r e)).app a).hom) →
      (observeGroup186 hc f e a x r (generator201 hc f e r)) ^ n = 1 := by
  constructor
  · intro h a x _
    rw [← map_pow,h,map_one]
  intro h
  apply detect187 hc f e r
  intro a x hx
  rw [map_pow]
  exact h a x hx
#print axioms period202

theorem square202 (r : Br i (i+4)) :
    generator201 hc f e r ^ 2 = 1 ↔ generator201 hc f e r = (generator201 hc f e r)⁻¹ := by
  rw [pow_two,← mul_eq_one_iff_eq_inv]
#print axioms square202

theorem cube202 (r : Br i (i+4)) :
    generator201 hc f e r ^ 3 = 1 ↔ generator201 hc f e r ^ 2 = (generator201 hc f e r)⁻¹ := by
  rw [← mul_eq_one_iff_eq_inv,pow_succ]
#print axioms cube202

theorem kill202 (r : Br i (i+4)) :
    atom201 hc f i ↔ generator201 hc f e r ^ 2 = 1 ∧ generator201 hc f e r ^ 3 = 1 := by
  have h : atom201 hc f i ↔ generator201 hc f e r = 1 := by
    simpa only [atom201,generator201,pow_one] using (period199 hc f e r A B U V 1).symm
  rw [h]
  exact ⟨fun t => by simp [t],fun t => powers191 _ 2 t.1 t.2⟩
#print axioms kill202

theorem cardPower202 {H : Type*} [Group H] (z : H) {n : ℕ} (h : Nat.card H = n) : z ^ n = 1 := by
  subst n
  exact pow_card_eq_one'
#print axioms cardPower202

section Probe
variable (r : Br i (i+4))
  (π : CategoryTheory.Aut (path159 hc f r e) →* Two194 × Three194)

theorem member202 : generator201 hc f e r ∈ joint199 hc f e r := by
  rw [cyclic201]
  exact Subgroup.mem_zpowers _
#print axioms member202

theorem cross202
    (sep : ∀ z ∈ joint199 hc f e r, π z = 1 → z = 1) :
    (generator201 hc f e r ^ 2 = 1 ↔ right194 (π (generator201 hc f e r)) = 1) ∧
    (generator201 hc f e r ^ 3 = 1 ↔ left194 (π (generator201 hc f e r)) = 1) ∧
    generator201 hc f e r ^ 6 = 1 := by
  let z := generator201 hc f e r
  have hz : z ∈ joint199 hc f e r := member202 hc f e r
  have h₂ : left194 (π z) ^ 2 = 1 := by
    exact cardPower202 _ independent194.1
  have h₃ : right194 (π z) ^ 3 = 1 := by
    exact cardPower202 _ independent194.2.1
  have reflectPow (n : ℕ) : z ^ n = 1 ↔
      left194 (π z) ^ n = 1 ∧ right194 (π z) ^ n = 1 := by
    constructor
    · intro h
      constructor <;> rw [← map_pow,← map_pow,h,map_one,map_one]
    rintro ⟨a,b⟩
    apply sep _ (Subgroup.pow_mem _ hz n)
    rw [map_pow]
    exact independent194.2.2.2.2.1 _ ((map_pow _ _ _).trans a) ((map_pow _ _ _).trans b)
  refine ⟨⟨fun h => powers191 _ 2 ((reflectPow 2).mp h).2 h₃,?_⟩,
    ⟨fun h => powers191 _ 2 h₂ ((reflectPow 3).mp h).1,?_⟩,?_⟩
  · intro h
    exact (reflectPow 2).mpr ⟨h₂,by change right194 (π z) = 1 at h; rw [h,one_pow]⟩
  · intro h
    exact (reflectPow 3).mpr ⟨by change left194 (π z) = 1 at h; rw [h,one_pow],h₃⟩
  · apply (reflectPow 6).mpr
    exact ⟨by rw [show (6 : ℕ) = 2 * 3 from rfl,pow_mul,h₂,one_pow],
      by rw [show (6 : ℕ) = 3 * 2 from rfl,pow_mul,h₃,one_pow]⟩
#print axioms cross202
end Probe

theorem noGo202 : ∃ z : Two194 × Three194, z ^ 2 ≠ 1 ∧ z ^ 3 ≠ 1 := by
  obtain ⟨h₂,h₃,_,both,_,⟨v,_,hv⟩,⟨w,hw,_⟩⟩ := independent194
  obtain ⟨z,a,b⟩ := both (left194 w) (right194 v)
  refine ⟨z,?_,?_⟩
  · intro h
    apply hv
    rw [← b]
    apply powers191 _ 2
    · rw [← map_pow,h,map_one]
    change right194 z ^ 3 = 1
    exact cardPower202 _ h₃
  intro h
  apply hw
  rw [← a]
  apply powers191 _ 2
  · exact cardPower202 _ h₂
  rw [← map_pow,h,map_one]
#print axioms noGo202

end Four

variable {m n : ℕ}
def five202 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m) (z : Br m n) : Prop :=
  defect190 hc f (.fork a b) c d z = 1 ∧
  defect190 hc f a (.fork b c) d z = 1 ∧
  defect190 hc f a b (.fork c d) z = 1 ∧
  defect190 hc f a b c (.fork d z) = 1
#print axioms five202

def block202 (i j : ℕ) : Prop :=
  ∀ {s t u v w x : ℕ}, i ≤ s → x ≤ j →
    ∀ (a : Br s t) (b : Br t u) (c : Br u v) (d : Br v w) (z : Br w x), five202 hc f a b c d z
#print axioms block202

theorem all202 : pent188 hc f i j ↔
    (∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s) ∧ block202 hc f i j := by
  rw [pent190]
  constructor
  · intro h
    constructor
    · intro s lo hi
      exact h lo hi (.tip s) (.tip (s+1)) (.tip (s+2)) (.tip (s+3))
    intro s t u v w x lo hi a b c d z
    exact ⟨h lo hi (.fork a b) c d z,h lo hi a (.fork b c) d z,
      h lo hi a b (.fork c d) z,h lo hi a b c (.fork d z)⟩
  rintro ⟨atom,block⟩ s t u v w lo hi a b c d
  cases a with
  | fork a₁ a₂ => exact (block lo hi a₁ a₂ b c d).1
  | tip =>
    cases b with
    | fork b₁ b₂ => exact (block lo hi (.tip s) b₁ b₂ c d).2.1
    | tip =>
      cases c with
      | fork c₁ c₂ => exact (block lo hi (.tip s) (.tip (s+1)) c₁ c₂ d).2.2.1
      | tip =>
        cases d with
        | fork d₁ d₂ => exact (block lo hi (.tip s) (.tip (s+1)) (.tip (s+2)) d₁ d₂).2.2.2
        | tip => exact atom s lo hi
#print axioms all202

theorem lengthFive202 : pent188 hc f i (i+5) ↔
    atom201 hc f i ∧ atom201 hc f (i+1) ∧
    five202 hc f (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) (.tip (i+4)) := by
  rw [all202]
  constructor
  · rintro ⟨h,q⟩
    exact ⟨h i le_rfl (by omega),h (i+1) (by omega) (by omega),
      q le_rfl le_rfl (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) (.tip (i+4))⟩
  rintro ⟨a,b,g⟩
  constructor
  · intro s lo hi
    rcases (show s = i ∨ s = i+1 by omega) with rfl | rfl
    · exact a
    · exact b
  intro s t u v w x lo hi p q r y z
  have hp := span158 p
  have hq := span158 q
  have hr := span158 r
  have hy := span158 y
  have hz := span158 z
  have es : s = i := by omega
  have et : t = i+1 := by omega
  have eu : u = i+2 := by omega
  have ev : v = i+3 := by omega
  have ew : w = i+4 := by omega
  have ex : x = i+5 := by omega
  subst s
  subst t
  subst u
  subst v
  subst w
  subst x
  rw [tip201 p,tip201 q,tip201 r,tip201 y,tip201 z]
  exact g
#print axioms lengthFive202
variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal202 (atoms : ∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s)
    (blocks : block202 hc f i j)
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
  exact universal190 hc f h r ((pent190 hc f).mp ((all202 hc f).mpr ⟨atoms,blocks⟩)) F
#print axioms universal202

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV202
