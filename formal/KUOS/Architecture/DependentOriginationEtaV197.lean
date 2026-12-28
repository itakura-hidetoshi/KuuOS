import Mathlib.CategoryTheory.Filtered.Basic
import Mathlib.CategoryTheory.SingleObj
import Mathlib.CategoryTheory.Bicategory.Yoneda
import KUOS.Architecture.DependentOriginationEtaV196

/-! Cofiltered descent, nonconstant tests and residual automorphisms.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV197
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
section Cofiltered
variable {C : Type u} [Category.{u} C] [IsCofiltered C]

theorem refine197 {x y z : C} (f : y ⟶ x) (g : z ⟶ x) :
    ∃ w : C, ∃ (a : w ⟶ y) (b : w ⟶ z), a ≫ f = b ≫ g := by
  obtain ⟨v,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs y z
  obtain ⟨w,t,h⟩ := IsCofilteredOrEmpty.cone_maps (a ≫ f) (b ≫ g)
  exact ⟨w,t ≫ a,t ≫ b,by simpa only [Category.assoc] using h⟩
#print axioms refine197

def dense197 (C : Type u) [Category.{u} C] [IsCofiltered C] : GrothendieckTopology C where
  sieves x := {S | ∃ y, ∃ f : y ⟶ x, S f}
  top_mem' x := ⟨x,𝟙 _,trivial⟩
  pullback_stable' x y S f h := by
    obtain ⟨z,g,hg⟩ := h
    obtain ⟨w,a,b,e⟩ := refine197 f g
    refine ⟨w,a,?_⟩
    change S (a ≫ f)
    rw [e]
    exact S.downward_closed hg b
  transitive' x S h R k := by
    obtain ⟨z,g,hg⟩ := h
    obtain ⟨y,f,hf⟩ := @k z g hg
    exact ⟨y,f ≫ g,hf⟩
#print axioms dense197

theorem single197 {x y : C} (f : y ⟶ x) :
    Sieve.generate (Presieve.ofArrows (fun _ : ULift.{u} Unit => y) (fun _ => f)) ∈ dense197 C x :=
  ⟨y,f,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk (ULift.up ()))⟩
#print axioms single197

variable {E : Type w} [Bicategory.{u,u} E] {K : Type u} [Category.{u} K]
  {J : GrothendieckTopology K}

theorem one197 (Y : AdmissibleOnly (dense197 C) E) (x : Index C)
    {y : C} (f : y ⟶ x.as.unop.unop) (b : 𝟙 (Y.val.obj x) ⟶ 𝟙 (Y.val.obj x))
    (h : Y.val.map f.op.op.toLoc ◁ b = 𝟙 _) : b = 𝟙 _ :=
  local195 Y x (fun _ : ULift.{u} Unit => f) (single197 f) b (fun _ => h)
#print axioms one197

theorem agreement197 (Y : AdmissibleOnly (dense197 C) E) (x : Index C)
    {y : C} (f : y ⟶ x.as.unop.unop) (s t : 𝟙 (Y.val.obj x) ⟶ 𝟙 (Y.val.obj x))
    (h : Y.val.map f.op.op.toLoc ◁ s = Y.val.map f.op.op.toLoc ◁ t) : s = t := by
  let F := targetLegs Y.val (Y.val.obj x)
  letI : F.IsStack (dense197 C) := Y.property _
  have a := F.isStackFor' _ (single197 f)
  rw [F.IsStackFor_generate_iff,F.isStackFor_ofArrows_iff] at a
  letI : (F.toDescentData (fun _ : ULift.{u} Unit => f)).IsEquivalence := a
  apply (F.toDescentData (fun _ : ULift.{u} Unit => f)).map_injective
  apply Pseudofunctor.DescentData.hom_ext
  exact fun _ => h
#print axioms agreement197

theorem sieve197 (d : Change J (dense197 C) E) : obs196 d ↔
    ∀ (Y : AdmissibleOnly (dense197 C) E) (x : Index K),
      ∃ z : C, ∃ g : z ⟶ (d.val.obj x).as.unop.unop, arrows196 d Y x g := by
  constructor
  · intro h Y x
    obtain ⟨I,D,g,cov,lift⟩ := (intrinsic196 d).mp h Y x
    by_contra n
    have bot : Sieve.generate (Presieve.ofArrows D g) ≤ ⊥ := by
      rw [Sieve.generate_le_iff]
      rintro z f ⟨i⟩
      exact (n ⟨D i,g i,lift i⟩).elim
    obtain ⟨z,f,hf⟩ := cov
    exact @bot z f hf
  intro h Y x
  obtain ⟨z,f,hf⟩ := h Y x
  exact ⟨z,f,Sieve.le_generate _ _ _ hf⟩
