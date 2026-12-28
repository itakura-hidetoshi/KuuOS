import Mathlib.CategoryTheory.SingleObj
import Mathlib.CategoryTheory.Bicategory.Yoneda
import KUOS.Architecture.DependentOriginationEtaV195

/-! Intrinsic observation families and coherent residual symmetries.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV196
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
section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E]

def rigid196 (d : Change J T E) (X : AdmissibleOnly T E) : Prop :=
  ∀ j : Index K, Subsingleton (𝟙 (X.val.obj (d.val.obj j)) ⟶ 𝟙 (X.val.obj (d.val.obj j)))
#print axioms rigid196

def arrows196 (d : Change J T E) (Y : AdmissibleOnly T E) (x : Index K) :
    Presieve (d.val.obj x).as.unop.unop :=
  fun {z} g => ∃ (X : AdmissibleOnly T E) (f : X ⟶ Y)
      (a : Y.val.obj ⟨op (op z)⟩ ⟶ X.val.obj (d.val.obj x)),
      rigid196 d X ∧ Nonempty (a ≫ f.hom.app (d.val.obj x) ≅ Y.val.map g.op.op.toLoc)
#print axioms arrows196

def obs196 (d : Change J T E) : Prop :=
  ∀ (Y : AdmissibleOnly T E) (x : Index K),
    Sieve.generate (arrows196 d Y x) ∈ T (d.val.obj x).as.unop.unop
#print axioms obs196

