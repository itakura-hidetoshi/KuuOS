import KUOS.Architecture.DependentOriginationEtaV200

/-! Cone-free propagation, the first pentagon and detection on joint subgroups.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV201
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




theorem edge201 (Y : AdmissibleOnly (dense197 C) E) {z w : C} (g : w ⟶ z) :
    invertible180 (Y.val.map g.op.op.toLoc) := by
  let V := Y.val.map g.op.op.toLoc
  have test (Z : E) : (Bicategory.precomp Z V).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack (dense197 C) := Y.property Z
    exact equivalence200 F g
  obtain ⟨v,⟨ev⟩⟩ := identityOfPrecomp V (test _)
  exact ⟨liftEquiv V v ev (test _),rfl⟩
#print axioms edge201

theorem bridge201 (Y : AdmissibleOnly (dense197 C) E) (z w : C) :
    Nonempty (Bicategory.Equivalence (Y.val.obj ⟨op (op z)⟩) (Y.val.obj ⟨op (op w)⟩)) := by
  obtain ⟨v,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs z w
  obtain ⟨p,_⟩ := edge201 Y a
  obtain ⟨q,_⟩ := edge201 Y b
  exact ⟨chain (flip193 p) q⟩
#print axioms bridge201

theorem point201 (Y : AdmissibleOnly (dense197 C) E) (z w : C) :
    probe181 (Y.val.obj ⟨op (op z)⟩) ↔ probe181 (Y.val.obj ⟨op (op w)⟩) := by
  obtain ⟨p⟩ := bridge201 Y z w
  exact ⟨reverse193 (flip193 p),reverse193 p⟩
#print axioms point201

theorem detect201 (d : Change J (dense197 C) E)
    (h : ∀ Y : AdmissibleOnly (dense197 C) E, ∃ z : C,
      probe181 (Y.val.obj ⟨op (op z)⟩)) : coherent196 d := by
  apply pointwise200 d
  intro Y x
  obtain ⟨z,hz⟩ := h Y
  exact (point201 Y z (d.val.obj x).as.unop.unop).mp hz
#print axioms detect201

theorem push201 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E)
    {z w : C} (g : w ⟶ z) (h : split197 d Y w) : split197 d Y z := by
  obtain ⟨X,f,s,r,⟨e⟩⟩ := h
  let a := g.op.op.toLoc
  let U := X.val.map a
  let V := Y.val.map a
  let b := f.hom.app ⟨op (op w)⟩
  let c := f.hom.app ⟨op (op z)⟩
  have test (Z : E) : (Bicategory.precomp Z V).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack (dense197 C) := Y.property Z
    exact equivalence200 F g
  obtain ⟨v,⟨ev⟩⟩ := identityOfPrecomp V (test _)
  have k : (s ≫ U) ≫ c ≅ V :=
    (α_ _ _ _) ≪≫ whiskerLeftIso s (f.hom.naturality a) ≪≫
    (α_ s b V).symm ≪≫ whiskerRightIso e V ≪≫ (λ_ V)
  refine ⟨X,f,v ≫ s ≫ U,r,⟨?_⟩⟩
  exact (α_ _ _ _) ≪≫ whiskerLeftIso v k ≪≫ returnIso V v ev (test _)
#print axioms push201

theorem split201 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E) :
    (∃ z, split197 d Y z) ↔ ∀ w, split197 d Y w := by
  constructor
  · rintro ⟨z,h⟩ w
    obtain ⟨v,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs z w
    exact push201 d Y b (back200 d Y a h)
  intro h
  obtain ⟨w⟩ := (IsCofiltered.nonempty : Nonempty C)
  exact ⟨w,h w⟩
#print axioms split201

theorem top201 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E)
    (h : ∃ z, split197 d Y z) (x : Index K) :
    Sieve.generate (arrows196 d Y x) = ⊤ := by
  apply top_unique
  intro w g _
  exact Sieve.le_generate _ _ _ (forward197 d Y x g ((split201 d Y).mp h w))
#print axioms top201

variable (t : C) (l : ∀ x : C, x ⟶ t)
  (nat : ∀ {x y : C} (f : x ⟶ y), f ≫ l y = l x)
