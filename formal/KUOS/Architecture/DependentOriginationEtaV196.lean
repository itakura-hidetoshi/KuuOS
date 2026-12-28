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
  have k := congrArg (fun m => s ≫ m) eq
  rw [hc,Category.id_comp,← Category.assoc,st,Category.id_comp] at k
  exact k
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
  rw [exact196,Set.compl_eq_univ]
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
end Kernel
section Changes
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {E : Type w} [Bicategory.{u,u} E] (d : Change J T E)

def coherent196 : Prop :=
  let P := pull J T E d.val d.property
  ∀ u : ∀ x, (𝟙 P).app x ≅ (𝟙 P).app x, compatible196 (𝟙 P) u →
    ∀ x ∈ core176 (𝟙 P), (u x).hom = 𝟙 _
#print axioms coherent196

theorem criterion196 : coherent196 d ↔ probe181 (pull J T E d.val d.property) := by
  let P := pull J T E d.val d.property
  constructor
  · intro h
    exact probe193 (fun z => ((residual196 (𝟙 P)).mpr h).elim z 1)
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
end
end KUOS.Architecture.DependentOriginationEtaV196