#print axioms sieve197

theorem propagate197 (hc : SmallCocomplete.{u} E) (d : Change J (dense197 C) E)
    (h : ∀ (Y : AdmissibleOnly (dense197 C) E) (x : Index K),
      ∃ z : C, ∃ g : z ⟶ (d.val.obj x).as.unop.unop, arrows196 d Y x g) :
    probe181 (trSite hc d) := by
  exact transfer193 hc d (pull194 d (observe196 d ((sieve197 d).mpr h)))
#print axioms propagate197
end Cofiltered

section Kernel
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)
open scoped Classical

def extend197 (u : ∀ x : core176 p, CategoryTheory.Aut (p.app x.val)) (x : X) :
    CategoryTheory.Aut (p.app x) :=
  if h : x ∈ core176 p then u ⟨x,h⟩ else Iso.refl _
#print axioms extend197

def coordinates197 (z : CategoryTheory.Aut p) (x : core176 p) :
    CategoryTheory.Aut (p.app x.val) :=
  ⟨z.hom.as.app x.val,z.inv.as.app x.val,congrArg (fun m => m.as.app x.val) z.hom_inv_id,
    congrArg (fun m => m.as.app x.val) z.inv_hom_id⟩
#print axioms coordinates197

theorem recover197 (z : CategoryTheory.Aut p) (x : X) :
    (extend197 p (coordinates197 p z) x).hom = z.hom.as.app x := by
  unfold extend197
  split
  · rfl
  · exact (outside177 p z x (by assumption)).symm
#print axioms recover197

theorem compatible197 (z : CategoryTheory.Aut p) :
    compatible196 p (extend197 p (coordinates197 p z)) := by
  intro x y f
  rw [recover197,recover197]
  exact z.hom.as.naturality f
#print axioms compatible197