include nat
theorem constantEquiv201 (Y : AdmissibleOnly (dense197 C) Cat.{u,u}) :
    Nonempty (Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (unit197 t l nat Y.val) ?_⟩
  intro x
  let a := l x.as.unop.unop
  let f := Y.val.map (leg197 t l x)
  have h (Z : Cat.{u,u}) : (Bicategory.precomp Z f).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack (dense197 C) := Y.property Z
    exact equivalence200 F a
  obtain ⟨r,⟨e⟩⟩ := identityOfPrecomp f (h _)
  let q := liftEquiv f r e (h _)
  let t := CategoryTheory.Equivalence.mk f.toFunctor r.toFunctor
    (Cat.Hom.toNatIso q.unit) (Cat.Hom.toNatIso q.counit)
  exact t.isEquivalence_functor
#print axioms constantEquiv201

theorem chartless201 (h : admissible (fixed197 C (Cat.of (Discrete (ULift.{u} Unit)))) (dense197 C)) {K : Type u} [Category.{u} K]
    {J : GrothendieckTopology K} (d : Change J (dense197 C) Cat.{u,u}) :
    retract196 d := by
  intro Y x
  let a := (d.val.obj x).as.unop.unop
  refine ⟨ULift.{u} Unit,fun _ => a,fun _ => 𝟙 a,single197 (𝟙 a),?_⟩
  intro i y
  obtain ⟨e⟩ := constantEquiv201 t l nat Y
  let X : AdmissibleOnly (dense197 C) Cat.{u,u} :=
    ⟨fixed197 C (Cat.of (Discrete (ULift.{u} Unit))),h⟩
  let j := d.val.obj x
  let t := (Y.val.map (𝟙 a).op.op.toLoc).toFunctor.obj y
  let z := (e.hom.app j).toFunctor.obj t
  let f : X ⟶ Y := InducedBicategory.mkHom (constant197 C _ z ≫ e.inv)
  let q : 𝟙 (Y.val.obj j) ≅ e.hom.app j ≫ e.inv.app j :=
    ⟨e.unit.hom.as.app j,e.unit.inv.as.app j,
      congrArg (fun m => m.as.app j) e.unit.hom_inv_id,
      congrArg (fun m => m.as.app j) e.unit.inv_hom_id⟩
  let u := (Cat.Hom.toNatIso q).app t
  refine ⟨X,f,Discrete.mk (ULift.up ()),?_,u.hom,u.inv,u.hom_inv_id⟩
  intro k
  constructor
  intro m n
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext b
  exact (show ∀ (a c : (show Discrete (ULift.{u} Unit) from b) ⟶ (show Discrete (ULift.{u} Unit) from b)), a = c
    from fun _ _ => Subsingleton.elim _ _) _ _
#print axioms chartless201

end Local
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true





theorem tip201 (a : Br i (i+1)) : a = .tip i := by
  cases a with
  | tip => rfl
  | fork b c =>
    have hb := span158 b
    have hc₀ := span158 c
    omega
#print axioms tip201

section Four
variable (e : i ≤ i+4) (r : Br i (i+4))

def generator201 : CategoryTheory.Aut (path159 hc f r e) :=
  based199 hc f e r (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3))
#print axioms generator201

theorem unique201 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l (i+4)) :
    based199 hc f e r a b c d = generator201 hc f e r := by
  have ha := span158 a
  have hb := span158 b
  have h₀ := span158 c
  have hd := span158 d
  have hj : j = i+1 := by omega
  have hk : k = i+2 := by omega
  have hl : l = i+3 := by omega
  subst j
  subst k
  subst l
  rw [tip201 a,tip201 b,tip201 c,tip201 d]
  rfl
#print axioms unique201

theorem cyclic201 : joint199 hc f e r = Subgroup.zpowers (generator201 hc f e r) := by
  apply le_antisymm
  · apply (least199 hc f e r _).mpr
    intro s t u a b c d
    rw [unique201 hc f e r a b c d]
    exact Subgroup.mem_zpowers _
  apply Subgroup.zpowers_le.mpr
  exact (least199 hc f e r _).mp le_rfl (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3))
#print axioms cyclic201

theorem size201 : Nat.card (joint199 hc f e r) =
    orderOf (defect190 hc f (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3))) := by
  rw [cyclic201,Nat.card_zpowers]
  have h (n : ℕ) := period199 hc f e r (DependentOriginationEtaV158.Bracket.tip i)
    (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) n
  exact Nat.dvd_antisymm
    (orderOf_dvd_iff_pow_eq_one.mpr ((h _).mpr (pow_orderOf_eq_one _)))
    (orderOf_dvd_iff_pow_eq_one.mpr ((h _).mp (pow_orderOf_eq_one _)))
#print axioms size201

theorem four201 : joint199 hc f e r = ⊥ ↔
    defect190 hc f (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) = 1 := by
  rw [cyclic201,← le_bot_iff,Subgroup.zpowers_le,Subgroup.mem_bot]
  simpa only [generator201,pow_one] using
    period199 hc f e r (DependentOriginationEtaV158.Bracket.tip i)
      (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) 1
#print axioms four201
end Four

def atom201 (i : ℕ) : Prop :=
  defect190 hc f (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) = 1
#print axioms atom201

theorem pent201 : pent188 hc f i (i+4) ↔ atom201 hc f i := by
  constructor
  · intro p
    exact (pent190 hc f).mp p le_rfl le_rfl (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3))
  intro h
  apply (pent200 hc f).mpr
  intro s t lo hi long e r
  have hs : s = i := by omega
  have ht : t = i+4 := by omega
  subst s
  subst t
  exact (four201 hc f e r).mpr h
#print axioms pent201

section Tests
variable (e : i ≤ j) (r : Br i j)
  {H : Type*} [Group H] (π : CategoryTheory.Aut (path159 hc f r e) →* H)

