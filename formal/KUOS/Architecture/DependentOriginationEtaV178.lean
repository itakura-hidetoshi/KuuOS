import KUOS.Architecture.DependentOriginationEtaV177

/-! Two levels of detection, stationary towers and finite-support policies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV178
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
section Detection
universe a b c d e g
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{g,e} Y]
  {F G : Pseudofunctor X Y} (p : F ⟶ G)

theorem yoneda178 {x y : X} (a : x ⟶ y) :
    (∀ (z : X) (u : x ⟶ z), ∃ v : y ⟶ z, Nonempty (a ≫ v ≅ u)) ↔
    ∃ b : y ⟶ x, Nonempty (a ≫ b ≅ 𝟙 x) := by
  constructor
  · exact fun h => h x (𝟙 x)
  · rintro ⟨b,⟨e⟩⟩ z u
    exact ⟨b ≫ u,⟨(α_ a b u).symm ≪≫ whiskerRightIso e u ≪≫ λ_ u⟩⟩
#print axioms yoneda178

theorem obstruction178 (w : p ≅ p) (x : X) (ne : w.hom.as.app x ≠ 𝟙 _) :
    ¬ reached173 p 0 x ∧ x ∈ core176 p := by
  have b := support177 p w
  obtain ⟨u,h,n,_⟩ := b x ne
  exact ⟨fun hx => h (by rw [reached173] at hx; exact hx u n),⟨_,b,ne⟩⟩
#print axioms obstruction178

theorem localTower178 {a b l : X} {U V : a ⟶ b} (e : U ⟶ U) (j : V ⟶ U)
    (idem : e ≫ e = e) (eq : equalizes177 e j) (f : l ⟶ a)
    {W : l ⟶ b} (s : ℕ → (W ⟶ f ≫ U))
    (step : ∀ n, s (n+1) ≫ f ◁ e = s n) :
    ∃! t : W ⟶ f ≫ V, ∀ n, t ≫ f ◁ j = s n := by
  obtain ⟨k,hk,hj⟩ := (split177 e j idem).mp eq
  have r : f ◁ k ≫ f ◁ j = f ◁ e := by rw [← Bicategory.whiskerLeft_comp,hk]
  have d : f ◁ j ≫ f ◁ k = 𝟙 _ := by
    rw [← Bicategory.whiskerLeft_comp,hj,Bicategory.whiskerLeft_id]
  have fixed (n : ℕ) : s n ≫ f ◁ e = s n := by
    rw [← step n,Category.assoc,← Bicategory.whiskerLeft_comp,idem]
  have flat (n : ℕ) : s n = s 0 := by
    induction n with
    | zero => rfl
    | succ n ih => exact (fixed _).symm.trans ((step n).trans ih)
  refine ⟨s 0 ≫ f ◁ k,fun n => ?_,?_⟩
  · rw [Category.assoc,r,fixed,flat n]
  · intro t ht
    rw [← ht 0,Category.assoc,d,Category.comp_id]
#print axioms localTower178
end Detection
section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket









theorem generate178 (h : i ≤ j) (r : Br i j)
    (cover : ∀ (A : Extensions (J j) E) (x : Index (K i)), ∃ y,
      Subsingleton ((((observe (path159 hc f r h)).app A).hom.app y) ⟶
        (((observe (path159 hc f r h)).app A).hom.app y)) ∧
      ∃ a : x ⟶ y, ∀ (z : Index (K i)) (u : x ⟶ z), ∃ v : y ⟶ z, Nonempty (a ≫ v ≅ u)) :
    splitGenerators177 hc f h r := by
  intro A x
  obtain ⟨y,thin,a,lift⟩ := cover A x
  obtain ⟨b,z⟩ := (yoneda178 a).mp lift
  refine ⟨y,?_,a,b,z⟩
  rw [reached173]
  exact fun _ _ => thin.elim _ _
#print axioms generate178

theorem doubleCore178 (h : i ≤ j) (r : Br i j) :
    independent163 hc f h ↔
      ∀ (x y : Br i j) (s : Spin161 x y) (A : Extensions (J j) E),
        A ∈ core176 (observe (path159 hc f r h)) →
        ∀ b : Index (K i), b ∈ core176 (((observe (path159 hc f r h)).app A).hom) →
          ((restrictIso (defect165 hc f h r s)).hom.as.app A).hom.as.app b = 𝟙 _ := by
  rw [coreTest177 hc f h r]
  constructor
  · exact fun t x y s A _ => t x y s A
  · intro t x y s A b hb
    by_cases ha : A ∈ core176 (observe (path159 hc f r h))
    · exact t x y s A ha b hb
    have e := outside177 _ (restrictIso (defect165 hc f h r s)) A ha
    rw [e]
    rfl
