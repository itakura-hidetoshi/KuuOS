import KUOS.Architecture.DependentOriginationEtaV173
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Ranked detection, split towers, fork parameters and asynchronous observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV174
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
section Propagation
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

def rankTest174 (r : X → ℕ) :=
  ∀ x (u : p.app x ≅ p.app x), u.hom ≠ 𝟙 _ →
    (r x = 0 → ∃ f : x ⟶ x, F.map f ◁ u.hom ≫ (p.naturality f).hom ≠
        (p.naturality f).hom ≫ u.hom ▷ G.map f) ∧
    (0 < r x → ∃ y, r y < r x ∧
      ((∃ f : y ⟶ x, F.map f ◁ u.hom ≠ 𝟙 _) ∨ (∃ f : x ⟶ y, u.hom ▷ G.map f ≠ 𝟙 _)))
#print axioms rankTest174

theorem rankReach174 (r : X → ℕ) (test : rankTest174 p r) (n : ℕ) :
    ∀ x, r x ≤ n → reached173 p n x := by
  induction n with
  | zero =>
    intro x hx
    rw [reached173]
    intro u h
    by_contra bad
    obtain ⟨f,hf⟩ := (test x u bad).1 (by omega)
    exact hf (h f)
  | succ n ih =>
    intro x hx
    rw [reached173]
    by_cases prev : r x ≤ n
    · exact Or.inl (ih x prev)
    right
    intro u l m
    by_contra bad
    obtain ⟨y,hy,a⟩ := (test x u bad).2 (by omega)
    have z := ih y (by omega)
    rcases a with ⟨f,hf⟩|⟨f,hf⟩
    · exact hf (l y z f)
    · exact hf (m y z f)
#print axioms rankReach174

theorem hidden174 (w : p ≅ p) (x : X) (bad : w.hom.as.app x ≠ 𝟙 _) :
    ∀ n, ¬ reached173 p n x := fun n h => bad (propagate173 p w n x h)
#print axioms hidden174

theorem anchor174 (x : X) [Subsingleton (p.app x ≅ p.app x)] :
    reached173 p 0 x := by
  rw [reached173]
  exact fun u _ => congrArg Iso.hom (Subsingleton.elim u (Iso.refl _))
#print axioms anchor174

theorem generate174 (a : X) [Subsingleton (p.app a ≅ p.app a)]
    (leg : ∀ x, ∃ f : a ⟶ x,
      Function.Injective (fun z : p.app x ⟶ p.app x => F.map f ◁ z)) :
    covers173 p := by
  intro x
  refine ⟨1,?_⟩
  rw [reached173]
  right
  intro u incoming _
  obtain ⟨f,h⟩ := leg x
  apply h
  change F.map f ◁ u.hom = F.map f ◁ 𝟙 (p.app x)
  rw [Bicategory.whiskerLeft_id]
  exact incoming a (anchor174 p a) f
#print axioms generate174

end Propagation
section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket





def ranked174 (h : i ≤ j) (r : Br i j) :=
  ∀ A : Extensions (J j) E, ∃ depth, rankTest174 (((observe (path159 hc f r h)).app A).hom) depth
#print axioms ranked174

theorem resolved174 (h : i ≤ j) (r : Br i j) (test : ranked174 hc f h r) :
    resolved173 hc f h r := by
  intro A b
  obtain ⟨d,t⟩ := test A
  exact ⟨d b,rankReach174 _ d t (d b) b le_rfl⟩
#print axioms resolved174

theorem pentagon174 {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m)
    (good : ranked174 hc f h (.fork (.fork (.fork a b) c) d)) :
    let x := spin161 hc f h (.left (.top a b c) d)
    let y := spin161 hc f h (.top a (.fork b c) d)
    let z := spin161 hc f h (.right a (.top b c d))
    let u := spin161 hc f h (.top (.fork a b) c d)
    let v := spin161 hc f h (.top a b (.fork c d))
    let w := residue172 x y z u v
    w = Iso.refl _ := by
  exact pentagon173 hc f h a b c d (resolved174 hc f h _ good)
#print axioms pentagon174

theorem universal174 (h : i ≤ j) (r : Br i j) (good : ranked174 hc f h r)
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
  exact universal173 hc f h r (resolved174 hc f h r good) F
#print axioms universal174