theorem kernel201 :
    joint199 hc f e r ≤ π.ker ↔
    ∀ {s t u : ℕ} (a : Br i s) (b : Br s t) (c : Br t u) (d : Br u j),
      π (based199 hc f e r a b c d) = 1 := by
  exact least199 hc f e r π.ker
#print axioms kernel201

theorem detectJoint201
    (separate : ∀ z ∈ joint199 hc f e r, π z = 1 → z = 1) :
    joint199 hc f e r = ⊥ ↔
    ∀ {s t u : ℕ} (a : Br i s) (b : Br s t) (c : Br t u) (d : Br u j),
      π (based199 hc f e r a b c d) = 1 := by
  rw [← kernel201 hc f e r π]
  constructor
  · intro h
    rw [h]
    exact bot_le
  intro h
  apply le_bot_iff.mp
  intro z hz
  exact Subgroup.mem_bot.mpr (separate z hz (h hz))
#print axioms detectJoint201

theorem noGo201 (bad : joint199 hc f e r ≠ ⊥) (blind : joint199 hc f e r ≤ π.ker) :
    ∃ z ∈ joint199 hc f e r, π z = 1 ∧ z ≠ 1 := by
  by_contra no
  apply bad
  apply le_bot_iff.mp
  intro z hz
  apply Subgroup.mem_bot.mpr
  by_contra ne
  exact no ⟨z,hz,blind hz,ne⟩
#print axioms noGo201
end Tests


theorem core201 (e : i ≤ j) (r : Br i j) :
    joint199 hc f e r = ⊥ ↔
    ∀ (A : Extensions (J j) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r e)).app A).hom) →
      ∀ {s t v : ℕ} (a : Br i s) (b : Br s t) (c : Br t v) (d : Br v j),
        observeGroup186 hc f e A u r (based199 hc f e r a b c d) = 1 := by
  constructor
  · intro h A u _
    apply (kernel201 hc f e r (observeGroup186 hc f e A u r)).mp
    rw [h]
    exact bot_le
  intro h
  apply le_bot_iff.mp
  intro z hz
  apply Subgroup.mem_bot.mpr
  apply detect187 hc f e r z
  intro A u hu
  exact (kernel201 hc f e r (observeGroup186 hc f e A u r)).mpr (h A u hu) hz
#print axioms core201

theorem actual201 (e : i ≤ i+4) (r : Br i (i+4)) :
    atom201 hc f i ↔
    ∀ (A : Extensions (J (i+4)) E) (u : Index (K i)),
      u ∈ core176 (((observe (path159 hc f r e)).app A).hom) →
      observeGroup186 hc f e A u r (generator201 hc f e r) = 1 := by
  change defect190 hc f (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) = 1 ↔ _
  rw [← four201 hc f e r,core201]
  constructor
  · intro h A u hu
    exact h A u hu (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3))
  intro h A u hu s t v a b c d
  rw [unique201 hc f e r a b c d]
  exact h A u hu
#print axioms actual201

def step201 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s + 5 ≤ t →
    pent188 hc f s (t-1) → pent188 hc f (s+1) t →
    ∀ (e : s ≤ t) (r : Br s t), joint199 hc f e r = ⊥
#print axioms step201

theorem propagate201 (atoms : ∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s)
    (step : step201 hc f i j) : pent188 hc f i j := by
  have aux (n : ℕ) : ∀ (s t : ℕ), i ≤ s → t ≤ j → t ≤ s+n → pent188 hc f s t := by
    induction n with
    | zero =>
      intro s t _ _ len
      exact short200 hc f (by omega)
    | succ n ih =>
      intro s t lo hi len
      apply (pent200 hc f).mpr
      intro a b l u long e r
      by_cases eq : b = a + 4
      · subst b
        exact (four201 hc f e r).mpr (atoms a (lo.trans l) (u.trans hi))
      exact step (lo.trans l) (u.trans hi) (by omega)
        (ih a (b-1) (by omega) (by omega) (by omega))
        (ih (a+1) b (by omega) (by omega) (by omega)) e r
  intro a b c d t lo hi p q v w
  exact aux j i j le_rfl le_rfl (by omega) lo hi p q v w
#print axioms propagate201

theorem exact201 : pent188 hc f i j ↔
    (∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s) ∧ step201 hc f i j := by
  constructor
  · intro h
    constructor
    · intro s lo hi
      exact (pent190 hc f).mp h lo hi (.tip s) (.tip (s+1)) (.tip (s+2)) (.tip (s+3))
    intro s t lo hi _ _ _ e r
    exact (allRoots199 hc f).mp h lo hi e r
  rintro ⟨a,b⟩
  exact propagate201 hc f a b
#print axioms exact201

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal201 (atoms : ∀ s, i ≤ s → s + 4 ≤ j → atom201 hc f s)
    (step : step201 hc f i j)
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
  exact universal190 hc f h r ((pent190 hc f).mp (propagate201 hc f atoms step)) F
#print axioms universal201

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV201
