import KUOS.Architecture.DependentOriginationEtaV197

/-! Local descent and the coordinate support of pentagon defects.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV198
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

theorem faithful198 (Y : AdmissibleOnly (dense197 C) E) (Z : E)
    {x y : C} (f : y ⟶ x) :
    (Bicategory.precomp Z (Y.val.map f.op.op.toLoc)).Faithful := by
  let F := targetLegs Y.val Z
  letI : F.IsStack (dense197 C) := Y.property _
  have a := F.isStackFor' _ (single197 f)
  rw [F.IsStackFor_generate_iff,F.isStackFor_ofArrows_iff] at a
  letI : (F.toDescentData (fun _ : ULift.{u} Unit => f)).IsEquivalence := a
  constructor
  intro A B s t h
  apply (F.toDescentData (fun _ : ULift.{u} Unit => f)).map_injective
  apply Pseudofunctor.DescentData.hom_ext
  exact fun _ => h
#print axioms faithful198

theorem equal198 (Y : AdmissibleOnly (dense197 C) E) (x : Index C)
    {y : C} (f g : y ⟶ x.as.unop.unop)
    (s t : 𝟙 (Y.val.obj x) ⟶ 𝟙 (Y.val.obj x))
    (h : ∀ (z : C) (a : z ⟶ y), a ≫ f = a ≫ g →
      HEq (Y.val.map (a ≫ f).op.op.toLoc ◁ s) (Y.val.map (a ≫ g).op.op.toLoc ◁ t)) : s = t := by
  obtain ⟨z,a,e⟩ := IsCofilteredOrEmpty.cone_maps f g
  have transport (b c : z ⟶ x.as.unop.unop) (eq : b = c)
      (k : HEq (Y.val.map b.op.op.toLoc ◁ s) (Y.val.map c.op.op.toLoc ◁ t)) : s = t := by
    subst c
    exact agreement197 Y x b s t (eq_of_heq k)
  exact transport _ _ e (h z a e)
#print axioms equal198

theorem generate198 (p : Change J (dense197 C) E)
    (h : ∀ Y : AdmissibleOnly (dense197 C) E, ∃ z, split197 p Y z ∧
      ∀ x : Index K, ∃ w : C, ∃ a : w ⟶ z, Mono a ∧ Nonempty (w ⟶ (p.val.obj x).as.unop.unop)) :
    obs196 p := by
  apply (sieve197 p).mpr
  intro Y x
  obtain ⟨z,hz,r⟩ := h Y
  obtain ⟨w,a,ha,⟨b⟩⟩ := r x
  letI := ha
  exact ⟨w,b,forward197 p Y x b (back197 p Y a
    ⟨w,a,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩ hz)⟩
#print axioms generate198

theorem rigid198 (p : Change J (dense197 C) E)
    (h : ∀ Y : AdmissibleOnly (dense197 C) E, rigid196 p Y) : obs196 p := by
  apply (sieve197 p).mpr
  intro Y x
  let z := (p.val.obj x).as.unop.unop
  refine ⟨z,𝟙 z,forward197 p Y x (𝟙 z) ?_⟩
  exact ⟨Y,𝟙 Y,𝟙 _,h Y,⟨λ_ _⟩⟩
#print axioms rigid198

open KUOS.DependentOriginationHigherStackDescentV2_8

theorem refineEquiv198 (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    [F.IsStack (dense197 C)] {x y z : C} (g : y ⟶ x) (a : z ⟶ y)
    [Mono (a ≫ g)] : (F.map g.op.toLoc).toFunctor.IsEquivalence := by
  have test {v w : C} (b : v ⟶ w) [Mono b] :
      (F.map b.op.toLoc).toFunctor.IsEquivalence := by
    apply (monoTest F b).mp
    exact F.isStackFor' _ (show Sieve.generate (Presieve.ofArrows (fun _ : Unit => v)
      (fun _ => b)) ∈ dense197 C w from ⟨v,b,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩)
  letI : Mono a := by
    constructor
    intro t r s e
    apply (cancel_mono (a ≫ g)).mp
    rw [← Category.assoc,← Category.assoc,e]
  letI := test a
  letI : (F.map (g.op.toLoc ≫ a.op.toLoc)).toFunctor.IsEquivalence := test (a ≫ g)
  let e := Cat.Hom.toNatIso (F.mapComp g.op.toLoc a.op.toLoc)
  letI : ((F.map g.op.toLoc).toFunctor ⋙ (F.map a.op.toLoc).toFunctor).IsEquivalence :=
    Functor.isEquivalence_of_iso e
  exact cancelDescentPostcomp (F.map g.op.toLoc).toFunctor (F.map a.op.toLoc).toFunctor
