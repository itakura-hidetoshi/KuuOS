import KUOS.Architecture.DependentOriginationEtaV180

/-! Incoming actions of the center, balanced rotations and interrupted service.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV181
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


section Center
universe a b c
variable {D : Type a} [Bicategory.{c,b} D] {U V W : D}

def act181 (z : 𝟙 U ≅ 𝟙 U) (f : V ⟶ U) : f ≅ f :=
  (ρ_ f).symm ≪≫ Bicategory.whiskerLeftIso f z ≪≫ ρ_ f
#print axioms act181

theorem actId181 (z : 𝟙 U ≅ 𝟙 U) : act181 z (𝟙 U) = z := by
  apply Iso.ext
  change (ρ_ (𝟙 U)).inv ≫ (𝟙 U) ◁ z.hom ≫ (ρ_ (𝟙 U)).hom = z.hom
  rw [Bicategory.id_whiskerLeft,Bicategory.unitors_equal,Bicategory.unitors_inv_equal]
  simp
#print axioms actId181

theorem actMul181 (z w : 𝟙 U ≅ 𝟙 U) (f : V ⟶ U) :
    act181 (z ≪≫ w) f = act181 z f ≪≫ act181 w f := by
  apply Iso.ext
  change (ρ_ f).inv ≫ f ◁ (z.hom ≫ w.hom) ≫ (ρ_ f).hom =
    ((ρ_ f).inv ≫ f ◁ z.hom ≫ (ρ_ f).hom) ≫ (ρ_ f).inv ≫ f ◁ w.hom ≫ (ρ_ f).hom
  simp only [Bicategory.whiskerLeft_comp,Category.assoc,Iso.hom_inv_id_assoc]
#print axioms actMul181

theorem actPre181 (z : 𝟙 U ≅ 𝟙 U) (a : W ⟶ V) (f : V ⟶ U) :
    act181 z (a ≫ f) = Bicategory.whiskerLeftIso a (act181 z f) := by
  apply Iso.ext
  change (ρ_ (a ≫ f)).inv ≫ (a ≫ f) ◁ z.hom ≫ (ρ_ (a ≫ f)).hom =
    a ◁ ((ρ_ f).inv ≫ f ◁ z.hom ≫ (ρ_ f).hom)
  rw [Bicategory.rightUnitor_comp_inv,Bicategory.rightUnitor_comp,Bicategory.comp_whiskerLeft]
  simp only [Category.assoc,Iso.inv_hom_id_assoc,Bicategory.whiskerLeft_comp]
#print axioms actPre181

theorem actNatural181 (z : 𝟙 U ≅ 𝟙 U) {f g : V ⟶ U} (m : f ⟶ g) :
    m ≫ (act181 z g).hom = (act181 z f).hom ≫ m := by
  change m ≫ (ρ_ g).inv ≫ g ◁ z.hom ≫ (ρ_ g).hom =
    ((ρ_ f).inv ≫ f ◁ z.hom ≫ (ρ_ f).hom) ≫ m
  rw [← Category.assoc,Bicategory.rightUnitor_inv_naturality]
  simp only [Category.assoc]
  rw [← Category.assoc (m ▷ 𝟙 U),← Bicategory.whisker_exchange,Category.assoc,
    Bicategory.rightUnitor_naturality]
#print axioms actNatural181

def families181 (U : D) :=
  {w : ∀ (V : D) (f : V ⟶ U), f ≅ f //
    (∀ (V : D) (f g : V ⟶ U) (m : f ⟶ g), m ≫ (w V g).hom = (w V f).hom ≫ m) ∧
    ∀ (W V : D) (a : W ⟶ V) (f : V ⟶ U),
      w W (a ≫ f) = Bicategory.whiskerLeftIso a (w V f)}
#print axioms families181

def center181 (U : D) : (𝟙 U ≅ 𝟙 U) ≃ families181 U where
  toFun z := ⟨fun _ f => act181 z f,fun _ _ _ m => actNatural181 z m,
    fun _ _ a f => actPre181 z a f⟩
  invFun w := w.val U (𝟙 U)
  left_inv z := actId181 z
  right_inv w := by
    apply Subtype.ext
    funext V f
    apply Iso.ext
    have eq := w.property.1 V (f ≫ 𝟙 U) f (ρ_ f).hom
    rw [w.property.2 V U f (𝟙 U)] at eq
    change (ρ_ f).inv ≫ f ◁ (w.val U (𝟙 U)).hom ≫ (ρ_ f).hom = (w.val V f).hom
    apply (cancel_epi (ρ_ f).hom).mp
    rw [Iso.hom_inv_id_assoc]
    exact eq.symm