theorem intrinsic196 (d : Change J T E) : obs196 d ↔ family195 d := by
  constructor
  · intro h Y x
    let R := arrows196 d Y x
    let I := Σ z : L, {g : z ⟶ (d.val.obj x).as.unop.unop // R g}
    refine ⟨I,fun i => i.1,fun i => i.2.val,?_,fun i => i.2.property⟩
    apply T.superset_covering _ (h Y x)
    rw [Sieve.generate_le_iff]
    intro z g hg
    exact Sieve.le_generate _ _ _ (Presieve.ofArrows.mk (show I from ⟨z,g,hg⟩))
  intro h Y x
  obtain ⟨I,D,g,cov,lift⟩ := h Y x
  apply T.superset_covering _ cov
  rw [Sieve.generate_le_iff]
  rintro z a ⟨i⟩
  exact Sieve.le_generate _ _ _ (lift i)
#print axioms intrinsic196

theorem observe196 (d : Change J T E) (h : obs196 d) : detect194 d :=
  derive195 d ((intrinsic196 d).mp h)
#print axioms observe196

theorem self196 (d : Change J T E) (Y : AdmissibleOnly T E) (r : rigid196 d Y)
    (x : Index K) : Sieve.generate (arrows196 d Y x) = ⊤ := by
  apply Sieve.id_mem_iff_eq_top.mp
  apply Sieve.le_generate
  refine ⟨Y,𝟙 Y,𝟙 _,r,?_⟩
  exact ⟨(λ_ (𝟙 (Y.val.obj (d.val.obj x)))) ≪≫ (Y.val.mapId (d.val.obj x)).symm⟩
#print axioms self196

theorem auto196 (d : Change J T E)
    (r : ∀ A : E, Subsingleton (𝟙 A ⟶ 𝟙 A)) : obs196 d := by
  intro Y x
  rw [self196 d Y (fun _ => r _) x]
  exact T.top_mem _
#print axioms auto196

def retract196 (d : Change J T Cat.{u,u}) : Prop :=
  ∀ (Y : AdmissibleOnly T Cat.{u,u}) (x : Index K),
    ∃ (I : Type u) (D : I → L) (g : ∀ i, D i ⟶ (d.val.obj x).as.unop.unop),
      Sieve.generate (Presieve.ofArrows D g) ∈ T (d.val.obj x).as.unop.unop ∧
      ∀ (i : I) (y : Y.val.obj ⟨op (op (D i))⟩),
        ∃ (X : AdmissibleOnly T Cat.{u,u}) (f : X ⟶ Y) (z : X.val.obj (d.val.obj x)),
          rigid196 d X ∧
          ∃ (s : (Y.val.map (g i).op.op.toLoc).toFunctor.obj y ⟶
            (f.hom.app (d.val.obj x)).toFunctor.obj z)
            (t : (f.hom.app (d.val.obj x)).toFunctor.obj z ⟶
            (Y.val.map (g i).op.op.toLoc).toFunctor.obj y), s ≫ t = 𝟙 _
#print axioms retract196

theorem point196 (d : Change J T Cat.{u,u}) (h : retract196 d) : detect194 d := by
  intro Y x b test
  obtain ⟨I,D,g,cov,lift⟩ := h Y x
  apply local195 Y (d.val.obj x) g cov b
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  obtain ⟨X,f,z,r,s,t,st⟩ := lift i y
  let w : 𝟭 (Y.val.obj (d.val.obj x)) ⟶ 𝟭 (Y.val.obj (d.val.obj x)) := b.toNatTrans
  let a := (Y.val.map (g i).op.op.toLoc).toFunctor.obj y
  let c := (f.hom.app (d.val.obj x)).toFunctor.obj z
  have hc : w.app c = 𝟙 _ := congrArg (fun m => m.toNatTrans.app z) (test X f r)
  have eq : t ≫ w.app a = w.app c ≫ t := w.naturality t
  change w.app a = 𝟙 _
  have ht : t ≫ w.app a = t :=
    eq.trans ((congrArg (fun m : c ⟶ c => m ≫ t) hc).trans (Category.id_comp t))
  exact (Category.id_comp (w.app a)).symm.trans
    ((congrArg (fun m : a ⟶ a => m ≫ w.app a) st.symm).trans
      ((Category.assoc s t (w.app a)).trans ((congrArg (fun m => s ≫ m) ht).trans st)))
#print axioms point196
end Sites

section Kernel
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

def closed196 (S : Set X) : Prop :=
  ∀ x, (∀ u : p.app x ≅ p.app x, u.hom ≠ 𝟙 _ →
    (∀ f : x ⟶ x, F.map f ◁ u.hom ≫ (p.naturality f).hom =
      (p.naturality f).hom ≫ u.hom ▷ G.map f) → detects175 p S x u) → x ∈ S
#print axioms closed196

def generated196 : Set X := {x | ∀ S : Set X, closed196 p S → x ∈ S}
#print axioms generated196

theorem dual196 (S : Set X) : closed196 p S ↔ blind176 p Sᶜ := by
  classical
  constructor
  · intro h x hx
    by_contra bad
    apply hx
    apply h x
    intro u ne nat
    by_contra miss
    exact bad ⟨u,ne,nat,by rwa [compl_compl]⟩
  intro h x test
  by_contra hx
  obtain ⟨u,ne,nat,no⟩ := h x hx
  rw [compl_compl] at no
  exact no (test u ne nat)
#print axioms dual196

theorem exact196 : generated196 p = (core176 p)ᶜ := by
  classical
  apply Set.ext
  intro x
  constructor
  · intro hx
    exact hx _ ((dual196 p _).mpr (by rw [compl_compl]; exact greatest176 p))
  intro hx S h
  by_contra n
  exact hx ⟨Sᶜ,(dual196 p S).mp h,n⟩
#print axioms exact196

theorem complete196 : generated196 p = Set.univ ↔ core176 p = ∅ := by
  rw [exact196]
  constructor
  · intro h
    apply Set.eq_empty_iff_forall_notMem.mpr
    intro x
    change x ∈ (core176 p)ᶜ
    rw [h]
    exact Set.mem_univ _
  intro h
  simp [h]
#print axioms complete196

def compatible196 (u : ∀ x, p.app x ≅ p.app x) : Prop :=
  ∀ {x y} (f : x ⟶ y), F.map f ◁ (u y).hom ≫ (p.naturality f).hom =
    (p.naturality f).hom ≫ (u x).hom ▷ G.map f
#print axioms compatible196

theorem residual196 : Subsingleton (p ≅ p) ↔
    ∀ u : ∀ x, p.app x ≅ p.app x, compatible196 p u →
      ∀ x ∈ core176 p, (u x).hom = 𝟙 _ := by
  constructor
  · intro r u h x _
    let z : p ≅ p := Pseudofunctor.StrongTrans.isoMk u h
    exact congrArg (fun q : p ≅ p => q.hom.as.app x) (r.elim z (Iso.refl p))
  intro h
  have uniq (z : p ≅ p) : z = Iso.refl p := by
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro x
    by_cases hx : x ∈ core176 p
    · let u : ∀ y, p.app y ≅ p.app y := fun y =>
        ⟨z.hom.as.app y,z.inv.as.app y,congrArg (fun m => m.as.app y) z.hom_inv_id,
          congrArg (fun m => m.as.app y) z.inv_hom_id⟩
      exact h u (fun _ => z.hom.as.naturality _) x hx
    exact outside177 p z x hx
  exact ⟨fun z w => (uniq z).trans (uniq w).symm⟩
#print axioms residual196
def residualTest196 : Prop :=
  ∀ u : ∀ x, p.app x ≅ p.app x, compatible196 p u →
    ∀ x ∈ core176 p, (u x).hom = 𝟙 _
#print axioms residualTest196
end Kernel
section Changes
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E] (d : Change J T E)

