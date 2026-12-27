import KUOS.Architecture.DependentOriginationEtaV168

/-! Rotation diamonds, fully faithful towers, countable branching and batched recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV168Supplement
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

section Cells
universe a₀ b₀ c₀
variable {D : Type u} [Bicategory.{w,v} D] {A B C : D}

theorem rightKeepS {a b : A ⟶ B} (p : a ≅ b) :
    linkChain (fixed p) (keep b) = fixed p := by
  exact congrArg fixed (show p ≪≫ Iso.refl b = p by apply Iso.ext; simp)
#print axioms rightKeepS

theorem bothKeepS (a : A ⟶ B) (b : B ⟶ C) :
    linkPair (keep a) (keep b) = keep (a ≫ b) := by
  exact congrArg fixed (show Bicategory.whiskerRightIso (Iso.refl a) b ≪≫
    Bicategory.whiskerLeftIso a (Iso.refl b) = Iso.refl _ by apply Iso.ext; simp)
#print axioms bothKeepS

theorem postKeepS {Y : Type t} [Bicategory.{l,w} Y] {P Q : Pseudofunctor D Y}
    {Z : Type a₀} [Bicategory.{b₀,c₀} Z] (H : Pseudofunctor Y Z) (a : P ⟶ Q) :
    (StrongTransPostcomposition.iso H (Iso.refl a) : postLeg a H ≅ postLeg a H) = Iso.refl _ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  exact H.map₂_id (a.app x)
#print axioms postKeepS

end Cells

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket


theorem besideExchangeS (x x' : Bundle159 hc (J i) (J j)) (y y' : Bundle159 hc (J j) (J k))
    (s : x.change = x'.change) (t' : y.change = y'.change)
    (a : Link x.leg x'.leg) (b : Link y.leg y'.leg) :
    linkChain (beside161 hc x x' y y s rfl a (keep _))
      (beside161 hc x' x' y y' rfl t' (keep _) b) =
    linkChain (beside161 hc x x y y' rfl t' (keep _) b)
      (beside161 hc x x' y' y' s rfl a (keep _)) := by
  rcases x with ⟨c,P,u⟩
  rcases x' with ⟨c',P',u'⟩
  rcases y with ⟨d,Q,v⟩
  rcases y' with ⟨d',Q',v'⟩
  change c = c' at s
  change d = d' at t'
  subst c' d'
  obtain ⟨⟨e⟩,⟨_⟩,a⟩ := a
  obtain ⟨⟨e'⟩,⟨_⟩,b⟩ := b
  change P = P' at e
  change Q = Q' at e'
  subst P' Q'
  let F := trSite hc c
  let D := δ₁ hc c d
  let L := preIso Q a
  let R := StrongTransPostcomposition.iso F b
  change linkChain
    (linkPair (linkChain (fixed L) (keep _))
      (linkPair (linkChain (fixed (StrongTransPostcomposition.iso F (Iso.refl v))) (keep _)) (keep D)))
    (linkPair (linkChain (fixed (preIso Q (Iso.refl u'))) (keep _))
      (linkPair (linkChain (fixed R) (keep _)) (keep D))) =
    linkChain
    (linkPair (linkChain (fixed (preIso Q (Iso.refl u))) (keep _))
      (linkPair (linkChain (fixed R) (keep _)) (keep D)))
    (linkPair (linkChain (fixed L) (keep _))
      (linkPair (linkChain (fixed (StrongTransPostcomposition.iso F (Iso.refl v'))) (keep _)) (keep D)))
  have l (z : P ⟶ F) : preIso Q (Iso.refl z) = Iso.refl _ := by
    apply Iso.ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro t
    rfl
  simp only [rightKeepS,postKeepS,l]
  have r (z : Q ⟶ trSite hc d) :
      linkPair (fixed (Iso.refl (postLeg z F))) (keep D) = keep (postLeg z F ≫ D) :=
    bothKeepS _ _
  rw [show linkPair (fixed (Iso.refl (StrongTransPostcomposition.strongTrans F v))) (keep D) =
    keep (postLeg v F ≫ D) from r v, show linkPair (fixed (Iso.refl (StrongTransPostcomposition.strongTrans F v'))) (keep D) =
    keep (postLeg v' F ≫ D) from r v']
  exact exchange168 L (Bicategory.whiskerRightIso R D ≪≫
    Bicategory.whiskerLeftIso (postLeg v' F) (Iso.refl D))
#print axioms besideExchangeS

theorem leftS {a a' : Br i j} (u : Spin161 a a') (b : Br j k) :
    spinLink161 hc f (.left u b) =
      beside161 hc (gather159 hc f a) (gather159 hc f a') (gather159 hc f b) (gather159 hc f b)
        (change161 hc f a a') rfl (spinLink161 hc f u) (keep _) := rfl
#print axioms leftS

theorem rightS (a : Br i j) {b b' : Br j k} (v : Spin161 b b') :
    spinLink161 hc f (.right a v) =
      beside161 hc (gather159 hc f a) (gather159 hc f a) (gather159 hc f b) (gather159 hc f b')
        rfl (change161 hc f b b') (keep _) (spinLink161 hc f v) := rfl
#print axioms rightS

theorem independentSquareS (h : i ≤ k) {a a' : Br i j} {b b' : Br j k}
    (u : Spin161 a a') (v : Spin161 b b') :
    spin161 hc f h (.left u b) ≪≫ spin161 hc f h (.right a' v) =
      spin161 hc f h (.right a v) ≪≫ spin161 hc f h (.left u b') := by
  rw [rawSquare168 hc f h, leftS, rightS, rightS, leftS]
  exact besideExchangeS hc (gather159 hc f a) (gather159 hc f a')
    (gather159 hc f b) (gather159 hc f b') (change161 hc f a a') (change161 hc f b b')
    (spinLink161 hc f u) (spinLink161 hc f v)
#print axioms independentSquareS

theorem pentagonS {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m) :
    (linkChain (spinLink161 hc f (.top (.fork a b) c d)) (spinLink161 hc f (.top a b (.fork c d))) =
      linkChain (spinLink161 hc f (.left (.top a b c) d))
        (linkChain (spinLink161 hc f (.top a (.fork b c) d))
          (spinLink161 hc f (.right a (.top b c d))))) ↔
    point163 hc f h
      (spin161 hc f h (.top (.fork a b) c d) ≪≫ spin161 hc f h (.top a b (.fork c d)))
      (spin161 hc f h (.left (.top a b c) d) ≪≫ spin161 hc f h (.top a (.fork b c) d) ≪≫
        spin161 hc f h (.right a (.top b c d))) := by
  rw [detect163,rawPentagon168]
#print axioms pentagonS

end Sites

section Towers
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  [∀ n, (H n).Full]

def propagateS (P Q : Tower159 H) (a : P.obj 0 ⟶ Q.obj 0) :
    ∀ n, P.obj n ⟶ Q.obj n
  | 0 => a
  | n+1 => (H n).preimage ((P.glue n).inv ≫ propagateS P Q a n ≫ (Q.glue n).hom)
#print axioms propagateS

def liftArrowS (P Q : Tower159 H) (a : P.obj 0 ⟶ Q.obj 0) : P ⟶ Q :=
  ⟨propagateS H P Q a,by
    intro n
    rw [propagateS,Functor.map_preimage,Iso.hom_inv_id_assoc]⟩
#print axioms liftArrowS

variable [∀ n, (H n).Faithful]

theorem determinedS (P Q : Tower159 H) (a : P ⟶ Q) :
    liftArrowS H P Q (a.val 0) = a := by
  apply Subtype.ext
  funext n
  change propagateS H P Q (a.val 0) n = a.val n
  induction n with
  | zero => rfl
  | succ n ih =>
    apply (H n).map_injective
    rw [propagateS,Functor.map_preimage,ih,a.property,Iso.inv_hom_id_assoc]
#print axioms determinedS

theorem zeroS (P Q : Tower159 H) : Function.Bijective (fun a : P ⟶ Q => a.val 0) := by
  constructor
  · intro a b h
    exact (determinedS H P Q a).symm.trans ((congrArg (liftArrowS H P Q) h).trans
      (determinedS H P Q b))
  · exact fun a => ⟨liftArrowS H P Q a,rfl⟩
#print axioms zeroS

def extendIsoS (P Q : Tower159 H) (a : P.obj 0 ≅ Q.obj 0) : P ≅ Q where
  hom := liftArrowS H P Q a.hom
  inv := liftArrowS H Q P a.inv
  hom_inv_id := (zeroS H P P).1 a.hom_inv_id
  inv_hom_id := (zeroS H Q Q).1 a.inv_hom_id
#print axioms extendIsoS

end Towers

section Represent
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem stageZeroS {L : D} (P : View166 X d L) :
    (∀ T, (cone167 X d P T).IsEquivalence) ↔
    ∀ T, (∀ Q : View166 X d T, ∃ a : T ⟶ L, Nonempty (a ≫ P.obj 0 ≅ Q.obj 0)) ∧
      ∀ a b : T ⟶ L, Function.Bijective (fun e : a ⟶ b => e ▷ P.obj 0) := by
  rw [represent167]
  constructor
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    constructor
    · intro Q
      obtain ⟨a,⟨e⟩⟩ := obj Q
      exact ⟨a,⟨(project159 (transition161 X d T) 0).mapIso e⟩⟩
    · intro a b
      exact (zeroS (transition161 X d T) ((pull166 X d a).obj P)
        ((pull166 X d b).obj P)).comp (arr a b)
  · intro h T
    obtain ⟨obj,arr⟩ := h T
    constructor
    · intro Q
      obtain ⟨a,⟨e⟩⟩ := obj Q
      exact ⟨a,⟨extendIsoS (transition161 X d T) ((pull166 X d a).obj P) Q e⟩⟩
    · intro a b
      constructor
      · intro e f h'
        exact (arr a b).1 (congrArg (fun z : (pull166 X d a).obj P ⟶
          (pull166 X d b).obj P => z.val 0) h')
      · intro m
        obtain ⟨e,he⟩ := (arr a b).2 (m.val 0)
        exact ⟨e,(zeroS (transition161 X d T) _ _).1 he⟩
#print axioms stageZeroS

end Represent

section Paths
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem alphabetS (A : ℕ → Type) [∀ n, Countable (A n)] [∀ n, Nonempty (A n)]
    [∀ n, TopologicalSpace (A n)] :
    ∃ D : (ℕ → ℕ) → ∀ n, A n, Continuous D ∧ Function.Surjective D := by
  classical
  choose f inj using fun n => Countable.exists_injective_nat (A n)
  refine ⟨fun w n => Function.invFun (f n) (w n),?_,?_⟩
  · apply continuous_pi
    intro n
    have c : Continuous (Function.invFun (f n)) := continuous_of_discreteTopology
    exact c.comp (continuous_apply n)
  · intro a
    exact ⟨fun n => f n (a n),funext fun n => Function.leftInverse_invFun (inj n) _⟩
#print axioms alphabetS

theorem countableS (A : ℕ → Type) [∀ n, Countable (A n)] [∀ n, TopologicalSpace (A n)]
    (R : ∀ n, A n → A (n+1) → Prop) (seed : paths168 A R) :
    ∃ D : (ℕ → ℕ) → paths168 A R, Continuous (fun w => (D w).val) ∧
      Function.Surjective D := by
  classical
  let U (n : ℕ) := {x : A n // ∃ s : paths168 A R, s.val n = x}
  letI : ∀ n, Countable (U n) := fun n => by unfold U; infer_instance
  letI : ∀ n, Nonempty (U n) := fun n => ⟨⟨seed.val n,seed,rfl⟩⟩
  letI : ∀ n, TopologicalSpace (U n) := fun _ => ⊥
  haveI : ∀ n, DiscreteTopology (U n) := fun _ => ⟨rfl⟩
  have next (n : ℕ) (x : U n) : ∃ y : U (n+1), R n x.val y.val := by
    obtain ⟨s,h⟩ := x.property
    rw [← h]
    exact ⟨⟨s.val (n+1),s,rfl⟩,s.property n⟩
  let fixStep (n : ℕ) (z : U n × U (n+1)) :=
    if R n z.1.val z.2.val then z.2 else (next n z.1).choose
  obtain ⟨readWord,cont,onto⟩ := alphabetS U
  let seq (w : ℕ → ℕ) : ∀ n, U n :=
    Nat.rec (motive := U) (readWord w 0) (fun n x => fixStep n (x,readWord w (n+1)))
  have correct (w : ℕ → ℕ) (n : ℕ) : R n (seq w n).val (seq w (n+1)).val := by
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
    change readWord w = target at hw
    have eq (n : ℕ) : seq w n = target n := by
      induction n with
      | zero => exact congrFun hw 0
      | succ n ih =>
        change fixStep n (seq w n,readWord w (n+1)) = _
        rw [ih,hw]
        exact if_pos (s.property n)
    refine ⟨w,Subtype.ext ?_⟩
    funext n
    exact congrArg (fun x : U n => x.val) (eq n)
#print axioms countableS

theorem finiteReachS (A : ℕ → Type) [∀ n, TopologicalSpace (A n)] [∀ n, DiscreteTopology (A n)]
    (R : ∀ n, A n → A (n+1) → Prop) (D : (ℕ → Bool) → paths168 A R)
    (cont : Continuous (fun w => (D w).val)) (onto : Function.Surjective (D ∘ code166 i)) (n : ℕ) :
    (Set.range (fun s : paths168 A R => s.val n)).Finite := by
  have c : Continuous (fun w => (D w).val n) := (continuous_apply n).comp cont
  apply (isCompact_range c).finite_of_discrete.subset
  rintro _ ⟨s,rfl⟩
  obtain ⟨w,rfl⟩ := onto s
  exact ⟨code166 i w,rfl⟩
#print axioms finiteReachS

variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

theorem branchS [∀ n, Countable (Edge168 H p q n)] [∀ n, TopologicalSpace (Edge168 H p q n)] :
    (∃ D : (ℕ → ℕ) → paths168 (Edge168 H p q) (match168 H p q),
      Continuous (fun w => (D w).val) ∧ Function.Surjective D) ↔ ¬ retainsFork p q := by
  rw [towerCriterion160 H p q,not_not]
  constructor
  · rintro ⟨D,_⟩
    let s := D (fun _ => 0)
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
    exact countableS _ _ ⟨fun n => ⟨s n,s (n+1),Z.glue n,a.property n,b.property n⟩,fun _ => rfl⟩
#print axioms branchS

end Paths

section Online

theorem commonS {S R : Type} [Fintype R] [Nonempty R] (start : R → S)
    (act : R → ℕ → S → Finset (Finset ℕ) → Finset ℕ × S)
    (legal : ∀ r n s (P : Finset (Finset ℕ)), P.Nonempty → (act r n s P).1 ∈ P)
    (p q K : ℕ) (small : 2*p < 3*q) :
    ∃ (P : ℕ → Finset (Finset ℕ)) (z : R → ℕ → S) (U : R → ℕ → Finset ℕ)
      (V : ℕ → Finset ℕ) (N : ℕ), V 0 = ∅ ∧
      (∀ r, z r 0 = start r ∧ U r 0 = ∅ ∧ ∀ n,
        (U r (n+1), z r (n+1)) = act r n (z r n) (P n) ∧ U r (n+1) ∈ P n) ∧
      (∀ n, V (n+1) ∈ P n) ∧ ∀ r,
      p * total165 (fun _ _ => 0) V N + K < q * total165 (fun _ _ => 0) (U r) N := by
  classical
  let N := K + q + 1
  let M := Fintype.card R
  let space := (Finset.range (N*M+M+1)).image (fun i => ({i} : Finset ℕ))
  have size : space.card = N*M+M+1 := by
    unfold space
    rw [Finset.card_image_of_injective _ (by intro a b e; simpa using e),Finset.card_range]
  let cand (z : R → Finset ℕ × S) := space \ Finset.univ.image (fun r => (z r).1)
  let run : ℕ → R → Finset ℕ × S := Nat.rec (fun r => (∅,start r))
    (fun n z r => act r n (z r).2 (cand z))
  let U (r : R) (n : ℕ) := (run n r).1
  let P (n : ℕ) := cand (run n)
  have hit (r : R) (n : ℕ) : U r (n+1) ∈ P n := by
    apply legal r n (run n r).2 (P n)
    apply Finset.sdiff_nonempty.mpr
    intro h
    have e := Finset.card_le_card h
    have b : (Finset.univ.image (fun r => (run n r).1)).card ≤ M :=
      le_trans Finset.card_image_le (by rw [Finset.card_univ]; exact le_rfl)
    omega
  have singleton (r : R) (n : ℕ) : ∃ a, U r (n+1) = {a} := by
    obtain ⟨a,_,e⟩ := Finset.mem_image.mp (Finset.mem_sdiff.mp (hit r n)).1
    exact ⟨a,e.symm⟩
  have costs (r : R) (n : ℕ) : total165 (fun _ _ => 0) (U r) (n+1) = 3*n+2 := by
    induction n with
    | zero =>
      obtain ⟨a,e⟩ := singleton r 0
      have z : (U r) 0 = ∅ := rfl
      simp [total165,balance165,z,e]
    | succ n ih =>
      obtain ⟨a,e⟩ := singleton r n
      obtain ⟨b,f⟩ := singleton r (n+1)
      have ne : U r (n+1+1) ≠ U r (n+1) := by
        intro e
        exact (Finset.mem_sdiff.mp (hit r (n+1))).2
          (Finset.mem_image.mpr ⟨r,Finset.mem_univ _,e.symm⟩)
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
  let seen := ((Finset.range N) ×ˢ (Finset.univ : Finset R)).image (fun z => U z.2 z.1)
  have fresh : ¬ space ⊆ seen := by
    intro h
    have e := Finset.card_le_card h
    have b : seen.card ≤ N*M := le_trans Finset.card_image_le (by simp [M])
    omega
  obtain ⟨B,hB,unseen⟩ := Finset.not_subset.mp fresh
  let r₀ := Classical.choice (inferInstance : Nonempty R)
  let V (n : ℕ) := if n = 0 then ∅ else if n ≤ N then B else U r₀ n
  refine ⟨P,fun r n => (run n r).2,U,V,N,by simp [V],
    fun r => ⟨rfl,rfl,fun n => ⟨rfl,hit r n⟩⟩,?_,?_⟩
  · intro n
    by_cases le : n+1 ≤ N
    · have e : B ∈ P n := by
        refine Finset.mem_sdiff.mpr ⟨hB,?_⟩
        intro mem
        obtain ⟨r,hr,eq⟩ := Finset.mem_image.mp mem
        exact unseen (Finset.mem_image.mpr ⟨(n,r),Finset.mem_product.mpr
          ⟨Finset.mem_range.mpr le,hr⟩,eq⟩)
      simpa [V,le] using e
    · simpa [V,le] using hit r₀ n
  · intro r
    obtain ⟨a,_,e⟩ := Finset.mem_image.mp hB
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
    have u : total165 (fun _ _ => 0) (U r) N = 3*(K+q)+2 := costs r (K+q)
    rw [costV,u]
    have aux := Nat.mul_le_mul_right N small
    dsimp only [N] at aux ⊢
    nlinarith
#print axioms commonS

variable {I : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire pred : ℕ → Finset I → ℕ) (seed : Finset I)

theorem robustS (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n) (err : ℕ → ℕ)
    (bound : ∀ n A, A ∈ pool n → Nat.dist (wire n A) (pred n A) ≤ err n) (N : ℕ) :
    let U := policy168 pool pred seed
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N +
      5 * ∑ n ∈ Finset.range N, err n := by
  intro U
  have delta (W : ℕ → Finset I) (h : ∀ n, W (n+1) ∈ pool n) (k : ℕ) :
      total165 wire W k ≤ total165 pred W k + ∑ n ∈ Finset.range k, err n ∧
      total165 pred W k ≤ total165 wire W k + ∑ n ∈ Finset.range k, err n := by
    induction k with
    | zero => simp [total165]
    | succ k ih =>
      have e := bound k _ (h k)
      unfold Nat.dist at e
      unfold total165 at ih ⊢
      simp only [Finset.sum_range_succ,balance165]
      omega
  have e := (ratio168 pool pred seed V ok N).2
  have b := (delta U (fun n => (ratio168 pool pred seed V ok n).1) N).1
  have c := (delta V ok N).2
  dsimp only [U] at b ⊢
  omega
#print axioms robustS

end Online

section Capacity
variable {I V : Type} [DecidableEq I] [DecidableEq V] (base : I) (v : V)
  (roster : ℕ → List I) (fault : ℕ → Finset I) (goal : List I) (m : I → Option V)

def backlogS (t : ℕ) := (goal.toFinset.filter
  (fun i => state168 base v roster fault goal m t i ≠ some v)).card
#print axioms backlogS

theorem serviceS (init : ∀ i w, m i = some w → w = v)
    (live : ∀ t, ∃ i ∈ roster t,
      crash161 (state168 base v roster fault goal m t) (fault t) i = some v) (t : ℕ) :
    backlogS base v roster fault goal m (t+1) ≤
      backlogS base v roster fault goal m t + (fault t ∩ goal.toFinset).card - 1 := by
  have h := mobile166 m (events168 base v roster fault goal m) v (fun _ => goal.toFinset)
    init (scheduled168 base v roster fault goal m live) t
  simp only [missing166,replay168,Finset.sdiff_self,Finset.card_empty,Nat.add_zero] at h
  unfold backlogS
  rcases h with h|h
  · change _ + 1 ≤ _ + (fault t ∩ goal.toFinset).card at h
    omega
  · simp [h]
#print axioms serviceS

theorem burstS (init : ∀ i w, m i = some w → w = v)
    (live : ∀ t, ∃ i ∈ roster t,
      crash161 (state168 base v roster fault goal m t) (fault t) i = some v)
    (T k : ℕ) (quiet : ∀ n, T < n → n ≤ T+k → fault n ∩ goal.toFinset = ∅) :
    backlogS base v roster fault goal m (T+k+1) ≤
      backlogS base v roster fault goal m T + (fault T ∩ goal.toFinset).card - (k+1) := by
  induction k with
  | zero => exact serviceS base v roster fault goal m init live T
  | succ k ih =>
    have e := serviceS base v roster fault goal m init live (T+k+1)
    rw [quiet _ (by omega) (by omega),Finset.card_empty] at e
    have h := ih (fun n a b => quiet n a (by omega))
    rw [← Nat.add_assoc]
    omega
#print axioms burstS

theorem variableS (init : ∀ i w, m i = some w → w = v)
    (live : ∀ t, ∃ i ∈ roster t,
      crash161 (state168 base v roster fault goal m t) (fault t) i = some v)
    (T cap : ℕ → ℕ) (step : ∀ n, T (n+1) = T n + cap n + 1)
    (quiet : ∀ n t, T n < t → t < T (n+1) → fault t ∩ goal.toFinset = ∅)
    (room : ∀ n, (fault (T n) ∩ goal.toFinset).card ≤ cap n + 1)
    (N : ℕ) (enough : backlogS base v roster fault goal m (T 0) ≤
      ∑ n ∈ Finset.range N, (cap n + 1 - (fault (T n) ∩ goal.toFinset).card)) :
    ∀ n ≥ N, ∀ i ∈ goal, state168 base v roster fault goal m (T n) i = some v := by
  let slack := fun n => cap n + 1 - (fault (T n) ∩ goal.toFinset).card
  have bound (n : ℕ) : backlogS base v roster fault goal m (T n) ≤
      backlogS base v roster fault goal m (T 0) - ∑ j ∈ Finset.range n, slack j := by
    induction n with
    | zero => simp
    | succ n ih =>
      have b := burstS base v roster fault goal m init live (T n) (cap n)
        (fun t a h => quiet n t a (by rw [step]; omega))
      rw [step,Finset.sum_range_succ]
      have h := room n
      dsimp only [slack] at ih ⊢
      omega
  intro n hn i hi
  have e : (∑ j ∈ Finset.range N, slack j) ≤ ∑ j ∈ Finset.range n, slack j :=
    Finset.sum_le_sum_of_subset (Finset.range_mono hn)
  have b := bound n
  rw [Nat.sub_eq_zero_of_le (le_trans enough e)] at b
  by_contra bad
  unfold backlogS at b
  exact (Nat.not_lt_of_le b) (Finset.card_pos.mpr
    ⟨i,Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr hi,bad⟩⟩)
#print axioms variableS

end Capacity
end
end KUOS.Architecture.DependentOriginationEtaV168Supplement
