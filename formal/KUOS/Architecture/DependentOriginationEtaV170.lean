import KUOS.Architecture.DependentOriginationEtaV169
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff

/-! Pentagon transport, stabilized towers, compact decoding, learning and delivery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV170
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

section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)


theorem actual170 :
    transported32 hc f g h i ≪≫ transported21 hc f g h i ≪≫ transported10 hc f g h i =
      transported34 hc f g h i ≪≫ transported40 hc f g h i :=
  Iso.ext (actualPentagon hc f g h i)
#print axioms actual170

theorem generator170 (A : Extensions V E) (b : Index K) :
    ((restrictIso (transported32 hc f g h i ≪≫ transported21 hc f g h i ≪≫
      transported10 hc f g h i)).hom.as.app A).hom.as.app b =
    ((restrictIso (transported34 hc f g h i ≪≫ transported40 hc f g h i)).hom.as.app A).hom.as.app b := by
  rw [actual170]
#print axioms generator170

end Paths

section Transport
universe a b c d
variable {C : Type a} [Category.{b} C] {D : Type c} [Category.{d} D]
  {P Q R S T : C} {A B M N L : D}

theorem residual170 (F : C ⥤ D)
    (p : P ≅ Q) (q : Q ≅ R) (r : R ≅ S) (s : P ≅ T) (t : T ≅ S)
    (pent : p ≪≫ q ≪≫ r = s ≪≫ t)
    (x : A ≅ B) (y : B ≅ M) (z : M ≅ N) (u : A ≅ L) (v : L ≅ N)
    (a : A ≅ F.obj P) :
    let b := x.symm ≪≫ a ≪≫ F.mapIso p
    let m := y.symm ≪≫ b ≪≫ F.mapIso q
    let n := z.symm ≪≫ m ≪≫ F.mapIso r
    let l := u.symm ≪≫ a ≪≫ F.mapIso s
    (x ≪≫ y ≪≫ z = u ≪≫ v) ↔ (v.hom ≫ n.hom = l.hom ≫ F.map t.hom) := by
  intro b m n l
  have e : p.hom ≫ q.hom ≫ r.hom = s.hom ≫ t.hom := congrArg Iso.hom pent
  have k : (x ≪≫ y ≪≫ z).hom ≫ n.hom = u.hom ≫ l.hom ≫ F.map t.hom := by
    simp [n,m,b,l,← Functor.map_comp,e]
  constructor
  · intro eq
    apply (cancel_epi u.hom).mp
    rw [← k,eq]
    simp only [Iso.trans_hom,Category.assoc]
  · intro eq
    apply Iso.ext
    apply (cancel_mono n.hom).mp
    rw [k,← eq]
    simp only [Iso.trans_hom,Category.assoc]
#print axioms residual170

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