def coherent196 : Prop :=
  let P := pull J T E d.val d.property
  residualTest196 (𝟙 P)
#print axioms coherent196

theorem criterion196 : coherent196 d ↔ probe181 (pull J T E d.val d.property) := by
  let P := pull J T E d.val d.property
  constructor
  · intro h
    exact probe193 (fun z => ((residual196 (𝟙 P)).mpr h).elim z (Iso.refl _))
  intro h
  exact (residual196 (𝟙 P)).mp (rigid181 h)
#print axioms criterion196
end Changes

section Arbitrary


variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
  (hi : ∀ A : E, Subsingleton (𝟙 A ⟶ 𝟙 A))
  {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
include hi
theorem automatic196 : enough194 f i j := by
  intro s t lo up e
  exact observe196 _ (auto196 _ hi)
#print axioms automatic196

theorem arbitrary196 : flat190 hc f i j ∧ pent188 hc f i j ∧
    (∀ {s t : ℕ}, i ≤ s → t ≤ j → ∀ (e : s ≤ t) (x : Br s t),
      holonomy186 hc f e x = ⊥) :=
  ⟨flat194 hc f (automatic196 f hi),pent194 hc f (automatic196 f hi)⟩
#print axioms arbitrary196

variable (h : i ≤ j) (r : Br i j)
include r in
theorem general196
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
  exact universal190 hc f h r (flat194 hc f (automatic196 f hi)) F
#print axioms general196

end Arbitrary
section Chain
open KUOS.Architecture.DependentOriginationEtaV116 (fixedDiagram monoTest)
set_option maxHeartbeats 16000000
abbrev Chain196 := ℕᵒᵖ
#print axioms Chain196

def dense196 : GrothendieckTopology Chain196 where
  sieves x := {S | ∃ y, ∃ f : y ⟶ x, S f}
  top_mem' x := ⟨x,𝟙 _,trivial⟩
  pullback_stable' x y S f h := by
    obtain ⟨z,g,hg⟩ := h
    let w := op (max y.unop z.unop)
    let a : w ⟶ y := (homOfLE (le_max_left y.unop z.unop)).op
    let b : w ⟶ z := (homOfLE (le_max_right y.unop z.unop)).op
    refine ⟨w,a,?_⟩
    change S (a ≫ f)
    rw [Subsingleton.elim (a ≫ f) (b ≫ g)]
    exact S.downward_closed hg b
  transitive' x S h R k := by
    obtain ⟨z,g,hg⟩ := h
    obtain ⟨y,f,hf⟩ := @k z g hg
    exact ⟨y,f ≫ g,hf⟩
#print axioms dense196

theorem mono196 {x y : Chain196} (f : x ⟶ y) : Mono f :=
  ⟨by intros; exact Subsingleton.elim _ _⟩
#print axioms mono196

theorem singleton196 {x y : Chain196} (f : x ⟶ y) :
    Sieve.generate (Presieve.ofArrows (fun _ : Unit => x) (fun _ => f)) ∈ dense196 y :=
  ⟨x,f,Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())⟩
#print axioms singleton196

