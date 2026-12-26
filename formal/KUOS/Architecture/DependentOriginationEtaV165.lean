import KUOS.Architecture.DependentOriginationEtaV164

/-! Rotation defects, arbitrary test changes, compact codes and causal recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV165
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

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket





theorem width165 {x y : Br i j} (s : Spin161 x y) : i + 3 ≤ j := by
  induction s with
  | top a b c =>
    have u := span158 a
    have v := span158 b
    have w := span158 c
    omega
  | left _ c ih => have u := span158 c; omega
  | right c _ ih => have u := span158 c; omega
#print axioms width165

theorem short165 (h : i ≤ j) (r : Br i j) (small : j ≤ i + 3) :
    independent163 hc f h := by
  apply (loops160 _).mpr
  apply rotations162 hc f h r
  rintro x y z _ _ ⟨a,rfl⟩ ⟨b,rfl⟩
  cases a with
  | left u c =>
    have m := width165 u
    have n := span158 c
    omega
  | right c u =>
    have m := width165 u
    have n := span158 c
    omega
  | top u v w =>
    cases b with
    | top =>
      have cancel (A B : Br i j) (p : path159 hc f A h ≅ path159 hc f B h) :
          p.symm ≪≫ p = Iso.refl _ := by apply Iso.ext; simp
      rw [cancel]
      exact .idle _
    | left t _ =>
      have m := width165 t
      have n := span158 w
      omega
    | right _ t =>
      have m := width165 t
      have n := span158 u
      have l := span158 v
      omega
#print axioms short165

def route165 (h : i ≤ j) (x y : Br i j) : path159 hc f x h ≅ path159 hc f y h :=
  Classical.choose (reach161 hc f x y h)
#print axioms route165

theorem actual165 (h : i ≤ j) (x y : Br i j) :
    Route160 (move161 hc f h) x y (route165 hc f h x y) :=
  Classical.choose_spec (reach161 hc f x y h)
#print axioms actual165

def defect165 (h : i ≤ j) (r : Br i j) {x y : Br i j} (s : Spin161 x y) :=
  (route165 hc f h x r).symm ≪≫ spin161 hc f h s ≪≫ route165 hc f h y r
#print axioms defect165

theorem elementary165 (h : i ≤ j) (r : Br i j) :
    based164 hc f h r ↔ ∀ (x y : Br i j) (s : Spin161 x y),
      defect165 hc f h r s = Iso.refl _ := by
  constructor
  · intro root x y s
    apply (detect163 hc f h _ _).mp
    apply root
    exact .cat (.back (actual165 hc f h x r))
      (.cat (.atom ⟨s,rfl⟩) (actual165 hc f h y r))
  · intro e
    apply (oneRoot164 hc f h r).mpr
    apply (loops160 _).mpr
    apply (intrinsic161 hc f h r (fun x => route165 hc f h x r)
      (fun x => actual165 hc f h x r)).mpr
    intro x y s
    apply congrArg restrictIso
    have a := congrArg (fun z : path159 hc f r h ≅ path159 hc f r h =>
      (route165 hc f h x r).hom ≫ z.hom) (e x y s)
    apply Iso.ext
    simpa [defect165] using a
#print axioms elementary165

theorem obstruction165 (h : i ≤ j) (r : Br i j) :
    ¬ independent163 hc f h ↔ ∃ (x y : Br i j) (s : Spin161 x y)
      (A : Extensions (J j) E) (b : Index (K i)),
      atGenerator164 hc f h r (defect165 hc f h r s) A b ≠
      atGenerator164 hc f h r (Iso.refl _) A b := by
  rw [← oneRoot164 hc f h r,elementary165 hc f h r]
  push Not
  constructor
  · rintro ⟨x,y,s,u⟩
    refine ⟨x,y,s,?_⟩
    by_contra e
    push Not at e
    apply u
    apply (detect163 hc f h _ _).mp
    intro A b
    exact congrArg Iso.hom (e A b)
  · rintro ⟨x,y,s,A,b,u⟩
    exact ⟨x,y,s,fun z => u (congrArg (fun p => atGenerator164 hc f h r p A b) z)⟩
