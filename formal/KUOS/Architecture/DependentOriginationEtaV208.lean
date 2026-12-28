import KUOS.Architecture.DependentOriginationEtaV207

/-! Marked realizations, central obstructions and short observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV207
open KUOS.Architecture.DependentOriginationEtaV206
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

section Local
variable {E : Type w} [Bicategory.{u,u} E] {A B : E}

def model208 (p : A ⟶ B) : Prop :=
  ∃ (D : Cat.{u,u}) (T : (B ⟶ B) ⥤ (D ⟶ D)) (U : (D ⟶ D) ⥤ (B ⟶ B))
    (L : (B ⟶ A) ⥤ (D ⟶ Cat.of (Mark205 D)))
    (R : (D ⟶ Cat.of (Mark205 D)) ⥤ (B ⟶ A)),
    Nonempty (𝟭 _ ≅ T ⋙ U) ∧ Nonempty (U ⋙ T ≅ 𝟭 _) ∧ Nonempty (R ⋙ L ≅ 𝟭 _) ∧
    Nonempty (T.obj (𝟙 B) ≅ 𝟙 D) ∧
    ∀ s, Nonempty (T.obj (s ≫ p) ≅ L.obj s ≫ (projection205 D).toCatHom)
#print axioms model208

theorem full208 {D : Cat.{u,u}} (T : (B ⟶ B) ⥤ (D ⟶ D)) (U : (D ⟶ D) ⥤ (B ⟶ B))
    (a : 𝟭 _ ≅ T ⋙ U) (b : U ⋙ T ≅ 𝟭 _) : T.Full ∧ T.Faithful := by
  letI : T.IsEquivalence := (CategoryTheory.Equivalence.mk T U a b).isEquivalence_functor
  exact ⟨inferInstance,inferInstance⟩
#print axioms full208

theorem section208 {D : Cat.{u,u}}
    (L : (B ⟶ A) ⥤ (D ⟶ Cat.of (Mark205 D))) (R : (D ⟶ Cat.of (Mark205 D)) ⥤ (B ⟶ A))
    (c : R ⋙ L ≅ 𝟭 _) : Nonempty (L.obj (R.obj (section205 D).toCatHom) ≅ (section205 D).toCatHom) := by
  exact ⟨c.app (section205 D).toCatHom⟩
#print axioms section208

theorem projection208 {p : A ⟶ B} (h : model208 p) : projection207 p := by
  obtain ⟨D,T,U,L,R,⟨a⟩,⟨b⟩,⟨c⟩,e,m⟩ := h
  obtain ⟨hf,hi⟩ := full208 T U a b
  exact ⟨D,T,L,hf,hi,e,m,_,section208 L R c⟩
#print axioms projection208

theorem split208 {p : A ⟶ B} (h : model208 p) :
    ∃ s, Nonempty (s ≫ p ≅ 𝟙 B) :=
  lift207 (projection208 h)
#print axioms split208

variable {C K : Type u} [SmallCategory C] [SmallCategory K] [IsCofiltered C]
  {J : GrothendieckTopology K}

def atlas208 (d : Change J (dense197 C) E) : Prop :=
  ∀ Y : AdmissibleOnly (dense197 C) E, ∃ (X : AdmissibleOnly (dense197 C) E)
    (p : X ⟶ Y) (t : C), (∀ j, marked207 (X.val.obj (d.val.obj j))) ∧
    model208 (p.hom.app ⟨op (op t)⟩)
#print axioms atlas208

theorem charts208 (d : Change J (dense197 C) E) (h : atlas208 d) : charts207 d := by
  intro Y
  obtain ⟨X,p,t,m,k⟩ := h Y
  exact ⟨X,p,t,m,projection208 k⟩
#print axioms charts208

theorem detect208 (d : Change J (dense197 C) E) (h : atlas208 d) : detect194 d :=
  realize207 d (charts208 d h)
#print axioms detect208

theorem mark208 (D : Cat.{u,u}) : marked207 (Cat.of (Mark205 D)) :=
  ⟨D,𝟭 _,inferInstance,⟨Iso.refl _⟩⟩
#print axioms mark208

theorem actual208 {D : Cat.{u,u}} (p : Cat.of (Mark205 D) ⟶ D)
    (e : p ≅ (projection205 D).toCatHom) : model208 p := by
  refine ⟨D,𝟭 _,𝟭 _,𝟭 _,𝟭 _,⟨Iso.refl _⟩,⟨Iso.refl _⟩,⟨Iso.refl _⟩,⟨Iso.refl _⟩,?_⟩
  exact fun s => ⟨whiskerLeftIso s e⟩