#print axioms center181

theorem retract181 (f : V ⟶ U) (s : U ⟶ V) (e : s ≫ f ≅ 𝟙 U) :
    Function.Injective (fun z : 𝟙 U ≅ 𝟙 U => act181 z f) := by
  intro z w h
  change act181 z f = act181 w f at h
  have a := actNatural181 z e.hom
  have b := actNatural181 w e.hom
  rw [actId181,actPre181,h] at a
  rw [actId181,actPre181] at b
  exact Iso.ext ((cancel_epi e.hom).mp (a.trans b.symm))
#print axioms retract181

def probe181 (U : D) :=
  ∃ (V : D) (f : V ⟶ U) (s : U ⟶ V), Nonempty (s ≫ f ≅ 𝟙 U) ∧
    ∀ q : f ≅ f, (∀ m : f ⟶ f, m ≫ q.hom = q.hom ≫ m) → q = Iso.refl _
#print axioms probe181

theorem rigid181 (test : probe181 U) : Subsingleton (𝟙 U ≅ 𝟙 U) := by
  obtain ⟨V,f,s,⟨e⟩,h⟩ := test
  constructor
  intro z w
  apply retract181 f s e
  exact (h _ (fun m => actNatural181 z m)).trans (h _ (fun m => actNatural181 w m)).symm
#print axioms rigid181

theorem scalarOnto181 (e : Bicategory.Equivalence U V) :
    Function.Surjective (scalar180 e) := by
  let R := Bicategory.postcomp U e.inv
  letI : R.IsEquivalence := (densityPost U e).isEquivalence_functor
  intro z
  let u : R.obj e.hom ≅ R.obj e.hom := e.unit.symm ≪≫ z ≪≫ e.unit
  refine ⟨R.preimageIso u,?_⟩
  apply Iso.ext
  change e.unit.hom ≫ R.map (R.preimage u.hom) ≫ e.unit.inv = z.hom
  rw [R.map_preimage]
  simp [u]
#print axioms scalarOnto181

def scalarEquiv181 (e : Bicategory.Equivalence U V) : (e.hom ≅ e.hom) ≃ (𝟙 U ≅ 𝟙 U) :=
  Equiv.ofBijective (scalar180 e) ⟨inject180 e,scalarOnto181 e⟩
#print axioms scalarEquiv181
end Center

section Detection
universe a b c
variable {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E] {D : Type a} [Bicategory.{c,b} D]
  {F G : Pseudofunctor D (Extensions J E)}
  (e : Bicategory.Equivalence F G)

def value181 (F : Pseudofunctor D (Extensions J E)) (A : D) (b : Index K) :=
  ((restriction J E).obj (F.obj A)).val.obj b
#print axioms value181

def local181 (z : e.hom ≅ e.hom) (A : D) (b : Index K) :
    𝟙 (value181 F A b) ≅ 𝟙 (value181 F A b) := by
  let u := restrictIso (scalar180 e z)
  let a := (observe (𝟙 F)).app A
  let t : a.hom ≅ a.hom :=
    { hom := (u.hom.as.app A).hom
      inv := (u.inv.as.app A).hom
      hom_inv_id := congrArg (fun m => (m.as.app A).hom) u.hom_inv_id
      inv_hom_id := congrArg (fun m => (m.as.app A).hom) u.inv_hom_id }
  exact at179 a.hom t b
#print axioms local181

theorem witness181 (z : e.hom ≅ e.hom) :
    z = Iso.refl _ ↔ ∀ (A : D) (b : Index K), ∃ (V : E) (a : V ⟶ value181 F A b)
      (s : value181 F A b ⟶ V), Nonempty (s ≫ a ≅ 𝟙 _) ∧
        act181 (local181 e z A b) a = Iso.refl _ := by
  rw [scalarTest180 e z]
  constructor
  · intro h A b
    refine ⟨_,𝟙 _,𝟙 _,⟨ρ_ _⟩,?_⟩
    rw [actId181]
    exact Iso.ext (h A b)
  · intro h A b
    obtain ⟨V,a,s,⟨r⟩,ha⟩ := h A b
    have eq : local181 e z A b = Iso.refl _ := by
      apply retract181 a s r
      change act181 _ a = act181 _ a
      rw [ha]
      apply Iso.ext
      change 𝟙 a = (ρ_ a).inv ≫ a ◁ 𝟙 _ ≫ (ρ_ a).hom
      rw [Bicategory.whiskerLeft_id,Category.id_comp,Iso.inv_hom_id]
    exact congrArg Iso.hom eq