#print axioms obstruction165

theorem composition165 (h : i ≤ j) (r : Br i j) (root : based164 hc f h r) :
    (∀ x : Br i j, route165 hc f h x x = Iso.refl _) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) ∧
    (∀ (x y : Br i j) (s : Spin161 x y), route165 hc f h x y = spin161 hc f h s) := by
  have d := (oneRoot164 hc f h r).mp root
  exact ⟨fun x => d x x _ _ (actual165 hc f h x x) (.idle _),
    fun x y z => d x z _ _ (.cat (actual165 hc f h x y) (actual165 hc f h y z))
      (actual165 hc f h x z),
    fun x y s => d x y _ _ (actual165 hc f h x y) (.atom ⟨s,rfl⟩)⟩
#print axioms composition165

def outgoing165 (x : Br i j) := Σ y : Br i j, Spin161 x y
#print axioms outgoing165

def normal165 (h : i ≤ j) (r : Br i j) :
    ℕ → ∀ x : Br i j, path159 hc f x h ≅ path159 hc f r h
  | 0, x => route165 hc f h x r
  | n+1, x => by
    classical
    exact if e : Nonempty (outgoing165 x) then
      spin161 hc f h (Classical.choice e).2 ≪≫ normal165 h r n (Classical.choice e).1
    else route165 hc f h x r
#print axioms normal165

theorem walk165 (h : i ≤ j) (r : Br i j) (n : ℕ) (x : Br i j) :
    Route160 (move161 hc f h) x r (normal165 hc f h r n x) := by
  induction n generalizing x with
  | zero => exact actual165 hc f h x r
  | succ n ih =>
    rw [normal165]
    split
    · rename_i e
      exact .cat (.atom ⟨(Classical.choice e).2,rfl⟩) (ih _)
    · exact actual165 hc f h x r
#print axioms walk165

theorem stable165 (h : i ≤ j) (r : Br i j) (n : ℕ) (x : Br i j)
    (enough : weight162 x ≤ n) :
    normal165 hc f h r (n+1) x = normal165 hc f h r n x := by
  classical
  induction n generalizing x with
  | zero =>
    have stop : ¬ Nonempty (outgoing165 x) := by
      rintro ⟨⟨_,s⟩⟩
      have z := decreases162 s
      omega
    simp only [normal165,dif_neg stop]
  | succ n ih =>
    conv => lhs; rw [normal165]
    conv => rhs; rw [normal165]
    split
    · rename_i e
      have z := decreases162 (Classical.choice e).2
      rw [ih (Classical.choice e).1 (by omega)]
    · rfl
#print axioms stable165

theorem branchOnly165 (h : i ≤ j) (r : Br i j) (n : ℕ)
    (enough : ∀ x : Br i j, weight162 x ≤ n) :
    independent163 hc f h ↔
      ∀ (x : Br i j) (a b : outgoing165 x), a ≠ b →
        spin161 hc f h a.2 ≪≫ normal165 hc f h r n a.1 = normal165 hc f h r n x := by
  classical
  constructor
  · intro d x a b _
    exact d _ _ _ _ (.cat (.atom ⟨a.2,rfl⟩) (walk165 hc f h r n a.1))
      (walk165 hc f h r n x)
  · intro compare
    apply (loops160 _).mpr
    apply (intrinsic161 hc f h r (normal165 hc f h r n) (walk165 hc f h r n)).mpr
    intro x y s
    apply congrArg restrictIso
    let a : outgoing165 x := ⟨y,s⟩
    have e : Nonempty (outgoing165 x) := ⟨a⟩
    by_cases ne : a ≠ Classical.choice e
    · exact compare x a (Classical.choice e) ne
    have eq := not_not.mp ne
    change spin161 hc f h a.2 ≪≫ normal165 hc f h r n a.1 = _
    rw [eq,← stable165 hc f h r n x (enough x),normal165,dif_pos e]