#print axioms actual208

theorem catAtlas208 (d : Change J (dense197 C) Cat.{u,u}) : atlas208 d := by
  intro Y
  obtain ⟨t⟩ := (IsCofiltered.nonempty : Nonempty C)
  obtain ⟨e⟩ := constant207 Y t
  let j : Index C := ⟨op (op t)⟩
  let D := Y.val.obj j
  let M := Cat.of (Mark205 D)
  let X : AdmissibleOnly (dense197 C) Cat.{u,u} := ⟨fixed197 C M,admitted206 _⟩
  let a := e.hom.app j
  let b := e.inv.app j
  let q := (projection205 D).toCatHom
  let p : X ⟶ Y := InducedBicategory.mkHom (fixedMap204 (q ≫ a) ≫ e.inv)
  have u : 𝟙 D ≅ a ≫ b :=
    ⟨e.unit.hom.as.app j,e.unit.inv.as.app j,
      congrArg (fun m => m.as.app j) e.unit.hom_inv_id,
      congrArg (fun m => m.as.app j) e.unit.inv_hom_id⟩
  refine ⟨X,p,t,fun _ => mark208 D,actual208 (D := D) ((q ≫ a) ≫ b) ?_⟩
  exact (α_ q a b) ≪≫ whiskerLeftIso q u.symm ≪≫ (ρ_ q)
#print axioms catAtlas208

theorem catCharts208 (d : Change J (dense197 C) Cat.{u,u}) : charts207 d :=
  charts208 d (catAtlas208 d)
#print axioms catCharts208
end Local

section Obstruction
variable {E : Type w} [Bicategory.{u,u} E] {C K : Type u} [SmallCategory C] [SmallCategory K]
  {J : GrothendieckTopology K} {T : GrothendieckTopology C}

def central208 (z : ∀ A : E, 𝟙 A ⟶ 𝟙 A) : Prop :=
  ∀ {A B : E} (p : A ⟶ B), p ◁ z B =
    (ρ_ p).hom ≫ (λ_ p).inv ≫ (z A ▷ p) ≫ (λ_ p).hom ≫ (ρ_ p).inv
#print axioms central208

theorem blind208 {z : ∀ A : E, 𝟙 A ⟶ 𝟙 A} (c : central208 z)
    {A B : E} (p : A ⟶ B) (h : Subsingleton (𝟙 A ⟶ 𝟙 A)) :
    p ◁ z B = 𝟙 _ := by
  rw [c p,h.elim (z A) (𝟙 _),Bicategory.id_whiskerRight,Category.id_comp,
    Iso.inv_hom_id_assoc,Iso.hom_inv_id]
#print axioms blind208

theorem center208 (d : Change J T E) (h : detect194 d)
    {z : ∀ A : E, 𝟙 A ⟶ 𝟙 A} (c : central208 z)
    (Y : AdmissibleOnly T E) (x : Index K) : z (Y.val.obj (d.val.obj x)) = 𝟙 _ := by
  apply h Y x
  intro X p r
  exact blind208 c (p.hom.app (d.val.obj x)) (r x)
#print axioms center208

theorem noGo208 (d : Change J T E)
    {z : ∀ A : E, 𝟙 A ⟶ 𝟙 A} (c : central208 z)
    (Y : AdmissibleOnly T E) (x : Index K) (ne : z (Y.val.obj (d.val.obj x)) ≠ 𝟙 _) :
    ¬ detect194 d :=
  fun h => ne (center208 d h c Y x)
#print axioms noGo208

theorem noCharts208 [IsCofiltered C] (d : Change J (dense197 C) E)
    {z : ∀ A : E, 𝟙 A ⟶ 𝟙 A} (c : central208 z)
    (Y : AdmissibleOnly (dense197 C) E) (x : Index K)
    (ne : z (Y.val.obj (d.val.obj x)) ≠ 𝟙 _) : ¬ charts207 d :=
  fun h => noGo208 d c Y x ne (realize207 d h)
#print axioms noCharts208
end Obstruction
section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j k l m : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

set_option maxHeartbeats 2400000



abbrev Values208 (g : k ≤ l) (q : Br k l) :=
  ∀ (a : Extensions (J l) E) (x : ↥(core176 (((observe (path159 hc f q g)).app a).hom))),
      CategoryTheory.Aut (face183 hc f g a x.val q)
