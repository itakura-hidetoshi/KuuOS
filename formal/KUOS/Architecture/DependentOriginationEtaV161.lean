import KUOS.Architecture.DependentOriginationEtaV160

/-! Subtree rotations, hom towers, compatible fillings and erasure recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV161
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

section HomTower
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n) (T : D)

def transition161 (n : ℕ) : (T ⟶ X (n+1)) ⥤ (T ⟶ X n) where
  obj a := a ≫ d n
  map f := f ▷ d n
  map_id _ := by simp
  map_comp _ _ := by simp
#print axioms transition161

def universal161 (A : Type) [Category.{0} A] :
    (A ⥤ Tower159 (B := fun n => T ⟶ X n) (transition161 X d T)) ≌ Cone160 (B := fun n => T ⟶ X n) (transition161 X d T) A :=
  universal160 (B := fun n => T ⟶ X n) (transition161 X d T) A
#print axioms universal161
end HomTower

section Fill
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {X : Tower159 H} (p q : X ⟶ X)

structure Local161 (n : ℕ) where
  target : B n
  a : X.obj n ⟶ target
  b : X.obj n ⟶ target
  square : p.val n ≫ a = q.val n ≫ b
#print axioms Local161

structure Extend161 {n : ℕ} (s : Local161 H p q n) (t : Local161 H p q (n+1)) where
  iso : s.target ≅ (H n).obj t.target
  left : s.a ≫ iso.hom = (X.glue n).hom ≫ (H n).map t.a
  right : s.b ≫ iso.hom = (X.glue n).hom ≫ (H n).map t.b
#print axioms Extend161

def viable161 := ∃ S : ∀ n, Local161 H p q n → Prop,
  (∃ s, S 0 s) ∧ ∀ n s, S n s → ∃ t, S (n+1) t ∧ Nonempty (Extend161 H p q s t)
#print axioms viable161

