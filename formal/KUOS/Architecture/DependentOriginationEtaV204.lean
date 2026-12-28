import KUOS.Architecture.DependentOriginationEtaV203

/-! Scalar comparison, cyclic transport and observation-preserving restrictions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV204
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


theorem unique204 {A B : Cat.{u,u}} {p q : A ⟶ B} (hp : invertible180 p)
    (h : probe181 A) (m n : p ⟶ q) [IsIso m] [IsIso n] : m = n := by
  have e : asIso m ≪≫ (asIso n).symm = Iso.refl p :=
    scalar192 hp h _
  have k := congrArg (fun r => r ≪≫ asIso n) e
  have t : asIso m = asIso n := by simpa using k
  exact congrArg Iso.hom t
#print axioms unique204

section Constant
variable {C : Type u} [Category.{u} C] [IsCofiltered C]
  (W₀ : AdmissibleOnly (dense197 C) Cat.{u,u}) (t : C)
  (rig : probe181 (W₀.val.obj ⟨op (op t)⟩))

theorem leading204 {X Y : Index C} (g : X ⟶ Y) :
    invertible180 (W₀.val.map g ≫ (leg202 W₀ Y.as.unop.unop t).choose.hom) := by
  obtain ⟨v,hv⟩ := edge201 W₀ g.as.unop.unop
  have e : v.hom = W₀.val.map g := hv
  exact ⟨chain v (leg202 W₀ Y.as.unop.unop t).choose,by
    change v.hom ≫ (leg202 W₀ Y.as.unop.unop t).choose.hom = _
    rw [e]⟩
#print axioms leading204

def cone204 (rig : probe181 (W₀.val.obj ⟨op (op t)⟩)) :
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
  naturality_id X := by
    exact unique204 (leading204 W₀ t (𝟙 X)) ((point201 W₀ t X.as.unop.unop).mp rig) _ _
  naturality_comp {X Y Z} f g := by
    exact unique204 (leading204 W₀ t (f ≫ g)) ((point201 W₀ t X.as.unop.unop).mp rig) _ _
#print axioms cone204

