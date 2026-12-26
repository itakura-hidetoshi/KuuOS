import KUOS.Architecture.DependentOriginationEtaV158
import KUOS.Architecture.QiC60PhaseRecoveryV7_139

/-! Rotation comparisons, live decisions, asynchronous handover and towers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV159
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

section Cells
universe a₀ a₁ a₂ b₀ b₁ b₂ c₀ c₁ c₂ d₀ d₁ d₂
variable {W : Type a₀} [Bicategory.{a₂,a₁} W]
  {X : Type b₀} [Bicategory.{b₂,b₁} X]
  {Y : Type c₀} [Bicategory.{c₂,c₁} Y]
  {Z : Type d₀} [Bicategory.{d₂,d₁} Z]
  {P F : Pseudofunctor Y Z} {Q G : Pseudofunctor X Y}
  {R H : Pseudofunctor W X}
  {U : Pseudofunctor X Z} {V : Pseudofunctor W Y}
  {D D' : Pseudofunctor W Z}

def combine159 (a : P ⟶ F) (b : Q ⟶ G) (d : G.comp F ⟶ U) : Q.comp P ⟶ U :=
  preLeg Q a ≫ postLeg b F ≫ d
#print axioms combine159

def across159 (a : P ⟶ F) (b : Q ⟶ G) (c : R ⟶ H)
    (d : G.comp F ⟶ U) (e : H.comp U ⟶ D)
    (l : H.comp G ⟶ V) (r : V.comp F ⟶ D')
    (z : Link (preLeg H d ≫ e) (postLeg l F ≫ r)) :
    Link (combine159 (combine159 a b d) c e) (combine159 a (combine159 b c l) r) := by
  have mid : Link (preLeg R d ≫ postLeg c U ≫ e)
      (postLeg (postLeg c G) F ≫ postLeg l F ≫ r) :=
    linkChain (fixed (α_ _ _ _).symm)
      (linkChain (linkPair (fixed (swapCell c d).symm) (keep e))
        (linkChain (fixed (α_ _ _ _)) (linkPair (unshift (postTwice c G F)) z)))
  have tail : Link (preLeg R (postLeg b F ≫ d) ≫ postLeg c U ≫ e)
      (postLeg (preLeg R b) F ≫ postLeg (postLeg c G) F ≫ postLeg l F ≫ r) := by
    exact linkChain (linkPair (prePair R (postLeg b F) d) (keep _))
      (linkChain (fixed (α_ _ _ _)) (linkPair (mixed R b F) mid))
  have right : Link (postLeg (combine159 b c l) F ≫ r)
      (postLeg (preLeg R b) F ≫ postLeg (postLeg c G) F ≫ postLeg l F ≫ r) :=
    linkChain (linkPair (postPair F (preLeg R b) (postLeg c G ≫ l)) (keep r))
      (linkChain (fixed (α_ _ _ _))
        (linkPair (keep _) (linkChain (linkPair (postPair F (postLeg c G) l) (keep r))
          (fixed (α_ _ _ _)))))
  exact linkChain (linkPair (prePair R (preLeg Q a) (postLeg b F ≫ d)) (keep (postLeg c U ≫ e)))
    (linkChain (fixed (α_ _ _ _)) (linkPair (preTwice R Q a) (linkChain tail (unshift right))))
#print axioms across159
end Cells

section Direct
variable {K L M N : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M] [Category.{u} N]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {S : GrothendieckTopology M} {R : GrothendieckTopology N}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : Change J T E) (g : Change T S E) (h : Change S R E)

local notation "δ₀" => KUOS.Architecture.DependentOriginationEtaV145.direct

def stripA159 :=
  sameStrip (beforeStrip (trSite hc h) (directStrip hc f g))
    (beforeStrip (pStart hc h) (outerLink hc f g)) (by simp only [normalStart, normalEnd, normalTr, normalPull, pseudoAssocEq]) rfl
#print axioms stripA159

def stripB159 :=
  sameStrip (directStrip hc (joinSites f g) h)
    (linkPost (lastEnd hc f g) (baseLink hc h)) rfl (by simp only [normalAfter, normalTail, pullJoin, pseudoAssocEq])
#print axioms stripB159

def stripC159 :=
  sameStrip (afterStrip (trSite hc f) (directStrip hc g h))
    (linkPost (lastStart hc f g) (baseLink hc h)) rfl (by simp only [normalLast, normalQ, normalTr, normalTail, pseudoAssocEq])
#print axioms stripC159

def stripD159 :=
  sameStrip (directStrip hc f (joinSites g h))
    (beforeStrip (pEnd h) (outerLink hc f g)) (by simp only [normalEnd, normalPull, pullJoin, pseudoAssocEq]) rfl
#print axioms stripD159

def rotate159 :
    Link (preLeg (trSite hc h) (δ₀ hc f g) ≫ δ₀ hc (joinSites f g) h)
      (postLeg (δ₀ hc g h) (trSite hc f) ≫ δ₀ hc f (joinSites g h)) :=
  linkChain (linkPair (stripA159 hc f g h) (stripB159 hc f g h))
    (linkChain (fixed (swapCell (firstLeg hc h) (thirdLeg hc f g)).symm)
      (unshift (linkPair (stripC159 hc f g h) (stripD159 hc f g h))))
#print axioms rotate159
end Direct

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


section Decisions
variable {M : Type} [Fintype M] (ok : M → Prop) [DecidablePred ok]

def candidates159 : Finset M := Finset.univ.filter ok
#print axioms candidates159

theorem single159 : (candidates159 ok).card = 1 ↔ ∃! m, ok m := by
  classical
  rw [Finset.card_eq_one]
  constructor
  · rintro ⟨m,h⟩
    have w (k : M) : ok k ↔ k = m := by
      have e : k ∈ candidates159 ok ↔ k ∈ ({m} : Finset M) := by rw [h]
      simpa [candidates159] using e
    exact ⟨m,(w m).mpr rfl,fun k => (w k).mp⟩
  · rintro ⟨m,hm,h⟩
    refine ⟨m,?_⟩
    ext k
    simp only [candidates159,Finset.mem_filter,Finset.mem_univ,true_and,Finset.mem_singleton]
    exact ⟨h k,fun e => e.symm ▸ hm⟩
#print axioms single159

theorem absent159 : (candidates159 ok).card = 0 ↔ ∀ m, ¬ ok m := by
  simp [candidates159,Finset.filter_eq_empty_iff]
#print axioms absent159
end Decisions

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


theorem decision159 [∀ Y Z : B, Fintype (o Y ⟶ o Z)]
    (test : ∀ {Y Z : B}, (Y ⟶ Z) → (o Y ⟶ o Z) → Prop)
    [dec : ∀ {Y Z : B} (f : Y ⟶ Z), DecidablePred (test f)]
    (spec : ∀ {Y Z : B} (f : Y ⟶ Z) (a : o Y ⟶ o Z),
      test f a ↔ Read₀ (@code Y Z a) = Read₀ (data f))
    (one : ∀ {Y Z : B} (f : Y ⟶ Z), (candidates159 (test f)).card = 1)
    (unit : ∀ Y : B, Read₀ (@code Y Y (𝟙 (o Y))) = Read₀ (data (𝟙 Y)))
    (comp : ∀ {Y Z W : B} (f : Y ⟶ Z) (g : Z ⟶ W) (a : o Y ⟶ o Z) (b : o Z ⟶ o W),
      Read₀ (@code Y Z a) = Read₀ (data f) → Read₀ (@code Z W b) = Read₀ (data g) →
      Read₀ (@code Y W (a ≫ b)) = Read₀ (data (f ≫ g)))
    (compare : ∀ {Y Z : A} (f : Y ⟶ Z),
      Read₀ (@code (F.obj Y) (F.obj Z) ((e Y).inv ≫ f ≫ (e Z).hom)) = Read₀ (data (F.map f))) :
    SelectedV7135Local F ∧
    ∃ L : B ⥤ A, Nonempty (𝟭 A ≅ F ⋙ L) ∧
      ∀ (Z : Type) [Category.{0} Z] (O : A ⥤ Z), Nonempty (O ≅ F ⋙ (L ⋙ O)) := by
  have ex {Y Z : B} (f : Y ⟶ Z) := (single159 (test f)).mp (one f)
  refine recover158 i live keep F o e (@code) (@data) ?_ ?_ unit comp compare
  · intro Y Z f a b ha hb
    exact (ex f).unique ((spec f a).mpr ha) ((spec f b).mpr hb)
  · intro Y Z f
    obtain ⟨a,h,_⟩ := ex f
    exact ⟨a,(spec f a).mp h⟩
#print axioms decision159
end Dynamic

section Async
variable {I : Type} [DecidableEq I] (live : I → Finset ℕ) (N : ℕ)
  (old relay next : ℕ → I) (send ack : ℕ → ℕ)

def owner159 (t n : ℕ) := if t < send n then old n else if t < ack n then relay n else next n
#print axioms owner159

def active159 (t : ℕ) := (Finset.range N).image (owner159 old relay next send ack t)
#print axioms active159

theorem async159 (w : I → ℕ) (cap t : ℕ)
    (ho : ∀ n < N, n ∈ live (old n)) (hr : ∀ n < N, n ∈ live (relay n))
    (hn : ∀ n < N, n ∈ live (next n))
    (fit : (∑ n ∈ Finset.range N, max (w (old n)) (max (w (relay n)) (w (next n)))) ≤ cap) :
    gaps live (active159 N old relay next send ack t) N = ∅ ∧
    (∑ k ∈ active159 N old relay next send ack t, w k) ≤ cap := by
  constructor
  · apply (covers _ _ _).mpr
    intro n h
    refine ⟨owner159 old relay next send ack t n,Finset.mem_image.mpr ⟨n,Finset.mem_range.mpr h,rfl⟩,?_⟩
    unfold owner159
    split
    · exact ho n h
    · split
      · exact hr n h
      · exact hn n h
  · refine (imageBudget158 _ _ w).trans (le_trans (Finset.sum_le_sum ?_) fit)
    intro n _
    unfold owner159
    split
    · exact le_max_left _ _
    · split
      · exact le_trans (le_max_left _ _) (le_max_right _ _)
      · exact le_trans (le_max_right _ _) (le_max_right _ _)
#print axioms async159

theorem delivered159 (ordered : ∀ n < N, send n ≤ ack n) (t : ℕ)
    (done : ∀ n < N, ack n ≤ t) :
    active159 N old relay next send ack t = (Finset.range N).image next := by
  apply Finset.image_congr
  intro n hn
  have h := Finset.mem_range.mp hn
  simp only [owner159,if_neg (not_lt.mpr ((ordered n h).trans (done n h))),
    if_neg (not_lt.mpr (done n h))]
#print axioms delivered159
end Async

section Time
variable (sample lag : ℕ → ℕ) (fresh : ∀ t, sample t ≤ t ∧ t ≤ sample t + lag t)

include fresh in
theorem error159 (d : ℕ → ℕ) (v : ℕ) (step : ∀ n, d (n+1) ≤ d n + v ∧ d n ≤ d (n+1) + v)
    (t : ℕ) : d t ≤ d (sample t) + lag t * v ∧ d (sample t) ≤ d t + lag t * v := by
  obtain ⟨lo,hi⟩ := fresh t
  have b (m : ℕ) : d (sample t + m) ≤ d (sample t) + m * v ∧
      d (sample t) ≤ d (sample t + m) + m * v := by
    induction m with
    | zero => simp
    | succ m ih =>
      have s := step (sample t + m)
      rw [← Nat.add_assoc,Nat.succ_mul]
      omega
  have h := b (t - sample t)
  rw [Nat.add_sub_of_le lo] at h
  have le := Nat.mul_le_mul_right v (show t - sample t ≤ lag t by omega)
  omega
#print axioms error159

theorem cofinal159 :
    (∀ n, ∃ T, ∀ t ≥ T, n ≤ sample t) ↔
    (∀ (d : ℕ → Bool) (b : Bool), (∃ n, ∀ k ≥ n, d k = b) → ∃ T, ∀ t ≥ T, d (sample t) = b) := by
  constructor
  · rintro h d b ⟨n,e⟩
    obtain ⟨T,hT⟩ := h n
    exact ⟨T,fun t ht => e _ (hT t ht)⟩
  · intro h n
    obtain ⟨T,hT⟩ := h (fun k => decide (n ≤ k)) true ⟨n,fun k hk => decide_eq_true hk⟩
    exact ⟨T,fun t ht => of_decide_eq_true (hT t ht)⟩
#print axioms cofinal159
end Time

section Towers
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)