#print axioms Values208

def read208 (g : k ≤ l) (q : Br k l) :
    joint199 hc f g q →* Values208 hc f g q where
  toFun z a x := observeGroup186 hc f g a x.val q z.val
  map_one' := by
    funext a x
    exact map_one (observeGroup186 hc f g a x.val q)
  map_mul' z w := by
    funext a x
    exact map_mul (observeGroup186 hc f g a x.val q) z.val w.val
#print axioms read208

theorem inj208 (g : k ≤ l) (q : Br k l) : Function.Injective (read208 hc f g q) := by
  intro z w h
  apply faithful205 hc f g q z w
  intro a x hx
  exact congrArg (fun t : Values208 hc f g q => t a ⟨x,hx⟩) h
#print axioms inj208

theorem glue208 {G P : Type*} [Group G] [Group P] (a : G →* P)
    {x : P} {b c : G} (h₂ : a b = x ^ 2) (h₃ : a c = x ^ 3) :
    a (c * b⁻¹) = x := by
  rw [map_mul,map_inv,h₂,h₃,pow_succ' x 2,mul_assoc,mul_inv_cancel,mul_one]
#print axioms glue208

theorem pieces208 {G P : Type*} [Group G] [Group P] (a : G →* P) (x : P) :
    (∃ w, a w = x) ↔ (∃ b, a b = x ^ 2) ∧ (∃ c, a c = x ^ 3) := by
  constructor
  · rintro ⟨w,rfl⟩
    exact ⟨⟨w ^ 2,map_pow a w 2⟩,⟨w ^ 3,map_pow a w 3⟩⟩
  rintro ⟨⟨b,hb⟩,⟨c,hc⟩⟩
  exact ⟨_,glue208 a hb hc⟩
#print axioms pieces208

theorem liftWord208 (g : k ≤ l) (q : Br k l) {v : Values208 hc f g q}
    {b c : CategoryTheory.Aut (path159 hc f q g)}
    (hb : b ∈ seeds199 hc f g q) (hc' : c ∈ seeds199 hc f g q)
    (two : ∀ (a : Extensions (J l) E) (x : Index (K k))
      (hx : x ∈ core176 (((observe (path159 hc f q g)).app a).hom)),
      observeGroup186 hc f g a x q b = v a ⟨x,hx⟩ ^ 2)
    (three : ∀ (a : Extensions (J l) E) (x : Index (K k))
      (hx : x ∈ core176 (((observe (path159 hc f q g)).app a).hom)),
      observeGroup186 hc f g a x q c = v a ⟨x,hx⟩ ^ 3) :
    ∃! w, read208 hc f g q w = v := by
  let B : joint199 hc f g q := ⟨b,Subgroup.subset_closure hb⟩
  let D : joint199 hc f g q := ⟨c,Subgroup.subset_closure hc'⟩
  have h₂ : read208 hc f g q B = v ^ 2 := by funext a x; exact two a x.val x.property
  have h₃ : read208 hc f g q D = v ^ 3 := by funext a x; exact three a x.val x.property
  have h := glue208 (read208 hc f g q) h₂ h₃
  exact ⟨_,h,fun _ e => inj208 hc f g q (e.trans h.symm)⟩
#print axioms liftWord208

theorem interval208 (e : i ≤ j) (r : Br i j) (g : k ≤ l) (q : Br k l)
    (p : CategoryTheory.Aut (path159 hc f r e) →* Values208 hc f g q)
    (pieces : ∀ {s t u : ℕ} (x : Br i s) (y : Br s t) (z : Br t u) (w : Br u j),
      ∀ n : ℕ, n = 2 ∨ n = 3 → ∃ b,
        read208 hc f g q b = p (based199 hc f e r x y z w) ^ n) :
    ∃! m : joint199 hc f e r →* joint199 hc f g q,
      (∀ z, read208 hc f g q (m z) = p z.val) ∧
      (∀ z : joint199 hc f e r, p z.val ≠ 1 → m z ≠ 1) := by
  apply interval207 hc f e r g q p _ (inj208 hc f g q)
  intro s t u x y z w
  exact (pieces208 _ _).mpr ⟨pieces x y z w 2 (Or.inl rfl),pieces x y z w 3 (Or.inr rfl)⟩
#print axioms interval208


def parts208 (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+5 ≤ t → ∀ (e : s ≤ t) (r : Br s t),
    ∀ {a b c : ℕ} (x : Br s a) (y : Br a b) (z : Br b c) (v : Br c t),
      ∀ (A₀ : Extensions (J t) E) (u : Index (K s)),
        u ∈ core176 (((observe (path159 hc f r e)).app A₀).hom) →
        ∀ n : ℕ, n = 2 ∨ n = 3 →
        ∃ (l m : ℕ) (_ : s ≤ l) (_ : m ≤ t) (_ : l + (t-s) > m)
          (g : l ≤ m) (q : Br l m)
          (k : joint199 hc f g q →* CategoryTheory.Aut (face183 hc f e A₀ u r)) (w : joint199 hc f g q),
          k w = observeGroup186 hc f e A₀ u r (based199 hc f e r x y z v) ^ n
#print axioms parts208

theorem step208 (d : parts208 hc f i j) : step201 hc f i j := by
  intro s t lo hi len left right e r
  apply le_bot_iff.mp
  apply (least199 hc f e r ⊥).mpr
  intro a b c x y z v
  change based199 hc f e r x y z v = 1
  apply (separate205 hc f e r _ _).mpr
  intro A₀ u hu
  rw [map_one]
  let p := observeGroup186 hc f e A₀ u r (based199 hc f e r x y z v)
  have kill (n : ℕ) (hn : n = 2 ∨ n = 3) : p ^ n = 1 := by
    obtain ⟨l,m,ll,mm,small,g,q,k,w,eq⟩ := d lo hi len e r x y z v A₀ u hu n hn
    have zero : joint199 hc f g q ≤ ⊥ := by
      by_cases lt : m < t
      · exact le_of_eq ((allRoots199 hc f).mp left ll (by omega) g q)
      exact le_of_eq ((allRoots199 hc f).mp right (by omega) mm g q)
    have hw : w = 1 := Subtype.ext (zero w.property)
    exact eq.symm.trans ((congrArg k hw).trans (map_one k))
  have h := kill 3 (Or.inr rfl)
  rw [pow_succ p 2,kill 2 (Or.inl rfl),one_mul] at h
  exact h
#print axioms step208

theorem pent208 : pent188 hc f i j ↔
    (∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s) ∧ parts208 hc f i j := by
  constructor
  · intro h
    obtain ⟨a,d⟩ := (all205 hc f).mp h
    refine ⟨a,?_⟩
    intro s t lo hi len e r u v w x y z b A₀ j₀ hj n _
    obtain ⟨l,m,ll,mm,small,g,q,k,c,eq⟩ := d lo hi len e r x y z b A₀ j₀ hj
    refine ⟨l,m,ll,mm,small,g,q,(observeGroup186 hc f e A₀ j₀ r).comp k,c ^ n,?_⟩
    rw [map_pow,MonoidHom.comp_apply,eq]
  rintro ⟨a,d⟩
  exact propagate201 hc f a (step208 hc f d)
#print axioms pent208

variable (h : i ≤ j) (r : Br i j)
include r in
theorem all208 (a : ∀ s, i ≤ s → s+4 ≤ j → atom201 hc f s) (d : parts208 hc f i j)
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
  obtain ⟨b,c⟩ := (all205 hc f).mp ((pent208 hc f).mpr ⟨a,d⟩)
  exact universal205 hc f h r b c F
#print axioms all208
end Compare

section Dense
variable {S : ℕ → Type u} [∀ n, SmallCategory (S n)] [∀ n, IsCofiltered (S n)]
  {E : Type w} [Bicategory.{u,u} E]
  (f : ∀ n, Change (dense197 (S n)) (dense197 (S (n+1))) E) {i j : ℕ}

theorem ends208 (h : ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+4 ≤ t → ∀ e : s ≤ t,
    atlas208 (prefix158 (site158 f) s t e)) : ends206 f i j := by
  apply realizedEnds207 f
  intro s t lo hi len e
  exact charts208 _ (h lo hi len e)
#print axioms ends208

theorem densePent208 (hc : SmallCocomplete.{u} E)
    (h : ∀ {s t : ℕ}, i ≤ s → t ≤ j → s+4 ≤ t → ∀ e : s ≤ t,
    atlas208 (prefix158 (site158 f) s t e)) : pent188 hc f i j :=
  pent206 hc f (ends208 f h)
#print axioms densePent208
end Dense
end
end KUOS.Architecture.DependentOriginationEtaV208
