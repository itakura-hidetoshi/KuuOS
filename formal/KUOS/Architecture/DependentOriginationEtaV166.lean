import KUOS.Architecture.DependentOriginationEtaV165

/-! Exact peak shapes, test changes, observed words, cost bounds and mobile replicas.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV166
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

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket






inductive Peak166 {i j : ℕ} {x : Br i j} :
    ∀ {y z : Br i j}, Spin161 x y → Spin161 x z → Prop
  | same {y : Br i j} (a : Spin161 x y) : Peak166 a a
  | square {y z v : Br i j} {a : Spin161 x y} {b : Spin161 x z} :
      i + 5 ≤ j → Spin161 y v → Spin161 z v → Peak166 a b
  | long {y z u v : Br i j} {a : Spin161 x y} {b : Spin161 x z} :
      Spin161 y v → Spin161 z u → Spin161 u v → Peak166 a b
  | flip {y z : Br i j} {a : Spin161 x y} {b : Spin161 x z} :
      Peak166 a b → Peak166 b a
#print axioms Peak166

theorem lift166 {x y z : Br i j} {a : Spin161 x y} {b : Spin161 x z}
    (p : Peak166 a b) (F : Br i j → Br k l)
    (g : ∀ {u v}, Spin161 u v → Spin161 (F u) (F v))
    (grow : j-i ≤ l-k) : Peak166 (g a) (g b) := by
  induction p with
  | same => exact .same _
  | square h u v => exact .square (by omega) (g u) (g v)
  | long u v w => exact .long (g u) (g v) (g w)
  | flip _ ih => exact .flip ih
#print axioms lift166

theorem overlap166 (a : Br i j) (b : Br j k) (c : Br k l) {z : Br i l}
    (s : Spin161 (.fork (.fork a b) c) z) : Peak166 (.top a b c) s := by
  have hc' := span158 c
  cases s with
  | top => exact .same _
  | right _ t =>
    have p := width165 t
    have q := span158 a
    have u := span158 b
    exact .square (by omega) (.right a (.right b t)) (.top _ _ _)
  | left t _ =>
    cases t with
    | top d e _ =>
      exact .long (.top d e (.fork b c)) (.top d (.fork e b) c) (.right d (.top e b c))
    | left u _ =>
      have p := width165 u
      have q := span158 b
      exact .square (by omega) (.left u _) (.top _ _ _)
    | right _ u =>
      have p := width165 u
      have q := span158 a
      exact .square (by omega) (.right _ (.left u _)) (.top _ _ _)
#print axioms overlap166

theorem classify166 {x y z : Br i j} (a : Spin161 x y) (b : Spin161 x z) :
    Peak166 a b := by
  induction a with
  | top u v w => exact overlap166 u v w b
  | left u c ih =>
    cases b with
    | top a b _ => exact .flip (overlap166 a b c (.left u c))
    | left v _ =>
      have t := span158 c
      exact lift166 (ih v) (fun x => .fork x c) (fun s => .left s c) (by omega)
    | right _ v =>
      have p := width165 u
      have q := width165 v
      exact .square (by omega) (.right _ v) (.left u _)
  | right c u ih =>
    cases b with
    | top a b _ => exact .flip (overlap166 a b _ (.right _ u))
    | left v _ =>
      have p := width165 u
      have q := width165 v
      exact .square (by omega) (.left v _) (.right _ u)
    | right _ v =>
      have t := span158 c
      exact lift166 (ih v) (fun x => .fork c x) (fun s => .right c s) (by omega)
#print axioms classify166