def classify197 : CategoryTheory.Aut p ≃
    {u : ∀ x : core176 p, CategoryTheory.Aut (p.app x.val) // compatible196 p (extend197 p u)} where
  toFun z := ⟨coordinates197 p z,compatible197 p z⟩
  invFun u := Pseudofunctor.StrongTrans.isoMk (extend197 p u.val) u.property
  left_inv z := by
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    exact recover197 p z
  right_inv u := by
    apply Subtype.ext
    funext x
    apply Iso.ext
    change (extend197 p u.val x.val).hom = (u.val x).hom
    rw [extend197,dif_pos x.property]
#print axioms classify197

def embed197 : CategoryTheory.Aut p →* (∀ x : core176 p, CategoryTheory.Aut (p.app x.val)) where
  toFun := coordinates197 p
  map_one' := by funext x; apply Iso.ext; rfl
  map_mul' _ _ := by funext x; apply Iso.ext; rfl
#print axioms embed197

theorem faithful197 : Function.Injective (embed197 p) := by
  intro z w h
  apply (classify197 p).injective
  exact Subtype.ext h
#print axioms faithful197

theorem image197 (u : ∀ x : core176 p, CategoryTheory.Aut (p.app x.val)) :
    u ∈ (embed197 p).range ↔ compatible196 p (extend197 p u) := by
  constructor
  · rintro ⟨z,rfl⟩
    exact compatible197 p z
  intro h
  exact ⟨(classify197 p).symm ⟨u,h⟩,congrArg Subtype.val ((classify197 p).apply_symm_apply ⟨u,h⟩)⟩
#print axioms image197
end Kernel
section Split
variable {K C : Type u} [Category.{u} K] [Category.{u} C]
  {J : GrothendieckTopology K} {T : GrothendieckTopology C}
  {E : Type w} [Bicategory.{u,u} E] (d : Change J T E)

def split197 (Y : AdmissibleOnly T E) (z : C) : Prop :=
  ∃ (X : AdmissibleOnly T E) (f : X ⟶ Y) (s : Y.val.obj ⟨op (op z)⟩ ⟶ X.val.obj ⟨op (op z)⟩),
    rigid196 d X ∧ Nonempty (s ≫ f.hom.app ⟨op (op z)⟩ ≅ 𝟙 _)
#print axioms split197

theorem forward197 (Y : AdmissibleOnly T E) (x : Index K) {z : C}
    (g : z ⟶ (d.val.obj x).as.unop.unop) (h : split197 d Y z) :
    arrows196 d Y x g := by
  obtain ⟨X,f,s,r,⟨e⟩⟩ := h
  let a := g.op.op.toLoc
  refine ⟨X,f,s ≫ X.val.map a,r,⟨?_⟩⟩
  exact (α_ _ _ _) ≪≫ whiskerLeftIso s (f.hom.naturality a) ≪≫
    (α_ _ _ _).symm ≪≫ whiskerRightIso e (Y.val.map a) ≪≫ (λ_ _)
#print axioms forward197

theorem back197 (Y : AdmissibleOnly T E) {z w : C} (g : w ⟶ z) [Mono g]
    (cov : Sieve.generate (Presieve.ofArrows (fun _ : Unit => w) (fun _ => g)) ∈ T z)
    (h : split197 d Y z) : split197 d Y w := by
  obtain ⟨X,f,s,r,⟨e⟩⟩ := h
  let a := g.op.op.toLoc
  let U := X.val.map a
  let V := Y.val.map a
  have test (W : AdmissibleOnly T E) (Z : E) :
      (Bicategory.precomp Z (W.val.map a)).IsEquivalence := by
    let F := targetLegs W.val Z
    letI : F.IsStack T := W.property Z
    exact (monoTest F g).mp (F.isStackFor' _ cov)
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
#print axioms back197

theorem generate197 [IsCofiltered C] (p : Change J (dense197 C) E)
    (mono : ∀ {x y : C} (f : x ⟶ y), Mono f)
    (h : ∀ Y : AdmissibleOnly (dense197 C) E, ∃ z, split197 p Y z) : obs196 p := by
  apply (sieve197 p).mpr
  intro Y x
  obtain ⟨z,hz⟩ := h Y
  obtain ⟨w,a,b,_⟩ := IsCofilteredOrEmpty.cone_objs z (p.val.obj x).as.unop.unop
  letI := mono a
  exact ⟨w,b,forward197 p Y x b (back197 p Y a
    ⟨w,a,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩ hz)⟩
#print axioms generate197
end Split

section General
variable {C : Type u} [Category.{u} C] [IsCofiltered C]

def principal197 (C : Type u) [Category.{u} C] [IsCofiltered C] : Prop :=
  ∀ (x : C) (S : Sieve x), S ∈ dense197 C x →
    ∃ (y : C) (f : y ⟶ x), Mono f ∧
      S = Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => f))
#print axioms principal197

abbrev fixed197 (C : Type u) [Category.{u} C] (A : Cat.{u,u}) :
    Pseudofunctor (Index C) Cat.{u,u} := fixedDiagram (C := Cᵒᵖ) A
#print axioms fixed197

theorem allowed197 (h : principal197 C) (A : Cat.{u,u}) :
    admissible (fixed197 C A) (dense197 C) := by
  intro Z
  apply Pseudofunctor.IsStack.of_isStackFor
  intro x S cov
  obtain ⟨y,f,m,rfl⟩ := h x S cov
  letI := m
  apply (monoTest _ f).mpr
  exact (densityPre (Bicategory.Equivalence.id A) Z).isEquivalence_functor
#print axioms allowed197

variable (t : C) (l : ∀ x : C, x ⟶ t)
  (nat : ∀ {x y : C} (f : x ⟶ y), f ≫ l y = l x)

def leg197 (X : Index C) : X ⟶ LocallyDiscrete.mk (op (op t)) :=
  (l X.as.unop.unop).op.op.toLoc
#print axioms leg197

omit [IsCofiltered C] in
include nat in
theorem legComp197 {X Y : Index C} (f : X ⟶ Y) :
    f ≫ leg197 t l Y = leg197 t l X :=
  congrArg (fun k : X.as.unop.unop ⟶ t => k.op.op.toLoc) (nat f.as.unop.unop)
#print axioms legComp197