#print axioms refineEquiv198

theorem back198 (d : Change J (dense197 C) E) (Y : AdmissibleOnly (dense197 C) E) {z w : C} (g : w ⟶ z) {v : C} (a₀ : v ⟶ w) [Mono (a₀ ≫ g)]
    (h : split197 d Y z) : split197 d Y w := by
  obtain ⟨X,f,s,r,⟨e⟩⟩ := h
  let a := g.op.op.toLoc
  let U := X.val.map a
  let V := Y.val.map a
  have test (W : AdmissibleOnly (dense197 C) E) (Z : E) :
      (Bicategory.precomp Z (W.val.map a)).IsEquivalence := by
    let F := targetLegs W.val Z
    letI : F.IsStack (dense197 C) := W.property Z
    exact refineEquiv198 F g a₀
  obtain ⟨u,⟨eu⟩⟩ := identityOfPrecomp U (test X _)
  obtain ⟨v,⟨ev⟩⟩ := identityOfPrecomp V (test Y _)
  let t := V ≫ s ≫ u
  let m := returnIso U u eu (test X _)
  let b := f.hom.app ⟨op (op w)⟩
  let c := f.hom.app ⟨op (op z)⟩
  have k : t ≫ U ≅ V ≫ s :=
    (α_ _ _ _) ≪≫ whiskerLeftIso V ((α_ _ _ _) ≪≫ whiskerLeftIso s m ≪≫ (ρ_ s))
  have l : (t ≫ b) ≫ V ≅ V :=
    (α_ _ _ _) ≪≫ whiskerLeftIso t (f.hom.naturality a).symm ≪≫
    (α_ _ _ _).symm ≪≫ whiskerRightIso k c ≪≫ (α_ _ _ _) ≪≫ whiskerLeftIso V e ≪≫ (ρ_ V)
  refine ⟨X,f,t,r,⟨?_⟩⟩
  exact (ρ_ (t ≫ b)).symm ≪≫ whiskerLeftIso (t ≫ b) ev.symm ≪≫
    (α_ _ _ _).symm ≪≫ whiskerRightIso l v ≪≫ ev
#print axioms back198

end Local

section Kernel
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)
open scoped Classical


theorem center198 (z : CategoryTheory.Aut p) :
    (∀ w : CategoryTheory.Aut p, w * z = z * w) ↔
    ∀ u, compatible196 p (extend197 p u) →
      u * embed197 p z = embed197 p z * u := by
  constructor
  · intro h u hu
    obtain ⟨w,rfl⟩ := (image197 p u).mpr hu
    simpa only [map_mul] using congrArg (embed197 p) (h w)
  intro h w
  apply faithful197 p
  rw [map_mul,map_mul]
  exact h _ (compatible197 p w)
#print axioms center198

theorem normal198 (H : Subgroup (CategoryTheory.Aut p)) :
    H.Normal ↔ ∀ u, compatible196 p (extend197 p u) →
      ∀ z ∈ H, u * embed197 p z * u⁻¹ ∈ H.map (embed197 p) := by
  constructor
  · intro h u hu z hz
    obtain ⟨w,rfl⟩ := (image197 p u).mpr hu
    exact ⟨_,h.conj_mem z hz w,by rw [map_mul,map_mul,map_inv]⟩
  intro h
  constructor
  intro z hz w
  obtain ⟨v,hv,e⟩ := h _ (compatible197 p w) z hz
  have eq : v = w * z * w⁻¹ := faithful197 p (by rw [map_mul,map_mul,map_inv]; exact e)
  exact eq ▸ hv
#print axioms normal198

def fixed198 (S : Set (core176 p)) : Subgroup (CategoryTheory.Aut p) where
  carrier := {z | ∀ x ∈ S, embed197 p z x = 1}
  one_mem' := by intro x _; rw [map_one]; rfl
  mul_mem' := by
    intro z w hz hw x hx
    rw [map_mul,Pi.mul_apply,hz x hx,hw x hx,one_mul]
  inv_mem' := by
    intro z hz x hx
    rw [map_inv,Pi.inv_apply,hz x hx,inv_one]
#print axioms fixed198

theorem fixedNormal198 (S : Set (core176 p)) : (fixed198 p S).Normal := by
  constructor
  intro z hz w x hx
  have e : embed197 p z x = 1 := hz x hx
  rw [map_mul,map_mul,map_inv,Pi.mul_apply,Pi.mul_apply,Pi.inv_apply,e,mul_one,mul_inv_cancel]
