import KUOS.Architecture.DependentOriginationEtaV205

/-! Incoming cones, rigid detection and all-length coherence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV206
open KUOS.Architecture.DependentOriginationEtaV205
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




section Cone
variable {C : Type u} [SmallCategory C] (t : C) (l : ∀ x : C, t ⟶ x)
  (nat : ∀ {x y : C} (f : x ⟶ y), l x ≫ f = l y)

def leg206 (X : Index C) : LocallyDiscrete.mk (op (op t)) ⟶ X :=
  (l X.as.unop.unop).op.op.toLoc
#print axioms leg206

include nat in
theorem comp206 {X Y : Index C} (f : X ⟶ Y) :
    leg206 t l X ≫ f = leg206 t l Y :=
  congrArg (fun k : t ⟶ Y.as.unop.unop => k.op.op.toLoc) (nat f.as.unop.unop)
#print axioms comp206

def cone206 (nat : ∀ {x y : C} (f : x ⟶ y), l x ≫ f = l y)
    (F : Pseudofunctor (Index C) Cat.{u,u}) : fixed197 C (F.obj ⟨op (op t)⟩) ⟶ F where
  app X := F.map (leg206 t l X)
  naturality {X Y} f := F.mapComp' (leg206 t l X) f (leg206 t l Y) (comp206 t l nat f)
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
    rw [F.mapComp'_comp_id_hom]
    simp [fixed197,fixedDiagram]
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (F.mapComp'₀₁₃_hom_comp_whiskerLeft_mapComp'_hom (leg206 t l X) f g
        (leg206 t l Y) (f ≫ g) (leg206 t l Z) (comp206 t l nat f) rfl
        (comp206 t l nat (f ≫ g)))
    rw [F.mapComp'_eq_mapComp] at e
    simpa [fixed197,fixedDiagram] using e
#print axioms cone206

variable [IsCofiltered C]

include nat in
theorem constant206 (Y : AdmissibleOnly (dense197 C) Cat.{u,u}) :
    Nonempty (Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op t)⟩))) := by
  refine ⟨flip193 (promote (cone206 t l nat Y.val) ?_)⟩
  intro X
  obtain ⟨p,hp⟩ := edge201 Y (l X.as.unop.unop)
  let q := CategoryTheory.Equivalence.mk p.hom.toFunctor p.inv.toFunctor
    (Cat.Hom.toNatIso p.unit) (Cat.Hom.toNatIso p.counit)
  change (Y.val.map (l X.as.unop.unop).op.op.toLoc).toFunctor.IsEquivalence
  rw [← hp]
  exact q.isEquivalence_functor
#print axioms constant206

theorem finite206 [FinCategory C] (Y : AdmissibleOnly (dense197 C) Cat.{u,u}) :
    ∃ z : C, Nonempty (Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op z)⟩))) := by
  let c := IsCofiltered.cone (𝟭 C)
  refine ⟨c.pt,constant206 c.pt (fun x => c.π.app x) ?_ Y⟩
  intro x y f
  exact c.w f
#print axioms finite206

variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}

theorem split206 (d : Change J (dense197 C) Cat.{u,u})
    (allowed : ∀ B : Cat.{u,u}, admissible (fixed197 C (Cat.of (Mark205 B))) (dense197 C))
    (con : ∀ Y : AdmissibleOnly (dense197 C) Cat.{u,u}, ∃ z : C,
      Nonempty (Bicategory.Equivalence Y.val (fixed197 C (Y.val.obj ⟨op (op z)⟩)))) :
    obs196 d := by
  intro Y x
  obtain ⟨z,⟨e⟩⟩ := con Y
  have a := observe205 Y z d (allowed _) e x (𝟙 _)
  have sp := (single202 d Y x (𝟙 _)).mp a
  rw [top201 d Y ⟨_,sp (d.val.obj x).as.unop.unop⟩ x]
  exact (dense197 C).top_mem _
#print axioms split206

theorem detect206 [FinCategory C] (d : Change J (dense197 C) Cat.{u,u})
    (h : principal197 C) : detect194 d :=
  observe196 d (split206 d (fun _ => allowed197 h _) finite206)
#print axioms detect206

include nat in
theorem rooted206 (d : Change J (dense197 C) Cat.{u,u}) (h : principal197 C) :
    detect194 d :=
  observe196 d (split206 d (fun _ => allowed197 h _) (fun Y => ⟨t,constant206 t l nat Y⟩))
#print axioms rooted206
end Cone
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000

theorem scalar206 (e : i ≤ j) (r : Br i j)
    (ok : detect194 (prefix158 (site158 f) i j e))
    (z : CategoryTheory.Aut (path159 hc f r e)) : z = 1 :=
  scalar192 (path180 hc f e r) (criterion193.mp (source194 hc f e r ok)) z
#print axioms scalar206

theorem observe206 (e : i ≤ j) (r : Br i j)
    (ok : detect194 (prefix158 (site158 f) i j e))
    (z : CategoryTheory.Aut (path159 hc f r e)) (a : Extensions (J j) E) (x : Index (K i)) :
    observeGroup186 hc f e a x r z = 1 := by
  rw [scalar206 hc f e r ok z,map_one]
#print axioms observe206

theorem inject206 (e : i ≤ j) (r : Br i j)
    (ok : detect194 (prefix158 (site158 f) i j e))
    {P : Type*} (p : joint199 hc f e r → P) : Function.Injective p := by
  intro x y _
  exact Subtype.ext ((scalar206 hc f e r ok x.val).trans (scalar206 hc f e r ok y.val).symm)
#print axioms inject206