theorem survival161 : ¬ retainsFork p q ↔ viable161 H p q := by
  rw [towerCriterion160 H p q,not_not]
  constructor
  · rintro ⟨Y,a,b,e⟩
    let s : ∀ n, Local161 H p q n := fun n => ⟨Y.obj n,a.val n,b.val n,e n⟩
    refine ⟨fun n t => t = s n,⟨_,rfl⟩,?_⟩
    rintro n _ rfl
    exact ⟨_,rfl,⟨⟨Y.glue n,a.property n,b.property n⟩⟩⟩
  · rintro ⟨S,⟨s,hs⟩,step⟩
    let U := fun n => { t // S n t }
    have h (n : ℕ) (a : U n) : ∃ b : U (n+1), Nonempty (Extend161 H p q a.val b.val) := by
      obtain ⟨t,ht,w⟩ := step n a.val a.property
      exact ⟨⟨t,ht⟩,w⟩
    let seq : ∀ n, U n := Nat.rec (motive := U) ⟨s,hs⟩ (fun n a => Classical.choose (h n a))
    let w : ∀ n, Extend161 H p q (seq n).val (seq (n+1)).val :=
      fun n => Classical.choice (Classical.choose_spec (h n (seq n)))
    exact ⟨⟨fun n => (seq n).val.target,fun n => (w n).iso⟩,
      ⟨fun n => (seq n).val.a,fun n => (w n).left⟩,
      ⟨fun n => (seq n).val.b,fun n => (w n).right⟩,fun n => (seq n).val.square⟩
#print axioms survival161

theorem obstruction161 :
    ((∀ n, SelectedV7133Fill (p.val n) (q.val n)) ∧ retainsFork p q) ↔
      (∀ n, Nonempty (Local161 H p q n)) ∧ ¬ viable161 H p q := by
  rw [← survival161 H p q,not_not]
  apply and_congr_left'
  constructor
  · intro h n
    obtain ⟨Y,a,b,e⟩ := h n
    exact ⟨⟨Y,a,b,e⟩⟩
  · intro h n
    obtain ⟨s⟩ := h n
    exact ⟨s.target,s.a,s.b,s.square⟩
#print axioms obstruction161
end Fill

section Observer
variable {A : Type} [Category.{0} A] {X : A} (p q : X ⟶ X)

def generated161 (A : Type) [Category.{0} A] : A ⥤ (A ⥤ A) :=
  Functor.const A
#print axioms generated161

theorem reflects161 : retainsFork ((generated161 A).map p) ((generated161 A).map q) ↔
    retainsFork p q := by
  constructor
  · intro h
    apply forkEvidence
    apply (apartIff p q).mpr
    rintro ⟨Y,a,b,e⟩
    let F := generated161 A
    exact h.1 ⟨F.obj Y,F.map a,F.map b,(F.map_comp p a).symm.trans ((congrArg F.map e).trans (F.map_comp q b))⟩
  · intro h
    apply forkEvidence
    apply (apartIff _ _).mpr
    rintro ⟨Y,a,b,e⟩
    exact h.1 ⟨Y.obj X,a.app X,b.app X,congrArg (fun z => z.app X) e⟩
#print axioms reflects161
end Observer

section Data
variable {I V : Type} [DecidableEq I]

def send161 (m : I → Option V) (a b i : I) : Option V :=
  match m a with
  | none => m i
  | some v => Function.update m b (some v) i
#print axioms send161

def crash161 (m : I → Option V) (gone : Finset I) (i : I) :=
  if i ∈ gone then none else m i
#print axioms crash161

def run161 (m : I → Option V) (events : ℕ → Finset I × I × I) : ℕ → I → Option V
  | 0 => m
  | n+1 => send161 (crash161 (run161 m events n) (events n).1)
      (events n).2.1 (events n).2.2
#print axioms run161

variable (m : I → Option V) (events : ℕ → Finset I × I × I) (v : V)

theorem integrity161 (init : ∀ i w, m i = some w → w = v) (n : ℕ) :
    ∀ i w, run161 m events n i = some w → w = v := by
  induction n with
  | zero => exact init
  | succ n ih =>
    have ok (i : I) (w : V) (e : crash161 (run161 m events n) (events n).1 i = some w) :
        w = v := by
      unfold crash161 at e
      split at e
      · contradiction
      · exact ih i w e
    intro i w e
    rw [run161,send161] at e
    split at e
    · exact ok _ _ e
    · rename_i z hz
      by_cases h : i = (events n).2.2
      · subst i
        rw [Function.update_self] at e
        exact (Option.some.inj e).symm.trans (ok _ _ hz)
      · rw [Function.update_of_ne h] at e
        exact ok _ _ e
#print axioms integrity161

theorem surviveCrash161 (init : ∀ i w, m i = some w → w = v) (n : ℕ) :
    (∃ i, run161 m events (n+1) i = some v) ↔
      ∃ i, i ∉ (events n).1 ∧ run161 m events n i = some v := by
  rw [run161]
  constructor
  · rintro ⟨i,h⟩
    have aux : ∃ j, crash161 (run161 m events n) (events n).1 j = some v := by
      unfold send161 at h
      split at h
      · exact ⟨i,h⟩
      · rename_i z hz
        by_cases e : i = (events n).2.2
        · subst i
          rw [Function.update_self] at h
          exact ⟨_,hz.trans h⟩
        · rw [Function.update_of_ne e] at h
          exact ⟨i,h⟩
    obtain ⟨j,hj⟩ := aux
    unfold crash161 at hj
    split at hj
    · contradiction
    · exact ⟨j,by assumption,hj⟩
  · rintro ⟨i,hi,w⟩
    have e : crash161 (run161 m events n) (events n).1 i = some v := by simp [crash161,hi,w]
    refine ⟨i,?_⟩
    unfold send161
    split
    · exact e
    · rename_i z hz
      by_cases h : i = (events n).2.2
      · subst i
        rw [Function.update_self]
        unfold crash161 at hz
        split at hz
        · contradiction
        · exact congrArg some (integrity161 m events v init n _ _ hz)
      · rw [Function.update_of_ne h]
        exact e
#print axioms surviveCrash161

theorem restored161 (dest : I) (n : ℕ)
    (src : run161 m events n (events n).2.1 = some v)
    (alive : (events n).2.1 ∉ (events n).1) (target : (events n).2.2 = dest)
    (stable : ∀ k, n < k → dest ∉ (events k).1 ∧ (events k).2.2 ≠ dest) :
    ∀ t, n+1 ≤ t → run161 m events t dest = some v := by
  intro t ht
  induction t, ht using Nat.le_induction with
  | base => rw [← target]; simp [run161,send161,crash161,alive,src]
  | succ k hk ih =>
    obtain ⟨h,g⟩ := stable k hk
    rw [run161,send161]
    split
    · simp [crash161,h,ih]
    · rw [Function.update_of_ne (Ne.symm g)]
      simp [crash161,h,ih]
#print axioms restored161
end Data

section Sites

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : ∀ n, Change (J n) (J (n+1)) E)

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct
variable {i j k l : ℕ}

