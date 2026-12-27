import KUOS.Architecture.DependentOriginationEtaV166

/-! Contextual rotations, cone tests, decoding, online lower bounds and local repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV167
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

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket

def local167 (h : i ≤ j) :=
  (∀ {l m n o k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     (a : Br l m) (b : Br m n) (c : Br n o) (d : Br o k),
     spin161 hc f h (g (.top (.fork a b) c d)) ≪≫
       spin161 hc f h (g (.top a b (.fork c d))) =
     spin161 hc f h (g (.left (.top a b c) d)) ≪≫
       spin161 hc f h (g (.top a (.fork b c) d)) ≪≫
       spin161 hc f h (g (.right a (.top b c d)))) ∧
  (∀ {l m k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     {a a' : Br l m} {b b' : Br m k} (u : Spin161 a a') (v : Spin161 b b'),
     spin161 hc f h (g (.left u b)) ≪≫
       spin161 hc f h (g (.right a' v)) =
     spin161 hc f h (g (.right a v)) ≪≫
       spin161 hc f h (g (.left u b'))) ∧
  (∀ {l m n k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     {a a' : Br l m} (b : Br m n) (c : Br n k) (u : Spin161 a a'),
     spin161 hc f h (g (.top a b c)) ≪≫
       spin161 hc f h (g (.left u (.fork b c))) =
     spin161 hc f h (g (.left (.left u b) c)) ≪≫
       spin161 hc f h (g (.top a' b c))) ∧
  (∀ {l m n k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     (a : Br l m) {b b' : Br m n} (c : Br n k) (u : Spin161 b b'),
     spin161 hc f h (g (.top a b c)) ≪≫
       spin161 hc f h (g (.right a (.left u c))) =
     spin161 hc f h (g (.left (.right a u) c)) ≪≫
       spin161 hc f h (g (.top a b' c))) ∧
  (∀ {l m n k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     (a : Br l m) (b : Br m n) {c c' : Br n k} (u : Spin161 c c'),
     spin161 hc f h (g (.top a b c)) ≪≫
       spin161 hc f h (g (.right a (.right b u))) =
     spin161 hc f h (g (.right (.fork a b) u)) ≪≫
       spin161 hc f h (g (.top a b c')))
#print axioms local167

def join167 (h : i ≤ j) {x y z : Br i j} (a : Spin161 x y) (b : Spin161 x z) :=
  Route160 (below162 (move161 hc f h) weight162 (weight162 x)) y z
    ((spin161 hc f h a).symm ≪≫ spin161 hc f h b)
#print axioms join167

theorem joinSquare167 (h : i ≤ j) {x y z v : Br i j} {a : Spin161 x y} {b : Spin161 x z}
    {u : Spin161 y v} {w : Spin161 z v}
    (e : spin161 hc f h a ≪≫ spin161 hc f h u = spin161 hc f h b ≪≫ spin161 hc f h w) :
    join167 hc f h a b :=
  cell162 _ _ (lower162 hc f h a (.one u)) (lower162 hc f h b (.one w)) (congrArg Iso.hom e)
#print axioms joinSquare167

theorem joinLong167 (h : i ≤ j) {x y z u v : Br i j} {a : Spin161 x y} {b : Spin161 x z}
    {s : Spin161 y v} {t : Spin161 z u} {w : Spin161 u v}
    (e : spin161 hc f h a ≪≫ spin161 hc f h s =
      spin161 hc f h b ≪≫ spin161 hc f h t ≪≫ spin161 hc f h w) :
    join167 hc f h a b :=
  cell162 _ _ (lower162 hc f h a (.one s)) (lower162 hc f h b (.two t w)) (congrArg Iso.hom e)
#print axioms joinLong167

theorem top167 (h : i ≤ j) (p : local167 hc f h) {m n : ℕ}
    (F : Br k l → Br i j) (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
    (a : Br k m) (b : Br m n) (c : Br n l) {z : Br k l}
    (s : Spin161 (.fork (.fork a b) c) z) : join167 hc f h (g (.top a b c)) (g s) := by
  obtain ⟨pent,_,first,middle,last⟩ := p
  unfold join167
  cases s with
  | top =>
    let e := spin161 hc f h (g (.top a b c))
    have eq : e.symm ≪≫ e = Iso.refl _ := by apply Iso.ext; simp
    rw [eq]
    exact .idle _
  | right _ t =>
    exact joinSquare167 hc f h (last F g a b t)
  | left t _ =>
    cases t with
    | top d e _ =>
      exact joinLong167 hc f h (pent F g d e b c)
    | left u _ =>
      exact joinSquare167 hc f h (first F g b c u)
    | right _ u =>
      exact joinSquare167 hc f h (middle F g _ c u)
#print axioms top167

theorem descend167 (h : i ≤ j) (p : local167 hc f h) {x y z : Br k l}
    (a : Spin161 x y) (b : Spin161 x z) (F : Br k l → Br i j)
    (g : ∀ {u v}, Spin161 u v → Spin161 (F u) (F v)) :
    join167 hc f h (g a) (g b) := by
  induction a with
  | top u v w => exact top167 hc f h p F g u v w b
  | left u c ih =>
    cases b with
    | top a b _ => exact .back (top167 hc f h p F g a b c (.left u c))
    | left v _ => exact ih v (fun x => F (.fork x c)) (fun s => g (.left s c))
    | right _ v =>
      exact joinSquare167 hc f h (p.2.1 F g u v)
  | right c u ih =>
    cases b with
    | top a b _ => exact .back (top167 hc f h p F g a b _ (.right _ u))
    | left v _ =>
      exact .back (joinSquare167 hc f h (p.2.1 F g v u))
    | right _ v => exact ih v (fun x => F (.fork c x)) (fun s => g (.right c s))
#print axioms descend167

theorem criterion167 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔ local167 hc f h := by
  constructor
  · intro d
    have edge {x y : Br i j} (s : Spin161 x y) :
        Route160 (move161 hc f h) x y (spin161 hc f h s) := .atom ⟨s,rfl⟩
    refine ⟨?_,?_,?_,?_,?_⟩
    · intros
      exact d _ _ _ _ (.cat (edge _) (edge _)) (.cat (edge _) (.cat (edge _) (edge _)))
    all_goals
      intros
      exact d _ _ _ _ (.cat (edge _) (edge _)) (.cat (edge _) (edge _))
  · intro p
    apply (loops160 _).mpr
    apply rotations162 hc f h r
    rintro x y z _ _ ⟨a,rfl⟩ ⟨b,rfl⟩
    exact descend167 hc f h p a b id (fun s => s)
#print axioms criterion167

theorem site167 (h : i ≤ j) (r : Br i j) (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (local167 hc f h ↔ (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p)) ∧
    (local167 hc f h → ∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  obtain ⟨a,b,c,d,e,t⟩ := site164 hc f h r F
  have u := (criterion167 hc f h r).symm.trans (oneRoot164 hc f h r).symm
  exact ⟨a,b,c,d,e,u.trans t,fun p => (composition165 hc f h r (u.mp p)).2.1⟩
#print axioms site167

end Sites

section HomTests
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  {T U V W L : D}

def unit167 (T : D) : pull166 X d (𝟙 T) ⟶ 𝟭 (View166 X d T) where
  app P := ⟨fun n => (λ_ (P.obj n)).hom,by
    intro n
    change (λ_ (P.obj n)).hom ≫ (P.glue n).hom =
      ((𝟙 T ◁ (P.glue n).hom) ≫ (α_ (𝟙 T) (P.obj (n+1)) (d n)).inv) ≫
        (λ_ (P.obj (n+1))).hom ▷ d n
    rw [Category.assoc,← Bicategory.leftUnitor_comp]
    exact (Bicategory.leftUnitor_naturality (P.glue n).hom).symm⟩
  naturality := by
    intro P Q m
    apply Subtype.ext
    funext n
    exact Bicategory.leftUnitor_naturality (m.val n)
#print axioms unit167

theorem invertUnit167 (T : D) : IsIso (unit167 X d T) := by
  haveI : ∀ P, IsIso ((unit167 X d T).app P) := by
    intro P
    let e := (unit167 X d T).app P
    let t (n : ℕ) := (λ_ (P.obj n))
    have eq (n : ℕ) : e.val n = (t n).hom := rfl
    refine ⟨⟨⟨fun n => (t n).inv,?_⟩,?_,?_⟩⟩
    · intro n
      apply (cancel_epi (t n).hom).mp
      rw [Iso.hom_inv_id_assoc,← Category.assoc,← eq n,e.property,eq (n+1),
        Category.assoc,← Functor.map_comp,Iso.hom_inv_id,(transition161 X d T n).map_id,Category.comp_id]
    · apply Subtype.ext
      funext n
      exact (t n).hom_inv_id
    · apply Subtype.ext
      funext n
      exact (t n).inv_hom_id
  exact NatIso.isIso_of_isIso_app _
#print axioms invertUnit167

theorem pentagon167 (a : U ⟶ T) (b : V ⟶ U) (c : W ⟶ V) (P : View166 X d T) :
    (pullCell166 X d (α_ c b a).hom).app P ≫ (comp166 X d (b ≫ a) c).app P ≫
      (pull166 X d c).map ((comp166 X d a b).app P) =
    (comp166 X d a (c ≫ b)).app P ≫ (comp166 X d b c).app ((pull166 X d a).obj P) := by
  apply Subtype.ext
  funext n
  exact Bicategory.pentagon c b a (P.obj n)
#print axioms pentagon167

theorem triangle167 (a : U ⟶ T) (P : View166 X d T) :
    (comp166 X d (𝟙 T) a).app P ≫ (pull166 X d a).map ((unit167 X d T).app P) =
      (pullCell166 X d (ρ_ a).hom).app P := by
  apply Subtype.ext
  funext n
  exact Bicategory.triangle a (P.obj n)
#print axioms triangle167

theorem left167 (a : U ⟶ T) (P : View166 X d T) :
    (comp166 X d a (𝟙 U)).app P ≫ (unit167 X d U).app ((pull166 X d a).obj P) =
      (pullCell166 X d (λ_ a).hom).app P := by
  apply Subtype.ext
  funext n
  exact (Bicategory.leftUnitor_whiskerRight a (P.obj n)).symm
#print axioms left167

def cone167 (P : View166 X d L) (T : D) : (T ⟶ L) ⥤ View166 X d T where
  obj a := (pull166 X d a).obj P
  map e := (pullCell166 X d e).app P
  map_id a := by
    apply Subtype.ext
    funext n
    exact Bicategory.id_whiskerRight a (P.obj n)
  map_comp e g := by rw [vertical166]; rfl
#print axioms cone167

theorem represent167 (P : View166 X d L) :
    (∀ T, (cone167 X d P T).IsEquivalence) ↔
    ∀ T, (∀ Q : View166 X d T, ∃ a : T ⟶ L, Nonempty ((pull166 X d a).obj P ≅ Q)) ∧
      ∀ a b : T ⟶ L, Function.Bijective (fun e : a ⟶ b => (pullCell166 X d e).app P) := by
  constructor
  · intro h T
    let F := cone167 X d P T
    letI : F.IsEquivalence := h T
    exact ⟨fun Q => ⟨F.objPreimage Q,⟨F.objObjPreimageIso Q⟩⟩,fun a b => ⟨F.map_injective (X := a) (Y := b),F.map_surjective (X := a) (Y := b)⟩⟩
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    exact { faithful := ⟨fun {a b} => (arr a b).1⟩
            full := ⟨fun {a b} => (arr a b).2⟩
            essSurj := ⟨obj⟩ }
#print axioms represent167

end HomTests

section Streams
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem decode167 (A : ℕ → Type) [∀ n, Finite (A n)] [∀ n, Nonempty (A n)]
    [∀ n, TopologicalSpace (A n)] :
    ∃ D : (ℕ → Bool) → ∀ n, A n, Continuous D ∧ Function.Surjective (D ∘ code166 i) := by
  classical
  letI : ∀ n, Fintype (A n) := fun n => Fintype.ofFinite _
  let index (n : ℕ) (x : A n) := Nat.pair n ((Fintype.equivFin (A n)) x).val
  let readBit (n : ℕ) (w : ℕ → Bool) (x : A n) := w (index n x)
  let mark (n : ℕ) (x y : A n) := decide (x = y)
  have inj (n : ℕ) : Function.Injective (mark n) := by
    intro x y e
    have t := congrFun e y
    simpa [mark] using t
  refine ⟨fun w n => Function.invFun (mark n) (readBit n w),?_,?_⟩
  · apply continuous_pi
    intro n
    have cr : Continuous (readBit n) := continuous_pi fun x => continuous_apply (index n x)
    have cd : Continuous (Function.invFun (mark n)) := continuous_of_discreteTopology
    exact cd.comp cr
  · intro y
    let bit (z : ℕ × ℕ) := decide (z.2 = ((Fintype.equivFin (A z.1)) (y z.1)).val)
    let w (k : ℕ) := bit k.unpair
    refine ⟨w,?_⟩
    funext n
    have eq : readBit n w = mark n (y n) := by
      funext x
      unfold readBit w index
      rw [Nat.unpair_pair]
      dsimp only [bit,mark]
      by_cases e : x = y n
      · subst x
        simp
      · have bad : ((Fintype.equivFin (A n)) x).val ≠ ((Fintype.equivFin (A n)) (y n)).val :=
          fun h => e ((Fintype.equivFin (A n)).injective (Fin.ext h))
        simp [bad,Ne.symm e]
    change Function.invFun (mark n) (readBit n (code166 i w)) = y n
    rw [faithful166,eq,Function.leftInverse_invFun (inj n)]
#print axioms decode167

variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

theorem allLocal167 [∀ n, Fintype (B n)] [∀ n, ∀ a b : B n, Fintype (a ⟶ b)]
    [∀ n, TopologicalSpace (Local161 H p q n)] :
    (∃ D : (ℕ → Bool) → ∀ n, Local161 H p q n,
      Continuous D ∧ Function.Surjective (D ∘ code166 i)) ↔
    ∀ n, Nonempty (Local161 H p q n) := by
  constructor
  · rintro ⟨D,_⟩ n
    exact ⟨D (fun _ => false) n⟩
  · intro seed
    letI := seed
    letI := localFinite164 H p q
    exact decode167 i _
#print axioms allLocal167

end Streams

section Costs

theorem sharp167 (p q K : ℕ) (lt : p < 2*q) :
    ∃ (pool : ℕ → Finset (Finset ℕ)) (wire : ℕ → Finset ℕ → ℕ)
      (seed : Finset ℕ) (V : ℕ → Finset ℕ) (N : ℕ),
      (∀ n, V (n+1) ∈ pool n) ∧
      p * total165 wire V N + K + q * seed.card <
        q * total165 wire (online165 pool wire seed) N := by
  classical
  let k := p+1
  let A := Finset.range (2*k)
  let B := Finset.Ico (2*k) (3*k)
  have ca : A.card = 2*k := Finset.card_range _
  have cb : B.card = k := by simp only [B,Nat.card_Ico]; omega
  have ne : B ≠ A := by intro e; rw [e] at cb; omega
  have dis : B \ A = B := by
    ext i
    simp only [A,B,Finset.mem_sdiff,Finset.mem_Ico,Finset.mem_range]
    omega
  let w (U : Finset ℕ) := if U = A then 0 else 1
  let pool := fun _ : ℕ => ({A,B} : Finset (Finset ℕ))
  have aa : charge165 w A A = 4*k := by simp [balance165,w,ca]; omega
  have ab : charge165 w A B = 4*k+1 := by simp [balance165,w,ne,ca,cb,dis]; omega
  have bb : charge165 w B B = 2*k+1 := by simp [balance165,w,ne,cb]; omega
  have stuck : online165 pool (fun _ => w) A = fun _ => A := by
    funext n
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [online165,ih]
      have e := choice165 (pool n) w A ⟨A,by simp [pool]⟩
      have h := e.2 A (by simp [pool])
      rcases Finset.mem_insert.mp e.1 with u|u
      · exact u
      · rw [Finset.mem_singleton.mp u,aa,ab] at h
        omega
  let N := K + q * A.card + 1
  refine ⟨pool,fun _ => w,A,fun _ => B,N,fun _ => by simp [pool],?_⟩
  rw [stuck]
  simp only [total165,aa,bb,Finset.sum_const,Finset.card_range,smul_eq_mul]
  have one : p*(2*k+1)+1 ≤ q*(4*k) := by
    have aux := Nat.mul_le_mul_right (2*k) lt
    dsimp [k] at aux ⊢
    nlinarith
  have e := Nat.mul_le_mul_left N one
  nlinarith [show K + q*A.card < N by omega]
#print axioms sharp167

theorem sublinear167 {M : Type} (pool : ℕ → Finset M) (cost : ℕ → M → M → ℕ)
    (prior : M → M → ℕ) (seed : M) (V : ℕ → M) (ok : ∀ n, V (n+1) ∈ pool n)
    (err drift : ℕ → ℕ)
    (change : ∀ n x y, y ∈ pool n → Nat.dist (cost n x y) (forecast166 cost prior n x y) ≤ err n)
    (state : ∀ n x z y, y ∈ pool n → cost n x y ≤ cost n z y + drift n)
    (L : ℕ) (budget : ∀ N, (∑ n ∈ Finset.range N, (2 * err n + drift n)) ≤ L * Nat.sqrt N)
    (k N : ℕ) (large : (k*L)^2 ≤ N) :
    let U := learn166 pool cost prior seed
    k * ((∑ n ∈ Finset.range N, cost n (U n) (U (n+1))) -
      ∑ n ∈ Finset.range N, cost n (V n) (V (n+1))) ≤ N := by
  intro U
  have h := (regret166 pool cost prior seed V ok err drift change state N).2
  simp only [add_assoc,Finset.sum_add_distrib] at h
  have b := budget N
  rw [Finset.sum_add_distrib] at b
  have lo : k*L ≤ Nat.sqrt N := Nat.le_sqrt.mpr (by simpa [pow_two] using large)
  apply le_trans (b := k * (L * Nat.sqrt N))
  · apply Nat.mul_le_mul_left
    dsimp only [U]
    omega
  rw [← mul_assoc]
  exact le_trans (Nat.mul_le_mul_right _ lo) (Nat.sqrt_le N)
#print axioms sublinear167

end Costs

section Recovery
variable {I V : Type}

def pick167 (base : I) (S : Finset I) := if h : S.Nonempty then h.choose else base
#print axioms pick167

theorem selected167 (base : I) (S : Finset I) (h : S.Nonempty) : pick167 base S ∈ S := by
  rw [pick167,dif_pos h]
  exact h.choose_spec
#print axioms selected167

variable [DecidableEq I] [DecidableEq V] (base : I) (v : V) (roster fault : ℕ → Finset I) (localGoal : Finset I)

def plan167 (t : ℕ) (s : I → Option V) : Finset I × I × I :=
  let after := crash161 s (fault t)
  (fault t, pick167 base ((roster t).filter (fun i => after i = some v)),
    pick167 base (localGoal.filter (fun i => after i ≠ some v)))
#print axioms plan167

def evolve167 (m : I → Option V) : ℕ → I → Option V
  | 0 => m
  | t+1 =>
    let s := evolve167 m t
    let e := plan167 base v roster fault localGoal t s
    send161 (crash161 s e.1) e.2.1 e.2.2
#print axioms evolve167

variable (m : I → Option V)

def trace167 (t : ℕ) := plan167 base v roster fault localGoal t
  (evolve167 base v roster fault localGoal m t)
#print axioms trace167

theorem run167 (t : ℕ) :
    run161 m (trace167 base v roster fault localGoal m) t =
      evolve167 base v roster fault localGoal m t := by
  induction t with
  | zero => rfl
  | succ t ih => rw [run161,ih]; rfl
#print axioms run167

theorem localRepair167 (init : ∀ i w, m i = some w → w = v)
    (live : ∀ t, ∃ i ∈ roster t,
      crash161 (evolve167 base v roster fault localGoal m t) (fault t) i = some v)
    (T : ℕ) (safe : ∀ t ≥ T, fault t ∩ localGoal = ∅) :
    ∀ t ≥ T + (localGoal.filter (fun i =>
      evolve167 base v roster fault localGoal m T i ≠ some v)).card,
      ∀ i ∈ localGoal, evolve167 base v roster fault localGoal m t i = some v := by
  let ev := trace167 base v roster fault localGoal m
  have sched : schedule166 m ev v (fun _ => localGoal) := by
    intro t h
    let s := evolve167 base v roster fault localGoal m t
    let S := (roster t).filter (fun i => crash161 s (fault t) i = some v)
    obtain ⟨i,hi,ok⟩ := live t
    have src := (Finset.mem_filter.mp
      (selected167 base S ⟨i,Finset.mem_filter.mpr ⟨hi,ok⟩⟩)).2
    unfold need166 at h ⊢
    dsimp only [ev] at h ⊢
    rw [run167] at h ⊢
    unfold crash161 at src
    split at src
    · contradiction
    · rename_i alive
      exact ⟨alive,src,selected167 base _ h⟩
  have e := settle166 m ev v (fun _ => localGoal) init sched T (fun _ _ => Finset.Subset.refl _) safe
  unfold missing166 at e
  dsimp only [ev] at e
  simp only [run167] at e
  exact e
#print axioms localRepair167

end Recovery
end
end KUOS.Architecture.DependentOriginationEtaV167