#print axioms doubleCore178

theorem universal178 (h : i ≤ j) (r : Br i j) (separate : ∀ A ∈ core176 (observe (path159 hc f r h)),
      ∀ b : Index (K i), b ∉ core176 (((observe (path159 hc f r h)).app A).hom))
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
  have d := (doubleCore178 hc f h r).mpr
    (fun _ _ _ A ha b hb => False.elim (separate A ha b hb))
  exact universal177 hc f h r ((coreTest177 hc f h r).mp d) F
#print axioms universal178
end Sites
section Repair
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)


theorem optimal178 (S : Set (Joint177 i)) (closed : IsClosed S) (live : S.Nonempty) :
    ∃ r : Joint177 i → Joint177 i, Continuous r ∧
      (∀ x, r x ∈ S) ∧ (∀ x ∈ S, r x = x) ∧
      (∀ x, r (r x) = r x) ∧
      (∀ x, x ∉ S → ¬ Function.Injective r) ∧
      ∀ (d : Joint177 i → Joint177 i → ℕ),
        (∀ x y z, d x z ≤ max (d x y) (d y z)) →
        (∀ x y, d (r y) (r x) ≤ d x y) →
        ∀ x y, y ∈ S → d x (r x) ≤ d x y := by
  obtain ⟨q,c,h⟩ := repair177 i S closed live
  let r := fun x => (q x).val
  have fix (x) (hx : x ∈ S) : r x = x := congrArg Subtype.val (h ⟨x,hx⟩)
  have idm (x) : r (r x) = r x := fix _ (q x).property
  refine ⟨r,continuous_subtype_val.comp c,fun x => (q x).property,fix,idm,?_,?_⟩
  · intro x hx inj
    exact hx ((inj (idm x)) ▸ (show r x ∈ S from (q x).property))
  · intro d tri lip x y hy
    have a := lip x y
    rw [fix y hy] at a
    exact (tri x y (r x)).trans (max_le le_rfl a)
#print axioms optimal178

theorem compose178 (S T : Set (Joint177 i)) (sub : T ⊆ S)
    (r q : Joint177 i → Joint177 i) (fix : ∀ x ∈ S, r x = x)
    (stable : ∀ x ∈ T, q x = x) (into : ∀ x, q x ∈ T) (c : Continuous r) (e : Continuous q) :
    r ∘ q = q ∧ Continuous (q ∘ r) ∧ (q ∘ r) ∘ (q ∘ r) = q ∘ r :=
  by
    have z (x) := fix (q x) (sub (into x))
    refine ⟨funext z,e.comp c,?_⟩
    funext x
    simp only [Function.comp_apply,z]
    exact stable _ (into _)
#print axioms compose178