set_option backward.isDefEq.respectTransparency true
local notation "Br" => DependentOriginationEtaV158.Bracket

inductive Spin161 : ∀ {i j : ℕ}, Br i j → Br i j → Type
  | top {i j k l : ℕ} (a : Br i j) (b : Br j k) (c : Br k l) :
      Spin161 (.fork (.fork a b) c) (.fork a (.fork b c))
  | left {i j k : ℕ} {a b : Br i j} (r : Spin161 a b) (c : Br j k) :
      Spin161 (.fork a c) (.fork b c)
  | right {i j k : ℕ} (c : Br i j) {a b : Br j k} (r : Spin161 a b) :
      Spin161 (.fork c a) (.fork c b)
#print axioms Spin161

def beside161 (x x' : Bundle159 hc (J i) (J j)) (y y' : Bundle159 hc (J j) (J k))
    (s : x.change = x'.change) (t' : y.change = y'.change)
    (a : Link x.leg x'.leg) (b : Link y.leg y'.leg) :
    Link (fuse159 hc x y).leg (fuse159 hc x' y').leg := by
  have d : Link (δ₁ hc x.change y.change) (δ₁ hc x'.change y'.change) := by
    rw [s,t']
    exact keep _
  have l := linkChain (linkPre y.src a) (changePre (p' := y'.leg) b.1.down x'.leg)
  have r := linkChain (linkPost (trSite hc x.change) b) (changePost (q' := 𝟙 (trSite hc x'.change)) a.2.1.down y'.leg)
  have h := linkPair l (linkPair r d)
  exact h
#print axioms beside161

theorem change161 (x y : Br i j) : (gather159 hc f x).change = (gather159 hc f y).change :=
  (base159 hc f x).trans ((overlap158 (site158 f) x y).trans (base159 hc f y).symm)
#print axioms change161

def spinLink161 {x y : Br i j} (s : Spin161 x y) :
    Link (gather159 hc f x).leg (gather159 hc f y).leg := by
  induction s with
  | top a b c =>
    rw [gatherFork159,gatherFork159,gatherFork159,gatherFork159]
    exact turned159 hc (gather159 hc f a) (gather159 hc f b) (gather159 hc f c)
  | @left i j k a b _ c ih =>
    rw [gatherFork159,gatherFork159]
    exact beside161 hc (gather159 hc f a) (gather159 hc f b) (gather159 hc f c)
      (gather159 hc f c) (change161 hc f a b) rfl ih (keep _)
  | @right i j k c a b _ ih =>
    rw [gatherFork159,gatherFork159]
    exact beside161 hc (gather159 hc f c) (gather159 hc f c) (gather159 hc f a)
      (gather159 hc f b) rfl (change161 hc f a b) (keep _) ih
#print axioms spinLink161

def spin161 (h : i ≤ j) {x y : Br i j} (s : Spin161 x y) :
    path159 hc f x h ≅ path159 hc f y h :=
  realizeLink (linkChain (unshift (shift159 hc f x h))
    (linkChain (spinLink161 hc f s) (shift159 hc f y h)))
#print axioms spin161

def move161 (h : i ≤ j) (x y : Br i j) (p : path159 hc f x h ≅ path159 hc f y h) :=
  ∃ s : Spin161 x y, p = spin161 hc f h s
#print axioms move161

inductive Walk161 : ∀ {i j : ℕ}, Br i j → Br i j → Prop
  | step {i j : ℕ} {x y : Br i j} : Spin161 x y → Walk161 x y
  | nil {i j : ℕ} (x : Br i j) : Walk161 x x
  | rev {i j : ℕ} {x y : Br i j} : Walk161 x y → Walk161 y x
  | join {i j : ℕ} {x y z : Br i j} : Walk161 x y → Walk161 y z → Walk161 x z
#print axioms Walk161

theorem leftWalk161 {x x' : Br i j} (p : Walk161 x x') :
    ∀ {k : ℕ} (y : Br j k), Walk161 (.fork x y) (.fork x' y) := by
  induction p with
  | step s => exact fun y => .step (.left s y)
  | nil => exact fun _ => .nil _
  | rev _ ih => exact fun y => .rev (ih y)
  | join _ _ a b => exact fun y => .join (a y) (b y)
#print axioms leftWalk161

theorem rightWalk161 {y y' : Br j k} (p : Walk161 y y') :
    ∀ {i : ℕ} (x : Br i j), Walk161 (.fork x y) (.fork x y') := by
  induction p with
  | step s => exact fun x => .step (.right x s)
  | nil => exact fun _ => .nil _
  | rev _ ih => exact fun x => .rev (ih x)
  | join _ _ a b => exact fun x => .join (a x) (b x)
#print axioms rightWalk161

theorem reach161 (x y : Br i j) (h : i ≤ j) :
    ∃ p, Route160 (move161 hc f h) x y p := by
  have w : Walk161 x y := connected159 (fun {_ _} => Walk161)
    (fun t => .nil t) (fun a => .rev a) (fun a b => .join a b)
    (fun a b => .join (leftWalk161 a _) (rightWalk161 b _)) (fun a b c => .step (.top a b c)) x y
  revert h
  induction w with
  | step s => intro h; exact ⟨_,.atom ⟨s,rfl⟩⟩
  | nil => intro h; exact ⟨_,.idle _⟩
  | rev _ ih =>
    intro h
    obtain ⟨_,u⟩ := ih h
    exact ⟨_,.back u⟩
  | join _ _ a b =>
    intro h
    obtain ⟨_,u⟩ := a h
    obtain ⟨_,v⟩ := b h
    exact ⟨_,.cat u v⟩
#print axioms reach161

theorem flat161 (h : i ≤ j) :
    (∀ x y (p q : path159 hc f x h ≅ path159 hc f y h),
      Route160 (move161 hc f h) x y p → Route160 (move161 hc f h) x y q → p = q) ↔
    (∀ x (z : path159 hc f x h ≅ path159 hc f x h),
      Route160 (move161 hc f h) x x z → restrictIso z = restrictIso (Iso.refl _)) := by
  rw [loops160]
  constructor
  · intro e x z hz
    rw [e x z hz]
  · intro e x z hz
    exact (observedEquiv _ _).injective (e x z hz)
#print axioms flat161

theorem intrinsic161 (h : i ≤ j) (r : Br i j)
    (a : ∀ x : Br i j, path159 hc f x h ≅ path159 hc f r h)
    (walk : ∀ x, Route160 (move161 hc f h) x r (a x)) :
    (∀ x (z : path159 hc f x h ≅ path159 hc f x h),
      Route160 (move161 hc f h) x x z → z = Iso.refl _) ↔
    (∀ x y (s : Spin161 x y), restrictIso (spin161 hc f h s ≪≫ a y) = restrictIso (a x)) := by
  rw [← loops160]
  constructor
  · intro e x y s
    exact congrArg restrictIso (e x r _ _ (.cat (.atom ⟨s,rfl⟩) (walk y)) (walk x))
  · intro e x y p q hp hq
    have law (u v : Br i j) (z : path159 hc f u h ≅ path159 hc f v h)
        (hz : move161 hc f h u v z) : z.hom ≫ (a v).hom = (a u).hom := by
      obtain ⟨s,rfl⟩ := hz
      exact congrArg Iso.hom ((observedEquiv _ _).injective (e u v s))
    exact (potential160 _ a law hp).trans (potential160 _ a law hq).symm
#print axioms intrinsic161
end Sites
end
end KUOS.Architecture.DependentOriginationEtaV161