structure Tower159 (H : ∀ n, B (n+1) ⥤ B n) where
  obj : ∀ n, B n
  glue : ∀ n, obj n ≅ (H n).obj (obj (n+1))
#print axioms Tower159

abbrev Arrows159 (p q : Tower159 H) :=
  { a : ∀ n, p.obj n ⟶ q.obj n // ∀ n, a n ≫ (q.glue n).hom =
      (p.glue n).hom ≫ (H n).map (a (n+1)) }
#print axioms Arrows159

instance cat159 : Category.{0} (Tower159 H) where
  Hom := Arrows159 H
  id p := ⟨fun n => 𝟙 (p.obj n),by intro n; simp⟩
  comp a b := ⟨fun n => a.val n ≫ b.val n,by
    intro n
    rw [Category.assoc,b.property,← Category.assoc,a.property,Category.assoc,Functor.map_comp]⟩
  id_comp a := by apply Subtype.ext; funext n; exact Category.id_comp (a.val n)
  comp_id a := by apply Subtype.ext; funext n; exact Category.comp_id (a.val n)
  assoc a b c := by apply Subtype.ext; funext n; exact Category.assoc (a.val n) (b.val n) (c.val n)
#print axioms cat159

def project159 (n : ℕ) : Tower159 H ⥤ B n where
  obj p := p.obj n
  map a := a.val n
  map_id _ := rfl
  map_comp _ _ := rfl