#print axioms branchOnly165

theorem branchBound165 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔ ∀ (x : Br i j) (a b : outgoing165 x), a ≠ b →
      spin161 hc f h a.2 ≪≫ normal165 hc f h r ((j-i)*j) a.1 =
        normal165 hc f h r ((j-i)*j) x := by
  apply branchOnly165
  intro x
  have e := bounded162 x
  omega
#print axioms branchBound165

theorem site165 (h : i ≤ j) (r : Br i j) (small : j ≤ i + 3) (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  obtain ⟨a,b,c,d,e,t⟩ := site164 hc f h r F
  have root := (oneRoot164 hc f h r).mpr (short165 hc f h r small)
  exact ⟨a,b,c,d,e,t.mp root,(composition165 hc f h r root).2.1⟩
#print axioms site165

end Sites

section Tests
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {A C D : Type} [Category.{0} A] [Category.{0} C] [Category.{0} D]

def cell165 {F G : C ⥤ A} (a : F ⟶ G) : pull162 H F ⟶ pull162 H G where
  app P := ⟨fun n => Functor.whiskerRight a (P.arm n),fun n x =>
    (P.glue n).hom.naturality (a.app x)⟩
  naturality := by
    intro P Q b
    apply Subtype.ext
    funext n
    apply NatTrans.ext
    funext x
    exact ((b.val n).naturality (a.app x)).symm
#print axioms cell165

theorem vertical165 {F G L : C ⥤ A} (a : F ⟶ G) (b : G ⟶ L) :
    cell165 H (a ≫ b) = cell165 H a ≫ cell165 H b := by
  apply NatTrans.ext
  funext P
  apply Subtype.ext
  funext n
  apply NatTrans.ext
  funext x
  exact (P.arm n).map_comp (a.app x) (b.app x)
#print axioms vertical165

theorem unit165 (F : C ⥤ A) : cell165 H (𝟙 F) = 𝟙 (pull162 H F) := by
  apply NatTrans.ext
  funext P
  apply Subtype.ext
  funext n
  apply NatTrans.ext
  funext x
  exact (P.arm n).map_id (F.obj x)
#print axioms unit165

def compose165 (F : C ⥤ A) (G : D ⥤ C) :
    pull162 H F ⋙ pull162 H G ≅ pull162 H (G ⋙ F) :=
  NatIso.ofComponents (fun P => Iso.refl ((pull162 H (G ⋙ F)).obj P)) (by
    intro P Q a
    exact (Category.comp_id _).trans (Category.id_comp _).symm)
#print axioms compose165

theorem natural165 {F G : C ⥤ A} (a : F ⟶ G) (P : A ⥤ Tower159 H) :
    (cell165 H a).app ((representing162 H A).functor.obj P) ≫
      (changeTest162 H G).hom.app P =
    (changeTest162 H F).hom.app P ≫
      (representing162 H C).functor.map (Functor.whiskerRight a P) := by
  exact (Category.comp_id _).trans (Category.id_comp _).symm
#print axioms natural165

theorem composite165 (F : C ⥤ A) (G : D ⥤ C) (P : A ⥤ Tower159 H) :
    (compose165 H F G).hom.app ((representing162 H A).functor.obj P) ≫
      (changeTest162 H (G ⋙ F)).hom.app P =
    (pull162 H G).map ((changeTest162 H F).hom.app P) ≫
      (changeTest162 H G).hom.app (F ⋙ P) := by
  apply Subtype.ext
  funext n
  apply NatTrans.ext
  funext x
  rfl
#print axioms composite165

end Tests

section Coding
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {X : Tower159 H} (p q : X ⟶ X)

def coded165 [∀ n, TopologicalSpace (Local161 H p q n)] :=
  ∀ n, (∃ (S : Set (ℕ → Bool)) (_ : IsClosed S) (d : S → Local161 H p q n),
    Continuous d ∧ Function.Surjective d) ∧
    ∃ (a : Local161 H p q n → ℕ → Bool) (b : Local161 H p q (n+1) → ℕ → Bool),
      Continuous a ∧ Continuous b ∧
        ∀ u v, Nonempty (Extend161 H p q u v) ↔ ∀ k, a u k = b v k
#print axioms coded165

theorem codedStage165 [∀ n, TopologicalSpace (Local161 H p q n)] (c : coded165 H p q) :
    retainsFork p q ↔ ∃ n, ¬ SelectedV7133Fill (p.val n) (q.val n) := by
  have localCompact (n : ℕ) : CompactSpace (Local161 H p q n) := by
    obtain ⟨S,h,d,hd,sur⟩ := (c n).1
    letI : CompactSpace S := isCompact_iff_compactSpace.mp h.isCompact
    exact ⟨by
      have t := isCompact_range hd
      rwa [Set.range_eq_univ.mpr sur] at t⟩
  letI : ∀ n, CompactSpace (Local161 H p q n) := localCompact
  apply compactStage164 H p q
  intro n
  obtain ⟨a,b,ha,hb,e⟩ := (c n).2
  have same : {z : Local161 H p q n × Local161 H p q (n+1) |
      Nonempty (Extend161 H p q z.1 z.2)} = {z | a z.1 = b z.2} := by
    ext z
    exact (e _ _).trans funext_iff.symm
  rw [same]
  exact isClosed_eq (ha.comp continuous_fst) (hb.comp continuous_snd)
#print axioms codedStage165

end Coding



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

theorem five165 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      ∀ (B : ℕ → Type) [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
        (O : ∀ n, Space₅ f f ⥤ B n) (e : ∀ n, O n ≅ O (n+1) ⋙ H n)
        [∀ n, TopologicalSpace (Local161 H ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2) n)],
        coded165 H ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2) →
        (retainsFork ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2) ↔
          ∃ n, ¬ SelectedV7133Fill ((O n).map i.val.1) ((O n).map i.val.2)) := by
  obtain ⟨X,i,h,_,_⟩ := genuineJoint f
  refine ⟨X,i,h,?_⟩
  intro B _ H O e _ c
  exact codedStage165 H ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2)
    c