theorem image206 (e : i ≤ j) (r : Br i j)
    (ok : detect194 (prefix158 (site158 f) i j e))
    {P : Type*} [Group P] (p : CategoryTheory.Aut (path159 hc f r e) →* P)
    (g : k ≤ l) (q : Br k l) (a : joint199 hc f g q →* P) :
    joint199 hc f e r ≤ a.range.comap p := by
  apply (range205 hc f e r p g q a).mpr
  intro b c d x y z v
  refine ⟨1,?_⟩
  rw [scalar206 hc f e r ok (based199 hc f e r x y z v),map_one,map_one]
#print axioms image206

theorem restrict206 (e : i ≤ j) (r : Br i j)
    (ok : detect194 (prefix158 (site158 f) i j e))
    (g : k ≤ l) (q : Br k l) (short : detect194 (prefix158 (site158 f) k l g))
    {P : Type*} [Group P] (p : CategoryTheory.Aut (path159 hc f r e) →* P)
    (a : joint199 hc f g q →* P) :
    ∃! m : joint199 hc f e r →* joint199 hc f g q, ∀ z, a (m z) = p z.val := by
  let b := p.comp (joint199 hc f e r).subtype
  have inj := inject206 hc f g q short a
  have lift : ∀ z, ∃ y, a y = b z := fun z => image206 hc f e r ok p g q a z.property
  refine ⟨restriction204 b a inj lift,preserve204 b a inj lift,?_⟩
  intro m hm
  apply MonoidHom.ext
  intro z
  exact inj ((hm z).trans (preserve204 b a inj lift z).symm)
#print axioms restrict206

section Four
variable (e : i ≤ i+4)
local notation "A" => DependentOriginationEtaV158.Bracket.tip i
local notation "B" => DependentOriginationEtaV158.Bracket.tip (i+1)
local notation "U" => DependentOriginationEtaV158.Bracket.tip (i+2)
local notation "V" => DependentOriginationEtaV158.Bracket.tip (i+3)

theorem fifth206 (r : Br i (i+4)) (ok : detect194 (prefix158 (site158 f) i (i+4) e)) :
    generator201 hc f e r = 1 ∧ generator201 hc f e r ^ 5 = 1 := by
  have h := scalar206 hc f e r ok (generator201 hc f e r)
  exact ⟨h,by rw [h,one_pow]⟩
#print axioms fifth206

theorem cancel206 (ok : detect194 (prefix158 (site158 f) i (i+4) e)) :
    laps205 (spin161 hc f e (.left (.top A B U) V)) (spin161 hc f e (.top A (.fork B U) V))
      (spin161 hc f e (.right A (.top B U V)))
      (spin161 hc f e (.top A B (.fork U V))).symm
      (spin161 hc f e (.top (.fork A B) U V)).symm = 1 :=
  (actual205 hc f e).trans (fifth206 hc f e (root202 i) ok).2
#print axioms cancel206
end Four

def ends206 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+4 ≤ t → ∀ e : s ≤ t,
    detect194 (prefix158 (site158 f) s t e)
#print axioms ends206

theorem pent206 (d : ends206 f i j) : pent188 hc f i j := by
  apply (pent190 hc f).mpr
  intro s a b c t lo hi x y z v
  have hx := span158 x
  have hy := span158 y
  have hz := span158 z
  have hv := span158 v
  have e : s ≤ t := by omega
  exact (kill194 hc f x y z v e (d lo hi (by omega) e)).1
#print axioms pent206

theorem all206 (d : ends206 f i j) :
    ∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (r : Br s t),
      joint199 hc f e r = ⊥ :=
  (allRoots199 hc f).mp (pent206 hc f d)
#print axioms all206

variable (h : i ≤ j) (r : Br i j)
include r in
theorem universal206 (d : ends206 f i j)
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
  obtain ⟨a,b⟩ := (all205 hc f).mp (pent206 hc f d)
  exact universal205 hc f h r a b F
#print axioms universal206

end Compare

section Applications
variable {K : ℕ → Type u} [∀ n, SmallCategory (K n)]
  [∀ n, IsCofiltered (K n)]
  (hc : SmallCocomplete.{u} Cat.{u,u})
  (f : ∀ n, Change (dense197 (K n)) (dense197 (K (n+1))) Cat.{u,u})
  {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

theorem incoming206 (principal : ∀ n, i+4 ≤ n → n ≤ j → principal197 (K n))
    (cones : ∀ n, i+4 ≤ n → n ≤ j → ∃ (t : K n) (l : ∀ x : K n, t ⟶ x),
      ∀ {x y : K n} (g : x ⟶ y), l x ≫ g = l y) :
    ends206 f i j := by
  intro s t lo hi long e
  obtain ⟨x,l,h⟩ := cones t (by omega) hi
  exact rooted206 x l h _ (principal t (by omega) hi)
#print axioms incoming206

variable [∀ n, FinCategory (K n)]

theorem finiteEnds206 (principal : ∀ n, i+4 ≤ n → n ≤ j → principal197 (K n)) :
    ends206 f i j := by
  intro s t lo hi long e
  exact detect206 _ (principal t (by omega) hi)
#print axioms finiteEnds206

theorem finitePent206 (principal : ∀ n, i+4 ≤ n → n ≤ j → principal197 (K n)) :
    pent188 hc f i j :=
  pent206 hc f (finiteEnds206 f principal)
#print axioms finitePent206

theorem finiteFifth206 (e : i ≤ i+4) (r : Br i (i+4)) (p : principal197 (K (i+4))) :
    generator201 hc f e r = 1 ∧ generator201 hc f e r ^ 5 = 1 :=
  fifth206 hc f e r (detect206 _ p)
#print axioms finiteFifth206
end Applications
end
end KUOS.Architecture.DependentOriginationEtaV206
