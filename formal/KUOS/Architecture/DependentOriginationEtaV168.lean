import KUOS.Architecture.DependentOriginationEtaV167

/-! Raw rotation tests, thin limits, compatible decoding, competitive decisions and persistent repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV168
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

section Transport
variable {D : Type u} [Bicategory.{w,v} D] {A B C E F G I J : D}
  {a : A ⟶ B} {b : C ⟶ E} {c : F ⟶ G} {p q r : I ⟶ J}

def normalize168 (s : Link a p) (t : Link b q) (x : Link a b) : p ≅ q :=
  realizeLink (linkChain (unshift s) (linkChain x t))
#print axioms normalize168

theorem chain168 (s : Link a p) (t : Link b q) (u : Link c r)
    (x : Link a b) (y : Link b c) :
    normalize168 s t x ≪≫ normalize168 t u y = normalize168 s u (linkChain x y) := by
  obtain ⟨⟨h⟩,⟨k⟩,l⟩ := s
  cases h
  cases k
  obtain ⟨⟨h⟩,⟨k⟩,m⟩ := t
  cases h
  cases k
  obtain ⟨⟨h⟩,⟨k⟩,n⟩ := u
  cases h
  cases k
  obtain ⟨⟨_⟩,⟨_⟩,d⟩ := x
  obtain ⟨⟨_⟩,⟨_⟩,e⟩ := y
  change (l.symm ≪≫ d ≪≫ m) ≪≫ m.symm ≪≫ e ≪≫ n = l.symm ≪≫ (d ≪≫ e) ≪≫ n
  apply Iso.ext
  simp
#print axioms chain168

theorem inject168 (s : Link a p) (t : Link b q) : Function.Injective (normalize168 s t) := by
  obtain ⟨⟨h⟩,⟨k⟩,l⟩ := s
  cases h
  cases k
  obtain ⟨⟨h⟩,⟨k⟩,m⟩ := t
  cases h
  cases k
  rintro ⟨⟨_⟩,⟨_⟩,d⟩ ⟨⟨_⟩,⟨_⟩,e⟩ eq
  change l.symm ≪≫ d ≪≫ m = l.symm ≪≫ e ≪≫ m at eq
  have he : d = e := by
    apply Iso.ext
    have ht := congrArg Iso.hom eq
    simpa using ht
  cases he
  rfl
#print axioms inject168

theorem exchange168 {f g : A ⟶ B} {h k : B ⟶ C} (x : f ≅ g) (y : h ≅ k) :
    linkChain (linkPair (fixed x) (keep h)) (linkPair (keep g) (fixed y)) =
    linkChain (linkPair (keep f) (fixed y)) (linkPair (fixed x) (keep k)) := by
  have eq :
      (Bicategory.whiskerRightIso x h ≪≫ Bicategory.whiskerLeftIso g (Iso.refl h)) ≪≫
        (Bicategory.whiskerRightIso (Iso.refl g) h ≪≫ Bicategory.whiskerLeftIso g y) =
      (Bicategory.whiskerRightIso (Iso.refl f) h ≪≫ Bicategory.whiskerLeftIso f y) ≪≫
        (Bicategory.whiskerRightIso x k ≪≫ Bicategory.whiskerLeftIso g (Iso.refl k)) := by
    apply Iso.ext
    simpa using (Bicategory.whisker_exchange x.hom y.hom).symm
  exact congrArg fixed eq
#print axioms exchange168

end Transport

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket

theorem rawSquare168 (h : i ≤ j) {x y z v : Br i j}
    (a : Spin161 x y) (b : Spin161 x z) (c : Spin161 y v) (d : Spin161 z v) :
    (spin161 hc f h a ≪≫ spin161 hc f h c = spin161 hc f h b ≪≫ spin161 hc f h d) ↔
    linkChain (spinLink161 hc f a) (spinLink161 hc f c) =
      linkChain (spinLink161 hc f b) (spinLink161 hc f d) := by
  let s := fun x : Br i j => shift159 hc f x h
  change (normalize168 (s x) (s y) (spinLink161 hc f a) ≪≫
    normalize168 (s y) (s v) (spinLink161 hc f c) =
    normalize168 (s x) (s z) (spinLink161 hc f b) ≪≫
    normalize168 (s z) (s v) (spinLink161 hc f d)) ↔ _
  rw [chain168,chain168,(inject168 (s x) (s v)).eq_iff]