theorem obstruct174 (h : i ≤ j) (r : Br i j) (bad : ¬ independent163 hc f h) :
    (∃ A : Extensions (J j) E, ∃ b, ∀ n,
      ¬ reached173 (((observe (path159 hc f r h)).app A).hom) n b) ∧
    ∃ (x y : Br i j) (s : Spin161 x y),
      (defect165 hc f h r s).hom ≠ 𝟙 _ ∧
      (∀ {W : prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h)}
        (a : W ⟶ path159 hc f r h), invariant172 hc f h r a →
        a ≫ (defect165 hc f h r s).hom = a ≫ 𝟙 _) ∧
      (𝟙 _ ≫ (defect165 hc f h r s).hom ≠ 𝟙 _ ≫ 𝟙 _) := by
  refine ⟨?_,(distinguish173 hc f h r).mp bad⟩
  by_contra no
  push Not at no
  exact bad (root173 hc f h r no)
#print axioms obstruct174

end Sites

section Tower
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  (lift : ∀ n (a : X 0 ⟶ X n), ∃ b, Nonempty ((transition161 X d (X 0) n).obj b ≅ a))
include lift

theorem image174 : inAll169 X d (𝟙 (X 0)) := by
  intro n
  induction n with
  | zero => exact ⟨𝟙 _,⟨Iso.refl _⟩⟩
  | succ n ih =>
    obtain ⟨a,⟨h⟩⟩ := ih
    obtain ⟨b,⟨z⟩⟩ := lift n a
    rw [down169]
    exact ⟨b,⟨(down169 X d (X 0) n).mapIso z ≪≫ h⟩⟩
#print axioms image174

theorem finite174 (S : Finset (Test173 X)) :
    IsCompact (Set.univ : Set Unit) ∧
    ∃ _t : Unit, ∀ s ∈ S, check173 X d (𝟙 _) (𝟙 _) s := by
  refine ⟨isCompact_univ,(),?_⟩
  rintro (n|⟨T,a,b⟩) _
  · exact image174 X d lift n
  · rw [check173]
    intro _
    simp only [Bicategory.whiskerLeft_id,Category.comp_id]
    exact Function.bijective_id
#print axioms finite174

