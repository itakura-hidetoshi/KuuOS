import KUOS.Architecture.DependentOriginationEtaV157
import KUOS.Architecture.QiC60PhaseRecoveryV7_139

/-! All interval bracketings, observational coherence, live recovery and limits.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV158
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
set_option maxHeartbeats 1200000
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

section Intervals
inductive Bracket : ℕ → ℕ → Type
  | tip (i : ℕ) : Bracket i (i+1)
  | fork {i j k : ℕ} : Bracket i j → Bracket j k → Bracket i k
#print axioms Bracket

theorem span158 {i j : ℕ} (b : Bracket i j) : i < j := by
  induction b with
  | tip => exact Nat.lt_succ_self _
  | fork _ _ h k => exact lt_trans h k
#print axioms span158

theorem generated158 (i j : ℕ) : Nonempty (Bracket i j) ↔ i < j := by
  constructor
  · rintro ⟨b⟩
    exact span158 b
  · intro h
    induction j with
    | zero => omega
    | succ j ih =>
      by_cases e : i = j
      · subst j
        exact ⟨.tip i⟩
      obtain ⟨b⟩ := ih (by omega)
      exact ⟨.fork b (.tip j)⟩
#print axioms generated158

universe v₀
structure Interval158 (H : ℕ → ℕ → Type v₀) where
  one : ∀ i, H i i
  step : ∀ i, H i (i+1)
  mul : ∀ {i j k}, H i j → H j k → H i k
  left : ∀ {i j} (x : H i j), mul (one i) x = x
  assoc : ∀ {i j k l} (x : H i j) (y : H j k) (z : H k l),
    mul (mul x y) z = mul x (mul y z)
#print axioms Interval158

variable {H : ℕ → ℕ → Type v₀} (A : Interval158 H)

def fold158 : ∀ {i j}, Bracket i j → H i j
  | _, _, .tip i => A.step i
  | _, _, .fork x y => A.mul (fold158 x) (fold158 y)
#print axioms fold158

def prefix158 (i : ℕ) : ∀ j, i ≤ j → H i j
  | 0, h => by
    obtain rfl : i = 0 := by omega
    exact A.one 0
  | j+1, h => if e : i ≤ j then A.mul (prefix158 i j e) (A.step j)
    else by
      obtain rfl : i = j+1 := by omega
      exact A.one (j+1)
#print axioms prefix158

theorem start158 (i : ℕ) : prefix158 A i i le_rfl = A.one i := by
  cases i with
  | zero => rfl
  | succ n => rw [prefix158,dif_neg (Nat.not_succ_le_self n)]
#print axioms start158

theorem extend158 {i j k : ℕ} (x : Bracket j k) (h : i ≤ j) :
    A.mul (prefix158 A i j h) (fold158 A x) = prefix158 A i k (h.trans (span158 x).le) := by
  induction x with
  | tip j =>
    simp only [fold158,prefix158,dif_pos h]
  | fork x y hx hy =>
    rw [fold158,← A.assoc,hx,hy]
#print axioms extend158

theorem normal158 {i j : ℕ} (x : Bracket i j) :
    fold158 A x = prefix158 A i j (span158 x).le := by
  have e := extend158 A x (le_refl i)
  rw [start158,A.left] at e
  exact e
#print axioms normal158

theorem overlap158 {i j : ℕ} (x y : Bracket i j) : fold158 A x = fold158 A y :=
  (normal158 A x).trans (normal158 A y).symm
#print axioms overlap158
end Intervals

section Sites
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

def site158 : Interval158 (fun i j => Change (J i) (J j) E) where
  one i := stay (J i) E
  step := f
  mul a b := joinSites a b
  left a := joinLeft a
  assoc a b c := joinAssoc a b c
#print axioms site158

def source158 : Interval158 (fun i j => Pseudofunctor (Extensions (J j) E) (Extensions (J i) E)) where
  one _ := Pseudofunctor.id _
  step i := trSite hc (f i)
  mul a b := b.comp a
  left x := rightIdentity x
  assoc x y z := (pseudoAssocEq z y x).symm
#print axioms source158

def raw158 : ∀ {i j} (x : Bracket i j),
    fold158 (source158 hc f) x ⟶ trSite hc (fold158 (site158 f) x)
  | _, _, .tip n => leaf hc (f n)
  | _, _, .fork x y =>
    KUOS.Architecture.DependentOriginationEtaV145.contract hc
      (fold158 (site158 f) x) (fold158 (site158 f) y) (raw158 x) (raw158 y)
#print axioms raw158

variable {i j : ℕ}

