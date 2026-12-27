import KUOS.Architecture.DependentOriginationEtaV168Supplement

/-! Nested exchange, rigid observations, split towers, decoding and delayed repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV169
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

section Exchange
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]
  {A B : Pseudofunctor X Y} {F G H : Pseudofunctor Y Z}
  (p : A ⟶ B) (q : F ⟶ G)


variable {p q} {p' : A ⟶ B} {q' : F ⟶ G}

def post169 (U : Pseudofunctor Y Z) (e : p ≅ p') : postLeg p U ≅ postLeg p' U :=
  StrongTransPostcomposition.iso U e
#print axioms post169

def before169 (e : p ≅ p') (q : F ⟶ G) : early p q ≅ early p' q :=
  Bicategory.whiskerRightIso (post169 F e) (preLeg B q)
#print axioms before169

def after169 (e : p ≅ p') (q : F ⟶ G) : late p q ≅ late p' q :=
  Bicategory.whiskerLeftIso (preLeg A q) (post169 G e)
#print axioms after169

theorem inner169 (e : p ≅ p') (q : F ⟶ G) :
    (before169 e q).hom ≫ (swapCell p' q).hom =
      (swapCell p q).hom ≫ (after169 e q).hom := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact q.naturality_naturality (e.hom.as.app x)
#print axioms inner169

theorem nested169 (e : p ≅ p') (z : q ≅ q') :
    (before169 e q).hom ≫ (earlyMap p' z).hom ≫ (swapCell p' q').hom =
      (swapCell p q).hom ≫ (lateMap p z).hom ≫ (after169 e q').hom := by
  rw [swapNatural,← Category.assoc,inner169,Category.assoc]
  exact congrArg (fun t => (swapCell p q).hom ≫ t)
    (Bicategory.whisker_exchange (preIso A z).hom (post169 G e).hom)
#print axioms nested169

theorem paste169 (e : p ≅ p') (q : F ⟶ G) (r : G ⟶ H) {s : F ⟶ H} (z : q ≫ r ≅ s) :
    (before169 e (q ≫ r)).hom ≫ (firstSwap p' q r).hom ≫ (secondSwap p' q r).hom ≫
      (lateMap p' z).hom =
    (swapCell p (q ≫ r)).hom ≫ (lateMap p z).hom ≫ (after169 e s).hom := by
  rw [exchangePentagon,nested169]
#print axioms paste169

end Exchange

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket



def rigid169 (h : i ≤ j) (r : Br i j) :=
  ∀ (A : Extensions (J j) E) (b : Index (K i)),
    let a := ((observe (path159 hc f r h)).app A).hom.app b
    Subsingleton (a ≅ a)
#print axioms rigid169

theorem root169 (h : i ≤ j) (r : Br i j) (rigid : rigid169 hc f h r) :
    independent163 hc f h := by
  apply (oneRoot164 hc f h r).mp
  intro z _ A b
  let a := ((observe (path159 hc f r h)).app A).hom.app b
  let comp (w : path159 hc f r h ≅ path159 hc f r h) : a ≅ a :=
    { hom := ((restrictIso w).hom.as.app A).hom.as.app b
      inv := ((restrictIso w).inv.as.app A).hom.as.app b
      hom_inv_id := congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso w).hom_inv_id
      inv_hom_id := congrArg (fun m => (m.as.app A).hom.as.app b) (restrictIso w).inv_hom_id }
  exact congrArg Iso.hom ((rigid A b).elim (comp z) (comp (Iso.refl _)))
#print axioms root169

theorem components169 {m : ℕ} (h : i ≤ m) (r : Br i m) (rigid : rigid169 hc f h r)
    (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m) :
    point163 hc f h
      (spin161 hc f h (.top (.fork a b) c d) ≪≫ spin161 hc f h (.top a b (.fork c d)))
      (spin161 hc f h (.left (.top a b c) d) ≪≫ spin161 hc f h (.top a (.fork b c) d) ≪≫
        spin161 hc f h (.right a (.top b c d))) := by
  apply (pentagonS hc f h a b c d).mp
  exact ((reduction168 hc f h r).mp (root169 hc f h r rigid)).1 id (fun s => s) a b c d
#print axioms components169

theorem coherent169 (h : i ≤ j) (r : Br i j) (rigid : rigid169 hc f h r)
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
  have q := (reduction168 hc f h r).mp (root169 hc f h r rigid)
  exact ⟨a,b,d,e,c,t.mp q,u q⟩
#print axioms coherent169

end Sites

section Represent
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  (s : ∀ n, X n ⟶ X (n+1)) (split : ∀ n, s n ≫ d n ≅ 𝟙 (X n))

def leg169 : ∀ n, X 0 ⟶ X n
  | 0 => 𝟙 _
  | n+1 => leg169 n ≫ s n
#print axioms leg169

def apex169 : View166 X d (X 0) where
  obj := leg169 X s
  glue n := (ρ_ (leg169 X s n)).symm ≪≫
    Bicategory.whiskerLeftIso (leg169 X s n) (split n).symm ≪≫
    (α_ (leg169 X s n) (s n) (d n)).symm
#print axioms apex169

theorem represent169 [∀ T n, (transition161 X d T n).Full]
    [∀ T n, (transition161 X d T n).Faithful] :
    ∀ T, (cone167 X d (apex169 X d s split) T).IsEquivalence := by
  rw [stageZeroS]
  intro T
  constructor
  · intro Q
    exact ⟨Q.obj 0,⟨ρ_ (Q.obj 0)⟩⟩
  · intro a b
    change Function.Bijective (fun e : a ⟶ b => e ▷ 𝟙 (X 0))
    constructor
    · intro x y h
      dsimp only at h
      apply (cancel_mono (ρ_ b).inv).mp
      rw [Bicategory.rightUnitor_inv_naturality,Bicategory.rightUnitor_inv_naturality,h]
    · intro e
      refine ⟨(ρ_ a).inv ≫ e ≫ (ρ_ b).hom,?_⟩
      change ((ρ_ a).inv ≫ e ≫ (ρ_ b).hom) ▷ 𝟙 (X 0) = e
      apply (cancel_mono (ρ_ b).hom).mp
      rw [Bicategory.rightUnitor_naturality,Iso.hom_inv_id_assoc]
#print axioms represent169

end Represent

section Intersection
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  {T L : D}

def down169 (T : D) : ∀ n, (T ⟶ X n) ⥤ (T ⟶ X 0)
  | 0 => 𝟭 _
  | n+1 => transition161 X d T n ⋙ down169 T n
#print axioms down169

def inAll169 (a : T ⟶ X 0) :=
  ∀ n, ∃ b : T ⟶ X n, Nonempty ((down169 X d T n).obj b ≅ a)
#print axioms inAll169

def comparison169 (P : View166 X d T) :
    ∀ n, (down169 X d T n).obj (P.obj n) ≅ P.obj 0
  | 0 => Iso.refl _
  | n+1 => (down169 X d T n).mapIso (P.glue n).symm ≪≫ comparison169 P n
#print axioms comparison169

variable [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

def reflect169 (n : ℕ) {a b : T ⟶ X n}
    (z : (down169 X d T n).obj a ≅ (down169 X d T n).obj b) : a ≅ b := by
  induction n with
  | zero => exact z
  | succ n ih =>
    exact (transition161 X d T n).preimageIso (ih z)
#print axioms reflect169

theorem assemble169 (a : T ⟶ X 0) (ok : inAll169 X d a) :
    ∃ P : View166 X d T, Nonempty (P.obj 0 ≅ a) := by
  choose b e using ok
  let z := fun n => Classical.choice (e n)
  let P : View166 X d T := {
    obj := b
    glue := fun n => reflect169 X d (T := T) n (a := b n)
      (b := b (n+1) ≫ d n) (z n ≪≫ (z (n+1)).symm) }
  exact ⟨P,⟨z 0⟩⟩
#print axioms assemble169

theorem intersection169 (u : L ⟶ X 0) (ok : inAll169 X d u)
    (cover : ∀ (T : D) (a : T ⟶ X 0), inAll169 X d a → ∃ b : T ⟶ L, Nonempty (b ≫ u ≅ a))
    (full : ∀ (T : D) (a b : T ⟶ L), Function.Bijective (fun e : a ⟶ b => e ▷ u)) :
    ∃ P : View166 X d L, Nonempty (P.obj 0 ≅ u) ∧ ∀ T, (cone167 X d P T).IsEquivalence := by
  obtain ⟨P,⟨z⟩⟩ := assemble169 X d u ok
  refine ⟨P,⟨z⟩,?_⟩
  rw [stageZeroS]
  intro T
  constructor
  · intro Q
    obtain ⟨b,⟨e⟩⟩ := cover T (Q.obj 0) (fun n => ⟨Q.obj n,⟨comparison169 X d Q n⟩⟩)
    exact ⟨b,⟨Bicategory.whiskerLeftIso b z ≪≫ e⟩⟩
  · intro a b
    have rel (e : a ⟶ b) :
        e ▷ u = (a ◁ z.inv) ≫ e ▷ P.obj 0 ≫ (b ◁ z.hom) := by
      rw [← Bicategory.whisker_exchange,← Category.assoc,← Bicategory.whiskerLeft_comp,
        Iso.inv_hom_id,Bicategory.whiskerLeft_id,Category.id_comp]
    constructor
    · intro e g h
      apply (full T a b).1
      dsimp only at h ⊢
      rw [rel e,rel g,h]
    · intro t
      obtain ⟨e,he⟩ := (full T a b).2 ((a ◁ z.inv) ≫ t ≫ (b ◁ z.hom))
      dsimp only at he
      rw [rel] at he
      exact ⟨e,(cancel_mono (b ◁ z.hom)).mp ((cancel_epi (a ◁ z.inv)).mp he)⟩
#print axioms intersection169

end Intersection

section Decoder
theorem retract169 (A : ℕ → Type) [∀ n, TopologicalSpace (A n)] [∀ n, DiscreteTopology (A n)]
    (R : ∀ n, A n → A (n+1) → Prop) (seed : paths168 A R) :
    ∃ D : (∀ n, A n) → paths168 A R, Continuous (fun w => (D w).val) ∧
      ∀ s : paths168 A R, D s.val = s := by
  classical
  let U (n : ℕ) := {x : A n // ∃ s : paths168 A R, s.val n = x}
  have next (n : ℕ) (x : U n) : ∃ y : U (n+1), R n x.val y.val := by
    obtain ⟨s,h⟩ := x.property
    rw [← h]
    exact ⟨⟨s.val (n+1),s,rfl⟩,s.property n⟩
  let fixStep (n : ℕ) (z : U n × U (n+1)) :=
    if R n z.1.val z.2.val then z.2 else (next n z.1).choose
  let proj (n : ℕ) (x : A n) : U n :=
    if h : ∃ s : paths168 A R, s.val n = x then ⟨x,h⟩ else ⟨seed.val n,seed,rfl⟩
  let readWord (w : ∀ n, A n) (n : ℕ) := proj n (w n)
  have cont : Continuous readWord := by
    apply continuous_pi
    intro n
    have t : Continuous (proj n) := continuous_of_discreteTopology
    exact t.comp (continuous_apply n)
  let seq (w : ∀ n, A n) : ∀ n, U n :=
    Nat.rec (motive := U) (readWord w 0) (fun n x => fixStep n (x,readWord w (n+1)))
  have correct (w : ∀ n, A n) (n : ℕ) : R n (seq w n).val (seq w (n+1)).val := by
    change R n (seq w n).val (fixStep n (seq w n,readWord w (n+1))).val
    dsimp only [fixStep]
    split
    · assumption
    · exact (next n _).choose_spec
  refine ⟨fun w => ⟨fun n => (seq w n).val,correct w⟩,?_,?_⟩
  · have h (n : ℕ) : Continuous (fun w => seq w n) := by
      induction n with
      | zero => exact (continuous_apply 0).comp cont
      | succ n ih =>
        have c : Continuous (fixStep n) := continuous_of_discreteTopology
        exact c.comp (ih.prodMk ((continuous_apply (n+1)).comp cont))
    apply continuous_pi
    intro n
    have c : Continuous (fun x : U n => x.val) := continuous_of_discreteTopology
    exact c.comp (h n)
  · intro s
    let target : ∀ n, U n := fun n => ⟨s.val n,s,rfl⟩
    let w := s.val
    have hw : readWord w = target := by
      funext n
      have h : ∃ p : paths168 A R, p.val n = w n := ⟨s,rfl⟩
      dsimp only [readWord,proj]
      rw [dif_pos h]
    have eq (n : ℕ) : seq w n = target n := by
      induction n with
      | zero => exact congrFun hw 0
      | succ n ih =>
        change fixStep n (seq w n,readWord w (n+1)) = _
        rw [ih,hw]
        exact if_pos (s.property n)
    apply Subtype.ext
    funext n
    exact congrArg (fun x : U n => x.val) (eq n)
#print axioms retract169

variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

theorem decoder169 [∀ n, TopologicalSpace (Edge168 H p q n)]
    [∀ n, DiscreteTopology (Edge168 H p q n)] [∀ n, Nonempty (Edge168 H p q n)] :
    (∃ D : (∀ n, Edge168 H p q n) → paths168 (Edge168 H p q) (match168 H p q),
      Continuous (fun w => (D w).val) ∧ ∀ s : paths168 (Edge168 H p q) (match168 H p q), D s.val = s) ↔ ¬ retainsFork p q := by
  rw [towerCriterion160 H p q,not_not]
  constructor
  · rintro ⟨D,_⟩
    let s := D (fun _ => Classical.choice inferInstance)
    let a (n : ℕ) := (s.val n).1
    have next (n : ℕ) : Extend161 H p q (a n) (a (n+1)) := by
      have h : (s.val n).2.1 = a (n+1) := s.property n
      rw [← h]
      exact (s.val n).2.2
    exact ⟨⟨fun n => (a n).target,fun n => (next n).iso⟩,
      ⟨fun n => (a n).a,fun n => (next n).left⟩,
      ⟨fun n => (a n).b,fun n => (next n).right⟩,fun n => (a n).square⟩
  · rintro ⟨Z,a,b,e⟩
    let s : ∀ n, Local161 H p q n := fun n => ⟨Z.obj n,a.val n,b.val n,e n⟩
    exact retract169 _ _ ⟨fun n => ⟨s n,s (n+1),Z.glue n,a.property n,b.property n⟩,fun _ => rfl⟩
#print axioms decoder169

theorem binary169 {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) (A : ℕ → Type)
    [∀ n, TopologicalSpace (A n)] [∀ n, DiscreteTopology (A n)]
    (R : ∀ n, A n → A (n+1) → Prop) :
    (∃ D : (ℕ → Bool) → paths168 A R, Continuous (fun w => (D w).val) ∧
      Function.Surjective (D ∘ code166 i)) ↔
    Nonempty (paths168 A R) ∧ ∀ n, (Set.range (fun s : paths168 A R => s.val n)).Finite := by
  constructor
  · rintro ⟨D,c,h⟩
    exact ⟨⟨D (fun _ => false)⟩,finiteReachS i A R D c h⟩
  · rintro ⟨⟨seed⟩,fin⟩
    let U (n : ℕ) := Set.range (fun s : paths168 A R => s.val n)
    letI : ∀ n, Finite (U n) := fun n => (fin n).to_subtype
    letI : ∀ n, Nonempty (U n) := fun n => ⟨⟨seed.val n,seed,rfl⟩⟩
    obtain ⟨D,c,h⟩ := decode167 i (fun n => ↥(U n))
    obtain ⟨P,t,fixP⟩ := retract169 A R seed
    let W (w : ℕ → Bool) (n : ℕ) := (D w n).val
    have cw : Continuous W := continuous_pi fun n =>
      continuous_subtype_val.comp ((continuous_apply n).comp c)
    refine ⟨P ∘ W,t.comp cw,?_⟩
    intro s
    obtain ⟨w,hw⟩ := h (fun n => ⟨s.val n,s,rfl⟩)
    have e : W (code166 i w) = s.val := by
      funext n
      exact congrArg (fun x : U n => x.val) (congrFun hw n)
    exact ⟨w,(congrArg P e).trans (fixP s)⟩
#print axioms binary169

end Decoder

section Random
variable {Ω : Type} {k : ℕ} [NeZero k]

abbrev Word169 (k : ℕ) := ℕ → Fin k
#print axioms Word169

def options169 (N n : ℕ) (y : Word169 k) : Finset (Finset (Word169 k)) := by
  classical
  let pad (a : Fin N → Fin k) : Word169 k := fun j => if h : j < N then a ⟨j,h⟩ else 0
  exact ((Finset.univ : Finset (Fin N → Fin k)).image pad).filter
      (fun x => ∀ j < n, x j = y j) |>.image fun x => ({x} : Finset (Word169 k))
#print axioms options169

theorem target169 (N : ℕ) (y : Word169 k) :
    ∃ x : Word169 k, ∀ n ≤ N, ({x} : Finset (Word169 k)) ∈ options169 N n y := by
  classical
  let a : Fin N → Fin k := fun j => y j.val
  let x : Word169 k := fun j => if h : j < N then a ⟨j,h⟩ else 0
  refine ⟨x,fun n hn => Finset.mem_image.mpr ⟨x,Finset.mem_filter.mpr
    ⟨Finset.mem_image.mpr ⟨a,Finset.mem_univ _,rfl⟩,?_⟩,rfl⟩⟩
  intro j hj
  exact dif_pos (lt_of_lt_of_le hj hn)
#print axioms target169

variable {𝕜 : Type} [Field 𝕜] [LinearOrder 𝕜] [IsStrictOrderedRing 𝕜]

variable (μ : Set Ω → 𝕜)
  (play : ℕ → Word169 k → Ω → Word169 k)

def stay169 (n : ℕ) (y : Word169 k) := {ω | play (n+1) y ω = play n y ω}
#print axioms stay169

def mean169 (N : ℕ) (y : Word169 k) : 𝕜 :=
  2 + ∑ n ∈ Finset.range N, (3 - μ (stay169 play n y))
#print axioms mean169

theorem distribution169 (N : ℕ)
    (law : ∀ n y, ∑ i : Fin k, μ {ω | play n y ω n = i} = 1)
    (mono : ∀ A B : Set Ω, A ⊆ B → μ A ≤ μ B)
    (causal : ∀ n x y, (∀ j < n, x j = y j) → play n x = play n y)
    (legal : ∀ n ≤ N, ∀ y ω, ({play n y ω} : Finset (Word169 k)) ∈ options169 N n y) :
    ∃ y, ∀ n < N, (k : 𝕜) * μ (stay169 play n y) ≤ 1 := by
  classical
  have cheap (n : ℕ) (y : Word169 k) : ∃ i : Fin k, (k : 𝕜) * μ {ω | play n y ω n = i} ≤ 1 := by
    obtain ⟨i,_,h⟩ := Finset.exists_min_image Finset.univ (fun i => μ {ω | play n y ω n = i})
      Finset.univ_nonempty
    refine ⟨i,?_⟩
    have t := Finset.sum_le_sum h
    rw [law] at t
    simpa using t
  have build (m : ℕ) : ∃ y, ∀ n < m, (k : 𝕜) * μ {ω | play n y ω n = y n} ≤ 1 := by
    induction m with
    | zero => exact ⟨fun _ => 0,fun _ h => (Nat.not_lt_zero _ h).elim⟩
    | succ m ih =>
      obtain ⟨y,hy⟩ := ih
      obtain ⟨i,hi⟩ := cheap m y
      let z := Function.update y m i
      have prev (j : ℕ) (hj : j < m) : z j = y j := Function.update_of_ne hj.ne _ _
      refine ⟨z,fun n hn => ?_⟩
      rw [causal n z y (fun j h => prev j (by omega))]
      by_cases h : n = m
      · subst n
        rw [show z m = i from Function.update_self _ _ _]
        exact hi
      · rw [prev n (by omega)]
        exact hy n (by omega)
  obtain ⟨y,hy⟩ := build N
  refine ⟨y,fun n hn => le_trans (mul_le_mul_of_nonneg_left (mono _ _ ?_) (by positivity)) (hy n hn)⟩
  intro ω hω
  obtain ⟨x,hx,he⟩ := Finset.mem_image.mp (legal (n+1) hn y ω)
  have eq : x = play (n+1) y ω := by simpa using he
  change play (n+1) y ω = play n y ω at hω
  change play n y ω n = y n
  rw [← hω,← eq]
  exact (Finset.mem_filter.mp hx).2 n (Nat.lt_succ_self n)
#print axioms distribution169

theorem randomLower169 (N : ℕ)
    (law : ∀ n y, ∑ i : Fin k, μ {ω | play n y ω n = i} = 1)
    (mono : ∀ A B : Set Ω, A ⊆ B → μ A ≤ μ B)
    (causal : ∀ n x y, (∀ j < n, x j = y j) → play n x = play n y)
    (legal : ∀ n ≤ N, ∀ y ω, ({play n y ω} : Finset (Word169 k)) ∈ options169 N n y)
    (p K : 𝕜) (gap : 2*p*(N+1) + K < 2 + N*(3 - 1/(k : 𝕜))) :
    ∃ y x, (∀ n ≤ N, ({x} : Finset (Word169 k)) ∈ options169 N n y) ∧
      p * (2*(N+1)) + K < mean169 μ play N y := by
  obtain ⟨y,h⟩ := distribution169 μ play N law mono causal legal
  obtain ⟨x,hx⟩ := target169 N y
  refine ⟨y,x,hx,?_⟩
  have e : (∑ _n ∈ Finset.range N, (3 - 1/(k : 𝕜))) ≤
      ∑ n ∈ Finset.range N, (3 - μ (stay169 play n y)) := by
    apply Finset.sum_le_sum
    intro n hn
    apply sub_le_sub_left
    have pk : (0 : 𝕜) < k := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne k)
    rw [le_div_iff₀ pk,mul_comm]
    exact h n (Finset.mem_range.mp hn)
  simp only [Finset.sum_const,Finset.card_range,nsmul_eq_mul] at e
  unfold mean169
  linarith
#print axioms randomLower169

theorem realized169 {I : Type} [DecidableEq I] (x : ℕ → I) (N : ℕ) :
    let W : ℕ → Finset I := fun n => if n = 0 then ∅ else {x (n-1)}
    total165 (fun _ _ => 0) W (N+1) =
      2 + ∑ n ∈ Finset.range N, (if x (n+1) = x n then 2 else 3) := by
  intro W
  induction N with
  | zero => simp [total165,W,balance165]
  | succ n ih =>
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,ih,Finset.sum_range_succ]
    have t : charge165 (fun _ => 0) (W (n+1)) (W (n+1+1)) =
        if x (n+1) = x n then 2 else 3 := by
      by_cases e : x (n+1) = x n
      · simp [W,balance165,e]
      · have dis : ({x (n+1)} : Finset I) \ {x n} = {x (n+1)} := by
          ext i
          simp only [Finset.mem_sdiff,Finset.mem_singleton]
          exact ⟨And.left,fun h => ⟨h,by rw [h]; exact e⟩⟩
        simp [W,balance165,e,dis]
    rw [t,add_assoc]
#print axioms realized169

theorem gap169 [Archimedean 𝕜] (p K : 𝕜) (small : 2*p < 3) :
    ∃ k N : ℕ, 0 < k ∧ 2*p*(N+1) + K < 2 + N*(3 - 1/(k : 𝕜)) := by
  have pos : 0 < 3 - 2*p := by linarith
  obtain ⟨b,hb⟩ := exists_nat_gt (1/(3-2*p))
  let m := b+1
  have hm : (0 : 𝕜) < m := by exact_mod_cast Nat.succ_pos b
  have lt : 1/(m : 𝕜) < 3-2*p := by
    rw [div_lt_iff₀ hm,mul_comm]
    apply (div_lt_iff₀ pos).mp
    exact lt_trans hb (by exact_mod_cast Nat.lt_succ_self b)
  have c : 0 < 3 - 1/(m : 𝕜) - 2*p := by linarith
  obtain ⟨N,hN⟩ := exists_nat_gt ((2*p+K-2)/(3-1/(m : 𝕜)-2*p))
  refine ⟨m,N,Nat.succ_pos b,?_⟩
  linarith [(div_lt_iff₀ c).mp hN]
#print axioms gap169

theorem fixedCost169 {I : Type} [DecidableEq I] (x : I) (N : ℕ) :
    total165 (fun _ _ => 0) (fun n => if n = 0 then ∅ else {x}) (N+1) = 2*(N+1) := by
  have h := realized169 (fun _ => x) N
  simp only [if_true,Finset.sum_const,Finset.card_range,smul_eq_mul] at h
  exact h.trans (by omega)
#print axioms fixedCost169

theorem obstruction169 [Archimedean 𝕜] (p K : 𝕜) (small : 2*p < 3) :
    ∃ k N : ℕ, 0 < k ∧ ∀ [NeZero k] (Ω : Type) (μ : Set Ω → 𝕜)
      (play : ℕ → Word169 k → Ω → Word169 k),
      (∀ n y, ∑ i : Fin k, μ {ω | play n y ω n = i} = 1) →
      (∀ A B : Set Ω, A ⊆ B → μ A ≤ μ B) →
      (∀ n x y, (∀ j < n, x j = y j) → play n x = play n y) →
      (∀ n ≤ N, ∀ y ω, ({play n y ω} : Finset (Word169 k)) ∈ options169 N n y) →
      ∃ y x, (∀ n ≤ N, ({x} : Finset (Word169 k)) ∈ options169 N n y) ∧
        p * (2*(N+1)) + K < mean169 μ play N y := by
  obtain ⟨m,N,hm,h⟩ := gap169 p K small
  exact ⟨m,N,hm,fun {_} _ μ play law mono causal legal =>
    randomLower169 μ play N law mono causal legal p K h⟩
#print axioms obstruction169

end Random

section Delay
variable {I V : Type} [DecidableEq I]
  (m : ℕ → I → Option V) (fault : ℕ → Finset I) (lag : ℕ → ℕ) (src dst : ℕ → I)
  (v : V) (Q : Finset I)

def inFlight169 (t : ℕ) := m (t - lag t) (src t)
#print axioms inFlight169

def step169 := ∀ t, m (t+1) =
  match inFlight169 m lag src t with
  | none => crash161 (m t) (fault t)
  | some w => Function.update (crash161 (m t) (fault t)) (dst t) (some w)
#print axioms step169

theorem safe169 (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst) (t : ℕ) : ∀ i w, m t i = some w → w = v := by
  induction t using Nat.strong_induction_on with
  | h t ih =>
    cases t with
    | zero => exact init
    | succ t =>
      intro i w hw
      have old : crash161 (m t) (fault t) i = some w → w = v := by
        rw [crash161]
        split
        · simp
        · exact ih t (by omega) i w
      rw [law] at hw
      split at hw
      · exact old hw
      · rename_i u hu
        by_cases h : i = dst t
        · subst i
          rw [Function.update_self] at hw
          exact (Option.some.inj hw).symm.trans (ih (t-lag t) (by omega) (src t) u hu)
        · rw [Function.update_of_ne h] at hw
          exact old hw
#print axioms safe169

variable [DecidableEq V]

def loss169 (t : ℕ) := (Q.filter (fun i => m t i ≠ some v)).card
#print axioms loss169

def credit169 (t : ℕ) : ℕ :=
  if inFlight169 m lag src t = some v ∧ dst t ∈ Q ∧
    crash161 (m t) (fault t) (dst t) ≠ some v then 1 else 0
#print axioms credit169

theorem count169 (init : ∀ i w, m 0 i = some w → w = v) (law : step169 m fault lag src dst) (t : ℕ) :
    loss169 m v Q (t+1) + credit169 m fault lag src dst v Q t ≤
      loss169 m v Q t + (fault t ∩ Q).card := by
  let bad := Q.filter (fun i => crash161 (m t) (fault t) i ≠ some v)
  let next := Q.filter (fun i => m (t+1) i ≠ some v)
  have sub : bad ⊆ Q.filter (fun i => m t i ≠ some v) ∪ (fault t ∩ Q) := by
    intro i hi
    obtain ⟨a,b⟩ := Finset.mem_filter.mp hi
    by_cases h : i ∈ fault t
    · exact Finset.mem_union_right _ (Finset.mem_inter.mpr ⟨h,a⟩)
    · rw [crash161,if_neg h] at b
      exact Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨a,b⟩)
  apply le_trans _ (le_trans (Finset.card_le_card sub) (Finset.card_union_le _ _))
  have outside (i : I) (h : i ≠ dst t) : m (t+1) i = crash161 (m t) (fault t) i := by
    rw [law]
    split
    · rfl
    · exact Function.update_of_ne h _ _
  have bound : next ⊆ insert (dst t) bad := by
    intro i hi
    obtain ⟨a,b⟩ := Finset.mem_filter.mp hi
    by_cases h : i = dst t
    · exact Finset.mem_insert.mpr (.inl h)
    · rw [outside i h] at b
      exact Finset.mem_insert.mpr (.inr (Finset.mem_filter.mpr ⟨a,b⟩))
  change next.card + _ ≤ bad.card
  unfold credit169
  split
  · rename_i ok
    have hit : m (t+1) (dst t) = some v := by rw [law,ok.1]; exact Function.update_self _ _ _
    have ne : dst t ∉ next := fun h => (Finset.mem_filter.mp h).2 hit
    rw [← Finset.card_insert_of_notMem ne]
    have mem : dst t ∈ bad := Finset.mem_filter.mpr ok.2
    rw [Finset.insert_eq_of_mem mem] at bound
    exact Finset.card_le_card (Finset.insert_subset mem bound)
  · rw [Nat.add_zero]
    by_cases mem : dst t ∈ bad
    · rw [Finset.insert_eq_of_mem mem] at bound
      exact Finset.card_le_card bound
    · apply Finset.card_le_card
      intro i hi
      rcases Finset.mem_insert.mp (bound hi) with h|h
      · subst i
        obtain ⟨a,b⟩ := Finset.mem_filter.mp hi
        apply False.elim
        apply mem
        refine Finset.mem_filter.mpr ⟨a,?_⟩
        rw [law] at b
        split at b
        · exact b
        · rename_i w hw
          rw [Function.update_self] at b
          exact False.elim (b (congrArg some (safe169 m fault lag src dst v init law
            (t-lag t) (src t) w hw)))
      · exact h
#print axioms count169

theorem recover169 (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst) (T N : ℕ)
    (budget : loss169 m v Q T + (∑ n ∈ Finset.range N, (fault (T+n) ∩ Q).card) ≤
      ∑ n ∈ Finset.range N, credit169 m fault lag src dst v Q (T+n)) :
    ∀ i ∈ Q, m (T+N) i = some v := by
  have aux (k : ℕ) : loss169 m v Q (T+k) +
      (∑ n ∈ Finset.range k, credit169 m fault lag src dst v Q (T+n)) ≤
      loss169 m v Q T + ∑ n ∈ Finset.range k, (fault (T+n) ∩ Q).card := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Finset.sum_range_succ,Finset.sum_range_succ,← Nat.add_assoc T k 1]
      have e := count169 m fault lag src dst v Q init law (T+k)
      omega
  intro i hi
  by_contra h
  have pos : 0 < loss169 m v Q (T+N) := Finset.card_pos.mpr ⟨i,Finset.mem_filter.mpr ⟨hi,h⟩⟩
  have e := aux N
  omega
#print axioms recover169

end Delay
end
end KUOS.Architecture.DependentOriginationEtaV169