variable [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem apex174 :
    ∃ (L : D) (P : View166 X d L), ∀ T, (cone167 X d P T).IsEquivalence := by
  have h := image174 X d lift
  have fixed (U : D) (a : U ⟶ X 0) (_ : inAll169 X d a) :
      IsIso (a ◁ (ρ_ (𝟙 (X 0))).hom) := by infer_instance
  obtain ⟨P,_,q⟩ := project171 X d (𝟙 _) (𝟙 _) (ρ_ _) (ρ_ _).hom h fixed
  exact ⟨X 0,P,q⟩
#print axioms apex174

end Tower

section Five
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

def joint174 (p : (ℕ → Bool) × (ℕ → Bool)) :=
  (code166 i p.1, code166 i p.2, code166 i (fun n => Bool.xor (p.1 n) (p.2 n)))
#print axioms joint174

theorem transport174 (p : (ℕ → Bool) × (ℕ → Bool)) (n : ℕ) :
    Bool.xor ((joint174 i p).1 n) ((joint174 i p).2.2 n) = (joint174 i p).2.1 n := by
  simp only [joint174,faithful166]
  cases p.1 n <;> cases p.2 n <;> rfl
#print axioms transport174

theorem compact174 : IsCompact (Set.range (joint174 i)) := by
  apply isCompact_range
  unfold joint174
  apply Continuous.prodMk ((continuous166 i).comp continuous_fst)
  apply Continuous.prodMk ((continuous166 i).comp continuous_snd)
  apply Continuous.comp (continuous166 i)
  apply continuous_pi
  intro n
  have left : Continuous (fun p : (ℕ → Bool) × (ℕ → Bool) => p.1 n) :=
    (continuous_apply n).comp continuous_fst
  have right : Continuous (fun p : (ℕ → Bool) × (ℕ → Bool) => p.2 n) :=
    (continuous_apply n).comp continuous_snd
  have op : Continuous (fun x : Bool × Bool => Bool.xor x.1 x.2) :=
    continuous_of_discreteTopology
  exact op.comp (left.prodMk right)
#print axioms compact174

theorem diagonal174 (list : ℕ → (ℕ → Bool) × (ℕ → Bool) × (ℕ → Bool)) :
    ∃ p, ∀ n, joint174 i p ≠ list n := by
  refine ⟨(fun n => !((list n).1 n),fun _ => false),?_⟩
  intro n h
  have e := congrArg (fun z => z.1 n) h
  simp only [joint174,faithful166] at e
  cases b : (list n).1 n <;> simp [b] at e
#print axioms diagonal174

end Five
section Learning
variable {I Ω : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (prior : Finset I → ℕ)
  (noise : Ω → ℕ → Finset I → ℕ) (seed : Finset I)




def scan174 (policy : ℕ → (Finset I → ℕ) → Finset I → Bool) : ℕ → Finset I → Bool
  | 0 => policy 0 prior
  | n+1 => policy (n+1) (fun A => if scan174 policy n A then wire n A else prior A)
#print axioms scan174

variable (policy : ℕ → (Finset I → ℕ) → Finset I → Bool)

theorem adaptive174 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n)
    (D : ℕ) (first : ∀ A, Nat.dist (wire 0 A) (prior A) ≤ D)
    (drift : ∀ n A, Nat.dist (wire (n+1) A) (wire n A) ≤ D)
    (ω : Ω) (N : ℕ) :
    let U := play171 pool (signal172 wire prior (scan174 wire prior policy)) prior noise seed ω
    U (N+1) ∈ pool N ∧
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N +
      ∑ n ∈ Finset.range N, 2 * (radius172 (scan174 wire prior policy) D n (U (n+1)) + radius172 (scan174 wire prior policy) D n (V (n+1))) := by
  exact partial172 pool wire prior noise seed (scan174 wire prior policy) V ok D first drift ω N
#print axioms adaptive174

theorem sharp174 (a b : ℕ)
    (bound : ∀ U V : Finset Bool, U.card = V.card →
      b * (charge165 (fun _ => 0) ∅ U + U.card) ≤ a * charge165 (fun _ => 0) V V) :
    3 * b ≤ 2 * a := by
  have h := bound {true} {false} rfl
  rw [balance165,balance165] at h
  simpa [Nat.mul_comm] using h
#print axioms sharp174

end Learning

section Reports
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
    {k : ℕ} (q : Fin k → I) (report : ℕ → Fin k → ℕ × Option V)

def barrier174 (epoch t : ℕ) :=
  decide (∀ i, epoch ≤ (report t i).1 ∧ (report t i).2 = some v)
#print axioms barrier174

theorem sound174 (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i))
    (epoch t : ℕ) (causal : ∀ i, (report t i).1 ≤ t)
    (stable : ∀ i s, epoch ≤ s → s ≤ t → m s (q i) = some v → m t (q i) = some v)
    (yes : barrier174 v report epoch t = true) : ∀ i, m t (q i) = some v := by
  rw [barrier174,decide_eq_true_eq] at yes
  exact fun i => stable i _ (yes i).1 (causal i) ((valid t i).symm.trans (yes i).2)
#print axioms sound174

theorem live174 (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i))
    (epoch : ℕ) (safe : ∀ i s, epoch ≤ s → m s (q i) = some v)
    (fair : ∀ i, ∃ N, ∀ t, N ≤ t → epoch ≤ (report t i).1) :
    ∃ N, ∀ t, N ≤ t → barrier174 v report epoch t = true := by
  choose N h using fair
  refine ⟨Finset.univ.sup N,?_⟩
  intro t ht
  rw [barrier174,decide_eq_true_eq]
  intro i
  have e := h i t (le_trans (Finset.le_sup (f := N) (Finset.mem_univ i)) ht)
  exact ⟨e,(valid t i).trans (safe i _ e)⟩
#print axioms live174

theorem reset174 (t : ℕ) (i : Fin k) (causal : (report t i).1 ≤ t) :
    barrier174 v report (t+1) t = false := by
  rw [barrier174,decide_eq_false_iff_not]
  exact fun h => Nat.not_succ_le_self t (le_trans (h i).1 causal)
#print axioms reset174

theorem partition174 (dec : (ℕ → Bool) → ℕ → Bool)
    (safe : ∀ (remote : ℕ → Bool) t, dec (fun _ => false) t = true → remote t = true) :
    ¬ ∃ t, dec (fun _ => false) t = true := by
  rintro ⟨t,h⟩
  exact Bool.false_ne_true (safe (fun _ => false) t h)
#print axioms partition174

theorem refault174 (valid : ∀ n i, (report n i).2 = m (report n i).1 (q i))
    (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v) :
    ¬ ∃ N, ∀ t ≥ N, ready173 v report t = true := by
  rintro ⟨N,h⟩
  obtain ⟨t,ht,i,bad⟩ := loss N
  exact Bool.false_ne_true ((restart173 m v q report valid t i bad).symm.trans (h t ht))
#print axioms refault174

end Reports
end
end KUOS.Architecture.DependentOriginationEtaV174