def path158 (x : Bracket i j) (h : i ≤ j) :
    prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h) := by
  rw [← normal158 (source158 hc f) x,← normal158 (site158 f) x]
  exact raw158 hc f x
#print axioms path158

theorem universal158 (x y : Bracket i j) (h : i ≤ j) :
    (∀ z : Observed (path158 hc f x h) (path158 hc f y h),
      ∃! e : path158 hc f x h ≅ path158 hc f y h, restrictIso e = z) ∧
    (∀ p q : path158 hc f x h ≅ path158 hc f y h,
      restrictIso p = restrictIso q ↔ p = q) := by
  refine ⟨fun z => uniqueObserved z,?_⟩
  intro p q
  exact ⟨fun e => (observedEquiv _ _).injective e,fun e => congrArg restrictIso e⟩
#print axioms universal158

theorem common158 (x : Bracket i j) (h : i ≤ j) :
    (∀ y : Bracket i j, Nonempty (Observed (path158 hc f y h) (path158 hc f x h))) ↔
    ∃ a : ∀ y : Bracket i j, Frame (path158 hc f y h) (path158 hc f x h),
      ∀ y z, ∃! p : path158 hc f y h ≅ path158 hc f z h, Framed a y z p := by
  constructor
  · intro obs
    let a := fun y => (frameEquiv (path158 hc f y h) (path158 hc f x h)).symm
      ((observedEquiv (path158 hc f y h) (path158 hc f x h)).symm (Classical.choice (obs y)))
    exact ⟨a,fun y z => framedUnique a y z⟩
  · rintro ⟨a,_⟩ y
    exact ⟨restrictIso (normalizePath _ _ (a y))⟩
#print axioms common158

theorem faces158 (h : i ≤ j) (r : Bracket i j)
    (c : ∀ x y : Bracket i j, path158 hc f x h ≅ path158 hc f y h) :
    (∀ x y, restrictIso (c x y ≪≫ c y r) = restrictIso (c x r)) ↔
    (∀ x y z, c x y ≪≫ c y z = c x z) := by
  constructor
  · intro obs x y z
    have e (a b : Bracket i j) : (c a b).hom ≫ (c b r).hom = (c a r).hom :=
      congrArg Iso.hom (((universal158 hc f a r h).2 _ _).mp (obs a b))
    apply Iso.ext
    apply (cancel_mono (c z r).hom).mp
    rw [Iso.trans_hom,Category.assoc,e,e,e]
  · intro law x y
    exact congrArg restrictIso (law x y r)
#print axioms faces158
end Sites

section Incidence

open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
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


open KUOS.Architecture.QiC60SharedEdgeV7138

section Dynamic
open KUOS.Architecture.DependentOriginationEtaV155
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) {I : Type} (live : ℕ → I → Set ℕ) (keep : ℕ → I → Prop)

variable {A B : Type} [Category.{0} A] [Category.{0} B] (F : A ⥤ B)
    (o : B → A) (e : ∀ Y, Y ≅ o (F.obj Y))
    (code : ∀ {Y Z : B}, (o Y ⟶ o Z) → List Bool)
    (data : ∀ {Y Z : B}, (Y ⟶ Z) → List Bool)

open KUOS.Architecture.QiC60SharedEdgeV7139
local notation "Read₀" => SelectedV7139Read i live keep