include rig in
theorem constant204 :
    Nonempty (Bicategory.Equivalence W₀.val (fixed197 C (W₀.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (cone204 W₀ t rig) ?_⟩
  intro X
  let p := (leg202 W₀ X.as.unop.unop t).choose
  let q := CategoryTheory.Equivalence.mk p.hom.toFunctor p.inv.toFunctor
    (Cat.Hom.toNatIso p.unit) (Cat.Hom.toNatIso p.counit)
  exact q.isEquivalence_functor
#print axioms constant204

def fixedMap204 {A B : Cat.{u,u}} (p : A ⟶ B) :
    fixed197 C A ⟶ fixed197 C B where
  app _ := p
  naturality _ := Iso.refl _
  naturality_naturality := by intros; simp [fixedDiagram]
  naturality_id := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
  naturality_comp := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
#print axioms fixedMap204

variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem retract204 (d : Change J (dense197 C) Cat.{u,u}) {B : Cat.{u,u}}
    (allowed : admissible (fixed197 C B) (dense197 C))
    (central : Subsingleton (𝟙 B ⟶ 𝟙 B))
    (equiv : Bicategory.Equivalence W₀.val (fixed197 C (W₀.val.obj ⟨op (op t)⟩)))
    (p : B ⟶ W₀.val.obj ⟨op (op t)⟩) (s : W₀.val.obj ⟨op (op t)⟩ ⟶ B)
    (e : s ≫ p ≅ 𝟙 _) (x : Index K) {w : C} (g : w ⟶ (d.val.obj x).as.unop.unop) :
    arrows196 d W₀ x g := by
  let X : AdmissibleOnly (dense197 C) Cat.{u,u} := ⟨fixed197 C B,allowed⟩
  let f : X ⟶ W₀ := InducedBicategory.mkHom (fixedMap204 p ≫ equiv.inv)
  let j := d.val.obj x
  let a := equiv.hom.app j
  let b := equiv.inv.app j
  let u : 𝟙 (W₀.val.obj j) ≅ a ≫ b :=
    ⟨equiv.unit.hom.as.app j,equiv.unit.inv.as.app j,
      congrArg (fun m => m.as.app j) equiv.unit.hom_inv_id,
      congrArg (fun m => m.as.app j) equiv.unit.inv_hom_id⟩
  have spl : split197 d W₀ j.as.unop.unop := by
    refine ⟨X,f,a ≫ s,fun _ => central,⟨?_⟩⟩
    change (a ≫ s) ≫ p ≫ b ≅ 𝟙 _
    exact (α_ _ _ _) ≪≫ whiskerLeftIso a ((α_ s p b).symm ≪≫
      whiskerRightIso e b ≪≫ (λ_ b)) ≪≫ u.symm
  exact (single202 d W₀ x g).mpr ((split201 d W₀).mp ⟨_,spl⟩)
#print axioms retract204
end Constant

theorem center204 (B : Cat.{u,u}) : probe181 B ↔ Subsingleton (𝟙 B ≅ 𝟙 B) := by
  refine ⟨rigid181,fun h => ?_⟩
  exact ⟨B,𝟙 B,𝟙 B,⟨λ_ _⟩,fun z _ => h.elim z _⟩
#print axioms center204

section Groups
variable {G H P : Type*} [Group G] [Group H] [Group P]
  (a : G →* P) (b : H →* P) (inj : Function.Injective b)
  (lift : ∀ z, ∃ y, b y = a z)

def restriction204 (inj : Function.Injective b) (lift : ∀ z, ∃ y, b y = a z) : G →* H where
  toFun z := (lift z).choose
  map_one' := inj (by rw [(lift 1).choose_spec,map_one,map_one])
  map_mul' x y := inj (by rw [(lift (x*y)).choose_spec,map_mul,map_mul,
    (lift x).choose_spec,(lift y).choose_spec])
#print axioms restriction204

theorem preserve204 (z : G) : b (restriction204 a b inj lift z) = a z :=
  (lift z).choose_spec
#print axioms preserve204

theorem kernel204 (z : G) : restriction204 a b inj lift z = 1 ↔ a z = 1 := by
  rw [← preserve204 a b inj lift z,← map_one b,inj.eq_iff]
#print axioms kernel204

theorem compose204 {L : Type*} [Group L] (c : L →* P)
    (ic : Function.Injective c) (bc : ∀ y, ∃ t, c t = b y)
    (ac : ∀ z, ∃ t, c t = a z) :
    (restriction204 b c ic bc).comp (restriction204 a b inj lift) =
      restriction204 a c ic ac := by
  apply MonoidHom.ext
  intro z
  apply ic
  rw [MonoidHom.comp_apply,preserve204,preserve204,preserve204]
#print axioms compose204
end Groups

theorem cut204 {Z : Type*} [Category Z] {x y : Z} (p : x ≅ y) (q : y ≅ x) :
    move192 p (q ≪≫ p) = p ≪≫ q := by
  apply Iso.ext
  change p.hom ≫ (q.hom ≫ p.hom) ≫ p.inv = p.hom ≫ q.hom
  simp
#print axioms cut204

def asAut204 {Z : Type*} [Category Z] {x : Z} (u : x ≅ x) : CategoryTheory.Aut x := u
#print axioms asAut204

theorem reverse204 {Z : Type*} [Category Z] {x y z w t : Z}
    (a : x ≅ y) (b : y ≅ z) (c : z ≅ w) (d : x ≅ t) (e : t ≅ w) :
    (a ≪≫ b ≪≫ c) ≪≫ (d ≪≫ e).symm = a ≪≫ b ≪≫ c ≪≫ e.symm ≪≫ d.symm := by
  apply Iso.ext
  change (a.hom ≫ b.hom ≫ c.hom) ≫ e.inv ≫ d.inv =
    a.hom ≫ b.hom ≫ c.hom ≫ e.inv ≫ d.inv
  simp only [Category.assoc]
#print axioms reverse204

theorem product204 {Z : Type*} [Category Z] {x y z w t : Z}
    (a : x ≅ y) (b : y ≅ z) (c : z ≅ w) (d : w ≅ t) (e : t ≅ x) :
    asAut204 (a ≪≫ b ≪≫ c ≪≫ d ≪≫ e) *
    move192 a ((b ≪≫ c ≪≫ d ≪≫ e) ≪≫ a) *
    move192 (a ≪≫ b) ((c ≪≫ d ≪≫ e) ≪≫ (a ≪≫ b)) *
    move192 (a ≪≫ b ≪≫ c) ((d ≪≫ e) ≪≫ (a ≪≫ b ≪≫ c)) *
    move192 (a ≪≫ b ≪≫ c ≪≫ d) (e ≪≫ (a ≪≫ b ≪≫ c ≪≫ d)) =
    asAut204 (a ≪≫ b ≪≫ c ≪≫ d ≪≫ e) ^ 5 := by
  rw [cut204,cut204,cut204,cut204]
  simp only [asAut204,Iso.trans_assoc,pow_succ,pow_zero,one_mul]
#print axioms product204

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

theorem lap204 :
    generator201 hc f e (root202 i) =
    spin161 hc f e (.left (.top A B U) V) ≪≫ spin161 hc f e (.top A (.fork B U) V) ≪≫
    spin161 hc f e (.right A (.top B U V)) ≪≫
    (spin161 hc f e (.top A B (.fork U V))).symm ≪≫
    (spin161 hc f e (.top (.fork A B) U V)).symm := by
  exact (direct202 hc f e).trans (reverse204 _ _ _ _ _)
#print axioms lap204

theorem fifth204 (r : Br i (i+4)) (u : path159 hc f r e ≅ path159 hc f (root202 i) e) :
    move192 u (generator201 hc f e (root202 i) ^ 5) = generator201 hc f e r ^ 5 := by
  rw [map_pow,rotate203]
#print axioms fifth204

theorem vanish204 (r : Br i (i+4))
    (π : CategoryTheory.Aut (path159 hc f r e) →* Two194 × Three194)
    (h : generator201 hc f e r ^ 5 = 1) :
    left194 (π (generator201 hc f e r)) = 1 ∧ right194 (π (generator201 hc f e r)) = 1 := by
  let z := π (generator201 hc f e r)
  have a : left194 z ^ 2 = 1 := cardPower202 _ independent194.1
  have b : right194 z ^ 3 = 1 := cardPower202 _ independent194.2.1
  have c : z ^ 5 = 1 := (map_pow π _ 5).symm.trans (by rw [h,map_one])
  have d : z ^ 6 = 1 := by
    apply independent194.2.2.2.2.1
    · rw [map_pow,show (6 : ℕ) = 2 * 3 from rfl,pow_mul,a,one_pow]
    rw [map_pow,show (6 : ℕ) = 3 * 2 from rfl,pow_mul,b,one_pow]
  change left194 z = 1 ∧ right194 z = 1
  rw [powers191 z 5 c d,map_one,map_one]
  exact ⟨rfl,rfl⟩
#print axioms vanish204
end Four

def tests204 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+5 ≤ t → ∀ (e : s ≤ t) (r : Br s t),
    ∀ z : joint199 hc f e r, z ≠ 1 →
      ∃ (a b : ℕ) (_ : s ≤ a) (_ : b ≤ t) (_ : a + (t-s) > b)
        (g : a ≤ b) (q : Br a b)
        (p : joint199 hc f e r →* Two194 × Three194)
        (k : joint199 hc f g q →* Two194 × Three194),
        Function.Injective k ∧ (∀ v, ∃ y, k y = p v) ∧ p z ≠ 1
#print axioms tests204

theorem step204 (d : tests204 hc f i j) : step201 hc f i j := by
  intro s t lo hi len left right e r
  apply le_bot_iff.mp
  intro z hz
  change z = 1
  by_contra ne
  let v : joint199 hc f e r := ⟨z,hz⟩
  have nv : v ≠ 1 := fun h => ne (congrArg Subtype.val h)
  obtain ⟨a,b,l,u,small,g,q,p,k,inj,lift,hp⟩ := d lo hi len e r v nv
  let y := restriction204 p k inj lift v
  have zero : joint199 hc f g q = ⊥ := by
    by_cases lt : b < t
    · exact (allRoots199 hc f).mp left l (by omega) g q
    exact (allRoots199 hc f).mp right (by omega) u g q
  have hy : y = 1 := Subtype.ext ((le_of_eq zero) y.property)
  exact hp ((kernel204 p k inj lift v).mp hy)
#print axioms step204

theorem all204 : pent188 hc f i j ↔
    (∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s) ∧ tests204 hc f i j := by
  constructor
  · intro h
    refine ⟨((all203 hc f).mp h).1,?_⟩
    intro s t lo hi _ e r z nz
    have sub : joint199 hc f e r ≤ ⊥ := le_of_eq ((allRoots199 hc f).mp h lo hi e r)
    have hz : z = 1 := Subtype.ext (sub z.property)
    exact (nz hz).elim
  rintro ⟨a,d⟩
  exact propagate201 hc f a (step204 hc f d)
#print axioms all204

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal204 (atoms : ∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s)
    (d : tests204 hc f i j)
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
  obtain ⟨_,w,t⟩ := (all203 hc f).mp ((all204 hc f).mpr ⟨atoms,d⟩)
  exact universal203 hc f h r atoms w t F
#print axioms universal204

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV204