attribute [local instance] PiNat.metricSpace in
theorem nearest178 (S : Set (Joint177 i)) (closed : IsClosed S) (live : S.Nonempty) :
    ∃ r : Joint177 i → Joint177 i, Continuous r ∧ (∀ x, r x ∈ S) ∧
      (∀ x ∈ S, r x = x) ∧
      ∀ x y, y ∈ S → dist (unpack177 i x) (unpack177 i (r x)) ≤
        dist (unpack177 i x) (unpack177 i y) := by
  have inv (w : ℕ → Bool × Bool) : unpack177 i (pack177 i w) = w := by
    change (fun n => (code166 i (fun k => (w k).1) n,
      code166 i (fun k => (w k).2) n)) = w
    rw [faithful166,faithful166]
  have ne : (pack177 i ⁻¹' S).Nonempty := by
    obtain ⟨x,hx⟩ := live
    exact ⟨unpack177 i x,show pack177 i (unpack177 i x) ∈ S by rwa [round177]⟩
  obtain ⟨f,fix,ran,lip⟩ := PiNat.exists_lipschitz_retraction_of_isClosed
    (closed.preimage (packCont177 i)) ne
  let r := fun x => pack177 i (f (unpack177 i x))
  have mem (y) (hy : y ∈ S) : unpack177 i y ∈ pack177 i ⁻¹' S := by
    change pack177 i (unpack177 i y) ∈ S
    rwa [round177]
  refine ⟨r,(packCont177 i).comp (lip.continuous.comp (unpackCont177 i)),?_,?_,?_⟩
  · intro x
    change f (unpack177 i x) ∈ pack177 i ⁻¹' S
    rw [← ran]
    exact ⟨_,rfl⟩
  · intro x hx
    unfold r
    rw [fix _ (mem x hx),round177]
  · intro x y hy
    unfold r
    rw [inv]
    have h := lip.dist_le_mul (unpack177 i x) (unpack177 i y)
    rw [fix _ (mem y hy),dist_comm (f _)] at h
    have hh : dist (unpack177 i y) (f (unpack177 i x)) ≤ dist (unpack177 i x) (unpack177 i y) := by simpa using h
    exact (PiNat.dist_triangle_nonarch (unpack177 i x) (unpack177 i y)
      (f (unpack177 i x))).trans (max_le le_rfl hh)
#print axioms nearest178
end Repair

section Game
variable {Ω : Type} (S : Finset Ω) (p : Ω → List (Finset ℕ) → Finset ℕ → ℕ)

def play178 (N : ℕ) : ℕ → List (Finset ℕ) × (Ω → ℕ)
  | 0 => ([],fun _ => 0)
  | n+1 =>
    let a := play178 N n
    let A := Finset.range ((N+1)*S.card+1) \ S.image a.2
    (A :: a.1,fun o => p o a.1 A)
#print axioms play178

theorem fixed178 (B N : ℕ) (legal : ∀ o h (A : Finset ℕ), A.Nonempty → p o h A ∈ A) :
    let x := fun o n => (play178 S p N n).2 o
    let A := fun t => Finset.range ((N+1)*S.card+1) \ S.image (play178 S p N t).2
    ∃ y : ℕ, ∃ w : ℕ → ℕ → ℕ, (∀ t z, w t z ≤ B) ∧
      (∀ t < N, y ∈ A t) ∧ paid177 (fun _ => y) w N = 2*N ∧
      ∀ o ∈ S, paid177 (x o) w N = (3+B)*N := by
  intro x A
  let R := Finset.range ((N+1)*S.card+1)
  let D := (Finset.range (N+1) ×ˢ S).image (fun a => x a.2 a.1)
  have miss : ¬ R ⊆ D := by
    intro sub
    have h := (Finset.card_le_card sub).trans (show D.card ≤ _ from Finset.card_image_le)
    simp only [R,Finset.card_range,Finset.card_product] at h
    omega
  obtain ⟨y,hy,ny⟩ := Finset.not_subset.mp miss
  have diff (o) (ho : o ∈ S) (n) (hn : n ≤ N) : x o n ≠ y := by
    intro e
    exact ny (Finset.mem_image.mpr ⟨(n,o),Finset.mem_product.mpr
      ⟨Finset.mem_range.mpr (by omega),ho⟩,e⟩)
  let w := fun (_ : ℕ) (z : ℕ) => if z = y then 0 else B
  refine ⟨y,w,fun t z => by unfold w; split <;> omega,?_,?_,?_⟩
  · intro t ht
    refine Finset.mem_sdiff.mpr ⟨hy,?_⟩
    rintro h
    obtain ⟨o,ho,e⟩ := Finset.mem_image.mp h
    exact diff o ho t (by omega) e
  · simp [paid177,w,(rates176 (fun _ => y) N).2.2.2 (fun _ => rfl)]
  · intro o ho
    have move (t : ℕ) : x o (t+1) ≠ x o t := by
      have ne : (A t).Nonempty := by
        have h : ¬ R ⊆ S.image (play178 S p N t).2 := by
          intro sub
          have b := (Finset.card_le_card sub).trans Finset.card_image_le
          simp only [R,Finset.card_range,Nat.add_mul,one_mul] at b
          omega
        obtain ⟨z,hz,nz⟩ := Finset.not_subset.mp h
        exact ⟨z,Finset.mem_sdiff.mpr ⟨hz,nz⟩⟩
      have mem : x o (t+1) ∈ A t := legal o (play178 S p N t).1 _ ne
      exact fun e => (Finset.mem_sdiff.mp mem).2 (Finset.mem_image.mpr ⟨o,ho,e.symm⟩)
    have bill : (∑ t ∈ Finset.range N, w t (x o (t+1))) = ∑ _t ∈ Finset.range N, B := by
      apply Finset.sum_congr rfl
      intro t ht
      exact if_neg (diff o ho _ (Finset.mem_range.mp ht))
    rw [paid177,(rates176 (x o) N).2.2.1 move,bill]
    simp only [Finset.sum_const,Finset.card_range,smul_eq_mul]
    ring
#print axioms fixed178

theorem price178 (B N : ℕ) (weight : Ω → ℕ)
    (legal : ∀ o h (A : Finset ℕ), A.Nonempty → p o h A ∈ A) :
    let x := fun o n => (play178 S p N n).2 o
    ∃ y : ℕ, ∃ w : ℕ → ℕ → ℕ, (∀ t z, w t z ≤ B) ∧
      (∀ t < N, y ∈ Finset.range ((N+1)*S.card+1) \ S.image (play178 S p N t).2) ∧
      paid177 (fun _ => y) w N = 2*N ∧
      2 * (∑ o ∈ S, weight o * paid177 (x o) w N) =
        (3+B) * (∑ o ∈ S, weight o * paid177 (fun _ => y) w N) ∧
      ∀ z : ℕ → ℕ, 2 * (∑ o ∈ S, weight o * paid177 (x o) w N) ≤
        (3+B) * (∑ o ∈ S, weight o * paid177 z w N) := by
  intro x
  obtain ⟨y,w,cap,mem,cost,bill⟩ := fixed178 S p B N legal
  refine ⟨y,w,cap,mem,cost,?_,fun z =>
    meanUpper177 S weight B N x (fun _ => z) (fun _ => w) (fun _ => cap)⟩
  rw [Finset.mul_sum,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro o ho
  change 2 * (weight o * paid177 ((fun o n => (play178 S p N n).2 o) o) w N) = _
  rw [bill o ho,cost]
  ring
#print axioms price178
end Game
section Renewal
variable {I V : Type} [DecidableEq V] (m : ℕ → I → Option V) (v : V)
  {k : ℕ} (q : Fin k → I) (up : ℕ → Fin k → Bool) (epoch : ℕ → ℕ)


def slot178 (k t : ℕ) (i : Fin k) := decide (t % (k+1) = i.val)
#print axioms slot178

theorem capacity178 (t : ℕ) (i j : Fin k) (a : slot178 k t i) (b : slot178 k t j) :
    i = j := by
  simp only [slot178,decide_eq_true_eq] at a b
  exact Fin.ext (a.symm.trans b)
#print axioms capacity178

omit [DecidableEq V] in
theorem schedule178 (n : ℕ) (fresh : epoch (n*(k+1)+k) ≤ n*(k+1))
    (ok : ∀ i t, n*(k+1) ≤ t → t ≤ n*(k+1)+k → m t (q i) = some v) :
    window177 m v q (slot178 k) epoch (n*(k+1)+k) := by
  refine ⟨n*(k+1),by omega,fresh,ok,?_⟩
  intro i
  refine ⟨n*(k+1)+i.val,by omega,by omega,?_⟩
  simp [slot178,Nat.add_mod,Nat.mod_eq_of_lt (show i.val < k+1 by omega)]
#print axioms schedule178

theorem restart178
    (invalidate : ∀ t i s, s ≤ t → m s (q i) = some v → m t (q i) ≠ some v → s < epoch t)
    (loss : ∀ N, ∃ t ≥ N, ∃ i, m t (q i) ≠ some v)
    (blocks : ∀ N, ∃ n ≥ N, epoch (n*(k+1)+k) ≤ n*(k+1) ∧
      ∀ i t, n*(k+1) ≤ t → t ≤ n*(k+1)+k → m t (q i) = some v) :
    ∀ N, ∃ t ≥ N, barrier174 v (report177 m q (slot178 k)) (epoch t) t = false ∧
      ∃ s > t, barrier174 v (report177 m q (slot178 k)) (epoch s) s = true := by
  apply restart177 m v q (slot178 k) epoch invalidate loss
  intro N
  obtain ⟨n,hn,e,h⟩ := blocks N
  exact ⟨n*(k+1)+k,by rw [Nat.mul_add,Nat.mul_one]; omega,schedule178 m v q epoch n e h⟩
#print axioms restart178
end Renewal
end
end KUOS.Architecture.DependentOriginationEtaV178