def square166 (h : i ≤ j) :=
  ∀ {x y z v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
    (u : Spin161 y v) (w : Spin161 z v), i+5 ≤ j →
    spin161 hc f h a ≪≫ spin161 hc f h u = spin161 hc f h b ≪≫ spin161 hc f h w
#print axioms square166

def pentagon166 (h : i ≤ j) :=
  ∀ {x y z u v : Br i j} (a : Spin161 x y) (b : Spin161 x z)
    (s : Spin161 y v) (t : Spin161 z u) (w : Spin161 u v),
    spin161 hc f h a ≪≫ spin161 hc f h s =
      spin161 hc f h b ≪≫ spin161 hc f h t ≪≫ spin161 hc f h w
#print axioms pentagon166

theorem exact166 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔ square166 hc f h ∧ pentagon166 hc f h := by
  constructor
  · intro d
    have edge {x y : Br i j} (s : Spin161 x y) :
        Route160 (move161 hc f h) x y (spin161 hc f h s) := .atom ⟨s,rfl⟩
    exact ⟨fun a b u w _ => d _ _ _ _ (.cat (edge a) (edge u)) (.cat (edge b) (edge w)),
      fun a b s t w => d _ _ _ _ (.cat (edge a) (edge s))
        (.cat (edge b) (.cat (edge t) (edge w)))⟩
  · rintro ⟨sq,pt⟩
    apply (loops160 _).mpr
    apply rotations162 hc f h r
    rintro x y z _ _ ⟨a,rfl⟩ ⟨b,rfl⟩
    have peak := classify166 a b
    induction peak with
    | same s =>
      have e : (spin161 hc f h s).symm ≪≫ spin161 hc f h s = Iso.refl _ := by
        apply Iso.ext
        simp
      rw [e]
      exact .idle _
    | @square y z v a b len u w =>
      exact cell162 _ _ (lower162 hc f h a (.one u)) (lower162 hc f h b (.one w))
        (congrArg Iso.hom (sq a b u w len))
    | @long y z u v a b s t w =>
      exact cell162 _ _ (lower162 hc f h a (.one s)) (lower162 hc f h b (.two t w))
        (congrArg Iso.hom (pt a b s t w))
    | flip _ ih => exact .back ih
#print axioms exact166

theorem four166 (h : i ≤ j) (r : Br i j) (small : j ≤ i+4) :
    independent163 hc f h ↔ pentagon166 hc f h := by
  rw [exact166 hc f h r]
  exact ⟨And.right,fun p => ⟨fun _ _ _ _ t => (by omega),p⟩⟩
#print axioms four166

theorem site166 (h : i ≤ j) (r : Br i j) (small : j ≤ i + 4) (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (pentagon166 hc f h ↔ (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p)) ∧
    (pentagon166 hc f h → ∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  obtain ⟨a,b,c,d,e,t⟩ := site164 hc f h r F
  have u := (four166 hc f h r small).symm.trans (oneRoot164 hc f h r).symm
  exact ⟨a,b,c,d,e,u.trans t,fun p => (composition165 hc f h r (u.mp p)).2.1⟩
#print axioms site166

end Sites

section HomTests
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  {T U V : D}
abbrev View166 (T : D) := Tower159 (B := fun n => T ⟶ X n) (transition161 X d T)
#print axioms View166

def pullObj166 (a : U ⟶ T) (P : View166 X d T) : View166 X d U where
  obj n := a ≫ P.obj n
  glue n := Bicategory.whiskerLeftIso a (P.glue n) ≪≫ (α_ a (P.obj (n+1)) (d n)).symm
#print axioms pullObj166

def pull166 (a : U ⟶ T) : View166 X d T ⥤ View166 X d U where
  obj := pullObj166 X d a
  map {P Q} m := ⟨fun n => a ◁ m.val n,by
    intro n
    change (a ◁ m.val n) ≫ (a ◁ (Q.glue n).hom) ≫ (α_ a (Q.obj (n+1)) (d n)).inv =
      ((a ◁ (P.glue n).hom) ≫ (α_ a (P.obj (n+1)) (d n)).inv) ≫ (a ◁ m.val (n+1)) ▷ d n
    have h : m.val n ≫ (Q.glue n).hom = (P.glue n).hom ≫ m.val (n+1) ▷ d n := m.property n
    rw [← Category.assoc,← Bicategory.whiskerLeft_comp,h,Bicategory.whiskerLeft_comp,
      Category.assoc,Bicategory.associator_inv_naturality_middle,Category.assoc]⟩
  map_id P := by
    apply Subtype.ext
    funext n
    exact Bicategory.whiskerLeft_id a (P.obj n)
  map_comp m n := by
    apply Subtype.ext
    funext k
    exact Bicategory.whiskerLeft_comp a (m.val k) (n.val k)
#print axioms pull166

def pullCell166 {a b : U ⟶ T} (e : a ⟶ b) : pull166 X d a ⟶ pull166 X d b where
  app P := ⟨fun n => e ▷ P.obj n,by
    intro n
    change e ▷ P.obj n ≫ (b ◁ (P.glue n).hom) ≫ (α_ b (P.obj (n+1)) (d n)).inv =
      ((a ◁ (P.glue n).hom) ≫ (α_ a (P.obj (n+1)) (d n)).inv) ≫ e ▷ P.obj (n+1) ▷ d n
    rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,Category.assoc]
    exact congrArg (fun z => (a ◁ (P.glue n).hom) ≫ z)
      (Bicategory.associator_inv_naturality_left e (P.obj (n+1)) (d n))⟩
  naturality := by
    intro P Q m
    apply Subtype.ext
    funext n
    exact Bicategory.whisker_exchange e (m.val n)
#print axioms pullCell166

theorem vertical166 {a b c : U ⟶ T} (e : a ⟶ b) (g : b ⟶ c) :
    pullCell166 X d (e ≫ g) = pullCell166 X d e ≫ pullCell166 X d g := by
  apply NatTrans.ext
  funext P
  apply Subtype.ext
  funext n
  exact Bicategory.comp_whiskerRight e g (P.obj n)
#print axioms vertical166

def comp166 (a : U ⟶ T) (b : V ⟶ U) :
    pull166 X d (b ≫ a) ⟶ pull166 X d a ⋙ pull166 X d b where
  app P := ⟨fun n => (α_ b a (P.obj n)).hom,by
    intro n
    change (α_ b a (P.obj n)).hom ≫
        (b ◁ ((a ◁ (P.glue n).hom) ≫ (α_ a (P.obj (n+1)) (d n)).inv)) ≫
          (α_ b (a ≫ P.obj (n+1)) (d n)).inv =
      (((b ≫ a) ◁ (P.glue n).hom) ≫ (α_ (b ≫ a) (P.obj (n+1)) (d n)).inv) ≫
        (α_ b a (P.obj (n+1))).hom ▷ d n
    rw [Bicategory.whiskerLeft_comp,Category.assoc,← Category.assoc,
      ← Bicategory.associator_naturality_right,Category.assoc,Category.assoc]
    exact congrArg (fun z => ((b ≫ a) ◁ (P.glue n).hom) ≫ z)
      (Bicategory.pentagon_hom_inv_inv_inv_hom b a (P.obj (n+1)) (d n))⟩
  naturality := by
    intro P Q m
    apply Subtype.ext
    funext n
    exact Bicategory.associator_naturality_right b a (m.val n)
#print axioms comp166

theorem invert166 (a : U ⟶ T) (b : V ⟶ U) : IsIso (comp166 X d a b) := by
  haveI : ∀ P, IsIso ((comp166 X d a b).app P) := by
    intro P
    let e := (comp166 X d a b).app P
    let t (n : ℕ) := (α_ b a (P.obj n))
    have eq (n : ℕ) : e.val n = (t n).hom := rfl
    refine ⟨⟨⟨fun n => (t n).inv,?_⟩,?_,?_⟩⟩
    · intro n
      apply (cancel_epi (t n).hom).mp
      rw [Iso.hom_inv_id_assoc,← Category.assoc,← eq n,e.property,eq (n+1),
        Category.assoc,← Functor.map_comp,Iso.hom_inv_id,(transition161 X d V n).map_id,Category.comp_id]
    · apply Subtype.ext
      funext n
      exact (t n).hom_inv_id
    · apply Subtype.ext
      funext n
      exact (t n).inv_hom_id
  exact NatIso.isIso_of_isIso_app _
#print axioms invert166

end HomTests

section Streams
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

def channel166 (w : ℕ → Bool) (n : ℕ) : Option Bool :=
  SelectedV7131Out i.val.1 i.val.2
    ((List.ofFn (fun k : Fin (n+1) => w k.val)).drop n)
#print axioms channel166

theorem symbol166 (w : ℕ → Bool) (n : ℕ) : channel166 i w n = some (w n) := by
  rw [channel166,selectedV7131Detect _ _ i.property.2.2,List.head?_drop]
  rw [List.getElem?_eq_getElem (by simp),List.getElem_ofFn]
#print axioms symbol166

def code166 (w : ℕ → Bool) : ℕ → Bool := fun n => (channel166 i w n).getD false
#print axioms code166

theorem faithful166 (w : ℕ → Bool) : code166 i w = w := by
  funext n
  simp [code166,symbol166]
#print axioms faithful166

theorem continuous166 : Continuous (code166 i) := by
  have e : code166 i = id := funext (faithful166 i)
  rw [e]
  exact continuous_id
#print axioms continuous166

theorem graph166 :
    IsCompact (Set.range (code166 i)) ∧
    IsClosed {p : (ℕ → Bool) × (ℕ → Bool) |
      ∀ n, channel166 i p.1 (n+1) = channel166 i p.2 n} := by
  refine ⟨isCompact_range (continuous166 i),?_⟩
  have e : {p : (ℕ → Bool) × (ℕ → Bool) |
      ∀ n, channel166 i p.1 (n+1) = channel166 i p.2 n} =
      {p | (fun n => p.1 (n+1)) = p.2} := by
    ext p
    simp [symbol166,funext_iff]
  rw [e]
  exact isClosed_eq (continuous_pi (fun n => (continuous_apply (n+1)).comp continuous_fst))
    continuous_snd
#print axioms graph166

end Streams

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Space₅" => SelectedV675Space

open scoped Classical

theorem five166 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧ Continuous (code166 i) ∧
      (∀ w, code166 i w = w) ∧ IsCompact (Set.range (code166 i)) ∧
      IsClosed {p : (ℕ → Bool) × (ℕ → Bool) |
        ∀ n, channel166 i p.1 (n+1) = channel166 i p.2 n} := by
  obtain ⟨X,i,h,_,_⟩ := genuineJoint f
  exact ⟨X,i,h,continuous166 i,faithful166 i,graph166 i⟩
#print axioms five166

end Native

section Learning
variable {I : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (seed : Finset I)

theorem twice166 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n) (N : ℕ) :
    total165 wire (online165 pool wire seed) N ≤ seed.card + 2 * total165 wire V N := by
  let U := online165 pool wire seed
  have step (n : ℕ) : charge165 (wire n) (U n) (U (n+1)) + 2*(V n).card ≤
      (U n).card + 2 * charge165 (wire n) (V n) (V (n+1)) ∧
      charge165 (wire n) (U n) (U (n+1)) + (U (n+1)).card + 2*(V n).card ≤
      (U n).card + 2 * charge165 (wire n) (V n) (V (n+1)) + 2*(V (n+1)).card := by
    have k : charge165 (wire n) (U n) (U (n+1)) ≤ charge165 (wire n) (U n) (V (n+1)) :=
      (choice165 (pool n) (wire n) (U n) ⟨_,ok n⟩).2 _ (ok n)
    have l : (V (n+1) \ U n).card ≤ (V (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    simp only [balance165] at k ⊢
    constructor <;> omega
  have aux (n : ℕ) : total165 wire U n + (U n).card ≤
      seed.card + 2 * total165 wire V n + 2*(V n).card := by
    induction n with
    | zero => simp [total165,U,online165]
    | succ n ih =>
      have e := (step n).2
      unfold total165 at ih ⊢
      rw [Finset.sum_range_succ,Finset.sum_range_succ]
      omega
  change total165 wire U N ≤ _
  cases N with
  | zero => simp [total165]
  | succ n =>
    have e := (step n).1
    have b := aux n
    unfold total165 at b ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ]
    omega
#print axioms twice166

end Learning

section Arbitrary
variable {M : Type} (pool : ℕ → Finset M) (cost : ℕ → M → M → ℕ) (prior : M → M → ℕ)

def forecast166 : ℕ → M → M → ℕ
  | 0 => prior
  | n+1 => cost n
#print axioms forecast166

def learn166 (seed : M) : ℕ → M
  | 0 => seed
  | n+1 => by
    classical
    exact if h : (pool n).Nonempty then
      Classical.choose (Finset.exists_min_image _ (forecast166 cost prior n (learn166 seed n)) h)
    else learn166 seed n
#print axioms learn166

theorem regret166 (seed : M) (V : ℕ → M) (ok : ∀ n, V (n+1) ∈ pool n)
    (err drift : ℕ → ℕ)
    (change : ∀ n x y, y ∈ pool n → Nat.dist (cost n x y) (forecast166 cost prior n x y) ≤ err n)
    (state : ∀ n x z y, y ∈ pool n → cost n x y ≤ cost n z y + drift n) (N : ℕ) :
    let U := learn166 pool cost prior seed
    (∀ n, U (n+1) ∈ pool n) ∧
    (∑ n ∈ Finset.range N, cost n (U n) (U (n+1))) ≤
      ∑ n ∈ Finset.range N, (cost n (V n) (V (n+1)) + 2 * err n + drift n) := by
  classical
  intro U
  have choose (n : ℕ) : U (n+1) ∈ pool n ∧ ∀ y ∈ pool n,
      forecast166 cost prior n (U n) (U (n+1)) ≤ forecast166 cost prior n (U n) y := by
    have h : (pool n).Nonempty := ⟨_,ok n⟩
    dsimp only [U]
    rw [learn166,dif_pos h]
    exact Classical.choose_spec (Finset.exists_min_image _ _ h)
  refine ⟨fun n => (choose n).1,Finset.sum_le_sum ?_⟩
  intro n _
  have a := change n (U n) _ (choose n).1
  have b := change n (U n) _ (ok n)
  have c := (choose n).2 _ (ok n)
  have d := state n (U n) (V n) _ (ok n)
  unfold Nat.dist at a b
  omega
#print axioms regret166

end Arbitrary

section Loss
variable {I V : Type} [DecidableEq I]
  (m : I → Option V) (ev : ℕ → Finset I × I × I) (v : V)
theorem loss166 (init : ∀ i w, m i = some w → w = v) (t : ℕ) :
    (∀ i, run161 m ev (t+1) i ≠ some v) ↔
    ∀ i, run161 m ev t i = some v → i ∈ (ev t).1 := by
  have e := not_congr (surviveCrash161 m ev v init t)
  push Not at e
  exact e.trans ⟨fun h i u => Classical.byContradiction (fun n => h i n u),
    fun h i n u => n (h i u)⟩
#print axioms loss166

end Loss

section Mobile
variable {I V : Type} [DecidableEq I] [DecidableEq V]
  (m : I → Option V) (ev : ℕ → Finset I × I × I) (v : V) (goal : ℕ → Finset I)

def missing166 (t : ℕ) := (goal t).filter (fun i => run161 m ev t i ≠ some v)
#print axioms missing166

def need166 (t : ℕ) := (goal (t+1)).filter (fun i =>
  crash161 (run161 m ev t) (ev t).1 i ≠ some v)
#print axioms need166

def schedule166 := ∀ t, (need166 m ev v goal t).Nonempty →
  (ev t).2.1 ∉ (ev t).1 ∧ run161 m ev t (ev t).2.1 = some v ∧
    (ev t).2.2 ∈ need166 m ev v goal t
#print axioms schedule166

theorem repair166 (init : ∀ i w, m i = some w → w = v)
    (sched : schedule166 m ev v goal) (t : ℕ) :
    missing166 m ev v goal (t+1) = (need166 m ev v goal t).erase (ev t).2.2 := by
  have keep (i : I) (h : i ≠ (ev t).2.2) :
      run161 m ev (t+1) i = crash161 (run161 m ev t) (ev t).1 i := by
    rw [run161,send161]
    split
    · rfl
    · exact Function.update_of_ne h _ _
  ext i
  by_cases b : i = (ev t).2.2
  · subst i
    have hit (h : (ev t).2.2 ∈ goal (t+1)) : run161 m ev (t+1) (ev t).2.2 = some v := by
      by_cases e : (need166 m ev v goal t).Nonempty
      · obtain ⟨alive,src,_⟩ := sched t e
        simp [run161,send161,crash161,alive,src]
      · have safe : crash161 (run161 m ev t) (ev t).1 (ev t).2.2 = some v := by
          by_contra ne
          exact e ⟨_,Finset.mem_filter.mpr ⟨h,ne⟩⟩
        rw [run161,send161]
        split
        · exact safe
        · rename_i w hw
          rw [Function.update_self]
          unfold crash161 at hw
          split at hw
          · contradiction
          · exact congrArg some (integrity161 m ev v init t _ _ hw)
    simp only [missing166,Finset.mem_filter,Finset.mem_erase,ne_eq,not_true_eq_false,false_and,
      iff_false]
    exact fun e => e.2 (hit e.1)
  · simp [missing166,need166,b,keep i b]
#print axioms repair166

theorem mobile166 (init : ∀ i w, m i = some w → w = v)
    (sched : schedule166 m ev v goal) (t : ℕ) :
    (missing166 m ev v goal (t+1)).card + 1 ≤
      (missing166 m ev v goal t).card + (goal (t+1) \ goal t).card +
        ((ev t).1 ∩ goal (t+1)).card ∨ missing166 m ev v goal (t+1) = ∅ := by
  have sub : need166 m ev v goal t ⊆
      (missing166 m ev v goal t ∪ (goal (t+1) \ goal t)) ∪ ((ev t).1 ∩ goal (t+1)) := by
    intro i hi
    obtain ⟨h,b⟩ := Finset.mem_filter.mp hi
    by_cases l : i ∈ (ev t).1
    · exact Finset.mem_union_right _ (Finset.mem_inter.mpr ⟨l,h⟩)
    apply Finset.mem_union_left
    by_cases u : i ∈ goal t
    · exact Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨u,by simpa [crash161,l] using b⟩)
    · exact Finset.mem_union_right _ (Finset.mem_sdiff.mpr ⟨h,u⟩)
  rw [repair166 m ev v goal init sched]
  by_cases a : (need166 m ev v goal t).Nonempty
  · left
    have c := (Finset.card_le_card sub).trans (Finset.card_union_le _ _)
    have d := Finset.card_union_le (missing166 m ev v goal t) (goal (t+1) \ goal t)
    have e := Finset.card_pos.mpr a
    rw [Finset.card_erase_of_mem (sched t a).2.2]
    omega
  · right
    rw [Finset.not_nonempty_iff_eq_empty.mp a]
    simp
#print axioms mobile166

theorem settle166 (init : ∀ i w, m i = some w → w = v)
    (sched : schedule166 m ev v goal) (T : ℕ)
    (stable : ∀ t ≥ T, goal (t+1) ⊆ goal t)
    (safe : ∀ t ≥ T, (ev t).1 ∩ goal (t+1) = ∅) :
    ∀ t ≥ T + (missing166 m ev v goal T).card, ∀ i ∈ goal t, run161 m ev t i = some v := by
  have aux (t : ℕ) (ht : T ≤ t) :
      (missing166 m ev v goal t).card ≤ (missing166 m ev v goal T).card - (t-T) := by
    induction t,ht using Nat.le_induction with
    | base => simp
    | succ t h ih =>
      have e := mobile166 m ev v goal init sched t
      rw [Finset.sdiff_eq_empty_iff_subset.mpr (stable t h),safe t h,Finset.card_empty] at e
      rcases e with e|e
      · omega
      · simp [e]
  intro t ht i hi
  by_contra bad
  have pos := Finset.card_pos.mpr (show (missing166 m ev v goal t).Nonempty from
    ⟨i,Finset.mem_filter.mpr ⟨hi,bad⟩⟩)
  have u := aux t (by omega)
  omega
#print axioms settle166

end Mobile
end
end KUOS.Architecture.DependentOriginationEtaV166
