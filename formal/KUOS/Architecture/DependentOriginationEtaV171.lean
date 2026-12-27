import KUOS.Architecture.DependentOriginationEtaV170
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Rotation comparisons, split images, Five witnesses, randomized prediction and blind repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV171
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

section Comparisons
universe a b
variable {C : Type a} [Category.{b} C]
  {P Q R S T A B M N L : C}

theorem descent171
    (p : P ≅ Q) (q : Q ≅ R) (r : R ≅ S) (s : P ≅ T) (t : T ≅ S)
    (pent : p ≪≫ q ≪≫ r = s ≪≫ t)
    (x : A ≅ B) (y : B ≅ M) (z : M ≅ N) (u : A ≅ L) (v : L ≅ N)
    (a : P ⟶ A) [Epi a] (b : Q ⟶ B) (m : R ⟶ M) (n : S ⟶ N) (l : T ⟶ L)
    (hx : a ≫ x.hom = p.hom ≫ b) (hy : b ≫ y.hom = q.hom ≫ m)
    (hz : m ≫ z.hom = r.hom ≫ n) (hu : a ≫ u.hom = s.hom ≫ l)
    (hv : l ≫ v.hom = t.hom ≫ n) :
    u ≪≫ v = x ≪≫ y ≪≫ z := by
  have e : p.hom ≫ q.hom ≫ r.hom = s.hom ≫ t.hom := congrArg Iso.hom pent
  apply Iso.ext
  apply (cancel_epi a).mp
  simp only [Iso.trans_hom]
  rw [← Category.assoc,hu,Category.assoc,hv,← Category.assoc a x.hom,hx,
    Category.assoc,← Category.assoc b,hy,Category.assoc,hz]
  simp only [← Category.assoc] at e ⊢
  rw [e]
#print axioms descent171

theorem path171 {I : Type t} {D : I → C} {W : C}
    (step : ∀ i j, (D i ≅ D j) → Prop) (leg : ∀ i, W ⟶ D i)
    (edge : ∀ i j (z : D i ≅ D j), step i j z → leg i ≫ z.hom = leg j)
    {i j} {z : D i ≅ D j} (hz : Route160 step i j z) :
    leg i ≫ z.hom = leg j := by
  induction hz with
  | atom w => exact edge _ _ _ w
  | idle => simp
  | @back x y p _ ih =>
    change leg y ≫ p.inv = leg x
    rw [← ih,Category.assoc,p.hom_inv_id,Category.comp_id]
  | cat _ _ ih ig => rw [Iso.trans_hom,← Category.assoc,ih,ig]
#print axioms path171

end Comparisons

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket




theorem pentagon171 {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m)
    {P Q R S T : prefix158 (source158 hc f) i m h ⟶ trSite hc (prefix158 (site158 f) i m h)}
    (p : P ≅ Q) (q : Q ≅ R) (r : R ≅ S) (s : P ≅ T) (t' : T ≅ S)
    (pent : p ≪≫ q ≪≫ r = s ≪≫ t')
    (a₀ : P ⟶ path159 hc f (.fork (.fork (.fork a b) c) d) h) [Epi a₀]
    (a₁ : Q ⟶ path159 hc f (.fork (.fork a (.fork b c)) d) h)
    (a₂ : R ⟶ path159 hc f (.fork a (.fork (.fork b c) d)) h)
    (a₃ : S ⟶ path159 hc f (.fork a (.fork b (.fork c d))) h)
    (a₄ : T ⟶ path159 hc f (.fork (.fork a b) (.fork c d)) h) :
    let x := spin161 hc f h (.left (.top a b c) d)
    let y := spin161 hc f h (.top a (.fork b c) d)
    let z := spin161 hc f h (.right a (.top b c d))
    let u := spin161 hc f h (.top (.fork a b) c d)
    let v := spin161 hc f h (.top a b (.fork c d))
    a₀ ≫ x.hom = p.hom ≫ a₁ → a₁ ≫ y.hom = q.hom ≫ a₂ →
    a₂ ≫ z.hom = r.hom ≫ a₃ → a₀ ≫ u.hom = s.hom ≫ a₄ →
    a₄ ≫ v.hom = t'.hom ≫ a₃ → point163 hc f h (u ≪≫ v) (x ≪≫ y ≪≫ z) := by
  intro x y z u v hx hy hz hu hv
  apply (detect163 hc f h _ _).mpr
  exact descent171 p q r s t' pent x y z u v a₀ a₁ a₂ a₃ a₄ hx hy hz hu hv
#print axioms pentagon171

theorem transfer171 (h : i ≤ j) (r : Br i j)
    {W : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
    (leg : ∀ x : Br i j, W ⟶ path159 hc f x h) [Epi (leg r)]
    (edge : ∀ {x y : Br i j} (s : Spin161 x y), leg x ≫ (spin161 hc f h s).hom = leg y) :
    independent163 hc f h := by
  have all (x y : Br i j) (z : path159 hc f x h ≅ path159 hc f y h)
      (hz : Route160 (move161 hc f h) x y z) : leg x ≫ z.hom = leg y := by
    refine path171 (move161 hc f h) leg ?_ hz
    rintro _ _ _ ⟨s,rfl⟩
    exact edge s
  apply (oneRoot164 hc f h r).mp
  intro z hz
  apply (detect163 hc f h _ _).mpr
  apply Iso.ext
  apply (cancel_epi (leg r)).mp
  rw [all r r z hz,Iso.refl_hom,Category.comp_id]
#print axioms transfer171

theorem coherent171 (h : i ≤ j) (r : Br i j) {W : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
    (leg : ∀ x : Br i j, W ⟶ path159 hc f x h) [Epi (leg r)]
    (edge : ∀ {x y : Br i j} (s : Spin161 x y), leg x ≫ (spin161 hc f h s).hom = leg y)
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
  obtain ⟨a,b,c,d,e,t,u⟩ := site168 hc f h r F
  have q := (reduction168 hc f h r).mp (transfer171 hc f h r leg edge)
  exact ⟨a,b,d,e,c,t.mp q,u q⟩
#print axioms coherent171

end Sites

section Exchange
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]
  {A B : Pseudofunctor X Y} {F G H : Pseudofunctor Y Z}
  (p : A ⟶ B) (q : F ⟶ G)


variable {p q} {p' : A ⟶ B} {q' : F ⟶ G}


theorem expanded171 (e : p ≅ p') (r : G ⟶ H) {s : F ⟶ H} (z : q ≫ r ≅ s) :
    before169 e (q ≫ r) ≪≫ firstSwap p' q r ≪≫
      (secondSwap p' q r ≪≫ lateMap p' z) =
    swapCell p (q ≫ r) ≪≫ rear170 e z := by
  apply Iso.ext
  simpa only [Iso.trans_hom,rear170] using paste169 e q r z
#print axioms expanded171

end Exchange

section Projector
variable {D : Type u} [Bicategory.{0,0} D] {L M : D}
  (u : L ⟶ M) (r : M ⟶ L)

def action171 {T : D} (a : T ⟶ L) (z : u ≫ r ⟶ 𝟙 L) :
    (a ≫ u) ≫ r ⟶ a := (α_ a u r).hom ≫ a ◁ z ≫ (ρ_ a).hom
#print axioms action171

theorem natural171 {T : D} {a b : T ⟶ L} (z : u ≫ r ⟶ 𝟙 L) (e : a ⟶ b) :
    (e ▷ u) ▷ r ≫ action171 u r b z = action171 u r a z ≫ e := by
  unfold action171
  rw [← Category.assoc,Bicategory.associator_naturality_left,Category.assoc,
    ← Category.assoc (e ▷ (u ≫ r)),← Bicategory.whisker_exchange,
    Category.assoc,Bicategory.rightUnitor_naturality]
  simp only [Category.assoc]
#print axioms natural171

theorem cancel171 {T : D} {a b : T ⟶ L} (z : u ≫ r ⟶ 𝟙 L)
    [IsIso (a ◁ z)] : Function.Injective (fun e : a ⟶ b => e ▷ u) := by
  intro e f h
  change e ▷ u = f ▷ u at h
  haveI : IsIso (action171 u r a z) := by unfold action171; infer_instance
  apply (cancel_epi (action171 u r a z)).mp
  rw [← natural171,← natural171,h]
#print axioms cancel171

theorem split171 (z : u ≫ r ≅ 𝟙 L) (w : r ≫ u ⟶ 𝟙 M)
    {T : D} (a b : T ⟶ L) [IsIso ((a ≫ u) ◁ w)] :
    Function.Bijective (fun e : a ⟶ b => e ▷ u) := by
  refine ⟨cancel171 u r z.hom,?_⟩
  intro e
  haveI : IsIso (action171 u r a z.hom) := by unfold action171; infer_instance
  haveI : IsIso (action171 u r b z.hom) := by unfold action171; infer_instance
  let f := inv (action171 u r a z.hom) ≫ (e ▷ r) ≫ action171 u r b z.hom
  refine ⟨f,cancel171 r u w ?_⟩
  change (f ▷ u) ▷ r = e ▷ r
  apply (cancel_mono (action171 u r b z.hom)).mp
  rw [natural171]
  simp [f]
#print axioms split171

variable (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem project171 (j : L ⟶ X 0) (k : X 0 ⟶ L)
    (z : j ≫ k ≅ 𝟙 L) (w : k ≫ j ⟶ 𝟙 (X 0))
    (ok : inAll169 X d j)
    (fixed : ∀ (T : D) (a : T ⟶ X 0), inAll169 X d a → IsIso (a ◁ w)) :
    ∃ P : View166 X d L, Nonempty (P.obj 0 ≅ j) ∧ ∀ T, (cone167 X d P T).IsEquivalence := by
  apply intersection169 X d j ok
  · intro T a h
    haveI := fixed T a h
    exact ⟨a ≫ k,⟨(α_ a k j) ≪≫ asIso (a ◁ w) ≪≫ (ρ_ a)⟩⟩
  · intro T a b
    obtain ⟨P,⟨e⟩⟩ := assemble169 X d j ok
    let Q := (pull166 X d a).obj P
    haveI : IsIso ((a ≫ j) ◁ w) := fixed T _ (fun n =>
      ⟨Q.obj n,⟨comparison169 X d Q n ≪≫ Bicategory.whiskerLeftIso a e⟩⟩)
    exact split171 j k z w a b
#print axioms project171

end Projector
section Compact
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)


abbrev Raw171 (n : ℕ) := Σ a : Local161 H p q n, Σ b : Local161 H p q (n+1),
  a.target ≅ (H n).obj b.target
#print axioms Raw171

def forget171 (n : ℕ) (x : Edge168 H p q n) : Raw171 H p q n :=
  ⟨x.1,x.2.1,x.2.2.iso⟩
#print axioms forget171

theorem inject171 (n : ℕ) : Function.Injective (forget171 H p q n) := by
  rintro ⟨a,b,z,h,k⟩ ⟨c,d,w,l,m⟩ e
  change (⟨a,b,z⟩ : Raw171 H p q n) = ⟨c,d,w⟩ at e
  cases e
  rfl
#print axioms inject171

variable {U : Type}
  (readout : ∀ n (Z : B n), (Y.obj n ⟶ Z) → U)

def tests171 (n : ℕ) (x : Raw171 H p q n) : U × U :=
  (readout n _ (x.1.a ≫ x.2.2.hom), readout n _ (x.1.b ≫ x.2.2.hom))
#print axioms tests171

def images171 (n : ℕ) (x : Raw171 H p q n) : U × U :=
  (readout n _ ((Y.glue n).hom ≫ (H n).map x.2.1.a),
   readout n _ ((Y.glue n).hom ≫ (H n).map x.2.1.b))
#print axioms images171

theorem range171 (sep : ∀ n Z, Function.Injective (readout n Z)) (n : ℕ) :
    Set.range (forget171 H p q n) =
    {x | tests171 H p q readout n x = images171 H p q readout n x} := by
  ext x
  constructor
  · rintro ⟨⟨a,b,z,h,k⟩,rfl⟩
    simp only [Set.mem_setOf_eq,tests171,images171,forget171,h,k]
  · intro e
    exact ⟨⟨x.1,x.2.1,x.2.2,sep n _ (congrArg Prod.fst e),
      sep n _ (congrArg Prod.snd e)⟩,rfl⟩
#print axioms range171

variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


theorem decode171 [TopologicalSpace U] [T2Space U] [∀ n, MetricSpace (Raw171 H p q n)] [∀ n, CompactSpace (Raw171 H p q n)]
    [∀ n, TopologicalSpace (Local161 H p q n)] [∀ n, T2Space (Local161 H p q n)]
    (sep : ∀ n Z, Function.Injective (readout n Z))
    (l : ∀ n, Continuous (fun x : Raw171 H p q n => x.1))
    (r : ∀ n, Continuous (fun x : Raw171 H p q n => x.2.1))
    (ct : ∀ n, Continuous (tests171 H p q readout n))
    (ci : ∀ n, Continuous (images171 H p q readout n)) :
    letI : ∀ n, MetricSpace (Edge168 H p q n) := fun n =>
      MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
    (∃ D : (ℕ → Bool) → Compatible170 H p q,
      Continuous D ∧ Function.Surjective (D ∘ code166 i)) ↔ ¬ retainsFork p q := by
  letI : ∀ n, MetricSpace (Edge168 H p q n) := fun n =>
    MetricSpace.induced (forget171 H p q n) (inject171 H p q n) inferInstance
  have emb (n : ℕ) : Isometry (forget171 H p q n) := fun _ _ => rfl
  haveI : ∀ n, CompactSpace (Edge168 H p q n) := by
    intro n
    refine ⟨?_⟩
    apply (emb n).isEmbedding.isInducing.isCompact_iff.mpr
    rw [Set.image_univ,range171 H p q readout sep]
    exact (isClosed_eq (ct n) (ci n)).isCompact
  exact compact170 H p q i (fun n => (l n).comp (emb n).continuous)
    (fun n => (r n).comp (emb n).continuous)
#print axioms decode171

end Compact

section Learning
variable {I Ω : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (prior : Finset I → ℕ)
  (noise : Ω → ℕ → Finset I → ℕ) (seed : Finset I)


def prediction171 (n : ℕ) (A : Finset I) :=
  forecast166 (fun j _ U => wire j U) (fun _ U => prior U) n A A
#print axioms prediction171

def error171 (n : ℕ) :=
  (pool n).sup (fun A => Nat.dist (wire n A) (prediction171 wire prior n A))
#print axioms error171

def score171 (ω : Ω) (n : ℕ) (A : Finset I) :=
  2 * (3 * A.card + prediction171 wire prior n A) + noise ω n A % 2
#print axioms score171

def play171 (ω : Ω) : ℕ → Finset I
  | 0 => seed
  | n+1 => if h : (pool n).Nonempty then
      (Finset.exists_min_image (pool n) (score171 wire prior noise ω n) h).choose else seed
#print axioms play171

theorem compete171 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n)
    (ω : Ω) (N : ℕ) :
    let U := play171 pool wire prior noise seed ω
    U (N+1) ∈ pool N ∧
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N +
      ∑ n ∈ Finset.range N, 4 * error171 pool wire prior n := by
  intro U
  have step (n : ℕ) : U (n+1) ∈ pool n ∧
      3 * (U (n+1)).card + prediction171 wire prior n (U (n+1)) ≤
      3 * (V (n+1)).card + prediction171 wire prior n (V (n+1)) := by
    have h : (pool n).Nonempty := ⟨_,ok n⟩
    have best : U (n+1) ∈ pool n ∧ score171 wire prior noise ω n (U (n+1)) ≤
        score171 wire prior noise ω n (V (n+1)) := by
      dsimp only [U]
      rw [play171,dif_pos h]
      have e := (Finset.exists_min_image (pool n) (score171 wire prior noise ω n) h).choose_spec
      exact ⟨e.1,e.2 _ (ok n)⟩
    unfold score171 at best
    exact ⟨best.1,by omega⟩
  have err (n : ℕ) (A : Finset I) (ha : A ∈ pool n) :
      wire n A ≤ prediction171 wire prior n A + error171 pool wire prior n ∧
      prediction171 wire prior n A ≤ wire n A + error171 pool wire prior n := by
    have h : Nat.dist (wire n A) (prediction171 wire prior n A) ≤ error171 pool wire prior n :=
      Finset.le_sup (f := fun W => Nat.dist (wire n W) (prediction171 wire prior n W)) ha
    unfold Nat.dist at h
    omega
  refine ⟨(step N).1,?_⟩
  induction N with
  | zero => simp [total165,U,play171]
  | succ n ih =>
    have a := (step n).2
    have e := (err n _ (step n).1).1
    have f := (err n _ (ok n)).2
    have b : (U (n+1) \ U n).card ≤ (U (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    have c := Finset.card_inter_add_card_sdiff (V (n+1)) (V n)
    have d : (V (n+1) ∩ V n).card ≤ (V n).card := Finset.card_le_card Finset.inter_subset_right
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ,Finset.sum_range_succ,balance165,balance165]
    omega
#print axioms compete171

end Learning

section Delivery
variable {I V : Type} [DecidableEq I]
  (m : ℕ → I → Option V) (fault : ℕ → Finset I) (lag : ℕ → ℕ) (src dst : ℕ → I)
  (v : V)


theorem persist171 (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst) (i : I) (s n : ℕ) (le : s ≤ n)
    (alive : m s i = some v) (clean : ∀ t, s ≤ t → t < n → i ∉ fault t) :
    m n i = some v := by
  induction n,le using Nat.le_induction with
  | base => exact alive
  | succ n h ih =>
    have old : crash161 (m n) (fault n) i = some v := by
      rw [crash161,if_neg (clean n h (by omega))]
      exact ih (fun t ht hl => clean t ht (by omega))
    rw [law]
    cases z : inFlight169 m lag src n with
    | none => exact old
    | some w =>
      have eq := safe169 m fault lag src dst v init law (n-lag n) (src n) w z
      subst w
      by_cases e : i = dst n
      · subst i
        exact Function.update_self _ _ _
      · exact (Function.update_of_ne e _ _).trans old
#print axioms persist171

def slot171 {k l : ℕ} (D : ℕ) (i : Fin k) (j : Fin l) :=
  D + (finProdFinEquiv (i,j)).val
#print axioms slot171

def schedule171 {k l : ℕ} (D : ℕ) (base : I) (q : Fin k → I) (r : Fin l → I)
    (t : ℕ) : I × I :=
  if h : t-D < k*l then
    let x := finProdFinEquiv.symm (⟨t-D,h⟩ : Fin (k*l))
    (r x.2,q x.1)
  else (base,base)
#print axioms schedule171

omit [DecidableEq I] in
theorem hit171 {k l : ℕ} (D : ℕ) (base : I) (q : Fin k → I) (r : Fin l → I)
    (i : Fin k) (j : Fin l) :
    schedule171 D base q r (slot171 D i j) = (r j,q i) := by
  unfold schedule171 slot171
  rw [Nat.add_sub_cancel_left,dif_pos (finProdFinEquiv (i,j)).isLt]
  change (r (finProdFinEquiv.symm (finProdFinEquiv (i,j))).2,
    q (finProdFinEquiv.symm (finProdFinEquiv (i,j))).1) = _
  rw [Equiv.symm_apply_apply]
#print axioms hit171

theorem blind171 {k l : ℕ} (D : ℕ) (base : I) (q : Fin k → I) (r : Fin l → I)
    (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst)
    (clock : ∀ t, (src t,dst t) = schedule171 D base q r t)
    (delay : ∀ t, lag t ≤ D) (copies : ∀ j, m 0 (r j) = some v)
    (budget : (((Finset.range (D+k*l)).biUnion fault) ∩ Finset.univ.image r).card < l)
    (inj : Function.Injective r)
    (quiet : ∀ i (j : Fin l), ∀ t, slot171 D i j < t → t < D+k*l → q i ∉ fault t) :
    ∀ i, ∃ t, D ≤ t ∧ t < D+k*l ∧ lag t ≤ t ∧ dst t = q i ∧
      m (t+1) (q i) = some v ∧ m (D+k*l) (q i) = some v := by
  let bad := (Finset.range (D+k*l)).biUnion fault
  obtain ⟨j,hj⟩ : ∃ j, r j ∉ bad := by
    by_contra h
    push Not at h
    have sub : Finset.univ.image r ⊆ bad := Finset.image_subset_iff.mpr (fun j _ => h j)
    have e := Finset.card_le_card (show Finset.univ.image r ⊆ bad ∩ Finset.univ.image r from
      fun _ h => Finset.mem_inter.mpr ⟨sub h,h⟩)
    rw [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_fin] at e
    exact (Nat.not_le_of_lt budget) e
  intro i
  let t := slot171 D i j
  have lo : D ≤ t := Nat.le_add_right _ _
  have hi : t < D+k*l := Nat.add_lt_add_left (finProdFinEquiv (i,j)).isLt D
  have e : (src t,dst t) = (r j,q i) := (clock t).trans (hit171 D base q r i j)
  have hs : src t = r j := congrArg Prod.fst e
  have hd : dst t = q i := congrArg Prod.snd e
  have send : inFlight169 m lag src t = some v := by
    rw [inFlight169,hs]
    apply persist171 m fault lag src dst v init law _ 0 _ (Nat.zero_le _) (copies j)
    intro n _ hn h
    exact hj (Finset.mem_biUnion.mpr ⟨n,Finset.mem_range.mpr (by omega),h⟩)
  have arrival : m (t+1) (q i) = some v := by
    rw [law,send,hd]
    exact Function.update_self _ _ _
  exact ⟨t,lo,hi,le_trans (delay t) lo,hd,arrival,
    persist171 m fault lag src dst v init law _ _ _ hi arrival (quiet i j)⟩
#print axioms blind171

end Delivery
end
end KUOS.Architecture.DependentOriginationEtaV171