theorem recover158
    (unique : ∀ {Y Z : B} (f : Y ⟶ Z) (a b : o Y ⟶ o Z),
      Read₀ (@code Y Z a) = Read₀ (data f) → Read₀ (@code Y Z b) = Read₀ (data f) → a = b)
    (realize : ∀ {Y Z : B} (f : Y ⟶ Z), ∃ g : o Y ⟶ o Z,
      Read₀ (@code Y Z g) = Read₀ (data f))
    (unit : ∀ Y : B, Read₀ (@code Y Y (𝟙 (o Y))) = Read₀ (data (𝟙 Y)))
    (comp : ∀ {Y Z W : B} (f : Y ⟶ Z) (g : Z ⟶ W) (a : o Y ⟶ o Z) (b : o Z ⟶ o W),
      Read₀ (@code Y Z a) = Read₀ (data f) → Read₀ (@code Z W b) = Read₀ (data g) →
      Read₀ (@code Y W (a ≫ b)) = Read₀ (data (f ≫ g)))
    (compare : ∀ {Y Z : A} (f : Y ⟶ Z),
      Read₀ (@code (F.obj Y) (F.obj Z) ((e Y).inv ≫ f ≫ (e Z).hom)) = Read₀ (data (F.map f))) :
    SelectedV7135Local F ∧
    ∃ L : B ⥤ A, Nonempty (𝟭 A ≅ F ⋙ L) ∧
      ∀ (Z : Type) [Category.{0} Z] (O : A ⥤ Z), Nonempty (O ≅ F ⋙ (L ⋙ O)) := by
  let r := fun {Y Z : B} (f : Y ⟶ Z) => Classical.choose (realize f)
  have ok {Y Z : B} (f : Y ⟶ Z) : Read₀ (@code Y Z (r f)) = Read₀ (data f) :=
    Classical.choose_spec (realize f)
  have agree {Y Z : B} (f : Y ⟶ Z) (g : o Y ⟶ o Z)
      (hg : Read₀ (@code Y Z g) = Read₀ (data f)) : r f = g :=
    unique f _ _ (ok f) hg
  let L : B ⥤ A := {
    obj := o
    map := fun f => r f
    map_id := fun Y => agree _ _ (unit Y)
    map_comp := fun f g => agree _ _ (comp f g _ _ (ok f) (ok g)) }
  have iso : 𝟭 A ≅ F ⋙ L := by
    refine NatIso.ofComponents e ?_
    intro Y Z f
    change f ≫ (e Z).hom = (e Y).hom ≫ r (F.map f)
    rw [agree _ _ (compare f),← Category.assoc,Iso.hom_inv_id,Category.id_comp]
  refine ⟨(selectedV7135Retract F).mpr ⟨L,⟨iso⟩⟩,L,⟨iso⟩,?_⟩
  intro Z inst O
  exact ⟨(Functor.leftUnitor O).symm ≪≫ Functor.isoWhiskerRight iso O ≪≫ Functor.associator F L O⟩
#print axioms recover158
end Dynamic

section Swap
variable {I : Type} [DecidableEq I] (live : I → Finset ℕ) (N : ℕ)
    (old next : ℕ → I)

def slots158 (m : ℕ) := (Finset.range N).image (fun n => if n < m then next n else old n)
#print axioms slots158

theorem swap158 (ho : ∀ n < N, n ∈ live (old n)) (hn : ∀ n < N, n ∈ live (next n))
    (m : ℕ) :
    (slots158 N old next m).card ≤ N ∧ gaps live (slots158 N old next m) N = ∅ := by
  constructor
  · exact Finset.card_image_le.trans (Finset.card_range N).le
  · apply (covers _ _ _).mpr
    intro n h
    refine ⟨if n < m then next n else old n,Finset.mem_image.mpr ⟨n,Finset.mem_range.mpr h,rfl⟩,?_⟩
    split
    · exact hn n h
    · exact ho n h
#print axioms swap158

theorem imageBudget158 (S : Finset ℕ) (a : ℕ → I) (w : I → ℕ) :
    (∑ k ∈ S.image a, w k) ≤ ∑ n ∈ S, w (a n) := by
  induction S using Finset.induction_on with
  | empty => simp
  | @insert n S hn ih =>
    rw [Finset.image_insert,Finset.sum_insert hn]
    by_cases e : a n ∈ S.image a
    · rw [Finset.insert_eq_of_mem e]
      exact ih.trans (Nat.le_add_left _ _)
    · rw [Finset.sum_insert e]
      exact Nat.add_le_add le_rfl ih
#print axioms imageBudget158

theorem weighted158 (w : I → ℕ) (cap m : ℕ)
    (fit : (∑ n ∈ Finset.range N, max (w (old n)) (w (next n))) ≤ cap) :
    (∑ k ∈ slots158 N old next m, w k) ≤ cap := by
  refine (imageBudget158 (Finset.range N) (fun n => if n < m then next n else old n) w).trans
    (le_trans (Finset.sum_le_sum ?_) fit)
  intro n _
  split
  · exact le_max_right _ _
  · exact le_max_left _ _
#print axioms weighted158

theorem swapEnds158 :
    slots158 N old next 0 = (Finset.range N).image old ∧
    slots158 N old next N = (Finset.range N).image next := by
  constructor
  · simp [slots158]
  · apply Finset.image_congr
    intro n h
    exact if_pos (Finset.mem_range.mp h)
#print axioms swapEnds158

variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G)

theorem swapReads158 (ho : ∀ n < N, n ∈ live (old n)) (hn : ∀ n < N, n ∈ live (next n))
    (m : ℕ) {x y : List Bool} (hx : x.length ≤ N) (hy : y.length ≤ N)
    (e : snapshot live (slots158 N old next m) i x = snapshot live (slots158 N old next m) i y) :
    x = y := by
  apply finiteWindow i (fun k : ↥(slots158 N old next m) => (live k.val : Set ℕ)) N _ hx hy e
  intro n h
  obtain ⟨k,hk,hn'⟩ := (covers _ _ _).mp (swap158 live N old next ho hn m).2 n h
  exact ⟨⟨k,hk⟩,hn'⟩