#print axioms fixedNormal198

theorem detect198 (z : CategoryTheory.Aut p) :
    z = 1 ↔ ∀ x, embed197 p z x = 1 := by
  constructor
  · rintro rfl x
    rw [map_one]
    rfl
  intro h
  apply faithful197 p
  rw [map_one]
  exact funext h
#print axioms detect198

theorem cyclic198 (z : CategoryTheory.Aut p) (S : Set (core176 p)) :
    Subgroup.zpowers z ≤ fixed198 p S ↔ ∀ x ∈ S, embed197 p z x = 1 :=
  Subgroup.zpowers_le
#print axioms cyclic198
end Kernel
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true


section Actual
variable (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
local notation "D" => defect190 hc f a b c d
local notation "G" => gather159 hc f

theorem actual198 : compatible196 (path2 hc (G a).change (G b).change (G c).change (G d).change) (extend197 (path2 hc (G a).change (G b).change (G c).change (G d).change) (embed197 (path2 hc (G a).change (G b).change (G c).change (G d).change) D)) :=
  (image197 (path2 hc (G a).change (G b).change (G c).change (G d).change) _).mp ⟨D,rfl⟩
#print axioms actual198

theorem reconstruct198 :
    (classify197 (path2 hc (G a).change (G b).change (G c).change (G d).change)).symm ⟨embed197 (path2 hc (G a).change (G b).change (G c).change (G d).change) D,actual198 hc f a b c d⟩ = D :=
  (classify197 (path2 hc (G a).change (G b).change (G c).change (G d).change)).symm_apply_apply D
#print axioms reconstruct198

theorem support198 (S : Set (core176 (path2 hc (G a).change (G b).change (G c).change (G d).change))) :
    Subgroup.zpowers D ≤ fixed198 (path2 hc (G a).change (G b).change (G c).change (G d).change) S ↔ ∀ x ∈ S, embed197 (path2 hc (G a).change (G b).change (G c).change (G d).change) D x = 1 :=
  cyclic198 (path2 hc (G a).change (G b).change (G c).change (G d).change) D S
#print axioms support198

theorem obstruction198 (e : i ≤ m) :
    D ≠ 1 ↔ (¬ coherent196 (prefix158 (site158 f) i m e)) ∧
      ∃ x, embed197 (path2 hc (G a).change (G b).change (G c).change (G d).change) D x ≠ 1 := by
  constructor
  · intro h
    refine ⟨necessary197 hc f a b c d e h,?_⟩
    exact not_forall.mp (fun q => h ((detect198 (path2 hc (G a).change (G b).change (G c).change (G d).change) D).mpr q))
  rintro ⟨_,x,h⟩ eq
  exact h ((detect198 (path2 hc (G a).change (G b).change (G c).change (G d).change) D).mp eq x)
#print axioms obstruction198

theorem periods198 (n : ℕ) :
    D ^ n = 1 ↔ ∀ x, (embed197 (path2 hc (G a).change (G b).change (G c).change (G d).change) D x) ^ n = 1 := by
  rw [detect198 (path2 hc (G a).change (G b).change (G c).change (G d).change) (D ^ n),map_pow]
  simp only [Pi.pow_apply]
#print axioms periods198

theorem order198 (n : ℕ) :
    orderOf D ∣ n ↔ ∀ x, orderOf (embed197 (path2 hc (G a).change (G b).change (G c).change (G d).change) D x) ∣ n := by
  simp only [orderOf_dvd_iff_pow_eq_one,periods198 hc f a b c d n]
#print axioms order198
end Actual

def tests198 (i j : ℕ) : Prop :=
  ∀ {s t u v w : ℕ}, i ≤ s → w ≤ j → ∀ (a : Br s t) (b : Br t u) (c : Br u v) (d : Br v w),
    ∀ x, embed197 _ (defect190 hc f a b c d) x = 1
#print axioms tests198

theorem flat198 : tests198 hc f i j ↔ flat190 hc f i j := by
  constructor
  · intro h s t u v w lo hi a b c d
    exact (detect198 _ _).mpr (h lo hi a b c d)
  intro h s t u v w lo hi a b c d
  exact (detect198 _ _).mp (h lo hi a b c d)
#print axioms flat198

theorem pent198 : pent188 hc f i j ↔ tests198 hc f i j :=
  (pent190 hc f).trans (flat198 hc f).symm
#print axioms pent198

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal198 (ok : tests198 hc f i j)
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
  exact universal190 hc f h r ((flat198 hc f).mp ok) F
#print axioms universal198

end Compare
end
end KUOS.Architecture.DependentOriginationEtaV198