#print axioms project159

variable {A : Type} [Category.{0} A] (O : ∀ n, A ⥤ B n) (e : ∀ n, O n ≅ O (n+1) ⋙ H n)

def lift159 : A ⥤ Tower159 H where
  obj x := ⟨fun n => (O n).obj x,fun n => (e n).app x⟩
  map f := ⟨fun n => (O n).map f,fun n => (e n).hom.naturality f⟩
  map_id x := by apply Subtype.ext; funext n; exact (O n).map_id x
  map_comp f g := by apply Subtype.ext; funext n; exact (O n).map_comp f g
#print axioms lift159

def projection159 (n : ℕ) : O n ≅ lift159 H O e ⋙ project159 H n :=
  NatIso.ofComponents (fun _ => Iso.refl _) (by
    intro x y f
    change (O n).map f ≫ 𝟙 _ = 𝟙 _ ≫ (O n).map f
    rw [Category.comp_id,Category.id_comp])
#print axioms projection159

variable (Q : ∀ n, A ⥤ B n) (d : ∀ n, Q n ≅ Q (n+1) ⋙ H n)

theorem mediate159 (a : ∀ n, O n ⟶ Q n)
    (comm : ∀ n x, (a n).app x ≫ (d n).hom.app x =
      (e n).hom.app x ≫ (H n).map ((a (n+1)).app x)) :
    ∃! m : lift159 H O e ⟶ lift159 H Q d,
      ∀ n x, (project159 H n).map (m.app x) = (a n).app x := by
  let z : lift159 H O e ⟶ lift159 H Q d := {
    app := fun x => ⟨fun n => (a n).app x,fun n => comm n x⟩
    naturality := by
      intro x y f
      apply Subtype.ext
      funext n
      exact (a n).naturality f }
  refine ⟨z,fun _ _ => rfl,?_⟩
  intro m h
  apply NatTrans.ext
  funext x
  apply Subtype.ext
  funext n
  exact h n x