theorem spinTest170 {m : ℕ} (h : i ≤ m) (a : Br i j) (b : Br j k)
    (c : Br k l) (d : Br l m)
    {C : Type t} [Category.{v} C] {P Q R S T : C}
    (F : C ⥤ (prefix158 (source158 hc f) i m h ⟶ trSite hc (prefix158 (site158 f) i m h)))
    (p : P ≅ Q) (q : Q ≅ R) (r : R ≅ S) (s : P ≅ T) (t' : T ≅ S)
    (pent : p ≪≫ q ≪≫ r = s ≪≫ t')
    (a₀ : path159 hc f (.fork (.fork (.fork a b) c) d) h ≅ F.obj P) :
    let x := spin161 hc f h (.left (.top a b c) d)
    let y := spin161 hc f h (.top a (.fork b c) d)
    let z := spin161 hc f h (.right a (.top b c d))
    let u := spin161 hc f h (.top (.fork a b) c d)
    let v := spin161 hc f h (.top a b (.fork c d))
    let b₀ := x.symm ≪≫ a₀ ≪≫ F.mapIso p
    let m₀ := y.symm ≪≫ b₀ ≪≫ F.mapIso q
    let n₀ := z.symm ≪≫ m₀ ≪≫ F.mapIso r
    let l₀ := u.symm ≪≫ a₀ ≪≫ F.mapIso s
    point163 hc f h (u ≪≫ v) (x ≪≫ y ≪≫ z) ↔ (v.hom ≫ n₀.hom = l₀.hom ≫ F.map t'.hom) := by
  intro x y z u v b₀ m₀ n₀ l₀
  rw [detect163,eq_comm]
  exact residual170 F p q r s t' pent x y z u v a₀
#print axioms spinTest170

end Sites

section Exchange
universe a b c d e k l' m n
variable {X : Type a} [Bicategory.{c,b} X] {Y : Type d} [Bicategory.{k,e} Y]
  {Z : Type l'} [Bicategory.{n,m} Z]
  {A B : Pseudofunctor X Y} {F G H : Pseudofunctor Y Z}
  (p : A ⟶ B) (q : F ⟶ G)


variable {p q} {p' : A ⟶ B} {q' : F ⟶ G}


def front170 (e : p ≅ p') (z : q ≅ q') :=
  before169 e q ≪≫ earlyMap p' z
#print axioms front170

def rear170 (e : p ≅ p') (z : q ≅ q') :=
  lateMap p z ≪≫ after169 e q'
#print axioms rear170

theorem nestedPath170 (e : p ≅ p') (z : q ≅ q') :
    front170 e z ≪≫ swapCell p' q' = swapCell p q ≪≫ rear170 e z := by
  apply Iso.ext
  simpa only [front170,rear170,Iso.trans_hom,Category.assoc] using nested169 e z
#print axioms nestedPath170

theorem depth170 (P : ℕ → (A ⟶ B)) (Q : ℕ → (F ⟶ G))
    (e : ∀ n, P n ≅ P (n+1)) (z : ∀ n, Q n ≅ Q (n+1)) (n : ℕ) :
    let left : ∀ m, early (P 0) (Q 0) ≅ early (P m) (Q m) :=
      Nat.rec (motive := fun m => early (P 0) (Q 0) ≅ early (P m) (Q m))
        (Iso.refl _) (fun m a => a ≪≫ front170 (e m) (z m))
    let right : ∀ m, late (P 0) (Q 0) ≅ late (P m) (Q m) :=
      Nat.rec (motive := fun m => late (P 0) (Q 0) ≅ late (P m) (Q m))
        (Iso.refl _) (fun m a => a ≪≫ rear170 (e m) (z m))
    left n ≪≫ swapCell (P n) (Q n) = swapCell (P 0) (Q 0) ≪≫ right n := by
  intro left right
  induction n with
  | zero =>
    change Iso.refl _ ≪≫ _ = _ ≪≫ Iso.refl _
    simp
  | succ n ih =>
    change (left n ≪≫ front170 (e n) (z n)) ≪≫ _ =
      _ ≪≫ (right n ≪≫ rear170 (e n) (z n))
    rw [Iso.trans_assoc,nestedPath170,← Iso.trans_assoc,ih,Iso.trans_assoc]
#print axioms depth170

end Exchange

section Stabilization
variable {D : Type u} [Bicategory.{0,0} D] (X : ℕ → D) (d : ∀ n, X (n+1) ⟶ X n)
  {T : D}

def stableMap170 (N : ℕ) := (down169 X d (X N) N).obj (𝟙 (X N))
#print axioms stableMap170

theorem all170 (N : ℕ) (tail : ∀ n ≥ N, ∃ s : X n ⟶ X (n+1), Nonempty (s ≫ d n ≅ 𝟙 (X n))) :
    inAll169 X d (stableMap170 X d N) := by
  let ok (n : ℕ) := ∃ b : X N ⟶ X n, Nonempty ((down169 X d (X N) n).obj b ≅ stableMap170 X d N)
  have start : ok N := ⟨𝟙 _,⟨Iso.refl _⟩⟩
  have back (n : ℕ) (h : ok (n+1)) : ok n := by
    obtain ⟨b,e⟩ := h
    exact ⟨b ≫ d n,e⟩
  intro n
  rcases le_total n N with h|h
  · have aux (k : ℕ) (h : n ≤ k) : ok k → ok n := by
      induction k,h using Nat.le_induction with
      | base => exact id
      | succ k _ ih => exact fun e => ih (back k e)
    exact aux N h start
  · change ok n
    induction n,h using Nat.le_induction with
    | base => exact start
    | succ n h ih =>
      obtain ⟨b,⟨e⟩⟩ := ih
      obtain ⟨s,⟨z⟩⟩ := tail n h
      let i := (α_ b s (d n)) ≪≫ Bicategory.whiskerLeftIso b z ≪≫ (ρ_ b)
      exact ⟨b ≫ s,⟨(down169 X d (X N) n).mapIso i ≪≫ e⟩⟩
#print axioms all170

variable [∀ T n, (transition161 X d T n).Full] [∀ T n, (transition161 X d T n).Faithful]

theorem evaluate170 (P Q : View166 X d T) (n : ℕ) :
    Function.Bijective (fun m : P ⟶ Q => m.val n) := by
  induction n with
  | zero => exact zeroS (B := fun n => T ⟶ X n) (transition161 X d T) P Q
  | succ n ih =>
    let H := transition161 X d T n
    have nat (m : P ⟶ Q) : m.val n ≫ (Q.glue n).hom =
        (P.glue n).hom ≫ H.map (m.val (n+1)) := m.property n
    constructor
    · intro a b e
      apply ih.1
      apply (cancel_mono (Q.glue n).hom).mp
      change a.val (n+1) = b.val (n+1) at e
      change a.val n ≫ _ = b.val n ≫ _
      rw [nat,nat,e]
    · intro f
      obtain ⟨m,eq⟩ := ih.2 ((P.glue n).hom ≫ H.map f ≫ (Q.glue n).inv)
      change m.val n = _ at eq
      refine ⟨m,?_⟩
      apply H.map_injective
      apply (cancel_epi (P.glue n).hom).mp
      change (P.glue n).hom ≫ H.map (m.val (n+1)) = _
      rw [← nat,eq,Category.assoc,Category.assoc,Iso.inv_hom_id,Category.comp_id]
#print axioms evaluate170

def lift170 (P Q : View166 X d T) (n : ℕ) (z : P.obj n ≅ Q.obj n) : P ≅ Q := by
  let a := (evaluate170 X d P Q n).2 z.hom
  let b := (evaluate170 X d Q P n).2 z.inv
  refine ⟨a.choose,b.choose,?_,?_⟩
  · apply (evaluate170 X d P P n).1
    change a.choose.val n ≫ b.choose.val n = 𝟙 _
    exact (congrArg₂ (fun x y => x ≫ y) a.choose_spec b.choose_spec).trans z.hom_inv_id
  · apply (evaluate170 X d Q Q n).1
    change b.choose.val n ≫ a.choose.val n = 𝟙 _
    exact (congrArg₂ (fun x y => x ≫ y) b.choose_spec a.choose_spec).trans z.inv_hom_id
#print axioms lift170

theorem stable170 (N : ℕ) (tail : ∀ n ≥ N, ∃ s : X n ⟶ X (n+1), Nonempty (s ≫ d n ≅ 𝟙 (X n))) :
    ∃ P : View166 X d (X N), Nonempty (P.obj 0 ≅ stableMap170 X d N) ∧
      ∀ T, (cone167 X d P T).IsEquivalence := by
  obtain ⟨P,⟨e⟩⟩ := assemble169 X d _ (all170 X d N tail)
  let z : P.obj N ≅ 𝟙 (X N) := reflect169 X d N (a := P.obj N) (b := 𝟙 (X N))
    (comparison169 X d P N ≪≫ e)
  refine ⟨P,⟨e⟩,?_⟩
  rw [represent167]
  intro T
  let a (b : T ⟶ X N) := Bicategory.whiskerLeftIso b z ≪≫ (ρ_ b)
  constructor
  · intro Q
    exact ⟨Q.obj N,⟨lift170 X d ((pull166 X d (Q.obj N)).obj P) Q N (a (Q.obj N))⟩⟩
  · intro b c
    have natural (f : b ⟶ c) : (f ▷ P.obj N) ≫ (a c).hom = (a b).hom ≫ f := by
      change (f ▷ P.obj N) ≫ (c ◁ z.hom) ≫ (ρ_ c).hom =
        ((b ◁ z.hom) ≫ (ρ_ b).hom) ≫ f
      rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,
        Bicategory.rightUnitor_naturality,Category.assoc]
    let B := (pull166 X d b).obj P
    let C := (pull166 X d c).obj P
    constructor
    · intro f g h
      have h' : f ▷ P.obj N = g ▷ P.obj N := congrArg (fun m : B ⟶ C => m.val N) h
      apply (cancel_epi (a b).hom).mp
      rw [← natural,← natural,h']
    · intro m
      let f := (a b).inv ≫ m.val N ≫ (a c).hom
      refine ⟨f,(evaluate170 X d B C N).1 ?_⟩
      change f ▷ P.obj N = m.val N
      apply (cancel_mono (a c).hom).mp
      rw [natural]
      exact (a b).hom_inv_id_assoc _
#print axioms stable170

end Stabilization

section Compact
variable {B : ℕ → Type} [∀ n, Category.{0} (B n)] (H : ∀ n, B (n+1) ⥤ B n)
  {Y : Tower159 H} (p q : Y ⟶ Y)

abbrev Compatible170 := paths168 (Edge168 H p q) (match168 H p q)
#print axioms Compatible170

theorem inhabited170 : Nonempty (Compatible170 H p q) ↔ ¬ retainsFork p q := by
  rw [towerCriterion160 H p q,not_not]
  constructor
  · rintro ⟨s⟩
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
    exact ⟨⟨fun n => ⟨s n,s (n+1),Z.glue n,a.property n,b.property n⟩,fun _ => rfl⟩⟩
#print axioms inhabited170

variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

theorem compact170 [∀ n, MetricSpace (Edge168 H p q n)]
    [∀ n, CompactSpace (Edge168 H p q n)]
    [∀ n, TopologicalSpace (Local161 H p q n)] [∀ n, T2Space (Local161 H p q n)]
    (left : ∀ n, Continuous (fun e : Edge168 H p q n => e.1))
    (right : ∀ n, Continuous (fun e : Edge168 H p q n => e.2.1)) :
    (∃ D : (ℕ → Bool) → Compatible170 H p q,
      Continuous D ∧ Function.Surjective (D ∘ code166 i)) ↔ ¬ retainsFork p q := by
  rw [← inhabited170]
  constructor
  · rintro ⟨D,_⟩
    exact ⟨D (fun _ => false)⟩
  · intro seed
    let W := ∀ n, Edge168 H p q n
    let S : Set W := {w | ∀ n, match168 H p q n (w n) (w (n+1))}
    have closed : IsClosed S := by
      have e : S = ⋂ n, {w : W | match168 H p q n (w n) (w (n+1))} := by
        ext w
        simp [S]
      rw [e]
      exact isClosed_iInter fun n => isClosed_eq
        ((right n).comp (continuous_apply n)) ((left (n+1)).comp (continuous_apply (n+1)))
    letI : Nonempty S := seed
    letI : CompactSpace S := isCompact_iff_compactSpace.mp closed.isCompact
    letI : MetricSpace S := TopologicalSpace.metrizableSpaceMetric S
    obtain ⟨D,c,h⟩ := exists_nat_bool_continuous_surjective_of_compact S
    refine ⟨D,c,fun x => ?_⟩
    obtain ⟨w,hw⟩ := h x
    exact ⟨w,(congrArg D (faithful166 i w)).trans hw⟩
#print axioms compact170

end Compact

section Learning
variable {I Ω : Type} [DecidableEq I] (pool : ℕ → Finset (Finset I))
  (wire : ℕ → Finset I → ℕ) (prior : Finset I → ℕ)
  (noise : Ω → ℕ → Finset I → ℕ) (seed : Finset I)

def price170 (ω : Ω) (n : ℕ) (A : Finset I) :=
  forecast166 (fun j _ U => wire j U) (fun _ U => prior U) n A A + noise ω n A
#print axioms price170

def choose170 (ω : Ω) := policy168 pool (price170 wire prior noise ω) seed
#print axioms choose170

theorem learned170 (V : ℕ → Finset I) (ok : ∀ n, V (n+1) ∈ pool n)
    (drift jitter : ℕ → ℕ)
    (start : ∀ A ∈ pool 0, Nat.dist (wire 0 A) (prior A) ≤ drift 0)
    (change : ∀ n A, A ∈ pool (n+1) → Nat.dist (wire (n+1) A) (wire n A) ≤ drift (n+1))
    (bounded : ∀ ω n A, A ∈ pool n → noise ω n A ≤ jitter n) (ω : Ω) (N : ℕ) :
    let U := choose170 pool wire prior noise seed ω
    U (N+1) ∈ pool N ∧
    2 * total165 wire U N + 2 * (U N).card ≤ 2 * seed.card + 3 * total165 wire V N +
      ∑ n ∈ Finset.range N, (4 * drift n + 2 * jitter n) := by
  intro U
  let F := price170 wire prior noise ω
  have bound (n : ℕ) (A : Finset I) (ha : A ∈ pool n) :
      wire n A ≤ F n A + drift n ∧ F n A ≤ wire n A + drift n + jitter n := by
    have t := bounded ω n A ha
    cases n with
    | zero =>
      have h := start A ha
      unfold Nat.dist at h
      change wire 0 A ≤ prior A + noise ω 0 A + _ ∧ prior A + noise ω 0 A ≤ _
      omega
    | succ n =>
      have h := change n A ha
      unfold Nat.dist at h
      change wire (n+1) A ≤ wire n A + noise ω (n+1) A + _ ∧ wire n A + noise ω (n+1) A ≤ _
      omega
  have opt (n : ℕ) : 3*(U (n+1)).card + F n (U (n+1)) ≤ 3*(V (n+1)).card + F n (V (n+1)) := by
    have h : (pool n).Nonempty := ⟨_,ok n⟩
    change 3*(policy168 pool F seed (n+1)).card + F n (policy168 pool F seed (n+1)) ≤ _
    rw [policy168,dif_pos h]
    exact (Finset.exists_min_image (pool n) (fun W => 3*W.card + F n W) h).choose_spec.2 _ (ok n)
  have legal (n : ℕ) : U (n+1) ∈ pool n := (ratio168 pool F seed V ok n).1
  refine ⟨legal N,?_⟩
  induction N with
  | zero => simp [total165,U,choose170,policy168]
  | succ n ih =>
    have a := opt n
    have e := (bound n _ (legal n)).1
    have f := (bound n _ (ok n)).2
    have b : (U (n+1) \ U n).card ≤ (U (n+1)).card := Finset.card_le_card Finset.sdiff_subset
    have c := Finset.card_inter_add_card_sdiff (V (n+1)) (V n)
    have d : (V (n+1) ∩ V n).card ≤ (V n).card := Finset.card_le_card Finset.inter_subset_right
    unfold total165 at ih ⊢
    rw [Finset.sum_range_succ,Finset.sum_range_succ,Finset.sum_range_succ,balance165,balance165]
    omega
#print axioms learned170

theorem hidden170 {𝕜 : Type} [Field 𝕜] [LinearOrder 𝕜] [IsStrictOrderedRing 𝕜]
    [Archimedean 𝕜] (r K p : 𝕜) (hq : p ≤ 1) :
    ∃ (w : Finset ℕ → ℕ) (V : Finset ℕ), V ∈ ({∅,{0}} : Finset (Finset ℕ)) ∧
      r * (charge165 w ∅ V : 𝕜) + K <
        p * (charge165 w ∅ ∅ : 𝕜) + (1-p) * (charge165 w ∅ {0} : 𝕜) := by
  obtain ⟨n,hn⟩ := exists_nat_gt (2*(2*r+K))
  obtain ⟨m,hm⟩ := exists_nat_gt (2*K)
  by_cases h : 1 ≤ 2*p
  · let w (A : Finset ℕ) := if A = ∅ then n else 0
    refine ⟨w,{0},by simp,?_⟩
    simp [balance165,w]
    nlinarith [mul_le_mul_of_nonneg_right h (Nat.cast_nonneg (α := 𝕜) n)]
  · let w (A : Finset ℕ) := if A = ∅ then 0 else m
    refine ⟨w,∅,by simp,?_⟩
    simp [balance165,w]
    nlinarith [mul_le_mul_of_nonneg_right (le_of_not_ge h) (Nat.cast_nonneg (α := 𝕜) m)]
#print axioms hidden170

end Learning

section Delivery
variable {I V : Type} [DecidableEq I]
  (m : ℕ → I → Option V) (fault : ℕ → Finset I) (lag : ℕ → ℕ) (src dst : ℕ → I)
  (v : V)

def exposure170 (Q : Finset I) (n : ℕ) := ∑ t ∈ Finset.range n, (fault t ∩ Q).card
#print axioms exposure170

variable [DecidableEq V]

theorem source170 (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst) (R : Finset I) (copies : ∀ i ∈ R, m 0 i = some v)
    (n : ℕ) (spare : exposure170 fault R n < R.card) : ∃ i ∈ R, m n i = some v := by
  have e (t : ℕ) : loss169 m v R t ≤ exposure170 fault R t := by
    induction t with
    | zero =>
      have h : R.filter (fun i => m 0 i ≠ some v) = ∅ := by
        ext i
        simp only [Finset.mem_filter,Finset.notMem_empty,iff_false]
        exact fun a => a.2 (copies i a.1)
      simp [loss169,h]
    | succ t ih =>
      have h := count169 m fault lag src dst v R init law t
      unfold exposure170 at ih ⊢
      rw [Finset.sum_range_succ]
      omega
  by_contra bad
  push Not at bad
  have h : R.filter (fun i => m n i ≠ some v) = R := Finset.filter_true_of_mem bad
  have a := e n
  rw [loss169,h] at a
  omega
#print axioms source170

variable (Q R : List I) (base : I) (cap : ℕ → ℕ)

def service170 (n : ℕ) := ∑ t ∈ Finset.range n, cap t
#print axioms service170

def pickSource170 (t : ℕ) := scan168 base
  (fun i => decide (m (t-lag t) i = some v)) R
#print axioms pickSource170

def pickTarget170 (t : ℕ) := scan168 base
  (fun i => decide (crash161 (m t) (fault t) i ≠ some v)) Q
#print axioms pickTarget170

theorem deadline170 (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst) (copies : ∀ i ∈ R.toFinset, m 0 i = some v)
    (N D : ℕ) (delay : ∀ t < N, lag t ≤ D)
    (capacity : ∀ t < N, cap t ≤ 1)
    (dispatch : ∀ t < N, cap t = 1 → lag t ≤ t ∧
      src t = pickSource170 m lag v R base t ∧ dst t = pickTarget170 m fault v Q base t)
    (spare : ∀ t < N, ∀ s ≤ t, t ≤ s+D → exposure170 fault R.toFinset s < R.toFinset.card)
    (total : loss169 m v Q.toFinset 0 + exposure170 fault Q.toFinset N ≤ service170 cap N)
    (suffix : ∀ k ≤ N, exposure170 fault Q.toFinset N + service170 cap k ≤
      service170 cap N + exposure170 fault Q.toFinset k) :
    ∀ i ∈ Q, m N i = some v := by
  let L := loss169 m v Q.toFinset
  let A := exposure170 fault Q.toFinset
  let B := service170 cap
  have step (t : ℕ) (ht : t < N) (missing : 0 < L (t+1)) :
      L (t+1) + cap t ≤ L t + (fault t ∩ Q.toFinset).card := by
    have h := count169 m fault lag src dst v Q.toFinset init law t
    apply le_trans _ h
    apply Nat.add_le_add_left
    by_cases zero : cap t = 0
    · simp [zero]
    have one : cap t = 1 := by have := capacity t ht; omega
    obtain ⟨_,hs,hd⟩ := dispatch t ht one
    obtain ⟨i,hi,e⟩ := source170 m fault lag src dst v init law R.toFinset copies (t-lag t)
      (spare t ht _ (by omega) (by have := delay t ht; omega))
    have srcOK : inFlight169 m lag src t = some v := by
      rw [inFlight169,hs,pickSource170]
      exact of_decide_eq_true (found168 base (fun j => decide (m (t-lag t) j = some v)) R
        ⟨i,List.mem_toFinset.mp hi,decide_eq_true e⟩).2
    obtain ⟨j,hj⟩ := Finset.card_pos.mp missing
    obtain ⟨hj,bad⟩ := Finset.mem_filter.mp hj
    have ne : j ≠ dst t := by
      intro eq
      subst j
      rw [law,srcOK] at bad
      exact bad (Function.update_self _ _ _)
    have miss : crash161 (m t) (fault t) j ≠ some v := by
      rw [law,srcOK] at bad
      exact fun y => bad ((Function.update_of_ne ne _ _).trans y)
    have d := found168 base (fun x => decide (crash161 (m t) (fault t) x ≠ some v)) Q
      ⟨j,List.mem_toFinset.mp hj,decide_eq_true miss⟩
    rw [one,credit169,if_pos]
    · refine ⟨srcOK,?_⟩
      rw [hd,pickTarget170]
      exact ⟨List.mem_toFinset.mpr d.1,of_decide_eq_true d.2⟩
  have aux (n : ℕ) (hn : n ≤ N) :
      L n + B n ≤ L 0 + A n ∨ ∃ k ≤ n, L n + B n + A k ≤ A n + B k := by
    induction n with
    | zero => exact Or.inl (by simp [B,service170])
    | succ t ih =>
      by_cases z : L (t+1) = 0
      · exact Or.inr ⟨t+1,le_rfl,by omega⟩
      have e := step t hn (by omega)
      have a : A (t+1) = A t + (fault t ∩ Q.toFinset).card := Finset.sum_range_succ _ t
      have b : B (t+1) = B t + cap t := Finset.sum_range_succ _ t
      rcases ih (by omega) with h|⟨k,hk,h⟩
      · left; omega
      · exact Or.inr ⟨k,by omega,by omega⟩
  intro i hi
  by_contra h
  have pos : 0 < L N := Finset.card_pos.mpr ⟨i,Finset.mem_filter.mpr ⟨List.mem_toFinset.mpr hi,h⟩⟩
  change L 0 + A N ≤ B N at total
  rcases aux N le_rfl with e|⟨k,hk,e⟩
  · omega
  · have q : A N + B k ≤ B N + A k := suffix k hk
    omega
#print axioms deadline170

theorem pipeline170 (init : ∀ i w, m 0 i = some w → w = v)
    (law : step169 m fault lag src dst) (copies : ∀ i ∈ R.toFinset, m 0 i = some v)
    (N D : ℕ) (delay : ∀ t < N, lag t ≤ D)
    (dispatch : ∀ t, D ≤ t → t < N →
      src t = pickSource170 m lag v R base t ∧ dst t = pickTarget170 m fault v Q base t)
    (spare : exposure170 fault R.toFinset N < R.toFinset.card)
    (rate : ∀ t, D ≤ t → t < N → (fault t ∩ Q.toFinset).card ≤ 1)
    (time : D + loss169 m v Q.toFinset 0 + exposure170 fault Q.toFinset N ≤ N) :
    ∀ i ∈ Q, m N i = some v := by
  let slots := fun t : ℕ => if D ≤ t then 1 else 0
  have count (n : ℕ) : service170 slots n = n-D := by
    induction n with
    | zero => simp [service170]
    | succ n ih =>
      unfold service170 at ih ⊢
      rw [Finset.sum_range_succ,ih]
      dsimp only [slots]
      split <;> omega
  have diff (k : ℕ) (hd : D ≤ k) (n : ℕ) (hn : n ≤ N) (h : k ≤ n) :
      exposure170 fault Q.toFinset n + k ≤ n + exposure170 fault Q.toFinset k := by
    induction n with
    | zero => have : k = 0 := by omega
              subst k
              omega
    | succ n ih =>
      by_cases e : k = n+1
      · subst k
        omega
      have b := rate n (by omega) hn
      have c := ih (by omega) (by omega)
      unfold exposure170 at c ⊢
      rw [Finset.sum_range_succ]
      omega
  apply deadline170 m fault lag src dst v Q R base slots init law copies N D delay
  · intro t _
    dsimp only [slots]
    split <;> omega
  · intro t ht hit
    have h : D ≤ t := by
      by_contra bad
      simp [slots,bad] at hit
    exact ⟨le_trans (delay t ht) h,dispatch t h ht⟩
  · intro t ht s hs _
    apply lt_of_le_of_lt _ spare
    unfold exposure170
    exact Finset.sum_le_sum_of_subset (Finset.range_mono (show s ≤ N by omega))
  · rw [count]
    omega
  · intro k hk
    rw [count,count]
    by_cases hd : D ≤ k
    · have h := diff k hd N le_rfl hk
      omega
    · omega
#print axioms pipeline170

end Delivery
end
end KUOS.Architecture.DependentOriginationEtaV170