#print axioms five165

end Native

section Online
variable {I : Type} [DecidableEq I]

def charge165 (wire : Finset I → ℕ) (old U : Finset I) :=
  price164 old 2 1 2 U + wire U
#print axioms charge165

theorem balance165 (wire : Finset I → ℕ) (old U : Finset I) :
    charge165 wire old U = old.card + U.card + (U \ old).card + wire U := by
  have l := Finset.card_inter_add_card_sdiff old U
  have r := Finset.card_inter_add_card_sdiff U old
  rw [Finset.inter_comm U old] at r
  unfold charge165 price164
  omega
#print axioms balance165

def choose165 (pool : Finset (Finset I)) (wire : Finset I → ℕ) (old : Finset I) :=
  if h : pool.Nonempty then Classical.choose (Finset.exists_min_image pool (charge165 wire old) h)
  else ∅
#print axioms choose165

theorem choice165 (pool : Finset (Finset I)) (wire : Finset I → ℕ) (old : Finset I)
    (h : pool.Nonempty) : choose165 pool wire old ∈ pool ∧
      ∀ U ∈ pool, charge165 wire old (choose165 pool wire old) ≤ charge165 wire old U := by
  rw [choose165,dif_pos h]
  exact Classical.choose_spec (Finset.exists_min_image pool (charge165 wire old) h)
#print axioms choice165

variable (pool : ℕ → Finset (Finset I)) (wire : ℕ → Finset I → ℕ) (seed : Finset I)

def online165 : ℕ → Finset I
  | 0 => seed
  | n+1 => choose165 (pool n) (wire n) (online165 n)
#print axioms online165