#print axioms witness181
end Detection

section Products
variable {C : Type u} [Category.{v} C] {P Q R S T L : C}
def rooted181 (x : P ≅ L) (y : Q ≅ L) (a : P ≅ Q) := x.symm ≪≫ a ≪≫ y
#print axioms rooted181

theorem telescope181 (x : P ≅ L) (y : Q ≅ L) (z : R ≅ L) (a : P ≅ Q) (b : Q ≅ R) :
    rooted181 x y a ≪≫ rooted181 y z b = rooted181 x z (a ≪≫ b) := by
  apply Iso.ext
  simp [rooted181]
#print axioms telescope181

theorem reflect181 (x : P ≅ L) (y : Q ≅ L) : Function.Injective (rooted181 x y) := by
  intro a b h
  apply Iso.ext
  apply (cancel_mono y.hom).mp
  apply (cancel_epi x.inv).mp
  exact congrArg Iso.hom h
#print axioms reflect181
end Products

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket

def balance181 (h : i ≤ j) (r : Br i j) :=
  (∀ {x y z v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
    (u : Spin161 y v) (w : Spin161 z v), i+5 ≤ j →
    defect165 hc f h r a ≪≫ defect165 hc f h r u =
      defect165 hc f h r b ≪≫ defect165 hc f h r w) ∧
  (∀ {x y z u v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
    (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v),
    defect165 hc f h r a ≪≫ defect165 hc f h r s =
      defect165 hc f h r b ≪≫ defect165 hc f h r t ≪≫ defect165 hc f h r w)
#print axioms balance181

theorem individual181 (h : i ≤ j) (r : Br i j) :
    balance181 hc f h r ↔ ∀ (x y : Br i j) (s : Spin161 x y),
      defect165 hc f h r s = Iso.refl _ := by
  rw [← elementary165 hc f h r,oneRoot164 hc f h r,exact166 hc f h r]
  have step {x y : Br i j} (s : Spin161 x y) :
      defect165 hc f h r s = rooted181 (route165 hc f h x r) (route165 hc f h y r)
        (spin161 hc f h s) := rfl
  simp only [balance181,square166,pentagon166,step,telescope181,(reflect181 _ _).eq_iff]
#print axioms individual181

theorem loops181 (h : i ≤ j) (r : Br i j) :
    ∃ e : Bicategory.Equivalence (prefix158 (source158 hc f) i j h)
        (trSite hc (prefix158 (site158 f) i j h)), e.hom = path159 hc f r h ∧
      Function.Bijective (scalar180 e) ∧
      ∀ z w, scalar180 e (z ≪≫ w) = scalar180 e z ≪≫ scalar180 e w := by
  obtain ⟨e,he⟩ := path180 hc f h r
  exact ⟨e,he,⟨inject180 e,scalarOnto181 e⟩,multiply180 e⟩
#print axioms loops181

theorem universal181 (h : i ≤ j) (r : Br i j)
    (test : ∀ (A : Extensions (J j) E) (b : Index (K i)),
      probe181 (value181 (prefix158 (source158 hc f) i j h) A b))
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
  exact universal180 hc f h r (fun A b => rigid181 (test A b)) F
#print axioms universal181
theorem balanced181 (h : i ≤ j) (r : Br i j)
    (bal : balance181 hc f h r)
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
  have d := (oneRoot164 hc f h r).mp ((elementary165 hc f h r).mpr
    ((individual181 hc f h r).mp bal))
  exact universal177 hc f h r ((coreTest177 hc f h r).mp d) F
#print axioms balanced181
end Sites

section Towers
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  (R : ∀ n, B n ⥤ B (n+1)) (e : ∀ n, R n ⋙ H n ≅ 𝟭 (B n))

def ladder181 (x : B 0) : ∀ n, B n
  | 0 => x
  | n+1 => (R n).obj (ladder181 x n)
#print axioms ladder181

def cone181 (x : B 0) : Tower159 H where
  obj := ladder181 R x
  glue n := ((e n).app (ladder181 R x n)).symm
#print axioms cone181

theorem recover181 (P Q : Tower159 H)
    (p : ∀ n, (R n).obj ((H n).obj (P.obj (n+1))) ≅ P.obj (n+1))
    (q : ∀ n, (R n).obj ((H n).obj (Q.obj (n+1))) ≅ Q.obj (n+1))
    (hp : ∀ n, (H n).map (p n).hom = (e n).hom.app ((H n).obj (P.obj (n+1))))
    (hq : ∀ n, (H n).map (q n).hom = (e n).hom.app ((H n).obj (Q.obj (n+1))))
    (nat : ∀ n (a : P.obj (n+1) ⟶ Q.obj (n+1)),
      (R n).map ((H n).map a) ≫ (q n).hom = (p n).hom ≫ a) :
    live180 H P Q := by
  intro n
  constructor
  · intro a b h
    change (H n).map a = (H n).map b at h
    apply (cancel_epi (p n).hom).mp
    rw [← nat,← nat,h]
  · intro a
    refine ⟨(p n).inv ≫ (R n).map a ≫ (q n).hom,?_⟩
    change (H n).map _ = a
    apply (cancel_epi ((H n).map (p n).hom)).mp
    rw [← Functor.map_comp,Iso.hom_inv_id_assoc,Functor.map_comp,hp,hq]
    exact (e n).hom.naturality a
#print axioms recover181

variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)

theorem apex181
    (back : ∀ n, (X 0 ⟶ X n) ⥤ (X 0 ⟶ X (n+1)))
    (split : ∀ n, back n ⋙ transition161 X d (X 0) n ≅ 𝟭 _)
    (live : ∀ T (Q S : View166 X d T),
      live180 (B := fun n => T ⟶ X n) (transition161 X d T) Q S) :
    ∃ P : View166 X d (X 0), ∀ T, (cone167 X d P T).IsEquivalence := by
  refine ⟨cone181 (B := fun n => X 0 ⟶ X n) (transition161 X d (X 0)) back split (𝟙 _),?_⟩
  apply (limit180 X d _ live).mpr
  intro T
  constructor
  · intro Q
    exact ⟨Q.obj 0,⟨ρ_ (Q.obj 0)⟩⟩
  · intro a b
    change Function.Bijective (fun m : a ⟶ b => m ▷ 𝟙 (X 0))
    constructor
    · intro x y h
      dsimp only at h
      apply (cancel_mono (ρ_ b).inv).mp
      rw [Bicategory.rightUnitor_inv_naturality,Bicategory.rightUnitor_inv_naturality,h]
    · intro m
      refine ⟨(ρ_ a).inv ≫ m ≫ (ρ_ b).hom,?_⟩
      change ((ρ_ a).inv ≫ m ≫ (ρ_ b).hom) ▷ 𝟙 (X 0) = m
      apply (cancel_mono (ρ_ b).hom).mp
      rw [Bicategory.rightUnitor_naturality,Iso.hom_inv_id_assoc]
#print axioms apex181
end Towers

section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem menu181 {k : ℕ} (S : Set (Joint177 i)) (closed : IsClosed S)
    (x old : Joint177 i) (menu : Fin k → Joint177 i) :
    (∃ r : Fin k → Joint177 i → Joint177 i, ∀ j, r j ∈ rules180 i S x old ∧ r j x = menu j) ↔
    (∀ j, best179 i S x (menu j)) ∧ (best179 i S x old → ∀ j, menu j = old) := by
  constructor
  · rintro ⟨r,h⟩
    have ok (j) := (history180 i S closed x old (menu j)).mp ⟨r j,h j⟩
    exact ⟨fun j => (ok j).1,fun e j => (ok j).2 e⟩
  · rintro ⟨h,a⟩
    have each (j) := (history180 i S closed x old (menu j)).mpr ⟨h j,fun e => a e j⟩
    choose r p q using each
    exact ⟨r,fun j => ⟨p j,q j⟩⟩
#print axioms menu181

variable {k : ℕ}


def cost181 (B : ℝ) (d n : ℕ) (w x y : Fin k) :=
  (if x = w then 0 else d * B) + (if x = y then 0 else 1) +
    (if y = w then 0 else n * B)
#print axioms cost181

theorem reveal181 (B : ℝ) (pos : 0 ≤ B) (d n : ℕ) (w x : Fin k) :
    IsLeast (Set.range (cost181 B d n w x))
      (if x = w then 0 else d * B + min 1 (n * B)) := by
  have hn : 0 ≤ (n : ℝ) * B := by positivity
  constructor
  · by_cases h : x = w
    · exact ⟨x,by simp [cost181,h]⟩
    rcases le_total 1 ((n : ℝ) * B) with a | a
    · exact ⟨w,by simp [cost181,h,min_eq_left a]⟩
    · exact ⟨x,by simp [cost181,h,min_eq_right a]⟩
  · rintro _ ⟨y,rfl⟩
    have a := min_le_left (1 : ℝ) (n * B)
    have b := min_le_right (1 : ℝ) (n * B)
    by_cases h : x = y
    · subst y
      simp only [cost181,if_true]
      split <;> linarith
    by_cases e : x = w
    · simp only [cost181,if_pos e,if_neg h]
      split <;> linarith
    simp only [cost181,if_neg e,if_neg h]
    split <;> linarith
#print axioms reveal181

theorem policy181 [NeZero k] (S : Set (Joint177 i)) (closed : IsClosed S)
    (x old : Joint177 i) (menu : Fin k → Joint177 i)
    (best : ∀ j, best179 i S x (menu j)) (keep : best179 i S x old → ∀ j, menu j = old)
    (B : ℝ) (pos : 0 ≤ B) (d n : ℕ) (p : Fin k → ℝ) (law : ∑ j, p j = 1) :
    ∃ (r : Fin k → Joint177 i → Joint177 i) (w : Fin k),
      (∀ j, r j ∈ rules180 i S x old ∧ r j x = menu j) ∧
      ∀ j, ∃ y, (∀ z, cost181 B d n w j y ≤ cost181 B d n w j z) ∧
        cost181 B d n w j y = (if j = w then 0 else d * B + min 1 (n * B)) ∧
        (d * B + min 1 (n * B)) * (1 - 1 / (k : ℝ)) ≤
          (d * B + min 1 (n * B)) * (1 - p w) := by
  obtain ⟨r,hr⟩ := (menu181 i S closed x old menu).mpr ⟨best,keep⟩
  obtain ⟨w,_,h⟩ := Finset.exists_min_image Finset.univ p Finset.univ_nonempty
  have a := Finset.sum_le_sum h
  rw [law] at a
  have hw : p w ≤ 1 / (k : ℝ) := by
    apply (le_div_iff₀ (by exact_mod_cast (NeZero.pos k) : 0 < (k : ℝ))).mpr
    simpa [mul_comm] using a
  refine ⟨r,w,hr,fun j => ?_⟩
  obtain ⟨⟨y,hy⟩,lo⟩ := reveal181 B pos d n w j
  refine ⟨y,fun z => hy.le.trans (lo ⟨z,rfl⟩),hy,?_⟩
  exact mul_le_mul_of_nonneg_left (sub_le_sub_left hw 1) (by positivity)
#print axioms policy181
theorem mean181 (p : Fin k → ℝ) (law : ∑ j, p j = 1) (w : Fin k) (L : ℝ) :
    (∑ j, p j * (if j = w then 0 else L)) = L * (1 - p w) := by
  calc
    _ = ∑ j, (p j * L - if j = w then p j * L else 0) := by
      apply Finset.sum_congr rfl
      intro j _
      by_cases h : j = w <;> simp [h]
    _ = _ := by rw [Finset.sum_sub_distrib,← Finset.sum_mul,law]; simp; ring
#print axioms mean181

theorem uniform181 [NeZero k] (w : Fin k) (L : ℝ) :
    (∑ j : Fin k, (1 / (k : ℝ)) * (if j = w then 0 else L)) =
      L * (1 - 1 / (k : ℝ)) := by
  refine mean181 (fun _ => 1 / (k : ℝ)) ?_ w L
  have hk : (k : ℝ) ≠ 0 := by exact_mod_cast (NeZero.ne k)
  simp [hk]
#print axioms uniform181
end Repair

section Recovery

def ticks181 (cap : ℕ → ℕ) : ℕ → ℕ
  | 0 => 0
  | t+1 => ticks181 cap t + (if 0 < cap (t+1) then 1 else 0)
#print axioms ticks181

variable (cap : ℕ → ℕ) {k : ℕ}
def grant181 (k t : ℕ) (i : Fin k) :=
  decide (0 < cap t ∧ slot178 k (ticks181 cap t) i = true)
#print axioms grant181

theorem allocate181 (t : ℕ) (i j : Fin k) (a : grant181 cap k t i)
    (b : grant181 cap k t j) : 0 < cap t ∧ i = j := by
  simp only [grant181,decide_eq_true_eq] at a b
  exact ⟨a.1,capacity178 _ i j a.2 b.2⟩
#print axioms allocate181

theorem reach181 {a t j : ℕ} (le : a ≤ t) (lo : ticks181 cap a < j)
    (hi : j ≤ ticks181 cap t) :
    ∃ s, a < s ∧ s ≤ t ∧ 0 < cap s ∧ ticks181 cap s = j := by
  induction le with
  | refl => omega
  | @step t le ih =>
    by_cases h : j ≤ ticks181 cap t
    · obtain ⟨s,p,q,r,e⟩ := ih h
      exact ⟨s,p,Nat.le.step q,r,e⟩
    rw [ticks181] at hi
    split at hi
    · exact ⟨t+1,Nat.lt_succ_of_le le,le_rfl,by assumption,by rw [ticks181,if_pos (by assumption)]; omega⟩
    · omega
#print axioms reach181

variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
  (q : Fin k → I) (lag : ℕ → Fin k → ℕ)

def arrival181 (t : ℕ) (i : Fin k) :=
  report177 m q (grant181 cap k) (t-lag t i) i
#print axioms arrival181

omit [DecidableEq V] in
theorem causal181 (t : ℕ) (i : Fin k) : (arrival181 cap m q lag t i).1 ≤ t :=
  (causal177 (grant181 cap k) (t-lag t i) i).trans (Nat.sub_le t _)
#print axioms causal181

theorem safety181 (t : ℕ)
    (ok : barrier174 v (arrival181 cap m q lag) (epoch179 m v q t) t = true) :
    ∀ i, m t (q i) = some v :=
  safeEpoch175 m v q _ (fun _ _ => rfl) (causal181 cap m q lag) _ (valid179 m v q) t ok
#print axioms safety181

def block181 (t : ℕ) :=
  ∃ a ≤ t, (∀ i s, a ≤ s → s ≤ t → m s (q i) = some v) ∧
    ∃ n : ℕ, ticks181 cap a < n*(k+1) ∧ ∀ i,
      a ≤ t-lag t i ∧ n*(k+1)+k ≤ ticks181 cap (t-lag t i)
#print axioms block181

theorem window181 (t : ℕ) (win : block181 cap m v q lag t) :
    barrier174 v (arrival181 cap m q lag) (epoch179 m v q t) t = true := by
  obtain ⟨a,le,good,n,lo,hi⟩ := win
  rw [barrier174,decide_eq_true_eq]
  intro i
  obtain ⟨s,p,u,r,e⟩ := reach181 cap (j := n*(k+1)+i.val) (hi i).1
    (by omega) (by have h := (hi i).2; omega)
  have hit : grant181 cap k s i = true := by
    simp [grant181,r,e,slot178,Nat.add_mod,Nat.mod_eq_of_lt (show i.val < k+1 by omega)]
  have b := le_trans p.le (retry177 (grant181 cap k) u i hit)
  exact ⟨le_trans (stable180 m v q le good) b,good i _ b (causal181 cap m q lag t i)⟩
#print axioms window181

theorem restart181 (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v)
    (blocks : ∀ N, ∃ s > N, block181 cap m v q lag s) :
    ∀ N, ∃ t ≥ N, barrier174 v (arrival181 cap m q lag) (epoch179 m v q t) t = false ∧
      ∃ s > t, barrier174 v (arrival181 cap m q lag) (epoch179 m v q s) s = true := by
  intro N
  obtain ⟨t,ht,i,bad⟩ := loss N
  obtain ⟨s,hs,win⟩ := blocks t
  refine ⟨t,ht,?_,s,hs,window181 cap m v q lag s win⟩
  cases e : barrier174 v (arrival181 cap m q lag) (epoch179 m v q t) t with
  | false => rfl
  | true => exact False.elim (bad (safety181 cap m v q lag t e i))
#print axioms restart181
end Recovery
end
end KUOS.Architecture.DependentOriginationEtaV181