def unit197 (nat : ∀ {x y : C} (f : x ⟶ y), f ≫ l y = l x)
    (F : Pseudofunctor (Index C) Cat.{u,u}) : F ⟶ fixed197 C (F.obj ⟨op (op t)⟩) where
  app X := F.map (leg197 t l X)
  naturality {X Y} f := (F.mapComp' f (leg197 t l Y) (leg197 t l X) (legComp197 t l nat f)).symm
  naturality_naturality {X Y f g} m := by
    have e := LocallyDiscrete.eq_of_hom m
    subst g
    have k : m = 𝟙 f := Subsingleton.elim _ _
    subst m
    simp
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (F.mapComp' (𝟙 X) (leg197 t l X) (leg197 t l X) (Category.id_comp _)).inv.toNatTrans.app x ≫ 𝟙 _ =
      (F.map (leg197 t l X)).toFunctor.map ((F.mapId X).hom.toNatTrans.app x) ≫ 𝟙 _ ≫ 𝟙 _
    rw [F.mapComp'_id_comp_inv]
    simp
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (F.mapComp'₀₂₃_inv f g (leg197 t l Z) (f ≫ g) (leg197 t l Y) (leg197 t l X)
        rfl (legComp197 t l nat g) (legComp197 t l nat (f ≫ g)))
    rw [F.mapComp'_eq_mapComp] at e
    simpa [fixed197,fixedDiagram] using e

#print axioms unit197

def constant197 (C : Type u) [Category.{u} C] (A : Cat.{u,u}) (z : A) :
    fixed197 C (Cat.of (Discrete (ULift.{u} Unit))) ⟶ fixed197 C A where
  app _ := ((Functor.const (Discrete (ULift.{u} Unit))).obj z).toCatHom
  naturality _ := Iso.refl _
  naturality_naturality := by intros; simp [fixedDiagram]
  naturality_id := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
  naturality_comp := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
#print axioms constant197

variable (m : ∀ x, Mono (l x))
include nat m
theorem constantEquiv197 (Y : AdmissibleOnly (dense197 C) Cat.{u,u}) :
    Nonempty (Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op t)⟩))) := by
  refine ⟨promote (unit197 t l nat Y.val) ?_⟩
  intro x
  let a := l x.as.unop.unop
  letI : Mono a := m x.as.unop.unop
  let f := Y.val.map (leg197 t l x)
  have h (Z : Cat.{u,u}) : (Bicategory.precomp Z f).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack (dense197 C) := Y.property Z
    have cov : Sieve.generate (Presieve.ofArrows (fun _ : Unit => x.as.unop.unop)
        (fun _ => a)) ∈ dense197 C t :=
      ⟨x.as.unop.unop,a,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩
    exact (monoTest F a).mp (F.isStackFor' _ cov)
  obtain ⟨r,⟨e⟩⟩ := identityOfPrecomp f (h _)
  let q := liftEquiv f r e (h _)
  let t := CategoryTheory.Equivalence.mk f.toFunctor r.toFunctor
    (Cat.Hom.toNatIso q.unit) (Cat.Hom.toNatIso q.counit)
  exact t.isEquivalence_functor
#print axioms constantEquiv197

theorem chartless197 (h : principal197 C) {K : Type u} [Category.{u} K]
    {J : GrothendieckTopology K} (d : Change J (dense197 C) Cat.{u,u}) :
    retract196 d := by
  intro Y x
  let a := (d.val.obj x).as.unop.unop
  refine ⟨ULift.{u} Unit,fun _ => a,fun _ => 𝟙 a,single197 (𝟙 a),?_⟩
  intro i y
  obtain ⟨e⟩ := constantEquiv197 t l nat m Y
  let X : AdmissibleOnly (dense197 C) Cat.{u,u} :=
    ⟨fixed197 C (Cat.of (Discrete (ULift.{u} Unit))),allowed197 h _⟩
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
#print axioms chartless197

theorem coflat197 (h : principal197 C) (hc : SmallCocomplete.{u} Cat.{u,u})
    (f : ∀ _ : ℕ, Change (dense197 C) (dense197 C) Cat.{u,u}) (i j : ℕ) :
    flat190 (J := fun _ => dense197 C) hc f i j ∧
      pent188 (J := fun _ => dense197 C) hc f i j := by
  have ok : enough194 (J := fun _ => dense197 C) f i j := by
    intro s v lo up e
    exact point196 _ (chartless197 t l nat m h _)
  exact ⟨flat194 hc f ok,(pent194 hc f ok).1⟩
#print axioms coflat197
end General

section Nonconstant
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
theorem retract197 (d : Change J T Cat.{u,u}) (h : charts195 T) : retract196 d := by
  intro Y x
  obtain ⟨I,D,g,cov,ok⟩ := h (d.val.obj x).as.unop.unop
  refine ⟨I,D,g,cov,?_⟩
  intro m y
  let i := op (op (D m))
  let X : AdmissibleOnly T Cat.{u,u} := ⟨rep i,ok m⟩
  have rigid : ∀ j : Index K, Subsingleton (𝟙 (X.val.obj (d.val.obj j)) ⟶ 𝟙 (X.val.obj (d.val.obj j))) := by
    intro j
    constructor
    intro a c
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext k
    exact (show ∀ (a b : (show Discrete (i ⟶ (d.val.obj j).as) from k) ⟶
      (show Discrete (i ⟶ (d.val.obj j).as) from k)), a = b from
        fun _ _ => Subsingleton.elim _ _) _ _
  let f : X ⟶ Y := InducedBicategory.mkHom (repElement i Y.val y)
  exact ⟨X,f,Discrete.mk (g m).op.op,rigid,𝟙 _,𝟙 _,Category.id_comp _⟩
#print axioms retract197

abbrev varying197 := rep (op (op true))
#print axioms varying197

theorem nonconstant197 (A : Cat.{0,0}) :
    ¬ Nonempty (Bicategory.Equivalence varying197 (fixedDiagram (C := Boolᵒᵖ) A)) := by
  rintro ⟨e⟩
  let t : Index Bool := ⟨op (op true)⟩
  let s : Index Bool := ⟨op (op false)⟩
  let a : A := (e.hom.app t).toFunctor.obj (Discrete.mk (𝟙 (op (op true))))
  let b : Discrete (op (op true) ⟶ op (op false)) := (e.inv.app s).toFunctor.obj a
  exact (by decide : ¬ true ≤ false) (leOfHom b.as.unop.unop)
#print axioms nonconstant197

theorem example197 {B : Type} [Category.{0} B] {U : GrothendieckTopology B} (d : Change U (⊥ : GrothendieckTopology Bool) Cat.{0,0}) :
    admissible varying197 (⊥ : GrothendieckTopology Bool) ∧
    (∀ A : Cat.{0,0}, ¬ Nonempty (Bicategory.Equivalence varying197
      (fixedDiagram (C := Boolᵒᵖ) A))) ∧ detect194 d := by
  refine ⟨fun _ => DependentOriginationEtaV4.isStackBot _,nonconstant197,?_⟩
  apply mixed194
  exact fun _ => Or.inl (fun _ => DependentOriginationEtaV4.isStackBot _)
#print axioms example197
end Nonconstant
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

def enough197 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ e : s ≤ t, coherent196 (prefix158 (site158 f) s t e)
#print axioms enough197

theorem source197 (e : i ≤ j) (x : Br i j)
    (ok : coherent196 (prefix158 (site158 f) i j e)) :
    pair193 (prefix158 (source158 hc f) i j e) := by
  obtain ⟨w,_⟩ := path180 hc f e x
  exact criterion193.mpr (reverse193 w (transfer193 hc _ ((criterion196 _).mp ok)))
#print axioms source197

theorem kill197 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
    (e : i ≤ m) (ok : coherent196 (prefix158 (site158 f) i m e)) :
    defect190 hc f a b c d = 1 ∧ orderOf (defect190 hc f a b c d) = 1 := by
  obtain ⟨g,h,s,t,es,et,co⟩ := source197 hc f e (.fork (.fork (.fork a b) c) d) ok
  obtain ⟨_,_,eq⟩ := arithmetic192 hc f a b c d e g h s t co
  have id := (identity190 hc f a b c d).mpr eq
  exact ⟨id,orderOf_eq_one_iff.mpr id⟩
#print axioms kill197

theorem flat197 (ok : enough197 f i j) : flat190 hc f i j := by
  intro s t u v w lo hi p q r z
  let e := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) r) z)).le
  exact (kill197 hc f p q r z e (ok lo hi e)).1
#print axioms flat197

theorem pent197 (ok : enough197 f i j) :
    pent188 hc f i j ∧ (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) :=
  ⟨(pent190 hc f).mpr (flat197 hc f ok),(group190 hc f).mp (flat197 hc f ok)⟩
#print axioms pent197

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal197 (ok : enough197 f i j)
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
  exact universal190 hc f h r (flat197 hc f ok) F
#print axioms universal197

theorem necessary197 (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m)
    (e : i ≤ m) (bad : defect190 hc f a b c d ≠ 1) :
    ¬ coherent196 (prefix158 (site158 f) i m e) :=
  fun h => bad (kill197 hc f a b c d e h).1
#print axioms necessary197
end Compare
end
end KUOS.Architecture.DependentOriginationEtaV197