#print axioms mediate159

include e in
theorem preserve159 (old : SelectedV7135Local (O 0)) :
    SelectedV7135Local (lift159 H O e) :=
  newDescent (O 0) (lift159 H O e) (project159 H 0) (projection159 H O e 0) old
#print axioms preserve159

abbrev strict159 (B : ℕ → Type) (u : ∀ n, B (n+1) → B n) :=
  { x : ∀ n, B n // ∀ n, u n (x (n+1)) = x n }
#print axioms strict159

theorem inverse159 {T : Type} {C : ℕ → Type} (u : ∀ n, C (n+1) → C n)
    (d : ∀ n, T → C n) (ok : ∀ n x, u n (d (n+1) x) = d n x) :
    ∃! L : T → strict159 C u, ∀ n x, (L x).val n = d n x := by
  refine ⟨fun x => ⟨fun n => d n x,fun n => ok n x⟩,fun _ _ => rfl,?_⟩
  intro L h
  funext x
  apply Subtype.ext
  funext n
  exact h n x
#print axioms inverse159

def blind159 (X : A) : A ⥤ Tower159 (B := fun _ => A) (fun _ => 𝟭 A) :=
  lift159 (B := fun _ => A) (fun _ => 𝟭 A) (fun _ => (Functor.const A).obj X)
    (fun _ => (Functor.rightUnitor ((Functor.const A).obj X)).symm)
#print axioms blind159

theorem blindLoss159 {X : A} (p q : X ⟶ X) :
    ¬ retainsFork ((blind159 X).map p) ((blind159 X).map q) := by
  have e : (blind159 X).map p = (blind159 X).map q := by
    apply Subtype.ext
    funext n
    rfl
  intro h
  exact h.2.2.2.1 (by rw [e])
#print axioms blindLoss159
end Towers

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







theorem five159 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      ∀ (B : ℕ → Type) [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
        (O : ∀ n, Space₅ f f ⥤ B n) (e : ∀ n, O n ≅ O (n+1) ⋙ H n),
        SelectedV7135Local (O 0) →
        retainsFork ((lift159 H O e).map i.val.1) ((lift159 H O e).map i.val.2) ∧
        ∀ (D Y : Type) [Category.{0} D] [Category.{0} Y] (j : D ⥤ Y) (Q : D ⥤ Space₅ f f),
          ¬ fills j (Q ⋙ lift159 H O e) ↔ ¬ fills j Q := by
  obtain ⟨X,i,h,_,_⟩ := genuineJoint f
  refine ⟨X,i,h,?_⟩
  intro B inst H O e old
  have loc := preserve159 H O e old
  refine ⟨forkTransport _ _ _ loc i.property.2.2,?_⟩
  intro D Y c d j Q
  obtain ⟨L,⟨z⟩⟩ := (selectedV7135Retract (lift159 H O e)).mp loc
  exact not_congr (reflectFill j Q (lift159 H O e) L z.symm)
#print axioms five159

theorem noGo159 {r s : Rte} (f : Tri r s) :
    ∃ (X : Space₅ f f) (i : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      retainsFork i.val.1 i.val.2 ∧
      ¬ retainsFork ((blind159 X).map i.val.1) ((blind159 X).map i.val.2) := by
  obtain ⟨X,i,h,_,_⟩ := genuineJoint f
  exact ⟨X,i,h,blindLoss159 _ _⟩
#print axioms noGo159
end Native
end Incidence
section Syntax
variable (Rel : ∀ {i j : ℕ}, DependentOriginationEtaV158.Bracket i j → DependentOriginationEtaV158.Bracket i j → Prop)
  (refl' : ∀ {i j} (x : DependentOriginationEtaV158.Bracket i j), Rel x x)
  (sym' : ∀ {i j} {x y : DependentOriginationEtaV158.Bracket i j}, Rel x y → Rel y x)
  (trans' : ∀ {i j} {x y z : DependentOriginationEtaV158.Bracket i j}, Rel x y → Rel y z → Rel x z)
  (pair' : ∀ {i j k} {x x' : DependentOriginationEtaV158.Bracket i j} {y y' : DependentOriginationEtaV158.Bracket j k},
    Rel x x' → Rel y y' → Rel (.fork x y) (.fork x' y'))
  (rot' : ∀ {i j k l} (x : DependentOriginationEtaV158.Bracket i j) (y : DependentOriginationEtaV158.Bracket j k) (z : DependentOriginationEtaV158.Bracket k l),
    Rel (.fork (.fork x y) z) (.fork x (.fork y z)))

include refl' trans' pair' rot' in
theorem peel159 {i j : ℕ} (x : DependentOriginationEtaV158.Bracket i j) (big : i+1 < j) :
    ∃ t : DependentOriginationEtaV158.Bracket (i+1) j, Rel x (.fork (.tip i) t) := by
  induction x with
  | tip => omega
  | @fork i j k a b ia _ib =>
    have ha := span158 a
    by_cases e : j = i+1
    · subst j
      have eq : a = .tip i := by
        cases a with
        | tip => rfl
        | fork u v =>
          have hu := span158 u
          have hv := span158 v
          omega
      subst a
      exact ⟨b,refl' _⟩
    obtain ⟨t,h⟩ := ia (by omega)
    exact ⟨.fork t b,trans' (pair' h (refl' b)) (rot' _ _ _)⟩
#print axioms peel159

include refl' sym' trans' pair' rot' in
theorem connected159 {i j : ℕ} (x y : DependentOriginationEtaV158.Bracket i j) : Rel x y := by
  suffices ∀ n i j : ℕ, j - i ≤ n → ∀ x y : DependentOriginationEtaV158.Bracket i j, Rel x y from
    this (j-i) i j le_rfl x y
  intro n
  induction n with
  | zero =>
    intro i j h x y
    have := span158 x
    omega
  | succ n ih =>
    intro i j h x y
    have w := span158 x
    by_cases e : j = i+1
    · subst j
      have eq (b : DependentOriginationEtaV158.Bracket i (i+1)) : b = .tip i := by
        cases b with
        | tip => rfl
        | fork u v =>
          have h₁ := span158 u
          have h₂ := span158 v
          omega
      rw [eq x,eq y]
      exact refl' _
    obtain ⟨a,ha⟩ := peel159 (@Rel) (@refl') (@trans') (@pair') (@rot') x (by omega)
    obtain ⟨b,hb⟩ := peel159 (@Rel) (@refl') (@trans') (@pair') (@rot') y (by omega)
    exact trans' ha (trans' (pair' (refl' _) (ih (i+1) j (by omega) a b)) (sym' hb))
#print axioms connected159
end Syntax

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)


local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

theorem mpr159 {A B : Sort v} (e : A = B) (x : B) : HEq x (Eq.mpr e x) := by
  subst B
  rfl
#print axioms mpr159

def pathLink159 (x : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) : Link (raw158 hc f x) (path158 hc f x h) := by
  have e : HEq (raw158 hc f x) (path158 hc f x h) := by
    delta path158
    exact HEq.trans (mpr159 _ _) (mpr159 _ _)
  exact ⟨⟨normal158 (source158 hc f) x⟩,⟨congrArg (trSite hc) (normal158 (site158 f) x)⟩,
    eqToIso (moveOfHEq (normal158 (source158 hc f) x) (congrArg (trSite hc) (normal158 (site158 f) x)) e)⟩
#print axioms pathLink159

structure Bundle159 {A B : Type u} [Category.{u} A] [Category.{u} B]
    (hc : SmallCocomplete.{u} E) (T : GrothendieckTopology A) (S : GrothendieckTopology B) where
  change : Change T S E
  src : Pseudofunctor (Extensions S E) (Extensions T E)
  leg : src ⟶ trSite hc change
#print axioms Bundle159



set_option maxHeartbeats 220000
set_option backward.isDefEq.respectTransparency true

def fuse159 (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k)) : Bundle159 hc (J i) (J k) :=
  ⟨joinSites x.change y.change,y.src.comp x.src,combine159 x.leg y.leg (δ₁ hc x.change y.change)⟩
#print axioms fuse159

def related159 (x y : Bundle159 hc (J i) (J j)) := Nonempty (Link x.leg y.leg)
#print axioms related159

def turned159 (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k)) (z : Bundle159 hc (J k) (J l)) :=
  across159 (W := Extensions (J l) E) (X := Extensions (J k) E)
    (Y := Extensions (J j) E) (Z := Extensions (J i) E)
    (P := x.src) (Q := y.src) (R := z.src)
    (F := trSite hc x.change) (G := trSite hc y.change) (H := trSite hc z.change)
    (U := trSite hc (joinSites x.change y.change)) (V := trSite hc (joinSites y.change z.change))
    (D := trSite hc (joinSites (joinSites x.change y.change) z.change))
    (D' := trSite hc (joinSites x.change (joinSites y.change z.change)))
    x.leg y.leg z.leg
    (δ₁ hc x.change y.change) (δ₁ hc (joinSites x.change y.change) z.change)
    (δ₁ hc y.change z.change) (δ₁ hc x.change (joinSites y.change z.change))
    (rotate159 hc x.change y.change z.change)
#print axioms turned159

theorem turn159 (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k)) (z : Bundle159 hc (J k) (J l)) :
    related159 hc (fuse159 hc (fuse159 hc x y) z) (fuse159 hc x (fuse159 hc y z)) :=
  ⟨turned159 hc x y z⟩
#print axioms turn159

theorem beside159 (x x' : Bundle159 hc (J i) (J j)) (y y' : Bundle159 hc (J j) (J k))
    (s : x.change = x'.change) (t' : y.change = y'.change)
    (a : related159 hc x x') (b : related159 hc y y') :
    related159 hc (fuse159 hc x y) (fuse159 hc x' y') := by
  obtain ⟨a⟩ := a
  obtain ⟨b⟩ := b
  have d : Link (δ₁ hc x.change y.change) (δ₁ hc x'.change y'.change) := by
    rw [s,t']
    exact keep _
  have l := linkChain (linkPre y.src a) (changePre (p' := y'.leg) b.1.down x'.leg)
  have r := linkChain (linkPost (trSite hc x.change) b) (changePost (q' := 𝟙 (trSite hc x'.change)) a.2.1.down y'.leg)
  have h := linkPair l (linkPair r d)
  exact ⟨h⟩
#print axioms beside159

def gather159 : ∀ {i j}, DependentOriginationEtaV158.Bracket i j → Bundle159 hc (J i) (J j)
  | _, _, .tip n => ⟨f n,trSite hc (f n),leaf hc (f n)⟩
  | _, _, .fork x y => fuse159 hc (gather159 x) (gather159 y)
#print axioms gather159

theorem gatherFork159 (x : DependentOriginationEtaV158.Bracket i j)
    (y : DependentOriginationEtaV158.Bracket j k) :
    gather159 hc f (.fork x y) = fuse159 hc (gather159 hc f x) (gather159 hc f y) := rfl
#print axioms gatherFork159

theorem base159 (x : DependentOriginationEtaV158.Bracket i j) :
    (gather159 hc f x).change = fold158 (site158 f) x := by
  induction x with
  | tip => rfl
  | fork a b ha hb =>
    rw [gatherFork159,fold158,← ha,← hb]
    rfl
#print axioms base159

theorem source159 (x : DependentOriginationEtaV158.Bracket i j) :
    (gather159 hc f x).src = fold158 (source158 hc f) x := by
  induction x with
  | tip => rfl
  | fork a b ha hb =>
    rw [gatherFork159,fold158,← ha,← hb]
    rfl
#print axioms source159

theorem allRaw159 (x y : DependentOriginationEtaV158.Bracket i j) :
    related159 hc (gather159 hc f x) (gather159 hc f y) := by
  refine connected159 (fun {_ _} p q => related159 hc (gather159 hc f p) (gather159 hc f q))
    (fun _ => ⟨keep _⟩) ?_ ?_ ?_ ?_ x y
  · rintro _ _ _ _ ⟨a⟩
    exact ⟨unshift a⟩
  · rintro _ _ _ _ _ ⟨a⟩ ⟨b⟩
    exact ⟨linkChain a b⟩
  · intro i j k p q a b hp ha
    rw [gatherFork159,gatherFork159]
    exact beside159 hc (gather159 hc f p) (gather159 hc f q) (gather159 hc f a) (gather159 hc f b) 
      ((base159 hc f p).trans ((overlap158 (site158 f) p q).trans (base159 hc f q).symm))
      ((base159 hc f a).trans ((overlap158 (site158 f) a b).trans (base159 hc f b).symm)) hp ha
  · intro i j k l p q r
    rw [gatherFork159,gatherFork159,gatherFork159,gatherFork159]
    exact turn159 hc (gather159 hc f p) (gather159 hc f q) (gather159 hc f r)
#print axioms allRaw159

def path159 (x : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) :
    prefix158 (source158 hc f) i j h ⟶ trSite hc (prefix158 (site158 f) i j h) :=
  movePath ((source159 hc f x).trans (normal158 (source158 hc f) x))
    (congrArg (trSite hc) ((base159 hc f x).trans (normal158 (site158 f) x))) (gather159 hc f x).leg
#print axioms path159

def shift159 (x : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) :
    Link (gather159 hc f x).leg (path159 hc f x h) :=
  shift ((source159 hc f x).trans (normal158 (source158 hc f) x))
    (congrArg (trSite hc) ((base159 hc f x).trans (normal158 (site158 f) x))) (gather159 hc f x).leg
#print axioms shift159

def compare159 (x y : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) :
    path159 hc f x h ≅ path159 hc f y h :=
  realizeLink (linkChain (unshift (shift159 hc f x h))
    (linkChain (Classical.choice (allRaw159 hc f x y)) (shift159 hc f y h)))
#print axioms compare159

def frame159 (x : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j)
    (y : DependentOriginationEtaV158.Bracket i j) : Frame (path159 hc f y h) (path159 hc f x h) :=
  canonicalFrame (compare159 hc f y x h)
#print axioms frame159

theorem universal159 (x : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) :
    ∀ y z, ∃! p : path159 hc f y h ≅ path159 hc f z h, Framed (frame159 hc f x h) y z p :=
  framedUnique (frame159 hc f x h)
#print axioms universal159

theorem observed159 (x y : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) :
    Nonempty (Observed (path159 hc f x h) (path159 hc f y h)) ∧
    (∀ z : Observed (path159 hc f x h) (path159 hc f y h),
      ∃! p : path159 hc f x h ≅ path159 hc f y h, restrictIso p = z) :=
  ⟨⟨restrictIso (compare159 hc f x y h)⟩,fun z => uniqueObserved z⟩
#print axioms observed159

theorem coherent159 (r x y z : DependentOriginationEtaV158.Bracket i j) (h : i ≤ j) :
    edge (frame159 hc f r h x) (frame159 hc f r h y) ≪≫
      edge (frame159 hc f r h y) (frame159 hc f r h z) =
        edge (frame159 hc f r h x) (frame159 hc f r h z) := by
  apply Iso.ext
  exact normalizedTriangle _ _ _
#print axioms coherent159
end Sites

end
end KUOS.Architecture.DependentOriginationEtaV159