#print axioms rawSquare168

theorem rawPentagon168 (h : i ≤ j) {x y z u v : Br i j}
    (a : Spin161 x y) (b : Spin161 x z) (c : Spin161 y v) (d : Spin161 z u) (e : Spin161 u v) :
    (spin161 hc f h a ≪≫ spin161 hc f h c =
      spin161 hc f h b ≪≫ spin161 hc f h d ≪≫ spin161 hc f h e) ↔
    linkChain (spinLink161 hc f a) (spinLink161 hc f c) =
      linkChain (spinLink161 hc f b) (linkChain (spinLink161 hc f d) (spinLink161 hc f e)) := by
  let s := fun x : Br i j => shift159 hc f x h
  change (normalize168 (s x) (s y) (spinLink161 hc f a) ≪≫
    normalize168 (s y) (s v) (spinLink161 hc f c) =
    normalize168 (s x) (s z) (spinLink161 hc f b) ≪≫
    normalize168 (s z) (s u) (spinLink161 hc f d) ≪≫
    normalize168 (s u) (s v) (spinLink161 hc f e)) ↔ _
  rw [chain168,chain168,chain168,(inject168 (s x) (s v)).eq_iff]
#print axioms rawPentagon168

def rawLocal168 (i j : ℕ) :=
  (∀ {l m n o k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     (a : Br l m) (b : Br m n) (c : Br n o) (d : Br o k),
     linkChain (spinLink161 hc f (g (.top (.fork a b) c d))) (spinLink161 hc f (g (.top a b (.fork c d)))) =
     linkChain (spinLink161 hc f (g (.left (.top a b c) d))) (linkChain (spinLink161 hc f (g (.top a (.fork b c) d))) (spinLink161 hc f (g (.right a (.top b c d)))))) ∧
  (∀ {l m k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     {a a' : Br l m} {b b' : Br m k} (u : Spin161 a a') (v : Spin161 b b'),
     linkChain (spinLink161 hc f (g (.left u b))) (spinLink161 hc f (g (.right a' v))) =
     linkChain (spinLink161 hc f (g (.right a v))) (spinLink161 hc f (g (.left u b')))) ∧
  (∀ {l m n k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     {a a' : Br l m} (b : Br m n) (c : Br n k) (u : Spin161 a a'),
     linkChain (spinLink161 hc f (g (.top a b c))) (spinLink161 hc f (g (.left u (.fork b c)))) =
     linkChain (spinLink161 hc f (g (.left (.left u b) c))) (spinLink161 hc f (g (.top a' b c)))) ∧
  (∀ {l m n k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     (a : Br l m) {b b' : Br m n} (c : Br n k) (u : Spin161 b b'),
     linkChain (spinLink161 hc f (g (.top a b c))) (spinLink161 hc f (g (.right a (.left u c)))) =
     linkChain (spinLink161 hc f (g (.left (.right a u) c))) (spinLink161 hc f (g (.top a b' c)))) ∧
  (∀ {l m n k : ℕ} (F : Br l k → Br i j)
     (g : ∀ {x y}, Spin161 x y → Spin161 (F x) (F y))
     (a : Br l m) (b : Br m n) {c c' : Br n k} (u : Spin161 c c'),
     linkChain (spinLink161 hc f (g (.top a b c))) (spinLink161 hc f (g (.right a (.right b u)))) =
     linkChain (spinLink161 hc f (g (.right (.fork a b) u))) (spinLink161 hc f (g (.top a b c'))))
#print axioms rawLocal168

theorem reduction168 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔ rawLocal168 hc f i j := by
  rw [criterion167 hc f h r]
  simp only [local167,rawLocal168,rawPentagon168 hc f h,rawSquare168 hc f h]
#print axioms reduction168

theorem site168 (h : i ≤ j) (r : Br i j) (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (rawLocal168 hc f i j ↔ (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p)) ∧
    (rawLocal168 hc f i j → ∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  obtain ⟨a,b,c,d,e,t⟩ := site164 hc f h r F
  have u := (reduction168 hc f h r).symm.trans (oneRoot164 hc f h r).symm
  exact ⟨a,b,c,d,e,u.trans t,fun p => (composition165 hc f h r (u.mp p)).2.1⟩
#print axioms site168

end Sites

section ThinLimit
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  [∀ a b : D, Subsingleton (a ⟶ b)]
  [∀ (a b : D) (f g : a ⟶ b), Subsingleton (f ⟶ g)]

def cone168 {L : D} (legs : ∀ n, L ⟶ X n) : View166 X d L where
  obj := legs
  glue _ := eqToIso (Subsingleton.elim _ _)
#print axioms cone168

theorem meet168 (L : D) (legs : ∀ n, L ⟶ X n) :
    (∀ T, (cone167 X d (cone168 X d legs) T).IsEquivalence) ↔
    ∀ T : D, (∀ n, T ⟶ X n) → Nonempty (T ⟶ L) := by
  rw [represent167]
  constructor
  · intro e T a
    obtain ⟨b,_⟩ := (e T).1 (cone168 X d a)
    exact ⟨b⟩
  · intro e T
    have unique (P Q : View166 X d T) (a b : P ⟶ Q) : a = b := by
      apply Subtype.ext
      funext n
      exact Subsingleton.elim _ _
    have arr (P Q : View166 X d T) : P ⟶ Q :=
      ⟨fun n => eqToHom (Subsingleton.elim _ _),fun _ => Subsingleton.elim _ _⟩
    constructor
    · intro Q
      obtain ⟨b⟩ := e T Q.obj
      exact ⟨b,⟨⟨arr _ _,arr _ _,unique _ _ _ _,unique _ _ _ _⟩⟩⟩
    · intro a b
      exact ⟨fun _ _ _ => Subsingleton.elim _ _,fun _ =>
        ⟨eqToHom (Subsingleton.elim _ _),unique _ _ _ _⟩⟩
#print axioms meet168

end ThinLimit

section Decode
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

abbrev paths168 (A : ℕ → Type) (R : ∀ n, A n → A (n+1) → Prop) :=
  {s : ∀ n, A n // ∀ n, R n (s n) (s (n+1))}
#print axioms paths168

theorem retract168 (A : ℕ → Type) [∀ n, Finite (A n)] [∀ n, TopologicalSpace (A n)]
    (R : ∀ n, A n → A (n+1) → Prop) (seed : paths168 A R) :
    ∃ D : (ℕ → Bool) → paths168 A R, Continuous (fun w => (D w).val) ∧
      Function.Surjective (D ∘ code166 i) := by
  classical
  let U (n : ℕ) := {x : A n // ∃ s : paths168 A R, s.val n = x}
  letI : ∀ n, Finite (U n) := fun n => Finite.of_injective (fun a : U n => a.val) Subtype.val_injective
  letI : ∀ n, Nonempty (U n) := fun n => ⟨⟨seed.val n,seed,rfl⟩⟩
  letI : ∀ n, TopologicalSpace (U n) := fun _ => ⊥
  haveI : ∀ n, DiscreteTopology (U n) := fun _ => ⟨rfl⟩
  have next (n : ℕ) (x : U n) : ∃ y : U (n+1), R n x.val y.val := by
    obtain ⟨s,h⟩ := x.property
    rw [← h]
    exact ⟨⟨s.val (n+1),s,rfl⟩,s.property n⟩
  let fixStep (n : ℕ) (z : U n × U (n+1)) :=
    if R n z.1.val z.2.val then z.2 else (next n z.1).choose
  obtain ⟨readWord,cont,onto⟩ := decode167 i U
  let seq (w : ℕ → Bool) : ∀ n, U n :=
    Nat.rec (motive := U) (readWord w 0) (fun n x => fixStep n (x,readWord w (n+1)))
  have correct (w : ℕ → Bool) (n : ℕ) : R n (seq w n).val (seq w (n+1)).val := by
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
    obtain ⟨w,hw⟩ := onto target
    change readWord (code166 i w) = target at hw
    have eq (n : ℕ) : seq (code166 i w) n = target n := by
      induction n with
      | zero => exact congrFun hw 0
      | succ n ih =>
        change fixStep n (seq (code166 i w) n,readWord (code166 i w) (n+1)) = _
        rw [ih,hw]
        exact if_pos (s.property n)
    refine ⟨w,Subtype.ext ?_⟩
    funext n
    exact congrArg (fun x : U n => x.val) (eq n)
#print axioms retract168

variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

abbrev Edge168 (n : ℕ) := Σ a : Local161 H p q n, Σ b : Local161 H p q (n+1), Extend161 H p q a b
#print axioms Edge168

def match168 (n : ℕ) (x : Edge168 H p q n) (y : Edge168 H p q (n+1)) := x.2.1 = y.1
#print axioms match168

theorem fill168 [∀ n, Fintype (B n)] [∀ n, ∀ a b : B n, Fintype (a ⟶ b)]
    [∀ n, TopologicalSpace (Edge168 H p q n)] :
    (∃ D : (ℕ → Bool) → paths168 (Edge168 H p q) (match168 H p q),
      Continuous (fun w => (D w).val) ∧ Function.Surjective (D ∘ code166 i)) ↔
      ∀ n, SelectedV7133Fill (p.val n) (q.val n) := by
  constructor
  · rintro ⟨D,_⟩ n
    let a := ((D (fun _ => false)).val n).1
    exact ⟨a.target,a.a,a.b,a.square⟩
  · intro fill
    letI := localFinite164 H p q
    haveI : ∀ n, Finite (Edge168 H p q n) := by
      intro n
      haveI : ∀ a : Local161 H p q n, ∀ b : Local161 H p q (n+1),
          Finite (Extend161 H p q a b) := by
        intro a b
        apply Finite.of_injective (fun e : Extend161 H p q a b => e.iso.hom)
        rintro ⟨x,_,_⟩ ⟨y,_,_⟩ eq
        have e : x = y := Iso.ext eq
        cases e
        rfl
      unfold Edge168
      infer_instance
    have good : ¬ retainsFork p q := by
      intro e
      obtain ⟨n,bad⟩ := (finiteStage164 H p q (localFinite164 H p q)).mp e
      exact bad (fill n)
    rw [towerCriterion160 H p q,not_not] at good
    obtain ⟨Z,a,b,e⟩ := good
    let s : ∀ n, Local161 H p q n := fun n => ⟨Z.obj n,a.val n,b.val n,e n⟩
    exact retract168 i _ _ ⟨fun n => ⟨s n,s (n+1),Z.glue n,a.property n,b.property n⟩,fun _ => rfl⟩
#print axioms fill168

end Decode

section Online
variable {I : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (seed : Finset I)

def policy168 : ℕ → Finset I
  | 0 => seed
  | n+1 => if h : (pool n).Nonempty then
      (Finset.exists_min_image (pool n) (fun U => 3*U.card + wire n U) h).choose else seed
#print axioms policy168

theorem ratio168 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n) (N : ℕ) :
    let U := policy168 pool wire seed
    U (N+1) ∈ pool N ∧
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N := by
  intro U
  have opt (n : ℕ) : U (n+1) ∈ pool n ∧
      3*(U (n+1)).card + wire n (U (n+1)) ≤ 3*(V (n+1)).card + wire n (V (n+1)) := by
    have h : (pool n).Nonempty := ⟨_,ok n⟩
    dsimp only [U]
    rw [policy168,dif_pos h]
    have t := (Finset.exists_min_image (pool n) (fun W => 3*W.card + wire n W) h).choose_spec
    exact ⟨t.1,t.2 _ (ok n)⟩
  refine ⟨(opt N).1,?_⟩
  induction N with
  | zero => simp [total165,U,policy168]
  | succ n ih =>
    have a := (opt n).2
    have b : (U (n+1) \ U n).card ≤ (U (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    have c := Finset.card_inter_add_card_sdiff (V (n+1)) (V n)
    have d : (V (n+1) ∩ V n).card ≤ (V n).card := Finset.card_le_card Finset.inter_subset_right
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ,balance165,balance165]
    omega
#print axioms ratio168

theorem lower168 {S : Type} (start : S) (act : ℕ → S → Finset (Finset ℕ) → Finset ℕ × S)
    (legal : ∀ n s (P : Finset (Finset ℕ)), P.Nonempty → (act n s P).1 ∈ P) (p q K : ℕ) (small : 2*p < 3*q) :
    ∃ (P : ℕ → Finset (Finset ℕ)) (s : ℕ → S) (U V : ℕ → Finset ℕ) (N : ℕ),
      s 0 = start ∧ U 0 = ∅ ∧ V 0 = ∅ ∧
      (∀ n, (U (n+1), s (n+1)) = act n (s n) (P n) ∧ U (n+1) ∈ P n ∧ V (n+1) ∈ P n) ∧
      p * total165 (fun _ _ => 0) V N + K < q * total165 (fun _ _ => 0) U N := by
  classical
  let N := K + q + 1
  let space := (Finset.range (N+2)).image (fun i => ({i} : Finset ℕ))
  have size : space.card = N+2 := by
    unfold space
    rw [Finset.card_image_of_injective _ (by intro a b e; simpa using e),Finset.card_range]
  let run : ℕ → Finset ℕ × S := Nat.rec (∅,start)
    (fun n z => act n z.2 (space.erase z.1))
  let U (n : ℕ) := (run n).1
  let P (n : ℕ) := space.erase (U n)
  have hit (n : ℕ) : U (n+1) ∈ P n := by
    apply legal n (run n).2 (P n)
    apply Finset.card_pos.mp
    unfold P
    by_cases h : U n ∈ space
    · rw [Finset.card_erase_of_mem h]; omega
    · rw [Finset.erase_eq_of_notMem h]; omega
  have singleton (n : ℕ) : ∃ a, U (n+1) = {a} := by
    obtain ⟨a,_,e⟩ := Finset.mem_image.mp (Finset.mem_erase.mp (hit n)).2
    exact ⟨a,e.symm⟩
  have costs (n : ℕ) : total165 (fun _ _ => 0) U (n+1) = 3*n+2 := by
    induction n with
    | zero =>
      obtain ⟨a,e⟩ := singleton 0
      have z : U 0 = ∅ := rfl
      simp [total165,balance165,z,e]
    | succ n ih =>
      obtain ⟨a,e⟩ := singleton n
      obtain ⟨b,f⟩ := singleton (n+1)
      have ne := (Finset.mem_erase.mp (hit (n+1))).1
      rw [e,f] at ne
      have ba : b ≠ a := by simpa using ne
      unfold total165 at ih ⊢
      rw [Finset.sum_range_succ,ih,balance165,e,f]
      have sub : ({b} : Finset ℕ) \ {a} = {b} := by
        ext x
        simp only [Finset.mem_sdiff,Finset.mem_singleton]
        exact ⟨And.left,fun h => ⟨h,by rw [h]; exact ba⟩⟩
      rw [sub,Finset.card_singleton,Finset.card_singleton]
      simp only [Nat.add_zero]
      omega
  let seen := (Finset.range N).image U
  have fresh : ¬ space ⊆ seen := by
    intro h
    have e := Finset.card_le_card h
    have b : seen.card ≤ N := le_trans Finset.card_image_le (by rw [Finset.card_range])
    omega
  obtain ⟨B,hB,unseen⟩ := Finset.not_subset.mp fresh
  let V (n : ℕ) := if n = 0 then ∅ else if n ≤ N then B else U n
  refine ⟨P,fun n => (run n).2,U,V,N,rfl,rfl,by simp [V],fun n => ⟨rfl,hit n,?_⟩,?_⟩
  · by_cases le : n+1 ≤ N
    · have ne : B ≠ U n := fun e => unseen (Finset.mem_image.mpr ⟨n,Finset.mem_range.mpr le,e.symm⟩)
      simpa [V,le] using (show B ∈ P n from Finset.mem_erase.mpr ⟨ne,hB⟩)
    · simpa [V,le] using hit n
  · obtain ⟨a,_,e⟩ := Finset.mem_image.mp hB
    have costV : total165 (fun _ _ => 0) V N = 2*N := by
      unfold total165
      trans ∑ _n ∈ Finset.range N, (2 : ℕ)
      · apply Finset.sum_congr rfl
        intro n hn
        have l := Finset.mem_range.mp hn
        have l' : n+1 ≤ N := l
        by_cases z : n = 0
        · simp [balance165,V,z,show 1 ≤ N by omega,← e]
        · simp [balance165,V,z,l',l.le,← e]
      · simp [mul_comm]
    have u : total165 (fun _ _ => 0) U N = 3*(K+q)+2 := costs (K+q)
    rw [costV,u]
    have aux := Nat.mul_le_mul_right N small
    dsimp only [N] at aux ⊢
    nlinarith
#print axioms lower168

theorem regret168 {M : Type} (pool : ℕ → Finset M) (cost : ℕ → M → M → ℕ)
    (prior : M → M → ℕ) (seed : M) (V : ℕ → M) (ok : ∀ n, V (n+1) ∈ pool n)
    (err drift : ℕ → ℕ)
    (change : ∀ n x y, y ∈ pool n → Nat.dist (cost n x y) (forecast166 cost prior n x y) ≤ err n)
    (state : ∀ n x z y, y ∈ pool n → cost n x y ≤ cost n z y + drift n)
    (budget : ∀ k : ℕ, ∃ T, ∀ N ≥ T, k * (∑ n ∈ Finset.range N, (2 * err n + drift n)) ≤ N) :
    let U := learn166 pool cost prior seed
    ∀ k : ℕ, ∃ T, ∀ N ≥ T,
      k * ((∑ n ∈ Finset.range N, cost n (U n) (U (n+1))) -
        ∑ n ∈ Finset.range N, cost n (V n) (V (n+1))) ≤ N := by
  intro U k
  obtain ⟨T,hT⟩ := budget k
  refine ⟨T,fun N hN => le_trans (Nat.mul_le_mul_left k ?_) (hT N hN)⟩
  have h := (regret166 pool cost prior seed V ok err drift change state N).2
  simp only [add_assoc,Finset.sum_add_distrib] at h
  rw [Finset.sum_add_distrib]
  dsimp only [U]
  omega
#print axioms regret168

end Online

end

section Recovery
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV166
variable {I V : Type}

def scan168 (fallback : I) (test : I → Bool) : List I → I
  | [] => fallback
  | x :: xs => if test x then x else scan168 fallback test xs
#print axioms scan168

theorem found168 (fallback : I) (test : I → Bool) (l : List I)
    (ok : ∃ i ∈ l, test i = true) :
    scan168 fallback test l ∈ l ∧ test (scan168 fallback test l) = true := by
  induction l with
  | nil => simp at ok
  | cons x xs ih =>
    by_cases h : test x = true
    · simp [scan168,h]
    · obtain ⟨i,hi,e⟩ := ok
      have t := ih ⟨i,(List.mem_cons.mp hi).resolve_left (fun a => h (a ▸ e)),e⟩
      rw [scan168,if_neg h]
      exact ⟨List.mem_cons_of_mem _ t.1,t.2⟩
#print axioms found168

variable [DecidableEq I] [DecidableEq V] (base : I) (v : V)
  (roster : ℕ → List I) (fault : ℕ → Finset I) (goal : List I)

def action168 (t : ℕ) (s : I → Option V) : Finset I × I × I :=
  let after := fun i => if i ∈ fault t then none else s i
  (fault t, scan168 base (fun i => decide (after i = some v)) (roster t),
    scan168 base (fun i => decide (after i ≠ some v)) goal)
#print axioms action168

variable (m : I → Option V)

def state168 : ℕ → I → Option V
  | 0 => m
  | t+1 =>
    let s := state168 t
    let e := action168 base v roster fault goal t s
    let after := fun i => if i ∈ e.1 then none else s i
    fun i => match after e.2.1 with
      | none => after i
      | some w => Function.update after e.2.2 (some w) i
#print axioms state168

def events168 (t : ℕ) := action168 base v roster fault goal t
  (state168 base v roster fault goal m t)
#print axioms events168

theorem replay168 (t : ℕ) :
    run161 m (events168 base v roster fault goal m) t =
      state168 base v roster fault goal m t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [run161,ih,state168]
    rfl
#print axioms replay168

theorem scheduled168
    (live : ∀ t, ∃ i ∈ roster t,
      crash161 (state168 base v roster fault goal m t) (fault t) i = some v) :
    schedule166 m (events168 base v roster fault goal m) v (fun _ => goal.toFinset) := by
  intro t h
  let s := state168 base v roster fault goal m t
  let after := crash161 s (fault t)
  obtain ⟨i,hi,e⟩ := live t
  have src := (found168 base (fun j => decide (after j = some v)) (roster t)
    ⟨i,hi,decide_eq_true e⟩).2
  unfold need166 at h ⊢
  rw [replay168] at h ⊢
  obtain ⟨j,hj⟩ := h
  obtain ⟨hj,bad⟩ := Finset.mem_filter.mp hj
  have dst := found168 base (fun k => decide (after k ≠ some v)) goal
    ⟨j,List.mem_toFinset.mp hj,decide_eq_true bad⟩
  have hit := of_decide_eq_true src
  have done : scan168 base (fun k => decide (after k ≠ some v)) goal ∈
      goal.toFinset.filter (fun k => after k ≠ some v) :=
    Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr dst.1,of_decide_eq_true dst.2⟩
  unfold after at hit
  rw [crash161] at hit
  split at hit
  · contradiction
  · rename_i alive
    exact ⟨alive,hit,done⟩
#print axioms scheduled168

theorem persistent168
    (init : ∀ i w, m i = some w → w = v)
    (live : ∀ t, ∃ i ∈ roster t,
      crash161 (state168 base v roster fault goal m t) (fault t) i = some v)
    (rate : ∀ t, (fault t ∩ goal.toFinset).card ≤ 1)
    (T : ℕ) (slack : goal.toFinset.card ≤
      ((Finset.range T).filter (fun t => fault t ∩ goal.toFinset = ∅)).card) :
    ∀ t ≥ T, ∀ i ∈ goal, state168 base v roster fault goal m t i = some v := by
  let ev := events168 base v roster fault goal m
  let Q := fun _ : ℕ => goal.toFinset
  let miss := missing166 m ev v Q
  let quiet (t : ℕ) := (Finset.range t).filter (fun n => fault n ∩ goal.toFinset = ∅)
  have bound (t : ℕ) : (miss t).card ≤ goal.toFinset.card - (quiet t).card := by
    induction t with
    | zero => exact le_trans (Finset.card_filter_le _ _) (by simp [Q,quiet])
    | succ t ih =>
      have e := mobile166 m ev v Q init (scheduled168 base v roster fault goal m live) t
      change (miss (t+1)).card + 1 ≤ (miss t).card +
        (goal.toFinset \ goal.toFinset).card + (fault t ∩ goal.toFinset).card ∨ miss (t+1) = ∅ at e
      rw [Finset.sdiff_self,Finset.card_empty] at e
      rcases e with e|e
      · have a := rate t
        unfold quiet at ih ⊢
        rw [Finset.range_add_one,Finset.filter_insert]
        split
        · rename_i h
          rw [h,Finset.card_empty] at e
          rw [Finset.card_insert_of_notMem (by simp)]
          omega
        · omega
      · simp [e]
  intro t ht i hi
  have sub : quiet T ⊆ quiet t := Finset.filter_subset_filter _ (Finset.range_mono ht)
  have eq := le_trans slack (Finset.card_le_card sub)
  have empty := bound t
  rw [Nat.sub_eq_zero_of_le eq] at empty
  rw [← replay168]
  by_contra bad
  have pos := Finset.card_pos.mpr (show (miss t).Nonempty from
    ⟨i,Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr hi,bad⟩⟩)
  omega
#print axioms persistent168

end Recovery
end KUOS.Architecture.DependentOriginationEtaV168