theorem principal196 {x : Chain196} (S : Sieve x) (h : S ∈ dense196 x) :
    ∃ y : Chain196, ∃ f : y ⟶ x, S =
      Sieve.generate (Presieve.ofArrows (fun _ : Unit => y) (fun _ => f)) := by
  classical
  let P := fun n : ℕ => ∃ f : op n ⟶ x, S f
  have ex : ∃ n, P n := by
    obtain ⟨z,g,hg⟩ := h
    exact ⟨z.unop,g,hg⟩
  obtain ⟨f,hf⟩ := Nat.find_spec ex
  refine ⟨op (Nat.find ex),f,le_antisymm ?_ ?_⟩
  · intro z g hg
    have le : Nat.find ex ≤ z.unop := Nat.find_min' ex ⟨g,hg⟩
    let a : z ⟶ op (Nat.find ex) := (homOfLE le).op
    rw [Subsingleton.elim g (a ≫ f)]
    exact (Sieve.generate _).downward_closed
      (Sieve.le_generate _ _ _ (Presieve.ofArrows.mk ())) a
  · rw [Sieve.generate_le_iff]
    rintro z g ⟨i⟩
    exact hf
#print axioms principal196

theorem missing196 (x : Chain196) : ¬ admissible (rep (op (op x))) dense196 := by
  intro h
  let y := op (x.unop + 1)
  let a : y ⟶ x := (homOfLE (Nat.le_succ x.unop)).op
  letI := mono196 a
  let R := rep (op (op x))
  let Z := R.obj ⟨op (op y)⟩
  let F := targetLegs R Z
  letI : F.IsStack dense196 := h Z
  let H := (F.map a.op.toLoc).toFunctor
  letI : H.IsEquivalence := (monoTest F a).mp (F.isStackFor' _ (singleton196 a))
  let f : R.obj ⟨op (op x)⟩ ⟶ Z := H.asEquivalence.inverse.obj (𝟙 Z)
  let t : Discrete (op (op x) ⟶ op (op y)) :=
    f.toFunctor.obj (Discrete.mk (𝟙 (op (op x))))
  exact Nat.not_succ_le_self x.unop (leOfHom t.as.unop.unop.unop)
#print axioms missing196

theorem noCharts196 : ¬ charts195 dense196 := by
  intro h
  obtain ⟨I,D,g,cov,ok⟩ := h (op 0)
  have bottom : Sieve.generate (Presieve.ofArrows D g) ≤ ⊥ := by
    rw [Sieve.generate_le_iff]
    rintro z f ⟨i⟩
    exact (missing196 _ (ok i)).elim
  obtain ⟨z,f,k⟩ := cov
  exact @bottom z f k
#print axioms noCharts196

abbrev fixed196 (A : Cat.{0,0}) : Pseudofunctor (Index Chain196) Cat.{0,0} :=
  fixedDiagram (C := Chain196ᵒᵖ) A
#print axioms fixed196

theorem allowed196 (A : Cat.{0,0}) : admissible (fixed196 A) dense196 := by
  intro Z
  apply Pseudofunctor.IsStack.of_isStackFor
  intro x S h
  obtain ⟨y,f,rfl⟩ := principal196 S h
  letI := mono196 f
  apply (monoTest _ f).mpr
  exact (densityPre (Bicategory.Equivalence.id A) Z).isEquivalence_functor
#print axioms allowed196

abbrev base196 : Index Chain196 := ⟨op (op (op 0))⟩
#print axioms base196

def leg196 (X : Index Chain196) : X ⟶ base196 :=
  (homOfLE (Nat.zero_le X.as.unop.unop.unop)).op.op.op.toLoc
#print axioms leg196

theorem legComp196 {X Y : Index Chain196} (f : X ⟶ Y) :
    f ≫ leg196 Y = leg196 X := by
  exact congrArg Discrete.mk (Subsingleton.elim _ _)
#print axioms legComp196

def unit196 (F : Pseudofunctor (Index Chain196) Cat.{0,0}) : F ⟶ fixed196 (F.obj base196) where
  app X := F.map (leg196 X)
  naturality {X Y} f := (F.mapComp' f (leg196 Y) (leg196 X) (legComp196 f)).symm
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
    change (F.mapComp' (𝟙 X) (leg196 X) (leg196 X) (Category.id_comp _)).inv.toNatTrans.app x ≫ 𝟙 _ =
      (F.map (leg196 X)).toFunctor.map ((F.mapId X).hom.toNatTrans.app x) ≫ 𝟙 _ ≫ 𝟙 _
    rw [F.mapComp'_id_comp_inv]
    simp
  naturality_comp {X Y Z} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    have e := congrArg (fun m => m.toNatTrans.app x)
      (F.mapComp'₀₂₃_inv f g (leg196 Z) (f ≫ g) (leg196 Y) (leg196 X)
        rfl (legComp196 g) (legComp196 (f ≫ g)))
    rw [F.mapComp'_eq_mapComp] at e
    simpa [fixed196,fixedDiagram] using e

#print axioms unit196

def constant196 (A : Cat.{0,0}) (z : A) :
    fixed196 (Cat.of (Discrete Unit)) ⟶ fixed196 A where
  app _ := ((Functor.const (Discrete Unit)).obj z).toCatHom
  naturality _ := Iso.refl _
  naturality_naturality := by intros; simp [fixedDiagram]
  naturality_id := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
  naturality_comp := by intros; apply Cat.Hom₂.ext; apply NatTrans.ext; funext; simp [fixedDiagram]
#print axioms constant196

theorem constantEquiv196 (Y : AdmissibleOnly dense196 Cat.{0,0}) :
    Nonempty (Bicategory.Equivalence Y.val (fixed196 (Y.val.obj base196))) := by
  refine ⟨promote (unit196 Y.val) ?_⟩
  intro x
  let a : x.as.unop.unop ⟶ op 0 := (homOfLE (Nat.zero_le x.as.unop.unop.unop)).op
  letI := mono196 a
  let f := Y.val.map (leg196 x)
  have h (Z : Cat.{0,0}) : (Bicategory.precomp Z f).IsEquivalence := by
    let F := targetLegs Y.val Z
    letI : F.IsStack dense196 := Y.property Z
    exact (monoTest F a).mp (F.isStackFor' _ (singleton196 a))
  obtain ⟨r,⟨e⟩⟩ := identityOfPrecomp f (h _)
  let q := liftEquiv f r e (h _)
  let t := CategoryTheory.Equivalence.mk f.toFunctor r.toFunctor
    (Cat.Hom.toNatIso q.unit) (Cat.Hom.toNatIso q.counit)
  exact t.isEquivalence_functor
#print axioms constantEquiv196

theorem chain196 {K : Type} [Category.{0} K] {J : GrothendieckTopology K}
    (d : Change J dense196 Cat.{0,0}) : retract196 d := by
  intro Y x
  let a := (d.val.obj x).as.unop.unop
  refine ⟨Unit,fun _ => a,fun _ => 𝟙 a,singleton196 (𝟙 a),?_⟩
  intro i y
  obtain ⟨e⟩ := constantEquiv196 Y
  let X : AdmissibleOnly dense196 Cat.{0,0} :=
    ⟨fixed196 (Cat.of (Discrete Unit)),allowed196 _⟩
  let j := d.val.obj x
  let t := (Y.val.map (𝟙 a).op.op.toLoc).toFunctor.obj y
  let z := (e.hom.app j).toFunctor.obj t
  let f : X ⟶ Y := InducedBicategory.mkHom (constant196 _ z ≫ e.inv)
  let q : 𝟙 (Y.val.obj j) ≅ e.hom.app j ≫ e.inv.app j :=
    ⟨e.unit.hom.as.app j,e.unit.inv.as.app j,
      congrArg (fun m => m.as.app j) e.unit.hom_inv_id,
      congrArg (fun m => m.as.app j) e.unit.inv_hom_id⟩
  let u := (Cat.Hom.toNatIso q).app t
  refine ⟨X,f,Discrete.mk (),?_,u.hom,u.inv,u.hom_inv_id⟩
  intro k
  constructor
  intro m n
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext b
  exact (show ∀ (a c : (show Discrete Unit from b) ⟶ (show Discrete Unit from b)), a = c
    from fun _ _ => Subsingleton.elim _ _) _ _
#print axioms chain196

theorem beyond196 (f : ∀ _ : ℕ, Change dense196 dense196 Cat.{0,0}) (i j : ℕ) :
    ¬ charts195 dense196 ∧ flat190 (J := fun _ => dense196) catComplete f i j ∧
      pent188 (J := fun _ => dense196) catComplete f i j := by
  have h : enough194 (J := fun _ => dense196) f i j := by
    intro s t lo up e
    exact point196 _ (chain196 _)
  exact ⟨noCharts196,flat194 catComplete f h,(pent194 catComplete f h).1⟩
#print axioms beyond196
end Chain

end
end KUOS.Architecture.DependentOriginationEtaV196