#print axioms swapReads158
end Swap

section Tracking
variable {I V : Type} (demand state : ℕ → I → V) (lag : ℕ)
  (sample : ℕ → I → ℕ)
  (fresh : ∀ t i, sample t i ≤ t ∧ t ≤ sample t i + lag)
  (read : ∀ t i, state t i = demand (sample t i) i)

include fresh read in
theorem tracking158 (t : ℕ) (i : I) (diff : state t i ≠ demand t i) :
    ∃ s, s < t ∧ t ≤ s + lag ∧ demand s i ≠ demand (s+1) i := by
  obtain ⟨lo,hi⟩ := fresh t i
  by_contra h
  have same (k : ℕ) (a : sample t i ≤ k) (b : k ≤ t) : demand (sample t i) i = demand k i := by
    induction k, a using Nat.le_induction with
    | base => rfl
    | succ k hk ih =>
      exact (ih (by omega)).trans (by
        by_contra e
        exact h ⟨k,by omega,by omega,e⟩)
  exact diff ((read t i).trans (same t lo le_rfl))
#print axioms tracking158

include fresh read in
theorem local158 (D : Set I) (start : ℕ)
    (fixed : ∀ t ≥ start, ∀ i ∈ D, demand t i = demand start i) :
    ∀ t ≥ start + lag, ∀ i ∈ D, state t i = demand start i := by
  intro t h i hi
  have b := (fresh t i).2
  exact (read t i).trans (fixed _ (by omega) i hi)
#print axioms local158
end Tracking

section Streams

variable {A : Type} [Category.{0} A]
  (I : ℕ → Type) [∀ n, Category.{0} (I n)] {Z : Type} [Category.{0} Z]
  (O : ∀ n, A ⥤ (I n ⥤ Z))
  (H : ∀ n, (I (n+1) ⥤ Z) ⥤ (I n ⥤ Z))
  (e : ∀ n, O n ≅ O (n+1) ⋙ H n)


include e in
theorem limit158 (old : SelectedV7135Local (O 0)) (n : ℕ)
    {B : Type} [Category.{0} B] (L : A ⥤ B) (P : B ⥤ (I n ⥤ Z)) (π : O n ≅ L ⋙ P)
    {D Y : Type} [Category.{0} D] [Category.{0} Y] (j : D ⥤ Y) (Q : D ⥤ A) :
    SelectedV7135Local L ∧ (¬ fills j (Q ⋙ L) ↔ ¬ fills j Q) := by
  have loc := newDescent (O n) L P π (stream157 I O H e old n)
  obtain ⟨R,⟨z⟩⟩ := (selectedV7135Retract L).mp loc
  exact ⟨loc,not_congr (reflectFill j Q L R z.symm)⟩
#print axioms limit158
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






theorem limitFive158 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      ∀ (I : ℕ → Type) [∀ n, Category.{0} (I n)] (Z : Type) [Category.{0} Z]
        (O : ∀ n, Space₅ f f ⥤ (I n ⥤ Z)) (H : ∀ n, (I (n+1) ⥤ Z) ⥤ (I n ⥤ Z)),
        (∀ n, O n ≅ O (n+1) ⋙ H n) → SelectedV7135Local (O 0) →
        ∀ (n : ℕ) (B : Type) [Category.{0} B] (L : Space₅ f f ⥤ (B ⥤ Z))
          (P : (B ⥤ Z) ⥤ (I n ⥤ Z)), (O n ≅ L ⋙ P) →
          (∃ j, ¬ IsIso ((L.map i.val.1).app j)) ∧
          (∃ j, ¬ IsIso ((L.map i.val.2).app j)) ∧
          (∃ j, (L.map i.val.1).app j ≫ (L.map i.val.2).app j ≠
            (L.map i.val.2).app j ≫ (L.map i.val.1).app j) ∧
          ¬ SelectedV7133Fill (L.map i.val.1) (L.map i.val.2) := by
  obtain ⟨X,i,h,w,_⟩ := genuineJoint f
  refine ⟨X,i,h,?_⟩
  intro I inst Z cat O H e old n B c L P π
  exact w B Z L (newDescent (O n) L P π (stream157 I O H e old n))
#print axioms limitFive158
end Native
end Incidence
end
end KUOS.Architecture.DependentOriginationEtaV158