def total165 (W : ℕ → Finset I) (N : ℕ) :=
  ∑ n ∈ Finset.range N, charge165 (wire n) (W n) (W (n+1))
#print axioms total165

theorem competitive165 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n) (N : ℕ) :
    total165 wire (online165 pool wire seed) N + (online165 pool wire seed N).card ≤
      seed.card + 4 * total165 wire V N := by
  induction N with
  | zero => simp [total165,online165]
  | succ n ih =>
    let U := online165 pool wire seed
    have k : charge165 (wire n) (U n) (U (n+1)) ≤ charge165 (wire n) (U n) (V (n+1)) :=
      (choice165 (pool n) (wire n) (U n) ⟨_,ok n⟩).2 _ (ok n)
    have l : (V (n+1) \ U n).card ≤ (V (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    have t : charge165 (wire n) (U n) (U (n+1)) + (U (n+1)).card ≤
        (U n).card + 4 * charge165 (wire n) (V n) (V (n+1)) := by
      simp only [balance165] at k ⊢
      omega
    change total165 wire U n + (U n).card ≤ _ at ih
    change total165 wire U (n+1) + (U (n+1)).card ≤ _
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ]
    omega
#print axioms competitive165

theorem onlineRestore165 (live : ℕ → I → Finset ℕ) (S : ℕ → Finset I) (N cap : ℕ → ℕ)
    (ok : ∀ n, ∃ U ∈ minima (live n) (S n) (N n), U.card ≤ cap n)
    (n : ℕ) (U : ℕ → Finset I)
    (run : U = online165 (fun k => plans164 (live k) (S k) (N k) (cap k)) wire seed) :
    (U (n+1)).card ≤ cap n ∧
    ∀ {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
      (i : SelectedV7133Fork G) (x y : List Bool), x.length ≤ N n → y.length ≤ N n →
        snapshot (live n) (U (n+1)) i x = snapshot (live n) (U (n+1)) i y → x = y := by
  have h : U (n+1) ∈ plans164 (live n) (S n) (N n) (cap n) := by
    rw [run,online165]
    exact (choice165 _ _ _ ((plan164 _ _ _ _).mpr (ok n))).1
  obtain ⟨good,b⟩ := Finset.mem_filter.mp h
  refine ⟨b,?_⟩
  intro C _ X G i
  exact (windowCriterion _ _ _ i).mp ((planExists _ _ _).mpr (Finset.mem_filter.mp good).2)
#print axioms onlineRestore165

end Online

section Retry
variable {I : Type} [DecidableEq I] (Q : Finset I) (lost : Finset ℕ) (pick : ℕ → I)

def queue165 : ℕ → Finset I
  | 0 => Q
  | t+1 => if t ∈ lost then queue165 t else (queue165 t).erase (pick t)
#print axioms queue165

def remaining165 (t : ℕ) := (lost.filter (fun k => t ≤ k)).card
#print axioms remaining165

theorem quiet165 (t : ℕ) (e : queue165 Q lost pick t = ∅) :
    ∀ u ≥ t, queue165 Q lost pick u = ∅ := by
  intro u hu
  induction u,hu using Nat.le_induction with
  | base => exact e
  | succ u _ ih => simp [queue165,ih]
#print axioms quiet165

theorem spend165 (t : ℕ) :
    remaining165 lost (t+1) ≤ remaining165 lost t ∧
    (t ∈ lost → remaining165 lost (t+1) < remaining165 lost t) := by
  have sub : lost.filter (fun k => t+1 ≤ k) ⊆ lost.filter (fun k => t ≤ k) := by
    intro k hk
    obtain ⟨a,b⟩ := Finset.mem_filter.mp hk
    exact Finset.mem_filter.mpr ⟨a,by omega⟩
  refine ⟨Finset.card_le_card sub,fun e => Finset.card_lt_card ⟨sub,?_⟩⟩
  intro rev
  have x := Finset.mem_filter.mp (rev (Finset.mem_filter.mpr ⟨e,le_rfl⟩))
  exact Nat.not_succ_le_self t x.2
#print axioms spend165

theorem finish165 (select : ∀ t, queue165 Q lost pick t ≠ ∅ → pick t ∈ queue165 Q lost pick t) :
    ∀ u ≥ Q.card + lost.card, queue165 Q lost pick u = ∅ := by
  have step (t : ℕ) (ne : queue165 Q lost pick t ≠ ∅) :
      (queue165 Q lost pick (t+1)).card + 1 ≤
      (queue165 Q lost pick t).card + (remaining165 lost t - remaining165 lost (t+1)) := by
    rw [queue165]
    split
    · rename_i h
      have e := (spend165 lost t).2 h
      omega
    · have e := select t ne
      have pos := Finset.card_pos.mpr (show (queue165 Q lost pick t).Nonempty from ⟨_,e⟩)
      rw [Finset.card_erase_of_mem e]
      omega
  have b := bounded164 (queue165 Q lost pick) (remaining165 lost) 1 (by decide)
    Q.card lost.card (by exact le_rfl) (Finset.card_filter_le _ _) step
    (fun t => (spend165 lost t).1) (quiet165 Q lost pick)
  simpa using b
#print axioms finish165

theorem acknowledged165 (i : I) (hi : i ∈ Q) (t : ℕ) (done : i ∉ queue165 Q lost pick t) :
    ∃ k < t, k ∉ lost ∧ pick k = i := by
  induction t with
  | zero => exact (done hi).elim
  | succ t ih =>
    by_cases h : i ∈ queue165 Q lost pick t
    · refine ⟨t,by omega,?_⟩
      rw [queue165] at done
      split at done
      · exact (done h).elim
      · rename_i e
        exact ⟨e,Classical.byContradiction fun bad => done (Finset.mem_erase.mpr ⟨Ne.symm bad,h⟩)⟩
    · obtain ⟨k,b,e⟩ := ih h
      exact ⟨k,by omega,e⟩
#print axioms acknowledged165

theorem delivered165 {V : Type} (m : I → Option V) (events : ℕ → Finset I × I × I)
    (v : V) (src : I) (init : ∀ i w, m i = some w → w = v)
    (seed : m src = some v) (alive : ∀ t, src ∉ (events t).1)
    (select : ∀ t, queue165 Q lost pick t ≠ ∅ → pick t ∈ queue165 Q lost pick t)
    (send : ∀ t, t ∉ lost → queue165 Q lost pick t ≠ ∅ →
      (events t).2 = (src,pick t))
    (safe : ∀ i ∈ Q, ∀ t, i ∉ (events t).1) :
    ∀ u ≥ Q.card + lost.card, queue165 Q lost pick u = ∅ ∧
      ∀ i ∈ Q, run161 m events u i = some v := by
  intro u hu
  have done := finish165 Q lost pick select u hu
  refine ⟨done,?_⟩
  intro i hi
  have ex : ∃ t, i ∉ queue165 Q lost pick t := ⟨u,by simp [done]⟩
  let n := Nat.find ex
  have hn : i ∉ queue165 Q lost pick n := Nat.find_spec ex
  have le : n ≤ u := Nat.find_min' ex (by simp [done])
  obtain ⟨k,hk,a,b⟩ := acknowledged165 Q lost pick i hi n hn
  have ne : queue165 Q lost pick k ≠ ∅ := by
    intro e
    have z : n ≤ k := Nat.find_min' ex (by simp [e])
    omega
  have s := protected164 m events v src init 0 seed (fun t _ => alive t) k (Nat.zero_le k)
  have hit : run161 m events (k+1) i = some v := by
    rw [run161,send k a ne,b]
    simp [send161,crash161,alive k,s]
  exact protected164 m events v i init (k+1) hit (fun t _ => safe i hi t) u (by omega)
#print axioms delivered165

end Retry
end
end KUOS.Architecture.DependentOriginationEtaV165
